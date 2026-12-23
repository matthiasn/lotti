import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/goal_earlier_days_sheet.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';
import '../../habits/test_utils.dart';

void main() {
  // A Monday: the calendar week holds no earlier day, the sheet still does.
  final now = DateTime(2027, 3, 8, 9);
  final today = DateTime.utc(2027, 3, 8);
  final yesterday = DateTime.utc(2027, 3, 7);
  final flossing = habitFlossing.id;
  late MockGoalHabitCompletionService service;

  setUpAll(registerAllFallbackValues);
  setUp(() => service = MockGoalHabitCompletionService());

  GoalProgressView progress(
    Map<DateTime, HabitCompletionType> outcomes, {
    bool isMedicine = false,
  }) => GoalProgressView(
    today: today,
    habits: [
      GoalHabitProgressView(
        habitId: flossing,
        name: 'Flossing',
        isMedicine: isMedicine,
        targetCount: 5,
        days: [
          for (var back = 6; back >= 0; back--)
            GoalProgressDay(
              day: today.subtract(Duration(days: back)),
              value: 0,
              habitCompletionType:
                  outcomes[today.subtract(Duration(days: back))],
            ),
        ],
        successfulWeeks: null,
      ),
    ],
  );

  Finder row(DateTime day) => find.byKey(
    ValueKey(
      'goal-earlier-day-$flossing-'
      '${day.toIso8601String().substring(0, 10)}',
    ),
  );
  Finder buttonIn(DateTime day, String label) => find.descendant(
    of: row(day),
    matching: find.widgetWithText(DesignSystemButton, label),
  );

  /// Pumps the sheet over [outcomes]; the returned setter is the progress
  /// read again after a write.
  Future<void Function(Map<DateTime, HabitCompletionType>)> pumpSheet(
    WidgetTester tester, {
    Map<DateTime, HabitCompletionType> outcomes = const {},
    HabitDefinition? definition,
    bool isMedicine = false,
  }) async {
    var shown = outcomes;
    final overrides = <Override>[
      goalHabitCompletionServiceProvider.overrideWithValue(service),
      habitsControllerProvider.overrideWith(
        () => FakeHabitsController(
          HabitsState.initial().copyWith(
            habitDefinitions: [definition ?? habitFlossing],
          ),
        ),
      ),
      habitsNowProvider.overrideWithValue(() => now),
      goalAgentProgressViewForSpanProvider(
        goalHomeProgressRequest('goal-1'),
      ).overrideWith(
        (ref) async => progress(shown, isMedicine: isMedicine),
      ),
    ];
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        const GoalEarlierDaysSheet(agentId: 'goal-1'),
        overrides: overrides,
      ),
    );
    await tester.pump();
    return (Map<DateTime, HabitCompletionType> next) => shown = next;
  }

  testWidgets('lists the three days before today by their full date, newest '
      'first, and never today', (tester) async {
    await pumpSheet(tester);

    final dates = [
      'Sunday, March 7',
      'Saturday, March 6',
      'Friday, March 5',
    ];
    for (final date in dates) {
      expect(find.text(date), findsOneWidget);
    }
    expect(
      tester.getTopLeft(find.text(dates[0])).dy,
      lessThan(tester.getTopLeft(find.text(dates[1])).dy),
    );
    expect(
      tester.getTopLeft(find.text(dates[1])).dy,
      lessThan(tester.getTopLeft(find.text(dates[2])).dy),
    );
    expect(find.text('Monday, March 8'), findsNothing);
    expect(find.text('Thursday, March 4'), findsNothing);
    expect(
      find.widgetWithText(DesignSystemButton, 'Mark done'),
      findsNWidgets(3),
    );
  });

  testWidgets('Mark done records that day, not today, and the row turns into '
      'its check with Undo', (tester) async {
    when(
      () => service.markDoneIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) async => GoalHabitWriteResult.saved);
    final setOutcomes = await pumpSheet(tester);

    setOutcomes({yesterday: HabitCompletionType.success});
    await tester.tap(buttonIn(yesterday, 'Mark done'));
    await tester.pump();
    await tester.pump();

    final day =
        verify(
              () => service.markDoneIfOpen(
                agentId: 'goal-1',
                habitId: flossing,
                day: captureAny(named: 'day'),
              ),
            ).captured.single
            as DateTime;
    expect((day.year, day.month, day.day), (2027, 3, 7));
    expect(buttonIn(yesterday, 'Mark done'), findsNothing);
    expect(buttonIn(yesterday, 'Undo'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Marked done for Sunday, March 7'),
      findsOneWidget,
    );
    // The other days are untouched.
    expect(
      find.widgetWithText(DesignSystemButton, 'Mark done'),
      findsNWidgets(2),
    );
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Undo takes back only the day this sheet marked', (
    tester,
  ) async {
    when(
      () => service.markDoneIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) async => GoalHabitWriteResult.saved);
    when(
      () => service.record(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
        outcome: any(named: 'outcome'),
      ),
    ).thenAnswer((_) async => true);
    final friday = DateTime.utc(2027, 3, 5);
    final setOutcomes = await pumpSheet(
      tester,
      outcomes: {friday: HabitCompletionType.success},
    );

    // A day that was done before the sheet opened offers no Undo here.
    expect(buttonIn(friday, 'Undo'), findsNothing);
    expect(buttonIn(friday, 'Mark done'), findsNothing);

    setOutcomes({
      friday: HabitCompletionType.success,
      yesterday: HabitCompletionType.success,
    });
    await tester.tap(buttonIn(yesterday, 'Mark done'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    setOutcomes({friday: HabitCompletionType.success});
    await tester.tap(buttonIn(yesterday, 'Undo'));
    await tester.pump();
    await tester.pump();

    final cleared =
        verify(
              () => service.record(
                agentId: 'goal-1',
                habitId: flossing,
                day: captureAny(named: 'day'),
                outcome: HabitCompletionType.open,
              ),
            ).captured.single
            as DateTime;
    expect((cleared.year, cleared.month, cleared.day), (2027, 3, 7));
    expect(buttonIn(yesterday, 'Mark done'), findsOneWidget);
    expect(buttonIn(yesterday, 'Undo'), findsNothing);
  });

  testWidgets('a day with another outcome says so and offers no write', (
    tester,
  ) async {
    await pumpSheet(
      tester,
      outcomes: {
        yesterday: HabitCompletionType.skip,
        DateTime.utc(2027, 3, 6): HabitCompletionType.fail,
      },
    );

    expect(
      find.descendant(of: row(yesterday), matching: find.text('Skip')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: row(DateTime.utc(2027, 3, 6)),
        matching: find.text('Missed'),
      ),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(DesignSystemButton, 'Mark done'),
      findsOneWidget,
    );
  });

  testWidgets('a medicine is taken or skipped, on an earlier day too', (
    tester,
  ) async {
    await pumpSheet(
      tester,
      isMedicine: true,
      outcomes: {
        today.subtract(const Duration(days: 1)): HabitCompletionType.skip,
      },
    );

    expect(find.text('Skipped'), findsOneWidget);
    expect(find.widgetWithText(DesignSystemButton, 'Taken'), findsNWidgets(2));
    expect(find.text('Mark done'), findsNothing);
  });

  testWidgets('a day the service kept as it was leaves the row open and '
      'claims nothing', (tester) async {
    when(
      () => service.markDoneIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) async => GoalHabitWriteResult.failed);
    await pumpSheet(tester);

    await tester.tap(buttonIn(yesterday, 'Mark done'));
    await tester.pump();
    await tester.pump();

    expect(buttonIn(yesterday, 'Mark done'), findsOneWidget);
    expect(buttonIn(yesterday, 'Undo'), findsNothing);
    // The failure is said, not swallowed.
    expect(find.textContaining('try again'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a day before the habit began cannot be marked', (tester) async {
    await pumpSheet(
      tester,
      definition: habitFlossing.copyWith(activeFrom: DateTime(2027, 3, 7)),
    );

    DesignSystemButton mark(DateTime day) =>
        tester.widget<DesignSystemButton>(buttonIn(day, 'Mark done'));
    expect(mark(yesterday).onPressed, isNotNull);
    expect(mark(DateTime.utc(2027, 3, 6)).onPressed, isNull);
    expect(mark(DateTime.utc(2027, 3, 5)).onPressed, isNull);
  });

  test('goalEarlierDays are the three days before today, newest first', () {
    expect(goalEarlierDays(now), [
      DateTime(2027, 3, 7),
      DateTime(2027, 3, 6),
      DateTime(2027, 3, 5),
    ]);
  });
}
