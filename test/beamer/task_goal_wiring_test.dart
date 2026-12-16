import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/task_goal_wiring.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_task_providers.dart';
import 'package:lotti/features/tasks/state/task_goal_ports.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../features/agents/test_data/entity_factories.dart';
import '../features/goals/helpers/goal_task_fixtures.dart';
import '../mocks/mocks.dart';
import '../widget_test_utils.dart';

const _taskId = 'task-1';

void main() {
  final run = goalTestEntry('goal-run', title: 'Run 10 km');
  late MockGoalTaskRepository goalTasks;
  late MockGoalRepository goals;

  setUp(() {
    goalTasks = MockGoalTaskRepository();
    goals = MockGoalRepository();
    when(() => goals.goalIdForAgent(any())).thenAnswer(
      (invocation) => 'goal-${invocation.positionalArguments.single}',
    );
    when(
      () => goalTasks.setGoals(
        taskId: any(named: 'taskId'),
        currentIds: any(named: 'currentIds'),
        goalIds: any(named: 'goalIds'),
      ),
    ).thenAnswer((_) async => true);
  });

  List<Override> overrides({required bool enabled}) => [
    taskGoalsProvider.overrideWith(taskGoalsFromGoals),
    taskGoalEditorProvider.overrideWith(taskGoalEditorFromGoals),
    configFlagProvider(
      enableUnifiedGoalsFlag,
    ).overrideWith((ref) => Stream.value(enabled)),
    goalsOfTaskProvider(_taskId).overrideWith((ref) async => [run]),
    goalTaskRepositoryProvider.overrideWithValue(goalTasks),
    goalRepositoryProvider.overrideWithValue(goals),
    activeGoalAgentsProvider.overrideWith(
      (ref) async => [
        makeTestIdentity(id: 'run', agentId: 'run', displayName: 'Run 10 km'),
        makeTestIdentity(
          id: 'sleep',
          agentId: 'sleep',
          displayName: 'Sleep by eleven',
        ),
      ],
    ),
  ];

  group('with Goals on', () {
    test('a task serves the goals linked to it', () async {
      final container = ProviderContainer(overrides: overrides(enabled: true));
      addTearDown(container.dispose);
      final sub = container.listen(taskGoalsProvider(_taskId), (_, _) {});
      addTearDown(sub.close);

      expect(await container.read(taskGoalsProvider(_taskId).future), [run]);
    });

    Future<void> openEditor(WidgetTester tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Consumer(
            builder: (context, ref, _) {
              final edit = ref.watch(taskGoalEditorProvider);
              return TextButton(
                onPressed: edit == null
                    ? null
                    : () => edit(
                        context,
                        taskId: _taskId,
                        currentIds: {'goal-run'},
                      ),
                child: const Text('edit'),
              );
            },
          ),
          overrides: overrides(enabled: true),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('edit'));
      await tester.pumpAndSettle();
      expect(find.text('Goals this task is for'), findsOneWidget);
    }

    testWidgets('the editor writes the picked goals onto the task', (
      tester,
    ) async {
      await openEditor(tester);
      await tester.tap(find.text('Sleep by eleven'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('goal-picker-apply')));
      await tester.pumpAndSettle();

      verify(
        () => goalTasks.setGoals(
          taskId: _taskId,
          currentIds: {'goal-run'},
          goalIds: {'goal-run', 'goal-sleep'},
        ),
      ).called(1);
      expect(
        find.text('Could not update the goals of this task.'),
        findsNothing,
      );
    });

    testWidgets('a write that did not land says so', (tester) async {
      when(
        () => goalTasks.setGoals(
          taskId: any(named: 'taskId'),
          currentIds: any(named: 'currentIds'),
          goalIds: any(named: 'goalIds'),
        ),
      ).thenAnswer((_) async => false);
      await openEditor(tester);
      await tester.tap(find.text('Run 10 km'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('goal-picker-apply')));
      await tester.pumpAndSettle();

      verify(
        () => goalTasks.setGoals(
          taskId: _taskId,
          currentIds: {'goal-run'},
          goalIds: <String>{},
        ),
      ).called(1);
      expect(
        find.text('Could not update the goals of this task.'),
        findsOneWidget,
      );
    });
  });

  test('with Goals off a task shows no goal and offers no editor', () async {
    final container = ProviderContainer(overrides: overrides(enabled: false));
    addTearDown(container.dispose);
    final sub = container.listen(taskGoalsProvider(_taskId), (_, _) {});
    addTearDown(sub.close);
    final editor = container.listen(taskGoalEditorProvider, (_, _) {});
    addTearDown(editor.close);
    await container.read(configFlagProvider(enableUnifiedGoalsFlag).future);

    expect(await container.read(taskGoalsProvider(_taskId).future), isEmpty);
    expect(container.read(taskGoalEditorProvider), isNull);
  });
}
