import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';

/// What [filter] leaves of [sources]: all of it without one. For a month that
/// is all too, as only its moments are picked, once they are built. What there is
/// [around] an event takes the place of the check-ins while it is narrowed to that.
({
  Set<TunnelEventSource> events,
  List<TunnelProjectSource> projects,
  List<TunnelPersonSource> people,
  List<TunnelCategorySource> categories,
  List<TunnelCheckInSource> checkIns,
})
tunnelMatching(
  TunnelSources sources,
  List<TunnelEventSource> events,
  Map<String, String> eventProject,
  TunnelFilter? filter, [
  List<TunnelCheckInSource> around = const [],
]) {
  if (filter == null || filter.kind == TunnelFilterKind.month) {
    return (
      events: events.toSet(),
      projects: sources.projects,
      people: sources.people,
      categories: sources.categories,
      checkIns: sources.checkIns,
    );
  }
  final id = filter.id;
  final categoryOf = {for (final p in sources.projects) p.id: p.categoryId};
  final kept = {
    for (final event in events)
      if (switch (filter.kind) {
        TunnelFilterKind.person => event.personIds.contains(id),
        TunnelFilterKind.project => eventProject[event.id] == id,
        TunnelFilterKind.category =>
          event.categoryId == id || categoryOf[eventProject[event.id]] == id,
        TunnelFilterKind.event => event.id == id,
        TunnelFilterKind.month => true,
      })
        event,
  };
  final hosts = {for (final event in kept) eventProject[event.id]};
  final projects = [
    for (final project in sources.projects)
      if (switch (filter.kind) {
        TunnelFilterKind.person => hosts.contains(project.id),
        // Around an event is only its own: the rest of its project stays away.
        TunnelFilterKind.event => false,
        TunnelFilterKind.project => project.id == id,
        TunnelFilterKind.category => project.categoryId == id,
        TunnelFilterKind.month => true,
      })
        project,
  ];
  // A stream keeps the thread it branches off, and with it its place.
  final threads = {for (final project in projects) project.categoryId};
  final isPerson = filter.kind == TunnelFilterKind.person;
  final companions = {for (final event in kept) ...event.personIds};
  return (
    events: kept,
    projects: projects,
    people: [
      for (final person in sources.people)
        if (isPerson && person.id == id)
          person
        // Who took part in something is lit where they did.
        else if (!isPerson && companions.contains(person.id))
          TunnelPersonSource(
            id: person.id,
            name: person.name,
            color: person.color,
          ),
    ],
    categories: [
      for (final category in sources.categories)
        if (category.id == id || threads.contains(category.id)) category,
    ],
    checkIns: filter.kind == TunnelFilterKind.event
        ? around
        : [
            for (final checkIn in sources.checkIns)
              if (switch (filter.kind) {
                TunnelFilterKind.person => checkIn.personId == id,
                TunnelFilterKind.category => checkIn.categoryId == id,
                _ => false,
              })
                checkIn,
          ],
  );
}
