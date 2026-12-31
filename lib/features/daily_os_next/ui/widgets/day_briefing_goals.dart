import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/ui/a2ui/goal_block_catalog.dart';
import 'package:lotti/features/goals/ui/unified/goal_home_words.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Today's goals as the day's briefing leads with them: `spoken` is the
/// coach's line about them (the Goals page's own) and the goals under Today
/// in words, empty when there is no active goal. `neededIds` are those under
/// Today, the ones that still need the user.
///
/// `resolved` is false until every goal has been read once; nothing else is
/// set before that. Afterwards the last whole reading is kept while a goal
/// is read again ([goalHomeSettledEntriesProvider]), so the Agenda's Goals
/// section and the header's voice agree.
///
/// `entries` is every active goal, for "Go through goals".
typedef DayBriefingGoals = ({
  bool resolved,
  String spoken,
  Set<String> neededIds,
  List<GoalHomeEntry> entries,
});

/// The goals the briefing of [day] leads with, or null for a day that is
/// not today: only today has something a goal still asks for.
DayBriefingGoals? watchDayBriefingGoals(
  BuildContext context,
  WidgetRef ref,
  DateTime day,
) {
  final now = ref.watch(habitsNowProvider)();
  if (!DateUtils.isSameDay(day, now)) return null;
  final home = ref.watch(goalHomeSettledEntriesProvider);
  if (!home.resolved || home.entries.isEmpty) {
    return (
      resolved: home.resolved,
      spoken: '',
      neededIds: const {},
      entries: const [],
    );
  }
  final messages = context.messages;
  final shown = [
    for (final entry in home.entries)
      if (entry.row.group == GoalHomeGroup.today) entry.agentId,
  ];
  final surface = shown.isEmpty
      ? null
      : goalTodaySurface(surfaceId: 'day-briefing-goals', goalIds: shown);
  final line = goalCoachLine(messages, home.entries);
  return (
    resolved: true,
    neededIds: shown.toSet(),
    entries: home.entries,
    spoken: [
      line,
      if (surface != null)
        goalSurfaceSpokenText(surface, (
          messages: messages,
          locale: Localizations.localeOf(context).toLanguageTag(),
          today: GoalWindow.dayUtc(now),
          entries: home.entries,
        )),
    ].where((part) => part.isNotEmpty).join(' '),
  );
}
