import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/ai/state/consts.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';

/// Raw HTTP access to the Ollama API: chat streaming (incl. image analysis),
/// request validation, retry/backoff, and model management.
///
/// Extracted from `OllamaInferenceRepository` so the HTTP/streaming logic is
/// an independently testable unit; the repository keeps the mockable public
/// surface and delegates here.
class OllamaApiClient {
  OllamaApiClient({
    required this._httpClient,
    required this._domainLogger,
  });

  final http.Client _httpClient;

  /// Records requests, retries, install and warm-up outcomes.
  final DomainLogger _domainLogger;

  /// Base delay used for exponential backoff between retry attempts.
  ///
  /// Tests may override this to `Duration.zero` to avoid consuming real time
  /// while keeping retry logic intact. Production code should use the default.
  static Duration retryBaseDelay = const Duration(seconds: 2);

  /// Model prefix for Gemma 4 family (supports thinking mode).
  static const String _gemma4Prefix = 'gemma4';

  /// Returns true if the model supports Ollama's thinking mode.
  ///
  /// When enabled, Ollama returns chain-of-thought reasoning in a separate
  /// `thinking` field. We wrap this in `<think>` tags so the downstream
  /// response parser can extract it (same format as Gemini/OpenAI thinking).
  static bool shouldEnableThinking(String model) {
    return model.startsWith(_gemma4Prefix);
  }

  Stream<CreateChatCompletionStreamResponse> generateTextWithChat({
    required String prompt,
    required String model,
    required double temperature,
    required AiConfigInferenceProvider provider,
    List<ChatCompletionTool>? tools,
    String? systemMessage,
    int? maxCompletionTokens,
  }) {
    // Convert tools to Ollama format if provided
    final ollamaTools = tools != null && tools.isNotEmpty
        ? tools
              .map(
                (tool) => {
                  'type': 'function',
                  'function': {
                    'name': tool.function.name,
                    'description': tool.function.description,
                    'parameters': tool.function.parameters ?? {},
                  },
                },
              )
              .toList()
        : null;

    final toolsLog = ollamaTools != null && tools != null
        ? ' with ${ollamaTools.length} tools: ${tools.map((t) => t.function.name).join(', ')}'
        : '';
    _domainLogger.log(
      LogDomain.ai,
      'Preparing Ollama chat request for model: $model$toolsLog',
      subDomain: 'OllamaApiClient',
    );

    // Build messages array
    final messages = <Map<String, dynamic>>[];
    if (systemMessage != null) {
      messages.add({
        'role': 'system',
        'content': systemMessage,
      });
    }
    messages.add({
      'role': 'user',
      'content': prompt,
    });

    final requestBody = {
      'model': model,
      'messages': messages,
      'stream': true, // Use streaming for chat endpoint
      'tools': ollamaTools,
      'options': {
        'temperature': temperature,
        'num_predict': ?maxCompletionTokens,
      },
    };

    return streamChatRequest(
      requestBody: requestBody,
      timeout: const Duration(seconds: ollamaDefaultTimeoutSeconds),
      retryContext: 'Ollama chat with tools',
      timeoutErrorMessage:
          'Request timed out after $ollamaDefaultTimeoutSeconds seconds. This can happen when the model is loading for the first time or is very large. Please try again - subsequent requests should be faster.',
      provider: provider,
      model: model,
    );
  }

  /// Stream Ollama chat API responses (supports function calling)
  Stream<CreateChatCompletionStreamResponse> streamChatRequest({
    required Map<String, dynamic> requestBody,
    required Duration timeout,
    required String retryContext,
    required String timeoutErrorMessage,
    required AiConfigInferenceProvider provider,
    String? model,
  }) async* {
    // Enable thinking mode for supported models
    if (model != null && shouldEnableThinking(model)) {
      requestBody['think'] = true;
    }

    try {
      final request = await _retryWithExponentialBackoff(
        operation: () => _httpClient
            .send(
              http.Request('POST', Uri.parse('${provider.baseUrl}/api/chat'))
                ..headers['Content-Type'] = ollamaContentType
                ..body = jsonEncode(requestBody),
            )
            .timeout(timeout),
        maxRetries: 3,
        baseDelay: retryBaseDelay,
        context: retryContext,
        timeoutErrorMessage: timeoutErrorMessage,
        networkErrorMessage:
            'Network error during $retryContext. Please check your connection and that the Ollama server is running.',
      );

      if (request.statusCode != httpStatusOk) {
        final responseBody = await request.stream.bytesToString();
        if (request.statusCode == httpStatusNotFound &&
            responseBody.contains('not found') &&
            responseBody.contains('model')) {
          throw ModelNotInstalledException(model ?? 'unknown');
        }
        // The status and size only: the request carries the conversation, and
        // the error body is surfaced to the user through the exception below.
        _domainLogger.error(
          LogDomain.ai,
          'Ollama chat API error: Status ${request.statusCode}',
          subDomain: 'OllamaApiClient',
          message: 'body ${responseBody.length} chars',
        );
        throw Exception(
          'Ollama chat API request failed with status ${request.statusCode}: '
          '${ollamaErrorDetail(responseBody)}',
        );
      }

      // Running counter for tool calls that have no explicit index.
      var toolCallCounter = 0;

      // Maps raw Ollama indices to dense 0-based indices. Downstream code
      // treats the index as an array position, so sparse values (e.g. 5, 7)
      // would break merging.
      final indexRemap = <int, int>{};

      // Maps tool-call IDs to their assigned dense index so that
      // continuation chunks (which may omit `index`) merge correctly.
      final idToIndex = <String, int>{};

      // Tracks whether we are inside a thinking block so we can wrap
      // Ollama's `thinking` field content in `<think>...</think>` tags,
      // matching the format used by Gemini and OpenAI reasoning models.
      var inThinking = false;

      // Process streaming response
      await for (final chunk
          in request.stream
              .transform(utf8.decoder)
              .transform(const LineSplitter())) {
        if (chunk.isEmpty) continue;

        try {
          final json = jsonDecode(chunk) as Map<String, dynamic>;

          // Cast message once to avoid dynamic calls
          final message = json['message'] as Map<String, dynamic>?;

          // Check if this is a tool call response
          if (message != null) {
            // Capture thinking content wrapped in <think> tags for
            // consistent downstream parsing across all providers.
            // Use a defensive toString() so unexpected non-string payloads
            // (e.g. null inside a nested object) do not crash the stream.
            //
            // We do NOT `continue` after emitting thinking: a single chunk
            // can carry `thinking` together with `content`, `tool_calls`,
            // or `done: true`. Falling through lets the same chunk close
            // the thinking block, yield content/tool_calls, and trigger
            // usage extraction below.
            if (message['thinking'] != null) {
              final thinking = message['thinking']?.toString() ?? '';
              if (thinking.isNotEmpty) {
                final prefix = inThinking ? '' : '<think>';
                inThinking = true;
                yield _contentChunk('$prefix$thinking');
              }
            }

            // Close the thinking block only when we are about to yield
            // real content or tool calls. Intermediate metadata-only
            // chunks (no thinking, content, or tool_calls) must not flip
            // `inThinking` off, otherwise a subsequent thinking chunk
            // would reopen the block and produce malformed nesting.
            final hasOutput =
                message['tool_calls'] != null || message['content'] != null;
            if (inThinking && hasOutput) {
              inThinking = false;
              yield _contentChunk('</think>');
            }

            if (message['tool_calls'] != null) {
              final toolCalls = message['tool_calls'] as List<dynamic>;

              // Convert Ollama tool calls to OpenAI format
              // We need to create a response that mimics OpenAI's streaming format
              // Since Ollama returns complete tool calls, we'll convert them to the expected format
              final toolCallsList = <dynamic>[];
              for (var i = 0; i < toolCalls.length; i++) {
                final toolCall = toolCalls[i] as Map<String, dynamic>;
                final functionCall =
                    toolCall['function'] as Map<String, dynamic>;

                // Create a dynamic object that matches the expected structure
                // Check if arguments are already a string (JSON-encoded) or need encoding
                final arguments = functionCall['arguments'];
                final argumentsStr = arguments is String
                    ? arguments
                    : jsonEncode(arguments);

                _domainLogger.logSampled(
                  LogDomain.ai,
                  'Tool call: ${functionCall['name']} '
                  '(args type: ${arguments.runtimeType}, '
                  '${argumentsStr.length} chars)',
                  sampleKey: 'ollama_tool_call',
                  subDomain: 'OllamaApiClient',
                );

                // Resolve a stable dense index for this tool call.
                //
                // Priority:
                // 1. If we've seen this id before, reuse its dense index
                //    (handles continuation chunks that omit index).
                // 2. Explicit index from Ollama (tool-call or function level),
                //    remapped to dense 0-based.
                // 3. Running counter for calls with neither id nor index.
                final toolId = toolCall['id'] as String?;
                final explicitIndex =
                    (toolCall['index'] as int?) ??
                    (functionCall['index'] as int?);

                int denseIndex;
                if (toolId != null && idToIndex.containsKey(toolId)) {
                  denseIndex = idToIndex[toolId]!;
                } else if (explicitIndex != null) {
                  denseIndex = indexRemap.putIfAbsent(
                    explicitIndex,
                    () => indexRemap.length,
                  );
                } else {
                  denseIndex = indexRemap.putIfAbsent(
                    toolCallCounter,
                    () => indexRemap.length,
                  );
                  toolCallCounter++;
                }

                if (toolId != null) {
                  idToIndex[toolId] = denseIndex;
                }
                toolCallsList.add({
                  'index': denseIndex,
                  if (toolCall['id'] != null) 'id': toolCall['id'],
                  'type': 'function',
                  'function': {
                    'name': functionCall['name'],
                    'arguments': argumentsStr,
                  },
                });
              }

              // Create the response with tool calls
              // We'll emit this as a single chunk containing all tool calls
              final toolNow = DateTime.now();
              yield CreateChatCompletionStreamResponse(
                id: '$ollamaResponseIdPrefix${toolNow.microsecondsSinceEpoch}',
                choices: [
                  ChatCompletionStreamResponseChoice(
                    delta: ChatCompletionStreamResponseDelta.fromJson({
                      'tool_calls': toolCallsList,
                    }),
                    index: 0,
                  ),
                ],
                object: 'chat.completion.chunk',
                created: toolNow.millisecondsSinceEpoch ~/ 1000,
              );
            } else if (message['content'] != null) {
              // Regular content response
              final frag = message['content'] as String;
              final contentNow = DateTime.now();
              yield CreateChatCompletionStreamResponse(
                id: '$ollamaResponseIdPrefix${contentNow.microsecondsSinceEpoch}',
                choices: [
                  ChatCompletionStreamResponseChoice(
                    delta: ChatCompletionStreamResponseDelta(
                      content: frag,
                    ),
                    index: 0,
                  ),
                ],
                object: 'chat.completion.chunk',
                created: contentNow.millisecondsSinceEpoch ~/ 1000,
              );
            }
          }

          // Check if done — extract usage from the final chunk.
          // Safety: close any unclosed thinking block before finishing.
          if (json['done'] == true && inThinking) {
            inThinking = false;
            yield _contentChunk('</think>');
          }
          if (json['done'] == true) {
            // Ollama names why it stopped; `length` is its token limit
            // (`num_predict`), which a caller storing the text as a whole
            // must be able to tell from an ending.
            if (json['done_reason'] == 'length') {
              final finishNow = DateTime.now();
              yield CreateChatCompletionStreamResponse(
                id: '$ollamaResponseIdPrefix${finishNow.microsecondsSinceEpoch}',
                choices: const [
                  ChatCompletionStreamResponseChoice(
                    delta: ChatCompletionStreamResponseDelta(),
                    index: 0,
                    finishReason: ChatCompletionFinishReason.length,
                  ),
                ],
                object: 'chat.completion.chunk',
                created: finishNow.millisecondsSinceEpoch ~/ 1000,
              );
            }
            _domainLogger.log(
              LogDomain.ai,
              'Ollama done response: prompt_eval_count='
              '${json['prompt_eval_count']}, eval_count=${json['eval_count']}',
              subDomain: 'OllamaApiClient',
            );
            // Ollama reports token counts in the final response:
            // prompt_eval_count → input tokens, eval_count → output tokens.
            final promptEval = json['prompt_eval_count'];
            final evalCount = json['eval_count'];
            if (promptEval is int || evalCount is int) {
              final prompt = promptEval is int ? promptEval : 0;
              final completion = evalCount is int ? evalCount : 0;
              final usageNow = DateTime.now();
              yield CreateChatCompletionStreamResponse(
                id: '$ollamaResponseIdPrefix${usageNow.microsecondsSinceEpoch}',
                choices: const [],
                object: 'chat.completion.chunk',
                created: usageNow.millisecondsSinceEpoch ~/ 1000,
                usage: CompletionUsage(
                  promptTokens: prompt,
                  completionTokens: completion,
                  totalTokens: prompt + completion,
                ),
              );
            }
            break;
          }
        } catch (e, stackTrace) {
          _domainLogger.error(
            LogDomain.ai,
            // Not a FormatException itself: its toString quotes the chunk.
            DomainLogger.withoutSource(e),
            errorType: e.runtimeType,
            stackTrace: stackTrace,
            subDomain: 'OllamaApiClient',
            message:
                'Error parsing Ollama chat response chunk '
                '(${chunk.length} chars)',
          );
        }
      }
    } catch (e) {
      if (e is ModelNotInstalledException) {
        rethrow;
      }
      if (e.toString().contains('not found') &&
          e.toString().contains('model')) {
        throw ModelNotInstalledException(model ?? 'unknown');
      }
      rethrow;
    }
  }

  /// Shared helper method for making Ollama API requests with /api/generate endpoint
  ///
  /// This method handles the common logic for making requests to Ollama's API:
  /// - Making HTTP requests with retry logic
  /// - Handling response parsing and validation
  /// - Creating standardized stream responses
  /// - Error handling and timeout management

  /// Helper for retrying an async operation with exponential backoff on TimeoutException and SocketException
  Future<T> _retryWithExponentialBackoff<T>({
    required Future<T> Function() operation,
    required int maxRetries,
    required Duration baseDelay,
    required String context,
    required String timeoutErrorMessage,
    required String networkErrorMessage,
  }) async {
    var attempt = 0;
    while (true) {
      attempt++;
      try {
        return await operation();
      } on Exception catch (e) {
        if (e is TimeoutException || e is SocketException) {
          if (attempt >= maxRetries) {
            throw OllamaTransportException(
              timedOut: e is TimeoutException,
              message: e is TimeoutException
                  ? timeoutErrorMessage
                  : networkErrorMessage,
            );
          }
          final reason = e is TimeoutException ? 'Timeout' : 'Network error';
          _domainLogger.log(
            LogDomain.ai,
            '$reason during $context, retrying (attempt $attempt)...',
            subDomain: 'OllamaApiClient',
            level: InsightLevel.warn,
          );
          await Future<void>.delayed(baseDelay * (1 << (attempt - 1)));
          continue;
        }
        // For all other errors, do not retry. Rethrow to preserve the original error.
        rethrow;
      }
    }
  }

  /// Validate Ollama request parameters
  void validateRequest({
    required String prompt,
    required String model,
    required double temperature,
    int? maxCompletionTokens,
  }) {
    if (prompt.isEmpty) {
      throw Exception('Prompt cannot be empty');
    }
    if (model.isEmpty) {
      throw Exception('Model cannot be empty');
    }
    if (temperature < ollamaMinTemperature ||
        temperature > ollamaMaxTemperature) {
      throw Exception(
        'Temperature must be between $ollamaMinTemperature and $ollamaMaxTemperature',
      );
    }
    if (maxCompletionTokens != null && maxCompletionTokens <= 0) {
      throw Exception('maxCompletionTokens must be positive');
    }
  }

  /// Generate image analysis using Ollama's chat API
  ///
  /// This method handles the specific requirements for Ollama image analysis:
  /// - Validates input parameters
  /// - Uses the unified /api/chat endpoint with image support
  /// - Handles Ollama-specific response format
  /// - Provides comprehensive error handling
  Stream<CreateChatCompletionStreamResponse> generateWithImages({
    required String prompt,
    required String model,
    required double temperature,
    required List<String> images,
    required AiConfigInferenceProvider provider,
    int? maxCompletionTokens,
    String? systemMessage,
  }) {
    // Validate inputs
    validateRequest(
      prompt: prompt,
      model: model,
      temperature: temperature,
      maxCompletionTokens: maxCompletionTokens,
    );
    if (images.isEmpty) {
      throw Exception('At least one image is required');
    }

    // Warm up the model if this is an image analysis request
    if (images.isNotEmpty) {
      warmUpModel(model, provider.baseUrl);
    }

    // Build messages with images for chat endpoint
    final messages = [
      if (systemMessage != null)
        {
          'role': 'system',
          'content': systemMessage,
        },
      {
        'role': 'user',
        'content': prompt,
        'images': images,
      },
    ];

    final requestBody = {
      'model': model,
      'messages': messages,
      'stream': true, // Use streaming for consistency
      'options': {
        'temperature': temperature,
        'num_predict': ?maxCompletionTokens,
      },
    };

    final timeout = Duration(
      seconds: images.isNotEmpty
          ? ollamaImageAnalysisTimeoutSeconds
          : ollamaDefaultTimeoutSeconds,
    );

    return streamChatRequest(
      requestBody: requestBody,
      timeout: timeout,
      retryContext: 'Ollama image analysis',
      timeoutErrorMessage:
          'Request timed out after ${timeout.inSeconds} seconds. This can happen when the model is loading for the first time or is very large. Please try again - subsequent requests should be faster.',
      provider: provider,
      model: model,
    );
  }

  /// Generate text using Ollama's unified chat API
  ///
  /// This method uses the /api/chat endpoint for all text generation,
  /// with optional tool support for models that have function calling capabilities.

  /// Install a model in Ollama with progress tracking
  Stream<OllamaPullProgress> installModel(
    String modelName,
    String baseUrl,
  ) async* {
    // 10 minutes for large models.
    const installTimeout = Duration(minutes: 10);

    final request = http.Request(
      'POST',
      Uri.parse('$baseUrl/api/pull'),
    );
    request.headers['Content-Type'] = ollamaContentType;
    request.body = jsonEncode({'name': modelName});

    // Use a timeout for the entire send operation
    final http.StreamedResponse streamedResponse;
    try {
      streamedResponse = await _retryWithExponentialBackoff(
        operation: () async {
          return _httpClient.send(request).timeout(installTimeout);
        },
        maxRetries: 3,
        baseDelay: retryBaseDelay,
        context: 'model installation',
        timeoutErrorMessage:
            'Model installation timed out after ${installTimeout.inMinutes} minutes. This may be due to a slow connection or a large model. Please check your internet connection and try again.',
        networkErrorMessage:
            'Network error during model installation. Please check your connection and that the Ollama server is running.',
      );
    } on OllamaTransportException catch (e) {
      throw OllamaInstallException(
        e.timedOut
            ? OllamaInstallFailure.timedOut
            : OllamaInstallFailure.serverUnreachable,
      );
    }

    if (streamedResponse.statusCode != httpStatusOk) {
      _domainLogger.error(
        LogDomain.ai,
        'Model installation failed: HTTP ${streamedResponse.statusCode}',
        subDomain: 'OllamaApiClient',
      );
      throw OllamaInstallException(
        OllamaInstallFailure.startFailed,
        statusCode: streamedResponse.statusCode,
      );
    }

    // The body streams in for as long as the download runs, so the connection
    // can drop or stall here too, not only while the request is sent.
    try {
      await for (final chunk in streamedResponse.stream.transform(
        utf8.decoder,
      )) {
        final lines = chunk.split('\n').where((line) => line.trim().isNotEmpty);

        for (final line in lines) {
          Map<String, dynamic> data;
          try {
            data = jsonDecode(line) as Map<String, dynamic>;
          } catch (e) {
            // Skip malformed JSON lines
            continue;
          }

          if (data.containsKey('error')) {
            final errorMessage = data['error'] as String;
            // The server's own short error string, capped — not the body.
            _domainLogger.error(
              LogDomain.ai,
              errorMessage.length <= 200
                  ? errorMessage
                  : '${errorMessage.substring(0, 200)}…',
              subDomain: 'OllamaApiClient',
              message: 'Model installation error',
            );
            // The kind of failure, not a sentence: the caller words it in the
            // user's language.
            throw OllamaInstallException(
              errorMessage.contains('not found')
                  ? OllamaInstallFailure.modelNotFound
                  : errorMessage.contains('disk full')
                  ? OllamaInstallFailure.diskFull
                  : errorMessage.contains('connection refused')
                  ? OllamaInstallFailure.serverUnreachable
                  : OllamaInstallFailure.failed,
            );
          }

          final status = data['status'] is String
              ? data['status'] as String
              : '';
          final total = data['total'] is int ? data['total'] as int : 0;
          final completed = data['completed'] is int
              ? data['completed'] as int
              : 0;

          yield OllamaPullProgress(
            status: status,
            progress: total > 0 ? (completed / total) : 0.0,
          );
        }
      }
    } on SocketException {
      throw const OllamaInstallException(
        OllamaInstallFailure.serverUnreachable,
      );
    } on http.ClientException {
      throw const OllamaInstallException(
        OllamaInstallFailure.serverUnreachable,
      );
    } on TimeoutException {
      throw const OllamaInstallException(OllamaInstallFailure.timedOut);
    }
  }

  /// Warm up a model by sending a simple request to load it into memory
  Future<void> warmUpModel(String modelName, String baseUrl) async {
    try {
      _domainLogger.log(
        LogDomain.ai,
        'Warming up model: $modelName',
        subDomain: 'OllamaApiClient',
      );

      final response = await _httpClient
          .post(
            Uri.parse('$baseUrl$ollamaChatEndpoint'),
            headers: {
              'Content-Type': ollamaContentType,
            },
            body: jsonEncode({
              'model': modelName,
              'messages': [
                {'role': 'user', 'content': 'Hello'},
              ],
              'stream': false,
            }),
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode != httpStatusOk) {
        _domainLogger.log(
          LogDomain.ai,
          'Model warm-up failed: HTTP ${response.statusCode}',
          subDomain: 'OllamaApiClient',
          level: InsightLevel.warn,
        );
        return; // Don't throw, just log warning
      }

      _domainLogger.log(
        LogDomain.ai,
        'Model warmed up successfully: $modelName',
        subDomain: 'OllamaApiClient',
      );
    } catch (e, stackTrace) {
      _domainLogger.error(
        LogDomain.ai,
        e,
        stackTrace: stackTrace,
        subDomain: 'OllamaApiClient',
        message: 'Model warm-up failed',
      );
      // Don't throw, just log warning
    }
  }
}

/// Creates a single-choice stream chunk with the given [content].
///
/// Uses `DateTime.now().microsecondsSinceEpoch` for the id so chunks
/// emitted within the same millisecond still receive distinct ids.
CreateChatCompletionStreamResponse _contentChunk(String content) {
  final now = DateTime.now();
  return CreateChatCompletionStreamResponse(
    id: '$ollamaResponseIdPrefix${now.microsecondsSinceEpoch}',
    choices: [
      ChatCompletionStreamResponseChoice(
        delta: ChatCompletionStreamResponseDelta(content: content),
        index: 0,
      ),
    ],
    object: 'chat.completion.chunk',
    created: now.millisecondsSinceEpoch ~/ 1000,
  );
}

/// Exception thrown when a model is not installed
/// A request that kept timing out or failing to connect after its retries.
///
/// Its text is exactly what the plain `Exception` it replaces printed, so
/// callers that show or log it see no change; [timedOut] is what lets a caller
/// tell the two apart without parsing that text.
class OllamaTransportException implements Exception {
  const OllamaTransportException({
    required this.timedOut,
    required this.message,
  });

  final bool timedOut;
  final String message;

  @override
  String toString() => 'Exception: $message';
}

/// Why installing an Ollama model failed.
enum OllamaInstallFailure {
  /// Ollama refused to start the download; see
  /// [OllamaInstallException.statusCode].
  startFailed,
  modelNotFound,
  diskFull,
  serverUnreachable,
  timedOut,
  failed,
}

/// A model install that failed for a known [failure] — words for it are the
/// UI's job, in the user's language.
class OllamaInstallException implements Exception {
  const OllamaInstallException(this.failure, {this.statusCode});

  final OllamaInstallFailure failure;

  /// The HTTP status Ollama answered with, for [OllamaInstallFailure.startFailed].
  final int? statusCode;

  @override
  String toString() =>
      'OllamaInstallException(${failure.name}'
      '${statusCode == null ? '' : ', HTTP $statusCode'})';
}

class ModelNotInstalledException implements Exception {
  const ModelNotInstalledException(this.modelName);

  final String modelName;

  @override
  String toString() =>
      'Model "$modelName" is not installed. Please install it first.';
}

/// Progress information for model installation
class OllamaPullProgress {
  const OllamaPullProgress({
    required this.status,
    required this.progress,
  });

  final String status; // e.g., "pulling manifest", "downloading", "success"
  final double progress; // Progress as a fraction (0.0 to 1.0)
}

/// What an Ollama error body may contribute to an exception message: the
/// server's own `error` string, capped at [maxLength] characters.
///
/// The message is shown to the user and logged in full, and a raw body can
/// echo the conversation the request carried. Anything that is not an
/// `{"error": "..."}` object contributes only its size.
@visibleForTesting
String ollamaErrorDetail(String body, {int maxLength = 200}) {
  Object? decoded;
  try {
    decoded = jsonDecode(body);
  } on FormatException {
    decoded = null;
  }
  final error = decoded is Map<String, dynamic> ? decoded['error'] : null;
  if (error is String && error.trim().isNotEmpty) {
    final text = error.trim();
    return text.length <= maxLength ? text : '${text.substring(0, maxLength)}…';
  }
  return 'no error message (body ${body.length} chars)';
}
