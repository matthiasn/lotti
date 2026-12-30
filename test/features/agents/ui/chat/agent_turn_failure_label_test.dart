import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/chat/agent_turn_failure_label.dart';
import 'package:lotti/features/ai/util/lotti_ai_refusal.dart';
import 'package:lotti/l10n/app_localizations.dart';

void main() {
  final messages = lookupAppLocalizations(const Locale('en'));

  test('says that the provider took too long or could not be reached', () {
    expect(
      agentTurnFailureLabel(messages, TimeoutException('timeout')),
      messages.frontChatFailedTimeout,
    );
    expect(
      agentTurnFailureLabel(
        messages,
        const SocketException('Failed host lookup'),
      ),
      messages.frontChatFailedNetwork,
    );
  });

  test("a used-up month of the account is not a provider's empty balance", () {
    final cause = Exception(
      'Mistral API error (HTTP 402, ${LottiAiRefusal.limitReached.tag})',
    );
    expect(
      agentTurnFailureLabel(messages, cause),
      messages.lottiAiLimitReached,
    );
  });

  test('has no words of its own for a stopped run or an unknown error', () {
    for (final cause in [
      TimeoutException('cancelled'),
      StateError('internal detail'),
      null,
    ]) {
      expect(agentTurnFailureLabel(messages, cause), isNull);
    }
  });
}
