import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_ai_controller.dart';
import 'package:lotti/features/account/state/account_controller.dart';

import '../test_utils.dart';

void main() {
  late FakeAccountService service;
  late FakeLottiAiConnection ai;

  setUp(() {
    service = FakeAccountService()..offerAi(usedPercent: 12);
    ai = FakeLottiAiConnection();
  });

  ProviderContainer start({FakeAccountKeystore? keystore}) {
    final container = ProviderContainer(
      overrides: accountOverrides(
        service: service,
        keystore: keystore ?? FakeAccountKeystore.signedIn(),
        ai: ai,
      ),
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<AccountAiUsage?> usage(ProviderContainer container) =>
      container.read(accountAiControllerProvider.future);

  group('signed in to a service with AI', () {
    test("says what is used, with the app's AI set up on the "
        'session', () async {
      expect(
        await usage(start()),
        AccountAiUsage(usedPercent: 12, resetsAt: testAiResetsAt),
      );
      expect(ai.token, testSession.token);
      expect(ai.baseUrl, 'https://api.example.com/api/v1/ai');
    });

    test('asks again on refresh, and keeps what it knows meanwhile', () async {
      final container = start();
      final shown = container.listen(accountAiControllerProvider, (_, _) {});
      await usage(container);

      service.offerAi(usedPercent: 40);
      container.read(accountAiControllerProvider.notifier).refresh();
      expect(shown.read().value?.usedPercent, 12);
      expect((await usage(container))?.usedPercent, 40);
    });
  });

  test('signed out, it asks nothing and sets nothing up', () async {
    expect(await usage(start(keystore: FakeAccountKeystore())), isNull);
    expect(service.requests, isEmpty);
    expect(ai.token, isNull);
  });

  test('a service without AI takes away what an earlier one set up', () async {
    ai.token = 'old';
    service = FakeAccountService();
    expect(await usage(start()), isNull);
    expect(ai.token, isNull);
  });

  test('no answer is an error, and leaves the AI as it is', () async {
    ai.token = testSession.token;
    service.answers[FakeAccountService.usage] = () =>
        accountError(500, 'internal');
    await expectLater(
      usage(start()),
      throwsA(
        isA<AccountException>().having(
          (e) => e.failure,
          'failure',
          AccountFailure.service,
        ),
      ),
    );
    expect(ai.token, testSession.token);
    expect(service.calls, [FakeAccountService.usage]);
  });

  test('signing out while the service is being asked leaves the AI '
      'off', () async {
    final container = start();
    final answers = <AsyncValue<AccountAiUsage?>>[];
    container.listen(accountAiControllerProvider, (_, it) => answers.add(it));
    await container.read(accountControllerProvider.future);
    final hold = service.hold = Completer<void>();
    await pumpEventQueue();
    expect(service.calls, [FakeAccountService.usage]);

    final signingOut = container
        .read(accountControllerProvider.notifier)
        .signOut();
    await pumpEventQueue();
    hold.complete();
    await signingOut;

    expect(await usage(container), isNull);
    await pumpEventQueue();
    expect(ai.token, isNull);
  });
}
