import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/speech/installed_speech_models_provider.dart';
import 'package:lotti/features/ai/speech/speech_model_setup.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  final model = tinyAsrSpeechModels.single;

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
