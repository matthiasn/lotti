/// How many days before the one it was made on a check-in may be filed
/// under: a recording is told a day or two late, not weeks.
const goalCheckInBackfillDays = 3;

final _dayPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// A `YYYY-MM-DD` calendar day as a local date, or null for anything else,
/// an impossible date such as the 31st of February included.
DateTime? parseGoalDay(Object? value) {
  final match = value is String ? _dayPattern.firstMatch(value.trim()) : null;
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final date = DateTime(year, month, day);
  return date.month == month && date.day == day ? date : null;
}

/// [day] as `YYYY-MM-DD`: how a calendar day is written to the agent and
/// read back from it.
String goalDayKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

DateTime _localDay(DateTime instant) {
  final local = instant.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Whether [a] and [b] fall on one local calendar day: the day a check-in's
/// "yesterday" is counted back from, so the basis of
/// [goalCheckInDayChoices].
bool goalCheckInSameDay(DateTime a, DateTime b) => _localDay(a) == _localDay(b);

/// The days a check-in made at [recordedAt] may be about, newest first: the
/// day it was made and the [back] days before it.
List<DateTime> goalCheckInDayChoices(
  DateTime recordedAt, {
  int back = goalCheckInBackfillDays,
}) {
  final made = _localDay(recordedAt);
  return [
    for (var ago = 0; ago <= back; ago++)
      DateTime(made.year, made.month, made.day - ago),
  ];
}

/// The day a check-in made at [recordedAt] is filed under when its words
/// name [aboutDays]: the one earlier day among the
/// [goalCheckInDayChoices], and null for anything else. Words about the day
/// they were said need no filing, and words about several days, or about a
/// day further back, are not filed by guessing which one was meant.
DateTime? goalCheckInDayToFile({
  required DateTime recordedAt,
  required Iterable<DateTime> aboutDays,
}) {
  final days = {
    for (final day in aboutDays) DateTime(day.year, day.month, day.day),
  };
  if (days.length != 1) return null;
  final choices = goalCheckInDayChoices(recordedAt);
  final day = days.single;
  return day != choices.first && choices.contains(day) ? day : null;
}
