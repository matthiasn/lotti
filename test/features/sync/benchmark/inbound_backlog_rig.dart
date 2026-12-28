import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/sync/isolate/isolate_inbound_queue_gateway.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_host.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_protocol.dart';
import 'package:lotti/features/sync/matrix/pipeline/attachment_descriptor.dart';
import 'package:lotti/features/sync/matrix/pipeline/attachment_index.dart';
import 'package:lotti/features/sync/matrix/sync_attachment_fetcher.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/features/sync/queue/inbound_queue_gateway.dart';
import 'package:lotti/features/sync/queue/inbound_worker.dart';
import 'package:lotti/features/sync/queue/queue_apply_adapter.dart';
import 'package:lotti/features/sync/sequence/purged_entry_guard.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_log_service.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/logging_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import 'inbound_backlog_corpus.dart';

/// What one drain of a backlog took: wall time from starting the worker to
/// the acknowledgement of the last row, and where it went.
class BacklogRun {
  final wall = Stopwatch();
  final lease = Stopwatch();
  final prepare = Stopwatch();
  final apply = Stopwatch();
  final settle = Stopwatch();
  int leases = 0;
  int settles = 0;
  int downloads = 0;
  int peakDownloads = 0;

  /// How long one `apply`-to-`settle` cycle kept the UI isolate from serving
  /// a zero-delay timer, at worst.
  Duration longestStall = Duration.zero;

  Map<String, num> toJson() => {
    'wallMs': wall.elapsedMilliseconds,
    'leaseMs': lease.elapsedMilliseconds,
    'prepareMs': prepare.elapsedMilliseconds,
    'applyMs': apply.elapsedMilliseconds,
    'settleMs': settle.elapsedMilliseconds,
    'leases': leases,
    'settles': settles,
    'downloads': downloads,
    'peakDownloads': peakDownloads,
    'longestStallMs': longestStall.inMilliseconds,
  };
}

/// Serves the corpus's attachments after a fixed latency, standing in for the sync
/// isolate's HTTP download and decryption.
class _CorpusFetcher implements SyncAttachmentFetcher {
  new(this._attachments, this.latency, this._run);

  final Map<String, Uint8List> _attachments;
  final Duration latency;
  final BacklogRun _run;
  int _inFlight = 0;

  @override
  Future<Uint8List> download(
    AttachmentDescriptor descriptor, {
    String? pathForError,
  }) async {
    _run
      ..downloads += 1
      ..peakDownloads = max(_run.peakDownloads, ++_inFlight);
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    _inFlight--;
    return _attachments[descriptor.eventId]!;
  }

  @override
  Future<Uri?> purgeCached(AttachmentDescriptor descriptor) async => null;
}

/// Times the worker's round trips and completes [drained] once every row
/// is acknowledged as applied.
class _MeasuringGateway implements InboundQueueGateway {
  new(this._inner, this._run, this._total);

  final InboundQueueGateway _inner;
  final BacklogRun _run;
  final int _total;
  int _applied = 0;
  final drained = Completer<void>();

  @override
  Future<List<InboundQueueEntry>> lease({required int maxBatch}) async {
    _run.lease.start();
    final batch = await _inner.lease(maxBatch: maxBatch);
    _run.lease.stop();
    if (batch.isNotEmpty) _run.leases++;
    return batch;
  }

  @override
  Future<int> settle(List<InboundEntryOutcome> outcomes) async {
    _run.settle.start();
    final applied = await _inner.settle(outcomes);
    _run
      ..settle.stop()
      ..settles += 1;
    _applied += applied;
    if (_applied >= _total && !drained.isCompleted) {
      _run.wall.stop();
      drained.complete();
    }
    return applied;
  }

  @override
  Future<int?> earliestReadyAt() => _inner.earliestReadyAt();

  @override
  Stream<void> get changes => _inner.changes;
}

/// The receive side as the app composes it (`get_it_sync_isolate.dart`),
/// without a Matrix client: file-backed databases in [directory] behind their
/// production connections, the real sync isolate owning the queue, and the
/// real apply path on this isolate. Attachment bytes come from the corpus.
class InboundBacklogRig {
  new _(this.directory, this.syncDb, this.journalDb, this.agentDb);

  factory open(Directory directory) {
    Future<Directory> dir() async => directory;
    return InboundBacklogRig._(
      directory,
      SyncDatabase(documentsDirectoryProvider: dir, tempDirectoryProvider: dir),
      JournalDb(documentsDirectoryProvider: dir, tempDirectoryProvider: dir),
      AgentDatabase(
        documentsDirectoryProvider: dir,
        tempDirectoryProvider: dir,
      ),
    );
  }

  final Directory directory;
  final SyncDatabase syncDb;
  final JournalDb journalDb;
  final AgentDatabase agentDb;

  Future<void> close() async {
    await syncDb.close();
    await journalDb.close();
    await agentDb.close();
  }

  /// Drains [corpus] and returns what it took. With [interceptor], the
  /// statements [instrument] runs go through it.
  Future<BacklogRun> drain(
    InboundBacklogCorpus corpus, {
    Duration downloadLatency = Duration.zero,
    GeneratedDatabase? instrument,
    QueryInterceptor? interceptor,
  }) async {
    final run = BacklogRun();
    final logger = DomainLogger(loggingService: LoggingService());
    Future<Directory> dir() async => directory;
    final settingsDb = SettingsDb(
      documentsDirectoryProvider: dir,
      tempDirectoryProvider: dir,
    );
    final vectorClocks = MockVectorClockService();
    when(vectorClocks.getHost).thenAnswer((_) async => receiverHost);
    final notifications = UpdateNotifications();
    final index = AttachmentIndex(logging: logger, verboseLogging: false);
    corpus.descriptors.forEach(index.recordDescriptor);
    final fetcher = _CorpusFetcher(corpus.attachments, downloadLatency, run);
    final sequence = SyncSequenceLogService(
      syncDatabase: syncDb,
      vectorClockService: vectorClocks,
      loggingService: logger,
    );
    final queue = InboundQueue(
      db: syncDb,
      logging: logger,
      trust: AdmittingSyncEventTrust(),
    );
    final processor =
        SyncEventProcessor(
            loggingService: logger,
            updateNotifications: notifications,
            aiConfigRepository: MockAiConfigRepository(),
            savedTaskFiltersRepository: MockSavedTaskFiltersRepository(),
            settingsDb: settingsDb,
            journalEntityLoader: SmartJournalEntityLoader(
              attachmentIndex: index,
              attachmentFetcher: fetcher,
              loggingService: logger,
              documentsDirectory: directory,
            ),
            attachmentIndex: index,
            sequenceLogService: sequence,
            journalDb: journalDb,
            vectorClockService: vectorClocks,
            attachmentFetcher: fetcher,
          )
          ..agentRepository = AgentRepository(agentDb)
          ..purgedEntryGuard = PurgedEntryGuard(
            syncDatabase: syncDb,
            documentsDirectory: directory,
          );
    final adapter = QueueApplyAdapter(
      processor: processor,
      journalDb: journalDb,
      logging: logger,
      hasOlderActiveEntry: queue.hasOlderActiveEntry,
    );

    // Open every connection first: opening is not part of a drain.
    await syncDb.customSelect('SELECT 1').get();
    await journalDb.customSelect('SELECT 1').get();
    await agentDb.customSelect('SELECT 1').get();
    final host = SyncIsolateHost(
      logger: logger,
      config: SyncIsolateConfig(
        documentsPath: directory.path,
        temporaryPath: directory.path,
      ),
    );
    final running = host.states.firstWhere(
      (s) => s == SyncIsolateState.running,
    );
    host.start();
    await running;
    await host.lease(maxBatch: 0);

    final gateway = _MeasuringGateway(
      IsolateInboundQueueGateway(host: host, localQueue: queue),
      run,
      corpus.events.length,
    );
    final apply = adapter.bind();
    final prepareBatch = adapter.bindPrepareBatch();
    final worker = InboundWorker(
      sequenceLogService: sequence,
      logging: logger,
      gateway: gateway,
      prepareBatch: (batch) async {
        run.prepare.start();
        await prepareBatch(batch);
        run.prepare.stop();
      },
      apply: (entry) async {
        run.apply.start();
        final outcome = await apply(entry);
        run.apply.stop();
        return outcome;
      },
    );

    final sinceTick = Stopwatch()..start();
    final ticker = Timer.periodic(const Duration(milliseconds: 4), (_) {
      if (sinceTick.elapsed > run.longestStall) {
        run.longestStall = sinceTick.elapsed;
      }
      sinceTick.reset();
    });
    Future<void> drain() async {
      run.wall.start();
      await worker.start();
      await gateway.drained.future.timeout(
        const Duration(minutes: 2),
        onTimeout: () async => throw StateError(
          'backlog did not drain: ${await _queueSummary()}',
        ),
      );
      await worker.stop();
    }

    if (instrument != null && interceptor != null) {
      await instrument.runWithInterceptor(drain, interceptor: interceptor);
    } else {
      await drain();
    }
    ticker.cancel();

    await host.dispose();
    await queue.dispose();
    await index.dispose();
    await notifications.dispose();
    await settingsDb.close();
    return run;
  }

  Future<List<Map<String, Object?>>> _queueSummary() async => [
    for (final row
        in await syncDb
            .customSelect(
              'SELECT status, last_error_reason AS reason, count(*) AS n '
              'FROM inbound_event_queue GROUP BY 1, 2',
            )
            .get())
      row.data,
  ];

  /// A digest of everything the drain is meant to leave behind, free of
  /// local wall-clock columns: two drains converge when it is equal.
  Future<String> stateDigest() async {
    final digest = StringBuffer();
    Future<void> add(GeneratedDatabase db, String sql) async {
      for (final row in await db.customSelect(sql).get()) {
        digest.writeln(jsonEncode(row.data));
      }
    }

    await add(journalDb, 'SELECT id, serialized FROM journal ORDER BY id');
    await add(
      journalDb,
      'SELECT id, serialized FROM linked_entries ORDER BY id',
    );
    await add(
      agentDb,
      'SELECT id, serialized FROM agent_entities ORDER BY id',
    );
    await add(agentDb, 'SELECT id, serialized FROM agent_links ORDER BY id');
    await add(
      syncDb,
      'SELECT host_id, counter, entry_id, payload_type, status '
      'FROM sync_sequence_log ORDER BY host_id, counter',
    );
    await add(
      syncDb,
      'SELECT host_id, last_counter FROM sync_sequence_watermarks '
      'ORDER BY host_id',
    );
    await add(
      syncDb,
      'SELECT event_id, status, attempts FROM inbound_event_queue '
      'ORDER BY event_id',
    );
    await add(
      syncDb,
      'SELECT room_id, last_applied_event_id, last_applied_ts, '
      'last_applied_commit_seq FROM queue_markers',
    );
    return sha256.convert(utf8.encode(digest.toString())).toString();
  }
}
