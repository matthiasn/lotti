import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/util/lotti_ai_refusal.dart';
import 'package:lotti/features/ai/util/lotti_ai_refusal_message.dart';
import 'package:lotti/l10n/app_localizations_en.dart';

void main() {
  final messages = AppLocalizationsEn();

  test('each refusal says what to do about it, another failure nothing', () {
    String? message(Object error) => lottiAiRefusalMessage(messages, error);

    expect(
      message(Exception(LottiAiRefusal.limitReached.tag)),
      messages.lottiAiLimitReached,
    );
    expect(
      message(Exception(LottiAiRefusal.signedOut.tag)),
      messages.lottiAiSignedOut,
    );
    expect(message(Exception('HTTP 500')), isNull);
  });
}
