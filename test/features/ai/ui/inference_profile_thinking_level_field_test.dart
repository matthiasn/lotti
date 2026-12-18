import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/ui/inference_profile_thinking_level_field.dart';

void main() {
  const onOff = [GeminiThinkingMode.low, GeminiThinkingMode.high];

  group('thinkingLevelsFor', () {
    for (final (type, id, expected) in [
      (InferenceProviderType.melious, 'deepseek-v4.1-flash-1017', onOff),
      (InferenceProviderType.melious, 'deepseek-v4.1-flash-1214', onOff),
      (InferenceProviderType.melious, 'deepseek-v4.1-flash', onOff),
      (InferenceProviderType.mistral, 'deepseek-v4-1-flash-1017', onOff),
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
}
