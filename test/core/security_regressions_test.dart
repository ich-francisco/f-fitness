import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:f_fitness/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:f_fitness/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:f_fitness/features/profile/presentation/widgets/profile_header.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_exercise.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';
import 'package:f_fitness/features/workout_lists/domain/repositories/workout_list_repository.dart';
import 'package:f_fitness/features/workout_lists/domain/usecases/save_workout_list.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRemoteDatasource extends Mock implements AuthRemoteDatasource {}

class _MockAuthLocalDatasource extends Mock implements AuthLocalDatasource {}

class _MockWorkoutListRepository extends Mock implements WorkoutListRepository {}

void main() {
  group('Segurança — resolveProfileImage', () {
    test('bloqueia URLs http sem TLS e Data URIs SVG', () {
      expect(resolveProfileImage('http://attacker.example/avatar.png'), isNull);
      expect(
        resolveProfileImage('data:image/svg+xml;base64,PHN2Zz48L3N2Zz4='),
        isNull,
      );
      expect(resolveProfileImage('javascript:alert(1)'), isNull);
    });

    test('permite URLs https válidas e Data URIs PNG em Base64', () {
      expect(
        resolveProfileImage('https://lh3.googleusercontent.com/a/avatar'),
        isA<NetworkImage>(),
      );
      // 1x1 PNG transparente válido em Base64
      const onePxPng =
          'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
      expect(resolveProfileImage(onePxPng), isA<MemoryImage>());
    });
  });

  group('Segurança — AuthRepositoryImpl', () {
    late _MockAuthRemoteDatasource remote;
    late _MockAuthLocalDatasource local;
    late AuthRepositoryImpl repository;

    setUp(() {
      remote = _MockAuthRemoteDatasource();
      local = _MockAuthLocalDatasource();
      repository = AuthRepositoryImpl(
        remote: remote,
        local: local,
        firebaseReady: true,
      );
    });

    test('sendPasswordReset não enumera contas quando user-not-found', () async {
      when(() => remote.sendPasswordReset('naoexiste@email.com')).thenThrow(
        fb.FirebaseAuthException(code: 'user-not-found'),
      );

      final result = await repository.sendPasswordReset('naoexiste@email.com');

      expect(result, isA<Success<void>>());
    });

    test('signOut limpa todos os dados locais da sessão', () async {
      when(() => remote.signOut()).thenAnswer((_) async {});
      when(() => local.clearSessionData()).thenAnswer((_) async {});

      final result = await repository.signOut();

      expect(result, isA<Success<void>>());
      verify(() => remote.signOut()).called(1);
      verify(() => local.clearSessionData()).called(1);
    });
  });

  group('Segurança — SaveWorkoutList limites', () {
    test('rejeita ficha com mais de 25 exercícios ou nome acima de 60 chars', () async {
      final repo = _MockWorkoutListRepository();
      final useCase = SaveWorkoutList(repo);
      final now = DateTime(2026, 1, 1);

      WorkoutExercise makeEx(int i) => WorkoutExercise(
            id: 'id-$i',
            exerciseId: 'ex-$i',
            name: 'Exercício $i',
            muscleGroup: 'Peito',
            muscle: 'Peitoral',
            loadKg: 20,
            sets: 3,
            reps: 10,
            order: i,
          );

      final tooLongName = WorkoutList(
        id: 'l1',
        name: 'A' * 61,
        colorValue: 0xFF2563EB,
        order: 0,
        exercises: [makeEx(0)],
        createdAt: now,
        updatedAt: now,
      );
      expect(await useCase('u1', tooLongName), isA<Error<void>>());

      final tooManyExercises = WorkoutList(
        id: 'l2',
        name: 'Treino Completo',
        colorValue: 0xFF2563EB,
        order: 0,
        exercises: List.generate(26, makeEx),
        createdAt: now,
        updatedAt: now,
      );
      expect(await useCase('u1', tooManyExercises), isA<Error<void>>());
    });
  });
}
