import 'dart:convert';
import 'dart:math';

import 'package:lotti/features/ai/service/text_chunker.dart';
import 'package:openai_dart/openai_dart.dart';

/// Estimate framed input, including compact JSON, IDs and transcripts with
/// few spaces. The byte floor also catches large blobs after a short header.
int estimateInputTokens(String text) =>
    max(TextChunker.estimateTokens(text), (utf8.encode(text).length + 3) ~/ 4);

/// Estimate the logical request before any provider reshaping. Count tool
/// pairs, framing and signatures without changing the messages being sent.
/// The shared route has no authoritative model window or output reserve.
int estimateConversationInput({
  required List<ChatMessage> messages,
  required List<Tool>? tools,
  required ToolChoice? toolChoice,
  required Map<String, String> signatures,
}) => estimateInputTokens(
  jsonEncode({
    'messages': messages,
    'tools': ?tools,
    'tool_choice': ?toolChoice?.toJson(),
    if (signatures.isNotEmpty) 'signatures': signatures,
  }),
);
