import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/tts/state/coach_sound_controller.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../widget_test_utils.dart';

void main() {
  late TestGetItMocks mocks;

  setUp(() async {
    mocks = await setUpTestGetIt();
  });
  tearDown(tearDownTestGetIt);

  ProviderContainer makeContainer() {
    final container = ProviderContainer(overrides: getItServiceOverrides());
    addTearDown(container.dispose);
    return container;
  }

  test('is on while nothing is stored, and off when it was left off', () async {
    expect(await makeContainer().read(coachSoundProvider.future), isTrue);

    when(
      () => mocks.settingsDb.itemByKey(coachSoundSettingsKey),
    ).thenAnswer((_) async => 'false');
    expect(await makeContainer().read(coachSoundProvider.future), isFalse);

    when(
      () => mocks.settingsDb.itemByKey(coachSoundSettingsKey),
    ).thenAnswer((_) async => 'true');
    expect(await makeContainer().read(coachSoundProvider.future), isTrue);
  });

  test('a choice that cannot be read leaves it on', () async {
    when(
      () => mocks.settingsDb.itemByKey(coachSoundSettingsKey),
    ).thenThrow(StateError('database closed'));

    expect(await makeContainer().read(coachSoundProvider.future), isTrue);
  });

  test('a switch shows at once and is stored under the session key', () async {
    final container = makeContainer();
    await container.read(coachSoundProvider.future);

    await container.read(coachSoundProvider.notifier).set(on: false);

    expect(container.read(coachSoundProvider).value, isFalse);
    verify(
      () => mocks.settingsDb.saveSettingsItem(coachSoundSettingsKey, 'false'),
    ).called(1);

    await container.read(coachSoundProvider.notifier).set(on: true);

    expect(container.read(coachSoundProvider).value, isTrue);
    verify(
      () => mocks.settingsDb.saveSettingsItem(coachSoundSettingsKey, 'true'),
    ).called(1);
  });

  test('a switch made while the stored choice is read stands', () async {
    final stored = Completer<String?>();
    when(
      () => mocks.settingsDb.itemByKey(coachSoundSettingsKey),
    ).thenAnswer((_) => stored.future);
    final container = makeContainer();
    final sub = container.listen(coachSoundProvider, (_, _) {});
    addTearDown(sub.close);

    await container.read(coachSoundProvider.notifier).set(on: false);
    stored.complete('true');
    await container.read(coachSoundProvider.future);

    expect(container.read(coachSoundProvider).value, isFalse);
  });

  test('a switch that cannot be stored still holds', () async {
    when(
      () => mocks.settingsDb.saveSettingsItem(any(), any()),
    ).thenThrow(StateError('database closed'));
    final container = makeContainer();
    await container.read(coachSoundProvider.future);

    await container.read(coachSoundProvider.notifier).set(on: false);

    expect(container.read(coachSoundProvider).value, isFalse);
  });
}
