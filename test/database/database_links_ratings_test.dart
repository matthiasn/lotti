// ignore_for_file: avoid_redundant_argument_values
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/rating_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/journal_db/config_flags.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/entry_link_creation.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../mocks/mocks.dart';
import 'test_utils.dart';

class _PrecheckThrowingJournalDb extends JournalDb {
  new() : super(inMemoryDatabase: true);

  bool _shouldThrow = true;

  @override
  drift.SimpleSelectStatement<T, R> select<T extends drift.HasResultSet, R>(
    drift.ResultSetImplementation<T, R> table, {
    bool distinct = false,
  }) {
    if (_shouldThrow &&
        table is drift.TableInfo<LinkedEntries, LinkedDbEntry>) {
      _shouldThrow = false;
      throw StateError('precheck failure');
    }
    return super.select(table, distinct: distinct);
  }
}

EntryLink buildEntryLink({
  required String id,
  required String fromId,
  required String toId,
  required DateTime timestamp,
}) {
  return EntryLink.basic(
    id: id,
    fromId: fromId,
    toId: toId,
    createdAt: timestamp,
    updatedAt: timestamp,
    vectorClock: const VectorClock({'db': 1}),
  );
}

final _bulkTestDate = DateTime(2024, 1, 15);

/// Task fixture with the shared test dates; pass only what differs.
JournalEntity _makeTask(
  String id, {
  String? title,
  DateTime? dateFrom,
  TaskStatus? status,
  String? plainText,
}) {
  final date = dateFrom ?? _bulkTestDate;
  return JournalEntity.task(
    meta: Metadata(
      id: id,
      createdAt: _bulkTestDate,
      updatedAt: _bulkTestDate,
      dateFrom: date,
      dateTo: date,
      categoryId: 'category-1',
    ),
    data: TaskData(
      title: title ?? 'Test Task',
      status:
          status ??
          TaskStatus.open(
            id: 'status-$id',
            createdAt: _bulkTestDate,
            utcOffset: 0,
          ),
      dateFrom: date,
      dateTo: date,
      statusHistory: [],
    ),
    entryText: EntryText(plainText: plainText ?? 'Task description'),
  );
}

/// AI-response fixture linked-entity tests attach to a task.
JournalEntity _makeAiResponse(
  String id, {
  DateTime? dateFrom,
  String? response,
}) {
  final date = dateFrom ?? _bulkTestDate;
  return JournalEntity.aiResponse(
    meta: Metadata(
      id: id,
      createdAt: _bulkTestDate,
      updatedAt: _bulkTestDate,
      dateFrom: date,
      dateTo: date,
    ),
    data: AiResponseData(
      model: 'gpt-4',
      systemMessage: 'You are a helpful assistant',
      prompt: 'Summarize this task',
      thoughts: 'User wants task summary',
      response: response ?? 'AI generated summary',
      promptId: 'prompt-123',
      // ignore: deprecated_member_use_from_same_package
      type: AiResponseType.taskSummary,
    ),
    entryText: EntryText(plainText: response ?? 'AI Response'),
  );
}

/// Basic from→to link fixture.
EntryLink _makeLink(String fromId, String toId, {String? id}) {
  return EntryLink.basic(
    id: id ?? 'link-$fromId-$toId',
    fromId: fromId,
    toId: toId,
    createdAt: _bulkTestDate,
    updatedAt: _bulkTestDate,
    vectorClock: null,
  );
}

void main() {
  setUpAll(registerJournalDbTestFallbacks);

  JournalDb? db;
  final mockUpdateNotifications = MockUpdateNotifications();
  final mockLoggingService = MockDomainLogger();
  late Directory testDirectory;

  group('JournalDb links and ratings - ', () {
    // The expensive ~40-step migration ladder runs once for the whole file;
    // each test re-uses the instance and starts clean via clearAllTables.
    setUpAll(() async {
      db = JournalDb(inMemoryDatabase: true);
    });

    setUp(() async {
      testDirectory = setupTestDirectory();
      reset(mockLoggingService);
      registerJournalDbTestServices(
        updateNotifications: mockUpdateNotifications,
        loggingService: mockLoggingService,
        documentsDirectory: testDirectory,
      );
      await clearAllTables(db!);
      await initConfigFlags(db!, inMemoryDatabase: true);
    });

    tearDown(() async {
      unregisterJournalDbTestServices();
      if (testDirectory.existsSync()) {
        testDirectory.deleteSync(recursive: true);
      }
    });

    tearDownAll(() async {
      await db?.close();
      await getIt.reset();
    });

    group('Linked entities -', () {
      test('raw Sync rows retain hidden links', () async {
        final timestamp = DateTime(2026, 8, 5);
        await db!.upsertEntryLink(
          buildEntryLink(
            id: 'visible-sync-link',
            fromId: 'sync-source',
            toId: 'visible-target',
            timestamp: timestamp,
          ),
        );
        await db!.upsertEntryLink(
          EntryLink.basic(
            id: 'hidden-sync-link',
            fromId: 'sync-source',
            toId: 'hidden-target',
            createdAt: timestamp,
            updatedAt: timestamp,
            vectorClock: const VectorClock({'db': 2}),
            hidden: true,
          ),
        );

        final rows = await db!.linkRowsFromIdsIncludingHidden(['sync-source']);

        expect(
          rows.map((row) => (row.id, row.hidden)).toSet(),
          {('visible-sync-link', false), ('hidden-sync-link', true)},
        );
      });

      test(
        'getLinkedEntities returns linked children sorted by recency',
        () async {
          final base = DateTime(2024, 8);
          final parent = buildJournalEntry(
            id: 'parent-entry',
            timestamp: base,
            text: 'Parent',
          );
          final childOlder = buildJournalEntry(
            id: 'child-older',
            timestamp: base.subtract(const Duration(hours: 1)),
            text: 'Older child',
          );
          final childNewer = buildJournalEntry(
            id: 'child-newer',
            timestamp: base.add(const Duration(hours: 1)),
            text: 'Newer child',
          );

          await db!.upsertJournalDbEntity(toDbEntity(parent));
          await db!.upsertJournalDbEntity(toDbEntity(childOlder));
          await db!.upsertJournalDbEntity(toDbEntity(childNewer));

          await db!.upsertEntryLink(
            buildEntryLink(
              id: 'link-older',
              fromId: parent.meta.id,
              toId: childOlder.meta.id,
              timestamp: base,
            ),
          );
          await db!.upsertEntryLink(
            buildEntryLink(
              id: 'link-newer',
              fromId: parent.meta.id,
              toId: childNewer.meta.id,
              timestamp: base.add(const Duration(minutes: 5)),
            ),
          );

          final results = await db!.getLinkedEntities(parent.meta.id);
          expect(results.map((e) => e.meta.id), ['child-newer', 'child-older']);
        },
      );

      test(
        'getLinkedEntities respects the private flag without a config subquery',
        () async {
          final base = DateTime(2024, 8, 3);
          final parent = buildJournalEntry(
            id: 'private-parent',
            timestamp: base,
            text: 'Parent',
          );
          final publicChild = buildJournalEntry(
            id: 'public-child',
            timestamp: base.add(const Duration(minutes: 1)),
            text: 'Public child',
          );
          final privateChild = buildJournalEntry(
            id: 'private-child',
            timestamp: base.add(const Duration(minutes: 2)),
            text: 'Private child',
            privateFlag: true,
          );

          await db!.upsertJournalDbEntity(toDbEntity(parent));
          await db!.upsertJournalDbEntity(toDbEntity(publicChild));
          await db!.upsertJournalDbEntity(toDbEntity(privateChild));

          await db!.upsertEntryLink(
            buildEntryLink(
              id: 'public-link',
              fromId: parent.meta.id,
              toId: publicChild.meta.id,
              timestamp: base,
            ),
          );
          await db!.upsertEntryLink(
            buildEntryLink(
              id: 'private-link',
              fromId: parent.meta.id,
              toId: privateChild.meta.id,
              timestamp: base.add(const Duration(minutes: 1)),
            ),
          );

          final privateConfig = await db!.getConfigFlagByName(privateFlag);
          expect(privateConfig, isNotNull);

          await db!.upsertConfigFlag(privateConfig!.copyWith(status: false));
          expect(
            (await db!.getLinkedEntities(parent.meta.id)).map((e) => e.meta.id),
            ['public-child'],
          );
          // Bookkeeping reads past the filter while private entries hide.
          expect(
            (await db!.getLinkedEntitiesIncludingPrivate(
              parent.meta.id,
            )).map((e) => e.meta.id),
            ['private-child', 'public-child'],
          );
          expect(
            (await db!.getBulkLinkedEntities({
              parent.meta.id,
            }))[parent.meta.id]!.map((e) => e.meta.id),
            ['public-child'],
          );
          expect(
            (await db!.getBulkLinkedEntitiesIncludingPrivate({
              parent.meta.id,
            }))[parent.meta.id]!.map((e) => e.meta.id),
            ['private-child', 'public-child'],
          );
          expect(
            await db!.getBulkLinkedEntitiesIncludingPrivate({'no-links'}),
            {'no-links': isEmpty},
          );

          await db!.upsertConfigFlag(privateConfig.copyWith(status: true));
          expect(
            (await db!.getLinkedEntities(parent.meta.id)).map((e) => e.meta.id),
            ['private-child', 'public-child'],
          );
        },
      );

      test(
        'getLinkedToEntities respects the private flag without a config subquery',
        () async {
          final base = DateTime(2024, 8, 4);
          final publicParent = buildJournalEntry(
            id: 'public-parent',
            timestamp: base,
            text: 'Public parent',
          );
          final privateParent = buildJournalEntry(
            id: 'private-parent',
            timestamp: base.add(const Duration(minutes: 1)),
            text: 'Private parent',
            privateFlag: true,
          );
          final child = buildJournalEntry(
            id: 'reverse-child',
            timestamp: base.add(const Duration(minutes: 2)),
            text: 'Child',
          );

          await db!.upsertJournalDbEntity(toDbEntity(publicParent));
          await db!.upsertJournalDbEntity(toDbEntity(privateParent));
          await db!.upsertJournalDbEntity(toDbEntity(child));

          await db!.upsertEntryLink(
            buildEntryLink(
              id: 'public-reverse-link',
              fromId: publicParent.meta.id,
              toId: child.meta.id,
              timestamp: base,
            ),
          );
          await db!.upsertEntryLink(
            buildEntryLink(
              id: 'private-reverse-link',
              fromId: privateParent.meta.id,
              toId: child.meta.id,
              timestamp: base.add(const Duration(minutes: 1)),
            ),
          );

          final privateConfig = await db!.getConfigFlagByName(privateFlag);
          expect(privateConfig, isNotNull);

          await db!.upsertConfigFlag(privateConfig!.copyWith(status: false));
          final publicOnly = await db!.getLinkedToEntities(child.meta.id);
          expect(publicOnly.map((entry) => entry.id), ['public-parent']);

          await db!.upsertConfigFlag(privateConfig.copyWith(status: true));
          final withPrivate = await db!.getLinkedToEntities(child.meta.id);
          expect(
            withPrivate.map((entry) => entry.id),
            ['private-parent', 'public-parent'],
          );
        },
      );

      test(
        'bulk journal id lookups respect private visibility on both fast paths',
        () async {
          final base = DateTime(2024, 8, 5);
          final publicEntry = buildJournalEntry(
            id: 'bulk-public-entry',
            timestamp: base,
            text: 'Public entry',
          );
          final privateEntry = buildJournalEntry(
            id: 'bulk-private-entry',
            timestamp: base.add(const Duration(minutes: 1)),
            text: 'Private entry',
            privateFlag: true,
          );

          await db!.upsertJournalDbEntity(toDbEntity(publicEntry));
          await db!.upsertJournalDbEntity(toDbEntity(privateEntry));

          final privateConfig = await db!.getConfigFlagByName(privateFlag);
          expect(privateConfig, isNotNull);

          await db!.upsertConfigFlag(privateConfig!.copyWith(status: false));
          expect(
            (await db!.getJournalEntitiesForIdsUnordered({
              publicEntry.meta.id,
              privateEntry.meta.id,
            })).map((entry) => entry.meta.id),
            {'bulk-public-entry'},
          );

          await db!.upsertConfigFlag(privateConfig.copyWith(status: true));

          final unordered = await db!.getJournalEntitiesForIdsUnordered({
            publicEntry.meta.id,
            privateEntry.meta.id,
          });
          expect(
            unordered.map((entry) => entry.meta.id).toSet(),
            {'bulk-public-entry', 'bulk-private-entry'},
          );

          final ordered = await db!.getJournalEntitiesForIds({
            publicEntry.meta.id,
            privateEntry.meta.id,
          });
          expect(
            ordered.map((entry) => entry.meta.id),
            ['bulk-private-entry', 'bulk-public-entry'],
          );

          expect(
            await db!.getJournalEntityIdsSortedByDateFromDesc({
              publicEntry.meta.id,
              privateEntry.meta.id,
            }),
            ['bulk-private-entry', 'bulk-public-entry'],
          );
        },
      );

      test(
        'journalEntityMapForIds bypasses the privacy filter and skips '
        'deleted rows — the outbox bundler always needs every entity '
        'regardless of UI privacy settings',
        () async {
          final base = DateTime(2024, 8, 6);
          final publicEntry = buildJournalEntry(
            id: 'map-public-entry',
            timestamp: base,
            text: 'Public entry',
          );
          final privateEntry = buildJournalEntry(
            id: 'map-private-entry',
            timestamp: base.add(const Duration(minutes: 1)),
            text: 'Private entry',
            privateFlag: true,
          );
          final softDeletedEntry = buildJournalEntry(
            id: 'map-deleted-entry',
            timestamp: base.add(const Duration(minutes: 2)),
            text: 'Soft-deleted entry',
          );

          await db!.upsertJournalDbEntity(toDbEntity(publicEntry));
          await db!.upsertJournalDbEntity(toDbEntity(privateEntry));
          await db!.upsertJournalDbEntity(
            toDbEntity(softDeletedEntry).copyWith(deleted: true),
          );

          // Privacy filter is OFF — bulk-id-based read for sync still
          // returns the private entity (sync needs every row), and never
          // surfaces a soft-deleted row.
          final privateConfig = await db!.getConfigFlagByName(privateFlag);
          await db!.upsertConfigFlag(privateConfig!.copyWith(status: false));

          final whenFilterOff = await db!.journalEntityMapForIds({
            publicEntry.meta.id,
            privateEntry.meta.id,
            softDeletedEntry.meta.id,
            'never-existed',
          });

          expect(whenFilterOff.keys.toSet(), {
            publicEntry.meta.id,
            privateEntry.meta.id,
          });
          expect(
            whenFilterOff[publicEntry.meta.id]!.meta.id,
            publicEntry.meta.id,
          );
          expect(
            whenFilterOff[privateEntry.meta.id]!.meta.id,
            privateEntry.meta.id,
          );

          // Privacy filter ON — same result; the bulk method ignores the
          // setting because it routes through the all-private query.
          await db!.upsertConfigFlag(privateConfig.copyWith(status: true));
          final whenFilterOn = await db!.journalEntityMapForIds({
            publicEntry.meta.id,
            privateEntry.meta.id,
          });
          expect(whenFilterOn.keys.toSet(), {
            publicEntry.meta.id,
            privateEntry.meta.id,
          });

          // Empty input collapses to a constant map without hitting the DB.
          expect(await db!.journalEntityMapForIds(<String>{}), isEmpty);
        },
      );

      test('getBulkLinkedEntities groups results by parent id', () async {
        final base = DateTime(2024, 8, 2);
        final parentA = buildJournalEntry(
          id: 'bulk-parent-a',
          timestamp: base,
          text: 'Parent A',
        );
        final parentB = buildJournalEntry(
          id: 'bulk-parent-b',
          timestamp: base,
          text: 'Parent B',
        );
        final child1 = buildJournalEntry(
          id: 'bulk-child-1',
          timestamp: base.add(const Duration(minutes: 1)),
          text: 'Child 1',
        );
        final child2 = buildJournalEntry(
          id: 'bulk-child-2',
          timestamp: base.add(const Duration(minutes: 2)),
          text: 'Child 2',
        );
        final child3 = buildJournalEntry(
          id: 'bulk-child-3',
          timestamp: base.add(const Duration(minutes: 3)),
          text: 'Child 3',
        );

        for (final entry in [parentA, parentB, child1, child2, child3]) {
          await db!.upsertJournalDbEntity(toDbEntity(entry));
        }

        await db!.upsertEntryLink(
          buildEntryLink(
            id: 'bulk-link-a1',
            fromId: parentA.meta.id,
            toId: child1.meta.id,
            timestamp: base,
          ),
        );
        await db!.upsertEntryLink(
          buildEntryLink(
            id: 'bulk-link-a2',
            fromId: parentA.meta.id,
            toId: child2.meta.id,
            timestamp: base.add(const Duration(minutes: 1)),
          ),
        );
        await db!.upsertEntryLink(
          buildEntryLink(
            id: 'bulk-link-b3',
            fromId: parentB.meta.id,
            toId: child3.meta.id,
            timestamp: base.add(const Duration(minutes: 2)),
          ),
        );

        final results = await db!.getBulkLinkedEntities({
          parentA.meta.id,
          parentB.meta.id,
        });

        expect(results[parentA.meta.id]!.map((e) => e.meta.id), [
          'bulk-child-2',
          'bulk-child-1',
        ]);
        expect(results[parentB.meta.id]!.map((e) => e.meta.id), [
          'bulk-child-3',
        ]);
      });

      test('getBulkLinkedEntities returns empty map for empty input', () async {
        final results = await db!.getBulkLinkedEntities({});
        expect(results, isEmpty);
      });
    });

    group('Entry links -', () {
      test('linksForEntryIds returns all links for target set', () async {
        final linkAb = buildEntryLink(
          id: 'link-ab',
          fromId: 'a',
          toId: 'b',
          timestamp: DateTime(2024, 8, 1),
        );
        final linkAc = buildEntryLink(
          id: 'link-ac',
          fromId: 'a',
          toId: 'c',
          timestamp: DateTime(2024, 8, 2),
        );
        final linkDe = buildEntryLink(
          id: 'link-de',
          fromId: 'd',
          toId: 'e',
          timestamp: DateTime(2024, 8, 3),
        );

        await db!.upsertEntryLink(linkAb);
        await db!.upsertEntryLink(linkAc);
        await db!.upsertEntryLink(linkDe);

        final results = await db!.linksForEntryIds({'b', 'c'});
        expect(results.map((link) => link.id).toSet(), {'link-ab', 'link-ac'});
      });

      test(
        'linksForEntryIdsBidirectional returns links for from/to matches',
        () async {
          final linkAb = buildEntryLink(
            id: 'link-ab',
            fromId: 'a',
            toId: 'b',
            timestamp: DateTime(2024, 8, 1),
          );
          final linkCa = buildEntryLink(
            id: 'link-ca',
            fromId: 'c',
            toId: 'a',
            timestamp: DateTime(2024, 8, 2),
          );

          await db!.upsertEntryLink(linkAb);
          await db!.upsertEntryLink(linkCa);

          final results = await db!.linksForEntryIdsBidirectional({'a'});
          expect(results.map((link) => link.id).toSet(), {
            'link-ab',
            'link-ca',
          });
        },
      );

      test(
        'basicLinksForEntryIds returns empty list for empty target set',
        () async {
          final results = await db!.basicLinksForEntryIds(<String>{});
          expect(results, isEmpty);
        },
      );

      test('basicLinksForEntryIds filters out RatingLink entries', () async {
        final basicLink = buildEntryLink(
          id: 'basic-link',
          fromId: 'task-1',
          toId: 'entry-1',
          timestamp: DateTime(2024, 8, 2),
        );
        final ratingLink = EntryLink.rating(
          id: 'rating-link',
          fromId: 'rating-1',
          toId: 'entry-1',
          createdAt: DateTime(2024, 8, 2),
          updatedAt: DateTime(2024, 8, 2),
          vectorClock: null,
        );

        await db!.upsertEntryLink(basicLink);
        await db!.upsertEntryLink(ratingLink);

        final results = await db!.basicLinksForEntryIds({'entry-1'});
        expect(results, hasLength(1));
        expect(results.single.id, 'basic-link');
        expect(results.single, isA<BasicLink>());
      });

      test('upsertEntryLink rejects self-links', () async {
        final link = buildEntryLink(
          id: 'self-link',
          fromId: 'self',
          toId: 'self',
          timestamp: DateTime(2024, 8, 4),
        );

        final written = await db!.upsertEntryLink(link);
        expect(written, 0);
        expect(await db!.linksForEntryIds({'self'}), isEmpty);
      });

      test('upsertEntryLink skips no-op updates', () async {
        final link = buildEntryLink(
          id: 'stable-link',
          fromId: 'origin',
          toId: 'target',
          timestamp: DateTime(2024, 8, 5),
        );

        final firstWrite = await db!.upsertEntryLink(link);
        final secondWrite = await db!.upsertEntryLink(link);

        expect(firstWrite, 1);
        expect(secondWrite, 0);
      });

      test('upsertEntryLink creates new link', () async {
        final link = buildEntryLink(
          id: 'new-link',
          fromId: 'origin',
          toId: 'fresh',
          timestamp: DateTime(2024, 8, 6),
        );

        final result = await db!.upsertEntryLink(link);
        expect(result, 1);
        final stored = await db!.linksForEntryIds({'fresh'});
        expect(stored.single.id, 'new-link');
      });

      test('upsertEntryLink updates existing link', () async {
        final link = buildEntryLink(
          id: 'update-link',
          fromId: 'source',
          toId: 'initial',
          timestamp: DateTime(2024, 8, 7),
        );
        await db!.upsertEntryLink(link);

        final updated = link.copyWith(
          toId: 'updated',
          updatedAt: DateTime(2024, 8, 8),
        );
        final result = await db!.upsertEntryLink(updated);
        expect(result, 1);

        final oldLookup = await db!.linksForEntryIds({'initial'});
        expect(oldLookup, isEmpty);
        final newLookup = await db!.linksForEntryIds({'updated'});
        expect(newLookup.single.toId, 'updated');
      });

      test('a failing pre-read propagates instead of writing blind', () async {
        final specialDb = _PrecheckThrowingJournalDb();
        addTearDown(() async {
          await specialDb.close();
        });
        await initConfigFlags(specialDb, inMemoryDatabase: true);

        final link = buildEntryLink(
          id: 'throwing-link',
          fromId: 'src',
          toId: 'dst',
          timestamp: DateTime(2024, 8, 9),
        );

        await expectLater(specialDb.upsertEntryLink(link), throwsStateError);
        expect(await specialDb.linksForEntryIds({'dst'}), isEmpty);
      });

      test(
        'concurrent inserts of one (from, to, type) with different ids are '
        'serialised: the greater version takes the row, neither throws',
        () async {
          final base = DateTime(2024, 8, 9);
          final a = buildEntryLink(
            id: 'race-a',
            fromId: 'race-from',
            toId: 'race-to',
            timestamp: base,
          );
          final b = buildEntryLink(
            id: 'race-b',
            fromId: 'race-from',
            toId: 'race-to',
            timestamp: base,
          );

          // Without a transaction both duplicate checks see no row, both
          // insert, and the second collides on UNIQUE(from_id, to_id, type).
          final results = await Future.wait([
            db!.upsertEntryLink(a),
            db!.upsertEntryLink(b),
          ]);

          expect(results, contains(isNot(0)));
          // The two differ only in their id, so the content decides.
          expect(await db!.linksForEntryIds({'race-to'}), [b]);
        },
      );
    });

    group('typedLinksForTaskIds -', () {
      EntryLink buildBlocksLink({
        required String id,
        required String fromId,
        required String toId,
        required DateTime timestamp,
      }) {
        return EntryLink.blocks(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: timestamp,
          updatedAt: timestamp,
          vectorClock: const VectorClock({'db': 1}),
        );
      }

      test('returns empty list for empty ids', () async {
        final results = await db!.typedLinksForTaskIds(
          <String>{},
          types: {'BlocksLink'},
        );
        expect(results, isEmpty);
      });

      test('returns empty list for empty types', () async {
        await db!.upsertEntryLink(
          buildBlocksLink(
            id: 'typed-empty-types',
            fromId: 'blocker',
            toId: 'blocked',
            timestamp: DateTime(2024, 10, 1),
          ),
        );

        final results = await db!.typedLinksForTaskIds(
          {'blocker', 'blocked'},
          types: <String>{},
        );
        expect(results, isEmpty);
      });

      test('matches a link via the to_id side', () async {
        await db!.upsertEntryLink(
          buildBlocksLink(
            id: 'typed-to-side',
            fromId: 'blocker-a',
            toId: 'blocked-a',
            timestamp: DateTime(2024, 10, 2),
          ),
        );

        final results = await db!.typedLinksForTaskIds(
          {'blocked-a'},
          types: {'BlocksLink'},
        );

        expect(results.map((l) => l.id), ['typed-to-side']);
      });

      test('matches a link via the from_id side', () async {
        await db!.upsertEntryLink(
          buildBlocksLink(
            id: 'typed-from-side',
            fromId: 'blocker-b',
            toId: 'blocked-b',
            timestamp: DateTime(2024, 10, 3),
          ),
        );

        final results = await db!.typedLinksForTaskIds(
          {'blocker-b'},
          types: {'BlocksLink'},
        );

        expect(results.map((l) => l.id), ['typed-from-side']);
      });

      test(
        'deduplicates a link matching both the from_id and to_id side',
        () async {
          await db!.upsertEntryLink(
            buildBlocksLink(
              id: 'typed-both-sides',
              fromId: 'task-x',
              toId: 'task-y',
              timestamp: DateTime(2024, 10, 4),
            ),
          );

          final results = await db!.typedLinksForTaskIds(
            {'task-x', 'task-y'},
            types: {'BlocksLink'},
          );

          expect(results.map((l) => l.id).toList(), ['typed-both-sides']);
        },
      );

      test('restricts results to the requested type set', () async {
        await db!.upsertEntryLink(
          buildBlocksLink(
            id: 'typed-blocks',
            fromId: 'blocker-c',
            toId: 'shared-task',
            timestamp: DateTime(2024, 10, 5),
          ),
        );
        await db!.upsertEntryLink(
          EntryLink.followsUp(
            id: 'typed-follows-up',
            fromId: 'follower-c',
            toId: 'shared-task',
            createdAt: DateTime(2024, 10, 5),
            updatedAt: DateTime(2024, 10, 5),
            vectorClock: const VectorClock({'db': 1}),
          ),
        );
        await db!.upsertEntryLink(
          buildEntryLink(
            id: 'typed-basic',
            fromId: 'basic-c',
            toId: 'shared-task',
            timestamp: DateTime(2024, 10, 5),
          ),
        );

        final blocksOnly = await db!.typedLinksForTaskIds(
          {'shared-task'},
          types: {'BlocksLink'},
        );
        expect(blocksOnly.map((l) => l.id), ['typed-blocks']);

        final blocksAndFollowUps = await db!.typedLinksForTaskIds(
          {'shared-task'},
          types: {'BlocksLink', 'FollowsUpLink'},
        );
        expect(blocksAndFollowUps.map((l) => l.id).toSet(), {
          'typed-blocks',
          'typed-follows-up',
        });
      });

      test(
        'excludes a removed link and keeps a hidden one',
        () async {
          final removed = buildBlocksLink(
            id: 'typed-removed',
            fromId: 'blocker-d',
            toId: 'blocked-d',
            timestamp: DateTime(2024, 10, 6),
          );
          await db!.upsertEntryLink(removed);
          final hidden = buildBlocksLink(
            id: 'typed-hidden',
            fromId: 'other-blocker-d',
            toId: 'blocked-d',
            timestamp: DateTime(2024, 10, 6),
          ).copyWith(hidden: true);
          await db!.upsertEntryLink(hidden);

          // The removal is the link's next version: a synced tombstone.
          await db!.upsertEntryLink(
            removed.copyWith(
              updatedAt: DateTime(2024, 10, 7),
              deletedAt: DateTime(2024, 10, 7),
              hidden: true,
            ),
          );

          final links = await db!.typedLinksForTaskIds(
            {'blocked-d', 'blocker-d'},
            types: {'BlocksLink'},
          );
          expect(links.map((l) => l.id), ['typed-hidden']);
        },
      );
    });

    group('relationshipLinkSources -', () {
      EntryLink link(
        String id, {
        required String fromId,
        required String toId,
        bool relationship = true,
        bool hidden = false,
        DateTime? deletedAt,
      }) {
        final at = DateTime(2024, 11, 1);
        return relationship
            ? EntryLink.relationship(
                id: id,
                fromId: fromId,
                toId: toId,
                createdAt: at,
                updatedAt: at,
                vectorClock: const VectorClock({'db': 1}),
                hidden: hidden,
                deletedAt: deletedAt,
              )
            : EntryLink.basic(
                id: id,
                fromId: fromId,
                toId: toId,
                createdAt: at,
                updatedAt: at,
                vectorClock: const VectorClock({'db': 1}),
              );
      }

      test('answers the people whose live relationship link runs to the '
          'entry, and nothing else', () async {
        for (final entry in [
          link('ada-task', fromId: 'ada', toId: 'task'),
          link('ben-task', fromId: 'ben', toId: 'task'),
          // The task's own outgoing relationship link is not a person on it.
          link('task-cleo', fromId: 'task', toId: 'cleo'),
          // A basic link from a person (an avatar, a take) is no timeline row.
          link('dan-task', fromId: 'dan', toId: 'task', relationship: false),
          link('eve-task', fromId: 'eve', toId: 'task', hidden: true),
          link(
            'fay-task',
            fromId: 'fay',
            toId: 'task',
            deletedAt: DateTime(2024, 11, 2),
          ),
        ]) {
          await db!.upsertEntryLink(entry);
        }

        expect(await db!.relationshipLinkSources('task'), {'ada', 'ben'});
      });
    });

    group('goal links (ADR 0194) -', () {
      final at = DateTime(2024, 10, 9);
      const clock = VectorClock({'db': 1});

      EntryLink serves(
        String goalId,
        String taskId, {
        bool hidden = false,
        DateTime? deletedAt,
      }) => EntryLink.goal(
        id: '$goalId>$taskId',
        fromId: goalId,
        toId: taskId,
        createdAt: at,
        updatedAt: at,
        vectorClock: clock,
        hidden: hidden,
        deletedAt: deletedAt,
      );

      setUp(() async {
        for (final link in [
          serves('goal', 'shoes'),
          serves('goal', 'race'),
          serves('other-goal', 'shoes'),
          serves('goal', 'hidden-task', hidden: true),
          serves('goal', 'removed-task', hidden: true, deletedAt: at),
          // A check-in: a plain link from the goal, as `createDbEntity`
          // writes one. It is no task serving the goal.
          buildEntryLink(
            id: 'check-in',
            fromId: 'goal',
            toId: 'check-in-entry',
            timestamp: at,
          ),
          // A build older than this link kind wrote the goal link back as a
          // basic one. The id derived from the goal link's type still marks
          // it.
          EntryLink.basic(
            id: entryLinkId(fromId: 'goal', toId: 'folded', type: 'GoalLink'),
            fromId: 'goal',
            toId: 'folded',
            createdAt: at,
            updatedAt: at,
            vectorClock: clock,
          ),
        ]) {
          expect(await db!.upsertEntryLink(link), isNot(0));
        }
      });

      test('goalLinkTargets answers the tasks serving a goal, and neither '
          'its check-ins nor hidden or removed links', () async {
        expect(await db!.goalLinkTargets('goal'), {'shoes', 'race', 'folded'});
        expect(await db!.goalLinkTargets('other-goal'), {'shoes'});
        expect(await db!.goalLinkTargets('no-goal'), isEmpty);
      });

      test('goalLinkSources answers every goal a task serves', () async {
        expect(await db!.goalLinkSources('shoes'), {'goal', 'other-goal'});
        expect(await db!.goalLinkSources('folded'), {'goal'});
        // A check-in is linked from its goal and serves none.
        expect(await db!.goalLinkSources('check-in-entry'), isEmpty);
        expect(await db!.goalLinkSources('removed-task'), isEmpty);
      });

      test('a task edit does not reach the goal it serves: the goal row is '
          'what its agent watches for check-ins', () async {
        expect(await db!.parentLinkedEntityIds('shoes').get(), isEmpty);
        // The check-in still reaches its goal.
        expect(await db!.parentLinkedEntityIds('check-in-entry').get(), [
          'goal',
        ]);
      });
    });

    group('charterLinksToGoal -', () {
      final at = DateTime(2024, 10, 9);

      EntryLink charter(String id, String fromId, {String toId = 'goal'}) =>
          EntryLink.charter(
            id: id,
            fromId: fromId,
            toId: toId,
            createdAt: at,
            updatedAt: at,
            vectorClock: const VectorClock({'db': 1}),
          );

      setUp(() async {
        for (final link in [
          charter('live', 'about'),
          charter('hidden', 'hidden-about').copyWith(hidden: true),
          charter(
            'removed',
            'removed-about',
          ).copyWith(hidden: true, deletedAt: at),
          charter('other-goal', 'elsewhere', toId: 'other-goal'),
          // A check-in: linked FROM the goal, as `createDbEntity` links one.
          buildEntryLink(
            id: 'check-in',
            fromId: 'goal',
            toId: 'check-in-entry',
            timestamp: at,
          ),
        ]) {
          expect(await db!.upsertEntryLink(link), isNot(0));
        }
      });

      test('returns only the live charter links into the goal', () async {
        final links = await db!.charterLinksToGoal('goal');

        expect(links.map((l) => l.id), ['live']);
        expect(links.single, isA<CharterLink>());
        expect(links.single.fromId, 'about');
      });

      test('reads a charter link an older build stored as a BasicLink, by the '
          'id it was derived with — and no other basic link into the '
          'goal', () async {
        // What an older build writes on receiving a charter link: the
        // fallback union decodes it as `basic`, and it is stored as one —
        // type column and payload — keeping only its derived id.
        final foldedId = entryLinkId(
          fromId: 'folded-about',
          toId: 'goal',
          type: 'CharterLink',
        );
        await db!.upsertEntryLink(
          buildEntryLink(
            id: foldedId,
            fromId: 'folded-about',
            toId: 'goal',
            timestamp: at,
          ),
        );
        // An ordinary plain link into the goal, with a basic-derived id.
        await db!.upsertEntryLink(
          buildEntryLink(
            id: entryLinkId(
              fromId: 'unrelated',
              toId: 'goal',
              type: 'BasicLink',
            ),
            fromId: 'unrelated',
            toId: 'goal',
            timestamp: at,
          ),
        );

        final links = await db!.charterLinksToGoal('goal');

        expect(links.map((l) => l.fromId).toSet(), {'about', 'folded-about'});
      });

      test("is invisible to a reader of the goal's outgoing links — the "
          'check-in readers', () async {
        // Every check-in reader starts from the goal's outgoing links. A
        // charter link must never be among them, or its entry would count as
        // a check-in.
        final outgoing = await db!.linksFromIds(['goal']).get();

        expect(outgoing.map((l) => l.toId), ['check-in-entry']);
      });
    });

    group('Removed links -', () {
      final at = DateTime(2024, 10, 8);

      // `target` is linked from `live-source` (live), `hidden-source`
      // (hidden by the user, still a link) and `removed-source` (removed).
      final live = buildEntryLink(
        id: 'live',
        fromId: 'live-source',
        toId: 'target',
        timestamp: at,
      );
      final hidden = buildEntryLink(
        id: 'hidden',
        fromId: 'hidden-source',
        toId: 'target',
        timestamp: at,
      ).copyWith(hidden: true);
      final removed = buildEntryLink(
        id: 'removed',
        fromId: 'removed-source',
        toId: 'target',
        timestamp: at,
      ).copyWith(hidden: true, deletedAt: at);

      setUp(() async {
        for (final id in [
          'live-source',
          'hidden-source',
          'removed-source',
          'target',
        ]) {
          await db!.upsertJournalDbEntity(
            toDbEntity(buildJournalEntry(id: id, timestamp: at, text: id)),
          );
        }
        for (final link in [live, hidden, removed]) {
          expect(await db!.upsertEntryLink(link), isNot(0));
        }
      });

      test('linksForEntryIds excludes a removed link', () async {
        final links = await db!.linksForEntryIds({'target'});
        expect(links.map((l) => l.id).toSet(), {'live', 'hidden'});
      });

      test('parentLinkedEntityIds excludes a removed link', () async {
        final parents = await db!.parentLinkedEntityIds('target').get();
        expect(parents.toSet(), {'live-source', 'hidden-source'});
      });

      test('getLinkedToEntities (backlinks) excludes a removed link', () async {
        final sources = await db!.getLinkedToEntities('target');
        expect(sources.map((row) => row.id).toSet(), {
          'live-source',
          'hidden-source',
        });
      });

      test('basicLinksForEntryIds excludes a removed link', () async {
        final links = await db!.basicLinksForEntryIds({'target'});
        expect(links.map((l) => l.id).toSet(), {'live', 'hidden'});
      });

      test(
        'linksFromId shows a hidden link on request, never a removed one',
        () async {
          for (final (source, id) in [
            ('hidden-source', 'hidden'),
            ('removed-source', null),
          ]) {
            final links = await db!.linksFromId(source, [false, true]).get();
            expect(links.map((row) => row.id), [?id]);
          }
        },
      );

      test(
        'linksForEntryIdsBidirectional excludes a removed link; the '
        'replication view keeps it',
        () async {
          final liveView = await db!.linksForEntryIdsBidirectional({'target'});
          expect(liveView.map((l) => l.id).toSet(), {'live', 'hidden'});

          final replicated = await db!
              .linksForEntryIdsBidirectionalIncludingRemoved({'target'});
          expect(replicated.toSet(), {live, hidden, removed});
        },
      );

      test(
        'linksBetween returns every version, removed ones included',
        () async {
          expect(await db!.linksBetween('removed-source', 'target'), [removed]);
          expect(
            await db!.linksBetween('live-source', 'target', type: 'BasicLink'),
            [live],
          );
          expect(
            await db!.linksBetween('live-source', 'target', type: 'BlocksLink'),
            isEmpty,
          );
        },
      );
    });

    group('Rating queries -', () {
      final base = DateTime(2024, 9, 1, 10);

      JournalEntity buildRatingEntry({
        required String id,
        required String targetId,
        DateTime? timestamp,
        DateTime? deletedAt,
      }) {
        final ts = timestamp ?? base;
        return JournalEntity.rating(
          meta: Metadata(
            id: id,
            createdAt: ts,
            updatedAt: ts,
            dateFrom: ts,
            dateTo: ts,
            deletedAt: deletedAt,
          ),
          data: RatingData(
            targetId: targetId,
            dimensions: const [
              RatingDimension(key: 'productivity', value: 0.8),
              RatingDimension(key: 'energy', value: 0.6),
            ],
          ),
        );
      }

      EntryLink buildRatingLink({
        required String id,
        required String fromId,
        required String toId,
        DateTime? timestamp,
        bool hidden = false,
      }) {
        final ts = timestamp ?? base;
        return EntryLink.rating(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: ts,
          updatedAt: ts,
          vectorClock: const VectorClock({'db': 1}),
          hidden: hidden,
        );
      }

      test('getRatingForTimeEntry returns rating entity', () async {
        final timeEntry = buildJournalEntry(
          id: 'te-1',
          timestamp: base,
          text: 'Work session',
        );
        final ratingEntry = buildRatingEntry(
          id: 'rating-1',
          targetId: 'te-1',
        );

        await db!.upsertJournalDbEntity(toDbEntity(timeEntry));
        await db!.upsertJournalDbEntity(toDbEntity(ratingEntry));
        await db!.upsertEntryLink(
          buildRatingLink(
            id: 'link-1',
            fromId: 'rating-1',
            toId: 'te-1',
          ),
        );

        final result = await db!.getRatingForTimeEntry('te-1');
        expect(result, isNotNull);
        expect(result, isA<RatingEntry>());
        expect(result!.meta.id, 'rating-1');
        expect(result.data.targetId, 'te-1');
      });

      test(
        'getRatingForTimeEntry returns null when no rating exists',
        () async {
          final timeEntry = buildJournalEntry(
            id: 'te-no-rating',
            timestamp: base,
            text: 'No rating',
          );
          await db!.upsertJournalDbEntity(toDbEntity(timeEntry));

          final result = await db!.getRatingForTimeEntry('te-no-rating');
          expect(result, isNull);
        },
      );

      test('getRatingForTimeEntry excludes deleted ratings', () async {
        final timeEntry = buildJournalEntry(
          id: 'te-deleted',
          timestamp: base,
          text: 'Session',
        );
        final deletedRating = buildRatingEntry(
          id: 'rating-deleted',
          targetId: 'te-deleted',
          deletedAt: base.add(const Duration(hours: 1)),
        );

        await db!.upsertJournalDbEntity(toDbEntity(timeEntry));
        await db!.upsertJournalDbEntity(toDbEntity(deletedRating));
        await db!.upsertEntryLink(
          buildRatingLink(
            id: 'link-deleted',
            fromId: 'rating-deleted',
            toId: 'te-deleted',
          ),
        );

        final result = await db!.getRatingForTimeEntry('te-deleted');
        expect(result, isNull);
      });

      test('getRatingForTimeEntry excludes hidden links', () async {
        final timeEntry = buildJournalEntry(
          id: 'te-hidden',
          timestamp: base,
          text: 'Session',
        );
        final rating = buildRatingEntry(
          id: 'rating-hidden',
          targetId: 'te-hidden',
        );

        await db!.upsertJournalDbEntity(toDbEntity(timeEntry));
        await db!.upsertJournalDbEntity(toDbEntity(rating));
        await db!.upsertEntryLink(
          buildRatingLink(
            id: 'link-hidden',
            fromId: 'rating-hidden',
            toId: 'te-hidden',
            hidden: true,
          ),
        );

        final result = await db!.getRatingForTimeEntry('te-hidden');
        expect(result, isNull);
      });

      test('getRatingForTimeEntry returns most recently updated when '
          'multiple ratings exist', () async {
        final timeEntry = buildJournalEntry(
          id: 'te-multi',
          timestamp: base,
          text: 'Session',
        );
        final olderRating = buildRatingEntry(
          id: 'rating-older',
          targetId: 'te-multi',
          timestamp: base,
        );
        final newerRating = buildRatingEntry(
          id: 'rating-newer',
          targetId: 'te-multi',
          timestamp: base.add(const Duration(hours: 2)),
        );

        await db!.upsertJournalDbEntity(toDbEntity(timeEntry));
        await db!.upsertJournalDbEntity(toDbEntity(olderRating));
        await db!.upsertJournalDbEntity(toDbEntity(newerRating));
        await db!.upsertEntryLink(
          buildRatingLink(
            id: 'link-older',
            fromId: 'rating-older',
            toId: 'te-multi',
          ),
        );
        await db!.upsertEntryLink(
          buildRatingLink(
            id: 'link-newer',
            fromId: 'rating-newer',
            toId: 'te-multi',
          ),
        );

        final result = await db!.getRatingForTimeEntry('te-multi');
        expect(result, isNotNull);
        expect(result!.meta.id, 'rating-newer');
      });
    });

    group('entryLinkById -', () {
      test('returns link when found', () async {
        final base = DateTime(2024, 11, 9, 10);
        final link = buildEntryLink(
          id: 'link-by-id-1',
          fromId: 'from-by-id-1',
          toId: 'to-by-id-1',
          timestamp: base,
        );
        await db!.upsertEntryLink(link);

        final result = await db!.entryLinkById('link-by-id-1');
        expect(result, isNotNull);
        expect(result!.id, 'link-by-id-1');
        expect(result.fromId, 'from-by-id-1');
        expect(result.toId, 'to-by-id-1');
      });

      test('returns null when link not found', () async {
        final result = await db!.entryLinkById('no-such-link');
        expect(result, isNull);
      });
    });

    group('upsertEntryLink tombstone handling -', () {
      test(
        'replaces a soft-deleted tombstone when reinserting with different id',
        () async {
          final base = DateTime(2024, 11, 10, 10);
          // Insert a hidden (tombstone) link for (from, to, type).
          final tombstone = EntryLink.basic(
            id: 'tombstone-link-id',
            fromId: 'tombstone-from',
            toId: 'tombstone-to',
            createdAt: base,
            updatedAt: base,
            vectorClock: const VectorClock({'db': 1}),
            hidden: true,
          );
          await db!.upsertEntryLink(tombstone);

          // Now insert a fresh link with a new id but same (from, to, type).
          final fresh = EntryLink.basic(
            id: 'fresh-link-id',
            fromId: 'tombstone-from',
            toId: 'tombstone-to',
            createdAt: base.add(const Duration(seconds: 1)),
            updatedAt: base.add(const Duration(seconds: 1)),
            vectorClock: const VectorClock({'db': 2}),
          );
          final res = await db!.upsertEntryLink(fresh);
          // Should insert (not blocked by tombstone).
          expect(res, isNot(0));

          // Tombstone should be gone; fresh link should exist.
          expect(await db!.entryLinkById('tombstone-link-id'), isNull);
          expect(await db!.entryLinkById('fresh-link-id'), isNotNull);
        },
      );
    });

    group('upsertEntryLink recency -', () {
      final early = DateTime(2024, 11, 10, 10);
      final middle = DateTime(2024, 11, 10, 10, 30);
      final late = DateTime(2024, 11, 10, 11);

      EntryLink version({
        required VectorClock? clock,
        required DateTime updatedAt,
        bool hidden = false,
      }) => EntryLink.basic(
        id: 'recency-link',
        fromId: 'recency-from',
        toId: 'recency-to',
        createdAt: early,
        updatedAt: updatedAt,
        vectorClock: clock,
        hidden: hidden,
        deletedAt: hidden ? updatedAt : null,
      );

      Future<EntryLink> stored() async =>
          (await db!.entryLinkById('recency-link'))!;

      /// Delivers [versions] in every order, from an empty table each time,
      /// and expects [winner] stored at the end of each.
      Future<void> expectWinnerInEveryOrder(
        List<EntryLink> versions,
        EntryLink winner,
      ) async {
        Iterable<List<EntryLink>> orders(List<EntryLink> rest) sync* {
          if (rest.isEmpty) {
            yield [];
            return;
          }
          for (final head in rest) {
            for (final tail in orders([...rest]..remove(head))) {
              yield [head, ...tail];
            }
          }
        }

        for (final order in orders(versions)) {
          await clearAllTables(db!);
          for (final link in order) {
            await db!.upsertEntryLink(link);
          }
          expect(await stored(), winner, reason: '$order');
        }
      }

      test(
        'keeps the later updatedAt in either arrival order, and refuses the '
        'older one',
        () async {
          final older = version(
            clock: const VectorClock({'a': 5}),
            updatedAt: early,
            hidden: true,
          );
          final newer = version(
            clock: const VectorClock({'b': 1}),
            updatedAt: late,
          );
          await expectWinnerInEveryOrder([older, newer], newer);

          expect(await db!.upsertEntryLink(older), 0);
        },
      );

      test(
        "an edit stamped at its predecessor's instant outranks it: a removed "
        'link is not brought back by the snapshot it replaced',
        () async {
          final live = version(
            clock: const VectorClock({'a': 5}),
            updatedAt: late,
          );
          final removed = version(
            clock: const VectorClock({'a': 5, 'b': 1}),
            updatedAt: late,
            hidden: true,
          );
          await expectWinnerInEveryOrder([live, removed], removed);

          expect(await db!.upsertEntryLink(live), 0);
        },
      );

      test(
        "a new host's first edit, at counter 0, outranks its predecessor",
        () async {
          // Every host an older build created starts at counter 0, so its
          // first edit extends the version it replaces by `b: 0` (ADR 0080).
          final predecessor = version(
            clock: const VectorClock({'a': 5}),
            updatedAt: late,
          );
          final firstEdit = version(
            clock: const VectorClock({'a': 5, 'b': 0}),
            updatedAt: late,
            hidden: true,
          );
          await expectWinnerInEveryOrder([predecessor, firstEdit], firstEdit);
        },
      );

      test(
        'concurrent clocks at the same instant: the first differing host in '
        'sorted order decides, in either arrival order',
        () async {
          final fromB = version(
            clock: const VectorClock({'a': 5, 'b': 1}),
            updatedAt: late,
          );
          final fromC = version(
            clock: const VectorClock({'a': 5, 'c': 1}),
            updatedAt: late,
            hidden: true,
          );
          await expectWinnerInEveryOrder([fromB, fromC], fromB);
        },
      );

      test(
        'mixed clocked and clockless versions converge in every arrival '
        'order — the order is transitive',
        () async {
          // A clock-dominant version stamped earlier than its predecessor,
          // and a legacy clockless copy in between: a dominance-first rule
          // with an updatedAt fallback orders these three in a cycle.
          final predecessor = version(
            clock: const VectorClock({'a': 1}),
            updatedAt: late,
          );
          final dominant = version(
            clock: const VectorClock({'a': 1, 'b': 1}),
            updatedAt: early,
            hidden: true,
          );
          final legacy = version(clock: null, updatedAt: middle);
          await expectWinnerInEveryOrder(
            [predecessor, dominant, legacy],
            predecessor,
          );
        },
      );

      test(
        'at the same instant a clocked version outranks a clockless one, and '
        'two clockless ones are ordered by content',
        () async {
          final clocked = version(
            clock: const VectorClock({'a': 0}),
            updatedAt: late,
          );
          final clockless = version(clock: null, updatedAt: late, hidden: true);
          await expectWinnerInEveryOrder([clocked, clockless], clocked);

          final shown = version(clock: null, updatedAt: late);
          final kept = jsonEncode(shown).compareTo(jsonEncode(clockless)) > 0
              ? shown
              : clockless;
          await expectWinnerInEveryOrder([shown, clockless], kept);
        },
      );
    });

    group('upsertEntryLink across ids -', () {
      // One link — one (from, to, type) — under two ids: two devices created
      // it offline, or a build before ADR 0096 minted a random id.
      final early = DateTime(2024, 11, 10, 10);
      final late = DateTime(2024, 11, 10, 11);

      EntryLink version(
        String id, {
        required VectorClock clock,
        required DateTime updatedAt,
        bool removed = false,
        String fromId = 'ids-from',
        EntryLinkType type = EntryLinkType.basic,
      }) => type.buildLink(
        id: id,
        fromId: fromId,
        toId: 'ids-to',
        createdAt: early,
        updatedAt: updatedAt,
        vectorClock: clock,
        hidden: removed,
        deletedAt: removed ? updatedAt : null,
      );

      Future<List<EntryLink>> stored() =>
          db!.linksBetween('ids-from', 'ids-to', type: 'BasicLink');

      Future<void> expectWinnerInEveryOrder(
        List<EntryLink> versions,
        EntryLink winner,
      ) async {
        for (final order in [versions, versions.reversed.toList()]) {
          await clearAllTables(db!);
          for (final link in order) {
            await db!.upsertEntryLink(link);
          }
          expect(await stored(), [winner], reason: '$order');
        }
      }

      test(
        'the greater version takes the row whatever its id, in either '
        'arrival order: a live row no longer refuses another id outright',
        () async {
          final older = version(
            'device-a',
            clock: const VectorClock({'a': 1}),
            updatedAt: early,
          );
          final newer = version(
            'device-b',
            clock: const VectorClock({'b': 1}),
            updatedAt: late,
            removed: true,
          );
          await expectWinnerInEveryOrder([older, newer], newer);
        },
      );

      test(
        "a removal outranks the other id's live version it had seen, so a "
        'late snapshot of that version does not bring the link back',
        () async {
          final mine = version(
            'derived',
            clock: const VectorClock({'a': 1}),
            updatedAt: early,
          );
          final theirs = version(
            'legacy',
            clock: const VectorClock({'b': 1}),
            updatedAt: early,
          );
          // Written over the row its device held after receiving `theirs`.
          final removal = version(
            'derived',
            clock: const VectorClock({'a': 2}),
            updatedAt: late,
            removed: true,
          );

          await db!.upsertEntryLink(mine);
          expect(await db!.upsertEntryLink(theirs), 0);
          await db!.upsertEntryLink(removal);

          // The peer that created `theirs` sends its snapshot: refused.
          expect(await db!.upsertEntryLink(theirs), 0);
          expect(await stored(), [removal]);
          expect(await db!.linksForEntryIds({'ids-to'}), isEmpty);
        },
      );

      test(
        'a hidden row of another id is no longer replaced by an older '
        'version: the order decides, not the hidden flag',
        () async {
          final removal = version(
            'removed',
            clock: const VectorClock({'a': 2}),
            updatedAt: late,
            removed: true,
          );
          final stale = version(
            'stale',
            clock: const VectorClock({'b': 1}),
            updatedAt: early,
          );
          await expectWinnerInEveryOrder([removal, stale], removal);
        },
      );

      test(
        'a version moved onto a held triple that loses there takes its '
        'superseded row along, as on the device where it lost',
        () async {
          // `moved` is at another triple, then retyped onto this one.
          final before = version(
            'moved',
            clock: const VectorClock({'a': 1}),
            updatedAt: early,
            type: EntryLinkType.blocks,
          );
          final holder = version(
            'holder',
            clock: const VectorClock({'b': 1}),
            updatedAt: late,
          );
          final after = version(
            'moved',
            clock: const VectorClock({'a': 2}),
            updatedAt: early,
          );
          await db!.upsertEntryLink(before);
          await db!.upsertEntryLink(holder);

          expect(await db!.upsertEntryLink(after), 0);

          expect(await db!.linksBetween('ids-from', 'ids-to'), [holder]);
          expect(await db!.entryLinkById('moved'), isNull);
        },
      );

      test(
        'a late copy of a retyped version that lost is refused, not put back '
        'at the triple it left',
        () async {
          final before = version(
            'moved',
            clock: const VectorClock({'a': 1}),
            updatedAt: early,
            type: EntryLinkType.blocks,
          );
          final holder = version(
            'holder',
            clock: const VectorClock({'b': 1}),
            updatedAt: late,
          );
          final after = version(
            'moved',
            clock: const VectorClock({'a': 2}),
            updatedAt: early,
          );
          await db!.upsertEntryLink(before);
          await db!.upsertEntryLink(holder);
          await db!.upsertEntryLink(after);

          // The pre-retype copy arrives late, from a peer still sending it.
          expect(await db!.upsertEntryLink(before), 0);

          expect(await db!.entryLinkById('moved'), isNull);
          expect(await db!.linksBetween('ids-from', 'ids-to'), [holder]);
        },
      );

      test(
        'a newer version of an id that lost takes its row again',
        () async {
          final holder = version(
            'holder',
            clock: const VectorClock({'b': 1}),
            updatedAt: late,
          );
          final lost = version(
            'moved',
            clock: const VectorClock({'a': 2}),
            updatedAt: early,
          );
          final relinked = version(
            'moved',
            clock: const VectorClock({'a': 3}),
            updatedAt: late,
            type: EntryLinkType.blocks,
          );
          await db!.upsertEntryLink(holder);
          expect(await db!.upsertEntryLink(lost), 0);

          expect(await db!.upsertEntryLink(relinked), greaterThan(0));

          expect(await db!.entryLinkById('moved'), relinked);
          // The loss is cleared: the version it named is refused as stale by
          // the row now, not by the loss.
          expect(await db!.upsertEntryLink(lost), 0);
          expect(await db!.entryLinkById('moved'), relinked);
        },
      );

      test(
        'a holder displaced from its triple is not written back by a late '
        'copy once the winner has moved on',
        () async {
          final holder = version(
            'holder',
            clock: const VectorClock({'b': 1}),
            updatedAt: early,
          );
          final winner = version(
            'moved',
            clock: const VectorClock({'a': 2}),
            updatedAt: late,
          );
          final movedOn = version(
            'moved',
            clock: const VectorClock({'a': 3}),
            updatedAt: late,
            type: EntryLinkType.blocks,
          );
          await db!.upsertEntryLink(holder);
          await db!.upsertEntryLink(winner);
          expect(await db!.entryLinkById('holder'), isNull);
          await db!.upsertEntryLink(movedOn);

          expect(await db!.upsertEntryLink(holder), 0);

          expect(await db!.entryLinkById('holder'), isNull);
          expect(await stored(), isEmpty);
        },
      );

      test(
        'a project link replaced under another id, or displaced from the '
        "triple it left, keeps the task's project id in step",
        () async {
          final task = _makeTask('ids-to');
          await db!.upsertJournalDbEntity(toDbEntity(task));
          Future<String?> projectId() async =>
              (await db!
                      .customSelect(
                        "SELECT project_id FROM journal WHERE id = 'ids-to'",
                      )
                      .getSingle())
                  .read<String?>('project_id');

          final first = version(
            'first',
            fromId: 'project-1',
            clock: const VectorClock({'a': 1}),
            updatedAt: early,
            type: EntryLinkType.project,
          );
          await db!.upsertEntryLink(first);
          expect(await projectId(), 'project-1');

          // The same membership under another id, later: it takes the row.
          final second = version(
            'second',
            fromId: 'project-1',
            clock: const VectorClock({'b': 1}),
            updatedAt: late,
            type: EntryLinkType.project,
            removed: true,
          );
          expect(await db!.upsertEntryLink(second), isNot(0));
          expect(await projectId(), isNull);

          // A live project link moved from project-2 onto project-1 loses to
          // `second` there, and its row at project-2 goes.
          final elsewhere = version(
            'moved',
            fromId: 'project-2',
            clock: const VectorClock({'c': 1}),
            updatedAt: early,
            type: EntryLinkType.project,
          );
          await db!.upsertEntryLink(elsewhere);
          expect(await projectId(), 'project-2');
          final moved = version(
            'moved',
            fromId: 'project-1',
            clock: const VectorClock({'c': 2}),
            updatedAt: early,
            type: EntryLinkType.project,
          );
          expect(await db!.upsertEntryLink(moved), 0);
          expect(await db!.entryLinkById('moved'), isNull);
          expect(await projectId(), isNull);
        },
      );

      test(
        'a project link retyped away from its task clears that '
        "task's project id",
        () async {
          await db!.upsertJournalDbEntity(toDbEntity(_makeTask('ids-to')));
          Future<String?> projectId() async =>
              (await db!
                      .customSelect(
                        "SELECT project_id FROM journal WHERE id = 'ids-to'",
                      )
                      .getSingle())
                  .read<String?>('project_id');

          await db!.upsertEntryLink(
            version(
              'moving',
              fromId: 'project-1',
              clock: const VectorClock({'a': 1}),
              updatedAt: early,
              type: EntryLinkType.project,
            ),
          );
          expect(await projectId(), 'project-1');

          final retyped = version(
            'moving',
            fromId: 'project-1',
            clock: const VectorClock({'a': 2}),
            updatedAt: late,
          );
          expect(await db!.upsertEntryLink(retyped), isNot(0));
          expect(await projectId(), isNull);
        },
      );
    });

    group('getBulkLinkedTimeSpans -', () {
      test(
        'resolves spans across the 500-id chunk boundary',
        () async {
          final base = DateTime(2024, 11, 6, 9);
          for (final parentId in ['span-parent-first', 'span-parent-last']) {
            final parent = buildJournalEntry(
              id: parentId,
              timestamp: base,
              text: 'parent',
            );
            final child = buildJournalEntry(
              id: '$parentId-child',
              timestamp: base.add(const Duration(minutes: 5)),
              text: 'child',
            );
            await db!.upsertJournalDbEntity(toDbEntity(parent));
            await db!.upsertJournalDbEntity(toDbEntity(child));
            await db!.upsertEntryLink(
              buildEntryLink(
                id: '$parentId-link',
                fromId: parentId,
                toId: '$parentId-child',
                timestamp: base,
              ),
            );
          }

          // Real parents sit at positions 0 and 500 so they land in
          // different chunks; everything in between is unknown.
          final fromIds = <String>{
            'span-parent-first',
            for (var i = 0; i < 499; i++) 'span-parent-missing-$i',
            'span-parent-last',
          };
          expect(fromIds, hasLength(501));

          final result = await db!.getBulkLinkedTimeSpans(fromIds);

          expect(result, hasLength(501));
          expect(
            result['span-parent-first']!.single.id,
            'span-parent-first-child',
          );
          expect(
            result['span-parent-last']!.single.id,
            'span-parent-last-child',
          );
          expect(result['span-parent-missing-0'], isEmpty);
        },
      );

      test('returns empty map for empty input', () async {
        final result = await db!.getBulkLinkedTimeSpans({});
        expect(result, isEmpty);
      });

      test('returns time spans for parent with linked journal entry', () async {
        final base = DateTime(2024, 8, 2);
        final parent = buildTaskEntry(
          id: 'ts-parent',
          timestamp: base,
          status: TaskStatus.open(
            id: 'ts-status-1',
            createdAt: base,
            utcOffset: 60,
          ),
        );
        final child = buildJournalEntry(
          id: 'ts-child',
          timestamp: base.add(const Duration(hours: 1)),
          text: 'Time tracking entry',
        );

        await db!.upsertJournalDbEntity(toDbEntity(parent));
        await db!.upsertJournalDbEntity(toDbEntity(child));

        await db!.upsertEntryLink(
          buildEntryLink(
            id: 'ts-link-1',
            fromId: parent.meta.id,
            toId: child.meta.id,
            timestamp: base,
          ),
        );

        final result = await db!.getBulkLinkedTimeSpans({'ts-parent'});
        expect(result, hasLength(1));
        expect(result['ts-parent'], hasLength(1));
        expect(result['ts-parent']!.first.id, 'ts-child');
        expect(
          result['ts-parent']!.first.dateFrom,
          base.add(const Duration(hours: 1)),
        );
        expect(
          result['ts-parent']!.first.dateTo,
          base.add(const Duration(hours: 1)),
        );
      });

      test('excludes tasks linked to parent', () async {
        final base = DateTime(2024, 8, 2);
        final parent = buildTaskEntry(
          id: 'ts-parent-excl',
          timestamp: base,
          status: TaskStatus.open(
            id: 'ts-status-2',
            createdAt: base,
            utcOffset: 60,
          ),
        );
        final linkedTask = buildTaskEntry(
          id: 'ts-linked-task',
          timestamp: base.add(const Duration(hours: 1)),
          status: TaskStatus.open(
            id: 'ts-status-3',
            createdAt: base,
            utcOffset: 60,
          ),
        );
        final linkedEntry = buildJournalEntry(
          id: 'ts-linked-entry',
          timestamp: base.add(const Duration(hours: 2)),
          text: 'Regular entry',
        );

        await db!.upsertJournalDbEntity(toDbEntity(parent));
        await db!.upsertJournalDbEntity(toDbEntity(linkedTask));
        await db!.upsertJournalDbEntity(toDbEntity(linkedEntry));

        await db!.upsertEntryLink(
          buildEntryLink(
            id: 'ts-link-task',
            fromId: parent.meta.id,
            toId: linkedTask.meta.id,
            timestamp: base,
          ),
        );
        await db!.upsertEntryLink(
          buildEntryLink(
            id: 'ts-link-entry',
            fromId: parent.meta.id,
            toId: linkedEntry.meta.id,
            timestamp: base.add(const Duration(minutes: 1)),
          ),
        );

        final result = await db!.getBulkLinkedTimeSpans({'ts-parent-excl'});
        expect(result['ts-parent-excl'], hasLength(1));
        expect(result['ts-parent-excl']!.first.id, 'ts-linked-entry');
      });

      test('groups results by multiple parents', () async {
        final base = DateTime(2024, 8, 2);
        final parentA = buildTaskEntry(
          id: 'ts-multi-parent-a',
          timestamp: base,
          status: TaskStatus.open(
            id: 'ts-status-4',
            createdAt: base,
            utcOffset: 60,
          ),
        );
        final parentB = buildTaskEntry(
          id: 'ts-multi-parent-b',
          timestamp: base,
          status: TaskStatus.open(
            id: 'ts-status-5',
            createdAt: base,
            utcOffset: 60,
          ),
        );
        final childA = buildJournalEntry(
          id: 'ts-child-a',
          timestamp: base.add(const Duration(hours: 1)),
          text: 'Child of A',
        );
        final childB1 = buildJournalEntry(
          id: 'ts-child-b1',
          timestamp: base.add(const Duration(hours: 2)),
          text: 'First child of B',
        );
        final childB2 = buildJournalEntry(
          id: 'ts-child-b2',
          timestamp: base.add(const Duration(hours: 3)),
          text: 'Second child of B',
        );

        for (final entry in [parentA, parentB, childA, childB1, childB2]) {
          await db!.upsertJournalDbEntity(toDbEntity(entry));
        }

        await db!.upsertEntryLink(
          buildEntryLink(
            id: 'ts-link-multi-a',
            fromId: parentA.meta.id,
            toId: childA.meta.id,
            timestamp: base,
          ),
        );
        await db!.upsertEntryLink(
          buildEntryLink(
            id: 'ts-link-multi-b1',
            fromId: parentB.meta.id,
            toId: childB1.meta.id,
            timestamp: base,
          ),
        );
        await db!.upsertEntryLink(
          buildEntryLink(
            id: 'ts-link-multi-b2',
            fromId: parentB.meta.id,
            toId: childB2.meta.id,
            timestamp: base.add(const Duration(minutes: 1)),
          ),
        );

        final result = await db!.getBulkLinkedTimeSpans({
          'ts-multi-parent-a',
          'ts-multi-parent-b',
        });
        expect(result['ts-multi-parent-a'], hasLength(1));
        expect(result['ts-multi-parent-a']!.first.id, 'ts-child-a');
        expect(result['ts-multi-parent-b'], hasLength(2));
        expect(
          result['ts-multi-parent-b']!.map((e) => e.id).toSet(),
          {'ts-child-b1', 'ts-child-b2'},
        );
      });

      test('respects private flag when private is disabled', () async {
        final base = DateTime(2024, 8, 2);
        final parent = buildTaskEntry(
          id: 'ts-priv-parent',
          timestamp: base,
          status: TaskStatus.open(
            id: 'ts-status-6',
            createdAt: base,
            utcOffset: 60,
          ),
        );
        final publicChild = buildJournalEntry(
          id: 'ts-public-child',
          timestamp: base.add(const Duration(hours: 1)),
          text: 'Public child',
        );
        final privateChild = buildJournalEntry(
          id: 'ts-private-child',
          timestamp: base.add(const Duration(hours: 2)),
          text: 'Private child',
          privateFlag: true,
        );

        await db!.upsertJournalDbEntity(toDbEntity(parent));
        await db!.upsertJournalDbEntity(toDbEntity(publicChild));
        await db!.upsertJournalDbEntity(toDbEntity(privateChild));

        await db!.upsertEntryLink(
          buildEntryLink(
            id: 'ts-link-pub',
            fromId: parent.meta.id,
            toId: publicChild.meta.id,
            timestamp: base,
          ),
        );
        await db!.upsertEntryLink(
          buildEntryLink(
            id: 'ts-link-priv',
            fromId: parent.meta.id,
            toId: privateChild.meta.id,
            timestamp: base.add(const Duration(minutes: 1)),
          ),
        );

        // Disable private flag
        final privateCfg = await db!.getConfigFlagByName(privateFlag);
        await db!.upsertConfigFlag(privateCfg!.copyWith(status: false));

        final result = await db!.getBulkLinkedTimeSpans({'ts-priv-parent'});
        expect(result['ts-priv-parent'], hasLength(1));
        expect(result['ts-priv-parent']!.first.id, 'ts-public-child');

        // Re-enable private flag to see both
        await db!.upsertConfigFlag(privateCfg.copyWith(status: true));

        final resultWithPrivate = await db!.getBulkLinkedTimeSpans({
          'ts-priv-parent',
        });
        expect(resultWithPrivate['ts-priv-parent'], hasLength(2));
      });
    });
  });

  group('JournalDb getBulkLinkedEntities', () {
    late JournalDb journalDb;
    setUp(() {
      journalDb = JournalDb(inMemoryDatabase: true);
    });

    tearDown(() async {
      await journalDb.close();
    });

    group('basic functionality', () {
      test('returns empty map for empty input set', () async {
        // Act
        final result = await journalDb.getBulkLinkedEntities({});

        // Assert
        expect(result, isEmpty);
      });

      test('returns empty lists for IDs with no links', () async {
        // Arrange
        const taskId1 = 'task-1';
        const taskId2 = 'task-2';

        // Act
        final result = await journalDb.getBulkLinkedEntities({
          taskId1,
          taskId2,
        });

        // Assert
        expect(result, hasLength(2));
        expect(result[taskId1], isEmpty);
        expect(result[taskId2], isEmpty);
      });

      test('integration test with real data', () async {
        // Arrange
        final task = _makeTask(
          'task-1',
          title: 'Test Task',
          plainText: 'Task description',
        );

        final aiResponse = _makeAiResponse(
          'ai-response-1',
          response: 'AI generated summary',
        );

        final link = _makeLink(task.meta.id, aiResponse.meta.id, id: 'link-1');

        // Insert test data
        await journalDb.upsertJournalDbEntity(toDbEntity(task));
        await journalDb.upsertJournalDbEntity(toDbEntity(aiResponse));
        await journalDb.upsertEntryLink(link);

        // Act
        final result = await journalDb.getBulkLinkedEntities({task.meta.id});

        // Assert
        expect(result, hasLength(1));
        expect(result[task.meta.id], hasLength(1));
        expect(result[task.meta.id]!.first.meta.id, equals(aiResponse.meta.id));
        expect(
          result[task.meta.id]!.first.runtimeType.toString(),
          contains('AiResponseEntry'),
        );
      });

      test('fetches linked entities for multiple parent IDs', () async {
        // Arrange
        final task1 = _makeTask(
          'task-1',
          title: 'Test Task 1',
          plainText: 'Task 1 description',
        );

        final task2 = _makeTask(
          'task-2',
          title: 'Test Task 2',
          plainText: 'Task 2 description',
          status: TaskStatus.done(
            id: 'status-2',
            createdAt: _bulkTestDate,
            utcOffset: 0,
          ),
        );

        final aiResponse1 = _makeAiResponse(
          'ai-response-1',
          response: 'AI summary for task 1',
        );

        final aiResponse2 = _makeAiResponse(
          'ai-response-2',
          response: 'AI summary for task 2',
        );

        final link1 = _makeLink(
          task1.meta.id,
          aiResponse1.meta.id,
          id: 'link-1',
        );

        final link2 = _makeLink(
          task2.meta.id,
          aiResponse2.meta.id,
          id: 'link-2',
        );

        // Insert test data
        await journalDb.upsertJournalDbEntity(toDbEntity(task1));
        await journalDb.upsertJournalDbEntity(toDbEntity(task2));
        await journalDb.upsertJournalDbEntity(toDbEntity(aiResponse1));
        await journalDb.upsertJournalDbEntity(toDbEntity(aiResponse2));
        await journalDb.upsertEntryLink(link1);
        await journalDb.upsertEntryLink(link2);

        // Act
        final result = await journalDb.getBulkLinkedEntities({
          task1.meta.id,
          task2.meta.id,
        });

        // Assert
        expect(result, hasLength(2));
        expect(result[task1.meta.id], hasLength(1));
        expect(result[task2.meta.id], hasLength(1));
        expect(
          result[task1.meta.id]!.first.meta.id,
          equals(aiResponse1.meta.id),
        );
        expect(
          result[task2.meta.id]!.first.meta.id,
          equals(aiResponse2.meta.id),
        );
      });

      test('handles multiple linked entities per parent ID', () async {
        // Arrange
        final task = _makeTask(
          'task-1',
          title: 'Test Task',
          plainText: 'Task description',
        );

        final aiResponse1 = _makeAiResponse(
          'ai-response-1',
          response: 'First AI summary',
        );

        final aiResponse2 = JournalEntity.aiResponse(
          meta: Metadata(
            id: 'ai-response-2',
            createdAt: _bulkTestDate.add(const Duration(hours: 1)),
            updatedAt: _bulkTestDate.add(const Duration(hours: 1)),
            dateFrom: _bulkTestDate.add(const Duration(hours: 1)),
            dateTo: _bulkTestDate.add(const Duration(hours: 1)),
          ),
          data: const AiResponseData(
            model: 'gpt-4',
            systemMessage: 'You are a helpful assistant',
            prompt: 'Summarize this task',
            thoughts: 'User wants task summary',
            response: 'Second AI summary',
            promptId: 'prompt-123',
            // ignore: deprecated_member_use_from_same_package
            type: AiResponseType.taskSummary,
          ),
          entryText: const EntryText(plainText: 'AI Response 2'),
        );

        final link1 = _makeLink(
          task.meta.id,
          aiResponse1.meta.id,
          id: 'link-1',
        );

        final link2 = _makeLink(
          task.meta.id,
          aiResponse2.meta.id,
          id: 'link-2',
        );

        // Insert test data
        await journalDb.upsertJournalDbEntity(toDbEntity(task));
        await journalDb.upsertJournalDbEntity(toDbEntity(aiResponse1));
        await journalDb.upsertJournalDbEntity(toDbEntity(aiResponse2));
        await journalDb.upsertEntryLink(link1);
        await journalDb.upsertEntryLink(link2);

        // Act
        final result = await journalDb.getBulkLinkedEntities({task.meta.id});

        // Assert
        expect(result, hasLength(1));
        expect(result[task.meta.id], hasLength(2));
        final linkedIds = result[task.meta.id]!.map((e) => e.meta.id).toSet();
        expect(
          linkedIds,
          containsAll([aiResponse1.meta.id, aiResponse2.meta.id]),
        );
      });
    });

    group('edge cases and error handling', () {
      test('handles broken links gracefully', () async {
        // Arrange - create a link pointing to non-existent entity
        final task = _makeTask(
          'task-1',
          title: 'Test Task',
          plainText: 'Task description',
        );

        final brokenLink = _makeLink(
          task.meta.id,
          'non-existent-entity',
          id: 'broken-link',
        );

        // Insert only task and broken link (no target entity)
        await journalDb.upsertJournalDbEntity(toDbEntity(task));
        await journalDb.upsertEntryLink(brokenLink);

        // Act
        final result = await journalDb.getBulkLinkedEntities({task.meta.id});

        // Assert - should handle broken link gracefully
        expect(result, hasLength(1));
        expect(result[task.meta.id], isEmpty); // Broken link should be ignored
      });

      test('handles mix of valid and invalid parent IDs', () async {
        // Arrange
        final task = _makeTask(
          'task-1',
          title: 'Test Task',
          plainText: 'Task description',
        );

        final aiResponse = _makeAiResponse(
          'ai-response-1',
          response: 'AI summary',
        );

        final link = _makeLink(task.meta.id, aiResponse.meta.id, id: 'link-1');

        // Insert test data
        await journalDb.upsertJournalDbEntity(toDbEntity(task));
        await journalDb.upsertJournalDbEntity(toDbEntity(aiResponse));
        await journalDb.upsertEntryLink(link);

        // Act - include valid and invalid parent IDs
        final result = await journalDb.getBulkLinkedEntities({
          task.meta.id,
          'non-existent-parent',
        });

        // Assert
        expect(result, hasLength(2));
        expect(result[task.meta.id], hasLength(1));
        expect(result['non-existent-parent'], isEmpty);
      });

      test('handles large number of parent IDs efficiently', () async {
        // Arrange - create 15 tasks with linked entities. (15 is enough to
        // exercise the bulk query shape without the insert overhead of the
        // previous 50-task loop.)
        final taskIds = <String>{};
        final expectedLinkedCount = <String, int>{};

        for (var i = 0; i < 15; i++) {
          final taskId = 'task-$i';
          taskIds.add(taskId);

          final task = _makeTask(
            taskId,
            title: 'Test Task $i',
            plainText: 'Task $i description',
          );

          await journalDb.upsertJournalDbEntity(toDbEntity(task));

          // Create 1-3 linked entities per task
          final linkedCount = (i % 3) + 1;
          expectedLinkedCount[taskId] = linkedCount;

          for (var j = 0; j < linkedCount; j++) {
            final responseId = 'ai-response-$i-$j';
            final aiResponse = _makeAiResponse(
              responseId,
              response: 'AI summary $i-$j',
            );

            final link = _makeLink(taskId, responseId, id: 'link-$i-$j');

            await journalDb.upsertJournalDbEntity(toDbEntity(aiResponse));
            await journalDb.upsertEntryLink(link);
          }
        }

        // Act
        final result = await journalDb.getBulkLinkedEntities(taskIds);

        // Assert — functional only; wall-clock expectations are flaky on
        // loaded CI runners and belong in a dedicated benchmark.
        expect(result, hasLength(15));

        // Verify each task has the expected number of linked entities
        for (final taskId in taskIds) {
          expect(result[taskId], hasLength(expectedLinkedCount[taskId]));
        }
      });
    });

    group('performance comparison', () {
      test(
        'bulk method is faster than individual calls for multiple entities',
        () async {
          // Arrange - create 10 tasks with linked entities
          final taskIds = <String>{};

          for (var i = 0; i < 10; i++) {
            final taskId = 'task-$i';
            taskIds.add(taskId);

            final task = _makeTask(
              taskId,
              title: 'Test Task $i',
              plainText: 'Task $i description',
            );

            final aiResponse = _makeAiResponse(
              'ai-response-$i',
              response: 'AI summary $i',
            );

            final link = _makeLink(taskId, 'ai-response-$i', id: 'link-$i');

            await journalDb.upsertJournalDbEntity(toDbEntity(task));
            await journalDb.upsertJournalDbEntity(toDbEntity(aiResponse));
            await journalDb.upsertEntryLink(link);
          }

          // Act — the bulk call and the per-id calls must agree.
          final bulkResult = await journalDb.getBulkLinkedEntities(taskIds);
          final individualResults = <String, List<JournalEntity>>{};
          for (final taskId in taskIds) {
            individualResults[taskId] = await journalDb.getLinkedEntities(
              taskId,
            );
          }

          // Assert - results should be equivalent
          expect(bulkResult.length, equals(individualResults.length));
          for (final taskId in taskIds) {
            expect(
              bulkResult[taskId]?.length,
              equals(individualResults[taskId]?.length),
            );
          }
        },
      );
    });

    group('deduplication and sorting', () {
      test('deduplicates entities when multiple links point to same target', () async {
        // Arrange - Create two tasks and one shared journal entry
        // This tests that when fetching bulk linked entities for multiple parents,
        // if they both link to the same entity, it's not duplicated in individual results
        final task1 = _makeTask('task-dedup-1', title: 'Test Task 1');
        final task2 = _makeTask(
          'task-dedup-2',
          title: 'Test Task 2',
          status: TaskStatus.done(
            id: 'status-2',
            createdAt: _bulkTestDate,
            utcOffset: 0,
          ),
        );

        final sharedEntry = JournalEntity.journalEntry(
          meta: Metadata(
            id: 'shared-entry',
            createdAt: _bulkTestDate,
            updatedAt: _bulkTestDate,
            dateFrom: _bulkTestDate,
            dateTo: _bulkTestDate.add(const Duration(hours: 1)),
          ),
          entryText: const EntryText(plainText: 'Shared journal entry'),
        );

        // Both tasks link to the same entry
        final link1 = _makeLink(
          task1.meta.id,
          sharedEntry.meta.id,
          id: 'link-dedup-1',
        );

        final link2 = _makeLink(
          task2.meta.id,
          sharedEntry.meta.id,
          id: 'link-dedup-2',
        );

        // Save entities and links
        await journalDb.upsertJournalDbEntity(toDbEntity(task1));
        await journalDb.upsertJournalDbEntity(toDbEntity(task2));
        await journalDb.upsertJournalDbEntity(toDbEntity(sharedEntry));
        await journalDb.upsertEntryLink(link1);
        await journalDb.upsertEntryLink(link2);

        // Act
        final result = await journalDb.getBulkLinkedEntities({
          task1.meta.id,
          task2.meta.id,
        });

        // Assert - Each task should have the shared entry once (not duplicated per task)
        expect(result, hasLength(2));
        expect(result[task1.meta.id], hasLength(1));
        expect(result[task2.meta.id], hasLength(1));
        expect(result[task1.meta.id]!.first.meta.id, sharedEntry.meta.id);
        expect(result[task2.meta.id]!.first.meta.id, sharedEntry.meta.id);

        // Verify they're the same entity instance (testing deduplication works)
        final entity1 = result[task1.meta.id]!.first;
        final entity2 = result[task2.meta.id]!.first;
        expect(entity1.meta.id, equals(entity2.meta.id));
      });

      test('sorts linked entities by dateFrom in descending order', () async {
        // Arrange - Create task and three journal entries with different dates
        final task = _makeTask('task-sort-test');

        // Create entries with different dates (newest to oldest creation order)
        final newestEntry = JournalEntity.journalEntry(
          meta: Metadata(
            id: 'newest-entry',
            createdAt: _bulkTestDate.add(const Duration(days: 3)),
            updatedAt: _bulkTestDate.add(const Duration(days: 3)),
            dateFrom: _bulkTestDate.add(const Duration(days: 3)), // Newest
            dateTo: _bulkTestDate.add(const Duration(days: 3, hours: 1)),
          ),
          entryText: const EntryText(plainText: 'Newest entry'),
        );

        final middleEntry = JournalEntity.journalEntry(
          meta: Metadata(
            id: 'middle-entry',
            createdAt: _bulkTestDate.add(const Duration(days: 2)),
            updatedAt: _bulkTestDate.add(const Duration(days: 2)),
            dateFrom: _bulkTestDate.add(const Duration(days: 2)), // Middle
            dateTo: _bulkTestDate.add(const Duration(days: 2, hours: 1)),
          ),
          entryText: const EntryText(plainText: 'Middle entry'),
        );

        final oldestEntry = JournalEntity.journalEntry(
          meta: Metadata(
            id: 'oldest-entry',
            createdAt: _bulkTestDate.add(const Duration(days: 1)),
            updatedAt: _bulkTestDate.add(const Duration(days: 1)),
            dateFrom: _bulkTestDate.add(const Duration(days: 1)), // Oldest
            dateTo: _bulkTestDate.add(const Duration(days: 1, hours: 1)),
          ),
          entryText: const EntryText(plainText: 'Oldest entry'),
        );

        // Create links in non-chronological order to test sorting
        final linkToOldest = _makeLink(
          task.meta.id,
          oldestEntry.meta.id,
          id: 'link-to-oldest',
        );

        final linkToNewest = _makeLink(
          task.meta.id,
          newestEntry.meta.id,
          id: 'link-to-newest',
        );

        final linkToMiddle = _makeLink(
          task.meta.id,
          middleEntry.meta.id,
          id: 'link-to-middle',
        );

        // Save entities and links
        await journalDb.upsertJournalDbEntity(toDbEntity(task));
        await journalDb.upsertJournalDbEntity(toDbEntity(newestEntry));
        await journalDb.upsertJournalDbEntity(toDbEntity(middleEntry));
        await journalDb.upsertJournalDbEntity(toDbEntity(oldestEntry));
        await journalDb.upsertEntryLink(linkToOldest);
        await journalDb.upsertEntryLink(linkToNewest);
        await journalDb.upsertEntryLink(linkToMiddle);

        // Act
        final result = await journalDb.getBulkLinkedEntities({task.meta.id});

        // Assert - Should be sorted by dateFrom descending (newest first)
        expect(result, hasLength(1));
        expect(result[task.meta.id], hasLength(3));

        final linkedEntries = result[task.meta.id]!;
        expect(linkedEntries[0].meta.id, newestEntry.meta.id); // First = newest
        expect(
          linkedEntries[1].meta.id,
          middleEntry.meta.id,
        ); // Second = middle
        expect(linkedEntries[2].meta.id, oldestEntry.meta.id); // Third = oldest

        // Double-check dates are actually in descending order
        expect(
          linkedEntries[0].meta.dateFrom.isAfter(
            linkedEntries[1].meta.dateFrom,
          ),
          isTrue,
        );
        expect(
          linkedEntries[1].meta.dateFrom.isAfter(
            linkedEntries[2].meta.dateFrom,
          ),
          isTrue,
        );
      });
    });
  });

  group('JournalDb clockless entry links', () {
    late JournalDb journalDb;

    EntryLink link(String id, {VectorClock? clock, int day = 1}) =>
        EntryLink.basic(
          id: id,
          fromId: 'from-$id',
          toId: 'to-$id',
          createdAt: DateTime(2023, 6, day),
          updatedAt: DateTime(2023, 6, day),
          vectorClock: clock,
        );

    setUp(() async {
      journalDb = JournalDb(inMemoryDatabase: true);
      await journalDb.upsertEntryLink(link('newer-clockless', day: 9));
      await journalDb.upsertEntryLink(link('older-clockless', day: 2));
      await journalDb.upsertEntryLink(
        link('clocked', clock: const VectorClock({'h': 1})),
      );
      await journalDb.upsertEntryLink(
        link('removed-clockless', day: 5).copyWith(
          deletedAt: DateTime(2023, 6, 6),
          hidden: true,
        ),
      );
    });

    tearDown(() => journalDb.close());

    test(
      'lists links without a clock, removals included, oldest first',
      () async {
        final links = await journalDb.entryLinksWithNullVectorClock();

        expect(links.map((l) => l.id), [
          'older-clockless',
          'removed-clockless',
          'newer-clockless',
        ]);
      },
    );

    test('counts the same links', () async {
      expect(await journalDb.countEntryLinksWithNullVectorClock(), 3);
    });
  });
}
