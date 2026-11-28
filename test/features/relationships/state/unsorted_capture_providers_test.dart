import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/relationships/state/unsorted_capture_providers.dart';
import 'package:lotti/providers/service_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsDb settingsDb;

  setUp(() => settingsDb = SettingsDb(inMemoryDatabase: true));
  tearDown(() => settingsDb.close());

  /// One app run: a fresh container over the same settings database, so a
  /// second call is the app after a restart.
  ProviderContainer launch() {
    final container = ProviderContainer(
      overrides: [settingsDbProvider.overrideWithValue(settingsDb)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('nothing is marked on a fresh install', () async {
    expect(await launch().read(unsortedCapturesProvider.future), isEmpty);
  });

  test('a marked voice note is still marked after the app restarts, and '
      'removing it forgets it on the next run too', () async {
    final first = launch();
    await first.read(unsortedCapturesProvider.future);
    await first
        .read(unsortedCapturesProvider.notifier)
        .add(audioId: 'audio-1', relationshipId: 'pip');
    await first
        .read(unsortedCapturesProvider.notifier)
        .add(audioId: 'audio-2', relationshipId: 'bo');
    expect(first.read(unsortedCapturesProvider).value, {
      'audio-1': 'pip',
      'audio-2': 'bo',
    });

    final second = launch();
    expect(await second.read(unsortedCapturesProvider.future), {
      'audio-1': 'pip',
      'audio-2': 'bo',
    });
    await second.read(unsortedCapturesProvider.notifier).remove('audio-1');

    expect(await launch().read(unsortedCapturesProvider.future), {
      'audio-2': 'bo',
    });
  });

  test('removing what was never marked writes nothing', () async {
    await launch().read(unsortedCapturesProvider.notifier).remove('audio-9');

    expect(await settingsDb.itemByKey(unsortedCapturesKey), isNull);
  });

  for (final raw in ['not json', '["a list"]', '{"audio-1": 7}']) {
    test('an unreadable value ($raw) is no marker at all', () async {
      await settingsDb.saveSettingsItem(unsortedCapturesKey, raw);

      expect(await launch().read(unsortedCapturesProvider.future), isEmpty);
    });
  }
}
