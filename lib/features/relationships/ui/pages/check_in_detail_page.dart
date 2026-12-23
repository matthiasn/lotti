import 'package:lotti/features/relationships/ui/widgets/check_in_detail_view.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';

/// The phone route for one check-in (`/people/<id>/check-ins/<checkInId>`):
/// [CheckInDetailView] on its own page, leading back to the person. On
/// desktop the same view fills the People detail pane instead.
class CheckInDetailPage extends StatelessWidget {
  const new({
    required this.relationshipId,
    required this.checkInId,
    this.onBack,
    super.key,
  });

  final String relationshipId;
  final String checkInId;

  /// Where back leads when the page was not opened from the person.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CheckInDetailView(
          relationshipId: relationshipId,
          checkInId: checkInId,
          onBack: onBack ?? () => beamToNamed('/people/$relationshipId'),
        ),
      ),
    );
  }
}
