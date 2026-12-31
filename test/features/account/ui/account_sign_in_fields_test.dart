import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_sign_in_controller.dart';
import 'package:lotti/features/account/ui/account_sign_in_fields.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widget_test_utils.dart';

void main() {
  final messages = AppLocalizationsEn();
  late TextEditingController controller;
  late List<String> calls;

  setUp(() {
    controller = TextEditingController();
    calls = [];
  });
  tearDown(() => controller.dispose());

  test('accountAiFailureMessage says why, or that the service failed', () {
    expect(
      accountAiFailureMessage(
        messages,
        const AccountException(AccountFailure.offline),
      ),
      accountFailureMessage(messages, AccountFailure.offline),
    );
    expect(
      accountAiFailureMessage(messages, StateError('keystore locked')),
      accountFailureMessage(messages, AccountFailure.service),
    );
  });

  Future<TextField> pump(
    WidgetTester tester,
    AccountSignInStage stage, {
    AccountFailure? failure,
    bool enabled = true,
    bool resent = false,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        AccountSignInField(
          stage: stage,
          controller: controller,
          enabled: enabled,
          failure: failure,
          resent: resent,
          onChanged: () => calls.add('changed'),
          onSubmitted: () => calls.add('submitted'),
        ),
      ),
    );
    await tester.pump();
    return tester.widget<TextField>(find.byType(TextField));
  }

  testWidgets('asks for the address with an email keyboard and offers to '
      'fill it in', (tester) async {
    final field = await pump(tester, AccountSignInStage.email);
    expect(find.text(messages.accountEmailLabel), findsOneWidget);
    expect(field.keyboardType, TextInputType.emailAddress);
    expect(field.autofillHints, [AutofillHints.email]);
    expect(field.autofocus, isTrue);
  });

  testWidgets('asks for the code with a number keyboard and offers the one '
      'that arrived', (tester) async {
    final field = await pump(tester, AccountSignInStage.code);
    expect(find.text(messages.accountCodeLabel), findsOneWidget);
    expect(field.keyboardType, TextInputType.number);
    expect(field.autofillHints, [AutofillHints.oneTimeCode]);
  });

  testWidgets('says when it is typed in and when it is entered', (
    tester,
  ) async {
    await pump(tester, AccountSignInStage.email);
    await tester.enterText(find.byType(TextField), 'pip@example.com');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(calls, ['changed', 'submitted']);
    expect(controller.text, 'pip@example.com');
  });

  testWidgets('takes nothing while disabled', (tester) async {
    final field = await pump(tester, AccountSignInStage.email, enabled: false);
    expect(field.enabled, isFalse);
  });

  testWidgets('says why it failed under the field, whole and aloud', (
    tester,
  ) async {
    await pump(
      tester,
      AccountSignInStage.code,
      failure: AccountFailure.notStored,
    );
    final reason = find.text(messages.accountErrorNotStored);
    expect(
      tester.getTopLeft(reason).dy,
      greaterThan(tester.getBottomLeft(find.byType(TextField)).dy),
    );
    expect(tester.widget<Text>(reason).maxLines, isNull);
    expect(
      tester.getSemantics(reason),
      isSemantics(isLiveRegion: true, label: messages.accountErrorNotStored),
    );
  });

  testWidgets('says aloud that another code was asked for', (tester) async {
    await pump(tester, AccountSignInStage.code, resent: true);
    expect(
      tester.getSemantics(find.text(messages.accountCodeResent)),
      isSemantics(isLiveRegion: true, label: messages.accountCodeResent),
    );
  });

  test('every failure has words of its own', () {
    final expected = {
      AccountFailure.offline: messages.accountErrorOffline,
      AccountFailure.invalidEmail: messages.accountErrorInvalidEmail,
      AccountFailure.invalidCode: messages.accountErrorInvalidCode,
      AccountFailure.signedOut: messages.accountErrorSignedOut,
      AccountFailure.rateLimited: messages.accountErrorRateLimited,
      AccountFailure.service: messages.accountErrorService,
      AccountFailure.notStored: messages.accountErrorNotStored,
    };
    expect(expected.keys, AccountFailure.values);
    expect(expected.values.toSet(), hasLength(AccountFailure.values.length));
    for (final MapEntry(key: failure, value: text) in expected.entries) {
      expect(accountFailureMessage(messages, failure), text);
    }
  });
}
