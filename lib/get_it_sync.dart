part of 'get_it.dart';

/// What the sync composition hands the rest of
/// [_registerMatrixSyncStack]: the service the rest of the app talks to, the
/// producer side of the pipeline, the UI isolate's queue connection, the
/// attachment index the apply step reads, the apply step itself, the cost
/// meter, and the session identity (ADR 0142).
typedef _SyncCore = ({
  SyncService service,
  SyncQueueControl queueControl,
  InboundQueue inboundQueue,
  AttachmentIndex attachmentIndex,
  SyncEventProcessor processor,
  SyncCostMeter costMeter,
  String? Function() ownUserId,
  String? Function() ownDeviceId,
});

/// Registers the complete Matrix sync stack for a real profile: the client
/// and its pipeline in the sync isolate, the Matrix-backed outbox, onboarding sync,
/// node-profile broadcasting, VC-burn handling, backfill and media
/// self-healing.
///
/// Guest profiles never call this — see [_registerInertSyncStack]. Returns
/// the Matrix user-id thunk consumed by the AI attribution identity
/// resolver.
Future<String? Function()> _registerMatrixSyncStack({
  required Directory documentsDirectory,
  required DomainLogger domainLogger,
  required UserActivityService userActivityService,
  required UserActivityGate userActivityGate,
  required JournalDb journalDb,
  required NotificationsDb notificationsDb,
  required SettingsDb settingsDb,
  required SyncDatabase syncDatabase,
  required VectorClockService vectorClockService,
  required SecureStorage secureStorage,
  required AiConfigRepository aiConfigRepository,
  required SavedTaskFiltersRepository savedTaskFiltersRepository,
  required SyncNodeProfileRepository syncNodeProfileRepository,
  required SyncSequenceLogService syncSequenceLogService,
  required NotificationScheduler notificationScheduler,
  required ConsumptionRepository consumptionRepository,
}) async {
  final collectSyncMetrics = await journalDb.getConfigFlag(enableLoggingFlag);

  // The worker isolate hosts the client, admission and the sender; the UI
  // isolate keeps the apply step and everything below (ADR 0142).
  final core = await _composeIsolateSyncCore(
    documentsDirectory: documentsDirectory,
    domainLogger: domainLogger,
    userActivityGate: userActivityGate,
    journalDb: journalDb,
    notificationsDb: notificationsDb,
    settingsDb: settingsDb,
    syncDatabase: syncDatabase,
    vectorClockService: vectorClockService,
    secureStorage: secureStorage,
    aiConfigRepository: aiConfigRepository,
    savedTaskFiltersRepository: savedTaskFiltersRepository,
    syncNodeProfileRepository: syncNodeProfileRepository,
    syncSequenceLogService: syncSequenceLogService,
    notificationScheduler: notificationScheduler,
    consumptionRepository: consumptionRepository,
    collectSyncMetrics: collectSyncMetrics,
  );
  final syncService = core.service;
  final syncEventProcessor = core.processor;
  final syncCostMeter = core.costMeter;
  final attachmentIndex = core.attachmentIndex;

  getIt
    ..registerSingleton<SyncService>(syncService)
    ..registerSingleton<OutboxService>(
      MatrixOutboxService(
        syncDatabase: syncDatabase,
        loggingService: domainLogger,
        vectorClockService: vectorClockService,
        journalDb: journalDb,
        documentsDirectory: documentsDirectory,
        userActivityService: userActivityService,
        activityGate: userActivityGate,
        matrixService: syncService,
        sequenceLogService: syncSequenceLogService,
        domainLogger: domainLogger,
        settingsDb: settingsDb,
      ),
    );

  // Self-healing sync: create backfill services after OutboxService is available
  final outboxService = getIt<OutboxService>();
  final onboardingSyncService = OnboardingSyncService(
    syncDatabase: syncDatabase,
    enqueueMessage: outboxService.enqueueMessageOrThrow,
    getHostId: vectorClockService.getHost,
    getSnapshotCoverage: syncDatabase.resolvedSequenceUpperBounds,
    getLocalUserId: core.ownUserId,
    getLocalDeviceId: core.ownDeviceId,
    logging: domainLogger,
  );
  syncEventProcessor
    ..onboardingSyncService = onboardingSyncService
    ..definitionClockStamper = DefinitionClockStamper(
      journalDb: journalDb,
      vectorClockService: vectorClockService,
      outboxService: outboxService,
    )
    ..answerWithHeld = outboxService.enqueueMessageOrThrow
    ..purgedEntryGuard = PurgedEntryGuard(
      syncDatabase: syncDatabase,
      documentsDirectory: documentsDirectory,
    );
  syncService.onSyncMessageSent = onboardingSyncService.handleMessageSent;

  // Sync-node profile broadcaster: probes the local node's capabilities and
  // broadcasts (over the outbox) whenever the snapshot changes. Registered
  // here because it depends on both the repository (created earlier) and the
  // outbox service. The initial broadcast is fire-and-forget — boot must
  // never await it — and we wrap the future in a try/catch right here so an
  // unexpected probe / enqueue failure is captured under SYNC_NODE_PROFILE
  // instead of escaping to the zone error handler.
  final syncNodeProfileBroadcaster = SyncNodeProfileBroadcaster(
    repository: syncNodeProfileRepository,
    probe: defaultSyncNodeCapabilityProbe,
    vectorClockService: vectorClockService,
    outboxService: outboxService,
    domainLogger: domainLogger,
  );
  getIt.registerSingleton<SyncNodeProfileBroadcaster>(
    syncNodeProfileBroadcaster,
  );
  // Unconditional broadcast on every startup so late-joining peers and peers
  // that wiped settings always converge on the current snapshot within a
  // session — the receiver's directory upsert is last-write-wins by
  // updatedAt, so redundant re-broadcasts of unchanged content are cheap.
  getIt<StartupTasks>().track(() async {
    try {
      await syncNodeProfileBroadcaster.broadcast();
    } catch (error, stackTrace) {
      // defensive: only reachable when the probe or
      // the outbox write infrastructure itself fails.
      // coverage:ignore-start
      domainLogger.error(
        LogDomain.sync,
        error,
        stackTrace: stackTrace,
        subDomain: 'startupBroadcast',
      );
      // coverage:ignore-end
    }
  }());

  final backfillResponseHandler =
      BackfillResponseHandler(
          journalDb: journalDb,
          sequenceLogService: syncSequenceLogService,
          outboxService: outboxService,
          loggingService: domainLogger,
          vectorClockService: vectorClockService,
          domainLogger: domainLogger,
          notificationsDb: notificationsDb,
          onboardingSyncService: onboardingSyncService,
        )
        ..consumptionRepository = consumptionRepository
        ..aiConfigRepository = aiConfigRepository;

  // The embedding-vectors register (ADR 0150). The pipeline registers after
  // the sync stack and attaches itself (`_registerEmbeddingPipeline`); until
  // it does, nothing is shared and arriving versions wait.
  final embeddingVectorsSync = EmbeddingVectorsSync(
    vectorClockService: vectorClockService,
    outboxService: outboxService,
    documentsPath: documentsDirectory.path,
    domainLogger: domainLogger,
    expectsPipeline: OnDeviceEmbeddingRepository.isPlatformSupported,
    readSetting: settingsDb.itemByKey,
    writeSetting: (key, value) => settingsDb.saveSettingsItem(key, value),
  )..watchInboundQueue(core.inboundQueue.depthChanges);
  syncEventProcessor.embeddingVectors = embeddingVectorsSync;

  // Released VC reservations: when a write is rejected, its scope throws, or
  // commitWhen is false, the row is already `burnPending` and names its
  // payload. Settle it now: a payload that landed anyway is bound and resent,
  // anything else is broadcast as unresolvable=true so peers close the gap on
  // arrival instead of issuing a backfill request first. Registered here
  // because settlement fires into OutboxService, which is only now available.
  // VectorClockService awaits the handler and swallows its failures: the row
  // stays `burnPending` and periodic recovery retries it.
  //
  // [hostId] is the host captured at reservation time, not whatever
  // [VectorClockService.getHost] returns now, so a burn is never attributed
  // to a host that did not reserve the counter.
  vectorClockService.setBurnHandler((hostId, counter) async {
    final outcome = await backfillResponseHandler.settleOwnCounter(
      hostId: hostId,
      counter: counter,
    );
    domainLogger.log(
      LogDomain.sync,
      'vc.release.settled host=$hostId counter=$counter '
      'outcome=${outcome.name}',
      subDomain: 'vc.burn.broadcast',
    );
  });

  // Retry unsettled durable intents while the app stays open, including
  // reservations whose first sequence-log insert failed. The one-time audit
  // stays inside the tracked pass so shutdown also waits for its reads.
  var auditOwnReservations = true;
  late final BackfillRequestService backfillRequestService;
  final syncRecoveryService = SyncRecoveryService(
    logging: domainLogger,
    recover: () => syncCostMeter.measure(
      SyncCostSection.recoveryPass,
      () async {
        try {
          await vectorClockService.migrateUnrecordedReservations();
        } catch (error, stackTrace) {
          // A failed ledger migration must not prevent settlement of counters
          // already present in the sequence log. The next pass retries both.
          domainLogger.error(
            LogDomain.sync,
            error,
            message:
                'unrecorded reservation migration failed; recovery will retry',
            stackTrace: stackTrace,
            subDomain: 'vc.reserve.migrate',
          );
        }
        await backfillResponseHandler.settleOrphanedOwnCounters();
        await backfillRequestService.announceOwnSequenceHead();
        if (!auditOwnReservations) return;
        final hostId = await vectorClockService.getHost();
        if (hostId == null) return;
        final reservedCounters = await syncSequenceLogService
            .reservedCountersForHost(hostId: hostId);
        auditOwnReservations = false;
        if (reservedCounters.isNotEmpty) {
          domainLogger.log(
            LogDomain.sync,
            'vc.reserved.audit host=$hostId '
            'count=${reservedCounters.length} '
            'counters=$reservedCounters',
            subDomain: 'vc.reserved.audit',
          );
        }
      },
    ),
  );
  backfillRequestService = BackfillRequestService(
    costMeter: syncCostMeter,
    sequenceLogService: syncSequenceLogService,
    syncDatabase: syncDatabase,
    outboxService: outboxService,
    vectorClockService: vectorClockService,
    loggingService: domainLogger,
    documentsDirectory: documentsDirectory,
    queueCoordinator: core.queueControl,
    queue: core.inboundQueue,
    domainLogger: domainLogger,
    onboardingSyncService: onboardingSyncService,
  );
  backfillResponseHandler.onSequenceHead =
      backfillRequestService.noteSequenceHead;
  getIt<StartupTasks>().track(syncRecoveryService.start());
  syncSequenceLogService.onMissingEntriesDetected = () {
    backfillRequestService.nudge();
    // Barren-bridge recovery: when the most recent reconnect bridge
    // finished without accepting anything and a live event now reveals
    // a missing counter, run an unbounded history walk to close the
    // hole immediately instead of waiting for the normal backfill
    // cadence. No-op when no barren bridge was recorded.
    core.queueControl.maybeStartGapRecovery();
  };

  // After a bridge walk settles, re-analyse the sequence log and
  // dispatch a backfill request for anything still missing — nudges
  // during the walk are dropped by the `isBridgeInFlight` gate, so
  // this hook is how the service learns the walk finished.
  core.queueControl.onBridgeCompleted = backfillRequestService.nudge;
  onboardingSyncService.onInboundSuppressionEnded =
      backfillRequestService.nudgeAfterDrain;

  // Set-once assignment of the late-final `backfillResponseHandler`. Must
  // run before the service consumes any inbound timeline events.
  syncEventProcessor.backfillResponseHandler = backfillResponseHandler;

  // Media self-healing, both halves. The requester turns the loader's
  // "blob missing locally" signal into a broadcast request; the responder
  // answers peers' requests with the blob. Wiring the listener is what makes
  // the signal actionable — unsubscribed, a missing image or recording is
  // observed on every load and silently dropped.
  final mediaRepairService = MediaRepairService(
    outboxService: outboxService,
    vectorClockService: vectorClockService,
    loggingService: domainLogger,
    settingsDb: settingsDb,
    likelyHolder: (entryId, ownHost) =>
        syncDatabase.latestSenderOfEntry(entryId, excludingHost: ownHost),
  );
  syncEventProcessor
    ..missingMediaListener = mediaRepairService.reportMissing
    ..mediaRequestHandler = MediaRequestHandler(
      journalDb: journalDb,
      outboxService: outboxService,
      vectorClockService: vectorClockService,
      documentsDirectory: documentsDirectory,
      loggingService: domainLogger,
      // Every attachment the room delivers, with the size it declares: a
      // holder's answer that makes this device's own unnecessary. The stream
      // ends with the index at shutdown, which drops held-back answers.
      observedAttachments: attachmentIndex.attachmentsObserved,
    );

  // Deep backfill: a manual round that repairs history the sequence log
  // cannot see. Every synced type is registered here, agent records
  // included (`allDeepBackfillStores`), so neither the round nor the page's
  // record counts depend on the agent runtime having started.
  final deepBackfillService = DeepBackfillService(
    syncDatabase: syncDatabase,
    outboxService: outboxService,
    vectorClockService: vectorClockService,
    loggingService: domainLogger,
    stores: allDeepBackfillStores(
      journalDb: journalDb,
      agentDatabase: getIt<AgentDatabase>(),
      notificationsDb: notificationsDb,
      consumptionDatabase: getIt<ConsumptionDatabase>(),
      aiConfigRepository: aiConfigRepository,
      embeddingVectors: embeddingVectorsSync,
      outboxService: outboxService,
      documentsDirectory: documentsDirectory,
    ),
  );
  syncEventProcessor.deepBackfillService = deepBackfillService;
  embeddingVectorsSync.catchUpRound = () => deepBackfillService.runRound(
    only: const {SyncSequencePayloadType.embeddingVectors},
  );

  // Start the backfill request service
  backfillRequestService.start();

  getIt
    ..registerSingleton<SyncRecoveryService>(
      syncRecoveryService,
      dispose: (service) => service.dispose(),
    )
    ..registerSingleton<BackfillResponseHandler>(backfillResponseHandler)
    ..registerSingleton<EmbeddingVectorsSync>(
      embeddingVectorsSync,
      dispose: (vectors) => vectors.dispose(),
    )
    ..registerSingleton<BackfillRequestService>(
      backfillRequestService,
      dispose: (service) => service.stopAndDrain(),
    )
    ..registerSingleton<OnboardingSyncService>(onboardingSyncService)
    ..registerSingleton<DeepBackfillService>(deepBackfillService)
    ..registerSingleton<MediaRepairService>(
      mediaRepairService,
      dispose: (service) => service.dispose(),
    );

  return core.ownUserId;
}

/// The apply step; its descriptor recovery and attachment downloads are
/// answered by the sync isolate through [descriptorRecovery] and
/// [attachmentFetcher].
SyncEventProcessor _buildSyncEventProcessor({
  required DomainLogger domainLogger,
  required JournalDb journalDb,
  required NotificationsDb notificationsDb,
  required SettingsDb settingsDb,
  required VectorClockService vectorClockService,
  required SecureStorage secureStorage,
  required AiConfigRepository aiConfigRepository,
  required SavedTaskFiltersRepository savedTaskFiltersRepository,
  required SyncNodeProfileRepository syncNodeProfileRepository,
  required SyncSequenceLogService syncSequenceLogService,
  required NotificationScheduler notificationScheduler,
  required ConsumptionRepository consumptionRepository,
  required AttachmentIndex attachmentIndex,
  required SyncDescriptorRecovery descriptorRecovery,
  required SyncAttachmentFetcher attachmentFetcher,
}) {
  // SyncEventProcessor is constructed first; its `backfillResponseHandler`
  // (a `late final`) is assigned later once BackfillResponseHandler exists.
  // The chain BackfillResponseHandler → OutboxService → SyncService →
  // SyncEventProcessor prevents constructor-time injection.
  return SyncEventProcessor(
      loggingService: domainLogger,
      domainLogger: domainLogger,
      updateNotifications: getIt<UpdateNotifications>(),
      aiConfigRepository: aiConfigRepository,
      savedTaskFiltersRepository: savedTaskFiltersRepository,
      settingsDb: settingsDb,
      journalEntityLoader: SmartJournalEntityLoader(
        attachmentIndex: attachmentIndex,
        attachmentFetcher: attachmentFetcher,
        loggingService: domainLogger,
      ),
      attachmentIndex: attachmentIndex,
      sequenceLogService: syncSequenceLogService,
      journalDb: journalDb,
      vectorClockService: vectorClockService,
      notificationsDb: notificationsDb,
      notificationScheduler: notificationScheduler,
      notificationPreferenceEffects: (journalDb) =>
          NotificationPreferenceEffects(
            journalDb: journalDb,
            // ignore: unnecessary_lambdas
            notificationService: () => getIt<NotificationService>(),
            scheduler: () => notificationScheduler,
            logger: domainLogger,
          ),
      syncNodeProfileRepository: syncNodeProfileRepository,
      fts5Db: getIt<Fts5Db>(),
      descriptorRecovery: descriptorRecovery,
      attachmentFetcher: attachmentFetcher,
      gitHubAccountSink: gitHubTokenStorageForProfile(
        secureStorage,
        getIt<ProfileContext>(),
      ).applySynced,
    )
    ..consumptionRepository = consumptionRepository
    ..onJournalEntityApplied = ChecklistRepository.settlerForReceived(
      create: () =>
          ChecklistRepository(journalRepository: buildJournalRepository()),
    );
}

/// Registers the sync boundary for guest/demo worlds: an inert outbox and
/// nothing else. No Matrix client (so the device-global keychain credentials
/// are never read), no inbound queue, no backfill timers, no node-profile
/// broadcast, no VC-burn handler — the sync stack is structurally absent,
/// which is the demo-mode isolation guarantee.
void _registerInertSyncStack() {
  getIt.registerSingleton<OutboxService>(InertOutboxService());
}
