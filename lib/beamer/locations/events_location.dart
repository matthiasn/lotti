import 'package:beamer/beamer.dart';
import 'package:lotti/features/events/ui/pages/chapter_page.dart';
import 'package:lotti/features/events/ui/pages/event_detail_page.dart';
import 'package:lotti/features/events/ui/pages/events_overview_page.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/utils/uuid.dart';
import 'package:material_ui/material_ui.dart';

/// Beamer location for the first-class Events feature: the overview at
/// `/events`, a single event's detail at `/events/:eventId`, and an entry
/// opened from that event's timeline at `/events/:eventId/entries/:entryId`. A
/// chapter about the event is at `/events/:eventId/chapters/:chapterId`, with
/// the entries its sentences rest on over it.
///
/// The entry stays inside the Events tab, stacked over its event, so back
/// returns to the event rather than switching to the Logbook.
class EventsLocation extends BeamLocation<BeamState> {
  new(RouteInformation super.routeInformation);

  @override
  List<String> get pathPatterns => [
    '/events',
    '/events/:eventId',
    '/events/:eventId/entries/:entryId',
    '/events/:eventId/chapters/:chapterId',
    '/events/:eventId/chapters/:chapterId/entries/:entryId',
  ];

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    final eventId = state.pathParameters['eventId'];
    final entryId = state.pathParameters['entryId'];
    final chapterId = state.pathParameters['chapterId'];
    final under = isUuid(eventId) && isUuid(chapterId)
        ? chapterRoute(eventId!, chapterId!)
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
        ),
        if (isUuid(chapterId))
          BeamPage(
            key: ValueKey('events-$eventId-chapter-$chapterId'),
            popToNamed: '/events/$eventId',
            child: ChapterPage(eventId: eventId, documentId: chapterId!),
          ),
        if (isUuid(entryId))
          BeamPage(
            key: ValueKey('events-$eventId-entry-$entryId'),
            popToNamed: under,
            child: EntryDetailsPage(
              itemId: entryId!,
              linkedFromId: eventId,
              route: '$under/entries/$entryId',
            ),
          ),
      ],
    ];
  }
}
