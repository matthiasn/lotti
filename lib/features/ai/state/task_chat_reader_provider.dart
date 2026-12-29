import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/task_chat_line.dart';

/// What was said in a task's chats, for the prompts that carry the task. The
/// composition root wires the agents feature's reader.
final taskChatReaderProvider = Provider<TaskChatReader>(
  (ref) => throw UnimplementedError(
    'taskChatReaderProvider must be overridden before use.',
  ),
  name: 'taskChatReaderProvider',
);
