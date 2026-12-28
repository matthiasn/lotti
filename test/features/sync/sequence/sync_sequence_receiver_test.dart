// ignore_for_file: avoid_redundant_argument_values

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_backfill_responder.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_cache.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_gap_materializer.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_missing_notifier.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_receiver.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_tracer.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import 'sync_sequence_log_service_test_helpers.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(LogDomain.sync);
    registerFallbackValue(SyncSequencePayloadType.journalEntity);
    registerFallbackValue(StackTrace.empty);
    registerFallbackValue(
      SyncSequenceLogCompanion(
        hostId: const Value(''),
        counter: const Value(0),
        status: const Value(0),
        createdAt: Value(DateTime(2024)),
        updatedAt: Value(DateTime(2024)),
      ),
    );
  });

  late MockSyncDatabase db;
  late MockVectorClockService vc;
  late MockDomainLogger logging;
  late SyncSequenceCache cache;
  late SyncSequenceMissingNotifier notifier;
  late SyncSequenceReceiver receiver;

  const myHost = 'my-host';
  const alice = 'alice';

  SyncSequenceReceiver build() {
    final tracer = SyncSequenceTracer(loggingService: logging);
    return SyncSequenceReceiver(
      syncDatabase: db,
      vectorClockService: vc,
      cache: cache,
      gapMaterializer: SyncSequenceGapMaterializer(
        syncDatabase: db,
        cache: cache,
        tracer: tracer,
      ),
      backfillResponder: SyncSequenceBackfillResponder(
        syncDatabase: db,
        cache: cache,
        tracer: tracer,
      ),
      missingNotifier: notifier,
      tracer: tracer,
    );
  }

  setUp(() {
    db = MockSyncDatabase();
    vc = MockVectorClockService();
    logging = MockDomainLogger();
    when(
      () => logging.log(
        any<LogDomain>(),
        any<String>(),
        subDomain: any(named: 'subDomain'),
      ),
    ).thenReturn(null);
    when(
      () => logging.error(
        any<LogDomain>(),
        any<Object>(),
        stackTrace: any<StackTrace>(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
      ),
    ).thenAnswer((_) async {});
    when(vc.getHost).thenAnswer((_) async => myHost);
    when(() => db.updateHostActivity(any(), any())).thenAnswer((_) async => 1);
    when(() => db.recordSequenceEntry(any())).thenAnswer((_) async => 1);
    when(() => db.batchInsertSequenceEntries(any())).thenAnswer((_) async {});
    when(
      () => db.getPendingEntriesByPayloadId(
        payloadType: any(named: 'payloadType'),
        payloadId: any(named: 'payloadId'),
      ),
    ).thenAnswer((_) async => []);
    cache = SyncSequenceCache(db);
    final tracer = SyncSequenceTracer(loggingService: logging);
    notifier = SyncSequenceMissingNotifier(tracer: tracer);
    receiver = build();
  });

  group('recordReceivedEntry gap detection', () {
    test('records the originator counter and detects a small gap', () async {
      // Alice is online with watermark 1; we observe counter 4 → gap 2,3.
      when(
        () => db.getHostLastSeen(alice),
      ).thenAnswer((_) async => DateTime(2024));
      when(() => db.getLastCounterForHost(alice)).thenAnswer((_) async => 1);
      when(
        () => db.getSequenceStatusesInRange(alice, 2, 3),
      ).thenAnswer((_) async => <int, int>{});
      when(
        () => db.getEntryByHostAndCounter(alice, 4),
      ).thenAnswer((_) async => null);

      final gaps = await receiver.recordReceivedEntry(
        entryId: 'e1',
        vectorClock: const VectorClock({alice: 4}),
        originatingHostId: alice,
      );

      expect(
        gaps.map((g) => g.counter).toList(),
        [2, 3],
      );
      // The missing counters were batch-inserted.
      final inserted =
          verify(
                () => db.batchInsertSequenceEntries(captureAny()),
              ).captured.single
              as List<SyncSequenceLogCompanion>;
      expect(inserted.map((c) => c.counter.value).toList(), [2, 3]);
    });

    test(
      'flags the missing notifier so the backfill nudge fires once',
      () async {
        var nudges = 0;
        notifier.onMissingEntriesDetected = () => nudges++;
        when(
          () => db.getHostLastSeen(alice),
        ).thenAnswer((_) async => DateTime(2024));
        when(() => db.getLastCounterForHost(alice)).thenAnswer((_) async => 1);
        when(
          () => db.getSequenceStatusesInRange(alice, 2, 3),
        ).thenAnswer((_) async => <int, int>{});
        when(
          () => db.getEntryByHostAndCounter(alice, 4),
        ).thenAnswer((_) async => null);

        await receiver.recordReceivedEntry(
          entryId: 'e1',
          vectorClock: const VectorClock({alice: 4}),
          originatingHostId: alice,
        );

        expect(nudges, 1);
      },
    );

    test('defers the nudge inside runWithDeferredMissingEntries', () async {
      var nudges = 0;
      notifier.onMissingEntriesDetected = () => nudges++;
      when(
        () => db.getHostLastSeen(alice),
      ).thenAnswer((_) async => DateTime(2024));
      when(() => db.getLastCounterForHost(alice)).thenAnswer((_) async => 1);
      when(
        () => db.getSequenceStatusesInRange(alice, 2, 3),
      ).thenAnswer((_) async => <int, int>{});
      when(
        () => db.getEntryByHostAndCounter(alice, 4),
      ).thenAnswer((_) async => null);

      await notifier.runWithDeferredMissingEntries(() async {
        await receiver.recordReceivedEntry(
          entryId: 'e1',
          vectorClock: const VectorClock({alice: 4}),
          originatingHostId: alice,
        );
        // Still deferred.
        expect(nudges, 0);
      });

      expect(nudges, 1);
    });

    test('skips our own host in the VC', () async {
      when(
        () => db.getEntryByHostAndCounter(alice, 2),
      ).thenAnswer((_) async => null);
      when(
        () => db.getHostLastSeen(alice),
      ).thenAnswer((_) async => DateTime(2024));
      when(() => db.getLastCounterForHost(alice)).thenAnswer((_) async => 1);

      await receiver.recordReceivedEntry(
        entryId: 'e1',
        vectorClock: const VectorClock({myHost: 9, alice: 2}),
        originatingHostId: alice,
      );

      // Our own host counter is never looked up or recorded.
      verifyNever(() => db.getEntryByHostAndCounter(myHost, 9));
    });
  });

  group('delegated query passthroughs', () {
    test('hasActionableEntries returns the database result', () async {
      when(db.hasActionableEntries).thenAnswer((_) async => true);
      expect(await receiver.hasActionableEntries(), isTrue);
    });

    test(
      'markOwnCounterUnresolvable delegates to the guarded DB write',
      () async {
        when(
          () => db.recordOwnUnresolvableSequenceCounter(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer((_) async => true);

        await receiver.markOwnCounterUnresolvable(hostId: myHost, counter: 5);

        verify(
          () => db.recordOwnUnresolvableSequenceCounter(
            hostId: myHost,
            counter: 5,
            payloadType: SyncSequencePayloadType.journalEntity,
          ),
        ).called(1);
      },
    );
  });

  group('one receipt is one transaction', () {
    const vectorClock = VectorClock({alice: 4, 'bob': 1});

    test(
      'a failure halfway leaves no row, no nudge and no cached watermark, so '
      'the retry records the same receipt and gap',
      () async {
        final bench = RealSequenceLogTestBench.create(myHostId: myHost);
        final database = bench.database;
        await seedResolvedPrefix(
          database: database,
          hostId: alice,
          resolvedPrefix: 1,
        );
        Future<List<({String hostId, int counter})>> receive() =>
            bench.service.recordReceivedEntry(
              entryId: 'e4',
              vectorClock: vectorClock,
              originatingHostId: alice,
            );
        // Bob's counter is written last, after Alice's gap and her own row.
        await database.customStatement('''
          CREATE TRIGGER fail_bob BEFORE INSERT ON sync_sequence_log
          WHEN NEW.host_id = 'bob' BEGIN SELECT RAISE(ABORT, 'disk full'); END
        ''');

        await expectLater(receive(), throwsA(anything));
        expect(await database.getSequenceStatusesInRange(alice, 1, 9), {
          1: SyncSequenceStatus.received.index,
        });
        expect(await database.getHostLastSeen(alice), isNull);
        expect(bench.missingCallbackCount, 0);

        await database.customStatement('DROP TRIGGER fail_bob');
        expect(await receive(), [
          (hostId: alice, counter: 2),
          (hostId: alice, counter: 3),
        ]);
        await expectObservedCounter(
          database: database,
          hostId: alice,
          counter: 4,
          entryId: 'e4',
        );
        await expectObservedCounter(
          database: database,
          hostId: 'bob',
          counter: 1,
          entryId: 'e4',
        );
        expect(bench.missingCallbackCount, 1);
      },
    );

    test(
      'a rolled back counter is a gap to the next receipt, which must not '
      'trust a watermark cached on the way to the failure',
      () async {
        final bench = RealSequenceLogTestBench.create(myHostId: myHost);
        final database = bench.database;
        await seedResolvedPrefix(
          database: database,
          hostId: alice,
          resolvedPrefix: 1,
        );
        await database.customStatement('''
          CREATE TRIGGER fail_bob BEFORE INSERT ON sync_sequence_log
          WHEN NEW.host_id = 'bob' BEGIN SELECT RAISE(ABORT, 'disk full'); END
        ''');

        await expectLater(
          bench.service.recordReceivedEntry(
            entryId: 'e2',
            vectorClock: const VectorClock({alice: 2, 'bob': 1}),
            originatingHostId: alice,
          ),
          throwsA(anything),
        );

        expect(
          await bench.service.recordReceivedEntry(
            entryId: 'e3',
            vectorClock: const VectorClock({alice: 3}),
            originatingHostId: alice,
          ),
          [(hostId: alice, counter: 2)],
        );
      },
    );

    // Counts, not milliseconds: this is what keeps a backlog fast.
    test(
      'commits once, and a counter that stays missing does not make later '
      'receipts cost more',
      () async {
        final bench = RealSequenceLogTestBench.create(myHostId: myHost);
        await seedResolvedPrefix(
          database: bench.database,
          hostId: alice,
          resolvedPrefix: 1,
        );
        final costs = <({int commits, int statements})>[];
        // Counter 2 never arrives.
        for (var counter = 3; counter <= 60; counter++) {
          final cost = _CostInterceptor();
          await bench.database.runWithInterceptor(
            () => bench.service.recordReceivedEntry(
              entryId: 'e$counter',
              vectorClock: VectorClock({alice: counter}),
              originatingHostId: alice,
            ),
            interceptor: cost,
          );
          costs.add((commits: cost.commits, statements: cost.statements));
        }

        // The first receipt also fills the cold watermark.
        final warm = costs.skip(1).toList();
        expect(warm.map((cost) => cost.commits), everyElement(1));
        expect(warm.last.statements, warm.first.statements);
      },
    );
  });
}

class _CostInterceptor extends QueryInterceptor {
  int commits = 0;
  int statements = 0;

  @override
  Future<void> commitTransaction(TransactionExecutor inner) {
    commits++;
    return super.commitTransaction(inner);
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    statements++;
    return super.runSelect(executor, statement, args);
  }
}
