import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/ui/goal_create_menu.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widget_test_utils.dart';

void main() {
  Future<GoalCreateChoice?> Function() chosen = () async => null;

  Future<void> open(
    WidgetTester tester, {
    Set<GoalCreateChoice>? offered,
  }) async {
    // A phone's height: on the default 600 the sheet scrolls, and a row
    // brought into view lands under its title, where a tap misses it.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Builder(
          builder: (context) => TextButton(
            onPressed: () {
              final result = showGoalCreateMenu(
                context: context,
                offered: offered ?? GoalCreateChoice.values.toSet(),
                recordAnotherLabel: 'Record another for yesterday',
              );
              chosen = () => result;
            },
            child: const Text('open'),
          ),
        ),
        mediaQueryData: const MediaQueryData(size: Size(390, 844)),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder row(GoalCreateChoice choice) =>
      find.byKey(ValueKey('goal-create-${choice.name}'));

  testWidgets('names what it adds to, logging before reflecting, and leaves '
      'writing to the bar', (tester) async {
    await open(tester);

    expect(find.text('Add to this goal'), findsOneWidget);
    // What was done, then what the goal is made of.
    final tops = [
      for (final choice in GoalCreateChoice.values)
        tester.getTopLeft(row(choice)).dy,
    ];
    expect(tops, [...tops]..sort());
    // Writing has its own button on the goal bar.
    expect(find.text('Write a check-in'), findsNothing);
    for (final title in [
      'Record another for yesterday',
      'Log today',
      'Earlier day',
      'Reflect on today',
      'Add photos',
      'Paste an image',
      'Add next step',
      'Add a promise',
      'Write about this goal',
      'Speak about this goal',
    ]) {
      expect(find.text(title), findsOneWidget);
    }
  });

  for (final choice in GoalCreateChoice.values) {
    testWidgets('tapping ${choice.name} closes the menu with that choice', (
      tester,
    ) async {
      await open(tester);

      await tester.ensureVisible(row(choice));
      await tester.pumpAndSettle();
      await tester.tap(row(choice));
      await tester.pumpAndSettle();

      expect(await chosen(), choice);
      expect(row(choice), findsNothing);
    });
  }

  testWidgets('offers only what the goal can take; dismissed, the '
      'menu chooses nothing', (tester) async {
    await open(tester, offered: {GoalCreateChoice.reflectToday});

    expect(row(GoalCreateChoice.logToday), findsNothing);
    expect(row(GoalCreateChoice.reflectToday), findsOneWidget);

    Navigator.of(tester.element(row(GoalCreateChoice.reflectToday))).pop();
    await tester.pumpAndSettle();
    expect(await chosen(), isNull);
  });
}
