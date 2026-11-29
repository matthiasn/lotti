import 'package:beamer/beamer.dart';
import 'package:lotti/features/events/ui/pages/event_detail_page.dart';
import 'package:lotti/features/events/ui/pages/events_overview_page.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/utils/uuid.dart';
import 'package:material_ui/material_ui.dart';

/// Beamer location for the first-class Events feature: the overview at
/// `/events`, a single event's detail at `/events/:eventId`, and an entry
/// opened from that event's timeline at `/events/:eventId/entries/:entryId`.
///
/// The entry stays inside the Events tab, stacked over its event, so back
/// returns to the event rather than switching to the Logbook.
class EventsLocation extends BeamLocation<BeamState> {
  EventsLocation(RouteInformation super.routeInformation);

  @override
  List<String> get pathPatterns => [
    '/events',
    '/events/:eventId',
    '/events/:eventId/entries/:entryId',
  ];

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    final eventId = state.pathParameters['eventId'];
    final entryId = state.pathParameters['entryId'];

    return [
      const BeamPage(
        key: ValueKey('events'),
        title: 'Events',
        child: EventsOverviewPage(),
      ),
      if (isUuid(eventId)) ...[
        BeamPage(
          key: ValueKey('events-$eventId'),
          child: EventDetailPage(eventId: eventId!),
        ),
        if (isUuid(entryId))
          BeamPage(
            key: ValueKey('events-$eventId-entry-$entryId'),
            popToNamed: '/events/$eventId',
            child: EntryDetailsPage(
              itemId: entryId!,
              linkedFromId: eventId,
              route: '/events/$eventId/entries/$entryId',
            ),
          ),
      ],
    ];
  }
}
