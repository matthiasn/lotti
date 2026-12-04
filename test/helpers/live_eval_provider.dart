import 'dart:io';

import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';

/// The provider a live eval sends its inference to, read from the
/// environment the same way by every harness — and written the same way by
/// LottiGym (`tool/lotti_gym.py --provider`), so a suite runs against
/// Melious, Mistral or any other provider without a line of its own.
///
/// Each setting is taken from the first place that names it:
///
/// | Setting | 1. the harness | 2. every harness | 3. the provider's own |
/// |---|---|---|---|
/// | type | `<PREFIX>_PROVIDER_TYPE` | `LOTTI_EVAL_PROVIDER_TYPE` | [defaultType] |
/// | base URL | `<PREFIX>_BASE_URL` | `LOTTI_EVAL_BASE_URL` | `<TYPE>_BASE_URL`, then its default |
/// | key | `<PREFIX>_API_KEY` | `LOTTI_EVAL_API_KEY` | `<TYPE>_API_KEY` |
///
/// `<TYPE>` is the provider type in upper snake case: `MELIOUS`, `MISTRAL`,
/// `OMLX`, `OPEN_ROUTER`. A type that is not an [InferenceProviderType]
/// throws, naming the variable it came from; a key that is nowhere is the
/// empty string, which a keyless local server takes and a hosted one
/// refuses.
AiConfigInferenceProvider liveEvalProvider(
  String prefix, {
  InferenceProviderType defaultType = InferenceProviderType.melious,
  Map<String, String>? environment,
}) {
  final env = environment ?? Platform.environment;
  String? set(String name) {
    final value = env[name]?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  var type = defaultType;
  for (final name in ['${prefix}_PROVIDER_TYPE', 'LOTTI_EVAL_PROVIDER_TYPE']) {
    final named = set(name);
    if (named == null) continue;
    type =
        InferenceProviderType.values.asNameMap()[named] ??
        (throw FormatException('Unknown $name "$named".'));
    break;
  }
  final own = type.name
      .replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]}')
      .toUpperCase();
  return AiConfigInferenceProvider(
    id: 'live-eval-${type.name}',
    name: 'Live eval (${type.name})',
    baseUrl:
        set('${prefix}_BASE_URL') ??
        set('LOTTI_EVAL_BASE_URL') ??
        set('${own}_BASE_URL') ??
        ProviderConfig.defaultBaseUrls[type]!,
    apiKey:
        set('${prefix}_API_KEY') ??
        set('LOTTI_EVAL_API_KEY') ??
        set('${own}_API_KEY') ??
        '',
    inferenceProviderType: type,
    createdAt: DateTime(2026, 12, 4),
  );
}

/// Whether [provider] has no key although its type needs one. A local
/// provider that takes none, such as Ollama, is never missing it.
bool liveEvalKeyMissing(AiConfigInferenceProvider provider) =>
    provider.apiKey.isEmpty &&
    ProviderConfig.requiresApiKey(provider.inferenceProviderType);
