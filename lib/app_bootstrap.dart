import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_vodozemac/flutter_vodozemac.dart' as vod;
import 'package:intl/date_symbol_data_local.dart';
import 'package:lotti/beamer/ai_skill_wiring.dart';
import 'package:lotti/beamer/journal_card_wiring.dart';
import 'package:lotti/beamer/journal_detail_slots_wiring.dart';
import 'package:lotti/beamer/task_goal_wiring.dart';
import 'package:lotti/beamer/task_people_wiring.dart';
import 'package:lotti/beamer/tunnel_plan_wiring.dart';
import 'package:lotti/beamer/tunnel_post_event_wiring.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/history_db.dart';
import 'package:lotti/database/maintenance.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/service/subject_agent_lookup.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/agent_runtime_registry.dart';
import 'package:lotti/features/agents/state/pull_request_link_source_provider.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/ui/query/document_chat_slots.dart';
import 'package:lotti/features/agents/workflow/prompt_log_wrap.dart';
import 'package:lotti/features/ai/on_device_embedding/on_device_embedding_repository.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/vector_search_repository.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/speech/installed_speech_models_provider.dart';
import 'package:lotti/features/ai/state/ai_action_interceptor.dart';
import 'package:lotti/features/ai/state/paired_sync_nodes_provider.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/state/pull_request_context_source_provider.dart';
import 'package:lotti/features/ai/state/skill_entity_provider.dart';
import 'package:lotti/features/ai/state/task_chat_reader_provider.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_identity_resolver.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_service.dart';
import 'package:lotti/features/categories/state/category_scope_provider.dart';
import 'package:lotti/features/daily_os_next/agents/prompt/day_prompt_log_wraps.dart';
import 'package:lotti/features/daily_os_next/agents/state/daily_os_runtime_maintenance.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_workflow_providers.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_task_title_sync.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_onboarding_trigger_service.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/daily_os_inference_setup_sheet.dart';
import 'package:lotti/features/dashboards/state/dashboard_habit_chart_slot.dart';
import 'package:lotti/features/demo/media/demo_media_catalog.dart';
import 'package:lotti/features/demo/media/demo_media_startup.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_chat_slots.dart';
import 'package:lotti/features/front_agent/state/front_agent_providers.dart';
import 'package:lotti/features/github/state/github_providers.dart';
import 'package:lotti/features/goals/service/goal_follow_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/ui/goal_habit_reflections.dart';
import 'package:lotti/features/habits/state/habit_reflections_slot.dart';
import 'package:lotti/features/habits/ui/widgets/habit_completion_card.dart';
import 'package:lotti/features/history/state/history_providers.dart';
import 'package:lotti/features/journal/state/journal_card_ports.dart';
import 'package:lotti/features/journal/state/journal_detail_slots.dart';
import 'package:lotti/features/journal/state/task_title_hooks.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/features/notifications/state/voice_note_inbox.dart';
import 'package:lotti/features/notifications/state/voice_note_task_maker.dart';
import 'package:lotti/features/nudges/state/nudge_banner_providers.dart';
import 'package:lotti/features/onboarding/state/onboarding_trigger_service.dart';
import 'package:lotti/features/onboarding/ui/demo_ai_setup_sheet.dart';
import 'package:lotti/features/profiles/model/profile.dart';
import 'package:lotti/features/profiles/model/profile_context.dart';
import 'package:lotti/features/profiles/repository/profile_registry.dart';
import 'package:lotti/features/profiles/state/profile_providers.dart';
import 'package:lotti/features/relationships/state/relationship_agent_providers.dart';
import 'package:lotti/features/relationships/state/relationship_nudge_providers.dart';
import 'package:lotti/features/settings/state/ai_model_watch_banner_providers.dart';
import 'package:lotti/features/sync/embedding_vectors/embedding_vectors_sync.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/features/sync/repository/preference_resend.dart';
import 'package:lotti/features/sync/services/sync_node_profile_broadcaster.dart';
import 'package:lotti/features/sync/state/agent_sync_attachment.dart';
import 'package:lotti/features/sync/state/matrix_service_provider.dart';
import 'package:lotti/features/sync/state/synced_audio_inference_providers.dart';
import 'package:lotti/features/sync/sync_service.dart';
import 'package:lotti/features/tasks/state/task_from_voice_note.dart';
import 'package:lotti/features/tasks/state/task_goal_ports.dart';
import 'package:lotti/features/tasks/state/task_people_ports.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_month_providers.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_plan_port.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_post_event_port.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/media/open_video.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/relationship_cascade.dart';
import 'package:lotti/main.dart';
import 'package:lotti/providers/audio_player_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/service_disposer.dart';
import 'package:lotti/services/app_lifecycle_holder.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/logging_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/notification_service.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/secure_storage.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:lotti/services/window_service.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/utils/timezone.dart';
import 'package:lotti/widgets/media/image_viewer_orientation_scope.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:window_manager/window_manager.dart';

/// The bootstrap is split along the profile-switch boundary:
///
/// - [initPlatformOnce] runs once per process for native initialization that
///   cannot safely be repeated during a profile switch.
/// - [registerProcessLogging], [resolveActiveProfile], and
///   [bootstrapProfileServices] run once per service generation: on cold boot
///   and again after every profile switch, rebuilding logging and profile stores.

/// Registers the logging pair for the next service generation. The profile
/// directory is registered later; the sink binds lazily when a root becomes
/// available and keeps that destination for any delayed writes after teardown.
void registerProcessLogging() {
  final loggingService = LoggingService();
  getIt
    ..registerSingleton<LoggingService>(
      loggingService,
      dispose: (service) => service.dispose(),
    )
    ..registerSingleton<DomainLogger>(
      DomainLogger(loggingService: loggingService),
      dispose: (logger) => logger.dispose(),
    );
}

/// One-time, process-global platform initialization. Never re-run on a
/// profile switch. Excluded from coverage: every line is a native platform
/// call (window manager, MediaKit, orientation, vodozemac) that cannot run
/// under flutter test.
// coverage:ignore-start
Future<void> initPlatformOnce() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Timestamps follow the DEVICE's region, not the app's language (see
  // `deviceTimestampLabel`), and `flutter_localizations` only loads date
  // symbols for the locale the UI is running in. Without this, an English
  // app on a German phone has no `de_DE` symbols to format with and falls
  // back to English dates — the bug this exists to prevent.
  final deviceLocale = ui.PlatformDispatcher.instance.locale.toString();
  try {
    await initializeDateFormatting(deviceLocale);
  } catch (e) {
    getIt<DomainLogger>().error(
      LogDomain.general,
      e,
      subDomain: 'date symbols unavailable for $deviceLocale',
    );
  }
  // Platform startup call; controller behavior is covered by focused tests.
  await appOrientationController.lockToPortrait();
  try {
    MediaKit.ensureInitialized();
  } catch (e) {
    getIt<DomainLogger>().error(
      LogDomain.general,
      e,
      subDomain:
          'MediaKit initialization failed - continuing without media support',
    );
  }
  Animate.restartOnHotReload = true;

  if (isDesktop) {
    await windowManager.ensureInitialized();

    // Configure window options for flatpak compatibility
    const windowOptions = WindowOptions(
      size: AppConstants.defaultWindowSize,
      minimumSize: AppConstants.minimumWindowSize,
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.normal,
    );
    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  tz.initializeTimeZones();
  // Loading the database does not pick a zone — without this the package's
  // `local` stays UTC and scheduled reminders land hours off.
  await configureLocalTimezone(
    onError: handleTimezoneConfigurationError,
  );

  // Process-global crypto init for the vodozemac bindings; required before
  // any Matrix stack is constructed, harmless when none ever is.
  await vod.init();
}
// coverage:ignore-end

/// What [resolveActiveProfile] found: the OS-derived real root and the
/// registry's view of which world should be running.
class ProfileBootInfo {
  const new({
    required this.realRoot,
    required this.registry,
    required this.active,
    required this.activeRoot,
  });

  final Directory realRoot;
  final ProfileRegistry registry;
  final Profile active;
  final Directory activeRoot;
}

/// Reads the registry at the OS documents root and resolves the active
/// profile. Pure read — a missing or corrupt registry resolves to the real
/// world.
Future<ProfileBootInfo> resolveActiveProfile() async {
  final realRoot = await findDocumentsDirectory();
  final registry = ProfileRegistry(
    realRoot: realRoot,
    logging: getIt.isRegistered<DomainLogger>() ? getIt<DomainLogger>() : null,
  );
  final state = await registry.load();
  final active = state.activeProfile;
  return ProfileBootInfo(
    realRoot: realRoot,
    registry: registry,
    active: active,
    activeRoot: registry.rootFor(active),
  );
}

/// Per-generation service bootstrap: registers the world-scoped singletons
/// for the active profile and runs the full [registerSingletons] sequence
/// against its root. Runs on cold boot and after every profile switch;
/// expects the generation's logging pair to be registered already.
Future<ProfileContext> bootstrapProfileServices(
  ProfileBootInfo info, {
  required AppLifecycleHolder lifecycleHolder,
  bool restoreWindow = true,
  bool registerLateAndOptional = true,
}) async {
  // A dangling marker can point at a world whose directory was removed
  // externally; recreate the skeleton rather than failing boot.
  if (!info.activeRoot.existsSync()) {
    await info.activeRoot.create(recursive: true);
  }

  final context = ProfileContext.forProfile(
    profile: info.active,
    root: info.activeRoot,
  );

  getIt
    ..registerSingleton<SecureStorage>(
      SecureStorage(
        logging: getIt.isRegistered<DomainLogger>()
            ? getIt<DomainLogger>()
            : null,
      ),
    )
    ..registerSingleton<ProfileContext>(context)
    ..registerSingleton<Directory>(info.activeRoot)
    ..registerSingleton<SettingsDb>(SettingsDb())
    ..registerSingleton<WindowService>(
      WindowService(
        disposeServices: () => disposeGeneration(logDisposalError),
        // Stops a playing recording or video before the window closes.
        playerDisposer: () async {
          await OpenVideo.close();
          await AudioPlayerController.disposeActivePlayer();
        },
        beforeLogFlush: () async {
          lifecycleHolder.dispose();
          flushPendingFrameworkErrorSummaries();
        },
      ),
    );

  if (restoreWindow) {
    await getIt<WindowService>().restore();
  }

  await registerSingletons(
    profile: context,
    registerLateAndOptional: registerLateAndOptional,
  );
  await registerDemoMediaHydration(
    serviceLocator: getIt,
    profile: context,
    catalog: demoMediaCatalog,
  );
  return context;
}

/// The getIt→Riverpod bridge overrides, recomputed for every service
/// generation so a rebuilt ProviderScope binds to the fresh singletons.
///
/// In guest worlds [matrixServiceProvider] is deliberately NOT overridden:
/// the Matrix stack is never constructed there, and an accidental resolution
/// should fail loudly (UnimplementedError) instead of silently no-opping —
/// every sync surface is expected to gate on [syncFeatureAvailableProvider].
///
/// The feature wiring every profile shares comes from
/// [appFeatureWiringOverrides].
List<Override> buildProviderOverrides(ProfileContext context) {
  final maintenance = getIt<Maintenance>();
  return [
    profileContextProvider.overrideWithValue(context),
    if (getIt.isRegistered<AiAttributionService>() &&
        getIt.isRegistered<AiAttributionIdentityResolver>())
      skillAttributionProvider.overrideWithValue((
        service: getIt<AiAttributionService>(),
        identity: getIt<AiAttributionIdentityResolver>(),
      )),
    if (context.capabilities.syncEnabled) ...[
      matrixServiceProvider.overrideWithValue(getIt<SyncService>()),
      // Sync gates leased project slots; the agent runtime declares the
      // seam, sync fills it.
      syncLeaseGateProvider.overrideWith(buildSyncLeaseGate),
    ],
    // Sync stores another device's agents wherever its event processor runs.
    if (getIt.isRegistered<SyncEventProcessor>())
      agentSyncAttachmentProvider.overrideWithValue(
        SyncEventProcessorAgentAttachment(getIt<SyncEventProcessor>()),
      ),
    maintenanceProvider.overrideWithValue(maintenance),
    journalDbProvider.overrideWithValue(getIt<JournalDb>()),
    fts5DbProvider.overrideWithValue(maintenance.currentFts5Db),
    fts5RebuildProvider.overrideWith((ref) {
      final rebuild = maintenance.searchRebuild;
      void refresh() => ref.invalidateSelf();
      rebuild.addListener(refresh);
      ref.onDispose(() => rebuild.removeListener(refresh));
      return rebuild.value;
    }),
    // Absent when the embedding store failed to open.
    onDeviceEmbeddingRepositoryProvider.overrideWithValue(
      getIt.isRegistered<OnDeviceEmbeddingRepository>()
          ? getIt<OnDeviceEmbeddingRepository>()
          : null,
    ),
    vectorSearchRepositoryProvider.overrideWithValue(
      getIt.isRegistered<VectorSearchRepository>()
          ? getIt<VectorSearchRepository>()
          : null,
    ),
    syncDatabaseProvider.overrideWithValue(getIt<SyncDatabase>()),
    loggingServiceProvider.overrideWithValue(getIt<LoggingService>()),
    domainLoggerProvider.overrideWithValue(getIt<DomainLogger>()),
    outboxServiceProvider.overrideWithValue(getIt<OutboxService>()),
    if (getIt.isRegistered<SecureStorage>())
      secureStorageProvider.overrideWithValue(getIt<SecureStorage>()),
    if (getIt.isRegistered<SettingsDb>())
      settingsDbProvider.overrideWithValue(getIt<SettingsDb>()),
    if (getIt.isRegistered<PersistenceLogic>())
      persistenceLogicProvider.overrideWithValue(getIt<PersistenceLogic>()),
    if (getIt.isRegistered<NavService>())
      navServiceProvider.overrideWithValue(getIt<NavService>()),
    if (getIt.isRegistered<HistoryDb>())
      historyDbProvider.overrideWithValue(getIt<HistoryDb>()),
    if (getIt.isRegistered<TimeService>())
      timeServiceProvider.overrideWithValue(getIt<TimeService>()),
    // Lazy: the notification service registers itself on first use.
    notificationServiceProvider.overrideWith(
      (ref) => getIt<NotificationService>(),
    ),
    if (getIt.isRegistered<VectorClockService>())
      vectorClockServiceProvider.overrideWithValue(getIt<VectorClockService>()),
    // Absent in a guest world, which has no sync stack.
    if (getIt.isRegistered<EmbeddingVectorsSync>())
      embeddingVectorsSyncProvider.overrideWithValue(
        getIt<EmbeddingVectorsSync>(),
      ),
    aiConfigRepositoryProvider.overrideWithValue(getIt<AiConfigRepository>()),
    if (getIt.isRegistered<EntitiesCacheService>())
      entitiesCacheServiceProvider.overrideWithValue(
        getIt<EntitiesCacheService>(),
      ),
    ...appFeatureWiringOverrides(),
  ];
}

/// How the features plug into one another: every port and slot a lower
/// feature exposes, bound to the higher feature that fills it.
///
/// A lower feature cannot import a higher one, so it declares a seam (a
/// nullable or default provider) and the composition root — the one place
/// allowed to see both sides — supplies the implementation here. This is also
/// where the agent runtime learns about the agent *kinds* other features own
/// (`agentWakeRunnersProvider` and friends). A seam whose override is missing
/// is simply absent at runtime: a kind's wakes fall through to the task-agent
/// default and its prompt records reconstruct unsectioned, so
/// `test/app_bootstrap_test.dart` pins these registrations.
///
/// Every entry is a lazy binding rather than a getIt bridge, so the full-app
/// integration harnesses spread this list too and exercise the wiring the app
/// runs instead of a hand-kept copy that drifts.
List<Override> appFeatureWiringOverrides() => [
  // The profile pinning picker lists the devices sync knows.
  pairedSyncNodesProvider.overrideWith(knownSyncNodes),
  // "Send settings" re-sends the GitHub account record too.
  preferenceResendExtrasProvider.overrideWith(
    (ref) =>
        () async => [
          ?await ref.read(gitHubAccountSyncProvider).heldMessage(),
        ],
  ),
  // The Daily OS walkthrough waits behind the general welcome.
  welcomeOnboardingOwedProvider.overrideWith(
    (ref) => ref.watch(shouldAutoShowOnboardingProvider.future),
  ),
  // A habit's completion sheet offers the watching goals' reflections.
  habitReflectionsProvider.overrideWithValue(goalHabitReflections),
  // A renamed task renames its Daily OS planned blocks, where the agent
  // store exists.
  taskTitleChangedHooksProvider.overrideWith(
    (ref) => [
      if (getIt.isRegistered<AgentDatabase>()) dailyOsTaskTitleSync(ref),
    ],
  ),
  // Journal cards show checklist progress and a check-in's person.
  journalChecklistCountsProvider.overrideWith(checklistCountsFromTasks),
  journalRelationshipNameProvider.overrideWith(
    relationshipNameFromRelationships,
  ),
  // The bell makes a task from a voice note that belongs to none.
  voiceNoteTaskMakerProvider.overrideWith(taskFromVoiceNote),
  // Under lockdown the bell lists no voice notes: the list is not narrowed
  // by category, and a row shows what the note says.
  voiceNoteInboxWithheldProvider.overrideWith(
    (ref) => ref.watch(lockdownControllerProvider).isActive,
  ),
  // A task shows, and changes, who it is with.
  taskPeopleProvider.overrideWith(taskPeopleFromRelationships),
  taskPeopleEditorProvider.overrideWith(taskPeopleEditorFromRelationships),
  // The near end of a year with someone leads on to the next time.
  tunnelPlannerProvider.overrideWith(tunnelPlannerFromRelationships),
  // An imported post becomes an event, or part of one.
  tunnelPostEventsProvider.overrideWith(tunnelPostEventsFromEvents),
  // A task shows, and changes, which goals it serves.
  taskGoalsProvider.overrideWith(taskGoalsFromGoals),
  taskGoalEditorProvider.overrideWith(taskGoalEditorFromGoals),
  // The AI skills menu reads its entity through journal's controller.
  skillEntityProvider.overrideWith(skillEntityFromJournal),
  // Daily OS and Goals plug their agent kinds into the shared runtime.
  // These are MERGES, not replacements: a kind missing from the map
  // silently falls back to the task-agent workflow.
  agentWakeRunnersProvider.overrideWith(
    (ref) => {
      ...ref.watch(dayAgentWakeRunnersProvider),
      ...ref.watch(goalAgentWakeRunnersProvider),
      ...ref.watch(relationshipAgentWakeRunnersProvider),
      ...ref.watch(frontAgentWakeRunnersProvider),
    },
  ),
  // A speech model download or removal re-advertises this node's
  // capabilities to paired devices. Resolved per call: sync registers the
  // broadcaster only for a profile that syncs.
  localNodeCapabilitiesChangedProvider.overrideWithValue(
    () => getIt<SyncNodeProfileBroadcaster>().broadcastIfChanged(),
  ),
  // AI profile automation reads agents and templates through ports.
  automationSubjectAgentLookupProvider.overrideWith(
    (ref) => ref.watch(subjectAgentResolverProvider).call,
  ),
  automationTemplateLookupProvider.overrideWith(
    (ref) => ref.watch(agentTemplateServiceProvider),
  ),
  // The prompts that carry a task read its chats through a port.
  taskChatReaderProvider.overrideWith(
    (ref) => ref.watch(taskChatLogProvider).read,
  ),
  agentResolvedSetupResolversProvider.overrideWithValue({
    AgentKinds.relationshipAgent: resolveRelationshipAgentSetup,
    AgentKinds.frontAgent: resolveFrontAgentSetup,
  }),
  agentRuntimeMaintenanceProvider.overrideWith(
    (ref) => [
      ...ref.watch(dailyOsRuntimeMaintenanceProvider),
      ref.watch(goalRuntimeMaintenanceProvider),
      ref.watch(relationshipRuntimeMaintenanceProvider),
      ref.watch(frontRuntimeMaintenanceProvider),
    ],
  ),
  // The banner dock renders every kind through one substrate; each kind
  // registers its active-banner source here (ADR 0059 Decision 6). A
  // source missing from this list simply never speaks.
  nudgeBannerSourcesProvider.overrideWithValue(
    [
      activeGoalNudgesProvider,
      activeRelationshipNudgesProvider,
      activeEveningPlanNudgesProvider,
      activeAiModelWatchNudgesProvider,
      activeTunnelMonthNudgesProvider,
    ],
  ),
  // The planning goal follows another goal: when that one is done for the
  // day, the evening plan offers itself at once.
  goalFollowedDoneHandlerProvider.overrideWith(
    (ref) =>
        (agentId, followedAgentId) =>
            eveningPlanFollowedGoalDone(ref, agentId, followedAgentId),
  ),
  // Dashboards show the habits feature's completion card for a habit.
  dashboardHabitChartBuilderProvider.overrideWithValue(
    ({required habitId, required rangeStart, required rangeEnd}) =>
        HabitCompletionCard(
          habitId: habitId,
          rangeStart: rangeStart,
          rangeEnd: rangeEnd,
        ),
  ),
  // The demo world's real-AI nudge intercepts the AI action.
  aiActionInterceptorProvider.overrideWithValue(interceptForRealAiSetup),
  // Journal surfaces show the tasks, checklist, event and GitHub widgets
  // through slots; journal ranks below all of them.
  journalDetailSlotsProvider.overrideWithValue(appJournalDetailSlots),
  promptLogWrapRenderersProvider.overrideWithValue(
    dayPromptLogWrapRenderers,
  ),
  dailyOsSetupSheetLauncherProvider.overrideWithValue(
    DailyOsInferenceSetupSheet.show,
  ),
  // A journal delete cascades into a person's own writes through the
  // relationships feature's repository.
  relationshipCascadeFactoryProvider.overrideWithValue(
    buildRelationshipCascade,
  ),
  // The spec and the task agent read a task's pull requests from
  // GitHub, which ranks above both.
  pullRequestContextSourceProvider.overrideWith(
    (ref) => ref.watch(pullRequestContextServiceProvider),
  ),
  // The task agent lists a task's unlinked pull requests and links the one
  // the user confirms through GitHub, which ranks above agents.
  pullRequestLinkSourceProvider.overrideWith(
    (ref) => ref.watch(pullRequestLinkSuggestionsProvider),
  ),
  // The task agent and the task's chat read a task's documents and write
  // their versions through the documents feature, which ranks above agents —
  // while task documents are switched on. Off, the source is null and
  // neither is offered a document tool.
  taskDocumentSourceProvider.overrideWith(
    (ref) => ref.watch(taskDocumentsEnabledProvider)
        ? ref.watch(taskDocumentAgentSourceProvider)
        : null,
  ),
  // A confirmed proposed document is written by the documents feature's
  // skill call (ADR 0187), under the same switch.
  taskDocumentGeneratorProvider.overrideWith(
    (ref) => ref.watch(taskDocumentsEnabledProvider)
        ? ref.watch(taskDocumentSkillGeneratorProvider)
        : null,
  ),
  // What a task's chat shows of the documents it writes.
  documentChatSlotsProvider.overrideWith(
    (ref) => ref.watch(taskDocumentsEnabledProvider)
        ? const TaskDocumentChatSlots()
        : null,
  ),
  // An active lockdown scopes every category list; categories ranks below
  // lockdown.
  categoryScopeProvider.overrideWith((ref) {
    final lockdown = ref.watch(lockdownControllerProvider);
    return lockdown.isActive ? lockdown.allows : null;
  }),
];

/// Starts the next service generation for the active profile: after a
/// profile switch, and after work that closed the running one (a backup or
/// a restore). The window keeps its current geometry, and the app-exit
/// listener is attached again for the new generation.
Future<void> bootstrapNextGeneration(AppLifecycleHolder lifecycleHolder) async {
  registerProcessLogging();
  final info = await resolveActiveProfile();
  await bootstrapProfileServices(
    info,
    lifecycleHolder: lifecycleHolder,
    restoreWindow: false,
  );
  lifecycleHolder.listener = AppLifecycleListener(
    onExitRequested: handleAppExitRequested,
  );
}

/// Stops the running generation's services and closes its databases in
/// dependency-safe order, logging each failure through [logError] and
/// returning every one.
Future<List<ServiceDisposalFailure>> disposeGeneration(
  DisposalErrorLogger logError,
) => ServiceDisposer(getIt, logError).disposeAll();
