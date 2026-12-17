import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/state/goal_today_session_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  late MockSettingsDb settings;

  setUp(() => settings = MockSettingsDb());

  ProviderContainer container() {
    final container = ProviderContainer(
      overrides: [settingsDbProvider.overrideWithValue(settings)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('reads the day the session was last gone through', () async {
    when(
      () => settings.itemByKey(goalTodaySessionDaySettingsKey),
    ).thenAnswer((_) async => '2027-01-06');

    expect(
      await container().read(goalTodaySessionDayProvider.future),
      '2027-01-06',
    );
  });

  test('a day that cannot be read counts as never gone through', () async {
    when(
      () => settings.itemByKey(any()),
    ).thenThrow(StateError('database closed'));

    expect(await container().read(goalTodaySessionDayProvider.future), isNull);
  });

  test('markGone shows the day at once and stores it', () async {
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
    final providers = container();
    await providers.read(goalTodaySessionDayProvider.future);

    final stored = providers
        .read(goalTodaySessionDayProvider.notifier)
        .markGone(DateTime(2027, 1, 7, 21));
    // Before the write returns: the button on both doors is already gone.
    expect(providers.read(goalTodaySessionDayProvider).value, '2027-01-07');
    await stored;

    verify(
      () => settings.saveSettingsItem(
        goalTodaySessionDaySettingsKey,
        '2027-01-07',
      ),
    ).called(1);
  });

  test('a day that cannot be stored is still kept for this run', () async {
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenThrow(StateError('disk full'));
    final providers = container();
    await providers.read(goalTodaySessionDayProvider.future);

    await providers
        .read(goalTodaySessionDayProvider.notifier)
        .markGone(DateTime(2027, 1, 7));

    expect(providers.read(goalTodaySessionDayProvider).value, '2027-01-07');
  });
}
