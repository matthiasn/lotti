import 'package:lotti/features/account/state/account_sign_in_controller.dart';
import 'package:lotti/features/account/ui/account_sign_in_builder.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_companion.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_stage.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Signing in with an email address, on the stage every onboarding step
/// stands on: the address, the code sent to it, and then that it worked.
///
/// The account brings no AI of its own yet, so the last stage says that one
/// key is still needed and leads on to it. Leaving there keeps the account.
class OnboardingAccountPanel extends StatelessWidget {
  const new({
    required this.onBack,
    required this.onClose,
    required this.onUseKey,
    super.key,
  });

  /// Back to the welcome, from the address.
  final VoidCallback onBack;
  final VoidCallback onClose;

  /// Goes on to the one key, once signed in.
  final VoidCallback onUseKey;

  @override
  Widget build(BuildContext context) => AccountSignInBuilder(
    builder: (context, view) => switch (view.state.stage) {
      AccountSignInStage.email => _email(context, view),
      AccountSignInStage.code => _code(context, view),
      AccountSignInStage.done => _done(context),
    },
  );

  Widget _email(BuildContext context, AccountSignInView view) {
    final messages = context.messages;
    return OnboardingStage(
      companion: const OnboardingCompanion(
        beat: OnboardingCompanionBeat.account,
      ),
      title: messages.accountEmailTitle,
      text: messages.accountEmailText,
      showBack: true,
      onBack: view.state.busy ? null : onBack,
      onClose: onClose,
      helper: Text(messages.accountPrivacyNote),
      primary: OnboardingStageAction(
        label: messages.accountSendCodeButton,
        onPressed: view.onSubmit,
        icon: LottiIcons.forward,
      ),
      primaryLoading: view.state.busy,
      child: view.field,
    );
  }

  Widget _code(BuildContext context, AccountSignInView view) {
    final messages = context.messages;
    return OnboardingStage(
      companion: const OnboardingCompanion(
        beat: OnboardingCompanionBeat.account,
      ),
      title: messages.accountCodeTitle,
      text: messages.accountCodeSent(view.state.email),
      showBack: true,
      onBack: view.onChangeEmail,
      onClose: onClose,
      helper: Text(messages.accountCodeNote),
      secondary: OnboardingStageAction(
        label: messages.accountResendButton,
        onPressed: view.onResend,
      ),
      primary: OnboardingStageAction(
        label: messages.accountSignInButton,
        onPressed: view.onSubmit,
        icon: LottiIcons.forward,
      ),
      primaryLoading: view.state.busy,
      child: view.field,
    );
  }

  Widget _done(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return OnboardingStage(
      companion: const OnboardingCompanion(
        beat: OnboardingCompanionBeat.accountReady,
      ),
      title: messages.onboardingAccountReadyTitle,
      text: messages.onboardingAccountReadyText,
      onClose: onClose,
      secondary: OnboardingStageAction(
        label: messages.onboardingWelcomeSkipButton,
        onPressed: onClose,
      ),
      primary: OnboardingStageAction(
        label: messages.onboardingWelcomeUseKeyButton,
        onPressed: onUseKey,
        icon: LottiIcons.forward,
      ),
      child: Text(
        messages.onboardingAccountReadyDetail,
        style: tokens.typography.styles.body.bodyMedium.copyWith(
          color: tokens.colors.text.mediumEmphasis,
        ),
      ),
    );
  }
}
