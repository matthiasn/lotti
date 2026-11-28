import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/relationships/state/unsorted_capture_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsDb settingsDb;
  late MockDomainLogger logger;

  setUp(() {
    settingsDb = SettingsDb(inMemoryDatabase: true);
    logger = MockDomainLogger();
    when(
      () => logger.error(
        any<LogDomain>(),
        any<Object>(),
        stackTrace: any<StackTrace?>(named: 'stackTrace'),
        subDomain: any<String>(named: 'subDomain'),
        message: any<String>(named: 'message'),
      ),
    ).thenAnswer((_) async {});
  });

  void expectLogged(String message) => verify(
    () => logger.error(
      LogDomain.general,
      any<Object>(),
      stackTrace: any<StackTrace?>(named: 'stackTrace'),
      subDomain: 'UnsortedCaptures',
      message: message,
    ),
  ).called(1);
  tearDown(() => settingsDb.close());

  /// One app run: a fresh container over the same settings database, so a
  /// second call is the app after a restart.
  ProviderContainer launch({SettingsDb? settings}) {
    final container = ProviderContainer(
      overrides: [
        settingsDbProvider.overrideWithValue(settings ?? settingsDb),
        domainLoggerProvider.overrideWithValue(logger),
      ],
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
      expectLogged('the unsorted-capture marks could not be read');
    });
  }

  test('a settings write that fails is logged, never thrown, and changes '
      'nothing, so the offer can be answered again', () async {
    final failing = MockSettingsDb();
    when(() => failing.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => failing.saveSettingsItem(any(), any()),
    ).thenThrow(StateError('disk full'));
    final container = launch(settings: failing);
    await container.read(unsortedCapturesProvider.future);

    await container
        .read(unsortedCapturesProvider.notifier)
        .add(audioId: 'audio-1', relationshipId: 'pip');

    expect(container.read(unsortedCapturesProvider).value, isEmpty);
    expectLogged('the unsorted-capture marks could not be saved');
  });
}
