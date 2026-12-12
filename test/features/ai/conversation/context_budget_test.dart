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
}
