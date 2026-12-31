import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/account/state/account_ai_controller.dart';
import 'package:lotti/features/account/state/account_sign_in_controller.dart';
import 'package:lotti/features/account/ui/account_sign_in_builder.dart';
import 'package:lotti/features/account/ui/account_sign_in_fields.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_companion.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_stage.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_step_fade.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Signing in with an email address, on the stage every onboarding step
/// stands on: the address, the code sent to it, and then that it worked.
///
/// The last stage goes by whether the service has AI for the account. With it
/// the app is ready and the areas come next; without it one key is still
/// needed, and the stage leads on to that. Leaving there keeps the account.
class OnboardingAccountPanel extends StatelessWidget {
  const new({
    required this.onBack,
    required this.onClose,
    required this.onUseKey,
    required this.onUseAccount,
    super.key,
  });

  /// Back to the welcome, from the address.
  final VoidCallback onBack;
  final VoidCallback onClose;

  /// Goes on to the one key, once signed in.
  final VoidCallback onUseKey;

  /// Goes on with the account's own AI, once it is set up.
  final VoidCallback onUseAccount;

  @override
  Widget build(BuildContext context) => AccountSignInBuilder(
    // The address and the code share a key: the keyboard stays up between
    // them, so only the way on from it fades.
    builder: (context, view) => OnboardingStepFade(
      child: KeyedSubtree(
        key: ValueKey(view.state.stage == AccountSignInStage.done),
        child: switch (view.state.stage) {
          AccountSignInStage.email => _email(context, view),
          AccountSignInStage.code => _code(context, view),
          AccountSignInStage.done => _SignedIn(
            onClose: onClose,
            onUseKey: onUseKey,
            onUseAccount: onUseAccount,
          ),
        },
      ),
    ),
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
      companion: OnboardingCompanion(
        beat: view.state.busy
            ? OnboardingCompanionBeat.accountChecking
            : OnboardingCompanionBeat.account,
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
}

class _SignedIn extends ConsumerWidget {
  const new({
    required this.onClose,
    required this.onUseKey,
    required this.onUseAccount,
  });

  final VoidCallback onClose;
  final VoidCallback onUseKey;
  final VoidCallback onUseAccount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final ai = ref.watch(accountAiControllerProvider);
    final useKey = OnboardingStageAction(
      label: messages.onboardingWelcomeUseKeyButton,
      onPressed: onUseKey,
      icon: LottiIcons.forward,
    );

    if (ai.isLoading && ai.value == null) {
      return _stage(
        context,
        text: messages.onboardingAccountAiChecking,
        primary: OnboardingStageAction(
          label: messages.onboardingCategoryContinue,
          onPressed: null,
        ),
        primaryLoading: true,
      );
    }
    if (ai.hasError) {
      return _stage(
        context,
        text: accountAiFailureMessage(messages, ai.error),
        secondary: useKey,
        primary: OnboardingStageAction(
          label: messages.aiInferenceErrorRetryButton,
          onPressed: ref.read(accountAiControllerProvider.notifier).refresh,
          icon: LottiIcons.refresh,
        ),
      );
    }
    if (ai.value == null) {
      return _stage(
        context,
        text: messages.onboardingAccountReadyText,
        detail: messages.onboardingAccountReadyDetail,
        secondary: OnboardingStageAction(
          label: messages.onboardingWelcomeSkipButton,
          onPressed: onClose,
        ),
        primary: useKey,
      );
    }
    return _stage(
      context,
      text: messages.onboardingAccountAiText,
      detail: messages.accountAiNote,
      secondary: useKey,
      primary: OnboardingStageAction(
        label: messages.onboardingCategoryContinue,
        onPressed: onUseAccount,
        icon: LottiIcons.forward,
      ),
    );
  }

  Widget _stage(
    BuildContext context, {
    required String text,
    required OnboardingStageAction primary,
    String? detail,
    OnboardingStageAction? secondary,
    bool primaryLoading = false,
  }) {
    final tokens = context.designTokens;
    return OnboardingStage(
      companion: const OnboardingCompanion(
        beat: OnboardingCompanionBeat.accountReady,
      ),
      title: context.messages.onboardingAccountReadyTitle,
      text: text,
      onClose: onClose,
      secondary: secondary,
      primary: primary,
      primaryLoading: primaryLoading,
      child: detail == null
          ? const SizedBox.shrink()
          : Text(
              detail,
              style: tokens.typography.styles.body.bodyMedium.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
    );
  }
}
