import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
    container.listen(tunnelPostsProvider, (_, _) {});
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
}
