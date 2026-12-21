import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/agents/model/task_document_generator.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/service/proposed_document_drafts.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/workflow/proposed_document_handler.dart';
import 'package:lotti/features/agents/workflow/task_document_tool_handler.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../fake_task_document_source.dart';

void main() {
  late SettingsDb settingsDb;

  setUpAll(registerAllFallbackValues);
  late ProposedDocumentDrafts drafts;
  late FakeTaskDocumentSource source;
  late MockTaskDocumentGenerator generator;
  late MockJournalDb journalDb;
  late List<String> generatedVersionIds;

  const effect = ChangeEffect(key: 'set-1:0:abc');
  const args = {
    'newTitle': ' Roll-call prompt ',
    'request': 'Describe the roll-call bug.',
    'skillId': 'skill-prompt-gen',
    'modelId': 'model-local',
    'profileId': 'profile-penguin',
  };

  void documentExists({
    required bool exists,
    bool written = true,
    bool deleted = false,
  }) =>
      when(
        () => journalDb.journalEntityMapForIdsIncludingDeleted(any()),
      ).thenAnswer(
        (invocation) async => {
          if (exists)
            for (final id
                in invocation.positionalArguments.first as List<String>)
              id: TaskDocumentEntry(
                meta: testTextEntry.meta.copyWith(
                  id: id,
                  deletedAt: deleted ? DateTime(2026, 12, 13) : null,
                ),
                data: TaskDocumentData(
                  title: 'Roll-call prompt',
                  current: written
                      ? TaskDocumentVersionRef(
                          id: 'v-1',
                          number: 1,
                          createdAt: DateTime(2026, 12, 12),
                        )
                      : null,
                ),
              ),
        },
      );

  void generates(TaskDocumentGeneration outcome) =>
      when(
        () => generator.generate(
          taskId: any(named: 'taskId'),
          skillId: any(named: 'skillId'),
          modelId: any(named: 'modelId'),
          profileId: any(named: 'profileId'),
          request: any(named: 'request'),
          versionId: any(named: 'versionId'),
          sources: any(named: 'sources'),
          imageIds: any(named: 'imageIds'),
          thinkingMode: any(named: 'thinkingMode'),
        ),
      ).thenAnswer((invocation) async {
        generatedVersionIds.add(
          invocation.namedArguments[#versionId] as String,
        );
        return outcome;
      });

  int calls() => generatedVersionIds.length;

  setUp(() {
    settingsDb = SettingsDb(inMemoryDatabase: true);
    drafts = ProposedDocumentDrafts(settingsDb: settingsDb);
    source = FakeTaskDocumentSource()
      ..applyOutcome = const TaskDocumentApplied(
        documentId: 'doc-roll-call',
        versionId: 'v-1',
      );
    generator = MockTaskDocumentGenerator();
    journalDb = MockJournalDb();
    generatedVersionIds = [];
    documentExists(exists: false);
    generates(
      const TaskDocumentGenerated(
        markdown: 'Count every penguin once.',
        summary: 'A recount.',
        oneLiner: 'Count once.',
        skillId: 'skill-prompt-gen',
        skillRevision: 'rev-1',
        sources: ['pullRequests'],
      ),
    );
  });
  tearDown(() => settingsDb.close());

  Future<ToolExecutionResult> apply({
    ChangeEffect? withEffect = effect,
    Map<String, dynamic> withArgs = args,
    bool wired = true,
  }) => applyProposedDocument(
    source: wired ? source : null,
    generator: generator,
    drafts: drafts,
    journalDb: journalDb,
    taskId: 'task-1',
    args: withArgs,
    effect: withEffect,
  );

  test(
    'the sources the user left on go to the writing call; without a choice '
    'it reads them all',
    () async {
      await apply(
        withArgs: {
          ...args,
          'sources': ['linkedTasks', 'nope'],
        },
      );
      await apply(withEffect: const ChangeEffect(key: 'set-1:1'));

      final sources = verify(
        () => generator.generate(
          taskId: any(named: 'taskId'),
          skillId: any(named: 'skillId'),
          modelId: any(named: 'modelId'),
          profileId: any(named: 'profileId'),
          request: any(named: 'request'),
          versionId: any(named: 'versionId'),
          sources: captureAny(named: 'sources'),
        ),
      ).captured;
      expect(sources, [
        {DocumentSource.linkedTasks},
        null,
      ]);
    },
  );

  test(
    'the thinking level the user chose goes to the writing call; a name '
    'that is no level, or none, sends none',
    () async {
      await apply(withArgs: {...args, 'thinkingMode': 'high'});
      await apply(
        withEffect: const ChangeEffect(key: 'set-1:1'),
        withArgs: {...args, 'thinkingMode': 'extreme'},
      );
      await apply(
        withEffect: const ChangeEffect(key: 'set-1:2'),
        withArgs: {...args}..remove('thinkingMode'),
      );

      final levels = verify(
        () => generator.generate(
          taskId: any(named: 'taskId'),
          skillId: any(named: 'skillId'),
          modelId: any(named: 'modelId'),
          profileId: any(named: 'profileId'),
          request: any(named: 'request'),
          versionId: any(named: 'versionId'),
          sources: any(named: 'sources'),
          imageIds: any(named: 'imageIds'),
          thinkingMode: captureAny(named: 'thinkingMode'),
        ),
      ).captured;
      expect(levels, [GeminiThinkingMode.high, null, null]);
    },
  );

  test(
    'the images the user picked go to the writing call; none picked sends '
    'none',
    () async {
      await apply(
        withArgs: {
          ...args,
          'imageIds': ['image-1', 7, 'image-2'],
        },
      );
      await apply(
        withEffect: const ChangeEffect(key: 'set-1:1'),
        withArgs: {...args, 'imageIds': <String>[]},
      );

      final imageIds = verify(
        () => generator.generate(
          taskId: any(named: 'taskId'),
          skillId: any(named: 'skillId'),
          modelId: any(named: 'modelId'),
          profileId: any(named: 'profileId'),
          request: any(named: 'request'),
          versionId: any(named: 'versionId'),
          sources: any(named: 'sources'),
          imageIds: captureAny(named: 'imageIds'),
        ),
      ).captured;
      expect(imageIds, [
        ['image-1', 'image-2'],
        null,
      ]);
    },
  );

  test(
    "the user's Generate runs one call with the approved choices and stores "
    'its text as the new document, under ids derived from the effect',
    () async {
      final result = await apply();

      expect(result.success, isTrue);
      expect(result.mutatedEntityId, 'doc-roll-call');
      verify(
        () => generator.generate(
          taskId: 'task-1',
          skillId: 'skill-prompt-gen',
          modelId: 'model-local',
          profileId: 'profile-penguin',
          request: 'Describe the roll-call bug.',
          versionId: any(named: 'versionId'),
        ),
      ).called(1);
      final stored = source.applied.single;
      expect(stored.newTitle, 'Roll-call prompt');
      expect(stored.markdown, 'Count every penguin once.');
      expect(stored.summary, 'A recount.');
      expect(stored.skillId, 'skill-prompt-gen');
      expect(stored.oneLiner, 'Count once.');
      expect(stored.skillRevision, 'rev-1');
      expect(stored.sources, ['pullRequests']);
      expect(stored.changeEffectKey, effect.key);
      // Written over nothing, never over another device's draft.
      expect(stored.firstDraft, isTrue);
      expect(stored.baseVersionId, isNull);
      expect(
        stored.documentUuidV5Input,
        effect.entityInput(taskDocumentEffectRole),
      );
      // The cost is attributed to the very version that is stored.
      expect(
        MetadataService.deterministicId(stored.versionUuidV5Input),
        generatedVersionIds.single,
      );
      expect(await drafts.read(effect.key), isNull);
    },
  );

  test(
    'a failed store keeps the saved text, and the retry stores that same '
    'text under the same version without another call',
    () async {
      source.applyOutcome = const TaskDocumentApplyRefused(
        reason: 'the write failed',
        permanent: false,
      );
      final failed = await apply();
      expect(failed.success, isFalse);
      expect(failed.nonRetryable, isFalse);
      expect(await drafts.read(effect.key), isNotNull);
      expect(await drafts.outcomeUnknown(effect.key), isFalse);

      source.applyOutcome = const TaskDocumentApplied(
        documentId: 'doc-roll-call',
        versionId: 'v-1',
      );
      final retried = await apply();

      expect(retried.success, isTrue);
      expect(calls(), 1);
      expect(source.applied, hasLength(2));
      expect(
        source.applied.last.versionUuidV5Input,
        source.applied.first.versionUuidV5Input,
      );
      expect(source.applied.last.markdown, 'Count every penguin once.');
    },
  );

  test(
    'resumed at start with a saved draft, stores it without a call',
    () async {
      await drafts.save(
        effect.key,
        const ProposedDocumentDraft(
          draftId: 'draft-7',
          markdown: 'Saved text.',
          skillId: 'skill-prompt-gen',
        ),
      );

      final result = await apply(
        withEffect: const ChangeEffect(key: 'set-1:0:abc', resumed: true),
      );

      expect(result.success, isTrue);
      expect(calls(), 0);
      expect(
        source.applied.single.versionUuidV5Input,
        proposedVersionInput(effect, 'draft-7'),
      );
    },
  );

  test(
    'resumed at start with nothing saved runs no call: it records that the '
    'outcome is unknown and sends the proposal back to the user',
    () async {
      final result = await apply(
        withEffect: const ChangeEffect(key: 'set-1:0:abc', resumed: true),
      );

      expect(result.success, isFalse);
      expect(result.nonRetryable, isFalse);
      expect(result.output, contains('may cost money again'));
      expect(calls(), 0);
      expect(source.applied, isEmpty);
      expect(await drafts.outcomeUnknown(effect.key), isTrue);

      // The user's next Generate runs it, and storing it clears the warning.
      await apply();
      expect(calls(), 1);
      expect(await drafts.outcomeUnknown(effect.key), isFalse);
    },
  );

  test(
    'an empty synced document still needs a version and explicit consent',
    () async {
      documentExists(exists: true, written: false);
      final resumed = await apply(
        withEffect: ChangeEffect(key: effect.key, resumed: true),
      );
      expect(resumed.success, isFalse);
      expect(await drafts.outcomeUnknown(effect.key), isTrue);
      expect(calls(), 0);
      expect((await apply()).success, isTrue);
      expect(calls(), 1);
      expect(source.applied.single.markdown, 'Count every penguin once.');
    },
  );

  test(
    'a deleted document stays deleted even without a first version',
    () async {
      documentExists(exists: true, written: false, deleted: true);
      expect((await apply()).success, isTrue);
      expect(calls(), 0);
      expect(source.applied, isEmpty);
    },
  );

  test('no call can start if the warning cannot be recorded', () async {
    final db = MockSettingsDb();
    when(() => db.itemByKey(any())).thenAnswer((_) async => null);
    when(() => db.saveSettingsItem(any(), any()))
        .thenAnswer((_) async => throw StateError('disk full'));
    drafts = ProposedDocumentDrafts(settingsDb: db);
    expect((await apply()).success, isFalse);
    expect(calls(), 0);
    expect(source.applied, isEmpty);
  });

  test('a refused retry preserves the earlier repeat-cost warning', () async {
    await drafts.markOutcomeUnknown(effect.key);
    generates(const TaskDocumentGenerationRefused('no model'));
    expect((await apply()).success, isFalse);
    expect(await drafts.outcomeUnknown(effect.key), isTrue);
  });

  test('a failed draft save leaves the repeat-cost warning on disk', () async {
    final db = MockSettingsDb();
    final warning = '${ProposedDocumentDrafts.unknownPrefix}${effect.key}';
    final draft = '${ProposedDocumentDrafts.draftPrefix}${effect.key}';
    when(() => db.itemByKey(any())).thenAnswer(
      (invocation) =>
          settingsDb.itemByKey(invocation.positionalArguments.single as String),
    );
    when(() => db.saveSettingsItem(warning, ''))
        .thenAnswer((_) => settingsDb.saveSettingsItem(warning, ''));
    when(() => db.saveSettingsItem(draft, any()))
        .thenAnswer((_) async => throw StateError('disk full'));
    drafts = ProposedDocumentDrafts(settingsDb: db);
    final result = await apply();
    expect(result.success, isFalse);
    expect(result.nonRetryable, isFalse);
    expect(calls(), 1);
    expect(source.applied, isEmpty);
    expect(await drafts.outcomeUnknown(effect.key), isTrue);
  });

  test('a blank generation cannot become a draft or a version', () async {
    generates(
      const TaskDocumentGenerated(
        markdown: '  ',
        skillId: 'skill-prompt-gen',
        skillRevision: 'rev-1',
      ),
    );
    expect((await apply()).success, isFalse);
    expect(await drafts.read(effect.key), isNull);
    expect(await drafts.outcomeUnknown(effect.key), isTrue);
    expect(source.applied, isEmpty);
  });

  test(
    'a document the effect already created — here or on another device — '
    'finishes the proposal without a call, resumed or not',
    () async {
      documentExists(exists: true);
      for (final resumed in [false, true]) {
        final result = await apply(
          withEffect: ChangeEffect(key: effect.key, resumed: resumed),
        );
        expect(result.success, isTrue);
        expect(
          result.mutatedEntityId,
          effect.entityId(taskDocumentEffectRole),
        );
      }
      expect(calls(), 0);
      expect(source.applied, isEmpty);
    },
  );

  test(
    'a refused call — a skill or model the user must choose again — stores '
    'nothing and sends the proposal back',
    () async {
      generates(const TaskDocumentGenerationRefused('no model; choose one'));

      final result = await apply();

      expect(result.success, isFalse);
      expect(result.nonRetryable, isFalse);
      expect(result.output, contains('no model; choose one'));
      expect(await drafts.outcomeUnknown(effect.key), isFalse);
      expect(source.applied, isEmpty);
      expect(await drafts.read(effect.key), isNull);
    },
  );

  test('a call that throws stores nothing and can be retried', () async {
    when(
      () => generator.generate(
        taskId: any(named: 'taskId'),
        skillId: any(named: 'skillId'),
        modelId: any(named: 'modelId'),
        profileId: any(named: 'profileId'),
        request: any(named: 'request'),
        versionId: any(named: 'versionId'),
      ),
    ).thenThrow(StateError('network'));

    final result = await apply();

    expect(result.success, isFalse);
    expect(result.nonRetryable, isFalse);
    expect(source.applied, isEmpty);
  });

  test('a permanent refusal to store is final', () async {
    source.applyOutcome = const TaskDocumentApplyRefused(
      reason: 'the task is gone',
      permanent: true,
    );

    final result = await apply();

    expect(result.success, isFalse);
    expect(result.nonRetryable, isTrue);
  });

  for (final (name, run) in [
    ('without a title or request', () => apply(withArgs: {'request': ' '})),
  ]) {
    test('refuses $name, finally, with no call', () async {
      final result = await run();
      expect(result.success, isFalse);
      expect(result.nonRetryable, isTrue);
      expect(calls(), 0);
    });
  }

  test('refuses where it is not wired, or outside a confirmation', () async {
    expect((await apply(wired: false)).success, isFalse);
    expect((await apply(withEffect: null)).success, isFalse);
    expect(calls(), 0);
  });
}
