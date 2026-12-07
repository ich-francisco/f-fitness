import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';

/// Contrato de autenticação e sessão do usuário.
abstract interface class AuthRepository {
  /// Emite o usuário autenticado (ou `null` quando deslogado).
  Stream<AppUser?> watchAuthState();

  /// Retorna o usuário atual em cache ou do FirebaseAuth (funciona offline).
  Future<AppUser?> getCurrentUser();

  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  });

  Future<Result<AppUser>> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  });

  Future<Result<AppUser>> signInWithGoogle();

  Future<Result<AppUser>> signInWithApple();

  Future<Result<void>> sendPasswordReset(String email);

  Future<Result<AppUser>> updateProfileName(String name);

  Future<Result<AppUser>> updateProfilePhoto(String? photoUrl);

  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<Result<void>> signOut();
}
