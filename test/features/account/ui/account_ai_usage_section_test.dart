import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_ai_controller.dart';
import 'package:lotti/features/account/ui/account_ai_usage_section.dart';
import 'package:lotti/features/account/ui/account_sign_in_fields.dart';
import 'package:lotti/features/design_system/components/progress_bars/design_system_progress_bar.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../test_utils.dart';

void main() {
  final messages = AppLocalizationsEn();
  const resetsOn = 'April 1, 2024';
  late FakeAccountService service;

  setUp(() => service = FakeAccountService());

  Future<void> pump(WidgetTester tester) async {
    final aiConfigs = MockAiConfigRepository();
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        const AccountAiUsageSection(),
        overrides: accountOverrides(
          service: service,
          keystore: FakeAccountKeystore.signedIn(),
          aiConfigs: aiConfigs..stubChosenProfile(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double bar(WidgetTester tester) => tester
      .widget<DesignSystemProgressBar>(find.byType(DesignSystemProgressBar))
      .value;

  testWidgets('says how much is used, when it starts again and where '
      'requests go', (tester) async {
    service.offerAi(usedPercent: 37);
    await pump(tester);

    expect(bar(tester), 0.37);
    expect(
      find.text(
        '${messages.accountAiUsed(37)}\n${messages.accountAiResets(resetsOn)}',
      ),
      findsOneWidget,
    );
    expect(find.text(messages.accountAiNote), findsOneWidget);
  });

  testWidgets('says so when it is used up, and what to do', (tester) async {
    service.offerAi(usedPercent: 100);
    await pump(tester);

    expect(bar(tester), 1);
    expect(find.text(messages.accountAiUsedUp(resetsOn)), findsOneWidget);
  });

  testWidgets('a service without AI shows nothing', (tester) async {
    await pump(tester);
    expect(find.text(messages.aiProviderLottiName), findsNothing);
    expect(find.byType(DesignSystemProgressBar), findsNothing);
  });

  testWidgets('says why it could not be set up, and tries again', (
    tester,
  ) async {
    service.answers[FakeAccountService.usage] = () =>
        accountError(500, 'internal');
    await pump(tester);
    expect(
      find.text(accountFailureMessage(messages, AccountFailure.service)),
      findsOneWidget,
    );
    expect(find.byType(DesignSystemProgressBar), findsNothing);

    service.offerAi(usedPercent: 37);
    await tester.tap(find.text(messages.aiInferenceErrorRetryButton));
    await tester.pumpAndSettle();
    expect(bar(tester), 0.37);
    expect(find.text(messages.aiInferenceErrorRetryButton), findsNothing);
  });

  testWidgets('what is known stays while it is asked for again, and when that '
      'fails', (tester) async {
    service.offerAi(usedPercent: 37);
    await pump(tester);
    final shown = tester.element(find.byType(DesignSystemProgressBar));

    service.answers[FakeAccountService.usage] = () =>
        accountError(500, 'internal');
    ProviderScope.containerOf(
      shown,
    ).read(accountAiControllerProvider.notifier).refresh();
    await tester.pump();
    expect(tester.element(find.byType(DesignSystemProgressBar)), same(shown));
    await tester.pumpAndSettle();
    expect(tester.element(find.byType(DesignSystemProgressBar)), same(shown));
    expect(bar(tester), 0.37);
  });
}

extension on MockAiConfigRepository {
  void stubChosenProfile() =>
      when(getDefaultProfileId).thenAnswer((_) async => 'mine');
}
