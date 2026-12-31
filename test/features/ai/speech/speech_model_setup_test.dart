import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/speech/installed_speech_models_provider.dart';
import 'package:lotti/features/ai/speech/speech_model_setup.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  final model = tinyAsrSpeechModels.first;

  test('saves the configuration once per provider, and never over an '
      'existing row', () async {
    final configs = MockAiConfigRepository();
    final rows = <AiConfig>[];
    when(
      () => configs.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => rows);
    when(() => configs.saveConfig(any())).thenAnswer((invocation) async {
      rows.add(invocation.positionalArguments.single as AiConfig);
    });

    when(() => configs.getConfigById(any())).thenAnswer((_) async => null);

    for (final providerId in ['a', 'a', 'b']) {
      await ensureSpeechModelConfiguration(
        configs: configs,
        providerId: providerId,
        model: model,
      );
    }

    expect(
      rows.cast<AiConfigModel>().map((row) => row.inferenceProviderId),
      ['a', 'b'],
    );
    expect(
      rows.cast<AiConfigModel>().map((row) => row.providerModelId).toSet(),
      {'tinyasr'},
    );
  });

  group('the TinyASR profile', () {
    late MockAiConfigRepository configs;
    late Map<String, AiConfig> saved;

    AiConfigModel row(String id, String modelId) => AiConfigModel(
      id: id,
      name: id,
      providerModelId: modelId,
      inferenceProviderId: 'tiny',
      createdAt: DateTime(2024, 3, 15),
      inputModalities: const [Modality.audio],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
    );

    void hasProfile({required String thinking, String? transcription}) =>
        saved[profileTinyAsrId] = AiConfigInferenceProfile(
          id: profileTinyAsrId,
          name: 'TinyASR',
          thinkingModelId: thinking,
          transcriptionModelId: transcription,
          createdAt: DateTime(2024, 3, 15),
        );

    (String, String?) slots() {
      final profile = saved[profileTinyAsrId]! as AiConfigInferenceProfile;
      return (profile.thinkingModelId, profile.transcriptionModelId);
    }

    setUp(() {
      configs = MockAiConfigRepository();
      saved = {};
      when(() => configs.getConfigById(any())).thenAnswer(
        (invocation) async => saved[invocation.positionalArguments.single],
      );
      when(() => configs.getConfigsByType(AiConfigType.model)).thenAnswer(
        (_) async => saved.values.whereType<AiConfigModel>().toList(),
      );
      when(() => configs.saveConfig(any())).thenAnswer((invocation) async {
        final config = invocation.positionalArguments.single as AiConfig;
        saved[config.id] = config;
      });
    });

    Future<void> download(String modelId) => ensureSpeechModelConfiguration(
      configs: configs,
      providerId: 'tiny',
      model: tinyAsrSpeechModels.firstWhere(
        (model) => model.providerModelId == modelId,
      ),
    );

    Future<void> choose(String modelId) => useTinyAsrLanguage(
      configs: configs,
      providerId: 'tiny',
      modelId: modelId,
      replacing: {'tinyasr', 'tinyasr-de'},
    );

    test('takes the first language downloaded and keeps it after', () async {
      hasProfile(thinking: 'tinyasr', transcription: 'tinyasr');
      await download('tinyasr-de');
      final german = saved.values.whereType<AiConfigModel>().single.id;
      expect(slots(), (german, german));

      await download('tinyasr-fr');
      expect(slots(), (german, german));
    });

    test('changes to a language chosen outright', () async {
      saved['en'] = row('en', 'tinyasr');
      saved['de'] = row('de', 'tinyasr-de');
      hasProfile(thinking: 'en', transcription: 'en');
      await choose('tinyasr-de');
      expect(slots(), ('de', 'de'));
    });

    test('keeps a model of another provider, and an empty slot', () async {
      saved['de'] = row('de', 'tinyasr-de');
      saved['mind'] = row('mind', 'gemini');
      hasProfile(thinking: 'mind');
      await choose('tinyasr-de');
      expect(slots(), ('mind', null));
      verifyNever(() => configs.saveConfig(any()));
    });

    test('is left alone without a row for the language', () async {
      hasProfile(thinking: 'tinyasr', transcription: 'tinyasr');
      await choose('tinyasr-de');
      expect(slots(), ('tinyasr', 'tinyasr'));
    });
  });

  group('removing a TinyASR language', () {
    late MockAiConfigRepository configs;
    late MockTinyAsrModelRepository models;
    late MockDomainLogger logger;
    late Map<String, AiConfig> saved;
    late Set<String> here;
    late String? remembered;
    late ProviderContainer container;

    void has(String modelId) => saved['row-$modelId'] = AiConfigModel(
      id: 'row-$modelId',
      name: modelId,
      providerModelId: modelId,
      inferenceProviderId: 'tiny',
      createdAt: DateTime(2024, 3, 15),
      inputModalities: const [Modality.audio],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
    );

    String? language() => (saved[profileTinyAsrId]! as AiConfigInferenceProfile)
        .transcriptionModelId;

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      configs = MockAiConfigRepository();
      models = MockTinyAsrModelRepository();
      logger = MockDomainLogger();
      final settings = MockSettingsDb();
      here = {};
      remembered = null;
      saved = {
        profileTinyAsrId: AiConfigInferenceProfile(
          id: profileTinyAsrId,
          name: 'TinyASR',
          thinkingModelId: 'row-tinyasr',
          transcriptionModelId: 'row-tinyasr',
          createdAt: DateTime(2024, 3, 15),
        ),
      };
      ['tinyasr', 'tinyasr-de', 'tinyasr-fr'].forEach(has);
      when(() => configs.getConfigById(any())).thenAnswer(
        (invocation) async => saved[invocation.positionalArguments.single],
      );
      when(() => configs.getConfigsByType(AiConfigType.model)).thenAnswer(
        (_) async => saved.values.whereType<AiConfigModel>().toList(),
      );
      when(() => configs.saveConfig(any())).thenAnswer((invocation) async {
        final config = invocation.positionalArguments.single as AiConfig;
        saved[config.id] = config;
      });
      when(() => models.models).thenReturn(tinyAsrModels);
      when(() => models.isAvailable(any())).thenAnswer(
        (invocation) async =>
            here.contains(invocation.positionalArguments.single),
      );
      when(
        () => settings.itemByKey(removedTinyAsrLanguagesKey),
      ).thenAnswer((_) async => remembered);
      when(
        () => settings.saveSettingsItem(removedTinyAsrLanguagesKey, any()),
      ).thenAnswer((invocation) async {
        remembered = invocation.positionalArguments.last as String;
        return 1;
      });
      when(
        () => settings.removeSettingsItem(removedTinyAsrLanguagesKey),
      ).thenAnswer((_) async => remembered = null);
      container = ProviderContainer(
        overrides: [
          aiConfigRepositoryProvider.overrideWithValue(configs),
          tinyAsrModelRepositoryProvider.overrideWithValue(models),
          settingsDbProvider.overrideWithValue(settings),
          domainLoggerProvider.overrideWithValue(logger),
        ],
      );
      addTearDown(container.dispose);
    });

    Future<void> remove(String modelId) {
      here.remove(modelId);
      return leaveRemovedTinyAsrLanguage(
        container,
        providerId: 'tiny',
        modelId: modelId,
        downloaded: false,
      );
    }

    Future<void> download(String modelId) {
      here.add(modelId);
      return leaveRemovedTinyAsrLanguage(
        container,
        providerId: 'tiny',
        modelId: modelId,
        downloaded: true,
      );
    }

    test('the next download takes over from the last one removed', () async {
      here = {'tinyasr'};
      await remove('tinyasr');
      expect(language(), 'row-tinyasr');
      expect(remembered, 'tinyasr');

      await download('tinyasr-de');
      expect(language(), 'row-tinyasr-de');
      expect(remembered, isNull);
    });

    test('a language that is already here takes over at once', () async {
      here = {'tinyasr', 'tinyasr-de'};
      await remove('tinyasr');
      expect(language(), 'row-tinyasr-de');
      expect(remembered, isNull);
    });

    test('a language whose configuration was not saved takes over once it '
        'is', () async {
      final german = saved.remove('row-tinyasr-de')!;
      here = {'tinyasr', 'tinyasr-de'};
      await remove('tinyasr');
      expect(language(), 'row-tinyasr');
      expect(remembered, 'tinyasr');

      saved[german.id] = german;
      await download('tinyasr-de');
      expect(language(), 'row-tinyasr-de');
      expect(remembered, isNull);
    });

    test("the device's own language goes before others", () async {
      TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
          const Locale('fr');
      addTearDown(
        TestWidgetsFlutterBinding
            .instance
            .platformDispatcher
            .clearLocaleTestValue,
      );
      here = {'tinyasr', 'tinyasr-de', 'tinyasr-fr'};
      await remove('tinyasr');
      expect(language(), 'row-tinyasr-fr');
    });

    test('a language this device never had stays, as does one that is not '
        'the one removed', () async {
      await download('tinyasr-de');
      expect(language(), 'row-tinyasr');

      here = {'tinyasr', 'tinyasr-de'};
      await remove('tinyasr-de');
      expect(language(), 'row-tinyasr');
    });

    test('downloading the same language again changes nothing', () async {
      await remove('tinyasr');
      await download('tinyasr');
      expect(language(), 'row-tinyasr');
      expect(remembered, isNull);
    });

    test('a failure is logged, not thrown, and made good by the next '
        'download', () async {
      when(() => configs.saveConfig(any())).thenThrow(StateError('db down'));
      here = {'tinyasr', 'tinyasr-de'};
      await remove('tinyasr');
      verify(
        () => logger.error(
          LogDomain.speech,
          any<Object>(),
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'leaveRemovedTinyAsrLanguage',
          message: any(named: 'message'),
        ),
      ).called(1);
      expect(language(), 'row-tinyasr');

      when(() => configs.saveConfig(any())).thenAnswer((invocation) async {
        final config = invocation.positionalArguments.single as AiConfig;
        saved[config.id] = config;
      });
      await download('tinyasr-fr');
      expect(language(), 'row-tinyasr-fr');
    });

    test('languages removed at the same time are all remembered', () async {
      here = {'tinyasr', 'tinyasr-de'};
      saved.remove('row-tinyasr-de');
      await Future.wait([remove('tinyasr'), remove('tinyasr-de')]);
      expect(remembered, 'tinyasr,tinyasr-de');

      await download('tinyasr-fr');
      expect(language(), 'row-tinyasr-fr');
    });

    test('models of the other engine are not looked at', () async {
      await remove('tiny');
      expect(remembered, isNull);
      verifyNever(() => models.isAvailable(any()));
    });
  });

  test('announces a change, and only logs when that fails', () async {
    final logger = MockDomainLogger();
    var announced = 0;
    var fails = false;
    final container = ProviderContainer(
      overrides: [
        domainLoggerProvider.overrideWithValue(logger),
        localNodeCapabilitiesChangedProvider.overrideWithValue(() async {
          announced++;
          if (fails) throw StateError('sync unavailable');
        }),
      ],
    );
    addTearDown(container.dispose);

    await announceSpeechModelsChanged(container);
    expect(announced, 1);
    verifyZeroInteractions(logger);

    fails = true;
    await announceSpeechModelsChanged(container);
    expect(announced, 2);
    verify(
      () => logger.error(
        LogDomain.speech,
        any<Object>(that: isA<StateError>()),
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
        message: any(named: 'message'),
      ),
    ).called(1);
  });
}
