import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/features/agents/query/query_answer_builder.dart';
import 'package:lotti/features/agents/query/query_chat_projection.dart';
import 'package:lotti/features/agents/query/query_summary_reader.dart';
import 'package:lotti/features/agents/query/query_task_action_planner.dart';
import 'package:lotti/features/agents/query/query_text_inference.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../test_data/entity_factories.dart';
import 'query_test_utils.dart';

const _scope = QueryScope(kind: QueryScopeKind.task, id: 'task');
const _discussed = ChangeItem(
  toolName: 'propose_document',
  args: {'newTitle': 'Sponsor letter', 'request': 'Tell the sponsors.'},
  humanSummary: 'Write document "Sponsor letter"',
);

AgentQueryChatEventEntity _event(int minute, QueryChatEventData data) =>
    AgentQueryChatEventEntity(
      id: 'event-$minute',
      agentId: 'agent',
      chatId: 'chat',
      data: data,
      createdAt: DateTime(2026, 12, 29, 9, minute),
      vectorClock: null,
    );

AgentQueryChatEventEntity _said(int minute, String text) =>
    _event(minute, QueryChatEventData.question(text: text));

AgentQueryChatEventEntity _asked(
  int minute,
  String text, {
  List<String> options = const [],
}) => _event(
  minute,
  QueryChatEventData.answer(
    questionId: 'event-${minute - 1}',
    text: text,
    coverage: const QueryCoverage(),
    clarification: QueryClarification(options: options, forDocument: true),
  ),
);

void main() {
  setUpAll(registerAllFallbackValues);

  late QueryTestBench bench;
  late QuerySummaryReader summaries;
  late List<({String system, Map<String, dynamic> input})> calls;
  late Map<String, Object?> planned;

  setUp(() {
    bench = QueryTestBench();
    bench.entries['task'] = testTask.copyWith(
      meta: testTask.meta.copyWith(
        id: 'task',
        categoryId: categoryMindfulness.id,
        private: false,
      ),
      data: testTask.data.copyWith(title: 'Ice slide'),
    );
    bench.add('note', category: categoryMindfulness.id);
    final reports = MockAgentRepository();
    when(() => reports.getLatestTaskReportsForTaskIds(any())).thenAnswer(
      (_) async => {'task': makeTestReport(tldr: 'The slide is ready.')},
    );
    summaries = QuerySummaryReader(
      journal: bench.db,
      access: bench.crawler.access,
      repository: reports,
    );
    calls = [];
    planned = {
      'answer': 'Which tone?',
      'actions': <Object?>[],
      'clarification': {
        'options': ['Formal', 'Friendly'],
        'forDocument': true,
      },
    };
  });

  /// Builds the answer to the last of [events].
  Future<QueryChatAnswer> answer(
    List<AgentQueryChatEventEntity> events, {
    ChangeItem? discusses,
    List<Map<String, Object?>> notes = const [],
  }) async {
    final result =
        await QueryAnswerBuilder(
          crawler: bench.crawler,
          access: bench.crawler.access,
          summaryReader: summaries,
          readActionContext: (taskId, _) async => QueryTaskActionContext(
            taskId: taskId,
            input: const {'title': 'Ice slide'},
            dependencies: const [],
            documents: const {},
            notes: notes,
          ),
          inference: QueryTextInference(
            generate: (system, prompt) {
              calls.add((
                system: system,
                input: jsonDecode(prompt) as Map<String, dynamic>,
              ));
              return Stream.value(
                jsonEncode(
                  system.startsWith('Task-summary orientation.')
                      ? {
                          'taskIds': ['task'],
                          'useProject': false,
                          'needsHomeEvidence': false,
                          'actionRequest': false,
                        }
                      : system.startsWith('Prepare task changes')
                      ? planned
                      : {
                          'answer': '**Ice slide** is ready.',
                          'ownerIds': ['task'],
                          'unresolved': false,
                        },
                ),
              );
            },
          ),
        ).build(
          chat: QueryChatHistory(
            id: 'chat',
            scope: _scope,
            title: 'Letter',
            private: false,
            archived: false,
            lastActivity: events.last.createdAt,
            events: events,
            unread: false,
            discusses: discusses,
          ),
          question: events.last,
          memories: const [],
          cancellation: QueryCancellation(),
          onProgress: (_, {required expanded}) {},
        );
    return result.answer;
  }

  List<Object?> conversation() => [
    for (final turn in calls.single.input['conversation'] as List)
      (turn as Map)['text'],
  ];

  test('a reply to a question goes straight to the planner, with the question '
      'and the options it offered', () async {
    final result = await answer([
      _said(1, 'Write the sponsors a letter.'),
      _asked(2, 'Mention the delay?', options: ['Yes', 'No']),
      _said(3, 'The second one.'),
    ]);

    // No call to find out what kind of message it is.
    expect(calls, hasLength(1));
    expect(calls.single.system, startsWith('Prepare task changes'));
    expect(calls.single.system, contains('"subjectChanged":true'));
    expect(conversation(), [
      'Write the sponsors a letter.',
      'Mention the delay?\n- Yes\n- No',
      'The second one.',
    ]);
    expect(result.text, 'Which tone?');
    expect(
      result.clarification,
      const QueryClarification(
        options: ['Formal', 'Friendly'],
        forDocument: true,
      ),
    );
  });

  test('however long the questions go on, the request they started with '
      'stays in the conversation', () async {
    await answer([
      _said(1, 'Unrelated.'),
      _event(
        2,
        const QueryChatEventData.answer(
          questionId: 'event-1',
          text: 'Answered.',
          coverage: QueryCoverage(),
        ),
      ),
      _said(3, 'Write the sponsors a letter.'),
      for (var i = 4; i < 18; i += 2) ...[
        _asked(i, 'Question $i?'),
        _said(i + 1, 'Reply $i.'),
      ],
    ]);

    expect(conversation().first, 'Write the sponsors a letter.');
    expect(conversation(), hasLength(15));
  });

  test('a message that turns out to be about something else is answered as '
      'any other', () async {
    planned = {'subjectChanged': true, 'answer': '', 'actions': <Object?>[]};

    final result = await answer([
      _said(1, 'Write the sponsors a letter.'),
      _asked(2, 'Mention the delay?'),
      _said(3, 'Is the slide ready?'),
    ]);

    expect(calls.map((call) => call.system.split(' ').first), [
      'Prepare',
      'Task-summary',
      'Answer',
    ]);
    expect(result.text, '**Ice slide** is ready.');
    expect(result.clarification, isNull);
  });

  test('a chat about a proposed document starts with that document, until '
      'the chat has proposed its own', () async {
    await answer(
      [_said(1, 'Let’s go through “Sponsor letter”.')],
      discusses: _discussed,
    );
    expect(calls, hasLength(1));
    expect(calls.single.input['discussedDocument'], _discussed.args);
    expect(calls.single.system, isNot(contains('"subjectChanged":true')));

    calls.clear();
    await answer([
      _said(1, 'Let’s go through “Sponsor letter”.'),
      _event(
        2,
        const QueryChatEventData.answer(
          questionId: 'event-1',
          text: 'Ready.',
          coverage: QueryCoverage(),
          proposedActions: [_discussed],
        ),
      ),
      _said(3, 'Shorter.'),
      _asked(4, 'How short?'),
      _said(5, 'Half a page.'),
    ], discusses: _discussed);
    expect(calls.single.input, isNot(contains('discussedDocument')));
  });

  test('in a chat for a new document the first words are already the '
      'request, and nothing is discussed yet', () async {
    await answer(
      [_said(1, 'A letter to the sponsors.')],
      discusses: QueryChatHistory.newDocument,
    );
    expect(calls, hasLength(1));
    expect(calls.single.system, contains('opened to have a new document'));
    expect(calls.single.input, isNot(contains('discussedDocument')));
  });

  test("the task's notes are read, less the lines of this very chat", () async {
    await answer(
      [
        _said(1, 'Write the sponsors a letter.'),
        _asked(2, 'Mention the delay?'),
        _said(3, 'Yes.'),
      ],
      notes: [
        {'id': 'event-1', 'at': '2026', 'type': 'chat', 'text': 'Write it.'},
        {'id': 'note', 'at': '2026', 'type': 'note', 'text': 'Opens Friday.'},
      ],
    );

    expect(
      [
        for (final n in calls.single.input['taskNotes'] as List)
          (n as Map)['id'],
      ],
      ['note'],
    );
  });

  test('an entry the chat drew on and the user has since deleted leaves the '
      'chat answering', () async {
    final access = await bench.crawler.access.load(['note']);
    final source = access.reference(bench.entries['note']!);
    final note = bench.entries['note']!;
    bench.entries['note'] = note.copyWith(
      meta: note.meta.copyWith(deletedAt: DateTime(2026, 12, 29, 10)),
    );

    final result = await answer([
      _said(1, 'Write the sponsors a letter.'),
      _event(
        2,
        QueryChatEventData.answer(
          questionId: 'event-1',
          text: 'Mention the delay?',
          coverage: const QueryCoverage(),
          dependencies: [source],
          clarification: const QueryClarification(),
        ),
      ),
      _event(
        3,
        QueryChatEventData.question(text: 'Yes.', dependencies: [source]),
      ),
    ]);

    expect(result.text, 'Which tone?');
    expect(result.dependencies.map((s) => s.id), isNot(contains('note')));
  });
}
