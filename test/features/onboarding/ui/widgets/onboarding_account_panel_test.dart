import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_account_panel.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_companion.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_stage.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../account/test_utils.dart';

void main() {
  final messages = AppLocalizationsEn();
  late FakeAccountService service;
  late List<String> calls;

  setUp(() {
    service = FakeAccountService();
    calls = [];
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      makeTestableWidget(
        Material(
          type: MaterialType.transparency,
          child: OnboardingAccountPanel(
            onBack: () => calls.add('back'),
            onClose: () => calls.add('close'),
            onUseKey: () => calls.add('key'),
          ),
        ),
        mediaQueryData: const MediaQueryData(
          size: Size(390, 1600),
          disableAnimations: true,
        ),
        overrides: accountOverrides(
          service: service,
          keystore: FakeAccountKeystore(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.widgetWithText(DesignSystemButton, label);

  DesignSystemButton buttonOf(WidgetTester tester, String label) =>
      tester.widget(button(label));

  OnboardingStage stage(WidgetTester tester) =>
      tester.widget(find.byType(OnboardingStage));

  OnboardingCompanionBeat beat(WidgetTester tester) =>
      tester.widget<OnboardingCompanion>(find.byType(OnboardingCompanion)).beat;

  Future<void> toCode(WidgetTester tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), testAccount.email);
    await tester.pumpAndSettle();
    await press(tester, button(messages.accountSendCodeButton));
    expect(find.text(messages.accountCodeTitle), findsOneWidget);
  }

  Future<void> toDone(WidgetTester tester) async {
    await toCode(tester);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
    await press(tester, button(messages.accountSignInButton));
    expect(find.text(messages.onboardingAccountReadyTitle), findsOneWidget);
  }

  group('the address', () {
    testWidgets('is asked for with what the account is, and nothing can be '
        'sent before it is entered', (tester) async {
      await pump(tester);
      expect(find.text(messages.accountEmailTitle), findsOneWidget);
      expect(find.text(messages.accountEmailText), findsOneWidget);
      expect(find.text(messages.accountPrivacyNote), findsOneWidget);
      expect(beat(tester), OnboardingCompanionBeat.account);
      expect(stage(tester).progress, isNull);
      expect(
        buttonOf(tester, messages.accountSendCodeButton).onPressed,
        isNull,
      );
    });

    testWidgets('has the way back and the way out', (tester) async {
      await pump(tester);
      await press(tester, find.byIcon(LottiIcons.back));
      await press(tester, find.byIcon(LottiIcons.close));
      expect(calls, ['back', 'close']);
    });

    testWidgets('while a code is being sent the button is busy and the way '
        'back waits, but the way out stays', (tester) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField), testAccount.email);
      await tester.pumpAndSettle();
      service.hold = Completer<void>();
      await tester.tap(button(messages.accountSendCodeButton));
      await tester.pump();

      expect(stage(tester).primaryLoading, isTrue);
      expect(stage(tester).showBack, isTrue);
      expect(stage(tester).onBack, isNull);
      expect(stage(tester).onClose, isNotNull);

      service.hold!.complete();
      await tester.pumpAndSettle();
      expect(find.text(messages.accountCodeTitle), findsOneWidget);
    });
  });

  group('the code', () {
    testWidgets('is asked for with where it went and what to do when it does '
        'not come', (tester) async {
      await toCode(tester);
      expect(
        find.text(messages.accountCodeSent(testAccount.email)),
        findsOneWidget,
      );
      expect(find.text(messages.accountCodeNote), findsOneWidget);
      expect(buttonOf(tester, messages.accountSignInButton).onPressed, isNull);
      expect(beat(tester), OnboardingCompanionBeat.account);
    });

    testWidgets('can be sent again', (tester) async {
      await toCode(tester);
      await press(tester, button(messages.accountResendButton));
      expect(service.calls, [
        FakeAccountService.codes,
        FakeAccountService.codes,
      ]);
    });

    testWidgets('goes back to the address, not out of the step', (
      tester,
    ) async {
      await toCode(tester);
      await press(tester, find.byIcon(LottiIcons.back));
      expect(find.text(messages.accountEmailTitle), findsOneWidget);
      expect(calls, isEmpty);
    });

    testWidgets('says why it was refused and waits for another', (
      tester,
    ) async {
      service.answers[FakeAccountService.sessions] = () =>
          accountError(401, 'invalid_code');
      await toCode(tester);
      await tester.enterText(find.byType(TextField), '000000');
      await tester.pumpAndSettle();
      await press(tester, button(messages.accountSignInButton));
      expect(find.text(messages.accountErrorInvalidCode), findsOneWidget);
      expect(find.text(messages.accountCodeTitle), findsOneWidget);
    });
  });

  group('signed in', () {
    testWidgets('she is pleased, and says the key is still needed', (
      tester,
    ) async {
      await toDone(tester);
      expect(beat(tester), OnboardingCompanionBeat.accountReady);
      expect(find.text(messages.onboardingAccountReadyText), findsOneWidget);
      expect(find.text(messages.onboardingAccountReadyDetail), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      // Nothing to go back to: the code is spent.
      expect(find.byIcon(LottiIcons.back), findsNothing);
    });

    testWidgets('leads on to the key, or out', (tester) async {
      await toDone(tester);
      await press(tester, button(messages.onboardingWelcomeUseKeyButton));
      await press(tester, button(messages.onboardingWelcomeSkipButton));
      expect(calls, ['key', 'close']);
    });
  });
}
