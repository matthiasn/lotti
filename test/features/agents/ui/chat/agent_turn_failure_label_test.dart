import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/chat/agent_turn_failure_label.dart';
import 'package:lotti/features/ai/util/lotti_ai_refusal.dart';
import 'package:lotti/l10n/app_localizations_en.dart';

void main() {
  final messages = AppLocalizationsEn();

  test("a used-up month of the account is not a provider's empty balance", () {
    final cause = Exception(
      'Mistral API error (HTTP 402, ${LottiAiRefusal.limitReached.tag})',
    );
    expect(
      agentTurnFailureLabel(messages, cause),
      messages.lottiAiLimitReached,
    );
  });

  test('a failure that is not about the turn has no line of its own', () {
    expect(agentTurnFailureLabel(messages, null), isNull);
  });
}
