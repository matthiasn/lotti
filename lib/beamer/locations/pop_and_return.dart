import 'package:beamer/beamer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';

/// Pops the task or event at [path] and returns to the tab it was opened from
/// ([NavService.returnFrom]).
///
/// The system's back button and the edge swipe end here, for a page's
/// [BeamPage.onPopPage]; its own arrow can go through [NavService.beamBack].
bool Function(
  BuildContext,
  BeamerDelegate,
  RouteInformationSerializable<dynamic>,
  BeamPage,
)
popAndReturn(String path) => (context, delegate, state, page) {
  final popped = BeamPage.pathSegmentPop(context, delegate, state, page);
  if (popped) {
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(navServiceProvider).returnFrom(path);
  }
  return popped;
};
