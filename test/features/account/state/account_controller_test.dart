import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_controller.dart';

import '../test_utils.dart';

Matcher _failsWith(AccountFailure failure) => throwsA(
  isA<AccountException>().having((e) => e.failure, 'failure', failure),
);

void main() {
  late FakeAccountService service;
  late FakeAccountKeystore keystore;
  late FakeLottiAiConnection ai;

  setUp(() {
    service = FakeAccountService();
    ai = FakeLottiAiConnection()..token = testSession.token;
  });

  ProviderContainer start(FakeAccountKeystore stored) {
    keystore = stored;
    final container = ProviderContainer(
      overrides: accountOverrides(
        service: service,
        keystore: stored,
        ai: ai,
      ),
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<AccountSession?> session(ProviderContainer container) =>
      container.read(accountControllerProvider.future);

  AccountController controller(ProviderContainer container) =>
      container.read(accountControllerProvider.notifier);

  test('starts from what the keystore holds', () async {
    expect(await session(start(FakeAccountKeystore())), isNull);
    expect(await session(start(FakeAccountKeystore.signedIn())), testSession);
    expect(service.requests, isEmpty);
  });

  group('signIn', () {
    test('keeps the session, here and in the keystore', () async {
      final container = start(FakeAccountKeystore());
      await session(container);

      await controller(
        container,
      ).signIn(
        email: 'pip@example.com',
        challenge: testChallenge,
        code: '12345678',
      );

      expect(await session(container), testSession);
      expect(keystore.value, contains(testSession.token));
    });

    test('a refused code signs nobody in', () async {
      final container = start(FakeAccountKeystore());
      await session(container);
      service.answers[FakeAccountService.sessions] = () =>
          accountError(401, 'invalid_code');

      await expectLater(
        controller(container).signIn(
          email: 'pip@example.com',
          challenge: testChallenge,
          code: '00000000',
        ),
        _failsWith(AccountFailure.invalidCode),
      );
      expect(await session(container), isNull);
      expect(keystore.value, isNull);
    });

    test('a session the keystore refuses is ended again', () async {
      final container = start(FakeAccountKeystore()..refuses = true);
      await session(container);

      await expectLater(
        controller(container).signIn(
          email: 'pip@example.com',
          challenge: testChallenge,
          code: '12345678',
        ),
        _failsWith(AccountFailure.notStored),
      );
      expect(await session(container), isNull);
      expect(service.calls, [
        FakeAccountService.sessions,
        FakeAccountService.signOut,
      ]);
    });
  });

  group('verify', () {
    test('a sign-in that stands stays', () async {
      final container = start(FakeAccountKeystore.signedIn());
      await controller(container).verify();
      expect(await session(container), testSession);
      expect(ai.token, testSession.token);
      expect(service.calls, [FakeAccountService.account]);
    });

    test('one the service no longer knows is dropped', () async {
      final container = start(FakeAccountKeystore.signedIn());
      service.answers[FakeAccountService.account] = () =>
          accountError(401, 'unauthorized');
      await controller(container).verify();
      expect(await session(container), isNull);
      expect(ai.token, isNull);
      expect(keystore.value, isNull);
    });

    test('a service that fails changes nothing', () async {
      final container = start(FakeAccountKeystore.signedIn());
      service.answers[FakeAccountService.account] = () =>
          accountError(500, 'internal');
      await controller(container).verify();
      expect(await session(container), testSession);
      expect(keystore.value, isNotNull);
    });

    test('signed out, there is nothing to ask', () async {
      final container = start(FakeAccountKeystore());
      await controller(container).verify();
      expect(service.requests, isEmpty);
    });

    test('a late answer leaves a newer sign-in alone', () async {
      final container = start(FakeAccountKeystore.signedIn());
      await session(container);
      final hold = service.hold = Completer<void>();
      service.answers[FakeAccountService.account] = () =>
          accountError(401, 'unauthorized');
      final verifying = controller(container).verify();
      await pumpEventQueue();

      service
        ..hold = null
        ..answers[FakeAccountService.sessions] = () => accountJson({
          'token': 'token-2',
          'account': {'id': testAccount.id, 'email': testAccount.email},
        });
      await controller(
        container,
      ).signIn(
        email: 'pip@example.com',
        challenge: testChallenge,
        code: '12345678',
      );
      hold.complete();
      await verifying;

      expect((await session(container))?.token, 'token-2');
      expect(keystore.value, contains('token-2'));
    });
  });

  group('signOut', () {
    test('signs out here and with the service', () async {
      final container = start(FakeAccountKeystore.signedIn());
      await controller(container).signOut();
      expect(await session(container), isNull);
      expect(keystore.value, isNull);
      expect(service.calls, [FakeAccountService.signOut]);
    });

    test('takes the AI its credential', () async {
      final container = start(FakeAccountKeystore.signedIn());
      await controller(container).signOut();
      expect(ai.token, isNull);
    });

    test('a sign-in right after it is not dropped with the old one', () async {
      final container = start(FakeAccountKeystore.signedIn());
      await session(container);
      final hold = ai.hold = Completer<void>();
      final signingOut = controller(container).signOut();
      await pumpEventQueue();

      service.answers[FakeAccountService.sessions] = () => accountJson({
        'token': 'token-2',
        'account': {'id': testAccount.id, 'email': testAccount.email},
      });
      final signingIn = controller(container).signIn(
        email: 'pip@example.com',
        challenge: testChallenge,
        code: '12345678',
      );
      await pumpEventQueue();
      hold.complete();
      await (signingOut, signingIn).wait;

      expect((await session(container))?.token, 'token-2');
      expect(keystore.value, contains('token-2'));
    });

    test('is not held up by an AI that will not let go', () async {
      ai.failure = Exception('keystore locked');
      final container = start(FakeAccountKeystore.signedIn());
      await controller(container).signOut();
      expect(await session(container), isNull);
      expect(keystore.value, isNull);
      expect(service.calls, [FakeAccountService.signOut]);
    });

    test('is done here before the service has answered', () async {
      final container = start(FakeAccountKeystore.signedIn());
      await session(container);
      service.hold = Completer<void>();
      final signingOut = controller(container).signOut();
      await pumpEventQueue();

      expect(container.read(accountControllerProvider).value, isNull);
      expect(keystore.value, isNull);

      service.hold!.complete();
      await signingOut;
    });

    test('works when the service cannot be reached', () async {
      final container = start(FakeAccountKeystore.signedIn());
      service.answers[FakeAccountService.signOut] = () =>
          accountError(500, 'internal');
      await controller(container).signOut();
      expect(await session(container), isNull);
      expect(keystore.value, isNull);
    });

    test('works when the keystore keeps the record', () async {
      final container = start(FakeAccountKeystore.signedIn()..refuses = true);
      await controller(container).signOut();
      expect(await session(container), isNull);
      // The service still ends it, so what is left is of no use.
      expect(service.calls, [FakeAccountService.signOut]);
    });

    test('signed out already, it does nothing', () async {
      final container = start(FakeAccountKeystore());
      await controller(container).signOut();
      expect(service.requests, isEmpty);
    });
  });

  group('deleteAccount', () {
    test('signs out once the service has deleted it', () async {
      final container = start(FakeAccountKeystore.signedIn());
      await controller(container).deleteAccount();
      expect(await session(container), isNull);
      expect(keystore.value, isNull);
      expect(service.calls, [FakeAccountService.delete]);
    });

    test('stays signed in when the service fails', () async {
      final container = start(FakeAccountKeystore.signedIn());
      service.answers[FakeAccountService.delete] = () =>
          accountError(500, 'internal');
      await expectLater(
        controller(container).deleteAccount(),
        _failsWith(AccountFailure.service),
      );
      expect(await session(container), testSession);
      expect(keystore.value, isNotNull);
    });

    test('says so when the sign-in had ended, and drops it', () async {
      final container = start(FakeAccountKeystore.signedIn());
      service.answers[FakeAccountService.delete] = () =>
          accountError(401, 'unauthorized');
      await expectLater(
        controller(container).deleteAccount(),
        _failsWith(AccountFailure.signedOut),
      );
      expect(await session(container), isNull);
      expect(keystore.value, isNull);
    });

    test('signed out, there is nothing to delete', () async {
      final container = start(FakeAccountKeystore());
      await controller(container).deleteAccount();
      expect(service.requests, isEmpty);
    });
  });
}
