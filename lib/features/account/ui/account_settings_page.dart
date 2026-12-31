import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_ai_controller.dart';
import 'package:lotti/features/account/state/account_controller.dart';
import 'package:lotti/features/account/state/account_providers.dart';
import 'package:lotti/features/account/state/account_sign_in_controller.dart';
import 'package:lotti/features/account/ui/account_ai_usage_section.dart';
import 'package:lotti/features/account/ui/account_sign_in_builder.dart';
import 'package:lotti/features/account/ui/account_sign_in_fields.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/lists/design_system_grouped_list.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:lotti/widgets/pages/sliver_box_adapter_page.dart';
import 'package:lotti/widgets/settings/settings_icon.dart';
import 'package:material_ui/material_ui.dart';

/// The phone's page around [AccountSettingsBody].
class AccountSettingsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => SliverBoxAdapterPage(
    title: context.messages.accountTitle,
    showBackButton: true,
    child: const AccountSettingsBody(),
  );
}

/// Settings → Account: signing in, or who is signed in with the ways out —
/// signing this device out, and deleting the account. Empty in a build or a
/// world without accounts, where only a typed address leads here.
class AccountSettingsBody extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(accountAvailableProvider)) return const SizedBox.shrink();
    final session = ref.watch(accountControllerProvider);
    // Nothing until the keystore has answered, so a signed-in user never
    // sees the form flash by.
    if (!session.hasValue) return const SizedBox.shrink();
    return switch (session.value) {
      null => const _SignIn(),
      final session => _SignedIn(account: session.account),
    };
  }
}

class _SignIn extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final gap = SizedBox(height: tokens.spacing.step5);

    return Padding(
      padding: EdgeInsets.all(tokens.spacing.step5),
      child: AccountSignInBuilder(
        builder: (context, view) {
          final asksForCode = view.state.stage == AccountSignInStage.code;
          Widget note(String text) => Text(
            text,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              note(
                asksForCode
                    ? messages.accountCodeSent(view.state.email)
                    : messages.accountEmailText,
              ),
              gap,
              view.field,
              gap,
              DesignSystemButton(
                label: asksForCode
                    ? messages.accountSignInButton
                    : messages.accountSendCodeButton,
                onPressed: view.onSubmit,
                isLoading: view.state.busy,
                size: DesignSystemButtonSize.large,
                fullWidth: true,
              ),
              if (asksForCode)
                Padding(
                  padding: EdgeInsets.only(top: tokens.spacing.step3),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      DesignSystemButton(
                        label: messages.accountResendButton,
                        onPressed: view.onResend,
                        variant: DesignSystemButtonVariant.tertiary,
                      ),
                      DesignSystemButton(
                        label: messages.accountChangeEmailButton,
                        onPressed: view.onChangeEmail,
                        variant: DesignSystemButtonVariant.tertiary,
                      ),
                    ],
                  ),
                ),
              gap,
              note(
                asksForCode
                    ? messages.accountCodeNote
                    : messages.accountPrivacyNote,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SignedIn extends ConsumerStatefulWidget {
  const new({required this.account});

  final Account account;

  @override
  ConsumerState<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends ConsumerState<_SignedIn> {
  var _deleting = false;

  @override
  void initState() {
    super.initState();
    // Opening the page is when it matters whether the account is still
    // there; it may have been deleted from another device.
    // [AccountController.verify] settles its own failures.
    ref.read(accountControllerProvider.notifier).verify().ignore();
    // The same goes for how much AI is left.
    ref.invalidate(accountAiControllerProvider);
  }

  Future<void> _delete() async {
    final messages = context.messages;
    // Taken now: a sign-in that turns out to be gone puts the form in this
    // row's place before the reason can be said.
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmationModal(
      context: context,
      title: messages.accountDeleteQuestion,
      message: messages.accountDeleteWarning,
      confirmLabel: messages.accountDeleteTitle,
    );
    if (!confirmed || !mounted) return;
    setState(() => _deleting = true);
    try {
      await ref.read(accountControllerProvider.notifier).deleteAccount();
    } on AccountException catch (e) {
      messenger.showDesignSystemToast(
        tone: DesignSystemToastTone.error,
        title: accountFailureMessage(messages, e.failure),
      );
    }
    if (mounted) setState(() => _deleting = false);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final indent = SettingsIcon.dividerIndent(tokens);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.account.email,
                  style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                    color: tokens.colors.text.highEmphasis,
                  ),
                ),
                SizedBox(height: tokens.spacing.step1),
                Text(
                  messages.accountPrivacyNote,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              ],
            ),
          ),
          const AccountAiUsageSection(),
          SizedBox(height: tokens.spacing.step5),
          DesignSystemGroupedList(
            children: [
              DesignSystemListItem(
                title: messages.accountSignOutTitle,
                subtitle: messages.accountSignOutSubtitle,
                leading: const SettingsIcon(icon: LottiIcons.signOut),
                showDivider: true,
                dividerIndent: indent,
                onTap: _deleting
                    ? null
                    : ref.read(accountControllerProvider.notifier).signOut,
              ),
              DesignSystemListItem(
                title: messages.accountDeleteTitle,
                subtitle: messages.accountDeleteSubtitle,
                leading: const SettingsIcon(icon: LottiIcons.delete),
                dividerIndent: indent,
                onTap: _deleting ? null : _delete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
