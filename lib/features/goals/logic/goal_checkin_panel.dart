import 'package:flutter/foundation.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/model/goal_checkin_weight.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';

/// How many days before today the check-in panel shows and records for: the
/// week that ends today.
const goalCheckInPanelBack = 6;

/// A goal whose check-in is what it asks for each day: one single count, of
/// a habit or of the time spent checking in, and check-ins that are the
/// substance of the goal ([GoalCheckInWeight.substance]). Its page has the
/// check-in panel; a goal that measures anything else keeps its cards.
typedef GoalJournal = ({String? habitId});

/// [spec] as a [GoalJournal], or null for every other goal.
GoalJournal? goalJournalOf(GoalSpecVersionEntity spec) =>
    GoalCheckInWeight.of(spec) != GoalCheckInWeight.substance
    ? null
    : switch (spec.criteria) {
        GoalCriterionHabit(:final habitId) => (habitId: habitId),
        GoalCriterionCheckInTime() => (habitId: null),
        _ => null,
      };

/// The days of the check-in panel: its week, and the days before it with a
/// recording still to confirm, both oldest first.
typedef GoalCheckInDays = ({
  List<GoalCheckInDay> week,
  List<GoalCheckInDay> older,
});

/// One day of the panel's week.
@immutable
class GoalCheckInDay {
  const new({
    required this.day,
    this.counted = false,
    this.checkIns = const [],
    this.waiting = const [],
  });

  /// The local calendar day.
  final DateTime day;

  /// Whether the goal counts the day.
  final bool counted;

  /// What was said about the day and counts, newest first.
  final List<GoalCheckIn> checkIns;

  /// The recordings for the day the user has not confirmed yet, oldest first:
  /// the order they are reviewed in.
  final List<GoalAudioCheckIn> waiting;
}

/// The week that ends on [today], oldest day first, from the entries linked
/// to the goal and, for a goal that counts a habit, the habit's days — and
/// before it every older day whose recording was never confirmed, so none is
/// left where the goal no longer shows it.
GoalCheckInDays goalCheckInDays({
  required DateTime today,
  required GoalJournal journal,
  required Iterable<JournalEntity> entries,
  required GoalProgressView? progress,
}) {
  final checkIns = <DateTime, List<GoalCheckIn>>{};
  final waiting = <DateTime, List<GoalAudioCheckIn>>{};
  for (final entity in entries) {
    if (goalCheckInFrom(entity) case final checkIn?) {
      (checkIns[checkIn.day] ??= []).add(checkIn);
    } else if (entity is JournalAudio &&
        !entity.isDeleted &&
        isUnconfirmedCheckIn(entity)) {
      final checkIn = GoalAudioCheckIn(entity);
      (waiting[checkIn.day] ??= []).add(checkIn);
    }
  }
  final habit = progress?.habits
      .where((habit) => habit.habitId == journal.habitId)
      .firstOrNull;
  final counted = {
    for (final day in habit?.days ?? const <GoalProgressDay>[])
      if (day.hasValue) day.day,
  };
  final week = [
    for (var ago = goalCheckInPanelBack; ago >= 0; ago--)
      if (DateTime(today.year, today.month, today.day - ago) case final day)
        GoalCheckInDay(
          day: day,
          counted: journal.habitId == null
              ? checkIns.containsKey(day)
              : counted.contains(GoalWindow.dayUtc(day)),
          checkIns: (checkIns[day] ?? [])..sort((a, b) => b.at.compareTo(a.at)),
          waiting: (waiting[day] ?? [])..sort((a, b) => a.at.compareTo(b.at)),
        ),
  ];
  final older = [
    for (final MapEntry(key: day, value: recordings) in waiting.entries)
      if (day.isBefore(week.first.day))
        GoalCheckInDay(
          day: day,
          checkIns: checkIns[day] ?? const [],
          waiting: recordings..sort((a, b) => a.at.compareTo(b.at)),
        ),
  ]..sort((a, b) => a.day.compareTo(b.day));
  return (week: week, older: older);
}

/// What the panel asks of the day it shows.
enum GoalCheckInStage {
  /// Nothing said about the day: record.
  record,

  /// A take is starting, running or paused.
  recording,

  /// A recording waits to be confirmed.
  review,

  /// The day has something to read, or counts without it.
  read,
}

/// Everything the check-in panel and the page around it draw from.
@immutable
class GoalCheckInPanel {
  const new({
    required this.journal,
    required this.week,
    required this.selected,
    required this.stage,
    this.older = const [],
    this.saved,
    this.justSaved = false,
    this.justConfirmed,
  });

  final GoalJournal journal;

  /// The week that ends today, oldest first.
  final List<GoalCheckInDay> week;

  /// The days before the week with a recording still to confirm.
  final List<GoalCheckInDay> older;

  /// The recording a take on the panel just became, or the one just moved.
  final String? saved;

  /// The day the panel shows; the day of the take while one runs.
  final GoalCheckInDay selected;

  final GoalCheckInStage stage;

  /// Whether a take just stopped and its recording has not been read yet.
  final bool justSaved;

  /// The check-in confirmed here a moment ago, for Undo; null once the user
  /// looked at another day.
  final GoalCheckInConfirmed? justConfirmed;

  GoalCheckInDay get today => week.last;

  /// The days with a recording still to confirm, newest first.
  Iterable<GoalCheckInDay> get waiting =>
      [...older, ...week].reversed.where((day) => day.waiting.isNotEmpty);

  /// The recording under review: [saved] if it waits on the day, else the
  /// oldest that does.
  GoalAudioCheckIn? get underReview =>
      selected.waiting.where((it) => it.id == saved).firstOrNull ??
      selected.waiting.firstOrNull;

  /// The newest day with a recording still to confirm, unless it is the one
  /// shown.
  GoalCheckInDay? get waitingElsewhere =>
      waiting.where((day) => day.day != selected.day).firstOrNull;

  /// Whether the page's own bar would stand beside a decision the panel asks
  /// for now.
  bool get busy =>
      stage == GoalCheckInStage.recording || stage == GoalCheckInStage.review;
}

/// A check-in confirmed on the panel. `marked` is whether that marked the
/// goal's habit done, which is then what Undo takes back.
typedef GoalCheckInConfirmed = ({String id, bool marked});
