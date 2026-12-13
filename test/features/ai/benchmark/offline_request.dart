import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/features/ai/repository/cloud_inference_request_helpers.dart';
import 'package:lotti/features/ai/repository/gemini_utils.dart';
import 'package:lotti/features/ai/repository/mistral_inference_repository.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../mocks/mocks.dart' show MockDomainLogger;
import 'request_prefix.dart';

/// Replay synthetic messages through production serializers. These fixed
/// model profiles are for comparison only. No configured provider is read.
class OfflineRequest {
  const new({
    required this.messages,
    this.tools,
    this.choice,
    this.temperature = 0.7,
    this.maxOutput,
    this.signatures,
  });

  final List<ChatMessage> messages;
  final List<Tool>? tools;
  final ToolChoice? choice;
  final double temperature;
  final int? maxOutput;
  final Map<String, String>? signatures;

  static const _helpers = CloudInferenceRequestHelpers();

  /// The SDK request body prior to transport framing.
  RequestSnapshot openAI() {
    final request = _helpers.createBaseRequest(
      model: 'gpt-4o',
      messages: messages,
      tools: tools,
      toolChoice: choice,
      maxCompletionTokens: maxOutput,
      temperature: temperature,
      streamingBaseUrl: 'https://api.openai.com/v1',
    );
    return RequestSnapshot.fromBody(
      RequestRoute.openAI,
      jsonDecode(jsonEncode(request)) as Map<String, dynamic>,
    );
  }

  /// Matches the native multi-turn adapter's separate system instruction.
  RequestSnapshot gemini() => RequestSnapshot.fromBody(
    RequestRoute.gemini,
    GeminiUtils.buildMultiTurnRequestBody(
      domainLogger: MockDomainLogger(),
      modelId: 'gemini-2.5-flash',
      systemMessage: messages.whereType<SystemMessage>().firstOrNull?.content,
      messages: messages,
      temperature: temperature,
      maxTokens: maxOutput,
      tools: tools,
      toolChoice: choice,
      thoughtSignatures: signatures,
      thinkingConfig: _helpers.resolveGeminiThinkingConfig(),
    ),
  );

  /// Mistral builds JSON inside the transport, so intercept the actual POST.
  Future<RequestSnapshot> mistral() async {
    late RequestSnapshot captured;
    final client = MockClient((request) async {
      captured = RequestSnapshot.fromBody(
        RequestRoute.mistral,
        jsonDecode(utf8.decode(request.bodyBytes)) as Map<String, dynamic>,
      );
      return http.Response('data: [DONE]\n\n', 200);
    });
    try {
      await MistralInferenceRepository(
            domainLogger: MockDomainLogger(),
            httpClient: client,
          )
          .generateTextWithMessages(
            messages: messages,
            model: 'mistral-small-latest',
            baseUrl: 'https://offline.invalid/v1',
            apiKey: 'fixture-only',
            tools: tools,
            toolChoice: choice,
            temperature: temperature,
            maxCompletionTokens: maxOutput,
          )
          .drain<void>();
      return captured;
    } finally {
      client.close();
    }
  }
}

/// Fixed labels only. No model names, raw messages, IDs or hashes.
enum PrefixScenario {
  manual,
  append,
  earlierEdit,
  timer,
  checklist,
  neighbor,
  document,
  firstFold,
  incompleteCapture,
  lateSync,
  rejectedFold,
  goalClock,
  goalClockFirst,
  dailyCapture,
  dailyDraft,
  dailyRefine,
  dailyDigest,
  forcedReport,
  taskAppend,
  shuffled,
  taskNeighbor,
  toolReplay,
  editor,
  repair,
  refold,
  fold,
}

void reportPrefix(
  PrefixScenario scenario,
  RequestComparison sample, {
  int? days,
}) {
  if (const String.fromEnvironment('LOTTI_BENCHMARK').isEmpty) return;
  // ignore: avoid_print
  print(
    'REQUEST_PREFIX ${jsonEncode({'scenario': scenario.name, 'days': ?days, ...sample.toJson()})}',
  );
}
