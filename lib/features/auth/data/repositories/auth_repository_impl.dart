import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:f_fitness/core/errors/exceptions.dart';
import 'package:f_fitness/core/errors/failure.dart';
import 'package:f_fitness/core/utils/auth_error_mapper.dart';
import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:f_fitness/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';
import 'package:f_fitness/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this.local,
    required this.firebaseReady,
    this.remote,
  });

  final AuthRemoteDatasource? remote;
  final AuthLocalDatasource local;
  final bool firebaseReady;

  @override
  Stream<AppUser?> watchAuthState() async* {
    final remoteSource = remote;
    if (!firebaseReady || remoteSource == null) {
      yield local.getCachedUser();
      return;
    }

    await for (final fbUser in remoteSource.authStateChanges()) {
      if (fbUser == null) {
        await local.clearUser();
        yield null;
      } else {
        final cached = local.getCachedUser();
        if (cached != null && cached.uid == fbUser.uid) {
          yield cached;
        }
        final synced = await remoteSource.fetchOrCreateUserDoc(fbUser);
        await local.saveUser(synced);
        yield synced;
      }
    }
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    final cached = local.getCachedUser();
    final remoteSource = remote;
    if (!firebaseReady || remoteSource == null) return cached;

    final fbUser = remoteSource.currentFirebaseUser;
    if (fbUser == null) return null;
    if (cached != null && cached.uid == fbUser.uid) return cached;

    final model = await remoteSource.fetchOrCreateUserDoc(fbUser);
    await local.saveUser(model);
    return model;
  }

  @override
  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  }) =>
      _guard((remoteSource) async {
        final user = await remoteSource.signInWithEmail(
          email: email,
          password: password,
        );
        await local.saveUser(user);
        return user;
      });

  @override
  Future<Result<AppUser>> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) =>
      _guard((remoteSource) async {
        final user = await remoteSource.signUpWithEmail(
          name: name,
          email: email,
          password: password,
        );
        await local.saveUser(user);
        return user;
      });

  @override
  Future<Result<AppUser>> signInWithGoogle() => _guard((remoteSource) async {
        final user = await remoteSource.signInWithGoogle();
        await local.saveUser(user);
        return user;
      });

  @override
  Future<Result<AppUser>> signInWithApple() => _guard((remoteSource) async {
        final user = await remoteSource.signInWithApple();
        await local.saveUser(user);
        return user;
      });

  @override
  Future<Result<void>> sendPasswordReset(String email) async {
    final remoteSource = remote;
    if (!firebaseReady || remoteSource == null) {
      return const Error(
        AuthFailure(
          'Firebase ainda não configurado. Copie dart_defines.example.json para dart_defines.json.',
          code: 'firebase-not-configured',
        ),
      );
    }
    try {
      await remoteSource.sendPasswordReset(email.trim());
      return const Success(null);
    } on fb.FirebaseAuthException catch (e) {
      // Evita enumeração de contas: não revela se o e-mail está cadastrado ou não.
      if (e.code == 'user-not-found') {
        return const Success(null);
      }
      return Error(AuthErrorMapper.fromException(e));
    } catch (_) {
      return const Error(UnknownFailure());
    }
  }

  @override
  Future<Result<AppUser>> updateProfileName(String name) =>
      _guard((remoteSource) async {
        final updated = await remoteSource.updateProfileName(name);
        await local.saveUser(updated);
        return updated;
      });

  @override
  Future<Result<AppUser>> updateProfilePhoto(String? photoUrl) =>
      _guard((remoteSource) async {
        final updated = await remoteSource.updateProfilePhoto(photoUrl);
        await local.saveUser(updated);
        return updated;
      });

  @override
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _guard(
        (remoteSource) => remoteSource.changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
        ),
      );

  @override
  Future<Result<void>> signOut() async {
    try {
      final remoteSource = remote;
      if (firebaseReady && remoteSource != null) {
        await remoteSource.signOut();
      }
      await local.clearSessionData();
      return const Success(null);
    } catch (_) {
      return const Error(UnknownFailure());
    }
  }

  Future<Result<T>> _guard<T>(
    Future<T> Function(AuthRemoteDatasource remoteSource) action,
  ) async {
    final remoteSource = remote;
    if (!firebaseReady || remoteSource == null) {
      return const Error(
        AuthFailure(
          'Firebase ainda não configurado. Copie dart_defines.example.json para dart_defines.json.',
          code: 'firebase-not-configured',
        ),
      );
    }
    try {
      return Success(await action(remoteSource));
    } on fb.FirebaseAuthException catch (e) {
      return Error(AuthErrorMapper.fromException(e));
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const Error(
          AuthFailure('Login com Google cancelado.', code: 'canceled'),
        );
      }
      return const Error(
        AuthFailure('Não foi possível entrar com o Google.'),
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return const Error(
          AuthFailure('Login com Apple cancelado.', code: 'canceled'),
        );
      }
      return const Error(
        AuthFailure('Não foi possível entrar com a Apple.'),
      );
    } on RemoteException catch (e) {
      return Error(AuthFailure(e.message, code: e.code));
    } catch (_) {
      return const Error(UnknownFailure());
    }
  }
}
