import 'dart:async';

import 'package:f_fitness/core/errors/failure.dart';
import 'package:f_fitness/core/services/connectivity_service.dart';
import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/training/data/datasources/session_remote_datasource.dart';
import 'package:f_fitness/features/training/data/models/workout_session_model.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';
import 'package:f_fitness/features/training/domain/repositories/session_repository.dart';

class SessionRepositoryImpl implements SessionRepository {
  SessionRepositoryImpl({
    required this.remote,
    required this.connectivity,
  });

  final SessionRemoteDatasource remote;
  final ConnectivityService connectivity;

  @override
  Stream<List<WorkoutSession>> watchSessions(String uid) {
    return remote.watchSessions(uid);
  }

  @override
  Future<Result<void>> completeWorkout(
    String uid,
    WorkoutSession session,
  ) async {
    try {
      final model = WorkoutSessionModel.fromEntity(session);
      final online = await connectivity.isOnline;
      if (online) {
        await remote.saveSession(uid, model);
      } else {
        // Com persistência offline do Firestore habilitada, o write é enfileirado
        // localmente e sincronizado automaticamente quando a rede voltar.
        unawaited(remote.saveSession(uid, model));
      }
      return const Success(null);
    } catch (_) {
      return const Error(
        UnknownFailure('Não foi possível registrar o treino concluído.'),
      );
    }
  }
}
