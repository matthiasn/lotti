import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/providers/local_preferences.dart';

/// Settings key of [tunnelCalmProvider].
const tunnelCalmKey = 'TIME_TUNNEL_CALM';

const _source = 'time_tunnel_calm';

/// Whether this device travels the tunnel the calm way. Off until picked. It
/// outlives the screen, so a pick still being saved holds on the next visit.
final NotifierProvider<TunnelCalmController, bool> tunnelCalmProvider =
    NotifierProvider<TunnelCalmController, bool>(TunnelCalmController.new);

class TunnelCalmController extends Notifier<bool> {
  bool? _picked;

  @override
  bool build() {
    final stored = ref.watchInitialSetting(tunnelCalmKey, source: _source);
    return _picked ?? stored == 'true';
  }

  Future<void> toggle() {
    state = _picked = !state;
    return ref.savePreference(tunnelCalmKey, '$state', source: _source);
  }
}
