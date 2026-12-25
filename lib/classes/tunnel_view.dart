import 'package:flutter/foundation.dart';

/// What the time tunnel can be narrowed to. For an event it is everything around
/// it: the way there, the event, and what was said and written about it since.
/// For a month the id is its key, see [tunnelMonthKey].
enum TunnelFilterKind { person, project, category, event, month }

/// Narrows the time tunnel to one person, one project or trip, one category, one
/// event, or one month.
@immutable
class TunnelFilter {
  const new(this.kind, this.id);

  new month(DateTime month)
    : this(TunnelFilterKind.month, tunnelMonthKey(month));

  final TunnelFilterKind kind;
  final String id;

  /// The month it narrows to. Null for the other kinds.
  DateTime? get asMonth => kind == TunnelFilterKind.month ? _monthOf(id) : null;

  @override
  bool operator ==(Object other) =>
      other is TunnelFilter && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);
}

/// The pages beside the tunnel: all months of a year, or one of them.
typedef TunnelMonths = ({int year, int? month});

/// What the tab of the time tunnel shows: all of the years or what `filter`
/// leaves of them, or the pages of its `months` in place of that.
typedef TunnelView = ({TunnelFilter? filter, TunnelMonths? months});

/// All of the years, from now.
const TunnelView tunnelWholeYear = (filter: null, months: null);

/// The root of the time tunnel's tab.
const String tunnelRootPath = '/tunnel';

const _monthsParam = 'months';
final _month = RegExp(r'^(\d{4})-(0[1-9]|1[0-2])$');
final _year = RegExp(r'^\d{4}$');

DateTime? _monthOf(String key) => switch (_month.firstMatch(key)) {
  null => null,
  final match => DateTime(int.parse(match[1]!), int.parse(match[2]!)),
};

/// The way into the time tunnel narrowed by [filter].
String tunnelFilterPath(TunnelFilter filter) => Uri(
  path: tunnelRootPath,
  queryParameters: {filter.kind.name: filter.id},
).toString();

String _yearKey(int year) => year.toString().padLeft(4, '0');

/// [month] as year and month, `2026-11`.
String tunnelMonthKey(DateTime month) =>
    '${_yearKey(month.year)}-${month.month.toString().padLeft(2, '0')}';

/// The way to the page of a month, or of all months of a year.
String tunnelMonthsPath(TunnelMonths months) => Uri(
  path: tunnelRootPath,
  queryParameters: {
    _monthsParam: switch (months) {
      (:final year, month: null) => _yearKey(year),
      (:final year, month: final month?) => tunnelMonthKey(
        DateTime(year, month),
      ),
    },
  },
).toString();

/// What the route [uri] of the time tunnel asks for.
TunnelView tunnelViewOf(Uri uri) {
  final asked = uri.queryParameters;
  TunnelFilter? filter;
  for (final kind in TunnelFilterKind.values) {
    final id = asked[kind.name];
    if (id == null || id.isEmpty) continue;
    if (kind == TunnelFilterKind.month && _monthOf(id) == null) continue;
    filter ??= TunnelFilter(kind, id);
  }
  final months = asked[_monthsParam] ?? '';
  final month = _monthOf(months);
  return (
    filter: filter,
    months: month != null
        ? (year: month.year, month: month.month)
        : _year.hasMatch(months)
        ? (year: int.parse(months), month: null)
        : null,
  );
}

const _notesPrefix = 'tunnel-month-';

/// What the notes on [month] are linked from. Nothing is stored under it: like
/// the recordings of a day, they are ordinary entries that hang on an id every
/// device derives alike.
String tunnelMonthNotesId(DateTime month) =>
    '$_notesPrefix${tunnelMonthKey(month)}';

/// Whether [id] is what the notes on a month are linked from.
bool isTunnelMonthNotesId(String id) => id.startsWith(_notesPrefix);
