import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/app_bootstrap.dart';
import 'package:lotti/beamer/journal_detail_slots_wiring.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/maintenance.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/agents/service/agent_template_service.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/agent_runtime_registry.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/workflow/prompt_log_wrap.dart';
import 'package:lotti/features/agents/workflow/prompt_record.dart';
import 'package:lotti/features/ai/helpers/profile_automation_resolver.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/speech/sherpa_installed_models_provider.dart';
import 'package:lotti/features/ai/state/ai_action_interceptor.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/state/pull_request_context_source_provider.dart';
import 'package:lotti/features/ai/state/task_chat_reader_provider.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_identity_resolver.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_service.dart';
import 'package:lotti/features/categories/state/category_scope_provider.dart';
import 'package:lotti/features/daily_os_next/agents/state/daily_os_runtime_maintenance.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_onboarding_trigger_service.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/features/dashboards/state/dashboard_habit_chart_slot.dart';
import 'package:lotti/features/documents/service/task_document_agent_source.dart';
import 'package:lotti/features/documents/service/task_document_skill_generator.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/front_agent/runtime/front_runtime_maintenance.dart';
import 'package:lotti/features/github/repository/github_account_sync.dart';
import 'package:lotti/features/github/repository/github_token_storage.dart';
import 'package:lotti/features/github/state/github_providers.dart';
import 'package:lotti/features/goals/runtime/goal_runtime_maintenance.dart';
import 'package:lotti/features/goals/service/goal_follow_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/ui/goal_habit_reflections.dart';
import 'package:lotti/features/habits/state/habit_reflections_slot.dart';
import 'package:lotti/features/habits/ui/widgets/habit_completion_card.dart';
import 'package:lotti/features/journal/state/journal_detail_slots.dart';
import 'package:lotti/features/journal/state/task_title_hooks.dart';
import 'package:lotti/features/lockdown/domain/lockdown_state.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/features/notifications/repository/notification_repository.dart';
import 'package:lotti/features/notifications/state/voice_note_inbox.dart';
import 'package:lotti/features/notifications/state/voice_note_task_maker.dart';
import 'package:lotti/features/nudges/state/nudge_banner_providers.dart';
import 'package:lotti/features/onboarding/ui/demo_ai_setup_sheet.dart';
import 'package:lotti/features/profiles/model/profile.dart';
import 'package:lotti/features/profiles/model/profile_context.dart';
import 'package:lotti/features/profiles/repository/profile_registry.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/runtime/relationship_runtime_maintenance.dart';
import 'package:lotti/features/relationships/state/relationship_nudge_providers.dart';
import 'package:lotti/features/settings/state/ai_model_watch_banner_providers.dart';
import 'package:lotti/features/sync/isolate/isolate_sync_service.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_host.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/features/sync/outbox/inert_outbox_service.dart';
import 'package:lotti/features/sync/outbox/outbox_service.dart';
import 'package:lotti/features/sync/repository/preference_resend.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_log_service.dart';
import 'package:lotti/features/sync/state/matrix_service_provider.dart';
import 'package:lotti/features/sync/sync_service.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_month_providers.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/app_lifecycle_holder.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/notification_service.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/startup_tasks.dart';
import 'package:lotti/services/vector_clock_keys.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:lotti/services/window_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

import 'features/github/in_memory_keychain.dart';
import 'features/lockdown/lockdown_test_utils.dart';
import 'helpers/db_settle.dart';
import 'helpers/entity_factories.dart';
import 'helpers/package_info.dart';
import 'helpers/service_overrides.dart';
import 'mocks/mocks.dart';
import 'widget_test_utils.dart';

/// Recursive snapshot of a directory subtree: relative path -> file length.
/// [exclude] prunes subtrees (e.g. the guest worlds container).
Map<String, int> snapshotTree(Directory dir, {Set<String> exclude = const {}}) {
  final result = <String, int>{};
  if (!dir.existsSync()) return result;
  for (final entity in dir.listSync(recursive: true)) {
    if (entity is! File) continue;
    final rel = p.relative(entity.path, from: dir.path);
    final top = p.split(rel).first;
    if (exclude.contains(top)) continue;
    result[rel] = entity.lengthSync();
  }
  return result;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory osRoot;
  var keychainReads = 0;

  void mockChannels() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (MethodCall call) async => osRoot.path,
      )
      ..setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (MethodCall call) async {
          if (call.method == 'read' || call.method == 'readAll') {
            keychainReads++;
          }
          return null;
        },
      )
      ..setMockMethodCallHandler(
        const MethodChannel('window_manager'),
        (MethodCall call) async => null,
      );
  }

  void unmockChannels() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final channel in const [
      'plugins.flutter.io/path_provider',
      'plugins.it_nomads.com/flutter_secure_storage',
      'window_manager',
    ]) {
      messenger.setMockMethodCallHandler(MethodChannel(channel), null);
    }
  }

  setUp(() async {
    await getIt.reset();
    osRoot = Directory.systemTemp.createTempSync('lotti_boot_');
    keychainReads = 0;
    // A real profile reads its sync credentials at boot (the worker is
    // composed with them), and the keychain options name the package.
    mockPackageInfo();
    mockChannels();
  });

  tearDown(() async {
    await settlePendingDbWork();
    await disposeGeneration((e, s, n) {});
    await getIt.reset();
    unmockChannels();
    if (osRoot.existsSync()) {
      await osRoot.delete(recursive: true);
    }
  });

  group('resolveActiveProfile', () {
    test(
      'no registry file resolves to the real world at the OS root',
      () async {
        final info = await resolveActiveProfile();

        expect(info.active.id, Profile.realProfileId);
        expect(info.activeRoot.path, osRoot.path);
        expect(info.realRoot.path, osRoot.path);
      },
    );

    test('active guest marker resolves to the guest root', () async {
      final registry = ProfileRegistry(realRoot: osRoot);
      final guest = await registry.createGuestProfile(name: 'Demo');
      await registry.setActiveProfile(guest.id);

      final info = await resolveActiveProfile();

      expect(info.active.id, guest.id);
      expect(info.activeRoot.path, registry.rootFor(guest).path);
      expect(info.realRoot.path, osRoot.path);
    });
  });

  group('guest boot isolation audit', () {
    test(
      'a full guest bootstrap never touches the real world, constructs no '
      'Matrix stack, reads no keychain, and mints its own host id',
      () async {
        // Canary content standing in for a real user's world.
        File(
          p.join(osRoot.path, 'db.sqlite'),
        ).writeAsStringSync('real journal');
        Directory(
          p.join(osRoot.path, 'images', '2026-08-01'),
        ).createSync(recursive: true);
        File(
          p.join(osRoot.path, 'images', '2026-08-01', 'photo.jpg'),
        ).writeAsStringSync('real photo');

        final registry = ProfileRegistry(realRoot: osRoot);
        final guest = await registry.createGuestProfile(name: 'Demo');
        await registry.setActiveProfile(guest.id);
        // The guest dir vanished externally (dangling marker): boot must
        // recreate the skeleton rather than fail.
        await registry.rootFor(guest).delete(recursive: true);
        final before = snapshotTree(
          osRoot,
          exclude: {'guest_profiles'},
        );

        registerProcessLogging();
        final info = await resolveActiveProfile();
        final lifecycleHolder = AppLifecycleHolder();
        addTearDown(lifecycleHolder.dispose);
        final context = await bootstrapProfileServices(
          info,
          lifecycleHolder: lifecycleHolder,
          // Default restoreWindow: exercises the cold-boot geometry restore
          // against the mocked window_manager channel.
        );

        // Capability wiring.
        expect(context.isGuest, isTrue);
        expect(context.capabilities.syncEnabled, isFalse);
        expect(getIt<ProfileContext>().profile.id, guest.id);
        expect(getIt<Directory>().path, registry.rootFor(guest).path);

        // The Matrix stack is structurally absent; the outbox is inert.
        expect(getIt.isRegistered<SyncService>(), isFalse);
        expect(getIt<OutboxService>(), isA<InertOutboxService>());

        // The provider bridge omits matrixServiceProvider in guest mode. The
        // providers both worlds wire are asserted in the 'agent runtime
        // registrations' group below; a count here changed with every seam
        // and made every pull request that added one conflict with the rest.
        expect(
          buildProviderOverrides(context).map((override) => override.origin),
          isNot(contains(matrixServiceProvider)),
        );
        // The bridged logger is this generation's, the one whose domain
        // flags the bootstrap wired.
        final bridged = ProviderContainer(
          overrides: withServiceOverrides(buildProviderOverrides(context)),
        );
        addTearDown(bridged.dispose);
        expect(
          bridged.read(domainLoggerProvider),
          same(getIt<DomainLogger>()),
        );
        final attribution = bridged.read(skillAttributionProvider)!;
        expect(attribution.service, same(getIt<AiAttributionService>()));
        expect(
          attribution.identity,
          same(getIt<AiAttributionIdentityResolver>()),
        );
        // Category moves record themselves in this generation's settings.
        expect(bridged.read(settingsDbProvider), same(getIt<SettingsDb>()));

        // A representative write lands in the guest world only.
        final task = TestTaskFactory.create(id: 'guest-task-1');
        await getIt<JournalDb>().updateJournalEntity(task);
        final persisted = await getIt<JournalDb>().journalEntityById(
          'guest-task-1',
        );
        expect(persisted, isNotNull);
        // The row is the only copy: no JSON file mirrors the entry.
        expect(
          Directory(p.join(registry.rootFor(guest).path, 'tasks')).existsSync(),
          isFalse,
        );

        // Own sync identity: the host id exists in the guest settings db;
        // the real world has no settings.sqlite at all.
        final hostId = await getIt<VectorClockService>().getHost();
        expect(hostId, isNotNull);
        expect(
          File(p.join(osRoot.path, 'settings.sqlite')).existsSync(),
          isFalse,
        );

        // Zero keychain reads during the whole guest boot + write.
        expect(keychainReads, 0);

        // Let unawaited startup writes settle, then: the real world is
        // byte-identical.
        await pumpEventQueue(times: 200);
        expect(
          snapshotTree(osRoot, exclude: {'guest_profiles'}),
          before,
        );
      },
    );
  });

  group('real-profile bootstrap', () {
    test('registers the world-scoped primitives against the OS root', () async {
      registerProcessLogging();
      final info = await resolveActiveProfile();
      final lifecycleHolder = AppLifecycleHolder();
      addTearDown(lifecycleHolder.dispose);
      final context = await bootstrapProfileServices(
        info,
        lifecycleHolder: lifecycleHolder,
        restoreWindow: false,
        registerLateAndOptional: false,
      );

      expect(context.isGuest, isFalse);
      expect(getIt<Directory>().path, osRoot.path);

      // The full Matrix stack exists in a real profile, in the sync isolate:
      // the UI isolate holds its proxy and the host that supervises it...
      expect(getIt.isRegistered<SyncService>(), isTrue);
      expect(getIt<SyncService>(), isA<IsolateSyncService>());
      expect(getIt.isRegistered<SyncIsolateHost>(), isTrue);
      expect(getIt<OutboxService>(), isA<MatrixOutboxService>());
      // ...and the bridge carries the Matrix override too.
      expect(
        buildProviderOverrides(context).map((override) => override.origin),
        contains(matrixServiceProvider),
      );

      // The slots and seams lower features declare resolve to the higher
      // features' implementations.
      final wired = ProviderContainer(
        overrides: buildProviderOverrides(context),
      );
      addTearDown(wired.dispose);
      expect(
        wired.read(dashboardHabitChartBuilderProvider)!(
          habitId: 'habit',
          rangeStart: DateTime(2026),
          rangeEnd: DateTime(2026, 2),
        ),
        isA<HabitCompletionCard>(),
      );
      expect(
        wired.read(aiActionInterceptorProvider),
        same(interceptForRealAiSetup),
      );
      // The notification service registers itself on first use; the bridge
      // reads it lazily and hands over the locator's instance.
      final notifications = MockNotificationService();
      await getIt.unregister<NotificationService>();
      getIt.registerSingleton<NotificationService>(notifications);
      expect(wired.read(notificationServiceProvider), same(notifications));
      expect(
        wired.read(journalDetailSlotsProvider),
        same(appJournalDetailSlots),
      );
      expect(
        wired.read(habitReflectionsProvider),
        same(goalHabitReflections),
      );
      // A real profile has the agent store, so Daily OS follows title edits.
      expect(wired.read(taskTitleChangedHooksProvider), hasLength(1));
      final welcome = wired.listen(welcomeOnboardingOwedProvider, (_, _) {});
      addTearDown(welcome.close);
      expect(
        await wired.read(welcomeOnboardingOwedProvider.future),
        isA<bool>(),
      );

      // The ports the AI feature declares resolve to the agents and sync
      // implementations the composition root wires.
      expect(
        wired.read(automationTemplateLookupProvider),
        isA<AgentTemplateService>(),
      );
      expect(
        wired.read(automationSubjectAgentLookupProvider),
        isA<AutomationSubjectAgentLookup>(),
      );
      // A task without an agent has had no chat.
      expect(await wired.read(taskChatReaderProvider)('no-task'), isEmpty);
      await expectLater(
        wired.read(localNodeCapabilitiesChangedProvider)(),
        completes,
      );

      // The startup node-profile broadcast reaches the outbox: real sync
      // wiring, end to end, without any network.
      await settlePendingDbWork();
      final syncDb = getIt<SyncDatabase>();
      final countAfterBoot = await syncDb.watchOutboxCount().first;
      expect(countAfterBoot, greaterThanOrEqualTo(1));

      // Releasing a reserved vector clock burns the counter: the burn
      // handler broadcasts an unresolvable backfill marker through the
      // outbox so peers can close the gap.
      final reservation = await getIt<VectorClockService>()
          .reserveNextVectorClock();
      await reservation.release();
      await settlePendingDbWork();
      final countAfterBurn = await syncDb.watchOutboxCount().first;
      expect(countAfterBurn, greaterThan(countAfterBoot));

      // The gap-detection hook is wired to the backfill nudge; invoking it
      // must not throw (nudge is a no-op without missing entries).
      final sequenceLog = getIt<SyncSequenceLogService>();
      expect(sequenceLog.onMissingEntriesDetected, isNotNull);
      sequenceLog.onMissingEntriesDetected!.call();

      // The AI attribution identity resolver consumes the Matrix user-id
      // thunk wired by the sync registration (no session → null id, local
      // principal only).
      final actor = await getIt<AiAttributionIdentityResolver>()
          .humanInitiator();
      expect(actor, isNotNull);
    });

    test(
      'a keychain that cannot be read fails sync, not the start: the real '
      'profile boots and the sync service is registered',
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel(
                'plugins.it_nomads.com/flutter_secure_storage',
              ),
              (MethodCall call) async {
                if (call.method == 'read' || call.method == 'readAll') {
                  keychainReads++;
                  throw PlatformException(code: 'locked');
                }
                return null;
              },
            );
        registerProcessLogging();
        final lifecycleHolder = AppLifecycleHolder();
        addTearDown(lifecycleHolder.dispose);

        await bootstrapProfileServices(
          await resolveActiveProfile(),
          lifecycleHolder: lifecycleHolder,
          restoreWindow: false,
          registerLateAndOptional: false,
        );

        expect(getIt<SyncService>(), isA<IsolateSyncService>());
        expect(getIt<JournalDb>(), isNotNull);
      },
    );

    test(
      'a burn broadcast against a dead sync database is contained and does '
      'not fail the release',
      () async {
        registerProcessLogging();
        final lifecycleHolder = AppLifecycleHolder();
        addTearDown(lifecycleHolder.dispose);
        await bootstrapProfileServices(
          await resolveActiveProfile(),
          lifecycleHolder: lifecycleHolder,
          restoreWindow: false,
          registerLateAndOptional: false,
        );
        await settlePendingDbWork();
        final reservation = await getIt<VectorClockService>()
            .reserveNextVectorClock();

        // Shutdown race: the sync database dies before the release's burn
        // broadcast runs. The handler must contain the failure — the
        // counter stays burn-pending for the next boot's reconciliation.
        await getIt<SyncDatabase>().close();
        await expectLater(reservation.release(), completes);
      },
    );

    test('window close after a guest bootstrap runs the pre-flush hook and '
        'releases the app-exit listener', () async {
      final registry = ProfileRegistry(realRoot: osRoot);
      final guest = await registry.createGuestProfile(name: 'Demo');
      await registry.setActiveProfile(guest.id);
      registerProcessLogging();
      final lifecycleHolder = AppLifecycleHolder();
      await bootstrapProfileServices(
        await resolveActiveProfile(),
        lifecycleHolder: lifecycleHolder,
        restoreWindow: false,
        registerLateAndOptional: false,
      );
      lifecycleHolder.listener = AppLifecycleListener();
      await settlePendingDbWork();

      await getIt<WindowService>().shutdown();

      // The shutdown pre-flush hook disposed the app-exit listener.
      expect(lifecycleHolder.listener, isNull);
    });

    test(
      'burn-pending counters from a crashed process are reconciled into '
      'unresolvable markers at boot',
      () async {
        // Simulate the previous process: a persisted host id and a vector
        // clock counter that was released (burned) but whose outbound
        // marker never reached the outbox before the crash.
        const crashHost = 'crash-host-1';
        Future<Directory> provider() async => osRoot;
        final priorSettings = SettingsDb(documentsDirectoryProvider: provider);
        await priorSettings.saveSettingsItem(hostKey, crashHost);
        await priorSettings.saveSettingsItem(nextAvailableCounterKey, '5');
        await priorSettings.close();
        final priorSync = SyncDatabase(documentsDirectoryProvider: provider);
        await priorSync.markReservedSequenceCounterBurnPending(
          hostId: crashHost,
          counter: 3,
        );
        // A plain reserved counter (crash between reserve and write): must
        // NOT be broadcast as unresolvable — only audited.
        await priorSync.recordReservedSequenceCounter(
          hostId: crashHost,
          counter: 4,
        );
        await priorSync.close();

        registerProcessLogging();
        final info = await resolveActiveProfile();
        final lifecycleHolder = AppLifecycleHolder();
        addTearDown(lifecycleHolder.dispose);
        await bootstrapProfileServices(
          info,
          lifecycleHolder: lifecycleHolder,
          restoreWindow: false,
        );
        // Late services ran too: settle the tracked startup work
        // (the sync service's init against the mocked keychain — no config, no
        // session — and the sequence-log migration).
        await getIt<StartupTasks>().settle();

        // Reconciliation is fire-and-forget; settle it, then: the burn is
        // terminal and its unresolvable marker is queued for peers.
        await settlePendingDbWork();
        final syncDb = getIt<SyncDatabase>();
        expect(
          await syncDb.burnPendingSequenceCountersForHost(hostId: crashHost),
          isEmpty,
        );
        // The plain reservation was audited, not burned.
        expect(
          await syncDb.reservedSequenceCountersForHost(hostId: crashHost),
          [4],
        );
        // The queued messages contain exactly one unresolvable marker for
        // the burned counter — and none for the merely-reserved one.
        final queued = await syncDb.oldestOutboxItems(50);
        final markers = queued
            .map(
              (item) => SyncMessage.fromJson(
                jsonDecode(item.message) as Map<String, dynamic>,
              ),
            )
            .whereType<SyncBackfillResponse>()
            .where((message) => message.hostId == crashHost)
            .toList();
        expect(markers, hasLength(1));
        expect(markers.single.counter, 3);
        expect(markers.single.unresolvable, isTrue);
        // The reconciled world kept the crashed process's host identity.
        expect(await getIt<VectorClockService>().getHost(), crashHost);
      },
    );

    test(
      'regression: named reservations a crashed process left behind are '
      'settled at boot — a landed write is bound and resent, a lost one '
      'is burned',
      () async {
        // The previous process committed entry-7 at counter 7 and died before
        // the outbox bound it. Counter 8 was reserved for entry-8, whose write
        // never landed.
        const crashHost = 'crash-host-2';
        Future<Directory> provider() async => osRoot;
        final priorSettings = SettingsDb(documentsDirectoryProvider: provider);
        await priorSettings.saveSettingsItem(hostKey, crashHost);
        await priorSettings.saveSettingsItem(nextAvailableCounterKey, '9');
        await priorSettings.close();
        final priorJournal = JournalDb(
          documentsDirectoryProvider: provider,
        );
        final at = DateTime(2026, 9, 23, 12);
        await priorJournal.updateJournalEntity(
          JournalEntity.journalEntry(
            meta: Metadata(
              id: 'entry-7',
              createdAt: at,
              updatedAt: at,
              dateFrom: at,
              dateTo: at,
              vectorClock: const VectorClock({crashHost: 7}),
            ),
            entryText: const EntryText(plainText: 'written before the crash'),
          ),
        );
        await priorJournal.close();
        final priorSync = SyncDatabase(documentsDirectoryProvider: provider);
        for (final (counter, id) in [(7, 'entry-7'), (8, 'entry-8')]) {
          await priorSync.recordReservedSequenceCounter(
            hostId: crashHost,
            counter: counter,
            entryId: id,
            payloadType: SyncSequencePayloadType.journalEntity,
          );
        }
        await priorSync.close();

        registerProcessLogging();
        final lifecycleHolder = AppLifecycleHolder();
        addTearDown(lifecycleHolder.dispose);
        await bootstrapProfileServices(
          await resolveActiveProfile(),
          lifecycleHolder: lifecycleHolder,
          restoreWindow: false,
        );
        await getIt<StartupTasks>().settle();
        await settlePendingDbWork();

        final syncDb = getIt<SyncDatabase>();
        final landed = await syncDb.getEntryByHostAndCounter(crashHost, 7);
        expect(landed!.status, SyncSequenceStatus.received.index);
        expect(landed.entryId, 'entry-7');
        final lost = await syncDb.getEntryByHostAndCounter(crashHost, 8);
        expect(lost!.status, SyncSequenceStatus.burned.index);

        final queued = [
          for (final item in await syncDb.oldestOutboxItems(50))
            SyncMessage.fromJson(
              jsonDecode(item.message) as Map<String, dynamic>,
            ),
        ];
        // The landed write finally reaches peers …
        expect(
          queued.whereType<SyncJournalEntity>().map((m) => m.id),
          contains('entry-7'),
        );
        // … and peers are told the lost counter carries nothing.
        final markers = queued
            .whereType<SyncBackfillResponse>()
            .where((m) => m.hostId == crashHost && m.unresolvable == true)
            .map((m) => m.counter);
        expect(markers, [8]);
      },
    );

    test(
      'regression: a reservation the sequence log refused, recorded only in '
      'settings, is migrated and settled at boot instead of burned',
      () async {
        // The previous process could not insert counter 7's reserved row,
        // recorded it in settings, committed entry-7 and died before the
        // outbox bound it.
        const crashHost = 'crash-host-3';
        Future<Directory> provider() async => osRoot;
        final priorSettings = SettingsDb(documentsDirectoryProvider: provider);
        await priorSettings.saveSettingsItem(hostKey, crashHost);
        await priorSettings.saveSettingsItem(nextAvailableCounterKey, '8');
        await priorSettings.saveSettingsItem(
          unrecordedReservationsKey,
          jsonEncode([
            {
              'hostId': crashHost,
              'counter': 7,
              'payloadId': 'entry-7',
              'payloadType': SyncSequencePayloadType.journalEntity.name,
            },
          ]),
        );
        await priorSettings.close();
        final priorJournal = JournalDb(
          documentsDirectoryProvider: provider,
        );
        final at = DateTime(2026, 9, 23, 12);
        await priorJournal.updateJournalEntity(
          JournalEntity.journalEntry(
            meta: Metadata(
              id: 'entry-7',
              createdAt: at,
              updatedAt: at,
              dateFrom: at,
              dateTo: at,
              vectorClock: const VectorClock({crashHost: 7}),
            ),
            entryText: const EntryText(plainText: 'written before the crash'),
          ),
        );
        await priorJournal.close();

        registerProcessLogging();
        final lifecycleHolder = AppLifecycleHolder();
        addTearDown(lifecycleHolder.dispose);
        await bootstrapProfileServices(
          await resolveActiveProfile(),
          lifecycleHolder: lifecycleHolder,
          restoreWindow: false,
        );
        await getIt<StartupTasks>().settle();
        await settlePendingDbWork();

        final syncDb = getIt<SyncDatabase>();
        final row = await syncDb.getEntryByHostAndCounter(crashHost, 7);
        expect(row!.status, SyncSequenceStatus.received.index);
        expect(row.entryId, 'entry-7');
        expect(
          await getIt<SettingsDb>().itemByKey(unrecordedReservationsKey),
          isNull,
        );
        final queued = [
          for (final item in await syncDb.oldestOutboxItems(50))
            SyncMessage.fromJson(
              jsonDecode(item.message) as Map<String, dynamic>,
            ),
        ];
        expect(
          queued.whereType<SyncJournalEntity>().map((m) => m.id),
          contains('entry-7'),
        );
        expect(
          queued.whereType<SyncBackfillResponse>().where(
            (m) => m.hostId == crashHost && m.unresolvable == true,
          ),
          isEmpty,
        );
      },
    );
  });

  /// The agent-runtime half of [buildProviderOverrides].
  ///
  /// The registries in `agent_runtime_registry.dart` default to empty so
  /// `features/agents` need not import the features that own each agent kind.
  /// That makes this bridge load-bearing in a way nothing else catches: a
  /// dropped override is not a compile error, and not a test failure anywhere
  /// near the code it breaks — day wakes would quietly fall through to the
  /// task-agent default, day prompt records would reconstruct unsectioned, and
  /// the Daily OS setup row would render permanently disabled.
  ///
  /// These live here, beside the rest of `app_bootstrap.dart`'s coverage, so a
  /// change to the override list runs them by mirrored path.
  group('agent runtime registrations', () {
    // buildProviderOverrides resolves its getIt singletons eagerly, so the
    // bridge's own dependencies must exist before it can be built at all. The
    // outer setUp has already reset getIt.
    setUp(() async {
      await setUpTestGetIt(
        additionalSetup: () {
          getIt
            ..registerSingleton<Maintenance>(MockMaintenance())
            ..registerSingleton<SyncDatabase>(MockSyncDatabase())
            ..registerSingleton<OutboxService>(MockOutboxService())
            ..registerSingleton<AiConfigRepository>(MockAiConfigRepository())
            ..registerSingleton<SyncService>(MockMatrixService())
            ..registerSingleton<SyncEventProcessor>(MockSyncEventProcessor())
            // The goal agent service carries the off-track alert sink
            // (ADR 0073), whose producer takes the repository from GetIt.
            ..registerSingleton<NotificationRepository>(
              MockNotificationRepository(),
            );
        },
      );
    });

    // Resets getIt before the outer tearDown runs, so its `settlePendingDbWork`
    // probe skips the mock JournalDb registered here — that probe expects a real
    // drift connection and a mock cannot answer it.
    tearDown(tearDownTestGetIt);

    /// A real (non-guest) profile context — the superset of overrides.
    ProfileContext realContext() => ProfileContext.forProfile(
      profile: Profile.realDefault(),
      root: Directory.systemTemp,
    );

    /// A container wired exactly as the app's root ProviderScope is, with the
    /// day-agent service stubbed.
    ///
    /// That leaf is stubbed rather than built because these tests assert *which
    /// providers the bridge wires together*, not what the day agent does — and
    /// constructing the real service would pull in the whole agent database.
    ProviderContainer containerFor(ProfileContext context) {
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          ...buildProviderOverrides(context),
          dayAgentServiceProvider.overrideWithValue(MockDayAgentService()),
          // Same reasoning for the goal chain's leaves: these tests assert
          // wiring, not behavior, and the real ones pull in the agent DB.
          agentRepositoryProvider.overrideWithValue(MockAgentRepository()),
          agentSyncServiceProvider.overrideWithValue(MockAgentSyncService()),
          agentServiceProvider.overrideWithValue(MockAgentService()),
          wakeOrchestratorProvider.overrideWithValue(MockWakeOrchestrator()),
          // Same reasoning for the relationship chain's leaf.
          relationshipRepositoryProvider.overrideWithValue(
            MockRelationshipRepository(),
          ),
        ]),
      );
      addTearDown(container.dispose);
      return container;
    }

    test('search consumers observe rebuild start and completion', () {
      final rebuild = ValueNotifier<Future<void>?>(null);
      addTearDown(rebuild.dispose);
      when(() => getIt<Maintenance>().searchRebuild).thenReturn(rebuild);
      final scope = containerFor(realContext());
      expect(scope.read(fts5RebuildProvider), isNull);
      final done = Completer<void>();
      rebuild.value = done.future;
      expect(scope.read(fts5RebuildProvider), same(done.future));
      done.complete();
      rebuild.value = null;
      expect(scope.read(fts5RebuildProvider), isNull);
    });

    test('registers the day_agent wake runner', () {
      // Without this the shared wake executor finds no runner for the kind and
      // silently runs a day agent through the task-agent workflow.
      final runners = containerFor(
        realContext(),
      ).read(agentWakeRunnersProvider);

      expect(runners.keys, contains(AgentKinds.dayAgent));
      expect(runners[AgentKinds.dayAgent], isNotNull);
    });

    test('registers Daily OS runtime maintenance', () {
      // Without this no day agent is ever retired and the coordinator digest is
      // never repaired, so an overdue wake re-fires on every tick.
      final maintenance = containerFor(
        realContext(),
      ).read(agentRuntimeMaintenanceProvider);

      expect(maintenance, hasLength(4));
      expect(maintenance.first, isA<DailyOsRuntimeMaintenance>());
    });

    test('registers the goal_agent wake runner', () {
      // Without this a goal wake silently falls through to the task-agent
      // workflow (agent_wiring's unregistered-kind fallback) — the exact
      // failure ADR 0054's deterministic tier exists to prevent.
      final runners = containerFor(
        realContext(),
      ).read(agentWakeRunnersProvider);

      expect(runners.keys, contains(AgentKinds.goalAgent));
      expect(runners[AgentKinds.goalAgent], isNotNull);
      // And the merge kept Daily OS intact — a replacement instead of a
      // merge would silently unregister the other feature's kind.
      expect(runners.keys, contains(AgentKinds.dayAgent));
    });

    test('registers goal runtime maintenance alongside Daily OS', () {
      // Without this no goal subscription survives a restart and a missed
      // cadence re-arm is never healed.
      final maintenance = containerFor(
        realContext(),
      ).read(agentRuntimeMaintenanceProvider);

      expect(
        maintenance.whereType<GoalRuntimeMaintenance>(),
        hasLength(1),
      );
    });

    test('registers front-agent runtime maintenance alongside the others', () {
      // Without this a front turn whose author died before routing it is
      // never recovered on another device (ADR 0069).
      final maintenance = containerFor(
        realContext(),
      ).read(agentRuntimeMaintenanceProvider);

      expect(
        maintenance.whereType<FrontRuntimeMaintenance>(),
        hasLength(1),
      );
    });

    test('registers the relationship_agent wake runner', () {
      // Without this a relationship wake silently falls through to the
      // task-agent workflow (agent_wiring's unregistered-kind fallback) —
      // the exact trap ADR 0059's regression-test mandate names.
      final runners = containerFor(
        realContext(),
      ).read(agentWakeRunnersProvider);

      expect(runners.keys, contains(AgentKinds.relationshipAgent));
      expect(runners[AgentKinds.relationshipAgent], isNotNull);
      // And the merge kept the other kinds intact.
      expect(runners.keys, contains(AgentKinds.goalAgent));
      expect(runners.keys, contains(AgentKinds.dayAgent));
    });

    test('registers the front_agent wake runner and its setup resolver', () {
      // Without the runner a front-chat wake silently falls through to the
      // task-agent workflow; without the resolver the agent internals' setup
      // row looks for a template the front agent does not have.
      final container = containerFor(realContext());
      final runners = container.read(agentWakeRunnersProvider);

      expect(runners.keys, contains(AgentKinds.frontAgent));
      expect(runners[AgentKinds.frontAgent], isNotNull);
      // And the merge kept every other kind intact.
      expect(runners.keys, contains(AgentKinds.relationshipAgent));
      expect(runners.keys, contains(AgentKinds.goalAgent));
      expect(runners.keys, contains(AgentKinds.dayAgent));

      final resolvers = container.read(agentResolvedSetupResolversProvider);
      expect(resolvers.keys, contains(AgentKinds.frontAgent));
      expect(resolvers.keys, contains(AgentKinds.relationshipAgent));
    });

    test('registers relationship runtime maintenance alongside the others', () {
      // Without this no relationship subscription survives a restart and a
      // missed cadence re-arm is never healed.
      final maintenance = containerFor(
        realContext(),
      ).read(agentRuntimeMaintenanceProvider);

      expect(
        maintenance.whereType<RelationshipRuntimeMaintenance>(),
        hasLength(1),
      );
    });

    test('registers the goal banner source with the shared dock', () {
      // Without this the kind-agnostic dock has no sources and every goal
      // banner silently disappears from the shell (ADR 0059 Decision 6).
      final sources = containerFor(
        realContext(),
      ).read(nudgeBannerSourcesProvider);

      expect(sources, [
        activeGoalNudgesProvider,
        activeRelationshipNudgesProvider,
        activeEveningPlanNudgesProvider,
        activeAiModelWatchNudgesProvider,
        activeTunnelMonthNudgesProvider,
      ]);
    });

    test('registers what the planning goal does once a goal it follows is '
        'done', () {
      // Unregistered — the default — the journal goal's completion wakes the
      // planning goal and nothing is offered.
      expect(
        containerFor(realContext()).read(goalFollowedDoneHandlerProvider),
        isNotNull,
      );
    });

    test('registers both day prompt-log wrap renderers', () {
      // Without these, reconstructing a day wake's prompt for the history UI
      // loses its `<day_log>` framing (or its legacy JSON line) and splices the
      // log in verbatim instead.
      final renderers = containerFor(
        realContext(),
      ).read(promptLogWrapRenderersProvider);

      expect(renderers.keys, <String>{
        promptRecordWrapDayLogSection,
        promptRecordWrapDayLogJsonLine,
      });
    });

    test('registers the Daily OS setup-sheet launcher', () {
      // Null here disables the "current setup" row on every day agent.
      expect(
        containerFor(realContext()).read(dailyOsSetupSheetLauncherProvider),
        isNotNull,
      );
    });

    test('registers all four in a guest profile too', () {
      // Guest worlds drop the Matrix override but run the same agent runtime,
      // so the registrations must not be gated on sync capability.
      final container = containerFor(
        ProfileContext.forProfile(
          profile: Profile(
            id: 'guest-test',
            type: ProfileType.guest,
            name: 'Demo',
            dirName: 'guest-test',
            createdAt: DateTime.utc(2026),
          ),
          root: Directory.systemTemp,
        ),
      );

      expect(
        container.read(agentWakeRunnersProvider).keys,
        containsAll([
          AgentKinds.dayAgent,
          AgentKinds.goalAgent,
          AgentKinds.relationshipAgent,
        ]),
      );
      expect(container.read(agentRuntimeMaintenanceProvider), hasLength(4));
      expect(container.read(promptLogWrapRenderersProvider), hasLength(2));
      expect(container.read(dailyOsSetupSheetLauncherProvider), isNotNull);
      // Unbound, the bell would list voice notes with no way to file them.
      expect(container.read(voiceNoteTaskMakerProvider), isNotNull);
    });

    test('the feature wiring stands alone, as the integration harnesses '
        'spread it without the getIt bridge', () {
      // The tutorial and manual-screenshot harnesses build their own bridge
      // and spread only appFeatureWiringOverrides; a seam left out of it is
      // missing from every full-app integration run.
      final container = ProviderContainer(
        overrides: appFeatureWiringOverrides(),
      );
      addTearDown(container.dispose);

      expect(
        container.read(agentWakeRunnersProvider).keys,
        containsAll([
          AgentKinds.dayAgent,
          AgentKinds.goalAgent,
          AgentKinds.relationshipAgent,
        ]),
      );
      expect(container.read(promptLogWrapRenderersProvider), hasLength(2));
      expect(container.read(dashboardHabitChartBuilderProvider), isNotNull);
      expect(container.read(dailyOsSetupSheetLauncherProvider), isNotNull);
    });

    test('"Send settings" re-sends the GitHub account the device holds, a '
        'disconnection included, and nothing before any account', () async {
      final storage = GitHubTokenStorage(inMemoryKeychain({}), namespace: 'p');
      final container = ProviderContainer(
        overrides: [
          ...appFeatureWiringOverrides(),
          gitHubAccountSyncProvider.overrideWithValue(
            GitHubAccountSync(storage: storage, enqueueOrThrow: (_) async {}),
          ),
        ],
      );
      addTearDown(container.dispose);
      final extras = container.read(preferenceResendExtrasProvider);

      expect(await extras(), isEmpty);
      await storage.save(token: 'ghp_secret', login: 'pingu');
      await storage.clear();
      expect(
        (await extras()).single,
        isA<SyncGitHubAccount>().having((m) => m.token, 'token', isNull),
      );
    });

    test('the coding prompt and the task agent read pull requests from '
        'GitHub', () {
      final service = MockPullRequestContextService();
      final container = ProviderContainer(
        overrides: [
          ...appFeatureWiringOverrides(),
          pullRequestContextServiceProvider.overrideWithValue(service),
        ],
      );
      addTearDown(container.dispose);

      expect(
        identical(container.read(pullRequestContextSourceProvider), service),
        isTrue,
      );
    });

    test('the task agent reads and writes task documents through the '
        'documents feature while task documents are switched on, and has no '
        'document source while they are off', () {
      final source = TaskDocumentAgentSource(MockTaskDocumentRepository());
      ProviderContainer containerWith({required bool enabled}) {
        final container = ProviderContainer(
          overrides: [
            ...appFeatureWiringOverrides(),
            taskDocumentAgentSourceProvider.overrideWithValue(source),
            taskDocumentsEnabledProvider.overrideWithValue(enabled),
          ],
        );
        addTearDown(container.dispose);
        return container;
      }

      expect(
        identical(
          containerWith(enabled: true).read(taskDocumentSourceProvider),
          source,
        ),
        isTrue,
      );
      expect(
        containerWith(enabled: false).read(taskDocumentSourceProvider),
        isNull,
      );
    });

    test('a proposed document is written by the documents feature while task '
        'documents are switched on, and cannot be while they are off', () {
      final generator = TaskDocumentSkillGenerator(
        runner: MockSkillInferenceRunner(),
        skills: MockDocumentSkillLibrary(),
        resolveProfile: (_) async => null,
      );
      ProviderContainer containerWith({required bool enabled}) {
        final container = ProviderContainer(
          overrides: [
            ...appFeatureWiringOverrides(),
            taskDocumentSkillGeneratorProvider.overrideWithValue(generator),
            taskDocumentsEnabledProvider.overrideWithValue(enabled),
          ],
        );
        addTearDown(container.dispose);
        return container;
      }

      expect(
        identical(
          containerWith(enabled: true).read(taskDocumentGeneratorProvider),
          generator,
        ),
        isTrue,
      );
      expect(
        containerWith(enabled: false).read(taskDocumentGeneratorProvider),
        isNull,
      );
    });

    test('an active lockdown withholds the voice notes from the bell, an '
        'idle one does not', () {
      bool withheldUnder(LockdownState state) {
        final container = ProviderContainer(
          overrides: [
            ...appFeatureWiringOverrides(),
            lockdownControllerProvider.overrideWith(
              () => TestLockdownController(state),
            ),
          ],
        );
        addTearDown(container.dispose);
        return container.read(voiceNoteInboxWithheldProvider);
      }

      expect(withheldUnder(const LockdownState(categoryIds: {'work'})), isTrue);
      expect(withheldUnder(LockdownState.inactive), isFalse);
    });

    test('an active lockdown scopes the category lists, an idle one does '
        'not', () {
      ProviderContainer containerFor(LockdownState state) {
        final container = ProviderContainer(
          overrides: [
            ...appFeatureWiringOverrides(),
            lockdownControllerProvider.overrideWith(
              () => TestLockdownController(state),
            ),
          ],
        );
        addTearDown(container.dispose);
        return container;
      }

      final allows = containerFor(
        const LockdownState(categoryIds: {'work'}),
      ).read(categoryScopeProvider);
      expect(allows, isNotNull);
      expect(allows!('work'), isTrue);
      expect(allows('health'), isFalse);

      expect(
        containerFor(LockdownState.inactive).read(categoryScopeProvider),
        isNull,
      );
    });
  });
}
