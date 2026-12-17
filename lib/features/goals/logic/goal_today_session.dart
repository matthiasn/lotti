import 'package:intl/intl.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';

/// Where "Go through today" was opened from: the session is the same, its
/// last button is named for the page it goes back to.
enum GoalTodayDoor { goals, day }

/// What the user said about one goal in the session.
enum GoalTodayAnswer { done, later, skipped }

/// The goals the session asks about, in the page's order: those that still
/// need the user today.
List<GoalHomeEntry> goalTodayAsks(List<GoalHomeEntry> entries) => [
  for (final entry in entries)
    if (entry.row.needsYou) entry,
];

/// The stored form of the day a session was gone through.
String goalTodaySessionDayKey(DateTime day) =>
    DateFormat('yyyy-MM-dd').format(day);

/// Whether "Go through today" is offered: a goal still needs the user today
/// and the session was not gone through today. [goneThrough] is the stored
/// day of the last session, null when there was none; while it is not known
/// ([known] false) nothing is offered, so the button never shows and then
/// goes.
bool goalTodaySessionOffered({
  required List<GoalHomeEntry> entries,
  required DateTime today,
  required String? goneThrough,
  required bool known,
}) =>
    known &&
    goneThrough != goalTodaySessionDayKey(today) &&
    entries.any((entry) => entry.row.needsYou);
