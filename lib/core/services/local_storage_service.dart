import 'package:hive_ce_flutter/hive_flutter.dart';

/// Gerencia a inicialização e os boxes do Hive para persistência offline.
class LocalStorageService {
  static const String userBoxName = 'user_box';
  static const String workoutListsBoxName = 'workout_lists_box';
  static const String exerciseBoxName = 'exercise_box';
  static const String pendingOpsBoxName = 'pending_ops_box';
  static const String trainingProgressBoxName = 'training_progress_box';

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<dynamic>(userBoxName),
      Hive.openBox<dynamic>(workoutListsBoxName),
      Hive.openBox<dynamic>(exerciseBoxName),
      Hive.openBox<dynamic>(pendingOpsBoxName),
      Hive.openBox<dynamic>(trainingProgressBoxName),
    ]);
    _initialized = true;
  }

  Box<dynamic> get userBox => Hive.box<dynamic>(userBoxName);
  Box<dynamic> get workoutListsBox => Hive.box<dynamic>(workoutListsBoxName);
  Box<dynamic> get exerciseBox => Hive.box<dynamic>(exerciseBoxName);
  Box<dynamic> get pendingOpsBox => Hive.box<dynamic>(pendingOpsBoxName);
  Box<dynamic> get trainingProgressBox =>
      Hive.box<dynamic>(trainingProgressBoxName);

  /// Remove todos os dados locais sensíveis e de sessão do usuário no logout.
  Future<void> clearUserSessionData() async {
    await Future.wait([
      userBox.clear(),
      workoutListsBox.clear(),
      pendingOpsBox.clear(),
      trainingProgressBox.clear(),
    ]);
  }
}
