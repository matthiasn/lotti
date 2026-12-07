import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_agent_trigger_tokens.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_interface.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/real_day_agent.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/db_notification.dart';

/// Resolves the [DayAgentInterface] the UI talks to.
///
/// Returns a [RealDayAgent] that delegates supported methods to the real
/// agent layer, including the capture/reconcile tools
/// (`submitCapture`, `parseCaptureToItems`, `surfacePendingDecisions`,
/// `applyTriage`, `breakCaptureLink`), day-plan drafting/refinement/commit
/// calls, plan summary reads, and the Shutdown surface.
///
/// Tests override this provider with their own implementation via
/// `ProviderScope(overrides: [...])` — typically the scripted `MockDayAgent`
/// under `test/`, so they stay deterministic and don't touch the agent layer.
final dayAgentProvider = Provider<DayAgentInterface>((ref) {
  return RealDayAgent(
    planService: ref.watch(dayAgentPlanServiceProvider),
    dayAgentService: ref.watch(dayAgentServiceProvider),
    journalDb: ref.watch(journalDbProvider),
    shutdownService: ref.watch(dayAgentShutdownServiceProvider),
  );
});

/// The task proposal a planner reply carries, by day and id, decided or
/// not — refreshed like [currentDraftPlanProvider].
final FutureProviderFamily<DayTaskProposal?, (DateTime, String)>
taskProposalProvider = FutureProvider.autoDispose
    .family<DayTaskProposal?, (DateTime, String)>((ref, key) {
      final (date, id) = key;
      final agent = ref.watch(dayAgentProvider);
      ref
        ..watch(agentUpdateStreamProvider(dayAgentIdForDate(date)))
        ..watch(agentUpdateStreamProvider(agentNotification));
      return agent.taskProposalForId(date, id);
    });

/// Currently persisted `DraftPlan` for the given date, if any. Re-runs
/// whenever the underlying day-agent emits an update (parsed items,
/// drafted plan, etc.) so the routing layer flips from Capture → Day
/// the instant the wake completes.
// ignore: specify_nonobvious_property_types
final currentDraftPlanProvider = FutureProvider.autoDispose
    .family<DraftPlan?, DateTime>((ref, date) {
      final agent = ref.watch(dayAgentProvider);
      // Re-runs whenever entities under this day-agent change. The broad
      // agent sentinel covers sync-originated agent entity updates, which
      // currently notify by agent id rather than by the derived day id.
      ref
        ..watch(agentUpdateStreamProvider(dayAgentIdForDate(date)))
        ..watch(agentUpdateStreamProvider(agentNotification));
      return agent.currentPlanForDate(date);
    });

/// The changes proposed to the given date's committed plan that wait for
/// the user's verdict, refreshed like [currentDraftPlanProvider].
// ignore: specify_nonobvious_property_types
final pendingPlanDiffsProvider = FutureProvider.autoDispose
    .family<List<PlanDiff>, DateTime>((ref, date) {
      final agent = ref.watch(dayAgentProvider);
      ref
        ..watch(agentUpdateStreamProvider(dayAgentIdForDate(date)))
        ..watch(agentUpdateStreamProvider(agentNotification));
      return agent.pendingDiffsForDate(date);
    });

/// The change set a planner reply proposed, by `(day, changeSetId)`, decided
/// or not: the reply keeps showing it after the user's verdict.
final FutureProviderFamily<PlanDiff?, (DateTime, String)> planDiffProvider =
    FutureProvider.autoDispose.family<PlanDiff?, (DateTime, String)>((
      ref,
      key,
    ) {
      final (date, changeSetId) = key;
      final agent = ref.watch(dayAgentProvider);
      ref
        ..watch(agentUpdateStreamProvider(dayAgentIdForDate(date)))
        ..watch(agentUpdateStreamProvider(agentNotification));
      return agent.diffForId(date, changeSetId);
    });

/// Local calendar days inside the family argument's month (any
/// `DateTime` in the target month) that have a persisted, non-deleted
/// day plan. Feeds the plan-day dots on the desktop sidebar's month
/// calendar.
///
/// Plan entity ids are deterministic (`day_agent_plan:dayplan-<date>`),
/// so a month resolves as one batched primary-key lookup.
// ignore: specify_nonobvious_property_types
final dailyOsPlanDaysProvider = FutureProvider.autoDispose
    .family<Set<DateTime>, DateTime>((ref, month) async {
      final agentRepository = ref.watch(agentRepositoryProvider);
      // Any persisted day-agent entity change may add/remove a plan day.
      ref.watch(agentUpdateStreamProvider(agentNotification));

      final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
      final days = [
        for (var day = 1; day <= daysInMonth; day++)
          DateTime(month.year, month.month, day),
      ];
      final entities = await agentRepository.getEntitiesByIds([
        for (final day in days) dayAgentPlanEntityId(dayAgentIdForDate(day)),
      ]);
      return {
        for (final day in days)
          if (entities[dayAgentPlanEntityId(dayAgentIdForDate(day))]
              case final DayPlanEntity plan when plan.deletedAt == null)
            day,
      };
    });

/// Whether the agent working the given date's workspace is currently
/// executing a wake (ADR 0032).
///
/// True when either the per-day agent (`day_agent:<dayId>`) is running, or
/// the coordinator is running a wake scoped to this date's `day:<dayId>`
/// workspace: post-cutover days wake under their per-day identity,
/// pre-cutover days still wake under the coordinator. The coordinator check
/// is scoped to this date's workspace key (not just "is the coordinator
/// running at all") because the coordinator is a single shared agent that
/// may be busy with a different pre-cutover day — an unscoped check would
/// report every day as running whenever the coordinator is running any one
/// of them.
// ignore: specify_nonobvious_property_types
final dayAgentIsRunningProvider = Provider.autoDispose.family<bool, DateTime>((
  ref,
  date,
) {
  final perDayRunning =
      ref.watch(agentIsRunningProvider(perDayAgentIdForDate(date))).value ??
      false;
  final coordinatorRunning =
      ref
          .watch(
            agentIsRunningInWorkspaceProvider((
              dailyOsPlannerAgentId,
              dayAgentWorkspaceKey(dayAgentIdForDate(date)),
            )),
          )
          .value ??
      false;
  return perDayRunning || coordinatorRunning;
});

/// Captures persisted under the day-agent for the given date, newest first.
// ignore: specify_nonobvious_property_types
final capturesForDateProvider = FutureProvider.autoDispose
    .family<List<CaptureEntity>, DateTime>((ref, date) async {
      final dayAgentService = ref.watch(dayAgentServiceProvider);
      final agentRepository = ref.watch(agentRepositoryProvider);
      ref
        ..watch(agentUpdateStreamProvider(dayAgentIdForDate(date)))
        ..watch(agentUpdateStreamProvider(agentNotification));

      final agent = await dayAgentService.getDayAgentForDate(date);
      if (agent == null) return const <CaptureEntity>[];
      final dayId = dayAgentIdForDate(date);
      // Union the resolved owner with the coordinator (ADR 0032): a
      // pre-cutover capture can sync in from an old-build peer after the
      // per-day agent exists, and must stay visible. Dedupe by id.
      final agentIds = <String>{agent.agentId, dailyOsPlannerAgentId};
      final rows = <AgentDomainEntity>[
        for (final agentId in agentIds)
          ...await agentRepository.getEntitiesByAgentIdAndSubtype(
            agentId,
            type: AgentEntityTypes.capture,
            subtype: dayId,
          ),
      ];
      // The subtype filter above already scopes to this day (the stored
      // subtype is derived by captureDayId's rule, so legacy captures with no
      // dayId land on the right day too). captureDayId stays as a belt-and-
      // braces check against a row whose subtype predates the backfill.
      final seenIds = <String>{};
      return rows
          .whereType<CaptureEntity>()
          .where(
            (c) =>
                c.deletedAt == null &&
                captureDayId(c) == dayId &&
                seenIds.add(c.id),
          )
          .toList();
    });
