import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model_watch/model_watch_providers.dart';
import 'package:lotti/features/ai/model_watch/model_watch_service.dart';
import 'package:lotti/features/ai/model_watch/model_watch_state.dart';
import 'package:lotti/features/ai/providers/model_catalog_repository_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

KnownModel _model(String id) => KnownModel(
  providerModelId: id,
  name: 'Name of $id',
  inputModalities: const [Modality.text],
  outputModalities: const [Modality.text],
  isReasoningModel: false,
  description: '',
);

AiConfigInferenceProvider _mistral({
  bool watched = false,
  String name = 'Mistral',
}) => AiConfig.inferenceProvider(
  id: 'mistral',
  baseUrl: 'https://example.test/v1',
  apiKey: 'key',
  name: name,
  createdAt: DateTime(2024, 3, 15),
  inferenceProviderType: InferenceProviderType.mistral,
  watchNewModels: watched,
) as AiConfigInferenceProvider;

void main() {
  late MockSettingsDb settingsDb;
  late List<AiConfig> providers;
  late StreamController<List<AiConfig>> providerChanges;

  /// Replaces the configured providers, as a local save or a synced one
  /// would, and tells whoever watches them.
  void setProviders(List<AiConfig> next) {
    providers = next;
    providerChanges.add(next);
  }

  setUpAll(registerAllFallbackValues);

  late MockAiConfigRepository configs;
  late FakeMistralInferenceRepository mistral;
  late String? stored;

  /// What the Mistral catalog lists; a test changes it between checks.
  late List<String> catalog;

  setUp(() {
    settingsDb = MockSettingsDb();
    configs = MockAiConfigRepository();
    stored = null;
    catalog = ['small'];
    mistral = FakeMistralInferenceRepository([
      () async => catalog.map(_model).toList(),
    ]);
    when(
      () => settingsDb.itemByKey(modelWatchSettingsKey),
    ).thenAnswer((_) async => stored);
    when(
      () => settingsDb.saveSettingsItem(modelWatchSettingsKey, any()),
    ).thenAnswer((invocation) async {
      stored = invocation.positionalArguments.last as String;
      return 1;
    });
    providers = [_mistral()];
    providerChanges = StreamController<List<AiConfig>>.broadcast();
    addTearDown(providerChanges.close);
    when(
      () => configs.getConfigsByType(AiConfigType.inferenceProvider),
    ).thenAnswer((_) async => providers);
    when(
      () => configs.watchConfigsByType(AiConfigType.inferenceProvider),
    ).thenAnswer((_) async* {
      yield providers;
      yield* providerChanges.stream;
    });
    when(() => configs.saveConfig(any())).thenAnswer(
      (invocation) async =>
          setProviders([invocation.positionalArguments.single as AiConfig]),
    );
  });

  ProviderContainer world() {
    final container = ProviderContainer(
      overrides: [
        settingsDbProvider.overrideWithValue(settingsDb),
        aiConfigRepositoryProvider.overrideWithValue(configs),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        mistralInferenceRepositoryProvider.overrideWithValue(mistral),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// A container whose controller has loaded, kept alive by a listener.
  Future<ProviderContainer> loadedWorld() async {
    final container = world()..listen(modelWatchControllerProvider, (_, _) {});
    await container.read(modelWatchControllerProvider.future);
    return container;
  }

  group('modelWatchControllerProvider', () {
    test('is an error, not an empty state, while the stored state cannot be '
        'read — and shows it once a later read succeeds', () async {
      stored = encodeModelWatchState({'mistral': const ProviderModelWatch()});
      var readable = false;
      when(() => settingsDb.itemByKey(modelWatchSettingsKey)).thenAnswer(
        (_) async => readable ? stored : throw StateError('disk'),
      );
      final container = world()
        ..listen(modelWatchControllerProvider, (_, _) {});
      await pumpEventQueue();

      final failed = container.read(modelWatchControllerProvider);
      expect(failed.hasError, isTrue);
      expect(failed.hasValue, isFalse);
      expect(container.read(providerModelWatchProvider('mistral')), isNull);

      readable = true;
      await container.read(modelWatchServiceProvider).load();

      expect(
        container.read(modelWatchControllerProvider).requireValue.keys,
        ['mistral'],
      );
    });

    test('starts from the stored state', () async {
      stored = encodeModelWatchState({'gemini': const ProviderModelWatch()});

      final container = await loadedWorld();

      expect(
        container.read(modelWatchControllerProvider).requireValue.keys,
        ['gemini'],
      );
    });

    test('watching a provider takes its baseline at once, through the live '
        'catalog', () async {
      final container = await loadedWorld();

      await container
          .read(modelWatchControllerProvider.notifier)
          .setWatched('mistral', watched: true);

      final watch = container
          .read(modelWatchControllerProvider)
          .requireValue['mistral']!;
      expect(watch.models.keys, ['small']);
      expect(watch.newModels, isEmpty);
      expect(mistral.calls, [
        (baseUrl: 'https://example.test/v1', apiKey: 'key'),
      ]);
    });

    test('unwatching forgets the provider and asks no catalog', () async {
      providers = [_mistral(watched: true)];
      stored = encodeModelWatchState({'mistral': const ProviderModelWatch()});
      final container = await loadedWorld();

      await container
          .read(modelWatchControllerProvider.notifier)
          .setWatched('mistral', watched: false);

      expect(
        container.read(modelWatchControllerProvider).requireValue,
        isEmpty,
      );
      expect(
        (providers.single as AiConfigInferenceProvider).watchNewModels,
        isFalse,
      );
      expect(mistral.calls, isEmpty);
    });

    group('a switch flipped on another device arrives with the provider:', () {
      test(
        'found on, it is followed at once — a record and its baseline',
        () async {
          final container = await loadedWorld();
          await pumpEventQueue();

          setProviders([_mistral(watched: true)]);
          await pumpEventQueue();

          expect(
            container.read(providerModelWatchProvider('mistral'))!.models.keys,
            ['small'],
          );
          verifyNever(() => configs.saveConfig(any()));
        },
      );

      test('found off, the record is dropped at once', () async {
        providers = [_mistral(watched: true)];
        stored = encodeModelWatchState({
          'mistral': ProviderModelWatch(lastCheckedAt: DateTime(2100)),
        });
        final container = await loadedWorld();
        await pumpEventQueue();

        setProviders([_mistral()]);
        await pumpEventQueue();

        expect(container.read(providerModelWatchProvider('mistral')), isNull);
        expect(decodeModelWatchState(stored), isEmpty);
      });

      test('a provider that changed in some other way asks nothing', () async {
        providers = [_mistral(watched: true)];
        stored = encodeModelWatchState({'mistral': const ProviderModelWatch()});
        await loadedWorld();
        await pumpEventQueue();

        setProviders([_mistral(watched: true, name: 'Mistral (work)')]);
        await pumpEventQueue();

        expect(mistral.calls, isEmpty);
      });
    });

    test(
      'shows what a check by the service found, and markSeen clears it',
      () async {
        final container = await loadedWorld();
        final controller = container.read(
          modelWatchControllerProvider.notifier,
        );
        await controller.setWatched('mistral', watched: true);
        // A second look at once would be inside the hourly limit: start from a
        // baseline that is old enough instead.
        await controller.setWatched('mistral', watched: false);
        stored = encodeModelWatchState({
          'mistral': ProviderModelWatch(
            lastCheckedAt: DateTime(2020),
            models: {
              'small': WatchedModel(
                id: 'small',
                name: 'Name of small',
                firstSeenAt: DateTime(2020),
              ),
            },
          ),
        });
        providers = [_mistral(watched: true)];
        container.invalidate(modelWatchServiceProvider);
        await container.read(modelWatchControllerProvider.future);
        catalog = ['small', 'flash'];

        await container.read(modelWatchServiceProvider).checkDue();

        expect(
          container
              .read(providerModelWatchProvider('mistral'))!
              .newModels
              .map((model) => model.id),
          ['flash'],
        );

        await container
            .read(modelWatchControllerProvider.notifier)
            .markSeen('mistral');

        expect(
          container.read(providerModelWatchProvider('mistral'))!.newModels,
          isEmpty,
        );
      },
    );

    test('without a settings store it reports the failure once and does not '
        'try again', () {
      fakeAsync((async) {
        var builds = 0;
        final container = ProviderContainer(
          overrides: [
            modelWatchServiceProvider.overrideWith((ref) {
              builds++;
              throw StateError('no settings store');
            }),
          ],
        );
        addTearDown(container.dispose);

        container.listen(modelWatchControllerProvider, (_, _) {});
        async.elapse(const Duration(minutes: 5));

        expect(container.read(modelWatchControllerProvider).hasError, isTrue);
        expect(builds, 1);
        expect(container.read(providerModelWatchProvider('mistral')), isNull);
      });
    });
  });

  group('providerModelWatchProvider', () {
    test('is null for a provider that is not watched, and its record once '
        'it is', () async {
      final container = await loadedWorld();
      expect(container.read(providerModelWatchProvider('mistral')), isNull);

      await container
          .read(modelWatchControllerProvider.notifier)
          .setWatched('mistral', watched: true);

      expect(
        container.read(providerModelWatchProvider('mistral'))!.models.keys,
        ['small'],
      );
    });
  });

  group('modelWatchServiceProvider', () {
    test(
      "disposing the container closes the service's announcements",
      () async {
        final container = world();
        final service = container.read(modelWatchServiceProvider);
        var closed = false;
        service.changes.listen((_) {}, onDone: () => closed = true);

        container.dispose();
        await pumpEventQueue();

        expect(closed, isTrue);
      },
    );
  });

  group('modelWatchSchedulerProvider', () {
    test('holding the schedule builds nothing until a check is due', () {
      fakeAsync((async) {
        final container = world()..read(modelWatchSchedulerProvider);

        async.elapse(
          ModelWatchService.startupDelay - const Duration(seconds: 1),
        );
        expect(container.read(modelWatchServiceProvider.exists), isFalse);

        async.elapse(const Duration(seconds: 1));
        expect(container.read(modelWatchServiceProvider.exists), isTrue);
      });
    });

    test('checks once shortly after start, then every few hours, and stops '
        'when disposed', () {
      fakeAsync((async) {
        providers = [_mistral(watched: true)];
        final container = world()..read(modelWatchSchedulerProvider);

        async.elapse(
          ModelWatchService.startupDelay - const Duration(seconds: 1),
        );
        expect(mistral.calls, isEmpty, reason: 'not before the start delay');

        async.elapse(const Duration(seconds: 1));
        expect(mistral.calls, hasLength(1), reason: 'the start check');

        async.elapse(ModelWatchService.checkInterval);
        expect(mistral.calls, hasLength(2), reason: 'the first repeat');

        async.elapse(ModelWatchService.checkInterval);
        expect(mistral.calls, hasLength(3), reason: 'the second repeat');

        container.dispose();
        async.elapse(ModelWatchService.checkInterval * 3);
        expect(mistral.calls, hasLength(3), reason: 'nothing after dispose');
      });
    });

    test('a start within the hourly limit of the last look asks nothing', () {
      fakeAsync((async) {
        providers = [_mistral(watched: true)];
        stored = encodeModelWatchState({
          'mistral': ProviderModelWatch(
            lastCheckedAt: async.getClock(DateTime(2024, 3, 15)).now(),
          ),
        });
        world().read(modelWatchSchedulerProvider);

        async.elapse(ModelWatchService.startupDelay);

        expect(mistral.calls, isEmpty);
      }, initialTime: DateTime(2024, 3, 15));
    });
  });
}
