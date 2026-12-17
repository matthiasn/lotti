import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/ui/setup/goal_setup_proposal.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

final _proposal = GoalSetupProposal(
  title: 'Teach the chicks to dive',
  nextStep: 'Take them to the shallow pool',
  nextStepDue: DateTime(2027, 1, 9),
  routine: 'Diving lesson',
  routinePerWeek: 3,
  promiseWhen: 'When the water is rough',
  promiseThen: 'I take them to the sheltered bay',
);

void main() {
  late List<GoalSetupProposal> changes;
  late int accepted;

  setUp(() {
    changes = [];
    accepted = 0;
  });

  Future<void> pumpView(
    WidgetTester tester, {
    GoalSetupProposal? proposal,
    bool saving = false,
    bool saveFailed = false,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        GoalSetupProposalView(
          proposal: proposal ?? _proposal,
          saving: saving,
          saveFailed: saveFailed,
          onAccept: () => accepted++,
          onChanged: changes.add,
        ),
      ),
    );
    await tester.pump();
  }

  Finder part(String name) => find.byKey(ValueKey('goal-setup-part-$name'));

  Finder fieldIn(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(TextField),
  );

  Future<void> open(WidgetTester tester, String name) async {
    await tester.tap(part(name));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the goal, its next step with the day, what is counted '
      'each week and the promise', (tester) async {
    await pumpView(tester);

    expect(find.text('Teach the chicks to dive'), findsOneWidget);
    expect(
      find.text('Take them to the shallow pool · Sat, Jan 9'),
      findsOneWidget,
    );
    expect(find.text('Diving lesson · 3 times a week'), findsOneWidget);
    expect(
      find.text('When the water is rough: I take them to the sheltered bay'),
      findsOneWidget,
    );
    // Each row says what a tap on it changes.
    expect(
      find.bySemanticsLabel('Change Goal: Teach the chicks to dive'),
      findsOneWidget,
    );
  });

  testWidgets('a part the proposal leaves out reads Not set', (tester) async {
    await pumpView(
      tester,
      proposal: const GoalSetupProposal(title: 'Reach the far colony'),
    );

    expect(find.text('Not set'), findsNWidgets(3));
    expect(find.bySemanticsLabel('Change Next step: Not set'), findsOneWidget);
  });

  testWidgets('Yes, start accepts; while it saves nothing can be tapped', (
    tester,
  ) async {
    await pumpView(tester);
    await tester.tap(find.text('Yes, start'));
    expect(accepted, 1);

    await pumpView(tester, saving: true);
    final start = tester.widget<DesignSystemButton>(
      find.byKey(const ValueKey('goal-setup-start')),
    );
    expect(start.onPressed, isNull);
    expect(start.isLoading, isTrue);
    await tester.tap(part('goal'), warnIfMissed: false);
    await tester.pump();
    expect(find.byKey(const ValueKey('goal-setup-part-save')), findsNothing);
  });

  testWidgets('a save that did not land says so, and the button tries '
      'again', (tester) async {
    await pumpView(tester, saveFailed: true);

    expect(find.text('That did not work. Nothing is lost.'), findsOneWidget);
    expect(find.text('Yes, start'), findsNothing);
    await tester.tap(find.text('Try again'));
    expect(accepted, 1);
  });

  testWidgets('after a save that did not land the parts are fixed: none '
      'opens, and nothing invites a change', (tester) async {
    await pumpView(tester);
    expect(find.text('Tap a part to change it.'), findsOneWidget);

    await pumpView(tester, saveFailed: true);
    expect(find.text('Tap a part to change it.'), findsNothing);
    for (final name in ['goal', 'step', 'routine', 'promise']) {
      await tester.tap(part(name), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('goal-setup-part-save')), findsNothing);
      expect(
        find.byKey(const ValueKey('goal-setup-routine-save')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('goal-promise-save')), findsNothing);
      expect(
        tester.getSemantics(part(name)).flagsCollection.isEnabled,
        Tristate.isFalse,
      );
    }
    expect(changes, isEmpty);
  });

  testWidgets('Cancel closes a part unchanged', (tester) async {
    await pumpView(tester);

    await open(tester, 'goal');
    await tester.enterText(fieldIn('goal-setup-part-text'), 'Something else');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('goal-setup-part-save')), findsNothing);

    await open(tester, 'routine');
    await tester.tap(find.byKey(const ValueKey('goal-setup-routine-more')));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('goal-setup-routine-save')), findsNothing);

    expect(changes, isEmpty);
    expect(find.text('Teach the chicks to dive'), findsOneWidget);
  });

  testWidgets('the goal can be reworded, but not emptied', (tester) async {
    await pumpView(tester);
    await open(tester, 'goal');

    await tester.enterText(fieldIn('goal-setup-part-text'), '  ');
    await tester.pump();
    expect(
      tester
          .widget<DesignSystemButton>(
            find.byKey(const ValueKey('goal-setup-part-save')),
          )
          .onPressed,
      isNull,
    );

    await tester.enterText(
      fieldIn('goal-setup-part-text'),
      ' Dive with the chicks ',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('goal-setup-part-save')));
    await tester.pumpAndSettle();

    expect(changes.single.title, 'Dive with the chicks');
    expect(changes.single.nextStep, _proposal.nextStep);
    expect(find.byKey(const ValueKey('goal-setup-part-save')), findsNothing);
  });

  testWidgets('the next step can be changed, which drops its day, or '
      'emptied', (tester) async {
    await pumpView(tester);
    await open(tester, 'step');
    await tester.enterText(fieldIn('goal-setup-part-text'), 'Walk to the bay');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('goal-setup-part-save')));
    await tester.pumpAndSettle();
    expect(changes.single.nextStep, 'Walk to the bay');
    expect(changes.single.nextStepDue, isNull);

    await open(tester, 'step');
    await tester.enterText(fieldIn('goal-setup-part-text'), '');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('goal-setup-part-save')));
    await tester.pumpAndSettle();
    expect(changes.last.nextStep, isEmpty);
  });

  testWidgets('the routine is counted one to seven times a week', (
    tester,
  ) async {
    await pumpView(tester, proposal: _proposal.copyWith(routinePerWeek: 6));
    await open(tester, 'routine');

    expect(find.text('6 times a week'), findsOneWidget);
    final more = find.byKey(const ValueKey('goal-setup-routine-more'));
    await tester.tap(more);
    await tester.pump();
    expect(find.text('7 times a week'), findsOneWidget);
    // Seven is the most a week holds.
    await tester.tap(more, warnIfMissed: false);
    await tester.pump();
    expect(find.text('7 times a week'), findsOneWidget);

    final less = find.byKey(const ValueKey('goal-setup-routine-less'));
    for (var i = 0; i < 8; i++) {
      await tester.tap(less, warnIfMissed: false);
      await tester.pump();
    }
    expect(find.text('Once a week'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('goal-setup-routine-save')));
    await tester.pumpAndSettle();
    expect(changes.single.routine, 'Diving lesson');
    expect(changes.single.routinePerWeek, 1);
  });

  testWidgets('the routine can be taken away', (tester) async {
    await pumpView(tester);
    await open(tester, 'routine');
    await tester.tap(find.byKey(const ValueKey('goal-setup-routine-remove')));
    await tester.pumpAndSettle();

    expect(changes.single.hasRoutine, isFalse);
    expect(changes.single.routinePerWeek, 0);
  });

  testWidgets('a proposal without a routine can be given one, starting at '
      'three times a week, once it has a name', (tester) async {
    await pumpView(
      tester,
      proposal: const GoalSetupProposal(title: 'Reach the far colony'),
    );
    await open(tester, 'routine');

    expect(find.text('3 times a week'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('goal-setup-routine-remove')),
      findsNothing,
    );
    final save = find.byKey(const ValueKey('goal-setup-routine-save'));
    expect(tester.widget<DesignSystemButton>(save).onPressed, isNull);

    await tester.enterText(fieldIn('goal-setup-routine-name'), 'Long swim');
    await tester.pump();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(changes.single.routine, 'Long swim');
    expect(changes.single.routinePerWeek, 3);
    expect(changes.single.hasRoutine, isTrue);
  });

  testWidgets('the promise is changed in its own two fields, or removed', (
    tester,
  ) async {
    await pumpView(tester);
    await open(tester, 'promise');
    await tester.enterText(fieldIn('goal-promise-then'), ' I walk instead ');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('goal-promise-save')));
    await tester.pumpAndSettle();
    expect(changes.single.promiseWhen, 'When the water is rough');
    expect(changes.single.promiseThen, 'I walk instead');

    await open(tester, 'promise');
    await tester.tap(find.byKey(const ValueKey('goal-promise-remove')));
    await tester.pumpAndSettle();
    expect(changes.last.hasPromise, isFalse);
  });

  testWidgets('a proposal without a promise can be given one, and has '
      'nothing to remove', (tester) async {
    await pumpView(
      tester,
      proposal: const GoalSetupProposal(title: 'Reach the far colony'),
    );
    await open(tester, 'promise');

    expect(find.byKey(const ValueKey('goal-promise-remove')), findsNothing);
    await tester.enterText(fieldIn('goal-promise-when'), 'When it storms');
    await tester.enterText(fieldIn('goal-promise-then'), 'I wait a day');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('goal-promise-save')));
    await tester.pumpAndSettle();

    expect(changes.single.hasPromise, isTrue);
    expect(changes.single.promiseWhen, 'When it storms');
  });
}
