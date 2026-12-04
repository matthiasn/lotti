import 'dart:collection';
import 'dart:core';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/observation.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:material_ui/material_ui.dart';

String ymdh(DateTime dt) {
  final beginningOfHour = DateTime(dt.year, dt.month, dt.day, dt.hour);
  return beginningOfHour.toIso8601String();
}

List<Observation> aggregateSumByDay(
  List<JournalEntity> entities, {
  required DateTime rangeStart,
  required DateTime rangeEnd,
}) {
  final sumsByDay = <String, num>{};
  final range = rangeEnd.difference(rangeStart);
  final dayStrings = getDayStrings(range.inDays, rangeStart);

  for (final dayString in dayStrings) {
    sumsByDay[dayString] = 0;
  }

  for (final entity in entities) {
    final dayString = entity.meta.dateFrom.ymd;
    final n = sumsByDay[dayString] ?? 0;
    if (entity is MeasurementEntry) {
      sumsByDay[dayString] = n + entity.data.value;
    }
  }

  final aggregated = <Observation>[];
  for (final dayString in sumsByDay.keys) {
    final day = DateTime.parse(dayString);
    // final midDay = day.add(const Duration(hours: 12));
    aggregated.add(Observation(day, sumsByDay[dayString] ?? 0));
  }

  return aggregated;
}

/// One `MMM dd` formatter per locale. Building a [DateFormat] parses its
/// pattern and resolves locale data, and these formatters run per cell or
/// per tick — the habit heatmap calls one twice for each of its hundreds of
/// cells — so they are built once and reused.
final _monthDayFormats = <String, DateFormat>{};

DateFormat _monthDayFormat() => _monthDayFormats.putIfAbsent(
  Intl.getCurrentLocale(),
  () => DateFormat('MMM dd'),
);

String chartDateFormatter(String ymd) {
  if (ymd.isEmpty) {
    return '';
  }

  final day = DateTime.parse(ymd);
  return _monthDayFormat().format(day);
}

String chartDateFormatterMmDd(num millis) {
  final day = DateTime.fromMillisecondsSinceEpoch(millis.toInt());
  return _monthDayFormat().format(day);
}

/// Formats a canonical midnight-UTC day key for a compact date axis without
/// converting it into the device timezone.
String chartDateFormatterMmDdUtc(BuildContext context, num millis) {
  final day = DateTime.fromMillisecondsSinceEpoch(millis.toInt(), isUtc: true);
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.MMMd(locale).format(day);
}

String chartDateFormatterYMD(num millis) {
  final day = DateTime.fromMillisecondsSinceEpoch(millis.toInt());
  return DateFormat.yMMMd().format(day);
}

/// A day-and-month date plus a clock label for a chart tooltip, in the app's
/// language and on the device's clock.
///
/// Takes a [context] because both halves need one: the date half was
/// previously formatted with no locale at all, so a German or French user got
/// English month abbreviations, and the clock half was a hard-wired `HH:mm`,
/// so a 12-hour device still read "16:45".
///
/// The date half is the `MMMd` *skeleton*, not a literal `'MMM dd'` pattern:
/// a pattern fixes the field order as well as the language, so German would
/// render "März 15" instead of the native "15. März". A skeleton lets the
/// locale choose the order too.
String chartDateFormatterFull(BuildContext context, num millis) {
  final day = DateTime.fromMillisecondsSinceEpoch(millis.toInt());
  final locale = Localizations.localeOf(context).toString();
  final date = DateFormat.MMMd(locale).format(day);
  return '$date, ${TimeOfDay.fromDateTime(day).format(context)}';
}

/// Formats a canonical midnight-UTC day key without converting it into the
/// device timezone and without adding a clock label.
String chartDateFormatterDateOnlyUtc(BuildContext context, num millis) {
  return chartDateFormatterMmDdUtc(context, millis);
}

List<Observation> aggregateSumByHour(
  List<JournalEntity> entities, {
  required DateTime rangeStart,
  required DateTime rangeEnd,
}) {
  final sumsByHour = <String, num>{};
  final range = rangeEnd.difference(rangeStart);
  final hourStrings = List<String>.generate(range.inHours, (hours) {
    final beginningOfHour = rangeStart.add(Duration(hours: hours));
    return ymdh(beginningOfHour);
  });

  for (final beginningOfHour in hourStrings) {
    sumsByHour[beginningOfHour] = 0;
  }

  for (final entity in entities) {
    final beginningOfHour = ymdh(entity.meta.dateFrom);
    final n = sumsByHour[beginningOfHour] ?? 0;
    if (entity is MeasurementEntry) {
      sumsByHour[beginningOfHour] = n + entity.data.value;
    }
  }

  final aggregated = <Observation>[];
  for (final beginningOfHour in sumsByHour.keys) {
    final dt = DateTime.parse(beginningOfHour);
    aggregated.add(Observation(dt, sumsByHour[beginningOfHour] ?? 0));
  }

  return aggregated;
}

List<String> getDayStrings(int rangeDays, DateTime rangeStart) {
  // Clamp negative ranges (`rangeEnd < rangeStart`) to an empty list
  // so every aggregate-by-day caller can hand us the raw
  // `range.inDays` from a half-open `[rangeStart, rangeEnd)` window
  // without having to guard upstream. `List<String>.generate` would
  // otherwise throw `RangeError` on a negative length.
  if (rangeDays <= 0) return const <String>[];
  return List<String>.generate(rangeDays, (days) {
    // Calendar days: 24 hours from a local midnight land on 23:00 the day a
    // clock falls back, listing a day twice and dropping the last.
    final day = rangeStart.addCalendarDays(days);
    return day.ymd;
  });
}

List<String> daysInRange({
  required DateTime rangeStart,
  required DateTime rangeEnd,
}) {
  final range = rangeEnd.difference(rangeStart);
  return LinkedHashSet<String>.from(
    getDayStrings(range.inDays + 1, rangeStart),
  ).toList();
}

/// Average measurement value per day across `[rangeStart, rangeEnd)`.
/// Days with no measurements are omitted from the output — emitting a
/// zero observation would pull a mean chart line down on empty days.
List<Observation> aggregateAvgByDay(
  List<JournalEntity> entities, {
  required DateTime rangeStart,
  required DateTime rangeEnd,
}) {
  final range = rangeEnd.difference(rangeStart);
  final dayStrings = getDayStrings(range.inDays, rangeStart);
  final inDayBuckets = dayStrings.toSet();
  final sumsByDay = <String, num>{};
  final countsByDay = <String, int>{};

  for (final entity in entities) {
    if (entity is! MeasurementEntry) continue;
    final dayString = entity.meta.dateFrom.ymd;
    if (!inDayBuckets.contains(dayString)) continue;
    sumsByDay[dayString] = (sumsByDay[dayString] ?? 0) + entity.data.value;
    countsByDay[dayString] = (countsByDay[dayString] ?? 0) + 1;
  }

  final aggregated = <Observation>[];
  for (final dayString in dayStrings) {
    final count = countsByDay[dayString] ?? 0;
    if (count == 0) continue;
    final day = DateTime.parse(dayString);
    aggregated.add(Observation(day, sumsByDay[dayString]! / count));
  }
  return aggregated;
}

List<Observation> aggregateMaxByDay(
  List<JournalEntity> entities, {
  required DateTime rangeStart,
  required DateTime rangeEnd,
}) {
  final sumsByDay = <String, num>{};

  final range = rangeEnd.difference(rangeStart);
  final dayStrings = getDayStrings(range.inDays, rangeStart);

  for (final dayString in dayStrings) {
    sumsByDay[dayString] = 0;
  }

  for (final entity in entities) {
    final dayString = entity.meta.dateFrom.ymd;
    final n = sumsByDay[dayString] ?? 0;
    if (entity is MeasurementEntry) {
      sumsByDay[dayString] = max(n, entity.data.value);
    }
  }

  final aggregated = <Observation>[];
  for (final dayString in sumsByDay.keys) {
    final day = DateTime.parse(dayString);
    aggregated.add(Observation(day, sumsByDay[dayString] ?? 0));
  }

  return aggregated;
}

List<Observation> aggregateMeasurementNone(
  List<JournalEntity> entities,
) {
  final aggregated = <Observation>[];

  for (final entity in entities) {
    entity.maybeMap(
      measurement: (MeasurementEntry entry) {
        aggregated.add(
          Observation(
            entry.data.dateFrom,
            entry.data.value,
          ),
        );
      },
      orElse: () {},
    );
  }

  return aggregated;
}

/// Midnight at the start of a chart window one day per [scale] logical pixels
/// of screen width back from `clock.now()`, shifted [shiftDays] earlier.
DateTime getRangeStart({
  required BuildContext context,
  double scale = 10,
  int shiftDays = 0,
}) {
  final durationDays = (MediaQuery.of(context).size.width / scale).ceil();
  final duration = Duration(days: durationDays);
  final now = clock.now();
  final from = now.subtract(duration);
  return DateTime(
    from.year,
    from.month,
    from.day,
  ).subtract(Duration(days: shiftDays));
}

/// Midnight ending `clock.now()`'s day (the start of tomorrow), shifted
/// [shiftDays] earlier.
DateTime getRangeEnd({int shiftDays = 0}) {
  final now = clock.now();
  return DateTime(
    now.year,
    now.month,
    now.day + 1,
  ).subtract(Duration(days: shiftDays));
}

DateTime getEndOfToday({DateTime? now}) {
  final currentTime = now ?? clock.now();
  return DateTime(
    currentTime.year,
    currentTime.month,
    currentTime.day,
    23,
    59,
    59,
  );
}

String padLeft(num value) {
  return value.toString().padLeft(2, '0');
}

int minutesSinceMidnight(DateTime? dt) {
  final hoursPastMidnight = dt?.hour ?? 0;
  return hoursPastMidnight * 60 + (dt?.minute ?? 0);
}

bool showHabit(HabitDefinition item, {DateTime? now}) {
  final showFrom = item.habitSchedule.mapOrNull(daily: (d) => d.showFrom);
  final showFromMinuteOfDay = minutesSinceMidnight(showFrom);
  final actualMinuteOfDay = minutesSinceMidnight(now ?? clock.now());
  return actualMinuteOfDay >= showFromMinuteOfDay;
}

int habitSorter(HabitDefinition a, HabitDefinition b) {
  return <Comparator<HabitDefinition>>[
        (o1, o2) {
          final prio1 = o1.priority ?? false ? 1 : 0;
          final prio2 = o2.priority ?? false ? 1 : 0;
          return prio2.compareTo(prio1);
        },
        (o1, o2) {
          final showFrom1 =
              o1.habitSchedule.mapOrNull(daily: (d) => d.showFrom) ??
              getEndOfToday();
          final showFrom2 =
              o2.habitSchedule.mapOrNull(daily: (d) => d.showFrom) ??
              getEndOfToday();

          return minutesSinceMidnight(
            showFrom1,
          ).compareTo(minutesSinceMidnight(showFrom2));
        },
        (o1, o2) => o1.name.compareTo(o2.name),
      ]
      .map((e) => e(a, b))
      .firstWhere(
        (e) => e != 0,
        orElse: () => 0,
      );
}

String formatHhMm(Duration dur) {
  return '${padLeft(dur.inHours)}:${padLeft(dur.inMinutes.remainder(60))}';
}

Duration durationFromMinutes(num? minutes) {
  final value = minutes ?? 0;
  final seconds = value * 60;
  return Duration(seconds: seconds.floor());
}

String minutesToHhMm(num? minutes) {
  return formatHhMm(durationFromMinutes(minutes));
}

String hoursToHhMm(num? hours) {
  final value = hours ?? 0;
  return minutesToHhMm(value * 60);
}
