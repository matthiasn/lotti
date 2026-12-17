import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model_watch/model_watch_service.dart';
import 'package:lotti/features/ai/model_watch/model_watch_state.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

final _start = DateTime(2024, 3, 15, 9);

AiConfigInferenceProvider _provider(
  String id, {
  InferenceProviderType type = InferenceProviderType.mistral,
}) => AiConfig.inferenceProvider(
  id: id,
  baseUrl: '',
  apiKey: 'key',
  name: id,
  createdAt: _start,
  inferenceProviderType: type,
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
  }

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
      await held[provider.id]?.future;
      final catalog = catalogs[provider.id];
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
    providers = [...providers, _provider(id)];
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

    test(
      'a read that fails is logged and answers with nothing watched',
      () async {
        when(
          () => bench.settingsDb.itemByKey(modelWatchSettingsKey),
        ).thenAnswer((_) async => throw StateError('disk'));

        expect(await bench.service.load(), isEmpty);
        bench.verifyErrorLogged('reading the watched providers failed');
      },
    );

    test('a failed read is not kept: the next one reads again, and what it '
        'finds is announced to whoever was told "nothing watched"', () async {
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

      expect(await bench.service.load(), isEmpty);
      final recovered = await bench.service.load();
      await pumpEventQueue();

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

      await bench.service.setWatched('gemini', watched: true);

      verifyNever(() => bench.settingsDb.saveSettingsItem(any(), any()));
      expect(bench.stored, before);
      bench.verifyErrorLogged('changing the watched providers failed');
    });
  });

  group('setWatched', () {
    test(
      'watching a provider stores an empty record and announces it',
      () async {
        final announced = <ModelWatchState>[];
        bench.service.changes.listen(announced.add);

        await bench.service.setWatched('mistral', watched: true);

        expect(bench.storedState, {'mistral': const ProviderModelWatch()});
        expect(announced, [bench.storedState]);
      },
    );

    test('watching a provider already watched keeps its record and writes '
        'nothing', () async {
      await bench.watchWithBaseline('mistral', ['small']);
      clearInteractions(bench.settingsDb);

      await bench.service.setWatched('mistral', watched: true);

      expect(bench.storedState['mistral']!.models.keys, ['small']);
      verifyNever(() => bench.settingsDb.saveSettingsItem(any(), any()));
    });

    test('unwatching forgets the provider, so watching it again starts from '
        'a fresh baseline', () async {
      await bench.watchWithBaseline('mistral', ['small']);

      await bench.service.setWatched('mistral', watched: false);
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

    test('unwatching a provider that is not watched writes nothing', () async {
      await bench.service.setWatched('mistral', watched: false);

      verifyNever(() => bench.settingsDb.saveSettingsItem(any(), any()));
    });

    test('a write that fails is logged and the choice still holds for the '
        'session', () async {
      when(
        () => bench.settingsDb.saveSettingsItem(modelWatchSettingsKey, any()),
      ).thenAnswer((_) async => throw StateError('disk full'));

      await bench.service.setWatched('mistral', watched: true);

      expect((await bench.service.load()).keys, ['mistral']);
      bench.verifyErrorLogged('changing the watched providers failed');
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
    test(
      'with nothing watched it asks neither for providers nor catalogs',
      () async {
        bench.providers = [_provider('mistral')];
        bench.catalogs['mistral'] = ['small'];

        await bench.at(bench.service.checkDue);

        expect(bench.fetched, isEmpty);
        verifyNever(
          () => bench.configs.getConfigsByType(AiConfigType.inferenceProvider),
        );
        verifyNever(() => bench.settingsDb.saveSettingsItem(any(), any()));
      },
    );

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
      await bench.service.setWatched('removed', watched: true);
      // Inside the hour since the baseline, so Mistral is not asked again.
      bench.fetched.clear();

      await bench.at(bench.service.checkDue);

      expect(bench.fetched, isEmpty);
      expect(bench.storedState.keys, ['mistral']);
      expect(bench.storedState['mistral']!.models.keys, ['small']);
    });

    test('a failure to read the providers forgets nobody', () async {
      await bench.service.setWatched('mistral', watched: true);
      when(
        () => bench.configs.getConfigsByType(AiConfigType.inferenceProvider),
      ).thenAnswer((_) async => throw StateError('db closed'));

      await bench.at(bench.service.checkDue);

      expect(bench.storedState.keys, ['mistral']);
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
