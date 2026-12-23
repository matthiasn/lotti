import 'package:flutter/foundation.dart';

/// What the time tunnel can be narrowed to.
enum TunnelFilterKind { person, project, category }

/// Narrows the time tunnel to one person, one project or trip, or one
/// category.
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

/// The root of the time tunnel's tab.
const String tunnelRootPath = '/tunnel';

const _eventParam = 'event';

/// The way into the time tunnel narrowed by [filter].
String tunnelFilterPath(TunnelFilter filter) => Uri(
  path: tunnelRootPath,
  queryParameters: {filter.kind.name: filter.id},
).toString();

/// The way into the time tunnel at the event [eventId].
String tunnelEventPath(String eventId) => Uri(
  path: tunnelRootPath,
  queryParameters: {_eventParam: eventId},
).toString();

/// What the route [uri] of the time tunnel asks for.
({TunnelFilter? filter, String? eventId}) tunnelViewOf(Uri uri) {
  final asked = uri.queryParameters;
  TunnelFilter? filter;
  for (final kind in TunnelFilterKind.values) {
    final id = asked[kind.name];
    if (id != null && id.isNotEmpty) filter ??= TunnelFilter(kind, id);
  }
  return (filter: filter, eventId: asked[_eventParam]);
}
