import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/features/tasks/state/task_from_voice_note.dart';
import 'package:lotti/features/tasks/state/task_list_creation_category.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';
import '../../agents/test_utils.dart';

void main() {
  late MockTaskCreator creator;
  late MockPersistenceLogic persistence;
  late MockJournalRepository journal;
  late MockJournalDb journalDb;
  late MockTaskAgentService agents;
  late MockDomainLogger logger;
  String? taskListCategory;

  JournalAudio note({String? categoryId}) => testAudioEntry.copyWith(
    meta: testAudioEntry.meta.copyWith(categoryId: categoryId),
  );

  Task taskIn(String? categoryId) => testTask.copyWith(
    meta: testTask.meta.copyWith(id: 'new-task', categoryId: categoryId),
  );

  setUp(() async {
    await setUpTestGetIt(
      additionalSetup: () {
        getIt.registerSingleton<EntitiesCacheService>(
          MockEntitiesCacheService(),
        );
      },
    );
    creator = MockTaskCreator();
    persistence = MockPersistenceLogic();
    journal = MockJournalRepository();
    journalDb = MockJournalDb();
    when(
      () => journal.deleteJournalEntity(any()),
    ).thenAnswer((_) async => true);
    agents = MockTaskAgentService();
    logger = MockDomainLogger();
    taskListCategory = null;
    when(
      () => creator.createTask(
        categoryId: any(named: 'categoryId'),
        inheritContextFrom: any(named: 'inheritContextFrom'),
      ),
    ).thenAnswer(
      (invocation) async =>
          taskIn(invocation.namedArguments[#categoryId] as String?),
    );
    when(
      () => persistence.createLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
      ),
    ).thenAnswer((_) async => true);
    when(
      () => agents.createTaskAgent(
        taskId: any(named: 'taskId'),
        templateId: any(named: 'templateId'),
        profileId: any(named: 'profileId'),
        setupOrigin: any(named: 'setupOrigin'),
        setupOriginEntityId: any(named: 'setupOriginEntityId'),
        allowedCategoryIds: any(named: 'allowedCategoryIds'),
        awaitContent: any(named: 'awaitContent'),
        automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
      ),
    ).thenAnswer((_) async => makeTestIdentity(id: 'agent-1'));
  });

  tearDown(tearDownTestGetIt);

  Future<Task?> make(JournalAudio voiceNote) {
    final container = ProviderContainer(
      overrides: [
        taskCreatorProvider.overrideWithValue(creator),
        persistenceLogicProvider.overrideWithValue(persistence),
        journalRepositoryProvider.overrideWithValue(journal),
        journalDbProvider.overrideWithValue(journalDb),
        taskAgentServiceProvider.overrideWithValue(agents),
        domainLoggerProvider.overrideWithValue(logger),
        taskListCreationCategoryProvider.overrideWithValue(
          () async => taskListCategory,
        ),
      ],
    );
    addTearDown(container.dispose);
    return container.read(Provider(taskFromVoiceNote))(voiceNote);
  }

  void categoryHasAgent(String categoryId) {
    final cache = getIt<EntitiesCacheService>() as MockEntitiesCacheService;
    when(() => cache.getCategoryById(categoryId)).thenReturn(
      CategoryDefinition(
        id: categoryId,
        name: 'Colony',
        private: false,
        active: true,
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: null,
        defaultTemplateId: 'template-1',
      ),
    );
  }

  test("makes a task in the note's category, holds the note under it and "
      "gives it the category's agent", () async {
    categoryHasAgent('cat-note');
    taskListCategory = 'cat-list';
    final voiceNote = note(categoryId: 'cat-note');

    final task = await make(voiceNote);

    expect(task?.meta.id, 'new-task');
    verify(
      () => creator.createTask(
        categoryId: 'cat-note',
        inheritContextFrom: voiceNote.meta.id,
      ),
    ).called(1);
    // The task holds the note, not the other way round.
    verify(
      () => persistence.createLink(
        fromId: 'new-task',
        toId: voiceNote.meta.id,
      ),
    ).called(1);
    verify(
      () => agents.createTaskAgent(
        taskId: 'new-task',
        templateId: 'template-1',
        profileId: any(named: 'profileId'),
        setupOrigin: any(named: 'setupOrigin'),
        setupOriginEntityId: 'cat-note',
        allowedCategoryIds: {'cat-note'},
        awaitContent: any(named: 'awaitContent'),
        automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
      ),
    ).called(1);
  });

  test("a note without a category takes the task list's", () async {
    taskListCategory = 'cat-list';

    await make(note());

    verify(
      () => creator.createTask(
        categoryId: 'cat-list',
        inheritContextFrom: any(named: 'inheritContextFrom'),
      ),
    ).called(1);
  });

  test('a note without a category makes a plain task when the task list '
      'has none either', () async {
    final task = await make(note());

    expect(task, isNotNull);
    verify(
      () => creator.createTask(
        inheritContextFrom: any(named: 'inheritContextFrom'),
      ),
    ).called(1);
    verifyNever(
      () => agents.createTaskAgent(
        taskId: any(named: 'taskId'),
        templateId: any(named: 'templateId'),
        profileId: any(named: 'profileId'),
        setupOrigin: any(named: 'setupOrigin'),
        setupOriginEntityId: any(named: 'setupOriginEntityId'),
        allowedCategoryIds: any(named: 'allowedCategoryIds'),
        awaitContent: any(named: 'awaitContent'),
        automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
      ),
    );
  });

  test('returns nothing and links nothing when no task was made', () async {
    when(
      () => creator.createTask(
        categoryId: any(named: 'categoryId'),
        inheritContextFrom: any(named: 'inheritContextFrom'),
      ),
    ).thenAnswer((_) async => null);

    expect(await make(note(categoryId: 'cat-note')), isNull);
    verifyNever(
      () => persistence.createLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
      ),
    );
  });

  test('takes the task back and reports failure when the note could not '
      'be linked', () async {
    when(
      () => persistence.createLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
      ),
    ).thenAnswer((_) async => false);
    final voiceNote = note(categoryId: 'cat-note');
    categoryHasAgent('cat-note');

    expect(await make(voiceNote), isNull);

    // Nothing is left for a second attempt to duplicate.
    verify(() => journal.deleteJournalEntity('new-task')).called(1);
    verifyNever(
      () => logger.log(
        LogDomain.tasks,
        any(that: contains('could not be removed')),
        subDomain: any(named: 'subDomain'),
        level: any(named: 'level'),
      ),
    );
    verifyNever(
      () => agents.createTaskAgent(
        taskId: any(named: 'taskId'),
        templateId: any(named: 'templateId'),
        profileId: any(named: 'profileId'),
        setupOrigin: any(named: 'setupOrigin'),
        setupOriginEntityId: any(named: 'setupOriginEntityId'),
        allowedCategoryIds: any(named: 'allowedCategoryIds'),
        awaitContent: any(named: 'awaitContent'),
        automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
      ),
    );
    final message =
        verify(
              () => logger.log(
                LogDomain.tasks,
                captureAny(),
                subDomain: 'voiceNoteInbox',
                level: InsightLevel.warn,
              ),
            ).captured.single
            as String;
    expect(message, contains('new-task'));
    expect(message, contains(voiceNote.meta.id));
  });

  test(
    'says so in the log when the half-made task could not be removed',
    () async {
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
        ),
      ).thenAnswer((_) async => false);
      when(
        () => journal.deleteJournalEntity(any()),
      ).thenAnswer((_) async => false);

      expect(await make(note()), isNull);

      verify(
        () => logger.log(
          LogDomain.tasks,
          any(that: contains('could not be removed')),
          subDomain: 'voiceNoteInbox',
          level: InsightLevel.warn,
        ),
      ).called(1);
    },
  );

  for (final (name, deletion) in <(String, Future<bool> Function())>[
    ('is refused', () async => false),
    ('throws', () async => throw StateError('still gone')),
  ]) {
    test('a retry links the task that could not be removed when the '
        'removal $name, instead of making another', () async {
      var linkWorks = false;
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
        ),
      ).thenAnswer((_) async => linkWorks);
      when(
        () => journal.deleteJournalEntity(any()),
      ).thenAnswer((_) => deletion());
      final container = ProviderContainer(
        overrides: [
          taskCreatorProvider.overrideWithValue(creator),
          persistenceLogicProvider.overrideWithValue(persistence),
          journalRepositoryProvider.overrideWithValue(journal),
          journalDbProvider.overrideWithValue(journalDb),
          taskAgentServiceProvider.overrideWithValue(agents),
          domainLoggerProvider.overrideWithValue(logger),
          taskListCreationCategoryProvider.overrideWithValue(
            () async => null,
          ),
        ],
      );
      addTearDown(container.dispose);
      final convert = container.read(Provider(taskFromVoiceNote));
      final voiceNote = note();

      expect(await convert(voiceNote), isNull);
      linkWorks = true;
      when(
        () => journalDb.journalEntityById('new-task'),
      ).thenAnswer((_) async => taskIn(null));
      final task = await convert(voiceNote);

      expect(task?.meta.id, 'new-task');
      verify(
        () => creator.createTask(
          categoryId: any(named: 'categoryId'),
          inheritContextFrom: any(named: 'inheritContextFrom'),
        ),
      ).called(1);
      verify(
        () => persistence.createLink(
          fromId: 'new-task',
          toId: voiceNote.meta.id,
        ),
      ).called(2);
    });
  }

  test('a task that could not be removed but is gone all the same is '
      'replaced on the retry, not linked', () async {
    var linkWorks = false;
    when(
      () => persistence.createLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
      ),
    ).thenAnswer((_) async => linkWorks);
    when(
      () => journal.deleteJournalEntity(any()),
    ).thenAnswer((_) async => false);
    when(
      () => journalDb.journalEntityById(any()),
    ).thenAnswer((_) async => null);
    final container = ProviderContainer(
      overrides: [
        taskCreatorProvider.overrideWithValue(creator),
        persistenceLogicProvider.overrideWithValue(persistence),
        journalRepositoryProvider.overrideWithValue(journal),
        journalDbProvider.overrideWithValue(journalDb),
        taskAgentServiceProvider.overrideWithValue(agents),
        domainLoggerProvider.overrideWithValue(logger),
        taskListCreationCategoryProvider.overrideWithValue(() async => null),
      ],
    );
    addTearDown(container.dispose);
    final convert = container.read(Provider(taskFromVoiceNote));

    expect(await convert(note()), isNull);
    linkWorks = true;
    expect(await convert(note()), isNotNull);

    verify(
      () => creator.createTask(
        categoryId: any(named: 'categoryId'),
        inheritContextFrom: any(named: 'inheritContextFrom'),
      ),
    ).called(2);
  });

  test('a remembered task survives a failed look-up and is linked on the '
      'attempt after', () async {
    var linkWorks = false;
    when(
      () => persistence.createLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
      ),
    ).thenAnswer((_) async => linkWorks);
    when(
      () => journal.deleteJournalEntity(any()),
    ).thenAnswer((_) async => false);
    final container = ProviderContainer(
      overrides: [
        taskCreatorProvider.overrideWithValue(creator),
        persistenceLogicProvider.overrideWithValue(persistence),
        journalRepositoryProvider.overrideWithValue(journal),
        journalDbProvider.overrideWithValue(journalDb),
        taskAgentServiceProvider.overrideWithValue(agents),
        domainLoggerProvider.overrideWithValue(logger),
        taskListCreationCategoryProvider.overrideWithValue(() async => null),
      ],
    );
    addTearDown(container.dispose);
    final convert = container.read(Provider(taskFromVoiceNote));

    expect(await convert(note()), isNull);
    linkWorks = true;
    when(
      () => journalDb.journalEntityById(any()),
    ).thenAnswer((_) async => throw StateError('database is locked'));
    await expectLater(convert(note()), throwsStateError);

    when(
      () => journalDb.journalEntityById(any()),
    ).thenAnswer((_) async => taskIn(null));
    expect(await convert(note()), isNotNull);

    // One task throughout: the failed look-up did not cost the memory of it.
    verify(
      () => creator.createTask(
        categoryId: any(named: 'categoryId'),
        inheritContextFrom: any(named: 'inheritContextFrom'),
      ),
    ).called(1);
  });

  test('takes the task back when linking throws, and when taking it back '
      'throws too reports failure all the same', () async {
    when(
      () => persistence.createLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
      ),
    ).thenAnswer((_) async => throw StateError('db gone'));
    when(
      () => journal.deleteJournalEntity(any()),
    ).thenAnswer((_) async => throw StateError('still gone'));

    expect(await make(note()), isNull);

    verify(() => journal.deleteJournalEntity('new-task')).called(1);
    final errors = verify(
      () => logger.error(
        LogDomain.tasks,
        captureAny<Object>(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'voiceNoteInbox',
        message: any(named: 'message'),
      ),
    ).captured;
    expect(errors.map((error) => '$error'), [
      contains('db gone'),
      contains('still gone'),
    ]);
  });
}
