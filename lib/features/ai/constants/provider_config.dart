import 'package:lotti/classes/ai/ai_config.dart';

/// Configuration constants for different inference providers
///
/// This class provides default configurations for various AI inference providers,
/// including base URLs, display names, and API key requirements.
///
/// Security Note: Local keyless providers (Ollama, Whisper, Voxtral, sherpa)
/// use localhost/embedded runtimes and don't require API keys, making
/// them suitable for privacy-focused applications. Local OpenAI-compatible
/// providers such as oMLX may still require an API key depending on the server
/// configuration.
abstract final class ProviderConfig {
  /// Default base URLs for each provider type
  ///
  /// These URLs are used as defaults when creating new provider configurations.
  /// Users can override these URLs in their provider settings.
  static const Map<InferenceProviderType, String> defaultBaseUrls = {
    InferenceProviderType.alibaba:
        'https://dashscope-intl.aliyuncs.com/compatible-mode/v1',
    InferenceProviderType.elevenLabs: 'https://api.elevenlabs.io/v1',
    InferenceProviderType.gemini:
        'https://generativelanguage.googleapis.com/v1beta/openai',
    InferenceProviderType.genericOpenAi: 'http://localhost:8002/v1',
    // The account service of this build, which only the sign-in knows.
    InferenceProviderType.lotti: '',
    InferenceProviderType.melious: 'https://api.melious.ai/v1',
    InferenceProviderType.mistral: 'https://api.mistral.ai/v1',
    InferenceProviderType.nebiusAiStudio: 'https://api.studio.nebius.com/v1',
    InferenceProviderType.omlx: 'http://127.0.0.1:8003/v1',
    InferenceProviderType.ollama: 'http://localhost:11434',
    InferenceProviderType.openAi: 'https://api.openai.com/v1',
    InferenceProviderType.anthropic: 'https://api.anthropic.com/v1',
    InferenceProviderType.openRouter: 'https://openrouter.ai/api/v1',
    InferenceProviderType.voxtral: 'http://localhost:11344',
    InferenceProviderType.whisper: 'http://localhost:8084',
    InferenceProviderType.sherpa: '',
    InferenceProviderType.tinyAsr: '',
  };

  /// Default names for each provider type
  ///
  /// These names are displayed in the UI when creating or editing provider configurations.
  static const Map<InferenceProviderType, String> defaultNames = {
    InferenceProviderType.alibaba: 'Alibaba Cloud (Qwen)',
    InferenceProviderType.elevenLabs: 'ElevenLabs',
    InferenceProviderType.gemini: 'Gemini',
    InferenceProviderType.genericOpenAi: 'AI Proxy (local)',
    InferenceProviderType.lotti: 'Lotti AI',
    InferenceProviderType.melious: 'Melious.ai',
    InferenceProviderType.mistral: 'Mistral',
    InferenceProviderType.nebiusAiStudio: 'Nebius AI Studio',
    InferenceProviderType.omlx: 'oMLX (local)',
    InferenceProviderType.ollama: 'Ollama (local)',
    InferenceProviderType.openAi: 'OpenAI',
    InferenceProviderType.anthropic: 'Anthropic',
    InferenceProviderType.openRouter: 'OpenRouter',
    InferenceProviderType.voxtral: 'Voxtral (local)',
    InferenceProviderType.whisper: 'Whisper (local)',
    InferenceProviderType.sherpa: 'sherpa-onnx',
    InferenceProviderType.tinyAsr: 'TinyASR',
  };

  /// Provider types that don't require an API key
  ///
  /// These providers run locally and don't require authentication.
  /// They are suitable for privacy-focused applications.
  static const Set<InferenceProviderType> noApiKeyRequired = {
    InferenceProviderType.ollama,
    InferenceProviderType.voxtral,
    InferenceProviderType.whisper,
    InferenceProviderType.sherpa,
    InferenceProviderType.tinyAsr,
  };

  /// Provider types that expose a live, searchable model catalog.
  ///
  /// These providers return rich `/models` metadata (capabilities, modalities)
  /// that is mapped into installable model rows in the settings UI, instead of
  /// relying solely on the small curated `knownModelsByProvider` fallback list.
  static const Set<InferenceProviderType> dynamicCatalogProviders = {
    InferenceProviderType.gemini,
    InferenceProviderType.melious,
    InferenceProviderType.mistral,
    InferenceProviderType.omlx,
    InferenceProviderType.openAi,
  };

  /// Embedded inference has no server endpoint.
  static bool usesBaseUrl(InferenceProviderType type) => !type.isEmbedded;

  /// Get the default base URL for a provider type
  ///
  /// Returns an empty string if the provider type is not configured.
  static String getDefaultBaseUrl(InferenceProviderType type) {
    return defaultBaseUrls[type] ?? '';
  }

  /// Get the default name for a provider type
  ///
  /// Returns an empty string if the provider type is not configured.
  static String getDefaultName(InferenceProviderType type) {
    return defaultNames[type] ?? '';
  }

  /// Check if a provider type requires an API key
  ///
  /// Local providers (Ollama, Whisper) don't require API keys.
  static bool requiresApiKey(InferenceProviderType type) {
    return !noApiKeyRequired.contains(type);
  }

  /// Whether a provider type exposes a live, searchable model catalog.
  static bool supportsDynamicCatalog(InferenceProviderType type) {
    return dynamicCatalogProviders.contains(type);
  }

  /// Whether [provider] runs on this device: the embedded runtime, or an
  /// endpoint on this machine's loopback address. Decided from the endpoint
  /// a call is sent to, never from whether the provider needs a key — an
  /// Ollama can sit on another machine, and an oMLX on this one needs a key.
  static bool runsOnThisDevice(AiConfigInferenceProvider provider) {
    if (provider.inferenceProviderType.isEmbedded) {
      return true;
    }
    // A debug build may reach the account service on this machine, but the
    // model behind it is Mistral's.
    if (provider.inferenceProviderType == InferenceProviderType.lotti) {
      return false;
    }
    final host = Uri.tryParse(provider.baseUrl.trim())?.host.toLowerCase();
    return host == 'localhost' ||
        host == '::1' ||
        host == '[::1]' ||
        (host != null && host.startsWith('127.'));
  }
}

/// Connectivity check for a saved provider row.
extension AiConfigInferenceProviderUsability on AiConfigInferenceProvider {
  /// Whether this provider is usable for inference.
  ///
  /// True if either the API key is set, or the provider type does not require
  /// one (local providers like Ollama) AND — for types that talk to an HTTP
  /// base URL — the base URL itself is set. A local provider with a cleared
  /// base URL cannot actually connect, so it is not considered usable.
  bool get isUsable =>
      inferenceProviderType.isEmbedded ||
      apiKey.trim().isNotEmpty ||
      (!ProviderConfig.requiresApiKey(inferenceProviderType) &&
          baseUrl.trim().isNotEmpty);
}
