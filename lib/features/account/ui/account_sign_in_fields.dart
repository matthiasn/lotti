import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_sign_in_controller.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// What went wrong and what to do about it, in the user's words.
String accountFailureMessage(
  AppLocalizations messages,
  AccountFailure failure,
) => switch (failure) {
  AccountFailure.offline => messages.accountErrorOffline,
  AccountFailure.invalidEmail => messages.accountErrorInvalidEmail,
  AccountFailure.invalidCode => messages.accountErrorInvalidCode,
  AccountFailure.signedOut => messages.accountErrorSignedOut,
  AccountFailure.rateLimited => messages.accountErrorRateLimited,
  AccountFailure.service => messages.accountErrorService,
  AccountFailure.notStored => messages.accountErrorNotStored,
};

/// Why the account's AI could not be set up, for the [error] that stopped it.
String accountAiFailureMessage(AppLocalizations messages, Object? error) =>
    accountFailureMessage(
      messages,
      error is AccountException ? error.failure : AccountFailure.service,
    );

/// The field signing in asks for at [stage] — the address, then the code —
/// with why the last try failed under it. Shared by the welcome and the
/// Settings page, which each put their own words and buttons around it.
class AccountSignInField extends StatelessWidget {
  const new({
    required this.stage,
    required this.controller,
    required this.enabled,
    required this.onChanged,
    required this.onSubmitted,
    this.focusNode,
    this.failure,
    this.resent = false,
    super.key,
  });

  final AccountSignInStage stage;
  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;
  final FocusNode? focusNode;
  final AccountFailure? failure;

  /// Says that another code was asked for. It cannot say that one is coming:
  /// the service does not tell.
  final bool resent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final asksForCode = stage == AccountSignInStage.code;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DesignSystemTextInput(
          // Its own field per stage, so each opens focused.
          key: ValueKey(stage),
          controller: controller,
          focusNode: focusNode,
          label: asksForCode
              ? messages.accountCodeLabel
              : messages.accountEmailLabel,
          leadingIcon: asksForCode ? LottiIcons.key : LottiIcons.mail,
          keyboardType: asksForCode
              ? TextInputType.number
              : TextInputType.emailAddress,
          autofillHints: [
            if (asksForCode) AutofillHints.oneTimeCode else AutofillHints.email,
          ],
          autofocus: true,
          enabled: enabled,
          onChanged: (_) => onChanged(),
          onSubmitted: (_) => onSubmitted(),
        ),
        if (resent)
          Padding(
            padding: EdgeInsets.only(top: tokens.spacing.step3),
            child: Semantics(
              liveRegion: true,
              child: Text(
                messages.accountCodeResent,
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
            ),
          ),
        if (failure case final failure?)
          Padding(
            padding: EdgeInsets.only(top: tokens.spacing.step3),
            // Under the field rather than in it: the field cuts its own
            // error line short, and these say what to do.
            child: Semantics(
              liveRegion: true,
              child: Text(
                accountFailureMessage(messages, failure),
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  color: tokens.colors.alert.error.ink,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
