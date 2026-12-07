import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/auth/domain/repositories/auth_repository.dart';

class ChangePassword {
  const ChangePassword(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call({
    required String currentPassword,
    required String newPassword,
  }) {
    return _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }
}
