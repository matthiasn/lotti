import 'dart:convert';

import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/services/secure_storage.dart';

/// Keystore key of this device's sign-in.
const String accountSessionKey = 'LOTTI_ACCOUNT_SESSION';

/// Keeps the [AccountSession] in the OS keystore, so it never reaches a
/// database, a backup or the sync.
class AccountStore {
  const new(this._storage);

  final SecureStorage _storage;

  /// The stored sign-in; null when there is none, or none this build can
  /// read — signing in again replaces it.
  Future<AccountSession?> load() async {
    try {
      final raw = await _storage.read(key: accountSessionKey);
      if (raw == null) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return AccountSession(
        token: json['token'] as String,
        account: Account(
          id: json['id'] as String,
          email: json['email'] as String,
        ),
      );
    } on Object {
      return null;
    }
  }

  Future<void> save(AccountSession session) => _storage.write(
    key: accountSessionKey,
    value: jsonEncode({
      'token': session.token,
      'id': session.account.id,
      'email': session.account.email,
    }),
  );

  Future<void> clear() => _storage.delete(key: accountSessionKey);
}
