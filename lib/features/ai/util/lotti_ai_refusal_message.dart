import 'package:lotti/features/ai/util/lotti_ai_refusal.dart';
import 'package:lotti/l10n/app_localizations.dart';

/// What to say when the account's AI turned [error]'s request down: the fix is
/// in the account, not with a provider or its key. Null for any other failure.
String? lottiAiRefusalMessage(AppLocalizations messages, Object? error) =>
    switch (LottiAiRefusal.of(error)) {
      LottiAiRefusal.limitReached => messages.lottiAiLimitReached,
      LottiAiRefusal.signedOut => messages.lottiAiSignedOut,
      null => null,
    };
