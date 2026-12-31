import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/misc.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_providers.dart';
import 'package:lotti/features/account/state/account_store.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/services/lotti_ai_connection.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks/mocks.dart';

final Uri testAccountBaseUrl = Uri.parse('https://api.example.com/');

const testAccount = Account(id: 'acc-1', email: 'pip@example.com');

/// What asking for a code is answered with.
const testChallenge = 'challenge-1';

const testSession = AccountSession(token: 'token-1', account: testAccount);

/// When the month's AI starts again: midday, so it is the same day in every
/// time zone the tests may run in.
final testAiResetsAt = DateTime.utc(2024, 4, 1, 12);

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
  static const usage = 'GET /api/v1/ai/usage';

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
    // A service without AI, until [offerAi].
    usage: () => http.Response('404 page not found', 404),
  };

  /// Makes the service offer AI, [usedPercent] of it used.
  void offerAi({int usedPercent = 0}) => answers[usage] = () => accountJson({
    'used_percent': usedPercent,
    'resets_at': testAiResetsAt.toIso8601String(),
  });

  /// While set, calls wait for it before they are answered.
  Completer<void>? hold;

  /// The same for [usage] alone.
  Completer<void>? holdUsage;

  List<String> get calls => [
    for (final request in requests) '${request.method} ${request.url.path}',
  ];

  late final api = AccountApi(
    baseUrl: testAccountBaseUrl,
    httpClient: MockClient((request) async {
      requests.add(request);
      await hold?.future;
      if (request.url.path.endsWith('/usage')) await holdUsage?.future;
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

/// The app's AI as the account turns it on and off: [token] is the credential
/// it has, null when it is off.
class FakeLottiAiConnection implements LottiAiConnection {
  String? token;
  String? baseUrl;

  /// Thrown by every call while set.
  Exception? failure;

  /// Keeps [disconnect] waiting while set.
  Completer<void>? hold;

  @override
  Future<void> connect({
    required String baseUrl,
    required String token,
    required bool Function() stillWanted,
  }) async {
    if (failure case final failure?) throw failure;
    if (!stillWanted()) return;
    this.baseUrl = baseUrl;
    this.token = token;
  }

  @override
  Future<void> disconnect() async {
    await hold?.future;
    if (failure case final failure?) throw failure;
    token = null;
  }
}

/// An app built with an account service, talking to [service] and keeping
/// its sign-in in [keystore]. Where the service offers AI, the app's side of
/// it is [ai] and its default profile is kept by [aiConfigs].
List<Override> accountOverrides({
  required FakeAccountService service,
  required FakeAccountKeystore keystore,
  FakeLottiAiConnection? ai,
  AiConfigRepository? aiConfigs,
}) => [
  accountBaseUrlProvider.overrideWithValue(testAccountBaseUrl),
  accountApiProvider.overrideWithValue(service.api),
  secureStorageProvider.overrideWithValue(keystore.storage),
  lottiAiConnectionProvider.overrideWithValue(ai ?? FakeLottiAiConnection()),
  if (aiConfigs != null)
    aiConfigRepositoryProvider.overrideWithValue(aiConfigs),
];
