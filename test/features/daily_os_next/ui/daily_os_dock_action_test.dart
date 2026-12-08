import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_inference_providers.dart';
import 'package:lotti/features/daily_os_next/state/day_planner_chat_controller.dart';
import 'package:lotti/features/daily_os_next/ui/daily_os_dock_action.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:lotti/widgets/nav_bar/mobile_navigation_launcher.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widget_test_utils.dart';

void main() {
  late ProviderContainer container;
  late MobileNavDockAction action;
  late BuildContext launcherContext;

  Future<void> pump(
    WidgetTester tester, {
    required bool hasInferenceRoute,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dailyOsSetupStatusProvider.overrideWith(
            (ref) async => DailyOsSetupStatus(
              hasInferenceRoute: hasInferenceRoute,
              hasPreferredName: true,
            ),
          ),
        ],
        child: makeTestableWidget2(
          Consumer(
            builder: (context, ref, _) {
              container = ProviderScope.containerOf(context);
              launcherContext = context;
              action = dailyOsDockAction(context, ref);
              return MobileNavigationLauncher(
                onOpenMenu: () {},
                pageAction: action,
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
  }

  tearDown(() => nav_service.beamToNamedOverride = null);

  testWidgets('docks the way into the planning chat, worded, and opening it '
      'only asks the Day page to show the chat', (tester) async {
    await pump(tester, hasInferenceRoute: true);

    expect(action.label, launcherContext.messages.dailyOsPlannerChatOpen);
    expect(action.icon, LottiIcons.chat);
    expect(action.worded, isTrue);
    expect(container.read(dayPlannerChatOpenProvider), isNull);

    action.onPressed();

    expect(container.read(dayPlannerChatOpenProvider), isTrue);
  });

  testWidgets('without a model to answer, docks the way to set one up '
      'instead', (tester) async {
    final routes = <String>[];
    nav_service.beamToNamedOverride = routes.add;
    await pump(tester, hasInferenceRoute: false);

    expect(action.label, launcherContext.messages.dailyOsSettingsSetupAction);
    expect(action.icon, LottiIcons.settings);

    action.onPressed();

    expect(routes, ['/settings/daily-os']);
    expect(container.read(dayPlannerChatOpenProvider), isNull);
  });
}
