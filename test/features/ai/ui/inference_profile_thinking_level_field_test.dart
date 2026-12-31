import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/ui/inference_profile_thinking_level_field.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/widgets/settings/settings_picker_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../widget_test_utils.dart';
import '../test_utils.dart';

void main() {
  const onOff = [GeminiThinkingMode.low, GeminiThinkingMode.high];

  group('thinkingLevelsFor', () {
    for (final (type, id, expected) in [
      (InferenceProviderType.melious, 'deepseek-v4.1-flash-1017', onOff),
      (InferenceProviderType.melious, 'deepseek-v4.1-flash-1214', onOff),
      (InferenceProviderType.melious, 'deepseek-v4.1-flash', onOff),
      (InferenceProviderType.mistral, 'deepseek-v4-1-flash-1017', onOff),
      (InferenceProviderType.lotti, 'deepseek-v4-1-flash-1017', onOff),
      (InferenceProviderType.mistral, 'mistral-medium-3-5', onOff),
      (InferenceProviderType.mistral, 'mistral-5-0-nano', onOff),
      (InferenceProviderType.mistral, 'mistral-5-flash', onOff),
      (
        InferenceProviderType.mistral,
        'mistral-large-4-0',
        [
          GeminiThinkingMode.low,
          GeminiThinkingMode.medium,
          GeminiThinkingMode.high,
        ],
      ),
      (
        InferenceProviderType.gemini,
        'models/gemini-3-flash-preview',
        GeminiThinkingMode.values,
      ),
      // Lotti sets no thinking for these, so the profile offers none.
      // Pro collapses medium to high and minimal to low on the wire.
      (InferenceProviderType.gemini, 'gemini-3.1-pro-preview', onOff),
      (InferenceProviderType.melious, 'glm-5.2', <GeminiThinkingMode>[]),
      (
        InferenceProviderType.melious,
        'deepseek-v4-flash-0731',
        <GeminiThinkingMode>[],
      ),
      (
        InferenceProviderType.gemini,
        'gemini-2.5-flash',
        <GeminiThinkingMode>[],
      ),
      // The same id on another provider is another model.
      (
        InferenceProviderType.ollama,
        'deepseek-v4.1-flash-1017',
        <GeminiThinkingMode>[],
      ),
      (null, 'mistral-large-4-0', <GeminiThinkingMode>[]),
    ]) {
      test('${type?.name} $id takes $expected', () {
        expect(thinkingLevelsFor(type, id), expected);
      });
    }
  });

  group('ProfileThinkingLevelField', () {
    late MockAiConfigRepository repository;
    final mistral = AiTestDataFactory.createTestProvider(
      id: 'p-mistral',
      name: 'Penguin Mistral',
      type: InferenceProviderType.mistral,
    );
    AiConfigModel mistralModel(String id, String providerModelId) =>
        AiConfig.model(
          id: id,
          name: id,
          providerModelId: providerModelId,
          inferenceProviderId: 'p-mistral',
          createdAt: DateTime(2026, 12, 13),
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: true,
        ) as AiConfigModel;
    final picker = mistralModel('m-flash', 'mistral-5-flash');
    final toggle = mistralModel('m-medium', 'mistral-medium-3-5');

    setUp(() {
      repository = MockAiConfigRepository();
      when(
        () => repository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([picker, toggle]));
      when(
        () => repository.watchConfigsByType(AiConfigType.inferenceProvider),
      ).thenAnswer((_) => Stream.value([mistral]));
    });

    Future<List<GeminiThinkingMode>> pump(
      WidgetTester tester, {
      required String modelId,
      required bool enabled,
      bool inCard = false,
      GeminiThinkingMode? level = GeminiThinkingMode.low,
      GeminiThinkingMode? defaultLevel,
    }) async {
      final changes = <GeminiThinkingMode>[];
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ProfileThinkingLevelField(
            modelId: modelId,
            level: level,
            defaultLevel: defaultLevel,
            enabled: enabled,
            inCard: inCard,
            onChanged: changes.add,
          ),
          overrides: [aiConfigRepositoryProvider.overrideWithValue(repository)],
        ),
      );
      await tester.pumpAndSettle();
      return changes;
    }

    testWidgets('a level picker that is off cannot be opened', (tester) async {
      final changes = await pump(tester, modelId: 'm-flash', enabled: false);

      expect(
        tester.widget<SettingsPickerField>(find.byType(SettingsPickerField)),
        isA<SettingsPickerField>().having((f) => f.enabled, 'enabled', false),
      );
      await tester.tap(find.text('Low'));
      await tester.pumpAndSettle();

      expect(find.text('High'), findsNothing);
      expect(changes, isEmpty);
    });

    testWidgets('a level picker that is on opens and reports a pick', (
      tester,
    ) async {
      final changes = await pump(tester, modelId: 'm-flash', enabled: true);

      await tester.tap(find.text('Low'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('High'));
      await tester.pumpAndSettle();

      expect(changes, [GeminiThinkingMode.high]);
    });

    testWidgets('a switch that is off stays as it is, whoever taps it', (
      tester,
    ) async {
      final changes = await pump(tester, modelId: 'm-medium', enabled: false);

      expect(
        tester.widget<DesignSystemToggle>(find.byType(DesignSystemToggle)),
        isA<DesignSystemToggle>().having((t) => t.enabled, 'enabled', false),
      );
      await tester.tap(find.text('Think before answering'));
      await tester.pumpAndSettle();

      expect(changes, isEmpty);
    });

    testWidgets(
      'in a card the switch is set in the card type, with the cost line, and '
      'no space above it',
      (tester) async {
        final changes = await pump(
          tester,
          modelId: 'm-medium',
          enabled: true,
          inCard: true,
        );

        final tokens = tester
            .element(find.text('Think before answering'))
            .designTokens;
        expect(find.byType(ListTile), findsNothing);
        expect(
          tester
              .widget<Text>(find.text('Think before answering'))
              .style
              ?.fontSize,
          tokens.typography.styles.subtitle.subtitle2.fontSize,
        );
        final hint = find.text(
          'Higher levels think longer: better answers, but slower and '
          'costlier.',
        );
        expect(
          tester.widget<Text>(hint).style?.fontSize,
          tokens.typography.styles.others.caption.fontSize,
        );
        // The card spaces its fields: nothing of its own above the row.
        expect(
          tester.getTopLeft(find.byType(GestureDetector).first).dy,
          tester.getTopLeft(find.text('Think before answering')).dy,
        );
        await tester.tap(find.text('Think before answering'));
        await tester.pumpAndSettle();
        expect(changes, [GeminiThinkingMode.high]);
      },
    );

    testWidgets(
      'in a card, a switch that is not picked yet says it is the default',
      (tester) async {
        await pump(
          tester,
          modelId: 'm-medium',
          enabled: true,
          inCard: true,
          level: null,
        );

        expect(find.text('Think before answering · default'), findsOneWidget);
      },
    );

    testWidgets('in a card, a switch that is off cannot be flipped', (
      tester,
    ) async {
      final changes = await pump(
        tester,
        modelId: 'm-medium',
        enabled: false,
        inCard: true,
      );

      await tester.tap(find.text('Think before answering'));
      await tester.pumpAndSettle();

      expect(changes, isEmpty);
    });

    testWidgets(
      'in a card, the picker says what a level costs and marks the default '
      'level, in its value and in the sheet',
      (tester) async {
        final changes = await pump(
          tester,
          modelId: 'm-flash',
          enabled: true,
          inCard: true,
          level: null,
          defaultLevel: GeminiThinkingMode.high,
        );

        expect(
          find.text(
            'Higher levels think longer: better answers, but slower and '
            'costlier.',
          ),
          findsOneWidget,
        );
        expect(find.text('High · default'), findsOneWidget);

        await tester.tap(find.text('High · default'));
        await tester.pumpAndSettle();
        // The sheet marks the same row; the other is plain.
        expect(find.text('High · default'), findsNWidgets(2));
        expect(find.text('Low · default'), findsNothing);
        await tester.tap(find.text('Low').last);
        await tester.pumpAndSettle();

        expect(changes, [GeminiThinkingMode.low]);
      },
    );

    testWidgets('in a card, a level that is picked is not marked default', (
      tester,
    ) async {
      await pump(
        tester,
        modelId: 'm-flash',
        enabled: true,
        inCard: true,
        defaultLevel: GeminiThinkingMode.high,
      );

      expect(find.text('Low'), findsOneWidget);
      expect(find.textContaining('default'), findsNothing);
    });

    testWidgets('outside a card the picker has no cost line or marker', (
      tester,
    ) async {
      await pump(tester, modelId: 'm-flash', enabled: true, level: null);

      expect(find.textContaining('Higher levels'), findsNothing);
      expect(find.textContaining('default'), findsNothing);
    });

    testWidgets('a plain switch keeps the list tile', (tester) async {
      await pump(tester, modelId: 'm-medium', enabled: true);

      expect(find.byType(ListTile), findsOneWidget);
    });

    testWidgets(
      'stays on screen while the model and provider lists reload',
      (tester) async {
        await pump(tester, modelId: 'm-flash', enabled: true, inCard: true);
        final container = ProviderScope.containerOf(
          tester.element(find.text('Thinking level')),
        );
        expect(find.text('Thinking level'), findsOneWidget);
        container
          ..invalidate(aiConfigByTypeControllerProvider(AiConfigType.model))
          ..invalidate(
            aiConfigByTypeControllerProvider(AiConfigType.inferenceProvider),
          );
        // One frame: the lists are loading again, not yet answered.
        await tester.pump();
        expect(find.text('Thinking level'), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.text('Thinking level'), findsOneWidget);
      },
    );

    testWidgets('a switch that is on reports a flip', (tester) async {
      final changes = await pump(tester, modelId: 'm-medium', enabled: true);

      await tester.tap(find.text('Think before answering'));
      await tester.pumpAndSettle();

      expect(changes, [GeminiThinkingMode.high]);
    });
  });
}
