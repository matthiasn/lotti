import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_calm_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  late MockSettingsDb settings;

  setUp(() {
    settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
  });

  ProviderContainer open() {
    final container = ProviderContainer(
      overrides: [
        settingsDbProvider.overrideWithValue(settings),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(tunnelCalmProvider, (_, _) {});
    return container;
  }

  test('is off until picked, and the pick is kept on this device', () async {
    final container = open();
    await pumpEventQueue();
    expect(container.read(tunnelCalmProvider), isFalse);

    await container.read(tunnelCalmProvider.notifier).toggle();
    expect(container.read(tunnelCalmProvider), isTrue);
    verify(() => settings.saveSettingsItem(tunnelCalmKey, 'true')).called(1);

    await container.read(tunnelCalmProvider.notifier).toggle();
    expect(container.read(tunnelCalmProvider), isFalse);
    verify(() => settings.saveSettingsItem(tunnelCalmKey, 'false')).called(1);
  });

  test('starts the way it was left', () async {
    when(
      () => settings.itemByKey(tunnelCalmKey),
    ).thenAnswer((_) async => 'true');
    final container = open();
    await pumpEventQueue();
    expect(container.read(tunnelCalmProvider), isTrue);
  });
}
