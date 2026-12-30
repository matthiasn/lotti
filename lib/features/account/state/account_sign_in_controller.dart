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
    this.challenge = '',
    this.busy = false,
    this.resent = false,
    this.failure,
  });

  final AccountSignInStage stage;

  /// The address the code went to; empty until one was asked for.
  final String email;

  /// What the code last asked for answers.
  final String challenge;
  final bool busy;

  /// Whether the last thing done was asking for another code.
  final bool resent;

  /// Why the last try failed; null once the user changes what they entered.
  final AccountFailure? failure;

  /// The same place to sign in, with how the last try stands.
  AccountSignInState _now({
    String? email,
    bool busy = false,
    bool resent = false,
    AccountFailure? failure,
  }) => AccountSignInState(
    stage: stage,
    email: email ?? this.email,
    challenge: challenge,
    busy: busy,
    resent: resent,
    failure: failure,
  );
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
  static const codeLength = 8;

  /// The digits of [input]: a code is pasted with spaces as often as not.
  static String codeDigits(String input) => input.replaceAll(_notADigit, '');

  /// Someone signed in already has nothing left to enter.
  @override
  AccountSignInState build() => AccountSignInState(
    stage: ref.read(accountControllerProvider).value == null
        ? AccountSignInStage.email
        : AccountSignInStage.done,
  );

  /// Sends a code to [email] and asks for it.
  Future<void> sendCode(String email) {
    final address = email.trim();
    final again = state.stage == AccountSignInStage.code;
    return _run(
      address,
      () async => AccountSignInState(
        stage: AccountSignInStage.code,
        email: address,
        challenge: await ref.read(accountApiProvider).requestCode(address),
        resent: again,
      ),
    );
  }

  /// Sends another code to the same address.
  Future<void> resendCode() => sendCode(state.email);

  Future<void> submitCode(String input) {
    final AccountSignInState(:email, :challenge) = state;
    return _run(email, () async {
      await ref
          .read(accountControllerProvider.notifier)
          .signIn(email: email, challenge: challenge, code: codeDigits(input));
      return AccountSignInState(stage: AccountSignInStage.done, email: email);
    });
  }

  /// Back to the address, to correct it.
  void changeEmail() => state = AccountSignInState(email: state.email);

  /// The user is correcting what failed.
  void clearFailure() {
    if (state.failure == null) return;
    state = state._now();
  }

  /// Runs [action] unless something is running, and goes where it leads; a
  /// failure stays where it was.
  Future<void> _run(
    String email,
    Future<AccountSignInState> Function() action,
  ) async {
    if (state.busy) return;
    final before = state;
    state = before._now(email: email, busy: true);
    AccountSignInState next;
    try {
      next = await action();
    } on AccountException catch (e) {
      next = before._now(email: email, failure: e.failure);
    }
    if (!ref.mounted) return;
    state = next;
  }
}
