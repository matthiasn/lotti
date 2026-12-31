import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/account/state/account_sign_in_controller.dart';
import 'package:lotti/features/account/ui/account_settings_page.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widget_test_utils.dart';
import '../test_utils.dart';

void main() {
  final messages = AppLocalizationsEn();
  late FakeAccountService service;
  late FakeAccountKeystore keystore;

  setUp(() {
    service = FakeAccountService();
    keystore = FakeAccountKeystore();
  });

  Future<void> pump(
    WidgetTester tester, {
    Widget child = const AccountSettingsBody(),
    List<Override>? overrides,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        child,
        overrides:
            overrides ?? accountOverrides(service: service, keystore: keystore),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.widgetWithText(DesignSystemButton, label);

  DesignSystemListItem row(WidgetTester tester, String title) =>
      tester.widget(find.widgetWithText(DesignSystemListItem, title));

  testWidgets('a build without accounts shows nothing here', (tester) async {
    await pump(tester, overrides: const []);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(DesignSystemListItem), findsNothing);
  });

  testWidgets('shows neither the form nor the account until the keystore has '
      'answered', (tester) async {
    keystore = FakeAccountKeystore.signedIn();
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        const AccountSettingsBody(),
        overrides: accountOverrides(service: service, keystore: keystore),
      ),
    );
    expect(find.byType(TextField), findsNothing);
    expect(find.text(testAccount.email), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text(testAccount.email), findsOneWidget);
  });

  testWidgets('the phone page carries the title over the same body', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The page reports scrolling to it.
    await setUpTestGetIt(
      additionalSetup: () => getIt.registerSingleton<UserActivityService>(
        UserActivityService(),
      ),
    );
    addTearDown(tearDownTestGetIt);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const AccountSettingsPage(),
        overrides: accountOverrides(service: service, keystore: keystore),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(messages.accountTitle), findsWidgets);
    expect(find.text(messages.accountEmailLabel), findsOneWidget);
  });

  group('signed out', () {
    testWidgets('signs in with the address and the code sent to it', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text(messages.accountEmailText), findsOneWidget);
      expect(find.text(messages.accountPrivacyNote), findsOneWidget);
      expect(find.text(messages.accountResendButton), findsNothing);

      await tester.enterText(find.byType(TextField), testAccount.email);
      await tester.pump();
      await tester.tap(button(messages.accountSendCodeButton));
      await tester.pumpAndSettle();

      expect(
        find.text(messages.accountCodeSent(testAccount.email)),
        findsOneWidget,
      );
      expect(find.text(messages.accountCodeNote), findsOneWidget);
      await tester.enterText(find.byType(TextField), '12345678');
      await tester.pumpAndSettle();
      await tester.pump(AccountSignInController.checkingAtLeast);

      expect(find.byType(TextField), findsNothing);
      expect(find.text(testAccount.email), findsOneWidget);
    });

    testWidgets('sends another code, or goes back to the address', (
      tester,
    ) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField), testAccount.email);
      await tester.pump();
      await tester.tap(button(messages.accountSendCodeButton));
      await tester.pumpAndSettle();

      await tester.tap(button(messages.accountResendButton));
      await tester.pumpAndSettle();
      expect(service.calls, [
        FakeAccountService.codes,
        FakeAccountService.codes,
      ]);

      await tester.tap(button(messages.accountChangeEmailButton));
      await tester.pumpAndSettle();
      expect(button(messages.accountSendCodeButton), findsOneWidget);
    });
  });

  group('signed in', () {
    setUp(() => keystore = FakeAccountKeystore.signedIn());

    Future<void> askToDelete(WidgetTester tester) async {
      await tester.tap(find.text(messages.accountDeleteTitle));
      await tester.pumpAndSettle();
    }

    Finder inDialog(String text) => find.descendant(
      of: find.byKey(confirmationModalKey),
      matching: find.text(text),
    );

    Finder confirmButton() => find.descendant(
      of: find.byKey(confirmationModalKey),
      matching: button(messages.accountDeleteTitle),
    );

    testWidgets('shows who, and asks whether that still stands', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text(testAccount.email), findsOneWidget);
      expect(find.text(messages.accountPrivacyNote), findsOneWidget);
      expect(find.text(messages.accountSignOutTitle), findsOneWidget);
      expect(
        service.calls,
        unorderedEquals([
          FakeAccountService.account,
          FakeAccountService.usage,
        ]),
      );
    });

    testWidgets('an account deleted elsewhere brings the form back', (
      tester,
    ) async {
      service.answers[FakeAccountService.account] = () =>
          accountError(401, 'unauthorized');
      await pump(tester);
      expect(find.text(testAccount.email), findsNothing);
      expect(find.text(messages.accountEmailLabel), findsOneWidget);
    });

    testWidgets('signing out brings the form back', (tester) async {
      await pump(tester);
      await tester.tap(find.text(messages.accountSignOutTitle));
      await tester.pumpAndSettle();
      expect(find.text(messages.accountEmailLabel), findsOneWidget);
      expect(keystore.value, isNull);
      expect(service.calls.last, FakeAccountService.signOut);
    });

    testWidgets('deleting asks first, and can be called off', (tester) async {
      await pump(tester);
      await askToDelete(tester);
      expect(inDialog(messages.accountDeleteQuestion), findsOneWidget);
      expect(inDialog(messages.accountDeleteWarning), findsOneWidget);

      await tester.tap(inDialog('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text(testAccount.email), findsOneWidget);
      expect(service.calls, isNot(contains(FakeAccountService.delete)));
    });

    testWidgets('once confirmed the account is gone', (tester) async {
      await pump(tester);
      await askToDelete(tester);
      await tester.tap(confirmButton());
      await tester.pumpAndSettle();
      expect(service.calls.last, FakeAccountService.delete);
      expect(find.text(messages.accountEmailLabel), findsOneWidget);
      expect(find.byType(DesignSystemToast), findsNothing);
    });

    testWidgets('while it is being deleted neither way out answers', (
      tester,
    ) async {
      await pump(tester);
      await askToDelete(tester);
      service.hold = Completer<void>();
      await tester.tap(confirmButton());
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(row(tester, messages.accountSignOutTitle).onTap, isNull);
      expect(row(tester, messages.accountDeleteTitle).onTap, isNull);

      service.hold!.complete();
      await tester.pumpAndSettle();
      expect(find.text(messages.accountEmailLabel), findsOneWidget);
    });

    testWidgets('a delete that fails says so and can be tried again', (
      tester,
    ) async {
      service.answers[FakeAccountService.delete] = () =>
          accountError(500, 'internal');
      await pump(tester);
      await askToDelete(tester);
      await tester.tap(confirmButton());
      await tester.pumpAndSettle();
      expect(find.text(messages.accountErrorService), findsOneWidget);
      expect(find.text(testAccount.email), findsOneWidget);
      expect(row(tester, messages.accountDeleteTitle).onTap, isNotNull);
    });

    testWidgets('a sign-in that had ended is told, over the form', (
      tester,
    ) async {
      service.answers[FakeAccountService.delete] = () =>
          accountError(401, 'unauthorized');
      await pump(tester);
      await askToDelete(tester);
      await tester.tap(confirmButton());
      await tester.pumpAndSettle();
      expect(find.text(messages.accountErrorSignedOut), findsOneWidget);
      expect(find.text(messages.accountEmailLabel), findsOneWidget);
    });
  });
}
