import 'package:beamer/beamer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/locations/events_location.dart';
import 'package:lotti/features/events/ui/pages/event_detail_page.dart';
import 'package:lotti/features/events/ui/pages/event_report_page.dart';
import 'package:lotti/features/events/ui/pages/events_overview_page.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockBuildContext extends Mock implements BuildContext;

void main() {
  group('EventsLocation', () {
    late _MockBuildContext context;

    setUp(() => context = _MockBuildContext());

    List<BeamPage> pagesFor(String path) {
      final location = EventsLocation(
        RouteInformation(uri: Uri.parse(path)),
      );
      return location.buildPages(context, location.state);
    }

    test('exposes the events path patterns', () {
      final location = EventsLocation(
        RouteInformation(uri: Uri.parse('/events')),
      );
      expect(location.pathPatterns, [
        '/events',
        '/events/:eventId',
        '/events/:eventId/entries/:entryId',
        '/events/:eventId/report/:reportId',
        '/events/:eventId/report/:reportId/entries/:entryId',
      ]);
    });

    test('builds a single overview page for /events', () {
      final pages = pagesFor('/events');
      expect(pages, hasLength(1));
      expect(pages.single.child, isA<EventsOverviewPage>());
      expect(pages.single.key, const ValueKey('events'));
    });

    test('pushes a detail page on top when the id is a uuid', () {
      const id = '11111111-1111-4111-8111-111111111111';
      final pages = pagesFor('/events/$id');

      expect(pages, hasLength(2));
      expect(pages[0].child, isA<EventsOverviewPage>());
      final detail = pages[1].child;
      expect(detail, isA<EventDetailPage>());
      expect((detail as EventDetailPage).eventId, id);
      expect(pages[1].key, const ValueKey('events-$id'));
    });

    test('stacks an entry opened from the event over the event, so back '
        'returns to the event', () {
      const eventId = '11111111-1111-4111-8111-111111111111';
      const entryId = '22222222-2222-4222-8222-222222222222';
      final pages = pagesFor('/events/$eventId/entries/$entryId');

      expect(pages, hasLength(3));
      expect(pages[1].child, isA<EventDetailPage>());
      final entry = pages[2].child as EntryDetailsPage;
      expect(entry.itemId, entryId);
      expect(entry.linkedFromId, eventId);
      expect(entry.route, '/events/$eventId/entries/$entryId');
      expect(pages[2].popToNamed, '/events/$eventId');
    });

    test('stacks a report over its event, and an entry a sentence rests on '
        'over the report', () {
      const eventId = '11111111-1111-4111-8111-111111111111';
      const eventReportId = '33333333-3333-4333-8333-333333333333';
      const entryId = '22222222-2222-4222-8222-222222222222';
      const route = '/events/$eventId/report/$eventReportId';

      final pages = pagesFor(route);
      expect(pages, hasLength(3));
      final report = pages.last.child as EventReportPage;
      expect((report.eventId, report.documentId), (eventId, eventReportId));
      expect(pages.last.popToNamed, '/events/$eventId');

      final deeper = pagesFor('$route/entries/$entryId');
      expect(deeper, hasLength(4));
      final entry = deeper.last.child as EntryDetailsPage;
      expect((entry.itemId, entry.linkedFromId), (entryId, eventId));
      expect(entry.route, '$route/entries/$entryId');
      expect(deeper.last.popToNamed, route);
    });

    test('ignores a non-uuid entry id (event page on top)', () {
      const eventId = '11111111-1111-4111-8111-111111111111';
      final pages = pagesFor('/events/$eventId/entries/nope');
      expect(pages, hasLength(2));
      expect(pages.last.child, isA<EventDetailPage>());
    });

    test('ignores a non-uuid event id (overview only)', () {
      final pages = pagesFor('/events/not-a-uuid');
      expect(pages, hasLength(1));
      expect(pages.single.child, isA<EventsOverviewPage>());
    });
  });
}
