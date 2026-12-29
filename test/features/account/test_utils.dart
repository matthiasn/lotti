import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/misc.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_providers.dart';
import 'package:lotti/features/account/state/account_store.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks/mocks.dart';

final Uri testAccountBaseUrl = Uri.parse('https://api.example.com/');

const testAccount = Account(id: 'acc-1', email: 'pip@example.com');

/// What asking for a code is answered with.
const testChallenge = 'challenge-1';

const testSession = AccountSession(token: 'token-1', account: testAccount);

http.Response accountJson(Object body, {int status = 200}) =>
    http.Response(jsonEncode(body), status);

http.Response accountError(int status, String code) =>
    accountJson({'error': code}, status: status);

/// The account service as the app sees it: every call goes well until
/// [answers] says otherwise, by `METHOD path`.
class FakeAccountService {
  static const codes = 'POST /api/v1/account/codes';
  static const sessions = 'POST /api/v1/account/sessions';
  static const account = 'GET /api/v1/account';
  static const signOut = 'DELETE /api/v1/account/sessions/current';
  static const delete = 'DELETE /api/v1/account';

  final requests = <http.Request>[];

  final Map<String, http.Response Function()> answers = {
    codes: () => accountJson({'challenge': testChallenge}, status: 202),
    sessions: () => accountJson({
      'token': testSession.token,
      'created': true,
      'account': {'id': testAccount.id, 'email': testAccount.email},
    }),
    account: () =>
        accountJson({'id': testAccount.id, 'email': testAccount.email}),
    signOut: () => http.Response('', 204),
    delete: () => http.Response('', 204),
  };

  /// While set, calls wait for it before they are answered.
  Completer<void>? hold;

  List<String> get calls => [
    for (final request in requests) '${request.method} ${request.url.path}',
  ];

  late final api = AccountApi(
    baseUrl: testAccountBaseUrl,
    httpClient: MockClient((request) async {
      requests.add(request);
      await hold?.future;
      return answers['${request.method} ${request.url.path}']!();
    }),
  );
}

/// A keystore holding only the account's record, which [refuses] to write or
/// delete when told to.
class FakeAccountKeystore {
  new({this.value}) {
    when(
      () => storage.read(key: accountSessionKey),
    ).thenAnswer((_) async => value);
    when(
      () => storage.write(
        key: accountSessionKey,
        value: any(named: 'value'),
      ),
    ).thenAnswer((invocation) async {
      if (refuses) throw StateError('keystore locked');
      value = invocation.namedArguments[#value] as String;
    });
    when(() => storage.delete(key: accountSessionKey)).thenAnswer((_) async {
      if (refuses) throw StateError('keystore locked');
      value = null;
    });
  }

  /// A keystore in which [testSession] is signed in.
  factory signedIn() => FakeAccountKeystore(
    value: jsonEncode({
      'token': testSession.token,
      'id': testAccount.id,
      'email': testAccount.email,
    }),
  );

  final storage = MockSecureStorage();
  String? value;
  bool refuses = false;
}

/// An app built with an account service, talking to [service] and keeping
/// its sign-in in [keystore].
List<Override> accountOverrides({
  required FakeAccountService service,
  required FakeAccountKeystore keystore,
}) => [
  accountBaseUrlProvider.overrideWithValue(testAccountBaseUrl),
  accountApiProvider.overrideWithValue(service.api),
  secureStorageProvider.overrideWithValue(keystore.storage),
];
