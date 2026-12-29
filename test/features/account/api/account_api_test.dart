import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/features/account/api/account_api.dart';

import '../test_utils.dart';

Matcher _failsWith(AccountFailure failure) => throwsA(
  isA<AccountException>().having((e) => e.failure, 'failure', failure),
);

class _ClosableClient extends MockClient {
  new() : super((_) async => http.Response('', 204));

  bool closed = false;

  @override
  void close() => closed = true;
}

void main() {
  late FakeAccountService service;

  setUp(() => service = FakeAccountService());

  group('requests', () {
    test('asking for a code sends the address, and no sign-in', () async {
      expect(
        await service.api.requestCode('pip@example.com'),
        testChallenge,
      );

      final request = service.requests.single;
      expect(
        '${request.method} ${request.url}',
        'POST https://api.example.com/api/v1/account/codes',
      );
      expect(request.headers['Content-Type'], startsWith('application/json'));
      expect(request.headers.containsKey('Authorization'), isFalse);
      expect(jsonDecode(request.body), {'email': 'pip@example.com'});
    });

    test('signing in trades address and code for a session', () async {
      final session = await service.api.signIn(
        email: 'pip@example.com',
        challenge: testChallenge,
        code: '12345678',
      );

      expect(session, testSession);
      expect(service.calls, [FakeAccountService.sessions]);
      expect(jsonDecode(service.requests.single.body), {
        'email': 'pip@example.com',
        'challenge': testChallenge,
        'code': '12345678',
      });
    });

    test('the account is read with the token', () async {
      expect(await service.api.account('token-1'), testAccount);

      expect(service.calls, [FakeAccountService.account]);
      expect(
        service.requests.single.headers['Authorization'],
        'Bearer token-1',
      );
      expect(service.requests.single.body, isEmpty);
    });

    test('signing out ends the session of the token', () async {
      await service.api.signOut('token-1');

      expect(service.calls, [FakeAccountService.signOut]);
      expect(
        service.requests.single.headers['Authorization'],
        'Bearer token-1',
      );
    });

    test('deleting removes the account of the token', () async {
      await service.api.deleteAccount('token-1');

      expect(service.calls, [FakeAccountService.delete]);
      expect(
        service.requests.single.headers['Authorization'],
        'Bearer token-1',
      );
    });

    test('no redirect is followed, so a token goes nowhere else', () async {
      service.answers[FakeAccountService.account] = () => http.Response(
        '',
        302,
        headers: {'location': 'https://elsewhere.example.com/'},
      );

      await expectLater(
        service.api.account('token-1'),
        _failsWith(AccountFailure.service),
      );
      expect(service.requests.single.followRedirects, isFalse);
      expect(service.requests, hasLength(1));
    });
  });

  group('what the service refuses', () {
    test('an address it does not take for one', () {
      service.answers[FakeAccountService.codes] = () =>
          accountError(400, 'invalid_email');
      expect(
        service.api.requestCode('pip'),
        _failsWith(AccountFailure.invalidEmail),
      );
    });

    test('a request it cannot read is not blamed on the address', () {
      service.answers[FakeAccountService.codes] = () =>
          accountError(400, 'invalid_request');
      expect(
        service.api.requestCode('pip@example.com'),
        _failsWith(AccountFailure.service),
      );
    });

    test('401 is a wrong code while signing in', () {
      service.answers[FakeAccountService.sessions] = () =>
          accountError(401, 'invalid_code');
      expect(
        service.api.signIn(
          email: 'pip@example.com',
          challenge: testChallenge,
          code: '00000000',
        ),
        _failsWith(AccountFailure.invalidCode),
      );
    });

    test('401 is a sign-in that ended everywhere else', () {
      service.answers[FakeAccountService.account] = () =>
          accountError(401, 'unauthorized');
      expect(
        service.api.account('token-1'),
        _failsWith(AccountFailure.signedOut),
      );
    });

    test('too many tries', () {
      service.answers[FakeAccountService.codes] = () =>
          accountError(429, 'rate_limited');
      expect(
        service.api.requestCode('pip@example.com'),
        _failsWith(AccountFailure.rateLimited),
      );
    });

    test('a failure of its own, whatever the body says', () {
      service.answers[FakeAccountService.codes] = () =>
          http.Response('<html>bad gateway</html>', 502);
      expect(
        service.api.requestCode('pip@example.com'),
        _failsWith(AccountFailure.service),
      );
    });
  });

  group('an answer that is not the service', () {
    final answers = <String, http.Response>{
      'no JSON': http.Response('<html>login</html>', 200),
      'JSON that is no object': http.Response('[]', 200),
      'no account': accountJson({'token': 'token-1'}),
      'no token': accountJson({
        'account': {'id': 'acc-1', 'email': 'pip@example.com'},
      }),
      'an empty id': accountJson({
        'token': 'token-1',
        'account': {'id': '', 'email': 'pip@example.com'},
      }),
    };
    for (final MapEntry(key: name, value: answer) in answers.entries) {
      test('$name signs nobody in', () {
        service.answers[FakeAccountService.sessions] = () => answer;
        expect(
          service.api.signIn(
            email: 'pip@example.com',
            challenge: testChallenge,
            code: '12345678',
          ),
          _failsWith(AccountFailure.service),
        );
      });
    }
  });

  test('a code asked for without a challenge is no answer', () {
    service.answers[FakeAccountService.codes] = () =>
        accountJson(<String, Object?>{}, status: 202);
    expect(
      service.api.requestCode('pip@example.com'),
      _failsWith(AccountFailure.service),
    );
  });

  group('a body that cannot be read', () {
    final answers = <String, http.Response>{
      'bytes outside its charset': http.Response.bytes(
        [0xff, 0xfe],
        502,
        headers: {'content-type': 'text/html; charset=utf-8'},
      ),
      'a content type that is none': http.Response.bytes(
        [0x7b, 0x7d],
        200,
        headers: {'content-type': 'nonsense'},
      ),
    };
    for (final MapEntry(key: name, value: answer) in answers.entries) {
      test('$name is a failure like any other', () {
        service.answers[FakeAccountService.codes] = () => answer;
        expect(
          service.api.requestCode('pip@example.com'),
          _failsWith(AccountFailure.service),
        );
      });
    }
  });

  group('no connection', () {
    final errors = <String, Exception>{
      'a socket error': const SocketException('no route'),
      'a failed TLS handshake': const HandshakeException('bad certificate'),
      'a client error': http.ClientException('connection closed'),
    };
    for (final MapEntry(key: name, value: error) in errors.entries) {
      test('$name reads as offline', () {
        final api = AccountApi(
          baseUrl: testAccountBaseUrl,
          httpClient: MockClient((_) async => throw error),
        );
        expect(
          api.requestCode('pip@example.com'),
          _failsWith(AccountFailure.offline),
        );
      });
    }

    test('no answer within the timeout reads as offline', () {
      fakeAsync((async) {
        service.hold = Completer<void>();
        Object? error;
        service.api
            .requestCode('pip@example.com')
            .then<void>((_) {}, onError: (Object e) => error = e);

        async.elapse(AccountApi.timeout - const Duration(seconds: 1));
        expect(error, isNull);
        async.elapse(const Duration(seconds: 1));
        expect(
          error,
          isA<AccountException>().having(
            (e) => e.failure,
            'failure',
            AccountFailure.offline,
          ),
        );
      });
    });
  });

  group('aiUsage', () {
    test("reads the month's use, with the token", () async {
      final service = FakeAccountService()..offerAi(usedPercent: 37);
      expect(
        await service.api.aiUsage('token-1'),
        AccountAiUsage(usedPercent: 37, resetsAt: testAiResetsAt),
      );
      expect(service.calls, [FakeAccountService.usage]);
      expect(
        service.requests.single.headers['Authorization'],
        'Bearer token-1',
      );
    });

    test('is null where the service has no AI', () async {
      expect(await FakeAccountService().api.aiUsage('token-1'), isNull);
    });

    test('an ended sign-in is not a service without AI', () {
      final service = FakeAccountService()
        ..answers[FakeAccountService.usage] = () =>
            accountError(401, 'unauthorized');
      expect(
        service.api.aiUsage('token-1'),
        _failsWith(AccountFailure.signedOut),
      );
    });

    for (final body in [
      {'used_percent': '37', 'resets_at': '2024-04-01T00:00:00Z'},
      {'used_percent': 37, 'resets_at': 'soon'},
      {'used_percent': 37},
    ]) {
      test('an answer of $body is a failure of the service', () {
        final service = FakeAccountService()
          ..answers[FakeAccountService.usage] = () => accountJson(body);
        expect(
          service.api.aiUsage('token-1'),
          _failsWith(AccountFailure.service),
        );
      });
    }

    test('only a 404 on use means none: elsewhere it is a failure', () {
      final service = FakeAccountService()
        ..answers[FakeAccountService.account] = () =>
            accountError(404, 'not_found');
      expect(
        service.api.account('token-1'),
        _failsWith(AccountFailure.service),
      );
    });

    test('is used up at a hundred percent, not before', () {
      AccountAiUsage used(int percent) =>
          AccountAiUsage(usedPercent: percent, resetsAt: testAiResetsAt);
      expect(used(99).usedUp, isFalse);
      expect(used(100).usedUp, isTrue);
      expect(used(99).hashCode, used(99).hashCode);
      expect(used(99), isNot(used(100)));
    });
  });

  test('close closes the HTTP client', () {
    final client = _ClosableClient();
    AccountApi(baseUrl: testAccountBaseUrl, httpClient: client).close();
    expect(client.closed, isTrue);
  });

  test('an exception names its failure and nothing of the user', () {
    expect(
      const AccountException(AccountFailure.invalidCode).toString(),
      'AccountException(invalidCode)',
    );
  });

  group('equality', () {
    test('accounts are the same by id and address', () {
      const same = Account(id: 'acc-1', email: 'pip@example.com');
      expect(testAccount, same);
      expect(testAccount.hashCode, same.hashCode);
      expect(
        testAccount,
        isNot(const Account(id: 'acc-2', email: 'pip@example.com')),
      );
      expect(
        testAccount,
        isNot(const Account(id: 'acc-1', email: 'pingo@example.com')),
      );
    });

    test('sessions are the same by token and account', () {
      const same = AccountSession(token: 'token-1', account: testAccount);
      expect(testSession, same);
      expect(testSession.hashCode, same.hashCode);
      expect(
        testSession,
        isNot(const AccountSession(token: 'token-2', account: testAccount)),
      );
      expect(
        testSession,
        isNot(
          const AccountSession(
            token: 'token-1',
            account: Account(id: 'acc-2', email: 'pip@example.com'),
          ),
        ),
      );
    });
  });
}
