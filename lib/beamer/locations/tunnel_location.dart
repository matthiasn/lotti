import 'package:beamer/beamer.dart';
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
import 'package:lotti/utils/uuid.dart';
import 'package:material_ui/material_ui.dart';

/// The time tunnel's tab, and over it whatever was opened from the scene:
/// `/tunnel` followed by the route the original has in its own tab.
///
/// The original stays inside this tab, so back returns to the same spot in the
/// year.
class TunnelLocation extends BeamLocation<BeamState> {
  new(RouteInformation super.routeInformation);

  @override
  List<String> get pathPatterns => [tunnelRootPath, '$tunnelRootPath/*'];

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    final uri = state.uri;
    final scene = uri.replace(path: tunnelRootPath).toString();
    final original = _original(
      uri.path,
      uri.pathSegments.skip(1).toList(),
      () => beamToNamed(scene),
    );
    return [
      BeamPage(
        key: const ValueKey('tunnel'),
        child: TunnelTab(view: tunnelViewOf(uri)),
      ),
      if (original != null)
        BeamPage(
          key: ValueKey(uri.path),
          popToNamed: scene,
          child: original,
        ),
    ];
  }

  static Widget? _original(
    String path,
    List<String> route,
    VoidCallback onBack,
  ) => switch (route) {
    ['events', final id] when isUuid(id) => EventDetailPage(eventId: id),
    ['events', final id, 'report', final reportId]
        when isUuid(id) && isUuid(reportId) =>
      EventReportPage(eventId: id, documentId: reportId, route: path),
    ['projects', final id] when isUuid(id) => ProjectDetailsPage(
      projectId: id,
    ),
    ['people', final id] when isUuid(id) => RelationshipDetailsPage(
      relationshipId: id,
      onBack: onBack,
    ),
    ['people', final id, 'check-ins', final checkInId]
        when isUuid(id) && isUuid(checkInId) =>
      CheckInDetailPage(
        relationshipId: id,
        checkInId: checkInId,
        onBack: onBack,
      ),
    ['tasks', final id] when isUuid(id) => TaskDetailsPage(taskId: id),
    ['journal', final id] ||
    ['events', _, 'entries', final id] ||
    [
      'goals',
      'details',
      _,
      'entries',
      final id,
    ] when isUuid(id) => EntryDetailsPage(itemId: id, route: path),
    _ => null,
  };
}
