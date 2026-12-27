import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/providers/local_preferences.dart';

const _source = 'time_tunnel_posts';

/// Whether the tunnel of this device shows the posts imported from social media. On
/// until it is turned off. It outlives the screen, like the calm way to travel.
final NotifierProvider<TunnelPostsController, bool> tunnelPostsProvider =
    NotifierProvider<TunnelPostsController, bool>(
      () => TunnelPostsController('TIME_TUNNEL_POSTS', byDefault: true),
    );

/// Whether of those only the ones with a photo or a video show, which leaves out
/// birthday wishes and the like. Off until it is turned on.
final NotifierProvider<TunnelPostsController, bool>
tunnelPicturedPostsProvider = NotifierProvider<TunnelPostsController, bool>(
  () => TunnelPostsController('TIME_TUNNEL_PICTURED_POSTS', byDefault: false),
);

/// Which posts both choices come to.
final Provider<TunnelPosts> tunnelShownPostsProvider = Provider<TunnelPosts>(
  (ref) => !ref.watch(tunnelPostsProvider)
      ? TunnelPosts.none
      : ref.watch(tunnelPicturedPostsProvider)
      ? TunnelPosts.pictured
      : TunnelPosts.all,
);

class TunnelPostsController extends Notifier<bool> {
  new(this._key, {required this._byDefault});

  final String _key;
  final bool _byDefault;
  bool? _picked;

  @override
  bool build() {
    final stored = ref.watchInitialSetting(_key, source: _source);
    return _picked ?? (stored == null ? _byDefault : stored == 'true');
  }

  Future<void> toggle() {
    state = _picked = !state;
    return ref.savePreference(_key, '$state', source: _source);
  }
}
