import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync/sync_node_profile.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/sync/matrix/consts.dart';
import 'package:lotti/features/sync/matrix/pipeline/attachment_index.dart';
import 'package:lotti/features/sync/matrix/sync_attachment_fetcher.dart';
import 'package:lotti/features/sync/matrix/sync_descriptor_fetcher.dart';
import 'package:lotti/features/sync/matrix/sync_descriptor_recovery.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/features/sync/queue/inbound_worker.dart';
import 'package:lotti/features/sync/queue/queue_apply_adapter.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_log_service.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:matrix/matrix.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../ai_consumption/test_utils.dart';
import '../matrix/sync_event_processor_test_helpers.dart' as processor_harness;
import 'local_inbound_queue_gateway.dart';
import 'queue_apply_adapter_test_helpers.dart';
import 'test_utils.dart';

void main() {
  late AdapterMockSyncEventProcessor processor;
  late JournalDb journalDb;
  late MockDomainLogger logging;
  late MockRoom room;

  setUpAll(() {
    registerFallbackValue(StackTrace.empty);
    registerFallbackValue(MockEvent());
    registerFallbackValue(AdapterMockPreparedSyncEvent());
  });

  setUp(() {
    processor = AdapterMockSyncEventProcessor();
    journalDb = JournalDb(inMemoryDatabase: true);
    logging = MockDomainLogger();
    room = MockRoom();
    when(() => room.id).thenReturn(const RoomId('!r:example.org'));
  });

  tearDown(() async {
    await journalDb.close();
  });

  QueueApplyAdapter build() => QueueApplyAdapter(
    processor: processor,
    journalDb: journalDb,
    logging: logging,
    hasOlderActiveEntry: (_) async => false,
  );

  group('durable payload and receipt conformance', () {
    setUpAll(processor_harness.registerSyncProcessorFallbacks);
    setUp(processor_harness.setUpProcessorMocks);

    for (final failure in ['lookup', 'download', 'decrypt', 'localWrite']) {
      test(
        'aged bundle handles $failure failures through the real queue',
        () async {
          final syncDb = SyncDatabase(
            inMemoryDatabase: true,
            background: false,
          );
          addTearDown(syncDb.close);
          final queue = InboundQueue(
            trust: AdmittingSyncEventTrust(),
            db: syncDb,
            logging: logging,
          );
          addTearDown(queue.dispose);
          final index = AttachmentIndex();
          addTearDown(index.dispose);
          final descriptorFetcher = MatrixDescriptorFetcher(
            resolveRoom: (_) => room,
          );
          final directory = await Directory.systemTemp.createTemp(
            'aged-bundle-',
          );
          addTearDown(() => directory.delete(recursive: true));
          final pathOnly = failure == 'localWrite';
          if (pathOnly) {
            // Only an envelope from before attachment ids keeps its manifest
            // on disk.
            await File('${directory.path}/outbox_bundles').writeAsString(
              'Block the manifest cache directory.',
            );
          }
          final sequence = SyncSequenceLogService(
            syncDatabase: syncDb,
            vectorClockService: MockVectorClockService(),
            loggingService: logging,
          );
          final receiver = SyncEventProcessor(
            loggingService: logging,
            updateNotifications: processor_harness.updateNotifications,
            aiConfigRepository: processor_harness.aiConfigRepository,
            savedTaskFiltersRepository:
                processor_harness.savedTaskFiltersRepository,
            settingsDb: processor_harness.settingsDb,
            journalEntityLoader: processor_harness.journalEntityLoader,
            documentsDirectory: directory,
            attachmentIndex: index,
            descriptorRecovery: TrustedDescriptorRecovery(
              fetcher: descriptorFetcher,
              trust: AdmittingSyncEventTrust(),
            ),
            attachmentFetcher: MatrixAttachmentFetcher(
              events: descriptorFetcher,
            ),
          );
          final link = EntryLink.basic(
            id: 'recovered-bundle-link',
            fromId: 'from',
            toId: 'to',
            createdAt: DateTime.utc(2026, 9, 25),
            updatedAt: DateTime.utc(2026, 9, 25),
            vectorClock: const VectorClock({'sender': 1}),
          );
          const path = '/outbox_bundles/aged.json';
          final descriptor = MockEvent();
          when(() => descriptor.type).thenReturn(EventTypes.Message);
          when(() => descriptor.eventId)
              .thenReturn(const EventId(r'$aged-file'));
          when(() => descriptor.roomId)
              .thenReturn(const RoomId('!r:example.org'));
          when(() => descriptor.content).thenReturn({'relativePath': path});
          when(
            () => descriptor.attachmentMimetype,
          ).thenReturn('application/json');
          var downloads = 0;
          when(descriptor.downloadAndDecryptAttachment).thenAnswer((_) async {
            if (++downloads <= 5 && failure == 'download') {
              throw const SocketException('offline');
            }
            return MatrixFile(
              name: 'aged.json',
              bytes: Uint8List.fromList(
                utf8.encode(
                  jsonEncode({
                    'version': 1,
                    'entries': [
                      {
                        'envelope': SyncMessage.entryLink(
                          entryLink: link,
                          status: SyncEntryStatus.update,
                        ).toJson(),
                      },
                    ],
                  }),
                ),
              ),
            );
          });
          final ciphertext = MockEvent();
          when(() => ciphertext.type).thenReturn(EventTypes.Encrypted);
          when(() => ciphertext.eventId)
              .thenReturn(const EventId(r'$aged-file'));
          when(() => ciphertext.roomId)
              .thenReturn(const RoomId('!r:example.org'));
          when(() => ciphertext.content).thenReturn(<String, dynamic>{});
          when(() => ciphertext.attachmentMimetype).thenReturn('');
          final client = MockMatrixClient();
          final encryption = MockEncryption();
          when(() => room.client).thenReturn(client);
          when(() => client.encryption).thenReturn(encryption);
          var decryptions = 0;
          when(() => encryption.decryptRoomEvent(ciphertext)).thenAnswer(
            (_) async => ++decryptions <= 5 ? ciphertext : descriptor,
          );
          var lookups = 0;
          when(() => room.getEventById(const EventId(r'$aged-file')))
              .thenAnswer((_) async {
                if (++lookups <= 5 && failure == 'lookup') {
                  throw const SocketException('offline');
                }
                return failure == 'decrypt' ? ciphertext : descriptor;
              });
          final adapter = QueueApplyAdapter(
            processor: receiver,
            journalDb: journalDb,
            logging: logging,
            hasOlderActiveEntry: (_) async => false,
          );
          final worker = InboundWorker(
            gateway: LocalInboundQueueGateway(
              queue,
              maxAttempts: 4,
            ),
            sequenceLogService: sequence,
            apply: adapter.bind(),
            prepareBatch: adapter.bindPrepareBatch(),
            logging: logging,
          );
          var now = DateTime.utc(2026, 9, 25);
          await withClock(Clock(() => now), () async {
            final envelope = buildSyncEvent(
              eventId: r'$aged-envelope',
              roomId: '!r:example.org',
              originTsMs: 1,
              content: {
                'msgtype': syncMessageType,
                'body': processor_harness.encodeMessage(
                  SyncMessage.outboxBundle(
                    children: const [],
                    jsonPath: path,
                    attachmentEventId: pathOnly ? null : r'$aged-file',
                  ),
                ),
              },
            );
            final raw = envelope.toJson();
            when(
              envelope.toJson,
            ).thenReturn({...raw, 'sender': '@sender:example.org'});
            await queue.enqueueLive(envelope);
            now = now.add(const Duration(days: 1));
            if (pathOnly) {
              index.record(descriptor);
              for (var i = 0; i < 4; i++) {
                expect(await worker.drainToCompletion(), 0);
                expect(await journalDb.entryLinkById(link.id), isNull);
                now = now.add(const Duration(seconds: 30));
              }
              expect((await queue.stats()).retrying, 0);
              expect((await queue.stats()).abandoned, 1);
              expect(lookups, 1);
              verify(descriptor.downloadAndDecryptAttachment).called(4);
              return;
            }
            for (var i = 0; i < 5; i++) {
              expect(await worker.drainToCompletion(), 0);
              expect((await queue.stats()).retrying, 1);
              expect((await queue.stats()).abandoned, 0);
              expect(await journalDb.entryLinkById(link.id), isNull);
              now = now.add(const Duration(seconds: 30));
            }
            // No index/timeline signal: only the scheduled lookup can recover it.
            expect(await worker.drainToCompletion(), 1);
            expect(await journalDb.entryLinkById(link.id), link);
            expect((await queue.stats()).total, 0);
            expect((await queue.stats()).abandoned, 0);
            expect(
              lookups,
              failure == 'lookup' || failure == 'decrypt' ? 6 : 1,
            );
            expect(decryptions, failure == 'decrypt' ? 6 : 0);
            verify(descriptor.downloadAndDecryptAttachment).called(
              failure == 'download' ? 6 : 1,
            );
          });
        },
      );
    }

    for (final bundled in [false, true]) {
      for (final failCommit in [false, true]) {
        test(
          'retries ${failCommit ? 'payload commit' : 'receipt write'} failure '
          'with bundled=$bundled',
          () async {
            final syncDb = SyncDatabase(
              inMemoryDatabase: true,
              background: false,
            );
            addTearDown(syncDb.close);
            final clock = MockVectorClockService();
            when(clock.getHost).thenAnswer((_) async => 'receiver');
            final sequence = SyncSequenceLogService(
              syncDatabase: syncDb,
              vectorClockService: clock,
              loggingService: logging,
            );
            final receiver = SyncEventProcessor(
              loggingService: logging,
              updateNotifications: processor_harness.updateNotifications,
              aiConfigRepository: processor_harness.aiConfigRepository,
              savedTaskFiltersRepository:
                  processor_harness.savedTaskFiltersRepository,
              settingsDb: processor_harness.settingsDb,
              journalEntityLoader: processor_harness.journalEntityLoader,
              sequenceLogService: sequence,
            );
            final link = EntryLink.basic(
              id: 'durable-link',
              fromId: 'from',
              toId: 'to',
              createdAt: DateTime.utc(2026, 9, 25),
              updatedAt: DateTime.utc(2026, 9, 25),
              vectorClock: const VectorClock({'sender': 1}),
            );
            final message = SyncMessage.entryLink(
              entryLink: link,
              status: SyncEntryStatus.update,
              originatingHostId: 'sender',
            );
            final entry = hBuildEntry(
              eventId: r'$durable-link',
              roomId: '!r:example.org',
              originTsMs: 1,
              body: processor_harness.encodeMessage(
                bundled
                    ? SyncMessage.outboxBundle(
                        children: [message],
                        originatingHostId: 'sender',
                      )
                    : message,
              ),
            );
            final apply = QueueApplyAdapter(
              processor: receiver,
              journalDb: journalDb,
              logging: logging,
              hasOlderActiveEntry: (_) async => false,
            ).bind();

            if (failCommit) {
              // Fail COMMIT, after the handler's upsert has returned inside
              // any outer transaction. A receipt in another database must
              // not survive this rollback.
              await journalDb.customStatement('PRAGMA foreign_keys = ON');
              await journalDb.customStatement(
                'CREATE TABLE commit_parent (id INTEGER PRIMARY KEY)',
              );
              await journalDb.customStatement(
                'CREATE TABLE commit_guard (id INTEGER REFERENCES '
                'commit_parent(id) DEFERRABLE INITIALLY DEFERRED)',
              );
              await journalDb.customStatement('''
                CREATE TRIGGER fail_payload_commit AFTER INSERT ON linked_entries
                BEGIN INSERT INTO commit_guard VALUES (1); END
              ''');
            } else {
              await syncDb.customStatement('''
                CREATE TRIGGER fail_receipt BEFORE INSERT ON sync_sequence_log
                BEGIN SELECT RAISE(ABORT, 'receipt unavailable'); END
              ''');
            }

            expect(await apply(entry), ApplyOutcome.retriable);
            expect(await syncDb.getEntryByHostAndCounter('sender', 1), isNull);
            expect(
              await journalDb.entryLinkById(link.id),
              failCommit ? isNull : equals(link),
            );

            if (failCommit) {
              await journalDb.customStatement(
                'DROP TRIGGER fail_payload_commit',
              );
            } else {
              await syncDb.customStatement('DROP TRIGGER fail_receipt');
            }

            expect(await apply(entry), ApplyOutcome.applied);
            expect(await journalDb.entryLinkById(link.id), link);
            final receipt = await syncDb.getEntryByHostAndCounter('sender', 1);
            expect(receipt?.entryId, link.id);
            expect(receipt?.status, SyncSequenceStatus.received.index);

            // Replayed delivery must preserve both durable witnesses.
            expect(await apply(entry), ApplyOutcome.applied);
            expect(await journalDb.entryLinkById(link.id), link);
            final replayReceipt = await syncDb.getEntryByHostAndCounter(
              'sender',
              1,
            );
            expect(replayReceipt?.entryId, link.id);
            expect(replayReceipt?.status, SyncSequenceStatus.received.index);
          },
        );
      }
    }
  });

  glados.Glados(
    glados.any.adapterScenario,
    glados.ExploreConfig(numRuns: 160),
  ).test(
    'generated prepare/apply matrices classify outcomes with or without cache',
    (scenario) async {
      final localProcessor = AdapterMockSyncEventProcessor();
      final localJournalDb = JournalDb(inMemoryDatabase: true);
      final localLogging = MockDomainLogger();
      final entry = hBuildEntry(
        eventId: '\$generated-${scenario.slot}',
        roomId: '!r',
        originTsMs: scenario.slot + 1,
      );
      final prepared = AdapterMockPreparedSyncEvent();

      try {
        switch (scenario.prepareOutcome) {
          case GeneratedAdapterPrepareOutcome.ready:
            when(
              () => localProcessor.prepare(envelope: any(named: 'envelope')),
            ).thenAnswer((_) async => prepared);
            when(() => prepared.syncMessage).thenReturn(scenario.syncMessage());
            switch (scenario.applyOutcome) {
              case GeneratedAdapterApplyOutcome.applied:
                when(
                  () => localProcessor.apply(
                    prepared: prepared,
                    journalDb: localJournalDb,
                    afterCommit: any(named: 'afterCommit'),
                  ),
                ).thenAnswer((_) async => null);
              case GeneratedAdapterApplyOutcome.pendingDescriptor:
              case GeneratedAdapterApplyOutcome.pendingPath:
              case GeneratedAdapterApplyOutcome.retriableIo:
              case GeneratedAdapterApplyOutcome.retriableThrow:
                when(
                  () => localProcessor.apply(
                    prepared: prepared,
                    journalDb: localJournalDb,
                    afterCommit: any(named: 'afterCommit'),
                  ),
                ).thenThrow(scenario.applyException());
            }
          case GeneratedAdapterPrepareOutcome.nullPrepared:
            when(
              () => localProcessor.prepare(envelope: any(named: 'envelope')),
            ).thenAnswer((_) async => null);
          case GeneratedAdapterPrepareOutcome.pendingDescriptor:
          case GeneratedAdapterPrepareOutcome.pendingPath:
          case GeneratedAdapterPrepareOutcome.retriableIo:
          case GeneratedAdapterPrepareOutcome.permanentThrow:
            when(
              () => localProcessor.prepare(envelope: any(named: 'envelope')),
            ).thenThrow(scenario.prepareException());
        }

        final adapter = QueueApplyAdapter(
          processor: localProcessor,
          journalDb: localJournalDb,
          logging: localLogging,
          hasOlderActiveEntry: (_) async => false,
        );
        if (scenario.usePrepareBatch) {
          await adapter.bindPrepareBatch()([entry]);
        }

        final outcome = await adapter.bind()(entry);
        expect(outcome, scenario.expectedOutcome, reason: '$scenario');
        verify(
          () => localProcessor.prepare(envelope: any(named: 'envelope')),
        ).called(1);
        if (scenario.prepareReady) {
          verify(
            () => localProcessor.apply(
              prepared: prepared,
              journalDb: localJournalDb,
              afterCommit: any(named: 'afterCommit'),
            ),
          ).called(1);
        } else {
          verifyNever(
            () => localProcessor.apply(
              prepared: any(named: 'prepared'),
              journalDb: localJournalDb,
              afterCommit: any(named: 'afterCommit'),
            ),
          );
        }
      } finally {
        await localJournalDb.close();
      }
    },
    tags: 'glados',
  );

  test('undeserialisable rawJson maps to permanentSkip', () async {
    const entry = InboundQueueEntry(
      queueId: 1,
      eventId: r'$bad',
      roomId: '!r',
      originTs: 1,
      enqueuedAt: 1,
      attempts: 0,
      rawJson: 'not-json',
    );
    final outcome = await build().bind()(entry);
    expect(outcome, ApplyOutcome.permanentSkip);
  });

  test('prepare returning null maps to undecodable, which the queue tries '
      'again at its next start', () async {
    final entry = hBuildEntry(
      eventId: r'$none',
      roomId: '!r',
      originTsMs: 1,
    );
    when(
      () => processor.prepare(envelope: any(named: 'envelope')),
    ).thenAnswer((_) async => null);
    final outcome = await build().bind()(entry);
    expect(outcome, ApplyOutcome.undecodable);
    verifyNever(
      () => processor.apply(
        prepared: any(named: 'prepared'),
        journalDb: journalDb,
        afterCommit: any(named: 'afterCommit'),
      ),
    );
  });

  test(
    'FileSystemException during prepare maps to retriable',
    () async {
      final entry = hBuildEntry(
        eventId: r'$fs',
        roomId: '!r',
        originTsMs: 1,
      );
      when(
        () => processor.prepare(envelope: any(named: 'envelope')),
      ).thenThrow(const FileSystemException('down'));
      final outcome = await build().bind()(entry);
      expect(outcome, ApplyOutcome.retriable);
    },
  );

  test('successful prepare + apply maps to applied', () async {
    final entry = hBuildEntry(
      eventId: r'$ok',
      roomId: '!r',
      originTsMs: 1,
    );
    final prepared = AdapterMockPreparedSyncEvent();
    when(
      () => processor.prepare(envelope: any(named: 'envelope')),
    ).thenAnswer((_) async => prepared);
    when(
      () => processor.apply(
        prepared: any(named: 'prepared'),
        journalDb: journalDb,
        afterCommit: any(named: 'afterCommit'),
      ),
    ).thenAnswer((_) async => null);

    final outcome = await build().bind()(entry);
    expect(outcome, ApplyOutcome.applied);
    verify(
      () => processor.apply(
        prepared: prepared,
        journalDb: journalDb,
        afterCommit: any(named: 'afterCommit'),
      ),
    ).called(1);
  });

  test('onboarding End waits behind older active queue rows', () async {
    final entry = hBuildEntry(
      eventId: r'$onboarding-end',
      roomId: '!r:x',
      originTsMs: 20,
    );
    final prepared = AdapterMockPreparedSyncEvent();
    const end = SyncMessage.onboardingSnapshotEnd(
      protocolVersion: 1,
      roundId: 'round-1',
      senderHostId: 'sender-host',
      recipientUserId: 'recipient-user',
      recipientDeviceId: 'recipient-device',
      reason: OnboardingSyncEndReason.complete,
    );
    when(
      () => processor.prepare(envelope: any(named: 'envelope')),
    ).thenAnswer((_) async => prepared);
    when(() => prepared.syncMessage).thenReturn(end);

    final adapter = QueueApplyAdapter(
      processor: processor,
      journalDb: journalDb,
      logging: logging,
      hasOlderActiveEntry: (candidate) async {
        expect(candidate.eventId, entry.eventId);
        return true;
      },
    );

    expect(await adapter.bind()(entry), ApplyOutcome.pendingBarrier);
    verifyNever(
      () => processor.apply(
        prepared: any(named: 'prepared'),
        journalDb: journalDb,
        afterCommit: any(named: 'afterCommit'),
      ),
    );
  });

  test('bundled onboarding End waits behind older active queue rows', () async {
    final entry = hBuildEntry(
      eventId: r'$bundled-onboarding-end',
      roomId: '!r:x',
      originTsMs: 20,
    );
    final prepared = AdapterMockPreparedSyncEvent();
    const bundle = SyncMessage.outboxBundle(
      children: [
        SyncMessage.onboardingSnapshotEnd(
          protocolVersion: 1,
          roundId: 'round-1',
          senderHostId: 'sender-host',
          recipientUserId: 'recipient-user',
          recipientDeviceId: 'recipient-device',
          reason: OnboardingSyncEndReason.complete,
        ),
      ],
    );
    when(
      () => processor.prepare(envelope: any(named: 'envelope')),
    ).thenAnswer((_) async => prepared);
    when(() => prepared.syncMessage).thenReturn(bundle);

    final adapter = QueueApplyAdapter(
      processor: processor,
      journalDb: journalDb,
      logging: logging,
      hasOlderActiveEntry: (candidate) async {
        expect(candidate.eventId, entry.eventId);
        return true;
      },
    );

    expect(await adapter.bind()(entry), ApplyOutcome.pendingBarrier);
    verifyNever(
      () => processor.apply(
        prepared: any(named: 'prepared'),
        journalDb: journalDb,
        afterCommit: any(named: 'afterCommit'),
      ),
    );
  });

  test('FileSystemException during apply maps to retriable', () async {
    final entry = hBuildEntry(
      eventId: r'$fsApply',
      roomId: '!r',
      originTsMs: 1,
    );
    final prepared = AdapterMockPreparedSyncEvent();
    when(
      () => processor.prepare(envelope: any(named: 'envelope')),
    ).thenAnswer((_) async => prepared);
    when(
      () => processor.apply(
        prepared: any(named: 'prepared'),
        journalDb: journalDb,
        afterCommit: any(named: 'afterCommit'),
      ),
    ).thenThrow(const FileSystemException('disk full'));

    final outcome = await build().bind()(entry);
    expect(outcome, ApplyOutcome.retriable);
  });

  test(
    'generic exception during prepare maps to undecodable, which the '
    'queue tries again at its next start',
    () async {
      final entry = hBuildEntry(
        eventId: r'$preparePermanent',
        roomId: '!r',
        originTsMs: 1,
      );
      when(
        () => processor.prepare(envelope: any(named: 'envelope')),
      ).thenThrow(StateError('logic bug'));

      final outcome = await build().bind()(entry);
      expect(outcome, ApplyOutcome.undecodable);
      verify(
        () => logging.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: any<String>(named: 'subDomain'),
        ),
      ).called(1);
    },
  );

  test('a rate limit or server error during prepare is retriable', () async {
    final entry = hBuildEntry(
      eventId: r'$prepareRateLimited',
      roomId: '!r',
      originTsMs: 1,
    );
    when(() => processor.prepare(envelope: any(named: 'envelope'))).thenThrow(
      MatrixException.fromJson(const {
        'errcode': 'M_LIMIT_EXCEEDED',
        'error': 'Too many requests',
      }),
    );

    expect(await build().bind()(entry), ApplyOutcome.retriable);
  });

  test(
    'an event with an undecodable part applies what decoded, then is '
    'skipped as undecodable so the next start applies it whole again',
    () async {
      final entry = hBuildEntry(
        eventId: r'$partlyUndecodable',
        roomId: '!r',
        originTsMs: 1,
      );
      final prepared = PreparedSyncEvent.forTesting(
        envelope: MockEvent(),
        syncMessage: const SyncMessage.outboxBundle(children: []),
        hasUndecodableParts: true,
      );
      when(
        () => processor.prepare(envelope: any(named: 'envelope')),
      ).thenAnswer((_) async => prepared);
      when(
        () => processor.apply(
          prepared: any(named: 'prepared'),
          journalDb: journalDb,
          afterCommit: any(named: 'afterCommit'),
        ),
      ).thenAnswer((_) async => null);

      expect(await build().bind()(entry), ApplyOutcome.undecodable);
      verify(
        () => processor.apply(
          prepared: prepared,
          journalDb: journalDb,
          afterCommit: any(named: 'afterCommit'),
        ),
      ).called(1);
    },
  );

  test(
    'exact descriptor lookup has an age-independent retry outcome',
    () async {
      final entry = hBuildEntry(
        eventId: r'$lookupPending',
        roomId: '!r',
        originTsMs: 1,
      );
      when(
        () => processor.prepare(envelope: any(named: 'envelope')),
      ).thenAnswer(
        (_) async => throw const PendingSyncDescriptorException(),
      );
      expect(await build().bind()(entry), ApplyOutcome.pendingDescriptor);
      verifyNever(
        () => processor.apply(
          prepared: any(named: 'prepared'),
          journalDb: journalDb,
          afterCommit: any(named: 'afterCommit'),
        ),
      );
    },
  );

  group('pendingAttachment classification', () {
    test(
      'prepare throwing the "attachment descriptor not yet available" '
      'FileSystemException maps to pendingAttachment so the queue '
      'backs off on the human-scale ladder instead of the sub-second '
      'retriable curve',
      () async {
        final entry = hBuildEntry(
          eventId: r'$waitsForDescriptor',
          roomId: '!r',
          originTsMs: 1,
        );
        when(
          () => processor.prepare(envelope: any(named: 'envelope')),
        ).thenThrow(
          const FileSystemException('attachment descriptor not yet available'),
        );

        final outcome = await build().bind()(entry);
        expect(outcome, ApplyOutcome.pendingAttachment);
      },
    );

    test(
      'prepare throwing PathNotFoundException inside /audio/ maps to '
      'pendingAttachment — the standard signature for a sync event '
      'that arrived before its attachment JSON landed on disk',
      () async {
        final entry = hBuildEntry(
          eventId: r'$audioRace',
          roomId: '!r',
          originTsMs: 1,
        );
        when(
          () => processor.prepare(envelope: any(named: 'envelope')),
        ).thenThrow(
          const PathNotFoundException(
            '/Users/test/Documents/audio/2026-04-21/foo.m4a.json',
            OSError('No such file or directory', 2),
          ),
        );

        final outcome = await build().bind()(entry);
        expect(outcome, ApplyOutcome.pendingAttachment);
      },
    );

    test(
      'prepare throwing PathNotFoundException inside /agent_entities/ '
      'also maps to pendingAttachment so agent-entity payload races '
      'share the same long-ladder retry path',
      () async {
        final entry = hBuildEntry(
          eventId: r'$agentRace',
          roomId: '!r',
          originTsMs: 1,
        );
        when(
          () => processor.prepare(envelope: any(named: 'envelope')),
        ).thenThrow(
          const PathNotFoundException(
            '/Users/test/Documents/agent_entities/abc.json',
            OSError('No such file or directory', 2),
          ),
        );

        final outcome = await build().bind()(entry);
        expect(outcome, ApplyOutcome.pendingAttachment);
      },
    );

    test(
      'an unrelated FileSystemException (path outside attachment '
      'directories) stays retriable, not pendingAttachment — the '
      'classification must not accidentally promote every IO '
      'failure to the long retry ladder',
      () async {
        final entry = hBuildEntry(
          eventId: r'$genericIo',
          roomId: '!r',
          originTsMs: 1,
        );
        when(
          () => processor.prepare(envelope: any(named: 'envelope')),
        ).thenThrow(
          const FileSystemException(
            'unrelated disk error',
            '/tmp/something-else.log',
          ),
        );

        final outcome = await build().bind()(entry);
        expect(outcome, ApplyOutcome.retriable);
      },
    );

    test(
      'apply-step throwing "attachment descriptor not yet available" '
      'also maps to pendingAttachment so the decoded payload still '
      'waits for its JSON on the long ladder',
      () async {
        final entry = hBuildEntry(
          eventId: r'$applyWaitsForDescriptor',
          roomId: '!r',
          originTsMs: 1,
        );
        final prepared = AdapterMockPreparedSyncEvent();
        when(
          () => processor.prepare(envelope: any(named: 'envelope')),
        ).thenAnswer((_) async => prepared);
        when(
          () => processor.apply(
            prepared: prepared,
            journalDb: journalDb,
            afterCommit: any(named: 'afterCommit'),
          ),
        ).thenThrow(
          const FileSystemException('attachment descriptor not yet available'),
        );

        final outcome = await build().bind()(entry);
        expect(outcome, ApplyOutcome.pendingAttachment);
      },
    );
  });

  group('batch-parallel prepare', () {
    test(
      'prepareBatch fans prepare out via Future.wait so the slowest '
      'entry — not the sum of all prepares — is the batch critical '
      'path',
      () async {
        final a = hBuildEntry(eventId: r'$a', roomId: '!r:x', originTsMs: 1);
        final b = hBuildEntry(eventId: r'$b', roomId: '!r:x', originTsMs: 2);
        final c = hBuildEntry(eventId: r'$c', roomId: '!r:x', originTsMs: 3);

        final prepared = AdapterMockPreparedSyncEvent();
        final allStarted = Completer<void>();
        final release = Completer<void>();
        var prepareCalls = 0;
        when(
          () => processor.prepare(envelope: any(named: 'envelope')),
        ).thenAnswer((
          _,
        ) async {
          prepareCalls++;
          if (prepareCalls == 3) {
            allStarted.complete();
          }
          await release.future;
          return prepared;
        });

        final adapter = build();
        final prepareBatch = adapter.bindPrepareBatch()([a, b, c]);
        await allStarted.future;
        expect(prepareCalls, 3);
        release.complete();
        await prepareBatch;
        verify(
          () => processor.prepare(envelope: any(named: 'envelope')),
        ).called(3);
      },
    );

    test(
      'apply consumes the cached prepared payload so prepare runs '
      'exactly once when the caller invoked prepareBatch first',
      () async {
        final entry = hBuildEntry(
          eventId: r'$cached',
          roomId: '!r:x',
          originTsMs: 1,
        );

        final prepared = AdapterMockPreparedSyncEvent();
        when(
          () => processor.prepare(envelope: any(named: 'envelope')),
        ).thenAnswer((_) async => prepared);
        when(
          () => processor.apply(
            prepared: prepared,
            journalDb: journalDb,
            afterCommit: any(named: 'afterCommit'),
          ),
        ).thenAnswer((_) async => null);

        final adapter = build();
        await adapter.bindPrepareBatch()([entry]);
        final outcome = await adapter.bind()(entry);

        expect(outcome, ApplyOutcome.applied);
        // Exactly one prepare: batched ahead of time. No inline
        // re-prepare in the apply phase.
        verify(
          () => processor.prepare(envelope: any(named: 'envelope')),
        ).called(1);
        verify(
          () => processor.apply(
            prepared: prepared,
            journalDb: journalDb,
            afterCommit: any(named: 'afterCommit'),
          ),
        ).called(1);
      },
    );

    test(
      'apply falls back to inline prepare when the cached entry is '
      'missing — a prepareBatch that skipped an eventId must not '
      'silently drop its apply',
      () async {
        final batched = hBuildEntry(
          eventId: r'$batched',
          roomId: '!r:x',
          originTsMs: 1,
        );
        final late = hBuildEntry(
          eventId: r'$late',
          roomId: '!r:x',
          originTsMs: 2,
        );

        final prepared = AdapterMockPreparedSyncEvent();
        when(
          () => processor.prepare(envelope: any(named: 'envelope')),
        ).thenAnswer((_) async => prepared);
        when(
          () => processor.apply(
            prepared: prepared,
            journalDb: journalDb,
            afterCommit: any(named: 'afterCommit'),
          ),
        ).thenAnswer((_) async => null);

        final adapter = build();
        // prepareBatch only covers `batched` — `late` has no cache
        // entry when apply runs.
        await adapter.bindPrepareBatch()([batched]);

        final first = await adapter.bind()(batched);
        final second = await adapter.bind()(late);
        expect(first, ApplyOutcome.applied);
        expect(second, ApplyOutcome.applied);

        // Two prepare calls total: one batched, one inline fallback.
        verify(
          () => processor.prepare(envelope: any(named: 'envelope')),
        ).called(2);
      },
    );

    test(
      'a cached terminal outcome from prepareBatch is surfaced by '
      'apply without re-preparing — e.g. pendingAttachment caught at '
      'prepare time must not trigger a second prepare during apply',
      () async {
        final entry = hBuildEntry(
          eventId: r'$pending',
          roomId: '!r:x',
          originTsMs: 1,
        );

        // Prepare throws the sentinel FileSystemException that the
        // adapter classifies as pendingAttachment.
        when(
          () => processor.prepare(envelope: any(named: 'envelope')),
        ).thenThrow(
          const FileSystemException('attachment descriptor not yet available'),
        );

        final adapter = build();
        await adapter.bindPrepareBatch()([entry]);
        final outcome = await adapter.bind()(entry);

        expect(outcome, ApplyOutcome.pendingAttachment);
        // Exactly one prepare: the batched one. Apply consumed the
        // cached terminal outcome instead of re-trying. No apply was
        // ever attempted — the stubbed `processor.apply` was never
        // configured, so calling it would have thrown.
        verify(
          () => processor.prepare(envelope: any(named: 'envelope')),
        ).called(1);
      },
    );

    test(
      'prepareBatch with an empty entry list is a no-op — safe for '
      'a worker that happens to peek an empty batch',
      () async {
        await build().bindPrepareBatch()(const []);
        verifyNever(() => processor.prepare(envelope: any(named: 'envelope')));
      },
    );
  });

  group('writesJournalDb classification', () {
    test('onboarding controls bypass the JournalDb transaction wrap', () {
      const controls = <SyncMessage>[
        SyncMessage.onboardingSnapshotBegin(
          protocolVersion: 1,
          roundId: 'round-1',
          senderHostId: 'sender-host',
          senderUserId: 'sender-user',
          senderDeviceId: 'sender-device',
          recipientUserId: 'recipient-user',
          recipientDeviceId: 'recipient-device',
          coverageUpperBounds: {'sender-host': 42},
          leaseSeconds: 3600,
        ),
        SyncMessage.onboardingSnapshotAccepted(
          protocolVersion: 1,
          roundId: 'round-1',
          senderHostId: 'sender-host',
          senderUserId: 'sender-user',
          senderDeviceId: 'sender-device',
          recipientHostId: 'recipient-host',
          recipientDeviceId: 'recipient-device',
        ),
        SyncMessage.onboardingTerminalCounters(
          protocolVersion: 1,
          roundId: 'round-1',
          senderHostId: 'sender-host',
          recipientUserId: 'recipient-user',
          recipientDeviceId: 'recipient-device',
          ranges: [SyncCounterRange(start: 1, end: 2)],
        ),
        SyncMessage.onboardingSnapshotEnd(
          protocolVersion: 1,
          roundId: 'round-1',
          senderHostId: 'sender-host',
          recipientUserId: 'recipient-user',
          recipientDeviceId: 'recipient-device',
          reason: OnboardingSyncEndReason.complete,
        ),
      ];

      for (final control in controls) {
        expect(
          QueueApplyAdapter.writesJournalDb(control),
          isFalse,
          reason: control.runtimeType.toString(),
        );
      }
    });

    test(
      'consumptionEvent bypasses the JournalDb transaction wrap — its apply '
      'path writes to ai_consumption.sqlite, not JournalDb',
      () {
        final message = SyncMessage.consumptionEvent(
          event: makeConsumptionEvent(),
          status: SyncEntryStatus.update,
        );

        expect(QueueApplyAdapter.writesJournalDb(message), isFalse);
      },
    );

    test(
      'mediaRequest, agentWakeCoordination and syncNodeProfile bypass the '
      'JournalDb transaction wrap — none writes journal state',
      () {
        final messages = <SyncMessage>[
          const SyncMessage.mediaRequest(
            entryIds: ['img-1'],
            requesterId: 'host-a',
          ),
          // Deep backfill writes the sync database and the outbox only; the
          // versions it sets off arrive as their own payload messages.
          const SyncMessage.deepBackfillInventory(
            roundId: 'round-1',
            hostId: 'host-a',
            payloadType: SyncSequencePayloadType.journalEntity,
            batch: 0,
          ),
          const SyncMessage.deepBackfillRequest(
            requesterId: 'host-b',
            targetHostId: 'host-a',
            payloadType: SyncSequencePayloadType.journalEntity,
          ),
          SyncMessage.agentWakeCoordination(
            agentId: 'agent-1',
            kind: AgentWakeCoordinationKind.claim,
            watermark: const {'host-a': 7},
            readsPrivate: false,
            definitionsDigest: 'sha256-v1:definitions',
            runKey: 'run-1',
            hostId: 'host-a',
            sentAt: DateTime(2024, 3, 15),
          ),
          SyncMessage.syncNodeProfile(
            profile: SyncNodeProfile(
              hostId: 'host-a',
              displayName: 'Penguin laptop',
              platform: 'linux',
              capabilities: const [],
              updatedAt: DateTime(2024, 3, 15),
            ),
          ),
        ];

        for (final message in messages) {
          expect(
            QueueApplyAdapter.writesJournalDb(message),
            isFalse,
            reason: message.runtimeType.toString(),
          );
        }
      },
    );
  });
}
