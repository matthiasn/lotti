import 'package:timezone/timezone.dart' as tz;

extension DateUtilsExtension on DateTime {
  DateTime get dayAtMidnight => DateTime(year, month, day);

  /// Whether this is in the calendar month that [other] is a day of.
  bool isInMonthOf(DateTime other) =>
      year == other.year && month == other.month;

  /// Removes the time while retaining this value's timezone semantics.
  DateTime get dateOnly {
    if (this is tz.TZDateTime) {
      return tz.TZDateTime((this as tz.TZDateTime).location, year, month, day);
    }
    return isUtc ? DateTime.utc(year, month, day) : DateTime(year, month, day);
  }

  /// Copies this calendar day into the timezone used by [reference].
  DateTime dateOnlyInZoneOf(DateTime reference) {
    if (reference is tz.TZDateTime) {
      return tz.TZDateTime(reference.location, year, month, day);
    }
    return reference.isUtc
        ? DateTime.utc(year, month, day)
        : DateTime(year, month, day);
  }

  /// Moves by calendar days without assuming every local day is 24 hours.
  DateTime addCalendarDays(int days) {
    if (this is tz.TZDateTime) {
      return tz.TZDateTime(
        (this as tz.TZDateTime).location,
        year,
        month,
        day + days,
        hour,
        minute,
        second,
        millisecond,
        microsecond,
      );
    }
    return isUtc
        ? DateTime.utc(
            year,
            month,
            day + days,
            hour,
            minute,
            second,
            millisecond,
            microsecond,
          )
        : DateTime(
            year,
            month,
            day + days,
            hour,
            minute,
            second,
            millisecond,
            microsecond,
          );
  }

  /// Compares calendar components without converting either timezone.
  bool isSameCalendarDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Orders calendar components without converting either timezone.
  int compareCalendarDay(DateTime other) {
    final yearComparison = year.compareTo(other.year);
    if (yearComparison != 0) return yearComparison;
    final monthComparison = month.compareTo(other.month);
    return monthComparison != 0 ? monthComparison : day.compareTo(other.day);
  }

  /// Whole calendar days from this date to [other]'s: zero on the same day,
  /// negative when [other] is earlier. Counted on dates, so the 23-hour day
  /// of a spring-forward counts as one, where `difference().inDays` gives 0.
  int calendarDaysUntil(DateTime other) => DateTime.utc(
    other.year,
    other.month,
    other.day,
  ).difference(DateTime.utc(year, month, day)).inDays;

  String get ymd => toIso8601String().substring(0, 10);
}
