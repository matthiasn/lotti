import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' show TableUpdate;
import 'package:flutter/foundation.dart';
import 'package:lotti/classes/config.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/outbox_status.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/sync/backfill/backfill_request_service.dart';
import 'package:lotti/features/sync/backfill/backfill_response_handler.dart';
import 'package:lotti/features/sync/gateway/matrix_sync_gateway.dart';
import 'package:lotti/features/sync/isolate/isolate_apply_loop.dart';
import 'package:lotti/features/sync/isolate/isolate_attachment_access.dart';
import 'package:lotti/features/sync/isolate/isolate_sync_service.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_host.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_host_services.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_protocol.dart';
import 'package:lotti/features/sync/matrix/matrix_message_sender.dart';
import 'package:lotti/features/sync/matrix/matrix_service.dart';
import 'package:lotti/features/sync/matrix/pipeline/attachment_index.dart';
import 'package:lotti/features/sync/matrix/pipeline/attachment_ingestor.dart';
import 'package:lotti/features/sync/matrix/sent_event_registry.dart';
import 'package:lotti/features/sync/matrix/session_manager.dart';
import 'package:lotti/features/sync/matrix/sync_attachment_fetcher.dart';
import 'package:lotti/features/sync/matrix/sync_descriptor_fetcher.dart';
import 'package:lotti/features/sync/matrix/sync_descriptor_recovery.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/features/sync/matrix/sync_event_trust.dart';
import 'package:lotti/features/sync/matrix/sync_room_manager.dart';
import 'package:lotti/features/sync/outbox/outbox_service.dart';
import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/features/sync/queue/queue_pipeline_coordinator.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_log_service.dart';
import 'package:lotti/features/sync/sync_service.dart';
import 'package:lotti/features/user_activity/state/user_activity_gate.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/logic/repositories/saved_task_filters_persistence.dart';
import 'package:lotti/logic/repositories/saved_task_filters_repository.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/secure_storage.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:matrix/encryption/utils/key_verification.dart';
import 'package:uuid/uuid.dart';

import 'portless_apply_loop.dart';
import 'toxiproxy_controller.dart';

const uuid = Uuid();

/// Wait until a condition is true, with timeout
Future<void> waitUntil(
  bool Function() condition, {
  Duration timeout = const Duration(minutes: 1),
  Duration pollInterval = const Duration(milliseconds: 100),
  String? message,
}) async {
  final stopwatch = Stopwatch()..start();
  while (!condition()) {
    if (stopwatch.elapsed > timeout) {
      throw TimeoutException(
        message ?? 'Condition not met within ${timeout.inSeconds}s',
        timeout,
      );
    }
    await Future<void>.delayed(pollInterval);
  }
}

/// Wait until an async condition is true, with timeout
Future<void> waitUntilAsync(
  Future<bool> Function() condition, {
  Duration timeout = const Duration(minutes: 1),
  Duration pollInterval = const Duration(milliseconds: 100),
  String? message,
}) async {
  final stopwatch = Stopwatch()..start();
  while (!await condition()) {
    if (stopwatch.elapsed > timeout) {
      throw TimeoutException(
        message ?? 'Async condition not met within ${timeout.inSeconds}s',
        timeout,
      );
    }
    await Future<void>.delayed(pollInterval);
  }
}

/// Wait for a specified duration
Future<void> waitSeconds(int seconds) async {
  await Future<void>.delayed(Duration(seconds: seconds));
}

/// Wait for a specified duration in milliseconds
Future<void> waitMs(int ms) async {
  await Future<void>.delayed(Duration(milliseconds: ms));
}

/// Test configuration for Matrix
class TestConfig {
  const new _();

  static const testHomeServerNormal = 'http://localhost:8008';
  static const testHomeServerDegraded = 'http://localhost:18008';
  static const testPassword = '?Secret123@';

  static String get testHomeServer {
    const slowNetwork = bool.fromEnvironment('SLOW_NETWORK');
    return slowNetwork ? testHomeServerDegraded : testHomeServerNormal;
  }

  static MatrixConfig configForUser(String username) => MatrixConfig(
    homeServer: testHomeServer,
    user: username,
    password: testPassword,
  );
}

/// Create a test journal entry
JournalEntry createTestEntry({
  required String deviceName,
  required int index,
  required DateTime timestamp,
  String? id,
  String? text,
}) {
  final entryId = id ?? uuid.v1();

  return JournalEntry(
    meta: Metadata(
      id: entryId,
      createdAt: timestamp,
      dateFrom: timestamp,
      dateTo: timestamp,
      updatedAt: timestamp,
      starred: false,
      vectorClock: VectorClock({deviceName: index}),
    ),
    entryText: EntryText(
      plainText: text ?? 'Test from $deviceName #$index - $timestamp',
    ),
  );
}

/// Persists a fixture and sends it through the real outbox, including the
/// sequence binding peers need to request it after a network gap.
Future<JournalEntry> sendTestMessage({
  required SyncTestDevice device,
  required int index,
  String? text,
}) async {
  final entry = createTestEntry(
    deviceName: device.hostId,
    index: index + 1,
    timestamp: DateTime.utc(2024, 3, 15).add(Duration(seconds: index)),
    text: text,
  );
  await device.journalDb.updateJournalEntity(entry);
  await device.outbox.enqueueMessageOrThrow(
    SyncMessage.journalEntity(
      id: entry.meta.id,
      status: SyncEntryStatus.initial,
      vectorClock: entry.meta.vectorClock,
      jsonPath: relativeEntityPath(entry),
      originatingHostId: device.hostId,
    ),
  );
  // Sending must finish before the test advances to its next network phase.
  // This observer never nudges the runner or retries a failed row.
  await waitUntilAsync(() async {
    final pending = await device.syncDb.getOutboxItems(
      limit: 100,
      statuses: const [
        OutboxStatus.pending,
        OutboxStatus.sending,
        OutboxStatus.error,
      ],
    );
    if (pending.any((item) => item.status == OutboxStatus.error.index)) {
      throw StateError('Outbox failed to send fixture ${entry.meta.id}');
    }
    return pending.isEmpty;
  }, message: 'Outbox did not send fixture ${entry.meta.id}');
  return entry;
}

/// A simulated device's real transport, outbox and automatic gap recovery.
/// Database and Matrix-client lifetimes remain owned by the calling fixture.
class SyncTestDevice {
  new({
    required SyncService service,
    required MatrixOutboxService outbox,
    required BackfillRequestService backfill,
    required JournalDb journalDb,
    required SyncDatabase syncDb,
    required String hostId,
    Future<void> Function()? stopApply,
    Future<void> Function()? disposeStack,
  }) : this._(
         service,
         outbox,
         backfill,
         journalDb,
         syncDb,
         hostId,
         stopApply,
         disposeStack,
       );

  new _(
    this.service,
    this.outbox,
    this.backfill,
    this.journalDb,
    this.syncDb,
    this.hostId,
    this._stopApply,
    this._disposeStack,
  );

  /// What the app talks to: the proxy of a stack the sync isolate hosts,
  /// or — for a stack in the test's own isolate — its `MatrixService`.
  final SyncService service;
  final MatrixOutboxService outbox;
  final BackfillRequestService backfill;
  final JournalDb journalDb;
  final SyncDatabase syncDb;
  final String hostId;
  final Future<void> Function()? _stopApply;
  final Future<void> Function()? _disposeStack;

  /// The stack's service when it runs in the test's isolate, for suites that
  /// drive the SDK directly. A hosted device has none — use [service].
  MatrixService get matrixService => service as MatrixService;

  Future<void> dispose() async {
    backfill.dispose();
    try {
      await outbox.dispose();
    } finally {
      // The apply loop leases from the queue the service's coordinator
      // disposes, so it stops first.
      await _stopApply?.call();
      await service.dispose();
      await _disposeStack?.call();
    }
  }
}

/// Setup Toxiproxy for testing
Future<ToxiproxyController> setupToxiproxy() async {
  final controller = ToxiproxyController();
  await controller.setup();
  return controller;
}

/// Helper to run a block with network disconnected
Future<T> withNetworkDisconnected<T>(
  ToxiproxyController toxiproxy,
  Future<T> Function() block,
) async {
  await toxiproxy.disconnect(ToxiproxyController.dendriteProxy);
  try {
    return await block();
  } finally {
    await toxiproxy.reconnect(ToxiproxyController.dendriteProxy);
  }
}

/// Helper to run a block with degraded network
Future<T> withDegradedNetwork<T>(
  ToxiproxyController toxiproxy,
  Future<T> Function() block, {
  int latencyMs = 500,
  int? bandwidthKbps,
}) async {
  await toxiproxy.addLatency(
    ToxiproxyController.dendriteProxy,
    latencyMs: latencyMs,
  );
  if (bandwidthKbps != null) {
    await toxiproxy.limitBandwidth(
      ToxiproxyController.dendriteProxy,
      bytesPerSecond: bandwidthKbps * 1000,
    );
  }
  try {
    return await block();
  } finally {
    await toxiproxy.reset(ToxiproxyController.dendriteProxy);
  }
}

/// Log helper for tests
void testLog(String message) {
  debugPrint('[TEST] $message');
}

/// Verify environment is ready for tests
Future<bool> verifyTestEnvironment() async {
  try {
    // Check if Dendrite is reachable
    final httpClient = HttpClient();
    final request = await httpClient.getUrl(
      Uri.parse('http://localhost:8008/_matrix/client/versions'),
    );
    final response = await request.close();
    await response.drain<void>();
    httpClient.close();

    if (response.statusCode != 200) {
      debugPrint('Dendrite not responding correctly');
      return false;
    }

    // Check if Toxiproxy is reachable
    final toxiproxy = ToxiproxyController();
    await toxiproxy.getProxies();
    toxiproxy.close();

    return true;
  } catch (e) {
    debugPrint('Environment check failed: $e');
    return false;
  }
}

/// Creates a device with the production queue, outbox and backfill services.
///
/// With [hostStack] the device is the app's composition (ADR 0142): the
/// sync isolate hosts the client, admission, ingestion and the sender, this
/// side keeps the apply loop, the outbox and backfill, and [gateway] is not
/// needed. The worker opens its own connection to `sync.sqlite` in
/// [documentsDirectory], so [syncDb] must be that file.
///
/// Without it the same split runs in the test's own isolate, for suites
/// that drive the SDK client over [gateway] directly: the producer-only
/// stack the worker composes (`SyncIsolateStack`), drained by a
/// [PortlessApplyLoop]. The caller owns and closes the supplied databases
/// after disposing the device. Both the loader and the ingestor resolve
/// attachments in the supplied device directory.
Future<SyncTestDevice> createSyncTestDevice({
  required MatrixConfig config,
  required MatrixSyncGateway? gateway,
  required DomainLogger loggingService,
  required JournalDb journalDb,
  required SettingsDb settingsDb,
  required SecureStorage secureStorage,
  required String deviceName,
  required UserActivityService activityService,
  required Directory documentsDirectory,
  required UpdateNotifications updateNotifications,
  required AiConfigRepository aiConfigRepository,
  required SentEventRegistry sentEventRegistry,
  required SyncDatabase syncDb,
  required VectorClockService vectorClockService,
  bool collectSyncMetrics = true,
  AttachmentIndex? attachmentIndex,
  bool hostStack = false,
}) async {
  if (hostStack) {
    return _createHostedSyncTestDevice(
      config: config,
      loggingService: loggingService,
      journalDb: journalDb,
      settingsDb: settingsDb,
      secureStorage: secureStorage,
      deviceName: deviceName,
      activityService: activityService,
      documentsDirectory: documentsDirectory,
      updateNotifications: updateNotifications,
      aiConfigRepository: aiConfigRepository,
      syncDb: syncDb,
      vectorClockService: vectorClockService,
      collectSyncMetrics: collectSyncMetrics,
      attachmentIndex: attachmentIndex,
    );
  }
  final matrixGateway =
      gateway ?? (throw ArgumentError('an in-process device needs a gateway'));
  final activityGate = UserActivityGate(
    activityService: activityService,
  );
  final messageSender = MatrixMessageSender(
    loggingService: loggingService,
    journalDb: journalDb,
    documentsDirectory: documentsDirectory,
    sentEventRegistry: sentEventRegistry,
    vectorClockService: vectorClockService,
  );

  // Share a single AttachmentIndex between MatrixService and the
  // queue coordinator so `pathRecorded` signals land on the same
  // subscription the coordinator listens to. Without a shared
  // instance, resurrection never fires in integration tests.
  final sharedAttachmentIndex =
      attachmentIndex ?? AttachmentIndex(logging: loggingService);
  // A dedicated ingestor for the queue pipeline so the integration
  // tests exercise the same attachment-processing hook production
  // runs on-device. `documentsDirectory` is the per-device scratch
  // dir provided by the caller; the ingestor downloads descriptors
  // into it before the companion sync events apply.
  final queueAttachmentIngestor = AttachmentIngestor(
    documentsDirectory: documentsDirectory,
    verboseLogging: false,
  );

  final sequenceLogService = SyncSequenceLogService(
    syncDatabase: syncDb,
    vectorClockService: vectorClockService,
    loggingService: loggingService,
  );
  // The real policy: these suites run SAS verification, so sync between
  // the verified devices exercises the inbound trust gate end to end.
  final syncEventTrust = SyncEventTrust(
    syncDb: syncDb,
    logging: loggingService,
  );
  final descriptorFetcher = MatrixDescriptorFetcher.forClient(
    matrixGateway.client,
  );
  final attachmentFetcher = MatrixAttachmentFetcher(events: descriptorFetcher);
  final eventProcessor = SyncEventProcessor(
    loggingService: loggingService,
    updateNotifications: updateNotifications,
    aiConfigRepository: aiConfigRepository,
    settingsDb: settingsDb,
    journalEntityLoader: SmartJournalEntityLoader(
      attachmentIndex: sharedAttachmentIndex,
      attachmentFetcher: attachmentFetcher,
      loggingService: loggingService,
      documentsDirectory: documentsDirectory,
    ),
    documentsDirectory: documentsDirectory,
    attachmentIndex: sharedAttachmentIndex,
    sequenceLogService: sequenceLogService,
    journalDb: journalDb,
    vectorClockService: vectorClockService,
    descriptorRecovery: TrustedDescriptorRecovery(
      fetcher: descriptorFetcher,
      trust: syncEventTrust,
      logging: loggingService,
    ),
    attachmentFetcher: attachmentFetcher,
    savedTaskFiltersRepository: SavedTaskFiltersRepository(
      SavedTaskFiltersPersistence(settingsDb, domainLogger: loggingService),
      updateNotifications,
    ),
  );

  final roomManager = SyncRoomManager(
    gateway: matrixGateway,
    settingsDb: settingsDb,
    loggingService: loggingService,
  );
  final sessionManager =
      MatrixSessionManager(
          gateway: matrixGateway,
          roomManager: roomManager,
          loggingService: loggingService,
        )
        ..matrixConfig = config
        ..deviceDisplayName = deviceName;
  final queueCoordinator = QueuePipelineCoordinator(
    syncDb: syncDb,
    settingsDb: settingsDb,
    sessionManager: sessionManager,
    roomManager: roomManager,
    logging: loggingService,
    syncEventTrust: syncEventTrust,
    attachmentIndex: sharedAttachmentIndex,
    attachmentIngestor: queueAttachmentIngestor,
  );

  final matrixService = MatrixService(
    gateway: matrixGateway,
    loggingService: loggingService,
    messageSender: messageSender,
    settingsDb: settingsDb,
    collectSyncMetrics: collectSyncMetrics,
    roomManager: roomManager,
    sessionManager: sessionManager,
    queueCoordinator: queueCoordinator,
    connectivityStream: const Stream<List<ConnectivityResult>>.empty(),
  );
  eventProcessor.applyObserver = matrixService.reportApplyDiagnostics;
  final applyLoop = PortlessApplyLoop(
    coordinator: queueCoordinator,
    processor: eventProcessor,
    journalDb: journalDb,
    sequenceLogService: sequenceLogService,
    logging: loggingService,
    updateNotifications: updateNotifications,
    activityGate: activityGate,
  );
  await applyLoop.start();
  await journalDb.upsertConfigFlag(
    const ConfigFlag(
      name: enableMatrixFlag,
      description: 'Enable Matrix Sync',
      status: true,
    ),
  );
  final outbox = MatrixOutboxService(
    syncDatabase: syncDb,
    loggingService: loggingService,
    vectorClockService: vectorClockService,
    journalDb: journalDb,
    documentsDirectory: documentsDirectory,
    userActivityService: activityService,
    matrixService: matrixService,
    connectivityStream: const Stream<List<ConnectivityResult>>.empty(),
    sequenceLogService: sequenceLogService,
    domainLogger: loggingService,
  );
  final backfill = BackfillRequestService(
    sequenceLogService: sequenceLogService,
    syncDatabase: syncDb,
    outboxService: outbox,
    vectorClockService: vectorClockService,
    loggingService: loggingService,
    documentsDirectory: documentsDirectory,
    queueCoordinator: queueCoordinator,
    queue: queueCoordinator.queue,
    domainLogger: loggingService,
  );
  // Keep this wiring aligned with get_it_sync.dart: organic sequence gaps,
  // bridge completion and queue drain must wake the same recovery services.
  sequenceLogService.onMissingEntriesDetected = () {
    backfill.nudge();
    queueCoordinator.maybeStartGapRecovery();
  };
  queueCoordinator.onBridgeCompleted = backfill.nudge;
  eventProcessor.backfillResponseHandler = BackfillResponseHandler(
    journalDb: journalDb,
    sequenceLogService: sequenceLogService,
    outboxService: outbox,
    loggingService: loggingService,
    vectorClockService: vectorClockService,
    domainLogger: loggingService,
  );
  backfill.start();
  return SyncTestDevice(
    service: matrixService,
    outbox: outbox,
    backfill: backfill,
    journalDb: journalDb,
    syncDb: syncDb,
    hostId: (await vectorClockService.getHost())!,
    stopApply: () async {
      await applyLoop.stop();
      await activityGate.dispose();
    },
  );
}

/// [createSyncTestDevice] with the Matrix stack in the sync isolate: the
/// UI-isolate half of `lib/get_it_sync_isolate.dart`, over the test's
/// databases. The worker is spawned with the credentials and the display
/// name in its boot config and answers its settings, journal and host-id
/// reads from this side's databases through the host services.
Future<SyncTestDevice> _createHostedSyncTestDevice({
  required MatrixConfig config,
  required DomainLogger loggingService,
  required JournalDb journalDb,
  required SettingsDb settingsDb,
  required SecureStorage secureStorage,
  required String deviceName,
  required UserActivityService activityService,
  required Directory documentsDirectory,
  required UpdateNotifications updateNotifications,
  required AiConfigRepository aiConfigRepository,
  required SyncDatabase syncDb,
  required VectorClockService vectorClockService,
  required bool collectSyncMetrics,
  required AttachmentIndex? attachmentIndex,
}) async {
  // As `registerSyncIsolate` does before it starts the worker: this
  // connection creates the schema of the device's new `sync.sqlite` first.
  // Opening is lazy, so without the probe the worker's connection and this
  // one both find an empty file and both create it — one of them then fails
  // with "index already exists" or "database is locked".
  await syncDb.customSelect('SELECT 1').get();
  final activityGate = UserActivityGate(activityService: activityService);
  final host = SyncIsolateHost(
    logger: loggingService,
    services: DatabaseSyncIsolateHostServices(
      settings: settingsDb,
      journal: journalDb,
      vectorClock: vectorClockService,
      localVcDominance: (_, _) async => false,
    ),
    config: SyncIsolateConfig(
      documentsPath: documentsDirectory.path,
      temporaryPath: documentsDirectory.path,
      hostMatrixStack: true,
      matrixConfig: config,
      deviceDisplayName: deviceName,
      collectSyncMetrics: collectSyncMetrics,
    ),
  );
  // What the worker writes reaches this connection's streams only through
  // the tables it reports, as the startup wiring does.
  host.tablesChanged.listen(
    (tables) => syncDb.notifyUpdates({
      for (final table in tables) TableUpdate(table),
    }),
  );
  host.start();

  final mirror = attachmentIndex ?? AttachmentIndex(logging: loggingService);
  final inboundQueue = InboundQueue(
    db: syncDb,
    logging: loggingService,
    trust: SyncEventTrust(syncDb: syncDb, logging: loggingService),
  );
  final service = IsolateSyncService(
    host: host,
    secureStorage: secureStorage,
    inboundQueue: inboundQueue,
    attachmentIndex: mirror,
    logger: loggingService,
    connectivityStream: const Stream<List<ConnectivityResult>>.empty(),
  );
  // The proxy's own copy of the credentials, so `init` configures the
  // worker with them instead of reading an empty keychain.
  await service.setConfig(config);

  final sequenceLogService = SyncSequenceLogService(
    syncDatabase: syncDb,
    vectorClockService: vectorClockService,
    loggingService: loggingService,
  );
  final attachmentFetcher = IsolateAttachmentFetcher(service);
  final eventProcessor = SyncEventProcessor(
    loggingService: loggingService,
    updateNotifications: updateNotifications,
    aiConfigRepository: aiConfigRepository,
    settingsDb: settingsDb,
    journalEntityLoader: SmartJournalEntityLoader(
      attachmentIndex: mirror,
      attachmentFetcher: attachmentFetcher,
      loggingService: loggingService,
      documentsDirectory: documentsDirectory,
    ),
    documentsDirectory: documentsDirectory,
    attachmentIndex: mirror,
    sequenceLogService: sequenceLogService,
    journalDb: journalDb,
    vectorClockService: vectorClockService,
    descriptorRecovery: IsolateDescriptorRecovery(service),
    attachmentFetcher: attachmentFetcher,
    savedTaskFiltersRepository: SavedTaskFiltersRepository(
      SavedTaskFiltersPersistence(settingsDb, domainLogger: loggingService),
      updateNotifications,
    ),
  )..applyObserver = service.reportApplyDiagnostics;
  final applyLoop = IsolateApplyLoop(
    host: host,
    queue: inboundQueue,
    processor: eventProcessor,
    journalDb: journalDb,
    sequenceLogService: sequenceLogService,
    logging: loggingService,
    service: service,
    updateNotifications: updateNotifications,
    activityGate: activityGate,
  );
  await applyLoop.start();

  await journalDb.upsertConfigFlag(
    const ConfigFlag(
      name: enableMatrixFlag,
      description: 'Enable Matrix Sync',
      status: true,
    ),
  );
  final outbox = MatrixOutboxService(
    syncDatabase: syncDb,
    loggingService: loggingService,
    vectorClockService: vectorClockService,
    journalDb: journalDb,
    documentsDirectory: documentsDirectory,
    userActivityService: activityService,
    matrixService: service,
    connectivityStream: const Stream<List<ConnectivityResult>>.empty(),
    sequenceLogService: sequenceLogService,
    domainLogger: loggingService,
  );
  final backfill = BackfillRequestService(
    sequenceLogService: sequenceLogService,
    syncDatabase: syncDb,
    outboxService: outbox,
    vectorClockService: vectorClockService,
    loggingService: loggingService,
    documentsDirectory: documentsDirectory,
    queueCoordinator: service.queueControl,
    queue: inboundQueue,
    domainLogger: loggingService,
  );
  // The same recovery wiring as the in-process device, over the proxy's
  // queue control.
  sequenceLogService.onMissingEntriesDetected = () {
    backfill.nudge();
    service.queueControl.maybeStartGapRecovery();
  };
  service.queueControl.onBridgeCompleted = backfill.nudge;
  eventProcessor.backfillResponseHandler = BackfillResponseHandler(
    journalDb: journalDb,
    sequenceLogService: sequenceLogService,
    outboxService: outbox,
    loggingService: loggingService,
    vectorClockService: vectorClockService,
    domainLogger: loggingService,
  );
  backfill.start();
  return SyncTestDevice(
    service: service,
    outbox: outbox,
    backfill: backfill,
    journalDb: journalDb,
    syncDb: syncDb,
    hostId: (await vectorClockService.getHost())!,
    disposeStack: () async {
      await applyLoop.dispose();
      await inboundQueue.dispose();
      await host.dispose();
      await activityGate.dispose();
    },
  );
}

/// Extract emoji string from key verification emojis
String extractEmojiString(Iterable<KeyVerificationEmoji>? emojis) {
  final buffer = StringBuffer();
  if (emojis != null) {
    for (final emoji in emojis) {
      buffer.write(' ${emoji.emoji}  ');
    }
  }
  return buffer.toString();
}
