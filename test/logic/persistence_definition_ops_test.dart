import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/notifications/model/notification_kind_flags.dart';
import 'package:lotti/features/notifications/scheduler/notification_scheduler.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_definition_ops.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/notification_service.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../features/categories/test_utils.dart';
import '../helpers/commit_evaluating_vector_clock_service.dart';
import '../helpers/fallbacks.dart';
import '../mocks/mocks.dart';
import '../test_data/test_data.dart';
import '../widget_test_utils.dart';

/// Mirror test for [PersistenceDefinitionOps].
///
/// Verifies the notify/enqueue side effects of the definition writers and the
/// one cross-collaborator hop: `deleteDashboardDefinitionImpl` must perform its
/// soft-delete through the facade's `upsertDashboardDefinition`, not the local
/// `*Impl`, so a mocked facade is asserted to receive that call.
void main() {
  late MockPersistenceLogic logic;
  late MockDomainLogger logger;
  late MockNotificationService notificationService;
  late MockNotificationScheduler notificationScheduler;
  late MockOutboxService outboxService;
  late MockFts5Db fts5Db;
  late CommitEvaluatingVectorClockService vectorClockService;
  late PersistenceDefinitionOps ops;
  late TestGetItMocks mocks;

  final dashboard = EntityDefinition.dashboard(
    id: 'dash-1',
    name: 'Dash',
    description: '',
    items: const [],
    createdAt: DateTime(2024, 3, 15),
    updatedAt: DateTime(2024, 3, 15),
    lastReviewed: DateTime(2024, 3, 15),
    vectorClock: null,
    version: '1',
    active: true,
    private: false,
  ) as DashboardDefinition;

  setUp(() async {
    registerAllFallbackValues();
    registerFallbackValue(measurableHydration);
    logger = MockDomainLogger();
    notificationService = MockNotificationService();
    notificationScheduler = MockNotificationScheduler();
    outboxService = MockOutboxService();
    fts5Db = MockFts5Db();
    vectorClockService = CommitEvaluatingVectorClockService();
    mocks = await setUpTestGetIt(
      additionalSetup: () {
        getIt
          ..unregister<DomainLogger>()
          ..registerSingleton<DomainLogger>(logger)
          ..registerSingleton<VectorClockService>(vectorClockService)
          ..registerSingleton<OutboxService>(outboxService)
          ..registerSingleton<Fts5Db>(fts5Db)
          ..registerSingleton<NotificationService>(notificationService)
          ..registerSingleton<NotificationScheduler>(notificationScheduler);
      },
    );
    when(
      () => notificationScheduler.reconcile(now: any(named: 'now')),
    ).thenAnswer((_) async {});

    when(
      () => mocks.journalDb.getConfigFlagByName(any()),
    ).thenAnswer((_) async => null);
    when(
      () => mocks.journalDb.saveLocalConfigFlag(
        any(),
        timestamp: any(named: 'timestamp'),
      ),
    ).thenAnswer((invocation) async {
      final flag = invocation.positionalArguments.single as ConfigFlag;
      final previous = await mocks.journalDb.getConfigFlagByName(flag.name);
      return (
        flag: flag,
        updatedAt: invocation.namedArguments[#timestamp] as int,
        applied: previous != flag,
        statusChanged: previous?.status != flag.status,
      );
    });
    // This host's next counter, on top of whatever clock is stored.
    when(
      () => vectorClockService.getNextVectorClock(
        previous: any(named: 'previous'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer(
      (invocation) async => VectorClock({
        ...?(invocation.namedArguments[#previous] as VectorClock?)?.vclock,
        'host': 7,
      }),
    );
    when(
      () => mocks.journalDb.definitionStamp(any()),
    ).thenAnswer((_) async => null);
    logic = MockPersistenceLogic();
    ops = PersistenceDefinitionOps(logic, buildPersistenceServices());

    when(() => outboxService.enqueueMessage(any())).thenAnswer((_) async {});
    when(() => mocks.updateNotifications.notify(any())).thenReturn(null);
    when(
      () => notificationService.cancelNotification(any()),
    ).thenAnswer((_) async {});
    when(notificationService.cancelAllNotifications).thenAnswer((_) async {});
    when(
      () => notificationService.scheduleHabitNotification(
        any(),
        daysToAdd: any(named: 'daysToAdd'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => mocks.journalDb.getAllHabitDefinitionsAllPrivate(),
    ).thenAnswer((_) async => const []);
  });

  HabitDefinition habitNamed(String id, {bool active = true}) =>
      HabitDefinition(
        id: id,
        name: id,
        description: '',
        createdAt: DateTime(2024, 3, 15),
        updatedAt: DateTime(2024, 3, 15),
        habitSchedule: const HabitSchedule.daily(requiredCompletions: 1),
        vectorClock: null,
        active: active,
        private: false,
      );

  /// Two habits, one archived: the re-arm must skip the archived one, the
  /// sweep must not. Read through the unfiltered query, so a private habit
  /// is swept and re-armed whatever the `private` flag shows.
  void withHabits() {
    when(() => mocks.journalDb.getAllHabitDefinitionsAllPrivate()).thenAnswer(
      (_) async => [habitNamed('walk'), habitNamed('read', active: false)],
    );
  }

  tearDown(tearDownTestGetIt);

  group('seedEntityDefinitionImpl', () {
    final migrated = SpeechDictionaryEntry(
      id: 'entry-kubernetes',
      createdAt: DateTime.utc(1970),
      updatedAt: DateTime.utc(1970),
      term: 'Kubernetes',
      vectorClock: null,
    );

    test(
      'an absent definition is written under a fresh own counter, its '
      'updatedAt untouched, then announced and sent',
      () async {
        when(
          () => mocks.journalDb.upsertEntityDefinition(any()),
        ).thenAnswer((_) async => 1);

        expect(await ops.seedEntityDefinitionImpl(migrated), 1);

        final seeded = migrated.copyWith(
          vectorClock: const VectorClock({'host': 7}),
        );
        verify(() => mocks.journalDb.upsertEntityDefinition(seeded)).called(1);
        verify(
          () => vectorClockService.getNextVectorClock(
            payload: (
              id: migrated.id,
              type: SyncSequencePayloadType.entityDefinition,
            ),
          ),
        ).called(1);
        verify(
          () => mocks.updateNotifications.notify({
            migrated.id,
            speechDictionaryNotification,
          }),
        ).called(1);
        final sent =
            verify(
                  () => outboxService.enqueueMessage(captureAny()),
                ).captured.single
                as SyncMessage;
        expect(
          sent.mapOrNull(entityDefinition: (s) => s.entityDefinition),
          seeded,
        );
        expect(vectorClockService.commits, [true]);
      },
    );

    // Unlike a user's edit, a seed never goes over a stored copy: whatever
    // is stored must win over it (SpeechDictionarySync.tla, AbsentOnly).
    test(
      'a stored copy leaves the seed unwritten, unsent and uncounted',
      () async {
        when(() => mocks.journalDb.definitionStamp(any())).thenAnswer(
          (_) async => (updatedAt: DateTime.utc(2026), vectorClock: null),
        );

        expect(await ops.seedEntityDefinitionImpl(migrated), 0);

        verifyNever(() => mocks.journalDb.upsertEntityDefinition(any()));
        verifyNever(
          () => vectorClockService.getNextVectorClock(
            previous: any(named: 'previous'),
            payload: any(named: 'payload'),
          ),
        );
        verifyNever(() => mocks.updateNotifications.notify(any()));
        verifyNever(() => outboxService.enqueueMessage(any()));
        expect(vectorClockService.commits, [false]);
      },
    );
  });

  group('updateCategoryImpl', () {
    final stored = CategoryTestUtils.createTestCategory(
      id: 'colony',
      name: 'Renamed elsewhere',
      updatedAt: DateTime.utc(2026, 5),
      vectorClock: const VectorClock({'peer': 3}),
    );

    setUp(() {
      when(
        () => mocks.journalDb.getCategoryByIdForIntegrity('colony'),
      ).thenAnswer((_) async => stored);
      when(() => mocks.journalDb.definitionStamp(any())).thenAnswer(
        (_) async => (
          updatedAt: stored.updatedAt,
          vectorClock: stored.vectorClock,
        ),
      );
      when(
        () => mocks.journalDb.upsertEntityDefinition(any()),
      ).thenAnswer((_) async => 1);
    });

    test('changes what is stored, announces it and sends it', () async {
      final updated = await ops.updateCategoryImpl(
        'colony',
        (category) => category.copyWith(tunnelPlace: 4),
      );

      expect(updated, isTrue);
      final written =
          verify(
                () => mocks.journalDb.upsertEntityDefinition(captureAny()),
              ).captured.single
              as CategoryDefinition;
      expect(written.name, 'Renamed elsewhere');
      expect(written.tunnelPlace, 4);
      expect(
        written.updatedAt,
        stored.updatedAt.add(const Duration(milliseconds: 1)),
      );
      expect(written.vectorClock, const VectorClock({'peer': 3, 'host': 7}));
      verify(
        () => vectorClockService.getNextVectorClock(
          previous: stored.vectorClock,
          payload: (
            id: 'colony',
            type: SyncSequencePayloadType.entityDefinition,
          ),
        ),
      ).called(1);
      verify(
        () => mocks.updateNotifications.notify({
          'colony',
          categoriesNotification,
        }),
      ).called(1);
      final sent =
          verify(
                () => outboxService.enqueueMessage(captureAny()),
              ).captured.single
              as SyncMessage;
      expect(
        sent.mapOrNull(entityDefinition: (s) => s.entityDefinition),
        written,
      );
    });

    test('writes nothing for no change or a category that is gone', () async {
      expect(await ops.updateCategoryImpl('colony', (_) => null), isFalse);
      when(
        () => mocks.journalDb.getCategoryByIdForIntegrity('colony'),
      ).thenAnswer((_) async => null);
      expect(
        await ops.updateCategoryImpl('colony', (category) => category),
        isFalse,
      );

      verifyNever(() => mocks.journalDb.upsertEntityDefinition(any()));
      verifyNever(() => outboxService.enqueueMessage(any()));
      expect(vectorClockService.commits, [false, false]);
    });
  });

  test('renaming a choice reindexes historical measurements', () async {
    final previous = measurableHydration;
    final renamed = previous.copyWith(
      choices: [
        for (final choice in previous.choices!)
          if (choice.id == hydrationClear.id)
            choice.copyWith(title: 'Transparent')
          else
            choice,
      ],
    );
    final entries = [testMeasurementHydrationEntry];
    when(
      () => mocks.journalDb.getMeasurableDataTypeById(previous.id),
    ).thenAnswer((_) async => previous);
    when(
      () => mocks.journalDb.upsertEntityDefinition(any()),
    ).thenAnswer((_) async => 1);
    when(
      () => mocks.journalDb.getMeasurementsByTypeIncludingPrivate(
        type: previous.id,
        rangeStart: any(named: 'rangeStart'),
        rangeEnd: any(named: 'rangeEnd'),
      ),
    ).thenAnswer((_) async => entries);
    when(
      () => fts5Db.reindexMeasurements(any(), entries),
    ).thenAnswer((_) async {});

    final affected = await ops.upsertEntityDefinitionImpl(renamed);

    expect(affected, 1);
    final reindexed =
        verify(
              () => fts5Db.reindexMeasurements(captureAny(), entries),
            ).captured.single
            as MeasurableDataType;
    expect(reindexed.choices, renamed.choices);
    verify(
      () => mocks.updateNotifications.notify({
        renamed.id,
        measurablesNotification,
      }),
    ).called(1);
    verify(() => outboxService.enqueueMessage(any())).called(1);
  });

  test('a failed search reindex is logged but neither fails the save nor '
      'stops it from syncing', () async {
    final previous = measurableHydration;
    final renamed = previous.copyWith(
      choices: [
        for (final choice in previous.choices!)
          if (choice.id == hydrationClear.id)
            choice.copyWith(title: 'Transparent')
          else
            choice,
      ],
    );
    final entries = [testMeasurementHydrationEntry];
    when(
      () => mocks.journalDb.getMeasurableDataTypeById(previous.id),
    ).thenAnswer((_) async => previous);
    when(
      () => mocks.journalDb.upsertEntityDefinition(any()),
    ).thenAnswer((_) async => 1);
    when(
      () => mocks.journalDb.getMeasurementsByTypeIncludingPrivate(
        type: previous.id,
        rangeStart: any(named: 'rangeStart'),
        rangeEnd: any(named: 'rangeEnd'),
      ),
    ).thenAnswer((_) async => entries);
    final failure = StateError('fts5 locked');
    when(
      () => fts5Db.reindexMeasurements(any(), entries),
    ).thenThrow(failure);

    final affected = await ops.upsertEntityDefinitionImpl(renamed);

    expect(affected, 1);
    verify(
      () => logger.error(
        LogDomain.persistence,
        any(that: same(failure)),
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: 'upsertEntityDefinition.reindexMeasurements',
      ),
    ).called(1);
    verify(() => outboxService.enqueueMessage(any())).called(1);
  });

  test(
    'archiving or reordering choices does not rebuild unchanged text',
    () async {
      final previous = measurableHydration;
      final reordered = previous.copyWith(
        choices: [
          ...previous.choices!.reversed.map(
            (choice) =>
                choice.copyWith(archived: choice.id == hydrationClear.id),
          ),
        ],
      );
      when(
        () => mocks.journalDb.getMeasurableDataTypeById(previous.id),
      ).thenAnswer((_) async => previous);
      when(
        () => mocks.journalDb.upsertEntityDefinition(any()),
      ).thenAnswer((_) async => 1);

      await ops.upsertEntityDefinitionImpl(reordered);

      verifyNoMoreInteractions(fts5Db);
      verifyNever(
        () => mocks.journalDb.getMeasurementsByTypeIncludingPrivate(
          type: any(named: 'type'),
          rangeStart: any(named: 'rangeStart'),
          rangeEnd: any(named: 'rangeEnd'),
        ),
      );
    },
  );

  group('local edits -', () {
    setUp(() {
      when(
        () => mocks.journalDb.upsertEntityDefinition(any()),
      ).thenAnswer((_) async => 1);
    });

    EntityDefinition written() =>
        verify(
              () => mocks.journalDb.upsertEntityDefinition(captureAny()),
            ).captured.single
            as EntityDefinition;

    // DefinitionClocks.tla: a write dominates every version this device
    // has seen, so it supersedes them on every peer.
    test(
      'an edit carries the next own counter on top of the stored clock, '
      'and that copy is what is stored and synced',
      () async {
        when(() => mocks.journalDb.definitionStamp(any())).thenAnswer(
          (_) async => (
            updatedAt: DateTime(2026, 9, 5, 10),
            vectorClock: const VectorClock({'a': 2}),
          ),
        );
        final edit = categoryMindfulness.copyWith(
          updatedAt: DateTime(2026, 9, 5, 12),
          vectorClock: null,
        );

        expect(await ops.upsertEntityDefinitionImpl(edit), 1);

        final stored = written();
        expect(
          stored,
          edit.copyWith(vectorClock: const VectorClock({'a': 2, 'host': 7})),
        );
        verify(
          () => vectorClockService.getNextVectorClock(
            previous: const VectorClock({'a': 2}),
            payload: (
              id: edit.id,
              type: SyncSequencePayloadType.entityDefinition,
            ),
          ),
        ).called(1);
        final message =
            verify(
                  () => outboxService.enqueueMessage(captureAny()),
                ).captured.single
                as SyncEntityDefinition;
        expect(message.entityDefinition, stored);
        expect(vectorClockService.commits, [true]);
      },
    );

    // DefinitionClocks.tla, MonotoneEditStamp.
    test(
      'an edit whose updatedAt does not pass the stored one is stamped just '
      'above it, even when the stored stamp runs ahead of our clock',
      () async {
        final storedAt = DateTime(2026, 9, 5, 14);
        when(() => mocks.journalDb.definitionStamp(any())).thenAnswer(
          (_) async => (updatedAt: storedAt, vectorClock: null),
        );

        await ops.upsertEntityDefinitionImpl(
          categoryMindfulness.copyWith(updatedAt: DateTime(2026, 9, 5, 12)),
        );

        final stored = written();
        expect(stored.updatedAt, storedAt.add(const Duration(milliseconds: 1)));
        expect(stored.vectorClock, const VectorClock({'host': 7}));
      },
    );

    test('a first write is stored under its own counter alone', () async {
      await ops.upsertEntityDefinitionImpl(categoryMindfulness);

      expect(
        written(),
        categoryMindfulness.copyWith(
          vectorClock: const VectorClock({'host': 7}),
        ),
      );
    });

    test(
      'an edit the database refuses is unsaved: neither announced nor '
      'synced, and its counter is released',
      () async {
        when(
          () => mocks.journalDb.upsertEntityDefinition(any()),
        ).thenAnswer((_) async => 0);

        final affected = await ops.upsertEntityDefinitionImpl(
          categoryMindfulness,
        );

        expect(affected, 0);
        verifyNever(() => mocks.updateNotifications.notify(any()));
        verifyNever(() => outboxService.enqueueMessage(any()));
        expect(vectorClockService.commits, [false]);
      },
    );

    test('a dashboard edit carries a clock the same way', () async {
      when(
        () => mocks.journalDb.upsertDashboardDefinition(any()),
      ).thenAnswer((_) async => 1);

      expect(await ops.upsertDashboardDefinitionImpl(dashboard), 1);

      final stored =
          verify(
                () => mocks.journalDb.upsertDashboardDefinition(captureAny()),
              ).captured.single
              as DashboardDefinition;
      expect(
        stored,
        dashboard.copyWith(vectorClock: const VectorClock({'host': 7})),
      );
    });
  });

  test(
    'upsertDashboardDefinitionImpl notifies and enqueues a sync update',
    () async {
      when(
        () => mocks.journalDb.upsertDashboardDefinition(any()),
      ).thenAnswer((_) async => 1);

      final affected = await ops.upsertDashboardDefinitionImpl(dashboard);

      expect(affected, 1);
      verify(
        () => mocks.updateNotifications.notify({
          dashboard.id,
          dashboardsNotification,
        }),
      ).called(1);
      final message =
          verify(
                () => outboxService.enqueueMessage(captureAny()),
              ).captured.single
              as SyncMessage;
      expect(message, isA<SyncEntityDefinition>());
    },
  );

  test(
    'deleteDashboardDefinitionImpl soft-deletes through the facade upsert',
    () async {
      when(
        () => logic.upsertDashboardDefinition(any()),
      ).thenAnswer((_) async => 1);

      final affected = await ops.deleteDashboardDefinitionImpl(dashboard);

      expect(affected, 1);
      // The delete must route through the facade (overridable) rather than the
      // local impl, and the upserted copy carries a deletedAt timestamp.
      final captured =
          verify(
                () => logic.upsertDashboardDefinition(captureAny()),
              ).captured.single
              as DashboardDefinition;
      expect(captured.deletedAt, isNotNull);
      verify(
        () => notificationService.cancelNotification(dashboard.id.hashCode),
      ).called(1);
    },
  );

  test('local flag publication waits for the committed version', () {
    fakeAsync((async) {
      const flag = ConfigFlag(
        name: 'formal_flag',
        description: 'd',
        status: true,
      );
      final committed = Completer<ConfigFlagWriteResult>();
      when(
        () => mocks.journalDb.saveLocalConfigFlag(
          flag,
          timestamp: any(named: 'timestamp'),
        ),
      ).thenAnswer((_) => committed.future);
      var completed = false;
      unawaited(ops.setConfigFlagImpl(flag).then((_) => completed = true));
      async.flushMicrotasks();
      expect(completed, isFalse);
      verifyNever(() => outboxService.enqueueMessage(any()));
      committed.complete((
        flag: flag,
        updatedAt: 301,
        applied: true,
        statusChanged: true,
      ));
      async.flushMicrotasks();
      expect(completed, isTrue);
      final message =
          verify(
                () => outboxService.enqueueMessage(captureAny()),
              ).captured.single
              as SyncConfigFlag;
      expect(message.updatedAt, 301);
      expect(message.status, isTrue);
      expect(message.description, 'd');
    }, initialTime: DateTime(2026));
  });

  test('failed local flag commit cannot publish or notify', () async {
    const flag = ConfigFlag(name: 'private', description: 'd', status: true);
    final error = StateError('injected flag commit failure');
    when(
      () => mocks.journalDb.saveLocalConfigFlag(
        flag,
        timestamp: any(named: 'timestamp'),
      ),
    ).thenAnswer((_) async => throw error);
    await expectLater(ops.setConfigFlagImpl(flag), throwsA(same(error)));
    verifyNever(() => outboxService.enqueueMessage(any()));
    verifyNever(() => mocks.updateNotifications.notify(any()));
  });

  test(
    'an identical preference is silent but a description edit syncs',
    () async {
      const original = ConfigFlag(
        name: enableNotificationsFlag,
        description: 'Old name',
        status: true,
      );
      when(() => mocks.journalDb.getConfigFlagByName(original.name))
          .thenAnswer((_) async => original);

      await ops.setConfigFlagImpl(original);
      verifyNever(() => outboxService.enqueueMessage(any()));

      final renamed = original.copyWith(description: 'New name');
      await ops.setConfigFlagImpl(renamed);
      final message =
          verify(
                () => outboxService.enqueueMessage(captureAny()),
              ).captured.single
              as SyncConfigFlag;
      expect(message.name, original.name);
      expect(message.description, 'New name');
      expect(message.status, isTrue);
      verifyNever(notificationService.updateBadge);
      verifyNever(
        () => notificationScheduler.reconcile(now: any(named: 'now')),
      );
      verifyNever(() => mocks.journalDb.getAllHabitDefinitionsAllPrivate());
    },
  );

  // A platform failure must be observable without losing the saved setting
  // or its version in the outbound sync message.
  Future<void> expectSavedDespiteFailure(
    ConfigFlag flag,
    String step,
    Object failure,
  ) async {
    await ops.setConfigFlagImpl(flag);
    final timestamp =
        verify(
              () => mocks.journalDb.saveLocalConfigFlag(
                flag,
                timestamp: captureAny(named: 'timestamp'),
              ),
            ).captured.single
            as int;
    final published = verify(
      () => outboxService.enqueueMessage(captureAny()),
    ).captured.single;
    expect(
      published,
      SyncMessage.configFlag(
        name: flag.name,
        description: flag.description,
        status: flag.status,
        updatedAt: timestamp,
      ),
    );
    verify(
      () => logger.error(
        LogDomain.notifications,
        any(that: same(failure)),
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: step,
      ),
    ).called(1);
  }

  group('setConfigFlagImpl refreshes the badge for the notifications flag', () {
    /// Stubs the stored flag so [status] is what the write is changing *from*.
    void withStoredStatus({required bool status}) {
      when(
        () => mocks.journalDb.getConfigFlagByName(enableNotificationsFlag),
      ).thenAnswer(
        (_) async => ConfigFlag(
          name: enableNotificationsFlag,
          description: 'd',
          status: status,
        ),
      );
    }

    ConfigFlag notificationsFlag({required bool status}) => ConfigFlag(
      name: enableNotificationsFlag,
      description: 'd',
      status: status,
    );

    setUp(() {
      when(notificationService.updateBadge).thenAnswer((_) async {});
    });

    test('switching off takes the task count off the app icon', () async {
      withStoredStatus(status: true);

      await ops.setConfigFlagImpl(notificationsFlag(status: false));

      // updateBadge is the only thing that reconciles the icon with the flag,
      // and nothing else calls it outside entry creation — so without this the
      // count sat on the icon until the user happened to write something.
      verify(notificationService.updateBadge).called(1);
    });

    test('enabling waits for permission, then rows, then habit reminders', () {
      fakeAsync((async) {
        withStoredStatus(status: false);
        withHabits();
        final permission = Completer<void>();
        final rows = Completer<void>();
        when(notificationService.updateBadge)
            .thenAnswer((_) => permission.future);
        when(() => notificationScheduler.reconcile(now: any(named: 'now')))
            .thenAnswer((_) => rows.future);
        unawaited(ops.setConfigFlagImpl(notificationsFlag(status: true)));
        async.flushMicrotasks();

        verify(notificationService.updateBadge).called(1);
        verifyNever(
          () => notificationScheduler.reconcile(now: any(named: 'now')),
        );
        verifyNever(() => mocks.journalDb.getAllHabitDefinitionsAllPrivate());

        permission.complete();
        async.flushMicrotasks();
        verify(() => notificationScheduler.reconcile(now: any(named: 'now')))
            .called(1);
        verifyNever(() => mocks.journalDb.getAllHabitDefinitionsAllPrivate());

        rows.complete();
        async.flushMicrotasks();
        verify(
          () => notificationService.scheduleHabitNotification(
            habitNamed('walk'),
            daysToAdd: any(named: 'daysToAdd'),
          ),
        ).called(1);
      });
    });

    test('re-writing the same status does no badge work', () async {
      withStoredStatus(status: true);

      await ops.setConfigFlagImpl(notificationsFlag(status: true));

      verifyNever(notificationService.updateBadge);
    });

    test('another flag changing does no badge work', () async {
      when(
        () => mocks.journalDb.getConfigFlagByName('private'),
      ).thenAnswer(
        (_) async =>
            const ConfigFlag(name: 'private', description: 'd', status: false),
      );

      await ops.setConfigFlagImpl(
        const ConfigFlag(name: 'private', description: 'd', status: true),
      );

      verifyNever(notificationService.updateBadge);
    });

    test('a badge failure does not fail the settings write', () async {
      final failure = StateError('channel');
      withStoredStatus(status: true);
      when(notificationService.updateBadge)
          .thenAnswer((_) async => throw failure);
      await expectSavedDespiteFailure(
        notificationsFlag(status: false),
        'notificationPreference.badge',
        failure,
      );
      verify(notificationService.updateBadge).called(1);
    });

    test(
      'switching on re-arms reminders written while the flag was off',
      () async {
        withStoredStatus(status: false);

        await ops.setConfigFlagImpl(notificationsFlag(status: true));

        // Rows created while the flag was off never armed an OS alarm, and the
        // repository's idempotent creates skip existing rows — without this
        // reconcile, only the next app start would arm them.
        verify(
          () => notificationScheduler.reconcile(now: any(named: 'now')),
        ).called(1);
      },
    );

    test('switching off sweeps every alarm instead of reconciling', () async {
      withStoredStatus(status: true);

      await ops.setConfigFlagImpl(notificationsFlag(status: false));

      // Alarms armed weeks ahead would still fire; the rows stay in the
      // inbox for when notifications come back on.
      verify(notificationService.cancelAllNotifications).called(1);
      verifyNever(
        () => notificationScheduler.reconcile(now: any(named: 'now')),
      );
    });

    test('the badge waits for the alarm sweep to finish', () {
      fakeAsync((async) {
        withStoredStatus(status: true);
        final sweep = Completer<void>();
        when(notificationService.cancelAllNotifications)
            .thenAnswer((_) => sweep.future);
        var saved = false;
        unawaited(
          ops
              .setConfigFlagImpl(notificationsFlag(status: false))
              .then((_) => saved = true),
        );
        async.flushMicrotasks();

        // The zero-badge post is itself a notification. An unfinished
        // sweep could still remove it.
        verify(notificationService.cancelAllNotifications).called(1);
        verifyNever(notificationService.updateBadge);
        expect(saved, isFalse);
        sweep.complete();
        async.flushMicrotasks();
        verify(notificationService.updateBadge).called(1);
        expect(saved, isTrue);
      });
    });

    test('a sweep failure still clears the badge and saves', () async {
      final failure = StateError('channel');
      withStoredStatus(status: true);
      when(
        notificationService.cancelAllNotifications,
      ).thenAnswer((_) async => throw failure);

      await expectSavedDespiteFailure(
        notificationsFlag(status: false),
        'notificationPreference.cancelAll',
        failure,
      );
      verify(notificationService.cancelAllNotifications).called(1);
      verify(notificationService.updateBadge).called(1);
    });

    test('switching on re-arms the reminder of every active habit', () async {
      withStoredStatus(status: false);
      withHabits();

      await ops.setConfigFlagImpl(notificationsFlag(status: true));

      // Habit reminders have no inbox row for the reconcile to find.
      verify(
        () => notificationService.scheduleHabitNotification(
          habitNamed('walk'),
          daysToAdd: any(named: 'daysToAdd'),
        ),
      ).called(1);
      verifyNever(
        () => notificationService.scheduleHabitNotification(
          habitNamed('read', active: false),
          daysToAdd: any(named: 'daysToAdd'),
        ),
      );
      verifyNever(notificationService.cancelAllNotifications);
    });

    test('re-writing an already-on flag does not reconcile', () async {
      withStoredStatus(status: true);

      await ops.setConfigFlagImpl(notificationsFlag(status: true));

      verifyNever(
        () => notificationScheduler.reconcile(now: any(named: 'now')),
      );
    });

    test('a reconcile failure does not fail the settings write', () async {
      final failure = StateError('db gone');
      withStoredStatus(status: false);
      when(
        () => notificationScheduler.reconcile(now: any(named: 'now')),
      ).thenAnswer((_) async => throw failure);
      withHabits();
      await expectSavedDespiteFailure(
        notificationsFlag(status: true),
        'reconcile',
        failure,
      );
      verify(() => notificationScheduler.reconcile(now: any(named: 'now')))
          .called(1);
      verify(
        () => notificationService.scheduleHabitNotification(
          habitNamed('walk'),
          daysToAdd: any(named: 'daysToAdd'),
        ),
      ).called(1);
    });
  });
  group('setConfigFlagImpl applies the per-kind switches', () {
    void withStored(String name, {required bool status}) {
      when(() => mocks.journalDb.getConfigFlagByName(name)).thenAnswer(
        (_) async => ConfigFlag(name: name, description: 'd', status: status),
      );
    }

    ConfigFlag flagOf(String name, {required bool status}) =>
        ConfigFlag(name: name, description: 'd', status: status);

    setUp(() {
      when(notificationService.updateBadge).thenAnswer((_) async {});
    });

    for (final name in notificationRowKindFlags) {
      test('$name switched off drops its alarms through a reconcile', () async {
        withStored(name, status: true);

        await ops.setConfigFlagImpl(flagOf(name, status: false));

        // The scheduler cancels per row once the kind answers false; no
        // badge work and no sweep, which would hit every other kind too.
        verify(
          () => notificationScheduler.reconcile(now: any(named: 'now')),
        ).called(1);
        verifyNever(notificationService.updateBadge);
        verifyNever(notificationService.cancelAllNotifications);
      });
    }

    test('a kind switched on re-arms its rows', () async {
      withStored(notifyGoalAlertsFlag, status: false);

      await ops.setConfigFlagImpl(flagOf(notifyGoalAlertsFlag, status: true));

      verify(
        () => notificationScheduler.reconcile(now: any(named: 'now')),
      ).called(1);
    });

    test('re-writing a kind switch unchanged does nothing', () async {
      withStored(notifyGoalAlertsFlag, status: true);

      await ops.setConfigFlagImpl(flagOf(notifyGoalAlertsFlag, status: true));

      verifyNever(
        () => notificationScheduler.reconcile(now: any(named: 'now')),
      );
      verifyNever(() => outboxService.enqueueMessage(any()));
    });

    test('the badge switch refreshes the icon and nothing else', () async {
      withStored(showTaskBadgeFlag, status: true);

      await ops.setConfigFlagImpl(flagOf(showTaskBadgeFlag, status: false));

      verify(notificationService.updateBadge).called(1);
      verifyNever(
        () => notificationScheduler.reconcile(now: any(named: 'now')),
      );
      verifyNever(notificationService.cancelAllNotifications);
    });

    test("habit reminders switched off cancel every habit's alarm", () async {
      withStored(notifyHabitRemindersFlag, status: true);
      withHabits();

      await ops.setConfigFlagImpl(
        flagOf(notifyHabitRemindersFlag, status: false),
      );

      // Archived habits too: an alarm left from before archiving is exactly
      // what the user is asking to silence.
      verify(
        () => notificationService.cancelNotification('walk'.hashCode),
      ).called(1);
      verify(
        () => notificationService.cancelNotification('read'.hashCode),
      ).called(1);
      verifyNever(
        () => notificationService.scheduleHabitNotification(
          any(),
          daysToAdd: any(named: 'daysToAdd'),
        ),
      );
      verifyNever(
        () => notificationScheduler.reconcile(now: any(named: 'now')),
      );
    });

    test('habit reminders switched on re-arm every active habit', () async {
      withStored(notifyHabitRemindersFlag, status: false);
      withHabits();

      await ops.setConfigFlagImpl(
        flagOf(notifyHabitRemindersFlag, status: true),
      );

      verify(
        () => notificationService.scheduleHabitNotification(
          habitNamed('walk'),
          daysToAdd: any(named: 'daysToAdd'),
        ),
      ).called(1);
      verifyNever(
        () => notificationService.scheduleHabitNotification(
          habitNamed('read', active: false),
          daysToAdd: any(named: 'daysToAdd'),
        ),
      );
      verifyNever(() => notificationService.cancelNotification(any()));
    });

    test('a habit sweep failure does not fail the settings write', () async {
      final failure = StateError('db gone');
      withStored(notifyHabitRemindersFlag, status: true);
      when(
        () => mocks.journalDb.getAllHabitDefinitionsAllPrivate(),
      ).thenAnswer((_) async => throw failure);

      await expectSavedDespiteFailure(
        flagOf(notifyHabitRemindersFlag, status: false),
        'notificationPreference.habitReminders',
        failure,
      );
      verify(() => mocks.journalDb.getAllHabitDefinitionsAllPrivate())
          .called(1);
      verifyNever(notificationService.cancelAllNotifications);
    });

    test('the wording switch has no immediate consequence', () async {
      // It binds the next wake that authors a banner; alarms already armed
      // keep their words either way, so there is nothing to reconcile.
      withStored(notifyAgentCopyFlag, status: false);

      await ops.setConfigFlagImpl(flagOf(notifyAgentCopyFlag, status: true));

      verifyNever(
        () => notificationScheduler.reconcile(now: any(named: 'now')),
      );
      verifyNever(notificationService.updateBadge);
      verifyNever(notificationService.cancelAllNotifications);
    });

    test('a flag that is no notification preference touches nothing', () async {
      withStored('private', status: false);

      await ops.setConfigFlagImpl(flagOf('private', status: true));

      verifyNever(
        () => notificationScheduler.reconcile(now: any(named: 'now')),
      );
      verifyNever(notificationService.updateBadge);
      verifyNever(notificationService.cancelAllNotifications);
      verifyNever(() => mocks.journalDb.getAllHabitDefinitionsAllPrivate());
    });
  });
}
