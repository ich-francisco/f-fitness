import 'package:f_fitness/core/theme/app_theme.dart';
import 'package:f_fitness/core/widgets/buttons/primary_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('PrimaryButton exibe texto e dispara onPressed', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: PrimaryButton(
            label: 'Salvar',
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Salvar'), findsOneWidget);
    await tester.tap(find.text('Salvar'));
    expect(tapped, isTrue);
  });

  testWidgets('PrimaryButton em loading desabilita toque e mostra indicador', (
    tester,
  ) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: PrimaryButton(
            label: 'Salvar',
            isLoading: true,
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    expect(find.text('Salvar'), findsNothing);
    await tester.tap(find.byType(ElevatedButton));
    expect(tapped, isFalse);
  });
}
