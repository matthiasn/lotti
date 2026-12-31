import 'package:meta/meta.dart';

/// One thing said in a task's chat, as the task's context carries it: the
/// user's words count like a note of theirs, the agent's reply is marked as
/// its own.
@immutable
class TaskChatLine {
  const new({
    required this.id,
    required this.at,
    required this.text,
    required this.byUser,
    this.sourceIds = const {},
  });

  /// The chat event it came from.
  final String id;
  final DateTime at;
  final String text;
  final bool byUser;

  /// The entries its chat drew on up to here: hiding one hides the line.
  final Set<String> sourceIds;

  /// How the line is typed in a task's log.
  String get entryType => byUser ? 'chat_user' : 'chat_agent';
}

/// Reads what was said in the chats of the task `taskId`, oldest first.
typedef TaskChatReader = Future<List<TaskChatLine>> Function(String taskId);
