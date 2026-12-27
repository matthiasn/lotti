import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';

/// A [PersistenceLogic] that runs [afterVersionCreated] once, right after a
/// version row is stored — the window between storing a version and
/// pointing its document at it, where another write can land.
class _RacingPersistenceLogic extends PersistenceLogic {
  new() : super(services: buildPersistenceServices());

  Future<void> Function()? afterVersionCreated;
  Future<void> Function()? beforeDocumentCreated;

  /// When set, storing a version row fails, as a full disk would.
  bool refuseVersions = false;

  /// When set, pointing a document at a version fails, as a full disk would.
  bool refuseDocumentUpdates = false;

  /// When set, a link is not stored, as when a newer removal of it lands first.
  bool refuseLinks = false;

  @override
  Future<bool> createLink({
    required String fromId,
    required String toId,
    bool collapsed = false,
    bool hidden = false,
    EntryLinkType linkType = EntryLinkType.basic,
    Future<bool> Function()? precondition,
  }) async =>
      !refuseLinks &&
      await super.createLink(
        fromId: fromId,
        toId: toId,
        collapsed: collapsed,
        hidden: hidden,
        linkType: linkType,
        precondition: precondition,
      );

  @override
  Future<bool?> updateDbEntity(
    JournalEntity journalEntity, {
    String? linkedId,
    bool enqueueSync = true,
    Future<void> Function()? beforeNotify,
    Future<bool> Function()? precondition,
  }) async {
    if (refuseDocumentUpdates && journalEntity is TaskDocumentEntry) {
      return null;
    }
    return super.updateDbEntity(
      journalEntity,
      linkedId: linkedId,
      enqueueSync: enqueueSync,
      beforeNotify: beforeNotify,
      precondition: precondition,
    );
  }

  @override
  Future<bool?> createDbEntity(
    JournalEntity journalEntity, {
    bool shouldAddGeolocation = true,
    bool enqueueSync = true,
    String? linkedId,
    bool linkCollapsed = false,
    Future<bool> Function()? precondition,
  }) async {
    if (refuseVersions && journalEntity is TaskDocumentVersionEntry) {
      return false;
    }
    if (beforeDocumentCreated case final hook?
        when journalEntity is TaskDocumentEntry) {
      beforeDocumentCreated = null;
      await hook();
    }
    final created = await super.createDbEntity(
      journalEntity,
      shouldAddGeolocation: shouldAddGeolocation,
      enqueueSync: enqueueSync,
      linkedId: linkedId,
      linkCollapsed: linkCollapsed,
      precondition: precondition,
    );
    final hook = afterVersionCreated;
    if (journalEntity is TaskDocumentVersionEntry && hook != null) {
      afterVersionCreated = null;
      await hook();
    }
    return created;
  }
}

void main() {
  // The harness fakes the documents path through the binding's messenger.
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  final harness = RealJournalPersistence();
  late _RacingPersistenceLogic persistence;
  late TaskDocumentRepository repository;
  late List<TaskDocumentVersionEntry> handWritten;
  final taskId = testTask.meta.id;

  setUp(() async {
    await harness.setUp(
      persistenceLogic: () => persistence = _RacingPersistenceLogic(),
    );
    repository = TaskDocumentRepository(
      journalDb: harness.journalDb,
      persistenceLogic: persistence,
      journalRepository: harness.journalRepository(),
      onHandWritten: (handWritten = []).add,
    );
    await persistence.createDbEntity(
      testTask.copyWith(
        meta: testTask.meta.copyWith(categoryId: 'colony', private: true),
      ),
    );
  });

  tearDown(harness.tearDown);

  Future<TaskDocumentEntry> created({
    String title = 'Client one-pager',
  }) async => (await repository.create(taskId: taskId, title: title))!;

  Future<TaskDocumentVersionEntry> written(
    TaskDocumentEntry document,
    String markdown, {
    String? base,
  }) async {
    final result = await repository.writeVersion(
      documentId: document.id,
      markdown: markdown,
      author: TaskDocumentAuthor.user,
      baseVersionId: base,
    );
    expect(result.status, TaskDocumentWriteStatus.written);
    return result.version!;
  }

  group('create', () {
    test(
      'links the document from its task, in the task category and with its '
      'private flag, with no version yet',
      () async {
        final document = await created();

        final linked = await harness.journalDb.getLinkedEntities(taskId);
        expect(linked.map((e) => e.id), contains(document.id));
        final stored = await repository.document(document.id);
        expect(stored?.data.title, 'Client one-pager');
        expect(stored?.data.current, isNull);
        expect(stored?.meta.categoryId, 'colony');
        expect(stored?.meta.private, isTrue);
        expect(await repository.currentVersion(stored!), isNull);
      },
    );

    test('creates nothing for a task that does not exist', () async {
      expect(
        await repository.create(taskId: 'no-such-task', title: 'Notes'),
        isNull,
      );
    });
  });

  group('derived ids', () {
    test(
      'a creation with a derived id happens once, and a document deleted '
      'since is not brought back',
      () async {
        final first = await repository.create(
          taskId: taskId,
          title: 'Brief',
          uuidV5Input: 'change-effect:set:0:task-document',
        );
        final second = await repository.create(
          taskId: taskId,
          title: 'Brief',
          uuidV5Input: 'change-effect:set:0:task-document',
        );
        expect(second?.id, first!.id);
        expect(await repository.forTask(taskId), hasLength(1));

        await repository.delete(first.id);
        expect(
          await repository.create(
            taskId: taskId,
            title: 'Brief',
            uuidV5Input: 'change-effect:set:0:task-document',
          ),
          isNull,
        );
        expect(await repository.forTask(taskId), isEmpty);
      },
    );

    test(
      'a version with a derived id is written once: applied again, even '
      'after it moved the document on, it is found and nothing is written',
      () async {
        final document = await created();
        Future<TaskDocumentWriteResult> write() => repository.writeVersion(
          documentId: document.id,
          markdown: 'one',
          author: TaskDocumentAuthor.agent,
          baseVersionId: null,
          uuidV5Input: 'change-effect:set:0:task-document-version',
        );

        final first = await write();
        clearInteractions(harness.outboxService);
        final second = await write();

        expect(second.status, TaskDocumentWriteStatus.written);
        expect(second.version?.id, first.version!.id);
        expect(await repository.versions(document.id), hasLength(1));
        verifyNever(() => harness.outboxService.enqueueMessage(any()));
      },
    );
  });

  group('keepFirstDraftInHistory (ADR 0187)', () {
    Future<TaskDocumentVersionEntry?> keep(
      String documentId, {
      String draft = 'draft-local',
    }) => repository.keepFirstDraftInHistory(
      documentId: documentId,
      markdown: 'Local text.',
      uuidV5Input: 'change-effect:set:0:task-document-version:$draft',
      summary: 'Local summary.',
      skillId: 'skill-prompt-gen',
      oneLiner: 'A local first draft.',
      skillRevision: 'rev-local',
      sources: const ['pullRequests'],
    );

    test(
      "stores a first version beside the shown one, in the document's "
      'category and privacy, without changing what it shows',
      () async {
        final document = await created();
        final shown = await written(document, 'Peer text.');

        final kept = await keep(document.id);

        expect(kept!.data.number, 1);
        expect(kept.data.baseVersionId, isNull);
        expect(kept.data.author, TaskDocumentAuthor.agent);
        expect(kept.meta.categoryId, 'colony');
        expect(kept.meta.private, isTrue);
        expect(kept.data.oneLiner, 'A local first draft.');
        expect(kept.data.skillRevision, 'rev-local');
        expect(kept.data.sources, ['pullRequests']);
        final stored = await repository.document(document.id);
        expect(stored!.data.current!.id, shown.id);
        expect(await repository.versions(document.id), hasLength(2));
        expect((await keep(document.id))!.id, kept.id);
      },
    );

    test('stores nothing for a document that is gone', () async {
      expect(await keep('no-such-document'), isNull);
    });

    test('does not bring back a kept draft deleted since', () async {
      final document = await created();
      await written(document, 'Peer text.');
      final kept = await keep(document.id);
      await repository.delete(document.id);

      expect(await keep(document.id), isNull);
      expect(kept, isNotNull);
    });

    test('says whether the document a derived id names was deleted', () async {
      const input = 'change-effect:set:0:task-document';
      expect(await repository.derivedDocumentDeleted(input), isFalse);
      final document = await repository.create(
        taskId: taskId,
        title: 'Brief',
        uuidV5Input: input,
      );
      expect(await repository.derivedDocumentDeleted(input), isFalse);
      await repository.delete(document!.id);
      expect(await repository.derivedDocumentDeleted(input), isTrue);
    });
  });

  group('forTask', () {
    test(
      "lists the task's live documents oldest first, and nothing else it "
      'links',
      () async {
        final first = await created(title: 'One-pager');
        final second = await created(title: 'Meeting summary');
        final third = await created(title: 'Follow-up email');
        await repository.delete(second.id);
        await persistence.createDbEntity(testTextEntry, linkedId: taskId);

        final documents = await repository.forTask(taskId);

        expect(documents.map((d) => d.id), [first.id, third.id]);
      },
    );
  });

  group('version', () {
    test('reads any version by id, not only the one on show', () async {
      final document = await created();
      final first = await written(document, 'The first draft.');
      await written(document, 'The second draft.', base: first.id);

      expect(
        (await repository.version(first.id))?.data.markdown,
        'The first draft.',
      );
    });

    test('is null for an id that names no version', () async {
      final document = await created();
      expect(await repository.version('no-such-version'), isNull);
      // A document is not a version.
      expect(await repository.version(document.id), isNull);
    });
  });

  group('writeVersion', () {
    test(
      "a hand edit of a skill's version keeps the skill but not its summary, "
      'one-liner, revision or sources, and an explicit skill wins',
      () async {
        final document = (await repository.create(
          taskId: taskId,
          title: 'Sync fix prompt',
        ))!;
        final first = (await repository.writeVersion(
          documentId: document.id,
          markdown: 'Generated.',
          author: TaskDocumentAuthor.agent,
          baseVersionId: null,
          summary: 'What it is.',
          skillId: 'skill-a',
          oneLiner: 'One prompt.',
          skillRevision: 'rev-a',
          sources: const ['linkedTasks'],
        )).version!;
        expect(first.data.summary, 'What it is.');
        expect(first.data.oneLiner, 'One prompt.');
        expect(first.data.skillRevision, 'rev-a');
        expect(first.data.sources, ['linkedTasks']);

        final edited = (await repository.writeVersion(
          documentId: document.id,
          markdown: 'Edited by hand.',
          author: TaskDocumentAuthor.user,
          baseVersionId: first.id,
        )).version!;
        expect(edited.data.skillId, 'skill-a');
        expect(edited.data.summary, isNull);
        // They described the skill's text, not this one.
        expect(edited.data.oneLiner, isNull);
        expect(edited.data.skillRevision, isNull);
        expect(edited.data.sources, isNull);

        final restyled = (await repository.writeVersion(
          documentId: document.id,
          markdown: 'Rewritten.',
          author: TaskDocumentAuthor.agent,
          baseVersionId: edited.id,
          skillId: 'skill-b',
        )).version!;
        expect(restyled.data.skillId, 'skill-b');
      },
    );
    test(
      'writes a first version and points the document at it, with its '
      'author and provenance',
      () async {
        final document = await created();

        final result = await repository.writeVersion(
          documentId: document.id,
          markdown: '# Next steps',
          author: TaskDocumentAuthor.agent,
          baseVersionId: null,
          changeSummary: 'First draft from the voice note.',
          changeEffectKey: 'change-set-1:0',
        );

        expect(result.status, TaskDocumentWriteStatus.written);
        final version = result.version!;
        expect(version.data.number, 1);
        expect(version.data.author, TaskDocumentAuthor.agent);
        expect(version.data.changeEffectKey, 'change-set-1:0');
        expect(version.meta.categoryId, 'colony');
        final stored = await repository.document(document.id);
        expect(stored?.data.current?.id, version.id);
        expect(
          (await repository.currentVersion(stored!))?.data.markdown,
          '# Next steps',
        );
      },
    );

    test(
      'numbers each version one past the one it was written over, and lists '
      'them newest first',
      () async {
        final document = await created();
        final v1 = await written(document, 'one');
        final v2 = await written(document, 'two', base: v1.id);

        expect(v2.data.number, 2);
        expect(v2.data.baseVersionId, v1.id);
        expect(
          (await repository.versions(document.id)).map((v) => v.id),
          [v2.id, v1.id],
        );
      },
    );

    test(
      'refuses a text written over a version the document no longer shows, '
      'and stores and syncs nothing',
      () async {
        final document = await created();
        final v1 = await written(document, 'one');
        final v2 = await written(document, 'two', base: v1.id);
        clearInteractions(harness.outboxService);

        final stale = await repository.writeVersion(
          documentId: document.id,
          markdown: 'edited from v1',
          author: TaskDocumentAuthor.user,
          baseVersionId: v1.id,
        );

        expect(stale.status, TaskDocumentWriteStatus.stale);
        expect(stale.version, isNull);
        // Refused before anything is written: no version row is created and
        // deleted again, which would send both to every other device.
        verifyNever(() => harness.outboxService.enqueueMessage(any()));
        expect((await repository.versions(document.id)).length, 2);
        expect(
          (await repository.document(document.id))?.data.current?.id,
          v2.id,
        );
      },
    );

    test(
      'a version row that cannot be stored fails the write and leaves the '
      'document as it was',
      () async {
        final document = await created();
        persistence.refuseVersions = true;

        final result = await repository.writeVersion(
          documentId: document.id,
          markdown: 'one',
          author: TaskDocumentAuthor.user,
          baseVersionId: null,
        );

        expect(result.status, TaskDocumentWriteStatus.failed);
        expect(result.version, isNull);
        expect(
          (await repository.document(document.id))?.data.current,
          isNull,
        );
      },
    );

    const effect = 'change-effect:set:0:task-document-version';

    Future<TaskDocumentWriteResult> applied(
      TaskDocumentEntry document, {
      required String? base,
    }) => repository.writeVersion(
      documentId: document.id,
      markdown: 'mine',
      author: TaskDocumentAuthor.agent,
      baseVersionId: base,
      uuidV5Input: effect,
    );

    test(
      'a derived version an earlier attempt left unshown, the document having '
      'moved on, is stale when applied again, and its row stays live',
      () async {
        final document = await created();
        final v1 = await written(document, 'one');
        persistence.afterVersionCreated = () async {
          await written(document, 'theirs', base: v1.id);
        };

        expect(
          (await applied(document, base: v1.id)).status,
          TaskDocumentWriteStatus.stale,
        );
        final again = await applied(document, base: v1.id);

        expect(again.status, TaskDocumentWriteStatus.stale);
        expect(again.version, isNull);
        expect(
          (await repository.versions(document.id)).map((v) => v.data.markdown),
          containsAll(<String>['mine', 'theirs', 'one']),
        );
      },
    );

    test(
      'a derived version found unshown while the document still shows its '
      'base is pointed at, finishing the earlier attempt',
      () async {
        final document = await created();
        final v1 = await written(document, 'one');
        // A peer's copy of the same write, synced before its document.
        final copy = TaskDocumentVersionEntry(
          meta: await persistence.createMetadata(uuidV5Input: effect),
          data: TaskDocumentVersionData(
            documentId: document.id,
            number: 2,
            markdown: 'mine',
            author: TaskDocumentAuthor.agent,
            baseVersionId: v1.id,
          ),
        );
        await persistence.createDbEntity(copy, shouldAddGeolocation: false);

        final result = await applied(document, base: v1.id);

        expect(result.status, TaskDocumentWriteStatus.written);
        expect(result.version?.id, copy.id);
        expect(
          (await repository.document(document.id))?.data.current?.id,
          copy.id,
        );
        expect((await repository.versions(document.id)).length, 2);
      },
    );

    test(
      'a write whose document cannot be pointed at its version fails and '
      'keeps the row, which applying it again finishes',
      () async {
        final document = await created();
        final v1 = await written(document, 'one');
        persistence.refuseDocumentUpdates = true;

        final first = await applied(document, base: v1.id);

        expect(first.status, TaskDocumentWriteStatus.failed);
        expect(
          (await repository.document(document.id))?.data.current?.id,
          v1.id,
        );
        final kept = (await repository.versions(
          document.id,
        )).firstWhere((v) => v.data.markdown == 'mine');

        persistence.refuseDocumentUpdates = false;
        final again = await applied(document, base: v1.id);

        expect(again.status, TaskDocumentWriteStatus.written);
        expect(again.version?.id, kept.id);
        expect(
          (await repository.document(document.id))?.data.current?.id,
          kept.id,
        );
        expect((await repository.versions(document.id)).length, 2);
      },
    );

    test(
      'a derived version left unshown over another base is stale when a '
      'retry passes what the document shows now, and the document keeps '
      'the newer text',
      () async {
        final document = await created();
        // The first attempt stored its version over no base, then stopped.
        final draft = TaskDocumentVersionEntry(
          meta: await persistence.createMetadata(uuidV5Input: effect),
          data: TaskDocumentVersionData(
            documentId: document.id,
            number: 1,
            markdown: 'mine',
            author: TaskDocumentAuthor.agent,
          ),
        );
        await persistence.createDbEntity(draft, shouldAddGeolocation: false);
        final theirs = await written(document, 'theirs');

        // A new document's retry passes what the document shows now.
        final result = await applied(document, base: theirs.id);

        expect(result.status, TaskDocumentWriteStatus.stale);
        expect(
          (await repository.document(document.id))?.data.current?.id,
          theirs.id,
        );
      },
    );

    test(
      'a derived version a later version was written over comes back '
      'written when applied again, not stale',
      () async {
        final document = await created();
        final v1 = await written(document, 'one');
        final mine = (await applied(document, base: v1.id)).version!;
        await written(document, 'next', base: mine.id);

        final again = await applied(document, base: v1.id);

        expect(again.status, TaskDocumentWriteStatus.written);
        expect(again.version?.id, mine.id);
      },
    );

    test(
      'a peer that applied the same write and showed its version while this '
      'one stored it makes the write written, not stale',
      () async {
        final document = await created();
        final v1 = await written(document, 'one');
        persistence.afterVersionCreated = () async {
          final stored = (await repository.document(document.id))!;
          final mine = (await repository.versions(
            document.id,
          )).firstWhere((v) => v.data.markdown == 'mine');
          await persistence.updateDbEntity(
            stored.copyWith(
              meta: await persistence.updateMetadata(stored.meta),
              data: stored.data.copyWith(current: mine.ref),
            ),
          );
        };

        final result = await applied(document, base: v1.id);

        expect(result.status, TaskDocumentWriteStatus.written);
        final shown = (await repository.document(document.id))?.data.current;
        expect(shown?.id, result.version?.id);
        expect(
          (await repository.versions(document.id)).map((v) => v.id),
          contains(shown?.id),
        );
      },
    );

    test(
      'when the document moves on while the version is being stored, the '
      'write comes back stale and its row stays, unshown, in history: a '
      "peer's copy of it may be shown, and a deletion would win (#5255)",
      () async {
        final document = await created();
        final v1 = await written(document, 'one');
        late TaskDocumentVersionEntry landedMeanwhile;
        persistence.afterVersionCreated = () async {
          landedMeanwhile = await written(document, 'theirs', base: v1.id);
        };

        final mine = await repository.writeVersion(
          documentId: document.id,
          markdown: 'mine',
          author: TaskDocumentAuthor.user,
          baseVersionId: v1.id,
        );

        expect(mine.status, TaskDocumentWriteStatus.stale);
        expect(
          (await repository.document(document.id))?.data.current?.id,
          landedMeanwhile.id,
        );
        expect(
          (await repository.versions(document.id)).map((v) => v.data.markdown),
          containsAll(<String>['mine', 'theirs', 'one']),
        );
      },
    );

    test('reports a document that does not exist as missing', () async {
      final result = await repository.writeVersion(
        documentId: 'no-such-document',
        markdown: 'text',
        author: TaskDocumentAuthor.user,
        baseVersionId: null,
      );

      expect(result.status, TaskDocumentWriteStatus.missing);
    });

    test(
      'reports a document deleted while the version was being stored as '
      'missing, and deletes the version row',
      () async {
        final document = await created();
        persistence.afterVersionCreated = () async {
          await harness.journalRepository().deleteJournalEntity(document.id);
        };

        final result = await repository.writeVersion(
          documentId: document.id,
          markdown: 'text',
          author: TaskDocumentAuthor.user,
          baseVersionId: null,
        );

        expect(result.status, TaskDocumentWriteStatus.missing);
        expect(await repository.versions(document.id), isEmpty);
      },
    );
  });

  group('restore', () {
    test(
      'writes the older text as a new version by the user, so history stays '
      'whole',
      () async {
        final document = await created();
        final v1 = await written(document, 'one');
        final v2 = await written(document, 'two', base: v1.id);

        final restored = await repository.restore(
          versionId: v1.id,
          baseVersionId: v2.id,
        );

        expect(restored.status, TaskDocumentWriteStatus.written);
        expect(restored.version?.data.number, 3);
        expect(restored.version?.data.markdown, 'one');
        expect(restored.version?.data.author, TaskDocumentAuthor.user);
        expect(restored.version?.data.restoredFromVersionId, v1.id);
        expect((await repository.versions(document.id)).length, 3);
      },
    );

    test('of a text that rests on nothing recorded says so, whatever the one '
        'it replaces rests on', () async {
      final document = await created();
      final v1 = await written(document, 'We rowed.');
      final v2 = await repository.writeVersion(
        documentId: document.id,
        markdown: 'We rowed. We sang.',
        author: TaskDocumentAuthor.agent,
        baseVersionId: v1.id,
        passages: const [
          DocumentPassage(text: 'We sang.', sourceIds: ['memo']),
        ],
        sourceIds: ['memo'],
      );

      final restored = await repository.restore(
        versionId: v1.id,
        baseVersionId: v2.version!.id,
      );

      expect(restored.version?.data.sourceIds, isEmpty);
      expect(restored.version?.data.passages, isEmpty);
    });

    test('reports a version that does not exist as missing', () async {
      final result = await repository.restore(
        versionId: 'no-such-version',
        baseVersionId: null,
      );

      expect(result.status, TaskDocumentWriteStatus.missing);
    });

    test('carries what was said of the older text, which is the same text, '
        'so nothing has to describe it again', () async {
      final document = await created();
      final skillVersion = (await repository.writeVersion(
        documentId: document.id,
        markdown: 'one',
        author: TaskDocumentAuthor.agent,
        baseVersionId: null,
        summary: 'Feeding times for the colony.',
        oneLiner: 'When the colony is fed.',
      )).version!;
      final v2 = await written(document, 'two', base: skillVersion.id);
      handWritten.clear();

      final restored = await repository.restore(
        versionId: skillVersion.id,
        baseVersionId: v2.id,
      );

      expect(restored.version?.data.oneLiner, 'When the colony is fed.');
      expect(restored.version?.data.summary, 'Feeding times for the colony.');
      expect(handWritten, isEmpty);
    });

    test(
      'carries what was said of a hand-written version afterwards, while '
      'the document still holds it, and asks for no new description',
      () async {
        final document = await created();
        final v1 = await written(document, 'one');
        await repository.describe(
          documentId: document.id,
          versionId: v1.id,
          oneLiner: 'When the colony is fed.',
          summary: 'Feeding times for the colony.',
        );
        // Nothing described v2, so the document still says what v1 is.
        final v2 = await written(document, 'two', base: v1.id);
        handWritten.clear();

        final restored = await repository.restore(
          versionId: v1.id,
          baseVersionId: v2.id,
        );

        expect(restored.version?.data.oneLiner, 'When the colony is fed.');
        expect(restored.version?.data.summary, 'Feeding times for the colony.');
        expect(handWritten, isEmpty);
        // The older version itself stays as it was written.
        expect(await repository.version(v1.id), v1);
      },
    );

    test('does not carry what the document says of another version', () async {
      final document = await created();
      final v1 = await written(document, 'one');
      final v2 = await written(document, 'two', base: v1.id);
      await repository.describe(
        documentId: document.id,
        versionId: v2.id,
        oneLiner: 'Said of the second text.',
      );
      handWritten.clear();

      final restored = await repository.restore(
        versionId: v1.id,
        baseVersionId: v2.id,
      );

      expect(restored.version?.data.oneLiner, isNull);
      expect(handWritten.single.id, restored.version!.id);
    });

    test('of a version nothing was said of hands the restored version on to '
        'be described', () async {
      final document = await created();
      final v1 = await written(document, 'one');
      final v2 = await written(document, 'two', base: v1.id);
      handWritten.clear();

      final restored = await repository.restore(
        versionId: v1.id,
        baseVersionId: v2.id,
      );

      expect(handWritten.single.id, restored.version!.id);
    });
  });

  group('onHandWritten', () {
    test('is told of a version the user wrote, once the document shows '
        'it', () async {
      final document = await created();

      final v1 = await written(document, 'Feed at noon.');

      expect(handWritten.single.id, v1.id);
      expect((await repository.document(document.id))!.data.current?.id, v1.id);
    });

    test("is not told of the agent's version", () async {
      final document = await created();

      await repository.writeVersion(
        documentId: document.id,
        markdown: 'Feed at noon.',
        author: TaskDocumentAuthor.agent,
        baseVersionId: null,
      );

      expect(handWritten, isEmpty);
    });

    test('is not told of a text with nothing in it', () async {
      final document = await created();

      await written(document, '  \n');

      expect(handWritten, isEmpty);
    });

    test('is not told of a write the document refused as stale', () async {
      final document = await created();
      final v1 = await written(document, 'one');
      handWritten.clear();

      final result = await repository.writeVersion(
        documentId: document.id,
        markdown: 'late',
        author: TaskDocumentAuthor.user,
        baseVersionId: null,
      );

      expect(result.status, TaskDocumentWriteStatus.stale);
      expect(handWritten, isEmpty);
      expect((await repository.document(document.id))!.data.current?.id, v1.id);
    });

    test('a repository nobody listens to writes as before', () async {
      final silent = TaskDocumentRepository(
        journalDb: harness.journalDb,
        persistenceLogic: persistence,
        journalRepository: harness.journalRepository(),
      );
      final document = await created();

      final result = await silent.writeVersion(
        documentId: document.id,
        markdown: 'Feed at noon.',
        author: TaskDocumentAuthor.user,
        baseVersionId: null,
      );

      expect(result.status, TaskDocumentWriteStatus.written);
    });
  });

  group('describe', () {
    test('records what the shown version is on the document, and leaves the '
        'version row as it was written', () async {
      final document = await created();
      final v1 = await written(document, 'Feed at noon.');

      final described = await repository.describe(
        documentId: document.id,
        versionId: v1.id,
        oneLiner: 'When the colony is fed.',
        summary: 'The colony is fed at noon.',
      );

      expect(described, isTrue);
      final stored = (await repository.document(document.id))!;
      expect(
        stored.data.description,
        TaskDocumentDescription(
          versionId: v1.id,
          oneLiner: 'When the colony is fed.',
          summary: 'The colony is fed at noon.',
        ),
      );
      expect(stored.data.current?.id, v1.id);
      expect(stored.data.title, 'Client one-pager');
      expect(await repository.version(v1.id), v1);
    });

    test('keeps the edit instant of the row, under a clock that moved on: '
        "a description is no edit of the user's, so it does not outrank a "
        'rename made on another device meanwhile', () async {
      final document = await created();
      final v1 = await written(document, 'Feed at noon.');
      final before = (await repository.document(document.id))!;

      await repository.describe(
        documentId: document.id,
        versionId: v1.id,
        oneLiner: 'When the colony is fed.',
      );

      final after = (await repository.document(document.id))!;
      expect(after.meta.updatedAt, before.meta.updatedAt);
      expect(after.meta.utcOffset, before.meta.utcOffset);
      expect(after.meta.vectorClock, isNot(before.meta.vectorClock));
    });

    test('says nothing of a version the document no longer shows', () async {
      final document = await created();
      final v1 = await written(document, 'one');
      final v2 = await written(document, 'two', base: v1.id);

      final described = await repository.describe(
        documentId: document.id,
        versionId: v1.id,
        oneLiner: 'The first text.',
      );

      expect(described, isFalse);
      final stored = (await repository.document(document.id))!;
      expect(stored.data.description, isNull);
      expect(stored.data.current?.id, v2.id);
    });

    test('the same description again is kept without another write', () async {
      final document = await created();
      final v1 = await written(document, 'one');
      await repository.describe(
        documentId: document.id,
        versionId: v1.id,
        oneLiner: 'The first text.',
      );
      final before = (await repository.document(document.id))!;

      final again = await repository.describe(
        documentId: document.id,
        versionId: v1.id,
        oneLiner: 'The first text.',
      );

      expect(again, isTrue);
      expect(
        (await repository.document(document.id))!.meta.vectorClock,
        before.meta.vectorClock,
      );
    });

    test('is false for a document that does not exist', () async {
      expect(
        await repository.describe(
          documentId: 'no-such-document',
          versionId: 'v1',
          oneLiner: 'Nothing.',
        ),
        isFalse,
      );
    });

    test(
      'is false when storing fails, and the document is unchanged',
      () async {
        final document = await created();
        final v1 = await written(document, 'one');
        persistence.refuseDocumentUpdates = true;

        final described = await repository.describe(
          documentId: document.id,
          versionId: v1.id,
          oneLiner: 'The first text.',
        );

        expect(described, isFalse);
        expect(
          (await repository.document(document.id))!.data.description,
          isNull,
        );
      },
    );
  });

  group('taskIdOf', () {
    test('names the task that holds the document', () async {
      final document = await created();

      expect(await repository.taskIdOf(document.id), taskId);
    });

    test('is null for an entry no task links to', () async {
      expect(await repository.taskIdOf('no-such-document'), isNull);
    });
  });

  group('rename', () {
    test('renames the document and keeps the version it shows', () async {
      final document = await created();
      final v1 = await written(document, 'one');

      expect(
        await repository.rename(document.id, 'Meeting summary'),
        TaskDocumentWriteStatus.written,
      );

      final stored = await repository.document(document.id);
      expect(stored?.data.title, 'Meeting summary');
      expect(stored?.data.current?.id, v1.id);
      expect(await repository.versions(document.id), hasLength(1));
    });

    test('of a closed report is a version, so its history has it', () async {
      final document = await created();
      final v1 = await written(document, 'one');
      await repository.close(documentId: document.id, versionId: v1.id);

      expect(
        await repository.rename(document.id, 'The regatta'),
        TaskDocumentWriteStatus.written,
      );

      final stored = (await repository.document(document.id))!;
      final shown = (await repository.currentVersion(stored))!;
      expect(stored.data.title, 'The regatta');
      expect(stored.data.closing?.versionId, v1.id);
      expect(stored.data.isClosed, isFalse);
      expect(shown.data.number, 2);
      expect(shown.data.title, 'The regatta');
      expect(shown.data.markdown, 'one');
    });

    test('of a report that is closed meanwhile is a version too', () async {
      final document = await created();
      final v1 = await written(document, 'one');

      final (_, renamed) = await (
        repository.close(documentId: document.id, versionId: v1.id),
        repository.rename(document.id, 'The regatta'),
      ).wait;

      expect(renamed, TaskDocumentWriteStatus.written);
      expect(await repository.versions(document.id), hasLength(2));
      final stored = (await repository.document(document.id))!;
      expect(stored.data.title, 'The regatta');
      expect(stored.data.isClosed, isFalse);
    });

    test('renames nothing that does not exist', () async {
      expect(
        await repository.rename('no-such-document', 'Notes'),
        TaskDocumentWriteStatus.missing,
      );
    });
  });

  group('a new title', () {
    test('is on the document and on the version that brought it, and what was '
        'said of the same text is said again without asking a model', () async {
      final document = await created();
      final v1 = await written(document, 'one');
      await repository.describe(
        documentId: document.id,
        versionId: v1.id,
        oneLiner: 'About one.',
      );
      handWritten.clear();

      final renamed = await repository.writeVersion(
        documentId: document.id,
        markdown: 'one',
        author: TaskDocumentAuthor.user,
        baseVersionId: v1.id,
        title: 'Meeting summary',
      );

      final stored = await repository.document(document.id);
      expect(stored?.data.title, 'Meeting summary');
      expect(stored?.data.current?.id, renamed.version!.id);
      expect(renamed.version!.data.title, 'Meeting summary');
      expect(renamed.version!.data.oneLiner, 'About one.');
      expect(handWritten, isEmpty);
    });

    test('that is the old one is no change', () async {
      final document = await created();

      final result = await repository.writeVersion(
        documentId: document.id,
        markdown: 'one',
        author: TaskDocumentAuthor.user,
        baseVersionId: null,
        title: 'Client one-pager',
      );

      expect(result.version!.data.title, isNull);
    });
  });

  test('a month has one chapter, found by its link, with an earlier month left '
      'alone (ADR 0223)', () async {
    final november = tunnelMonthNotesId(DateTime(2024, 11));
    final chapter = (await repository.createChapter(
      monthId: november,
      title: 'November 2024',
    ))!;
    await repository.writeVersion(
      documentId: chapter.id,
      markdown: 'Eleven seals.',
      author: TaskDocumentAuthor.agent,
      baseVersionId: null,
    );

    expect((await repository.chapterOf(november))!.id, chapter.id);
    expect(
      (await repository.forTask(november)).map((it) => it.id),
      [chapter.id],
    );
    expect(chapter.meta.categoryId, isNull);
    expect(
      (await repository.createChapter(monthId: november, title: 'Again'))!.id,
      chapter.id,
    );
    expect(
      await repository.chapterOf(tunnelMonthNotesId(DateTime(2024, 10))),
      isNull,
    );
  });

  test('a chapter deleted elsewhere while it is created is not brought '
      'back', () async {
    final november = tunnelMonthNotesId(DateTime(2024, 11));
    late String id;
    Future<TaskDocumentEntry?> create() =>
        repository.createChapter(monthId: november, title: 'November 2024');
    persistence.beforeDocumentCreated = () async {
      id = (await create())!.id;
      await repository.delete(id);
    };
    expect(await create(), isNull);
    expect(await repository.document(id), isNull);
    // The next one is another.
    expect((await create())!.id, isNot(id));
  });

  group('a report (ADR 0217)', () {
    const passages = [
      DocumentPassage(text: 'We rowed out at six.', sourceIds: ['memo']),
      DocumentPassage(text: 'It rained.'),
    ];
    const text = 'We rowed out at six. It rained.';
    late TaskDocumentEntry report;
    late TaskDocumentVersionEntry draft;

    setUp(() async {
      await persistence.createDbEntity(
        testRehearsalEvent.copyWith(
          meta: testRehearsalEvent.meta.copyWith(categoryId: 'colony'),
        ),
      );
      report = (await repository.createReport(
        eventId: testRehearsalEvent.meta.id,
        title: 'The regatta',
      ))!;
      draft = (await repository.writeVersion(
        documentId: report.id,
        markdown: text,
        author: TaskDocumentAuthor.agent,
        baseVersionId: null,
        passages: passages,
        sourceIds: ['memo', 'note'],
      )).version!;
    });

    Future<TaskDocumentWriteResult> edit(
      String markdown, {
      TaskDocumentAuthor author = TaskDocumentAuthor.user,
      TaskDocumentClosing? overClosing,
    }) async => repository.writeVersion(
      overClosing: overClosing,
      documentId: report.id,
      markdown: markdown,
      author: author,
      baseVersionId: (await repository.document(report.id))!.data.current?.id,
    );

    Future<List<TaskDocumentClosing>?> closings() async =>
        (await repository.document(report.id))?.data.closings;

    Future<TaskDocumentWriteStatus> close(String versionId) =>
        repository.close(documentId: report.id, versionId: versionId);

    test('is held by its event, in its category', () async {
      final held = await repository.forTask(testRehearsalEvent.meta.id);

      expect(held.map((it) => it.id), [report.id]);
      expect(report.meta.categoryId, 'colony');
    });

    test('keeps where a sentence comes from until the user changes it, and has '
        'it back with the version that had it', () async {
      final edited = await edit('We rowed out at six. It poured.');
      expect(edited.version!.data.passages, [passages.first]);
      expect(edited.version!.data.sourceIds, ['memo', 'note']);

      final restored = await repository.restore(
        versionId: draft.id,
        baseVersionId: edited.version!.id,
      );
      expect(restored.version!.data.passages, passages);
    });

    test(
      'is the only one of its event, and one that was deleted is followed by '
      'another',
      () async {
        Future<String?> again() async => (await repository.createReport(
          eventId: testRehearsalEvent.meta.id,
          title: 'Again',
        ))?.id;
        expect(await again(), report.id);

        await repository.delete(report.id);
        final next = await again();
        expect(next, isNotNull);
        expect(next, isNot(report.id));
        expect(await again(), next);
      },
    );

    test(
      'is linked to its event again when only storing it had worked',
      () async {
        final eventId = testRehearsalEvent.meta.id;
        Future<void> unlinked() async {
          for (final link in await harness.journalDb.linksBetween(
            eventId,
            (await repository.reportOf(eventId))!.id,
          )) {
            await harness.journalDb.upsertEntryLink(
              link.copyWith(deletedAt: DateTime(2024, 7, 3), hidden: true),
            );
          }
        }

        await repository.delete(report.id);
        await repository.createReport(eventId: eventId, title: 'Again');
        await unlinked();
        expect(await repository.forTask(eventId), isEmpty);

        // While that fails there is none to write to, as nobody would find it.
        persistence.refuseLinks = true;
        expect(
          await repository.createReport(eventId: eventId, title: 'Again'),
          isNull,
        );
        persistence.refuseLinks = false;

        final again = await repository.createReport(
          eventId: eventId,
          title: 'Again',
        );
        expect(
          (await repository.forTask(eventId)).map((it) => it.id),
          [again!.id],
        );
      },
    );

    test('is closed with the version the user confirmed, and once changed is '
        'open until they confirm that', () async {
      final at = DateTime.utc(2024, 7, 2, 21, 30);
      final first = TaskDocumentClosing(
        versionId: draft.id,
        title: report.data.title,
        closedAt: at,
      );
      await withClock(Clock.fixed(at), () async {
        // The second tap changes nothing.
        for (var i = 0; i < 2; i++) {
          expect(await close(draft.id), TaskDocumentWriteStatus.written);
        }
      });
      expect(await closings(), [first]);
      expect((await repository.document(report.id))!.data.isClosed, isTrue);

      final edited = await edit('We rowed out at seven.');
      expect(edited.status, TaskDocumentWriteStatus.written);
      expect((await repository.document(report.id))!.data.isClosed, isFalse);
      expect((await repository.version(draft.id))!.data.markdown, text);

      // This device's clock is behind the one it was first closed on.
      await withClock(
        Clock.fixed(at.subtract(const Duration(hours: 1))),
        () => close(edited.version!.id),
      );
      expect(await closings(), [
        first,
        TaskDocumentClosing(
          versionId: edited.version!.id,
          title: report.data.title,
          closedAt: at.add(const Duration(milliseconds: 1)),
        ),
      ]);
      expect((await repository.document(report.id))!.data.isClosed, isTrue);
    });

    test('is not closed with a text nobody confirmed', () async {
      await edit('We rowed out at seven.');

      expect(await close(draft.id), TaskDocumentWriteStatus.stale);
      expect(await closings(), isNull);
      expect(
        await repository.close(documentId: 'nobody', versionId: draft.id),
        TaskDocumentWriteStatus.missing,
      );
      persistence.refuseDocumentUpdates = true;
      final shown = (await repository.document(report.id))!.data.current!;
      expect(await close(shown.id), TaskDocumentWriteStatus.failed);
    });

    test('takes nothing from the agent on its own once it is closed, also when '
        'that happens while the agent writes', () async {
      persistence.afterVersionCreated = () => close(draft.id);
      for (var i = 0; i < 2; i++) {
        final late = await edit('More.', author: TaskDocumentAuthor.agent);
        expect(late.status, TaskDocumentWriteStatus.stale);
      }
      expect(
        (await repository.document(report.id))!.data.current?.id,
        draft.id,
      );
    });

    test(
      'takes what the user asked the agent to add to a closed one, unless it '
      'was closed anew meanwhile',
      () async {
        await close(draft.id);
        final closing = (await closings())!.single;
        final added = await edit(
          '$text More.',
          author: TaskDocumentAuthor.agent,
          overClosing: closing,
        );
        expect(added.status, TaskDocumentWriteStatus.written);

        await close(added.version!.id);
        final late = await edit(
          'Even more.',
          author: TaskDocumentAuthor.agent,
          overClosing: closing,
        );
        expect(late.status, TaskDocumentWriteStatus.stale);
      },
    );
  });

  group('delete', () {
    test('deletes the document and every version of it', () async {
      final document = await created();
      final v1 = await written(document, 'one');
      await written(document, 'two', base: v1.id);

      expect(await repository.delete(document.id), isTrue);

      expect(await repository.document(document.id), isNull);
      expect(await repository.versions(document.id), isEmpty);
      expect(await repository.forTask(taskId), isEmpty);
    });

    test('a document keeps when a version of it could not be deleted, so that '
        'it can be tried again', () async {
      final document = await created();
      final version = await written(document, 'one');
      final journal = MockJournalRepository();
      when(
        () => journal.deleteJournalEntity(any()),
      ).thenAnswer(
        (call) async => call.positionalArguments.single != version.id,
      );
      final refusing = TaskDocumentRepository(
        journalDb: harness.journalDb,
        persistenceLogic: persistence,
        journalRepository: journal,
      );
      expect(await refusing.delete(document.id), isFalse);
      verifyNever(() => journal.deleteJournalEntity(document.id));
    });

    test('a deleted document is listed as deleted from its task, and a live '
        'one is not', () async {
      final kept = await created();
      final removed = await created();

      await repository.delete(removed.id);

      expect(
        (await repository.deletedForTask(taskId)).map((d) => d.id),
        [removed.id],
      );
      expect((await repository.forTask(taskId)).map((d) => d.id), [kept.id]);
    });
  });
}
