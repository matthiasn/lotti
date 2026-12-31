import 'package:intl/intl.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/l10n/app_localizations.dart';

/// "2 of 3 this week": the count beside a row's slots.
String goalHomeCountLabel(AppLocalizations messages, GoalHomeCount count) =>
    switch (count.window) {
      GoalWindowCalendarMonth() => messages.goalHomeCountMonth(
        count.done,
        count.target,
      ),
      // Asked for every day, the days are the target: said once.
      GoalWindowRollingDays(count: final days) when days == count.target =>
        messages.goalPanelLastDays(count.done, days),
      GoalWindowRollingDays(count: final days) => messages.goalHomeCountDays(
        count.done,
        count.target,
        days,
      ),
      // `goalHomeCount` counts a daily habit over its week.
      GoalWindowCalendarWeek() || GoalWindowDay() => messages.goalHomeCountWeek(
        count.done,
        count.target,
      ),
    };

/// What the goal's habits ask for today, or what was just marked done; null
/// when no habit of the goal has anything to say today.
String? goalHomeHabitLine(AppLocalizations messages, GoalHomeRow row) {
  if (row.doneToday case final done?) {
    return messages.goalHomeMarkedDone(done.name);
  }
  return switch (row.openHabits) {
    [] => null,
    [final habit] when row.catchUp => messages.goalHomeCatchUp(habit.name),
    [final habit] when row.group == GoalHomeGroup.today && !row.openCanWait =>
      messages.goalHomeTodayItem(habit.name),
    [final habit] => habit.name,
    final habits when row.group == GoalHomeGroup.today && !row.openCanWait =>
      messages.goalHomeToLog(habits.length),
    final habits => messages.goalHomeToLogAnyDay(habits.length),
  };
}

/// The goal's next step with the day it is due, or null without one.
///
/// A weekday names a day within the week either side of [today]; further
/// away it would be ambiguous, so the date is spelled out.
String? goalHomeStepLine(
  AppLocalizations messages,
  GoalHomeRow row, {
  required DateTime today,
  required String locale,
}) {
  final step = row.nextStep;
  if (step == null) return null;
  final title = step.data.title.trim().isEmpty
      ? messages.goalNextStepUntitled
      : step.data.title.trim();
  final due = step.data.due;
  if (due == null) return messages.goalNextStepProposalSummary(title);
  final day = GoalWindow.dayUtc(due);
  final distance = day.difference(today).inDays;
  if (distance == 0) return messages.goalHomeNextStepToday(title);
  final near = distance.abs() < DateTime.daysPerWeek;
  if (distance < 0) {
    return messages.goalHomeNextStepSince(
      (near ? DateFormat.EEEE(locale) : DateFormat.MMMd(locale)).format(day),
      title,
    );
  }
  return messages.goalHomeNextStepOn(
    (near ? DateFormat.E(locale) : DateFormat.MMMd(locale)).format(day),
    title,
  );
}

/// The coach's line on the Goals page: how many goals still wait for the
/// user today, and at most one clause about a goal that is behind.
///
/// Counted from the open rows only — a row marked done no longer counts —
/// and worded without a model, so it is true the moment a row changes.
String goalCoachLine(AppLocalizations messages, List<GoalHomeEntry> entries) {
  final waiting = entries.where((entry) => entry.row.needsYou).toList();
  if (waiting.isEmpty) {
    return entries.any((entry) => entry.row.doneToday != null)
        ? messages.goalCoachTodayDone
        : messages.goalCoachNothingToday;
  }
  final behind = waiting
      .where((entry) => entry.behind && entry.row.count != null)
      .firstOrNull;
  return [
    messages.goalCoachNeedYou(waiting.length),
    if (behind != null)
      messages.goalCoachBehind(
        behind.title,
        behind.row.count!.done,
        behind.row.count!.target,
      ),
  ].join(' ');
}

/// What "Play aloud" says: the coach's line, then each goal that waits today
/// by name with what it asks for — the rows under Today, in their order.
String goalCoachSpokenText(
  AppLocalizations messages,
  List<GoalHomeEntry> entries, {
  required DateTime today,
  required String locale,
}) => [
  goalCoachLine(messages, entries),
  for (final entry in entries)
    ?goalTodaySpoken(messages, entry, today: today, locale: locale),
].join(' ');

/// What one goal's row says aloud while it waits for the user today: its
/// name, then what it asks for. Null for a goal that does not wait, so a
/// voice names only what is still to do.
String? goalTodaySpoken(
  AppLocalizations messages,
  GoalHomeEntry entry, {
  required DateTime today,
  required String locale,
}) => !entry.row.needsYou
    ? null
    : [
        for (final part in [
          entry.title,
          goalHomeHabitLine(messages, entry.row),
          if (entry.row.nextStepDue)
            goalHomeStepLine(messages, entry.row, today: today, locale: locale),
        ])
          if (part != null && part.trim().isNotEmpty) _sentence(part),
      ].join(' ');

/// [text] closed with a full stop, so a voice pauses between the parts.
String _sentence(String text) {
  final trimmed = text.trim();
  return RegExp(r'[.!?…]$').hasMatch(trimmed) ? trimmed : '$trimmed.';
}
