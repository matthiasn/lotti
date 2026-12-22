import 'dart:async';

import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/repository/gemini_thinking_config.dart';
import 'package:openai_dart/openai_dart.dart';

/// Stateless request/stream helpers shared by the cloud-inference generate
/// collaborators (`CloudInferenceGenerate` and `CloudInferenceGenerateMore`).
///
/// Extracted from `CloudInferenceRepository`'s former base mixin so the shared
/// OpenAI request shaping, Anthropic-ping filtering, and Gemini thinking
/// mapping live in one independently testable unit. Holds no state and takes no
/// dependencies, so a single instance is injected into both generate
/// collaborators.
class CloudInferenceRequestHelpers {
  const new();

  /// An OpenAI-compatible client for [baseUrl]. An empty [apiKey] (a local
  /// provider) sends no Authorization header rather than a blank bearer.
  OpenAIClient createClient({
    required String baseUrl,
    required String apiKey,
  }) => OpenAIClient(
    config: OpenAIConfig(
      baseUrl: baseUrl,
      authProvider: apiKey.isEmpty ? null : ApiKeyProvider(apiKey),
    ),
  );

  /// GPT-5.1 and later refuse `minimal`. They do not think unless asked, so
  /// leaving the effort out gives what `minimal` is after.
  static final _rejectsMinimalEffort = RegExp(r'^(openai/)?gpt-5\.\d');

  /// Set [streamingBaseUrl] only for streaming chat completions. A custom
  /// OpenAI-compatible endpoint may reject stream_options, even when the
  /// user selected the OpenAI provider type. Never probe by replaying a call.
  ChatCompletionCreateRequest createBaseRequest({
    required List<ChatMessage> messages,
    required String model,
    String? streamingBaseUrl,
    double? temperature,
    int? maxCompletionTokens,
    int? maxTokens,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    ReasoningEffort? reasoningEffort,
  }) {
    final ToolChoice? effectiveToolChoice;
    if (toolChoice != null) {
      effectiveToolChoice = toolChoice;
    } else if (tools != null && tools.isNotEmpty) {
      effectiveToolChoice = ToolChoice.auto();
    } else {
      effectiveToolChoice = null;
    }

    final openAi =
        ProviderConfig.defaultBaseUrls[InferenceProviderType.openAi]!;
    final requestUsage =
        streamingBaseUrl == openAi || streamingBaseUrl == '$openAi/';
    return ChatCompletionCreateRequest(
      streamOptions: requestUsage
          ? const StreamOptions(includeUsage: true)
          : null,
      messages: messages,
      model: model,
      temperature: temperature,
      maxCompletionTokens: maxCompletionTokens,
      maxTokens: maxTokens,
      reasoningEffort:
          reasoningEffort == ReasoningEffort.minimal &&
              _rejectsMinimalEffort.hasMatch(model)
          ? null
          : reasoningEffort,
      tools: tools,
      toolChoice: effectiveToolChoice,
    );
  }

  /// Filters out Anthropic ping messages from the stream, silently: a ping is
  /// a keep-alive that carries no data, so it parses to an event with neither
  /// choices nor usage.
  Stream<ChatStreamEvent> filterAnthropicPings(
    Stream<ChatStreamEvent> stream, {
    void Function()? onClose,
  }) {
    late StreamController<ChatStreamEvent> controller;
    StreamSubscription<ChatStreamEvent>? subscription;
    var closed = false;
    void closeResource() {
      if (closed) return;
      closed = true;
      onClose?.call();
    }

    controller = StreamController<ChatStreamEvent>(
      onListen: () {
        subscription = stream.listen(
          (event) {
            if (event.choices != null || event.usage != null) {
              controller.add(event);
            }
          },
          onError: controller.addError,
          onDone: () {
            closeResource();
            unawaited(controller.close());
          },
        );
      },
      onCancel: () {
        closeResource();
        return subscription?.cancel();
      },
      onPause: () => subscription?.pause(),
      onResume: () => subscription?.resume(),
    );

    return controller.stream;
  }

  GeminiThinkingConfig resolveGeminiThinkingConfig({
    GeminiThinkingMode? mode,
  }) {
    final base = GeminiThinkingConfig.fromMode(
      mode ?? GeminiThinkingMode.low,
    );

    // Always capture thoughts for thinking-capable models (budget != 0) so
    // they're available in the AI response modal's Thoughts tab. The chat UI
    // still decides whether inline thinking is displayed.
    return GeminiThinkingConfig(
      thinkingBudget: base.thinkingBudget,
      thinkingMode: base.thinkingMode,
      includeThoughts: base.thinkingBudget != 0,
    );
  }

  /// Maps a [GeminiThinkingMode] to the OpenAI-compatible `reasoning_effort`
  /// value for [model], collapsing modes that the model does not support
  /// (non-Flash Gemini 3 only accepts low/high) via
  /// [GeminiThinkingConfig.effectiveMode].
  ReasoningEffort geminiReasoningEffort(
    String model,
    GeminiThinkingMode mode,
  ) {
    return switch (GeminiThinkingConfig.effectiveMode(model, mode)) {
      GeminiThinkingMode.minimal => ReasoningEffort.minimal,
      GeminiThinkingMode.low => ReasoningEffort.low,
      GeminiThinkingMode.medium => ReasoningEffort.medium,
      GeminiThinkingMode.high => ReasoningEffort.high,
    };
  }
}
