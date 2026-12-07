import 'package:f_fitness/core/theme/app_theme.dart';
import 'package:f_fitness/core/widgets/navigation/liquid_nav_bar.dart';
import 'package:f_fitness/core/widgets/navigation/liquid_nav_item.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const items = [
    LiquidNavItemData(
      label: 'Início',
      icon: CupertinoIcons.house,
      activeIcon: CupertinoIcons.house_fill,
    ),
    LiquidNavItemData(
      label: 'Fichas',
      icon: CupertinoIcons.list_bullet,
      activeIcon: CupertinoIcons.list_bullet,
    ),
    LiquidNavItemData(
      label: 'Treinar',
      icon: CupertinoIcons.flame,
      activeIcon: CupertinoIcons.flame_fill,
    ),
    LiquidNavItemData(
      label: 'Resumo',
      icon: CupertinoIcons.calendar,
      activeIcon: CupertinoIcons.calendar_today,
    ),
    LiquidNavItemData(
      label: 'Perfil',
      icon: CupertinoIcons.person,
      activeIcon: CupertinoIcons.person_fill,
    ),
  ];

  testWidgets('LiquidNavBar troca de aba ao tocar no item', (tester) async {
    int selected = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          bottomNavigationBar: StatefulBuilder(
            builder: (context, setState) {
              return LiquidNavBar(
                items: items,
                currentIndex: selected,
                onTap: (index) => setState(() => selected = index),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Treinar'));
    await tester.pumpAndSettle();

    expect(selected, 2);
  });

  testWidgets(
    'LiquidNavBar só troca de aba quando solta a gota após arrastar',
    (tester) async {
      int selected = 0;
      final calls = <int>[];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            bottomNavigationBar: StatefulBuilder(
              builder: (context, setState) {
                return LiquidNavBar(
                  items: items,
                  currentIndex: selected,
                  onTap: (index) {
                    calls.add(index);
                    setState(() => selected = index);
                  },
                );
              },
            ),
          ),
        ),
      );

      final start = tester.getCenter(find.text('Início'));
      final end = tester.getCenter(find.text('Resumo'));

      final gesture = await tester.startGesture(start);
      await gesture.moveTo(Offset((start.dx + end.dx) / 2, start.dy));
      await tester.pump();
      // Durante o arraste, ainda não deve ter trocado de aba.
      expect(calls, isEmpty);

      await gesture.moveTo(end);
      await tester.pump();
      expect(calls, isEmpty);

      // Ao soltar, troca para a aba escolhida.
      await gesture.up();
      await tester.pumpAndSettle();

      expect(calls, [3]);
      expect(selected, 3);
    },
  );
}
