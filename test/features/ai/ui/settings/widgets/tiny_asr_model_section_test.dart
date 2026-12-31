import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/ui/settings/inference_provider_form_edit.dart';
import 'package:lotti/features/ai/ui/settings/widgets/tiny_asr_model_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/fallbacks.dart';
import '../../../../../mocks/mocks.dart';
import '../../../../../widget_test_utils.dart';

void main() {
  late MockTinyAsrModelRepository models;
  late MockAiConfigRepository configs;
  setUpAll(registerAllFallbackValues);
  setUp(() async {
    await setUpTestGetIt();
    models = MockTinyAsrModelRepository();
    configs = MockAiConfigRepository();
    when(() => models.isInstalled('tinyasr')).thenAnswer((_) async => false);
    when(
      () => configs.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => []);
    when(() => configs.saveConfig(any())).thenAnswer((_) async {});
  });
  tearDown(tearDownTestGetIt);

  testWidgets('downloads the English model and makes it selectable', (
    tester,
  ) async {
    when(
      () => models.install('tinyasr', onProgress: any(named: 'onProgress')),
    ).thenAnswer((_) async => '/models');
    await tester.pumpWidget(
      makeTestableWidget(
        const Material(
          child: AvailableModelsSection(
            providerId: 'tiny-provider',
            providerType: InferenceProviderType.tinyAsr,
          ),
        ),
        overrides: [
          tinyAsrModelRepositoryProvider.overrideWithValue(models),
          aiConfigRepositoryProvider.overrideWithValue(configs),
        ],
      ),
    );
    await tester.pump();

    expect(find.byType(TinyAsrModelSection), findsOneWidget);
    expect(find.text('TinyASR'), findsOneWidget);
    expect(find.text('35 MB · English'), findsOneWidget);

    await tester.tap(find.text('Download'));
    await tester.pumpAndSettle();

    final saved =
        verify(() => configs.saveConfig(captureAny())).captured.single
            as AiConfigModel;
    expect(saved.providerModelId, 'tinyasr');
    expect(saved.inferenceProviderId, 'tiny-provider');
    expect(saved.inputModalities, [Modality.audio]);
    expect(saved.outputModalities, [Modality.text]);
    expect(find.text('Downloaded'), findsOneWidget);
    expect(find.text('Download'), findsNothing);
  });
}
