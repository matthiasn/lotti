import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/pull_request_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/get_it.dart';

import 'test_utils.dart';

void main() {
  late JournalDb db;
  Directory? previousDirectory;

  // The migration ladder runs once; each test starts clean via clearAllTables.
  // Note: this file deliberately does NOT seed config flags — clearAllTables
  // also resets the in-memory flag cache, so `getConfigFlag('private')`
  // returns the "no flag row" default (false → private hidden), which several
  // tests assert as their precondition.
  setUpAll(() async {
    db = JournalDb(inMemoryDatabase: true);
  });

  setUp(() async {
    if (getIt.isRegistered<Directory>()) {
      previousDirectory = getIt<Directory>();
      await getIt.unregister<Directory>();
    } else {
      previousDirectory = null;
    }
    getIt.registerSingleton<Directory>(Directory.systemTemp);
    await clearAllTables(db);
  });

  tearDown(() async {
    await getIt.unregister<Directory>();
    if (previousDirectory != null) {
      getIt.registerSingleton<Directory>(previousDirectory!);
    }
  });

  tearDownAll(() async {
    await db.close();
  });

  JournalEntity buildTimeEntry({
    required String id,
    required DateTime dateFrom,
    required DateTime dateTo,
    String? categoryId,
    bool deleted = false,
    bool private = false,
    String plainText = 'work',
    String? markdown,
  }) {
    return JournalEntity.journalEntry(
      meta: Metadata(
        id: id,
        createdAt: dateFrom,
        updatedAt: dateFrom,
        dateFrom: dateFrom,
        dateTo: dateTo,
        categoryId: categoryId,
        deletedAt: deleted ? dateTo : null,
        private: private,
      ),
      entryText: EntryText(plainText: plainText, markdown: markdown),
    );
  }

  Future<void> setPrivateFlag({required bool status}) {
    return db.customStatement(
      'INSERT INTO config_flags (name, description, status) '
      "VALUES ('private', 'show private entries', ?) "
      'ON CONFLICT(name) DO UPDATE SET status = excluded.status',
      [if (status) 1 else 0],
    );
  }

  JournalEntity buildTask({
    required String id,
    required DateTime at,
    String? categoryId,
    bool private = false,
    bool deleted = false,
  }) {
    return JournalEntity.task(
      meta: Metadata(
        id: id,
        createdAt: at,
        updatedAt: at,
        dateFrom: at,
        dateTo: at,
        categoryId: categoryId,
        private: private,
        deletedAt: deleted ? at : null,
      ),
      data: TaskData(
        status: TaskStatus.open(
          id: 'status-$id',
          createdAt: at,
          utcOffset: at.timeZoneOffset.inMinutes,
        ),
        dateFrom: at,
        dateTo: at,
        statusHistory: const [],
        title: 'Task $id',
      ),
    );
  }

  Future<void> link({
    required String fromId,
    required String toId,
    bool hidden = false,
  }) {
    final at = DateTime(2024, 3);
    return db.upsertEntryLink(
      EntryLink.basic(
        id: '$fromId-$toId',
        fromId: fromId,
        toId: toId,
        createdAt: at,
        updatedAt: at,
        vectorClock: const VectorClock(<String, int>{}),
        hidden: hidden,
      ),
    );
  }

  group('insightsTimeRows', () {
    test('query plan uses the covering insights time index', () async {
      final planRows = await db
          .customSelect(
            '''
            EXPLAIN QUERY PLAN
            WITH private_flag AS (
              SELECT COALESCE(
                (SELECT status FROM config_flags WHERE name = 'private'),
                FALSE
              ) AS visible
            )
            SELECT
              j.date_from AS date_from,
              j.date_to AS date_to,
              COALESCE(
                (
                  SELECT t.category
                  FROM linked_entries le
                  INNER JOIN journal t ON t.id = le.from_id
                  WHERE le.to_id = j.id
                    AND COALESCE(le.hidden, FALSE) = FALSE
                    AND t.type = 'Task'
                    AND t.deleted = FALSE
                    AND t.category != ''
                    AND COALESCE(t.private, FALSE) IN (FALSE, pf.visible)
                  ORDER BY t.date_from DESC, t.id
                  LIMIT 1
                ),
                NULLIF(j.category, '')
              ) AS category_id
            FROM journal j INDEXED BY idx_journal_insights_time
            CROSS JOIN private_flag pf
            WHERE j.type = 'JournalEntry'
              AND j.deleted = FALSE
              AND j.date_to > ?
              AND j.date_from < ?
              AND j.date_to > j.date_from
              AND COALESCE(j.private, FALSE) IN (FALSE, pf.visible)
            ORDER BY j.date_from
            ''',
            variables: [
              Variable<DateTime>(DateTime(2024, 3)),
              Variable<DateTime>(DateTime(2024, 4)),
            ],
          )
          .get();

      final plan = planRows.map((row) => row.read<String>('detail')).join('\n');
      expect(plan, contains('idx_journal_insights_time'));
      expect(plan, isNot(contains('SCAN j')));
    });

    test(
      'returns spans with entry-own category for unlinked entries',
      () async {
        await db.updateJournalEntity(
          buildTimeEntry(
            id: 'entry-1',
            dateFrom: DateTime(2024, 3, 1, 9),
            dateTo: DateTime(2024, 3, 1, 10, 30),
            categoryId: 'cat-own',
          ),
        );

        final rows = await db.insightsTimeRows(
          start: DateTime(2024, 3),
          end: DateTime(2024, 4),
        );

        expect(rows, hasLength(1));
        expect(rows.single.entryId, 'entry-1');
        expect(rows.single.dateFrom, DateTime(2024, 3, 1, 9));
        expect(rows.single.dateTo, DateTime(2024, 3, 1, 10, 30));
        expect(rows.single.categoryId, 'cat-own');
      },
    );

    test('uncategorized entries resolve to null, not empty string', () async {
      await db.updateJournalEntity(
        buildTimeEntry(
          id: 'entry-1',
          dateFrom: DateTime(2024, 3, 1, 9),
          dateTo: DateTime(2024, 3, 1, 10),
        ),
      );

      final rows = await db.insightsTimeRows(
        start: DateTime(2024, 3),
        end: DateTime(2024, 4),
      );
      expect(rows.single.categoryId, isNull);
    });

    test(
      'linked task category takes precedence over entry-own category',
      () async {
        await db.updateJournalEntity(
          buildTask(
            id: 'task-1',
            at: DateTime(2024, 3),
            categoryId: 'cat-task',
          ),
        );
        await db.updateJournalEntity(
          buildTimeEntry(
            id: 'entry-1',
            dateFrom: DateTime(2024, 3, 1, 9),
            dateTo: DateTime(2024, 3, 1, 10),
            categoryId: 'cat-own',
          ),
        );
        await link(fromId: 'task-1', toId: 'entry-1');

        final rows = await db.insightsTimeRows(
          start: DateTime(2024, 3),
          end: DateTime(2024, 4),
        );
        expect(rows.single.categoryId, 'cat-task');
      },
    );

    test('multiple incoming links yield exactly ONE row — no fan-out '
        'double-counting', () async {
      await db.updateJournalEntity(
        buildTask(id: 'task-a', at: DateTime(2024, 3), categoryId: 'cat-a'),
      );
      await db.updateJournalEntity(
        buildTask(
          id: 'task-b',
          at: DateTime(2024, 3, 2),
          categoryId: 'cat-b',
        ),
      );
      await db.updateJournalEntity(
        buildTimeEntry(
          id: 'entry-1',
          dateFrom: DateTime(2024, 3, 1, 9),
          dateTo: DateTime(2024, 3, 1, 10),
        ),
      );
      await link(fromId: 'task-a', toId: 'entry-1');
      await link(fromId: 'task-b', toId: 'entry-1');

      final rows = await db.insightsTimeRows(
        start: DateTime(2024, 3),
        end: DateTime(2024, 4),
      );

      // One hour of work stays one hour, attributed deterministically to
      // the most recent linked task.
      expect(rows, hasLength(1));
      expect(rows.single.categoryId, 'cat-b');
    });

    test(
      'live zero-duration attribution uses the same latest-task rule',
      () async {
        await db.updateJournalEntity(
          buildTask(
            id: 'task-a',
            at: DateTime(2024, 3),
            categoryId: 'cat-a',
          ),
        );
        await db.updateJournalEntity(
          buildTask(
            id: 'task-b',
            at: DateTime(2024, 3, 2),
            categoryId: 'cat-b',
          ),
        );
        await db.updateJournalEntity(
          buildTimeEntry(
            id: 'running',
            dateFrom: DateTime(2024, 3, 3, 9),
            dateTo: DateTime(2024, 3, 3, 9),
            categoryId: 'entry-category',
          ),
        );
        await link(fromId: 'task-a', toId: 'running');
        await link(fromId: 'task-b', toId: 'running');

        expect(
          await db.insightsTimeCategoryForEntry('running'),
          'cat-b',
        );
      },
    );

    test('hidden links and deleted tasks do not steal attribution', () async {
      await db.updateJournalEntity(
        buildTask(
          id: 'task-hidden',
          at: DateTime(2024, 3, 5),
          categoryId: 'cat-hidden',
        ),
      );
      await db.updateJournalEntity(
        buildTimeEntry(
          id: 'entry-1',
          dateFrom: DateTime(2024, 3, 1, 9),
          dateTo: DateTime(2024, 3, 1, 10),
          categoryId: 'cat-own',
        ),
      );
      await link(fromId: 'task-hidden', toId: 'entry-1', hidden: true);

      final rows = await db.insightsTimeRows(
        start: DateTime(2024, 3),
        end: DateTime(2024, 4),
      );
      expect(rows.single.categoryId, 'cat-own');
    });

    test(
      'uncategorized linked task falls back to entry-own category',
      () async {
        await db.updateJournalEntity(
          buildTask(id: 'task-1', at: DateTime(2024, 3)),
        );
        await db.updateJournalEntity(
          buildTimeEntry(
            id: 'entry-1',
            dateFrom: DateTime(2024, 3, 1, 9),
            dateTo: DateTime(2024, 3, 1, 10),
            categoryId: 'cat-own',
          ),
        );
        await link(fromId: 'task-1', toId: 'entry-1');

        final rows = await db.insightsTimeRows(
          start: DateTime(2024, 3),
          end: DateTime(2024, 4),
        );
        expect(rows.single.categoryId, 'cat-own');
      },
    );

    test(
      'window-edge entries overlap in, fully-outside entries stay out',
      () async {
        // Crosses the window start boundary — must be returned.
        await db.updateJournalEntity(
          buildTimeEntry(
            id: 'entry-edge',
            dateFrom: DateTime(2024, 2, 29, 23),
            dateTo: DateTime(2024, 3, 1, 1),
            categoryId: 'cat',
          ),
        );
        // Entirely before the window — must not be returned.
        await db.updateJournalEntity(
          buildTimeEntry(
            id: 'entry-before',
            dateFrom: DateTime(2024, 2, 28, 9),
            dateTo: DateTime(2024, 2, 28, 10),
            categoryId: 'cat',
          ),
        );
        // Ends exactly at the window start (half-open) — must not be
        // returned.
        await db.updateJournalEntity(
          buildTimeEntry(
            id: 'entry-touching',
            dateFrom: DateTime(2024, 2, 29, 22),
            dateTo: DateTime(2024, 3),
            categoryId: 'cat',
          ),
        );

        final rows = await db.insightsTimeRows(
          start: DateTime(2024, 3),
          end: DateTime(2024, 4),
        );
        expect(rows, hasLength(1));
        expect(rows.single.dateFrom, DateTime(2024, 2, 29, 23));
      },
    );

    test('deleted and zero-duration entries are excluded; tasks and other '
        'types never appear', () async {
      await db.updateJournalEntity(
        buildTimeEntry(
          id: 'entry-deleted',
          dateFrom: DateTime(2024, 3, 1, 9),
          dateTo: DateTime(2024, 3, 1, 10),
          categoryId: 'cat',
          deleted: true,
        ),
      );
      await db.updateJournalEntity(
        buildTimeEntry(
          id: 'entry-zero',
          dateFrom: DateTime(2024, 3, 1, 9),
          dateTo: DateTime(2024, 3, 1, 9),
          categoryId: 'cat',
        ),
      );
      // A task spanning the whole month must not count as tracked time.
      await db.updateJournalEntity(
        buildTask(id: 'task-1', at: DateTime(2024, 3, 1, 9), categoryId: 'c'),
      );

      final rows = await db.insightsTimeRows(
        start: DateTime(2024, 3),
        end: DateTime(2024, 4),
      );
      expect(rows, isEmpty);
    });

    test('short entries are included — no 15-second floor', () async {
      // The legacy workEntriesInDateRange floor was a JournalEntry noise
      // heuristic; a totals dashboard must count everything > 0s.
      await db.updateJournalEntity(
        buildTimeEntry(
          id: 'entry-short',
          dateFrom: DateTime(2024, 3, 1, 9),
          dateTo: DateTime(2024, 3, 1, 9, 0, 5),
          categoryId: 'cat',
        ),
      );
      final rows = await db.insightsTimeRows(
        start: DateTime(2024, 3),
        end: DateTime(2024, 4),
      );
      expect(rows, hasLength(1));
    });

    test('private entries are hidden unless the private flag is on', () async {
      await db.updateJournalEntity(
        buildTimeEntry(
          id: 'entry-private',
          dateFrom: DateTime(2024, 3, 1, 9),
          dateTo: DateTime(2024, 3, 1, 10),
          categoryId: 'cat-secret',
          private: true,
        ),
      );
      await db.updateJournalEntity(
        buildTimeEntry(
          id: 'entry-public',
          dateFrom: DateTime(2024, 3, 1, 11),
          dateTo: DateTime(2024, 3, 1, 12),
          categoryId: 'cat-public',
        ),
      );

      // No flag row at all → private hidden by default.
      var rows = await db.insightsTimeRows(
        start: DateTime(2024, 3),
        end: DateTime(2024, 4),
      );
      expect(rows.map((r) => r.categoryId), ['cat-public']);

      // Flag explicitly off → still hidden.
      await setPrivateFlag(status: false);
      rows = await db.insightsTimeRows(
        start: DateTime(2024, 3),
        end: DateTime(2024, 4),
      );
      expect(rows.map((r) => r.categoryId), ['cat-public']);

      // Flag on → private durations included.
      await setPrivateFlag(status: true);
      rows = await db.insightsTimeRows(
        start: DateTime(2024, 3),
        end: DateTime(2024, 4),
      );
      expect(rows.map((r) => r.categoryId), [
        'cat-secret',
        'cat-public',
      ]);

      // Unless they are not wanted, as where the result has no private switch.
      rows = await db.insightsTimeRows(
        start: DateTime(2024, 3),
        end: DateTime(2024, 4),
        withPrivate: false,
      );
      expect(rows.map((r) => r.categoryId), ['cat-public']);
    });

    test(
      'a hidden private task cannot leak its category into attribution',
      () async {
        await db.updateJournalEntity(
          JournalEntity.task(
            meta: Metadata(
              id: 'task-private',
              createdAt: DateTime(2024, 3),
              updatedAt: DateTime(2024, 3),
              dateFrom: DateTime(2024, 3),
              dateTo: DateTime(2024, 3),
              categoryId: 'cat-secret-task',
              private: true,
            ),
            data: TaskData(
              status: TaskStatus.open(
                id: 'status-task-private',
                createdAt: DateTime(2024, 3),
                utcOffset: 0,
              ),
              dateFrom: DateTime(2024, 3),
              dateTo: DateTime(2024, 3),
              statusHistory: const [],
              title: 'Private task',
            ),
          ),
        );
        await db.updateJournalEntity(
          buildTimeEntry(
            id: 'entry-1',
            dateFrom: DateTime(2024, 3, 1, 9),
            dateTo: DateTime(2024, 3, 1, 10),
            categoryId: 'cat-own',
          ),
        );
        await link(fromId: 'task-private', toId: 'entry-1');

        // Private hidden: the public entry still counts, but attribution
        // falls back to its own category instead of the private task's.
        final rows = await db.insightsTimeRows(
          start: DateTime(2024, 3),
          end: DateTime(2024, 4),
        );
        expect(rows.single.categoryId, 'cat-own');

        // Private visible: the task's category wins again.
        await setPrivateFlag(status: true);
        final visibleRows = await db.insightsTimeRows(
          start: DateTime(2024, 3),
          end: DateTime(2024, 4),
        );
        expect(visibleRows.single.categoryId, 'cat-secret-task');
      },
    );

    test('rows are ordered by date_from ascending', () async {
      await db.updateJournalEntity(
        buildTimeEntry(
          id: 'later',
          dateFrom: DateTime(2024, 3, 2, 9),
          dateTo: DateTime(2024, 3, 2, 10),
        ),
      );
      await db.updateJournalEntity(
        buildTimeEntry(
          id: 'earlier',
          dateFrom: DateTime(2024, 3, 1, 9),
          dateTo: DateTime(2024, 3, 1, 10),
        ),
      );
      final rows = await db.insightsTimeRows(
        start: DateTime(2024, 3),
        end: DateTime(2024, 4),
      );
      expect(rows.first.dateFrom, DateTime(2024, 3, 1, 9));
      expect(rows.last.dateFrom, DateTime(2024, 3, 2, 9));
    });
  });

  group('goalLabelTimeRows', () {
    test(
      'filters by stable label across categories and returns markdown',
      () async {
        final at = DateTime(2024, 3, 1, 9);
        await db.upsertLabelDefinition(
          LabelDefinition(
            id: 'content',
            createdAt: at,
            updatedAt: at,
            name: 'Content',
            color: '#30A46C',
            vectorClock: null,
          ),
        );
        await db.upsertLabelDefinition(
          LabelDefinition(
            id: 'admin',
            createdAt: at,
            updatedAt: at,
            name: 'Admin',
            color: '#AAAAAA',
            vectorClock: null,
          ),
        );
        await db.updateJournalEntity(
          buildTimeEntry(
            id: 'content-a',
            dateFrom: at,
            dateTo: at.add(const Duration(minutes: 45)),
            categoryId: 'writing',
            plainText: 'Drafted three sections',
            markdown: 'Drafted **three** sections',
          ),
        );
        await db.updateJournalEntity(
          buildTimeEntry(
            id: 'content-b',
            dateFrom: at.add(const Duration(hours: 2)),
            dateTo: at.add(const Duration(hours: 2, minutes: 20)),
            categoryId: 'marketing',
            plainText: 'Edited launch copy',
          ),
        );
        await db.updateJournalEntity(
          buildTimeEntry(
            id: 'admin-entry',
            dateFrom: at.add(const Duration(hours: 3)),
            dateTo: at.add(const Duration(hours: 4)),
          ),
        );
        await db.insertLabel('content-a', 'content');
        await db.insertLabel('content-b', 'content');
        await db.insertLabel('admin-entry', 'admin');

        final rows = await db.goalLabelTimeRows(
          start: DateTime(2024, 3),
          end: DateTime(2024, 3, 2),
          labelIds: const {'content'},
        );

        expect(rows.map((row) => row.entryId), ['content-a', 'content-b']);
        expect(rows.map((row) => row.categoryId), ['writing', 'marketing']);
        expect(rows.first.markdown, 'Drafted **three** sections');
        expect(
          rows.last.markdown,
          'Edited launch copy',
          reason:
              'older entries fall back to semantically available plain text',
        );
      },
    );
  });

  group('pullRequestStatRows', () {
    final at = DateTime(2026, 11, 2);

    PullRequestEntry pullRequest(
      String id, {
      int number = 1,
      PullRequestSnapshot? snapshot,
      bool deleted = false,
    }) => PullRequestEntry(
      meta: Metadata(
        id: id,
        createdAt: at,
        updatedAt: at,
        dateFrom: at,
        dateTo: at,
        deletedAt: deleted ? at : null,
      ),
      data: PullRequestData(
        owner: 'penguin',
        repo: 'colony',
        number: number,
        snapshot: snapshot,
      ),
    );

    PullRequestSnapshot snapshot({DateTime? mergedAt}) => PullRequestSnapshot(
      observedAt: DateTime.utc(2026, 11, 3),
      createdAt: DateTime.utc(2026, 11, 2, 9),
      mergedAt: mergedAt,
      title: 'Fish ledger',
      status: mergedAt == null
          ? PullRequestStatus.open
          : PullRequestStatus.merged,
      htmlUrl: 'https://github.com/penguin/colony/pull/1',
      headSha: 'abc',
      headRef: 'feat/fish',
      baseRef: 'main',
      authorLogin: 'pingu',
      additions: 120,
      deletions: 30,
    );

    test(
      'reads the slim snapshot fields once per live holding task',
      () async {
        await db.updateJournalEntity(
          buildTask(id: 'task-a', at: at, categoryId: 'colony'),
        );
        await db.updateJournalEntity(buildTask(id: 'task-b', at: at));
        await db.updateJournalEntity(
          buildTask(id: 'task-gone', at: at, deleted: true),
        );
        await db.updateJournalEntity(
          pullRequest(
            'pr-1',
            snapshot: snapshot(mergedAt: DateTime.utc(2026, 11, 3, 15)),
          ),
        );
        // Never refreshed: no snapshot yet.
        await db.updateJournalEntity(pullRequest('pr-2', number: 2));
        // Unlinked: deleted.
        await db.updateJournalEntity(
          pullRequest('pr-3', number: 3, snapshot: snapshot(), deleted: true),
        );
        // Held by no task.
        await db.updateJournalEntity(
          pullRequest('pr-4', number: 4, snapshot: snapshot()),
        );
        await link(fromId: 'task-a', toId: 'pr-1');
        await link(fromId: 'task-b', toId: 'pr-1');
        await link(fromId: 'task-gone', toId: 'pr-1');
        await link(fromId: 'task-a', toId: 'pr-2');
        await link(fromId: 'task-a', toId: 'pr-3');

        final rows = await db.pullRequestStatRows();

        expect(
          rows.map((row) => (row.entryId, row.taskId, row.taskCategoryId)),
          unorderedEquals([
            ('pr-1', 'task-a', 'colony'),
            ('pr-1', 'task-b', null),
            ('pr-2', 'task-a', 'colony'),
          ]),
        );
        final merged = rows.firstWhere((row) => row.entryId == 'pr-1');
        expect(merged.key, 'penguin/colony#1');
        expect(merged.title, 'Fish ledger');
        expect(merged.authorLogin, 'pingu');
        expect(merged.createdAt, DateTime.utc(2026, 11, 2, 9));
        expect(merged.mergedAt, DateTime.utc(2026, 11, 3, 15));
        expect((merged.additions, merged.deletions), (120, 30));
        final undated = rows.firstWhere((row) => row.entryId == 'pr-2');
        expect(undated.createdAt, isNull);
        expect(undated.title, isNull);
        expect((undated.additions, undated.deletions), (0, 0));
      },
    );

    test(
      'a private task holds its pull requests out while private entries '
      'are hidden',
      () async {
        await db.updateJournalEntity(
          buildTask(id: 'task-secret', at: at, private: true),
        );
        await db.updateJournalEntity(pullRequest('pr-1', snapshot: snapshot()));
        await link(fromId: 'task-secret', toId: 'pr-1');

        await setPrivateFlag(status: false);
        expect(await db.pullRequestStatRows(), isEmpty);

        await setPrivateFlag(status: true);
        expect(
          (await db.pullRequestStatRows()).map((row) => row.entryId),
          ['pr-1'],
        );
      },
    );
  });
}
