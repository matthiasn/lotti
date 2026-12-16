import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_task_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../helpers/goal_task_fixtures.dart';

void main() {
  late MockGoalRepository goals;
  late MockGoalTaskRepository goalTasks;
  late MockUpdateNotifications notifications;
  late StreamController<Set<String>> updates;

  setUp(() {
    goals = MockGoalRepository();
    goalTasks = MockGoalTaskRepository();
    notifications = MockUpdateNotifications();
    updates = StreamController<Set<String>>.broadcast();
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    when(() => goals.goalIdForAgent('agent-1')).thenReturn('goal-1');
  });

  tearDown(() => updates.close());

  ProviderContainer container({bool withJournal = true}) {
    final c = ProviderContainer(
      overrides: [
        goalRepositoryProvider.overrideWithValue(withJournal ? goals : null),
        goalTaskRepositoryProvider.overrideWithValue(goalTasks),
        updateNotificationsProvider.overrideWithValue(notifications),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> emit(Set<String> ids) async {
    updates.add(ids);
    await pumpEventQueue();
  }

  group('goalTasksProvider', () {
    late List<Task> stored;
    late int reads;

    setUp(() {
      stored = [goalTestTask('shoes')];
      reads = 0;
      when(() => goalTasks.tasksOf('goal-1')).thenAnswer((_) async {
        reads++;
        return stored;
      });
      when(() => goalTasks.linkedIds('goal-1')).thenAnswer(
        (_) async => {for (final task in stored) task.meta.id},
      );
    });

    Future<ProviderContainer> listening() async {
      final c = container();
      final sub = c.listen(goalTasksProvider('agent-1'), (_, _) {});
      addTearDown(sub.close);
      await c.read(goalTasksProvider('agent-1').future);
      return c;
    }

    test("reads the tasks of the agent's goal", () async {
      final c = await listening();

      expect(c.read(goalTasksProvider('agent-1')).value, stored);
    });

    test('is empty without a journal stack, and reads nothing', () async {
      final c = container(withJournal: false);
      final sub = c.listen(goalTasksProvider('agent-1'), (_, _) {});
      addTearDown(sub.close);

      expect(await c.read(goalTasksProvider('agent-1').future), isEmpty);
      verifyZeroInteractions(goalTasks);
    });

    test('re-reads when a link on the goal is written, when a shown task '
        'changes and when private entries are toggled', () async {
      final c = await listening();
      expect(reads, 1);

      stored = [goalTestTask('shoes'), goalTestTask('race')];
      await emit({'goal-1', 'race'});
      expect(reads, 2);
      expect(c.read(goalTasksProvider('agent-1')).value, hasLength(2));

      // The task linked a moment ago is now one of the tasks shown.
      await emit({'race'});
      expect(reads, 3);

      await emit({privateToggleNotification});
      expect(reads, 4);
    });

    test('re-reads when a linked task the private filter hides is written, '
        'so one made public appears', () async {
      when(() => goalTasks.linkedIds('goal-1')).thenAnswer(
        (_) async => {'shoes', 'private-task'},
      );
      final c = await listening();
      expect(reads, 1);

      stored = [goalTestTask('shoes'), goalTestTask('private-task')];
      await emit({'private-task'});

      expect(reads, 2);
      expect(c.read(goalTasksProvider('agent-1')).value, hasLength(2));
    });

    test('ignores writes to other entries', () async {
      await listening();

      await emit({'another-task', 'TASK', 'goal-2'});

      expect(reads, 1);
    });

    test('keeps the tasks it had while a re-read runs', () async {
      final c = await listening();
      final gate = Completer<List<Task>>();
      when(() => goalTasks.tasksOf('goal-1')).thenAnswer((_) => gate.future);

      await emit({'goal-1'});

      final reloading = c.read(goalTasksProvider('agent-1'));
      expect(reloading.isLoading, isTrue);
      expect(reloading.value, stored);
      gate.complete(const []);
      await pumpEventQueue();
      expect(c.read(goalTasksProvider('agent-1')).value, isEmpty);
    });
  });

  group('goalsOfTaskProvider', () {
    late int reads;

    setUp(() {
      reads = 0;
      when(() => goalTasks.goalsOf('task-1')).thenAnswer((_) async {
        reads++;
        return [goalTestEntry('goal-1', title: 'Run 10 km')];
      });
    });

    test('reads the goals a task serves, and again when a link to the task '
        'or any goal is written, or private entries are toggled', () async {
      final c = container();
      final sub = c.listen(goalsOfTaskProvider('task-1'), (_, _) {});
      addTearDown(sub.close);

      final first = await c.read(goalsOfTaskProvider('task-1').future);
      expect(first.single.data.title, 'Run 10 km');

      await emit({'task-1'});
      expect(reads, 2);
      await emit({goalNotification});
      expect(reads, 3);
      await emit({privateToggleNotification});
      expect(reads, 4);
      await emit({'task-2', 'TASK'});
      expect(reads, 4);
    });
  });
}
