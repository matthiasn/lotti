import 'dart:math' as math;

import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// A part of a year shorter than this has no strip of its own.
const double _shortestYear = 13;

/// How far back a life with its first entry at [first] goes from [now], in
/// weeks: a year at least, and one week more than the entry needs, so that it
/// can come up close.
int tunnelLifeWeeks(DateTime? first, DateTime now) {
  final weeks = first == null ? 0 : now.difference(first).inDays ~/ 7;
  return weeks < tunnelWeekCount ? tunnelWeekCount : weeks + 2;
}

/// Builds the tunnel from the [years] read so far, the last one first. Each is
/// built on its own and hung behind the ones after it: its scales are its own,
/// and what is there already does not move. The tunnel ends [lifeWeeks] back, and
/// [lifeYears] are those that hold something, from the [firstEntry] on. The rest
/// is as for [buildTunnelYear].
TunnelYear buildTunnelYears(
  List<TunnelSources> years, {
  int lifeWeeks = tunnelWeekCount,
  List<int> lifeYears = const [],
  DateTime? firstEntry,
  TunnelFilter? filter,
  int? alsoWeek,
  bool showQuiet = false,
  List<TunnelCheckInSource> around = const [],
}) {
  TunnelYear? built;
  for (final sources in years) {
    final from = built?.weeks.length ?? 0;
    final year = buildTunnelYear(
      sources,
      weekCount: math.min(tunnelWeekCount, lifeWeeks - from),
      filter: filter,
      alsoWeek: alsoWeek == null ? null : alsoWeek - from,
      showQuiet: showQuiet,
      after: built,
      around: around,
    );
    built = built == null ? year : _join(built, year);
  }
  final year = built!;
  return TunnelYear(
    now: year.now,
    weeks: year.weeks,
    currents: year.currents,
    moments: year.moments,
    categories: year.categories,
    daySeconds: year.daySeconds,
    litWeeks: year.litWeeks,
    goal: year.goal,
    lifeWeeks: lifeWeeks,
    lifeYears: [
      // One that could not be read has nowhere to lead to.
      for (final it in lifeYears)
        if (it >= year.dateAt(lifeWeeks.toDouble()).year) it,
    ],
    firstEntry: firstEntry,
  );
}

/// [after] with the year [before] behind it.
TunnelYear _join(TunnelYear after, TunnelYear before) {
  final from = after.weeks.length;
  final weeks = [...after.weeks, ...before.weeks];
  final sameCategories = identical(before.categories, before.currents);
  List<TunnelCurrent> joined(
    List<TunnelCurrent> newer,
    List<TunnelCurrent> older,
  ) {
    final olderById = {for (final current in older) current.id: current};
    return [
      for (final current in newer)
        _joinCurrent(current, olderById.remove(current.id), from, weeks.length),
      for (final current in olderById.values)
        _joinCurrent(null, current, from, weeks.length),
    ];
  }

  final currents = joined(after.currents, before.currents);
  return TunnelYear(
    now: after.now,
    weeks: weeks,
    currents: currents,
    moments: [...after.moments, ...before.moments],
    categories: sameCategories
        ? null
        : joined(after.categories, before.categories),
    daySeconds: {...before.daySeconds, ...after.daySeconds},
    litWeeks: after.litWeeks == null
        ? null
        : {
            ...after.litWeeks!,
            for (final week in before.litWeeks!) week + from,
          },
    goal: after.goal,
  );
}

/// One current across both years, of [weeks] in all, the older of which start at
/// [from]. A year it has no part in is empty.
TunnelCurrent _joinCurrent(
  TunnelCurrent? newer,
  TunnelCurrent? older,
  int from,
  int weeks,
) {
  final known = newer ?? older!;
  final years = from ~/ tunnelWeekCount;
  List<T> across<T>(
    List<T> Function(TunnelCurrent it) of,
    T empty,
    int from,
    int to,
  ) {
    final a = newer == null ? <T>[] : of(newer);
    final b = older == null ? <T>[] : of(older);
    if (a.isEmpty && b.isEmpty) return const [];
    return List.generate(to, (i) {
      final list = i < from ? a : b;
      final at = i < from ? i : i - from;
      return at < list.length ? list[at] : empty;
    });
  }

  return TunnelCurrent(
    id: known.id,
    name: known.name,
    kind: known.kind,
    color: known.color,
    home: known.home,
    intensity: across((it) => it.intensity, 0, from, weeks),
    weekSeconds: across((it) => it.weekSeconds, 0, from, weeks),
    start: known.start,
    end: known.end,
    contacts: [...?older?.contacts, ...?newer?.contacts],
    joins: [...?newer?.joins, ...?older?.joins],
    threadId: known.threadId,
    branch: known.branch,
    yearLight: across((it) => it.yearLight, 0, years, years + 1),
  );
}

/// Where the years of the strip and of a ride begin and end, in weeks back from
/// now: first the last 52 weeks, then the calendar years, down to the first
/// entry. A bit of a year too short to stand alone goes with its neighbour.
List<double> tunnelYearEdges(TunnelYear year) {
  final life = year.lifeWeeks.toDouble();
  final edges = <double>[0, tunnelWeekCount.toDouble()];
  if (life - edges.last < _shortestYear) return [0, life];
  for (var y = year.dateAt(edges.last).year; ; y--) {
    final start = year.weeksBack(DateTime(y));
    if (life - start < _shortestYear) break;
    if (start - edges.last >= _shortestYear) edges.add(start);
  }
  return edges..add(life);
}

/// Where the calendar year [of] begins for a traveller going back, in weeks: on
/// its last day, or at now for this one. When next to nothing of it is left in
/// the year on the strip, it is where the next one, by [edges], begins.
double tunnelYearStart(TunnelYear year, List<double> edges, int of) {
  final start = year.weeksBack(DateTime(of + 1));
  if (start <= 0) return 0;
  final index = edges.indexWhere((edge) => edge > start);
  return index > 0 &&
          index < edges.length - 1 &&
          edges[index] - start < _shortestYear
      ? tunnelJustInside(edges[index])
      : tunnelJustInside(start);
}

/// A little further back than [edge], where the day before it is in focus.
double tunnelJustInside(double edge) => edge == 0 ? 0 : edge + 0.01;
