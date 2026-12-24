import 'package:flutter/foundation.dart';

/// What the time tunnel can be narrowed to. A story is that of one event: the way
/// to it, the event, and what was said and written about it since.
enum TunnelFilterKind { person, project, category, story }

/// Narrows the time tunnel to one person, one project or trip, one category, or
/// the story of one event.
@immutable
class TunnelFilter {
  const new(this.kind, this.id);

  final TunnelFilterKind kind;
  final String id;

  @override
  bool operator ==(Object other) =>
      other is TunnelFilter && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);
}

/// What the time tunnel shows: all of the year or what `filter` leaves of it,
/// and where it starts, at the end of `month` if there is one.
typedef TunnelView = ({TunnelFilter? filter, DateTime? month});

/// All of the year, from now.
const TunnelView tunnelWholeYear = (filter: null, month: null);

/// The root of the time tunnel's tab.
const String tunnelRootPath = '/tunnel';

const _monthParam = 'month';
final _month = RegExp(r'^(\d{4})-(0[1-9]|1[0-2])$');

/// The way into the time tunnel narrowed by [filter].
String tunnelFilterPath(TunnelFilter filter) => Uri(
  path: tunnelRootPath,
  queryParameters: {filter.kind.name: filter.id},
).toString();

/// [month] as year and month, `2026-11`.
String tunnelMonthKey(DateTime month) =>
    '${month.year.toString().padLeft(4, '0')}-'
    '${month.month.toString().padLeft(2, '0')}';

/// The way into the time tunnel at the end of [month].
String tunnelMonthPath(DateTime month) => Uri(
  path: tunnelRootPath,
  queryParameters: {_monthParam: tunnelMonthKey(month)},
).toString();

/// What the route [uri] of the time tunnel asks for.
TunnelView tunnelViewOf(Uri uri) {
  final asked = uri.queryParameters;
  TunnelFilter? filter;
  for (final kind in TunnelFilterKind.values) {
    final id = asked[kind.name];
    if (id != null && id.isNotEmpty) filter ??= TunnelFilter(kind, id);
  }
  final month = _month.firstMatch(asked[_monthParam] ?? '');
  return (
    filter: filter,
    month: month == null
        ? null
        : DateTime(int.parse(month[1]!), int.parse(month[2]!)),
  );
}
