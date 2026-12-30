import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Presentation helpers for [InferenceProviderType] — localized labels, the
/// settings icon, and provider-specific request quirks.
extension InferenceProviderTypeExtension on InferenceProviderType {
  /// Localized human-readable name for this provider (e.g. "OpenAI",
  /// "Gemini"). Requires a [BuildContext] to reach the l10n messages.
  String displayName(BuildContext context) => localizedName(context.messages);

  /// [displayName] for copy written where there is no [BuildContext] — a
  /// stored banner — from the [messages] of the locale it is written in.
  String localizedName(AppLocalizations messages) {
    switch (this) {
      case InferenceProviderType.alibaba:
        return messages.aiProviderAlibabaName;
      case InferenceProviderType.anthropic:
        return messages.aiProviderAnthropicName;
      case InferenceProviderType.elevenLabs:
        return messages.aiProviderElevenLabsName;
      case InferenceProviderType.gemini:
        return messages.aiProviderGeminiName;
      case InferenceProviderType.genericOpenAi:
        return messages.aiProviderGenericOpenAiName;
      case InferenceProviderType.lotti:
        return messages.aiProviderLottiName;
      case InferenceProviderType.melious:
        return messages.aiProviderMeliousName;
      case InferenceProviderType.mistral:
        return messages.aiProviderMistralName;
      case InferenceProviderType.omlx:
        return messages.aiProviderOmlxName;
      case InferenceProviderType.openAi:
        return messages.aiProviderOpenAiName;
      case InferenceProviderType.nebiusAiStudio:
        return messages.aiProviderNebiusAiStudioName;
      case InferenceProviderType.openRouter:
        return messages.aiProviderOpenRouterName;
      case InferenceProviderType.ollama:
        return messages.aiProviderOllamaName;
      case InferenceProviderType.sherpa:
        return messages.aiProviderSherpaName;
      case InferenceProviderType.tinyAsr:
        return messages.aiProviderTinyAsrName;
      case InferenceProviderType.whisper:
        return messages.aiProviderWhisperName;
      case InferenceProviderType.voxtral:
        return messages.aiProviderVoxtralName;
    }
  }

  /// Material icon used to represent this provider in legacy settings rows.
  /// (The v2 cards use `aiProviderIcon` from `ai_provider_visual.dart`.)
  IconData get icon {
    switch (this) {
      case InferenceProviderType.alibaba:
        return LottiIcons.cloud;
      case InferenceProviderType.anthropic:
        return LottiIcons.aiSpark;
      case InferenceProviderType.openAi:
        return LottiIcons.reasoning;
      case InferenceProviderType.elevenLabs:
        return LottiIcons.volume;
      case InferenceProviderType.gemini:
        return LottiIcons.gem;
      case InferenceProviderType.lotti:
        return LottiIcons.aiSpark;
      case InferenceProviderType.melious:
        return LottiIcons.eco;
      case InferenceProviderType.mistral:
        return LottiIcons.voice;
      case InferenceProviderType.omlx:
        return LottiIcons.memory;
      case InferenceProviderType.openRouter:
        return LottiIcons.hub;
      case InferenceProviderType.ollama:
        return LottiIcons.computer;
      case InferenceProviderType.genericOpenAi:
        return LottiIcons.cloud;
      case InferenceProviderType.nebiusAiStudio:
        return LottiIcons.rocket;
      case InferenceProviderType.sherpa:
      case InferenceProviderType.tinyAsr:
      case InferenceProviderType.whisper:
        return LottiIcons.mic;
      case InferenceProviderType.voxtral:
        return LottiIcons.waveform;
    }
  }

  /// Whether this provider requires audio data wrapped in a data URI
  /// (`data:;base64,...`) instead of raw base64.
  ///
  /// DashScope (Alibaba) requires this format with an intentionally empty
  /// MIME type. See: https://github.com/pydantic/pydantic-ai/issues/3530
  bool get requiresDataUriForAudio => this == InferenceProviderType.alibaba;
}
