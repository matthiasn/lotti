import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/goal_earlier_days_sheet.dart';
import 'package:lotti/features/goals/ui/goal_log_today_sheet.dart';
import 'package:lotti/features/goals/ui/unified/goal_today_block.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:lotti/widgets/day_indicators/day_mark_strip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../habits/test_utils.dart';
import '../../helpers/goal_task_fixtures.dart';

void main() {
  final now = DateTime(2027, 1, 7, 9);
  final today = DateTime.utc(2027, 1, 7);
  late MockGoalHabitCompletionService service;

  setUpAll(registerAllFallbackValues);
  setUp(() => service = MockGoalHabitCompletionService());

  GoalHabitProgressView habit(String id, String name) => GoalHabitProgressView(
    habitId: id,
    name: name,
    targetCount: 3,
    days: [GoalProgressDay(day: today, value: 0)],
    successfulWeeks: null,
  );
  final run = habit('run', 'Easy 5 km run');
  final tablet = GoalHabitProgressView(
    habitId: 'tablet',
    name: 'Evening tablet',
    targetCount: 7,
    days: [GoalProgressDay(day: today, value: 0)],
    successfulWeeks: null,
    isMedicine: true,
  );

  const week = GoalWindow.calendarWeek();
  GoalHomeRow openRow({GoalHomeGroup group = GoalHomeGroup.today}) =>
      GoalHomeRow(
        group: group,
        count: (done: 1, target: 3, window: week),
        openHabits: [run],
      );
  GoalHomeRow doneRow() => GoalHomeRow(
    group: GoalHomeGroup.today,
    count: (done: 2, target: 3, window: week),
    doneToday: run,
  );

  List<Override> overrides() => [
    goalHabitCompletionServiceProvider.overrideWithValue(service),
    habitsControllerProvider.overrideWith(
      () => FakeHabitsController(HabitsState.initial()),
    ),
    habitsNowProvider.overrideWithValue(() => now),
  ];

  /// Pumps the action for [home]; the returned setter swaps the row the way
  /// the page does once the progress has been read again.
  Future<void Function(GoalHomeRow)> pumpAction(
    WidgetTester tester,
    GoalHomeRow home, {
    bool primary = false,
    bool enabled = true,
    GoalRowWrite? onWrite,
    double textScale = 1,
  }) async {
    final row = ValueNotifier(home);
    addTearDown(row.dispose);
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        ValueListenableBuilder<GoalHomeRow>(
          valueListenable: row,
          builder: (_, home, _) => GoalTodayAction(
            agentId: 'goal-1',
            home: home,
            today: today,
            primary: primary,
            enabled: enabled,
            onWrite: onWrite,
          ),
        ),
        mediaQueryData: MediaQueryData(
          size: const Size(390, 800),
          textScaler: TextScaler.linear(textScale),
        ),
        overrides: overrides(),
      ),
    );
    await tester.pump();
    return (GoalHomeRow next) => row.value = next;
  }

  DesignSystemButton button(WidgetTester tester, String key) =>
      tester.widget<DesignSystemButton>(find.byKey(ValueKey(key)));

  group('GoalTodayAction', () {
    testWidgets('Done records today for the one open habit, and waits for '
        'the row to answer before offering anything again', (tester) async {
      final write = Completer<GoalHabitWriteResult>();
      when(
        () => service.markDoneIfOpen(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      ).thenAnswer((_) => write.future);
      late void Function(GoalHomeRow) answer;
      await withClock(Clock.fixed(now), () async {
        answer = await pumpAction(tester, openRow());
        expect(find.text('Today: Easy 5 km run'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('goal-today-done')));
        await tester.pump();
      });

      verify(
        () => service.markDoneIfOpen(
          agentId: 'goal-1',
          habitId: 'run',
          day: today,
        ),
      ).called(1);
      expect(button(tester, 'goal-today-done').isLoading, isTrue);
      expect(button(tester, 'goal-today-done').onPressed, isNull);

      // Saved, but the progress has not been read again yet: still waiting,
      // so a second tap cannot record the same day twice.
      write.complete(GoalHabitWriteResult.saved);
      await tester.pump();
      await tester.pump();
      expect(button(tester, 'goal-today-done').onPressed, isNull);

      answer(doneRow());
      await tester.pump();
      expect(find.text('Marked done: Easy 5 km run'), findsOneWidget);
      expect(find.byKey(const ValueKey('goal-today-done')), findsNothing);
      expect(button(tester, 'goal-today-undo').onPressed, isNotNull);
    });

    testWidgets('a medicine is taken, not done', (tester) async {
      await pumpAction(
        tester,
        GoalHomeRow(
          group: GoalHomeGroup.today,
          count: (done: 1, target: 7, window: week),
          openHabits: [tablet],
        ),
      );

      final action = button(tester, 'goal-today-done');
      expect(action.label, 'Taken');
      expect(action.semanticsLabel, 'Taken: Evening tablet');
    });

    testWidgets('a failed save says so and gives the button back', (
      tester,
    ) async {
      when(
        () => service.markDoneIfOpen(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      ).thenAnswer((_) async => GoalHabitWriteResult.failed);
      await pumpAction(tester, openRow());

      await withClock(Clock.fixed(now), () async {
        await tester.tap(find.byKey(const ValueKey('goal-today-done')));
        await tester.pump();
        await tester.pump();
      });

      expect(find.text("That didn't save — please try again."), findsOneWidget);
      expect(button(tester, 'goal-today-done').onPressed, isNotNull);
      expect(button(tester, 'goal-today-done').isLoading, isFalse);
    });

    testWidgets('Undo clears today for the habit that was marked', (
      tester,
    ) async {
      when(
        () => service.record(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
          outcome: any(named: 'outcome'),
        ),
      ).thenAnswer((_) async => true);
      late void Function(GoalHomeRow) answer;
      await withClock(Clock.fixed(now), () async {
        answer = await pumpAction(tester, doneRow());
        await tester.tap(find.byKey(const ValueKey('goal-today-undo')));
        await tester.pump();
        await tester.pump();
      });

      verify(
        () => service.record(
          agentId: 'goal-1',
          habitId: 'run',
          day: today,
          outcome: HabitCompletionType.open,
        ),
      ).called(1);
      expect(button(tester, 'goal-today-undo').onPressed, isNull);

      answer(openRow());
      await tester.pump();
      expect(find.text('Today: Easy 5 km run'), findsOneWidget);
      expect(button(tester, 'goal-today-done').onPressed, isNotNull);
    });

    testWidgets('a tap after midnight, on a row still showing yesterday, '
        'writes nothing', (tester) async {
      await withClock(Clock.fixed(now.add(const Duration(days: 1))), () async {
        final swap = await pumpAction(tester, doneRow());
        await tester.tap(find.byKey(const ValueKey('goal-today-undo')));
        await tester.pump();
        swap(openRow());
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('goal-today-done')));
        await tester.pump();
      });

      verifyZeroInteractions(service);
    });

    testWidgets('a page that runs the writes is handed a tap after midnight '
        'too, so it can act on the day', (tester) async {
      final handed = <bool>[];
      await withClock(Clock.fixed(now.add(const Duration(days: 1))), () async {
        await pumpAction(
          tester,
          openRow(),
          onWrite: (write, {required completes}) async {
            handed.add(completes);
            return GoalHabitWriteResult.failed;
          },
        );
        await tester.tap(find.byKey(const ValueKey('goal-today-done')));
        await tester.pump();
      });

      expect(handed, [true]);
      verifyZeroInteractions(service);
    });

    testWidgets('an Undo the service refuses says so and stays offered', (
      tester,
    ) async {
      when(
        () => service.record(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
          outcome: any(named: 'outcome'),
        ),
      ).thenThrow(StateError('database closed'));
      await pumpAction(tester, doneRow());

      await withClock(Clock.fixed(now), () async {
        await tester.tap(find.byKey(const ValueKey('goal-today-undo')));
        await tester.pump();
        await tester.pump();
      });

      expect(find.text("That didn't save — please try again."), findsOneWidget);
      expect(button(tester, 'goal-today-undo').onPressed, isNotNull);
    });

    testWidgets('a page can hold the buttons while another of its answers '
        'is written', (tester) async {
      await pumpAction(tester, openRow(), enabled: false);
      expect(button(tester, 'goal-today-done').onPressed, isNull);
      expect(button(tester, 'goal-today-done').isLoading, isFalse);

      await pumpAction(tester, doneRow(), enabled: false);
      expect(button(tester, 'goal-today-undo').onPressed, isNull);

      final second = habit('stretch', 'Stretch');
      await pumpAction(
        tester,
        GoalHomeRow(group: GoalHomeGroup.today, openHabits: [run, second]),
        enabled: false,
      );
      expect(button(tester, 'goal-today-log').onPressed, isNull);
    });

    testWidgets('a page that runs the writes is handed each one, told '
        'whether it completes the day or opens it again', (tester) async {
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
      final handed = <bool>[];
      Future<GoalHabitWriteResult> run(
        Future<GoalHabitWriteResult> Function() write, {
        required bool completes,
      }) {
        handed.add(completes);
        return write();
      }

      await withClock(Clock.fixed(now), () async {
        final answer = await pumpAction(tester, openRow(), onWrite: run);
        await tester.tap(find.byKey(const ValueKey('goal-today-done')));
        await tester.pump();
        answer(doneRow());
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('goal-today-undo')));
        await tester.pump();
      });

      expect(handed, [true, false]);
      // The page ran both: nothing was written past it.
      verify(
        () => service.markDoneIfOpen(
          agentId: 'goal-1',
          habitId: 'run',
          day: today,
        ),
      ).called(1);
      verify(
        () => service.record(
          agentId: 'goal-1',
          habitId: 'run',
          day: today,
          outcome: HabitCompletionType.open,
        ),
      ).called(1);
    });

    testWidgets('several open habits open the Log today sheet with exactly '
        'those habits, and write nothing by themselves', (tester) async {
      final stretch = habit('stretch', 'Stretch');
      await pumpAction(
        tester,
        GoalHomeRow(group: GoalHomeGroup.today, openHabits: [run, stretch]),
      );
      expect(find.text('Today: 2 habits to log'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('goal-today-log')));
      await tester.pumpAndSettle();

      final sheet = tester.widget<GoalLogTodaySheet>(
        find.byType(GoalLogTodaySheet),
      );
      expect(sheet.agentId, 'goal-1');
      expect(sheet.progress.today, today);
      expect(sheet.progress.habits.map((h) => h.habitId), ['run', 'stretch']);
      expect(sheet.onWrite, isNull);
      verifyZeroInteractions(service);
    });

    testWidgets("a page that runs the writes also runs the sheet's", (
      tester,
    ) async {
      Future<GoalHabitWriteResult> page(
        Future<GoalHabitWriteResult> Function() write, {
        required bool completes,
      }) => write();
      await pumpAction(
        tester,
        GoalHomeRow(
          group: GoalHomeGroup.today,
          openHabits: [run, habit('stretch', 'Stretch')],
        ),
        onWrite: page,
      );

      await tester.tap(find.byKey(const ValueKey('goal-today-log')));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<GoalLogTodaySheet>(find.byType(GoalLogTodaySheet))
            .onWrite,
        same(page),
      );
    });

    testWidgets("Done is filled only where it is the surface's one button", (
      tester,
    ) async {
      await pumpAction(tester, openRow(), primary: true);
      expect(
        button(tester, 'goal-today-done').variant,
        DesignSystemButtonVariant.primary,
      );

      await pumpAction(tester, openRow());
      expect(
        button(tester, 'goal-today-done').variant,
        DesignSystemButtonVariant.secondary,
      );
    });

    testWidgets('the item sits beside its button, and above it once the text '
        'is large', (tester) async {
      await pumpAction(tester, openRow());
      var item = tester.getRect(find.byKey(const ValueKey('goal-today-item')));
      var done = tester.getRect(find.byKey(const ValueKey('goal-today-done')));
      expect(done.left, greaterThanOrEqualTo(item.right));

      await pumpAction(tester, openRow(), textScale: 2);
      item = tester.getRect(find.byKey(const ValueKey('goal-today-item')));
      done = tester.getRect(find.byKey(const ValueKey('goal-today-done')));
      expect(done.top, greaterThanOrEqualTo(item.bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('lays out stacked at large text inside a scrolling column, '
        'as its row on the Goals page holds it', (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          SingleChildScrollView(
            child: Column(
              children: [
                GoalTodayAction(
                  agentId: 'goal-1',
                  home: openRow(),
                  today: today,
                  primary: true,
                ),
              ],
            ),
          ),
          mediaQueryData: const MediaQueryData(
            size: Size(390, 800),
            textScaler: TextScaler.linear(2),
          ),
          overrides: overrides(),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byKey(const ValueKey('goal-today-done'))).top,
        greaterThanOrEqualTo(
          tester.getRect(find.byKey(const ValueKey('goal-today-item'))).bottom,
        ),
      );
    });

    testWidgets('renders nothing for a goal with nothing to record', (
      tester,
    ) async {
      await pumpAction(tester, GoalHomeRow.none);

      expect(find.byType(DesignSystemButton), findsNothing);
      expect(find.byKey(const ValueKey('goal-today-item')), findsNothing);
    });
  });

  group('goalHomeSlots', () {
    Future<void> pumpSlots(
      WidgetTester tester, {
      required GoalHomeCount count,
      bool openToday = true,
    }) => tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Builder(
          builder: (context) => Wrap(
            children: goalHomeSlots(
              context,
              count: count,
              openToday: openToday,
            ),
          ),
        ),
      ),
    );

    List<DayMark> marks(WidgetTester tester) =>
        tester.widget<DayMarkStrip>(find.byType(DayMarkStrip)).marks;

    testWidgets('one slot per time asked for: the done ones filled, the one '
        "today's entry would fill drawn as not yet", (tester) async {
      await pumpSlots(tester, count: (done: 1, target: 3, window: week));

      expect(marks(tester).map((mark) => mark.state), [
        DayMarkState.full,
        DayMarkState.none,
        DayMarkState.none,
      ]);
      expect(marks(tester).map((mark) => mark.isToday), [false, true, false]);
      expect(find.text('1 of 3 this week'), findsOneWidget);
    });

    testWidgets('no slot waits for today when nothing is open today', (
      tester,
    ) async {
      await pumpSlots(
        tester,
        count: (done: 1, target: 3, window: week),
        openToday: false,
      );

      expect(marks(tester).any((mark) => mark.isToday), isFalse);
    });

    testWidgets('a target beyond a week is told by its count alone', (
      tester,
    ) async {
      await pumpSlots(
        tester,
        count: (done: 5, target: 20, window: const GoalWindow.calendarMonth()),
      );

      expect(find.byType(DayMarkStrip), findsNothing);
      expect(find.text('5 of 20 this month'), findsOneWidget);
    });
  });

  group('GoalTodayCard', () {
    Future<void> pumpCard(
      WidgetTester tester,
      GoalHomeRow home, {
      GoalProgressView? progress,
    }) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const GoalTodayCard(agentId: 'goal-1'),
          overrides: [
            ...overrides(),
            goalAgentProgressViewForSpanProvider(
              goalHomeProgressRequest('goal-1'),
            ).overrideWith((ref) async => progress),
            goalHomeRowProvider('goal-1').overrideWithValue(
              (row: home, behind: false, resolved: true),
            ),
          ],
        ),
      );
      await tester.pump();
    }

    testWidgets("shows the period's slots and today's item with a filled "
        'Done', (tester) async {
      await pumpCard(tester, openRow());

      expect(find.byKey(const ValueKey('goal-today-card')), findsOneWidget);
      expect(find.text('1 of 3 this week'), findsOneWidget);
      expect(find.text('Today: Easy 5 km run'), findsOneWidget);
      expect(
        button(tester, 'goal-today-done').variant,
        DesignSystemButtonVariant.primary,
      );
    });

    testWidgets('keeps the count on a day with nothing left to record', (
      tester,
    ) async {
      await pumpCard(
        tester,
        const GoalHomeRow(
          group: GoalHomeGroup.notToday,
          count: (done: 3, target: 3, window: week),
        ),
      );

      expect(find.text('3 of 3 this week'), findsOneWidget);
      expect(find.byType(DesignSystemButton), findsNothing);
    });

    testWidgets('takes no room for a goal with no count and nothing to '
        'record', (tester) async {
      await pumpCard(tester, GoalHomeRow.none);

      expect(find.byKey(const ValueKey('goal-today-card')), findsNothing);
      expect(tester.getSize(find.byType(GoalTodayCard)), Size.zero);
    });

    testWidgets('a goal with a habit offers an earlier day from the top of '
        'the page, also once today is settled, and opens the days for this '
        'goal', (tester) async {
      await pumpCard(
        tester,
        const GoalHomeRow(
          group: GoalHomeGroup.notToday,
          count: (done: 3, target: 3, window: week),
        ),
        progress: GoalProgressView(today: today, habits: [run]),
      );

      // Quiet beside the day's own Done: never the filled button.
      expect(
        button(tester, 'goal-today-earlier-day').variant,
        DesignSystemButtonVariant.tertiary,
      );

      await tester.tap(find.text('Earlier day'));
      await tester.pumpAndSettle();

      expect(find.text('Mark an earlier day done'), findsOneWidget);
      expect(
        tester
            .widget<GoalEarlierDaysSheet>(find.byType(GoalEarlierDaysSheet))
            .agentId,
        'goal-1',
      );
    });

    testWidgets('a habit is enough to show the card: an earlier day can be '
        'told with no count and nothing open today', (tester) async {
      await pumpCard(
        tester,
        GoalHomeRow.none,
        progress: GoalProgressView(today: today, habits: [run]),
      );

      expect(find.byKey(const ValueKey('goal-today-card')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('goal-today-earlier-day')),
        findsOneWidget,
      );
    });

    testWidgets('a goal without a habit is not offered an earlier day', (
      tester,
    ) async {
      await pumpCard(
        tester,
        const GoalHomeRow(
          group: GoalHomeGroup.notToday,
          count: (done: 3, target: 3, window: week),
        ),
        progress: GoalProgressView(today: today),
      );

      expect(find.byKey(const ValueKey('goal-today-card')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('goal-today-earlier-day')),
        findsNothing,
      );
    });
  });

  group('GoalStepDue', () {
    late MockJournalRepository journal;
    final step = goalTestTask('task-1', title: 'Book the eye test');

    setUp(() => journal = MockJournalRepository());

    Future<void Function(Task)> pumpStep(
      WidgetTester tester, {
      double textScale = 1,
      bool primary = false,
      bool enabled = true,
      GoalRowWrite? onWrite,
    }) async {
      final shown = ValueNotifier(step);
      addTearDown(shown.dispose);
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ValueListenableBuilder<Task>(
            valueListenable: shown,
            builder: (_, task, _) => GoalStepDue(
              step: task,
              line: 'Today, next step: ${task.data.title}',
              primary: primary,
              enabled: enabled,
              onWrite: onWrite,
            ),
          ),
          mediaQueryData: MediaQueryData(
            size: const Size(390, 800),
            textScaler: TextScaler.linear(textScale),
          ),
          overrides: [journalRepositoryProvider.overrideWithValue(journal)],
        ),
      );
      await tester.pump();
      return (Task next) => shown.value = next;
    }

    testWidgets('Done marks the task done once and waits for the row to '
        'read again', (tester) async {
      final write = Completer<Task?>();
      when(
        () => journal.updateTask(any(), any()),
      ).thenAnswer((_) => write.future);
      final next = await pumpStep(tester);
      expect(find.text('Today, next step: Book the eye test'), findsOneWidget);
      expect(
        button(tester, 'goal-step-done').semanticsLabel,
        'Mark done: Book the eye test',
      );

      await tester.tap(find.byKey(const ValueKey('goal-step-done')));
      await tester.pump();
      expect(button(tester, 'goal-step-done').isLoading, isTrue);
      expect(button(tester, 'goal-step-done').onPressed, isNull);

      // Saved: still waiting, so a second tap cannot write again.
      write.complete(step);
      await tester.pump();
      expect(button(tester, 'goal-step-done').onPressed, isNull);
      verify(() => journal.updateTask('task-1', any())).called(1);

      // The row reads again and shows the step after it, ready to mark.
      next(goalTestTask('task-2', title: 'Order new glasses'));
      await tester.pump();
      expect(button(tester, 'goal-step-done').isLoading, isFalse);
      expect(button(tester, 'goal-step-done').onPressed, isNotNull);
    });

    testWidgets('a task reopened elsewhere before the row read again can be '
        'marked done again', (tester) async {
      final write = Completer<Task?>();
      when(
        () => journal.updateTask(any(), any()),
      ).thenAnswer((_) => write.future);
      final next = await pumpStep(tester);
      final reopened = step.copyWith(
        meta: step.meta.copyWith(updatedAt: DateTime(2026, 8, 13, 10)),
      );

      await tester.tap(find.byKey(const ValueKey('goal-step-done')));
      await tester.pump();
      write.complete(step);
      await tester.pump();
      // Written, and the row has not read again: still waiting.
      expect(button(tester, 'goal-step-done').onPressed, isNull);

      // The same task, open again after the write went through.
      next(reopened);
      await tester.pump();
      expect(button(tester, 'goal-step-done').isLoading, isFalse);
      expect(button(tester, 'goal-step-done').onPressed, isNotNull);
    });

    testWidgets('a task read again changed while its write was still under '
        'way waits for the write only', (tester) async {
      final write = Completer<Task?>();
      when(
        () => journal.updateTask(any(), any()),
      ).thenAnswer((_) => write.future);
      final next = await pumpStep(tester);

      await tester.tap(find.byKey(const ValueKey('goal-step-done')));
      await tester.pump();
      next(
        step.copyWith(
          meta: step.meta.copyWith(updatedAt: DateTime(2026, 8, 13, 10)),
        ),
      );
      await tester.pump();
      // No second write while the first is under way.
      expect(button(tester, 'goal-step-done').onPressed, isNull);

      // No other reading is coming: the button is given back.
      write.complete(step);
      await tester.pump();
      expect(button(tester, 'goal-step-done').isLoading, isFalse);
      expect(button(tester, 'goal-step-done').onPressed, isNotNull);
    });

    testWidgets('a write that ends after another step was tapped leaves '
        "that step's wait alone", (tester) async {
      final first = Completer<Task?>();
      final second = Completer<Task?>();
      final after = goalTestTask('task-2', title: 'Order new glasses');
      when(
        () => journal.updateTask('task-1', any()),
      ).thenAnswer((_) => first.future);
      when(
        () => journal.updateTask('task-2', any()),
      ).thenAnswer((_) => second.future);
      final next = await pumpStep(tester);

      await tester.tap(find.byKey(const ValueKey('goal-step-done')));
      await tester.pump();
      // The row reads again while the first write still does its last work.
      next(after);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('goal-step-done')));
      await tester.pump();

      first.complete(step);
      await tester.pump();
      // The second step is read again changed while its write is under way.
      next(
        after.copyWith(
          meta: after.meta.copyWith(updatedAt: DateTime(2026, 8, 13, 10)),
        ),
      );
      await tester.pump();

      expect(button(tester, 'goal-step-done').onPressed, isNull);
      verify(() => journal.updateTask('task-2', any())).called(1);
    });

    testWidgets('a page can hold the button, and run the write itself', (
      tester,
    ) async {
      when(
        () => journal.updateTask(any(), any()),
      ).thenAnswer((_) async => step);
      await pumpStep(tester, enabled: false);
      expect(button(tester, 'goal-step-done').onPressed, isNull);
      expect(button(tester, 'goal-step-done').isLoading, isFalse);

      final handed = <bool>[];
      await pumpStep(
        tester,
        onWrite: (write, {required completes}) {
          handed.add(completes);
          return write();
        },
      );
      await tester.tap(find.byKey(const ValueKey('goal-step-done')));
      await tester.pump();

      expect(handed, [true]);
      verify(() => journal.updateTask('task-1', any())).called(1);
    });

    testWidgets('a failed write gives the button back', (tester) async {
      when(
        () => journal.updateTask(any(), any()),
      ).thenAnswer((_) async => null);
      await pumpStep(tester);

      await tester.tap(find.byKey(const ValueKey('goal-step-done')));
      await tester.pumpAndSettle();

      expect(button(tester, 'goal-step-done').isLoading, isFalse);
      expect(button(tester, 'goal-step-done').onPressed, isNotNull);
      expect(find.text("That didn't save — please try again."), findsOneWidget);
    });

    testWidgets('is the primary button only where asked', (tester) async {
      await pumpStep(tester);
      expect(
        button(tester, 'goal-step-done').variant,
        DesignSystemButtonVariant.secondary,
      );
      await pumpStep(tester, primary: true);
      expect(
        button(tester, 'goal-step-done').variant,
        DesignSystemButtonVariant.primary,
      );
    });

    testWidgets('stacks the line over the button at large text', (
      tester,
    ) async {
      await pumpStep(tester);
      final line = find.byKey(const ValueKey('unified-goal-row-step'));
      final done = find.byKey(const ValueKey('goal-step-done'));
      expect(
        tester.getTopLeft(done).dx,
        greaterThan(tester.getTopRight(line).dx - 1),
      );

      await pumpStep(tester, textScale: 2);
      expect(
        tester.getTopLeft(done).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(line).dy),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
