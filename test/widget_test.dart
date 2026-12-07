import 'package:f_fitness/app.dart';
import 'package:f_fitness/core/widgets/navigation/liquid_nav_bar.dart';
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';
import 'package:f_fitness/features/auth/domain/repositories/auth_repository.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/auth/presentation/screens/login_screen.dart';
import 'package:f_fitness/features/training/presentation/providers/sessions_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  testWidgets('FFitnessApp exibe LoginScreen quando usuário está deslogado', (
    tester,
  ) async {
    final mockRepo = MockAuthRepository();
    when(() => mockRepo.watchAuthState()).thenAnswer((_) => Stream.value(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const FFitnessApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(LiquidNavBar), findsNothing);
  });

  testWidgets('FFitnessApp exibe Home com LiquidNavBar quando usuário está logado', (
    tester,
  ) async {
    final mockRepo = MockAuthRepository();
    final fakeUser = AppUser(
      uid: 'uid-123',
      name: 'Teste Silva',
      email: 'teste@email.com',
      provider: AuthProviderType.password,
      createdAt: DateTime(2026, 1, 1),
    );
    when(() => mockRepo.watchAuthState())
        .thenAnswer((_) => Stream.value(fakeUser));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
          sessionsProvider.overrideWith((_) => Stream.value(const [])),
        ],
        child: const FFitnessApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LiquidNavBar), findsOneWidget);
    expect(find.text('Olá, Teste!'), findsOneWidget);
  });
}
