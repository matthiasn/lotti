import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_inference_providers.dart';
import 'package:lotti/features/daily_os_next/state/day_planner_chat_controller.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/nav_bar/mobile_navigation_launcher.dart';

/// The Day's next step as the mobile navigation launcher shows it, on the
/// row with the menu and the companion: the way into the day's planning
/// chat, or — while Daily OS has no model to answer it — the way to set one
/// up. The Day page floats no footer of its own on a phone because of it.
///
/// Opening only flips [dayPlannerChatOpenProvider]: the Day page decides
/// how the chat shows for the day on screen.
MobileNavDockAction dailyOsDockAction(BuildContext context, WidgetRef ref) {
  final needsSetup =
      ref.watch(dailyOsSetupStatusProvider).value?.hasInferenceRoute == false;
  return needsSetup
      ? MobileNavDockAction.worded(
          label: context.messages.dailyOsSettingsSetupAction,
          icon: LottiIcons.settings,
          onPressed: () => beamToNamed('/settings/daily-os'),
        )
      : MobileNavDockAction.worded(
          label: context.messages.dailyOsPlannerChatOpen,
          icon: LottiIcons.chat,
          onPressed: ref.read(dayPlannerChatOpenProvider.notifier).open,
        );
}
