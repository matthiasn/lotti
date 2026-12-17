import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model_watch/model_watch_service.dart';
import 'package:lotti/features/ai/model_watch/model_watch_state.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

final _start = DateTime(2024, 3, 15, 9);

AiConfigInferenceProvider _provider(
  String id, {
  InferenceProviderType type = InferenceProviderType.mistral,
  String baseUrl = '',
  bool watched = false,
}) => AiConfig.inferenceProvider(
  id: id,
  baseUrl: baseUrl,
  apiKey: 'key',
  name: id,
  createdAt: _start,
  inferenceProviderType: type,
  watchNewModels: watched,
) as AiConfigInferenceProvider;

KnownModel _model(String id) => KnownModel(
  providerModelId: id,
  name: 'Name of $id',
  inputModalities: const [Modality.text],
  outputModalities: const [Modality.text],
  isReasoningModel: false,
  description: '',
);

/// Everything a [ModelWatchService] touches, in memory: the settings row,
/// the configured providers, and the catalog each provider answers with.
class _TestBench {
  new() {
    when(
      () => settingsDb.itemByKey(modelWatchSettingsKey),
    ).thenAnswer((_) async => stored);
    when(
      () => settingsDb.saveSettingsItem(modelWatchSettingsKey, any()),
    ).thenAnswer((invocation) async {
      stored = invocation.positionalArguments.last as String;
      return 1;
    });
    when(
      () => configs.getConfigsByType(AiConfigType.inferenceProvider),
    ).thenAnswer((_) async => providers);
    // A saved provider replaces the one held, as the repository would.
    when(() => configs.saveConfig(any())).thenAnswer((invocation) async {
      final saved = invocation.positionalArguments.single as AiConfig;
      saves.add(saved);
      providers = [
        for (final provider in providers)
          if (provider.id == saved.id) saved else provider,
      ];
    });
  }

  /// Every provider the service stored, in order.
  final saves = <AiConfig>[];

  final settingsDb = MockSettingsDb();
  final configs = MockAiConfigRepository();
  final logger = MockDomainLogger();

  String? stored;
  List<AiConfig> providers = [];

  /// What each provider's catalog lists, by provider id. A provider with no
  /// entry fails to answer.
  final catalogs = <String, List<String>>{};
  final fetched = <String>[];

  /// Completed by the test to let a held fetch for that provider answer.
  final held = <String, Completer<void>>{};

  DateTime now = _start;

  late final service = ModelWatchService(
    settingsDb: settingsDb,
    configRepository: configs,
    logger: logger,
    fetchCatalog: (provider) async {
      fetched.add(provider.id);
      // The answer is what the provider listed when it was asked, however
      // long it then takes to arrive.
      final catalog = catalogs[provider.id];
      await held[provider.id]?.future;
      if (catalog == null) throw StateError('no answer from ${provider.id}');
      return catalog.map(_model).toList();
    },
  );

  /// Runs [body] with the clock at [now], which a test moves between calls.
  Future<T> at<T>(Future<T> Function() body) =>
      withClock(Clock(() => now), body);

  ModelWatchState get storedState => decodeModelWatchState(stored);

  /// Watches [id] and takes the baseline look at its catalog.
  Future<void> watchWithBaseline(String id, List<String> catalog) async {
    if (providers.every((provider) => provider.id != id)) {
      providers = [...providers, _provider(id)];
    }
    catalogs[id] = catalog;
    await at(() async {
      await service.setWatched(id, watched: true);
      await service.checkDue();
    });
    fetched.clear();
  }

  void verifyErrorLogged(String message) => verify(
    () => logger.error(
      LogDomain.ai,
      any(),
      stackTrace: any(named: 'stackTrace', that: isNotNull),
      subDomain: 'modelWatch',
      message: message,
    ),
  ).called(1);
}

void main() {
  late _TestBench bench;

  setUpAll(registerAllFallbackValues);
  setUp(() => bench = _TestBench());
  tearDown(() => bench.service.dispose());

  group('load', () {
    test('reads what was stored, once', () async {
      bench.stored = encodeModelWatchState({
        'mistral': ProviderModelWatch(lastCheckedAt: _start),
      });

      final first = await bench.service.load();
      final second = await bench.service.load();

      expect(first.keys, ['mistral']);
      expect(first['mistral']!.lastCheckedAt, _start);
      expect(second, same(first));
      verify(
        () => bench.settingsDb.itemByKey(modelWatchSettingsKey),
      ).called(1);
    });

    test('a read that fails is logged and thrown — "could not read" is not '
        '"nothing watched"', () async {
      when(
        () => bench.settingsDb.itemByKey(modelWatchSettingsKey),
      ).thenAnswer((_) async => throw StateError('disk'));

      await expectLater(bench.service.load(), throwsStateError);
      bench.verifyErrorLogged('reading the watched providers failed');
    });

    test('a failed read is not kept: the next one reads again, and what it '
        'finds is announced to whoever saw the failure', () async {
      bench.stored = encodeModelWatchState({
        'mistral': ProviderModelWatch(lastCheckedAt: _start),
      });
      final announced = <ModelWatchState>[];
      bench.service.changes.listen(announced.add);
      var reads = 0;
      when(
        () => bench.settingsDb.itemByKey(modelWatchSettingsKey),
      ).thenAnswer((_) async {
        if (reads++ == 0) throw StateError('disk');
        return bench.stored;
      });

      await expectLater(bench.service.load(), throwsStateError);
      final recovered = await bench.service.load();

      expect(recovered.keys, ['mistral']);
      expect(announced, [recovered]);
    });

    test('a read that succeeds first time announces nothing', () async {
      final announced = <ModelWatchState>[];
      bench.service.changes.listen(announced.add);

      await bench.service.load();
      await pumpEventQueue();

      expect(announced, isEmpty);
    });

    test('a change made while the record cannot be read is refused and '
        'logged, so it never writes over what is stored', () async {
      bench.stored = encodeModelWatchState({
        'mistral': ProviderModelWatch(lastCheckedAt: _start),
      });
      final before = bench.stored;
      when(
        () => bench.settingsDb.itemByKey(modelWatchSettingsKey),
      ).thenAnswer((_) async => throw StateError('disk'));

      await bench.service.markSeen('mistral');

      verifyNever(() => bench.settingsDb.saveSettingsItem(any(), any()));
      expect(bench.stored, before);
      bench.verifyErrorLogged('changing the watched providers failed');
    });
  });

  group('setWatched', () {
    setUp(() => bench.providers = [_provider('mistral')]);

    bool switchOf(String id) => bench.providers
        .whereType<AiConfigInferenceProvider>()
        .singleWhere((provider) => provider.id == id)
        .watchNewModels;

    test(
      'switching on stores the choice on the provider, which is what '
      'travels to the other devices, and starts an empty record here',
      () async {
        final announced = <ModelWatchState>[];
        bench.service.changes.listen(announced.add);

        await bench.at(
          () => bench.service.setWatched('mistral', watched: true),
        );

        final saved = bench.saves.single as AiConfigInferenceProvider;
        expect(saved.watchNewModels, isTrue);
        expect(saved.updatedAt, _start);
        expect(
          saved.copyWith(watchNewModels: false, updatedAt: null),
          _provider('mistral'),
          reason: 'nothing else about the provider changes',
        );
        expect(bench.storedState, {'mistral': const ProviderModelWatch()});
        expect(announced, [bench.storedState]);
      },
    );

    test('switching on a provider already watched saves nothing and keeps '
        'its record', () async {
      await bench.watchWithBaseline('mistral', ['small']);
      bench.saves.clear();
      clearInteractions(bench.settingsDb);

      await bench.service.setWatched('mistral', watched: true);

      expect(bench.saves, isEmpty);
      expect(bench.storedState['mistral']!.models.keys, ['small']);
      verifyNever(() => bench.settingsDb.saveSettingsItem(any(), any()));
    });

    test('switching off stores that on the provider and forgets the record, '
        'so switching on again starts from a fresh baseline', () async {
      await bench.watchWithBaseline('mistral', ['small']);

      await bench.service.setWatched('mistral', watched: false);
      expect(switchOf('mistral'), isFalse);
      expect(bench.storedState, isEmpty);

      bench.catalogs['mistral'] = ['small', 'flash'];
      bench.now = _start.add(const Duration(days: 30));
      await bench.at(() async {
        await bench.service.setWatched('mistral', watched: true);
        await bench.service.checkDue();
      });

      expect(bench.storedState['mistral']!.models.keys, {'small', 'flash'});
      expect(
        bench.storedState['mistral']!.newModels,
        isEmpty,
        reason: 'a model that arrived while nobody watched is not news',
      );
    });

    test(
      'switching off a provider that is off saves and writes nothing',
      () async {
        await bench.service.setWatched('mistral', watched: false);

        expect(bench.saves, isEmpty);
        verifyNever(() => bench.settingsDb.saveSettingsItem(any(), any()));
      },
    );

    test('a provider that is not there is left alone', () async {
      await bench.service.setWatched('gone', watched: true);

      expect(bench.saves, isEmpty);
      verifyNever(() => bench.settingsDb.saveSettingsItem(any(), any()));
    });

    test('a choice that cannot be stored on the provider is logged and '
        'changes nothing here', () async {
      when(
        () => bench.configs.saveConfig(any()),
      ).thenAnswer((_) async => throw StateError('db closed'));

      await bench.service.setWatched('mistral', watched: true);

      expect(switchOf('mistral'), isFalse);
      verifyNever(() => bench.settingsDb.saveSettingsItem(any(), any()));
      bench.verifyErrorLogged('storing the choice to watch a provider failed');
    });

    test('a switch that is already on, as it is when another device flipped '
        'it, only starts the record here', () async {
      bench.providers = [_provider('mistral', watched: true)];

      await bench.service.setWatched('mistral', watched: true);

      expect(bench.saves, isEmpty);
      expect(bench.storedState, {'mistral': const ProviderModelWatch()});
    });

    test('a record that cannot be written is logged and left as it was, and '
        'the next change brings it in line', () async {
      await bench.service.setWatched('mistral', watched: true);
      final announced = <ModelWatchState>[];
      bench.service.changes.listen(announced.add);
      var fail = true;
      when(
        () => bench.settingsDb.saveSettingsItem(modelWatchSettingsKey, any()),
      ).thenAnswer((invocation) async {
        if (fail) throw StateError('disk full');
        bench.stored = invocation.positionalArguments.last as String;
        return 1;
      });

      await bench.service.setWatched('mistral', watched: false);

      expect(switchOf('mistral'), isFalse, reason: 'the choice itself held');
      expect((await bench.service.load()).keys, ['mistral']);
      expect(announced, isEmpty);
      expect(bench.storedState.keys, ['mistral']);
      bench.verifyErrorLogged('changing the watched providers failed');

      fail = false;
      await bench.service.setWatched('mistral', watched: false);

      expect(bench.storedState, isEmpty);
      expect(announced, [isEmpty]);
    });

    test(
      'after dispose a change is still stored but no longer announced',
      () async {
        final announced = <ModelWatchState>[];
        bench.service.changes.listen(announced.add);
        await bench.service.dispose();

        await bench.service.setWatched('mistral', watched: true);

        expect(bench.storedState.keys, ['mistral']);
        expect(announced, isEmpty);
      },
    );
  });

  group('checkDue', () {
    test('with every switch off it asks for no catalog and writes '
        'nothing', () async {
      bench.providers = [_provider('mistral')];
      bench.catalogs['mistral'] = ['small'];

      await bench.at(bench.service.checkDue);

      expect(bench.fetched, isEmpty);
      verifyNever(() => bench.settingsDb.saveSettingsItem(any(), any()));
    });

    group('follows a switch flipped on another device:', () {
      test('one found on starts a record here and takes its baseline, with '
          'nothing saved back to the provider', () async {
        bench.providers = [_provider('mistral', watched: true)];
        bench.catalogs['mistral'] = ['small', 'large'];

        await bench.at(bench.service.checkDue);

        final watch = bench.storedState['mistral']!;
        expect(watch.models.keys, {'small', 'large'});
        expect(watch.newModels, isEmpty);
        expect(bench.saves, isEmpty);
      });

      test('one found off drops the record and what it held as new, and the '
          'provider is not asked', () async {
        await bench.watchWithBaseline('mistral', ['small']);
        bench
          ..catalogs['mistral'] = ['small', 'flash']
          ..now = _start.add(ModelWatchService.minCheckInterval);
        await bench.at(bench.service.checkDue);
        expect(bench.storedState['mistral']!.newModels, hasLength(1));
        bench
          ..providers = [_provider('mistral')]
          ..fetched.clear()
          ..now = _start.add(const Duration(hours: 5));

        await bench.at(bench.service.checkDue);

        expect(bench.storedState, isEmpty);
        expect(bench.fetched, isEmpty);
      });

      test(
        'one found on again after that starts from a fresh baseline',
        () async {
          await bench.watchWithBaseline('mistral', ['small']);
          bench.providers = [_provider('mistral')];
          await bench.at(bench.service.checkDue);
          bench
            ..providers = [_provider('mistral', watched: true)]
            ..catalogs['mistral'] = ['small', 'flash']
            ..now = _start.add(const Duration(days: 2));

          await bench.at(bench.service.checkDue);

          final watch = bench.storedState['mistral']!;
          expect(watch.models.keys, {'small', 'flash'});
          expect(watch.newModels, isEmpty);
        },
      );

      test('an answer that arrives after the switch was turned off there is '
          'dropped', () async {
        await bench.watchWithBaseline('mistral', ['small']);
        bench
          ..now = _start.add(ModelWatchService.minCheckInterval)
          ..catalogs['mistral'] = ['small', 'flash']
          ..held['mistral'] = Completer<void>();
        final check = bench.at(bench.service.checkDue);
        await pumpEventQueue();

        bench.providers = [_provider('mistral')];
        bench.held.remove('mistral')!.complete();
        await check;

        expect(bench.fetched, ['mistral']);
        expect(bench.storedState['mistral']!.newModels, isEmpty);
        expect(bench.storedState['mistral']!.lastCheckedAt, _start);
      });

      test('a switch turned off while an earlier provider answers is not '
          'asked by the check already under way', () async {
        bench.providers = [
          _provider('first', watched: true),
          _provider('second', watched: true),
        ];
        bench.catalogs.addAll({
          'first': ['small'],
          'second': ['flash'],
        });
        bench.held['first'] = Completer<void>();
        final check = bench.at(bench.service.checkDue);
        await pumpEventQueue();

        bench.providers = [
          _provider('first', watched: true),
          _provider('second'),
        ];
        bench.held.remove('first')!.complete();
        await check;

        expect(bench.fetched, ['first']);
      });
    });

    test('the first look at a watched provider is a baseline with nothing '
        'new', () async {
      await bench.watchWithBaseline('mistral', ['small', 'large']);

      final watch = bench.storedState['mistral']!;
      expect(watch.models.keys, {'small', 'large'});
      expect(watch.models['small']!.name, 'Name of small');
      expect(watch.lastCheckedAt, _start);
      expect(watch.newModels, isEmpty);
    });

    test('a model listed after the baseline is new, and announced', () async {
      await bench.watchWithBaseline('mistral', ['small']);
      final announced = <ModelWatchState>[];
      bench.service.changes.listen(announced.add);
      bench.catalogs['mistral'] = ['small', 'flash'];
      bench.now = _start.add(const Duration(hours: 3));

      await bench.at(bench.service.checkDue);

      final watch = bench.storedState['mistral']!;
      expect(watch.newModels.map((model) => model.id), ['flash']);
      expect(watch.newModels.single.firstSeenAt, bench.now);
      expect(announced.single['mistral']!.newModels.single.id, 'flash');
    });

    test('a provider looked at less than an hour ago is not asked again, '
        'and is asked once the hour is over', () async {
      await bench.watchWithBaseline('mistral', ['small']);
      bench.catalogs['mistral'] = ['small', 'flash'];

      bench.now = _start.add(const Duration(minutes: 59));
      await bench.at(bench.service.checkDue);
      expect(bench.fetched, isEmpty);
      expect(bench.storedState['mistral']!.newModels, isEmpty);

      bench.now = _start.add(ModelWatchService.minCheckInterval);
      await bench.at(bench.service.checkDue);
      expect(bench.fetched, ['mistral']);
      expect(bench.storedState['mistral']!.newModels.single.id, 'flash');
    });

    test('only watched providers with a live catalog are asked', () async {
      bench.providers = [
        _provider('watched'),
        _provider('not-watched'),
        _provider('no-catalog', type: InferenceProviderType.anthropic),
        AiConfig.model(
          id: 'a-model',
          name: 'A model',
          providerModelId: 'm',
          inferenceProviderId: 'watched',
          createdAt: _start,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        ),
      ];
      bench.catalogs.addAll({
        'watched': ['a'],
        'not-watched': ['b'],
        'no-catalog': ['c'],
      });
      await bench.service.setWatched('watched', watched: true);
      await bench.service.setWatched('no-catalog', watched: true);

      await bench.at(bench.service.checkDue);

      expect(bench.fetched, ['watched']);
      expect(bench.storedState['watched']!.models.keys, ['a']);
      expect(bench.storedState['no-catalog']!.lastCheckedAt, isNull);
    });

    test('a provider that does not answer is logged and left for the next '
        'check, and the others are still recorded', () async {
      bench.providers = [_provider('silent'), _provider('mistral')];
      bench.catalogs['mistral'] = ['small'];
      await bench.service.setWatched('silent', watched: true);
      await bench.service.setWatched('mistral', watched: true);

      await bench.at(bench.service.checkDue);

      expect(bench.storedState['silent']!.lastCheckedAt, isNull);
      expect(bench.storedState['mistral']!.models.keys, ['small']);
      bench.verifyErrorLogged(
        'reading the model catalog of a mistral provider failed',
      );
    });

    test('when no provider answers nothing is written', () async {
      bench.providers = [_provider('silent')];
      await bench.service.setWatched('silent', watched: true);
      clearInteractions(bench.settingsDb);

      await bench.at(bench.service.checkDue);

      verifyNever(() => bench.settingsDb.saveSettingsItem(any(), any()));
    });

    test('a failure to read the providers is logged, not thrown', () async {
      bench.providers = [_provider('mistral')];
      await bench.service.setWatched('mistral', watched: true);
      when(
        () => bench.configs.getConfigsByType(AiConfigType.inferenceProvider),
      ).thenAnswer((_) async => throw StateError('db closed'));

      await expectLater(bench.at(bench.service.checkDue), completes);

      bench.verifyErrorLogged('checking the watched providers failed');
    });

    test('a watched provider that is no longer configured is forgotten, '
        'even when no catalog was read', () async {
      await bench.watchWithBaseline('mistral', ['small']);
      bench.providers = [...bench.providers, _provider('removed')];
      await bench.service.setWatched('removed', watched: true);
      expect(bench.storedState.keys, ['mistral', 'removed']);
      bench.providers = [bench.providers.first];
      // Inside the hour since the baseline, so Mistral is not asked again.
      bench.fetched.clear();

      await bench.at(bench.service.checkDue);

      expect(bench.fetched, isEmpty);
      expect(bench.storedState.keys, ['mistral']);
      expect(bench.storedState['mistral']!.models.keys, ['small']);
    });

    test('a failure to read the providers forgets nobody', () async {
      bench.providers = [_provider('mistral')];
      await bench.service.setWatched('mistral', watched: true);
      when(
        () => bench.configs.getConfigsByType(AiConfigType.inferenceProvider),
      ).thenAnswer((_) async => throw StateError('db closed'));

      await bench.at(bench.service.checkDue);

      expect(bench.storedState.keys, ['mistral']);
    });

    test('a check that overlaps another leaves the provider it is already '
        'reading alone, and asks it again once that read is done', () async {
      bench.providers = [_provider('mistral')];
      bench.catalogs['mistral'] = ['small'];
      await bench.service.setWatched('mistral', watched: true);
      bench.held['mistral'] = Completer<void>();

      final first = bench.at(bench.service.checkDue);
      await pumpEventQueue();
      await bench.at(bench.service.checkDue);
      expect(bench.fetched, ['mistral'], reason: 'asked once, not twice');

      bench.held['mistral']!.complete();
      await first;
      bench
        ..held.clear()
        ..now = _start.add(ModelWatchService.minCheckInterval);
      await bench.at(bench.service.checkDue);

      expect(bench.fetched, ['mistral', 'mistral']);
    });

    test('a catalog asked for before the watch was switched off and on again '
        "is not the new watch's baseline: the provider is asked again, so a "
        'model listed meanwhile is not called new later', () async {
      bench.providers = [_provider('mistral')];
      bench.catalogs['mistral'] = ['small'];
      await bench.service.setWatched('mistral', watched: true);
      bench.held['mistral'] = Completer<void>();
      final early = bench.at(bench.service.checkDue);
      await pumpEventQueue();

      // The provider lists another model once it has been asked, and the
      // user starts the watch anew while that first answer is still out.
      bench.catalogs['mistral'] = ['small', 'flash'];
      await bench.service.setWatched('mistral', watched: false);
      await bench.service.setWatched('mistral', watched: true);
      await bench.at(bench.service.checkDue);
      expect(bench.fetched, ['mistral'], reason: 'the first is still out');

      bench.held.remove('mistral')!.complete();
      await early;

      expect(bench.fetched, ['mistral', 'mistral']);
      final watch = bench.storedState['mistral']!;
      expect(watch.models.keys, ['small', 'flash']);
      expect(watch.newModels, isEmpty);
    });

    group('while a check waits for a slow provider', () {
      late Future<void> check;

      /// Watches `first` and `second`, and starts a check that is held at
      /// `first`'s catalog.
      Future<void> holdAtFirst() async {
        bench.providers = [_provider('first'), _provider('second')];
        bench.catalogs.addAll({
          'first': ['small'],
          'second': ['flash'],
        });
        await bench.service.setWatched('first', watched: true);
        await bench.service.setWatched('second', watched: true);
        bench.held['first'] = Completer<void>();
        check = bench.at(bench.service.checkDue);
        await pumpEventQueue();
      }

      Future<void> release() async {
        bench.held.remove('first')!.complete();
        await check;
      }

      test('a provider deleted meanwhile is not asked', () async {
        await holdAtFirst();
        bench.providers = [_provider('first', watched: true)];

        await release();

        expect(bench.fetched, ['first']);
        expect(bench.storedState['second']!.lastCheckedAt, isNull);
      });

      test('a provider moved meanwhile is asked where it is now', () async {
        await holdAtFirst();
        bench.providers = [
          _provider('first', watched: true),
          _provider('second', baseUrl: 'https://moved.test/v1', watched: true),
        ];

        await release();

        expect(
          bench.storedState['second']!.source,
          'mistral|https://moved.test/v1',
        );
      });

      test('a provider it already has an answer for is not asked again by '
          'a check that overlaps', () async {
        bench.providers = [_provider('first'), _provider('second')];
        bench.catalogs.addAll({
          'first': ['small'],
          'second': ['flash'],
        });
        await bench.service.setWatched('first', watched: true);
        await bench.service.setWatched('second', watched: true);
        bench.held['second'] = Completer<void>();
        final slow = bench.at(bench.service.checkDue);
        await pumpEventQueue();
        expect(bench.storedState['first']!.lastCheckedAt, _start);

        await bench.at(bench.service.checkDue);
        expect(bench.fetched, ['first', 'second']);

        bench.held.remove('second')!.complete();
        await slow;
        expect(bench.fetched, ['first', 'second']);
      });
    });

    test('an answer that arrives after the provider was moved to another '
        'endpoint is dropped, and the provider asked again there', () async {
      await bench.watchWithBaseline('mistral', ['small']);
      bench
        ..now = _start.add(ModelWatchService.minCheckInterval)
        ..catalogs['mistral'] = ['small', 'flash']
        ..held['mistral'] = Completer<void>();
      final check = bench.at(bench.service.checkDue);
      await pumpEventQueue();

      final announced = <ModelWatchState>[];
      bench.service.changes.listen(announced.add);
      bench
        ..providers = [
          _provider('mistral', baseUrl: 'https://moved.test/v1', watched: true),
        ]
        ..catalogs['mistral'] = ['alpha'];
      bench.held.remove('mistral')!.complete();
      await check;

      expect(
        [
          for (final state in announced)
            for (final model in state['mistral']!.newModels) model.id,
        ],
        isEmpty,
        reason: 'the old answer is never announced, not even in passing',
      );

      expect(bench.fetched, ['mistral', 'mistral']);
      final watch = bench.storedState['mistral']!;
      expect(watch.source, 'mistral|https://moved.test/v1');
      expect(watch.models.keys, ['alpha']);
      expect(
        watch.newModels,
        isEmpty,
        reason: "the old endpoint's new model is never shown under this one",
      );
    });

    test('tidying the URL is not a move: a trailing slash more or less keeps '
        'the history and what is new', () async {
      bench.providers = [
        _provider('mistral', baseUrl: 'https://api.mistral.ai/v1/'),
      ];
      bench.catalogs['mistral'] = ['small'];
      await bench.service.setWatched('mistral', watched: true);
      await bench.at(bench.service.checkDue);
      expect(
        bench.storedState['mistral']!.source,
        'mistral|https://api.mistral.ai/v1',
      );
      bench
        ..providers = [_provider('mistral', watched: true)]
        ..catalogs['mistral'] = ['small', 'flash']
        ..now = _start.add(ModelWatchService.minCheckInterval);

      await bench.at(bench.service.checkDue);

      final watch = bench.storedState['mistral']!;
      expect(watch.newModels.map((model) => model.id), ['flash']);
      expect(watch.models['small']!.firstSeenAt, _start);
    });

    test('an answer that arrives after the provider was deleted is dropped '
        'and nothing is asked again', () async {
      await bench.watchWithBaseline('mistral', ['small']);
      bench
        ..now = _start.add(ModelWatchService.minCheckInterval)
        ..catalogs['mistral'] = ['small', 'flash']
        ..held['mistral'] = Completer<void>();
      final check = bench.at(bench.service.checkDue);
      await pumpEventQueue();

      bench.providers = [];
      bench.held.remove('mistral')!.complete();
      await check;

      expect(bench.fetched, ['mistral']);
      expect(bench.storedState['mistral']!.newModels, isEmpty);
      expect(bench.storedState['mistral']!.lastCheckedAt, _start);
    });

    test(
      'a request that fails after the watch was switched off and on again '
      'is followed by one for the new watch, which takes its baseline',
      () async {
        bench.providers = [_provider('mistral')];
        await bench.service.setWatched('mistral', watched: true);
        bench.held['mistral'] = Completer<void>();
        // Nothing listed yet: the request that is out will fail.
        final early = bench.at(bench.service.checkDue);
        await pumpEventQueue();

        await bench.service.setWatched('mistral', watched: false);
        await bench.service.setWatched('mistral', watched: true);
        await bench.at(bench.service.checkDue);
        expect(bench.fetched, ['mistral'], reason: 'the first is still out');
        bench.catalogs['mistral'] = ['small'];

        bench.held.remove('mistral')!.complete();
        await early;

        expect(bench.fetched, ['mistral', 'mistral']);
        final watch = bench.storedState['mistral']!;
        expect(watch.models.keys, ['small']);
        expect(watch.newModels, isEmpty);
        bench.verifyErrorLogged(
          'reading the model catalog of a mistral provider failed',
        );
      },
    );

    test('a failed request for a watch that was not restarted is left for '
        'the next check', () async {
      bench.providers = [_provider('mistral')];
      await bench.service.setWatched('mistral', watched: true);

      await bench.at(bench.service.checkDue);

      expect(bench.fetched, ['mistral']);
    });

    test('a watch switched off while an earlier provider answers is not '
        'asked by the check already under way', () async {
      bench.providers = [_provider('first'), _provider('second')];
      bench.catalogs.addAll({
        'first': ['small'],
        'second': ['flash'],
      });
      await bench.service.setWatched('first', watched: true);
      await bench.service.setWatched('second', watched: true);
      bench.held['first'] = Completer<void>();
      final check = bench.at(bench.service.checkDue);
      await pumpEventQueue();

      await bench.service.setWatched('second', watched: false);
      bench.held.remove('first')!.complete();
      await check;

      expect(bench.fetched, ['first']);
      expect(bench.storedState.keys, ['first']);
    });

    test(
      'a provider that failed to answer is free to be asked again',
      () async {
        bench.providers = [_provider('mistral')];
        await bench.service.setWatched('mistral', watched: true);

        await bench.at(bench.service.checkDue);
        bench.catalogs['mistral'] = ['small'];
        await bench.at(bench.service.checkDue);

        expect(bench.fetched, ['mistral', 'mistral']);
        expect(bench.storedState['mistral']!.models.keys, ['small']);
      },
    );

    test('a watched provider moved to another endpoint starts from a new '
        'baseline there instead of calling its whole catalog new', () async {
      await bench.watchWithBaseline('mistral', ['small']);
      expect(
        bench.storedState['mistral']!.source,
        'mistral|https://api.mistral.ai/v1',
      );
      bench
        ..providers = [
          _provider(
            'mistral',
            baseUrl: ' https://other.test/v1 ',
            watched: true,
          ),
        ]
        ..catalogs['mistral'] = ['alpha', 'beta']
        ..now = _start.add(ModelWatchService.minCheckInterval);

      await bench.at(bench.service.checkDue);

      final watch = bench.storedState['mistral']!;
      expect(watch.source, 'mistral|https://other.test/v1');
      expect(watch.models.keys, ['alpha', 'beta']);
      expect(watch.newModels, isEmpty);
    });

    test('a check while the record cannot be read asks nobody and is '
        'logged', () async {
      bench.providers = [_provider('mistral', watched: true)];
      bench.catalogs['mistral'] = ['small'];
      when(
        () => bench.settingsDb.itemByKey(modelWatchSettingsKey),
      ).thenAnswer((_) async => throw StateError('disk'));

      await expectLater(bench.at(bench.service.checkDue), completes);

      expect(bench.fetched, isEmpty);
      bench.verifyErrorLogged('checking the watched providers failed');
    });

    test('a provider unwatched while its catalog was being read stays '
        'unwatched', () async {
      bench.providers = [_provider('mistral')];
      bench.catalogs['mistral'] = ['small'];
      await bench.service.setWatched('mistral', watched: true);
      bench.held['mistral'] = Completer<void>();

      final check = bench.at(bench.service.checkDue);
      await pumpEventQueue();
      expect(bench.fetched, ['mistral']);
      await bench.service.setWatched('mistral', watched: false);
      bench.held['mistral']!.complete();
      await check;

      expect(bench.storedState, isEmpty);
    });

    test('a provider watched while another catalog was being read is kept, '
        'untouched, beside the result', () async {
      bench.providers = [_provider('mistral'), _provider('gemini')];
      bench.catalogs['mistral'] = ['small'];
      await bench.service.setWatched('mistral', watched: true);
      bench.held['mistral'] = Completer<void>();

      final check = bench.at(bench.service.checkDue);
      await pumpEventQueue();
      await bench.service.setWatched('gemini', watched: true);
      bench.held['mistral']!.complete();
      await check;

      expect(bench.storedState['mistral']!.models.keys, ['small']);
      expect(bench.storedState['gemini'], const ProviderModelWatch());
    });
  });

  group('markSeen', () {
    test('leaves the provider with nothing new and announces it', () async {
      await bench.watchWithBaseline('mistral', ['small']);
      bench.catalogs['mistral'] = ['small', 'flash'];
      bench.now = _start.add(const Duration(hours: 3));
      await bench.at(bench.service.checkDue);
      final announced = <ModelWatchState>[];
      bench.service.changes.listen(announced.add);

      await bench.service.markSeen('mistral');

      expect(bench.storedState['mistral']!.newModels, isEmpty);
      expect(bench.storedState['mistral']!.models.keys, {'small', 'flash'});
      expect(announced.single['mistral']!.newModels, isEmpty);
    });

    test('writes nothing for a provider that is not watched, or has nothing '
        'new', () async {
      await bench.watchWithBaseline('mistral', ['small']);
      clearInteractions(bench.settingsDb);

      await bench.service.markSeen('unknown');
      await bench.service.markSeen('mistral');

      verifyNever(() => bench.settingsDb.saveSettingsItem(any(), any()));
    });
  });
}
