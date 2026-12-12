import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/memory/agent_memory_recall.dart';
import 'package:lotti/features/agents/memory/memory_search.dart';
import 'package:lotti/features/agents/model/observation_record.dart';
import 'package:lotti/features/agents/projection/input_events.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/ai/service/text_chunker.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../agent_test_device.dart';

void main() {
  const agentId = 'project-agent-1';

  setUpAll(registerAllFallbackValues);

  late AgentTestDevice device;
  late MockDomainLogger logger;

  /// One of the wake's inline events, as a task agent's resolved verdicts
  /// are: not in the store, handed to the recall by its caller.
  InputEvent inline(String id, String text, DateTime at) => InputEvent.inline(
    position: EventPosition(at: at, sourceAt: at, key: 'inline|$id'),
    contentEntryId: id,
    sourceCreatedAt: at,
    inlineContent: {'entryType': 'decision', 'text': text},
  );

  AgentMemoryRecall recall({List<InputEvent> inlineEvents = const []}) =>
      agentMemoryRecall(
        syncService: device.sync,
        agentId: agentId,
        logger: logger,
        inlineEvents: inlineEvents,
      );

  setUp(() async {
    device = AgentTestDevice('host-a', background: false);
    logger = MockDomainLogger();
    await persistAgentObservations(
      device.sync,
      agentId: agentId,
      threadId: 'thread',
      runKey: 'run-0',
      now: DateTime(2026, 3, 14),
      observations: const [
        ObservationRecord(text: 'The colony chose the north ridge.'),
      ],
    );
    await persistAgentObservations(
      device.sync,
      agentId: agentId,
      threadId: 'thread',
      runKey: 'run-1',
      now: DateTime(2026, 6, 9),
      observations: const [
        ObservationRecord(text: 'Scouted the ridge; the wind gap holds.'),
      ],
    );
  });

  tearDown(() => device.db.close());

  test("finds the agent's own notes by keyword, newest first, and by "
      'period', () async {
    final byWord = await recall()({'query': 'ridge'});
    expect(byWord, startsWith('Found 2 memory match(es) for "ridge"'));
    expect(
      byWord.indexOf('wind gap'),
      lessThan(byWord.indexOf('chose the north ridge')),
    );

    final march = await recall()({'from': '2026-03-01', 'to': '2026-03-31'});
    expect(march, contains('chose the north ridge'));
    expect(march, isNot(contains('wind gap')));
  });

  test(
    'reads the inline events its wake was given beside the stored log',
    () async {
      final answer = await recall(
        inlineEvents: [
          inline(
            'cs-1:0',
            'The user rejected moving to the seal rocks.',
            DateTime(2026, 4, 2),
          ),
        ],
      )({'query': 'seal rocks'});

      expect(answer, contains('(decision) (id: cs-1:0)'));
      expect(answer, contains('rejected moving to the seal rocks'));
    },
  );

  test('a corpus the wake does not hold is read on the first recall and '
      'once; a wake that never recalls never reads it', () async {
    var loads = 0;
    final search = agentMemoryRecall(
      syncService: device.sync,
      agentId: agentId,
      logger: logger,
      loadInlineEvents: () async {
        loads++;
        return [
          inline('ci-1', 'They moved to the seal rocks.', DateTime(2026, 2, 2)),
        ];
      },
    );
    expect(loads, 0);

    expect(await search({'query': 'seal rocks'}), contains('(id: ci-1)'));
    expect(await search({'query': 'seal rocks'}), contains('(id: ci-1)'));
    expect(loads, 1);
  });

  test('a corpus that cannot be read costs the recall that source only, '
      'and is logged', () async {
    final search = agentMemoryRecall(
      syncService: device.sync,
      agentId: agentId,
      logger: logger,
      loadInlineEvents: () async => throw StateError('journal closed'),
    );

    expect(await search({'query': 'ridge'}), startsWith('Found 2'));
    verify(
      () => logger.error(
        LogDomain.agentWorkflow,
        any<Object>(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'AgentMemoryRecall',
        message: 'agent memory search could not read its history',
      ),
    ).called(1);
  });

  test('a call that names nothing to search for is told so, and does not '
      'count against the wake', () async {
    final search = recall();

    for (var i = 0; i < agentMemorySearchesPerWake + 2; i++) {
      expect(await search(const {}), memorySearchMissingTermsError);
    }
    expect(await search({'query': 'ridge'}), startsWith('Found 2'));
  });

  test('a wake gets three recalls; a fourth is answered, not run', () async {
    final search = recall();

    for (var i = 0; i < agentMemorySearchesPerWake; i++) {
      expect(await search({'query': 'ridge'}), startsWith('Found 2'));
    }
    expect(await search({'query': 'ridge'}), agentMemoryExhaustedAnswer);
    // The cap is the wake's: the next wake's recall starts over.
    expect(await recall()({'query': 'ridge'}), startsWith('Found 2'));
  });

  test('a long entry is cut in a search and read whole by id, within the '
      'recall budget', () async {
    await persistAgentObservations(
      device.sync,
      agentId: agentId,
      threadId: 'thread',
      runKey: 'run-2',
      now: DateTime(2026, 7),
      observations: [
        ObservationRecord(
          text: 'krill ${List.filled(900, 'colony').join(' ')}',
        ),
      ],
    );

    final cut = await recall()({'query': 'krill'});
    final line = cut.split('\n').firstWhere((l) => l.contains('(id: '));
    expect(line, endsWith('…'));
    expect(
      TextChunker.estimateTokens(line),
      lessThan(agentMemoryHitTokenBudget + 80),
    );

    final id = RegExp(r'\(id: ([^)]+)\)').firstMatch(line)!.group(1)!;
    final whole = await recall()({
      'ids': [id],
    });
    expect(
      TextChunker.estimateTokens(whole),
      inInclusiveRange(
        agentMemoryHitTokenBudget * 2,
        agentMemoryResultTokenBudget,
      ),
    );
  });

  test('a forged continuation cannot retrieve a memory result', () async {
    final answer = await recall()({'query': 'ridge', 'cursor': 'guessed'});
    expect(answer, contains('unavailable'));
    expect(answer, isNot(contains('ridge')));
  });

  test('a search that fails is an answer, and is logged', () async {
    await device.db.close();

    final answer = await recall()({'query': 'ridge'});

    expect(answer, memorySearchFailedError);
    verify(
      () => logger.error(
        LogDomain.agentWorkflow,
        any<Object>(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'AgentMemoryRecall',
        message: 'agent memory search failed',
      ),
    ).called(1);
  });

  test('the tool is the shared search under the shared name', () {
    expect(agentMemorySearchTool.name, 'search_memory');
    expect(agentMemorySearchTool.parameters['properties'], <String, Object>{
      ...memorySearchProperties,
      'cursor': isA<Map<String, String>>(),
    });
  });
}
