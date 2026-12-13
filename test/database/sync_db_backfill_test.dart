// Tests for the backfill sweep queries and statistics
// (`lib/database/sync_db_backfill.dart`).
// ignore_for_file: avoid_redundant_argument_values
import 'dart:async';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:glados/glados.dart';
import 'package:lotti/database/sync_db.dart';

import 'sync_db_test_utils.dart';

class _MissingRowSpec {
  const new({
    required this.hostIndex,
    required this.status,
    required this.requestCount,
    required this.createdDay,
  });

  final int hostIndex;
  final SyncSequenceStatus status;
  final int requestCount;
  final int createdDay;
}

class _MissingLimitsScenario {
  const new({
    required this.rows,
    required this.maxPerHost,
    required this.offset,
    required this.limit,
  });

  final List<_MissingRowSpec> rows;
  final int? maxPerHost;
  final int offset;
  final int limit;
}

extension _AnyMissingLimitsScenario on Any {
  Generator<_MissingRowSpec> get missingRowSpec => combine4(
    intInRange(0, 4),
    choose(const [
      SyncSequenceStatus.missing,
      SyncSequenceStatus.requested,
      SyncSequenceStatus.received,
    ]),
    intInRange(0, 13),
    intInRange(1, 10),
    (
      int hostIndex,
      SyncSequenceStatus status,
      int requestCount,
      int createdDay,
    ) => _MissingRowSpec(
      hostIndex: hostIndex,
      status: status,
      requestCount: requestCount,
      createdDay: createdDay,
    ),
  );

  Generator<_MissingLimitsScenario> get missingLimitsScenario => combine4(
    listWithLengthInRange(0, 14, missingRowSpec),
    intInRange(0, 4).map((v) => v == 0 ? null : v),
    intInRange(0, 4),
    intInRange(1, 9),
    (List<_MissingRowSpec> rows, int? maxPerHost, int offset, int limit) =>
        _MissingLimitsScenario(
          rows: rows,
          maxPerHost: maxPerHost,
          offset: offset,
          limit: limit,
        ),
  );
}

/// A single seeded `sync_sequence_log` row for the
/// `batchIncrementRequestCounts` property. `hostIndex`/`counter` form the
/// row's `(host_id, counter)` key; only rows whose [status] is `missing`
/// or `requested` are eligible for the increment (the UPDATE is guarded on
/// `status IN (missing, requested)`).
class _IncrementSeedRow {
  const new({
    required this.hostIndex,
    required this.counter,
    required this.status,
    required this.requestCount,
  });

  final int hostIndex;
  final int counter;
  final SyncSequenceStatus status;
  final int requestCount;

  String get hostId => 'host-$hostIndex';

  /// The composite key that `batchIncrementRequestCounts` matches on.
  (String, int) get key => (hostId, counter);

  /// Mirrors the SQL guard `status IN (missing, requested)`.
  bool get isEligible =>
      status == SyncSequenceStatus.missing ||
      status == SyncSequenceStatus.requested;
}

/// One generated target for `batchIncrementRequestCounts`. The pair may or
/// may not correspond to a seeded row; absent pairs must be silently
/// ignored.
class _IncrementTarget {
  const new({required this.hostIndex, required this.counter});

  final int hostIndex;
  final int counter;

  String get hostId => 'host-$hostIndex';
  (String, int) get key => (hostId, counter);
}

class _IncrementScenario {
  const new({required this.rows, required this.targets});

  final List<_IncrementSeedRow> rows;
  final List<_IncrementTarget> targets;
}

extension _AnyIncrementScenario on Any {
  Generator<_IncrementSeedRow> get incrementSeedRow => combine4(
    intInRange(0, 3),
    intInRange(1, 6),
    choose(const [
      SyncSequenceStatus.missing,
      SyncSequenceStatus.requested,
      // Ineligible statuses — the guard must skip these even when targeted.
      SyncSequenceStatus.received,
      SyncSequenceStatus.backfilled,
    ]),
    intInRange(0, 5),
    (int hostIndex, int counter, SyncSequenceStatus status, int requestCount) =>
        _IncrementSeedRow(
          hostIndex: hostIndex,
          counter: counter,
          status: status,
          requestCount: requestCount,
        ),
  );

  Generator<_IncrementTarget> get incrementTarget => combine2(
    // Host range overlaps the seed range but extends one beyond it so some
    // targets address rows that were never inserted.
    intInRange(0, 4),
    intInRange(1, 7),
    (int hostIndex, int counter) =>
        _IncrementTarget(hostIndex: hostIndex, counter: counter),
  );

  Generator<_IncrementScenario> get incrementScenario => combine2(
    listWithLengthInRange(0, 10, incrementSeedRow),
    listWithLengthInRange(0, 10, incrementTarget),
    (List<_IncrementSeedRow> rows, List<_IncrementTarget> targets) =>
        _IncrementScenario(rows: rows, targets: targets),
  );
}

Future<void> _insertSequenceRow(
  SyncDatabase database, {
  required String hostId,
  required int counter,
  required SyncSequenceStatus status,
  required DateTime createdAt,
}) {
  return database.recordSequenceEntry(
    SyncSequenceLogCompanion(
      hostId: Value(hostId),
      counter: Value(counter),
      status: Value(status.index),
      createdAt: Value(createdAt),
      updatedAt: Value(createdAt),
    ),
  );
}

void main() {
  test(
    'highest settled head excludes reservations and receiver give-up',
    () async {
      final database = SyncDatabase(inMemoryDatabase: true);
      addTearDown(database.close);
      final now = DateTime.utc(2026, 9, 26);
      for (final status in SyncSequenceStatus.values) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: Value(status.name),
            counter: const Value(1),
            status: Value(status.index),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
        final settled = {
          SyncSequenceStatus.received,
          SyncSequenceStatus.backfilled,
          SyncSequenceStatus.deleted,
          SyncSequenceStatus.burned,
        }.contains(status);
        expect(
          await database.highestSettledCounterForHost(status.name),
          settled ? 1 : isNull,
        );
      }
      expect(await database.highestSettledCounterForHost('absent'), isNull);
      for (var counter = 2; counter <= 4; counter++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value('received'),
            counter: Value(counter),
            status: Value(counter + 3),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
      }
      expect(await database.highestSettledCounterForHost('received'), 1);
    },
  );

  SyncDatabase? db;

  test(
    'announced heads select retired gaps fairly and respect cooldown',
    () async {
      final database = SyncDatabase(inMemoryDatabase: true);
      addTearDown(database.close);
      final now = DateTime.utc(2026, 9, 26, 12);
      final old = DateTime.utc(2024);
      final statuses = [
        SyncSequenceStatus.unresolvable,
        SyncSequenceStatus.missing,
        SyncSequenceStatus.requested,
        SyncSequenceStatus.received,
        SyncSequenceStatus.backfilled,
        SyncSequenceStatus.deleted,
        SyncSequenceStatus.burned,
        SyncSequenceStatus.reserved,
        SyncSequenceStatus.burnPending,
        SyncSequenceStatus.missing,
      ];
      for (var i = 0; i < statuses.length; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value('origin'),
            counter: Value(i + 1),
            status: Value(statuses[i].index),
            createdAt: Value(old),
            updatedAt: Value(old),
            requestCount: const Value(99),
            lastRequestedAt: Value(
              i == 0
                  ? old
                  : i == 2
                  ? now
                  : null,
            ),
          ),
        );
      }
      Future<List<SyncSequenceLogItem>> page(int offset) =>
          database.getAnnouncedHeadRepairEntries(
            hostId: 'origin',
            head: 9,
            limit: 1,
            offset: offset,
            retryCooldown: const Duration(hours: 1),
            now: now,
          );

      expect((await page(0)).map((e) => e.counter), [2]);
      expect((await page(1)).map((e) => e.counter), [1]);
      expect(await page(2), isEmpty);
      expect(
        await database.getAnnouncedHeadRepairEntries(
          hostId: 'other',
          head: 9,
          limit: 10,
          retryCooldown: Duration.zero,
          now: now,
        ),
        isEmpty,
      );
    },
  );

  test(
    'announced heads seek the host status index and honour the counter window',
    () async {
      final database = SyncDatabase(inMemoryDatabase: true);
      addTearDown(database.close);
      final at = DateTime.utc(2026, 10, 3);
      for (var counter = 1; counter <= 300; counter++) {
        await _insertSequenceRow(
          database,
          hostId: 'origin',
          counter: counter,
          status: switch (counter) {
            50 || 150 || 250 => SyncSequenceStatus.missing,
            200 => SyncSequenceStatus.unresolvable,
            _ => SyncSequenceStatus.received,
          },
          createdAt: at,
        );
      }
      // Planner stats as a long-lived database has them: without them SQLite
      // guesses, and the guess is what this test must not depend on.
      await database.customStatement('ANALYZE');

      final capture = SelectPlanCapture();
      final entries = await database.runWithInterceptor(
        () => database.getAnnouncedHeadRepairEntries(
          hostId: 'origin',
          head: 249,
          limit: 10,
          afterCounter: 50,
          retryCooldown: Duration.zero,
          now: at,
        ),
        interceptor: capture,
      );

      expect(entries.map((e) => e.counter), [150, 200]);
      expect(
        capture.formattedPlan,
        contains('idx_sync_sequence_log_host_status'),
      );
      expect(capture.formattedPlan, isNot(contains('sqlite_autoindex')));
    },
  );

  group('getBackfillStats Tests', () {
    setUpAll(() async {
      db = SyncDatabase(inMemoryDatabase: true);
    });
    setUp(() async {
      await clearAllSyncTables(db!);
    });
    tearDownAll(() async {
      await db?.close();
    });

    test('returns empty stats when no entries', () async {
      final database = db!;
      final stats = await database.getBackfillStats();

      expect(stats.hostStats, isEmpty);
      expect(stats.totalReceived, 0);
      expect(stats.totalMissing, 0);
      expect(stats.totalRequested, 0);
      expect(stats.totalBackfilled, 0);
      expect(stats.totalDeleted, 0);
    });

    test('counts entries by status for single host', () async {
      final database = db!;
      const hostId = 'host-1';

      // Add entries with different statuses
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(1),
          status: Value(SyncSequenceStatus.received.index),
          createdAt: Value(DateTime(2024, 1, 1)),
          updatedAt: Value(DateTime(2024, 1, 1)),
        ),
      );
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(2),
          status: Value(SyncSequenceStatus.received.index),
          createdAt: Value(DateTime(2024, 1, 2)),
          updatedAt: Value(DateTime(2024, 1, 2)),
        ),
      );
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(3),
          status: Value(SyncSequenceStatus.missing.index),
          createdAt: Value(DateTime(2024, 1, 3)),
          updatedAt: Value(DateTime(2024, 1, 3)),
        ),
      );
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(4),
          status: Value(SyncSequenceStatus.backfilled.index),
          createdAt: Value(DateTime(2024, 1, 4)),
          updatedAt: Value(DateTime(2024, 1, 4)),
        ),
      );

      final stats = await database.getBackfillStats();

      expect(stats.hostStats, hasLength(1));
      expect(stats.hostStats.first.receivedCount, 2);
      expect(stats.hostStats.first.missingCount, 1);
      expect(stats.hostStats.first.backfilledCount, 1);

      expect(stats.totalReceived, 2);
      expect(stats.totalMissing, 1);
      expect(stats.totalBackfilled, 1);
    });

    test('counts entries across multiple hosts', () async {
      final database = db!;

      // Host 1: 2 received
      for (var i = 1; i <= 2; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value('host-1'),
            counter: Value(i),
            status: Value(SyncSequenceStatus.received.index),
            createdAt: Value(DateTime(2024, 1, i)),
            updatedAt: Value(DateTime(2024, 1, i)),
          ),
        );
      }

      // Host 2: 3 missing
      for (var i = 1; i <= 3; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value('host-2'),
            counter: Value(i),
            status: Value(SyncSequenceStatus.missing.index),
            createdAt: Value(DateTime(2024, 2, i)),
            updatedAt: Value(DateTime(2024, 2, i)),
          ),
        );
      }

      final stats = await database.getBackfillStats();

      expect(stats.hostStats, hasLength(2));
      expect(stats.totalReceived, 2);
      expect(stats.totalMissing, 3);
      expect(stats.trackedCounters, 5);
      // Each host keeps its id and its own total, so devices can be
      // compared host by host.
      expect(
        {for (final h in stats.hostStats) h.hostId: h.trackedCounters},
        {'host-1': 2, 'host-2': 3},
      );
    });

    test('counts unresolvable entries correctly', () async {
      final database = db!;
      const hostId = 'host-1';

      // Add entries with different statuses including unresolvable
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(1),
          status: Value(SyncSequenceStatus.received.index),
          createdAt: Value(DateTime(2024, 1, 1)),
          updatedAt: Value(DateTime(2024, 1, 1)),
        ),
      );
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(2),
          status: Value(SyncSequenceStatus.unresolvable.index),
          createdAt: Value(DateTime(2024, 1, 2)),
          updatedAt: Value(DateTime(2024, 1, 2)),
        ),
      );
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(3),
          status: Value(SyncSequenceStatus.unresolvable.index),
          createdAt: Value(DateTime(2024, 1, 3)),
          updatedAt: Value(DateTime(2024, 1, 3)),
        ),
      );
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(4),
          status: Value(SyncSequenceStatus.deleted.index),
          createdAt: Value(DateTime(2024, 1, 4)),
          updatedAt: Value(DateTime(2024, 1, 4)),
        ),
      );

      final stats = await database.getBackfillStats();

      expect(stats.hostStats, hasLength(1));
      expect(stats.hostStats.first.receivedCount, 1);
      expect(stats.hostStats.first.unresolvableCount, 2);
      expect(stats.hostStats.first.deletedCount, 1);
      expect(stats.totalUnresolvable, 2);
      expect(stats.totalDeleted, 1);
    });

    test('counts burned entries separately from unresolvable', () async {
      final database = db!;
      const hostId = 'host-1';

      Future<void> add(int counter, SyncSequenceStatus status) {
        return database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value(hostId),
            counter: Value(counter),
            status: Value(status.index),
            createdAt: Value(DateTime(2024, 3, counter)),
            updatedAt: Value(DateTime(2024, 3, counter)),
          ),
        );
      }

      await add(1, SyncSequenceStatus.unresolvable);
      await add(2, SyncSequenceStatus.burned);
      await add(3, SyncSequenceStatus.burned);
      await add(4, SyncSequenceStatus.burned);

      final stats = await database.getBackfillStats();

      expect(stats.hostStats, hasLength(1));
      expect(stats.hostStats.first.unresolvableCount, 1);
      expect(stats.hostStats.first.burnedCount, 3);
      // Burned is its own bucket — it must NOT inflate unresolvable.
      expect(stats.totalUnresolvable, 1);
      expect(stats.totalBurned, 3);
      expect(stats.trackedCounters, 4);
    });
  });

  group('watchBackfillMissingCount', () {
    setUpAll(() async {
      db = SyncDatabase(inMemoryDatabase: true);
    });
    setUp(() async {
      await clearAllSyncTables(db!);
    });
    tearDownAll(() async {
      await db?.close();
    });

    test('emits as missing rows are added and resolved', () async {
      final database = db!;
      final counts = StreamIterator(database.watchBackfillMissingCount());
      addTearDown(counts.cancel);

      expect(await counts.moveNext(), isTrue);
      expect(counts.current, 0);

      await _insertSequenceRow(
        database,
        hostId: 'host-live-count',
        counter: 1,
        status: SyncSequenceStatus.missing,
        createdAt: DateTime(2024, 3, 15),
      );
      expect(await counts.moveNext(), isTrue);
      expect(counts.current, 1);

      await database.updateSequenceStatus(
        'host-live-count',
        1,
        SyncSequenceStatus.received,
      );
      expect(await counts.moveNext(), isTrue);
      expect(counts.current, 0);
    });

    test('uses the actionable status index for the live count', () async {
      final plan = await db!.customSelect(
        '''
            EXPLAIN QUERY PLAN
            SELECT COUNT(*) AS cnt
            FROM sync_sequence_log
              INDEXED BY idx_sync_sequence_log_actionable_status_created_at
            WHERE status IN (
              ${SyncSequenceStatus.missing.index},
              ${SyncSequenceStatus.requested.index}
            )
              AND status = ${SyncSequenceStatus.missing.index}
            ''',
      ).get();

      expect(
        plan.map((row) => row.data['detail'] as String),
        anyElement(
          contains('idx_sync_sequence_log_actionable_status_created_at'),
        ),
      );
    });
  });

  group('hasActionableEntries Tests', () {
    setUpAll(() async {
      db = SyncDatabase(inMemoryDatabase: true);
    });
    setUp(() async {
      await clearAllSyncTables(db!);
    });
    tearDownAll(() async {
      await db?.close();
    });

    test(
      'returns false when sync_sequence_log is empty, so the periodic '
      'backfill timer can skip the retire + load body when nothing is '
      'missing (see BackfillRequestService._processBackfillRequests)',
      () async {
        final database = db!;

        expect(await database.hasActionableEntries(), isFalse);
      },
    );

    test(
      'returns false when only terminal-status rows exist (received / '
      'backfilled / deleted / unresolvable), since none of those need a '
      'backfill request',
      () async {
        final database = db!;
        const hostId = 'host-1';

        for (final status in <SyncSequenceStatus>[
          SyncSequenceStatus.received,
          SyncSequenceStatus.backfilled,
          SyncSequenceStatus.deleted,
          SyncSequenceStatus.unresolvable,
        ]) {
          await database.recordSequenceEntry(
            SyncSequenceLogCompanion(
              hostId: const Value(hostId),
              counter: Value(status.index),
              status: Value(status.index),
              createdAt: Value(DateTime(2024, status.index + 1)),
              updatedAt: Value(DateTime(2024, status.index + 1)),
            ),
          );
        }

        expect(await database.hasActionableEntries(), isFalse);
      },
    );

    test('returns true when any row is in `missing` status', () async {
      final database = db!;

      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value('host-1'),
          counter: const Value(7),
          status: Value(SyncSequenceStatus.missing.index),
          createdAt: Value(DateTime(2024, 3, 1)),
          updatedAt: Value(DateTime(2024, 3, 1)),
        ),
      );

      expect(await database.hasActionableEntries(), isTrue);
    });

    test('returns true when any row is in `requested` status', () async {
      final database = db!;

      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value('host-1'),
          counter: const Value(7),
          status: Value(SyncSequenceStatus.requested.index),
          createdAt: Value(DateTime(2024, 3, 1)),
          updatedAt: Value(DateTime(2024, 3, 1)),
        ),
      );

      expect(await database.hasActionableEntries(), isTrue);
    });

    test(
      'plan uses the actionable partial index '
      '(idx_sync_sequence_log_actionable_status_created_at) so the probe '
      'stays O(log n) on the index regardless of how many terminal rows '
      'have accumulated — this is the load-bearing assumption of the '
      'early-exit gate in BackfillRequestService',
      () async {
        final database = db!;

        // Seed enough rows that the planner could be tempted to scan the
        // base table; the partial index must still win.
        for (var i = 0; i < 200; i++) {
          await database.recordSequenceEntry(
            SyncSequenceLogCompanion(
              hostId: const Value('host-bulk'),
              counter: Value(i),
              status: Value(SyncSequenceStatus.received.index),
              createdAt: Value(DateTime(2024, 1, 1).add(Duration(minutes: i))),
              updatedAt: Value(DateTime(2024, 1, 1).add(Duration(minutes: i))),
            ),
          );
        }
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value('host-bulk'),
            counter: const Value(9999),
            status: Value(SyncSequenceStatus.missing.index),
            createdAt: Value(DateTime(2024, 2, 1)),
            updatedAt: Value(DateTime(2024, 2, 1)),
          ),
        );

        final rows = await database
            .customSelect(
              'EXPLAIN QUERY PLAN '
              'SELECT 1 FROM sync_sequence_log '
              'WHERE status IN (1, 2) LIMIT 1',
            )
            .get();
        final plan = rows.map((r) => r.data.toString()).join('\n');

        // Either of the two actionable partial indices is acceptable —
        // both are declared `WHERE status IN (1, 2)` (see
        // `idx_sync_sequence_log_actionable_status_created_at` and
        // `idx_sync_sequence_log_actionable_status_updated_at` in
        // `lib/database/sync_db.dart`). What we care about is that the
        // planner does NOT fall back to a full base-table scan.
        expect(
          plan,
          matches(
            RegExp(
              'idx_sync_sequence_log_actionable_status_'
              '(created_at|updated_at)',
            ),
          ),
          reason: 'probe must match an actionable partial index, not SCAN sync_sequence_log',
        );
        expect(
          plan,
          isNot(matches(RegExp('SCAN sync_sequence_log(?! USING)'))),
          reason: 'probe must never fall back to a base-table scan',
        );
        expect(
          await database.hasActionableEntries(),
          isTrue,
          reason: 'one missing row among 200 terminals must still register',
        );
      },
    );

    test(
      'status literals (1, 2) baked into the partial-index match used '
      'by hasActionableEntries stay in sync with '
      'SyncSequenceStatus.missing.index and .requested.index — '
      '`customSelect` cannot reference the enum at compile time, so a '
      'future enum reorder would silently probe the wrong rows. This '
      'guard fails loudly instead (mirrors the OutboxStatus guard at '
      'the end of this group).',
      () {
        expect(
          SyncSequenceStatus.missing.index,
          1,
          reason:
              'missing must be index 1 — used as a literal in the '
              'hasActionableEntries / partial-index WHERE clauses.',
        );
        expect(
          SyncSequenceStatus.requested.index,
          2,
          reason:
              'requested must be index 2 — used as a literal in the '
              'hasActionableEntries / partial-index WHERE clauses.',
        );
      },
    );
  });

  group('getMissingEntriesWithLimits Tests', () {
    setUpAll(() async {
      db = SyncDatabase(inMemoryDatabase: true);
    });
    setUp(() async {
      await clearAllSyncTables(db!);
    });
    tearDownAll(() async {
      await db?.close();
    });

    test('onboarding coverage is excluded before the per-host quota', () async {
      final database = db!;
      final createdAt = DateTime.utc(2026, 7, 27);
      await database.batchInsertSequenceEntries([
        for (var counter = 1; counter <= 251; counter++)
          SyncSequenceLogCompanion(
            hostId: const Value('covered-host'),
            counter: Value(counter),
            status: Value(SyncSequenceStatus.missing.index),
            createdAt: Value(createdAt.add(Duration(seconds: counter))),
            updatedAt: Value(createdAt.add(Duration(seconds: counter))),
          ),
      ]);

      final result = await database.getMissingEntriesWithLimits(
        limit: 250,
        maxPerHost: 250,
        suppressedCoverage: const {'covered-host': 250},
      );

      expect(result.map((entry) => entry.counter), [251]);
    });

    Glados(any.missingLimitsScenario, ExploreConfig(numRuns: 40)).test(
      'per-host cap, offset, limit, and actionability invariants hold for '
      'arbitrary row sets',
      (scenario) async {
        final database = SyncDatabase(inMemoryDatabase: true);
        try {
          const maxRequestCount = 10;
          await database.batchInsertSequenceEntries([
            for (var i = 0; i < scenario.rows.length; i++)
              SyncSequenceLogCompanion(
                hostId: Value('host-${scenario.rows[i].hostIndex}'),
                counter: Value(i + 1),
                status: Value(scenario.rows[i].status.index),
                requestCount: Value(scenario.rows[i].requestCount),
                createdAt: Value(
                  DateTime(2024, 1, scenario.rows[i].createdDay, i),
                ),
                updatedAt: Value(
                  DateTime(2024, 1, scenario.rows[i].createdDay, i),
                ),
              ),
          ]);

          final result = await database.getMissingEntriesWithLimits(
            limit: scenario.limit,
            offset: scenario.offset,
            maxPerHost: scenario.maxPerHost,
          );

          // (a) Total result is bounded by limit.
          expect(result.length, lessThanOrEqualTo(scenario.limit));

          // (b) Only actionable rows under the request-count cap come back.
          for (final row in result) {
            expect(
              row.status,
              anyOf(
                SyncSequenceStatus.missing.index,
                SyncSequenceStatus.requested.index,
              ),
            );
            expect(row.requestCount, lessThan(maxRequestCount));
          }

          // (c) No host exceeds maxPerHost.
          final cap = scenario.maxPerHost;
          if (cap != null) {
            final perHost = <String, int>{};
            for (final row in result) {
              perHost.update(row.hostId, (v) => v + 1, ifAbsent: () => 1);
            }
            for (final count in perHost.values) {
              expect(count, lessThanOrEqualTo(cap));
            }
          }

          // (d) Rows are ordered by creation time.
          for (var i = 1; i < result.length; i++) {
            expect(
              result[i].createdAt.isBefore(result[i - 1].createdAt),
              isFalse,
            );
          }

          // (e) Offset slices the same underlying ordering: fetching with
          // offset k equals fetching from 0 and dropping the first k rows.
          final unsliced = await database.getMissingEntriesWithLimits(
            limit: scenario.offset + scenario.limit,
            maxPerHost: scenario.maxPerHost,
          );
          expect(
            result.map((row) => (row.hostId, row.counter)).toList(),
            unsliced
                .skip(scenario.offset)
                .map((row) => (row.hostId, row.counter))
                .toList(),
          );
        } finally {
          await database.close();
        }
      },
      tags: 'glados',
    );

    test('returns missing entries without limits', () async {
      final database = db!;
      const hostId = 'host-1';

      for (var i = 1; i <= 5; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value(hostId),
            counter: Value(i),
            status: Value(SyncSequenceStatus.missing.index),
            createdAt: Value(DateTime(2024, 1, i)),
            updatedAt: Value(DateTime(2024, 1, i)),
          ),
        );
      }

      final missing = await database.getMissingEntriesWithLimits();
      expect(missing, hasLength(5));
    });

    test(
      'excludes the maxAge boundary but includes the minAge boundary',
      () async {
        final database = db!;
        final now = DateTime(2024, 1, 3, 12);
        const minAge = Duration(minutes: 10);
        const maxAge = Duration(days: 1);
        const second = Duration(seconds: 1);
        final ages = [
          maxAge + second,
          maxAge,
          maxAge - second,
          minAge,
          minAge - second,
        ];
        for (final (index, age) in ages.indexed) {
          await _insertSequenceRow(
            database,
            hostId: 'host-1',
            counter: index + 1,
            status: SyncSequenceStatus.missing,
            createdAt: now.subtract(age),
          );
        }

        final missing = await database.getMissingEntriesWithLimits(
          minAge: minAge,
          maxAge: maxAge,
          now: now,
        );
        expect(missing.map((row) => row.counter), [3, 4]);
      },
    );

    test('respects maxPerHost limit', () async {
      final database = db!;

      // Add 5 entries for host-1
      for (var i = 1; i <= 5; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value('host-1'),
            counter: Value(i),
            status: Value(SyncSequenceStatus.missing.index),
            createdAt: Value(DateTime(2024, 1, i)),
            updatedAt: Value(DateTime(2024, 1, i)),
          ),
        );
      }

      // Add 5 entries for host-2
      for (var i = 1; i <= 5; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value('host-2'),
            counter: Value(i),
            status: Value(SyncSequenceStatus.missing.index),
            createdAt: Value(DateTime(2024, 2, i)),
            updatedAt: Value(DateTime(2024, 2, i)),
          ),
        );
      }

      final missing = await database.getMissingEntriesWithLimits(
        maxPerHost: 2,
      );
      // 2 from host-1 + 2 from host-2 = 4
      expect(missing, hasLength(4));

      // Check we got 2 from each host
      final host1Entries = missing.where((e) => e.hostId == 'host-1').toList();
      final host2Entries = missing.where((e) => e.hostId == 'host-2').toList();
      expect(host1Entries, hasLength(2));
      expect(host2Entries, hasLength(2));
    });

    test('respects overall limit', () async {
      final database = db!;
      const hostId = 'host-1';

      for (var i = 1; i <= 10; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value(hostId),
            counter: Value(i),
            status: Value(SyncSequenceStatus.missing.index),
            createdAt: Value(DateTime(2024, 1, i)),
            updatedAt: Value(DateTime(2024, 1, i)),
          ),
        );
      }

      final missing = await database.getMissingEntriesWithLimits(limit: 3);
      expect(missing, hasLength(3));
    });

    test('supports offset after filtering', () async {
      final database = db!;
      const hostId = 'host-1';

      for (var i = 1; i <= 5; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value(hostId),
            counter: Value(i),
            status: Value(SyncSequenceStatus.missing.index),
            createdAt: Value(DateTime(2024, 1, i)),
            updatedAt: Value(DateTime(2024, 1, i)),
          ),
        );
      }

      final missing = await database.getMissingEntriesWithLimits(
        limit: 2,
        offset: 2,
      );
      expect(missing.map((e) => e.counter).toList(), [3, 4]);
    });

    test('respects maxRequestCount', () async {
      final database = db!;
      const hostId = 'host-1';

      // Entry with low request count (should be included)
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(1),
          status: Value(SyncSequenceStatus.missing.index),
          requestCount: const Value(2),
          createdAt: Value(DateTime(2024, 1, 1)),
          updatedAt: Value(DateTime(2024, 1, 1)),
        ),
      );

      // Entry with high request count (should be excluded)
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(2),
          status: Value(SyncSequenceStatus.missing.index),
          requestCount: const Value(15),
          createdAt: Value(DateTime(2024, 1, 2)),
          updatedAt: Value(DateTime(2024, 1, 2)),
        ),
      );

      final missing = await database.getMissingEntriesWithLimits(
        maxRequestCount: 10,
      );
      expect(missing, hasLength(1));
      expect(missing.first.counter, 1);
    });

    test(
      'missing debounce bypass does not bypass the requested retry cooldown',
      () async {
        final database = db!;
        final now = DateTime(2024, 3, 15, 12);

        await database.batchInsertSequenceEntries([
          SyncSequenceLogCompanion(
            hostId: const Value('host-1'),
            counter: const Value(1),
            status: Value(SyncSequenceStatus.missing.index),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
          SyncSequenceLogCompanion(
            hostId: const Value('host-1'),
            counter: const Value(2),
            status: Value(SyncSequenceStatus.requested.index),
            requestCount: const Value(1),
            lastRequestedAt: Value(now.subtract(const Duration(minutes: 59))),
            createdAt: Value(now.subtract(const Duration(days: 1))),
            updatedAt: Value(now.subtract(const Duration(minutes: 59))),
          ),
          SyncSequenceLogCompanion(
            hostId: const Value('host-1'),
            counter: const Value(3),
            status: Value(SyncSequenceStatus.requested.index),
            requestCount: const Value(1),
            lastRequestedAt: Value(now.subtract(const Duration(hours: 1))),
            createdAt: Value(now.subtract(const Duration(days: 1))),
            updatedAt: Value(now.subtract(const Duration(hours: 1))),
          ),
        ]);

        final eligible = await database.getMissingEntriesWithLimits(
          minAge: Duration.zero,
          requestedMinAge: const Duration(hours: 1),
          now: now,
        );

        expect(eligible.map((row) => row.counter), unorderedEquals([1, 3]));
      },
    );

    test(
      'without a request timestamp the cooldown ends exactly one hour after updatedAt',
      () async {
        final database = db!;
        final now = DateTime(2024, 3, 15, 12);
        const cooldown = Duration(hours: 1);
        final cutoff = now.subtract(cooldown);
        await database.batchInsertSequenceEntries([
          for (var i = 0; i < 3; i++)
            SyncSequenceLogCompanion(
              hostId: const Value('host-1'),
              counter: Value(i + 1),
              status: Value(SyncSequenceStatus.requested.index),
              requestCount: const Value(1),
              createdAt: Value(now.subtract(const Duration(days: 1))),
              updatedAt: Value(cutoff.add(Duration(seconds: i - 1))),
            ),
        ]);

        final eligible = await database.getMissingEntriesWithLimits(
          minAge: Duration.zero,
          requestedMinAge: cooldown,
          now: now,
        );

        expect(eligible.map((row) => row.counter), [1, 2]);
      },
    );

    test('combines all limits correctly', () async {
      final database = db!;
      final now = DateTime(2024, 1, 3, 12);

      // Recent entries for host-1 (10 entries)
      for (var i = 1; i <= 10; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value('host-1'),
            counter: Value(i),
            status: Value(SyncSequenceStatus.missing.index),
            createdAt: Value(now.subtract(Duration(hours: i))),
            updatedAt: Value(now.subtract(Duration(hours: i))),
          ),
        );
      }

      // Old entries for host-2 (should be filtered by maxAge)
      for (var i = 1; i <= 5; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value('host-2'),
            counter: Value(i),
            status: Value(SyncSequenceStatus.missing.index),
            createdAt: Value(now.subtract(const Duration(days: 5))),
            updatedAt: Value(now.subtract(const Duration(days: 5))),
          ),
        );
      }

      final missing = await database.getMissingEntriesWithLimits(
        limit: 5,
        maxAge: const Duration(days: 1),
        maxPerHost: 3,
        now: now,
      );

      // Only host-1 entries (maxAge filters host-2)
      // maxPerHost limits to 3
      // overall limit is 5 but maxPerHost restricts to 3
      expect(missing, hasLength(3));
      expect(missing.every((e) => e.hostId == 'host-1'), isTrue);
    });

    test('breaks created_at ties by (host_id, counter), including the '
        'in-memory maxPerHost merge', () async {
      final database = db!;
      final sameSecond = DateTime(2024, 1, 15, 12);
      final shuffled = [
        (hostId: 'host-b', counter: 5),
        (hostId: 'host-a', counter: 8),
        (hostId: 'host-b', counter: 2),
        (hostId: 'host-a', counter: 4),
      ];
      for (final row in shuffled) {
        await _insertSequenceRow(
          database,
          hostId: row.hostId,
          counter: row.counter,
          status: SyncSequenceStatus.missing,
          createdAt: sameSecond,
        );
      }

      // SQL path (no per-host cap).
      final unlimited = await database.getMissingEntriesWithLimits();
      expect(
        unlimited.map((e) => (e.hostId, e.counter)).toList(),
        [('host-a', 4), ('host-a', 8), ('host-b', 2), ('host-b', 5)],
      );

      // In-memory merge path: maxPerHost keeps the first row per host and
      // the merged result stays tuple-ordered.
      final capped = await database.getMissingEntriesWithLimits(
        maxPerHost: 1,
      );
      expect(
        capped.map((e) => (e.hostId, e.counter)).toList(),
        [('host-a', 4), ('host-b', 2)],
      );

      // With both same-second rows of a host surviving the cap, the merge
      // sort has to fall through to the counter tie-breaker.
      final cappedTwo = await database.getMissingEntriesWithLimits(
        maxPerHost: 2,
      );
      expect(
        cappedTwo.map((e) => (e.hostId, e.counter)).toList(),
        [('host-a', 4), ('host-a', 8), ('host-b', 2), ('host-b', 5)],
      );
    });
  });

  group('getMissingEntries ordering Tests', () {
    setUpAll(() async {
      db = SyncDatabase(inMemoryDatabase: true);
    });
    setUp(() async {
      await clearAllSyncTables(db!);
    });
    tearDownAll(() async {
      await db?.close();
    });

    test('breaks created_at ties by (host_id, counter) so LIMIT/OFFSET '
        'sweeps stay stable', () async {
      final database = db!;
      final sameSecond = DateTime(2024, 1, 15, 12);
      final shuffled = [
        (hostId: 'host-b', counter: 7),
        (hostId: 'host-a', counter: 6),
        (hostId: 'host-b', counter: 3),
        (hostId: 'host-a', counter: 1),
      ];
      for (final row in shuffled) {
        await _insertSequenceRow(
          database,
          hostId: row.hostId,
          counter: row.counter,
          status: SyncSequenceStatus.missing,
          createdAt: sameSecond,
        );
      }

      final all = await database.getMissingEntries();
      expect(
        all.map((e) => (e.hostId, e.counter)).toList(),
        [('host-a', 1), ('host-a', 6), ('host-b', 3), ('host-b', 7)],
      );

      final page1 = await database.getMissingEntries(limit: 2);
      final page2 = await database.getMissingEntries(limit: 2, offset: 2);
      expect(
        [...page1, ...page2].map((e) => (e.hostId, e.counter)).toList(),
        all.map((e) => (e.hostId, e.counter)).toList(),
      );
    });

    test('plans on the actionable partial index, not a scan of the whole '
        'log — the manual full-backfill sweep took 4.3 s per page without '
        'it', () async {
      final database = db!;
      for (var i = 0; i < 200; i++) {
        await _insertSequenceRow(
          database,
          hostId: 'host-bulk',
          counter: i,
          status: SyncSequenceStatus.received,
          createdAt: DateTime(2024).add(Duration(minutes: i)),
        );
      }
      await _insertSequenceRow(
        database,
        hostId: 'host-bulk',
        counter: 9999,
        status: SyncSequenceStatus.missing,
        createdAt: DateTime(2024, 2),
      );
      await _insertSequenceRow(
        database,
        hostId: 'host-bulk',
        counter: 9998,
        status: SyncSequenceStatus.requested,
        createdAt: DateTime(2024, 2, 2),
      );

      for (final requestedMinAge in [null, const Duration(hours: 1)]) {
        final capture = SelectPlanCapture();
        final entries = await database.runWithInterceptor(
          () => database.getMissingEntries(
            requestedMinAge: requestedMinAge,
            now: DateTime(2024, 3),
          ),
          interceptor: capture,
        );

        expect(
          capture.formattedPlan,
          contains('idx_sync_sequence_log_actionable_status_'),
          reason: 'requestedMinAge: $requestedMinAge',
        );
        expect(
          capture.formattedPlan,
          isNot(matches(RegExp('SCAN sync_sequence_log(?! USING)'))),
          reason: 'requestedMinAge: $requestedMinAge',
        );
        expect(entries.map((e) => e.counter), [9999, 9998]);
      }
    });
  });

  group('getRequestedEntries Tests', () {
    setUpAll(() async {
      db = SyncDatabase(inMemoryDatabase: true);
    });
    setUp(() async {
      await clearAllSyncTables(db!);
    });
    tearDownAll(() async {
      await db?.close();
    });

    test('returns only entries with requested status', () async {
      final database = db!;
      const hostId = 'host-1';

      // Add entries with different statuses
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(1),
          status: Value(SyncSequenceStatus.received.index),
          createdAt: Value(DateTime(2024, 1, 1)),
          updatedAt: Value(DateTime(2024, 1, 1)),
        ),
      );
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(2),
          status: Value(SyncSequenceStatus.requested.index),
          createdAt: Value(DateTime(2024, 1, 2)),
          updatedAt: Value(DateTime(2024, 1, 2)),
        ),
      );
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(3),
          status: Value(SyncSequenceStatus.missing.index),
          createdAt: Value(DateTime(2024, 1, 3)),
          updatedAt: Value(DateTime(2024, 1, 3)),
        ),
      );
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(4),
          status: Value(SyncSequenceStatus.requested.index),
          createdAt: Value(DateTime(2024, 1, 4)),
          updatedAt: Value(DateTime(2024, 1, 4)),
        ),
      );

      final requested = await database.getRequestedEntries();
      expect(requested, hasLength(2));
      expect(requested.map((e) => e.counter).toSet(), {2, 4});
    });

    test('respects limit parameter', () async {
      final database = db!;
      const hostId = 'host-1';

      // Add 5 requested entries
      for (var i = 1; i <= 5; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value(hostId),
            counter: Value(i),
            status: Value(SyncSequenceStatus.requested.index),
            createdAt: Value(DateTime(2024, 1, i)),
            updatedAt: Value(DateTime(2024, 1, i)),
          ),
        );
      }

      final requested = await database.getRequestedEntries(limit: 2);
      expect(requested, hasLength(2));
    });

    test('supports offset parameter', () async {
      final database = db!;
      const hostId = 'host-1';

      for (var i = 1; i <= 5; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value(hostId),
            counter: Value(i),
            status: Value(SyncSequenceStatus.requested.index),
            createdAt: Value(DateTime(2024, 1, i)),
            updatedAt: Value(DateTime(2024, 1, i)),
          ),
        );
      }

      final requested = await database.getRequestedEntries(limit: 2, offset: 2);
      expect(requested.map((e) => e.counter).toList(), [3, 4]);
    });

    test('returns empty list when no requested entries', () async {
      final database = db!;

      // Only add received entries
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value('host-1'),
          counter: const Value(1),
          status: Value(SyncSequenceStatus.received.index),
          createdAt: Value(DateTime(2024, 1, 1)),
          updatedAt: Value(DateTime(2024, 1, 1)),
        ),
      );

      final requested = await database.getRequestedEntries();
      expect(requested, isEmpty);
    });

    test('orders by createdAt ascending', () async {
      final database = db!;
      const hostId = 'host-1';

      // Add entries in reverse order
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(3),
          status: Value(SyncSequenceStatus.requested.index),
          createdAt: Value(DateTime(2024, 1, 30)),
          updatedAt: Value(DateTime(2024, 1, 30)),
        ),
      );
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(1),
          status: Value(SyncSequenceStatus.requested.index),
          createdAt: Value(DateTime(2024, 1, 10)),
          updatedAt: Value(DateTime(2024, 1, 10)),
        ),
      );
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(2),
          status: Value(SyncSequenceStatus.requested.index),
          createdAt: Value(DateTime(2024, 1, 20)),
          updatedAt: Value(DateTime(2024, 1, 20)),
        ),
      );

      final requested = await database.getRequestedEntries();
      expect(requested, hasLength(3));
      expect(requested[0].counter, 1); // Oldest first
      expect(requested[1].counter, 2);
      expect(requested[2].counter, 3); // Newest last
    });

    test('breaks created_at ties by (host_id, counter) so LIMIT/OFFSET '
        'pages neither skip nor duplicate rows', () async {
      final database = db!;
      // created_at is stored as Unix seconds, so same-second rows are
      // common in production. Insert in shuffled order to prove the
      // ordering comes from the query, not insertion order.
      final sameSecond = DateTime(2024, 1, 15, 12);
      final shuffled = [
        (hostId: 'host-b', counter: 2),
        (hostId: 'host-a', counter: 9),
        (hostId: 'host-b', counter: 1),
        (hostId: 'host-a', counter: 3),
      ];
      for (final row in shuffled) {
        await _insertSequenceRow(
          database,
          hostId: row.hostId,
          counter: row.counter,
          status: SyncSequenceStatus.requested,
          createdAt: sameSecond,
        );
      }

      final all = await database.getRequestedEntries();
      expect(
        all.map((e) => (e.hostId, e.counter)).toList(),
        [('host-a', 3), ('host-a', 9), ('host-b', 1), ('host-b', 2)],
      );

      // Paging through the same data reassembles the full sequence.
      final page1 = await database.getRequestedEntries(limit: 2);
      final page2 = await database.getRequestedEntries(limit: 2, offset: 2);
      expect(
        [...page1, ...page2].map((e) => (e.hostId, e.counter)).toList(),
        all.map((e) => (e.hostId, e.counter)).toList(),
      );
    });

    test('ignores maxRequestCount - returns all requested entries', () async {
      final database = db!;
      const hostId = 'host-1';

      // Add entry with high request count
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(1),
          status: Value(SyncSequenceStatus.requested.index),
          requestCount: const Value(100), // Very high count
          createdAt: Value(DateTime(2024, 1, 1)),
          updatedAt: Value(DateTime(2024, 1, 1)),
        ),
      );

      // Should still return the entry regardless of request count
      final requested = await database.getRequestedEntries();
      expect(requested, hasLength(1));
      expect(requested.first.requestCount, 100);
    });
  });

  // Use the same non-empty log for both empty batches so even an accidental
  // timestamp-only write is visible.
  Future<void> expectEmptyBatchPreservesRows(
    Future<void> Function() runBatch,
  ) async {
    final database = db!;
    final created = DateTime(2024, 1, 1);
    await database.batchInsertSequenceEntries([
      for (final status in [
        SyncSequenceStatus.missing,
        SyncSequenceStatus.requested,
      ])
        SyncSequenceLogCompanion(
          hostId: Value(status.name),
          counter: const Value(1),
          status: Value(status.index),
          requestCount: Value(status == SyncSequenceStatus.missing ? 0 : 4),
          lastRequestedAt: Value(
            status == SyncSequenceStatus.missing ? null : created,
          ),
          createdAt: Value(created),
          updatedAt: Value(created),
        ),
    ]);
    final before = await database.select(database.syncSequenceLog).get();
    expect(before, hasLength(2));
    await runBatch();
    expect(
      await database.select(database.syncSequenceLog).get(),
      unorderedEquals(before),
    );
  }

  group('resetRequestCounts Tests', () {
    setUpAll(() async {
      db = SyncDatabase(inMemoryDatabase: true);
    });
    setUp(() async {
      await clearAllSyncTables(db!);
    });
    tearDownAll(() async {
      await db?.close();
    });

    test('resets request count to zero', () async {
      final database = db!;
      const hostId = 'host-1';
      const counter = 1;

      // Add entry with high request count
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(counter),
          status: Value(SyncSequenceStatus.requested.index),
          requestCount: const Value(10),
          lastRequestedAt: Value(DateTime(2024, 1, 1)),
          createdAt: Value(DateTime(2024, 1, 1)),
          updatedAt: Value(DateTime(2024, 1, 1)),
        ),
      );

      await database.resetRequestCounts([
        (hostId: hostId, counter: counter),
      ]);

      final entry = await database.getEntryByHostAndCounter(hostId, counter);
      expect(entry!.requestCount, 0);
      expect(entry.lastRequestedAt, isNull);
    });

    test('resets multiple entries', () async {
      final database = db!;
      const hostId = 'host-1';

      // Add multiple entries with request counts
      for (var i = 1; i <= 3; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value(hostId),
            counter: Value(i),
            status: Value(SyncSequenceStatus.requested.index),
            requestCount: Value(i * 5), // Different counts
            lastRequestedAt: Value(DateTime(2024, 1, i)),
            createdAt: Value(DateTime(2024, 1, i)),
            updatedAt: Value(DateTime(2024, 1, i)),
          ),
        );
      }

      await database.resetRequestCounts([
        (hostId: hostId, counter: 1),
        (hostId: hostId, counter: 2),
        (hostId: hostId, counter: 3),
      ]);

      for (var i = 1; i <= 3; i++) {
        final entry = await database.getEntryByHostAndCounter(hostId, i);
        expect(entry!.requestCount, 0);
        expect(entry.lastRequestedAt, isNull);
      }
    });

    test('an empty reset preserves every stored row', () async {
      await expectEmptyBatchPreservesRows(() => db!.resetRequestCounts([]));
    });

    test(
      'resets only the selected host and counter, stamping the reset time',
      () async {
        final database = db!;
        final created = DateTime(2024, 1, 1);
        final resetAt = DateTime(2024, 1, 4, 12, 30, 45);
        const target = (hostId: 'host-1', counter: 1);
        await database.batchInsertSequenceEntries([
          for (final key in [
            target,
            (hostId: 'host-1', counter: 2),
            (hostId: 'host-2', counter: 1),
          ])
            SyncSequenceLogCompanion(
              hostId: Value(key.hostId),
              counter: Value(key.counter),
              status: Value(SyncSequenceStatus.requested.index),
              requestCount: const Value(5),
              lastRequestedAt: Value(created),
              createdAt: Value(created),
              updatedAt: Value(created),
            ),
        ]);
        final before = await database.select(database.syncSequenceLog).get();
        expect(before, hasLength(3));

        await withClock(
          Clock.fixed(resetAt),
          () => database.resetRequestCounts([target]),
        );

        final after = await database.select(database.syncSequenceLog).get();
        expect(
          after,
          unorderedEquals([
            for (final row in before)
              if (row.hostId == target.hostId && row.counter == target.counter)
                row.copyWith(
                  requestCount: 0,
                  lastRequestedAt: const Value(null),
                  updatedAt: resetAt,
                )
              else
                row,
          ]),
        );
      },
    );
  });

  group('batchIncrementRequestCounts Tests', () {
    setUpAll(() async {
      db = SyncDatabase(inMemoryDatabase: true);
    });
    setUp(() async {
      await clearAllSyncTables(db!);
    });
    tearDownAll(() async {
      await db?.close();
    });

    test('invalidates sync_sequence_log stream queries (raw SQL declares '
        'its table update explicitly)', () async {
      final database = db!;
      await _insertSequenceRow(
        database,
        hostId: 'host-1',
        counter: 1,
        status: SyncSequenceStatus.missing,
        createdAt: DateTime(2024, 1, 15),
      );

      // Subscribe before the write; resolves only if drift re-runs the
      // watch query after the batch (raw customStatement updates are not
      // inferred automatically, so this hangs without the explicit
      // TableUpdate declaration).
      final updated = database
          .select(database.syncSequenceLog)
          .watch()
          .firstWhere(
            (rows) => rows.any(
              (row) =>
                  row.requestCount == 1 &&
                  row.status == SyncSequenceStatus.requested.index,
            ),
          );

      await database.batchIncrementRequestCounts([
        (hostId: 'host-1', counter: 1),
      ]);

      final rows = await updated;
      expect(rows.single.requestCount, 1);
      expect(rows.single.status, SyncSequenceStatus.requested.index);
    });

    test(
      'does not revert rows that resolved between selection and the batch '
      'write',
      () async {
        final database = db!;
        final base = DateTime(2024, 3, 15, 10);
        await database.batchInsertSequenceEntries([
          SyncSequenceLogCompanion(
            hostId: const Value('host-1'),
            counter: const Value(1),
            status: Value(SyncSequenceStatus.missing.index),
            createdAt: Value(base),
            updatedAt: Value(base),
          ),
          // Resolved while the backfill sweep was preparing its batch.
          SyncSequenceLogCompanion(
            hostId: const Value('host-1'),
            counter: const Value(2),
            entryId: const Value('entry-2'),
            status: Value(SyncSequenceStatus.received.index),
            createdAt: Value(base),
            updatedAt: Value(base),
          ),
        ]);

        await database.batchIncrementRequestCounts([
          (hostId: 'host-1', counter: 1),
          (hostId: 'host-1', counter: 2),
        ]);

        final actionable = await database.getEntryByHostAndCounter(
          'host-1',
          1,
        );
        expect(actionable!.status, SyncSequenceStatus.requested.index);
        expect(actionable.requestCount, 1);

        final resolved = await database.getEntryByHostAndCounter(
          'host-1',
          2,
        );
        // The guard must leave the resolved row untouched.
        expect(resolved!.status, SyncSequenceStatus.received.index);
        expect(resolved.requestCount, 0);
        expect(resolved.lastRequestedAt, isNull);
      },
    );

    test('increments request count for single entry', () async {
      final database = db!;
      const hostId = 'host-1';
      const counter = 1;

      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(counter),
          status: Value(SyncSequenceStatus.missing.index),
          requestCount: const Value(0),
          createdAt: Value(DateTime(2024, 1, 1)),
          updatedAt: Value(DateTime(2024, 1, 1)),
        ),
      );

      await database.batchIncrementRequestCounts([
        (hostId: hostId, counter: counter),
      ]);

      final entry = await database.getEntryByHostAndCounter(hostId, counter);
      expect(entry!.requestCount, 1);
      expect(entry.status, SyncSequenceStatus.requested.index);
      expect(entry.lastRequestedAt, isNotNull);
    });

    test('increments multiple entries in single batch', () async {
      final database = db!;
      const hostId = 'host-1';

      // Add multiple entries
      for (var i = 1; i <= 3; i++) {
        await database.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: const Value(hostId),
            counter: Value(i),
            status: Value(SyncSequenceStatus.missing.index),
            requestCount: const Value(0),
            createdAt: Value(DateTime(2024, 1, i)),
            updatedAt: Value(DateTime(2024, 1, i)),
          ),
        );
      }

      await database.batchIncrementRequestCounts([
        (hostId: hostId, counter: 1),
        (hostId: hostId, counter: 2),
        (hostId: hostId, counter: 3),
      ]);

      for (var i = 1; i <= 3; i++) {
        final entry = await database.getEntryByHostAndCounter(hostId, i);
        expect(entry!.requestCount, 1);
        expect(entry.status, SyncSequenceStatus.requested.index);
        expect(entry.lastRequestedAt, isNotNull);
      }
    });

    test('increments different hosts in single batch', () async {
      final database = db!;

      // Add entries for different hosts
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value('host-1'),
          counter: const Value(1),
          status: Value(SyncSequenceStatus.missing.index),
          requestCount: const Value(5),
          createdAt: Value(DateTime(2024, 1, 1)),
          updatedAt: Value(DateTime(2024, 1, 1)),
        ),
      );
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value('host-2'),
          counter: const Value(1),
          status: Value(SyncSequenceStatus.missing.index),
          requestCount: const Value(3),
          createdAt: Value(DateTime(2024, 1, 1)),
          updatedAt: Value(DateTime(2024, 1, 1)),
        ),
      );

      await database.batchIncrementRequestCounts([
        (hostId: 'host-1', counter: 1),
        (hostId: 'host-2', counter: 1),
      ]);

      final entry1 = await database.getEntryByHostAndCounter('host-1', 1);
      final entry2 = await database.getEntryByHostAndCounter('host-2', 1);
      expect(entry1!.requestCount, 6); // 5 + 1
      expect(entry2!.requestCount, 4); // 3 + 1
    });

    test('an empty increment preserves every stored row', () async {
      await expectEmptyBatchPreservesRows(
        () => db!.batchIncrementRequestCounts([]),
      );
    });

    test('does not affect other entries', () async {
      final database = db!;
      const hostId = 'host-1';

      // Add two entries
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(1),
          status: Value(SyncSequenceStatus.missing.index),
          requestCount: const Value(5),
          createdAt: Value(DateTime(2024, 1, 1)),
          updatedAt: Value(DateTime(2024, 1, 1)),
        ),
      );
      await database.recordSequenceEntry(
        SyncSequenceLogCompanion(
          hostId: const Value(hostId),
          counter: const Value(2),
          status: Value(SyncSequenceStatus.missing.index),
          requestCount: const Value(10),
          createdAt: Value(DateTime(2024, 1, 2)),
          updatedAt: Value(DateTime(2024, 1, 2)),
        ),
      );

      // Only increment counter 1
      await database.batchIncrementRequestCounts([
        (hostId: hostId, counter: 1),
      ]);

      final entry1 = await database.getEntryByHostAndCounter(hostId, 1);
      final entry2 = await database.getEntryByHostAndCounter(hostId, 2);

      expect(entry1!.requestCount, 6); // 5 + 1
      expect(entry2!.requestCount, 10); // Unchanged
      expect(entry2.status, SyncSequenceStatus.missing.index); // Unchanged
    });

    test('sets both retry timestamps to the exact request time', () async {
      final database = db!;
      final created = DateTime(2024, 1, 1);
      final requested = DateTime(2024, 1, 2, 9, 15, 42);
      await _insertSequenceRow(
        database,
        hostId: 'host-1',
        counter: 1,
        status: SyncSequenceStatus.missing,
        createdAt: created,
      );

      await withClock(
        Clock.fixed(requested),
        () => database.batchIncrementRequestCounts([
          (hostId: 'host-1', counter: 1),
        ]),
      );

      final row = await database.select(database.syncSequenceLog).getSingle();
      expect(row.createdAt, created);
      expect(row.updatedAt, requested);
      expect(row.lastRequestedAt, requested);
      expect(row.status, SyncSequenceStatus.requested.index);
      expect(row.requestCount, 1);
    });
  });

  // Property: the bulk UPDATE in `batchIncrementRequestCounts` only touches
  // rows whose `(host_id, counter)` is targeted AND whose status is `missing`
  // or `requested` (the `WHERE ... AND status IN (missing, requested)` guard).
  // For every such matched row, `request_count` must increase by exactly 1
  // and the status must flip to `requested`; every other row — non-targeted
  // rows and targeted-but-ineligible rows — must keep its original
  // `request_count` and status; and targets that address no seeded row must
  // be silently ignored (no insert, no throw).
  //
  // One in-memory DB is opened in this group's setUp and `sync_sequence_log`
  // is truncated at the start of each generated run, so every input starts
  // from a clean table without paying the cost of opening a DB per run.
  group('batchIncrementRequestCounts property', () {
    late SyncDatabase database;

    setUp(() async {
      database = SyncDatabase(inMemoryDatabase: true);
    });
    tearDown(() async {
      await database.close();
    });

    Glados(any.incrementScenario, ExploreConfig(numRuns: 120)).test(
      'increments exactly the matched (present + actionable) targets by 1, '
      'leaves everything else untouched, and ignores absent targets',
      (scenario) async {
        // Start every run from an empty table (shared-DB pattern).
        await database.customStatement('DELETE FROM sync_sequence_log');
        await database.customStatement('DELETE FROM sync_sequence_watermarks');

        // De-duplicate seed rows by their (host_id, counter) key; the table
        // has a unique key on that pair, so later duplicates would be
        // ignored by insertOrIgnore and skew the oracle.
        final seededByKey = <(String, int), _IncrementSeedRow>{};
        for (final row in scenario.rows) {
          seededByKey.putIfAbsent(row.key, () => row);
        }
        final seeded = seededByKey.values.toList();

        final base = DateTime(2024, 3, 15, 10);
        if (seeded.isNotEmpty) {
          await database.batchInsertSequenceEntries([
            for (final row in seeded)
              SyncSequenceLogCompanion(
                hostId: Value(row.hostId),
                counter: Value(row.counter),
                status: Value(row.status.index),
                requestCount: Value(row.requestCount),
                createdAt: Value(base),
                updatedAt: Value(base),
              ),
          ]);
        }

        // De-duplicate targets so the oracle is "matched ⇒ +1" rather than
        // "matched ⇒ +occurrences". (A repeated target would legitimately
        // increment more than once because each batch statement sees the
        // prior write — still status IN (missing, requested) — but we keep
        // the property's oracle to a single, exact increment.)
        final targetKeys = <(String, int)>{
          for (final target in scenario.targets) target.key,
        };

        await database.batchIncrementRequestCounts([
          for (final key in targetKeys) (hostId: key.$1, counter: key.$2),
        ]);

        // No phantom rows: the table holds exactly the seeded keys. Absent
        // targets must not have inserted anything.
        final allRows = await database.select(database.syncSequenceLog).get();
        expect(
          allRows.map((r) => (r.hostId, r.counter)).toSet(),
          seededByKey.keys.toSet(),
        );

        for (final seedRow in seeded) {
          final row = await database.getEntryByHostAndCounter(
            seedRow.hostId,
            seedRow.counter,
          );
          expect(row, isNotNull);

          final wasTargeted = targetKeys.contains(seedRow.key);
          final shouldIncrement = wasTargeted && seedRow.isEligible;

          if (shouldIncrement) {
            expect(
              row!.requestCount,
              seedRow.requestCount + 1,
              reason:
                  'targeted actionable row ${seedRow.key} must increment by 1',
            );
            expect(
              row.status,
              SyncSequenceStatus.requested.index,
              reason:
                  'targeted actionable row ${seedRow.key} must be requested',
            );
            expect(row.lastRequestedAt, isNotNull);
          } else {
            expect(
              row!.requestCount,
              seedRow.requestCount,
              reason:
                  'row ${seedRow.key} (targeted=$wasTargeted, '
                  'eligible=${seedRow.isEligible}) must be unchanged',
            );
            expect(
              row.status,
              seedRow.status.index,
              reason: 'row ${seedRow.key} status must be unchanged',
            );
            // Untouched rows keep their seeded null lastRequestedAt.
            expect(row.lastRequestedAt, isNull);
          }
        }
      },
      tags: 'glados',
    );
  });
}
