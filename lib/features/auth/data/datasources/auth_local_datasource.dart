import 'package:f_fitness/core/services/local_storage_service.dart';
import 'package:f_fitness/features/auth/data/models/user_model.dart';

/// Cache local do usuário logado no Hive para funcionamento offline.
class AuthLocalDatasource {
  AuthLocalDatasource(this._storage);

  static const String _currentUserKey = 'current_user';
  final LocalStorageService _storage;

  Future<void> saveUser(UserModel user) async {
    await _storage.userBox.put(_currentUserKey, user.toMap());
  }

  UserModel? getCachedUser() {
    final raw = _storage.userBox.get(_currentUserKey);
    if (raw is Map) {
      return UserModel.fromMap(raw);
    }
    return null;
  }

  Future<void> clearUser() async {
    await _storage.userBox.delete(_currentUserKey);
  }

  Future<void> clearSessionData() async {
    await _storage.clearUserSessionData();
  }
}
