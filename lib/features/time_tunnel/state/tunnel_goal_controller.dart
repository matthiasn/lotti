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

  /// Picks the goal [id], or the steps. The same one again is told too: its
  /// light may have failed to be read.
  Future<void> pick(String? id) {
    _picked = id ?? '';
    final isSame = state == id;
    state = id;
    if (isSame) ref.notifyListeners();
    return ref.savePreference(tunnelGoalKey, id ?? '', source: _source);
  }
}
