import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/journal_db/config_flags.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../classes/task_document_fixtures.dart';
import '../mocks/mocks.dart';
import 'test_utils.dart';

void main() {
  setUpAll(registerJournalDbTestFallbacks);

  JournalDb? db;
  final mockUpdateNotifications = MockUpdateNotifications();
  final mockLoggingService = MockDomainLogger();
  late Directory testDirectory;

  TaskDocumentVersionEntry version(
    String id, {
    required int number,
    String documentId = 'doc-1',
    int second = 0,
    bool deleted = false,
  }) {
    final entry = taskDocumentVersionEntry(
      id: id,
      number: number,
      documentId: documentId,
    );
    final at = taskDocFixtureEpoch.add(Duration(seconds: second));
    return entry.copyWith(
      meta: entry.meta.copyWith(
        createdAt: at,
        updatedAt: at,
        deletedAt: deleted ? at : null,
      ),
    );
  }

  /// Stores document [id], written at [second], linked from [taskId].
  Future<void> document(
    String id, {
    required int second,
    int millisecond = 0,
    bool deleted = false,
    bool private = false,
    bool hidden = false,
    bool linkRemoved = false,
    String taskId = 'task-1',
    int? closedNumber,
  }) async {
    final shown = version('version-2', number: 2, documentId: id).ref;
    final entry = taskDocumentEntry(
      clock: {'a': 1},
      id: id,
      current: shown,
      closings: closedNumber == null
          ? null
          : [
              TaskDocumentClosing(
                versionId: 'version-$closedNumber',
                title: 'Report',
                closedAt: taskDocFixtureEpoch,
              ),
            ],
    );
    final at = taskDocFixtureEpoch.add(
      Duration(seconds: second, milliseconds: millisecond),
    );
    await db!.updateJournalEntity(
      entry.copyWith(
        meta: entry.meta.copyWith(
          createdAt: at,
          deletedAt: deleted ? at : null,
          private: private,
        ),
      ),
    );
    await db!.upsertEntryLink(
      EntryLink.basic(
        id: 'link-$id',
        fromId: taskId,
        toId: id,
        createdAt: at,
        updatedAt: at,
        vectorClock: null,
        hidden: hidden,
        deletedAt: linkRemoved ? at : null,
      ),
    );
  }

  group('JournalDb task document queries -', () {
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
    });

    test(
      "getTaskDocumentVersions returns only that document's live versions, "
      'newest first by number, then by when they were written',
      () async {
        for (final entry in [
          version('v1', number: 1),
          version('v3', number: 3),
          // Two v2s, written over v1 on two devices at once.
          version('v2-early', number: 2, second: 1),
          version('v2-late', number: 2, second: 5),
          version('v4-deleted', number: 4, deleted: true),
          version('other-doc', number: 9, documentId: 'doc-2'),
        ]) {
          await db!.updateJournalEntity(entry);
        }
        // The document itself is a different type and never listed.
        await db!.updateJournalEntity(
          taskDocumentEntry(clock: {'a': 1}, id: 'doc-1'),
        );

        final versions = await db!.getTaskDocumentVersions('doc-1');

        expect(versions.map((v) => v.id), ['v3', 'v2-late', 'v2-early', 'v1']);
      },
    );

    test(
      'getDeletedTaskDocuments finds a deleted document only through a link '
      'that is neither hidden nor removed',
      () async {
        await document('shown', second: 1, deleted: true);
        await document('hidden', second: 2, deleted: true, hidden: true);
        await document('unlinked', second: 3, deleted: true, linkRemoved: true);

        final deleted = await db!.getDeletedTaskDocuments('task-1');

        expect(deleted.map((d) => d.id), ['shown']);
      },
    );

    test(
      'getDeletedTaskDocuments leaves out a private document while private '
      'entries are hidden, as the live documents do',
      () async {
        await document('public', second: 1, deleted: true);
        await document('private', second: 2, deleted: true, private: true);

        expect(
          (await db!.getDeletedTaskDocuments('task-1')).map((d) => d.id),
          ['public', 'private'],
        );

        await db!.upsertConfigFlag(
          const ConfigFlag(
            name: privateFlag,
            description: 'Show private entries?',
            status: false,
          ),
        );

        expect(
          (await db!.getDeletedTaskDocuments('task-1')).map((d) => d.id),
          ['public'],
        );
      },
    );

    test(
      'getHolderIdsOfClosedDocuments names who holds a document closed as it '
      'stands, hidden as private or not',
      () async {
        for (final (id, closedNumber) in [
          ('draft', null),
          ('changed-since', 1),
          ('closed', 2),
        ]) {
          await document(
            id,
            second: 1,
            taskId: 'has-$id',
            closedNumber: closedNumber,
          );
        }
        Future<void> closed(
          String id, {
          bool deleted = false,
          bool private = false,
          bool hidden = false,
          bool linkRemoved = false,
        }) => document(
          id,
          second: 1,
          taskId: 'has-$id',
          closedNumber: 2,
          deleted: deleted,
          private: private,
          hidden: hidden,
          linkRemoved: linkRemoved,
        );
        await document(
          'z-older',
          second: 1,
          taskId: 'has-newer-draft',
          closedNumber: 2,
        );
        // In the same second, which is all the column tells apart.
        await document(
          'newer',
          second: 1,
          millisecond: 5,
          taskId: 'has-newer-draft',
        );
        await closed('private', private: true);
        await closed('deleted', deleted: true);
        await closed('hidden', hidden: true);
        await closed('unlinked', linkRemoved: true);
        await db!.upsertConfigFlag(
          const ConfigFlag(
            name: privateFlag,
            description: 'Show private entries?',
            status: false,
          ),
        );

        expect(await db!.getHolderIdsOfClosedDocuments(), {
          'has-closed',
          'has-private',
        });
      },
    );

    test('getTaskDocumentVersions is empty for a document with none', () async {
      expect(await db!.getTaskDocumentVersions('doc-1'), isEmpty);
    });

    test(
      "getDeletedTaskDocuments returns only that task's deleted documents, "
      'oldest first',
      () async {
        await document('deleted-late', second: 9, deleted: true);
        await document('deleted-early', second: 1, deleted: true);
        await document('live', second: 2);
        await document('other-task', second: 3, deleted: true, taskId: 't-2');

        final deleted = await db!.getDeletedTaskDocuments('task-1');

        expect(deleted.map((d) => d.id), ['deleted-early', 'deleted-late']);
      },
    );
  });
}
