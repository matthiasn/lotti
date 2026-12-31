part of 'get_it.dart';

/// Helper function to lazily register services that might fail in sandboxed environments
/// Services are only created on first access, with safe error handling
void _registerLazyServiceSafely<T extends Object>(
  T Function() factory,
  String serviceName,
) {
  try {
    // Proactively prevent duplicate registration regardless of
    // GetIt's global allowReassignment flag, to keep semantics strict
    // and predictable across optimized test runners.
    if (getIt.isRegistered<T>()) {
      _safeLog(
        'Failed to register lazy $serviceName: already registered',
        isError: true,
      );
      return;
    }
    getIt.registerLazySingleton<T>(() {
      try {
        final instance = factory();
        _safeLog(
          'Successfully created lazy instance of $serviceName',
          isError: false,
        );
        return instance;
      } catch (e) {
        _safeLog(
          'Failed to create lazy instance of $serviceName: $e',
          isError: true,
        );
        rethrow; // Let GetIt handle the failure appropriately
      }
    });
    _safeLog('Successfully registered lazy $serviceName', isError: false);
  } catch (e) {
    _safeLog('Failed to register lazy $serviceName: $e', isError: true);
  }
}

/// Logs a service-registration outcome to the [DomainLogger].
///
/// `registerSingletons` registers the logger before its first
/// [_registerLazyServiceSafely], so it is always available here. Errors are
/// never gated on the settings domain flag; successes are.
void _safeLog(String message, {required bool isError}) {
  final domainLogger = getIt<DomainLogger>();
  if (isError) {
    domainLogger.error(LogDomain.settings, message, subDomain: 'error');
  } else {
    domainLogger.log(
      LogDomain.settings,
      message,
      subDomain: 'SERVICE_REGISTRATION',
    );
  }
}

/// Registers late-loaded, sandbox-fragile and optional services (audio
/// waveform, the label pipeline, the local embedding pipeline) plus the
/// speech dictionary migration and the one-time sequence-log backfill. Split
/// from [registerSingletons] for file size; every dependency is resolved
/// through [getIt], so no state is threaded in from the caller.
Future<void> _registerLateAndOptionalServices({
  required ProfileContext profile,
}) async {
  // Register services that might fail in sandboxed environments using lazy loading
  _registerLazyServiceSafely<AudioWaveformService>(
    AudioWaveformService.new,
    'AudioWaveformService',
  );

  // Guest worlds have no sync service registered — the sync stack is
  // structurally absent, so there is nothing to init.
  if (profile.capabilities.syncEnabled) {
    getIt<StartupTasks>().track(getIt<SyncService>().init());
  }

  getIt<StartupTasks>().track(migrateSpeechDictionary());

  // Indexes every journal change from here on and resumes a rebuild the
  // index still owes the journal; see SearchIndexService.
  getIt<StartupTasks>().track(getIt<SearchIndexService>().start());

  // Names the places of entries from before, then of every new one.
  getIt<StartupTasks>().track(getIt<PlaceNameService>().start());

  // Label validator used by the assignment processor
  _registerLazyServiceSafely<LabelValidator>(
    LabelValidator.new,
    'LabelValidator',
  );

  // Label assignment processor
  _registerLazyServiceSafely<LabelAssignmentProcessor>(
    LabelAssignmentProcessor.new,
    'LabelAssignmentProcessor',
  );

  // Embedding generation pipeline (the on-device model, local), on the
  // platforms that run the model off the UI thread. If the backend fails to
  // initialize, the pipeline is non-essential and the app should still start.
  // coverage:ignore-start
  if (OnDeviceEmbeddingRepository.isPlatformSupported) {
    await _registerEmbeddingPipeline();
  }
  // coverage:ignore-end

  // Automatically populate sequence log if empty (one-time migration).
  // Skipped in guest worlds: their sequence log stays empty because nothing
  // ever enqueues.
  if (profile.capabilities.syncEnabled) {
    getIt<StartupTasks>()
      // The counter-0 resend reads the own row the population records.
      // Reservations wait for the population: after a restore it re-records
      // the counters a reservation must not hand out again.
      ..track(
        getIt<VectorClockService>()
            .holdReservationsWhile(checkAndPopulateSequenceLog)
            .then((_) => resendOwnCounterZeroOnce())
            .then((_) => resendBurnedOwnCountersOnce()),
      )
      ..track(repairClocklessRowsOnce());
  }
}

/// The [VectorClockService] wired from the locator: the [SettingsDb] now, the
/// [SyncDatabase] and [DomainLogger] on each use, since sync and logging may
/// be registered after it (or, in a test, not at all).
VectorClockService buildVectorClockService() => VectorClockService(
  settingsDb: getIt<SettingsDb>(),
  syncDatabase: () =>
      getIt.isRegistered<SyncDatabase>() ? getIt<SyncDatabase>() : null,
  domainLogger: () =>
      getIt.isRegistered<DomainLogger>() ? getIt<DomainLogger>() : null,
);

/// Maintenance owns this profile's current index across rebuilds. The
/// integrity check covers whichever databases this build registered.
Maintenance buildMaintenance() {
  MaintainedStore? store<T extends GeneratedDatabase>(String name) =>
      getIt.isRegistered<T>() ? (name: name, database: getIt<T>()) : null;
  return Maintenance(
    journalDb: getIt<JournalDb>(),
    domainLogger: getIt<DomainLogger>(),
    editorDb: getIt.get<EditorDb>,
    syncDatabase: getIt.get<SyncDatabase>,
    fts5Db: getIt.isRegistered<Fts5Db>() ? getIt<Fts5Db>() : null,
    replaceFts5Db: () {
      getIt
        ..unregister<Fts5Db>()
        ..registerSingleton<Fts5Db>(Fts5Db());
      return getIt<Fts5Db>();
    },
    integrityStores: () => [
      ?store<JournalDb>('journal'),
      ?store<SyncDatabase>('sync'),
      ?store<AgentDatabase>('agent'),
      ?store<EditorDb>('editor'),
      ?store<Fts5Db>('search'),
    ],
    agentDatabase: () =>
        getIt.isRegistered<AgentDatabase>() ? getIt<AgentDatabase>() : null,
    editorStateService: () => getIt.isRegistered<EditorStateService>()
        ? getIt<EditorStateService>()
        : null,
  );
}

/// Some persistence services register late. Resolve them on demand, but
/// only within the service generation that built the facade. A new boot
/// creates a fresh ProfileContext even when reopening the same profile.
PersistenceServices buildPersistenceServices() {
  final generation = getIt.maybeGet<ProfileContext>();
  final logger = getIt.maybeGet<DomainLogger>();

  T resolve<T extends Object>() {
    if (!identical(generation, getIt.maybeGet<ProfileContext>())) {
      throw StateError('Persistence belongs to a previous profile generation');
    }
    return getIt<T>();
  }

  return PersistenceServices(
    journalDb: resolve<JournalDb>,
    metadataService: resolve<MetadataService>,
    vectorClockService: resolve<VectorClockService>,
    geolocationService: resolve<GeolocationService>,
    domainLogger: () => logger ?? resolve<DomainLogger>(),
    updateNotifications: resolve<UpdateNotifications>,
    outboxService: resolve<OutboxService>,
    fts5Db: resolve<Fts5Db>,
    notificationService: resolve<NotificationService>,
    configFlagEffects: resolve<ConfigFlagEffects>,
  );
}

/// The services [JournalRepository] reaches, resolved from the locator on
/// each use.
JournalRepositoryServices buildJournalRepositoryServices() =>
    JournalRepositoryServices(
      journalDb: getIt.get<JournalDb>,
      persistenceLogic: getIt.get<PersistenceLogic>,
      domainLogger: getIt.get<DomainLogger>,
      timeService: getIt.get<TimeService>,
      notificationService: getIt.get<NotificationService>,
      vectorClockService: getIt.get<VectorClockService>,
      updateNotifications: getIt.get<UpdateNotifications>,
      outboxService: getIt.get<OutboxService>,
      relationshipCascade: getIt.get<RelationshipCascadeFactory>,
    );

/// A [JournalRepository] over [buildJournalRepositoryServices], for the
/// composition root's own wiring.
JournalRepository buildJournalRepository() =>
    JournalRepository(buildJournalRepositoryServices());

/// The [PersistenceLogic] facade over [buildPersistenceServices].
PersistenceLogic buildPersistenceLogic() =>
    PersistenceLogic(services: buildPersistenceServices());

/// [LiveWorldServices] over getIt, which always holds the generation that is
/// live right now — so each read follows a profile switch.
final class GetItLiveWorldServices implements LiveWorldServices {
  const new();

  @override
  ProfileContext? get profileContext =>
      getIt.isRegistered<ProfileContext>() ? getIt<ProfileContext>() : null;

  @override
  JournalDb get journalDb => getIt<JournalDb>();

  @override
  AiConfigRepository get aiConfigs => getIt<AiConfigRepository>();

  @override
  Directory get root => getIt<Directory>();

  @override
  PersistenceLogic get persistence => getIt<PersistenceLogic>();

  @override
  Fts5Db? get fts => getIt.isRegistered<Fts5Db>() ? getIt<Fts5Db>() : null;

  @override
  DomainLogger? get domainLogger =>
      getIt.isRegistered<DomainLogger>() ? getIt<DomainLogger>() : null;
}

/// The production notification tap handler: hands the payload to the
/// registered [NotificationTapHandler].
///
/// Resolved at tap time rather than bound at construction. The notification
/// service is registered lazily and ahead of the router, and
/// `registerSingletons` rebuilds the router for every profile generation, so a
/// tap has to find the router that is live *now*. A tap with nowhere to go is
/// logged, never thrown: this runs inside the plugin's channel handler. During
/// a profile switch the locator can be empty, logger included, and such a tap
/// is dropped silently.
void routeNotificationTap(String payload) {
  if (!getIt.isRegistered<NotificationTapHandler>()) {
    if (!getIt.isRegistered<DomainLogger>()) return;
    getIt<DomainLogger>().log(
      LogDomain.notifications,
      'a notification tap arrived before the tap router was registered',
      subDomain: 'tap',
      level: InsightLevel.warn,
    );
    return;
  }
  unawaited(getIt<NotificationTapHandler>().handleTap(payload));
}

/// Connects the pipeline to sync's half of the vectors register (ADR 0150):
/// the receiver that stores what other devices share, the processor's share
/// of what this one embeds, and backfill's answers from the store. A guest
/// world has no sync stack, and its vectors stay on the device.
// coverage:ignore-start
Future<void> _attachEmbeddingVectorsSync(EmbeddingStore store) async {
  if (!getIt.isRegistered<EmbeddingVectorsSync>()) return;
  final vectorsSync = getIt<EmbeddingVectorsSync>();
  final journalDb = getIt<JournalDb>();
  final held = await HeldEmbeddingVersions.open(
    p.join(getIt<Directory>().path, 'embedding_vector_holds.json'),
  );
  final modelId = getIt<OnDeviceEmbeddingRepository>().modelId;
  await vectorsSync.attach(
    store: store,
    modelId: modelId,
    sink: EmbeddingSyncReceiver(
      store: store,
      modelId: modelId,
      journalDb: journalDb,
      held: held,
      reportContent: _agentReports,
    ),
  );
  EmbeddingProcessor.share = vectorsSync;
  getIt<BackfillResponseHandler>().embeddingVectors = vectorsSync;
}

/// Agent reports' text from the agent database, `null` while it is not open:
/// what the receiver and the reconciler hash report vectors against.
final ReportContentReader _agentReports = agentReportTextReader(
  () => getIt.isRegistered<AgentDatabase>()
      ? AgentRepository(getIt<AgentDatabase>())
      : null,
);

/// Undoes [_attachEmbeddingVectorsSync] as the store closes.
Future<void> _detachEmbeddingVectorsSync() async {
  EmbeddingProcessor.share = null;
  if (!getIt.isRegistered<EmbeddingVectorsSync>()) return;
  await getIt<EmbeddingVectorsSync>().detach();
  getIt<BackfillResponseHandler>().embeddingVectors = null;
}
// coverage:ignore-end

/// Opens the embedding store and registers the pipeline around it. A store
/// that fails to open leaves the pipeline out; the app starts without it.
// coverage:ignore-start
Future<void> _registerEmbeddingPipeline() async {
  try {
    final embeddingStore = await openShardedEmbeddingStore(
      documentsPath: getIt<Directory>().path,
    );
    getIt
      ..registerSingleton<EmbeddingStore>(
        embeddingStore,
        dispose: (store) async {
          await _detachEmbeddingVectorsSync();
          await store.close();
        },
      )
      // One instance for every caller, so the model is loaded once and its
      // download is shared application-wide.
      ..registerSingleton<OnDeviceEmbeddingRepository>(
        OnDeviceEmbeddingRepository(),
        dispose: (repo) => repo.close(),
      )
      ..registerSingleton<EmbeddingService>(
        EmbeddingService(
          embeddingStore: embeddingStore,
          embeddingRepository: getIt<OnDeviceEmbeddingRepository>(),
          journalDb: getIt<JournalDb>(),
          updateNotifications: getIt<UpdateNotifications>(),
          domainLogger: getIt<DomainLogger>(),
          reconciler: EmbeddingReconciler(
            store: embeddingStore,
            journalDb: getIt<JournalDb>(),
            modelId: getIt<OnDeviceEmbeddingRepository>().modelId,
            reportContent: _agentReports,
          ),
        ),
        dispose: (svc) async => svc.stop(),
      )
      ..registerSingleton<VectorSearchRepository>(
        VectorSearchRepository(
          embeddingStore: embeddingStore,
          embeddingRepository: getIt<OnDeviceEmbeddingRepository>(),
          journalDb: getIt<JournalDb>(),
          domainLogger: getIt<DomainLogger>(),
        ),
      );

    await _attachEmbeddingVectorsSync(embeddingStore);
    getIt<EmbeddingService>().start();
    _safeLog('Embedding pipeline initialized successfully', isError: false);
  } catch (e, stackTrace) {
    getIt<DomainLogger>().error(
      LogDomain.ai,
      e,
      stackTrace: stackTrace,
      subDomain: 'embedding_pipeline_init',
    );
  }
}
// coverage:ignore-end
