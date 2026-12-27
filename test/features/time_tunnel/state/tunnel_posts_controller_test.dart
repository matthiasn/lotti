import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_posts_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  late MockSettingsDb settings;
  late Map<String, String> stored;

  setUp(() {
    settings = MockSettingsDb();
    stored = {};
    when(() => settings.itemByKey(any())).thenAnswer(
      (call) async => stored[call.positionalArguments.first],
    );
    when(() => settings.saveSettingsItem(any(), any())).thenAnswer((
      call,
    ) async {
      stored['${call.positionalArguments.first}'] =
          '${call.positionalArguments.last}';
      return 1;
    });
  });

  /// The app as it is started, over what the device has kept.
  Future<ProviderContainer> start() async {
    final container = ProviderContainer(
      overrides: [
        settingsDbProvider.overrideWithValue(settings),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(tunnelShownPostsProvider, (_, _) {})
      ..listen(tunnelPicturedPostsProvider, (_, _) {});
    await pumpEventQueue();
    return container;
  }

  test('is on until it is turned off, which outlives a restart', () async {
    final first = await start();
    expect(first.read(tunnelPostsProvider), isTrue);
    await first.read(tunnelPostsProvider.notifier).toggle();
    expect(first.read(tunnelPostsProvider), isFalse);
    expect(stored, {'TIME_TUNNEL_POSTS': 'false'});

    final second = await start();
    expect(second.read(tunnelPostsProvider), isFalse);
    await second.read(tunnelPostsProvider.notifier).toggle();
    expect((await start()).read(tunnelPostsProvider), isTrue);
  });

  test('both choices come to what is shown, and outlive a restart', () async {
    final first = await start();
    expect(first.read(tunnelShownPostsProvider), TunnelPosts.all);
    await first.read(tunnelPicturedPostsProvider.notifier).toggle();
    expect(first.read(tunnelShownPostsProvider), TunnelPosts.pictured);
    expect(stored, {'TIME_TUNNEL_PICTURED_POSTS': 'true'});

    final second = await start();
    expect(second.read(tunnelShownPostsProvider), TunnelPosts.pictured);
    await second.read(tunnelPostsProvider.notifier).toggle();
    expect(second.read(tunnelShownPostsProvider), TunnelPosts.none);
  });
}
