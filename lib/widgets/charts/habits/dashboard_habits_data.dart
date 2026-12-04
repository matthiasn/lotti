import 'dart:core';
import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/logic/habits/habit_completion_resolution.dart';
import 'package:lotti/themes/colors.dart';
import 'package:lotti/utils/date_utils_extension.dart';

class HabitResult extends Equatable {
  const HabitResult({
    required this.dayString,
    required this.completionType,
  });

  final String dayString;
  final HabitCompletionType completionType;

  @override
  String toString() {
    return dayString;
  }

  @override
  List<Object?> get props => [dayString, completionType];
}

Color habitCompletionColor(HabitCompletionType completionType) {
  return completionType == HabitCompletionType.fail
      ? alarm
      : completionType == HabitCompletionType.skip
      ? habitSkipColor.withAlpha(102)
      : completionType == HabitCompletionType.success
      ? successColor
      : failColor.withAlpha(153);
}

List<HabitResult> habitResultsByDay(
  List<JournalEntity> entities, {
  required HabitDefinition habitDefinition,
  required DateTime rangeStart,
  required DateTime rangeEnd,
}) {
  final rangeStartAtMidnight = rangeStart.dayAtMidnight;
  final rangeEndAtMidnight = rangeEnd.dayAtMidnight;

  final resultsByDay = <String, HabitResult>{};
  // Calendar days, both in the count and in each step: across a DST change
  // `difference().inDays` drops a day and 24-hour steps list one twice.
  final dayCount = rangeStartAtMidnight.calendarDaysUntil(rangeEndAtMidnight);
  final dayStrings = List<String>.generate(dayCount + 1, (days) {
    return rangeStartAtMidnight.addCalendarDays(days).ymd;
  });

  final activeFrom = habitDefinition.activeFrom ?? DateTime(0);
  final activeUntil = habitDefinition.activeUntil ?? DateTime(9999);

  for (final dayString in dayStrings) {
    final day = DateTime.parse(dayString);
    final completionType =
        (day.isAfter(activeFrom) || day == activeFrom) &&
            day.isBefore(activeUntil)
        ? HabitCompletionType.open
        : HabitCompletionType.skip;

    resultsByDay[dayString] = HabitResult(
      dayString: dayString,
      completionType: completionType,
    );
  }

  for (final entity in latestHabitCompletionsByDay(entities)) {
    final dayString = entity.meta.dateFrom.ymd;
    final completionType = entity.data.completionType;

    if (completionType != null) {
      resultsByDay[dayString] = HabitResult(
        dayString: dayString,
        completionType: completionType,
      );
    }
  }

  final aggregated = <HabitResult>[];
  for (final dayString in resultsByDay.keys.sorted()) {
    aggregated.add(resultsByDay[dayString]!);
  }

  return aggregated;
}
