import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/state/day_map_shown_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../widget_test_utils.dart';

void main() {
  late TestGetItMocks mocks;
  setUp(() async => mocks = await setUpTestGetIt());
  tearDown(tearDownTestGetIt);

  for (final (stored, isShown) in [
    (null, true),
    ('true', true),
    ('false', false),
  ]) {
    test('is $isShown for a stored $stored, and keeps the other', () async {
      when(
        () => mocks.settingsDb.itemByKey(dayMapShownSettingsKey),
      ).thenAnswer((_) async => stored);
      when(
        () => mocks.settingsDb.saveSettingsItem(any(), any()),
      ).thenAnswer((_) async => 1);
      final container = ProviderContainer(overrides: getItServiceOverrides());
      addTearDown(container.dispose);
      container.listen(dayMapShownProvider, (_, _) {});
      // A map asks for its tiles as soon as it is there.
      expect(container.read(dayMapShownProvider).value, isNull);
      expect(await container.read(dayMapShownProvider.future), isShown);

      await container.read(dayMapShownProvider.notifier).toggle();
      expect(container.read(dayMapShownProvider).value, !isShown);
      verify(
        () => mocks.settingsDb.saveSettingsItem(
          dayMapShownSettingsKey,
          '${!isShown}',
        ),
      ).called(1);
    });
  }
}
