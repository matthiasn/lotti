import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model_watch/model_watch_providers.dart';
import 'package:lotti/features/ai/model_watch/model_watch_service.dart';
import 'package:lotti/features/ai/model_watch/model_watch_state.dart';
import 'package:lotti/features/ai/providers/model_catalog_repository_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/ui/settings/provider/ai_provider_model_watch_section.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/widgets/settings/settings_switch_row.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../mocks/mocks.dart';
import '../../../../../widget_test_utils.dart';

const ValueKey<String> _switchKey = ValueKey('provider-model-watch-switch');
const ValueKey<String> _noticeKey = ValueKey('provider-model-watch-new-models');

KnownModel _model(String id) => KnownModel(
  providerModelId: id,
  name: 'Name of $id',
  inputModalities: const [Modality.text],
  outputModalities: const [Modality.text],
  isReasoningModel: false,
  description: '',
);

WatchedModel _watched(String id, {bool isNew = false, int day = 1}) =>
    WatchedModel(
      id: id,
      name: 'Name of $id',
      firstSeenAt: DateTime(2026, 3, day),
      isNew: isNew,
    );

void main() {
  late MockSettingsDb settingsDb;
  late MockAiConfigRepository configs;
  late FakeMistralInferenceRepository mistral;
  late String? stored;

  /// Answers the read of the stored state; a test swaps it to hold a load.
  late Future<String?> Function() readStored;

  setUp(() async {
    await setUpTestGetIt();
    settingsDb = MockSettingsDb();
    configs = MockAiConfigRepository();
    stored = null;
    readStored = () async => stored;
    mistral = FakeMistralInferenceRepository([
      () async => [_model('small'), _model('large')],
    ]);
    when(
      () => settingsDb.itemByKey(modelWatchSettingsKey),
    ).thenAnswer((_) => readStored());
    when(
      () => settingsDb.saveSettingsItem(modelWatchSettingsKey, any()),
    ).thenAnswer((invocation) async {
      stored = invocation.positionalArguments.last as String;
      return 1;
    });
    when(
      () => configs.getConfigsByType(AiConfigType.inferenceProvider),
    ).thenAnswer(
      (_) async => [
        AiConfig.inferenceProvider(
          id: 'mistral',
          baseUrl: 'https://example.test/v1',
          apiKey: 'key',
          name: 'Mistral',
          createdAt: DateTime(2024, 3, 15),
          inferenceProviderType: InferenceProviderType.mistral,
        ),
      ],
    );
  });
  tearDown(tearDownTestGetIt);

  Future<void> pumpSection(WidgetTester tester) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const Material(child: ProviderModelWatchSection(providerId: 'mistral')),
        overrides: [
          settingsDbProvider.overrideWithValue(settingsDb),
          aiConfigRepositoryProvider.overrideWithValue(configs),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
          mistralInferenceRepositoryProvider.overrideWithValue(mistral),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  SettingsSwitchRow switchRow(WidgetTester tester) =>
      tester.widget<SettingsSwitchRow>(find.byKey(_switchKey));

  ModelWatchState storedState() => decodeModelWatchState(stored);

  /// Stores a watched Mistral with [models], checked a moment ago.
  void storeWatched(List<WatchedModel> models) {
    stored = encodeModelWatchState({
      'mistral': ProviderModelWatch(
        lastCheckedAt: DateTime(2026, 3, 20),
        models: {for (final model in models) model.id: model},
      ),
    });
  }

  group('the switch', () {
    testWidgets('is off and labelled for a provider nobody watches', (
      tester,
    ) async {
      await pumpSection(tester);

      expect(switchRow(tester).value, isFalse);
      expect(switchRow(tester).enabled, isTrue);
      expect(find.text('Tell me about new models'), findsOneWidget);
      expect(find.byKey(_noticeKey), findsNothing);
    });

    testWidgets('is on for a watched provider', (tester) async {
      storeWatched([_watched('small')]);

      await pumpSection(tester);

      expect(switchRow(tester).value, isTrue);
    });

    testWidgets('takes no taps until the stored choice has been read', (
      tester,
    ) async {
      final gate = Completer<String?>();
      readStored = () => gate.future;

      await pumpSection(tester);

      expect(switchRow(tester).enabled, isFalse);
      await tester.tap(find.byKey(_switchKey));
      await tester.pump();
      verifyNever(() => settingsDb.saveSettingsItem(any(), any()));

      storeWatched([_watched('small')]);
      gate.complete(stored);
      await tester.pump();
      await tester.pump();

      expect(switchRow(tester).enabled, isTrue);
      expect(switchRow(tester).value, isTrue);
    });

    testWidgets('takes no taps and shows nothing new while the stored choice '
        'cannot be read', (tester) async {
      storeWatched([_watched('large', isNew: true)]);
      readStored = () async => throw StateError('disk');

      await pumpSection(tester);

      expect(switchRow(tester).enabled, isFalse);
      expect(switchRow(tester).value, isFalse);
      expect(find.byKey(_noticeKey), findsNothing);
      await tester.tap(find.byKey(_switchKey));
      await tester.pump();
      verifyNever(() => settingsDb.saveSettingsItem(any(), any()));
    });

    testWidgets('turned on, watches the provider and takes what it lists '
        'now as the baseline — nothing is new', (tester) async {
      await pumpSection(tester);

      await tester.tap(find.byKey(_switchKey));
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(switchRow(tester).value, isTrue);
      expect(mistral.calls, hasLength(1));
      final watch = storedState()['mistral']!;
      expect(watch.models.keys, unorderedEquals(['small', 'large']));
      expect(watch.newModels, isEmpty);
      expect(find.byKey(_noticeKey), findsNothing);
    });

    testWidgets('turned off, forgets the provider and its notice', (
      tester,
    ) async {
      storeWatched([_watched('small'), _watched('large', isNew: true)]);
      await pumpSection(tester);
      expect(find.byKey(_noticeKey), findsOneWidget);

      await tester.tap(find.byKey(_switchKey));
      await tester.pump();
      await tester.pump();

      expect(switchRow(tester).value, isFalse);
      expect(storedState(), isEmpty);
      expect(find.byKey(_noticeKey), findsNothing);
      expect(mistral.calls, isEmpty);
    });
  });

  group('the new-models notice', () {
    testWidgets('counts the new models and names them, newest first — and '
        'leaves the ones already seen out', (tester) async {
      storeWatched([
        _watched('small'),
        _watched('medium', isNew: true, day: 5),
        _watched('large', isNew: true, day: 9),
      ]);

      await pumpSection(tester);

      expect(find.text('2 new models'), findsOneWidget);
      expect(find.text('Name of large, Name of medium'), findsOneWidget);
      expect(find.textContaining('Name of small'), findsNothing);
    });

    testWidgets('uses the singular for one model', (tester) async {
      storeWatched([_watched('large', isNew: true)]);

      await pumpSection(tester);

      expect(find.text('1 new model'), findsOneWidget);
      expect(find.text('Name of large'), findsOneWidget);
    });

    testWidgets('"Mark as seen" clears it, keeps the provider watched and '
        'keeps the models on record', (tester) async {
      storeWatched([_watched('small'), _watched('large', isNew: true)]);
      await pumpSection(tester);

      await tester.tap(find.text('Mark as seen'));
      await tester.pump();
      await tester.pump();

      expect(find.byKey(_noticeKey), findsNothing);
      expect(switchRow(tester).value, isTrue);
      final watch = storedState()['mistral']!;
      expect(watch.models.keys, unorderedEquals(['small', 'large']));
      expect(watch.newModels, isEmpty);
    });
  });

  testWidgets('stays put while the state reloads: the switch keeps its '
      'position and the notice its element', (tester) async {
    storeWatched([_watched('large', isNew: true)]);
    await pumpSection(tester);
    final noticeBefore = tester.element(find.byKey(_noticeKey));

    final gate = Completer<String?>();
    readStored = () => gate.future;
    final container =
        ProviderScope.containerOf(
            tester.element(find.byType(ProviderModelWatchSection)),
          )
          ..invalidate(modelWatchServiceProvider)
          ..invalidate(modelWatchControllerProvider);
    await tester.pump();
    await tester.pump();

    expect(container.read(modelWatchControllerProvider).isLoading, isTrue);
    expect(switchRow(tester).value, isTrue);
    expect(switchRow(tester).enabled, isTrue);
    expect(tester.element(find.byKey(_noticeKey)), same(noticeBefore));
    expect(find.text('Name of large'), findsOneWidget);

    gate.complete(stored);
    await tester.pump();
    await tester.pump();

    expect(tester.element(find.byKey(_noticeKey)), same(noticeBefore));
  });
}
