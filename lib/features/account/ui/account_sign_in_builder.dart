import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/account/api/account_api.dart';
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
  final _emailFocus = FocusNode();
  final _codeFocus = FocusNode();

  /// The digits last sent, so each code goes off by itself only once.
  var _tried = '';

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _emailFocus.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  /// Puts the cursor back where something has to be corrected: entering from
  /// the keyboard had taken it away. After any other failure there is nothing
  /// to type, so the keyboard goes: it would only cover the button to try
  /// again.
  void _refocus(AccountSignInState? before, AccountSignInState now) {
    if (before?.busy != true || now.failure == null) return;
    final focus = switch (now.failure) {
      AccountFailure.invalidEmail => _emailFocus,
      AccountFailure.invalidCode => _codeFocus,
      _ => null,
    };
    if (focus == null) {
      _emailFocus.unfocus();
      _codeFocus.unfocus();
      return;
    }
    // Once the field is on again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) focus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(accountSignInControllerProvider, _refocus);
    final state = ref.watch(accountSignInControllerProvider);
    final notifier = ref.read(accountSignInControllerProvider.notifier);
    final asksForCode = state.stage == AccountSignInStage.code;
    final ready = asksForCode
        ? AccountSignInController.codeDigits(_code.text).length ==
              AccountSignInController.codeLength
        : _email.text.trim().isNotEmpty;

    Future<void> submit() {
      if (!asksForCode) return notifier.sendCode(_email.text);
      _tried = AccountSignInController.codeDigits(_code.text);
      return notifier.submitCode(_code.text);
    }

    Future<void> resend() {
      _code.clear();
      _tried = '';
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
          focusNode: asksForCode ? _codeFocus : _emailFocus,
          failure: state.failure,
          resent: state.resent,
          onChanged: () {
            notifier.clearFailure();
            final digits = AccountSignInController.codeDigits(_code.text);
            // A whole code needs no button, which matters on an iPhone: its
            // number pad has no return key and lies over the button.
            if (asksForCode &&
                !state.busy &&
                digits.length == AccountSignInController.codeLength &&
                digits != _tried) {
              submit();
              return;
            }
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
                _tried = '';
                notifier.changeEmail();
              },
      ),
    );
  }
}
