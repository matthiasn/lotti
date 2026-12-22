import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/ui/setup/goal_setup_proposal.dart';
import 'package:lotti/l10n/app_localizations_de.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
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
      find.bySemanticsLabel(
        'Change Goal · You said: Teach the chicks to dive',
      ),
      findsOneWidget,
    );
  });

  test('a measurement in words: written, said aloud, in another language '
      'and without a number', () {
    final en = AppLocalizationsEn();
    const pressure = GoalSetupMeasurement(
      measure: GoalSetupMeasure.bloodPressure,
      target: 135,
      lowerTarget: 85,
    );
    expect(
      goalSetupMeasurementText(en, pressure),
      'Blood pressure: at most 135/85',
    );
    expect(
      goalSetupMeasurementText(en, pressure, spoken: true),
      'Blood pressure: at most 135 over 85',
    );
    expect(
      goalSetupMeasurementText(
        en,
        const GoalSetupMeasurement(
          measure: GoalSetupMeasure.bloodPressure,
          target: 135,
        ),
        spoken: true,
      ),
      'Blood pressure: at most 135',
    );
    expect(
      goalSetupMeasurementText(
        AppLocalizationsDe(),
        const GoalSetupMeasurement(
          measure: GoalSetupMeasure.weight,
          target: 74.8,
        ),
      ),
      'Gewicht: höchstens 74,8 kg',
    );
    expect(
      goalSetupMeasurementText(
        en,
        const GoalSetupMeasurement(
          measure: GoalSetupMeasure.steps,
          target: 8000,
          direction: GoalDirection.atLeast,
        ),
      ),
      'Steps per day: at least 8,000',
    );
    expect(
      goalSetupMeasurementText(
        en,
        const GoalSetupMeasurement(measure: GoalSetupMeasure.weight),
      ),
      'Weight: no target yet',
    );
  });

  testWidgets("each row says whose words it is; an empty one is nobody's", (
    tester,
  ) async {
    await pumpView(
      tester,
      proposal: const GoalSetupProposal(
        title: 'Teach the chicks to dive',
        routine: 'Diving lesson',
        routinePerWeek: 3,
        suggested: {GoalSetupPart.routine, GoalSetupPart.promise},
      ),
    );

    expect(find.text('Goal · You said'), findsOneWidget);
    expect(find.text('Each week · My suggestion'), findsOneWidget);
    expect(find.text('Next step'), findsOneWidget);
    expect(find.text('Your promise'), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-setup-not-included')), findsNothing);
    expect(find.byKey(const ValueKey('goal-setup-medicine')), findsNothing);
  });

  testWidgets('what is not in it is listed, with what happens to it', (
    tester,
  ) async {
    await pumpView(
      tester,
      proposal: const GoalSetupProposal(
        title: 'Teach the chicks to dive',
        notIncluded: ['Walk more', 'by summer'],
      ),
    );

    expect(find.text('Not included yet'), findsOneWidget);
    expect(find.text('Walk more'), findsOneWidget);
    expect(find.text('by summer'), findsOneWidget);
    expect(
      find.text('I will remember this, but nothing counts it yet.'),
      findsOneWidget,
    );
  });

  testWidgets('a change of medicine shows the caution above the button, '
      'announced, and does not claim to remember the change', (tester) async {
    await pumpView(
      tester,
      proposal: const GoalSetupProposal(
        title: 'Teach the chicks to dive',
        notIncluded: ['Halve the dose from tomorrow'],
        changesMedicine: true,
      ),
    );

    final caution = find.textContaining('ask your doctor or pharmacist');
    expect(caution, findsOneWidget);
    expect(
      tester.getBottomLeft(caution).dy,
      lessThan(tester.getTopLeft(find.text('Yes, start')).dy),
    );
    expect(
      tester
          .getSemantics(caution)
          .getSemanticsData()
          .flagsCollection
          .isLiveRegion,
      isTrue,
    );
    expect(find.text('Halve the dose from tomorrow'), findsOneWidget);
    expect(find.textContaining('I will remember this'), findsNothing);
  });

  group('the target of what is watched', () {
    const pressure = GoalSetupMeasurement(
      measure: GoalSetupMeasure.bloodPressure,
      target: 135,
      lowerTarget: 85,
    );
    const steps = GoalSetupMeasurement(
      measure: GoalSetupMeasure.steps,
      direction: GoalDirection.atLeast,
    );
    const watching = GoalSetupProposal(
      title: 'Teach the chicks to dive',
      measurements: [pressure, steps],
    );

    Future<void> openWatch(WidgetTester tester, GoalSetupMeasure measure) =>
        open(tester, 'watch-${measure.name}');

    bool canSave(WidgetTester tester) =>
        tester
            .widget<DesignSystemButton>(
              find.byKey(const ValueKey('goal-setup-target-save')),
            )
            .onPressed !=
        null;

    testWidgets('is changed in its sheet, the others untouched', (
      tester,
    ) async {
      await pumpView(tester, proposal: watching);
      expect(find.text('What we watch · You said'), findsNWidgets(2));
      await openWatch(tester, GoalSetupMeasure.bloodPressure);

      await tester.enterText(fieldIn('goal-setup-target'), '130');
      await tester.enterText(fieldIn('goal-setup-target-lower'), '80');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('goal-setup-target-save')));
      await tester.pumpAndSettle();

      final [first, second] = changes.single.measurements;
      expect((first.target, first.lowerTarget), (130, 80));
      expect(first.direction, GoalDirection.atMost);
      expect(second, same(steps));
    });

    testWidgets('waits for numbers that make sense', (tester) async {
      await pumpView(tester, proposal: watching);
      await openWatch(tester, GoalSetupMeasure.bloodPressure);

      for (final (upper, lower, ok) in [
        ('135', '85', true),
        ('135', '', true),
        ('', '85', false),
        ('135', '140', false),
        ('135', 'low', false),
        ('-3', '', false),
      ]) {
        await tester.enterText(fieldIn('goal-setup-target'), upper);
        await tester.enterText(fieldIn('goal-setup-target-lower'), lower);
        await tester.pump();
        expect(canSave(tester), ok, reason: '$upper/$lower');
      }
    });

    testWidgets('is filled in where none was said', (tester) async {
      await pumpView(tester, proposal: watching);
      await openWatch(tester, GoalSetupMeasure.steps);
      expect(canSave(tester), isFalse);
      expect(
        find.byKey(const ValueKey('goal-setup-target-lower')),
        findsNothing,
      );

      await tester.enterText(fieldIn('goal-setup-target'), '8,000');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('goal-setup-target-save')));
      await tester.pumpAndSettle();

      final changed = changes.single.measurements.last;
      expect(changed.target, 8000);
      expect(changed.direction, GoalDirection.atLeast);
    });

    testWidgets('is taken away, or left as it was', (tester) async {
      await pumpView(
        tester,
        proposal: const GoalSetupProposal(
          title: 'Teach the chicks to dive',
          measurements: [
            GoalSetupMeasurement(
              measure: GoalSetupMeasure.weight,
              target: 5,
            ),
          ],
        ),
      );
      await openWatch(tester, GoalSetupMeasure.weight);
      expect(find.text('Target in kilograms'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);

      await openWatch(tester, GoalSetupMeasure.weight);
      await tester.tap(find.byKey(const ValueKey('goal-setup-target-remove')));
      await tester.pumpAndSettle();
      expect(changes.single.measurements, isEmpty);
    });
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
