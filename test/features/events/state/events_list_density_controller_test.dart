import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/state/events_list_density_controller.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../widget_test_utils.dart';

void main() {
  late TestGetItMocks mocks;

  setUp(() async => mocks = await setUpTestGetIt());
  tearDown(tearDownTestGetIt);

  Future<ProviderContainer> containerWith(String? stored) async {
    when(
      () => mocks.settingsDb.itemByKey(eventsListCompactSettingsKey),
    ).thenAnswer((_) async => stored);
    final container = ProviderContainer(overrides: getItServiceOverrides());
    addTearDown(container.dispose);
    container.listen(eventsListDensityControllerProvider, (_, _) {});
    await pumpEventQueue();
    return container;
  }

  test('is compact until tiles were chosen on this device', () async {
    expect(
      (await containerWith(null)).read(eventsListDensityControllerProvider),
      isTrue,
    );
    expect(
      (await containerWith('false')).read(eventsListDensityControllerProvider),
      isFalse,
    );
  });

  test('switches at once and remembers it', () async {
    final container = await containerWith(null);
    final controller = container.read(
      eventsListDensityControllerProvider.notifier,
    );
    for (final compact in [false, true]) {
      await controller.toggle();
      expect(container.read(eventsListDensityControllerProvider), compact);
      verify(
        () => mocks.settingsDb.saveSettingsItem(
          eventsListCompactSettingsKey,
          '$compact',
        ),
      ).called(1);
    }
  });
}
