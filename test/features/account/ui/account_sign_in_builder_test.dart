import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_sign_in_controller.dart';
import 'package:lotti/features/account/ui/account_sign_in_builder.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widget_test_utils.dart';
import '../test_utils.dart';

void main() {
  late FakeAccountService service;
  final messages = AppLocalizationsEn();
  late AccountSignInView view;

  setUp(() => service = FakeAccountService());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        AccountSignInBuilder(
          builder: (context, shown) {
            view = shown;
            return shown.field;
          },
        ),
        overrides: accountOverrides(
          service: service,
          keystore: FakeAccountKeystore(),
        ),
      ),
    );
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
  }

  String typed(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  Future<void> toCode(WidgetTester tester) async {
    await pump(tester);
    await type(tester, 'pip@example.com');
    view.onSubmit!();
    await tester.pumpAndSettle();
    expect(view.state.stage, AccountSignInStage.code);
  }

  testWidgets('goes on only once an address is entered', (tester) async {
    await pump(tester);
    expect(view.onSubmit, isNull);
    await type(tester, '   ');
    expect(view.onSubmit, isNull);
    await type(tester, 'pip@example.com');
    expect(view.onSubmit, isNotNull);
  });

  bool focused(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

  int tries() =>
      service.calls.where((c) => c == FakeAccountService.sessions).length;

  testWidgets('a whole code goes off by itself, however it is spaced', (
    tester,
  ) async {
    await toCode(tester);
    expect(typed(tester), isEmpty);
    await type(tester, '1234567');
    expect(view.onSubmit, isNull);
    expect(tries(), 0);
    await type(tester, '1234 5678');
    await tester.pumpAndSettle();
    expect(tries(), 1);
    await tester.pump(AccountSignInController.checkingAtLeast);
    expect(view.state.stage, AccountSignInStage.done);
  });

  testWidgets('a refused code gets the cursor back, and goes off again only '
      'once it is another', (tester) async {
    await toCode(tester);
    service.answers[FakeAccountService.sessions] = () =>
        accountError(401, 'invalid_code');
    await type(tester, '00000000');
    await tester.pumpAndSettle();
    expect(view.state.failure, AccountFailure.invalidCode);
    expect(focused(tester), isTrue);

    await type(tester, '0000 0000');
    await tester.pumpAndSettle();
    expect(tries(), 1);
    await type(tester, '00000001');
    await tester.pumpAndSettle();
    expect(tries(), 2);

    // Entering takes the focus away, so here it has to be given back.
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(tries(), 3);
    expect(focused(tester), isTrue);
  });

  testWidgets('a code that could not be checked leaves the button to try '
      'again, with no keyboard over it', (tester) async {
    await toCode(tester);
    service.answers[FakeAccountService.sessions] = () =>
        accountError(500, 'internal');
    await type(tester, '12345678');
    await tester.pumpAndSettle();
    expect(view.state.failure, AccountFailure.service);
    expect(focused(tester), isFalse);

    view.onSubmit!();
    await tester.pumpAndSettle();
    expect(tries(), 2);
  });

  testWidgets('a refused address gets the cursor back', (tester) async {
    await pump(tester);
    service.answers[FakeAccountService.codes] = () =>
        accountError(400, 'invalid_email');
    await type(tester, 'pip');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(view.state.failure, AccountFailure.invalidEmail);
    expect(focused(tester), isTrue);
  });

  testWidgets('closed while a code is checked, nothing is left to focus', (
    tester,
  ) async {
    await toCode(tester);
    service
      ..answers[FakeAccountService.sessions] = (() =>
          accountError(401, 'invalid_code'))
      ..hold = Completer<void>();
    await type(tester, '00000000');
    await tester.pumpWidget(const SizedBox.shrink());
    service.hold!.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('entering from the keyboard goes on like the button', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, 'pip@example.com');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(view.state.stage, AccountSignInStage.code);
  });

  testWidgets('entering too early does nothing', (tester) async {
    await pump(tester);
    await type(tester, ' ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(service.requests, isEmpty);
  });

  testWidgets('offers nothing while a try is running', (tester) async {
    await pump(tester);
    await type(tester, 'pip@example.com');
    service.hold = Completer<void>();
    view.onSubmit!();
    await tester.pump();

    expect(view.state.busy, isTrue);
    expect(view.onSubmit, isNull);
    expect(view.onResend, isNull);
    expect(view.onChangeEmail, isNull);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);

    service.hold!.complete();
    await tester.pumpAndSettle();
    expect(view.onResend, isNotNull);
  });

  testWidgets('typing takes back why the last try failed', (tester) async {
    await toCode(tester);
    service.answers[FakeAccountService.sessions] = () =>
        accountError(401, 'invalid_code');
    await type(tester, '00000000');
    await tester.pumpAndSettle();
    expect(view.state.failure, isNotNull);

    await type(tester, '00000');
    expect(view.state.failure, isNull);
  });

  testWidgets('a new code empties the field for it', (tester) async {
    await toCode(tester);
    expect(find.text(messages.accountCodeResent), findsNothing);
    await type(tester, '1111111');
    view.onResend!();
    await tester.pumpAndSettle();
    expect(typed(tester), isEmpty);
    expect(find.text(messages.accountCodeResent), findsOneWidget);
    expect(service.calls, [FakeAccountService.codes, FakeAccountService.codes]);
  });

  testWidgets('back at the address, it is there to correct', (tester) async {
    await toCode(tester);
    await type(tester, '111');
    view.onChangeEmail!();
    await tester.pumpAndSettle();
    expect(view.state.stage, AccountSignInStage.email);
    expect(typed(tester), 'pip@example.com');

    view.onSubmit!();
    await tester.pumpAndSettle();
    expect(typed(tester), isEmpty);
  });
}
