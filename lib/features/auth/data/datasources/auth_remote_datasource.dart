import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:f_fitness/core/constants/firestore_paths.dart';
import 'package:f_fitness/core/errors/exceptions.dart';
import 'package:f_fitness/features/auth/data/models/user_model.dart';
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';

/// Fonte de dados remota de autenticação via FirebaseAuth, Google, Apple e Firestore.
class AuthRemoteDatasource {
  AuthRemoteDatasource({required this.auth, required this.firestore});

  final fb.FirebaseAuth auth;
  final FirebaseFirestore firestore;
  bool _googleInitialized = false;
  String? _pendingSignUpName;

  Stream<fb.User?> authStateChanges() => auth.authStateChanges();

  fb.User? get currentFirebaseUser => auth.currentUser;

  Future<UserModel> fetchOrCreateUserDoc(
    fb.User firebaseUser, {
    AuthProviderType? overrideProvider,
    String? overrideName,
  }) async {
    final effectiveName =
        (overrideName != null && overrideName.trim().isNotEmpty)
        ? overrideName.trim()
        : _pendingSignUpName;
    final docRef = firestore.doc(FirestorePaths.userDoc(firebaseUser.uid));
    try {
      final snapshot = await docRef.get();
      if (snapshot.exists) {
        final existing = UserModel.fromFirestore(snapshot);
        if (effectiveName != null &&
            effectiveName.isNotEmpty &&
            existing.name != effectiveName) {
          final updated = UserModel.fromEntity(
            existing.copyWith(name: effectiveName),
          );
          await docRef.set(updated.toFirestore());
          return updated;
        }
        return existing;
      }
      final newUser = UserModel.fromFirebaseUser(
        firebaseUser,
        overrideProvider: overrideProvider,
        overrideName: effectiveName,
      );
      await docRef.set(newUser.toFirestore());
      return newUser;
    } catch (_) {
      // Se estiver offline no primeiro carregamento, retorna os dados do FirebaseAuth.
      return UserModel.fromFirebaseUser(
        firebaseUser,
        overrideProvider: overrideProvider,
        overrideName: effectiveName,
      );
    }
  }

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw const RemoteException(
        'Não foi possível obter os dados do usuário.',
      );
    }
    return fetchOrCreateUserDoc(
      user,
      overrideProvider: AuthProviderType.password,
    );
  }

  Future<UserModel> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    _pendingSignUpName = name.trim();
    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const RemoteException('Não foi possível criar o usuário.');
      }
      await user.updateDisplayName(name.trim());
      return await fetchOrCreateUserDoc(
        user,
        overrideProvider: AuthProviderType.password,
        overrideName: name.trim(),
      );
    } finally {
      _pendingSignUpName = null;
    }
  }

  Future<UserModel> signInWithGoogle() async {
    if (!_googleInitialized) {
      await GoogleSignIn.instance.initialize();
      _googleInitialized = true;
    }

    final googleUser = await GoogleSignIn.instance.authenticate();
    final idToken = googleUser.authentication.idToken;
    final authClient = await googleUser.authorizationClient
        .authorizationForScopes(const ['email', 'profile']);

    final credential = fb.GoogleAuthProvider.credential(
      idToken: idToken,
      accessToken: authClient?.accessToken,
    );

    final userCredential = await auth.signInWithCredential(credential);
    final user = userCredential.user;
    if (user == null) {
      throw const RemoteException('Falha ao autenticar com o Google.');
    }
    return fetchOrCreateUserDoc(
      user,
      overrideProvider: AuthProviderType.google,
    );
  }

  Future<UserModel> signInWithApple() async {
    final rawNonce = _generateNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );

    final oauthCredential = fb.OAuthProvider('apple.com')
        .credential(idToken: appleCredential.identityToken, rawNonce: rawNonce);

    final userCredential = await auth.signInWithCredential(oauthCredential);
    final user = userCredential.user;
    if (user == null) {
      throw const RemoteException('Falha ao autenticar com a Apple.');
    }

    final fullName = [
      appleCredential.givenName,
      appleCredential.familyName,
    ].where((p) => p != null && p.trim().isNotEmpty).join(' ');

    if (fullName.isNotEmpty &&
        (user.displayName == null || user.displayName!.isEmpty)) {
      await user.updateDisplayName(fullName);
    }

    return fetchOrCreateUserDoc(
      user,
      overrideProvider: AuthProviderType.apple,
      overrideName: fullName.isNotEmpty ? fullName : null,
    );
  }

  Future<void> sendPasswordReset(String email) {
    return auth.sendPasswordResetEmail(email: email);
  }

  Future<UserModel> updateProfileName(String name) async {
    final user = auth.currentUser;
    if (user == null) {
      throw const RemoteException('Usuário não autenticado.');
    }
    final trimmed = name.trim();
    await user.updateDisplayName(trimmed);
    final currentDoc = await fetchOrCreateUserDoc(user);
    final updated = UserModel.fromEntity(currentDoc.copyWith(name: trimmed));
    await firestore
        .doc(FirestorePaths.userDoc(user.uid))
        .set(updated.toFirestore());
    return updated;
  }

  static final RegExp _safeDataUriRegex = RegExp(
    r'^data:image/(png|jpeg|jpg|webp);base64,[A-Za-z0-9+/=]+$',
  );

  static bool _isSafePhotoUrl(String value) {
    if (value.startsWith('data:image/')) {
      return value.length <= 150000 && _safeDataUriRegex.hasMatch(value);
    }
    if (value.length > 2048) return false;
    final uri = Uri.tryParse(value);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }

  Future<UserModel> updateProfilePhoto(String? photoUrl) async {
    final user = auth.currentUser;
    if (user == null) {
      throw const RemoteException('Usuário não autenticado.');
    }
    final normalized = (photoUrl == null || photoUrl.trim().isEmpty)
        ? null
        : photoUrl.trim();
    if (normalized != null && !_isSafePhotoUrl(normalized)) {
      throw const RemoteException(
        'Formato ou tamanho de imagem inválido.',
        code: 'invalid-photo-url',
      );
    }
    if (normalized == null || !normalized.startsWith('data:image/')) {
      await user.updatePhotoURL(normalized);
    }
    final currentDoc = await fetchOrCreateUserDoc(user);
    final updated = UserModel(
      uid: currentDoc.uid,
      name: currentDoc.name,
      email: currentDoc.email,
      photoUrl: normalized,
      provider: currentDoc.provider,
      createdAt: currentDoc.createdAt,
    );
    await firestore
        .doc(FirestorePaths.userDoc(user.uid))
        .set(updated.toFirestore());
    return updated;
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = auth.currentUser;
    final email = user?.email;
    if (user == null || email == null || email.isEmpty) {
      throw const RemoteException('Usuário não autenticado.');
    }
    final credential = fb.EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  Future<void> signOut() async {
    await auth.signOut();
    if (_googleInitialized) {
      await GoogleSignIn.instance.signOut();
    }
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }
}
