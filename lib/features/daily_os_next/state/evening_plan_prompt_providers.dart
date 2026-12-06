import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_prompts.dart';
import 'package:lotti/features/daily_os_next/ui/daily_os_next_routes.dart';
import 'package:lotti/features/goals/service/goal_follow_service.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/nudges/logic/nudge_banner_snooze.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';
import 'package:lotti/features/nudges/model/nudge_entity_view.dart';
import 'package:lotti/l10n/device_messages.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/logging_domains.dart';
import 'package:lotti/utils/daily_os_preferences_keys.dart';

/// The UI notification the evening's banners refresh on.
const eveningPlanNotification = 'EVENING_PLAN';

/// The planning goal and the "plan tomorrow" banner.
final eveningPlanPromptsProvider = Provider<EveningPlanPrompts>(
  (ref) => EveningPlanPrompts(
    agentRepository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    journalDb: ref.watch(journalDbProvider),
    persistenceLogic: ref.read(persistenceLogicProvider),
    goalAgentService: ref.watch(goalAgentServiceProvider),
    habitCompletions: ref.watch(goalHabitCompletionServiceProvider),
    copy: () {
      final messages = deviceMessages();
      return (
        startHeadline: messages.dailyOsEveningPlanBannerStart,
        startCta: messages.dailyOsEveningPlanBannerStartCta,
        goalTitle: messages.dailyOsEveningPlanGoalTitle,
        goalStatement: messages.dailyOsEveningPlanGoalStatement,
      );
    },
    onChanged: () => ref.read(updateNotificationsProvider).notifyUiOnly({
      eveningPlanNotification,
    }),
  ),
  name: 'eveningPlanPromptsProvider',
);

/// When the evening's banner is raised if nothing raised it earlier: 20:30.
const int eveningPlanDefaultReminderMinutes = 20 * 60 + 30;

/// How the evening plan prompts: whether at all, when at the latest, and the
/// goal whose day done raises the banner at once.
@immutable
class EveningPlanSettings {
  const new({
    this.enabled = false,
    this.reminderMinutes = eveningPlanDefaultReminderMinutes,
    this.followedGoalAgentId,
  });

  /// Whether the planning goal is set up and the evening banner is raised.
  final bool enabled;

  /// The reminder's time of day, in minutes since midnight.
  final int reminderMinutes;

  /// The agent of the goal the planning goal follows, or null.
  final String? followedGoalAgentId;
}

/// Loads and changes [EveningPlanSettings]. Whether to prompt and when are
/// this device's own settings; the followed goal is a synced link between
/// the two goals.
class EveningPlanSettingsController extends AsyncNotifier<EveningPlanSettings> {
  @override
  Future<EveningPlanSettings> build() async {
    final values = await ref.watch(settingsDbProvider).itemsByKeys(const [
      dailyOsEveningPlanEnabledSettingsKey,
      dailyOsEveningPlanReminderMinutesSettingsKey,
    ]);
    return EveningPlanSettings(
      enabled: values[dailyOsEveningPlanEnabledSettingsKey] == 'true',
      reminderMinutes:
          int.tryParse(
            values[dailyOsEveningPlanReminderMinutesSettingsKey] ?? '',
          ) ??
          eveningPlanDefaultReminderMinutes,
      followedGoalAgentId: await ref
          .watch(goalFollowServiceProvider)
          .followedGoal(eveningPlanningGoalAgentId),
    );
  }

  /// Turns the evening prompt on or off. Turning it on sets up the planning
  /// goal; turning it off leaves that goal, and its history, alone.
  Future<void> setEnabled({required bool enabled}) async {
    final current = await future;
    if (enabled) await ref.read(eveningPlanPromptsProvider).setUp();
    await ref
        .read(settingsDbProvider)
        .saveSettingsItem(dailyOsEveningPlanEnabledSettingsKey, '$enabled');
    // The latest state, not the one read before the write: another
    // setting may have changed while this one was stored.
    final latest = state.value ?? current;
    state = AsyncData(
      EveningPlanSettings(
        enabled: enabled,
        reminderMinutes: latest.reminderMinutes,
        followedGoalAgentId: latest.followedGoalAgentId,
      ),
    );
  }

  /// Moves the reminder to [minutes] since midnight.
  Future<void> setReminderMinutes(int minutes) async {
    final current = await future;
    await ref
        .read(settingsDbProvider)
        .saveSettingsItem(
          dailyOsEveningPlanReminderMinutesSettingsKey,
          '$minutes',
        );
    // The latest state, not the one read before the write: another
    // setting may have changed while this one was stored.
    final latest = state.value ?? current;
    state = AsyncData(
      EveningPlanSettings(
        enabled: latest.enabled,
        reminderMinutes: minutes,
        followedGoalAgentId: latest.followedGoalAgentId,
      ),
    );
  }

  /// Makes the planning goal follow the goal of [agentId]; null ends it.
  Future<void> setFollowedGoal(String? agentId) async {
    final current = await future;
    await ref
        .read(goalFollowServiceProvider)
        .follow(
          followerAgentId: eveningPlanningGoalAgentId,
          followedAgentId: agentId,
        );
    // The latest state, not the one read before the write: another
    // setting may have changed while this one was stored.
    final latest = state.value ?? current;
    state = AsyncData(
      EveningPlanSettings(
        enabled: latest.enabled,
        reminderMinutes: latest.reminderMinutes,
        followedGoalAgentId: agentId,
      ),
    );
  }
}

final eveningPlanSettingsProvider =
    AsyncNotifierProvider<EveningPlanSettingsController, EveningPlanSettings>(
      EveningPlanSettingsController.new,
      name: 'eveningPlanSettingsProvider',
    );

/// The moment the reminder of the evening [now] belongs to falls due, for a
/// reminder at [reminderMinutes] since midnight. A time before the evening's
/// end hour means after midnight of the same evening.
DateTime eveningPlanReminderAt(DateTime now, int reminderMinutes) {
  final afterMidnight = now.hour < eveningPlanEveningEndHour;
  final setAfterMidnight = reminderMinutes < eveningPlanEveningEndHour * 60;
  return DateTime(
    now.year,
    now.month,
    now.day - (afterMidnight ? 1 : 0) + (setAfterMidnight ? 1 : 0),
    0,
    reminderMinutes,
  );
}

/// Raises the evening's banner at the reminder time while the prompt is on:
/// at once when that time has passed — an app opened late still offers the
/// session — and by a timer otherwise. Raising is idempotent, so this needs
/// no memory of what it did.
final eveningPlanReminderProvider = Provider<void>((ref) {
  final settings = ref.watch(eveningPlanSettingsProvider).value;
  if (settings == null || !settings.enabled) return;
  Timer? timer;
  void arm() {
    final now = clock.now();
    var due = eveningPlanReminderAt(now, settings.reminderMinutes);
    if (!now.isBefore(due)) {
      // A timer has no caller to hand a failure to: it is logged, and the
      // next evening raises again.
      final logger = ref.read(domainLoggerProvider);
      ref
          .read(eveningPlanPromptsProvider)
          .raiseStart(now)
          .then<void>(
            (_) {},
            onError: (Object error, StackTrace stackTrace) => logger.error(
              LogDomain.dailyOs,
              error,
              stackTrace: stackTrace,
              subDomain: 'eveningPlan',
              message: 'raising the evening prompt failed',
            ),
          );
      due = DateTime(due.year, due.month, due.day + 1, due.hour, due.minute);
    }
    timer = Timer(due.difference(now), arm);
  }

  arm();
  ref.onDispose(() => timer?.cancel());
}, name: 'eveningPlanReminderProvider');

/// What the planning goal does when the goal it follows is done for the day:
/// it raises the evening's banner at once. Registered as the goals feature's
/// `goalFollowedDoneHandlerProvider` in `app_bootstrap.dart`.
Future<void> eveningPlanFollowedGoalDone(
  Ref ref,
  String agentId,
  String followedAgentId,
) async {
  if (agentId != eveningPlanningGoalAgentId) return;
  final settings = await ref.read(eveningPlanSettingsProvider.future);
  if (!settings.enabled) return;
  await ref.read(eveningPlanPromptsProvider).raiseStart(clock.now());
}

/// The evening's banners for the shared dock, newest first: the offer to
/// plan tomorrow, which opens that day's planning chat. Registered in
/// `app_bootstrap.dart` (`nudgeBannerSourcesProvider`).
final FutureProvider<List<NudgeBannerEntry>> activeEveningPlanNudgesProvider =
    FutureProvider.autoDispose<List<NudgeBannerEntry>>((ref) async {
      final lifecycleListener = AppLifecycleListener(
        onResume: ref.invalidateSelf,
      );
      ref
        ..onDispose(lifecycleListener.dispose)
        ..watch(agentUpdateStreamProvider(eveningPlanNotification))
        // A banner another device raised arrives as a planner row.
        ..watch(agentUpdateStreamProvider(dailyOsPlannerAgentId))
        // Alive wherever banners can show, which is where a reminder helps.
        ..watch(eveningPlanReminderProvider);
      final nudges = await eveningPlanNudges(
        ref.watch(agentRepositoryProvider),
      );
      final now = clock.now();
      final subject = deviceMessages().dailyOsEveningPlanTitle;
      final entries = <NudgeBannerEntry>[];
      DateTime? nextDeadline;
      void considerDeadline(DateTime? deadline) {
        if (deadline == null || !deadline.isAfter(now)) return;
        if (nextDeadline == null || deadline.isBefore(nextDeadline!)) {
          nextDeadline = deadline;
        }
      }

      for (final nudge in nudges) {
        if (nudge.status != NudgeStatus.active) continue;
        final planDate = eveningPlanPromptDay(nudge.provenance);
        if (planDate == null) continue;
        considerDeadline(nudge.staleAt);
        if (nudge.staleAt != null && !now.isBefore(nudge.staleAt!)) continue;
        final view = NudgeEntityView.of(nudge)!;
        // Snoozes and "not today" only quiet the dock, which applies them
        // itself; the deadlines refresh it when they pass.
        considerDeadline(nudgeBannerSnoozedUntil(view));
        if (nudgeBannerIsDismissedForDay(view, now)) {
          considerDeadline(nudgeBannerNextLocalMidnight(now));
        }
        entries.add((
          nudge: view,
          subjectTitle: subject,
          kind: NudgeBannerKind.goal,
          tapRoute: dailyOsNextRoutePath(
            DailyOsNextRouteTarget.plan,
            planDate,
          ),
        ));
      }
      entries.sort(
        (a, b) => (b.nudge.activatedAt ?? b.nudge.createdAt).compareTo(
          a.nudge.activatedAt ?? a.nudge.createdAt,
        ),
      );
      // A provider disposed during the reads above never runs onDispose
      // again: a timer registered now would invalidate a dead ref.
      if (nextDeadline != null && ref.mounted) {
        final timer = Timer(nextDeadline!.difference(now), ref.invalidateSelf);
        ref.onDispose(timer.cancel);
      }
      return entries;
    }, name: 'activeEveningPlanNudgesProvider');
