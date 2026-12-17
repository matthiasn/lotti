import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/goals/service/goal_next_step_service.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../helpers/goal_task_fixtures.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  const agentId = 'agent-1';
  const goalId = 'goal-1';
  late MockGoalRepository goals;
  late MockGoalTaskRepository goalTasks;
  late MockTaskCreator creator;
  late MockJournalDb db;
  late GoalNextStepService service;

  void stubCreate(Object? task) {
    when(
      () => creator.createTask(
        categoryId: any(named: 'categoryId'),
        inheritContextFrom: any(named: 'inheritContextFrom'),
        title: any(named: 'title'),
        due: any(named: 'due'),
        uuidV5Input: any(named: 'uuidV5Input'),
      ),
    ).thenAnswer((_) async => task == null ? null : goalTestTask('made'));
  }

  setUp(() {
    goals = MockGoalRepository();
    goalTasks = MockGoalTaskRepository();
    creator = MockTaskCreator();
    db = MockJournalDb();
    service = GoalNextStepService(
      goals: goals,
      goalTasks: goalTasks,
      taskCreator: creator,
      journalDb: db,
    );
    when(() => goals.goalIdForAgent(agentId)).thenReturn(goalId);
    when(() => db.journalEntityById(any())).thenAnswer((_) async => null);
    when(() => goals.getGoalForAgent(agentId)).thenAnswer(
      (_) async => goalTestEntry(goalId, categoryId: 'health'),
    );
    when(
      () => goalTasks.link(
        goalId: any(named: 'goalId'),
        taskId: any(named: 'taskId'),
      ),
    ).thenAnswer((_) async => true);
    stubCreate(true);
  });

  group('add', () {
    test("creates the task in the goal's category and privacy, then ties "
        'it to the goal', () async {
      final task = await service.add(
        agentId: agentId,
        title: 'Buy shoes',
        due: DateTime(2027, 1, 9),
      );

      expect(task?.meta.id, 'made');
      verifyInOrder([
        () => creator.createTask(
          categoryId: 'health',
          inheritContextFrom: goalId,
          title: 'Buy shoes',
          due: DateTime(2027, 1, 9),
        ),
        () => goalTasks.link(goalId: goalId, taskId: 'made'),
      ]);
    });

    test('makes nothing for a goal without a journal row', () async {
      when(() => goals.getGoalForAgent(agentId)).thenAnswer((_) async => null);

      expect(await service.add(agentId: agentId), isNull);
      verifyZeroInteractions(creator);
      verifyZeroInteractions(goalTasks);
    });

    test('links nothing when the task could not be written', () async {
      stubCreate(null);

      expect(await service.add(agentId: agentId), isNull);
      verifyZeroInteractions(goalTasks);
    });

    test('with a derived id it ties the task an earlier try made to the '
        'goal instead of making it again', () async {
      final earlier = goalTestTask('earlier');
      when(
        () => db.journalEntityById(
          MetadataService.deterministicId('setup:step'),
        ),
      ).thenAnswer((_) async => earlier);

      final task = await service.add(
        agentId: agentId,
        title: 'Buy shoes',
        uuidV5Input: 'setup:step',
      );

      expect(task, earlier);
      verify(() => goalTasks.link(goalId: goalId, taskId: 'earlier')).called(1);
      verifyZeroInteractions(creator);
    });

    test('a task of an earlier try that was deleted since is not tied to '
        'the goal again', () async {
      final earlier = goalTestTask('earlier');
      when(
        () => db.journalEntityById(
          MetadataService.deterministicId('setup:step'),
        ),
      ).thenAnswer(
        (_) async => earlier.copyWith(
          meta: earlier.meta.copyWith(deletedAt: DateTime(2027, 1, 2)),
        ),
      );
      // The insert under an id that is taken is refused.
      stubCreate(null);

      expect(
        await service.add(agentId: agentId, uuidV5Input: 'setup:step'),
        isNull,
      );
      verifyZeroInteractions(goalTasks);
    });

    test('still hands back a task whose link did not land', () async {
      when(
        () => goalTasks.link(goalId: goalId, taskId: 'made'),
      ).thenAnswer((_) async => false);

      expect((await service.add(agentId: agentId))?.meta.id, 'made');
    });
  });

  group('accept', () {
    const proposal = (title: 'Buy shoes', due: null);
    final effect = ChangeEffect.takeFrom(
      const ChangeEffect(key: 'set-1:0').addTo(const {}),
    ).effect!;
    final derivedId = effect.entityId('task');

    void stubCreated(Map<String, Object> found) {
      when(
        () => db.journalEntityMapForIdsIncludingDeleted([derivedId]),
      ).thenAnswer((_) async => found.cast());
    }

    test(
      'creates the task under the id derived from the change item',
      () async {
        stubCreated(const {});

        final taskId = await service.accept(
          agentId: agentId,
          proposal: proposal,
          effect: effect,
        );

        expect(taskId, 'made');
        verify(
          () => creator.createTask(
            categoryId: 'health',
            inheritContextFrom: goalId,
            title: 'Buy shoes',
            uuidV5Input: effect.entityInput('task'),
          ),
        ).called(1);
      },
    );

    test('a task made without its link is not an acceptance: it can be '
        'accepted again, which finds the task and links it', () async {
      stubCreated(const {});
      when(
        () => goalTasks.link(goalId: goalId, taskId: 'made'),
      ).thenAnswer((_) async => false);

      expect(
        await service.accept(
          agentId: agentId,
          proposal: proposal,
          effect: effect,
        ),
        isNull,
      );
      // By hand there is no second try to find the task again.
      expect(
        await service.accept(agentId: agentId, proposal: proposal),
        'made',
      );
    });

    test(
      'a second acceptance makes no second task, and repairs the link',
      () async {
        final existing = goalTestTask(derivedId);
        stubCreated({derivedId: existing});
        when(
          () => db.journalEntityById(derivedId),
        ).thenAnswer((_) async => existing);

        final taskId = await service.accept(
          agentId: agentId,
          proposal: proposal,
          effect: effect,
        );

        expect(taskId, derivedId);
        verifyZeroInteractions(creator);
        verify(() => goalTasks.link(goalId: goalId, taskId: derivedId))
            .called(1);
      },
    );

    test('a second acceptance whose link does not stand answers null, so '
        'accepting can be tried again', () async {
      final existing = goalTestTask(derivedId);
      stubCreated({derivedId: existing});
      when(
        () => db.journalEntityById(derivedId),
      ).thenAnswer((_) async => existing);
      when(
        () => goalTasks.link(goalId: goalId, taskId: derivedId),
      ).thenAnswer((_) async => false);

      final taskId = await service.accept(
        agentId: agentId,
        proposal: proposal,
        effect: effect,
      );

      expect(taskId, isNull);
      verifyZeroInteractions(creator);
    });

    test(
      'a task the user deleted since is not brought back or relinked',
      () async {
        stubCreated({derivedId: goalTestTask(derivedId)});
        when(() => db.journalEntityById(derivedId))
            .thenAnswer((_) async => null);

        final taskId = await service.accept(
          agentId: agentId,
          proposal: proposal,
          effect: effect,
        );

        expect(taskId, derivedId);
        verifyZeroInteractions(creator);
        verifyZeroInteractions(goalTasks);
      },
    );

    test('answers null when the task could not be made, so accepting can be '
        'tried again', () async {
      stubCreated(const {});
      stubCreate(null);

      expect(
        await service.accept(
          agentId: agentId,
          proposal: proposal,
          effect: effect,
        ),
        isNull,
      );
    });

    test('without a change item it simply adds the task', () async {
      final taskId = await service.accept(
        agentId: agentId,
        proposal: (title: 'Buy shoes', due: DateTime(2027, 1, 9)),
      );

      expect(taskId, 'made');
      verify(
        () => creator.createTask(
          categoryId: 'health',
          inheritContextFrom: goalId,
          title: 'Buy shoes',
          due: DateTime(2027, 1, 9),
        ),
      ).called(1);
      verifyNever(() => db.journalEntityMapForIdsIncludingDeleted(any()));
    });
  });
}
