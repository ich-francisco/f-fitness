import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/auth/domain/repositories/auth_repository.dart';

class SendPasswordReset {
  const SendPasswordReset(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call(String email) {
    return _repository.sendPasswordReset(email.trim());
  }
}
