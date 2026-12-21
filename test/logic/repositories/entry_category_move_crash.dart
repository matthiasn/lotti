part of 'entry_category_move_test.dart';

// The move against real databases: a task with a project, a linked time
// entry and a checklist with an item, all in one category, moved to another
// — whole, and after an app that died right after the task's write
// (`specs/tla/TaskCategoryMove.tla`).
void _registerDbTests() {
  group('against a real database', () {
    final mockNotificationService = MockNotificationService();
    final mockUpdateNotifications = MockUpdateNotifications();
    final mockFts5Db = MockFts5Db();
    final mockOutboxService = MockOutboxService();
    final mockTimeService = MockTimeService();

    const from = 'cat_from';
    const to = 'cat_to';

    late JournalDb db;
    late SettingsDb settings;
    late ProjectRepository projects;
    late Task task;
    late String entryId;
    late String checklistId;
    late String itemId;

    EntryCategoryMove realMove() => EntryCategoryMove(
      journalRepository: buildJournalRepository(),
      journalDb: db,
      projectRepository: projects,
      intents: CategoryMoveIntents(settingsDb: settings),
      domainLogger: getIt<DomainLogger>(),
    );

    Future<String?> categoryOf(String id) async =>
        (await db.journalEntityById(id))?.meta.categoryId;

    Future<void> expectMovedWhole() async {
      expect(
        [
          for (final id in [task.meta.id, entryId, checklistId, itemId])
            await categoryOf(id),
        ],
        [to, to, to, to],
      );
      // The project stays in the category the task left.
      expect(await projects.getLinkedProjectForTask(task.meta.id), isNull);
    }

    setUp(() async {
      // The fake documents path talks to the platform channel, which needs
      // the binding when this file runs on its own.
      TestWidgetsFlutterBinding.ensureInitialized();
      setFakeDocumentsPath();
      settings = SettingsDb(inMemoryDatabase: true);
      db = JournalDb(inMemoryDatabase: true);
      await initConfigFlags(db, inMemoryDatabase: true);
      when(mockNotificationService.updateBadge).thenAnswer((_) async {});
      when(
        () => mockUpdateNotifications.updateStream,
      ).thenAnswer((_) => Stream<Set<String>>.fromIterable([]));
      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});
      when(mockTimeService.getCurrent).thenReturn(null);

      final documents = await getApplicationDocumentsDirectory();
      await setUpTestGetIt(
        additionalSetup: () {
          void put<T extends Object>(T instance) {
            if (getIt.isRegistered<T>()) getIt.unregister<T>();
            getIt.registerSingleton<T>(instance);
          }

          put<UpdateNotifications>(mockUpdateNotifications);
          put<Directory>(documents);
          put<SettingsDb>(settings);
          put<Fts5Db>(mockFts5Db);
          put<JournalDb>(db);
          put<OutboxService>(mockOutboxService);
          put<NotificationService>(mockNotificationService);
          put<VectorClockService>(buildVectorClockService());
          put<TimeService>(mockTimeService);
          put<EntitiesCacheService>(MockEntitiesCacheService());
          put<DomainLogger>(DomainLogger(loggingService: LoggingService()));
          put<MetadataService>(
            MetadataService(vectorClockService: getIt<VectorClockService>()),
          );
          put<GeolocationService>(MockGeolocationService());
          put<PersistenceLogic>(buildPersistenceLogic());
        },
      );
      projects = ProjectRepository(
        journalDb: db,
        entitiesCacheService: getIt<EntitiesCacheService>(),
        persistenceLogic: getIt<PersistenceLogic>(),
        updateNotifications: getIt<UpdateNotifications>(),
        vectorClockService: getIt<VectorClockService>(),
      );

      final logic = getIt<PersistenceLogic>();
      task = testTask.copyWith(
        meta: testTask.meta.copyWith(id: 'moving-task', categoryId: from),
      );
      await logic.createDbEntity(task);
      final project = makeTestProject(id: 'project-1', categoryId: from);
      await logic.createDbEntity(project);
      expect(
        await projects.linkTaskToProject(
          projectId: project.meta.id,
          taskId: task.meta.id,
        ),
        isTrue,
      );
      final entry = testTextEntryNoGeo.copyWith(
        meta: testTextEntryNoGeo.meta.copyWith(
          id: 'time-entry',
          categoryId: from,
        ),
      );
      await logic.createDbEntity(entry, linkedId: task.meta.id);
      entryId = entry.meta.id;
      final created =
          await ChecklistRepository(
            journalRepository: buildJournalRepository(),
          ).createChecklist(
            taskId: task.meta.id,
            items: [
              const ChecklistItemData(
                title: 'Rotate the key',
                isChecked: false,
                linkedChecklists: [],
              ),
            ],
            title: 'Launch checks',
          );
      checklistId = created.checklist!.meta.id;
      itemId = created.createdItems.single.id;
      expect(await categoryOf(checklistId), from);
      expect(await categoryOf(itemId), from);
    });

    tearDown(() async {
      await tearDownTestGetIt();
      await db.close();
      await settings.close();
    });

    test('a move takes the linked entry, the checklist and its item along, '
        'and leaves the project', () async {
      expect(await realMove().move(task.meta.id, to), isTrue);

      await expectMovedWhole();
    });

    group('an event given its category late', () {
      const category = 'cat_event';
      late JournalEvent event;
      late List<String> heldIds;

      setUp(() async {
        final logic = getIt<PersistenceLogic>();
        event = testRehearsalEvent.copyWith(
          meta: testRehearsalEvent.meta.copyWith(
            id: 'late-event',
            categoryId: null,
          ),
        );
        await logic.createDbEntity(event);
        final note = testTextEntryNoGeo.copyWith(
          meta: testTextEntryNoGeo.meta.copyWith(id: 'event-note'),
        );
        final photo = testImageEntry.copyWith(
          meta: testImageEntry.meta.copyWith(id: 'event-photo'),
        );
        final memo = testAudioEntry.copyWith(
          meta: testAudioEntry.meta.copyWith(id: 'event-memo'),
        );
        for (final held in <JournalEntity>[note, photo, memo]) {
          await logic.createDbEntity(
            held.copyWith(meta: held.meta.copyWith(categoryId: null)),
            linkedId: event.meta.id,
            shouldAddGeolocation: false,
          );
        }
        heldIds = [note.meta.id, photo.meta.id, memo.meta.id];
        for (final id in heldIds) {
          expect(await categoryOf(id), isNull);
        }
      });

      test('carries its notes, photos and voice memos along', () async {
        expect(await realMove().move(event.meta.id, category), isTrue);

        expect(
          [
            for (final id in [event.meta.id, ...heldIds]) await categoryOf(id),
          ],
          [category, category, category, category],
        );
      });

      test('carries a memo marked private while private entries are '
          'hidden', () async {
        await getIt<PersistenceLogic>().updateEntity(
          'event-memo',
          (stored) => stored.copyWith(
            meta: stored.meta.copyWith(private: true),
          ),
        );
        await db.upsertConfigFlag(
          const ConfigFlag(
            name: privateFlag,
            description: 'Show private entries?',
            status: false,
          ),
        );

        expect(await realMove().move(event.meta.id, category), isTrue);

        expect(await categoryOf('event-memo'), category);
        expect(
          await CategoryMoveIntents(settingsDb: settings).pending(),
          isEmpty,
        );
      });

      test('a photo added once the event has its category takes it, and '
          'a photo picked again that was in the journal before too', () async {
        expect(await realMove().move(event.meta.id, category), isTrue);
        final later = testImageEntry.copyWith(
          meta: testImageEntry.meta.copyWith(
            id: 'later-photo',
            categoryId: null,
          ),
        );
        await getIt<PersistenceLogic>().createDbEntity(
          later,
          linkedId: event.meta.id,
          shouldAddGeolocation: false,
        );
        // A gallery photo imported before, on its own, picked for the event.
        final imageData = ImageData(
          capturedAt: DateTime(2024, 5, 2),
          imageId: 'gallery-asset',
          imageFile: 'gallery-asset.jpg',
          imageDirectory: '/images/2024-05-02/',
        );
        final first = await JournalRepository.createImageEntryTracked(
          imageData,
        );
        expect(first!.created, isTrue);
        expect(await categoryOf(first.entry.meta.id), isNull);

        final again = await JournalRepository.createImageEntryTracked(
          imageData,
          linkedId: event.meta.id,
        );
        // What the picker hands a photo it did not create
        // (`EntryCreationService.catchUpExistingImage`), in turn with the
        // event's moves.
        await realMove().adoptInto(
          again!.entry.meta.id,
          subjectId: event.meta.id,
        );

        expect(again.created, isFalse);
        expect(await categoryOf('later-photo'), category);
        expect(await categoryOf(again.entry.meta.id), category);
        expect(
          (await db.getLinkedEntities(
            event.meta.id,
          )).map((entry) => entry.meta.id),
          contains(again.entry.meta.id),
        );
      });

      test('a second move writes nothing again', () async {
        expect(await realMove().move(event.meta.id, category), isTrue);
        final clocks = [
          for (final id in heldIds)
            (await db.journalEntityById(id))!.meta.vectorClock,
        ];

        expect(await realMove().move(event.meta.id, category), isTrue);

        expect([
          for (final id in heldIds)
            (await db.journalEntityById(id))!.meta.vectorClock,
        ], clocks);
      });
    });

    test('a move the app died in after the task write is finished at the '
        'next start', () async {
      // What the move had written when the app died: its record and the
      // task's own category.
      await CategoryMoveIntents(settingsDb: settings).record(task.meta.id, to);
      expect(
        await buildJournalRepository().updateCategoryId(
          task.meta.id,
          categoryId: to,
        ),
        isTrue,
      );
      expect(await categoryOf(entryId), from);

      await realMove().replay();

      await expectMovedWhole();
      expect(
        await CategoryMoveIntents(settingsDb: settings).pending(),
        isEmpty,
      );
    });
  });
}
