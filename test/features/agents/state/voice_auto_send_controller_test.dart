import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/state/voice_auto_send_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  late MockSettingsDb settings;
  late ProviderContainer container;

  setUp(() {
    settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
    container = ProviderContainer(
      overrides: [settingsDbProvider.overrideWithValue(settings)],
    );
    addTearDown(container.dispose);
  });

  Future<bool> read() => container.read(voiceAutoSendProvider.future);

  test('is off until someone switches it on, also when the choice cannot be '
      'read', () async {
    expect(await read(), isFalse);

    when(
      () => settings.itemByKey(any()),
    ).thenAnswer((_) async => throw StateError('locked'));
    container.invalidate(voiceAutoSendProvider);
    expect(await read(), isFalse);
  });

  test('remembers the choice', () async {
    when(
      () => settings.itemByKey(voiceAutoSendSettingsKey),
    ).thenAnswer((_) async => 'true');
    expect(await read(), isTrue);

    await container.read(voiceAutoSendProvider.notifier).set(on: false);
    expect(container.read(voiceAutoSendProvider).value, isFalse);
    verify(
      () => settings.saveSettingsItem(voiceAutoSendSettingsKey, 'false'),
    ).called(1);
  });

  test('a choice made while the stored one is still read stands, and one '
      'that cannot be stored holds for now', () async {
    final stored = Completer<String?>();
    when(() => settings.itemByKey(any())).thenAnswer((_) => stored.future);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => throw StateError('locked'));
    container.read(voiceAutoSendProvider);
    await container.read(voiceAutoSendProvider.notifier).set(on: true);
    stored.complete('false');
    await pumpEventQueue();
    expect(container.read(voiceAutoSendProvider).value, isTrue);
  });
}
