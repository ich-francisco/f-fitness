import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';

/// Modelo de dados para serialização entre Firestore, Hive e [AppUser].
class UserModel extends AppUser {
  const UserModel({
    required super.uid,
    required super.name,
    required super.email,
    required super.provider,
    required super.createdAt,
    super.photoUrl,
  });

  factory UserModel.fromEntity(AppUser user) {
    return UserModel(
      uid: user.uid,
      name: user.name,
      email: user.email,
      photoUrl: user.photoUrl,
      provider: user.provider,
      createdAt: user.createdAt,
    );
  }

  factory UserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final createdRaw = data['createdAt'];
    final createdAt = createdRaw is Timestamp
        ? createdRaw.toDate()
        : DateTime.tryParse(createdRaw?.toString() ?? '') ?? DateTime.now();

    return UserModel(
      uid: doc.id,
      name: (data['name'] as String?)?.trim() ?? 'Aluno',
      email: (data['email'] as String?)?.trim() ?? '',
      photoUrl: data['photoUrl'] as String?,
      provider: AuthProviderType.fromString(data['provider'] as String?),
      createdAt: createdAt,
    );
  }

  factory UserModel.fromFirebaseUser(
    fb.User user, {
    AuthProviderType? overrideProvider,
    String? overrideName,
  }) {
    final providerId = user.providerData.isNotEmpty
        ? user.providerData.first.providerId
        : 'password';
    final resolvedProvider = overrideProvider ??
        switch (providerId) {
          'google.com' => AuthProviderType.google,
          'apple.com' => AuthProviderType.apple,
          _ => AuthProviderType.password,
        };

    final displayName = overrideName?.trim().isNotEmpty == true
        ? overrideName!.trim()
        : (user.displayName?.trim().isNotEmpty == true
            ? user.displayName!.trim()
            : (user.email?.split('@').first ?? 'Aluno'));

    return UserModel(
      uid: user.uid,
      name: displayName,
      email: user.email ?? '',
      photoUrl: user.photoURL,
      provider: resolvedProvider,
      createdAt: user.metadata.creationTime ?? DateTime.now(),
    );
  }

  factory UserModel.fromMap(Map<dynamic, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? 'Aluno',
      email: map['email'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      provider: AuthProviderType.fromString(map['provider'] as String?),
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'provider': provider.name,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'provider': provider.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
