import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/providers/local_preferences.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/service_overrides.dart';
import '../mocks/mocks.dart';
import '../widget_test_utils.dart';

void main() {
  late TestGetItMocks mocks;
  late MockDomainLogger logger;
  late ProviderContainer container;

  setUp(() async {
    mocks = await setUpTestGetIt();
    logger = MockDomainLogger();
    container = ProviderContainer(
      overrides: withServiceOverrides([
        domainLoggerProvider.overrideWithValue(logger),
      ]),
    );
  });
  tearDown(tearDownTestGetIt);

  test(
    'two consumers share the read and receive the saved preference',
    () async {
      addTearDown(container.dispose);
      final read = Completer<String?>();
      when(() => mocks.settingsDb.itemByKey('one'))
          .thenAnswer((_) => read.future);
      String? load(Ref ref) =>
          ref.watchInitialSetting('one', source: 'example');
      final first = Provider<String?>(load);
      final second = Provider<String?>(load);
      expect(container.read(first), isNull);
      expect(container.read(second), isNull);
      read.complete('stored');
      await container.pump();
      expect(container.read(first), 'stored');
      expect(container.read(second), 'stored');
      verify(() => mocks.settingsDb.itemByKey('one')).called(1);
    },
  );

  test(
    'reports read failures without putting the key into the label',
    () async {
      addTearDown(container.dispose);
      final error = StateError('unavailable');
      when(() => mocks.settingsDb.itemByKey('private'))
          .thenAnswer((_) async => throw error);
      final choice = Provider<String?>(
        (ref) => ref.watchInitialSetting('private', source: 'example'),
      );
      container.read(choice);
      await container.pump();
      expect(container.read(choice), isNull);
      verify(
        () => logger.error(
          LogDomain.settings,
          error,
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'example.load',
        ),
      ).called(1);
    },
  );

  test(
    'a save waits and reports failure even after the consumer is gone',
    () async {
      final write = Completer<int>();
      final error = StateError('write failed');
      when(() => mocks.settingsDb.saveSettingsItem('one', 'value'))
          .thenAnswer((_) => write.future);
      final save = Provider<Future<void> Function()>(
        (ref) =>
            () => ref.savePreference('one', 'value', source: 'example'),
      );
      var finished = false;
      final attempt = container.read(save)().then((_) => finished = true);
      container.dispose();
      await pumpEventQueue();
      final finishedEarly = finished;
      write.completeError(error);
      await attempt;
      expect(finishedEarly, isFalse);
      verify(
        () => logger.error(
          LogDomain.settings,
          error,
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'example.persist',
        ),
      ).called(1);
    },
  );
}
