// ignore_for_file: avoid_redundant_argument_values
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/journal_db/config_flags.dart';

import 'coalescing_test_utils.dart';

/// [JournalDb] subclass that spies on the protected single-shot query the
/// coalescer delegates to. Counts how many real DB round-trips occur — the
/// coalescer flushes one wave through exactly one call to this method.
class _CountingJournalDb extends JournalDb {
  _CountingJournalDb()
    : super(inMemoryDatabase: true, background: false, readPool: 0);

  int basicLinkQueryCount = 0;
  Set<String>? lastMergedIds;

  @override
  Future<List<EntryLink>> runBasicLinksQueryForIds(Set<String> ids) {
    basicLinkQueryCount += 1;
    lastMergedIds = Set<String>.from(ids);
    return super.runBasicLinksQueryForIds(ids);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _CountingJournalDb db;
  late CoalescingDbBench<_CountingJournalDb> bench;

  setUp(() async {
    bench = await CoalescingDbBench.create(_CountingJournalDb.new);
    db = bench.db;
  });

  tearDown(() => bench.tearDown());

  Future<void> insertBasicLink({
    required String fromId,
    required String toId,
  }) async {
    final link = EntryLink.basic(
      id: 'link-$fromId-$toId',
      fromId: fromId,
      toId: toId,
      createdAt: DateTime(2026, 4, 1),
      updatedAt: DateTime(2026, 4, 1),
      vectorClock: null,
    );
    await db.upsertEntryLink(link);
  }

  group('basicLinksForEntryIds microtask coalescing', () {
    test(
      'two concurrent callers share one DB query and each receives only '
      'the links whose to_id matches its own set',
      () async {
        await insertBasicLink(fromId: 'parent-A', toId: 'child-A');
        await insertBasicLink(fromId: 'parent-B', toId: 'child-B');
        await insertBasicLink(fromId: 'parent-C', toId: 'child-C');
        db.basicLinkQueryCount = 0;

        final futureA = db.basicLinksForEntryIds({'child-A'});
        final futureB = db.basicLinksForEntryIds({'child-B', 'child-C'});

        final resultA = await futureA;
        final resultB = await futureB;

        expect(resultA.map((l) => l.toId), ['child-A']);
        expect(
          resultB.map((l) => l.toId).toSet(),
          {'child-B', 'child-C'},
        );
        expect(db.basicLinkQueryCount, 1);
      },
    );

    test('empty id set short-circuits without issuing a query', () async {
      final result = await db.basicLinksForEntryIds(const <String>{});
      expect(result, isEmpty);
      expect(db.basicLinkQueryCount, 0);
    });

    test('distinct microtask waves issue separate queries', () async {
      await insertBasicLink(fromId: 'p', toId: 'child');

      db.basicLinkQueryCount = 0;

      final first = await db.basicLinksForEntryIds({'child'});
      final second = await db.basicLinksForEntryIds({'child'});

      expect(first.map((l) => l.toId), ['child']);
      expect(second.map((l) => l.toId), ['child']);
      expect(db.basicLinkQueryCount, 2);
    });

    test('RatingLink rows are not returned', () async {
      await insertBasicLink(fromId: 'task-1', toId: 'te-1');
      final rating = EntryLink.rating(
        id: 'rating-link',
        fromId: 'rating-1',
        toId: 'te-1',
        createdAt: DateTime(2026, 4, 1),
        updatedAt: DateTime(2026, 4, 1),
        vectorClock: null,
      );
      await db.upsertEntryLink(rating);

      db.basicLinkQueryCount = 0;
      final links = await db.basicLinksForEntryIds({'te-1'});

      expect(links.map((l) => l.id), ['link-task-1-te-1']);
      expect(db.basicLinkQueryCount, 1);
    });

    test(
      'same id requested twice in one wave issues exactly one query',
      () async {
        await insertBasicLink(fromId: 'p', toId: 'target');
        db.basicLinkQueryCount = 0;

        final results = await Future.wait([
          db.basicLinksForEntryIds({'target'}),
          db.basicLinksForEntryIds({'target'}),
        ]);

        expect(results[0].map((l) => l.toId), ['target']);
        expect(results[1].map((l) => l.toId), ['target']);
        expect(db.basicLinkQueryCount, 1);
      },
    );

    test(
      'a wave far above the bind-variable cap is queried in chunks and still '
      'returns every link exactly once',
      () async {
        // Links sit in the first chunk, across a chunk boundary and in the
        // last one, so a dropped or repeated chunk shows.
        // Above SQLite's 32,766 bind-variable cap (999 before 3.32).
        const total = 33000;
        final ids = {for (var i = 0; i < total; i++) 'te-$i'};
        const linked = ['te-0', 'te-499', 'te-500', 'te-32999'];
        for (final toId in linked) {
          await insertBasicLink(fromId: 'task-$toId', toId: toId);
        }

        final links = await db.basicLinksForEntryIds(ids);

        expect(links.map((l) => l.toId).toList()..sort(), [...linked]..sort());
        expect(db.lastMergedIds, ids);
        expect(db.basicLinkQueryCount, 1);
      },
    );

    test(
      'query error propagates to every caller waiting on the wave',
      () async {
        await db.close();
        final failingDb = _FailingLinksJournalDb();
        final failure = StateError('simulated');
        failingDb.failure = failure;
        await initConfigFlags(failingDb, inMemoryDatabase: true);
        addTearDown(failingDb.close);

        final futures = [
          failingDb.basicLinksForEntryIds({'a'}),
          failingDb.basicLinksForEntryIds({'b'}),
        ];

        // Register expectLater on every future before awaiting: the
        // coalesced wave completes both with the same error in one
        // microtask, so a sequential `await` would leave the second
        // future briefly unhandled.
        await Future.wait([
          for (final f in futures) expectLater(f, throwsA(same(failure))),
        ]);
        expect(failingDb.attempts, 1);
      },
    );
  });
}

/// Subclass whose `runBasicLinksQueryForIds` throws, so the coalescer's
/// error-propagation branch can be covered deterministically.
class _FailingLinksJournalDb extends JournalDb {
  _FailingLinksJournalDb()
    : super(inMemoryDatabase: true, background: false, readPool: 0);

  Object failure = StateError('not set');
  int attempts = 0;

  @override
  Future<List<EntryLink>> runBasicLinksQueryForIds(Set<String> ids) {
    attempts += 1;
    return Future<List<EntryLink>>.error(failure);
  }
}
