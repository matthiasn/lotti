import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/sync/isolate/isolate_apply_loop.dart';
import 'package:lotti/features/sync/isolate/isolate_attachment_access.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_host.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_protocol.dart';
import 'package:lotti/features/sync/matrix/consts.dart';
import 'package:lotti/features/sync/matrix/pipeline/attachment_index.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_log_service.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../queue/test_utils.dart';

/// The UI isolate's apply loop when the worker hosts the stack: it starts and
/// stops the inbound worker, and relays journal changes to the worker once
/// per burst.
void main() {
  late MockSyncIsolateHost host;
  late MockInboundQueue queue;
  late MockSyncEventProcessor processor;
  late MockJournalDb journalDb;
  late MockSyncSequenceLogService sequenceLog;
  late MockDomainLogger logging;
  late MockIsolateSyncService service;
  late MockUpdateNotifications notifications;
  late MockInboundWorker worker;
  late StreamController<Set<String>> updates;

  setUp(() {
    host = MockSyncIsolateHost();
    queue = MockInboundQueue();
    processor = MockSyncEventProcessor();
    journalDb = MockJournalDb();
    sequenceLog = MockSyncSequenceLogService();
    logging = MockDomainLogger();
    service = MockIsolateSyncService();
    notifications = MockUpdateNotifications();
    worker = MockInboundWorker();
    updates = StreamController<Set<String>>.broadcast(sync: true);
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    when(
      () => host.tablesChanged,
    ).thenAnswer((_) => const Stream<List<String>>.empty());
    when(() => worker.start()).thenAnswer((_) async {});
    when(() => worker.stop()).thenAnswer((_) async {});
    when(() => service.journalChanged()).thenAnswer((_) async {});
  });

  tearDown(() => updates.close());

  IsolateApplyLoop build({bool realWorker = false}) => IsolateApplyLoop(
    host: host,
    queue: queue,
    processor: processor,
    journalDb: journalDb,
    sequenceLogService: sequenceLog,
    logging: logging,
    service: service,
    updateNotifications: notifications,
    workerOverride: realWorker ? null : worker,
  );

  test('start runs the worker; starting again does not resubscribe', () {
    fakeAsync((async) {
      final loop = build()..start();
      async.flushMicrotasks();
      loop.start();
      async.flushMicrotasks();

      updates.add({'journal'});
      async.elapse(IsolateApplyLoop.journalChangedDebounce);

      verify(() => worker.start()).called(2);
      verify(() => service.journalChanged()).called(1);
      expect(updates.hasListener, isTrue);
    });
  });

  test('a burst of journal notifications is one nudge, after the debounce', () {
    fakeAsync((async) {
      build().start();
      async.flushMicrotasks();

      updates
        ..add({'journal'})
        ..add({'journal'});
      async.elapse(const Duration(milliseconds: 400));
      verifyNever(() => service.journalChanged());

      updates.add({'tasks'});
      async.elapse(const Duration(milliseconds: 400));
      verifyNever(() => service.journalChanged());

      async.elapse(const Duration(milliseconds: 100));
      verify(() => service.journalChanged()).called(1);

      updates.add({'journal'});
      async.elapse(IsolateApplyLoop.journalChangedDebounce);
      verify(() => service.journalChanged()).called(1);
    });
  });

  test('dispose drops a pending nudge and stops listening', () {
    fakeAsync((async) {
      final loop = build()..start();
      async.flushMicrotasks();
      updates.add({'journal'});

      // Not awaited: the timer and the subscription go synchronously, and the
      // worker's stop is proven below under real time.
      unawaited(loop.dispose());
      async.elapse(const Duration(seconds: 2));

      verifyNever(() => service.journalChanged());
      expect(updates.hasListener, isFalse);
    });
  });

  test('dispose stops the worker', () async {
    final loop = build();
    await loop.start();

    await loop.dispose();

    verify(() => worker.stop()).called(1);
  });

  // The production worker in its own isolate owns the shared sync.sqlite
  // and leases and settles; this isolate applies with the real processor
  // into a real journal — the receive path as it runs with the flag on.
  group('end to end, the production worker leasing to a real processor', () {
    const roomId = '!room:example.org';
    late Directory tempDir;
    late SyncDatabase syncDb;
    late InboundQueue localQueue;
    late SyncIsolateHost realHost;
    late JournalDb journal;
    late IsolateApplyLoop loop;
    var eventCounter = 0;

    setUp(() async {
      when(
        () => logging.log(
          any(),
          any(),
          subDomain: any(named: 'subDomain'),
          level: any(named: 'level'),
        ),
      ).thenReturn(null);
      when(
        () => logging.error(
          any(),
          any<Object>(),
          stackTrace: any(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
          message: any(named: 'message'),
        ),
      ).thenReturn(null);
      tempDir = await Directory.systemTemp.createTemp('isolate_apply_loop');
      addTearDown(() => tempDir.delete(recursive: true));
      syncDb = SyncDatabase(
        background: false,
        documentsDirectoryProvider: () async => tempDir,
        tempDirectoryProvider: () async => tempDir,
      );
      addTearDown(syncDb.close);
      localQueue = InboundQueue(
        trust: AdmittingSyncEventTrust(),
        db: syncDb,
        logging: logging,
      );
      addTearDown(localQueue.dispose);
      realHost = SyncIsolateHost(
        logger: logging,
        config: SyncIsolateConfig(
          documentsPath: tempDir.path,
          temporaryPath: tempDir.path,
        ),
      );
      addTearDown(realHost.dispose);
      final running = realHost.states.firstWhere(
        (state) => state == SyncIsolateState.running,
      );
      realHost.start();
      await running;

      journal = JournalDb(inMemoryDatabase: true);
      addTearDown(journal.close);
      final settings = MockSettingsDb();
      when(
        () => settings.saveSettingsItem(any(), any()),
      ).thenAnswer((_) async => 1);
      final processor = SyncEventProcessor(
        loggingService: logging,
        updateNotifications: notifications,
        aiConfigRepository: MockAiConfigRepository(),
        savedTaskFiltersRepository: MockSavedTaskFiltersRepository(),
        settingsDb: settings,
        journalEntityLoader: SmartJournalEntityLoader(
          attachmentIndex: AttachmentIndex(verboseLogging: false),
          attachmentFetcher: IsolateAttachmentFetcher(service),
          loggingService: logging,
          documentsDirectory: tempDir,
        ),
        documentsDirectory: tempDir,
      );
      loop = IsolateApplyLoop(
        host: realHost,
        queue: localQueue,
        processor: processor,
        journalDb: journal,
        sequenceLogService: SyncSequenceLogService(
          syncDatabase: syncDb,
          vectorClockService: MockVectorClockService(),
          loggingService: logging,
        ),
        logging: logging,
        service: service,
        updateNotifications: notifications,
      );
      addTearDown(loop.dispose);
    });

    Future<void> receive(SyncMessage message) {
      final event = buildSyncEvent(
        eventId: '\$e2e-${eventCounter++}',
        roomId: roomId,
        originTsMs: eventCounter,
        content: {
          'msgtype': syncMessageType,
          'body': base64.encode(utf8.encode(jsonEncode(message.toJson()))),
        },
      );
      // The stored row is what the apply side decodes, sender and all.
      final stored = event.toJson();
      when(event.toJson).thenReturn({...stored, 'sender': '@peer:example.org'});
      return localQueue.enqueueLive(event);
    }

    /// Completes once this isolate's own connection reads [settled] from the
    /// queue — the worker's settlements reach it as depth signals.
    Future<QueueStats> settles(bool Function(QueueStats stats) settled) async {
      final done = Completer<QueueStats>();
      Future<void> check() async {
        final stats = await localQueue.stats();
        if (settled(stats) && !done.isCompleted) done.complete(stats);
      }

      final subscription = localQueue.depthChanges.listen((_) => check());
      try {
        await check();
        return await done.future.timeout(const Duration(seconds: 30));
      } finally {
        await subscription.cancel();
      }
    }

    SyncMessage entryMessage(JournalEntity entity) => SyncMessage.journalEntity(
      id: entity.meta.id,
      jsonPath: relativeEntityPath(entity),
      vectorClock: entity.meta.vectorClock,
      status: SyncEntryStatus.update,
    );

    test('a received link is leased, applied into the journal and settled '
        'applied', () async {
      final link = EntryLink.basic(
        id: 'link-e2e',
        fromId: 'from-e2e',
        toId: 'to-e2e',
        createdAt: DateTime(2024, 3, 15),
        updatedAt: DateTime(2024, 3, 15),
        vectorClock: const VectorClock({'peer': 1}),
      );

      await receive(
        SyncMessage.entryLink(entryLink: link, status: SyncEntryStatus.update),
      );
      await loop.start();
      final stats = await settles((stats) => stats.applied == 1);

      expect(stats.total, 0);
      expect(await journal.entryLinkById('link-e2e'), link);
    });

    test(
      'a received entry whose file is here is applied into the journal',
      () async {
        final entity = testTextEntry;
        final file = File('${tempDir.path}${relativeEntityPath(entity)}');
        await file.create(recursive: true);
        await file.writeAsString(jsonEncode(entity.toJson()));

        await receive(entryMessage(entity));
        await loop.start();
        await settles((stats) => stats.applied == 1);

        final stored = await journal.journalEntityById(entity.meta.id);
        expect(stored?.meta.vectorClock, entity.meta.vectorClock);
        expect(stored?.entryText?.plainText, entity.entryText?.plainText);
      },
    );

    test('a received entry whose file has not arrived is kept for a retry, '
        'not applied and not dropped', () async {
      await receive(entryMessage(testTextEntry));
      await loop.start();
      final stats = await settles((stats) => stats.retrying == 1);

      expect(stats.applied, 0);
      expect(stats.abandoned, 0);
      expect(await journal.journalEntityById(testTextEntry.meta.id), isNull);
    });
  });
}
