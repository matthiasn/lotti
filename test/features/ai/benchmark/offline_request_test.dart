import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/task_agent_tool_gate.dart';
import 'package:lotti/features/agents/workflow/task_agent_context_builder.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../mocks/mocks.dart';
import 'offline_request.dart';
import 'request_prefix.dart';

void main() {
  final builder = TaskAgentContextBuilder(
    agentRepository: MockAgentRepository(),
    syncService: MockAgentSyncService(),
    aiInputRepository: MockAiInputRepository(),
    journalDb: MockJournalDb(),
    logError: (message, {error, stackTrace}) => fail(message),
  );
  final tools = builder.buildToolDefinitions(
    facts: const TaskAgentWakeFacts(
      hasDocuments: false,
      hasFoldedHistory: false,
    ),
  );
  final report = tools.singleWhere(
    (t) => t.function.name == TaskAgentToolNames.updateReport,
  );

  // Controlled perturbations. The real task, goal and day workflow fixtures
  // separately cover assembly. Only one input changes in each pair here.
  const history = '## Task Log\n- First note 🐧\n- Second note';
  const state = '\n## Task State\nTimer 15 min\n[ ] Ship\nNeighbor v1';
  const base = '$history$state';
  OfflineRequest task(
    String prompt, {
    List<Tool>? offered,
    ToolChoice? choice,
    int max = 4096,
  }) => OfflineRequest(
    messages: [
      ChatMessage.system('Review the task.'),
      ChatMessage.user(prompt),
    ],
    tools: offered ?? tools,
    choice: choice,
    maxOutput: max,
  );
  for (final route in [
    RequestRoute.mistral,
    RequestRoute.gemini,
    RequestRoute.openAI,
  ]) {
    test('controlled request pairs on ${route.name}', () async {
      Future<RequestSnapshot> capture(OfflineRequest request) async =>
          switch (route) {
            RequestRoute.mistral => request.mistral(),
            RequestRoute.gemini => request.gemini(),
            RequestRoute.openAI => request.openAI(),
            RequestRoute.logical => throw StateError('Expected an adapter'),
          };
      final initial = await capture(task(base));
      Future<RequestComparison> probe(
        PrefixScenario scenario,
        OfflineRequest next,
        RequestSection? change,
      ) async {
        final pair = (await capture(next))
            .compare(initial, RequestPhase.opening);
        reportPrefix(scenario, pair);
        expect(pair.firstChanged, change, reason: scenario.name);
        expect(jsonEncode(pair.toJson()), isNot(contains('First note')));
        return pair;
      }

      final same = await probe(PrefixScenario.manual, task(base), null);
      expect(same.sharedBytes, initial.bytes);
      const append = '$history\n- More$state';
      const edit = '## Task Log\n- More\n- First note 🐧\n- Second note$state';
      final appended = await probe(
        PrefixScenario.append,
        task(append),
        RequestSection.messages,
      );
      final edited = await probe(
        PrefixScenario.earlierEdit,
        task(edit),
        RequestSection.messages,
      );
      expect(edited.bytes, appended.bytes);
      expect(edited.sharedBytes, lessThan(appended.sharedBytes!));
      for (final entry in {
        PrefixScenario.timer: base.replaceFirst('15 min', '16 min'),
        PrefixScenario.checklist: base.replaceFirst('[ ]', '[x]'),
        PrefixScenario.neighbor: base.replaceFirst('v1', 'v2'),
      }.entries) {
        final pair = await probe(
          entry.key,
          task(entry.value),
          RequestSection.messages,
        );
        expect(pair.sharedBytes, greaterThan(appended.sharedBytes!));
        final schema = pair.sections[RequestSection.tools]!;
        expect(schema.sharedBytes, schema.bytes);
      }
      final document = await probe(
        PrefixScenario.document,
        task(
          base,
          offered: builder.buildToolDefinitions(
            facts: const TaskAgentWakeFacts(hasFoldedHistory: false),
          ),
        ),
        RequestSection.tools,
      );
      expect(document.bytes, greaterThan(initial.bytes));
      final fold = await probe(
        PrefixScenario.firstFold,
        task('## Summary\nFirst note.\n## Task Log\n- Second note$state'),
        RequestSection.messages,
      );
      expect(fold.sharedBytes, lessThan(appended.sharedBytes!));
      final narrowed = (await capture(
        task(
          base,
          offered: [report],
          choice: ToolChoice.function(report.function.name),
        ),
      )).compare(initial, RequestPhase.retry);
      reportPrefix(PrefixScenario.forcedReport, narrowed);
      expect(
        narrowed.sections[RequestSection.tools]!.bytes,
        lessThan(same.sections[RequestSection.tools]!.bytes),
      );
      expect(narrowed.sections[RequestSection.choice]?.bytes, greaterThan(0));
      expect(
        (await capture(task(base, max: 1024)))
            .compare(initial, RequestPhase.opening)
            .firstChanged,
        RequestSection.settings,
      );
    });
  }

  test(
    'conversation IDs inside calls and Gemini signatures affect the prefix',
    () async {
      OfflineRequest replay(String id, String signature) => OfflineRequest(
        messages: [
          ChatMessage.user('Read'),
          AssistantMessage(
            toolCalls: [
              ToolCall(
                id: id,
                type: 'function',
                function: const FunctionCall(name: 'lookup', arguments: '{}'),
              ),
            ],
          ),
          ToolMessage(toolCallId: id, content: 'result'),
        ],
        signatures: {id: signature},
      );
      final first = replay('call-a', 'signature-a');
      final initial = OfflineRequest(messages: [ChatMessage.user('Read')]);
      for (final (start, next) in [
        (initial.gemini(), first.gemini()),
        (initial.openAI(), first.openAI()),
        (await initial.mistral(), await first.mistral()),
      ]) {
        final sample = next.compare(start, RequestPhase.continuation);
        reportPrefix(PrefixScenario.toolReplay, sample);
        expect(sample.estimatedTokens, greaterThan(0));
        expect(
          sample.sections[RequestSection.toolResults]!.estimatedTokens,
          greaterThan(0),
        );
        if (sample.route == RequestRoute.gemini) {
          expect(
            sample.sections[RequestSection.signatures]!.bytes,
            greaterThan(0),
          );
        }
      }
      final changed = replay('call-a', 'signature-b');
      final other = replay('call-b', 'signature-a');
      expect(
        changed
            .gemini()
            .compare(first.gemini(), RequestPhase.continuation)
            .firstChanged,
        RequestSection.messages,
      );
      expect(
        other
            .openAI()
            .compare(first.openAI(), RequestPhase.continuation)
            .firstChanged,
        RequestSection.messages,
      );
      final pair = (await other.mistral()).compare(
        await first.mistral(),
        RequestPhase.continuation,
      );
      expect(pair.firstChanged, RequestSection.messages);
      expect(jsonEncode(pair.toJson()), isNot(contains('call-a')));
    },
  );
}
