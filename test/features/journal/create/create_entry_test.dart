import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/database/journal_db/config_flags.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/logic/services/geolocation_service.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/notification_service.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path_provider/path_provider.dart';

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../helpers/fts5_stubs.dart';
import '../../../helpers/path_provider.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

class _RejectingTaskCleanupPersistenceLogic extends PersistenceLogic {
  new({this.commitBeforeFailure = false})
    : super(services: buildPersistenceServices());

  final bool commitBeforeFailure;
  @override
  Future<bool?> updateDbEntity(
    JournalEntity journalEntity, {
    String? linkedId,
    bool enqueueSync = true,
    Future<void> Function()? beforeNotify,
    Future<bool> Function()? precondition,
  }) async {
    if (journalEntity is Task && journalEntity.meta.deletedAt != null) {
      if (commitBeforeFailure) {
        await super.updateDbEntity(journalEntity);
      }
      return false;
    }
    return super.updateDbEntity(
      journalEntity,
      linkedId: linkedId,
      enqueueSync: enqueueSync,
      beforeNotify: beforeNotify,
      precondition: precondition,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setFakeDocumentsPath();
  setUpAll(registerAllFallbackValues);

  test(
    'a pending write keeps the original profile index across replacement',
    () async {
      final pending = Completer<Task?>();
      final first = TestTaskFactory.create(id: 'first');
      final second = TestTaskFactory.create(id: 'second');
      final oldIndex = MockFts5Db();
      final newIndex = MockFts5Db();
      ProviderContainer profile(MockFts5Db index, Future<Task?> result) {
        stubFts5Db(index);
        final persistence = MockPersistenceLogic();
        when(
          () => persistence.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
          ),
        ).thenAnswer((_) => result);
        return ProviderContainer(
          overrides: [
            journalDbProvider.overrideWithValue(MockJournalDb()),
            persistenceLogicProvider.overrideWithValue(persistence),
            projectRepositoryProvider.overrideWithValue(
              MockProjectRepository(),
            ),
            fts5DbProvider.overrideWithValue(() => index),
            domainLoggerProvider.overrideWithValue(MockDomainLogger()),
          ],
        );
      }

      final old = profile(oldIndex, pending.future);
      final write = old.read(taskCreatorProvider).createTask(title: 'First');
      old.dispose();
      final current = profile(newIndex, Future.syncValue(second));
      addTearDown(current.dispose);
      expect(
        await current.read(taskCreatorProvider).createTask(title: 'Second'),
        same(second),
      );
      pending.complete(first);
      expect(await write, same(first));
      verify(() => oldIndex.indexEntities([first])).called(1);
      verify(() => newIndex.indexEntities([second])).called(1);
      verifyNoMoreInteractions(oldIndex);
      verifyNoMoreInteractions(newIndex);
    },
  );

  final mockNotificationService = MockNotificationService();
  final mockUpdateNotifications = MockUpdateNotifications();
  final mockFts5Db = MockFts5Db();
  final mockOutboxService = MockOutboxService();
  final mockTimeService = MockTimeService();
  final mockNavService = MockNavService();
  final mockGeolocationService = MockGeolocationService();

  // Note: Navigation side effects (beamToNamed calls) are intentionally not mocked/verified
  // in these tests. These are unit tests focused on entry creation and persistence logic.
  // Navigation behavior is tested separately in integration/widget tests where the full
  // navigation context is available. The NavService mock is registered to prevent errors,
  // but navigation calls are not asserted as they are implementation details of the
  // create functions, not their core responsibility.
  group('Create Entry Tests - ', () {
    late SettingsDb settingsDb;
    late JournalDb journalDb;
    late MockDomainLogger logger;
    late TaskCreator creator;

    TaskCreator buildCreator({
      ProjectRepository? projects,
      PersistenceLogic? persistence,
    }) {
      final scope = ProviderContainer(
        overrides: withServiceOverrides([
          domainLoggerProvider.overrideWithValue(logger),
          entitiesCacheServiceProvider.overrideWithValue(
            getIt<EntitiesCacheService>(),
          ),
          if (projects != null)
            projectRepositoryProvider.overrideWithValue(projects),
          if (persistence != null)
            persistenceLogicProvider.overrideWithValue(persistence),
        ]),
      );
      addTearDown(scope.dispose);
      return scope.read(taskCreatorProvider);
    }

    // Per-test fresh databases + GetIt registrations: no state accumulates
    // across tests, so no test can depend on entries created by another.
    setUp(() async {
      setFakeDocumentsPath();
      logger = MockDomainLogger();

      settingsDb = SettingsDb(inMemoryDatabase: true);
      journalDb = JournalDb(inMemoryDatabase: true);
      await initConfigFlags(journalDb, inMemoryDatabase: true);

      when(mockNotificationService.updateBadge).thenAnswer((_) async {});

      when(() => mockUpdateNotifications.updateStream).thenAnswer(
        (_) => Stream<Set<String>>.fromIterable([]),
      );

      when(
        () => mockNotificationService.cancelNotification(any()),
      ).thenAnswer((_) async {});

      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});

      when(() => mockTimeService.start(any(), any())).thenAnswer((_) async {});

      final documentsDirectory = await getApplicationDocumentsDirectory();
      await setUpTestGetIt(
        additionalSetup: () {
          getIt
            ..unregister<UpdateNotifications>()
            ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
            ..registerSingleton<Directory>(documentsDirectory)
            ..unregister<SettingsDb>()
            ..registerSingleton<SettingsDb>(settingsDb)
            ..registerSingleton<Fts5Db>(mockFts5Db)
            ..registerSingleton<UserActivityService>(UserActivityService())
            ..unregister<JournalDb>()
            ..registerSingleton<JournalDb>(journalDb)
            ..registerSingleton<OutboxService>(mockOutboxService)
            ..registerSingleton<NotificationService>(mockNotificationService)
            ..registerSingleton<VectorClockService>(buildVectorClockService())
            ..registerSingleton<MetadataService>(
              MetadataService(
                vectorClockService: getIt<VectorClockService>(),
              ),
            )
            ..registerSingleton<GeolocationService>(mockGeolocationService)
            ..registerSingleton<TimeService>(mockTimeService)
            ..registerSingleton<NavService>(mockNavService)
            ..registerSingleton<EntitiesCacheService>(
              MockEntitiesCacheService(),
            )
            ..registerSingleton<PersistenceLogic>(buildPersistenceLogic());
        },
      );
      creator = buildCreator();
    });

    tearDown(() async {
      clearInteractions(mockNotificationService);
      clearInteractions(mockUpdateNotifications);
      clearInteractions(mockFts5Db);
      clearInteractions(mockTimeService);
      clearInteractions(mockOutboxService);
      clearInteractions(mockNavService);
      await tearDownTestGetIt();
      await journalDb.close();
      await settingsDb.close();
    });

    test(
      'an existing creator indexes into the rebuilt search database',
      () async {
        final replacement = MockFts5Db();
        stubFts5Db(replacement);
        await getIt.unregister<Fts5Db>();
        getIt.registerSingleton<Fts5Db>(replacement);

        final task = await creator.createTask(title: 'After rebuild');

        expect(task, isNotNull);
        verify(() => replacement.indexEntities([task!])).called(1);
        verifyNever(() => mockFts5Db.indexEntities(any()));
      },
    );

    test('createTextEntry creates and stores a text entry', () async {
      // Create text entry without linkedId
      final entry = await createTextEntry();

      expect(entry, isNotNull);
      expect(entry, isA<JournalEntry>());
      expect(entry?.entryText?.plainText, '');

      // Verify entry is in database
      final retrieved = await getIt<JournalDb>().journalEntityById(
        entry!.meta.id,
      );
      expect(retrieved, isNotNull);
      expect(retrieved?.meta.id, entry.meta.id);
    });

    test('createTextEntry with linkedId creates linked entry', () async {
      // Create parent entry
      final parent = await createTextEntry();
      expect(parent, isNotNull);

      // Create linked entry
      final linked = await createTextEntry(linkedId: parent!.meta.id);
      expect(linked, isNotNull);

      // Verify link exists
      final linkedEntities = await getIt<JournalDb>().getLinkedEntities(
        parent.meta.id,
      );
      expect(linkedEntities.length, 1);
      expect(linkedEntities.first.meta.id, linked!.meta.id);
    });

    test('createTextEntry with categoryId sets category', () async {
      const testCategoryId = 'test-category-123';

      final entry = await createTextEntry(categoryId: testCategoryId);

      expect(entry, isNotNull);
      expect(entry?.categoryId, testCategoryId);
    });

    test('createTask creates and stores a task', () async {
      final task = await creator.createTask();

      expect(task, isNotNull);
      expect(task, isA<Task>());
      expect(task?.data.title, '');
      expect(task?.data.status, isA<TaskOpen>());
      expect(task?.meta.categoryId, isNull);
      expect(task?.meta.labelIds, isNull);

      // Verify task is in database
      final retrieved = await getIt<JournalDb>().journalEntityById(
        task!.meta.id,
      );
      expect(retrieved, isNotNull);
      expect(retrieved, isA<Task>());
    });

    test(
      'createTask writes a supplied title into the initial entity',
      () async {
        // The link picker creates from a search miss, where the query the user
        // typed already is the title. Applying it after the write would leave
        // the task briefly nameless in every list that reads it.
        final task = await creator.createTask(
          title: 'Write the migration guide',
        );

        expect(task?.data.title, 'Write the migration guide');

        final persisted = await getIt<JournalDb>().journalEntityById(
          task!.meta.id,
        );
        expect((persisted! as Task).data.title, 'Write the migration guide');
      },
    );

    test(
      'createTask inherits privacy from a link-free context and indexes the '
      'title',
      () async {
        final parent = await creator.createTask(
          title: 'Private parent',
        );
        await getIt<PersistenceLogic>().updateJournalEntity(
          parent!.copyWith(meta: parent.meta.copyWith(private: true)),
          parent.meta.copyWith(private: true),
        );

        final child = await creator.createTask(
          title: 'Child of a private task',
          inheritContextFrom: parent.meta.id,
        );

        // Re-read from the database, not the returned object. createDbEntity
        // saves a copyWith'd clone, so asserting on the in-memory Task the
        // caller got back passes even while the stored row is public — which
        // is exactly how the first version of this fix shipped broken.
        final stored = await getIt<JournalDb>().journalEntityById(
          child!.meta.id,
        );
        expect(stored?.meta.private, isTrue);

        // Indexed at once rather than from the change notification a moment
        // later: the link picker's duplicate check may run before that, and
        // would offer to create the task again.
        final indexed = verify(
          () => mockFts5Db.indexEntities(captureAny()),
        ).captured.expand((batch) => batch as List<JournalEntity>);
        expect(
          indexed.map((entity) => entity.meta.id),
          contains(child.meta.id),
        );
      },
    );

    test('createTask derives the id from a uuidV5Input, so a repeated '
        'create makes no second task', () async {
      final first = await creator.createTask(
        title: 'Buy running shoes',
        uuidV5Input: 'goal-agent:item-1:task',
      );
      final again = await creator.createTask(
        title: 'Buy running shoes, again',
        uuidV5Input: 'goal-agent:item-1:task',
      );
      final other = await creator.createTask(
        title: 'Buy running shoes',
        uuidV5Input: 'goal-agent:item-2:task',
      );

      // The id is taken, so the repeat creates nothing and the first task
      // keeps its title; another input is another task.
      expect(again, isNull);
      final stored = await getIt<JournalDb>().journalEntityById(
        first!.meta.id,
      );
      expect((stored! as Task).data.title, 'Buy running shoes');
      expect(other, isNotNull);
      expect(other!.meta.id, isNot(first.meta.id));
      final otherStored = await getIt<JournalDb>().journalEntityById(
        other.meta.id,
      );
      expect((otherStored! as Task).data.title, 'Buy running shoes');
    });

    test('createTask persists inherited task filters', () async {
      const categoryId = 'filtered-category';
      const projectId = 'filtered-project';
      const labelIds = ['label-1', 'label-2'];
      final project = TestProjectFactory.create(
        id: projectId,
        title: 'Filtered Project',
        categoryId: categoryId,
        createdAt: DateTime.utc(2024, 6, 15),
      );
      await getIt<PersistenceLogic>().createDbEntity(project);

      final task = await creator.createTask(
        projectId: projectId,
        labelIds: labelIds,
        status: 'IN PROGRESS',
      );

      expect(task, isNotNull);
      expect(task!.meta.categoryId, categoryId);
      expect(task.meta.labelIds, labelIds);
      expect(task.data.status, isA<TaskInProgress>());
      expect(
        (await journalDb.getProjectForTask(task.meta.id))?.meta.id,
        projectId,
      );

      final persisted = await journalDb.journalEntityById(task.meta.id);
      expect(persisted, isA<Task>());
      expect(persisted!.meta.labelIds, labelIds);
      expect((persisted as Task).data.status, isA<TaskInProgress>());
    });

    for (final projectPrivate in [false, true]) {
      test('createTask rejects conflicting linked privacy before writing '
          '(project private: $projectPrivate)', () async {
        final project = TestProjectFactory.create(id: 'project');
        final parent = TestTaskFactory.create(id: 'parent');
        await getIt<PersistenceLogic>().createDbEntity(
          project.copyWith(
            meta: project.meta.copyWith(private: projectPrivate),
          ),
        );
        await getIt<PersistenceLogic>().createDbEntity(
          parent.copyWith(meta: parent.meta.copyWith(private: !projectPrivate)),
        );
        final before = await journalDb.select(journalDb.journal).get();

        expect(
          await creator.createTask(
            projectId: 'project',
            linkedId: 'parent',
          ),
          isNull,
        );

        // Include tombstones: a create-and-clean-up cycle is not rejection
        // before persistence and would still emit sync events.
        final after = await journalDb.select(journalDb.journal).get();
        expect(after.map((row) => row.id), before.map((row) => row.id));
      });
    }

    for (final privacy in [false, true]) {
      test('createTask accepts matching linked privacy: $privacy', () async {
        final project = TestProjectFactory.create(id: 'project');
        final parent = TestTaskFactory.create(id: 'parent');
        await getIt<PersistenceLogic>().createDbEntity(
          project.copyWith(meta: project.meta.copyWith(private: privacy)),
        );
        await getIt<PersistenceLogic>().createDbEntity(
          parent.copyWith(meta: parent.meta.copyWith(private: privacy)),
        );

        final task = await creator.createTask(
          projectId: 'project',
          linkedId: 'parent',
        );
        expect(task, isNotNull);
        final stored = await journalDb.journalEntityById(task!.meta.id);
        expect(stored?.meta.private, privacy);
        expect(
          (await journalDb.getProjectForTask(task.meta.id))?.meta.id,
          'project',
        );
      });
    }

    test('createTask inherits privacy from its explicit project', () async {
      const projectId = 'private-project';
      final project = TestProjectFactory.create(
        id: projectId,
        categoryId: 'private-category',
      );
      await getIt<PersistenceLogic>().createDbEntity(
        project.copyWith(meta: project.meta.copyWith(private: true)),
      );

      final task = await creator.createTask(projectId: projectId);

      expect(task, isNotNull);
      final persisted = await journalDb.journalEntityById(task!.meta.id);
      expect(persisted?.meta.private, isTrue);
      expect(
        (await journalDb.getProjectForTask(task.meta.id))?.meta.id,
        projectId,
      );
    });

    test(
      'createTask rejects unresolved explicit projects before writing',
      () async {
        final projectRepository = MockProjectRepository();
        creator = buildCreator(projects: projectRepository);
        const missingProjectId = 'missing-project';
        const failingProjectId = 'failing-project';
        when(
          () => projectRepository.getProjectById(missingProjectId),
        ).thenAnswer((_) async => null);
        when(
          () => projectRepository.getProjectById(failingProjectId),
        ).thenThrow(StateError('project lookup failed'));

        for (final projectId in [missingProjectId, failingProjectId]) {
          expect(
            await creator.createTask(projectId: projectId),
            isNull,
            reason: '$projectId must abort task creation',
          );
          verify(
            () => projectRepository.getProjectById(projectId),
          ).called(1);
        }
        verify(
          () => logger.log(
            LogDomain.persistence,
            'Could not resolve project $missingProjectId before task creation',
            subDomain: 'createTask',
            level: InsightLevel.warn,
          ),
        ).called(1);
        verify(
          () => logger.error(
            LogDomain.persistence,
            any<Object>(that: isA<StateError>()),
            stackTrace: any(named: 'stackTrace', that: isNotNull),
            subDomain: 'createTask',
            message: 'Failed to resolve category for project $failingProjectId',
          ),
        ).called(1);
        verifyNever(
          () => projectRepository.linkTaskToProject(
            projectId: any(named: 'projectId'),
            taskId: any(named: 'taskId'),
          ),
        );
      },
    );

    test(
      'createTask uses the explicit project category as authoritative',
      () async {
        const projectId = 'project-with-category';
        const projectCategoryId = 'project-category';
        final projectRepository = MockProjectRepository();
        final project = TestProjectFactory.create(
          id: projectId,
          categoryId: projectCategoryId,
        );
        creator = buildCreator(projects: projectRepository);
        when(
          () => projectRepository.getProjectById(projectId),
        ).thenAnswer((_) async => project);
        when(
          () => projectRepository.linkTaskToProject(
            projectId: projectId,
            taskId: any(named: 'taskId'),
          ),
        ).thenAnswer((_) async => true);

        final task = await creator.createTask(
          projectId: projectId,
          categoryId: 'conflicting-filter-category',
        );

        expect(task, isNotNull);
        expect(task!.meta.categoryId, projectCategoryId);
        verify(
          () => projectRepository.linkTaskToProject(
            projectId: projectId,
            taskId: task.meta.id,
          ),
        ).called(1);
      },
    );

    test(
      'createTask surfaces rejected and throwing explicit project links',
      () async {
        final projectRepository = MockProjectRepository();
        creator = buildCreator(projects: projectRepository);
        final scenarios = <({String projectId, bool throws})>[
          (projectId: 'rejected-project', throws: false),
          (projectId: 'throwing-project', throws: true),
        ];

        for (final scenario in scenarios) {
          String? createdTaskId;
          final project = TestProjectFactory.create(
            id: scenario.projectId,
            categoryId: 'project-category',
          );
          when(
            () => projectRepository.getProjectById(scenario.projectId),
          ).thenAnswer((_) async => project);
          Future<bool> linkCall() => projectRepository.linkTaskToProject(
            projectId: scenario.projectId,
            taskId: any(named: 'taskId'),
          );
          when(linkCall).thenAnswer((invocation) async {
            createdTaskId = invocation.namedArguments[#taskId]! as String;
            if (scenario.throws) {
              throw StateError('project assignment failed');
            }
            return false;
          });

          expect(
            await creator.createTask(
              projectId: scenario.projectId,
            ),
            isNull,
            reason: '${scenario.projectId} must surface its link failure',
          );
          verify(
            () => projectRepository.linkTaskToProject(
              projectId: scenario.projectId,
              taskId: any(named: 'taskId'),
            ),
          ).called(1);
          expect(createdTaskId, isNotNull);
          expect(
            await journalDb.journalEntityById(createdTaskId!),
            isNull,
            reason: 'a failed explicit link must not leave an orphaned task',
          );
          if (scenario.throws) {
            verify(
              () => logger.error(
                LogDomain.persistence,
                any<Object>(that: isA<StateError>()),
                stackTrace: any(named: 'stackTrace', that: isNotNull),
                subDomain: 'createTask',
                message:
                    'Failed to assign project ${scenario.projectId} '
                    'to task $createdTaskId',
              ),
            ).called(1);
          } else {
            verify(
              () => logger.log(
                LogDomain.persistence,
                'Could not assign project ${scenario.projectId} '
                'to task $createdTaskId',
                subDomain: 'createTask',
                level: InsightLevel.warn,
              ),
            ).called(1);
          }
        }
      },
    );

    test(
      'createTask throws when failed project assignment cannot be cleaned up',
      () async {
        const projectId = 'cleanup-failure-project';
        final projectRepository = MockProjectRepository();
        final project = TestProjectFactory.create(
          id: projectId,
          categoryId: 'project-category',
        );
        creator = buildCreator(
          projects: projectRepository,
          persistence: _RejectingTaskCleanupPersistenceLogic(),
        );
        when(
          () => projectRepository.getProjectById(projectId),
        ).thenAnswer((_) async => project);
        String? createdTaskId;
        when(
          () => projectRepository.linkTaskToProject(
            projectId: projectId,
            taskId: any(named: 'taskId'),
          ),
        ).thenAnswer((invocation) async {
          createdTaskId = invocation.namedArguments[#taskId]! as String;
          return false;
        });

        await expectLater(
          creator.createTask(projectId: projectId),
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              contains('could not be soft-deleted'),
            ),
          ),
        );

        expect(createdTaskId, isNotNull);
        expect(
          await journalDb.journalEntityById(createdTaskId!),
          isA<Task>(),
          reason: 'the cleanup failure must be observable, not reported gone',
        );
      },
    );

    test(
      'createTask accepts cleanup committed before a late persistence failure',
      () async {
        const projectId = 'cleanup-failure-project';
        final projectRepository = MockProjectRepository();
        final project = TestProjectFactory.create(
          id: projectId,
          categoryId: 'project-category',
        );
        creator = buildCreator(
          projects: projectRepository,
          persistence: _RejectingTaskCleanupPersistenceLogic(
            commitBeforeFailure: true,
          ),
        );
        when(
          () => projectRepository.getProjectById(projectId),
        ).thenAnswer((_) async => project);
        String? createdTaskId;
        when(
          () => projectRepository.linkTaskToProject(
            projectId: projectId,
            taskId: any(named: 'taskId'),
          ),
        ).thenAnswer((invocation) async {
          createdTaskId = invocation.namedArguments[#taskId]! as String;
          return false;
        });

        expect(
          await creator.createTask(projectId: projectId),
          isNull,
        );

        expect(createdTaskId, isNotNull);
        expect(
          await journalDb.journalEntityById(createdTaskId!),
          isNull,
          reason: 'the committed tombstone must be recognized',
        );
      },
    );

    test('createTask with linkedId and categoryId', () async {
      const testCategoryId = 'task-category-456';
      final parent = await createTextEntry();
      expect(parent, isNotNull);

      final task = await creator.createTask(
        linkedId: parent!.meta.id,
        categoryId: testCategoryId,
      );

      expect(task, isNotNull);
      expect(task?.categoryId, testCategoryId);

      // Verify link exists
      final linkedEntities = await getIt<JournalDb>().getLinkedEntities(
        parent.meta.id,
      );
      expect(linkedEntities.any((e) => e.meta.id == task!.meta.id), true);
    });

    test(
      'creation coordinators persist metadata invariants for every '
      'linkedId/categoryId combination',
      () async {
        final creators =
            <
              String,
              Future<JournalEntity?> Function({
                String? linkedId,
                String? categoryId,
              })
            >{
              'createTextEntry': createTextEntry,
              'createTask': ({linkedId, categoryId}) => creator.createTask(
                linkedId: linkedId,
                categoryId: categoryId,
              ),
              'createEvent': createEvent,
            };

        for (final MapEntry(key: name, value: create) in creators.entries) {
          for (final withLinked in [false, true]) {
            for (final withCategory in [false, true]) {
              final parent = withLinked ? await createTextEntry() : null;
              final categoryId = withCategory
                  ? 'cat-$name-linked-$withLinked'
                  : null;

              final entity = await create(
                linkedId: parent?.meta.id,
                categoryId: categoryId,
              );
              final reason = '$name linked=$withLinked category=$withCategory';

              expect(entity, isNotNull, reason: reason);
              expect(entity!.meta.id, isNotEmpty, reason: reason);

              final persisted = await getIt<JournalDb>().journalEntityById(
                entity.meta.id,
              );
              expect(persisted, isNotNull, reason: reason);
              // Write timestamps are ordered, and the entity time range is
              // valid. (createdAt <= dateTo does NOT hold for tasks: TaskData
              // captures `now` before createMetadata stamps createdAt.)
              expect(
                persisted!.meta.createdAt.isAfter(persisted.meta.updatedAt),
                isFalse,
                reason: '$reason: createdAt must be <= updatedAt',
              );
              expect(
                persisted.meta.dateFrom.isAfter(persisted.meta.dateTo),
                isFalse,
                reason: '$reason: dateFrom must be <= dateTo',
              );
              expect(persisted.categoryId, categoryId, reason: reason);

              if (parent != null) {
                final linkedEntities = await getIt<JournalDb>()
                    .getLinkedEntities(parent.meta.id);
                expect(
                  linkedEntities.any((e) => e.meta.id == entity.meta.id),
                  isTrue,
                  reason: '$reason: link row must exist',
                );
              }
            }
          }
        }
      },
    );

    test('createTask inherits project from linked task', () async {
      const testCategoryId = 'project-inherit-cat';
      final db = getIt<JournalDb>();
      final mockCache =
          getIt<EntitiesCacheService>() as MockEntitiesCacheService;

      when(() => mockCache.getCategoryById(testCategoryId)).thenReturn(null);

      // Create a parent task.
      final parentTask = await creator.createTask(
        categoryId: testCategoryId,
      );
      expect(parentTask, isNotNull);

      // Create a project in the same category.
      final testDate = DateTime(2024, 6, 15);
      final project = ProjectEntry(
        meta: Metadata(
          id: 'project-inherit-001',
          createdAt: testDate,
          updatedAt: testDate,
          dateFrom: testDate,
          dateTo: testDate,
          categoryId: testCategoryId,
        ),
        data: ProjectData(
          title: 'Test Project',
          status: ProjectStatus.active(
            id: 'status-1',
            createdAt: testDate,
            utcOffset: 0,
          ),
          dateFrom: testDate,
          dateTo: testDate,
        ),
      );
      await getIt<PersistenceLogic>().createDbEntity(project);

      // Link the parent task to the project.
      final repo = ProjectRepository(
        journalDb: db,
        entitiesCacheService: getIt<EntitiesCacheService>(),
        persistenceLogic: getIt<PersistenceLogic>(),
        updateNotifications: getIt<UpdateNotifications>(),
        vectorClockService: getIt<VectorClockService>(),
      );
      final linked = await repo.linkTaskToProject(
        projectId: project.meta.id,
        taskId: parentTask!.meta.id,
      );
      expect(linked, isTrue);

      // Create a follow-up task linked to the parent.
      final followUp = await creator.createTask(
        linkedId: parentTask.meta.id,
        categoryId: testCategoryId,
      );
      expect(followUp, isNotNull);

      // Verify the follow-up inherited the project.
      final followUpProject = await db.getProjectForTask(followUp!.meta.id);
      expect(followUpProject, isNotNull);
      expect(followUpProject!.meta.id, project.meta.id);
    });

    test('createTask without linked task does not assign project', () async {
      final task = await creator.createTask();
      expect(task, isNotNull);

      final project = await getIt<JournalDb>().getProjectForTask(task!.meta.id);
      expect(project, isNull);
    });

    test('createEvent creates and stores an event', () async {
      final event = await createEvent();

      expect(event, isNotNull);
      expect(event, isA<JournalEvent>());
      expect(event?.data.title, '');
      expect(event?.data.status, EventStatus.tentative);
      // Events are starred by default (see PersistenceLogic.createEventEntry)
      expect(event?.meta.starred, true);

      // Verify event is in database
      final retrieved = await getIt<JournalDb>().journalEntityById(
        event!.meta.id,
      );
      expect(retrieved, isNotNull);
      expect(retrieved, isA<JournalEvent>());
    });

    test('createEvent with linkedId and categoryId', () async {
      const testCategoryId = 'event-category-789';
      final parent = await createTextEntry();
      expect(parent, isNotNull);

      final event = await createEvent(
        linkedId: parent!.meta.id,
        categoryId: testCategoryId,
      );

      expect(event, isNotNull);
      expect(event?.categoryId, testCategoryId);

      // Verify link exists
      final linkedEntities = await getIt<JournalDb>().getLinkedEntities(
        parent.meta.id,
      );
      expect(linkedEntities.any((e) => e.meta.id == event!.meta.id), true);
    });

    test('createChecklist creates checklist for valid task', () async {
      // Create a task first
      final task = await creator.createTask();
      expect(task, isNotNull);

      // Create ProviderContainer and get a real Ref for testing
      // Note: In Riverpod 3.x, WidgetRef is sealed, so we test the repository directly
      // using a ProviderContainer instead of calling the createChecklist helper function.
      final container = ProviderContainer(overrides: getItServiceOverrides());
      addTearDown(container.dispose);

      // Call the repository directly using the container
      // This is equivalent to what createChecklist does with ref.read(checklistRepositoryProvider)
      final result = await container
          .read(checklistRepositoryProvider)
          .createChecklist(taskId: task!.id);
      final checklist = result.checklist;

      expect(checklist, isNotNull);
      expect(checklist, isA<Checklist>());

      // Verify checklist data integrity
      final checklistEntity = checklist! as Checklist;
      expect(
        checklistEntity.data.title,
        'Todos',
      ); // Default title when none provided
      expect(
        checklistEntity.data.linkedChecklistItems,
        isEmpty,
      ); // No items yet
      expect(checklistEntity.data.linkedTasks, contains(task.id));

      // Verify metadata is properly set
      expect(checklistEntity.meta.id, isNotEmpty);
      expect(checklistEntity.meta.createdAt, isNotNull);
      expect(checklistEntity.meta.updatedAt, isNotNull);
      expect(checklistEntity.meta.vectorClock, isNotNull);

      // Verify task has checklist ID
      final updatedTask = await getIt<JournalDb>().journalEntityById(task.id);
      expect(
        (updatedTask! as Task).data.checklistIds,
        contains(checklist.meta.id),
      );

      // Verify checklist is persisted in database
      final retrievedChecklist = await getIt<JournalDb>().journalEntityById(
        checklist.meta.id,
      );
      expect(retrievedChecklist, isNotNull);
      expect(retrievedChecklist, isA<Checklist>());
    });
  });
}
