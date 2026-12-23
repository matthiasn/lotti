import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/providers/local_preferences.dart';

/// Settings key of [tunnelGoalProvider].
const tunnelGoalKey = 'TIME_TUNNEL_GOAL';

const _source = 'time_tunnel_goal';

/// The goal that lights the tunnel on this device. Null for the steps, which
/// it starts with. It outlives the screen, like the calm way to travel.
final NotifierProvider<TunnelGoalController, String?> tunnelGoalProvider =
    NotifierProvider<TunnelGoalController, String?>(TunnelGoalController.new);

class TunnelGoalController extends Notifier<String?> {
  String? _picked;

  @override
  String? build() {
    final stored = ref.watchInitialSetting(tunnelGoalKey, source: _source);
    final id = _picked ?? stored ?? '';
    return id.isEmpty ? null : id;
  }

  /// Picks the goal [id], or the steps.
  Future<void> pick(String? id) {
    _picked = id ?? '';
    state = id;
    return ref.savePreference(tunnelGoalKey, id ?? '', source: _source);
  }
}
