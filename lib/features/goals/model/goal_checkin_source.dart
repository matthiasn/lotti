import 'package:flutter/foundation.dart';

/// One check-in ready to be compacted: the user's words, and when they said
/// them.
///
/// A plain shape rather than a journal entity, so the goal workflow — which
/// runs headless in the agent tier — can be handed check-ins without taking a
/// dependency on the journal stack, and tested without one.
@immutable
class GoalCheckInSource {
  const new({
    required this.entryId,
    required this.recordedAt,
    required this.text,
  });

  final String entryId;
  final DateTime recordedAt;

  /// The transcript, or the typed note, trimmed. Empty only for a recording
  /// with no transcript yet — it is saved before it is transcribed. Such a
  /// check-in is counted for the agent and never compacted, searched or
  /// quoted: there is nothing in it to read.
  final String text;

  bool get hasWords => text.isNotEmpty;
}

/// Resolves the check-ins linked to a goal: those that carry words, and the
/// recordings still without a transcript.
typedef GoalCheckInSourceReader = Future<List<GoalCheckInSource>> Function(
  String agentId,
);
