import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/account/state/account_sign_in_controller.dart';
import 'package:lotti/features/account/ui/account_sign_in_builder.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widget_test_utils.dart';
import '../test_utils.dart';

void main() {
  late FakeAccountService service;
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

  testWidgets('goes on only with six digits, however they are spaced', (
    tester,
  ) async {
    await toCode(tester);
    expect(typed(tester), isEmpty);
    await type(tester, '12345');
    expect(view.onSubmit, isNull);
    await type(tester, '123 456');
    expect(view.onSubmit, isNotNull);

    view.onSubmit!();
    await tester.pumpAndSettle();
    expect(view.state.stage, AccountSignInStage.done);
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
    await type(tester, '000000');
    view.onSubmit!();
    await tester.pumpAndSettle();
    expect(view.state.failure, isNotNull);

    await type(tester, '00000');
    expect(view.state.failure, isNull);
  });

  testWidgets('a new code empties the field for it', (tester) async {
    await toCode(tester);
    await type(tester, '111111');
    view.onResend!();
    await tester.pumpAndSettle();
    expect(typed(tester), isEmpty);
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
