import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Plans the next time with a person.
typedef TunnelPlanner = Future<void> Function(
  BuildContext context,
  String personId,
);

/// What the near end of a year with someone leads on to. Null until the
/// composition root wires the relationships feature, and while that is off.
final Provider<TunnelPlanner?> tunnelPlannerProvider = Provider<TunnelPlanner?>(
  (ref) => null,
  name: 'tunnelPlannerProvider',
);
