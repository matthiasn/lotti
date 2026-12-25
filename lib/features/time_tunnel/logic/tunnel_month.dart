import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// What one calendar month held, in the order its page tells it: its events
/// first. Each list goes from the first day of the month to the last.
///
/// It holds what a flight through the month stops at: a memory that is kept
/// quiet, and a check-in that stays a point of light, are not in it.
@immutable
class TunnelMonth {
  factory(DateTime month, List<TunnelMoment> moments, List<TunnelTime> times) {
    int byRank(TunnelMoment a, TunnelMoment b) {
      final byRank = tunnelMomentRank(b).compareTo(tunnelMomentRank(a));
      return byRank != 0 ? byRank : a.id.compareTo(b.id);
    }

    final strongest = moments.sorted(byRank);
    final hero = strongest.firstWhereOrNull(
      (it) => it.isEvent && it.photoPath != null,
    );
    final endings = strongest.where((it) => it.isSummary);
    final ended =
        endings.firstWhereOrNull(
          (it) => it.summaryKind == TunnelCurrentKind.trip,
        ) ??
        endings.firstOrNull;
    final voice = strongest.firstWhereOrNull((it) => it.checkIn?.quote != null);
    final inOrder = moments.sorted((a, b) {
      final byDate = a.at.compareTo(b.at);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
    return TunnelMonth._(
      month: month,
      count: moments.length,
      hero: hero,
      events: [
        for (final it in inOrder)
          if (it.isEvent && it != hero) it,
      ],
      ended: ended,
      voice: voice,
      others: [
        for (final it in inOrder)
          if (!it.isEvent && it != ended && it != voice) it,
      ],
      times: times,
    );
  }

  const new _({
    required this.month,
    required this.count,
    required this.hero,
    required this.events,
    required this.ended,
    required this.voice,
    required this.others,
    required this.times,
  });

  /// Its first day.
  final DateTime month;

  /// How many memories it holds.
  final int count;

  /// The strongest event with a photo, which is also the month's cover.
  final TunnelMoment? hero;

  /// The events beside the [hero].
  final List<TunnelMoment> events;

  /// What came to an end: a trip before a project.
  final TunnelMoment? ended;

  /// The owner's best words in it, as they were spoken.
  final TunnelMoment? voice;

  /// All the rest: other endings, and what was said.
  final List<TunnelMoment> others;

  /// Where the time went, the most first.
  final List<TunnelTime> times;

  int get seconds => times.fold(0, (sum, it) => sum + it.seconds);
}

/// The calendar months of the years read so far.
class TunnelMonthBook {
  /// [year] must not be narrowed, or the months hold only what is left.
  factory(TunnelYear year) {
    final moments = <DateTime, List<TunnelMoment>>{};
    for (final it in year.moments) {
      if (it.isQuiet || it.staysLight || it.isPerson) continue;
      (moments[_monthOf(it.at)] ??= []).add(it);
    }
    final categories = {for (final it in year.categories) it.id: it};
    final seconds = <DateTime, Map<TunnelCurrent?, int>>{};
    for (final MapEntry(key: day, value: times) in year.daySeconds.entries) {
      final sums = seconds[_monthOf(day)] ??= {};
      for (final MapEntry(key: id, value: time) in times.entries) {
        sums.update(categories[id], (sum) => sum + time, ifAbsent: () => time);
      }
    }
    return TunnelMonthBook._(year, {
      for (final month in {...moments.keys, ...seconds.keys})
        month: TunnelMonth(month, moments[month] ?? const [], [
          for (final MapEntry(key: category, value: time)
              in (seconds[month] ?? const {}).entries.sorted(
                (a, b) => b.value.compareTo(a.value),
              ))
            if (time > 0) (category: category, seconds: time),
        ]),
    });
  }

  const new _(this._year, this._months);

  final TunnelYear _year;
  final Map<DateTime, TunnelMonth> _months;

  static DateTime _monthOf(DateTime at) => DateTime(at.year, at.month);

  /// The month today is in.
  DateTime get latest => _monthOf(_year.dayAt(0));

  /// As far back as there is a page: the month of the first entry. Without one
  /// it is the oldest month that the tunnel holds all of.
  DateTime get earliest {
    if (_year.firstEntry case final first?) return _monthOf(first);
    final end = _year.dateAt(_year.lifeWeeks.toDouble());
    return DateTime(end.year, end.month + 1);
  }

  /// The years there are pages for, the newest first.
  List<int> get years => {
    latest.year,
    ..._year.lifeYears.where((it) => it < latest.year),
  }.toList();

  /// The months of [year] there are pages for, the newest first.
  List<DateTime> monthsOf(int year) => [
    for (var month = 12; month > 0; month--)
      if (DateTime(year, month) case final it when has(it)) it,
  ];

  /// Whether months of [year] are missing because they could not be read. The
  /// tunnel has no first entry then, and still knows the years it lived.
  bool isCut(int year) =>
      _year.firstEntry == null &&
      _year.lifeYears.isNotEmpty &&
      DateTime(year).isBefore(earliest);

  bool has(DateTime month) =>
      !month.isAfter(latest) && !month.isBefore(earliest);

  /// Whether all of [month] has been read.
  bool isRead(DateTime month) =>
      !_year.hasOlder ||
      !month.isBefore(_year.dateAt(_year.weeks.length.toDouble()));

  TunnelMonth operator [](DateTime month) =>
      _months[_monthOf(month)] ??
      TunnelMonth(_monthOf(month), const [], const []);

  /// Where [year] opens when no month is asked for: its latest with a memory.
  /// Null until enough is read to know, so that it does not change later.
  DateTime? openingOf(int year) {
    final months = monthsOf(year);
    for (final it in months) {
      if (!isRead(it)) return null;
      if (this[it].count > 0) return it;
    }
    return months.firstOrNull;
  }
}
