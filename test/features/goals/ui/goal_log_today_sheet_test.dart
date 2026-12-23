import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/habit_completion_record.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/goal_log_today_sheet.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../habits/test_utils.dart';
import '../helpers/goal_task_fixtures.dart';

void main() {
  final today = DateTime.utc(2026, 8, 13);
  late FakeHabitsController habits;
  late MockGoalHabitCompletionService completionService;

  setUpAll(registerAllFallbackValues);

  setUp(() {
    habits = FakeHabitsController(HabitsState.initial());
    completionService = MockGoalHabitCompletionService();
  });

  GoalProgressView progress({
    int measureValueToday = 0,
    bool isMedicine = false,
  }) => GoalProgressView(
    today: today,
    habits: [
      GoalHabitProgressView(
        habitId: 'measure',
        name: 'Measure Blood Pressure',
        targetCount: 5,
        isMedicine: isMedicine,
        days: [
          for (var offset = 6; offset >= 0; offset--)
            GoalProgressDay(
              day: today.subtract(Duration(days: offset)),
              value: offset == 0 ? measureValueToday : 0,
            ),
        ],
        successfulWeeks: 0,
      ),
      GoalHabitProgressView(
        habitId: 'meds',
        name: 'BP meds',
        targetCount: 7,
        days: [
          for (var offset = 6; offset >= 0; offset--)
            GoalProgressDay(
              day: today.subtract(Duration(days: offset)),
              value: 1,
            ),
        ],
        successfulWeeks: 1,
      ),
    ],
    metrics: [
      GoalMetricProgressView(
        name: 'Systolic blood pressure',
        target: 125,
        days: [GoalProgressDay(day: today, value: 129)],
      ),
    ],
  );

  Future<void> pumpSheet(
    WidgetTester tester, {
    int measureValueToday = 0,
    bool isMedicine = false,
    GoalRowWrite? onWrite,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: GoalLogTodaySheet(
            agentId: 'goal-1',
            progress: progress(
              measureValueToday: measureValueToday,
              isMedicine: isMedicine,
            ),
            onWrite: onWrite,
          ),
        ),
        overrides: [
          habitsControllerProvider.overrideWith(() => habits),
          goalHabitCompletionServiceProvider.overrideWithValue(
            completionService,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists every dimension with the date: one-tap Mark done for '
      'blank habits, a done check for completed ones, read-only data rows', (
    tester,
  ) async {
    await pumpSheet(tester);

    expect(find.text('Log today'), findsOneWidget);
    expect(find.text('Thursday, August 13'), findsOneWidget);
    // Each says which habit it is: a screen reader that jumps from button to
    // button hears nothing else.
    expect(
      find.bySemanticsLabel('Mark done: Measure Blood Pressure'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp(r'.+: BP meds$')), findsOneWidget);
    // The blank habit gets the button, the completed one the check.
    expect(
      find.byKey(const ValueKey('goal-log-today-mark-measure')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('goal-log-today-done-meds')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('goal-log-today-mark-meds')),
      findsNothing,
    );
    // Data dimensions never pretend to be typeable here.
    expect(find.text('Systolic blood pressure'), findsOneWidget);
    expect(find.text('Updates from its linked source'), findsOneWidget);
  });

  testWidgets('Mark done records a success for TODAY through the shared '
      'completion path and flips the row to done', (tester) async {
    when(
      () => completionService.markDoneIfOpen(
        agentId: 'goal-1',
        habitId: 'measure',
        day: today,
      ),
    ).thenAnswer((_) async => GoalHabitWriteResult.saved);
    await pumpSheet(tester);

    await withClock(Clock.fixed(DateTime.utc(2026, 8, 13, 14)), () async {
      await tester.tap(
        find.byKey(const ValueKey('goal-log-today-mark-measure')),
      );
      await tester.pumpAndSettle();
    });

    verify(
      () => completionService.markDoneIfOpen(
        agentId: 'goal-1',
        habitId: 'measure',
        day: today,
      ),
    ).called(1);
    expect(
      find.byKey(const ValueKey('goal-log-today-done-measure')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('goal-log-today-mark-measure')),
      findsNothing,
    );
  });

  testWidgets(
    'a synced skip retires the action without claiming success or asking to retry',
    (tester) async {
      when(
        () => completionService.markDoneIfOpen(
          agentId: 'goal-1',
          habitId: 'measure',
          day: today,
        ),
      ).thenAnswer((_) async => GoalHabitWriteResult.alreadyRecorded);
      await pumpSheet(tester);
      final action = find.byKey(const ValueKey('goal-log-today-mark-measure'));
      await withClock(Clock.fixed(today), () async {
        await tester.tap(action);
        await tester.pumpAndSettle();
      });
      expect(find.textContaining('try again'), findsNothing);
      expect(action, findsNothing);
      expect(
        find.byKey(const ValueKey('goal-log-today-done-measure')),
        findsNothing,
      );
      expect(find.text('Recorded today'), findsOneWidget);
    },
  );

  testWidgets('a later clear reopens a synced skip in the same detail sheet', (
    tester,
  ) async {
    when(
      () => completionService.markDoneIfOpen(
        agentId: 'goal-1',
        habitId: 'measure',
        day: today,
      ),
    ).thenAnswer((_) async => GoalHabitWriteResult.alreadyRecorded);
    await pumpSheet(tester);
    final action = find.byKey(const ValueKey('goal-log-today-mark-measure'));
    await withClock(Clock.fixed(today), () async {
      await tester.tap(action);
      await tester.pumpAndSettle();
    });
    // The detail page keeps the habits controller mounted behind the sheet.
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(GoalLogTodaySheet)),
      listen: false,
    );
    final subscription = scope.listen(habitsControllerProvider, (_, _) {});
    addTearDown(subscription.close);
    Future<void> sync(HabitCompletionType? type) async {
      habits.emit(
        HabitsState.initial().copyWith(
          habitCompletions: [
            HabitCompletionRecord(
              habitId: 'measure',
              dateFrom: today,
              completionType: type,
              writtenAt: today.add(Duration(hours: type == null ? 11 : 10)),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    await sync(HabitCompletionType.skip);
    expect(action, findsNothing);
    expect(find.text('Recorded today'), findsOneWidget);
    await sync(null);
    expect(action, findsOneWidget);
    expect(find.text('Recorded today'), findsNothing);
    await sync(HabitCompletionType.success);
    expect(action, findsNothing);
    expect(
      find.byKey(const ValueKey('goal-log-today-done-measure')),
      findsOneWidget,
    );
  });

  testWidgets('a failed save keeps the button and reports the failure', (
    tester,
  ) async {
    when(
      () => completionService.markDoneIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) async => GoalHabitWriteResult.failed);
    await pumpSheet(tester);

    await tester.tap(
      find.byKey(const ValueKey('goal-log-today-mark-measure')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('goal-log-today-mark-measure')),
      findsOneWidget,
    );
    expect(find.text("That didn't save — please try again."), findsOneWidget);
  });

  testWidgets('a sheet held open across midnight writes the NEW day, never '
      'the stale constructor snapshot', (tester) async {
    final afterMidnight = DateTime.utc(2026, 8, 14, 0, 30);
    when(
      () => completionService.markDoneIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) async => GoalHabitWriteResult.saved);
    await pumpSheet(tester);

    await withClock(Clock.fixed(afterMidnight), () async {
      await tester.tap(
        find.byKey(const ValueKey('goal-log-today-mark-measure')),
      );
      await tester.pumpAndSettle();
    });

    verify(
      () => completionService.markDoneIfOpen(
        agentId: 'goal-1',
        habitId: 'measure',
        day: DateTime.utc(2026, 8, 14),
      ),
    ).called(1);
  });

  testWidgets('a composite goal with many dimensions scrolls — later rows '
      'and their actions stay reachable', (tester) async {
    tester.view.physicalSize = const Size(390, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final manyHabits = GoalProgressView(
      today: today,
      habits: [
        for (var i = 0; i < 20; i++)
          GoalHabitProgressView(
            habitId: 'habit-$i',
            name: 'Habit $i',
            targetCount: 3,
            days: [
              for (var offset = 6; offset >= 0; offset--)
                GoalProgressDay(
                  day: today.subtract(Duration(days: offset)),
                  value: 0,
                ),
            ],
            successfulWeeks: 0,
          ),
      ],
    );
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: GoalLogTodaySheet(agentId: 'goal-1', progress: manyHabits),
        ),
        overrides: [
          habitsControllerProvider.overrideWith(() => habits),
          goalHabitCompletionServiceProvider.overrideWithValue(
            completionService,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // SingleChildScrollView children are always built, so reachability is
    // a geometry claim: the last action starts below the fold and scrolling
    // brings it into the viewport.
    const lastRow = ValueKey('goal-log-today-mark-habit-19');
    expect(tester.getRect(find.byKey(lastRow)).bottom, greaterThan(500));
    await tester.scrollUntilVisible(
      find.byKey(lastRow),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester.getRect(find.byKey(lastRow)).bottom,
      lessThanOrEqualTo(500),
    );
  });

  testWidgets('the sheet closes itself when the local day rolls over — a '
      'stale snapshot must not keep offering yesterday', (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (context) => GoalLogTodaySheet(
                    agentId: 'goal-1',
                    progress: progress(),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        overrides: [
          habitsControllerProvider.overrideWith(() => habits),
          goalHabitCompletionServiceProvider.overrideWithValue(
            completionService,
          ),
        ],
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(GoalLogTodaySheet), findsOneWidget);

    // Cross the midnight boundary in fake-async time: the sheet pops.
    await tester.pump(const Duration(hours: 25));
    await tester.pumpAndSettle();
    expect(find.byType(GoalLogTodaySheet), findsNothing);
  });

  testWidgets('a medicine is recorded as taken', (tester) async {
    await pumpSheet(tester, isMedicine: true);
    expect(
      find.bySemanticsLabel('Taken: Measure Blood Pressure'),
      findsOneWidget,
    );
    expect(find.text('Mark done'), findsNothing);

    await pumpSheet(tester, isMedicine: true, measureValueToday: 1);
    expect(
      find.bySemanticsLabel('Taken: Measure Blood Pressure'),
      findsOneWidget,
    );
    expect(find.widgetWithText(DesignSystemButton, 'Taken'), findsNothing);
  });

  testWidgets('a habit already completed today opens as done', (tester) async {
    await pumpSheet(tester, measureValueToday: 1);

    expect(
      find.byKey(const ValueKey('goal-log-today-done-measure')),
      findsOneWidget,
    );
    verifyNever(
      () => completionService.markDoneIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    );
  });

  testWidgets('a page that follows the writes runs each one, and the sheet '
      'still writes and flips its own row', (tester) async {
    when(
      () => completionService.markDoneIfOpen(
        agentId: 'goal-1',
        habitId: 'measure',
        day: today,
      ),
    ).thenAnswer((_) async => GoalHabitWriteResult.saved);
    final handed = <bool>[];
    await pumpSheet(
      tester,
      onWrite: (write, {required completes}) {
        handed.add(completes);
        return write();
      },
    );

    await withClock(Clock.fixed(DateTime.utc(2026, 8, 13, 14)), () async {
      await tester.tap(
        find.byKey(const ValueKey('goal-log-today-mark-measure')),
      );
      await tester.pumpAndSettle();
    });

    expect(handed, [true]);
    verify(
      () => completionService.markDoneIfOpen(
        agentId: 'goal-1',
        habitId: 'measure',
        day: today,
      ),
    ).called(1);
    expect(
      find.byKey(const ValueKey('goal-log-today-done-measure')),
      findsOneWidget,
    );
  });

  group('writes beside the sheet', () {
    late MockJournalRepository journal;

    setUp(() => journal = MockJournalRepository());

    /// A button that runs [write] with the page's ref, as a row does.
    Future<void> pumpWrite<T>(
      WidgetTester tester,
      Future<T> Function(WidgetRef ref) write,
      void Function(T) onResult,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () async => onResult(await write(ref)),
              child: const Text('write'),
            ),
          ),
          overrides: [
            habitsControllerProvider.overrideWith(() => habits),
            goalHabitCompletionServiceProvider.overrideWithValue(
              completionService,
            ),
            journalRepositoryProvider.overrideWithValue(journal),
          ],
        ),
      );
      await tester.tap(find.text('write'));
      await tester.pumpAndSettle();
    }

    testWidgets("skipGoalHabitToday skips today's open day, which settles "
        'it without counting it', (tester) async {
      when(
        () => completionService.skipIfOpen(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      ).thenAnswer((_) async => GoalHabitWriteResult.saved);
      GoalHabitWriteResult? result;
      await withClock(Clock.fixed(DateTime(2026, 8, 13, 9)), () async {
        await pumpWrite(tester, (ref) async {
          result = await skipGoalHabitToday(
            ref,
            agentId: 'goal-1',
            habitId: 'meds',
          );
          return true;
        }, (_) {});
      });

      expect(result, GoalHabitWriteResult.saved);
      verify(
        () => completionService.skipIfOpen(
          agentId: 'goal-1',
          habitId: 'meds',
          day: today,
        ),
      ).called(1);
      // Only an open day: never the write that replaces an outcome.
      verifyNever(
        () => completionService.record(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
          outcome: any(named: 'outcome'),
        ),
      );
      expect(find.text("That didn't save — please try again."), findsNothing);
    });

    testWidgets('a skip on a day that already has an outcome leaves it and '
        'is not reported as a failure', (tester) async {
      when(
        () => completionService.skipIfOpen(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      ).thenAnswer((_) async => GoalHabitWriteResult.alreadyRecorded);
      GoalHabitWriteResult? result;
      await pumpWrite(tester, (ref) async {
        result = await skipGoalHabitToday(
          ref,
          agentId: 'goal-1',
          habitId: 'meds',
        );
        return true;
      }, (_) {});

      expect(result, GoalHabitWriteResult.alreadyRecorded);
      expect(find.text("That didn't save — please try again."), findsNothing);
    });

    testWidgets('a skip that throws is reported and answered as failed', (
      tester,
    ) async {
      when(
        () => completionService.skipIfOpen(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      ).thenThrow(StateError('database closed'));
      GoalHabitWriteResult? result;
      await pumpWrite(tester, (ref) async {
        result = await skipGoalHabitToday(
          ref,
          agentId: 'goal-1',
          habitId: 'meds',
        );
        return true;
      }, (_) {});

      expect(result, GoalHabitWriteResult.failed);
      expect(find.text("That didn't save — please try again."), findsOneWidget);
    });

    testWidgets('markGoalNextStepDone sets the stored task to done and keeps '
        'its other fields', (tester) async {
      final step = goalTestTask('task-1', title: 'Book the eye test');
      late TaskData stored;
      when(() => journal.updateTask(any(), any())).thenAnswer((call) async {
        final change =
            call.positionalArguments[1] as TaskData Function(TaskData);
        stored = change(step.data);
        return step.copyWith(data: stored);
      });
      GoalHabitWriteResult? result;
      await pumpWrite(
        tester,
        (ref) => markGoalNextStepDone(ref, step),
        (written) => result = written,
      );

      expect(result, GoalHabitWriteResult.saved);
      verify(() => journal.updateTask('task-1', any())).called(1);
      expect(stored.status, isA<TaskDone>());
      expect(stored.title, 'Book the eye test');
      expect(find.text("That didn't save — please try again."), findsNothing);
    });

    for (final status in ['DONE', 'REJECTED']) {
      testWidgets('a step that was $status before this write reached it is '
          'left as it is and answered as already recorded, without a '
          'failure', (tester) async {
        final step = goalTestTask('task-1');
        final settled = step.copyWith(
          data: step.data.withStatus(taskStatusFromString(status)),
        );
        late TaskData kept;
        when(() => journal.updateTask(any(), any())).thenAnswer((call) async {
          kept = (call.positionalArguments[1] as TaskData Function(TaskData))(
            settled.data,
          );
          // Nothing changed: the stored task comes back as it was.
          return settled;
        });
        GoalHabitWriteResult? result;
        await pumpWrite(
          tester,
          (ref) => markGoalNextStepDone(ref, step),
          (written) => result = written,
        );

        expect(result, GoalHabitWriteResult.alreadyRecorded);
        // A rejection made elsewhere is not turned into a completion.
        expect(kept, settled.data);
        expect(find.text("That didn't save — please try again."), findsNothing);
      });
    }

    testWidgets('a step that did not save is reported and answered as '
        'failed', (tester) async {
      final step = goalTestTask('task-1');
      when(
        () => journal.updateTask(any(), any()),
      ).thenAnswer((_) async => null);
      GoalHabitWriteResult? result;
      await pumpWrite(
        tester,
        (ref) => markGoalNextStepDone(ref, step),
        (written) => result = written,
      );

      expect(result, GoalHabitWriteResult.failed);
      expect(find.text("That didn't save — please try again."), findsOneWidget);
    });

    testWidgets('a step write that throws is reported and answered as '
        'failed', (tester) async {
      when(
        () => journal.updateTask(any(), any()),
      ).thenThrow(StateError('database closed'));
      GoalHabitWriteResult? result;
      await pumpWrite(
        tester,
        (ref) => markGoalNextStepDone(ref, goalTestTask('task-1')),
        (written) => result = written,
      );

      expect(result, GoalHabitWriteResult.failed);
      expect(find.text("That didn't save — please try again."), findsOneWidget);
    });
  });
}
