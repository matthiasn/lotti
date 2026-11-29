import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/ai/model/gemini_tool_call.dart';
import 'package:lotti/features/ai/repository/gemini_chunk_factories.dart';
import 'package:lotti/features/ai/repository/gemini_image_generation.dart';
import 'package:lotti/features/ai/repository/gemini_inference_payloads.dart';
import 'package:lotti/features/ai/repository/gemini_multiturn_inference.dart';
import 'package:lotti/features/ai/repository/gemini_payload_processing.dart';
import 'package:lotti/features/ai/repository/gemini_stream_parser.dart';
import 'package:lotti/features/ai/repository/gemini_stream_sender.dart';
import 'package:lotti/features/ai/repository/gemini_thinking_config.dart';
import 'package:lotti/features/ai/repository/gemini_utils.dart';
import 'package:lotti/features/ai/util/image_processing_utils.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';

export 'package:lotti/features/ai/repository/gemini_inference_payloads.dart'
    show GeneratedImage;

/// Gemini inference over raw HTTP with OpenAI-compatible streaming output.
///
/// What this repository does:
/// - Calls Gemini's `:streamGenerateContent` REST endpoint directly using
///   the base URL and API key from the selected `AiConfigInferenceProvider`.
/// - Translates Gemini responses (including thinking parts and function
///   calls) into OpenAI-compatible `CreateChatCompletionStreamResponse` deltas
///   so the rest of the app can consume a uniform format.
/// - Implements robust, allocation-friendly parsing of mixed streaming
///   formats (NDJSON, SSE `data:` lines, and JSON array framing) without
///   relying on line boundaries.
/// - Handles "thinking" parts: all Gemini 2.5+ models (including Flash)
///   support thinking. When `includeThoughts=true`, emits a single
///   consolidated `<think>` block before visible content.
/// - Emits OpenAI-style tool-call chunks for Gemini `functionCall` parts and
///   ensures unique, stable IDs (`tool_#`) and indices for accumulation.
/// - Captures thought signatures from Gemini 3 function calls for potential
///   multi-turn conversation support.
/// - Parses `usageMetadata` from responses and emits usage statistics
///   (prompt tokens, completion tokens, thought tokens) in the final chunk.
/// - Provides a non-streaming fallback (`:generateContent`) that runs only
///   if the streaming path produced no events; the fallback compacts all
///   thinking, visible text, and tool calls into at most three deltas
///   (thinking, text, tools) to avoid empty responses.
///
/// The adapter is intentionally small and self-contained and uses
/// [GeminiUtils] for URI and request body construction and for minimal
/// framing cleanup.
class GeminiInferenceRepository {
  GeminiInferenceRepository({
    required DomainLogger domainLogger,
    http.Client? httpClient,
  }) : this._(httpClient ?? http.Client(), domainLogger);

  GeminiInferenceRepository._(http.Client httpClient, DomainLogger domainLogger)
    : _httpClient = httpClient,
      _domainLogger = domainLogger,
      _streamSender = GeminiStreamSender(
        httpClient: httpClient,
        domainLogger: domainLogger,
      );

  final http.Client _httpClient;

  /// Records requests, stream caps and fallback failures.
  final DomainLogger _domainLogger;
  final GeminiStreamSender _streamSender;

  // -------------------------------------------------------------------------
  // Configuration constants
  // -------------------------------------------------------------------------

  /// Safety cap on total characters emitted during streaming (1 million).
  ///
  /// This prevents runaway responses from consuming excessive memory or
  /// causing UI performance issues. When reached, the stream terminates
  /// early with a log message. This is a safety mechanism, not a typical
  /// limit—most responses are far smaller.
  static const int kMaxStreamingChars = 1000000;

  /// Timeout for non-streaming (fallback) requests.
  /// Longer than streaming since we wait for the complete response.
  static const Duration kNonStreamingTimeout = Duration(seconds: 60);

  /// Generates text via Gemini's streaming API with thinking and function-calling support.
  ///
  /// Parameters:
  /// - `prompt`: user content to send to the model.
  /// - `model`: Gemini model ID (e.g. `gemini-2.5-pro` or `gemini-2.5-flash`).
  /// - `temperature`: sampling temperature forwarded to Gemini.
  /// - `thinkingConfig`: budget and policy controlling whether thinking is surfaced.
  /// - `provider`: contains base URL and API key.
  /// - `systemMessage`: optional system instruction.
  /// - `maxCompletionTokens`: model-specific token cap.
  /// - `tools`: OpenAI-style function tools mapped to Gemini function declarations.
  /// - `toolChoice`: Optional OpenAI-style tool-selection override mapped to
  ///   Gemini's native function-calling config.
  /// - `signatureCollector`: optional collector for capturing thought signatures
  ///   from Gemini 3 function calls (for multi-turn conversations).
  ///
  /// Returns a stream of OpenAI-compatible deltas. The stream may emit:
  /// 1) a single `<think>` block (when `includeThoughts=true`),
  /// 2) visible text chunks,
  /// 3) tool-call chunks with unique IDs/indices for accumulation, and
  /// 4) a final chunk with usage statistics (tokens consumed).
  ///
  /// If the streaming call completes without emitting anything, a
  /// non-streaming fallback is invoked to avoid an empty response bubble.
  Stream<CreateChatCompletionStreamResponse> generateText({
    required String prompt,
    required String model,
    required double temperature,
    required GeminiThinkingConfig thinkingConfig,
    required AiConfigInferenceProvider provider,
    String? systemMessage,
    int? maxCompletionTokens,
    List<ChatCompletionTool>? tools,
    ChatCompletionToolChoiceOption? toolChoice,
    ThoughtSignatureCollector? signatureCollector,
  }) async* {
    final uri = GeminiUtils.buildStreamGenerateContentUri(
      baseUrl: provider.baseUrl,
      model: model,
    );
    final endpoint = GeminiUtils.redactedEndpoint(uri);

    final body = GeminiUtils.buildRequestBody(
      prompt: prompt,
      temperature: temperature,
      thinkingConfig: thinkingConfig,
      systemMessage: systemMessage,
      modelId: model,
      maxTokens: maxCompletionTokens,
      tools: tools,
      toolChoice: toolChoice,
    );

    _domainLogger.log(
      LogDomain.ai,
      'Gemini streamGenerateContent request to: $endpoint',
      subDomain: 'GeminiInferenceRepository',
    );

    http.Request buildStreamRequest() {
      return http.Request('POST', uri)
        ..headers.addAll(
          GeminiUtils.buildRequestHeaders(
            apiKey: provider.apiKey,
            accept: 'application/x-ndjson, application/json, text/event-stream',
          ),
        )
        ..body = jsonEncode(body);
    }

    final streamed = await _streamSender.send(
      buildRequest: buildStreamRequest,
      context:
          'Gemini streamGenerateContent (model=$model, endpoint=$endpoint)',
    );
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      final bytes = await streamed.stream.toBytes();
      final reason = utf8.decode(bytes);
      throw Exception(
        'Gemini streaming error ${streamed.statusCode} for model "$model" at '
        '$endpoint: $reason. '
        'If rate-limited (429), wait and retry.',
      );
    }

    final now = DateTime.now();
    final idPrefix = 'gemini-${now.millisecondsSinceEpoch}';
    final created = now.millisecondsSinceEpoch ~/ 1000;

    final thinkingBuffer = StringBuffer();
    var inThinking = false;
    var answerStarted = false;

    // Robust NDJSON/SSE parser (extracted utility)
    final parser = GeminiStreamParser();
    var emittedAny = false;
    var thinkingChars = 0;
    var visibleChars = 0;
    var totalCharsEmitted = 0;
    var toolCallIndex = 0; // ensure unique IDs/indices across tool calls
    // Track usage metadata from Gemini response
    int? promptTokens;
    int? candidatesTokens;
    int? thoughtsTokens;
    int? cachedTokens;
    // Whether Gemini stopped the candidate at its output-token limit.
    var cutAtTokenLimit = false;
    await for (final chunk in streamed.stream.transform(utf8.decoder)) {
      // Use extracted incremental parser to decode mixed-framing chunks
      {
        final objs = parser.addChunk(chunk);
        for (final obj in objs) {
          if (geminiCutAtTokenLimit(obj)) cutAtTokenLimit = true;
          // Parse usageMetadata if present (Gemini includes this at root level)
          final usage = obj['usageMetadata'];
          if (usage is Map<String, dynamic>) {
            promptTokens = usage['promptTokenCount'] as int? ?? promptTokens;
            candidatesTokens =
                usage['candidatesTokenCount'] as int? ?? candidatesTokens;
            thoughtsTokens =
                usage['thoughtsTokenCount'] as int? ?? thoughtsTokens;
            cachedTokens =
                usage['cachedContentTokenCount'] as int? ?? cachedTokens;
          }

          final candidates = obj['candidates'];
          if (candidates is! List || candidates.isEmpty) {
            continue;
          }
          final first = candidates.first;
          final content = first is Map<String, dynamic>
              ? first['content']
              : null;
          if (content is! Map<String, dynamic>) {
            continue;
          }
          final parts = content['parts'];
          if (parts is! List) {
            continue;
          }

          for (final p in parts) {
            if (p is! Map<String, dynamic>) continue;

            // Accumulate thinking parts (if present and requested).
            // Gemini marks thoughts with a boolean `thought: true` and the
            // actual text in `text`.
            final isThought = p['thought'] == true;
            if (isThought) {
              // Include thoughts when requested and only before the visible
              // answer has started. Gemini 2.5+ Flash supports thinking.
              if (!answerStarted && thinkingConfig.includeThoughts) {
                final t = p['text'];
                if (t is String && t.isNotEmpty) {
                  inThinking = true;
                  // Enforce cap during accumulation
                  final remaining =
                      kMaxStreamingChars -
                      (thinkingBuffer.length + visibleChars);
                  if (remaining > 0) {
                    final toAdd = t.length > remaining ? remaining : t.length;
                    thinkingBuffer.write(t.substring(0, toAdd));
                    thinkingChars += toAdd;
                  }
                }
              }
              continue;
            }

            // Emit thinking block once we transition to regular text/content
            if (inThinking) {
              emittedAny = true;
              yield createThinkingChunk(
                id: idPrefix,
                created: created,
                model: model,
                thinking: thinkingBuffer.toString(),
              );
              thinkingBuffer.clear();
              inThinking = false;
            }

            // Regular text part
            final text = p['text'];
            if (text is String && text.isNotEmpty) {
              answerStarted = true;
              emittedAny = true;
              visibleChars += text.length;
              totalCharsEmitted = visibleChars + thinkingChars;
              yield createTextChunk(
                id: idPrefix,
                created: created,
                model: model,
                text: text,
              );
              if (totalCharsEmitted >= kMaxStreamingChars) {
                _domainLogger.log(
                  LogDomain.ai,
                  'Max streaming char cap reached ($kMaxStreamingChars). '
                  'Terminating stream early.',
                  subDomain: 'GeminiInferenceRepository',
                  level: InsightLevel.warn,
                );
                return; // end generator and cancel stream
              }
              continue;
            }

            // Function call (tool) - see extractThoughtSignature() for signature handling
            if (p['functionCall'] is Map<String, dynamic>) {
              final fc = p['functionCall'] as Map<String, dynamic>;
              final name = fc['name']?.toString() ?? '';
              final args = jsonEncode(fc['args'] ?? {});

              emittedAny = true;
              final currentIndex = toolCallIndex++;
              // Single-turn is always turn 0
              final toolCallId = 'tool_turn0_$currentIndex';

              captureSignatureIfPresent(
                domainLogger: _domainLogger,
                part: p,
                toolCallId: toolCallId,
                functionName: name,
                toolCallIndex: currentIndex,
                signatureCollector: signatureCollector,
              );

              yield createToolCallChunk(
                id: idPrefix,
                created: created,
                model: model,
                index: currentIndex,
                toolCallId: toolCallId,
                name: name,
                arguments: args,
              );
            }
          }
        }
        continue; // next network chunk
      }
    }

    // Flush any remaining thinking at end of stream
    if (inThinking && thinkingBuffer.isNotEmpty) {
      emittedAny = true;
      yield createThinkingChunk(
        id: idPrefix,
        created: created,
        model: model,
        thinking: thinkingBuffer.toString(),
      );
    }

    // The finish belongs to the completion that supplied the output. When
    // the stream emitted nothing the fallback below supplies it, and reports
    // its own: a stream that spent its limit thinking must not mark a
    // fallback answer that ran to its end as cut.
    if (emittedAny && cutAtTokenLimit) {
      yield createLengthFinishChunk(
        id: idPrefix,
        created: created,
        model: model,
      );
    }

    // Emit final response with usage metadata if available
    if (promptTokens != null || candidatesTokens != null) {
      yield createUsageChunk(
        id: idPrefix,
        created: created,
        model: model,
        promptTokens: promptTokens,
        completionTokens: candidatesTokens,
        thoughtsTokens: thoughtsTokens,
      );
    }

    // Fallback: If the streaming API produced no deltas at all, perform a
    // non-streaming call and emit chunks so the UI doesn't show an empty
    // bubble. If we already emitted anything (thinking/text/tool), skip
    // fallback to avoid duplicate output.
    if (!emittedAny) {
      final nonStreamingUri = GeminiUtils.buildGenerateContentUri(
        baseUrl: provider.baseUrl,
        model: model,
      );
      final nonStreamingEndpoint = GeminiUtils.redactedEndpoint(
        nonStreamingUri,
      );
      final fallbackResp = await _httpClient
          .post(
            nonStreamingUri,
            headers: GeminiUtils.buildRequestHeaders(
              apiKey: provider.apiKey,
              accept: 'application/json',
            ),
            body: jsonEncode(body),
          )
          .timeout(kNonStreamingTimeout);
      if (fallbackResp.statusCode >= 200 && fallbackResp.statusCode < 300) {
        final decoded = jsonDecode(fallbackResp.body) as Map<String, dynamic>;
        final payload = processGeminiPayload(
          decoded,
          includeThoughts: thinkingConfig.includeThoughts,
        );
        if (geminiCutAtTokenLimit(decoded)) {
          yield createLengthFinishChunk(
            id: idPrefix,
            created: created,
            model: model,
          );
        }

        // Add captured signatures to collector
        if (signatureCollector != null && payload.signatures.isNotEmpty) {
          for (final entry in payload.signatures.entries) {
            signatureCollector.addSignature(entry.key, entry.value);
          }
        }

        if (payload.thinking.isNotEmpty) {
          yield createThinkingChunk(
            id: idPrefix,
            created: created,
            model: model,
            thinking: payload.thinking,
          );
        }
        if (payload.visible.isNotEmpty) {
          yield createTextChunk(
            id: idPrefix,
            created: created,
            model: model,
            text: payload.visible,
          );
        }
        if (payload.toolChunks.isNotEmpty) {
          yield CreateChatCompletionStreamResponse(
            id: idPrefix,
            created: created,
            model: model,
            choices: [
              ChatCompletionStreamResponseChoice(
                index: 0,
                delta: ChatCompletionStreamResponseDelta(
                  toolCalls: payload.toolChunks,
                ),
              ),
            ],
          );
        }
        // Emit usage for fallback response
        if (payload.usage != null) {
          yield CreateChatCompletionStreamResponse(
            id: idPrefix,
            created: created,
            model: model,
            choices: const [],
            usage: payload.usage,
          );
        }
      } else {
        _domainLogger.error(
          LogDomain.ai,
          'Gemini non-stream fallback failed: HTTP ${fallbackResp.statusCode}',
          subDomain: 'GeminiInferenceRepository',
          message:
              'model "$model" at $nonStreamingEndpoint '
              '(body: ${fallbackResp.body.length} chars, not logged — it can '
              'echo the prompt)',
        );
      }
    }
  }

  /// Multi-turn streaming over an explicit message history. Thin delegator
  /// to [generateGeminiTextWithMessages] so the method remains a mockable
  /// class member.
  Stream<CreateChatCompletionStreamResponse> generateTextWithMessages({
    required List<ChatCompletionMessage> messages,
    required String model,
    required double temperature,
    required GeminiThinkingConfig thinkingConfig,
    required AiConfigInferenceProvider provider,
    Map<String, String>? thoughtSignatures,
    String? systemMessage,
    int? maxCompletionTokens,
    List<ChatCompletionTool>? tools,
    ChatCompletionToolChoiceOption? toolChoice,
    ThoughtSignatureCollector? signatureCollector,
    int? turnIndex,
  }) => generateGeminiTextWithMessages(
    sender: _streamSender,
    domainLogger: _domainLogger,
    messages: messages,
    model: model,
    temperature: temperature,
    thinkingConfig: thinkingConfig,
    provider: provider,
    thoughtSignatures: thoughtSignatures,
    systemMessage: systemMessage,
    maxCompletionTokens: maxCompletionTokens,
    tools: tools,
    toolChoice: toolChoice,
    signatureCollector: signatureCollector,
    turnIndex: turnIndex,
  );

  /// Image generation. Thin delegator to [generateGeminiImage] so the method
  /// remains a mockable class member.
  Future<GeneratedImage> generateImage({
    required String prompt,
    required String model,
    required AiConfigInferenceProvider provider,
    String? systemMessage,
    List<ProcessedReferenceImage>? referenceImages,
  }) => generateGeminiImage(
    httpClient: _httpClient,
    domainLogger: _domainLogger,
    prompt: prompt,
    model: model,
    provider: provider,
    systemMessage: systemMessage,
    referenceImages: referenceImages,
  );
}

// ---------------------------------------------------------------------------
// Internal data structures
// ---------------------------------------------------------------------------
