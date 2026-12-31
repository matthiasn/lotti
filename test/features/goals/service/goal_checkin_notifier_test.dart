import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/service/goal_checkin_notifier.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  late MockGoalRepository goals;
  late MockAgentService agents;
  late StreamController<Set<String>> updates;
  late MockUpdateNotifications notifications;
  late GoalCheckInNotifier notifier;

  setUp(() {
    goals = MockGoalRepository();
    agents = MockAgentService();
    updates = StreamController<Set<String>>.broadcast();
    notifications = MockUpdateNotifications();

    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    when(() => goals.goalIdForAgent('agent-1')).thenReturn('goal-1');
    when(() => goals.goalIdForAgent('agent-2')).thenReturn('goal-2');
    when(() => agents.markReportStale(any())).thenAnswer((_) async {});
    when(
      () => goals.onlyUncountedWritten(any(), any()),
    ).thenAnswer((_) async => false);

    notifier = GoalCheckInNotifier(
      goalRepository: goals,
      agentService: agents,
      updateNotifications: notifications,
    );
  });

  tearDown(() {
    notifier.stop();
    updates.close();
  });

  Future<void> emit(Set<String> ids) async {
    updates.add(ids);
    await Future<void>.delayed(Duration.zero);
  }

  test('a check-in marks its goal stale, not the others', () async {
    notifier.start(['agent-1', 'agent-2']);

    await emit({'goal-1'});

    // Stale, never a wake: three check-ins in a morning would otherwise be
    // three inference runs.
    verify(() => agents.markReportStale('agent-1')).called(1);
    verifyNever(() => agents.markReportStale('agent-2'));
  });

  test('a photo leaves the report as it is; what cannot be read counts as '
      'news', () async {
    notifier.start(['agent-1', 'agent-2']);
    const batch = {'goal-1', 'goal-2', 'photo-1', 'recording-2'};
    when(
      () => goals.onlyUncountedWritten('goal-1', batch),
    ).thenAnswer((_) async => true);

    await emit(batch);
    verifyNever(() => agents.markReportStale('agent-1'));
    verify(() => agents.markReportStale('agent-2')).called(1);

    when(
      () => goals.onlyUncountedWritten('goal-1', any()),
    ).thenThrow(StateError('journal closed'));
    await emit({'goal-1', 'photo-1'});
    verify(() => agents.markReportStale('agent-1')).called(1);
  });

  test('an unrelated journal write wakes nothing', () async {
    notifier.start(['agent-1']);

    await emit({'some-other-entry', 'TASK'});

    verifyNever(() => agents.markReportStale(any()));
  });

  test('several goals touched at once are each marked', () async {
    notifier.start(['agent-1', 'agent-2']);

    await emit({'goal-1', 'goal-2'});

    verify(() => agents.markReportStale('agent-1')).called(1);
    verify(() => agents.markReportStale('agent-2')).called(1);
  });

  test('one goal failing to be marked does not silence the others', () async {
    when(
      () => agents.markReportStale('agent-1'),
    ).thenThrow(Exception('agent store is unavailable'));
    notifier.start(['agent-1', 'agent-2']);

    await emit({'goal-1', 'goal-2'});

    // A missed mark is recovered by the next check-in or the cadence; taking
    // the other goals down with it is not.
    verify(() => agents.markReportStale('agent-2')).called(1);
  });

  test('watching no goals subscribes to nothing', () async {
    notifier.start(const []);

    await emit({'goal-1'});

    verifyNever(() => agents.markReportStale(any()));
  });

  test('restarting replaces the previous watch rather than stacking', () async {
    notifier
      ..start(['agent-1'])
      ..start(['agent-1']);

    await emit({'goal-1'});

    // Two live subscriptions would mark the report stale twice per check-in.
    verify(() => agents.markReportStale('agent-1')).called(1);
  });

  test(
    'a goal created mid-session is watched from its first check-in',
    () async {
      // Without this the watch was a startup snapshot: a goal created while
      // the app stayed open produced check-ins that marked nothing until
      // relaunch.
      notifier
        ..start(['agent-1'])
        ..watch('agent-2');
      await emit({'goal-2'});

      verify(() => agents.markReportStale('agent-2')).called(1);
    },
  );

  test('watching before any start still listens', () async {
    notifier.watch('agent-1');

    await emit({'goal-1'});

    verify(() => agents.markReportStale('agent-1')).called(1);
  });

  test('a goal that goes dormant stops being watched', () async {
    notifier
      ..start(['agent-1', 'agent-2'])
      ..unwatch('agent-1');

    await emit({'goal-1', 'goal-2'});

    verifyNever(() => agents.markReportStale('agent-1'));
    verify(() => agents.markReportStale('agent-2')).called(1);
  });

  group('tasks serving a goal (ADR 0194)', () {
    late Map<String, Set<String>> taskIds;
    late List<String> reads;

    setUp(() {
      taskIds = {
        'goal-1': {'shoes'},
        'goal-2': {'bedtime'},
      };
      reads = [];
      notifier = GoalCheckInNotifier(
        goalRepository: goals,
        agentService: agents,
        updateNotifications: notifications,
        goalTaskIds: (goalId) async {
          reads.add(goalId);
          return taskIds[goalId] ?? const {};
        },
      );
    });

    test(
      'a change to a linked task marks only its goal stale, never a wake',
      () async {
        notifier.start(['agent-1', 'agent-2']);
        await emit(const {});

        await emit({'shoes', 'TASK'});

        verify(() => agents.markReportStale('agent-1')).called(1);
        verifyNever(() => agents.markReportStale('agent-2'));
      },
    );

    test(
      'a task linked later is watched once the goal row is written',
      () async {
        notifier.start(['agent-1']);
        await emit(const {});
        await emit({'race'});
        verifyNever(() => agents.markReportStale(any()));

        // Linking notifies both ends; the goal's id makes the notifier read
        // its tasks again.
        taskIds['goal-1'] = {'shoes', 'race'};
        await emit({'goal-1', 'race'});
        clearInteractions(agents);

        await emit({'race'});

        verify(() => agents.markReportStale('agent-1')).called(1);
        expect(reads, ['goal-1', 'goal-1']);
      },
    );

    test(
      'an older read finishing last does not replace the newer one',
      () async {
        final answers = <Completer<Set<String>>>[];
        notifier = GoalCheckInNotifier(
          goalRepository: goals,
          agentService: agents,
          updateNotifications: notifications,
          goalTaskIds: (_) {
            answers.add(Completer<Set<String>>());
            return answers.last.future;
          },
        )..start(['agent-1']);
        // A link is written while the first read is still out.
        await emit({'goal-1'});
        clearInteractions(agents);
        expect(answers, hasLength(2));

        // The read that saw the link answers first, the older one last.
        answers[1].complete({'race'});
        await emit(const {});
        answers[0].complete(const {});
        await emit(const {});

        await emit({'race'});

        verify(() => agents.markReportStale('agent-1')).called(1);
      },
    );

    test('a goal watched mid-session has its tasks read', () async {
      notifier
        ..start(['agent-1'])
        ..watch('agent-2');
      await emit(const {});

      await emit({'bedtime'});

      verify(() => agents.markReportStale('agent-2')).called(1);
    });

    test('a goal that went dormant no longer answers for its tasks', () async {
      notifier
        ..start(['agent-1', 'agent-2'])
        ..unwatch('agent-1');
      await emit(const {});

      await emit({'shoes'});

      verifyNever(() => agents.markReportStale(any()));
    });

    test('a failed read keeps the tasks it had', () async {
      var failing = false;
      notifier = GoalCheckInNotifier(
        goalRepository: goals,
        agentService: agents,
        updateNotifications: notifications,
        goalTaskIds: (_) async =>
            failing ? throw StateError('db') : const {'shoes'},
      )..start(['agent-1']);
      await emit(const {});
      failing = true;
      await emit({'goal-1'});
      clearInteractions(agents);

      await emit({'shoes'});

      verify(() => agents.markReportStale('agent-1')).called(1);
    });
  });

  test('stopping ends the watch', () async {
    notifier
      ..start(['agent-1'])
      ..stop();

    await emit({'goal-1'});

    verifyNever(() => agents.markReportStale(any()));
  });
}
