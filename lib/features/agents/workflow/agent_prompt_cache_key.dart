import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:lotti/classes/ai/ai_config.dart';

/// Derives a Mistral routing hint once per wake, shared by every tool turn.
///
/// The local host belongs to the active Lotti profile, even for guest worlds
/// with the same planner ID. Use it as a local HMAC key so neither the host
/// nor the route identifiers appear in the hint. A host rotation starts cold.
Future<String?> agentPromptCacheKey({
  required Future<String> Function() localHost,
  required AiConfigInferenceProvider provider,
  required String? profileId,
  required String agentId,
}) async {
  if (provider.inferenceProviderType != InferenceProviderType.mistral) {
    return null;
  }

  final String host;
  try {
    host = await localHost();
  } catch (_) {
    // An unavailable host must never block inference or share a fallback key.
    return null;
  }
  if (host.isEmpty) return null;
  final scope = jsonEncode([provider.id, profileId, agentId]);
  return Hmac(sha256, utf8.encode(host)).convert(utf8.encode(scope)).toString();
}
