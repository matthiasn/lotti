import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:crypto/crypto.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/goals/service/goal_agent_service.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/nudges/logic/nudge_private_copy.dart';
import 'package:lotti/logic/persistence_logic.dart';

/// The planning goal's agent — "tomorrow is planned". One per user, so the
/// id is fixed and every device sets up the same goal.
const eveningPlanningGoalAgentId = 'evening_planning_goal';

/// The habit a confirmed plan checks off, which is what makes the planning
/// goal done for the day.
const eveningPlanningHabitId = 'evening_planning_habit';

/// The banners of the evening plan.
enum EveningPlanPromptKind {
  /// "Plan tomorrow" — once per evening.
  start,

  /// A draft was left unfinished.
  resume,

  /// The plan day's first step.
  morning,
}

/// Provenance key naming a banner's [EveningPlanPromptKind].
const eveningPlanPromptKindKey = 'eveningPlanPrompt';

/// Provenance key naming the plan day a banner is for, as `YYYY-MM-DD`.
const eveningPlanPromptDayKey = 'eveningPlanDay';

/// The plan day a banner's provenance names, or null.
DateTime? eveningPlanPromptDay(Map<String, String> provenance) {
  final day = DateTime.tryParse(provenance[eveningPlanPromptDayKey] ?? '');
  return day == null ? null : DateTime(day.year, day.month, day.day);
}

/// Id of the [kind] banner for the plan day [dayId]. One per day and kind,
/// the same on every device, so a banner is raised once however many devices
/// and wakes ask for it.
String eveningPlanNudgeId(String dayId, EveningPlanPromptKind kind) =>
    'evening_plan_nudge:$dayId:${kind.name}';

/// The words the banners and the planning goal are written in — the user's
/// language at the time of writing, since both are stored.
typedef EveningPlanPromptCopy = ({
  String startHeadline,
  String startCta,
  String resumeHeadline,
  String resumeCta,
  String morningHeadline,
  String morningCta,
  String goalTitle,
  String goalStatement,
});

/// Everything the evening plan does outside its chat: the planning goal it
/// completes, and the banners that offer the session, a draft left open and
/// the next morning's first step.
///
/// The banners are nudge rows owned by the Daily OS planner — not by the
/// planning goal's agent, whose own sweep would retire them the moment its
/// day is done, and whose banners open the goal rather than the chat.
class EveningPlanPrompts {
  new({
    required this._agentRepository,
    required this._syncService,
    required this._journalDb,
    required this._persistenceLogic,
    required this._goalAgentService,
    required this._habitCompletions,
    required this._copy,
    this._onChanged,
  });

  final AgentRepository _agentRepository;
  final AgentSyncService _syncService;
  final JournalDb _journalDb;
  final PersistenceLogic _persistenceLogic;
  final GoalAgentService _goalAgentService;
  final GoalHabitCompletionService _habitCompletions;
  final EveningPlanPromptCopy Function() _copy;
  final void Function()? _onChanged;

  /// Whether the planning goal exists on this device.
  Future<bool> isSetUp() async =>
      await _agentRepository.getEntity(eveningPlanningGoalAgentId)
          is AgentIdentityEntity;

  /// Creates the planning goal and the habit it counts, unless they exist.
  ///
  /// The goal reports nothing on its own: a goal whose whole substance is
  /// one tap a day needs no daily briefing from a model.
  Future<void> setUp() async {
    final copy = _copy();
    if (await _journalDb.getHabitById(eveningPlanningHabitId) == null) {
      final now = clock.now();
      await _persistenceLogic.upsertEntityDefinition(
        HabitDefinition(
          id: eveningPlanningHabitId,
          name: copy.goalTitle,
          description: copy.goalStatement,
          createdAt: now,
          updatedAt: now,
          vectorClock: null,
          habitSchedule: const HabitSchedule.daily(requiredCompletions: 1),
          active: true,
          private: false,
        ),
      );
    }
    if (await isSetUp()) return;
    await _goalAgentService.createGoalAgent(
      agentId: eveningPlanningGoalAgentId,
      title: copy.goalTitle,
      statement: copy.goalStatement,
      criteria: const GoalCriterion.habit(
        criterionId: 'planned',
        habitId: eveningPlanningHabitId,
        window: GoalWindow.day(),
        targetCount: 1,
      ),
      // Part of the one write that creates the goal: nothing is left to
      // retry, and a choice made on the goal later is not written over.
      automaticUpdatesEnabled: false,
    );
  }

  /// Raises "Plan tomorrow" for the evening of [now] — once: an evening that
  /// already has its banner, a draft or a confirmed plan gets no second one.
  /// Returns whether a banner was raised.
  Future<bool> raiseStart(DateTime now) async {
    final planDate = eveningPlanDateFor(now);
    final dayId = dayAgentIdForDate(planDate);
    final plan = await _agentRepository.getEntity(eveningPlanEntityId(dayId));
    if (plan is EveningPlanEntity && plan.deletedAt == null) return false;
    final id = eveningPlanNudgeId(dayId, EveningPlanPromptKind.start);
    if (await _agentRepository.getEntity(id) != null) return false;
    final copy = _copy();
    await _write(
      id: id,
      planDate: planDate,
      kind: EveningPlanPromptKind.start,
      headline: copy.startHeadline,
      cta: copy.startCta,
      now: now,
      // "Not today" hides a banner until midnight, so a prompt raised
      // before it ends there; one raised after it ends with the evening.
      staleAt: now.hour < eveningPlanEveningEndHour
          ? DateTime(now.year, now.month, now.day, eveningPlanEveningEndHour)
          : planDate,
    );
    return true;
  }

  /// A session was left with a draft: the offer to start gives way to the
  /// offer to finish, which stands until the plan day is over.
  Future<void> onDraftLeft(EveningPlanData plan) async {
    if (plan.isConfirmed) return;
    final dayId = dayAgentIdForDate(plan.planDate);
    await _retire(eveningPlanNudgeId(dayId, EveningPlanPromptKind.start));
    final id = eveningPlanNudgeId(dayId, EveningPlanPromptKind.resume);
    if (await _agentRepository.getEntity(id) != null) return;
    final copy = _copy();
    await _write(
      id: id,
      planDate: plan.planDate,
      kind: EveningPlanPromptKind.resume,
      headline: copy.resumeHeadline,
      cta: copy.resumeCta,
      now: clock.now(),
      staleAt: _dayAfter(plan.planDate),
    );
  }

  /// A plan was confirmed, or a confirmed plan changed.
  ///
  /// The first confirmation checks the planning goal off for the evening the
  /// plan was made on, where that goal is set up. Every confirmation takes
  /// the offers to start and to finish down and brings the plan day's
  /// first-step banner up to date: there while the must-do is open, gone
  /// once it is not.
  Future<void> onConfirmed(EveningPlanEntity plan) async {
    final data = plan.data;
    final dayId = plan.dayId;
    final morningId = eveningPlanNudgeId(dayId, EveningPlanPromptKind.morning);
    final first = await _agentRepository.getEntity(morningId) == null;
    if (first && await isSetUp()) {
      await _habitCompletions.record(
        agentId: eveningPlanningGoalAgentId,
        habitId: eveningPlanningHabitId,
        day: _planningEvening(data.planDate),
        outcome: HabitCompletionType.success,
      );
    }
    await _retire(eveningPlanNudgeId(dayId, EveningPlanPromptKind.start));
    await _retire(eveningPlanNudgeId(dayId, EveningPlanPromptKind.resume));
    final mustDo = data.mustDo;
    if (mustDo == null || mustDo.outcome != EveningPlanItemOutcome.open) {
      await _retire(morningId);
      return;
    }
    final copy = _copy();
    await _write(
      id: morningId,
      planDate: data.planDate,
      kind: EveningPlanPromptKind.morning,
      headline: copy.morningHeadline,
      cta: copy.morningCta,
      now: clock.now(),
      staleAt: _dayAfter(data.planDate),
      // The must-do is the user's own wording: shown only while private
      // entries are.
      privateHeadline: mustDo.title,
      privateTagline: [
        mustDo.startCue,
        mustDo.firstStep,
      ].nonNulls.where((part) => part.trim().isNotEmpty).join(' · '),
    );
  }

  /// The evening a plan for [planDate] was made on: the day before it — or
  /// today, for a plan made further ahead than that.
  DateTime _planningEvening(DateTime planDate) {
    final now = clock.now();
    final today = DateTime(now.year, now.month, now.day);
    final evening = DateTime(planDate.year, planDate.month, planDate.day - 1);
    return evening.isAfter(today) ? today : evening;
  }

  DateTime _dayAfter(DateTime day) =>
      DateTime(day.year, day.month, day.day + 1);

  Future<void> _write({
    required String id,
    required DateTime planDate,
    required EveningPlanPromptKind kind,
    required String headline,
    required String cta,
    required DateTime now,
    required DateTime staleAt,
    String? privateHeadline,
    String? privateTagline,
  }) async {
    final stored = await _agentRepository.getEntity(id);
    final brief = NudgeBrief(
      headline: headline,
      cta: cta,
      tone: NudgeTone.nudge,
      animation: NudgeBannerAnimation.steady,
    );
    final provenance = {
      eveningPlanPromptKindKey: kind.name,
      eveningPlanPromptDayKey: planDate.toIso8601String().substring(0, 10),
      if (privateHeadline != null && privateHeadline.trim().isNotEmpty)
        nudgePrivateHeadlineKey: privateHeadline.trim(),
      if (privateTagline != null && privateTagline.isNotEmpty)
        nudgePrivateTaglineKey: privateTagline,
    };
    final digest = sha1
        .convert(utf8.encode('$headline\n$cta\n${jsonEncode(provenance)}'))
        .toString();
    // The same words again are no new banner: a snooze or "not today" on
    // the stored one stands.
    if (stored is GoalNudgeEntity &&
        stored.status == NudgeStatus.active &&
        stored.briefDigest == digest) {
      return;
    }
    await _syncService.upsertEntity(
      stored is GoalNudgeEntity
          ? stored.copyWith(
              status: NudgeStatus.active,
              brief: brief,
              briefDigest: digest,
              updatedAt: now.toUtc(),
              staleAt: staleAt.toUtc(),
              retiredAt: null,
              provenance: provenance,
            )
          : AgentDomainEntity.goalNudge(
              id: id,
              agentId: dailyOsPlannerAgentId,
              status: NudgeStatus.active,
              brief: brief,
              briefDigest: digest,
              createdAt: now.toUtc(),
              updatedAt: now.toUtc(),
              vectorClock: null,
              staleAt: staleAt.toUtc(),
              activatedAt: now.toUtc(),
              provenance: provenance,
            ),
    );
    _onChanged?.call();
  }

  Future<void> _retire(String id) async {
    final stored = await _agentRepository.getEntity(id);
    if (stored is! GoalNudgeEntity || stored.status != NudgeStatus.active) {
      return;
    }
    final now = clock.now().toUtc();
    await _syncService.upsertEntity(
      stored.copyWith(
        status: NudgeStatus.retired,
        retiredAt: now,
        updatedAt: now,
      ),
    );
    _onChanged?.call();
  }
}

/// Every evening-plan banner the planner holds, whatever its state.
Future<List<GoalNudgeEntity>> eveningPlanNudges(
  AgentRepository repository,
) async => [
  for (final entity in await repository.getEntitiesByAgentId(
    dailyOsPlannerAgentId,
    type: AgentEntityTypes.goalNudge,
  ))
    if (entity is GoalNudgeEntity &&
        entity.deletedAt == null &&
        entity.provenance.containsKey(eveningPlanPromptKindKey))
      entity,
];
