import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';
import 'package:lotti/providers/service_providers.dart';

/// Where the day of the last "Go through today" session is remembered.
const goalTodaySessionDaySettingsKey = 'goal_today_session_day';

/// The day the session was last gone through ([goalTodaySessionDayKey]),
/// null when never. One value for both doors: going through it from Goals
/// settles it on the day page, and the other way round.
final AsyncNotifierProvider<GoalTodaySessionDay, String?>
goalTodaySessionDayProvider =
    AsyncNotifierProvider<GoalTodaySessionDay, String?>(
      GoalTodaySessionDay.new,
      name: 'goalTodaySessionDayProvider',
    );

/// Holds and stores the day behind [goalTodaySessionDayProvider].
class GoalTodaySessionDay extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    try {
      return await ref
          .read(settingsDbProvider)
          .itemByKey(goalTodaySessionDaySettingsKey);
    } on Object {
      // A day that cannot be read offers the session again: no harm.
      return null;
    }
  }

  /// Remembers that the session was gone through on [day]. The button goes
  /// at once; a failed write only brings it back after a restart.
  Future<void> markGone(DateTime day) async {
    final key = goalTodaySessionDayKey(day);
    state = AsyncData(key);
    try {
      await ref
          .read(settingsDbProvider)
          .saveSettingsItem(goalTodaySessionDaySettingsKey, key);
    } on Object {
      // Kept for this run of the app.
    }
  }
}
