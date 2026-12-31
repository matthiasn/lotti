import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/ui/settings/inference_provider_form_edit.dart';
import 'package:lotti/features/ai/ui/settings/widgets/ai_settings_search_bar.dart';
import 'package:lotti/features/ai/ui/settings/widgets/speech_model_download_tile.dart';
import 'package:lotti/features/ai/ui/settings/widgets/tiny_asr_model_section.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/fallbacks.dart';
import '../../../../../mocks/mocks.dart';
import '../../../../../widget_test_utils.dart';

void main() {
  late MockTinyAsrModelRepository models;
  late MockAiConfigRepository configs;
  late MockSettingsDb settings;
  setUpAll(registerAllFallbackValues);
  setUp(() async {
    await setUpTestGetIt();
    models = MockTinyAsrModelRepository();
    configs = MockAiConfigRepository();
    settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
    when(() => settings.removeSettingsItem(any())).thenAnswer((_) async {});
    when(() => models.models).thenReturn(tinyAsrModels);
    when(() => models.isAvailable(any())).thenAnswer(
      (call) => models.isInstalled(call.positionalArguments.single as String),
    );
    when(() => models.isInstalled(any())).thenAnswer((_) async => false);
    when(() => configs.getConfigById(any())).thenAnswer((_) async => null);
    when(
      () => configs.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => []);
    when(() => configs.saveConfig(any())).thenAnswer((_) async {});
  });
  tearDown(tearDownTestGetIt);

  Future<void> pump(WidgetTester tester) async {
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
          settingsDbProvider.overrideWithValue(settings),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  List<String> names(WidgetTester tester) => [
    for (final tile in tester.widgetList<SpeechModelDownloadTile>(
      find.byType(SpeechModelDownloadTile),
    ))
      if (tile.matchesQuery) tile.title!,
  ];

  testWidgets('lists the language of the device, then the rest by name', (
    tester,
  ) async {
    tester.platformDispatcher.localeTestValue = const Locale('de', 'DE');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    await pump(tester);
    expect(names(tester), hasLength(78));
    expect(names(tester).take(3), ['German', 'Afrikaans', 'Albanian']);
  });

  testWidgets('lists what is installed first, and a removal moves the profile '
      'but no row', (tester) async {
    final installed = {'tinyasr-fr', 'tinyasr-de'};
    AiConfig row(String id) => AiConfigModel(
      id: 'row-$id',
      name: id,
      providerModelId: id,
      inferenceProviderId: 'tiny-provider',
      createdAt: DateTime(2024, 3, 15),
      inputModalities: const [Modality.audio],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
    );
    when(() => models.isInstalled(any())).thenAnswer(
      (call) async => installed.contains(call.positionalArguments.single),
    );
    when(() => models.remove(any())).thenAnswer(
      (call) async => installed.remove(call.positionalArguments.single),
    );
    when(
      () => configs.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => [row('tinyasr-fr'), row('tinyasr-de')]);
    when(() => configs.getConfigById(profileTinyAsrId)).thenAnswer(
      (_) async => AiConfigInferenceProfile(
        id: profileTinyAsrId,
        name: 'TinyASR',
        thinkingModelId: 'row-tinyasr-fr',
        transcriptionModelId: 'row-tinyasr-fr',
        createdAt: DateTime(2024, 3, 15),
      ),
    );
    await pump(tester);
    const order = ['French', 'German', 'English', 'Afrikaans'];
    expect(names(tester).take(4), order);

    await tester.tap(find.byTooltip('Remove French from this device').first);
    await tester.pumpAndSettle();
    expect(names(tester).take(4), order);
    expect(find.text('Downloaded'), findsOne);
    final profile =
        verify(() => configs.saveConfig(captureAny())).captured.single
            as AiConfigInferenceProfile;
    expect(profile.transcriptionModelId, 'row-tinyasr-de');
  });

  testWidgets('a download keeps its row and progress when the device changes '
      'its language', (tester) async {
    final download = Completer<String>();
    late void Function(double) report;
    when(
      () => models.install('tinyasr', onProgress: any(named: 'onProgress')),
    ).thenAnswer((call) {
      report = call.namedArguments[#onProgress] as void Function(double);
      return download.future;
    });
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    await pump(tester);
    await tester.tap(find.text('Download').first);
    report(0.5);
    await tester.pump();
    expect(find.text('50%'), findsOne);

    tester.platformDispatcher.localeTestValue = const Locale('de', 'DE');
    // Redraws the list without filtering it.
    await tester.enterText(find.byType(TextField), ' ');
    await tester.pump();
    expect(names(tester).first, 'English');
    expect(find.text('50%'), findsOne);

    download.complete('/models');
    await tester.pumpAndSettle();
  });

  testWidgets('still lists the languages when the files cannot be read', (
    tester,
  ) async {
    when(
      () => models.isAvailable(any()),
    ).thenAnswer((_) async => throw StateError('unreadable'));
    await pump(tester);
    expect(names(tester), hasLength(78));
  });

  testWidgets('finds a language by name and says when there is none', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), ' NORWEGIAN BOKMAL ');
    await tester.pump();
    expect(names(tester), ['Norwegian Bokmål']);
    expect(find.text('Norwegian Bokmål'), findsOne);
    expect(find.text('English'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Klingon');
    await tester.pump();
    expect(find.text('No matches'), findsOne);

    tester
        .widget<AiSettingsSearchBar>(find.byType(AiSettingsSearchBar))
        .onClear!();
    await tester.pump();
    expect(names(tester), hasLength(78));
  });

  testWidgets('downloads a language and makes it selectable', (tester) async {
    when(
      () => models.install('tinyasr', onProgress: any(named: 'onProgress')),
    ).thenAnswer((_) async => '/models');
    await pump(tester);
    expect(find.byType(TinyAsrModelSection), findsOneWidget);
    expect(find.text('35 MB'), findsWidgets);

    await tester.tap(find.text('Download').first);
    await tester.pumpAndSettle();

    final saved =
        verify(() => configs.saveConfig(captureAny())).captured.single
            as AiConfigModel;
    expect(saved.providerModelId, 'tinyasr');
    expect(saved.inferenceProviderId, 'tiny-provider');
    expect(saved.inputModalities, [Modality.audio]);
    expect(saved.outputModalities, [Modality.text]);
    expect(find.text('Downloaded'), findsOneWidget);
  });
}
