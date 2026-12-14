import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agent_wake_cadence.dart';
import 'package:lotti/features/ai/model/ai_runtime_settings.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/state/ai_runtime_settings_controller.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

void main() {
  late TestGetItMocks mocks;

  setUp(() async {
    mocks = await setUpTestGetIt();
  });
  tearDown(tearDownTestGetIt);

  ProviderContainer makeContainer({AiConfigRepository? repository}) {
    final container = ProviderContainer(
      overrides: withServiceOverrides([
        if (repository != null)
          aiConfigRepositoryProvider.overrideWithValue(repository),
      ]),
    );
    addTearDown(container.dispose);
    return container;
  }

  test('starts at three before persisted settings load', () {
    final container = makeContainer();

    expect(
      container.read(aiRuntimeSettingsControllerProvider),
      const AiRuntimeSettings(),
    );
  });

  test('default profile publishes only successful persisted choices', () async {
    final repository = MockAiConfigRepository();
    when(repository.getDefaultProfileId).thenAnswer((_) async => 'original');
    final saved = Completer<void>();
    when(
      () => repository.setDefaultProfileId('chosen'),
    ).thenAnswer((_) => saved.future);
    final container = makeContainer(repository: repository);
    expect(
      await container.read(defaultInferenceProfileControllerProvider.future),
      'original',
    );
    final save = container
        .read(defaultInferenceProfileControllerProvider.notifier)
        .selectProfile('chosen');
    expect(
      container.read(defaultInferenceProfileControllerProvider).value,
      'original',
    );
    saved.complete();
    await save;
    expect(
      container.read(defaultInferenceProfileControllerProvider).value,
      'chosen',
    );
    when(
      () => repository.setDefaultProfileId(null),
    ).thenThrow(StateError('write failed'));
    await expectLater(
      container
          .read(defaultInferenceProfileControllerProvider.notifier)
          .selectProfile(null),
      throwsStateError,
    );
    expect(
      container.read(defaultInferenceProfileControllerProvider).value,
      'chosen',
    );
  });

  test('default profile writes preserve the order of rapid choices', () async {
    final repository = MockAiConfigRepository();
    final firstWrite = Completer<void>();
    final calls = <String?>[];
    when(() => repository.setDefaultProfileId('first')).thenAnswer((_) {
      calls.add('first');
      return firstWrite.future;
    });
    when(() => repository.setDefaultProfileId('second')).thenAnswer((_) async {
      calls.add('second');
    });
    final container = makeContainer(repository: repository);
    await container.read(defaultInferenceProfileControllerProvider.future);
    final controller = container.read(
      defaultInferenceProfileControllerProvider.notifier,
    );
    final first = controller.selectProfile('first');
    final second = controller.selectProfile('second');
    await pumpEventQueue();
    expect(calls, ['first']);
    firstWrite.complete();
    await Future.wait([first, second]);
    expect(calls, ['first', 'second']);
    expect(
      container.read(defaultInferenceProfileControllerProvider).value,
      'second',
    );
  });

  test(
    'default profile can be selected after its initial read fails',
    () async {
      final repository = MockAiConfigRepository();
      when(repository.getDefaultProfileId).thenThrow(StateError('read failed'));
      when(
        () => repository.setDefaultProfileId('chosen'),
      ).thenAnswer((_) async {});
      final container = makeContainer(repository: repository);

      expect(
        await container.read(defaultInferenceProfileControllerProvider.future),
        isNull,
      );
      await container
          .read(defaultInferenceProfileControllerProvider.notifier)
          .selectProfile('chosen');

      verify(() => repository.setDefaultProfileId('chosen')).called(1);
      expect(
        container.read(defaultInferenceProfileControllerProvider).value,
        'chosen',
      );
    },
  );

  test('a failed cadence read leaves the stored concurrency usable', () async {
    when(() => mocks.settingsDb.itemByKey(agentWakeConcurrencySettingsKey))
        .thenAnswer((_) async => '6');
    when(() => mocks.settingsDb.itemByKey(defaultAgentWakeCadenceSettingsKey))
        .thenAnswer((_) async => throw StateError('unavailable'));
    final container = makeContainer()
      ..read(aiRuntimeSettingsControllerProvider);
    await pumpEventQueue();
    expect(
      container.read(aiRuntimeSettingsControllerProvider),
      const AiRuntimeSettings(agentWakeConcurrency: 6),
    );
  });

  test('loads persisted wake concurrency', () async {
    when(
      () => mocks.settingsDb.itemByKey(agentWakeConcurrencySettingsKey),
    ).thenAnswer((_) async => '4');

    final container = makeContainer();
    expect(
      container.read(aiRuntimeSettingsControllerProvider),
      const AiRuntimeSettings(),
    );
    await pumpEventQueue();

    expect(
      container.read(aiRuntimeSettingsControllerProvider),
      const AiRuntimeSettings(agentWakeConcurrency: 4),
    );
  });

  test('updates state and persists a normalized wake concurrency', () async {
    final container = makeContainer();

    await container
        .read(aiRuntimeSettingsControllerProvider.notifier)
        .setAgentWakeConcurrency(99);

    expect(
      container.read(aiRuntimeSettingsControllerProvider).agentWakeConcurrency,
      maxAgentWakeConcurrency,
    );
    verify(
      () => mocks.settingsDb.saveSettingsItem(
        agentWakeConcurrencySettingsKey,
        maxAgentWakeConcurrency.toString(),
      ),
    ).called(1);
  });

  test('a user change made during loading is not overwritten', () async {
    final stored = Completer<String?>();
    when(
      () => mocks.settingsDb.itemByKey(agentWakeConcurrencySettingsKey),
    ).thenAnswer((_) => stored.future);

    final container = makeContainer();
    await container
        .read(aiRuntimeSettingsControllerProvider.notifier)
        .setAgentWakeConcurrency(2);
    stored.complete('4');
    await pumpEventQueue();

    expect(
      container.read(aiRuntimeSettingsControllerProvider).agentWakeConcurrency,
      2,
    );
  });

  test('loads the persisted default wake cadence', () async {
    when(
      () => mocks.settingsDb.itemByKey(defaultAgentWakeCadenceSettingsKey),
    ).thenAnswer((_) async => 'live');

    final container = makeContainer()
      // Building the controller starts the load.
      ..read(aiRuntimeSettingsControllerProvider);
    await pumpEventQueue();

    expect(
      container.read(aiRuntimeSettingsControllerProvider).defaultWakeCadence,
      AgentWakeCadence.live,
    );
  });

  test('updates state and persists the default wake cadence by name', () async {
    final container = makeContainer();

    await container
        .read(aiRuntimeSettingsControllerProvider.notifier)
        .setDefaultWakeCadence(AgentWakeCadence.recordingsOnly);

    expect(
      container.read(aiRuntimeSettingsControllerProvider).defaultWakeCadence,
      AgentWakeCadence.recordingsOnly,
    );
    verify(
      () => mocks.settingsDb.saveSettingsItem(
        defaultAgentWakeCadenceSettingsKey,
        'recordingsOnly',
      ),
    ).called(1);
  });

  test(
    'changing one setting during loading still loads the other one',
    () async {
      final concurrency = Completer<String?>();
      when(
        () => mocks.settingsDb.itemByKey(agentWakeConcurrencySettingsKey),
      ).thenAnswer((_) => concurrency.future);
      when(
        () => mocks.settingsDb.itemByKey(defaultAgentWakeCadenceSettingsKey),
      ).thenAnswer((_) async => 'live');

      final container = makeContainer();
      await container
          .read(aiRuntimeSettingsControllerProvider.notifier)
          .setAgentWakeConcurrency(2);
      concurrency.complete('4');
      await pumpEventQueue();

      expect(
        container.read(aiRuntimeSettingsControllerProvider),
        const AiRuntimeSettings(
          agentWakeConcurrency: 2,
          defaultWakeCadence: AgentWakeCadence.live,
        ),
      );
    },
  );

  test('a cadence chosen during loading is not overwritten', () async {
    final cadence = Completer<String?>();
    when(
      () => mocks.settingsDb.itemByKey(defaultAgentWakeCadenceSettingsKey),
    ).thenAnswer((_) => cadence.future);

    final container = makeContainer();
    await container
        .read(aiRuntimeSettingsControllerProvider.notifier)
        .setDefaultWakeCadence(AgentWakeCadence.recordingsOnly);
    cadence.complete('live');
    await pumpEventQueue();

    expect(
      container.read(aiRuntimeSettingsControllerProvider).defaultWakeCadence,
      AgentWakeCadence.recordingsOnly,
    );
  });
}
