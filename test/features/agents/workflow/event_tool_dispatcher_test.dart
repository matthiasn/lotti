import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/workflow/event_tool_dispatcher.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/logging_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../relationships/helpers/test_people.dart';
import '../test_data/entity_factories.dart';

void main() {
  late MockJournalDb mockJournalDb;
  late MockJournalRepository mockJournalRepository;
  late MockPersistenceLogic mockPersistenceLogic;
  late MockEntitiesCacheService mockCache;
  late EventToolDispatcher dispatcher;

  const eventId = 'event-1';
  const categoryId = 'cat-1';
  final now = DateTime(2026, 6, 20, 19, 30);

  Metadata meta(String id, {String? categoryId}) => Metadata(
    id: id,
    createdAt: now,
    updatedAt: now,
    dateFrom: now,
    dateTo: now,
    categoryId: categoryId,
  );

  final eventEntity = JournalEntity.event(
    meta: meta(eventId, categoryId: categoryId),
    data: const EventData(
      title: 'Trip',
      stars: 0,
      status: EventStatus.completed,
    ),
  );

  final category = CategoryDefinition(
    id: categoryId,
    name: 'Travel',
    private: false,
    active: true,
    createdAt: now,
    updatedAt: now,
    vectorClock: null,
    defaultProfileId: 'profile-1',
  );

  final createdTask = Task(
    meta: meta('task-9'),
    data: TaskData(
      title: 'Share the album',
      status: TaskStatus.open(id: 's', createdAt: now, utcOffset: 0),
      dateFrom: now,
      dateTo: now,
      statusHistory: const [],
    ),
  );

  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(const EntryText(plainText: ''));
    registerFallbackValue(
      TaskData(
        title: '',
        status: TaskStatus.open(id: 's', createdAt: now, utcOffset: 0),
        dateFrom: now,
        dateTo: now,
        statusHistory: const [],
      ),
    );
  });

  setUp(() {
    mockJournalDb = MockJournalDb();
    mockJournalRepository = MockJournalRepository();
    mockPersistenceLogic = MockPersistenceLogic();
    mockCache = MockEntitiesCacheService();
    dispatcher = EventToolDispatcher(
      journalDb: mockJournalDb,
      journalRepository: mockJournalRepository,
      persistenceLogic: mockPersistenceLogic,
      entitiesCacheService: mockCache,
    );

    when(
      () => mockJournalRepository.getJournalEntityById(eventId),
    ).thenAnswer((_) async => eventEntity);
    when(() => mockCache.getCategoryById(categoryId)).thenReturn(category);
    when(
      () => mockJournalDb.journalEntityMapForIdsIncludingDeleted(any()),
    ).thenAnswer((_) async => const {});
    // A task found by its derived id reads as deleted unless a test says
    // otherwise.
    when(
      () => mockJournalDb.journalEntityById(any()),
    ).thenAnswer((_) async => null);
  });

  test('suggest_follow_up_task creates a task linked to the event', () async {
    when(
      () => mockPersistenceLogic.createTaskEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) async => createdTask);

    final result = await dispatcher.dispatch(
      EventAgentToolNames.suggestFollowUpTask,
      {'title': '  Share the album  ', 'notes': 'Everyone asked.'},
      eventId,
    );

    expect(result.success, isTrue);
    expect(result.mutatedEntityId, 'task-9');

    final captured = verify(
      () => mockPersistenceLogic.createTaskEntry(
        data: captureAny(named: 'data'),
        entryText: captureAny(named: 'entryText'),
        linkedId: captureAny(named: 'linkedId'),
        categoryId: captureAny(named: 'categoryId'),
      ),
    ).captured;
    final data = captured[0] as TaskData;
    final entryText = captured[1] as EntryText;
    expect(data.title, 'Share the album'); // trimmed
    expect(data.profileId, 'profile-1'); // inherited from the category
    expect(entryText.plainText, 'Everyone asked.');
    expect(captured[2], eventId); // linkedId links the task to the event
    expect(captured[3], categoryId);
  });

  test("the follow-up task gets its category's default agent, as every "
      'other way of making a task does', () async {
    final agents = MockTaskAgentService();
    when(
      () => agents.createTaskAgent(
        taskId: any(named: 'taskId'),
        allowedCategoryIds: any(named: 'allowedCategoryIds'),
        templateId: any(named: 'templateId'),
        profileId: any(named: 'profileId'),
        setupOrigin: any(named: 'setupOrigin'),
        setupOriginEntityId: any(named: 'setupOriginEntityId'),
        awaitContent: any(named: 'awaitContent'),
        automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
      ),
    ).thenAnswer((_) async => makeTestIdentity());
    when(
      () => mockCache.getCategoryById(categoryId),
    ).thenReturn(category.copyWith(defaultTemplateId: 'template-1'));
    when(
      () => mockPersistenceLogic.createTaskEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer(
      (_) async => createdTask.copyWith(
        meta: meta('task-9', categoryId: categoryId),
      ),
    );

    final result =
        await EventToolDispatcher(
          journalDb: mockJournalDb,
          journalRepository: mockJournalRepository,
          persistenceLogic: mockPersistenceLogic,
          entitiesCacheService: mockCache,
          taskAgentService: agents,
        ).dispatch(
          EventAgentToolNames.suggestFollowUpTask,
          {'title': 'Share the album'},
          eventId,
        );

    expect(result.success, isTrue);
    verify(
      () => agents.createTaskAgent(
        taskId: 'task-9',
        allowedCategoryIds: {categoryId},
        templateId: 'template-1',
        profileId: 'profile-1',
        setupOrigin: any(named: 'setupOrigin'),
        setupOriginEntityId: categoryId,
        awaitContent: any(named: 'awaitContent'),
        automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
      ),
    ).called(1);
  });

  test('an agent that cannot be started is logged, and the follow-up task '
      'still made', () async {
    final agents = MockTaskAgentService();
    when(
      () => agents.createTaskAgent(
        taskId: any(named: 'taskId'),
        allowedCategoryIds: any(named: 'allowedCategoryIds'),
        templateId: any(named: 'templateId'),
        profileId: any(named: 'profileId'),
        setupOrigin: any(named: 'setupOrigin'),
        setupOriginEntityId: any(named: 'setupOriginEntityId'),
        awaitContent: any(named: 'awaitContent'),
        automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
      ),
    ).thenThrow(StateError('agents down'));
    final logger = MockDomainLogger();
    when(
      () => mockCache.getCategoryById(categoryId),
    ).thenReturn(category.copyWith(defaultTemplateId: 'template-1'));
    when(
      () => mockPersistenceLogic.createTaskEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer(
      (_) async => createdTask.copyWith(
        meta: meta('task-9', categoryId: categoryId),
      ),
    );

    final result =
        await EventToolDispatcher(
          journalDb: mockJournalDb,
          journalRepository: mockJournalRepository,
          persistenceLogic: mockPersistenceLogic,
          entitiesCacheService: mockCache,
          domainLogger: logger,
          taskAgentService: agents,
        ).dispatch(
          EventAgentToolNames.suggestFollowUpTask,
          {'title': 'Share the album'},
          eventId,
        );

    expect(result.success, isTrue);
    expect(result.mutatedEntityId, 'task-9');
    verify(
      () => logger.error(
        LogDomain.agentWorkflow,
        isA<StateError>(),
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: 'event-followup',
        message: 'Could not assign the category agent to a follow-up task',
      ),
    ).called(1);
  });

  test(
    'logs the follow-up creation when a domain logger is configured',
    () async {
      final loggingDispatcher = EventToolDispatcher(
        journalDb: mockJournalDb,
        journalRepository: mockJournalRepository,
        persistenceLogic: mockPersistenceLogic,
        entitiesCacheService: mockCache,
        domainLogger: DomainLogger(loggingService: LoggingService())
          ..enabledDomains.add(LogDomain.agentRuntime),
      );
      when(
        () => mockPersistenceLogic.createTaskEntry(
          data: any(named: 'data'),
          entryText: any(named: 'entryText'),
          linkedId: any(named: 'linkedId'),
          categoryId: any(named: 'categoryId'),
        ),
      ).thenAnswer((_) async => createdTask);

      final result = await loggingDispatcher.dispatch(
        EventAgentToolNames.suggestFollowUpTask,
        {'title': 'Share the album'},
        eventId,
      );

      expect(result.success, isTrue);
      expect(result.mutatedEntityId, 'task-9');
    },
  );

  test('rejects an empty title and creates nothing', () async {
    final result = await dispatcher.dispatch(
      EventAgentToolNames.suggestFollowUpTask,
      {'title': '   '},
      eventId,
    );

    expect(result.success, isFalse);
    verifyNever(
      () => mockPersistenceLogic.createTaskEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    );
  });

  test('reports failure when task creation returns null', () async {
    when(
      () => mockPersistenceLogic.createTaskEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) async => null);

    final result = await dispatcher.dispatch(
      EventAgentToolNames.suggestFollowUpTask,
      {'title': 'X'},
      eventId,
    );

    expect(result.success, isFalse);
    expect(result.errorMessage, contains('Task creation failed'));
  });

  test('rejects an unknown tool', () async {
    final result = await dispatcher.dispatch('set_event_cover', {}, eventId);

    expect(result.success, isFalse);
    expect(result.output, contains('Unknown tool'));
  });

  // Defense-in-depth for the human-only rating/cover invariant: even if a
  // foreign tool name somehow reached the event dispatcher (it cannot — the
  // strategy only persists `eventDeferredTools`), the dispatcher refuses every
  // tool except suggest_follow_up_task and never touches the event entity.
  for (final foreign in const [
    'set_event_status',
    'set_event_rating',
    'set_event_cover',
    'set_task_status',
    'update_project_status',
    'update_report',
    'create_task',
  ]) {
    test(
      'refuses the non-follow-up tool "$foreign" and creates nothing',
      () async {
        final result = await dispatcher.dispatch(foreign, {'x': 1}, eventId);

        expect(result.success, isFalse);
        verifyNever(
          () => mockPersistenceLogic.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
          ),
        );
      },
    );
  }

  test('refuses to create a task when the event is gone', () async {
    when(
      () => mockJournalRepository.getJournalEntityById(eventId),
    ).thenAnswer((_) async => null);

    final result = await dispatcher.dispatch(
      EventAgentToolNames.suggestFollowUpTask,
      {'title': 'X'},
      eventId,
    );

    expect(result.success, isFalse);
    expect(result.errorMessage, contains('Event missing or deleted'));
    verifyNever(
      () => mockPersistenceLogic.createTaskEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    );
  });

  test('refuses to create a task when the event is soft-deleted', () async {
    final deletedEvent = JournalEntity.event(
      meta: Metadata(
        id: eventId,
        createdAt: now,
        updatedAt: now,
        dateFrom: now,
        dateTo: now,
        categoryId: categoryId,
        deletedAt: now,
      ),
      data: const EventData(
        title: 'Trip',
        stars: 0,
        status: EventStatus.completed,
      ),
    );
    when(
      () => mockJournalRepository.getJournalEntityById(eventId),
    ).thenAnswer((_) async => deletedEvent);

    final result = await dispatcher.dispatch(
      EventAgentToolNames.suggestFollowUpTask,
      {'title': 'X'},
      eventId,
    );

    expect(result.success, isFalse);
    verifyNever(
      () => mockPersistenceLogic.createTaskEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    );
  });

  group('suggest_person', () {
    final pip = makeTestPerson(id: 'pip', title: 'Pip Penguin');

    void stubEntities({JournalEntity? person}) {
      when(
        () => mockJournalRepository.getJournalEntityById(eventId),
      ).thenAnswer((_) async => eventEntity);
      when(
        () => mockJournalRepository.getJournalEntityById('pip'),
      ).thenAnswer((_) async => person);
    }

    // No link stored unless a test says otherwise.
    setUp(() {
      when(
        () => mockJournalDb.linksBetween(
          any(),
          any(),
          type: any(named: 'type'),
        ),
      ).thenAnswer((_) async => []);
    });

    Future<ToolExecutionResult> accept() => dispatcher.dispatch(
      EventAgentToolNames.suggestPerson,
      {'personId': 'pip', 'personName': 'Pip Penguin'},
      eventId,
    );

    test("puts the event on the person's timeline", () async {
      stubEntities(person: pip);
      when(
        () => mockPersistenceLogic.createLink(
          fromId: 'pip',
          toId: eventId,
          linkType: EntryLinkType.relationship,
        ),
      ).thenAnswer((_) async => true);

      final result = await accept();

      expect(result.success, isTrue);
      expect(result.output, 'Added Pip Penguin to the event');
      expect(result.mutatedEntityId, eventId);
    });

    test('logs the link under the event-person subdomain', () async {
      final logger = MockDomainLogger();
      final logging = EventToolDispatcher(
        journalDb: mockJournalDb,
        journalRepository: mockJournalRepository,
        persistenceLogic: mockPersistenceLogic,
        entitiesCacheService: mockCache,
        domainLogger: logger,
      );
      stubEntities(person: pip);
      when(
        () => mockPersistenceLogic.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      ).thenAnswer((_) async => true);

      await logging.dispatch(
        EventAgentToolNames.suggestPerson,
        const {'personId': 'pip'},
        eventId,
      );

      verify(
        () => logger.log(
          LogDomain.agentRuntime,
          any(that: contains('linked person')),
          subDomain: 'event-person',
        ),
      ).called(1);
    });

    test('a link already there counts as done', () async {
      stubEntities(person: pip);
      when(
        () => mockPersistenceLogic.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      ).thenAnswer((_) async => false);
      when(
        () => mockJournalDb.linksBetween(
          'pip',
          eventId,
          type: 'RelationshipLink',
        ),
      ).thenAnswer(
        (_) async => [
          EntryLink.relationship(
            id: 'l',
            fromId: 'pip',
            toId: eventId,
            createdAt: now,
            updatedAt: now,
            vectorClock: null,
          ),
        ],
      );

      expect((await accept()).success, isTrue);
    });

    group('a link the user hid', () {
      final hidden = EntryLink.relationship(
        id: 'hidden-link',
        fromId: 'pip',
        toId: eventId,
        createdAt: now,
        updatedAt: now,
        vectorClock: null,
        hidden: true,
      );

      setUp(() {
        stubEntities(person: pip);
        // ensureLink counts the hidden link as there.
        when(
          () => mockPersistenceLogic.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: any(named: 'linkType'),
          ),
        ).thenAnswer((_) async => false);
        when(
          () => mockJournalDb.linksBetween(
            'pip',
            eventId,
            type: 'RelationshipLink',
          ),
        ).thenAnswer((_) async => [hidden]);
      });

      test('is shown again, so the person lands on the event', () async {
        when(
          () => mockJournalRepository.changeLink(any(), any()),
        ).thenAnswer((_) async => true);

        final result = await accept();

        expect(result.success, isTrue);
        final change =
            verify(
                  () => mockJournalRepository.changeLink(
                    'hidden-link',
                    captureAny(),
                  ),
                ).captured.single
                as EntryLink Function(EntryLink);
        expect(change(hidden).hidden, isFalse);
      });

      test('fails, retryably, when it cannot be shown', () async {
        when(
          () => mockJournalRepository.changeLink(any(), any()),
        ).thenAnswer((_) async => false);

        final result = await accept();

        expect(result.success, isFalse);
        expect(result.errorMessage, 'Person link failed');
      });
    });

    test('fails, retryably, when the link cannot be written', () async {
      stubEntities(person: pip);
      when(
        () => mockPersistenceLogic.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      ).thenAnswer((_) async => false);
      when(
        () => mockJournalDb.linksBetween(
          any(),
          any(),
          type: any(named: 'type'),
        ),
      ).thenAnswer((_) async => []);

      final result = await accept();

      expect(result.success, isFalse);
      expect(result.errorMessage, 'Person link failed');
    });

    test('refuses while the person is gone, linking nothing', () async {
      stubEntities(
        person: pip.copyWith(meta: pip.meta.copyWith(deletedAt: now)),
      );

      final result = await accept();

      expect(result.success, isFalse);
      expect(result.errorMessage, 'Person missing or deleted; not linked');
      verifyNever(
        () => mockPersistenceLogic.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      );
    });

    test('refuses an id that is not a person', () async {
      stubEntities(person: eventEntity);

      expect((await accept()).success, isFalse);
    });

    test('refuses while the event is gone', () async {
      when(
        () => mockJournalRepository.getJournalEntityById(eventId),
      ).thenAnswer((_) async => null);

      final result = await accept();

      expect(result.success, isFalse);
      expect(
        result.errorMessage,
        'Event missing or deleted; person not linked',
      );
    });

    test('refuses a missing person id', () async {
      final result = await dispatcher.dispatch(
        EventAgentToolNames.suggestPerson,
        const {'personId': ' '},
        eventId,
      );

      expect(result.success, isFalse);
      expect(result.errorMessage, 'Missing personId');
    });
  });

  group('suggest_event_duration', () {
    final start = DateTime(2026, 6, 20, 15);
    final end = DateTime(2026, 6, 20, 18, 15);

    Future<bool> write() => mockJournalRepository.updateJournalEntityDate(
      eventId,
      dateFrom: any(named: 'dateFrom'),
      dateTo: any(named: 'dateTo'),
    );

    Future<ToolExecutionResult> accept([Map<String, dynamic>? args]) =>
        dispatcher.dispatch(
          EventAgentToolNames.suggestEventDuration,
          args ??
              {
                'startTime': start.toIso8601String(),
                'endTime': end.toIso8601String(),
                'rationale': 'x',
              },
          eventId,
        );

    setUp(() => when(write).thenAnswer((_) async => true));

    test("sets the event's start and end on confirm", () async {
      final logger = MockDomainLogger();
      dispatcher = EventToolDispatcher(
        journalDb: mockJournalDb,
        journalRepository: mockJournalRepository,
        persistenceLogic: mockPersistenceLogic,
        entitiesCacheService: mockCache,
        domainLogger: logger,
      );

      final result = await accept();

      verify(
        () => logger.log(
          LogDomain.agentRuntime,
          any(that: contains('set the suggested time')),
          subDomain: 'event-duration',
        ),
      ).called(1);

      expect(result.success, isTrue);
      expect(result.mutatedEntityId, eventId);
      verify(
        () => mockJournalRepository.updateJournalEntityDate(
          eventId,
          dateFrom: start,
          dateTo: end,
        ),
      ).called(1);
    });

    test('refuses a time it cannot read, writing nothing', () async {
      for (final args in <Map<String, dynamic>>[
        {'startTime': start.toIso8601String()},
        {'startTime': 'noon', 'endTime': end.toIso8601String()},
        {
          'startTime': end.toIso8601String(),
          'endTime': start.toIso8601String(),
        },
      ]) {
        final result = await accept(args);
        expect(result.success, isFalse);
        expect(result.errorMessage, 'Missing or invalid event time');
      }
      verifyNever(write);
    });

    test('refuses while the event is gone, writing nothing', () async {
      when(
        () => mockJournalRepository.getJournalEntityById(eventId),
      ).thenAnswer((_) async => null);

      final result = await accept();

      expect(result.success, isFalse);
      expect(result.errorMessage, contains('time not set'));
      verifyNever(write);
    });

    test('a refused write leaves the suggestion to retry', () async {
      when(write).thenAnswer((_) async => false);

      expect((await accept()).success, isFalse);
    });
  });

  group('suggest_note', () {
    const effect = ChangeEffect(key: 'event-set:1');
    final derivedId = effect.entityId('note');

    Future<ToolExecutionResult> accept([String text = '  We skated.  ']) =>
        dispatcher.dispatch(
          EventAgentToolNames.suggestNote,
          effect.addTo({'text': text}),
          eventId,
        );

    Future<bool?> create() => mockPersistenceLogic.createDbEntity(
      any(),
      linkedId: any(named: 'linkedId'),
    );

    setUp(() {
      when(
        () => mockPersistenceLogic.createMetadata(
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          categoryId: any(named: 'categoryId'),
          uuidV5Input: any(named: 'uuidV5Input'),
        ),
      ).thenAnswer(
        (invocation) async => meta(
          derivedId,
          categoryId: invocation.namedArguments[#categoryId] as String?,
        ),
      );
      when(create).thenAnswer((_) async => true);
      when(
        () => mockPersistenceLogic.createLink(fromId: eventId, toId: derivedId),
      ).thenAnswer((_) async => true);
    });

    test("adds the note to the event's timeline as the user's own, under "
        'the id derived from the item', () async {
      final result = await accept();

      expect(result.success, isTrue);
      expect(result.mutatedEntityId, derivedId);
      final captured = verify(
        () => mockPersistenceLogic.createDbEntity(
          captureAny(),
          linkedId: captureAny(named: 'linkedId'),
        ),
      ).captured;
      final note = captured.first as JournalEntry;
      expect(note.entryText?.plainText, 'We skated.');
      expect(note.meta.categoryId, categoryId);
      // Linked from the event, so it shows on the event's timeline.
      expect(captured.last, eventId);
      final input = verify(
        () => mockPersistenceLogic.createMetadata(
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          categoryId: any(named: 'categoryId'),
          uuidV5Input: captureAny(named: 'uuidV5Input'),
        ),
      ).captured.single;
      expect(input, effect.entityInput('note'));
    });

    test('logs the note under the event-note subdomain', () async {
      final logger = MockDomainLogger();
      dispatcher = EventToolDispatcher(
        journalDb: mockJournalDb,
        journalRepository: mockJournalRepository,
        persistenceLogic: mockPersistenceLogic,
        entitiesCacheService: mockCache,
        domainLogger: logger,
      );

      await accept();

      verify(
        () => logger.log(
          any(),
          any(that: contains('added suggested note')),
          subDomain: 'event-note',
        ),
      ).called(1);
    });

    test(
      'a note stored without its link to the event fails, retryably',
      () async {
        // `createDbEntity` answers true even when its link write failed.
        when(
          () =>
              mockPersistenceLogic.createLink(fromId: eventId, toId: derivedId),
        ).thenAnswer((_) async => false);
        when(
          () => mockJournalDb.linksBetween(
            eventId,
            derivedId,
            type: any(named: 'type'),
          ),
        ).thenAnswer((_) async => const []);

        final result = await accept();

        expect(result.success, isFalse);
        expect(result.nonRetryable, isFalse);
        expect(result.errorMessage, 'Note link failed');
      },
    );

    test('adds nothing when the other device accepted it first', () async {
      when(
        () => mockJournalDb.journalEntityMapForIdsIncludingDeleted([
          derivedId,
        ]),
      ).thenAnswer((_) async => {derivedId: eventEntity});

      final result = await accept();

      expect(result.success, isTrue);
      expect(result.output, 'Note already exists ($derivedId)');
      verifyNever(create);
    });

    test("reports success when the other device's note lands between the "
        'check and the write', () async {
      var lookups = 0;
      when(
        () => mockJournalDb.journalEntityMapForIdsIncludingDeleted([
          derivedId,
        ]),
      ).thenAnswer(
        (_) async => lookups++ == 0 ? const {} : {derivedId: eventEntity},
      );
      when(create).thenAnswer((_) async => false);

      final result = await accept();

      expect(result.success, isTrue);
      expect(result.mutatedEntityId, derivedId);
    });

    test('fails when the write fails and no note exists', () async {
      when(create).thenAnswer((_) async => false);

      final result = await accept();

      expect(result.success, isFalse);
      expect(result.errorMessage, 'Note creation failed');
    });

    test('refuses an empty note, adding nothing', () async {
      final result = await accept('   ');

      expect(result.success, isFalse);
      expect(result.errorMessage, 'Missing or empty note text');
      verifyNever(create);
    });

    test('refuses while the event is gone, adding nothing', () async {
      when(
        () => mockJournalRepository.getJournalEntityById(eventId),
      ).thenAnswer((_) async => null);

      final result = await accept();

      expect(result.success, isFalse);
      expect(result.errorMessage, 'Event missing or deleted; note not added');
      verifyNever(create);
    });
  });

  group('a confirmed proposal (ADR 0075)', () {
    const effect = ChangeEffect(key: 'event-set:0');
    final derivedId = effect.entityId('task');

    Future<ToolExecutionResult> accept() => dispatcher.dispatch(
      EventAgentToolNames.suggestFollowUpTask,
      effect.addTo({'title': 'Share the album'}),
      eventId,
    );

    void stubCreate(Task? created) => when(
      () => mockPersistenceLogic.createTaskEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
        uuidV5Input: any(named: 'uuidV5Input'),
      ),
    ).thenAnswer((_) async => created);

    test('creates the task under the id derived from the item', () async {
      stubCreate(createdTask.copyWith(meta: meta(derivedId)));

      final result = await accept();

      expect(result.success, isTrue);
      expect(result.mutatedEntityId, derivedId);
      final input = verify(
        () => mockPersistenceLogic.createTaskEntry(
          data: any(named: 'data'),
          entryText: any(named: 'entryText'),
          linkedId: any(named: 'linkedId'),
          categoryId: any(named: 'categoryId'),
          uuidV5Input: captureAny(named: 'uuidV5Input'),
        ),
      ).captured.single;
      expect(input, effect.entityInput('task'));
    });

    test(
      'creates nothing when the other device accepted it first, and names '
      'its task',
      () async {
        when(
          () => mockJournalDb.journalEntityMapForIdsIncludingDeleted([
            derivedId,
          ]),
        ).thenAnswer((_) async => {derivedId: createdTask});

        final result = await accept();

        expect(result.success, isTrue);
        expect(result.mutatedEntityId, derivedId);
        verifyNever(
          () => mockPersistenceLogic.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
            uuidV5Input: any(named: 'uuidV5Input'),
          ),
        );
      },
    );

    test(
      "reports success when the other device's task lands between the "
      'check and the write',
      () async {
        var lookups = 0;
        when(
          () => mockJournalDb.journalEntityMapForIdsIncludingDeleted([
            derivedId,
          ]),
        ).thenAnswer(
          (_) async => lookups++ == 0 ? const {} : {derivedId: createdTask},
        );
        // The insert refuses the id the synced task already holds.
        stubCreate(null);

        final result = await accept();

        expect(result.success, isTrue);
        expect(result.mutatedEntityId, derivedId);
        expect(lookups, 2);
      },
    );

    // The app can also have stopped between the task and its agent: a run
    // again starts the category's agent for a task still without one.
    for (final hasAgent in [false, true]) {
      test(
        'a task found from an earlier run '
        '${hasAgent ? 'that has an agent keeps it' : 'gets its category agent'}',
        () async {
          final stored = createdTask.copyWith(
            meta: meta(derivedId, categoryId: categoryId),
          );
          when(
            () => mockJournalDb.journalEntityMapForIdsIncludingDeleted([
              derivedId,
            ]),
          ).thenAnswer((_) async => {derivedId: stored});
          when(
            () => mockJournalDb.journalEntityById(derivedId),
          ).thenAnswer((_) async => stored);
          when(
            () => mockPersistenceLogic.createLink(
              fromId: eventId,
              toId: derivedId,
            ),
          ).thenAnswer((_) async => true);
          when(
            () => mockCache.getCategoryById(categoryId),
          ).thenReturn(category.copyWith(defaultTemplateId: 'template-1'));
          final agents = MockTaskAgentService();
          when(
            () => agents.getTaskAgentForTask(derivedId),
          ).thenAnswer((_) async => hasAgent ? makeTestIdentity() : null);
          when(
            () => agents.createTaskAgent(
              taskId: any(named: 'taskId'),
              allowedCategoryIds: any(named: 'allowedCategoryIds'),
              templateId: any(named: 'templateId'),
              profileId: any(named: 'profileId'),
              setupOrigin: any(named: 'setupOrigin'),
              setupOriginEntityId: any(named: 'setupOriginEntityId'),
              awaitContent: any(named: 'awaitContent'),
              automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
            ),
          ).thenAnswer((_) async => makeTestIdentity());

          final result =
              await EventToolDispatcher(
                journalDb: mockJournalDb,
                journalRepository: mockJournalRepository,
                persistenceLogic: mockPersistenceLogic,
                entitiesCacheService: mockCache,
                taskAgentService: agents,
              ).dispatch(
                EventAgentToolNames.suggestFollowUpTask,
                effect.addTo({'title': 'Share the album'}),
                eventId,
              );

          expect(result.success, isTrue);
          expect(result.mutatedEntityId, derivedId);
          Future<Object?> start() => agents.createTaskAgent(
            taskId: derivedId,
            allowedCategoryIds: {categoryId},
            templateId: 'template-1',
            profileId: any(named: 'profileId'),
            setupOrigin: any(named: 'setupOrigin'),
            setupOriginEntityId: categoryId,
            awaitContent: any(named: 'awaitContent'),
            automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
          );
          if (hasAgent) {
            verifyNever(start);
          } else {
            verify(start).called(1);
          }
        },
      );
    }

    test('a task found from an earlier run whose agent cannot be looked up '
        'is still reported made, and the lookup failure logged', () async {
      when(
        () => mockJournalDb.journalEntityMapForIdsIncludingDeleted([derivedId]),
      ).thenAnswer((_) async => {derivedId: createdTask});
      when(
        () => mockJournalDb.journalEntityById(derivedId),
      ).thenAnswer((_) async => createdTask);
      when(
        () => mockPersistenceLogic.createLink(fromId: eventId, toId: derivedId),
      ).thenAnswer((_) async => true);
      final agents = MockTaskAgentService();
      when(
        () => agents.getTaskAgentForTask(derivedId),
      ).thenThrow(StateError('agents down'));
      final logger = MockDomainLogger();

      final result =
          await EventToolDispatcher(
            journalDb: mockJournalDb,
            journalRepository: mockJournalRepository,
            persistenceLogic: mockPersistenceLogic,
            entitiesCacheService: mockCache,
            domainLogger: logger,
            taskAgentService: agents,
          ).dispatch(
            EventAgentToolNames.suggestFollowUpTask,
            effect.addTo({'title': 'Share the album'}),
            eventId,
          );

      expect(result.success, isTrue);
      expect(result.mutatedEntityId, derivedId);
      verify(
        () => logger.error(
          LogDomain.agentWorkflow,
          isA<StateError>(),
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'event-followup',
          message: 'Could not check the agent of a follow-up task made before',
        ),
      ).called(1);
    });

    // An earlier application can have stopped between the task and its
    // link to the event — the app died — so a run again links a live task
    // and creates nothing (`specs/tla/ChangeDispatchRecovery.tla`,
    // TailOnRerun); a task deleted since is left unlinked.
    for (final live in [true, false]) {
      test('a task found from an earlier run is '
          '${live ? 'linked to the event' : 'left alone, deleted'}', () async {
        when(
          () => mockJournalDb.journalEntityMapForIdsIncludingDeleted([
            derivedId,
          ]),
        ).thenAnswer((_) async => {derivedId: createdTask});
        when(
          () => mockJournalDb.journalEntityById(derivedId),
        ).thenAnswer((_) async => live ? createdTask : null);
        Future<bool> link() =>
            mockPersistenceLogic.createLink(fromId: eventId, toId: derivedId);
        when(link).thenAnswer((_) async => true);

        final result = await accept();

        expect(result.success, isTrue);
        expect(result.mutatedEntityId, derivedId);
        if (live) {
          verify(link).called(1);
        } else {
          verifyNever(link);
        }
        verifyNever(
          () => mockPersistenceLogic.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
            uuidV5Input: any(named: 'uuidV5Input'),
          ),
        );
      });
    }

    test('a task found from an earlier run whose link cannot be written '
        'fails retryably', () async {
      when(
        () => mockJournalDb.journalEntityMapForIdsIncludingDeleted([
          derivedId,
        ]),
      ).thenAnswer((_) async => {derivedId: createdTask});
      when(
        () => mockJournalDb.journalEntityById(derivedId),
      ).thenAnswer((_) async => createdTask);
      when(
        () => mockPersistenceLogic.createLink(fromId: eventId, toId: derivedId),
      ).thenAnswer((_) async => false);
      when(
        () => mockJournalDb.linksBetween(
          eventId,
          derivedId,
          type: any(named: 'type'),
        ),
      ).thenAnswer((_) async => const []);

      final result = await accept();

      expect(result.success, isFalse);
      expect(result.nonRetryable, isFalse);
      expect(result.errorMessage, 'Follow-up task link failed');
    });

    test('still fails when the write fails and no task exists', () async {
      stubCreate(null);

      final result = await accept();

      expect(result.success, isFalse);
      expect(result.errorMessage, 'Task creation failed');
    });
  });
}
