import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_providers.dart';
import 'package:lotti/features/ai/services/lotti_ai_connection.dart';

final AsyncNotifierProvider<AccountController, AccountSession?>
accountControllerProvider =
    AsyncNotifierProvider<AccountController, AccountSession?>(
      AccountController.new,
      name: 'accountControllerProvider',
    );

/// This device's sign-in, null while signed out. Watched only where
/// [accountAvailableProvider] is true.
class AccountController extends AsyncNotifier<AccountSession?> {
  @override
  Future<AccountSession?> build() => ref.watch(accountStoreProvider).load();

  /// The last sign-in's record being dropped. A new one is stored only after
  /// it, or the late removal would take the new one too.
  Future<void>? _dropping;

  AccountApi get _api => ref.read(accountApiProvider);

  /// Signs in with the [code] sent to [email].
  ///
  /// A session the keystore refuses would be gone on the next start, so it
  /// is ended again rather than half kept.
  Future<void> signIn({
    required String email,
    required String challenge,
    required String code,
  }) async {
    final api = _api;
    final session = await api.signIn(
      email: email,
      challenge: challenge,
      code: code,
    );
    final store = ref.read(accountStoreProvider);
    if (_dropping case final dropping?) await dropping;
    try {
      await store.save(session);
    } on Object {
      await _endSession(api, session.token);
      throw const AccountException(AccountFailure.notStored);
    }
    state = AsyncData(session);
  }

  /// Asks the service whether the sign-in still stands, and drops it when it
  /// does not: the account may have been deleted from another device. No
  /// answer leaves it as it is.
  Future<void> verify() async {
    final session = await future;
    if (session == null) return;
    try {
      await _api.account(session.token);
    } on AccountException catch (e) {
      if (e.failure == AccountFailure.signedOut) await _forget(session);
    }
  }

  /// Signs this device out, first here and then with the service: that works
  /// offline too, since without the token the session is of no use.
  Future<void> signOut() async {
    final session = await future;
    if (session == null) return;
    final api = _api;
    await _forget(session);
    await _endSession(api, session.token);
  }

  /// Deletes the account. Throws, and stays signed in, unless the service
  /// confirms it — except for a sign-in the service no longer knows, which
  /// is dropped. That is also what a second try meets when the first one did
  /// delete the account but its answer was lost, so nobody may be sent to
  /// sign in again: that would make the account anew.
  Future<void> deleteAccount() async {
    final session = await future;
    if (session == null) return;
    try {
      await _api.deleteAccount(session.token);
    } on AccountException catch (e) {
      if (e.failure == AccountFailure.signedOut) await _forget(session);
      rethrow;
    }
    await _forget(session);
  }

  /// Drops [session] unless another sign-in has replaced it meanwhile.
  Future<void> _forget(AccountSession session) async {
    if (state.value != session) return;
    await (_dropping = _drop());
  }

  /// Never throws.
  Future<void> _drop() async {
    final store = ref.read(accountStoreProvider);
    final ai = ref.read(lottiAiConnectionProvider);
    state = const AsyncData(null);
    try {
      await ai.disconnect();
    } on Object {
      // The token it holds is about to be worth nothing.
    }
    try {
      await store.clear();
    } on Object {
      // A keystore that keeps it brings it back on the next start, and
      // [verify] drops it then: the service no longer knows it.
    }
  }

  static Future<void> _endSession(AccountApi api, String token) async {
    try {
      await api.signOut(token);
    } on AccountException {
      // It runs out by itself.
    }
  }
}
