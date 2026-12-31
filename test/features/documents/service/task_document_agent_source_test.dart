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
  // The harness fakes the documents path through the binding's messenger.
  TestWidgetsFlutterBinding.ensureInitialized();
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

  /// A document on the task with [text] as its first version, by the user.
  Future<({String documentId, String versionId})> documentWith(
    String text,
  ) async {
    final document = (await repository.create(
      taskId: taskId,
      title: 'Launch brief',
    ))!;
    final written = await repository.writeVersion(
      documentId: document.id,
      markdown: text,
      author: TaskDocumentAuthor.user,
      baseVersionId: null,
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
    modelId: 'mistral-large-4',
    changeEffectKey: effectKey,
    documentUuidV5Input: 'change-effect:$effectKey:task-document',
    versionUuidV5Input: 'change-effect:$effectKey:task-document-version',
  );

  group("a proposed document's first draft (ADR 0187)", () {
    const effectKey = 'change-set-1:0';
    Future<TaskDocumentApplyOutcome> firstDraft(String draftId, String text) =>
        source.apply(
          taskId: taskId,
          markdown: text,
          newTitle: 'Roll-call prompt',
          changeEffectKey: effectKey,
          summary: 'Summary of $draftId.',
          skillId: 'skill-prompt-gen',
          oneLiner: 'One line of $draftId.',
          skillRevision: 'rev-$draftId',
          sources: const ['pullRequests'],
          documentUuidV5Input: 'change-effect:$effectKey:task-document',
          versionUuidV5Input:
              'change-effect:$effectKey:task-document-version:$draftId',
          firstDraft: true,
        );

    test(
      'arriving after another device stored its own, joins the history '
      'beside it and leaves that one shown; storing it again adds nothing',
      () async {
        final peer = await firstDraft('draft-peer', 'Peer text.');
        final local = await firstDraft('draft-local', 'Local text.');
        final again = await firstDraft('draft-local', 'Local text.');

        expect(peer, isA<TaskDocumentApplied>());
        expect(local, isA<TaskDocumentApplied>());
        peer as TaskDocumentApplied;
        local as TaskDocumentApplied;
        expect(local.documentId, peer.documentId);
        expect((again as TaskDocumentApplied).versionId, local.versionId);
        final document = await repository.document(peer.documentId);
        expect(document!.data.current!.id, peer.versionId);
        final history = await repository.versions(peer.documentId);
        expect(history, hasLength(2));
        expect(history.map((v) => v.data.number), everyElement(1));
        final kept = history.firstWhere((v) => v.id == local.versionId);
        expect(kept.data.markdown, 'Local text.');
        expect(kept.data.summary, 'Summary of draft-local.');
        expect(kept.data.skillId, 'skill-prompt-gen');
        expect(kept.data.oneLiner, 'One line of draft-local.');
        expect(kept.data.skillRevision, 'rev-draft-local');
        expect(kept.data.sources, ['pullRequests']);
        expect(kept.data.baseVersionId, isNull);
      },
    );

    test('of a document deleted since, is refused for good', () async {
      final first = await firstDraft('draft-1', 'Text.');
      await repository.delete((first as TaskDocumentApplied).documentId);

      final retried = await firstDraft('draft-2', 'Other text.');

      expect(
        retried,
        isA<TaskDocumentApplyRefused>().having(
          (r) => r.permanent,
          'permanent',
          isTrue,
        ),
      );
      expect(await repository.document(first.documentId), isNull);
    });
  });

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
      // Live, so neither deleted nor listed as deleted.
      expect(summary.deletedAt, isNull);
      expect(await source.deletedDocumentsOf(taskId), isEmpty);
      // When that version was written, as the document's head records it.
      final document = await repository.document(doc.documentId);
      expect(summary.writtenAt, document!.data.current!.createdAt);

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
    'lists a document the user deleted with when its last version was '
    'written and when it was deleted, and no longer as a live one',
    () async {
      final doc = await documentWith('# Brief');
      final shown = await repository.document(doc.documentId);

      await repository.delete(doc.documentId);

      expect(await source.documentsOf(taskId), isEmpty);
      final deleted = (await source.deletedDocumentsOf(taskId)).single;
      expect(deleted.id, doc.documentId);
      expect(deleted.title, 'Launch brief');
      expect(deleted.versionNumber, 1);
      expect(deleted.writtenAt, shown!.data.current!.createdAt);
      expect(deleted.deletedAt, isNotNull);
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
      expect(current.data.modelId, 'mistral-large-4');
    },
  );

  test(
    'a skill-drafted document keeps its summary and skill; reading it names '
    "the skill, and the agent's revision keeps the skill but not the summary",
    () async {
      final created = await source.apply(
        taskId: taskId,
        markdown: 'You are fixing the sync stall.',
        newTitle: 'Sync fix prompt',
        summary: 'Fix the sync stall.',
        skillId: 'skill-prompt-gen-001',
        oneLiner: 'A prompt for the sync fix.',
        skillRevision: 'rev-1',
        sources: const ['linkedTasks'],
        documentUuidV5Input: 'own:task-document',
        versionUuidV5Input: 'own:task-document-version',
      );
      final first = created as TaskDocumentApplied;
      final version = await repository.version(first.versionId);
      expect(version!.data.summary, 'Fix the sync stall.');
      expect(version.data.skillId, 'skill-prompt-gen-001');
      expect(version.data.oneLiner, 'A prompt for the sync fix.');
      expect(version.data.skillRevision, 'rev-1');
      expect(version.data.sources, ['linkedTasks']);

      final text = await source.read(
        taskId: taskId,
        documentId: first.documentId,
      );
      expect(text!.skillId, 'skill-prompt-gen-001');

      final revised = await apply(
        documentId: first.documentId,
        baseVersionId: first.versionId,
      );
      final next = await repository.version(
        (revised as TaskDocumentApplied).versionId,
      );
      expect(next!.data.skillId, 'skill-prompt-gen-001');
      expect(next.data.summary, isNull);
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
}

/// The real repository, except that every version write ends with [status]
/// — what a document deleted, or a store that fails, mid-write returns.
class _WritesWith extends TaskDocumentRepository {
  new(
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
    String? summary,
    String? skillId,
    String? oneLiner,
    String? skillRevision,
    List<String>? sources,
    String? modelId,
    String? title,
    List<DocumentPassage>? passages,
    List<String>? sourceIds,
    TaskDocumentClosing? overClosing,
    String? uuidV5Input,
  }) async => (status: status, version: null);
}
