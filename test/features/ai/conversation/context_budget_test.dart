import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/conversation/context_budget.dart';
import 'package:openai_dart/openai_dart.dart';

void main() {
  test(
    'framing, tools, prior results and signatures increase the estimate',
    () {
      final messages = [ChatMessage.system('policy'), ChatMessage.user('ask')];
      int estimate({
        List<Tool>? tools,
        Map<String, String> signatures = const {},
      }) => estimateConversationInput(
        messages: messages,
        tools: tools,
        toolChoice: null,
        signatures: signatures,
      );
      final first = estimate();
      expect(first, greaterThan(estimateInputTokens('policy ask')));
      final withTools = estimate(
        tools: [
          const Tool(
            type: 'function',
            function: FunctionDefinition(name: 'read'),
          ),
        ],
      );
      expect(withTools, greaterThan(first));
      messages.add(ChatMessage.tool(toolCallId: 'id', content: '雪' * 1000));
      final next = estimate();
      expect(next - first, greaterThanOrEqualTo(750));
      expect(estimate(signatures: {'id': 'opaque' * 30}), greaterThan(next));
      expect(messages, hasLength(3));
    },
  );
}
