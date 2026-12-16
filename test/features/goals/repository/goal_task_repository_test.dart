import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/logic/entry_link_creation.dart';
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
    when(() => journal.updateLink(any())).thenAnswer((_) async => true);
    when(() => db.goalLinkTargets(any())).thenAnswer((_) async => {});
    when(
      () => db.linksBetween(any(), any(), type: any(named: 'type')),
    ).thenAnswer((_) async => []);
  });

  EntryLink basicLink(String id, {DateTime? deletedAt}) => EntryLink.basic(
    id: id,
    fromId: 'goal',
    toId: 'task',
    createdAt: DateTime(2027),
    updatedAt: DateTime(2027),
    vectorClock: null,
    deletedAt: deletedAt,
  );

  test('linkedIds reads every id the goal links to', () async {
    when(() => db.goalLinkTargets('goal')).thenAnswer(
      (_) async => {'shown', 'private'},
    );

    expect(await repository.linkedIds('goal'), {'shown', 'private'});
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

  test(
    'a link that is already live stands, though nothing was written',
    () async {
      when(
        () => persistence.createLink(
          fromId: 'goal',
          toId: 'synced',
          linkType: EntryLinkType.goal,
        ),
      ).thenAnswer((_) async => false);
      when(() => db.goalLinkTargets('goal'))
          .thenAnswer((_) async => {'synced'});

      expect(await repository.link(goalId: 'goal', taskId: 'synced'), isTrue);
    },
  );

  test('unlink also removes a goal link an older build stored as a basic '
      'one, and leaves every other basic link alone', () async {
    final folded = basicLink(
      entryLinkId(fromId: 'goal', toId: 'task', type: 'GoalLink'),
    );
    final removedBefore = basicLink(folded.id, deletedAt: DateTime(2027, 2));
    final unrelated = basicLink('some-other-basic-link');
    when(
      () => db.linksBetween('goal', 'task', type: 'BasicLink'),
    ).thenAnswer((_) async => [unrelated, folded]);

    expect(await repository.unlink(goalId: 'goal', taskId: 'task'), isTrue);

    final written = verify(
      () => journal.updateLink(captureAny()),
    ).captured.cast<EntryLink>();
    expect(written, hasLength(1));
    expect(written.single.id, folded.id);
    expect(written.single.deletedAt, isNotNull);
    expect(written.single.hidden, isTrue);

    // One removed earlier is not written again.
    clearInteractions(journal);
    when(
      () => db.linksBetween('goal', 'task', type: 'BasicLink'),
    ).thenAnswer((_) async => [removedBefore]);
    expect(await repository.unlink(goalId: 'goal', taskId: 'task'), isTrue);
    verifyNever(() => journal.updateLink(any()));
  });

  test('unlink answers false while the link is still live', () async {
    // The removal was refused: a newer version of the link landed first.
    when(
      () => journal.removeTypedLink(
        fromId: 'goal',
        toId: 'task',
        linkType: 'GoalLink',
      ),
    ).thenAnswer((_) async => 0);
    when(() => db.goalLinkTargets('goal')).thenAnswer((_) async => {'task'});

    expect(await repository.unlink(goalId: 'goal', taskId: 'task'), isFalse);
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
