import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';
import 'package:f_fitness/features/auth/domain/repositories/auth_repository.dart';

class SignInWithApple {
  const SignInWithApple(this._repository);
  final AuthRepository _repository;

  Future<Result<AppUser>> call() => _repository.signInWithApple();
}
