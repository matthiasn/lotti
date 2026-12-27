import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_tick_controller.dart';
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
    container.listen(tunnelTickProvider, (_, _) {});
    await pumpEventQueue();
    return container;
  }

  test('is on until it is turned off, which outlives a restart', () async {
    final first = await start();
    expect(first.read(tunnelTickProvider), isTrue);
    await first.read(tunnelTickProvider.notifier).toggle();
    expect(first.read(tunnelTickProvider), isFalse);
    expect(stored, {'TIME_TUNNEL_TICK': 'false'});

    final second = await start();
    expect(second.read(tunnelTickProvider), isFalse);
    await second.read(tunnelTickProvider.notifier).toggle();
    expect((await start()).read(tunnelTickProvider), isTrue);
  });

  test(
    'a choice still being saved holds when the tunnel is opened again',
    () async {
      // Regression: the choice went with the screen, and the next visit read
      // the value from before the save.
      final saving = Completer<int>();
      when(
        () => settings.saveSettingsItem(any(), any()),
      ).thenAnswer((_) => saving.future);
      final container = ProviderContainer(
        overrides: [
          settingsDbProvider.overrideWithValue(settings),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        ],
      );
      addTearDown(container.dispose);
      final visit = container.listen(tunnelTickProvider, (_, _) {});
      await pumpEventQueue();
      final saved = container.read(tunnelTickProvider.notifier).toggle();
      visit.close();
      await pumpEventQueue();
      container.listen(tunnelTickProvider, (_, _) {});
      await pumpEventQueue();
      expect(container.read(tunnelTickProvider), isFalse);
      saving.complete(1);
      await saved;
    },
  );
}
