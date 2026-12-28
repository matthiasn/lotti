import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/state/day_map_precise_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../widget_test_utils.dart';

void main() {
  late TestGetItMocks mocks;
  setUp(() async => mocks = await setUpTestGetIt());
  tearDown(tearDownTestGetIt);

  for (final (stored, isOn) in [
    (null, true),
    ('true', true),
    ('false', false),
  ]) {
    test('is $isOn for a stored $stored, and keeps the other', () async {
      when(
        () => mocks.settingsDb.itemByKey(dayMapPreciseSettingsKey),
      ).thenAnswer((_) async => stored);
      when(
        () => mocks.settingsDb.saveSettingsItem(any(), any()),
      ).thenAnswer((_) async => 1);
      final container = ProviderContainer(overrides: getItServiceOverrides());
      addTearDown(container.dispose);
      container.listen(dayMapPreciseProvider, (_, _) {});
      await pumpEventQueue();
      expect(container.read(dayMapPreciseProvider), isOn);

      await container.read(dayMapPreciseProvider.notifier).toggle();
      expect(container.read(dayMapPreciseProvider), !isOn);
      verify(
        () => mocks.settingsDb.saveSettingsItem(
          dayMapPreciseSettingsKey,
          '${!isOn}',
        ),
      ).called(1);
    });
  }
}
