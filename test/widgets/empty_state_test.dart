import 'package:f_fitness/core/theme/app_theme.dart';
import 'package:f_fitness/core/widgets/feedback/empty_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('EmptyState exibe título, mensagem e aciona botão', (
    tester,
  ) async {
    var pressed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: EmptyState(
            icon: CupertinoIcons.list_bullet,
            title: 'Nenhuma ficha',
            message: 'Crie sua primeira ficha de treino.',
            actionLabel: 'Criar ficha',
            onAction: () => pressed = true,
          ),
        ),
      ),
    );

    expect(find.text('Nenhuma ficha'), findsOneWidget);
    expect(find.text('Crie sua primeira ficha de treino.'), findsOneWidget);
    await tester.tap(find.text('Criar ficha'));
    expect(pressed, isTrue);
  });
}
