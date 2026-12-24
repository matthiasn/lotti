import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/projects_overview_models.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_log_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/entry_link_creation.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/project_agent_mutation_coordinator.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/agents/test_data/entity_factories.dart';
import '../../features/agents/test_data/link_factories.dart';
import '../../features/categories/test_utils.dart';
import '../../features/projects/test_utils.dart';
import '../../helpers/commit_evaluating_vector_clock_service.dart';
import '../../helpers/fallbacks.dart';
import '../../helpers/service_overrides.dart';
import '../../mocks/mocks.dart';
import '../../widget_test_utils.dart';

class _TransactionTrackingJournalDb extends MockJournalDb {
  new({
    required this.rows,
    this.onTransactionStart,
  });

  final Map<String, JournalDbEntity> rows;
  final void Function()? onTransactionStart;
  bool entityReadInsideTransaction = false;
  bool taskReadInsideTransaction = false;
  bool _insideTransaction = false;
  bool get insideTransaction => _insideTransaction;

  @override
  Future<T> transaction<T>(
    Future<T> Function() action, {
    bool requireNew = false,
  }) async {
    onTransactionStart?.call();
    _insideTransaction = true;
    try {
      return await action();
    } finally {
      _insideTransaction = false;
    }
  }

  @override
  Future<JournalDbEntity?> entityById(String id) async {
    entityReadInsideTransaction |= _insideTransaction;
    return rows[id];
  }

  @override
  Future<JournalEntity?> journalEntityById(String id) async {
    final row = rows[id];
    return row == null ? null : fromDbEntity(row);
  }

  @override
  Future<Set<String>> getTaskIdsForProjects(Set<String> projectIds) async {
    taskReadInsideTransaction |= _insideTransaction;
    return const {};
  }
}

class _RollbackTrackingJournalDb extends MockJournalDb {
  bool rolledBack = false;

  @override
  Future<T> transaction<T>(
    Future<T> Function() action, {
    bool requireNew = false,
  }) async {
    try {
      return await action();
    } catch (_) {
      rolledBack = true;
      rethrow;
    }
  }
}

void main() {
  final testDate = DateTime(2024, 3, 15, 10, 30);

  late MockJournalDb mockDb;
  late MockPersistenceLogic mockPersistence;
  late MockUpdateNotifications mockNotifications;
  late CommitEvaluatingVectorClockService mockVectorClockService;
  late MockEntitiesCacheService mockEntitiesCacheService;
  late MockOutboxService mockOutboxService;
  late StreamController<Set<String>> updateStreamController;
  late ProjectRepository repository;
  late bool hasActiveProjectAgent;

  final projectMeta = Metadata(
    id: 'project-001',
    createdAt: testDate,
    updatedAt: testDate,
    dateFrom: testDate,
    dateTo: testDate,
    categoryId: 'cat-1',
  );

  final projectEntry = ProjectEntry(
    meta: projectMeta,
    data: ProjectData(
      title: 'Test Project',
      status: ProjectStatus.active(
        id: 'status-1',
        createdAt: testDate,
        utcOffset: 60,
      ),
      dateFrom: testDate,
      dateTo: testDate,
    ),
  );

  final taskMeta = Metadata(
    id: 'task-001',
    createdAt: testDate,
    updatedAt: testDate,
    dateFrom: testDate,
    dateTo: testDate,
    categoryId: 'cat-1',
  );

  final taskEntry = Task(
    meta: taskMeta,
    data: TaskData(
      status: TaskStatus.open(
        id: 'ts-1',
        createdAt: testDate,
        utcOffset: 60,
      ),
      dateFrom: testDate,
      dateTo: testDate,
      statusHistory: [],
      title: 'Test Task',
    ),
  );

  final workCategory = CategoryTestUtils.createTestCategory(
    id: 'cat-1',
    name: 'Work',
  );
  final studyCategory = CategoryTestUtils.createTestCategory(
    id: 'cat-2',
    name: 'Study',
  );

  setUpAll(registerAllFallbackValues);

  // setUpTestGetIt pre-registers several core services; tests that need a
  // mock variant swap it in instead of double-registering.
  void reRegister<T extends Object>(T instance) {
    if (getIt.isRegistered<T>()) {
      getIt.unregister<T>();
    }
    getIt.registerSingleton<T>(instance);
  }

  // One live project link per task unless a test says otherwise: the one
  // shown, as `getProjectLinkForTask` is stubbed for [db].
  void stubLiveLinksFromShown(MockJournalDb db) {
    when(() => db.getLiveProjectLinksForTask(any())).thenAnswer((
      invocation,
    ) async {
      final shown = await db.getProjectLinkForTask(
        invocation.positionalArguments.first as String,
      );
      return [?shown];
    });
  }

  setUp(() async {
    mockDb = MockJournalDb();
    mockPersistence = MockPersistenceLogic();
    mockNotifications = MockUpdateNotifications();
    mockVectorClockService = CommitEvaluatingVectorClockService();
    mockEntitiesCacheService = MockEntitiesCacheService();
    mockOutboxService = MockOutboxService();
    updateStreamController = StreamController<Set<String>>.broadcast();
    hasActiveProjectAgent = false;

    // Register OutboxService via the central helper (used by
    // _enqueueLinkSync); setUpTestGetIt owns reset + base registrations.
    await setUpTestGetIt(
      additionalSetup: () {
        if (getIt.isRegistered<OutboxService>()) {
          getIt.unregister<OutboxService>();
        }
        getIt.registerSingleton<OutboxService>(mockOutboxService);
      },
    );
    when(
      () => mockOutboxService.enqueueMessage(any()),
    ).thenAnswer((_) async {});

    // Canonical happy-path stubs shared by most tests; individual tests
    // re-stub these (mocktail last-wins) for error/edge paths.
    when(() => mockNotifications.notify(any())).thenReturn(null);
    when(() => mockDb.upsertEntryLink(any())).thenAnswer((_) async => 1);
    when(
      () => mockDb.getProjectLinkForTask(any()),
    ).thenAnswer((_) async => null);
    when(
      () => mockDb.getTaskIdsByProject(any()),
    ).thenAnswer((_) async => const {});
    when(
      () => mockDb.getBulkLinkedTimeSpans(any()),
    ).thenAnswer((_) async => const {});
    stubLiveLinksFromShown(mockDb);
    when(
      () => mockVectorClockService.getNextVectorClock(
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) async => const VectorClock({'d': 1}));
    when(
      () => mockDb.journalEntityById('project-001'),
    ).thenAnswer((_) async => projectEntry);
    when(
      () => mockDb.journalEntityById('task-001'),
    ).thenAnswer((_) async => taskEntry);
    when(
      () => mockDb.entityById('project-001'),
    ).thenAnswer((_) async => toDbEntity(projectEntry));
    when(
      () => mockDb.entityById('task-001'),
    ).thenAnswer((_) async => toDbEntity(taskEntry));
    when(
      () => mockNotifications.updateStream,
    ).thenAnswer((_) => updateStreamController.stream);
    when(
      () => mockEntitiesCacheService.categoriesById,
    ).thenReturn({
      workCategory.id: workCategory,
      studyCategory.id: studyCategory,
    });
    when(
      () => mockEntitiesCacheService.sortedCategories,
    ).thenReturn([workCategory, studyCategory]);

    repository = ProjectRepository(
      journalDb: mockDb,
      entitiesCacheService: mockEntitiesCacheService,
      persistenceLogic: mockPersistence,
      updateNotifications: mockNotifications,
      vectorClockService: mockVectorClockService,
      projectHasActiveAgent: (_) async => hasActiveProjectAgent,
      // Collapse the refetch debounce so the stream-matcher tests below see
      // notification-driven refetches without waiting on a real timer. The
      // debounce timing itself is covered by a dedicated fakeAsync test.
      projectsOverviewRefetchDebounce: Duration.zero,
    );
  });

  tearDown(() async {
    await updateStreamController.close();
    await tearDownTestGetIt();
  });

  group('projectHasActiveAgent', () {
    test('returns false when the agent store is unavailable', () async {
      if (getIt.isRegistered<AgentDatabase>()) {
        await getIt.unregister<AgentDatabase>();
      }

      expect(await projectHasActiveAgent('project-001'), isFalse);
    });

    test('recognizes only live project-agent identities', () async {
      if (getIt.isRegistered<AgentDatabase>()) {
        await getIt.unregister<AgentDatabase>();
      }
      final agentDatabase = AgentDatabase(
        inMemoryDatabase: true,
        background: false,
      );
      getIt.registerSingleton<AgentDatabase>(agentDatabase);
      addTearDown(() async {
        if (getIt.isRegistered<AgentDatabase>()) {
          await getIt.unregister<AgentDatabase>();
        }
        await agentDatabase.close();
      });
      final agentRepository = AgentRepository(agentDatabase);
      await agentRepository.upsertLink(
        makeTestAgentProjectLink(
          fromId: 'candidate-agent',
        ),
      );

      expect(await projectHasActiveAgent('project-001'), isFalse);

      await agentRepository.upsertEntity(
        makeTestIdentity(
          id: 'candidate-agent',
          agentId: 'candidate-agent',
        ),
      );
      expect(await projectHasActiveAgent('project-001'), isFalse);

      await agentRepository.upsertEntity(
        makeTestIdentity(
          id: 'candidate-agent',
          agentId: 'candidate-agent',
          kind: AgentKinds.projectAgent,
        ),
      );
      expect(await projectHasActiveAgent('project-001'), isTrue);

      await agentRepository.upsertEntity(
        makeTestIdentity(
          id: 'candidate-agent',
          agentId: 'candidate-agent',
          kind: AgentKinds.projectAgent,
          lifecycle: AgentLifecycle.destroyed,
        ),
      );
      expect(await projectHasActiveAgent('project-001'), isFalse);
    });
  });

  group('getProjectById', () {
    test('returns ProjectEntry when entity is a project', () async {
      final result = await repository.getProjectById('project-001');

      expect(result, isA<ProjectEntry>());
      expect(result?.data.title, 'Test Project');
    });

    test('returns null when entity is not a project', () async {
      final result = await repository.getProjectById('task-001');

      expect(result, isNull);
    });

    test('returns null when entity does not exist', () async {
      when(
        () => mockDb.journalEntityById('nonexistent'),
      ).thenAnswer((_) async => null);

      final result = await repository.getProjectById('nonexistent');

      expect(result, isNull);
    });
  });

  group('getProjectsForCategory', () {
    test('delegates to JournalDb', () async {
      when(
        () => mockDb.getProjectsForCategory('cat-1'),
      ).thenAnswer((_) async => [projectEntry]);

      final result = await repository.getProjectsForCategory('cat-1');

      expect(result, hasLength(1));
      expect(result.first.data.title, 'Test Project');
      verify(() => mockDb.getProjectsForCategory('cat-1')).called(1);
    });
  });

  group('getTasksForProject', () {
    test('delegates to JournalDb', () async {
      when(
        () => mockDb.getTasksForProject('project-001'),
      ).thenAnswer((_) async => [taskEntry]);

      final result = await repository.getTasksForProject('project-001');

      expect(result, hasLength(1));
      expect(result.first.data.title, 'Test Task');
      verify(() => mockDb.getTasksForProject('project-001')).called(1);
    });
  });

  group('getProjectForTask', () {
    test('delegates to JournalDb', () async {
      when(
        () => mockDb.getProjectForTask('task-001'),
      ).thenAnswer((_) async => projectEntry);

      final result = await repository.getProjectForTask('task-001');

      expect(result, isA<ProjectEntry>());
      expect(result?.data.title, 'Test Project');
    });
  });

  group('getLinkedProjectForTask', () {
    EntryLink projectLink() => EntryLink.project(
      id: 'link-001',
      fromId: 'project-001',
      toId: 'task-001',
      createdAt: testDate,
      updatedAt: testDate,
      vectorClock: null,
    );

    test('resolves the project behind the live ProjectLink', () async {
      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => projectLink());
      when(
        () => mockDb.journalEntityById('project-001'),
      ).thenAnswer((_) async => projectEntry);

      final result = await repository.getLinkedProjectForTask('task-001');

      expect(result?.meta.id, 'project-001');
      // Never the privacy-filtered denormalized read: that resolves a private
      // project to null while private entries are hidden, and an integrity
      // caller reading that as "no link" would skip the row it must remove.
      verifyNever(() => mockDb.getProjectForTask(any()));
    });

    test('returns null when the task holds no project link', () async {
      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => null);

      expect(await repository.getLinkedProjectForTask('task-001'), isNull);
      verifyNever(() => mockDb.journalEntityById(any()));
    });

    test('returns null when the link points at a missing project', () async {
      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => projectLink());
      when(
        () => mockDb.journalEntityById('project-001'),
      ).thenAnswer((_) async => null);

      expect(await repository.getLinkedProjectForTask('task-001'), isNull);
    });

    test('returns null when the link points at a non-project', () async {
      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => projectLink());
      when(
        () => mockDb.journalEntityById('project-001'),
      ).thenAnswer((_) async => taskEntry);

      expect(await repository.getLinkedProjectForTask('task-001'), isNull);
    });
  });

  group('getProjectsOverview', () {
    test(
      'groups visible projects by category and maps batch task rollups',
      () async {
        final secondProject = makeTestProject(
          id: 'project-002',
          title: 'Study Project',
          categoryId: studyCategory.id,
        );

        when(() => mockDb.getVisibleProjects()).thenAnswer(
          (_) async => [projectEntry, secondProject],
        );
        when(
          () => mockDb.getProjectTaskRollups({'project-001', 'project-002'}),
        ).thenAnswer(
          (_) async => {
            'project-001': (
              totalTaskCount: 5,
              completedTaskCount: 3,
            ),
            'project-002': (
              totalTaskCount: 2,
              completedTaskCount: 1,
            ),
          },
        );

        final result = await repository.getProjectsOverview(
          query: const ProjectsQuery(),
        );

        expect(result.groups, hasLength(2));
        expect(result.groups.first.category?.name, 'Work');
        expect(
          result.groups.first.projects.single.taskRollup.totalTaskCount,
          5,
        );
        expect(
          result.groups[1].projects.single.taskRollup.completedTaskCount,
          1,
        );
        verifyNever(() => mockDb.getProjectsForCategory(any()));
        verifyNever(() => mockDb.getTasksForProject(any()));
      },
    );

    test(
      'totals the time on each project, counting shared time once',
      () async {
        final secondProject = makeTestProject(
          id: 'project-002',
          categoryId: workCategory.id,
        );
        when(() => mockDb.getVisibleProjects()).thenAnswer(
          (_) async => [projectEntry, secondProject],
        );
        when(() => mockDb.getProjectTaskRollups(any())).thenAnswer(
          (_) async => {
            'project-001': (totalTaskCount: 3, completedTaskCount: 0),
            'project-002': (totalTaskCount: 1, completedTaskCount: 0),
          },
        );
        when(
          () => mockDb.getTaskIdsByProject({'project-001', 'project-002'}),
        ).thenAnswer(
          (_) async => {
            'project-001': {'a', 'b', 'untracked'},
            'project-002': {'c'},
          },
        );
        LinkedEntityTimeSpan span(String id, int fromHour, int toHour) => (
          id: id,
          dateFrom: DateTime(2024, 3, 15, fromHour),
          dateTo: DateTime(2024, 3, 15, toHour),
        );
        when(
          () => mockDb.getBulkLinkedTimeSpans({'a', 'b', 'untracked', 'c'}),
        ).thenAnswer(
          (_) async => {
            // 8–10 is linked to both tasks, and 9–11 overlaps it: 8–11 in all.
            'a': [span('shared', 8, 10), span('overlap', 9, 11)],
            'b': [span('shared', 8, 10), span('own', 13, 14)],
            'untracked': [],
            'c': [span('other', 8, 9)],
          },
        );

        final result = await repository.getProjectsOverview(
          query: const ProjectsQuery(),
        );

        expect(
          {
            for (final item in result.groups.single.projects)
              item.project.meta.id: item.taskRollup.timeSpent,
          },
          {
            'project-001': const Duration(hours: 4),
            'project-002': const Duration(hours: 1),
          },
        );
        expect(result.timeSourceIds, {
          ...{'a', 'b', 'untracked', 'c'},
          ...{'shared', 'overlap', 'own', 'other'},
        });
      },
    );
  });

  group('watchProjectsOverview', () {
    test('re-fetches the grouped snapshot on relevant notifications', () async {
      var repositoryCallCount = 0;
      final initialProject = makeTestProject(
        id: 'project-010',
        title: 'Initial Project',
        categoryId: workCategory.id,
      );
      final updatedProject = makeTestProject(
        id: 'project-011',
        title: 'Updated Project',
        categoryId: workCategory.id,
      );

      when(() => mockDb.getVisibleProjects()).thenAnswer((_) async {
        return repositoryCallCount++ == 0
            ? [initialProject]
            : [initialProject, updatedProject];
      });
      when(
        () => mockDb.getProjectTaskRollups(any()),
      ).thenAnswer((invocation) async {
        final ids = invocation.positionalArguments.first as Set<String>;
        return {
          for (final id in ids)
            id: (
              totalTaskCount: id == 'project-011' ? 2 : 1,
              completedTaskCount: 0,
            ),
        };
      });

      final stream = repository.watchProjectsOverview(
        query: const ProjectsQuery(),
      );

      final expectation = expectLater(
        stream,
        emitsInOrder([
          isA<ProjectsOverviewSnapshot>().having(
            (snapshot) =>
                snapshot.groups.expand((group) => group.projects).length,
            'initial project count',
            1,
          ),
          isA<ProjectsOverviewSnapshot>().having(
            (snapshot) =>
                snapshot.groups.expand((group) => group.projects).length,
            'updated project count',
            2,
          ),
        ]),
      );

      await Future<void>.microtask(() {});
      updateStreamController.add({taskNotification});
      await expectation;
    });

    test(
      'debounces a burst of relevant notifications into a single refetch',
      () async {
        // Uses the harness repository (debounce collapsed to Duration.zero):
        // a synchronous burst of notifications still coalesces because the
        // zero-delay timer only fires once the microtask queue drains.
        var fetchCount = 0;
        final project = makeTestProject(
          id: 'project-001',
          title: 'My Project',
          categoryId: workCategory.id,
        );
        when(() => mockDb.getVisibleProjects()).thenAnswer((_) async {
          fetchCount++;
          return [project];
        });
        when(() => mockDb.getProjectTaskRollups(any())).thenAnswer(
          (_) async => {
            'project-001': (
              totalTaskCount: 1,
              completedTaskCount: 0,
            ),
          },
        );

        final subscription = repository
            .watchProjectsOverview(query: const ProjectsQuery())
            .listen((_) {});
        addTearDown(subscription.cancel);

        await pumpEventQueue();
        expect(fetchCount, 1); // initial fetch only

        updateStreamController
          ..add({taskNotification})
          ..add({taskNotification})
          ..add({taskNotification});
        await pumpEventQueue();

        // Exactly one coalesced refetch, not one per notification.
        expect(fetchCount, 2);
      },
    );

    test('refetch fires only after the debounce window elapses', () {
      fakeAsync((async) {
        var fetchCount = 0;
        final project = makeTestProject(
          id: 'project-001',
          title: 'My Project',
          categoryId: workCategory.id,
        );
        when(() => mockDb.getVisibleProjects()).thenAnswer((_) async {
          fetchCount++;
          return [project];
        });
        when(() => mockDb.getProjectTaskRollups(any())).thenAnswer(
          (_) async => {
            'project-001': (
              totalTaskCount: 1,
              completedTaskCount: 0,
            ),
          },
        );

        final windowRepo = ProjectRepository(
          journalDb: mockDb,
          entitiesCacheService: mockEntitiesCacheService,
          persistenceLogic: mockPersistence,
          updateNotifications: mockNotifications,
          vectorClockService: mockVectorClockService,
          // Distinct from the 300ms default to prove the injected value is
          // honored rather than a hardcoded constant.
          projectsOverviewRefetchDebounce: const Duration(milliseconds: 500),
        );

        final subscription = windowRepo
            .watchProjectsOverview(query: const ProjectsQuery())
            .listen((_) {});

        async.elapse(Duration.zero);
        expect(fetchCount, 1); // initial fetch is immediate

        updateStreamController.add({taskNotification});
        async.elapse(const Duration(milliseconds: 400));
        expect(fetchCount, 1); // still inside the window

        async.elapse(const Duration(milliseconds: 150)); // 550ms total
        expect(fetchCount, 2);

        subscription.cancel();
        async.elapse(Duration.zero);
      });
    });

    test('emits error when getProjectsOverview throws', () async {
      when(
        () => mockDb.getVisibleProjects(),
      ).thenThrow(Exception('database failure'));

      final stream = repository.watchProjectsOverview(
        query: const ProjectsQuery(),
      );

      await expectLater(
        stream,
        emitsError(isA<Exception>()),
      );
    });

    test(
      'refreshes on PROJECT_ENTITY_UPDATE:project-001 notification',
      () async {
        var repositoryCallCount = 0;
        final project = makeTestProject(
          id: 'project-001',
          title: 'My Project',
          categoryId: workCategory.id,
        );

        when(() => mockDb.getVisibleProjects()).thenAnswer((_) async {
          repositoryCallCount++;
          return [project];
        });
        when(
          () => mockDb.getProjectTaskRollups(any()),
        ).thenAnswer(
          (_) async => {
            'project-001': (
              totalTaskCount: repositoryCallCount,
              completedTaskCount: 0,
            ),
          },
        );

        final stream = repository.watchProjectsOverview(
          query: const ProjectsQuery(),
        );

        final expectation = expectLater(
          stream,
          emitsInOrder([
            isA<ProjectsOverviewSnapshot>().having(
              (s) => s.groups.single.projects.single.taskRollup.totalTaskCount,
              'initial totalTaskCount',
              1,
            ),
            isA<ProjectsOverviewSnapshot>().having(
              (s) => s.groups.single.projects.single.taskRollup.totalTaskCount,
              'refreshed totalTaskCount',
              2,
            ),
          ]),
        );

        await Future<void>.microtask(() {});
        updateStreamController.add({
          projectEntityUpdateNotification('project-001'),
        });
        await expectation;
      },
    );

    for (final (source, changedId) in [
      ('time logged on a project task', 'task-001'),
      ('a tracked entry edited on another device', 'entry-001'),
    ]) {
      test('re-fetches the total after $source', () {
        var hours = 1;
        when(() => mockDb.getVisibleProjects()).thenAnswer(
          (_) async => [projectEntry],
        );
        when(() => mockDb.getProjectTaskRollups(any())).thenAnswer(
          (_) async => {
            'project-001': (totalTaskCount: 1, completedTaskCount: 0),
          },
        );
        when(() => mockDb.getTaskIdsByProject(any())).thenAnswer(
          (_) async => {
            'project-001': {'task-001'},
          },
        );
        when(() => mockDb.getBulkLinkedTimeSpans(any())).thenAnswer(
          (_) async => {
            'task-001': [
              (
                id: 'entry-001',
                dateFrom: testDate,
                dateTo: testDate.add(Duration(hours: hours)),
              ),
            ],
          },
        );
        fakeAsync((async) {
          final totals = <Duration>[];
          final subscription = repository
              .watchProjectsOverview(query: const ProjectsQuery())
              .listen(
                (snapshot) => totals.add(
                  snapshot.groups.single.projects.single.taskRollup.timeSpent,
                ),
              );
          async.flushMicrotasks();
          expect(totals, const [Duration(hours: 1)]);

          hours = 3;
          updateStreamController.add({changedId, textEntryNotification});
          async
            ..flushMicrotasks()
            ..elapse(Duration.zero)
            ..flushMicrotasks();

          expect(totals, const [Duration(hours: 1), Duration(hours: 3)]);
          subscription.cancel();
          async.flushMicrotasks();
        });
      });
    }

    test('skips refresh for irrelevant notification IDs', () async {
      when(() => mockDb.getVisibleProjects()).thenAnswer(
        (_) async => [projectEntry],
      );
      when(
        () => mockDb.getProjectTaskRollups(any()),
      ).thenAnswer(
        (_) async => {
          'project-001': (
            totalTaskCount: 1,
            completedTaskCount: 0,
          ),
        },
      );

      final stream = repository.watchProjectsOverview(
        query: const ProjectsQuery(),
      );

      final emissions = <ProjectsOverviewSnapshot>[];
      final subscription = stream.listen(emissions.add);

      // Wait for initial emission
      await pumpEventQueue();

      expect(emissions, hasLength(1));

      // Emit an unrelated ID that is not a project, task token, category,
      // or private toggle token
      updateStreamController.add({'unrelated-entity-999'});
      await pumpEventQueue();

      // No additional emission should have occurred
      expect(emissions, hasLength(1));

      await subscription.cancel();
    });

    test('re-fetches when an existing project id changes status', () async {
      var repositoryCallCount = 0;
      final activeProject = makeTestProject(
        id: 'project-020',
        title: 'Device Sync',
        status: ProjectStatus.active(
          id: 'status-active',
          createdAt: testDate,
          utcOffset: 60,
        ),
        categoryId: workCategory.id,
      );
      final completedProject = makeTestProject(
        id: 'project-020',
        title: 'Device Sync',
        status: ProjectStatus.completed(
          id: 'status-completed',
          createdAt: testDate.add(const Duration(hours: 1)),
          utcOffset: 60,
        ),
        categoryId: workCategory.id,
      );

      when(() => mockDb.getVisibleProjects()).thenAnswer((_) async {
        return repositoryCallCount++ == 0
            ? [activeProject]
            : [completedProject];
      });
      when(
        () => mockDb.getProjectTaskRollups({'project-020'}),
      ).thenAnswer(
        (_) async => {
          'project-020': (
            totalTaskCount: 5,
            completedTaskCount: 5,
          ),
        },
      );

      final stream = repository.watchProjectsOverview(
        query: const ProjectsQuery(),
      );

      final expectation = expectLater(
        stream,
        emitsInOrder([
          isA<ProjectsOverviewSnapshot>().having(
            (snapshot) =>
                snapshot.groups.single.projects.single.project.data.status,
            'initial status',
            isA<ProjectActive>(),
          ),
          isA<ProjectsOverviewSnapshot>().having(
            (snapshot) =>
                snapshot.groups.single.projects.single.project.data.status,
            'updated status',
            isA<ProjectCompleted>(),
          ),
        ]),
      );

      await Future<void>.microtask(() {});
      updateStreamController.add({'project-020'});
      await expectation;
    });
  });

  group('createProject', () {
    test('persists via PersistenceLogic and returns project', () async {
      when(
        () => mockPersistence.createDbEntity(projectEntry),
      ).thenAnswer((_) async => true);

      final result = await repository.createProject(project: projectEntry);

      expect(result, isA<ProjectEntry>());
      verify(() => mockPersistence.createDbEntity(projectEntry)).called(1);
    });

    test('returns null when persistence fails', () async {
      when(
        () => mockPersistence.createDbEntity(projectEntry),
      ).thenAnswer((_) async => false);

      final result = await repository.createProject(project: projectEntry);

      expect(result, isNull);
    });

    test('returns null when persistence returns null', () async {
      when(
        () => mockPersistence.createDbEntity(projectEntry),
      ).thenAnswer((_) async => null);

      final result = await repository.createProject(project: projectEntry);

      expect(result, isNull);
    });
  });

  group('updateProject', () {
    test('rejects a late failure that lost a metadata-only edit', () async {
      final changed = projectEntry.copyWith(
        meta: projectMeta.copyWith(starred: true),
      );
      when(
        () => mockPersistence.updateMetadata(changed.meta),
      ).thenAnswer((_) async => changed.meta);
      when(
        () => mockPersistence.updateDbEntity(changed),
      ).thenAnswer((_) async => false);
      expect(await repository.updateProject(changed), isFalse);
      verifyNever(() => mockNotifications.notify(any()));
    });

    test(
      'category edits wait for project-agent creation before checking guards',
      () async {
        final coordinator = ProjectAgentMutationCoordinator();
        final entered = Completer<void>();
        final release = Completer<void>();
        final creation = coordinator.run(projectEntry.id, () async {
          entered.complete();
          await release.future;
          hasActiveProjectAgent = true;
        });
        await entered.future;
        final guarded = ProjectRepository(
          journalDb: mockDb,
          entitiesCacheService: mockEntitiesCacheService,
          persistenceLogic: mockPersistence,
          updateNotifications: mockNotifications,
          vectorClockService: mockVectorClockService,
          mutationCoordinator: coordinator,
          projectHasActiveAgent: (_) async => hasActiveProjectAgent,
        );
        when(
          () => mockDb.getTaskIdsForProjects({projectEntry.id}),
        ).thenAnswer((_) async => {});
        final changed = projectEntry.copyWith(
          meta: projectMeta.copyWith(categoryId: 'cat-2'),
        );
        when(
          () => mockPersistence.updateMetadata(changed.meta),
        ).thenAnswer((_) async => changed.meta);
        when(
          () => mockPersistence.updateDbEntity(any()),
        ).thenAnswer((_) async => true);
        final update = guarded.updateProject(changed);
        await pumpEventQueue(times: 3);
        release.complete();
        await creation;
        expect(await update, isFalse);
        verifyNever(() => mockPersistence.updateDbEntity(any()));
      },
    );

    test('bumps metadata and persists', () async {
      final updatedMeta = projectMeta.copyWith(
        updatedAt: DateTime(2024, 3, 16),
        vectorClock: const VectorClock({'device-1': 2}),
      );

      when(
        () => mockPersistence.updateMetadata(projectMeta),
      ).thenAnswer((_) async => updatedMeta);
      when(
        () => mockPersistence.updateDbEntity(
          projectEntry.copyWith(meta: updatedMeta),
        ),
      ).thenAnswer((_) async => true);

      final result = await repository.updateProject(projectEntry);

      expect(result, isTrue);
      verify(() => mockPersistence.updateMetadata(projectMeta)).called(1);
      verify(
        () => mockNotifications.notify({
          projectEntityUpdateNotification(projectEntry.id),
        }),
      ).called(1);
    });

    test('keeps a memory mark set after the editor took its copy', () async {
      final marked = projectMeta.copyWith(memoryMark: MemoryMark.mattered);
      final row = toDbEntity(projectEntry.copyWith(meta: marked));
      when(
        () => mockDb.entityById(projectEntry.id),
      ).thenAnswer((_) async => row);
      when(
        () => mockPersistence.updateMetadata(any()),
      ).thenAnswer((call) async => call.positionalArguments.single as Metadata);
      when(
        () => mockPersistence.updateDbEntity(any()),
      ).thenAnswer((_) async => true);

      expect(await repository.updateProject(projectEntry), isTrue);
      final saved =
          verify(
                () => mockPersistence.updateDbEntity(captureAny()),
              ).captured.single
              as JournalEntity;
      expect(saved.meta.memoryMark, MemoryMark.mattered);
    });

    test('returns false when persistence fails', () async {
      final changedProject = projectEntry.copyWith(
        data: projectEntry.data.copyWith(title: 'Changed title'),
      );
      final updatedMeta = projectMeta.copyWith(
        updatedAt: DateTime(2024, 3, 16),
        vectorClock: const VectorClock({'device-1': 2}),
      );

      when(
        () => mockPersistence.updateMetadata(projectMeta),
      ).thenAnswer((_) async => updatedMeta);
      when(
        () => mockPersistence.updateDbEntity(
          changedProject.copyWith(meta: updatedMeta),
        ),
      ).thenAnswer((_) async => false);

      final result = await repository.updateProject(changedProject);

      expect(result, isFalse);
      verifyNever(() => mockNotifications.notify(any()));
    });

    test('returns false when persistence returns null', () async {
      // Exercises the `result ?? false` coalescing branch: a null result
      // must be treated as failure — no notification is emitted.
      final changedProject = projectEntry.copyWith(
        data: projectEntry.data.copyWith(title: 'Changed title'),
      );
      final updatedMeta = projectMeta.copyWith(
        updatedAt: DateTime(2024, 3, 16),
        vectorClock: const VectorClock({'device-1': 2}),
      );

      when(
        () => mockPersistence.updateMetadata(projectMeta),
      ).thenAnswer((_) async => updatedMeta);
      when(
        () => mockPersistence.updateDbEntity(
          changedProject.copyWith(meta: updatedMeta),
        ),
      ).thenAnswer((_) async => null);

      final result = await repository.updateProject(changedProject);

      expect(result, isFalse);
      verifyNever(() => mockNotifications.notify(any()));
    });

    test(
      'accepts a matching row when persistence reports late failure',
      () async {
        final changedProject = projectEntry.copyWith(
          data: projectEntry.data.copyWith(title: 'Committed title'),
        );
        final updatedMeta = projectMeta.copyWith(
          updatedAt: DateTime(2024, 3, 16),
          vectorClock: const VectorClock({'device-1': 2}),
        );
        final committedProject = changedProject.copyWith(meta: updatedMeta);
        var readCount = 0;
        when(
          () => mockDb.entityById(projectEntry.id),
        ).thenAnswer(
          (_) async => toDbEntity(
            readCount++ == 0 ? projectEntry : committedProject,
          ),
        );
        when(
          () => mockPersistence.updateMetadata(projectMeta),
        ).thenAnswer((_) async => updatedMeta);
        when(
          () => mockPersistence.updateDbEntity(committedProject),
        ).thenAnswer((_) async => false);

        final result = await repository.updateProject(changedProject);

        expect(result, isTrue);
        verify(
          () => mockNotifications.notify({
            projectEntityUpdateNotification(projectEntry.id),
          }),
        ).called(1);
      },
    );

    test('rejects category changes while tasks remain linked', () async {
      final movedProject = projectEntry.copyWith(
        meta: projectMeta.copyWith(categoryId: 'cat-2'),
      );
      when(
        () => mockDb.getTaskIdsForProjects({projectEntry.id}),
      ).thenAnswer((_) async => {taskEntry.id});

      final result = await repository.updateProject(movedProject);

      expect(result, isFalse);
      verifyNever(() => mockPersistence.updateMetadata(any()));
      verifyNever(() => mockPersistence.updateDbEntity(any()));
      verifyNever(() => mockNotifications.notify(any()));
    });

    test(
      'rejects category changes while a project agent remains active',
      () async {
        hasActiveProjectAgent = true;
        final movedProject = projectEntry.copyWith(
          meta: projectMeta.copyWith(categoryId: 'cat-2'),
        );
        when(
          () => mockDb.getTaskIdsForProjects({projectEntry.id}),
        ).thenAnswer((_) async => const {});

        final result = await repository.updateProject(movedProject);

        expect(result, isFalse);
        verifyNever(() => mockPersistence.updateMetadata(any()));
        verifyNever(() => mockPersistence.updateDbEntity(any()));
        verifyNever(() => mockNotifications.notify(any()));
      },
    );

    test(
      'rejects category changes when private linked tasks are hidden',
      () async {
        final privateProject = projectEntry.copyWith(
          meta: projectMeta.copyWith(private: true),
        );
        final movedProject = privateProject.copyWith(
          meta: privateProject.meta.copyWith(categoryId: 'cat-2'),
        );
        when(
          () => mockDb.entityById(projectEntry.id),
        ).thenAnswer((_) async => toDbEntity(privateProject));
        when(
          () => mockDb.getTasksForProject(projectEntry.id),
        ).thenAnswer((_) async => const []);
        when(
          () => mockDb.getTaskIdsForProjects({projectEntry.id}),
        ).thenAnswer((_) async => {taskEntry.id});

        final result = await repository.updateProject(movedProject);

        expect(result, isFalse);
        verify(
          () => mockDb.getTaskIdsForProjects({projectEntry.id}),
        ).called(1);
        verifyNever(() => mockDb.getTasksForProject(any()));
        verifyNever(() => mockPersistence.updateMetadata(any()));
        verifyNever(() => mockPersistence.updateDbEntity(any()));
        verifyNever(() => mockNotifications.notify(any()));
      },
    );

    test('checks category membership and writes in one transaction', () async {
      final trackingDb = _TransactionTrackingJournalDb(
        rows: {projectEntry.id: toDbEntity(projectEntry)},
      );
      stubLiveLinksFromShown(trackingDb);
      final movedProject = projectEntry.copyWith(
        meta: projectMeta.copyWith(categoryId: 'cat-2'),
      );
      final updatedMeta = movedProject.meta.copyWith(
        updatedAt: DateTime(2024, 3, 16),
        vectorClock: const VectorClock({'device-1': 2}),
      );
      var writeInsideTransaction = false;
      when(
        () => mockPersistence.updateMetadata(movedProject.meta),
      ).thenAnswer((_) async => updatedMeta);
      when(
        () => mockPersistence.updateDbEntity(
          movedProject.copyWith(meta: updatedMeta),
        ),
      ).thenAnswer((_) async {
        writeInsideTransaction = trackingDb.insideTransaction;
        return true;
      });
      final trackingRepository = ProjectRepository(
        journalDb: trackingDb,
        entitiesCacheService: mockEntitiesCacheService,
        persistenceLogic: mockPersistence,
        updateNotifications: mockNotifications,
        vectorClockService: mockVectorClockService,
      );

      final result = await trackingRepository.updateProject(movedProject);

      expect(result, isTrue);
      expect(trackingDb.entityReadInsideTransaction, isTrue);
      expect(trackingDb.taskReadInsideTransaction, isTrue);
      expect(writeInsideTransaction, isTrue);
    });
  });

  group('deleteProject', () {
    test('soft-deletes, persists, and notifies the project scope', () async {
      final deletedMeta = projectMeta.copyWith(
        updatedAt: testDate.add(const Duration(minutes: 1)),
        deletedAt: testDate,
      );
      when(
        () => mockPersistence.updateMetadata(
          projectMeta,
          deletedAt: testDate,
        ),
      ).thenAnswer((_) async => deletedMeta);
      when(
        () => mockPersistence.updateDbEntity(
          projectEntry.copyWith(meta: deletedMeta),
        ),
      ).thenAnswer((_) async => true);

      final result = await repository.deleteProject(
        projectEntry,
        deletedAt: testDate,
      );

      expect(result, isTrue);
      verify(
        () => mockPersistence.updateMetadata(
          projectMeta,
          deletedAt: testDate,
        ),
      ).called(1);
      verify(
        () => mockPersistence.updateDbEntity(
          projectEntry.copyWith(meta: deletedMeta),
        ),
      ).called(1);
      verify(
        () => mockNotifications.notify({
          projectEntityUpdateNotification(projectEntry.id),
        }),
      ).called(1);
    });

    test('does not notify when persistence rejects the delete', () async {
      final deletedMeta = projectMeta.copyWith(deletedAt: testDate);
      when(
        () => mockPersistence.updateMetadata(
          projectMeta,
          deletedAt: testDate,
        ),
      ).thenAnswer((_) async => deletedMeta);
      when(
        () => mockPersistence.updateDbEntity(
          projectEntry.copyWith(meta: deletedMeta),
        ),
      ).thenAnswer((_) async => false);
      when(
        () => mockDb.journalEntityById(projectEntry.id),
      ).thenAnswer((_) async => projectEntry);

      final result = await repository.deleteProject(
        projectEntry,
        deletedAt: testDate,
      );

      expect(result, isFalse);
      verify(
        () => mockPersistence.updateMetadata(
          projectMeta,
          deletedAt: testDate,
        ),
      ).called(1);
      verify(
        () => mockPersistence.updateDbEntity(
          projectEntry.copyWith(meta: deletedMeta),
        ),
      ).called(1);
      verifyNever(() => mockNotifications.notify(any()));
    });

    test(
      'accepts a false result when the project tombstone committed',
      () async {
        final deletedMeta = projectMeta.copyWith(deletedAt: testDate);
        when(
          () => mockPersistence.updateMetadata(
            projectMeta,
            deletedAt: testDate,
          ),
        ).thenAnswer((_) async => deletedMeta);
        when(
          () => mockPersistence.updateDbEntity(
            projectEntry.copyWith(meta: deletedMeta),
          ),
        ).thenAnswer((_) async => false);
        when(
          () => mockDb.journalEntityById(projectEntry.id),
        ).thenAnswer((_) async => null);

        final result = await repository.deleteProject(
          projectEntry,
          deletedAt: testDate,
        );

        expect(result, isTrue);
        verify(
          () => mockNotifications.notify({
            projectEntityUpdateNotification(projectEntry.id),
          }),
        ).called(1);
      },
    );
  });

  group('linkTaskToProject', () {
    test('creates new link when task has no existing project', () async {
      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => null);
      when(
        () => mockVectorClockService.getNextVectorClock(
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const VectorClock({'d': 1}));

      final result = await repository.linkTaskToProject(
        projectId: 'project-001',
        taskId: 'task-001',
      );

      expect(result, isTrue);

      // Verify link was created with correct fromId/toId
      final captured =
          verify(() => mockDb.upsertEntryLink(captureAny())).captured.single
              as EntryLink;
      expect(captured, isA<ProjectLink>());
      expect(captured.fromId, 'project-001');
      expect(captured.toId, 'task-001');
      expect(captured.hidden, isNull);

      // Verify notifications include entity IDs, the project token, and
      // the propagated form so the wake orchestrator defers the parent
      // project agent's wake to the next 06:00 instead of firing immediately
      // on every task link.
      verify(
        () => mockNotifications.notify({
          'project-001',
          'task-001',
          projectNotification,
          projectEntityUpdateNotification('project-001'),
          propagatedNotification(
            projectEntityUpdateNotification('project-001'),
          ),
        }),
      ).called(1);

      // Verify sync enqueued
      verify(() => mockOutboxService.enqueueMessage(any())).called(1);
    });

    // Regression: a link an agent made inside its wake (a task agent's
    // follow-up task) reached the local stream as if the user had made it,
    // and the project agent woke again over it.
    test('a link made inside an agent wake only refreshes the UI', () async {
      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => null);
      when(
        () => mockVectorClockService.getNextVectorClock(
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const VectorClock({'d': 1}));
      when(() => mockNotifications.notifyUiOnly(any())).thenReturn(null);

      final result = await runZoned(
        () => repository.linkTaskToProject(
          projectId: 'project-001',
          taskId: 'task-001',
        ),
        zoneValues: {agentExecutionZoneKey: true},
      );

      expect(result, isTrue);
      verifyNever(() => mockNotifications.notify(any()));
      verify(
        () => mockNotifications.notifyUiOnly(
          any(that: contains(projectEntityUpdateNotification('project-001'))),
        ),
      ).called(1);
    });

    test('rejects cross-category linking', () async {
      final crossCategoryTask = Task(
        meta: taskMeta.copyWith(categoryId: 'cat-different'),
        data: taskEntry.data,
      );

      when(
        () => mockDb.entityById('task-cross'),
      ).thenAnswer((_) async => toDbEntity(crossCategoryTask));

      final result = await repository.linkTaskToProject(
        projectId: 'project-001',
        taskId: 'task-cross',
      );

      expect(result, isFalse);
    });

    test('rejects linking when project and task privacy differ', () async {
      final privateProject = projectEntry.copyWith(
        meta: projectEntry.meta.copyWith(private: true),
      );
      when(
        () => mockDb.entityById('project-private'),
      ).thenAnswer((_) async => toDbEntity(privateProject));

      final result = await repository.linkTaskToProject(
        projectId: 'project-private',
        taskId: 'task-001',
      );

      expect(result, isFalse);
      verify(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).called(1);
      verifyNever(() => mockDb.upsertEntryLink(any()));
    });

    test('treats null and false privacy as the same public value', () async {
      final explicitlyPublicTask = Task(
        meta: taskMeta.copyWith(private: false),
        data: taskEntry.data,
      );
      when(
        () => mockDb.entityById('task-explicitly-public'),
      ).thenAnswer((_) async => toDbEntity(explicitlyPublicTask));
      when(
        () => mockDb.getProjectLinkForTask('task-explicitly-public'),
      ).thenAnswer((_) async => null);
      when(
        () => mockVectorClockService.getNextVectorClock(
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const VectorClock({'d': 1}));

      final result = await repository.linkTaskToProject(
        projectId: 'project-001',
        taskId: 'task-explicitly-public',
      );

      expect(result, isTrue);
      final link =
          verify(() => mockDb.upsertEntryLink(captureAny())).captured.single
              as EntryLink;
      expect(link.toId, 'task-explicitly-public');
    });

    test('rejects non-Task entity', () async {
      // A note entity should not be linkable as a "task"
      final noteEntry = JournalEntity.journalEntry(
        meta: taskMeta,
        entryText: const EntryText(plainText: 'Just a note'),
      );

      when(
        () => mockDb.entityById('task-001'),
      ).thenAnswer((_) async => toDbEntity(noteEntry));

      final result = await repository.linkTaskToProject(
        projectId: 'project-001',
        taskId: 'task-001',
      );

      expect(result, isFalse);
      verifyNever(() => mockDb.upsertEntryLink(any()));
    });

    test('returns false when project does not exist', () async {
      when(
        () => mockDb.entityById('missing'),
      ).thenAnswer((_) async => null);

      final result = await repository.linkTaskToProject(
        projectId: 'missing',
        taskId: 'task-001',
      );

      expect(result, isFalse);
    });

    test('returns false when task does not exist', () async {
      when(
        () => mockDb.entityById('missing'),
      ).thenAnswer((_) async => null);

      final result = await repository.linkTaskToProject(
        projectId: 'project-001',
        taskId: 'missing',
      );

      expect(result, isFalse);
    });

    test('returns false when upsert affects zero rows', () async {
      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => null);
      when(() => mockDb.upsertEntryLink(any())).thenAnswer((_) async => 0);
      when(
        () => mockVectorClockService.getNextVectorClock(
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const VectorClock({'d': 1}));

      final result = await repository.linkTaskToProject(
        projectId: 'project-001',
        taskId: 'task-001',
      );

      expect(result, isFalse);
      verifyNever(() => mockNotifications.notify(any()));
      verifyNever(() => mockOutboxService.enqueueMessage(any()));
    });

    test(
      'revalidates privacy in the same transaction as a new link write',
      () async {
        final rows = <String, JournalDbEntity>{
          projectEntry.id: toDbEntity(projectEntry),
          taskEntry.id: toDbEntity(taskEntry),
        };
        final trackingDb = _TransactionTrackingJournalDb(
          rows: rows,
          onTransactionStart: () {
            final privateProject = projectEntry.copyWith(
              meta: projectEntry.meta.copyWith(private: true),
            );
            rows[projectEntry.id] = toDbEntity(privateProject);
          },
        );
        stubLiveLinksFromShown(trackingDb);
        when(
          () => trackingDb.getProjectLinkForTask(taskEntry.id),
        ).thenAnswer((_) async => null);
        when(
          () => trackingDb.upsertEntryLink(any()),
        ).thenAnswer((_) async => 1);
        when(
          () => mockVectorClockService.getNextVectorClock(
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => const VectorClock({'d': 1}));
        final trackingRepository = ProjectRepository(
          journalDb: trackingDb,
          entitiesCacheService: mockEntitiesCacheService,
          persistenceLogic: mockPersistence,
          updateNotifications: mockNotifications,
          vectorClockService: mockVectorClockService,
        );

        final result = await trackingRepository.linkTaskToProject(
          projectId: projectEntry.id,
          taskId: taskEntry.id,
        );

        expect(result, isFalse);
        expect(trackingDb.entityReadInsideTransaction, isTrue);
        verifyNever(() => trackingDb.upsertEntryLink(any()));
      },
    );

    test('returns true if task is already linked to same project', () async {
      final existingLink = EntryLink.project(
        id: 'link-existing',
        fromId: 'project-001',
        toId: 'task-001',
        createdAt: testDate,
        updatedAt: testDate,
        vectorClock: null,
      );

      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => existingLink);

      final result = await repository.linkTaskToProject(
        projectId: 'project-001',
        taskId: 'task-001',
      );

      expect(result, isTrue);
      verifyNever(() => mockDb.upsertEntryLink(any()));
    });

    test(
      'atomically soft-deletes old link and creates new one in transaction',
      () async {
        final oldLink = EntryLink.project(
          id: 'link-old',
          fromId: 'project-old',
          toId: 'task-001',
          createdAt: testDate,
          updatedAt: testDate,
          vectorClock: null,
        );

        when(
          () => mockDb.getProjectLinkForTask('task-001'),
        ).thenAnswer((_) async => oldLink);
        when(
          () => mockVectorClockService.getNextVectorClock(
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => const VectorClock({'d': 1}));

        final result = await repository.linkTaskToProject(
          projectId: 'project-001',
          taskId: 'task-001',
        );

        expect(result, isTrue);
        // A successful relink keeps both reserved vector clocks.
        expect(mockVectorClockService.commits, [true]);
        // Both writes happen inside the transaction
        verify(() => mockDb.upsertEntryLink(any())).called(2);
        // Sync enqueued for both delete and create after commit
        verify(() => mockOutboxService.enqueueMessage(any())).called(2);
        // Notifications include the old project, new project, task, and
        // the bare + propagated forms of each project token so wake
        // orchestrator subscriptions on the project IDs defer to morning
        // (relinking is a task-link side-effect, not a direct project
        // edit).
        verify(
          () => mockNotifications.notify({
            'project-old',
            'task-001',
            'project-001',
            projectNotification,
            projectEntityUpdateNotification('project-old'),
            projectEntityUpdateNotification('project-001'),
            propagatedNotification(
              projectEntityUpdateNotification('project-old'),
            ),
            propagatedNotification(
              projectEntityUpdateNotification('project-001'),
            ),
          }),
        ).called(1);
      },
    );

    test(
      'returns false when soft-delete fails during relink transaction',
      () async {
        final oldLink = EntryLink.project(
          id: 'link-old',
          fromId: 'project-old',
          toId: 'task-001',
          createdAt: testDate,
          updatedAt: testDate,
          vectorClock: null,
        );

        when(
          () => mockDb.getProjectLinkForTask('task-001'),
        ).thenAnswer((_) async => oldLink);
        // Soft-delete upsert returns 0 (failure)
        when(() => mockDb.upsertEntryLink(any())).thenAnswer((_) async => 0);
        when(
          () => mockVectorClockService.getNextVectorClock(
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => const VectorClock({'d': 1}));

        final result = await repository.linkTaskToProject(
          projectId: 'project-001',
          taskId: 'task-001',
        );

        expect(result, isFalse);
        // A rejected relink releases its reserved vector clocks.
        expect(mockVectorClockService.commits, [false]);
        // Only the soft-delete was attempted; insert skipped
        verify(() => mockDb.upsertEntryLink(any())).called(1);
        // No side effects on failure
        verifyNever(() => mockNotifications.notify(any()));
        verifyNever(() => mockOutboxService.enqueueMessage(any()));
      },
    );

    test(
      'rolls back the soft-delete when relink insertion fails',
      () async {
        final rollbackDb = _RollbackTrackingJournalDb();
        stubLiveLinksFromShown(rollbackDb);
        final oldLink = EntryLink.project(
          id: 'link-old',
          fromId: 'project-old',
          toId: 'task-001',
          createdAt: testDate,
          updatedAt: testDate,
          vectorClock: null,
        );

        when(() => rollbackDb.entityById('project-001')).thenAnswer(
          (_) async => toDbEntity(projectEntry),
        );
        when(() => rollbackDb.entityById('task-001')).thenAnswer(
          (_) async => toDbEntity(taskEntry),
        );
        when(
          () => rollbackDb.getProjectLinkForTask('task-001'),
        ).thenAnswer((_) async => oldLink);
        // First call (soft-delete) succeeds, second call (insert) fails
        var callCount = 0;
        when(() => rollbackDb.upsertEntryLink(any())).thenAnswer((_) async {
          callCount++;
          return callCount == 1 ? 1 : 0;
        });
        when(
          () => mockVectorClockService.getNextVectorClock(
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => const VectorClock({'d': 1}));

        final rollbackRepository = ProjectRepository(
          journalDb: rollbackDb,
          entitiesCacheService: mockEntitiesCacheService,
          persistenceLogic: mockPersistence,
          updateNotifications: mockNotifications,
          vectorClockService: mockVectorClockService,
        );

        final result = await rollbackRepository.linkTaskToProject(
          projectId: 'project-001',
          taskId: 'task-001',
        );

        expect(result, isFalse);
        expect(rollbackDb.rolledBack, isTrue);
        verify(() => rollbackDb.upsertEntryLink(any())).called(2);
        // No side effects — transaction failed
        verifyNever(() => mockNotifications.notify(any()));
        verifyNever(() => mockOutboxService.enqueueMessage(any()));
      },
    );
  });

  group('unlinkTaskFromProject', () {
    test(
      'conditional cleanup removes only a currently mismatched membership',
      () async {
        final link = EntryLink.project(
          id: 'link-001',
          fromId: projectEntry.id,
          toId: taskEntry.id,
          createdAt: testDate,
          updatedAt: testDate,
          vectorClock: null,
        );
        when(
          () => mockDb.getProjectLinkForTask(taskEntry.id),
        ).thenAnswer((_) async => link);
        when(() => mockDb.entityById(taskEntry.id)).thenAnswer(
          (_) async => toDbEntity(
            taskEntry.copyWith(meta: taskMeta.copyWith(private: true)),
          ),
        );
        expect(
          await repository.unlinkTaskFromProject(
            taskEntry.id,
            onlyIfPrivacyMismatched: true,
          ),
          isTrue,
        );
        final deleted =
            verify(() => mockDb.upsertEntryLink(captureAny())).captured.single
                as EntryLink;
        expect(deleted.id, link.id);
        expect(deleted.deletedAt, isNotNull);
        expect(deleted.hidden, isTrue);
        verify(() => mockOutboxService.enqueueMessage(any())).called(1);
      },
    );

    for (final race in ['project privacy', 'task privacy', 'membership']) {
      test(
        'preserves a compatible membership after concurrent $race update',
        () async {
          final link = EntryLink.project(
            id: 'link-001',
            fromId: projectEntry.id,
            toId: taskEntry.id,
            createdAt: testDate,
            updatedAt: testDate,
            vectorClock: null,
          );
          var currentLink = link;
          final rows = {
            projectEntry.id: toDbEntity(projectEntry),
            taskEntry.id: toDbEntity(
              taskEntry.copyWith(meta: taskMeta.copyWith(private: true)),
            ),
          };
          final db = _TransactionTrackingJournalDb(
            rows: rows,
            onTransactionStart: () {
              switch (race) {
                case 'project privacy':
                  rows[projectEntry.id] = toDbEntity(
                    projectEntry.copyWith(
                      meta: projectMeta.copyWith(private: true),
                    ),
                  );
                case 'task privacy':
                  rows[taskEntry.id] = toDbEntity(taskEntry);
                case 'membership':
                  currentLink = link.copyWith(
                    id: 'replacement-link',
                    fromId: 'another-project',
                  );
              }
            },
          );
          stubLiveLinksFromShown(db);
          when(
            () => db.getProjectLinkForTask(taskEntry.id),
          ).thenAnswer((_) async => currentLink);
          when(() => db.upsertEntryLink(any())).thenAnswer((_) async => 1);
          final guardedRepository = ProjectRepository(
            journalDb: db,
            entitiesCacheService: mockEntitiesCacheService,
            persistenceLogic: mockPersistence,
            updateNotifications: mockNotifications,
            vectorClockService: mockVectorClockService,
          );
          expect(
            await guardedRepository.unlinkTaskFromProject(
              taskEntry.id,
              onlyIfPrivacyMismatched: true,
            ),
            isFalse,
          );
          verifyNever(() => db.upsertEntryLink(any()));
          verifyNever(() => mockNotifications.notify(any()));
          verifyNever(() => mockOutboxService.enqueueMessage(any()));
        },
      );
    }

    test('returns false when no link exists', () async {
      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => null);

      final result = await repository.unlinkTaskFromProject('task-001');

      expect(result, isFalse);
    });

    test('soft-deletes existing link with hidden flag', () async {
      final existingLink = EntryLink.project(
        id: 'link-001',
        fromId: 'project-001',
        toId: 'task-001',
        createdAt: testDate,
        updatedAt: testDate,
        vectorClock: null,
      );

      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => existingLink);
      when(
        () => mockVectorClockService.getNextVectorClock(
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const VectorClock({'d': 2}));

      final result = await repository.unlinkTaskFromProject('task-001');

      expect(result, isTrue);
      // The soft-delete keeps its reserved vector clock.
      expect(mockVectorClockService.commits, [true]);
      final captured =
          verify(() => mockDb.upsertEntryLink(captureAny())).captured.single
              as EntryLink;
      expect(captured.deletedAt, isNotNull);
      expect(captured.hidden, isTrue);
      expect(captured.vectorClock, const VectorClock({'d': 2}));
      verify(
        () => mockNotifications.notify({
          'project-001',
          'task-001',
          projectNotification,
          projectEntityUpdateNotification('project-001'),
          propagatedNotification(
            projectEntityUpdateNotification('project-001'),
          ),
        }),
      ).called(1);
      // Verify sync was enqueued
      verify(() => mockOutboxService.enqueueMessage(any())).called(1);
    });

    test('returns false when soft-delete upsert fails', () async {
      final existingLink = EntryLink.project(
        id: 'link-001',
        fromId: 'project-001',
        toId: 'task-001',
        createdAt: testDate,
        updatedAt: testDate,
        vectorClock: null,
      );

      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => existingLink);
      when(() => mockDb.upsertEntryLink(any())).thenAnswer((_) async => 0);
      when(
        () => mockVectorClockService.getNextVectorClock(
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const VectorClock({'d': 2}));

      final result = await repository.unlinkTaskFromProject('task-001');

      expect(result, isFalse);
      // A soft-delete that wrote nothing releases its reserved vector clock.
      expect(mockVectorClockService.commits, [false]);
      verifyNever(() => mockNotifications.notify(any()));
      verifyNever(() => mockOutboxService.enqueueMessage(any()));
    });
  });

  // Two devices that file a task under different projects while offline
  // leave two live links; the task shows in one (ADR 0106).
  group('a task with two live project links', () {
    EntryLink projectLink(String projectId) => EntryLink.project(
      id: 'link-$projectId',
      fromId: projectId,
      toId: taskEntry.id,
      createdAt: testDate,
      updatedAt: testDate,
      vectorClock: null,
    );

    final shown = projectLink('project-a');
    final underneath = projectLink('project-b');

    void stubLiveLinks(List<EntryLink> links) {
      when(
        () => mockDb.getLiveProjectLinksForTask(taskEntry.id),
      ).thenAnswer((_) async => links);
    }

    List<EntryLink> written() => verify(
      () => mockDb.upsertEntryLink(captureAny()),
    ).captured.cast<EntryLink>();

    test('a move retires both, not only the one shown', () async {
      stubLiveLinks([shown, underneath]);

      final moved = await repository.linkTaskToProject(
        projectId: projectEntry.id,
        taskId: taskEntry.id,
      );

      expect(moved, isTrue);
      final links = written();
      expect(
        {
          for (final link in links)
            link.fromId: link.deletedAt != null && (link.hidden ?? false),
        },
        {'project-a': true, 'project-b': true, projectEntry.id: false},
      );
      verify(() => mockOutboxService.enqueueMessage(any())).called(3);
      final notified =
          verify(
                () => mockNotifications.notify(captureAny()),
              ).captured.single
              as Set<String>;
      expect(
        notified,
        containsAll([
          'project-a',
          'project-b',
          projectEntry.id,
          propagatedNotification(projectEntityUpdateNotification('project-b')),
        ]),
      );
    });

    test(
      'filing it under the project of the link underneath retires the one '
      'shown and keeps that link, writing no second one',
      () async {
        final target = projectLink(projectEntry.id);
        stubLiveLinks([shown, target]);

        final filed = await repository.linkTaskToProject(
          projectId: projectEntry.id,
          taskId: taskEntry.id,
        );

        expect(filed, isTrue);
        final links = written();
        expect(links.single.id, shown.id);
        expect(links.single.deletedAt, isNotNull);
        expect(mockVectorClockService.commits, [true]);
      },
    );

    test('an unfile retires both', () async {
      stubLiveLinks([shown, underneath]);

      expect(await repository.unlinkTaskFromProject(taskEntry.id), isTrue);

      expect(
        {for (final link in written()) link.id: link.deletedAt != null},
        {shown.id: true, underneath.id: true},
      );
      verify(() => mockOutboxService.enqueueMessage(any())).called(2);
    });

    test(
      'privacy cleanup retires only the links whose project differs in '
      'privacy from the task',
      () async {
        final private = projectEntry.copyWith(
          meta: projectMeta.copyWith(id: 'project-private', private: true),
        );
        when(
          () => mockDb.entityById('project-private'),
        ).thenAnswer((_) async => toDbEntity(private));
        when(() => mockDb.entityById(taskEntry.id)).thenAnswer(
          (_) async => toDbEntity(
            taskEntry.copyWith(meta: taskMeta.copyWith(private: true)),
          ),
        );
        final public = projectLink(projectEntry.id);
        stubLiveLinks([projectLink('project-private'), public]);

        expect(
          await repository.unlinkTaskFromProject(
            taskEntry.id,
            onlyIfPrivacyMismatched: true,
          ),
          isTrue,
        );

        expect(written().single.id, public.id);
      },
    );

    test(
      'writes nothing when the live links changed before the transaction',
      () async {
        var reads = 0;
        when(
          () => mockDb.getLiveProjectLinksForTask(taskEntry.id),
        ).thenAnswer(
          // Each call reads both links, and finds one gone in its
          // transaction.
          (_) async => (++reads).isOdd ? [shown, underneath] : [shown],
        );

        expect(await repository.unlinkTaskFromProject(taskEntry.id), isFalse);
        expect(
          await repository.linkTaskToProject(
            projectId: projectEntry.id,
            taskId: taskEntry.id,
          ),
          isFalse,
        );

        verifyNever(() => mockDb.upsertEntryLink(any()));
        // The unlink starts over from what is stored three times before it
        // gives up; the move refuses at once. Every clock reserved for the
        // refused writes is released.
        expect(mockVectorClockService.commits, [false, false, false, false]);
      },
    );

    test(
      'privacy cleanup starts over when a project changes privacy before the '
      'transaction, and removes every link that no longer matches',
      () async {
        final private = projectEntry.copyWith(
          meta: projectMeta.copyWith(id: 'project-private', private: true),
        );
        when(() => mockDb.entityById(taskEntry.id)).thenAnswer(
          (_) async => toDbEntity(
            taskEntry.copyWith(meta: taskMeta.copyWith(private: true)),
          ),
        );
        // The first read finds the project private, matching the task; by
        // the transaction, sync has made it public.
        var reads = 0;
        when(() => mockDb.entityById('project-private')).thenAnswer(
          (_) async => toDbEntity(
            ++reads == 1
                ? private
                : private.copyWith(meta: private.meta.copyWith(private: false)),
          ),
        );
        final public = projectLink(projectEntry.id);
        final nowPublic = projectLink('project-private');
        stubLiveLinks([nowPublic, public]);

        expect(
          await repository.unlinkTaskFromProject(
            taskEntry.id,
            onlyIfPrivacyMismatched: true,
          ),
          isTrue,
        );

        expect(
          {for (final link in written()) link.id},
          {
            public.id,
            nowPublic.id,
          },
        );
        expect(mockVectorClockService.commits, [false, true]);
      },
    );

    test(
      'a later tombstone that fails to write rolls back the ones before it',
      () async {
        stubLiveLinks([shown, underneath]);
        var upserts = 0;
        when(
          () => mockDb.upsertEntryLink(any()),
        ).thenAnswer((_) async => ++upserts == 1 ? 1 : 0);

        expect(await repository.unlinkTaskFromProject(taskEntry.id), isFalse);
        expect(upserts, 2);
        expect(mockVectorClockService.commits, [false]);
        verifyNever(() => mockOutboxService.enqueueMessage(any()));
      },
    );
  });

  group('reservation intent', () {
    late MockSyncSequenceLogService mockSequenceLog;

    // Every link write names the link its counter is for, so a crash before
    // the outbox binds the counter can be settled from the link's own clock.
    // The repository never binds the sequence log itself: the outbox does,
    // once the message is durable. The outer `tearDownTestGetIt()` resets the
    // `reRegister`ed mock after every test.
    setUp(() {
      mockSequenceLog = MockSyncSequenceLogService();
      reRegister<SyncSequenceLogService>(mockSequenceLog);
      when(
        () => mockVectorClockService.getNextVectorClock(
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const VectorClock({'d': 1}));
    });

    List<EntryLink> upsertedLinks() => verify(
      () => mockDb.upsertEntryLink(captureAny()),
    ).captured.cast<EntryLink>();

    void verifyNamed(String linkId) => verify(
      () => mockVectorClockService.getNextVectorClock(
        payload: (id: linkId, type: SyncSequencePayloadType.entryLink),
      ),
    ).called(1);

    test('linkTaskToProject names the new link', () async {
      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => null);

      final result = await repository.linkTaskToProject(
        projectId: 'project-001',
        taskId: 'task-001',
      );

      expect(result, isTrue);
      verifyNamed(upsertedLinks().single.id);
      verify(() => mockOutboxService.enqueueMessage(any())).called(1);
      verifyZeroInteractions(mockSequenceLog);
    });

    test('relinkTask names both the tombstone and the new link', () async {
      final oldLink = EntryLink.project(
        id: 'link-old',
        fromId: 'project-old',
        toId: 'task-001',
        createdAt: testDate,
        updatedAt: testDate,
        vectorClock: null,
      );
      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => oldLink);

      await repository.linkTaskToProject(
        projectId: 'project-001',
        taskId: 'task-001',
      );

      final links = upsertedLinks();
      expect(links.map((link) => link.id), contains('link-old'));
      for (final link in links) {
        verifyNamed(link.id);
      }
      verifyZeroInteractions(mockSequenceLog);
    });

    test('unlinkTaskFromProject names the soft-deleted link', () async {
      final existingLink = EntryLink.project(
        id: 'link-001',
        fromId: 'project-001',
        toId: 'task-001',
        createdAt: testDate,
        updatedAt: testDate,
        vectorClock: null,
      );
      when(
        () => mockDb.getProjectLinkForTask('task-001'),
      ).thenAnswer((_) async => existingLink);

      await repository.unlinkTaskFromProject('task-001');

      verifyNamed('link-001');
      verifyZeroInteractions(mockSequenceLog);
    });
  });

  group('updateStream', () {
    test('delegates to UpdateNotifications', () {
      final stream = Stream<Set<String>>.fromIterable([
        {'project-001'},
      ]);
      when(
        () => mockNotifications.updateStream,
      ).thenAnswer((_) => stream);

      expect(repository.updateStream, stream);
    });
  });

  group('resolveAffectedProjectIds', () {
    test('combines direct project ids with task-derived project ids', () async {
      when(
        () => mockDb.getExistingProjectIds({'project-001', 'task-001'}),
      ).thenAnswer((_) async => {'project-001'});
      when(
        () => mockDb.getProjectIdsForTaskIds({'project-001', 'task-001'}),
      ).thenAnswer((_) async => {'project-002'});

      final result = await repository.resolveAffectedProjectIds({
        'project-001',
        'task-001',
      });

      expect(result, {'project-001', 'project-002'});
    });

    test('strips PROJECT_ENTITY_UPDATE: prefix before DB lookup', () async {
      when(
        () => mockDb.getExistingProjectIds({'project-001'}),
      ).thenAnswer((_) async => {'project-001'});
      when(
        () => mockDb.getProjectIdsForTaskIds({'project-001'}),
      ).thenAnswer((_) async => {});

      final result = await repository.resolveAffectedProjectIds({
        projectEntityUpdateNotification('project-001'),
      });

      expect(result, {'project-001'});
    });
  });

  group('getProjectsOverview — extra categories without cache entry', () {
    // Lines 162, 164-166: exercises the null-name fallback in the sort
    // comparator for extra category IDs not present in categoriesById.
    test(
      'sorts extra categories by id when category definition is absent',
      () async {
        // Two projects with category IDs that are NOT in the sorted list and
        // NOT in categoriesById, so the sort falls back to the raw ID string.
        final projectZebra = makeTestProject(
          id: 'project-z',
          title: 'Zebra Project',
          categoryId: 'zzz-unknown',
        );
        final projectAlpha = makeTestProject(
          id: 'project-a',
          title: 'Alpha Project',
          categoryId: 'aaa-unknown',
        );

        // Neither unknown category is in entitiesCache → falls back to id sort.
        when(
          () => mockEntitiesCacheService.categoriesById,
        ).thenReturn({
          // Intentionally empty: no entry for 'aaa-unknown' or 'zzz-unknown'.
        });
        when(
          () => mockEntitiesCacheService.sortedCategories,
        ).thenReturn([]);

        when(() => mockDb.getVisibleProjects()).thenAnswer(
          (_) async => [projectZebra, projectAlpha],
        );
        when(
          () => mockDb.getProjectTaskRollups(any()),
        ).thenAnswer((_) async => {});

        final result = await repository.getProjectsOverview(
          query: const ProjectsQuery(),
        );

        // 'aaa-unknown' sorts before 'zzz-unknown' alphabetically.
        expect(result.groups, hasLength(2));
        expect(result.groups[0].categoryId, 'aaa-unknown');
        expect(result.groups[1].categoryId, 'zzz-unknown');
      },
    );

    test(
      'sorts extra categories by name when one has a definition and one does not',
      () async {
        // 'known-cat' has a CategoryDefinition with name "Bravo".
        // 'orphan-cat' has no definition — falls back to its raw ID "orphan-cat".
        // Alphabetically "Bravo" < "orphan-cat", so known-cat group comes first.
        final knownProject = makeTestProject(
          id: 'project-known',
          title: 'Known Project',
          categoryId: 'known-cat',
        );
        final orphanProject = makeTestProject(
          id: 'project-orphan',
          title: 'Orphan Project',
          categoryId: 'orphan-cat',
        );

        final bravoCategory = CategoryTestUtils.createTestCategory(
          id: 'known-cat',
          name: 'Bravo',
        );

        when(
          () => mockEntitiesCacheService.categoriesById,
        ).thenReturn({bravoCategory.id: bravoCategory});
        when(
          () => mockEntitiesCacheService.sortedCategories,
        ).thenReturn([]); // neither is in the sorted list → both are extras

        when(() => mockDb.getVisibleProjects()).thenAnswer(
          (_) async => [orphanProject, knownProject],
        );
        when(
          () => mockDb.getProjectTaskRollups(any()),
        ).thenAnswer((_) async => {});

        final result = await repository.getProjectsOverview(
          query: const ProjectsQuery(),
        );

        expect(result.groups, hasLength(2));
        // 'Bravo'.toLowerCase() < 'orphan-cat'.toLowerCase()
        expect(result.groups[0].categoryId, 'known-cat');
        expect(result.groups[1].categoryId, 'orphan-cat');
      },
    );
  });

  group('watchProjectsOverview — pending re-fetch', () {
    // Lines 229, 231: a second notification arrives while the first fetch is
    // still in flight; pendingRefetch is set and triggers a second doFetch().
    test('coalesces concurrent notifications into a single re-fetch', () async {
      // Each call to getVisibleProjects completes synchronously in our mock,
      // but we need to simulate overlap. We use a Completer so the first fetch
      // pauses until we explicitly let it through.
      final firstFetchCompleter = Completer<List<ProjectEntry>>();
      var callCount = 0;

      final projectV1 = makeTestProject(
        id: 'project-prf',
        title: 'V1',
        categoryId: workCategory.id,
      );
      final projectV2 = makeTestProject(
        id: 'project-prf',
        title: 'V2',
        categoryId: workCategory.id,
      );

      when(() => mockDb.getVisibleProjects()).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) {
          return firstFetchCompleter.future;
        }
        return [projectV2];
      });
      when(
        () => mockDb.getProjectTaskRollups(any()),
      ).thenAnswer(
        (_) async => {
          'project-prf': (
            totalTaskCount: 1,
            completedTaskCount: 0,
          ),
        },
      );

      final stream = repository.watchProjectsOverview(
        query: const ProjectsQuery(),
      );

      // Collect emitted titles.
      final emittedTitles = <String>[];
      final subscription = stream.listen((snapshot) {
        for (final group in snapshot.groups) {
          for (final item in group.projects) {
            emittedTitles.add(item.project.data.title);
          }
        }
      });

      // Let onListen fire — starts first fetch (which is now paused).
      await Future<void>.microtask(() {});

      // Two rapid notifications arrive while fetch-1 is still in flight.
      // Draining the queue lets the (zero-length) debounce fire while the
      // first fetch is still paused, so the refetch is parked as pending
      // rather than started — a bare microtask would let fetch-1 finish
      // first and never exercise the pending path.
      updateStreamController
        ..add({taskNotification})
        ..add({projectNotification});
      await pumpEventQueue();
      expect(callCount, 1, reason: 'the refetch waits for fetch-1');

      // Release the first fetch — the pendingRefetch flag causes a second
      // doFetch() in the finally block.
      firstFetchCompleter.complete([projectV1]);

      // Allow both doFetch completions to propagate — drain the event queue
      // deterministically (fake-time policy).
      await pumpEventQueue();

      await subscription.cancel();

      // The stream must have emitted at least two snapshots: one for the
      // initial V1 fetch and one for the coalesced V2 re-fetch.
      expect(emittedTitles, containsAllInOrder(['V1', 'V2']));
      // All rapid notifications were coalesced — only two DB calls total.
      expect(callCount, 2);
    });
  });

  group('outbox-failure error logging', () {
    // Lines 367, 506, 517, 544, 555: DomainLogger.error is called when
    // OutboxService.enqueueMessage throws after a committed link write.
    late MockDomainLogger mockDomainLogger;

    setUp(() {
      mockDomainLogger = MockDomainLogger();
      when(
        () => mockDomainLogger.error(
          any<LogDomain>(),
          any<Object>(),
          message: any<String>(named: 'message'),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: any<String>(named: 'subDomain'),
        ),
      ).thenReturn(null);
      reRegister<DomainLogger>(mockDomainLogger);
    });

    test(
      'linkTaskToProject logs DomainLogger.error when outbox enqueue throws',
      () async {
        // Make outbox throw *after* the link row is written.
        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenThrow(StateError('outbox boom'));

        when(
          () => mockDb.getProjectLinkForTask('task-001'),
        ).thenAnswer((_) async => null);
        when(
          () => mockVectorClockService.getNextVectorClock(
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => const VectorClock({'d': 1}));

        // The operation should still return true — commit-on-write invariant.
        final result = await repository.linkTaskToProject(
          projectId: 'project-001',
          taskId: 'task-001',
        );

        expect(result, isTrue);
        verify(
          () => mockDomainLogger.error(
            LogDomain.sync,
            any<Object>(),
            message: any<String>(
              named: 'message',
              that: contains('outbox enqueue failed after linkTaskToProject'),
            ),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'linkTaskToProject.enqueue',
          ),
        ).called(1);
      },
    );

    test(
      '_relinkTask logs DomainLogger.error when outbox enqueue throws',
      () async {
        final oldLink = EntryLink.project(
          id: 'link-relink',
          fromId: 'project-old',
          toId: 'task-001',
          createdAt: testDate,
          updatedAt: testDate,
          vectorClock: null,
        );

        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenThrow(StateError('outbox boom during relink'));

        when(
          () => mockDb.getProjectLinkForTask('task-001'),
        ).thenAnswer((_) async => oldLink);
        when(
          () => mockVectorClockService.getNextVectorClock(
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => const VectorClock({'d': 2}));

        // The relink should succeed (link rows persisted) but log the error.
        final result = await repository.linkTaskToProject(
          projectId: 'project-001',
          taskId: 'task-001',
        );

        expect(result, isTrue);
        verify(
          () => mockDomainLogger.error(
            LogDomain.sync,
            any<Object>(),
            message: any<String>(
              named: 'message',
              that: contains('outbox enqueue failed after _relinkTask'),
            ),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: '_relinkTask.enqueue',
          ),
        ).called(1);
      },
    );

    test(
      'unlinkTaskFromProject logs DomainLogger.error when outbox enqueue throws',
      () async {
        final existingLink = EntryLink.project(
          id: 'link-unlink',
          fromId: 'project-001',
          toId: 'task-001',
          createdAt: testDate,
          updatedAt: testDate,
          vectorClock: null,
        );

        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenThrow(StateError('outbox boom during unlink'));

        when(
          () => mockDb.getProjectLinkForTask('task-001'),
        ).thenAnswer((_) async => existingLink);
        when(
          () => mockVectorClockService.getNextVectorClock(
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => const VectorClock({'d': 3}));

        // The unlink should succeed — link row already soft-deleted on disk.
        final result = await repository.unlinkTaskFromProject('task-001');

        expect(result, isTrue);
        verify(
          () => mockDomainLogger.error(
            LogDomain.sync,
            any<Object>(),
            message: any<String>(
              named: 'message',
              that: contains('outbox enqueue failed after _softDeleteLinks'),
            ),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: '_softDeleteLinks.enqueue',
          ),
        ).called(1);
      },
    );
  });

  group('inheritProjectFromTask', () {
    test('returns false when source task has no project', () async {
      when(
        () => mockDb.getProjectForTask('source-task'),
      ).thenAnswer((_) async => null);

      final result = await repository.inheritProjectFromTask(
        sourceTaskId: 'source-task',
        newTaskId: 'new-task',
      );

      expect(result, isFalse);
      verifyNever(() => mockDb.entityById(any()));
    });

    test('links new task to the source task project when found', () async {
      when(
        () => mockDb.getProjectForTask('source-task'),
      ).thenAnswer((_) async => projectEntry);
      // linkTaskToProject internals
      final newTaskMeta = taskMeta.copyWith(id: 'new-task');
      final newTaskEntry = Task(
        meta: newTaskMeta,
        data: taskEntry.data,
      );
      when(
        () => mockDb.entityById('new-task'),
      ).thenAnswer((_) async => toDbEntity(newTaskEntry));
      when(
        () => mockDb.getProjectLinkForTask('new-task'),
      ).thenAnswer((_) async => null);
      when(
        () => mockVectorClockService.getNextVectorClock(
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const VectorClock({'d': 5}));

      final result = await repository.inheritProjectFromTask(
        sourceTaskId: 'source-task',
        newTaskId: 'new-task',
      );

      expect(result, isTrue);
      // Verify the new task was linked to project-001.
      final captured =
          verify(() => mockDb.upsertEntryLink(captureAny())).captured.single
              as EntryLink;
      expect(captured.fromId, 'project-001');
      expect(captured.toId, 'new-task');
    });
  });

  group('projectRepositoryProvider', () {
    // Line 593: exercises the Riverpod provider factory that reads all
    // five dependencies from getIt. Rather than a constructor smoke test, we
    // assert the factory actually wires each getIt registration into the
    // repository by exercising methods that route through them.
    test(
      'wires getIt dependencies into the constructed repository',
      () async {
        // Register all five dependencies the factory reads from getIt.
        reRegister<JournalDb>(mockDb);
        reRegister<EntitiesCacheService>(mockEntitiesCacheService);
        reRegister<PersistenceLogic>(mockPersistence);
        reRegister<UpdateNotifications>(mockNotifications);
        reRegister<VectorClockService>(mockVectorClockService);

        final container = ProviderContainer(overrides: getItServiceOverrides());
        addTearDown(container.dispose);

        final repo = container.read(projectRepositoryProvider);

        // The provider must cache the same instance across reads (keepAlive).
        expect(
          identical(repo, container.read(projectRepositoryProvider)),
          isTrue,
        );

        // The wired JournalDb is reachable: getProjectById routes through it.
        final project = await repo.getProjectById('project-001');
        expect(project?.data.title, 'Test Project');
        verify(() => mockDb.journalEntityById('project-001')).called(1);

        // The wired PersistenceLogic + UpdateNotifications are reachable:
        // updateProject bumps metadata, persists, and notifies.
        final updatedMeta = projectMeta.copyWith(
          updatedAt: DateTime(2024, 3, 16),
          vectorClock: const VectorClock({'device-1': 2}),
        );
        when(
          () => mockPersistence.updateMetadata(projectMeta),
        ).thenAnswer((_) async => updatedMeta);
        when(
          () => mockPersistence.updateDbEntity(
            projectEntry.copyWith(meta: updatedMeta),
          ),
        ).thenAnswer((_) async => true);

        final updated = await repo.updateProject(projectEntry);
        expect(updated, isTrue);
        verify(
          () => mockNotifications.notify({
            projectEntityUpdateNotification(projectEntry.id),
          }),
        ).called(1);
      },
    );
  });

  group('watchProjectsOverview — cancellation', () {
    test(
      'cancelling the stream disposes the notification subscription: later '
      'notifications trigger no further DB fetches',
      () async {
        var fetches = 0;
        when(() => mockDb.getVisibleProjects()).thenAnswer((_) async {
          fetches++;
          return [
            makeTestProject(
              id: 'project-c1',
              title: 'P',
              categoryId: workCategory.id,
            ),
          ];
        });
        when(() => mockDb.getProjectTaskRollups(any())).thenAnswer(
          (_) async => {},
        );

        final stream = repository.watchProjectsOverview(
          query: const ProjectsQuery(),
        );
        final sub = stream.listen((_) {});
        await pumpEventQueue();
        final fetchesBeforeCancel = fetches;
        expect(fetchesBeforeCancel, greaterThan(0));

        await sub.cancel();

        // A relevant notification after cancel must not re-fetch.
        updateStreamController.add({projectNotification});
        await pumpEventQueue();

        expect(fetches, fetchesBeforeCancel);
      },
    );

    test(
      'cancelling during an in-flight fetch never adds to the closed '
      'controller (isClosed guard)',
      () async {
        final gate = Completer<List<ProjectEntry>>();
        var calls = 0;
        when(() => mockDb.getVisibleProjects()).thenAnswer((_) {
          calls++;
          return gate.future;
        });
        when(() => mockDb.getProjectTaskRollups(any())).thenAnswer(
          (_) async => {},
        );

        final events = <ProjectsOverviewSnapshot>[];
        final sub = repository
            .watchProjectsOverview(query: const ProjectsQuery())
            .listen(events.add);
        await pumpEventQueue();
        expect(calls, 1);

        // Cancel while the initial fetch is still pending, then let the
        // fetch complete — the guard must swallow the late snapshot.
        await sub.cancel();
        gate.complete([
          makeTestProject(
            id: 'project-late',
            title: 'Late',
            categoryId: workCategory.id,
          ),
        ]);
        await pumpEventQueue();

        expect(events, isEmpty);
      },
    );
  });

  group('getProjectsOverview — uncategorized ordering', () {
    test('projects with a null categoryId group last', () async {
      when(() => mockDb.getVisibleProjects()).thenAnswer(
        (_) async => [
          makeTestProject(
            id: 'project-uncat',
            title: 'No category',
          ),
          makeTestProject(
            id: 'project-work',
            title: 'Work project',
            categoryId: workCategory.id,
          ),
        ],
      );
      when(() => mockDb.getProjectTaskRollups(any())).thenAnswer(
        (_) async => {},
      );

      final result = await repository.getProjectsOverview(
        query: const ProjectsQuery(),
      );

      expect(result.groups, hasLength(2));
      expect(result.groups.first.categoryId, workCategory.id);
      expect(result.groups.last.categoryId, isNull);
      expect(
        result.groups.last.projects.single.project.meta.id,
        'project-uncat',
      );
    });
  });

  group('resolveAffectedProjectIds — properties', () {
    test(
      'result is the union of direct and task-derived ids, and prefixed ids '
      'normalize to their bare form',
      () async {
        when(() => mockDb.getExistingProjectIds(any())).thenAnswer(
          (invocation) async {
            final ids = invocation.positionalArguments.first as Set<String>;
            return {
              for (final id in ids)
                if (id.startsWith('proj-')) id,
            };
          },
        );
        when(() => mockDb.getProjectIdsForTaskIds(any())).thenAnswer(
          (invocation) async {
            final ids = invocation.positionalArguments.first as Set<String>;
            return {
              for (final id in ids)
                if (id.startsWith('task-')) 'proj-of-$id',
            };
          },
        );

        final bare = await repository.resolveAffectedProjectIds(
          {'proj-1', 'task-2', 'noise'},
        );
        expect(bare, {'proj-1', 'proj-of-task-2'});

        // Prefix-wrapped ids resolve identically to their bare forms.
        final prefixed = await repository.resolveAffectedProjectIds({
          projectEntityUpdateNotification('proj-1'),
          projectEntityUpdateNotification('task-2'),
          'noise',
        });
        expect(prefixed, bare);
      },
    );
  });

  group('unlinkTaskFromProject across devices', () {
    late JournalDb db;
    late VectorClockService vectorClockService;

    setUp(() async {
      db = JournalDb(inMemoryDatabase: true);
      // The real service: the tombstone's clock is what is under test.
      vectorClockService = buildVectorClockService();
      // A fresh device: its first counter is 0, which VectorClock.compare
      // reads the same as an absent host — the link order must not.
      await vectorClockService.initialized;
      repository = ProjectRepository(
        journalDb: db,
        entitiesCacheService: mockEntitiesCacheService,
        persistenceLogic: mockPersistence,
        updateNotifications: mockNotifications,
        vectorClockService: vectorClockService,
      );
    });

    tearDown(() => db.close());

    test(
      'a removed project link stays removed when a later-stamped copy of the '
      'live link arrives from the device that created it',
      () async {
        // Device A put the task in the project; its wall clock runs well
        // ahead of this device's.
        final fromDeviceA = EntryLink.project(
          id: 'project-link',
          fromId: 'project-001',
          toId: 'task-001',
          createdAt: DateTime(2100),
          updatedAt: DateTime(2100),
          vectorClock: const VectorClock({'device-a': 5}),
        );
        expect(await db.upsertEntryLink(fromDeviceA), 1);

        expect(await repository.unlinkTaskFromProject('task-001'), isTrue);
        final tombstone = (await db.entryLinkById('project-link'))!;
        final host = (await vectorClockService.getHost())!;
        // The tombstone extends the clock of the link it deletes, and is not
        // stamped earlier than that link; the deletion time is this device's.
        expect(tombstone.vectorClock?.vclock, {
          'device-a': 5,
          host: firstVectorClockCounter,
        });
        expect(tombstone.updatedAt, DateTime(2100));
        expect(tombstone.deletedAt!.isBefore(DateTime(2100)), isTrue);

        // Device A's next message for the task embeds its snapshot of the
        // live link; the sync receive upserts it like this.
        expect(await db.upsertEntryLink(fromDeviceA), 0);
        expect(await db.getProjectLinkForTask('task-001'), isNull);
        expect(await db.entryLinkById('project-link'), tombstone);
      },
    );

    test(
      'a finished project is told again when one of its events changes',
      () async {
        final at = DateTime(2026, 5, 13);
        JournalEntity event(String id) => JournalEntity.event(
          meta: Metadata(
            id: id,
            createdAt: at,
            updatedAt: at,
            dateFrom: at,
            dateTo: at,
          ),
          data: EventData(
            title: id,
            status: EventStatus.completed,
            stars: 0,
          ),
        );
        Future<void> link(String from, String to) => db.upsertEntryLink(
          EntryLink.basic(
            id: '$from-$to',
            fromId: from,
            toId: to,
            createdAt: at,
            updatedAt: at,
            vectorClock: null,
          ),
        );
        Future<void> saveProject(ProjectStatus status) =>
            db.upsertJournalDbEntity(
              toDbEntity(
                projectEntry.copyWith(
                  meta: projectEntry.meta.copyWith(
                    updatedAt: status.createdAt,
                  ),
                  data: projectEntry.data.copyWith(status: status),
                ),
              ),
            );
        Future<Set<String>> affected(String id, String token) =>
            repository.resolveAffectedProjectIds({id, token});

        await saveProject(
          ProjectStatus.active(id: 'a', createdAt: at, utcOffset: 0),
        );
        await db.upsertJournalDbEntity(toDbEntity(taskEntry));
        await repository.linkTaskToProject(
          projectId: 'project-001',
          taskId: 'task-001',
        );
        final deleted = event('from-task');
        for (final entry in [
          event('to-task'),
          deleted.copyWith(meta: deleted.meta.copyWith(deletedAt: at)),
          event('alone'),
        ]) {
          await db.upsertJournalDbEntity(toDbEntity(entry));
        }
        await link('to-task', 'task-001');
        await link('task-001', 'from-task');

        // While it runs, its events are not told.
        expect(await affected('to-task', eventNotification), isEmpty);

        await saveProject(
          ProjectStatus.completed(
            id: 'c',
            createdAt: DateTime(2026, 5, 20),
            utcOffset: 0,
          ),
        );
        expect(await affected('to-task', eventNotification), {'project-001'});
        // Somebody was added to the event.
        expect(await affected('to-task', linkNotification), {'project-001'});
        expect(await affected('from-task', eventNotification), {'project-001'});
        expect(await affected('alone', eventNotification), isEmpty);

        // Linked with the project itself, and changed.
        await link('project-001', 'alone');
        expect(await affected('alone', linkNotification), {'project-001'});
        expect(await affected('alone', eventNotification), {'project-001'});

        // Taken off: nothing links them any more, but the write names both.
        final removed = (await db.entryLinkById('project-001-alone'))!;
        final later = DateTime(2026, 5, 21);
        await db.upsertEntryLink(
          removed.copyWith(updatedAt: later, deletedAt: later),
        );
        expect(await affected('alone', eventNotification), isEmpty);
        expect(
          await repository.resolveAffectedProjectIds({
            removed.fromId,
            removed.toId,
            linkNotification,
          }),
          {'project-001'},
        );
      },
    );

    test(
      'putting a task back into a project it left revives the removed link, '
      'which outranks the removal whatever order a peer receives them in',
      () async {
        await db.upsertJournalDbEntity(toDbEntity(projectEntry));
        await db.upsertJournalDbEntity(toDbEntity(taskEntry));

        expect(
          await repository.linkTaskToProject(
            projectId: 'project-001',
            taskId: 'task-001',
          ),
          isTrue,
        );
        final original = (await db.getProjectLinkForTask('task-001'))!;
        // The id every device derives for this membership (ADR 0096).
        expect(
          original.id,
          entryLinkId(
            fromId: 'project-001',
            toId: 'task-001',
            type: 'ProjectLink',
          ),
        );
        expect(await repository.unlinkTaskFromProject('task-001'), isTrue);
        final removal = (await db.entryLinkById(original.id))!;
        expect(
          await repository.linkTaskToProject(
            projectId: 'project-001',
            taskId: 'task-001',
          ),
          isTrue,
        );

        final revived = (await db.getProjectLinkForTask('task-001'))!;
        expect(revived.id, original.id);
        expect(revived.deletedAt, isNull);

        // A peer that gets the revival before the removal keeps the revival.
        final peer = JournalDb(inMemoryDatabase: true);
        addTearDown(peer.close);
        for (final version in [original, revived, removal]) {
          await peer.upsertEntryLink(version);
        }
        expect(await peer.getProjectLinkForTask('task-001'), revived);
      },
    );

    test(
      'moving a task away and back revives its link to the first project',
      () async {
        final otherProject = projectEntry.copyWith(
          meta: projectMeta.copyWith(id: 'project-002'),
        );
        for (final entity in [projectEntry, otherProject, taskEntry]) {
          await db.upsertJournalDbEntity(toDbEntity(entity));
        }

        for (final projectId in ['project-001', 'project-002']) {
          expect(
            await repository.linkTaskToProject(
              projectId: projectId,
              taskId: 'task-001',
            ),
            isTrue,
          );
        }
        final removed = (await db.linksBetween(
          'project-001',
          'task-001',
        )).single;
        expect(removed.deletedAt, isNotNull);

        expect(
          await repository.linkTaskToProject(
            projectId: 'project-001',
            taskId: 'task-001',
          ),
          isTrue,
        );
        final current = (await db.getProjectLinkForTask('task-001'))!;
        expect(current.id, removed.id);
        expect(current.fromId, 'project-001');
        final host = (await vectorClockService.getHost())!;
        // The revival extends the removal's clock.
        expect(
          current.vectorClock!.vclock[host],
          greaterThan(removed.vectorClock!.vclock[host]!),
        );
        expect(
          (await db.linksBetween('project-002', 'task-001')).single.deletedAt,
          isNotNull,
        );
      },
    );
  });
}
