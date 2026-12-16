import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../helpers/goal_task_fixtures.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late MockJournalDb db;
  late MockJournalRepository journal;
  late MockPersistenceLogic persistence;
  late GoalTaskRepository repository;

  setUp(() {
    db = MockJournalDb();
    journal = MockJournalRepository();
    persistence = MockPersistenceLogic();
    repository = GoalTaskRepository(
      journalDb: db,
      journalRepository: journal,
      persistenceLogic: persistence,
    );
    when(
      () => persistence.createLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
        linkType: any(named: 'linkType'),
      ),
    ).thenAnswer((_) async => true);
    when(
      () => journal.removeTypedLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
        linkType: any(named: 'linkType'),
      ),
    ).thenAnswer((_) async => 1);
  });

  test('tasksOf reads the live tasks the goal links to', () async {
    final shoes = goalTestTask('shoes');
    when(() => db.goalLinkTargets('goal')).thenAnswer(
      (_) async => {'shoes', 'gone'},
    );
    when(
      () => db.getLiveEntitiesOfTypesByIds(
        {'shoes', 'gone'},
        types: {taskEntityTypeName},
      ),
    ).thenAnswer((_) async => [shoes]);

    expect(await repository.tasksOf('goal'), [shoes]);
  });

  test('goalsOf reads the live goals a task serves, by title', () async {
    final run = goalTestEntry('run', title: 'run 10 km');
    final sleep = goalTestEntry('sleep', title: 'Sleep by eleven');
    final books = goalTestEntry('books', title: 'Books');
    when(() => db.goalLinkSources('task')).thenAnswer(
      (_) async => {'run', 'sleep', 'books'},
    );
    when(
      () => db.getLiveEntitiesOfTypesByIds(
        {'run', 'sleep', 'books'},
        types: {goalEntityTypeName},
      ),
    ).thenAnswer((_) async => [sleep, run, books]);

    expect(await repository.goalsOf('task'), [books, run, sleep]);
  });

  test('link writes a goal link from the goal to the task', () async {
    expect(await repository.link(goalId: 'goal', taskId: 'task'), isTrue);

    verify(
      () => persistence.createLink(
        fromId: 'goal',
        toId: 'task',
        linkType: EntryLinkType.goal,
      ),
    ).called(1);
  });

  test('a refused or throwing link write answers false', () async {
    when(
      () => persistence.createLink(
        fromId: 'goal',
        toId: 'refused',
        linkType: EntryLinkType.goal,
      ),
    ).thenAnswer((_) async => false);
    when(
      () => persistence.createLink(
        fromId: 'goal',
        toId: 'throws',
        linkType: EntryLinkType.goal,
      ),
    ).thenThrow(StateError('db'));

    expect(await repository.link(goalId: 'goal', taskId: 'refused'), isFalse);
    expect(await repository.link(goalId: 'goal', taskId: 'throws'), isFalse);
  });

  test('unlink removes only the goal link, and reports a failure', () async {
    expect(await repository.unlink(goalId: 'goal', taskId: 'task'), isTrue);
    verify(
      () => journal.removeTypedLink(
        fromId: 'goal',
        toId: 'task',
        linkType: 'GoalLink',
      ),
    ).called(1);

    when(
      () => journal.removeTypedLink(
        fromId: 'goal',
        toId: 'stuck',
        linkType: 'GoalLink',
      ),
    ).thenThrow(StateError('db'));
    expect(await repository.unlink(goalId: 'goal', taskId: 'stuck'), isFalse);
  });

  group('setGoals', () {
    test('writes only the difference', () async {
      final landed = await repository.setGoals(
        taskId: 'task',
        currentIds: {'kept', 'dropped'},
        goalIds: {'kept', 'added'},
      );

      expect(landed, isTrue);
      verify(
        () => persistence.createLink(
          fromId: 'added',
          toId: 'task',
          linkType: EntryLinkType.goal,
        ),
      ).called(1);
      verify(
        () => journal.removeTypedLink(
          fromId: 'dropped',
          toId: 'task',
          linkType: 'GoalLink',
        ),
      ).called(1);
      verifyNoMoreInteractions(persistence);
      verifyNoMoreInteractions(journal);
    });

    test(
      'one failed write does not stop the others, and is reported',
      () async {
        when(
          () => persistence.createLink(
            fromId: 'refused',
            toId: 'task',
            linkType: EntryLinkType.goal,
          ),
        ).thenAnswer((_) async => false);

        final landed = await repository.setGoals(
          taskId: 'task',
          currentIds: {'dropped'},
          goalIds: {'refused', 'added'},
        );

        expect(landed, isFalse);
        verify(
          () => persistence.createLink(
            fromId: 'added',
            toId: 'task',
            linkType: EntryLinkType.goal,
          ),
        ).called(1);
        verify(
          () => journal.removeTypedLink(
            fromId: 'dropped',
            toId: 'task',
            linkType: 'GoalLink',
          ),
        ).called(1);
      },
    );
  });
}
