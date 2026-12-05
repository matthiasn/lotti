import 'dart:async';

import 'package:easy_debounce/easy_debounce.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/daily_os_next/agents/workflow/day_agent_workflow_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_preferences_controller.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

void main() {
  group('DailyOsPreferences', () {
    for (final entry in const <String, bool>{
      'Daily OS User': true,
      'value': true,
      '   padded   ': true,
      '': false,
      '   ': false,
    }.entries) {
      test('hasUserName is ${entry.value} for "${entry.key}"', () {
        expect(
          DailyOsPreferences(userName: entry.key).hasUserName,
          entry.value,
        );
      });
    }

    test('allowsCategory / allowsCategoryId reflect the excluded set', () {
      final prefs = DailyOsPreferences(
        excludedCategoryIds: const {'cat_health'},
      );
      const excluded = DayAgentCategory(
        id: 'cat_health',
        name: 'Health',
        colorHex: 'FF0000',
      );
      const allowed = DayAgentCategory(
        id: 'cat_work',
        name: 'Work',
        colorHex: '00FF00',
      );

      expect(prefs.allowsCategory(excluded), isFalse);
      expect(prefs.allowsCategory(allowed), isTrue);
      expect(prefs.allowsCategoryId('cat_health'), isFalse);
      expect(prefs.allowsCategoryId('cat_work'), isTrue);
    });

    // The two predicates must agree for the same id, and both must mirror
    // membership in the excluded set, regardless of how the set was built.
    glados.Glados2(
      // Candidate category id drawn from a pool that overlaps the excluded
      // pool below, so both the allowed and excluded branches are exercised.
      glados.AnyUtils(
        glados.any,
      ).choose(const ['cat_work', 'cat_health', 'cat_meals', 'cat_other']),
      // Excluded set built from arbitrary subsets of a shared id pool.
      glados.ListAnys(glados.any).listWithLengthInRange(
        0,
        4,
        glados.AnyUtils(
          glados.any,
        ).choose(const ['cat_work', 'cat_health', 'cat_meals']),
      ),
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'allowsCategory(c) == allowsCategoryId(c.id) and both track exclusion',
      (categoryId, excludedList) {
        final excluded = excludedList.toSet();
        final prefs = DailyOsPreferences(excludedCategoryIds: excluded);
        final category = DayAgentCategory(
          id: categoryId,
          name: 'name',
          colorHex: 'FF0000',
        );
        final reason = 'id=$categoryId excluded=$excluded';

        // The two predicates are different surfaces of the same rule.
        expect(
          prefs.allowsCategory(category),
          prefs.allowsCategoryId(categoryId),
          reason: reason,
        );
        // And the rule is exactly "not in the excluded set".
        expect(
          prefs.allowsCategoryId(categoryId),
          !excluded.contains(categoryId),
          reason: reason,
        );
      },
      tags: 'glados',
    );
  });

  group('DailyOsPreferencesController', () {
    late ProviderContainer container;
    late TestGetItMocks mocks;

    setUp(() async {
      mocks = await setUpTestGetIt();
      when(
        () => mocks.settingsDb.itemsByKeys(any()),
      ).thenAnswer((_) async => const <String, String>{});
      container = ProviderContainer(overrides: getItServiceOverrides());
    });

    tearDown(() async {
      container.dispose();
      await tearDownTestGetIt();
    });

    test('loads persisted name and excluded categories', () async {
      when(() => mocks.settingsDb.itemsByKeys(any())).thenAnswer(
        (_) async => const {
          dailyOsUserNameSettingsKey: 'Daily OS User',
          dailyOsExcludedCategoryIdsSettingsKey: '["cat_health"]',
        },
      );

      container.read(dailyOsPreferencesControllerProvider);
      await pumpEventQueue();

      final state = container.read(dailyOsPreferencesControllerProvider);
      expect(state.userName, 'Daily OS User');
      expect(state.excludedCategoryIds, {'cat_health'});
    });

    test('setUserName trims and persists the display name', () {
      container
          .read(dailyOsPreferencesControllerProvider.notifier)
          .setUserName('  Daily OS User  ');

      final state = container.read(dailyOsPreferencesControllerProvider);
      expect(state.userName, 'Daily OS User');
      verify(
        () => mocks.settingsDb.saveLocalSettingsGroup(
          {dailyOsUserNameSettingsKey: 'Daily OS User'},
          stampKey: dailyOsUserNameUpdatedAtSettingsKey,
          timestamp: any(named: 'timestamp'),
        ),
      ).called(1);
    });

    test('setIncludedCategoryIds persists omitted actual categories', () {
      container
          .read(dailyOsPreferencesControllerProvider.notifier)
          .setIncludedCategoryIds(
            includedCategoryIds: {'cat_work', 'cat_health'},
            allCategoryIds: {'cat_work', 'cat_health', 'cat_meals'},
          );

      expect(
        container
            .read(dailyOsPreferencesControllerProvider)
            .excludedCategoryIds,
        {'cat_meals'},
      );
      verify(
        () => mocks.settingsDb.saveSettingsItem(
          dailyOsExcludedCategoryIdsSettingsKey,
          '["cat_meals"]',
        ),
      ).called(1);
    });

    /// The controller's draft limit after its load has settled, in fake time.
    Duration loadedDraftTimeout(String? stored) {
      when(() => mocks.settingsDb.itemsByKeys(any())).thenAnswer(
        (_) async => {
          dailyOsDraftTimeoutSecondsSettingsKey: ?stored,
        },
      );
      late Duration result;
      fakeAsync((async) {
        container.read(dailyOsPreferencesControllerProvider);
        async.flushMicrotasks();
        result = container
            .read(dailyOsPreferencesControllerProvider)
            .draftTimeout;
      });
      return result;
    }

    test('the draft time limit defaults to the policy default', () {
      expect(
        container.read(dailyOsPreferencesControllerProvider).draftTimeout,
        DayAgentInferenceTimeoutPolicy.defaultDraft,
      );
    });

    for (final choice in DayAgentInferenceTimeoutPolicy.draftChoices.skip(1)) {
      test('loads a stored draft limit of ${choice.inSeconds} s', () {
        expect(loadedDraftTimeout('${choice.inSeconds}'), choice);
      });
    }

    for (final stored in const ['', 'abc', '45', '3600']) {
      test('a stored draft limit of "$stored" that is not on offer falls '
          'back to the default', () {
        expect(
          loadedDraftTimeout(stored),
          DayAgentInferenceTimeoutPolicy.defaultDraft,
        );
      });
    }

    test('setDraftTimeout keeps the choice and persists it in seconds', () {
      fakeAsync((async) {
        container
            .read(dailyOsPreferencesControllerProvider.notifier)
            .setDraftTimeout(const Duration(minutes: 2));
        async.flushMicrotasks();

        expect(
          container.read(dailyOsPreferencesControllerProvider).draftTimeout,
          const Duration(minutes: 2),
        );
        verify(
          () => mocks.settingsDb.saveSettingsItem(
            dailyOsDraftTimeoutSecondsSettingsKey,
            '120',
          ),
        ).called(1);
      });
    });

    test('setDraftTimeout ignores a value that is not on offer and a '
        'repeat of the loaded one', () {
      fakeAsync((async) {
        final notifier = container.read(
          dailyOsPreferencesControllerProvider.notifier,
        );
        async.flushMicrotasks();

        notifier
          ..setDraftTimeout(const Duration(minutes: 7))
          ..setDraftTimeout(DayAgentInferenceTimeoutPolicy.defaultDraft);
        async.flushMicrotasks();

        expect(
          container.read(dailyOsPreferencesControllerProvider).draftTimeout,
          DayAgentInferenceTimeoutPolicy.defaultDraft,
        );
        verifyNever(
          () => mocks.settingsDb.saveSettingsItem(
            dailyOsDraftTimeoutSecondsSettingsKey,
            any(),
          ),
        );
      });
    });

    test('choosing the shown default while a different stored value is still '
        'loading keeps the choice and saves it', () {
      fakeAsync((async) {
        final load = Completer<Map<String, String>>();
        when(
          () => mocks.settingsDb.itemsByKeys(any()),
        ).thenAnswer((_) => load.future);
        container
            .read(dailyOsPreferencesControllerProvider.notifier)
            // The segment shown selected is the default; the stored value is
            // not known to the user yet.
            .setDraftTimeout(DayAgentInferenceTimeoutPolicy.defaultDraft);

        load.complete({dailyOsDraftTimeoutSecondsSettingsKey: '120'});
        async.flushMicrotasks();

        expect(
          container.read(dailyOsPreferencesControllerProvider).draftTimeout,
          DayAgentInferenceTimeoutPolicy.defaultDraft,
        );
        verify(
          () => mocks.settingsDb.saveSettingsItem(
            dailyOsDraftTimeoutSecondsSettingsKey,
            '30',
          ),
        ).called(1);
      });
    });

    test('a load that lands after the user chose a limit does not '
        'overwrite it', () {
      fakeAsync((async) {
        final load = Completer<Map<String, String>>();
        when(
          () => mocks.settingsDb.itemsByKeys(any()),
        ).thenAnswer((_) => load.future);
        container
            .read(dailyOsPreferencesControllerProvider.notifier)
            .setDraftTimeout(const Duration(minutes: 5));

        load.complete({dailyOsDraftTimeoutSecondsSettingsKey: '60'});
        async.flushMicrotasks();

        expect(
          container.read(dailyOsPreferencesControllerProvider).draftTimeout,
          const Duration(minutes: 5),
        );
      });
    });

    test('a choice that could not be saved goes back to the stored limit, and '
        'choosing it again retries', () {
      fakeAsync((async) {
        when(() => mocks.settingsDb.itemsByKeys(any())).thenAnswer(
          (_) async => {dailyOsDraftTimeoutSecondsSettingsKey: '60'},
        );
        final notifier = container.read(
          dailyOsPreferencesControllerProvider.notifier,
        );
        async.flushMicrotasks();
        when(
          () => mocks.settingsDb.saveSettingsItem(
            dailyOsDraftTimeoutSecondsSettingsKey,
            '120',
          ),
        ).thenAnswer((_) async => throw StateError('disk full'));

        notifier.setDraftTimeout(const Duration(minutes: 2));
        async.flushMicrotasks();

        expect(
          container.read(dailyOsPreferencesControllerProvider).draftTimeout,
          const Duration(minutes: 1),
        );

        when(
          () => mocks.settingsDb.saveSettingsItem(
            dailyOsDraftTimeoutSecondsSettingsKey,
            '120',
          ),
        ).thenAnswer((_) async => 1);
        notifier.setDraftTimeout(const Duration(minutes: 2));
        async.flushMicrotasks();

        expect(
          container.read(dailyOsPreferencesControllerProvider).draftTimeout,
          const Duration(minutes: 2),
        );
      });
    });

    test('a late failure does not undo a newer choice', () {
      fakeAsync((async) {
        final firstWrite = Completer<int>();
        when(
          () => mocks.settingsDb.saveSettingsItem(
            dailyOsDraftTimeoutSecondsSettingsKey,
            '120',
          ),
        ).thenAnswer((_) => firstWrite.future);
        final notifier = container.read(
          dailyOsPreferencesControllerProvider.notifier,
        );
        async.flushMicrotasks();

        notifier
          ..setDraftTimeout(const Duration(minutes: 2))
          ..setDraftTimeout(const Duration(minutes: 5));
        firstWrite.completeError(StateError('disk full'));
        async.flushMicrotasks();

        expect(
          container.read(dailyOsPreferencesControllerProvider).draftTimeout,
          const Duration(minutes: 5),
        );
      });
    });

    test('a late failure does not undo a newer choice that repeats its '
        'value', () {
      fakeAsync((async) {
        final firstWrite = Completer<int>();
        var writes = 0;
        when(
          () => mocks.settingsDb.saveSettingsItem(
            dailyOsDraftTimeoutSecondsSettingsKey,
            any(),
          ),
        ).thenAnswer(
          (_) => writes++ == 0 ? firstWrite.future : Future.syncValue(1),
        );
        final notifier = container.read(
          dailyOsPreferencesControllerProvider.notifier,
        );
        async.flushMicrotasks();

        notifier
          ..setDraftTimeout(const Duration(minutes: 2))
          ..setDraftTimeout(const Duration(minutes: 5))
          ..setDraftTimeout(const Duration(minutes: 2));
        firstWrite.completeError(StateError('disk full'));
        async.flushMicrotasks();

        expect(
          container.read(dailyOsPreferencesControllerProvider).draftTimeout,
          const Duration(minutes: 2),
        );
      });
    });

    test('a save that fails while the stored limit is still loading ends up '
        'showing the stored limit', () {
      fakeAsync((async) {
        final load = Completer<Map<String, String>>();
        when(
          () => mocks.settingsDb.itemsByKeys(any()),
        ).thenAnswer((_) => load.future);
        when(
          () => mocks.settingsDb.saveSettingsItem(
            dailyOsDraftTimeoutSecondsSettingsKey,
            any(),
          ),
        ).thenAnswer((_) async => throw StateError('disk full'));

        container
            .read(dailyOsPreferencesControllerProvider.notifier)
            .setDraftTimeout(DayAgentInferenceTimeoutPolicy.defaultDraft);
        async.flushMicrotasks();
        load.complete({dailyOsDraftTimeoutSecondsSettingsKey: '120'});
        async.flushMicrotasks();

        expect(
          container.read(dailyOsPreferencesControllerProvider).draftTimeout,
          const Duration(minutes: 2),
        );
      });
    });

    test('a failure after a load that raced the choice falls back to what '
        'was stored', () {
      fakeAsync((async) {
        final load = Completer<Map<String, String>>();
        final write = Completer<int>();
        when(
          () => mocks.settingsDb.itemsByKeys(any()),
        ).thenAnswer((_) => load.future);
        when(
          () => mocks.settingsDb.saveSettingsItem(
            dailyOsDraftTimeoutSecondsSettingsKey,
            any(),
          ),
        ).thenAnswer((_) => write.future);

        container
            .read(dailyOsPreferencesControllerProvider.notifier)
            .setDraftTimeout(const Duration(minutes: 5));
        load.complete({dailyOsDraftTimeoutSecondsSettingsKey: '60'});
        async.flushMicrotasks();
        write.completeError(StateError('disk full'));
        async.flushMicrotasks();

        expect(
          container.read(dailyOsPreferencesControllerProvider).draftTimeout,
          const Duration(minutes: 1),
        );
      });
    });

    test('markTimelineGesturesLearned retires the hint once and persists '
        'it a single time', () async {
      final notifier = container.read(
        dailyOsPreferencesControllerProvider.notifier,
      );
      await pumpEventQueue();

      notifier
        ..markTimelineGesturesLearned()
        ..markTimelineGesturesLearned();

      expect(
        container
            .read(dailyOsPreferencesControllerProvider)
            .timelineGesturesLearned,
        isTrue,
      );
      verify(
        () => mocks.settingsDb.saveSettingsItem(
          dailyOsTimelineGesturesLearnedSettingsKey,
          'true',
        ),
      ).called(1);
    });
  });

  group('DailyOsPreferencesController name sync', () {
    late MockOutboxService outboxService;
    late MockDomainLogger domainLogger;
    late StreamController<Set<String>> notifications;
    late TestGetItMocks mocks;
    late ProviderContainer container;

    setUpAll(registerAllFallbackValues);

    setUp(() async {
      outboxService = MockOutboxService();
      domainLogger = MockDomainLogger();
      notifications = StreamController<Set<String>>.broadcast();
      mocks = await setUpTestGetIt(
        additionalSetup: () {
          GetIt.I.allowReassignment = true;
          GetIt.I
            ..registerSingleton<OutboxService>(outboxService)
            ..registerSingleton<DomainLogger>(domainLogger);
        },
      );
      when(
        () => mocks.updateNotifications.updateStream,
      ).thenAnswer((_) => notifications.stream);
      when(
        () => outboxService.enqueueMessage(any<SyncMessage>()),
      ).thenAnswer((_) async {});
      when(
        () => domainLogger.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: any<String>(named: 'subDomain'),
        ),
      ).thenReturn(null);
      container = ProviderContainer(overrides: getItServiceOverrides());
    });

    tearDown(() async {
      EasyDebounce.cancelAll();
      container.dispose();
      await notifications.close();
      await tearDownTestGetIt();
    });

    test('late local commit cannot enqueue into a replacement profile', () {
      fakeAsync((async) {
        final committed = Completer<SavedSettingsGroup>();
        when(
          () => mocks.settingsDb.saveLocalSettingsGroup(
            any(),
            stampKey: any(named: 'stampKey'),
            timestamp: any(named: 'timestamp'),
          ),
        ).thenAnswer((_) => committed.future);
        final controller = container.read(
          dailyOsPreferencesControllerProvider.notifier,
        );
        async.flushMicrotasks();
        controller.setUserName('Sam');
        container.dispose();
        final replacementOutbox = MockOutboxService();
        when(
          () => replacementOutbox.enqueueMessage(any<SyncMessage>()),
        ).thenAnswer((_) async {});
        GetIt.I.registerSingleton<OutboxService>(replacementOutbox);
        committed.complete((
          updatedAt: 2000,
          values: {dailyOsUserNameSettingsKey: 'Sam'},
        ));
        async.elapse(const Duration(seconds: 1));
        verifyNever(() => outboxService.enqueueMessage(any()));
        verifyNever(() => replacementOutbox.enqueueMessage(any()));
        // Teardown owns this replacement container, not the disposed profile.
        container = ProviderContainer(overrides: getItServiceOverrides());
      }, initialTime: DateTime(2026));
    });

    test('local name version waits for commit before publishing', () {
      fakeAsync((async) {
        final committed = Completer<SavedSettingsGroup>();
        when(
          () => mocks.settingsDb.saveLocalSettingsGroup(
            any(),
            stampKey: any(named: 'stampKey'),
            timestamp: any(named: 'timestamp'),
          ),
        ).thenAnswer((_) => committed.future);
        container
            .read(dailyOsPreferencesControllerProvider.notifier)
            .setUserName('Sam');
        async.elapse(const Duration(seconds: 1));
        verifyNever(() => outboxService.enqueueMessage(any()));
        committed.complete((
          updatedAt: 2000,
          values: {dailyOsUserNameSettingsKey: 'Sam'},
        ));
        async
          ..flushMicrotasks()
          ..elapse(const Duration(milliseconds: 250));
        final message =
            verify(
                  () => outboxService.enqueueMessage(captureAny()),
                ).captured.single
                as SyncDailyOsUserName;
        expect(message.userName, 'Sam');
        expect(message.updatedAt, 2000);
      }, initialTime: DateTime(2026));
    });

    test('failed local name commit cannot publish or mark the name synced', () {
      fakeAsync((async) {
        final error = StateError('injected preference write failure');
        when(
          () => mocks.settingsDb.saveLocalSettingsGroup(
            any(),
            stampKey: any(named: 'stampKey'),
            timestamp: any(named: 'timestamp'),
          ),
        ).thenAnswer((_) async => throw error);
        container
            .read(dailyOsPreferencesControllerProvider.notifier)
            .setUserName('Sam');
        async.elapse(const Duration(seconds: 1));
        verifyNever(() => outboxService.enqueueMessage(any()));
        verifyNever(
          () => mocks.settingsDb.saveSettingsItem(
            dailyOsUserNameSyncedAtSettingsKey,
            any(),
          ),
        );
        verify(
          () => domainLogger.error(
            LogDomain.dailyOs,
            error,
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'persist',
          ),
        ).called(1);
      }, initialTime: DateTime(2026));
    });

    test('setUserName enqueues a debounced dailyOsUserName message', () {
      fakeAsync((async) {
        container
            .read(dailyOsPreferencesControllerProvider.notifier)
            .setUserName('Sam');
        async
          ..elapse(const Duration(milliseconds: 400))
          ..flushMicrotasks();

        final captured = verify(
          () => outboxService.enqueueMessage(captureAny()),
        ).captured;
        expect(captured, hasLength(1));
        final message = captured.single as SyncDailyOsUserName;
        expect(message.userName, 'Sam');
        expect(message.status, SyncEntryStatus.update);
        expect(message.updatedAt, greaterThan(0));

        verify(
          () => mocks.settingsDb.saveLocalSettingsGroup(
            {dailyOsUserNameSettingsKey: 'Sam'},
            stampKey: dailyOsUserNameUpdatedAtSettingsKey,
            timestamp: message.updatedAt,
          ),
        ).called(1);
      });
    });

    test('rapid edits coalesce into a single message with the last name', () {
      fakeAsync((async) {
        final notifier =
            container.read(
                dailyOsPreferencesControllerProvider.notifier,
              )
              ..setUserName('S')
              ..setUserName('Sa')
              ..setUserName('Sam');
        async
          ..elapse(const Duration(milliseconds: 400))
          ..flushMicrotasks();

        final captured = verify(
          () => outboxService.enqueueMessage(captureAny()),
        ).captured;
        expect(captured, hasLength(1));
        expect((captured.single as SyncDailyOsUserName).userName, 'Sam');
        // The controller state also reflects the final edit.
        expect(
          container.read(dailyOsPreferencesControllerProvider).userName,
          'Sam',
        );
        expect(notifier, isNotNull);
      });
    });

    test('a synced settings notification reloads the name without echo', () {
      when(
        () => mocks.settingsDb.itemByKey(dailyOsUserNameSettingsKey),
      ).thenAnswer((_) async => 'Remote Sam');

      fakeAsync((async) {
        // Build the controller and let its listener subscribe.
        container.read(dailyOsPreferencesControllerProvider);
        async
          ..elapse(const Duration(milliseconds: 100))
          ..flushMicrotasks();
        clearInteractions(outboxService);

        notifications.add({settingsNotification});
        async
          ..elapse(const Duration(milliseconds: 100))
          ..flushMicrotasks();

        expect(
          container.read(dailyOsPreferencesControllerProvider).userName,
          'Remote Sam',
        );
        // Applying a synced name must not re-enqueue an outbound message.
        verifyNever(() => outboxService.enqueueMessage(any<SyncMessage>()));
      });
    });

    test('no message is enqueued before sync is configured', () {
      fakeAsync((async) {
        GetIt.I.unregister<OutboxService>();
        container
            .read(dailyOsPreferencesControllerProvider.notifier)
            .setUserName('Sam');
        async
          ..elapse(const Duration(milliseconds: 400))
          ..flushMicrotasks();

        verifyNever(() => outboxService.enqueueMessage(any<SyncMessage>()));
      });
    });

    test('an enqueue failure is caught and logged', () {
      when(
        () => outboxService.enqueueMessage(any<SyncMessage>()),
      ).thenThrow(StateError('outbox down'));

      fakeAsync((async) {
        container
            .read(dailyOsPreferencesControllerProvider.notifier)
            .setUserName('Sam');
        async
          ..elapse(const Duration(milliseconds: 400))
          ..flushMicrotasks();

        verify(
          () => domainLogger.error(
            LogDomain.dailyOs,
            any<Object>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'enqueue',
          ),
        ).called(1);
      });
    });

    test('re-setting the current name is a no-op with no redundant sync', () {
      fakeAsync((async) {
        final notifier = container.read(
          dailyOsPreferencesControllerProvider.notifier,
        )..setUserName('Sam');
        async
          ..elapse(const Duration(milliseconds: 400))
          ..flushMicrotasks();
        clearInteractions(outboxService);
        clearInteractions(mocks.settingsDb);

        notifier.setUserName('  Sam  '); // trims to the current value
        async
          ..elapse(const Duration(milliseconds: 400))
          ..flushMicrotasks();

        verifyNever(() => outboxService.enqueueMessage(any<SyncMessage>()));
        verifyNever(
          () => mocks.settingsDb.saveLocalSettingsGroup(
            any(),
            stampKey: dailyOsUserNameUpdatedAtSettingsKey,
            timestamp: any(named: 'timestamp'),
          ),
        );
      });
    });

    test('a reload failure is caught and logged', () {
      when(
        () => mocks.settingsDb.itemByKey(dailyOsUserNameSettingsKey),
      ).thenThrow(StateError('db down'));

      fakeAsync((async) {
        container.read(dailyOsPreferencesControllerProvider);
        async
          ..elapse(const Duration(milliseconds: 100))
          ..flushMicrotasks();

        notifications.add({settingsNotification});
        async
          ..elapse(const Duration(milliseconds: 100))
          ..flushMicrotasks();

        verify(
          () => domainLogger.error(
            LogDomain.dailyOs,
            any<Object>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'reload',
          ),
        ).called(1);
      });
    });

    void stubStored(Map<String, String> stored) {
      when(
        () => mocks.settingsDb.itemsByKeys(any()),
      ).thenAnswer((_) async => stored);
    }

    SyncDailyOsUserName buildAndDrainBootstrap(FakeAsync async) {
      container.read(dailyOsPreferencesControllerProvider);
      async
        ..elapse(const Duration(milliseconds: 400))
        ..flushMicrotasks();
      final captured = verify(
        () => outboxService.enqueueMessage(captureAny()),
      ).captured;
      expect(captured, hasLength(1));
      return captured.single as SyncDailyOsUserName;
    }

    test('bootstraps a pre-sync name with the oldest-possible stamp', () {
      // Existing name, never published (no updatedAt / syncedAt).
      stubStored(const {dailyOsUserNameSettingsKey: 'Alice'});

      fakeAsync((async) {
        final message = buildAndDrainBootstrap(async);
        expect(message.userName, 'Alice');
        expect(message.updatedAt, 1);
        verify(
          () => mocks.settingsDb.saveSettingsItem(
            dailyOsUserNameSyncedAtSettingsKey,
            '1',
          ),
        ).called(1);
      });
    });

    test('bootstraps a name edited while the outbox was unavailable', () {
      // Has a real timestamp but was never published (no syncedAt).
      stubStored(const {
        dailyOsUserNameSettingsKey: 'Bob',
        dailyOsUserNameUpdatedAtSettingsKey: '500',
      });

      fakeAsync((async) {
        final message = buildAndDrainBootstrap(async);
        expect(message.userName, 'Bob');
        expect(message.updatedAt, 500);
      });
    });

    test('does not bootstrap a name already published from this device', () {
      stubStored(const {
        dailyOsUserNameSettingsKey: 'Sam',
        dailyOsUserNameUpdatedAtSettingsKey: '500',
        dailyOsUserNameSyncedAtSettingsKey: '500',
      });

      fakeAsync((async) {
        container.read(dailyOsPreferencesControllerProvider);
        async
          ..elapse(const Duration(milliseconds: 400))
          ..flushMicrotasks();

        verifyNever(() => outboxService.enqueueMessage(any<SyncMessage>()));
      });
    });

    test('does not bootstrap before sync is configured', () {
      GetIt.I.unregister<OutboxService>();
      stubStored(const {dailyOsUserNameSettingsKey: 'Alice'});

      fakeAsync((async) {
        container.read(dailyOsPreferencesControllerProvider);
        async
          ..elapse(const Duration(milliseconds: 400))
          ..flushMicrotasks();

        verifyNever(() => outboxService.enqueueMessage(any<SyncMessage>()));
      });
    });
  });
}
