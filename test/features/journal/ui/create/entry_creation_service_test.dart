import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/database/journal_db/config_flags.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/ai/backfill/inference_backfill_queue.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/repository/clipboard_repository.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/speech/repository/audio_recorder_repository.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/state/recording_start_guard.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/logic/repositories/entry_category_move.dart';
import 'package:lotti/logic/services/geolocation_service.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/logging_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/notification_service.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:record/record.dart' show Amplitude;

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/path_provider.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('EntryCreationService', () {
    late JournalDb journalDb;
    late SettingsDb settingsDb;
    late MockTimeService mockTimeService;
    late MockNavService mockNavService;
    late MockEntitiesCacheService mockEntitiesCacheService;
    late MockTaskAgentService mockTaskAgentService;
    late EntryCreationService service;

    setUpAll(() async {
      await getIt.reset();
      setFakeDocumentsPath();
      registerFallbackValue(fallbackJournalEntity);
      registerFallbackValue(fallbackSyncMessage);
      // The failing-persistence case stubs createTaskEntry with `any` for
      // its TaskData and EntryText arguments.
      registerAllFallbackValues();

      final mockNotificationService = MockNotificationService();
      final mockUpdateNotifications = MockUpdateNotifications();
      final mockFts5Db = MockFts5Db();
      final mockOutboxService = MockOutboxService();
      final mockGeolocationService = MockGeolocationService();
      mockTimeService = MockTimeService();
      mockNavService = MockNavService();

      settingsDb = SettingsDb(inMemoryDatabase: true);
      journalDb = JournalDb(inMemoryDatabase: true);
      await initConfigFlags(journalDb, inMemoryDatabase: true);

      when(mockNotificationService.updateBadge).thenAnswer((_) async {});
      when(
        () => mockUpdateNotifications.updateStream,
      ).thenAnswer((_) => Stream<Set<String>>.fromIterable([]));
      when(
        () => mockNotificationService.cancelNotification(any()),
      ).thenAnswer((_) async {});
      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});
      when(() => mockTimeService.start(any(), any())).thenAnswer((_) async {});
      when(() => mockNavService.beamToNamed(any())).thenReturn(null);
      // createTaskAndOpen looks the category up for its default profile and
      // agent template; tests that need one stub the lookup themselves.
      mockEntitiesCacheService = MockEntitiesCacheService();
      when(
        () => mockEntitiesCacheService.getCategoryById(any()),
      ).thenReturn(null);
      mockTaskAgentService = MockTaskAgentService();

      getIt
        ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
        ..registerSingleton<Directory>(Directory.systemTemp)
        ..registerSingleton<SettingsDb>(settingsDb)
        ..registerSingleton<Fts5Db>(mockFts5Db)
        ..registerSingleton<UserActivityService>(UserActivityService())
        ..registerSingleton<JournalDb>(journalDb)
        ..registerSingleton<LoggingService>(LoggingService())
        ..registerSingleton<OutboxService>(mockOutboxService)
        ..registerSingleton<NotificationService>(mockNotificationService)
        ..registerSingleton<VectorClockService>(buildVectorClockService())
        ..registerSingleton<MetadataService>(
          MetadataService(
            vectorClockService: getIt<VectorClockService>(),
          ),
        )
        ..registerSingleton<GeolocationService>(mockGeolocationService)
        ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
        ..registerSingleton<TimeService>(mockTimeService)
        ..registerSingleton<NavService>(mockNavService)
        ..registerSingleton<PersistenceLogic>(buildPersistenceLogic());

      final container = ProviderContainer(
        overrides: withServiceOverrides([
          taskAgentServiceProvider.overrideWithValue(mockTaskAgentService),
        ]),
      );
      service = container.read(entryCreationServiceProvider);
    });

    tearDownAll(() async {
      await getIt.reset();
    });

    // The mocks keep their setUpAll stubs; a call one test records must not
    // count in another's verify, whatever order the tests run in.
    setUp(() {
      clearInteractions(mockTimeService);
      clearInteractions(mockNavService);
    });

    test('createTextEntry creates and stores a text entry', () async {
      final entry = await service.createTextEntry();

      expect(entry, isNotNull);
      expect(entry?.entryText?.plainText, '');

      // Verify it was saved to database
      final retrieved = await journalDb.journalEntityById(entry!.meta.id);
      expect(retrieved, isNotNull);
      expect(retrieved?.meta.id, entry.meta.id);
    });

    test('createTextEntry with linkedId does not navigate', () async {
      final parent = await service.createTextEntry();
      expect(parent, isNotNull);

      // Clear previous interactions
      reset(mockNavService);

      final linked = await service.createTextEntry(linkedId: parent!.meta.id);

      expect(linked, isNotNull);

      // Linked entries should not trigger navigation
      verifyNever(() => mockNavService.beamToNamed(any()));
    });

    test('createTextEntry without linkedId triggers navigation', () async {
      final entry = await service.createTextEntry();

      expect(entry, isNotNull);

      // Should navigate when not linked
      verify(
        () => mockNavService.beamToNamed('/journal/${entry!.meta.id}'),
      ).called(1);
    });

    test('createTimerEntry without linked creates simple timer', () async {
      final timer = await service.createTimerEntry();

      expect(timer, isNotNull);

      // TimeService.start should not be called when no linked entry
      verifyNever(() => mockTimeService.start(any(), any()));
    });

    test('createTimerEntry with linked entry starts timer', () async {
      final parent = await service.createTextEntry();
      expect(parent, isNotNull);

      final timer = await service.createTimerEntry(linked: parent);

      expect(timer, isNotNull);

      // TimeService.start should be called with both entries
      verify(() => mockTimeService.start(timer!, parent)).called(1);
    });

    group('createTaskAndOpen', () {
      setUp(() {
        reset(mockNavService);
        when(() => mockNavService.beamToNamed(any())).thenReturn(null);
        reset(mockTaskAgentService);
        // The mocks live for the whole file; clear earlier tests' lookups
        // so verifyNever sees only this test's.
        reset(mockEntitiesCacheService);
        when(
          () => mockEntitiesCacheService.getCategoryById(any()),
        ).thenReturn(null);
      });

      test('stores a task linked to the given entry and opens it', () async {
        final parent = await service.createTextEntry();
        expect(parent, isNotNull);
        reset(mockNavService);
        when(() => mockNavService.beamToNamed(any())).thenReturn(null);

        final task = await service.createTaskAndOpen(
          linkedId: parent!.meta.id,
        );

        expect(task, isA<Task>());
        final stored = await journalDb.journalEntityById(task!.meta.id);
        expect(stored, isA<Task>());
        final linked = await journalDb.getLinkedEntities(parent.meta.id);
        expect(linked.map((entity) => entity.meta.id), [task.meta.id]);
        verify(
          () => mockNavService.beamToNamed('/tasks/${task.meta.id}'),
        ).called(1);
      });

      test('stores the given category on the task', () async {
        const testCategoryId = 'task-category-123';

        final task = await service.createTaskAndOpen(
          categoryId: testCategoryId,
        );

        expect(task?.meta.categoryId, testCategoryId);
      });

      test("hands the task its category's default agent", () async {
        final category = categoryMindfulness.copyWith(
          defaultTemplateId: 'template-id',
        );
        when(
          () => mockEntitiesCacheService.getCategoryById(category.id),
        ).thenReturn(category);
        when(
          () => mockTaskAgentService.createTaskAgent(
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

        final task = await service.createTaskAndOpen(categoryId: category.id);
        // The assignment is fire-and-forget; let it land.
        await Future<void>.delayed(Duration.zero);

        verify(
          () => mockTaskAgentService.createTaskAgent(
            taskId: task!.meta.id,
            templateId: 'template-id',
            profileId: any(named: 'profileId'),
            setupOrigin: any(named: 'setupOrigin'),
            setupOriginEntityId: category.id,
            allowedCategoryIds: {category.id},
            awaitContent: any(named: 'awaitContent'),
            automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
          ),
        ).called(1);
      });

      test('a category without a default template assigns no agent', () async {
        when(
          () => mockEntitiesCacheService.getCategoryById(
            categoryMindfulness.id,
          ),
        ).thenReturn(categoryMindfulness);

        final task = await service.createTaskAndOpen(
          categoryId: categoryMindfulness.id,
        );
        await Future<void>.delayed(Duration.zero);

        expect(task, isNotNull);
        verifyNever(
          () => mockTaskAgentService.createTaskAgent(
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

      test('a disposed profile cannot navigate after a task write', () async {
        final pending = Completer<Task?>();
        final persistence = MockPersistenceLogic();
        when(
          () => persistence.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
          ),
        ).thenAnswer((_) => pending.future);
        final scope = ProviderContainer(
          overrides: withServiceOverrides([
            persistenceLogicProvider.overrideWithValue(persistence),
            taskAgentServiceProvider.overrideWithValue(mockTaskAgentService),
          ]),
        );
        final write = scope
            .read(entryCreationServiceProvider)
            .createTaskAndOpen();
        scope.dispose();
        final saved = TestTaskFactory.create(id: 'old-task');
        pending.complete(saved);
        expect(await write, same(saved));
        verifyNever(() => mockNavService.beamToNamed(any()));
        verifyZeroInteractions(mockTaskAgentService);
      });

      test('a failed creation opens nothing and assigns no agent', () async {
        // The global generation still has working persistence. Only this
        // profile refuses the task.
        final failing = MockPersistenceLogic();
        when(
          () => failing.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
          ),
        ).thenAnswer((_) async => null);
        final scope = ProviderContainer(
          overrides: withServiceOverrides([
            persistenceLogicProvider.overrideWithValue(failing),
            taskAgentServiceProvider.overrideWithValue(mockTaskAgentService),
          ]),
        );
        addTearDown(scope.dispose);
        final task = await scope
            .read(entryCreationServiceProvider)
            .createTaskAndOpen();

        expect(task, isNull);
        verifyNever(() => mockNavService.beamToNamed(any()));
        verifyNever(() => mockEntitiesCacheService.getCategoryById(any()));
      });
    });

    test('createTextEntry with categoryId stores category', () async {
      const testCategoryId = 'test-category-123';

      final entry = await service.createTextEntry(
        categoryId: testCategoryId,
      );

      expect(entry, isNotNull);
      expect(entry?.meta.categoryId, testCategoryId);
    });

    test('createTimerEntry forwards parent categoryId', () async {
      const testCategoryId = 'parent-category-123';

      // Create a parent entry with a categoryId
      final parent = await service.createTextEntry(
        categoryId: testCategoryId,
      );
      expect(parent, isNotNull);
      expect(parent!.meta.categoryId, testCategoryId);

      final timer = await service.createTimerEntry(linked: parent);

      expect(timer, isNotNull);
      // The timer entry should inherit the parent's categoryId
      expect(timer!.meta.categoryId, testCategoryId);

      // Timer should also have been started
      verify(() => mockTimeService.start(timer, parent)).called(1);
    });

    test(
      'createChecklist forwards taskId and returns the repo result',
      () async {
        final mockChecklistRepository = MockChecklistRepository();
        final task = await service.createTextEntry();
        expect(task, isNotNull);
        final fakeTaskId = task!.meta.id;
        // Build a minimal Task entity to pass into createChecklist.
        final taskEntity = Task(
          meta: task.meta,
          data: TaskData(
            status: TaskStatus.open(
              id: 'status',
              createdAt: task.meta.createdAt,
              utcOffset: 0,
            ),
            dateFrom: task.meta.dateFrom,
            dateTo: task.meta.dateTo,
            statusHistory: const [],
            title: 'Test task',
          ),
        );

        final fakeReturnedChecklist = await service.createTextEntry();
        when(
          () => mockChecklistRepository.createChecklist(
            taskId: any(named: 'taskId'),
          ),
        ).thenAnswer(
          (_) async => (
            checklist: fakeReturnedChecklist,
            createdItems:
                const <
                  ({
                    String id,
                    String title,
                    bool isChecked,
                  })
                >[],
          ),
        );

        final container = ProviderContainer(
          overrides: withServiceOverrides([
            checklistRepositoryProvider.overrideWithValue(
              mockChecklistRepository,
            ),
          ]),
        );
        addTearDown(container.dispose);

        // The task's page keeps the intent alive.
        final focus = taskFocusControllerProvider(fakeTaskId);
        container.listen(focus, (_, _) {});

        final scopedService = container.read(entryCreationServiceProvider);
        final result = await scopedService.createChecklist(task: taskEntity);

        expect(result, equals(fakeReturnedChecklist));
        // The page opens the new checklist ready to type in.
        expect(container.read(focus)?.target, TaskFocusTarget.newChecklist);
        expect(container.read(focus)?.entryId, fakeReturnedChecklist!.meta.id);
        verify(
          () => mockChecklistRepository.createChecklist(taskId: fakeTaskId),
        ).called(1);
      },
    );

    test(
      'createChecklist returns the checklist when the profile went away '
      'during the write',
      () async {
        final mockChecklistRepository = MockChecklistRepository();
        final written = Completer<JournalEntity?>();
        when(
          () => mockChecklistRepository.createChecklist(
            taskId: any(named: 'taskId'),
          ),
        ).thenAnswer(
          (_) async => (
            checklist: await written.future,
            createdItems: const <({String id, String title, bool isChecked})>[],
          ),
        );
        final container = ProviderContainer(
          overrides: withServiceOverrides([
            checklistRepositoryProvider.overrideWithValue(
              mockChecklistRepository,
            ),
          ]),
        );
        final checklist = await service.createTextEntry();

        final result = container
            .read(entryCreationServiceProvider)
            .createChecklist(task: testTask);
        container.dispose();
        written.complete(checklist);

        expect(await result, checklist);
      },
    );

    test(
      'createChecklist returns null when the repo returns a null checklist',
      () async {
        final mockChecklistRepository = MockChecklistRepository();
        final task = await service.createTextEntry();
        expect(task, isNotNull);
        final taskEntity = Task(
          meta: task!.meta,
          data: TaskData(
            status: TaskStatus.open(
              id: 'status',
              createdAt: task.meta.createdAt,
              utcOffset: 0,
            ),
            dateFrom: task.meta.dateFrom,
            dateTo: task.meta.dateTo,
            statusHistory: const [],
            title: 'Test task',
          ),
        );

        when(
          () => mockChecklistRepository.createChecklist(
            taskId: any(named: 'taskId'),
          ),
        ).thenAnswer(
          (_) async => (
            checklist: null,
            createdItems:
                const <
                  ({
                    String id,
                    String title,
                    bool isChecked,
                  })
                >[],
          ),
        );

        final container = ProviderContainer(
          overrides: withServiceOverrides([
            checklistRepositoryProvider.overrideWithValue(
              mockChecklistRepository,
            ),
          ]),
        );
        addTearDown(container.dispose);

        final focus = taskFocusControllerProvider(taskEntity.id);
        container.listen(focus, (_, _) {});

        final scopedService = container.read(entryCreationServiceProvider);
        final result = await scopedService.createChecklist(task: taskEntity);

        expect(result, isNull);
        expect(container.read(focus), isNull);
      },
    );
  });

  group('catchUpExistingImage', () {
    late List<String> steps;
    late ProviderContainer container;
    late MockEntryCategoryMove categoryMove;
    late MockDomainLogger logger;

    setUp(() {
      steps = [];
      logger = MockDomainLogger();
      categoryMove = MockEntryCategoryMove();
      when(
        () => categoryMove.adoptInto(any(), subjectId: any(named: 'subjectId')),
      ).thenAnswer((invocation) async {
        steps.add(
          'file ${invocation.positionalArguments.single} in '
          "${invocation.namedArguments[#subjectId]}'s category",
        );
      });
      container = ProviderContainer(
        overrides: withServiceOverrides([
          entryCategoryMoveProvider.overrideWithValue(categoryMove),
          inferenceBackfillQueueProvider.overrideWith(
            () => _RecordingQueue(steps),
          ),
          domainLoggerProvider.overrideWithValue(logger),
        ]),
      );
    });

    tearDown(() => container.dispose());

    test("files that photo in its subject's category, then queues its "
        'catch-up alone', () async {
      final catchUp = container
          .read(entryCreationServiceProvider)
          .catchUpExistingImage('event-1');

      await catchUp!('photo-1');

      expect(steps, [
        "file photo-1 in event-1's category",
        'catch up photo-1 for event-1',
      ]);
    });

    test('a step that fails partway — its scope torn down mid-write, say — '
        'is logged, and the picker is not stopped', () async {
      when(
        () => categoryMove.adoptInto(any(), subjectId: any(named: 'subjectId')),
      ).thenAnswer((_) async => throw StateError('scope disposed'));
      final catchUp = container
          .read(entryCreationServiceProvider)
          .catchUpExistingImage('event-1');

      await expectLater(catchUp!('photo-1'), completes);

      expect(steps, isEmpty);
      verify(
        () => logger.error(
          LogDomain.persistence,
          any<Object>(that: isA<StateError>()),
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'catchUpExistingImage',
        ),
      ).called(1);
    });

    test(
      'ends quietly once its scope is gone — a profile switch mid-pick',
      () async {
        final catchUp = container
            .read(entryCreationServiceProvider)
            .catchUpExistingImage('event-1');
        container.dispose();

        await catchUp!('photo-1');

        expect(steps, isEmpty);
      },
    );

    test('has nothing to run without a subject or without a Ref', () {
      expect(
        container.read(entryCreationServiceProvider).catchUpExistingImage(null),
        isNull,
      );
      expect(
        EntryCreationService(
          domainLogger: MockDomainLogger(),
        ).catchUpExistingImage('event-1'),
        isNull,
      );
    });
  });

  // These tests exercise the thin UI-delegating methods of the service
  // (startRecording / importImage / showCreateEntryModal). They need a
  // real BuildContext, so they live in their own group with widget-test
  // GetIt + provider wiring, independent of the database-backed group above.
  group('EntryCreationService UI delegators', () {
    late MockNavService mockNavService;
    late MockAudioRecorderRepository mockAudioRecorderRepository;
    late MockJournalDb mockJournalDb;

    setUp(() {
      mockNavService = MockNavService();
      mockAudioRecorderRepository = MockAudioRecorderRepository();
      mockJournalDb = MockJournalDb();

      when(() => mockNavService.beamToNamed(any())).thenReturn(null);
      when(() => mockNavService.activeRoute).thenReturn('/tasks');
      when(
        () => mockAudioRecorderRepository.amplitudeStream,
      ).thenAnswer((_) => const Stream<Amplitude>.empty());
      when(
        () => mockAudioRecorderRepository.hasPermission(),
      ).thenAnswer((_) async => false);

      // CreateEntryModal's menu list watches config flags via JournalDb.
      when(() => mockJournalDb.watchConfigFlags()).thenAnswer(
        (_) => Stream<Set<ConfigFlag>>.fromIterable([
          {
            const ConfigFlag(
              name: enableEventsFlag,
              description: 'Enable Events?',
              status: true,
            ),
          },
        ]),
      );

      getIt
        ..registerSingleton<NavService>(mockNavService)
        ..registerSingleton<JournalDb>(mockJournalDb)
        ..registerSingleton<LoggingService>(LoggingService())
        ..registerSingleton<DomainLogger>(
          DomainLogger(loggingService: getIt<LoggingService>()),
        );
    });

    tearDown(getIt.reset);

    /// Pumps a button that, when tapped, invokes [onTap] with the button's
    /// BuildContext. Returns the [EntryCreationService] read from the scope so
    /// callers can assert on its side effects.
    Future<EntryCreationService> pumpServiceHost(
      WidgetTester tester, {
      required void Function(EntryCreationService service, BuildContext context)
      onTap,
      List<Override> overrides = const [],
    }) async {
      late EntryCreationService service;
      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            journalDbProvider.overrideWithValue(mockJournalDb),
            ...overrides,
          ]),
          child: MaterialApp(
            builder: LegacyMaterialBridge.builder,
            theme: resolveTestTheme(),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Consumer(
              builder: (context, ref, _) {
                service = ref.read(entryCreationServiceProvider);
                return Scaffold(
                  body: ElevatedButton(
                    onPressed: () => onTap(service, context),
                    child: const Text('go'),
                  ),
                );
              },
            ),
          ),
        ),
      );
      // Static host (a single button) — one frame is enough; no animations
      // to settle.
      await tester.pump();
      return service;
    }

    testWidgets(
      'startRecording starts a take on the recording strip for the subject '
      'and category, answering what the session answers',
      (tester) async {
        late ProviderContainer container;
        Future<String?>? started;
        await pumpServiceHost(
          tester,
          overrides: [
            audioRecorderRepositoryProvider.overrideWithValue(
              mockAudioRecorderRepository,
            ),
            navServiceProvider.overrideWithValue(mockNavService),
          ],
          onTap: (service, context) {
            container = ProviderScope.containerOf(context);
            started = service.startRecording(
              linkedId: 'task-1',
              categoryId: 'cat-1',
            );
          },
        );

        await tester.tap(find.text('go'));
        await tester.pump();

        // The microphone is refused here, so the session reports that and
        // answers null.
        expect(await started, isNull);
        expect(
          container.read(recordingFailureProvider),
          InlineRecordingFailure.microphoneDenied,
        );
        expect(
          container.read(audioRecorderControllerProvider.notifier).categoryId,
          'cat-1',
        );
      },
    );

    test(
      'startRecording without a Ref answers null and touches nothing',
      () async {
        final service = EntryCreationService(domainLogger: MockDomainLogger());
        expect(
          await service.startRecording(linkedId: 'task-1', categoryId: 'cat-1'),
          isNull,
        );
      },
    );

    testWidgets(
      'importImage delegates to the photo importer and returns when denied',
      (tester) async {
        const channel = MethodChannel('com.fluttercandies/photo_manager');
        final methodCalls = <String>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          (call) async {
            methodCalls.add(call.method);
            if (call.method == 'requestPermissionExtend') {
              // Index 2 == PermissionState.denied -> importer returns early.
              return 2;
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            null,
          ),
        );

        Future<void>? returnedFuture;
        await pumpServiceHost(
          tester,
          onTap: (service, context) {
            returnedFuture = service.importImage(
              context,
              linkedId: 'linked-1',
              categoryId: 'cat-1',
            );
          },
        );

        await tester.tap(find.text('go'));
        // The denied-permission path opens no UI — a single frame plus the
        // awaited Future below is all the synchronization needed.
        await tester.pump();

        // The delegated importer actually ran (it asked for permission) and
        // the returned Future completed without throwing.
        expect(methodCalls, contains('requestPermissionExtend'));
        expect(returnedFuture, isNotNull);
        await expectLater(returnedFuture, completes);
      },
    );

    group('pasteImage', () {
      const failed = "Couldn't paste an image from the clipboard";

      /// Taps a paste whose clipboard answers with [read].
      Future<void> paste(
        WidgetTester tester,
        ClipboardImageReader read, {
        DomainLogger? logger,
      }) async {
        Future<void>? pasted;
        await pumpServiceHost(
          tester,
          overrides: [
            clipboardImageReaderProvider.overrideWithValue(read),
            if (logger != null) domainLoggerProvider.overrideWithValue(logger),
          ],
          onTap: (service, context) =>
              pasted = service.pasteImage(context, linkedId: 'person-1'),
        );
        // The import writes a real file, which needs the real event loop.
        await tester.runAsync(() async {
          await tester.tap(find.text('go'));
          await pasted;
        });
        await tester.pump();
      }

      testWidgets('adds the clipboard image linked to the subject, saying '
          'nothing', (tester) async {
        final documents = Directory.systemTemp.createTempSync('paste_image_');
        addTearDown(() => documents.deleteSync(recursive: true));
        final persistence = MockPersistenceLogic();
        final at = DateTime(2026, 12, 29);
        when(
          () => persistence.createMetadata(
            dateFrom: any(named: 'dateFrom'),
            dateTo: any(named: 'dateTo'),
            uuidV5Input: any(named: 'uuidV5Input'),
            flag: any(named: 'flag'),
            categoryId: any(named: 'categoryId'),
          ),
        ).thenAnswer(
          (_) async => Metadata(
            id: 'pasted',
            createdAt: at,
            updatedAt: at,
            dateFrom: at,
            dateTo: at,
          ),
        );
        when(
          () => persistence.createDbEntity(
            any(),
            linkedId: any(named: 'linkedId'),
            shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
          ),
        ).thenAnswer((_) async => true);
        getIt
          ..registerSingleton<Directory>(documents)
          ..registerSingleton<PersistenceLogic>(persistence);

        await paste(
          tester,
          () async => Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0, 0]),
        );

        verify(
          () => persistence.createDbEntity(
            any(that: isA<JournalImage>()),
            linkedId: 'person-1',
            shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
          ),
        ).called(1);
        expect(find.text(failed), findsNothing);
      });

      for (final (name, bytes) in [
        ('an empty clipboard', null),
        ('text on the clipboard', Uint8List.fromList('some text'.codeUnits)),
      ]) {
        testWidgets('$name tells the user nothing was pasted', (tester) async {
          await paste(tester, () async => bytes);

          expect(find.text(failed), findsOneWidget);
        });
      }

      testWidgets('a clipboard that cannot be read is logged and told, not '
          'thrown', (tester) async {
        final logger = MockDomainLogger();
        final refused = PlatformException(code: 'denied');

        await paste(tester, () async => throw refused, logger: logger);

        expect(find.text(failed), findsOneWidget);
        expect(tester.takeException(), isNull);
        verify(
          () => logger.error(
            LogDomain.persistence,
            refused,
            stackTrace: any(named: 'stackTrace', that: isNotNull),
            subDomain: 'pasteImage',
          ),
        ).called(1);
      });

      test('does nothing without a Ref', () async {
        await expectLater(
          EntryCreationService(
            domainLogger: MockDomainLogger(),
          ).pasteImage(_FakeContext()),
          completes,
        );
      });
    });

    testWidgets(
      'showCreateEntryModal opens the create-entry menu',
      (tester) async {
        await pumpServiceHost(
          tester,
          onTap: (service, context) {
            service.showCreateEntryModal(
              context,
              linkedFromId: 'linked-1',
              categoryId: 'cat-1',
            );
          },
        );

        await tester.tap(find.text('go'));
        // Bounded settle: one frame to start the modal route, then enough
        // time for the sheet's open transition to finish.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // The menu modal rendered its items (Event/Task/Audio/Timer/Text).
        expect(find.byType(DsActionRow), findsWidgets);
        expect(find.byIcon(LottiIcons.addTask), findsOneWidget);
        // Timer item only present because linkedFromId was provided.
        expect(find.byIcon(LottiIcons.timer), findsOneWidget);
      },
    );
  });
}

class _FakeContext extends Fake implements BuildContext;

/// Records which photos are caught up, running no inference.
class _RecordingQueue extends InferenceBackfillQueue {
  new(this.steps);

  final List<String> steps;

  @override
  Future<void> enqueueAllMissing(String subjectId, {String? entryId}) async =>
      steps.add('catch up $entryId for $subjectId');
}
