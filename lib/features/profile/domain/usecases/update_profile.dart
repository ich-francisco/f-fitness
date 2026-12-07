import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';
import 'package:f_fitness/features/auth/domain/repositories/auth_repository.dart';

class UpdateProfile {
  const UpdateProfile(this._repository);
  final AuthRepository _repository;

  Future<Result<AppUser>> call(String name) =>
      _repository.updateProfileName(name.trim());
}
