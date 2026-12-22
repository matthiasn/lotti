import 'package:flutter/foundation.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';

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
    this.filedDay,
  });

  final String entryId;
  final DateTime recordedAt;

  /// The day the check-in is filed under, when it is not simply the day it
  /// was made: a recording's `AudioData.referencedDay`.
  final DateTime? filedDay;

  /// The transcript, or the typed note, trimmed. Empty only for a recording
  /// with no transcript yet — it is saved before it is transcribed. Such a
  /// check-in is counted for the agent and never compacted, searched or
  /// quoted: there is nothing in it to read.
  final String text;

  bool get hasWords => text.isNotEmpty;

  /// Whether [other] holds the words this one does, recorded on the same
  /// local calendar day: what a summary's `aboutDays` were worked out from.
  bool sameWordsAndDay(GoalCheckInSource other) =>
      text == other.text && goalCheckInSameDay(recordedAt, other.recordedAt);
}

/// Files the recording behind a check-in under the day its words name.
/// Answers whether the day is now stored.
typedef GoalCheckInDayFiler = Future<bool> Function(
  GoalCheckInSource source,
  DateTime day,
);

/// Resolves the check-ins linked to a goal: those that carry words, and the
/// recordings still without a transcript.
typedef GoalCheckInSourceReader = Future<List<GoalCheckInSource>> Function(
  String agentId,
);
