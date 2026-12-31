import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/providers/model_catalog_repository_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/speech/installed_speech_models_provider.dart';
import 'package:lotti/features/ai/speech/sherpa_model_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/ui/settings/inference_provider_form_edit.dart';
import 'package:lotti/features/ai/ui/settings/provider/ai_provider_detail_widgets.dart';
import 'package:lotti/features/ai/ui/settings/provider/ai_provider_model_watch_section.dart';
import 'package:lotti/features/ai/ui/settings/widgets/sherpa_models_section.dart';
import 'package:lotti/features/ai/ui/settings/widgets/v2/ai_model_card.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../mocks/mocks.dart';
import '../../../../../widget_test_utils.dart';

void main() {
  setUp(setUpTestGetIt);
  tearDown(tearDownTestGetIt);

  testWidgets(
    'sherpa detail shows download controls and tracks local readiness',
    (tester) async {
      final models = MockSherpaModelRepository();
      when(() => models.isInstalled(any())).thenAnswer((_) async => false);
      var installed = <String>{};
      final provider = AiConfigInferenceProvider(
        id: 'embedded',
        name: 'Local speech',
        baseUrl: '',
        apiKey: '',
        inferenceProviderType: InferenceProviderType.sherpa,
        createdAt: DateTime.utc(2026),
      );
      final model = AiConfigModel(
        id: 'tiny-model',
        name: 'Whisper Tiny',
        providerModelId: 'tiny',
        inferenceProviderId: provider.id,
        createdAt: DateTime.utc(2026),
        inputModalities: const [Modality.audio],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
      );
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Material(
            child: DetailBody(
              provider: provider,
              models: [model],
              allModels: [model],
              profilesUsingProvider: const [],
              onAddModel: () {},
              onEdit: () {},
              onModelTap: (_) {},
              onDeleteModel: (_) {},
              onProfileTap: (_) {},
              onRemove: () {},
            ),
          ),
          overrides: [
            sherpaModelRepositoryProvider.overrideWithValue(models),
            installedSpeechModelIdsProvider.overrideWith(
              (ref) async => installed,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(SherpaModelsSection, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.text('Download a model on this device'), findsNWidgets(2));
      expect(find.text('1 model'), findsNothing);
      expect(find.byType(AiModelCard), findsNothing);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(DetailBody)),
      );
      installed = {'tiny'};
      container.invalidate(installedSpeechModelIdsProvider);
      await tester.pumpAndSettle();
      expect(find.text('1 model'), findsOneWidget);
      final card = tester.widget<AiModelCard>(find.byType(AiModelCard));
      expect(card.model.id, model.id);
      expect(card.onDelete, isNull);
      expect(find.text('Download a model on this device'), findsNothing);
      installed = {};
      container.invalidate(installedSpeechModelIdsProvider);
      await tester.pumpAndSettle();
      expect(find.text('Download a model on this device'), findsNWidgets(2));
      expect(find.text('1 model'), findsNothing);
    },
  );

  testWidgets('TinyASR detail says once that it needs a language', (
    tester,
  ) async {
    final models = MockTinyAsrModelRepository();
    when(() => models.models).thenReturn(tinyAsrModels);
    when(() => models.isAvailable(any())).thenAnswer((_) async => false);
    when(() => models.isInstalled(any())).thenAnswer((_) async => false);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Material(
          child: DetailBody(
            provider: AiConfigInferenceProvider(
              id: 'embedded',
              name: 'Local speech',
              baseUrl: '',
              apiKey: '',
              inferenceProviderType: InferenceProviderType.tinyAsr,
              createdAt: DateTime.utc(2026),
            ),
            models: const [],
            allModels: const [],
            profilesUsingProvider: const [],
            onAddModel: () {},
            onEdit: () {},
            onModelTap: (_) {},
            onDeleteModel: (_) {},
            onProfileTap: (_) {},
            onRemove: () {},
          ),
        ),
        overrides: [
          tinyAsrModelRepositoryProvider.overrideWithValue(models),
          installedSpeechModelIdsProvider.overrideWith((ref) async => {}),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Download the languages you speak'),
      findsOneWidget,
    );
    expect(find.textContaining('on this device without'), findsOneWidget);
  });

  group('the new-models switch', () {
    late MockAiConfigRepository configs;
    late MockSettingsDb settingsDb;

    setUp(() {
      configs = MockAiConfigRepository();
      settingsDb = MockSettingsDb();
      when(() => settingsDb.itemByKey(any())).thenAnswer((_) async => null);
      when(
        () => configs.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value(const <AiConfig>[]));
    });

    Future<void> pumpDetail(
      WidgetTester tester,
      InferenceProviderType type,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final provider = AiConfigInferenceProvider(
        id: 'provider-id',
        name: 'A provider',
        baseUrl: 'https://example.test/v1',
        apiKey: 'key',
        inferenceProviderType: type,
        createdAt: DateTime.utc(2026),
      );
      when(
        () => configs.getConfigById(
          'provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => provider);
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Material(
            child: DetailBody(
              provider: provider,
              models: const [],
              allModels: const [],
              profilesUsingProvider: const [],
              onAddModel: () {},
              onEdit: () {},
              onModelTap: (_) {},
              onDeleteModel: (_) {},
              onProfileTap: (_) {},
              onRemove: () {},
            ),
          ),
          overrides: [
            aiConfigRepositoryProvider.overrideWithValue(configs),
            settingsDbProvider.overrideWithValue(settingsDb),
            domainLoggerProvider.overrideWithValue(MockDomainLogger()),
            mistralInferenceRepositoryProvider.overrideWithValue(
              FakeMistralInferenceRepository([() async => const []]),
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('sits above the live catalog of a provider that has one, '
        'bound to that provider', (tester) async {
      await pumpDetail(tester, InferenceProviderType.mistral);

      final section = tester.widget<ProviderModelWatchSection>(
        find.byType(ProviderModelWatchSection, skipOffstage: false),
      );
      expect(section.provider.id, 'provider-id');
      expect(
        tester
            .getTopLeft(
              find.byType(ProviderModelWatchSection, skipOffstage: false),
            )
            .dy,
        lessThan(
          tester
              .getTopLeft(
                find.byType(AvailableModelsSection, skipOffstage: false),
              )
              .dy,
        ),
      );
    });

    testWidgets('is absent for a provider without a live catalog', (
      tester,
    ) async {
      await pumpDetail(tester, InferenceProviderType.anthropic);

      expect(
        find.byType(ProviderModelWatchSection, skipOffstage: false),
        findsNothing,
      );
      expect(find.text('Tell me about new models'), findsNothing);
    });
  });
}
