import 'package:beamer/beamer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/events/ui/pages/event_detail_page.dart';
import 'package:lotti/features/events/ui/pages/event_report_page.dart';
import 'package:lotti/features/events/ui/pages/events_overview_page.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/uuid.dart';
import 'package:material_ui/material_ui.dart';

/// Beamer location for the first-class Events feature: the overview at
/// `/events`, a single event's detail at `/events/:eventId`, and an entry
/// opened from that event's timeline at `/events/:eventId/entries/:entryId`. A
/// report on the event is at `/events/:eventId/report/:reportId`, with
/// the entries its sentences rest on over it.
///
/// The entry stays inside the Events tab, stacked over its event, so back
/// returns to the event rather than switching to the Logbook. Back from the
/// event itself uncovers the overview, or returns to the tab the event was
/// opened from ([NavService.returnFromEvent]).
class EventsLocation extends BeamLocation<BeamState> {
  new(RouteInformation super.routeInformation);

  @override
  List<String> get pathPatterns => [
    '/events',
    '/events/:eventId',
    '/events/:eventId/entries/:entryId',
    '/events/:eventId/report/:reportId',
    '/events/:eventId/report/:reportId/entries/:entryId',
  ];

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    final eventId = state.pathParameters['eventId'];
    final entryId = state.pathParameters['entryId'];
    final reportId = state.pathParameters['reportId'];
    final under = isUuid(eventId) && isUuid(reportId)
        ? eventReportRoute(eventId!, reportId!)
        : '/events/$eventId';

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
          // Every way of leaving the page ends here: its arrow, the system's
          // back button and the edge swipe.
          onPopPage: (context, delegate, state, page) {
            final popped = BeamPage.pathSegmentPop(
              context,
              delegate,
              state,
              page,
            );
            if (popped) {
              ProviderScope.containerOf(
                context,
                listen: false,
              ).read(navServiceProvider).returnFromEvent(eventId);
            }
            return popped;
          },
        ),
        if (isUuid(reportId))
          BeamPage(
            key: ValueKey('events-$eventId-report-$reportId'),
            popToNamed: '/events/$eventId',
            child: EventReportPage(eventId: eventId, documentId: reportId!),
          ),
        if (isUuid(entryId))
          BeamPage(
            key: ValueKey('events-$eventId-entry-$entryId'),
            popToNamed: under,
            child: EntryDetailsPage(
              itemId: entryId!,
              linkedFromId: eventId,
            ),
          ),
      ],
    ];
  }
}
