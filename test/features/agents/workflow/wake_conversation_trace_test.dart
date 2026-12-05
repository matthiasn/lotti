import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/workflow/wake_conversation_trace.dart';
import 'package:openai_dart/openai_dart.dart';

void main() {
  ToolCall call(String name) => ToolCall(
    id: 'call-$name',
    type: 'function',
    function: FunctionCall(
      name: name,
      arguments: '{"secret":"user words"}',
    ),
  );

  const system = SystemMessage(content: 'scaffold');
  const user = UserMessage(content: UserTextContent('task context'));

  test('a prose reply on the first turn reads as [text]', () {
    expect(
      wakeConversationTrace([
        system,
        user,
        const AssistantMessage(content: 'Nothing changed.'),
      ]),
      '[text]',
    );
  });

  test('lists each turn in order, ending on the closing reply', () {
    expect(
      wakeConversationTrace([
        system,
        user,
        AssistantMessage(
          toolCalls: [call('set_task_estimate'), call('record_observations')],
        ),
        const ToolMessage(toolCallId: 'a', content: 'ok'),
        const UserMessage(content: UserTextContent('Continue.')),
        AssistantMessage(toolCalls: [call('update_report')]),
      ]),
      '[set_task_estimate,record_observations] → [update_report]',
    );
  });

  test('an empty tool-call list is a text reply, not an empty bracket', () {
    expect(
      wakeConversationTrace([
        const AssistantMessage(content: 'Done.', toolCalls: []),
      ]),
      '[text]',
    );
  });

  test('names a conversation the model never answered', () {
    expect(wakeConversationTrace([system, user]), 'no reply');
  });

  test('carries tool names only, never arguments or reply text', () {
    final trace = wakeConversationTrace([
      AssistantMessage(
        content: 'private reasoning',
        toolCalls: [call('record_observations')],
      ),
    ]);
    expect(trace, isNot(contains('user words')));
    expect(trace, isNot(contains('private reasoning')));
  });
}
