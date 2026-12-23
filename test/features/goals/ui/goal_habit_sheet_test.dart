import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/dashboards/ui/pages/measurables/measurables_page.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/state/goal_habit_proposal_providers.dart';
import 'package:lotti/features/goals/ui/goal_habit_sheet.dart';
import 'package:lotti/features/habits/state/habit_editor_providers.dart';
import 'package:lotti/logic/apple_medications.dart';
import 'package:lotti/utils/device_region.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';
import '../helpers/goal_habit_fixtures.dart';

/// A Wednesday; its week began on Monday the 21st.
final _now = DateTime(2026, 12, 23, 10);

const _dive = GoalHabitProposal(title: 'Diving lesson', perWeek: 3);

void main() {
  late List<GoalHabitProposal> saved;
  late List<GoalHabitQuestion> asked;
  late List<GoalHabitMatch> matches;
  late MockAppleMedications medications;

  setUp(() {
    saved = [];
    asked = [];
    matches = [];
    medications = MockAppleMedications();
    when(medications.isSupported).thenAnswer((_) async => false);
  });

  Future<void> open(
    WidgetTester tester,
    GoalHabitProposal habit, {
    List<String> workouts = const [],
  }) => withClock(Clock.fixed(_now), () async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showGoalHabitSheet(
                context,
                habit: habit,
                onSave: saved.add,
              ),
              child: const Text('open'),
            ),
          ),
        ),
        mediaQueryData: const MediaQueryData(size: Size(800, 1400)),
        overrides: <Override>[
          goalHabitMatchesProvider.overrideWith((ref, question) async {
            asked.add(question);
            return matches;
          }),
          firstDayOfWeekIndexProvider.overrideWith((ref) async => 1),
          appleMedicationsProvider.overrideWithValue(medications),
          workoutTypesProvider.overrideWith((ref) async => workouts),
          measurableDataTypesStreamProvider.overrideWith(
            (ref) => Stream.value([measurableWater]),
          ),
        ],
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  });

  Future<void> tap(WidgetTester tester, String key) async {
    final target = find.byKey(ValueKey(key));
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('a habit nobody has is new: its name and count can be changed', (
    tester,
  ) async {
    await open(tester, _dive);
    expect(find.byKey(const ValueKey('goal-habit-matches')), findsNothing);
    expect(asked.single.title, 'Diving lesson');

    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('goal-habit-name')),
        matching: find.byType(TextField),
      ),
      ' Long dive ',
    );
    await tester.pumpAndSettle();
    // The new name is looked up as well.
    expect(asked.last.title, 'Long dive');
    for (var i = 0; i < 5; i++) {
      await tap(tester, 'goal-habit-more');
    }
    // Seven days are all a week has.
    expect(find.text('Every day'), findsOneWidget);
    await tap(tester, 'goal-habit-save');

    expect(saved.single.title, 'Long dive');
    expect(saved.single.perWeek, 7);
    expect(saved.single.habitId, isNull);
    expect(saved.single.days, isEmpty);
  });

  testWidgets('a habit of the same name is taken for the same one, a similar '
      'one is only offered, and the user decides', (tester) async {
    matches = [
      GoalHabitMatch(
        habit: goalTestHabit('same', 'Diving Lesson'),
        sameName: true,
        doneLately: 9,
      ),
      GoalHabitMatch(
        habit: goalTestHabit('other', 'Diving lesson for chicks'),
        sameName: false,
        doneLately: 2,
      ),
    ];
    await open(tester, _dive);
    expect(find.text('Done on 9 of the last 28 days'), findsOneWidget);
    // It has a name already.
    expect(find.byKey(const ValueKey('goal-habit-name')), findsNothing);
    await tap(tester, 'goal-habit-save');
    expect((saved.last.habitId, saved.last.title), ('same', 'Diving Lesson'));

    await open(tester, _dive);
    await tap(tester, 'goal-habit-match-other');
    await tap(tester, 'goal-habit-save');
    expect(saved.last.habitId, 'other');
    expect(saved.last.title, 'Diving lesson for chicks');

    await open(tester, _dive);
    await tap(tester, 'goal-habit-new');
    await tap(tester, 'goal-habit-save');
    expect((saved.last.habitId, saved.last.title), (null, 'Diving lesson'));
  });

  testWidgets('days worked out from what was said are shown with the words, '
      'to add to and take from', (tester) async {
    await open(
      tester,
      GoalHabitProposal(
        title: 'Diving lesson',
        perWeek: 3,
        days: [DateTime(2026, 12, 19), DateTime(2026, 12, 20)],
        daysSaid: 'all weekend',
      ),
    );
    expect(
      find.text('Worked out from “all weekend”. Please check.'),
      findsOneWidget,
    );
    // Nothing after today can be ticked.
    expect(
      find.byKey(const ValueKey('goal-habit-day-2026-12-24')),
      findsNothing,
    );
    await tap(tester, 'goal-habit-day-2026-12-20');
    await tap(tester, 'goal-habit-day-2026-12-22');
    await tap(tester, 'goal-habit-save');

    expect(saved.single.days, [DateTime(2026, 12, 19), DateTime(2026, 12, 22)]);
    expect(saved.single.daysSaid, 'all weekend');
  });

  testWidgets('without days the grid is opened on request, and goes further '
      'back two weeks at a time', (tester) async {
    await open(tester, _dive);
    expect(
      find.byKey(const ValueKey('goal-habit-day-2026-12-22')),
      findsNothing,
    );
    await tap(tester, 'goal-habit-days');
    // Two weeks, from the start of the week they begin in.
    expect(find.text('Dec 7 – Dec 23'), findsOneWidget);
    await tap(tester, 'goal-habit-days-earlier');
    expect(find.text('Nov 23 – Dec 23'), findsOneWidget);
    await tap(tester, 'goal-habit-day-2026-11-24');
    await tap(tester, 'goal-habit-save');
    expect(saved.single.days, [DateTime(2026, 11, 24)]);
  });

  testWidgets('a proposal without a count leaves it alone', (tester) async {
    await open(tester, const GoalHabitProposal(title: 'Diving lesson'));
    expect(find.byKey(const ValueKey('goal-habit-more')), findsNothing);
    await tap(tester, 'goal-habit-save');
    expect(saved.single.perWeek, 0);
  });

  testWidgets('a measurable picked here checks the habit off, by its name', (
    tester,
  ) async {
    await open(tester, _dive);
    expect(find.text("I'll tick it myself"), findsOneWidget);
    await tap(tester, 'goal-habit-signals');
    await tap(
      tester,
      'habit-signal-option-measurable-${measurableWater.id}',
    );
    await tap(tester, 'habit-signal-picker-done');
    await tap(tester, 'goal-habit-save');

    expect(
      saved.single.checkedBy,
      AutoCompleteRule.measurable(
        dataTypeId: measurableWater.id,
        title: measurableWater.displayName,
      ),
    );
  });

  testWidgets('medicines are offered only where the device can share them', (
    tester,
  ) async {
    await open(tester, _dive);
    expect(find.byKey(const ValueKey('goal-habit-medications')), findsNothing);
    await tap(tester, 'goal-habit-save');

    when(medications.isSupported).thenAnswer((_) async => true);
    when(medications.shared).thenAnswer(
      (_) async => const [
        AppleMedication(id: 'a', name: 'Krill oil', dose: 2),
        AppleMedication(id: 'b', name: 'Vitamin D'),
      ],
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await open(tester, _dive);
    await tap(tester, 'goal-habit-medications');
    await tap(tester, 'medication-a');
    await tap(tester, 'medication-b');
    await tap(tester, 'medication-save');
    expect(find.text('Krill oil 2, Vitamin D 1'), findsOneWidget);
    await tap(tester, 'goal-habit-save');

    expect(saved.last.isMedicine, isTrue);
    // All of them, each at its usual dose.
    expect(
      saved.last.checkedBy,
      const AutoCompleteRule.and(
        rules: [
          AutoCompleteRule.health(
            dataType: 'Medication.a',
            minimum: 2,
            title: 'Krill oil',
          ),
          AutoCompleteRule.health(
            dataType: 'Medication.b',
            minimum: 1,
            title: 'Vitamin D',
          ),
        ],
      ),
    );
  });

  testWidgets('what is added to a habit the user has joins what checks it off '
      'already, and stays off another one', (tester) async {
    const krill = AutoCompleteRule.health(
      dataType: 'Medication.a',
      minimum: 2,
      title: 'Krill oil',
    );
    const kelp = AutoCompleteRule.health(
      dataType: 'Medication.b',
      minimum: 1,
      title: 'Kelp',
    );
    matches = [
      GoalHabitMatch(
        habit: goalTestHabit(
          'same',
          'Diving Lesson',
          autoCompleteRule: const AutoCompleteRule.and(rules: [krill, kelp]),
        ),
        sameName: true,
      ),
      GoalHabitMatch(
        habit: goalTestHabit('other', 'Diving lesson for chicks'),
        sameName: false,
      ),
    ];
    Future<void> addWater() async {
      await tap(tester, 'goal-habit-signals');
      await tap(
        tester,
        'habit-signal-option-measurable-${measurableWater.id}',
      );
      await tap(tester, 'habit-signal-picker-done');
    }

    // Untouched, the habit's own rule is not even named.
    await open(tester, _dive);
    expect(find.text('Krill oil 2, Kelp 1'), findsOneWidget);
    await tap(tester, 'goal-habit-save');
    expect(saved.last.checkedBy, isNull);

    await open(tester, _dive);
    await addWater();
    await tap(tester, 'goal-habit-save');
    // Every one of them, the medicines included.
    expect(
      saved.last.checkedBy,
      AutoCompleteRule.and(
        rules: [
          AutoCompleteRule.measurable(
            dataTypeId: measurableWater.id,
            title: measurableWater.displayName,
          ),
          krill,
          kelp,
        ],
      ),
    );

    await open(tester, _dive);
    await addWater();
    await tap(tester, 'goal-habit-match-other');
    await tap(tester, 'goal-habit-save');
    expect((saved.last.habitId, saved.last.checkedBy), ('other', null));
  });

  testWidgets('what the proposal checks it off by is shown and can be added '
      'to, each by its name', (tester) async {
    const lesson = AutoCompleteRule.measurable(
      dataTypeId: 'lesson',
      minimum: 1,
      title: 'Lessons',
    );
    await open(
      tester,
      const GoalHabitProposal(
        title: 'Diving lesson',
        perWeek: 3,
        checkedBy: lesson,
      ),
      workouts: ['swimming'],
    );
    expect(find.text('Lessons'), findsOneWidget);

    await tap(tester, 'goal-habit-signals');
    for (final option in ['health-cumulative_step_count', 'workout-swimming']) {
      final row = find.byKey(ValueKey('habit-signal-option-$option'));
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pump();
    }
    await tap(tester, 'habit-signal-picker-done');
    expect(find.text('Lessons, Steps, swimming'), findsOneWidget);
  });

  testWidgets('a habit can be marked as a medicine by hand', (tester) async {
    await open(tester, _dive);
    await tap(tester, 'goal-habit-medicine');
    await tap(tester, 'goal-habit-save');
    expect(saved.single.isMedicine, isTrue);
  });
}
