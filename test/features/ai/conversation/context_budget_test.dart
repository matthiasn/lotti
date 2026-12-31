import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/conversation/context_budget.dart';
import 'package:openai_dart/openai_dart.dart';

void main() {
  final mistral = AiConfigInferenceProvider(
    id: 'mistral',
    name: 'hosted',
    baseUrl: 'https://api.mistral.ai/v1',
    apiKey: '',
    createdAt: DateTime.utc(2026),
    inferenceProviderType: InferenceProviderType.mistral,
  );

  test('only measured IDs at the verified endpoint have a window', () {
    for (final entry in {
      'deepseek-v4-1-flash-1017': 1048576,
      'mistral-large-4-0': 1048576,
      'mistral-5-0-nano': 1048576,
      'mistral-5-0-flash': 1048576,
      'ministral-3b-2512': 131072,
      'mistral-small-2603': 262144,
    }.entries) {
      final result = ContextBudget.resolve(
        provider: mistral,
        model: entry.key,
      )!;
      expect(result.window, entry.value);
      expect(result.reserve, 16384);
      expect(result.margin, (entry.value / 10).ceil());
    }
    const model = 'ministral-3b-2512';
    expect(
      ContextBudget.resolve(provider: mistral, model: 'ministral-3b-latest'),
      isNull,
    );
    for (final provider in [
      mistral.copyWith(baseUrl: 'https://api.mistral.ai/v1/proxy'),
      mistral.copyWith(inferenceProviderType: InferenceProviderType.ollama),
    ]) {
      expect(ContextBudget.resolve(provider: provider, model: model), isNull);
    }
    final explicit = ContextBudget.resolve(
      provider: mistral.copyWith(baseUrl: 'https://api.mistral.ai/v1/'),
      model: model,
      completionLimit: 4096,
    )!;
    expect(explicit.inputLimit, 131072 - 13108 - 4096);
    expect(
      ContextBudget.resolve(
        provider: mistral,
        model: model,
        completionLimit: 0,
      )!.reserve,
      16384,
    );
  });

  test(
    'a tighter tail preserves hysteresis without expanding small targets',
    () {
      const budget = ContextBudget(window: 10000, reserve: 1000);
      expect(budget.historyLimits(50000, 20000), (trigger: 4000, retain: 1600));
      expect(budget.historyLimits(3000, 1000), (trigger: 3000, retain: 1000));
      expect(budget.historyLimits(4001, 4000), (trigger: 4000, retain: 3999));
    },
  );

  test('UUID rows and CJK within mixed prose count beyond the byte floor', () {
    int estimate(String text) => estimateConversationInput(
      messages: [ChatMessage.user('Pending work: $text')],
      tools: null,
      toolChoice: null,
      signatures: const {},
    );
    const id = 'a4d621ad-4384-41c5-91ed-d6edd12b214e';
    expect(estimate(id * 100) - estimate('x' * 3600), 2400);
    expect(estimate('雪' * 1000) - estimate('x' * 3000), 250);
  });

  test(
    'framing, tools, prior results and signatures increase the estimate',
    () {
      final messages = [ChatMessage.system('policy'), ChatMessage.user('ask')];
      int estimate({
        List<Tool>? tools,
        ToolChoice? choice,
        Map<String, String> signatures = const {},
      }) => estimateConversationInput(
        messages: messages,
        tools: tools,
        toolChoice: choice,
        signatures: signatures,
      );
      final first = estimate();
      expect(first, greaterThan(estimateInputTokens('policy ask')));
      const tools = [
        Tool(
          type: 'function',
          function: FunctionDefinition(name: 'read'),
        ),
      ];
      final withTools = estimate(tools: tools);
      expect(withTools, greaterThan(first));
      expect(
        estimate(tools: tools, choice: ToolChoice.function('read')),
        greaterThan(withTools),
      );
      messages.add(ChatMessage.tool(toolCallId: 'id', content: '雪' * 1000));
      final next = estimate();
      expect(next - first, greaterThanOrEqualTo(750));
      expect(estimate(signatures: {'id': 'opaque' * 30}), greaterThan(next));
      expect(messages, hasLength(3));
    },
  );

  test("the account's AI has Mistral's windows, wherever its service is", () {
    final account = mistral.copyWith(
      baseUrl: 'https://account.example.com/api/v1/ai',
      inferenceProviderType: InferenceProviderType.lotti,
    );
    expect(
      ContextBudget.resolve(
        provider: account,
        model: 'mistral-large-4-0',
      )!.window,
      1048576,
    );
  });
}
