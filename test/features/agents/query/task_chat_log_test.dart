import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/features/agents/query/query_answer_builder.dart';
import 'package:lotti/features/agents/query/task_chat_log.dart';

import '../../../helpers/fallbacks.dart';
import 'query_test_utils.dart';

void main() {
  const scope = QueryScope(kind: QueryScopeKind.task, id: 'task');
  late QueryPersistenceBench bench;
  late TaskChatLog log;
  var enabled = true;

  setUpAll(registerAllFallbackValues);
  setUp(() async {
    enabled = true;
    bench = QueryPersistenceBench()
      ..add('task')
      ..add('note');
    log = TaskChatLog(
      repository: bench.repository,
      access: bench.crawler.access,
      enabled: () async => enabled,
    );
    await bench.repository.upsertLink(
      AgentLink.agentTask(
        id: 'link',
        fromId: 'agent',
        toId: 'task',
        createdAt: DateTime(2026, 12, 29),
        updatedAt: DateTime(2026, 12, 29),
        vectorClock: null,
      ),
    );
  });
  tearDown(() => bench.close());

  Future<T> at<T>(int minute, Future<T> Function() run) =>
      withClock(Clock.fixed(DateTime(2026, 12, 29, 9, minute)), run);

  /// One exchange in [chat]; the reply rests on [sources].
  Future<void> exchange(
    String chat,
    int minute,
    String asked,
    String answered, {
    List<ChangeItem> proposes = const [],
    List<String> sources = const [],
  }) async {
    final question = await at(
      minute,
      () => bench.store.ask('agent', chat, asked),
    );
    final access = await bench.crawler.access.load(sources);
    await at(
      minute,
      () => bench.store.publish(
        'agent',
        chat,
        QueryBuiltAnswer(
          answer: QueryChatAnswer(
            questionId: question.id,
            text: answered,
            coverage: const QueryCoverage(),
            proposedActions: proposes,
            dependencies: [
              ...(question.data as QueryChatQuestion).dependencies,
              for (final id in sources) access.reference(bench.entries[id]!),
            ],
          ),
        ),
      ),
    );
  }

  Future<List<String>> read() async => [
    for (final line in await log.read('task'))
      '${line.entryType}: ${line.text}',
  ];

  test('reads every chat of the task in the order things were said, telling '
      "the user's words from the agent's, with what was proposed", () async {
    final first = await at(
      0,
      () => bench.store.create('agent', scope, 'Letter'),
    );
    final second = await at(
      0,
      () => bench.store.create('agent', scope, 'Slide'),
    );
    await exchange(first, 1, 'Write the sponsors.', 'Mention the delay?');
    await exchange(second, 2, 'Who opens the slide?', 'The youngest penguin.');
    await exchange(
      first,
      3,
      'Yes, briefly.',
      'Ready.',
      proposes: const [
        ChangeItem(
          toolName: 'propose_document',
          args: {'newTitle': 'Letter', 'request': 'Mention the delay.'},
          humanSummary: 'Write document "Letter"',
        ),
      ],
    );

    expect(await read(), [
      'chat_user: Write the sponsors.',
      'chat_agent: Mention the delay?',
      'chat_user: Who opens the slide?',
      'chat_agent: The youngest penguin.',
      'chat_user: Yes, briefly.',
      '''
chat_agent: Ready.
Proposed in the chat, where the user decides: Write document "Letter"''',
    ]);
  });

  test('keeps a question that got no answer: the words count', () async {
    final chat = await bench.store.create('agent', scope, 'Letter');
    await bench.store.ask('agent', chat, 'Keep it to half a page.');

    expect(await read(), ['chat_user: Keep it to half a page.']);
  });

  test('a deleted chat is gone, an archived one stays', () async {
    final kept = await at(0, () => bench.store.create('agent', scope, 'Kept'));
    final gone = await at(0, () => bench.store.create('agent', scope, 'Gone'));
    await exchange(kept, 1, 'Kept?', 'Yes.');
    await exchange(gone, 2, 'Gone?', 'Yes.');
    await bench.store.archive('agent', kept, archived: true);
    await bench.store.delete('agent', gone, forget: false);

    expect(await read(), ['chat_user: Kept?', 'chat_agent: Yes.']);
  });

  test('a chat that drew on an entry now hidden is left out whole', () async {
    final chat = await bench.store.create('agent', scope, 'Letter');
    await exchange(
      chat,
      1,
      'What does the note say?',
      'Friday.',
      sources: ['note'],
    );
    expect(await read(), hasLength(2));
    expect((await log.read('task')).map((line) => line.sourceIds), [
      {'task'},
      {'task', 'note'},
    ]);

    final note = bench.entries['note']!;
    bench.entries['note'] = note.copyWith(
      meta: note.meta.copyWith(private: true),
    );

    expect(await read(), isEmpty);
  });

  test("another scope's chat, a task without an agent and a chat switched "
      'off give nothing', () async {
    final project = await bench.store.create(
      'agent',
      const QueryScope(kind: QueryScopeKind.project, id: 'note'),
      'Project',
    );
    await exchange(project, 1, 'Elsewhere?', 'Yes.');
    expect(await read(), isEmpty);
    expect(await log.read('note'), isEmpty);

    final chat = await bench.store.create('agent', scope, 'Letter');
    await exchange(chat, 2, 'Here?', 'Yes.');
    expect(await read(), hasLength(2));
    enabled = false;
    expect(await read(), isEmpty);
  });
}
