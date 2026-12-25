import 'package:beamer/beamer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/locations/tunnel_location.dart';
import 'package:lotti/beamer/tunnel_tab.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/events/ui/pages/event_detail_page.dart';
import 'package:lotti/features/events/ui/pages/event_report_page.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/features/projects/ui/pages/project_details_page.dart';
import 'package:lotti/features/relationships/ui/pages/check_in_detail_page.dart';
import 'package:lotti/features/relationships/ui/pages/relationship_details_page.dart';
import 'package:lotti/features/tasks/ui/pages/task_details_page.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockBuildContext extends Mock implements BuildContext;

const _id = '11111111-1111-4111-8111-111111111111';
const _other = '22222222-2222-4222-8222-222222222222';

void main() {
  List<BeamPage> pagesFor(String path) {
    final location = TunnelLocation(RouteInformation(uri: Uri.parse(path)));
    return location.buildPages(_MockBuildContext(), location.state);
  }

  test('the tab shows the year as its route asks for', () {
    final page = pagesFor('/tunnel?person=$_id').single;
    expect(page.key, const ValueKey('tunnel'));
    expect((page.child as TunnelTab).view, (
      filter: const TunnelFilter(TunnelFilterKind.person, _id),
      months: null,
    ));
  });

  test('an original lies over the scene, which back returns to', () {
    final went = <String>[];
    beamToNamedOverride = went.add;
    addTearDown(() => beamToNamedOverride = null);
    void back(VoidCallback? onBack) {
      onBack!();
      expect(went.removeLast(), '/tunnel?person=$_id');
    }

    for (final (route, matcher) in <(String, void Function(Widget))>[
      (
        'events/$_other',
        (page) => expect((page as EventDetailPage).eventId, _other),
      ),
      (
        'events/$_id/report/$_other',
        (page) {
          expect((page as EventReportPage).eventId, _id);
          expect(page.documentId, _other);
          expect(page.route, '/tunnel/events/$_id/report/$_other');
        },
      ),
      (
        'events/$_id/entries/$_other',
        (page) {
          expect((page as EntryDetailsPage).itemId, _other);
          expect(page.route, '/tunnel/events/$_id/entries/$_other');
        },
      ),
      (
        'projects/$_other',
        (page) => expect((page as ProjectDetailsPage).projectId, _other),
      ),
      (
        'people/$_other',
        (page) {
          expect((page as RelationshipDetailsPage).relationshipId, _other);
          back(page.onBack);
        },
      ),
      (
        'people/$_id/check-ins/$_other',
        (page) {
          expect((page as CheckInDetailPage).relationshipId, _id);
          expect(page.checkInId, _other);
          back(page.onBack);
        },
      ),
      (
        'tasks/$_other',
        (page) => expect((page as TaskDetailsPage).taskId, _other),
      ),
      (
        'journal/$_other',
        (page) => expect((page as EntryDetailsPage).itemId, _other),
      ),
      (
        'goals/details/coach/entries/$_other',
        (page) {
          expect((page as EntryDetailsPage).itemId, _other);
          expect(page.route, '/tunnel/goals/details/coach/entries/$_other');
        },
      ),
    ]) {
      final pages = pagesFor('/tunnel/$route?person=$_id');
      expect(pages, hasLength(2), reason: route);
      expect((pages.first.child as TunnelTab).view.filter?.id, _id);
      expect(pages.last.popToNamed, '/tunnel?person=$_id');
      matcher(pages.last.child);
    }
  });

  test('a route to nothing shows the scene', () {
    for (final route in [
      '/tunnel/events/nope',
      '/tunnel/people/$_id/check-ins/nope',
      '/tunnel/settings',
    ]) {
      expect(pagesFor(route), hasLength(1), reason: route);
    }
  });
}
