import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/features/design_system/components/progress_bars/design_system_progress_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_speech_model_panel.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';

void main() {
  late MockTinyAsrModelRepository models;
  late MockAiConfigRepository configs;
  late Map<String, AiConfig> saved;
  late int connected;
  late int back;
  late Completer<String> download;
  void Function(double)? reportProgress;

  setUpAll(registerAllFallbackValues);
  setUp(() async {
    await setUpTestGetIt();
    models = MockTinyAsrModelRepository();
    configs = MockAiConfigRepository();
    saved = {};
    connected = back = 0;
    when(
      () => models.install('tinyasr', onProgress: any(named: 'onProgress')),
    ).thenAnswer((invocation) {
      reportProgress =
          invocation.namedArguments[#onProgress] as void Function(double)?;
      return download.future;
    });
    when(() => configs.saveConfig(any())).thenAnswer((invocation) async {
      final config = invocation.positionalArguments.single as AiConfig;
      saved[config.id] = config;
    });
    when(() => configs.restoreConfig(any())).thenAnswer((_) async {});
    when(
      () => configs.getConfigById(
        any(),
        includeDeleted: any(named: 'includeDeleted'),
      ),
    ).thenAnswer(
      (invocation) async => saved[invocation.positionalArguments[0]],
    );
    when(
      () => configs.getConfigsByType(
        any(),
        includeDeleted: any(named: 'includeDeleted'),
      ),
    ).thenAnswer(
      (invocation) async => [
        for (final config in saved.values)
          if (switch (invocation.positionalArguments.single) {
            AiConfigType.model => config is AiConfigModel,
            AiConfigType.inferenceProvider =>
              config is AiConfigInferenceProvider,
            AiConfigType.inferenceProfile => config is AiConfigInferenceProfile,
            _ => false,
          })
            config,
      ],
    );
  });
  tearDown(tearDownTestGetIt);

  Future<void> pump(WidgetTester tester) async {
    // Made inside the test, so its completion runs on the test's clock.
    download = Completer();
    await tester.pumpWidget(
      makeTestableWidget(
        Material(
          child: OnboardingSpeechModelPanel(
            onBack: () => back++,
            onConnected: () => connected++,
            companion: (status) => Text('she: ${status.name}'),
          ),
        ),
        mediaQueryData: const MediaQueryData(
          size: Size(390, 844),
          disableAnimations: true,
        ),
        overrides: [
          tinyAsrModelRepositoryProvider.overrideWithValue(models),
          aiConfigRepositoryProvider.overrideWithValue(configs),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        ],
      ),
    );
    await tester.pump();
  }

  Future<void> tapDownload(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Download TinyASR'));
    await tester.tap(find.text('Download TinyASR'));
    await tester.pump();
  }

  testWidgets('downloads only when asked, shows how far it is, then creates '
      'the provider, its model and its profile', (tester) async {
    await pump(tester);
    expect(find.text('35 MB'), findsOne);
    expect(find.text('she: waiting'), findsOne);
    verifyNever(
      () => models.install(any(), onProgress: any(named: 'onProgress')),
    );

    await tapDownload(tester);
    reportProgress!(0.5);
    await tester.pump();
    expect(find.text('she: working'), findsOne);
    expect(
      tester
          .widget<DesignSystemProgressBar>(find.byType(DesignSystemProgressBar))
          .value,
      0.5,
    );
    expect(saved, isEmpty);

    download.complete('/models');
    await tester.pumpAndSettle();

    expect(connected, 1);
    final provider = saved.values.whereType<AiConfigInferenceProvider>().single;
    expect(provider.inferenceProviderType, InferenceProviderType.tinyAsr);
    final model = saved.values.whereType<AiConfigModel>().single;
    expect(model.inferenceProviderId, provider.id);
    final profile = saved[profileTinyAsrId]! as AiConfigInferenceProfile;
    expect(profile.transcriptionModelId, model.id);
    verify(() => configs.restoreConfig(profileTinyAsrId)).called(1);
  });

  testWidgets('downloads the picked language and points the profile at it', (
    tester,
  ) async {
    when(
      () => models.install('tinyasr-ar', onProgress: any(named: 'onProgress')),
    ).thenAnswer((_) async => '/models');
    saved['en'] = AiConfigModel(
      id: 'en',
      name: 'TinyASR',
      providerModelId: 'tinyasr',
      inferenceProviderId: 'mine',
      createdAt: DateTime(2024, 3, 15),
      inputModalities: const [Modality.audio],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
    );
    saved[profileTinyAsrId] = AiConfigInferenceProfile(
      id: profileTinyAsrId,
      name: 'TinyASR',
      thinkingModelId: 'en',
      transcriptionModelId: 'en',
      createdAt: DateTime(2024, 3, 15),
    );
    await pump(tester);
    await tester.ensureVisible(find.text('English'));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Arabic'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arabic'));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsNothing);
    expect(find.text('34 MB'), findsOne);

    await tapDownload(tester);
    await tester.pumpAndSettle();

    expect(connected, 1);
    final model = saved.values.whereType<AiConfigModel>().singleWhere(
      (model) => model.providerModelId == 'tinyasr-ar',
    );
    final profile = saved[profileTinyAsrId]! as AiConfigInferenceProfile;
    expect(profile.transcriptionModelId, model.id);
    expect(profile.thinkingModelId, model.id);
  });

  testWidgets('starts with the language of the device', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('pl', 'PL');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    await pump(tester);
    expect(find.text('Polish'), findsOne);
    expect(
      find.bySemanticsLabel('Language you speak, Polish'),
      findsOne,
    );
  });

  testWidgets('a failed download says so and can be tried again', (
    tester,
  ) async {
    await pump(tester);
    await tapDownload(tester);
    download.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(find.text('Model operation failed. Try again.'), findsOne);
    expect(find.text('she: failed'), findsOne);
    expect(connected, 0);
    expect(saved, isEmpty);

    download = Completer()..complete('/models');
    await tapDownload(tester);
    await tester.pumpAndSettle();
    expect(connected, 1);
  });

  testWidgets('a retry after a failed save keeps to one provider', (
    tester,
  ) async {
    when(
      () => configs.restoreConfig(any()),
    ).thenAnswer((_) async => throw StateError('db down'));
    await pump(tester);
    download.complete('/models');
    await tapDownload(tester);
    await tester.pumpAndSettle();
    expect(find.text('she: failed'), findsOne);

    when(() => configs.restoreConfig(any())).thenAnswer((_) async {});
    await tapDownload(tester);
    await tester.pumpAndSettle();
    expect(connected, 1);
    expect(saved.values.whereType<AiConfigInferenceProvider>(), hasLength(1));
    expect(saved.values.whereType<AiConfigModel>(), hasLength(1));
  });

  testWidgets('keeps a TinyASR provider that is already there', (
    tester,
  ) async {
    saved['mine'] = AiConfig.inferenceProvider(
      id: 'mine',
      baseUrl: '',
      apiKey: '',
      name: 'My engine',
      createdAt: DateTime(2024, 3, 15),
      inferenceProviderType: InferenceProviderType.tinyAsr,
    );
    await pump(tester);
    download.complete('/models');
    await tapDownload(tester);
    await tester.pumpAndSettle();

    expect(connected, 1);
    final provider = saved.values.whereType<AiConfigInferenceProvider>().single;
    expect(provider.name, 'My engine');
    expect(
      saved.values.whereType<AiConfigModel>().single.inferenceProviderId,
      'mine',
    );
  });

  testWidgets('leaving during the download sets nothing up', (tester) async {
    await pump(tester);
    await tapDownload(tester);
    await tester.ensureVisible(find.byIcon(LottiIcons.back));
    await tester.tap(find.byIcon(LottiIcons.back));
    expect(back, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    reportProgress!(0.9);
    download.complete('/models');
    await tester.pumpAndSettle();

    expect(saved, isEmpty);
    expect(connected, 0);
  });
}
