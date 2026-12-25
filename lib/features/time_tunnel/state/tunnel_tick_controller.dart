import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/providers/local_preferences.dart';

/// Settings key of [tunnelTickProvider].
const tunnelTickKey = 'TIME_TUNNEL_TICK';

const _source = 'time_tunnel_tick';

/// Whether this device gives a light tick for each memory that is passed. On
/// until it is turned off. It outlives the screen, like the calm way to travel.
final NotifierProvider<TunnelTickController, bool> tunnelTickProvider =
    NotifierProvider<TunnelTickController, bool>(TunnelTickController.new);

class TunnelTickController extends Notifier<bool> {
  bool? _picked;

  @override
  bool build() {
    final stored = ref.watchInitialSetting(tunnelTickKey, source: _source);
    return _picked ?? stored != 'false';
  }

  Future<void> toggle() {
    state = _picked = !state;
    return ref.savePreference(tunnelTickKey, '$state', source: _source);
  }
}
