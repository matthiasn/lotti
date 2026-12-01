import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/service/task_document_agent_source.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../test_data/test_data.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  final harness = RealJournalPersistence();
  late TaskDocumentRepository repository;
  late TaskDocumentAgentSource source;
  final taskId = testTask.meta.id;

  setUp(() async {
    await harness.setUp();
    repository = TaskDocumentRepository(
      journalDb: harness.journalDb,
      persistenceLogic: harness.persistenceLogic,
      journalRepository: harness.journalRepository(),
    );
    source = TaskDocumentAgentSource(repository);
    await harness.persistenceLogic.createDbEntity(testTask);
  });

  tearDown(harness.tearDown);

  /// A document on the task with [text] as its first version, by the user
  /// — dictated, transcribing [recordingId], when one is given.
  Future<({String documentId, String versionId})> documentWith(
    String text, {
    String? recordingId,
  }) async {
    final document = (await repository.create(
      taskId: taskId,
      title: 'Launch brief',
    ))!;
    final written = await repository.writeVersion(
      documentId: document.id,
      markdown: text,
      author: TaskDocumentAuthor.user,
      baseVersionId: null,
      recordingId: recordingId,
    );
    return (documentId: document.id, versionId: written.version!.id);
  }

  Future<TaskDocumentApplyOutcome> apply({
    String markdown = '# Brief, revised',
    String? documentId,
    String? newTitle,
    String? baseVersionId,
    String effectKey = 'change-set-1:0',
  }) => source.apply(
    taskId: taskId,
    markdown: markdown,
    documentId: documentId,
    newTitle: newTitle,
    baseVersionId: baseVersionId,
    changeSummary: 'Tightens the tone.',
    changeEffectKey: effectKey,
    documentUuidV5Input: 'change-effect:$effectKey:task-document',
    versionUuidV5Input: 'change-effect:$effectKey:task-document-version',
  );

  test(
    "lists the task's documents with the version each shows, and reads one "
    'only of this task',
    () async {
      final doc = await documentWith('# Brief');

      final summary = (await source.documentsOf(taskId)).single;
      expect(summary.id, doc.documentId);
      expect(summary.title, 'Launch brief');
      expect(summary.versionId, doc.versionId);
      expect(summary.versionNumber, 1);

      final text = await source.read(
        taskId: taskId,
        documentId: doc.documentId,
      );
      expect(text?.markdown, '# Brief');
      expect(
        await source.read(taskId: 'another-task', documentId: doc.documentId),
        isNull,
      );
    },
  );

  test(
    "writes the confirmed text as the agent's next version over its base, "
    'with its summary and provenance',
    () async {
      final doc = await documentWith('# Brief');

      final outcome = await apply(
        documentId: doc.documentId,
        baseVersionId: doc.versionId,
      );

      expect(outcome, isA<TaskDocumentApplied>());
      final current = (await repository.versions(doc.documentId)).first;
      expect((outcome as TaskDocumentApplied).versionId, current.id);
      expect(current.data.number, 2);
      expect(current.data.markdown, '# Brief, revised');
      expect(current.data.author, TaskDocumentAuthor.agent);
      expect(current.data.changeSummary, 'Tightens the tone.');
      expect(current.data.changeEffectKey, 'change-set-1:0');
    },
  );

  test(
    'applying the same confirmation twice writes one version, even after '
    'the first moved the document on',
    () async {
      final doc = await documentWith('# Brief');

      final first = await apply(
        documentId: doc.documentId,
        baseVersionId: doc.versionId,
      );
      final second = await apply(
        documentId: doc.documentId,
        baseVersionId: doc.versionId,
      );

      expect(
        (second as TaskDocumentApplied).versionId,
        (first as TaskDocumentApplied).versionId,
      );
      expect(await repository.versions(doc.documentId), hasLength(2));
    },
  );

  test(
    'a version drafted against an older version is refused for good, and '
    'nothing is written',
    () async {
      final doc = await documentWith('# Brief');
      await repository.writeVersion(
        documentId: doc.documentId,
        markdown: '# Brief, edited by hand',
        author: TaskDocumentAuthor.user,
        baseVersionId: doc.versionId,
      );

      final outcome = await apply(
        documentId: doc.documentId,
        baseVersionId: doc.versionId,
      );

      expect(outcome, isA<TaskDocumentApplyRefused>());
      expect((outcome as TaskDocumentApplyRefused).permanent, isTrue);
      expect(await repository.versions(doc.documentId), hasLength(2));
    },
  );

  test(
    'a new document is created with the text as its first version, once '
    'however often the confirmation applies',
    () async {
      final first = await apply(newTitle: '  Meeting summary  ');
      final second = await apply(newTitle: 'Meeting summary');

      final documents = await repository.forTask(taskId);
      expect(documents.single.data.title, 'Meeting summary');
      final versions = await repository.versions(documents.single.id);
      expect(versions.single.data.author, TaskDocumentAuthor.agent);
      expect(
        (second as TaskDocumentApplied).versionId,
        (first as TaskDocumentApplied).versionId,
      );
    },
  );

  test(
    'a document that is not on the task, or no document and no title, is '
    'refused for good',
    () async {
      final elsewhere = await apply(documentId: 'not-on-this-task');
      final neither = await apply();

      for (final outcome in [elsewhere, neither]) {
        expect(outcome, isA<TaskDocumentApplyRefused>());
        expect((outcome as TaskDocumentApplyRefused).permanent, isTrue);
      }
    },
  );

  test(
    'a document deleted while the version is written is refused for good; a '
    'version that could not be stored, for now',
    () async {
      final doc = await documentWith('# Brief');
      for (final (status, permanent) in [
        (TaskDocumentWriteStatus.missing, true),
        (TaskDocumentWriteStatus.failed, false),
      ]) {
        final racing = TaskDocumentAgentSource(
          _WritesWith(
            status,
            journalDb: harness.journalDb,
            persistenceLogic: harness.persistenceLogic,
            journalRepository: harness.journalRepository(),
          ),
        );

        final outcome = await racing.apply(
          taskId: taskId,
          markdown: '# Brief, revised',
          documentId: doc.documentId,
          baseVersionId: doc.versionId,
          documentUuidV5Input: 'change-effect:x:task-document',
          versionUuidV5Input: 'change-effect:x:task-document-version',
        );

        expect(outcome, isA<TaskDocumentApplyRefused>());
        expect((outcome as TaskDocumentApplyRefused).permanent, permanent);
      }
    },
  );

  group('a dictation', () {
    test(
      'a document whose version is a dictation is listed and read as one',
      () async {
        final doc = await documentWith('so the launch is', recordingId: 'a-1');

        expect((await source.documentsOf(taskId)).single.dictated, isTrue);
        final text = await source.read(
          taskId: taskId,
          documentId: doc.documentId,
        );
        expect(text!.summary.dictated, isTrue);
      },
    );

    test(
      'a hand-written version, or no version yet, is no dictation',
      () async {
        await documentWith('# Brief');
        await repository.create(taskId: taskId, title: 'Empty');

        expect(
          (await source.documentsOf(taskId)).map((d) => d.dictated),
          [false, false],
        );
      },
    );

    test(
      'once the agent writes it up, the document is no longer one',
      () async {
        final doc = await documentWith('so the launch is', recordingId: 'a-1');

        await apply(
          documentId: doc.documentId,
          baseVersionId: doc.versionId,
          markdown: '# Launch',
        );

        expect((await source.documentsOf(taskId)).single.dictated, isFalse);
      },
    );

    test('a title given with the document renames it once written', () async {
      final doc = await documentWith('so the launch is', recordingId: 'a-1');

      final outcome = await apply(
        documentId: doc.documentId,
        baseVersionId: doc.versionId,
        newTitle: '  Launch plan ',
      );

      expect(outcome, isA<TaskDocumentApplied>());
      expect(
        (await repository.document(doc.documentId))!.data.title,
        'Launch plan',
      );
    });

    test('a blank title given with the document keeps its title', () async {
      final doc = await documentWith('so the launch is', recordingId: 'a-1');

      await apply(
        documentId: doc.documentId,
        baseVersionId: doc.versionId,
        newTitle: '  ',
      );

      expect(
        (await repository.document(doc.documentId))!.data.title,
        'Launch brief',
      );
    });

    test('a rename that does not land is a write still to finish, and '
        'applying it again names the document', () async {
      final renames = _RenameFails(
        journalDb: harness.journalDb,
        persistenceLogic: harness.persistenceLogic,
        journalRepository: harness.journalRepository(),
      );
      repository = renames;
      source = TaskDocumentAgentSource(renames);
      final doc = await documentWith(
        'so the launch is on friday',
        recordingId: 'a-1',
      );

      final first = await apply(
        documentId: doc.documentId,
        baseVersionId: doc.versionId,
        newTitle: 'Launch plan',
      );
      expect(first, isA<TaskDocumentApplyRefused>());
      expect((first as TaskDocumentApplyRefused).permanent, isFalse);

      renames.fails = false;
      final again = await apply(
        documentId: doc.documentId,
        baseVersionId: doc.versionId,
        newTitle: 'Launch plan',
      );
      expect(again, isA<TaskDocumentApplied>());
      expect(
        (await renames.document(doc.documentId))!.data.title,
        'Launch plan',
      );
      expect(await renames.versions(doc.documentId), hasLength(2));
    });

    test('a write that comes back stale renames nothing', () async {
      final doc = await documentWith('so the launch is', recordingId: 'a-1');

      final outcome = await apply(
        documentId: doc.documentId,
        baseVersionId: 'an-older-version',
        newTitle: 'Launch plan',
      );

      expect(outcome, isA<TaskDocumentApplyRefused>());
      expect(
        (await repository.document(doc.documentId))!.data.title,
        'Launch brief',
      );
    });
  });
}

/// The real repository, except that every version write ends with [status]
/// — what a document deleted, or a store that fails, mid-write returns.
class _WritesWith extends TaskDocumentRepository {
  _WritesWith(
    this.status, {
    required super.journalDb,
    required super.persistenceLogic,
    required super.journalRepository,
  });

  final TaskDocumentWriteStatus status;

  @override
  Future<TaskDocumentWriteResult> writeVersion({
    required String documentId,
    required String markdown,
    required TaskDocumentAuthor author,
    required String? baseVersionId,
    String? changeSummary,
    String? changeEffectKey,
    String? restoredFromVersionId,
    String? recordingId,
    String? uuidV5Input,
  }) async => (status: status, version: null);
}

/// The real repository, except that a rename fails while [fails] is set —
/// a metadata update that could not be stored.
class _RenameFails extends TaskDocumentRepository {
  _RenameFails({
    required super.journalDb,
    required super.persistenceLogic,
    required super.journalRepository,
  });

  bool fails = true;

  @override
  Future<bool> rename(String documentId, String title) async =>
      !fails && await super.rename(documentId, title);
}
