import 'dart:convert';

import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/ai/repository/gemini_thinking_config.dart';
import 'package:lotti/features/ai/util/image_processing_utils.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';

/// Utilities for building Gemini HTTP requests and decoding stream framing.
///
/// Central responsibilities:
/// - Construct streaming and non-streaming URIs while preserving scheme/host/port.
/// - Build authenticated request headers without putting credentials in URIs.
/// - Produce endpoint descriptions that are safe for diagnostics.
/// - Build request bodies including system instructions, thinking config and tools.
/// - Strip SSE `data:` prefixes and JSON array framing from mixed-format streams.
abstract final class GeminiUtils {
  /// Builds the streaming `:streamGenerateContent` URI from a provider base URL.
  ///
  /// - Normalizes model IDs to `models/<id>`.
  /// - Ignores any existing path in `baseUrl` but preserves scheme/host/port.
  /// - Omits authentication from the URI; callers use [buildRequestHeaders].
  static Uri buildStreamGenerateContentUri({
    required String baseUrl,
    required String model,
  }) => _buildGeminiUri(
    baseUrl: baseUrl,
    model: model,
    endpoint: 'streamGenerateContent',
  );

  /// Builds the non-streaming `:generateContent` URI (used for fallback).
  static Uri buildGenerateContentUri({
    required String baseUrl,
    required String model,
  }) => _buildGeminiUri(
    baseUrl: baseUrl,
    model: model,
    endpoint: 'generateContent',
  );

  /// Builds headers shared by native Gemini generation requests.
  ///
  /// Authentication deliberately uses `x-goog-api-key` instead of a query
  /// parameter so URLs echoed by HTTP clients, proxies, or error logs cannot
  /// expose the credential.
  static Map<String, String> buildRequestHeaders({
    required String apiKey,
    required String accept,
  }) => {
    'Content-Type': 'application/json',
    'Accept': accept,
    'x-goog-api-key': apiKey,
  };

  /// Returns a safe diagnostic representation containing host and path only.
  ///
  /// User information and query parameters are excluded because either can
  /// contain credentials even when current request builders do not add them.
  static String redactedEndpoint(Uri uri) {
    final host = uri.host.isEmpty ? '<local>' : uri.host;
    return '$host${uri.path}';
  }

  /// Builds the native `/v1beta/models` catalog URI from a provider base URL.
  ///
  /// - Ignores any existing path in [baseUrl] but preserves scheme/host/port,
  ///   so the OpenAI-compatible default base URL
  ///   (`.../v1beta/openai`) still resolves to the richer native listing.
  /// - The API key is intentionally **not** put in the query string — the
  ///   catalog fetch authenticates with the `x-goog-api-key` header instead, so
  ///   the key can't leak through proxy/access logs or an exception that echoes
  ///   the URL. Only the optional `pageSize`/`pageToken` pagination cursors are
  ///   added to the query.
  /// - When [baseUrl] omits a host (e.g. a scheme-less value), the returned URI
  ///   has an empty host; callers should validate before requesting.
  static Uri buildListModelsUri({
    required String baseUrl,
    int? pageSize,
    String? pageToken,
  }) {
    final parsed = Uri.parse(baseUrl);
    final root = Uri(
      scheme: parsed.scheme.isNotEmpty ? parsed.scheme : 'https',
      host: parsed.host,
      port: parsed.hasPort ? parsed.port : null,
    );
    final query = <String, String>{
      if (pageSize != null) 'pageSize': '$pageSize',
      if (pageToken != null && pageToken.isNotEmpty) 'pageToken': pageToken,
    };
    return root.replace(
      path: '/v1beta/models',
      queryParameters: query.isEmpty ? null : query,
    );
  }

  /// Internal helper to build Gemini API URIs with the specified endpoint.
  static Uri _buildGeminiUri({
    required String baseUrl,
    required String model,
    required String endpoint,
  }) {
    final parsed = Uri.parse(baseUrl);
    final root = Uri(
      scheme: parsed.scheme.isNotEmpty ? parsed.scheme : 'https',
      host: parsed.host,
      port: parsed.hasPort ? parsed.port : null,
    );

    final trimmed = model.trim().endsWith('/')
        ? model.trim().substring(0, model.trim().length - 1)
        : model.trim();
    final modelPath = trimmed.startsWith('models/')
        ? trimmed
        : 'models/$trimmed';
    final path = '/v1beta/$modelPath:$endpoint';
    return root.replace(path: path);
  }

  /// Builds a Gemini request body including thinking config and function tools.
  ///
  /// - Always includes the `prompt` as a single user message.
  /// - Adds `systemInstruction` when provided.
  /// - Serializes [GeminiThinkingConfig] into `generationConfig.thinkingConfig`.
  /// - Maps OpenAI-style [ChatCompletionTool] to Gemini `functionDeclarations`.
  /// - Maps OpenAI-style forced [ChatCompletionToolChoiceOption] values to
  ///   Gemini's native `toolConfig.functionCallingConfig`.
  static Map<String, dynamic> buildRequestBody({
    required String prompt,
    required double temperature,
    required GeminiThinkingConfig thinkingConfig,
    String? systemMessage,
    String? modelId,
    int? maxTokens,
    List<ChatCompletionTool>? tools,
    ChatCompletionToolChoiceOption? toolChoice,
  }) {
    final contents = <Map<String, dynamic>>[
      {
        'role': 'user',
        'parts': [
          {'text': prompt},
        ],
      },
    ];

    final generationConfig = <String, dynamic>{
      'temperature': temperature,
      'maxOutputTokens': ?maxTokens,
      'thinkingConfig': thinkingConfig.toJson(modelId: modelId),
    };

    final request = <String, dynamic>{
      'contents': contents,
      'generationConfig': generationConfig,
      if (tools != null && tools.isNotEmpty)
        'tools': [
          {
            'functionDeclarations': _buildFunctionDeclarations(tools),
          },
        ],
      'toolConfig': ?_buildToolConfig(toolChoice),
    };

    if (systemMessage != null && systemMessage.trim().isNotEmpty) {
      request['systemInstruction'] = {
        'role': 'system',
        'parts': [
          {'text': systemMessage},
        ],
      };
    }

    return request;
  }

  /// Builds a Gemini request body for multi-turn conversations with full history.
  ///
  /// This method supports:
  /// - Full conversation history with user, assistant, and tool messages
  /// - Thought signatures in function calls (required for Gemini 3 multi-turn)
  /// - System instructions
  /// - Thinking configuration
  /// - Function tool declarations
  ///
  /// Parameters:
  /// - [messages]: Full conversation history as OpenAI-style messages
  /// - [temperature]: Sampling temperature
  /// - [thinkingConfig]: Thinking budget and policy
  /// - [thoughtSignatures]: Map of tool call IDs to signatures (for replay)
  /// - [systemMessage]: Optional system instruction
  /// - [maxTokens]: Optional output token limit
  /// - [tools]: Optional function declarations
  /// - [toolChoice]: Optional forced/disabled/automatic function-calling mode
  /// - [domainLogger]: Records tool call arguments that fail to parse as JSON
  static Map<String, dynamic> buildMultiTurnRequestBody({
    required DomainLogger domainLogger,
    required List<ChatCompletionMessage> messages,
    required double temperature,
    required GeminiThinkingConfig thinkingConfig,
    Map<String, String>? thoughtSignatures,
    String? systemMessage,
    String? modelId,
    int? maxTokens,
    List<ChatCompletionTool>? tools,
    ChatCompletionToolChoiceOption? toolChoice,
  }) {
    // Build mapping of toolCallId -> functionName from assistant messages
    // This is needed because tool responses only have the ID, not the name
    final toolCallIdToName = <String, String>{
      for (final msg in messages.whereType<ChatCompletionAssistantMessage>())
        if (msg.toolCalls != null)
          for (final tc in msg.toolCalls!) tc.id: tc.function.name,
    };

    final contents = <Map<String, dynamic>>[];

    for (final message in messages) {
      final converted = _convertMessageToGeminiContent(
        message,
        domainLogger: domainLogger,
        thoughtSignatures: thoughtSignatures,
        toolCallIdToName: toolCallIdToName,
      );
      if (converted == null) continue;
      // The results of one model turn's calls answer it together, in one
      // user turn, as many as it made.
      if (_isFunctionResponseTurn(converted) &&
          contents.isNotEmpty &&
          _isFunctionResponseTurn(contents.last)) {
        (contents.last['parts'] as List).addAll(converted['parts'] as List);
      } else {
        contents.add(converted);
      }
    }

    final generationConfig = <String, dynamic>{
      'temperature': temperature,
      'maxOutputTokens': ?maxTokens,
      'thinkingConfig': thinkingConfig.toJson(modelId: modelId),
    };

    final request = <String, dynamic>{
      'contents': contents,
      'generationConfig': generationConfig,
      if (tools != null && tools.isNotEmpty)
        'tools': [
          {
            'functionDeclarations': _buildFunctionDeclarations(tools),
          },
        ],
      'toolConfig': ?_buildToolConfig(toolChoice),
    };

    if (systemMessage != null && systemMessage.trim().isNotEmpty) {
      request['systemInstruction'] = {
        'role': 'system',
        'parts': [
          {'text': systemMessage},
        ],
      };
    }

    return request;
  }

  /// Builds a Gemini request body for image generation with optional reference images.
  ///
  /// The Gemini image generation API (Nano Banana Pro) requires specific
  /// response modalities and generation config to output images.
  ///
  /// Reference images provide visual context to guide the generated output.
  /// Each image is included as an inline_data part before the text prompt.
  ///
  /// Parameters:
  /// - [prompt]: The text prompt describing the image to generate.
  /// - [systemMessage]: Optional system instruction for guiding generation.
  /// - [referenceImages]: Optional list of processed reference images for visual context.
  static Map<String, dynamic> buildImageGenerationRequestBody({
    required String prompt,
    String? systemMessage,
    List<ProcessedReferenceImage>? referenceImages,
  }) {
    final parts = <Map<String, dynamic>>[];

    // Add reference images first (visual context)
    if (referenceImages != null) {
      for (final refImage in referenceImages) {
        parts.add({
          'inline_data': {
            'mime_type': refImage.mimeType,
            'data': refImage.base64Data,
          },
        });
      }
    }

    // Add text prompt after images
    parts.add({'text': prompt});

    final contents = <Map<String, dynamic>>[
      {
        'role': 'user',
        'parts': parts,
      },
    ];

    final generationConfig = <String, dynamic>{
      // Request image output
      'responseModalities': ['IMAGE', 'TEXT'],
      // Image configuration for cover art
      'imageConfig': {
        // Use 16:9 aspect ratio for cover art (widescreen format)
        'aspectRatio': '16:9',
        // Use 2K resolution for Full HD quality (1920x1080 for 16:9)
        'imageSize': '2K',
      },
    };

    final request = <String, dynamic>{
      'contents': contents,
      'generationConfig': generationConfig,
    };

    if (systemMessage != null && systemMessage.trim().isNotEmpty) {
      request['systemInstruction'] = {
        'role': 'system',
        'parts': [
          {'text': systemMessage},
        ],
      };
    }

    return request;
  }

  /// Converts an OpenAI-style message to Gemini content format.
  ///
  /// Returns null for system messages (handled separately as systemInstruction).
  ///
  /// [toolCallIdToName] maps tool call IDs to function names, used for
  /// converting tool response messages (which only have ID, not name).
  /// [domainLogger] records tool call arguments that fail to parse as JSON.
  static Map<String, dynamic>? _convertMessageToGeminiContent(
    ChatCompletionMessage message, {
    required DomainLogger domainLogger,
    Map<String, String>? thoughtSignatures,
    Map<String, String>? toolCallIdToName,
  }) {
    return message.map(
      system: (_) => null, // System messages handled separately
      user: (user) {
        final content = user.content;
        return {
          'role': 'user',
          'parts': [
            {
              'text': content.map(
                string: (s) => s.value,
                parts: (p) {
                  // Extract text from content parts using toJson()
                  final textParts = <String>[];
                  for (final part in p.value) {
                    final partMap = part.toJson();
                    if (partMap['type'] == 'text') {
                      final text = partMap['text'];
                      if (text is String && text.isNotEmpty) {
                        textParts.add(text);
                      }
                    }
                    // For images and audio - add placeholder
                    else if (partMap['type'] == 'image_url') {
                      textParts.add('[image]');
                    } else if (partMap['type'] == 'input_audio') {
                      textParts.add('[audio]');
                    }
                  }
                  return textParts.join();
                },
              ),
            },
          ],
        };
      },
      assistant: (assistant) {
        final parts = <Map<String, dynamic>>[];

        // Add text content if present
        if (assistant.content != null && assistant.content!.isNotEmpty) {
          parts.add({'text': assistant.content});
        }

        // Add function calls with signatures if present
        if (assistant.toolCalls != null) {
          for (final toolCall in assistant.toolCalls!) {
            // Defensive JSON parsing for tool call arguments
            dynamic args;
            try {
              args = jsonDecode(toolCall.function.arguments);
            } on FormatException catch (e) {
              // The model's own malformed call, recovered from and rebuilt on
              // every later turn: a warning, never the arguments themselves.
              domainLogger.log(
                LogDomain.ai,
                'Failed to parse tool call arguments as JSON '
                '(${e.message} at offset ${e.offset}). Using empty object '
                '(raw ${toolCall.function.arguments.length} chars).',
                subDomain: 'GeminiUtils',
                level: InsightLevel.warn,
              );
              args = <String, dynamic>{};
            }

            // Build function call part - signature is at part level as sibling
            final functionCallPart = <String, dynamic>{
              'functionCall': {'name': toolCall.function.name, 'args': args},
            };

            // Include thought signature at part level (sibling of functionCall)
            // Per Gemini docs, signature must NOT be nested inside functionCall
            final signature = thoughtSignatures?[toolCall.id];
            if (signature != null) {
              functionCallPart['thoughtSignature'] = signature;
            }

            parts.add(functionCallPart);
          }
        }

        if (parts.isEmpty) return null;

        return {'role': 'model', 'parts': parts};
      },
      tool: (tool) {
        // Look up the function name from the mapping, fall back to toolCallId
        // if not found (shouldn't happen in well-formed conversations)
        final functionName =
            toolCallIdToName?[tool.toolCallId] ?? tool.toolCallId;
        // Function responses travel as `user`: Gemini 4 refuses the `function`
        // role ("Please use a valid role: user, model") with HTTP 400.
        return {
          'role': 'user',
          'parts': [
            {
              'functionResponse': {
                'name': functionName,
                'response': {'result': tool.content},
              },
            },
          ],
        };
      },
      function: (func) {
        // Legacy function message format - convert to tool format
        return {
          'role': 'user',
          'parts': [
            {
              'functionResponse': {
                'name': func.name,
                'response': {'result': func.content ?? ''},
              },
            },
          ],
        };
      },
      developer: (_) => null, // Not supported by Gemini
    );
  }

  /// Whether [content] is a user turn carrying only function responses.
  static bool _isFunctionResponseTurn(Map<String, dynamic> content) =>
      content['role'] == 'user' &&
      (content['parts'] as List).every(
        (part) => part is Map && part.containsKey('functionResponse'),
      );

  /// Converts OpenAI-style [ChatCompletionTool] objects to Gemini
  /// `functionDeclarations`, stripping JSON Schema keywords that Gemini's
  /// native API does not support (e.g. `additionalProperties`).
  static List<Map<String, dynamic>> _buildFunctionDeclarations(
    List<ChatCompletionTool> tools,
  ) {
    return tools
        .map(
          (t) => {
            'name': t.function.name,
            if (t.function.description != null)
              'description': t.function.description,
            if (t.function.parameters != null)
              'parameters': _stripAdditionalProperties(
                t.function.parameters!,
              ),
          },
        )
        .toList();
  }

  static Map<String, dynamic>? _buildToolConfig(
    ChatCompletionToolChoiceOption? toolChoice,
  ) {
    if (toolChoice == null) return null;

    return toolChoice.map(
      mode: (choice) {
        final mode = switch (choice.value) {
          ChatCompletionToolChoiceMode.none => 'NONE',
          ChatCompletionToolChoiceMode.auto => 'AUTO',
          ChatCompletionToolChoiceMode.required => 'ANY',
        };
        return {
          'functionCallingConfig': {'mode': mode},
        };
      },
      tool: (choice) {
        return {
          'functionCallingConfig': {
            'mode': 'ANY',
            'allowedFunctionNames': [choice.value.function.name],
          },
        };
      },
    );
  }

  /// Recursively strips `additionalProperties` from a JSON Schema map.
  ///
  /// Gemini's native API does not support the `additionalProperties` keyword
  /// in function parameter schemas and returns a 400 error when it is present.
  /// This method removes it at every nesting level (including inside `items`
  /// and `properties` sub-schemas) so that OpenAI-style tool definitions can
  /// be forwarded to Gemini without modification at the call site.
  static Map<String, dynamic> _stripAdditionalProperties(
    Map<String, dynamic> schema,
  ) {
    final result = <String, dynamic>{};
    for (final entry in schema.entries) {
      if (entry.key == 'additionalProperties') continue;

      final value = entry.value;
      if (value is Map<String, dynamic>) {
        result[entry.key] = _stripAdditionalProperties(value);
      } else if (value is List) {
        result[entry.key] = value.map((e) {
          if (e is Map<String, dynamic>) {
            return _stripAdditionalProperties(e);
          }
          return e;
        }).toList();
      } else {
        result[entry.key] = value;
      }
    }
    return result;
  }

  /// Strips leading SSE `data:` prefixes and JSON array framing tokens.
  ///
  /// Examples handled at the start of the string:
  /// - `data: { ... }`  -> `{ ... }`
  /// - `data:   [`      -> `[`
  /// - `[` or `]` or `,` (array framing) are removed until a JSON object starts
  static String stripLeadingFraming(String src) {
    var s = src;
    var progressed = true;
    while (progressed) {
      progressed = false;
      // Normalize leading whitespace each pass
      final trimmed = s.trimLeft();
      if (!identical(trimmed, s)) {
        s = trimmed;
        progressed = true;
      }

      // Remove/normalize leading SSE data: lines (only if newline present)
      if (s.startsWith('data:')) {
        final nl = s.indexOf('\n');
        if (nl == -1) {
          // Incomplete line: keep as-is until a newline arrives
          break;
        }
        // Extract payload after `data:` up to newline
        final payload = s.substring('data:'.length, nl).trimLeft();
        if (payload.isEmpty) {
          // No payload → drop the whole line
          s = s.substring(nl + 1);
        } else if (payload.startsWith('{') || payload.startsWith('[')) {
          // JSON payload on the same line → keep payload, drop the data: prefix
          s = payload + s.substring(nl + 1);
        } else {
          // Non-JSON payload (e.g., comments/heartbeats) → drop the whole line
          s = s.substring(nl + 1);
        }
        progressed = true;
        continue;
      }

      // Remove JSON array framing tokens
      if (s.isNotEmpty && (s[0] == '[' || s[0] == ']' || s[0] == ',')) {
        s = s.substring(1);
        progressed = true;
        continue;
      }
    }
    return s;
  }
}
