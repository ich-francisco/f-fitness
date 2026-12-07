import 'package:equatable/equatable.dart';

/// Provedor utilizado na criação/autenticação da conta.
enum AuthProviderType {
  password,
  google,
  apple;

  static AuthProviderType fromString(String? value) {
    return switch (value) {
      'google' => AuthProviderType.google,
      'apple' => AuthProviderType.apple,
      _ => AuthProviderType.password,
    };
  }
}

/// Entidade de domínio que representa o usuário autenticado do F Fitness.
class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.provider,
    required this.createdAt,
    this.photoUrl,
  });

  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final AuthProviderType provider;
  final DateTime createdAt;

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? photoUrl,
    AuthProviderType? provider,
    DateTime? createdAt,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      provider: provider ?? this.provider,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [uid, name, email, photoUrl, provider, createdAt];
}
