import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:meta/meta.dart';

/// Why something the user asked of their account did not happen, in the
/// terms the screens need to say what to do about it.
enum AccountFailure {
  /// No connection, a timeout, or a TLS failure.
  offline,

  /// The service does not take the address for an email address.
  invalidEmail,

  /// The code is wrong, spent or too old.
  invalidCode,

  /// The stored sign-in is no longer accepted: it ran out, or the account is
  /// gone — perhaps by a delete whose answer never arrived.
  signedOut,

  /// Too many tries from here or for this address.
  rateLimited,

  /// The service failed, or answered something this app cannot read.
  service,

  /// The device's keystore did not take the sign-in.
  notStored,
}

class AccountException implements Exception {
  const new(this.failure);

  final AccountFailure failure;

  @override
  String toString() => 'AccountException(${failure.name})';
}

/// The Lotti account: an id and the email address it was made with. It
/// carries nothing of what the user writes.
@immutable
class Account {
  const new({required this.id, required this.email});

  final String id;
  final String email;

  @override
  bool operator ==(Object other) =>
      other is Account && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}

/// This device's sign-in: the account, and the secret that speaks for it.
@immutable
class AccountSession {
  const new({required this.token, required this.account});

  final String token;
  final Account account;

  @override
  bool operator ==(Object other) =>
      other is AccountSession &&
      other.token == token &&
      other.account == account;

  @override
  int get hashCode => Object.hash(token, account);
}

/// How much of the month's AI the account has used.
@immutable
class AccountAiUsage {
  const new({required this.usedPercent, required this.resetsAt});

  /// 0 to 100, rounded down.
  final int usedPercent;

  /// When the next month's share starts.
  final DateTime resetsAt;

  bool get usedUp => usedPercent >= 100;

  @override
  bool operator ==(Object other) =>
      other is AccountAiUsage &&
      other.usedPercent == usedPercent &&
      other.resetsAt == resetsAt;

  @override
  int get hashCode => Object.hash(usedPercent, resetsAt);
}

/// HTTP client for the account service.
///
/// Talks to one configured base URL and follows no redirects, so neither a
/// code nor the session token can be sent anywhere else.
class AccountApi {
  new({required this.baseUrl, http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  static const timeout = Duration(seconds: 15);

  final Uri baseUrl;
  final http.Client _http;

  /// Has a code sent to [email]. The service answers the same whether or not
  /// the address may sign up, so success does not mean that mail is coming.
  ///
  /// Returns the challenge the code answers: it works with no other.
  Future<String> requestCode(String email) async => _string(
    await _send('POST', 'account/codes', body: {'email': email}),
    'challenge',
  );

  /// Trades the code sent to [email] for [challenge] for a session, making the account if
  /// there is none yet.
  Future<AccountSession> signIn({
    required String email,
    required String challenge,
    required String code,
  }) async {
    final json = await _send(
      'POST',
      'account/sessions',
      body: {'email': email, 'challenge': challenge, 'code': code},
      unauthorized: AccountFailure.invalidCode,
    );
    final account = json['account'];
    if (account is! Map<String, dynamic>) {
      throw const AccountException(AccountFailure.service);
    }
    return AccountSession(
      token: _string(json, 'token'),
      account: _account(account),
    );
  }

  /// The account [token] speaks for.
  Future<Account> account(String token) async =>
      _account(await _send('GET', 'account', token: token));

  /// Ends the session [token] stands for.
  Future<void> signOut(String token) =>
      _send('DELETE', 'account/sessions/current', token: token);

  /// Deletes the account, and with it every session it has.
  Future<void> deleteAccount(String token) =>
      _send('DELETE', 'account', token: token);

  /// Where the account's AI is called: Mistral's API, with the session token
  /// as its key.
  Uri get aiBaseUrl => baseUrl.resolve('api/v1/ai');

  /// What [token]'s account has used of the month's AI, or null when the
  /// service offers no AI.
  Future<AccountAiUsage?> aiUsage(String token) async {
    final json = await _send('GET', 'ai/usage', token: token, orNone: true);
    if (json.isEmpty) return null;
    final used = json['used_percent'];
    final resetsAt = DateTime.tryParse(_string(json, 'resets_at'));
    if (used is! int || resetsAt == null) {
      throw const AccountException(AccountFailure.service);
    }
    return AccountAiUsage(usedPercent: used, resetsAt: resetsAt);
  }

  void close() => _http.close();

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    String? token,
    Map<String, Object?>? body,
    AccountFailure unauthorized = AccountFailure.signedOut,
    // Whether a 404 is an answer, returned as an empty object.
    bool orNone = false,
  }) async {
    final request = http.Request(method, baseUrl.resolve('api/v1/$path'))
      ..followRedirects = false;
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _http.send(request).timeout(timeout),
      ).timeout(timeout);
    } on TimeoutException {
      throw const AccountException(AccountFailure.offline);
    } on IOException {
      // No route, a refused connection, a failed TLS handshake.
      throw const AccountException(AccountFailure.offline);
    } on http.ClientException {
      throw const AccountException(AccountFailure.offline);
    }

    final json = _decode(response);
    final status = response.statusCode;
    if (status == 204 || (status == 404 && orNone)) return const {};
    if (status >= 200 && status < 300 && json != null) return json;
    throw AccountException(
      switch (status) {
        400 when json?['error'] == 'invalid_email' =>
          AccountFailure.invalidEmail,
        401 => unauthorized,
        429 => AccountFailure.rateLimited,
        _ => AccountFailure.service,
      },
    );
  }

  static Map<String, dynamic>? _decode(http.Response response) {
    try {
      // Reading the body can fail too: on bytes that are not in the charset
      // it names, or a content type that is none.
      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  static Account _account(Map<String, dynamic> json) =>
      Account(id: _string(json, 'id'), email: _string(json, 'email'));

  static String _string(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String && value.isNotEmpty) return value;
    throw const AccountException(AccountFailure.service);
  }
}
