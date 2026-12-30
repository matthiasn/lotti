import 'dart:async';

import 'package:lotti/features/ai/model/inference_error.dart';
import 'package:lotti/features/ai/util/ai_error_utils.dart';
import 'package:lotti/features/ai/util/lotti_ai_refusal_message.dart';
import 'package:lotti/l10n/app_localizations.dart';

/// What an agent chat says about a turn whose wake failed with [cause]: the
/// provider's own words when a provider answered — an empty balance said as
/// such, and a refusal by the account's AI with what to do about it — that it
/// took too long or could not be reached, or null for anything else, which
/// gets the chat's generic line.
String? agentTurnFailureLabel(AppLocalizations messages, Object? cause) {
  // The wake runtime ends a run the user stopped with this one.
  if (cause is TimeoutException && cause.message == 'cancelled') return null;
  final refusal = lottiAiRefusalMessage(messages, cause);
  if (refusal != null) return refusal;
  final message = AiErrorUtils.providerMessage(cause);
  if (message == null) {
    return switch (AiErrorUtils.categorizeError(cause).type) {
      InferenceErrorType.timeout => messages.frontChatFailedTimeout,
      InferenceErrorType.networkConnection => messages.frontChatFailedNetwork,
      _ => null,
    };
  }
  return AiErrorUtils.isOutOfCredit(cause)
      ? messages.agentChatFailedOutOfCredit(message)
      : messages.agentChatFailedProviderSaid(message);
}
