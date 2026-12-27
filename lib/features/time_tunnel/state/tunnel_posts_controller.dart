import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/providers/local_preferences.dart';

/// Settings key of [tunnelPostsProvider].
const tunnelPostsKey = 'TIME_TUNNEL_POSTS';

const _source = 'time_tunnel_posts';

/// Whether the tunnel of this device shows the posts imported from social media. On
/// until it is turned off. It outlives the screen, like the calm way to travel.
final NotifierProvider<TunnelPostsController, bool> tunnelPostsProvider =
    NotifierProvider<TunnelPostsController, bool>(TunnelPostsController.new);

class TunnelPostsController extends Notifier<bool> {
  bool? _picked;

  @override
  bool build() {
    final stored = ref.watchInitialSetting(tunnelPostsKey, source: _source);
    return _picked ?? stored != 'false';
  }

  Future<void> toggle() {
    state = _picked = !state;
    return ref.savePreference(tunnelPostsKey, '$state', source: _source);
  }
}
