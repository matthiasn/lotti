import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/task_chat_line.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/query/query_journal_crawler.dart';
import 'package:lotti/features/agents/query/query_task_action_context.dart';
import 'package:lotti/features/agents/workflow/change_proposal_filter.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../fake_task_document_source.dart';
import 'query_test_utils.dart';

void main() {
  late QueryTestBench bench;
  setUpAll(registerAllFallbackValues);
  setUp(() {
    bench = QueryTestBench();
    bench.entries['task'] = testTask.copyWith(
      meta: testTask.meta.copyWith(
        id: 'task',
        categoryId: null,
        private: false,
      ),
      data: testTask.data.copyWith(checklistIds: []),
    );
    when(bench.db.getAllLabelDefinitions).thenAnswer((_) async => []);
  });

  test(
    'offers only visible same-category neighbours and linked time entries',
    () async {
      for (final id in ['visible', 'private', 'foreign']) {
        bench.entries[id] = testTask.copyWith(
          meta: testTask.meta.copyWith(
            id: id,
            private: id == 'private',
            categoryId: id == 'foreign' ? categoryMindfulness.id : null,
          ),
        );
        bench.link('task', id);
      }
      bench
        ..add('time')
        ..link('task', 'time');
      final context = await QueryTaskActionContextLoader(
        access: bench.crawler.access,
      ).load('task');
      expect(context.taskIds, {'visible'});
      expect(context.dependencies.map((e) => e.id), isNot(contains('private')));
      expect(context.dependencies.map((e) => e.id), isNot(contains('foreign')));
      expect(context.input.containsKey('reports'), isFalse);
      // What a field proposal records as its base (ADR 0075).
      final home = bench.entries['task']! as Task;
      expect(context.metadata, ChangeProposalFilter.taskMetadataOf(home));
    },
  );

  // `running` is linked with no length yet. Timer here: it is the running
  // timer. No timer here — confirmed on another device, or after a restart —
  // it is still a target, just not one the model is shown.
  for (final (privateList, timerHere) in [
    (false, true),
    (true, true),
    (false, false),
  ]) {
    test(
      'loads owned checklist/time/label targets with private '
      'parent=$privateList, timer running here=$timerHere',
      () async {
        final task = bench.entries['task']! as Task;
        bench.entries['task'] = task.copyWith(
          data: task.data.copyWith(
            checklistIds: ['list'],
            aiSuppressedLabelIds: {'suppressed'},
          ),
        );
        bench.entries['list'] = Checklist(
          meta: task.meta.copyWith(id: 'list', private: privateList),
          data: const ChecklistData(
            title: 'Preflight',
            linkedChecklistItems: ['item'],
            linkedTasks: ['task'],
          ),
        );
        bench.entries['item'] = ChecklistItem(
          meta: task.meta.copyWith(id: 'item'),
          data: const ChecklistItemData(
            title: 'Inspect feeder',
            isChecked: false,
            linkedChecklists: ['list'],
          ),
        );
        for (final id in ['completed', 'running', 'unlinked']) {
          bench.entries[id] = testTextEntry.copyWith(
            meta: task.meta.copyWith(
              id: id,
              dateFrom: DateTime(2026, 9, 13, 10),
              dateTo: DateTime(2026, 9, 13, id == 'running' ? 10 : 11),
            ),
          );
          if (id != 'unlinked') bench.link('task', id);
        }
        when(bench.db.getAllLabelDefinitions).thenAnswer(
          (_) async => [
            testLabelDefinition1.copyWith(id: 'visible'),
            testLabelDefinition1.copyWith(id: 'private', private: true),
            testLabelDefinition1.copyWith(
              id: 'foreign',
              applicableCategoryIds: ['foreign'],
            ),
            testLabelDefinition1.copyWith(id: 'suppressed'),
            testLabelDefinition1.copyWith(
              id: 'deleted',
              deletedAt: DateTime(2026, 9, 13),
            ),
          ],
        );
        final context = await QueryTaskActionContextLoader(
          access: bench.crawler.access,
        ).load('task', runningTimerId: timerHere ? 'running' : null);
        expect(context.checklistIds, privateList ? isEmpty : {'item'});
        // The zero-length timer stays a target either way, so its text
        // proposal is approvable wherever it is confirmed.
        expect(context.timeEntryIds, {'completed', 'running'});
        // Every editable entry's fields, for an edit's base (ADR 0097).
        expect(context.timeEntryFields.keys, {'completed', 'running'});
        expect(context.runningTimerId, timerHere ? 'running' : isNull);
        expect(context.labelIds, {'visible'});
        expect(
          [
            for (final entry in context.input['timeEntries']! as List)
              (entry as Map)['id'],
          ],
          unorderedEquals(['completed', if (timerHere) 'running']),
        );
        expect(
          context.dependencies.map((s) => s.id),
          isNot(contains('unlinked')),
        );
      },
    );
  }

  for (final legacyId in [null, 'stale-item-id']) {
    test('checklist metadata ID wins over legacy data ID $legacyId', () async {
      final task = bench.entries['task']! as Task;
      bench.entries['task'] = task.copyWith(
        data: task.data.copyWith(checklistIds: ['list']),
      );
      bench.entries['list'] = Checklist(
        meta: task.meta.copyWith(id: 'list'),
        data: const ChecklistData(
          title: 'Preflight',
          linkedChecklistItems: ['item'],
          linkedTasks: ['task'],
        ),
      );
      bench.entries['item'] = ChecklistItem(
        meta: task.meta.copyWith(id: 'item'),
        data: ChecklistItemData(
          id: legacyId,
          title: 'Inspect feeder',
          isChecked: false,
          linkedChecklists: ['list'],
        ),
      );
      final context = await QueryTaskActionContextLoader(
        access: bench.crawler.access,
      ).load('task');
      final item = (context.input['checklistItems']! as List).single as Map;
      expect(item['id'], 'item');
      expect(context.checklistIds, {item['id']});
      expect(item['title'], 'Inspect feeder');
    });
  }

  test(
    'action context keeps current fields and bounded time-text previews',
    () async {
      final text = List.filled(100, 'penguin maintenance ').join();
      bench.entries['completed'] = testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(
          id: 'completed',
          private: false,
          categoryId: null,
          dateFrom: DateTime(2026, 9, 13, 10),
          dateTo: DateTime(2026, 9, 13, 11),
        ),
        entryText: testTextEntry.entryText!.copyWith(plainText: text),
      );
      bench.link('task', 'completed');
      final context = await QueryTaskActionContextLoader(
        access: bench.crawler.access,
      ).load('task');
      final preview =
          (context.input['timeEntries']! as List).single
              as Map<String, dynamic>;
      expect(preview['summaryPreview'], text.substring(0, 200));
      expect(preview['textTruncated'], isTrue);
      expect(
        (context.input['task']! as Map).containsKey('statusHistory'),
        isFalse,
      );
    },
  );

  test('refuses a missing or hidden home task', () async {
    final task = bench.entries['task']!;
    bench.entries['task'] = task.copyWith(
      meta: task.meta.copyWith(private: true),
    );
    await expectLater(
      QueryTaskActionContextLoader(access: bench.crawler.access).load('task'),
      throwsA(isA<QueryScopeUnavailable>()),
    );
  });

  test('does not expose a timer owned by another task', () async {
    bench.add('foreign-timer');
    final context = await QueryTaskActionContextLoader(
      access: bench.crawler.access,
    ).load('task', runningTimerId: 'foreign-timer');
    expect(context.runningTimerId, isNull);
    expect(context.timeEntryIds, isEmpty);
  });

  test('lists no documents without a document source', () async {
    final context = await QueryTaskActionContextLoader(
      access: bench.crawler.access,
    ).load('task');
    expect(context.documents, isNull);
  });

  test("reads the task's documents with their text through the source, "
      'skipping one gone between listing and reading', () async {
    const brief = TaskDocumentSummary(
      id: 'brief',
      title: 'Habitat brief',
      versionId: 'brief-v1',
      versionNumber: 1,
    );
    const gone = TaskDocumentSummary(id: 'gone', title: 'Gone');
    const briefText = TaskDocumentText(summary: brief, markdown: '# Brief');
    final source = FakeTaskDocumentSource()
      ..documents = const [brief, gone]
      ..texts = const {'brief': briefText};
    final context = await QueryTaskActionContextLoader(
      access: bench.crawler.access,
      documents: source,
    ).load('task');
    expect(context.documents, {'brief': briefText});
  });

  test('supplies the writing skills a document can be proposed with, and none '
      'where there are no documents', () async {
    final configs = MockAiConfigRepository();
    when(
      () => configs.getConfigsByType(AiConfigType.skill),
    ).thenAnswer((_) async => []);
    Future<Map<String, Object?>> inputWith(
      TaskDocumentSource? documents,
    ) async => (await QueryTaskActionContextLoader(
      access: bench.crawler.access,
      documents: documents,
      readSkills: DocumentSkillLibrary(configs).list,
    ).load('task')).input;

    final skills =
        (await inputWith(FakeTaskDocumentSource()))['writingSkills']! as List;
    final spec = skills.singleWhere(
      (skill) => (skill as Map)['id'] == skillPromptGenId,
    ) as Map;
    expect(spec['name'], 'Spec');
    expect(spec['when'], contains('What usually decides one'));
    expect(await inputWith(null), isNot(contains('writingSkills')));
  });

  test("reads the task's own notes, recordings and chat lines, newest first, "
      "and no neighbour's", () async {
    final base = testTask.meta.copyWith(categoryId: null, private: false);
    Metadata meta(String id, int hour) => base.copyWith(
      id: id,
      dateFrom: DateTime(2026, 12, 29, hour),
      dateTo: DateTime(2026, 12, 29, hour),
    );
    JournalAudio recording(String id, int hour, {String? edited}) =>
        JournalAudio(
          meta: meta(id, hour),
          entryText: edited == null ? null : EntryText(plainText: edited),
          data: testAudioEntry.data.copyWith(
            transcripts: [
              for (final (index, text) in ['First try.', 'Heard $id.'].indexed)
                AudioTranscript(
                  created: DateTime(2026, 12, 29, hour, index),
                  library: 'l',
                  model: 'm',
                  detectedLanguage: 'en',
                  transcript: text,
                ),
            ],
          ),
        );
    final task = bench.entries['task']! as Task;
    bench.entries['task'] = task.copyWith(
      meta: meta('task', 7),
      entryText: const EntryText(plainText: 'Open the slide.'),
    );
    bench.entries['heard'] = recording('heard', 9);
    bench.entries['edited'] = recording('edited', 10, edited: 'Friday.');
    bench.entries['typed'] = JournalEntry(
      meta: meta('typed', 8),
      entryText: const EntryText(plainText: ' Sponsors: two. '),
    );
    // Drawn on by the other chat, not linked here.
    bench
      ..add('elsewhere')
      ..add('unread')
      ..add('gone');
    final gone = bench.entries['gone']!;
    bench.entries['gone'] = gone.copyWith(
      meta: gone.meta.copyWith(deletedAt: DateTime(2026, 12, 29)),
    );
    bench.entries['empty'] = JournalEntry(
      meta: meta('empty', 11),
      entryText: const EntryText(plainText: ' '),
    );
    bench.entries['secret'] = JournalEntry(
      meta: meta('secret', 12).copyWith(private: true),
      entryText: const EntryText(plainText: 'Hidden.'),
    );
    bench.entries['neighbour'] = task.copyWith(
      meta: meta('neighbour', 13),
      entryText: const EntryText(plainText: 'Elsewhere.'),
    );
    for (final id in [
      'heard',
      'edited',
      'typed',
      'empty',
      'secret',
      'neighbour',
    ]) {
      bench.link('task', id);
    }

    final context = await QueryTaskActionContextLoader(
      access: bench.crawler.access,
      readChats: (taskId) async => [
        TaskChatLine(
          id: 'line',
          at: DateTime(2026, 12, 29, 9, 30),
          text: 'Mention the $taskId.',
          byUser: true,
          sourceIds: const {'elsewhere', 'gone'},
        ),
        TaskChatLine(
          id: 'reply',
          at: DateTime(2026, 12, 29, 9, 31),
          text: 'Noted.',
          byUser: false,
          sourceIds: const {'unread'},
        ),
      ],
    ).load('task');

    expect(
      [for (final n in context.notes) (n['id'], n['type'], n['text'])],
      [
        ('edited', 'recording', 'Friday.'),
        ('line', 'chat', 'Mention the task.'),
        ('heard', 'recording', 'Heard heard.'),
        ('typed', 'note', 'Sponsors: two.'),
        ('task', 'task description', 'Open the slide.'),
      ],
    );
    expect(context.notes.first['at'], '2026-12-29T10:00:00.000');
    // An answer made from another chat's words rests on what those rest on.
    final ids = context.dependencies.map((source) => source.id);
    expect(ids, contains('elsewhere'));
    expect(ids, isNot(contains('unread')));
    expect(ids, isNot(contains('gone')));
  });
}
