import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_writing_controls.dart';

import '../../../ai/test_utils.dart';

void main() {
  AiConfigModel modelOf(String providerModelId) =>
      AiTestDataFactory.createTestModel(
        id: 'model-1',
        inferenceProviderId: 'p-1',
      ).copyWith(providerModelId: providerModelId);
  AiConfigInferenceProvider providerOf(InferenceProviderType type) =>
      AiTestDataFactory.createTestProvider(id: 'p-1', type: type);

  DocumentWriting writing({
    AiConfigModel? model,
    AiConfigInferenceProvider? provider,
    GeminiThinkingMode? defaultThinkingMode,
  }) => (
    skill: null,
    model: model,
    provider: provider,
    defaultModelName: null,
    defaultThinkingMode: defaultThinkingMode,
  );

  final flash = writing(
    model: modelOf('mistral-5-flash'),
    provider: providerOf(InferenceProviderType.mistral),
    defaultThinkingMode: GeminiThinkingMode.high,
  );
  final large = writing(
    model: modelOf('mistral-large-4-0'),
    provider: providerOf(InferenceProviderType.mistral),
  );
  // Lotti sets no thinking for it.
  final plain = writing(
    model: modelOf('claude-sonnet'),
    provider: providerOf(InferenceProviderType.anthropic),
    defaultThinkingMode: GeminiThinkingMode.high,
  );

  group('documentWritingThinkingLevels', () {
    test('are the levels the model takes on its provider', () {
      expect(documentWritingThinkingLevels(flash), [
        GeminiThinkingMode.low,
        GeminiThinkingMode.high,
      ]);
      expect(documentWritingThinkingLevels(large), [
        GeminiThinkingMode.low,
        GeminiThinkingMode.medium,
        GeminiThinkingMode.high,
      ]);
    });

    test('are none for a model whose thinking Lotti does not set', () {
      expect(documentWritingThinkingLevels(plain), isEmpty);
    });

    test('are none while no model is known', () {
      expect(documentWritingThinkingLevels(writing()), isEmpty);
    });

    test('are none for a model on a provider that is not known', () {
      expect(
        documentWritingThinkingLevels(
          writing(model: modelOf('mistral-5-flash')),
        ),
        isEmpty,
      );
    });
  });

  group('documentWritingThinkingChoice', () {
    test('keeps a level the model takes', () {
      expect(
        documentWritingThinkingChoice(large, GeminiThinkingMode.medium),
        GeminiThinkingMode.medium,
      );
    });

    test('drops a level the model does not take', () {
      expect(
        documentWritingThinkingChoice(flash, GeminiThinkingMode.medium),
        isNull,
      );
    });

    test('is none where nothing was chosen', () {
      expect(documentWritingThinkingChoice(flash, null), isNull);
    });
  });

  group('documentWritingThinkingToSend', () {
    test("is the user's choice over the default", () {
      expect(
        documentWritingThinkingToSend(flash, GeminiThinkingMode.low),
        GeminiThinkingMode.low,
      );
    });

    test("is the profile's own level when nothing was chosen", () {
      expect(
        documentWritingThinkingToSend(flash, null),
        GeminiThinkingMode.high,
      );
    });

    test(
      "is the profile's level when the choice is not one the model takes",
      () {
        expect(
          documentWritingThinkingToSend(flash, GeminiThinkingMode.medium),
          GeminiThinkingMode.high,
        );
      },
    );

    test("is the model row's saved level where the profile has none", () {
      expect(
        documentWritingThinkingToSend(large, null),
        large.model!.geminiThinkingMode,
      );
    });

    test('is none for a model whose thinking Lotti does not set', () {
      expect(
        documentWritingThinkingToSend(plain, GeminiThinkingMode.high),
        isNull,
      );
    });
  });
}
