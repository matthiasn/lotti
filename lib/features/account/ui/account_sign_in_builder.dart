import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/account/state/account_sign_in_controller.dart';
import 'package:lotti/features/account/ui/account_sign_in_fields.dart';
import 'package:material_ui/material_ui.dart';

/// Signing in as its surroundings show it: where it stands, the field to
/// fill, and what the buttons do.
@immutable
class AccountSignInView {
  const new({
    required this.state,
    required this.field,
    required this.onSubmit,
    required this.onResend,
    required this.onChangeEmail,
  });

  final AccountSignInState state;
  final Widget field;

  /// Goes on with what was entered; null while there is nothing to go on
  /// with, or a try is running.
  final VoidCallback? onSubmit;

  /// These two are null while a try is running.
  final VoidCallback? onResend;
  final VoidCallback? onChangeEmail;
}

/// Holds what the user types while signing in and leaves the layout to
/// [builder], so the welcome and the Settings page cannot come to behave
/// differently.
class AccountSignInBuilder extends ConsumerStatefulWidget {
  const new({required this.builder, super.key});

  final Widget Function(BuildContext context, AccountSignInView view) builder;

  @override
  ConsumerState<AccountSignInBuilder> createState() =>
      _AccountSignInBuilderState();
}

class _AccountSignInBuilderState extends ConsumerState<AccountSignInBuilder> {
  final _email = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(accountSignInControllerProvider);
    final notifier = ref.read(accountSignInControllerProvider.notifier);
    final asksForCode = state.stage == AccountSignInStage.code;
    final ready = asksForCode
        ? AccountSignInController.codeDigits(_code.text).length ==
              AccountSignInController.codeLength
        : _email.text.trim().isNotEmpty;

    Future<void> submit() => asksForCode
        ? notifier.submitCode(_code.text)
        : notifier.sendCode(_email.text);
    Future<void> resend() {
      _code.clear();
      return notifier.resendCode();
    }

    final onSubmit = ready && !state.busy ? submit : null;

    return widget.builder(
      context,
      AccountSignInView(
        state: state,
        field: AccountSignInField(
          stage: state.stage,
          controller: asksForCode ? _code : _email,
          enabled: !state.busy,
          failure: state.failure,
          onChanged: () {
            notifier.clearFailure();
            // Whether there is enough to go on with may have changed.
            setState(() {});
          },
          onSubmitted: () => onSubmit?.call(),
        ),
        onSubmit: onSubmit,
        onResend: state.busy ? null : resend,
        onChangeEmail: state.busy
            ? null
            : () {
                _code.clear();
                notifier.changeEmail();
              },
      ),
    );
  }
}
