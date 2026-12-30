/// Which days of photos the user can look at around a post.
enum PhotoDays {
  /// The run of days with many photos the post belongs to: the trip.
  busy,
  day,
  threeDays,
  week,
}

/// Whole days, the last one included. Both are midnights.
typedef DayRange = ({DateTime from, DateTime to});

/// So far before and after the post its photos are looked for, in days.
const postPhotoReach = 14;

/// From this many photos on a day is a busy one.
const _busyFrom = 4;

DateTime _day(DateTime at, [int days = 0]) =>
    DateTime(at.year, at.month, at.day + days);

extension DayRangeHolds on DayRange {
  bool holds(DateTime at) => !at.isBefore(from) && at.isBefore(_day(to, 1));
}

/// The run of busy days nearest to [postAt] among the days the photos were
/// [taken] on, or the day of the post when there is none within reach.
DayRange busyDays(DateTime postAt, Iterable<DateTime> taken) {
  final counts = <DateTime, int>{};
  for (final at in taken) {
    counts.update(_day(at), (count) => count + 1, ifAbsent: () => 1);
  }
  bool isBusy(int days) => (counts[_day(postAt, days)] ?? 0) >= _busyFrom;
  for (var apart = 0; apart <= postPhotoReach; apart++) {
    for (final days in {-apart, apart}) {
      if (!isBusy(days)) continue;
      var (first, last) = (days, days);
      while (isBusy(first - 1)) {
        first--;
      }
      while (isBusy(last + 1)) {
        last++;
      }
      return (from: _day(postAt, first), to: _day(postAt, last));
    }
  }
  return (from: _day(postAt), to: _day(postAt));
}

/// The days to choose from around [postAt], the likeliest first. The busy ones
/// are left out where they are the day of the post alone.
Map<PhotoDays, DayRange> photoDaysAround(
  DateTime postAt,
  Iterable<DateTime> taken,
) {
  DayRange around(int days) => (
    from: _day(postAt, -days),
    to: _day(postAt, days),
  );
  final busy = busyDays(postAt, taken);
  return {
    if (busy != around(0)) PhotoDays.busy: busy,
    PhotoDays.day: around(0),
    PhotoDays.threeDays: around(3),
    PhotoDays.week: around(7),
  };
}

/// When an event was: from the first to the last of the photos [taken] there, or
/// at the time of its post when none is chosen.
({DateTime from, DateTime to}) eventSpan(
  DateTime postAt,
  Iterable<DateTime> taken,
) {
  if (taken.isEmpty) return (from: postAt, to: postAt);
  final sorted = [...taken]..sort();
  return (from: sorted.first, to: sorted.last);
}

/// A name for the event a post becomes: the [town] it is from, its [place], or how
/// its [text] begins. [otherwise] when it says none of that.
String suggestedEventTitle({
  required String otherwise,
  String? town,
  String? place,
  String? text,
  String? title,
}) =>
    [town, place, _beginning(text), title]
        .map((it) => it?.trim())
        .nonNulls
        .where((it) => it.isNotEmpty)
        .firstOrNull ??
    otherwise;

/// About as much as a title has room for.
const _titleLength = 40;

String? _beginning(String? text) {
  final line = text
      ?.trim()
      .split('\n')
      .first
      .trim()
      .replaceFirst(RegExp(r'[.,;:!?]+$'), '');
  if (line == null || line.length <= _titleLength) return line;
  final end = line.lastIndexOf(' ', _titleLength);
  return end > 0 ? '${line.substring(0, end)}…' : null;
}
