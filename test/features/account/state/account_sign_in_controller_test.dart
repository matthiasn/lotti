import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_controller.dart';
import 'package:lotti/features/account/state/account_sign_in_controller.dart';

import '../test_utils.dart';

void main() {
  late FakeAccountService service;
  late FakeAccountKeystore keystore;
  late ProviderContainer container;
  late ProviderSubscription<AccountSignInState> shown;

  setUp(() {
    service = FakeAccountService();
    keystore = FakeAccountKeystore();
    container = ProviderContainer(
      overrides: accountOverrides(service: service, keystore: keystore),
    );
    addTearDown(container.dispose);
    shown = container.listen(accountSignInControllerProvider, (_, _) {});
  });

  AccountSignInController controller() =>
      container.read(accountSignInControllerProvider.notifier);
  AccountSignInState state() => shown.read();

  test('starts by asking for the address', () {
    expect(state().stage, AccountSignInStage.email);
    expect(state().email, isEmpty);
    expect(state().busy, isFalse);
    expect(state().failure, isNull);
  });

  test('has nothing to ask of someone signed in', () async {
    final signedIn = ProviderContainer(
      overrides: accountOverrides(
        service: service,
        keystore: FakeAccountKeystore.signedIn(),
      ),
    );
    addTearDown(signedIn.dispose);
    await signedIn.read(accountControllerProvider.future);
    expect(
      signedIn.read(accountSignInControllerProvider).stage,
      AccountSignInStage.done,
    );
  });

  group('sendCode', () {
    test('sends to the trimmed address and asks for the code', () async {
      await controller().sendCode('  pip@example.com ');

      expect(jsonDecode(service.requests.single.body), {
        'email': 'pip@example.com',
      });
      expect(state().stage, AccountSignInStage.code);
      expect(state().email, 'pip@example.com');
      expect(state().busy, isFalse);
      expect(state().resent, isFalse);
    });

    test('is busy meanwhile, and a second press sends nothing', () async {
      service.hold = Completer<void>();
      final sending = controller().sendCode('pip@example.com');
      expect(state().busy, isTrue);
      expect(state().stage, AccountSignInStage.email);

      await controller().sendCode('pip@example.com');
      service.hold!.complete();
      await sending;
      expect(service.requests, hasLength(1));
    });

    test('stays on the address when it is refused, saying why', () async {
      service.answers[FakeAccountService.codes] = () =>
          accountError(400, 'invalid_email');
      await controller().sendCode('pip');

      expect(state().stage, AccountSignInStage.email);
      expect(state().failure, AccountFailure.invalidEmail);
      expect(state().busy, isFalse);
    });

    test('leaves quietly when the screen has gone meanwhile', () async {
      service.hold = Completer<void>();
      final sending = controller().sendCode('pip@example.com');
      shown.close();
      await container.pump();
      service.hold!.complete();

      await expectLater(sending, completes);
    });
  });

  group('with a code sent', () {
    setUp(() async {
      await controller().sendCode('pip@example.com');
      service.requests.clear();
    });

    http.Request sessionRequest() => service.requests.singleWhere(
      (request) => request.url.path.endsWith('/sessions'),
    );

    /// Submits [code] with the clock run on until nothing is waited for.
    Future<void> signInWith(String code) async => fakeAsync((time) {
      controller().submitCode(code).ignore();
      time.elapse(AccountSignInController.checkingAtLeast);
    });

    test('a right code takes long enough to be seen checked', () {
      fakeAsync((time) {
        controller().submitCode('12345678').ignore();
        time.elapse(
          AccountSignInController.checkingAtLeast -
              const Duration(milliseconds: 1),
        );
        expect(state().stage, AccountSignInStage.code);
        expect(state().busy, isTrue);

        time.elapse(const Duration(milliseconds: 1));
        expect(state().stage, AccountSignInStage.done);
      });
    });

    test("it waits for the account's AI, but not for long", () {
      for (final (answersAfter, doneAfter) in [
        (const Duration(seconds: 1), const Duration(seconds: 1)),
        (null, AccountSignInController.checkingAtMost),
      ]) {
        fakeAsync((time) {
          final scope = ProviderContainer(
            overrides: accountOverrides(
              service: service..holdUsage = Completer<void>(),
              keystore: FakeAccountKeystore(),
            ),
          );
          final shown = scope.listen(
            accountSignInControllerProvider,
            (_, _) {},
          );
          scope
              .read(accountSignInControllerProvider.notifier)
              .submitCode('12345678')
              .ignore();
          if (answersAfter != null) {
            Timer(answersAfter, service.holdUsage!.complete);
          }
          time.elapse(doneAfter - const Duration(milliseconds: 1));
          expect(shown.read().stage, AccountSignInStage.email);
          expect(shown.read().busy, isTrue);
          time.elapse(const Duration(milliseconds: 1));
          expect(shown.read().stage, AccountSignInStage.done);
          scope.dispose();
          time.flushTimers();
        });
      }
    });

    test("an AI that can't be reached does not undo the sign-in", () async {
      service.answers[FakeAccountService.usage] = () =>
          accountError(500, 'internal');
      await signInWith('12345678');
      expect(state().stage, AccountSignInStage.done);
      expect(state().failure, isNull);
    });

    test('the right code signs in', () async {
      await signInWith('1234 5678');

      expect(jsonDecode(service.requests.first.body), {
        'email': 'pip@example.com',
        'challenge': testChallenge,
        'code': '12345678',
      });
      expect(state().stage, AccountSignInStage.done);
      expect(container.read(accountControllerProvider).value, testSession);
    });

    test('a wrong one asks again, saying so', () async {
      service.answers[FakeAccountService.sessions] = () =>
          accountError(401, 'invalid_code');
      await controller().submitCode('00000000');

      expect(state().stage, AccountSignInStage.code);
      expect(state().email, 'pip@example.com');
      expect(state().failure, AccountFailure.invalidCode);
    });

    test('a new code goes to the same address, says so, and is the one that '
        'then counts', () async {
      service.answers[FakeAccountService.codes] = () =>
          accountJson({'challenge': 'challenge-2'}, status: 202);
      await controller().resendCode();
      expect(state().resent, isTrue);
      expect(service.calls, [FakeAccountService.codes]);
      expect(jsonDecode(service.requests.single.body), {
        'email': 'pip@example.com',
      });
      expect(state().stage, AccountSignInStage.code);

      await signInWith('12345678');
      expect(
        jsonDecode(sessionRequest().body),
        containsPair('challenge', 'challenge-2'),
      );
    });

    test('a new code that cannot be sent keeps the old one usable', () async {
      service.answers[FakeAccountService.codes] = () =>
          accountError(429, 'rate_limited');
      await controller().resendCode();
      expect(state().stage, AccountSignInStage.code);
      expect(state().failure, AccountFailure.rateLimited);
      expect(state().resent, isFalse);

      await signInWith('12345678');
      expect(
        jsonDecode(sessionRequest().body),
        containsPair('challenge', testChallenge),
      );
    });

    test('changing the address goes back to it', () {
      controller().changeEmail();
      expect(state().stage, AccountSignInStage.email);
      expect(state().email, 'pip@example.com');
    });

    test('correcting the code clears why it failed, and only that', () async {
      service.answers[FakeAccountService.sessions] = () =>
          accountError(401, 'invalid_code');
      await controller().submitCode('00000000');
      controller().clearFailure();

      expect(state().failure, isNull);
      expect(state().challenge, testChallenge);
      expect(state().stage, AccountSignInStage.code);
      expect(state().email, 'pip@example.com');
    });

    test('with nothing failed, typing changes nothing', () {
      final before = state();
      controller().clearFailure();
      expect(state(), same(before));
    });
  });

  test('codeDigits keeps the digits of a pasted code', () {
    expect(AccountSignInController.codeDigits(' 1234-5678\n'), '12345678');
    expect(AccountSignInController.codeDigits('abc'), isEmpty);
  });
}
