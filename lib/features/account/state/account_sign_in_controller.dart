import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_controller.dart';
import 'package:lotti/features/account/state/account_providers.dart';
import 'package:meta/meta.dart';

/// What signing in asks for next.
enum AccountSignInStage {
  /// The address to send a code to.
  email,

  /// The code that was sent.
  code,

  /// Nothing: the user is signed in.
  done,
}

@immutable
class AccountSignInState {
  const new({
    this.stage = AccountSignInStage.email,
    this.email = '',
    this.busy = false,
    this.failure,
  });

  final AccountSignInStage stage;

  /// The address the code went to; empty until one was asked for.
  final String email;
  final bool busy;

  /// Why the last try failed; null once the user changes what they entered.
  final AccountFailure? failure;
}

final NotifierProvider<AccountSignInController, AccountSignInState>
accountSignInControllerProvider =
    NotifierProvider.autoDispose<AccountSignInController, AccountSignInState>(
      AccountSignInController.new,
      name: 'accountSignInControllerProvider',
    );

/// Signing in, from the address to the session. Sign-up is the same: the
/// service makes the account with the first code that is right.
class AccountSignInController extends Notifier<AccountSignInState> {
  static final _notADigit = RegExp(r'\D');

  /// How many digits a code has.
  static const codeLength = 6;

  /// The digits of [input]: a code is pasted with spaces as often as not.
  static String codeDigits(String input) => input.replaceAll(_notADigit, '');

  @override
  AccountSignInState build() => const AccountSignInState();

  /// Sends a code to [email] and asks for it.
  Future<void> sendCode(String email) => _run(
    email: email.trim(),
    next: AccountSignInStage.code,
    action: (email) => ref.read(accountApiProvider).requestCode(email),
  );

  /// Sends another code to the same address.
  Future<void> resendCode() => sendCode(state.email);

  Future<void> submitCode(String input) => _run(
    email: state.email,
    next: AccountSignInStage.done,
    action: (email) => ref
        .read(accountControllerProvider.notifier)
        .signIn(email: email, code: codeDigits(input)),
  );

  /// Back to the address, to correct it.
  void changeEmail() => state = AccountSignInState(email: state.email);

  /// The user is correcting what failed.
  void clearFailure() {
    if (state.failure == null) return;
    state = AccountSignInState(stage: state.stage, email: state.email);
  }

  Future<void> _run({
    required String email,
    required AccountSignInStage next,
    required Future<void> Function(String email) action,
  }) async {
    if (state.busy) return;
    final stage = state.stage;
    state = AccountSignInState(stage: stage, email: email, busy: true);
    AccountFailure? failure;
    try {
      await action(email);
    } on AccountException catch (e) {
      failure = e.failure;
    }
    if (!ref.mounted) return;
    state = AccountSignInState(
      stage: failure == null ? next : stage,
      email: email,
      failure: failure,
    );
  }
}
