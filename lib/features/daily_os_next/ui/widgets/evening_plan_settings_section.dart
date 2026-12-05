import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_prompts.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/features/daily_os_next/ui/daily_os_next_routes.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/design_system/components/buttons/ds_segmented_toggle.dart';
import 'package:lotti/features/design_system/components/lists/design_system_grouped_list.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';

/// The reminder times on offer, in minutes since midnight.
// shortcut: five fixed times, since the app has no time-of-day picker; make
// it free once one exists.
const List<int> eveningPlanReminderChoices = [
  19 * 60,
  20 * 60,
  eveningPlanDefaultReminderMinutes,
  21 * 60,
  22 * 60,
];

/// The evening plan's part of the Daily OS settings: start a session now,
/// have it offered every evening, and choose when — at a time, and at once
/// when a goal of the user's is done for the day.
class EveningPlanSettingsSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final settings = ref.watch(eveningPlanSettingsProvider).value;
    final controller = ref.read(eveningPlanSettingsProvider.notifier);
    final goals = [
      for (final goal
          in ref.watch(activeGoalAgentsProvider).value ??
              const <AgentIdentityEntity>[])
        if (goal.agentId != eveningPlanningGoalAgentId) goal,
    ];
    final enabled = settings?.enabled ?? false;
    final body = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(messages.dailyOsEveningPlanSettingsDescription, style: body),
        SizedBox(height: tokens.spacing.step3),
        DesignSystemGroupedList(
          padding: EdgeInsets.zero,
          children: [
            DesignSystemListItem(
              key: const Key('evening_plan_settings_start'),
              title: messages.dailyOsEveningPlanStartNow,
              onTap: () => beamToNamed(
                dailyOsNextRoutePath(
                  DailyOsNextRouteTarget.plan,
                  eveningPlanDateFor(clock.now()),
                ),
              ),
            ),
            DesignSystemListItem(
              key: const Key('evening_plan_settings_enabled'),
              title: messages.dailyOsEveningPlanSettingsEnable,
              subtitle: messages.dailyOsEveningPlanSettingsEnableDescription,
              subtitleMaxLines: null,
              // A row without a tap reads as disabled.
              onTap: settings == null
                  ? null
                  : () => controller.setEnabled(enabled: !enabled),
              trailing: DesignSystemToggle(
                value: enabled,
                semanticsLabel: messages.dailyOsEveningPlanSettingsEnable,
                enabled: settings != null,
                onChanged: (value) => controller.setEnabled(enabled: value),
              ),
            ),
          ],
        ),
        if (settings != null && enabled) ...[
          SizedBox(height: tokens.spacing.step4),
          Text(messages.dailyOsEveningPlanSettingsReminder, style: body),
          SizedBox(height: tokens.spacing.step3),
          DsSegmentedToggle<int>(
            key: const Key('evening_plan_settings_reminder'),
            expand: true,
            selected: settings.reminderMinutes,
            segments: [
              for (final minutes in eveningPlanReminderChoices)
                DsSegment(
                  minutes,
                  formatClock(context, DateTime(2000, 1, 1, 0, minutes)),
                ),
            ],
            onChanged: controller.setReminderMinutes,
          ),
          if (goals.isNotEmpty) ...[
            SizedBox(height: tokens.spacing.step4),
            Text(messages.dailyOsEveningPlanSettingsFollow, style: body),
            SizedBox(height: tokens.spacing.step3),
            DesignSystemGroupedList(
              padding: EdgeInsets.zero,
              children: [
                for (final goal in goals)
                  DesignSystemListItem(
                    key: ValueKey('evening_plan_settings_goal_${goal.agentId}'),
                    title: goal.displayName,
                    trailing: goal.agentId == settings.followedGoalAgentId
                        ? Icon(
                            LottiIcons.confirm,
                            color: tokens.colors.interactive.enabled,
                          )
                        : null,
                    // The chosen goal taps back to none.
                    onTap: () => controller.setFollowedGoal(
                      goal.agentId == settings.followedGoalAgentId
                          ? null
                          : goal.agentId,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}
