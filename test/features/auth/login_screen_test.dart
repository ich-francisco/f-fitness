import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/theme/app_theme.dart';
import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';
import 'package:f_fitness/features/auth/domain/repositories/auth_repository.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:f_fitness/features/auth/presentation/screens/login_screen.dart';
import 'package:f_fitness/features/auth/presentation/screens/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;

  setUp(() {
    mockRepo = MockAuthRepository();
    when(() => mockRepo.watchAuthState()).thenAnswer((_) => Stream.value(null));
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockRepo),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: child,
      ),
    );
  }

  testWidgets('LoginScreen valida campos vazios e chama signInWithEmail', (
    tester,
  ) async {
    final user = AppUser(
      uid: 'u1',
      name: 'Maria',
      email: 'maria@email.com',
      provider: AuthProviderType.password,
      createdAt: DateTime(2026),
    );
    when(
      () => mockRepo.signInWithEmail(
        email: 'maria@email.com',
        password: 'password123',
      ),
    ).thenAnswer((_) async => Success(user));

    await tester.pumpWidget(wrap(const LoginScreen()));

    // Submete vazio → deve mostrar mensagens de validação
    await tester.tap(find.widgetWithText(ElevatedButton, AppStrings.loginTitle));
    await tester.pump();
    expect(find.text(AppStrings.requiredField), findsNWidgets(2));

    // Preenche e submete
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'maria@email.com');
    await tester.enterText(fields.at(1), 'password123');
    await tester.tap(find.widgetWithText(ElevatedButton, AppStrings.loginTitle));
    await tester.pumpAndSettle();

    verify(
      () => mockRepo.signInWithEmail(
        email: 'maria@email.com',
        password: 'password123',
      ),
    ).called(1);
  });

  testWidgets('RegisterScreen exibe todos os campos e botões sociais', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const RegisterScreen()));

    expect(find.text(AppStrings.fullNameLabel), findsOneWidget);
    expect(find.text(AppStrings.emailLabel), findsOneWidget);
    expect(find.text(AppStrings.passwordLabel), findsOneWidget);
    expect(find.text(AppStrings.continueWithGoogle), findsOneWidget);
    expect(find.text(AppStrings.continueWithApple), findsOneWidget);
  });

  testWidgets('ForgotPasswordScreen valida e-mail e envia instruções', (
    tester,
  ) async {
    when(() => mockRepo.sendPasswordReset('aluno@email.com'))
        .thenAnswer((_) async => const Success(null));

    await tester.pumpWidget(wrap(const ForgotPasswordScreen()));

    await tester.enterText(find.byType(TextFormField), 'aluno@email.com');
    await tester.tap(
      find.widgetWithText(ElevatedButton, AppStrings.sendInstructions),
    );
    await tester.pumpAndSettle();

    verify(() => mockRepo.sendPasswordReset('aluno@email.com')).called(1);
  });
}
