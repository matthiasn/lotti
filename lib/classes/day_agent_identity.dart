import 'package:lotti/classes/day_plan.dart';

/// Deterministic identity id of the Daily OS coordinator (ADR 0022/0032).
///
/// Constant across devices on purpose: concurrent `getOrCreatePlannerAgent`
/// calls on offline peers create entities with identical ids, so sync merges
/// them via LWW instead of diverging into one planner per device.
///
/// Under ADR 0032 this identity is the *coordinator*: it keeps cross-day
/// learning (durable knowledge, weekly evolution) and owns days that predate
/// the per-day cutover, while new days are executed by per-day agents
/// (see [perDayAgentId]).
const dailyOsPlannerAgentId = 'daily_os_planner';

/// Prefix of per-day agent identity ids (ADR 0032).
///
/// Distinct from bare legacy per-day ids (`dayplan-YYYY-MM-DD`, the pre-ADR-
/// 0022 model) so the legacy-migration path can archive those without ever
/// touching ADR 0032 identities.
const perDayAgentIdPrefix = 'day_agent:';

/// Deterministic per-day agent identity id for [dayId] (ADR 0032).
///
/// `day_agent:dayplan-YYYY-MM-DD`. Deterministic for the same convergence
/// reason as [dailyOsPlannerAgentId]: concurrent lazy creation on offline
/// peers merges via LWW instead of splitting a day across duplicates.
String perDayAgentId(String dayId) => '$perDayAgentIdPrefix$dayId';

/// Per-day agent identity id for the local calendar day of [date].
String perDayAgentIdForDate(DateTime date) =>
    perDayAgentId(dayPlanId(localDay(date)));

/// Whether [agentId] is an ADR 0032 per-day agent identity.
///
/// `false` for the coordinator and for bare legacy `dayplan-…` ids.
bool isPerDayAgentId(String agentId) => agentId.startsWith(perDayAgentIdPrefix);

/// The `dayplan-YYYY-MM-DD` id a per-day agent belongs to, or null when
/// [agentId] is not a per-day identity.
String? dayIdOfPerDayAgent(String agentId) =>
    isPerDayAgentId(agentId) && agentId.length > perDayAgentIdPrefix.length
    ? agentId.substring(perDayAgentIdPrefix.length)
    : null;

/// Whether [agentId] legitimately owns Daily OS day artifacts (plans,
/// summaries, captures): the coordinator or any per-day agent.
///
/// Used to relax reads that must span the ownership cutover — e.g. week
/// lookback over days written by the planner pre-cutover and by sibling
/// per-day agents post-cutover — while still excluding foreign agents.
bool isDailyOsDayOwner(String agentId) =>
    agentId == dailyOsPlannerAgentId || isPerDayAgentId(agentId);

/// Whether [agentId] legitimately owns [dayId]'s artifacts specifically:
/// the coordinator or exactly this day's per-day agent.
///
/// Tighter than [isDailyOsDayOwner]: single-day reads must not accept a
/// *sibling* day agent's writes — a `day_agent:<otherDay>` id on a
/// day-keyed register could only appear through a bug, and silently
/// accepting it would mask that bug.
bool ownsDailyOsDay(String agentId, String dayId) =>
    agentId == dailyOsPlannerAgentId || agentId == perDayAgentId(dayId);

/// Whether [readerAgentId] may consume a day artifact of [dayId] that is
/// owned by [ownerAgentId].
///
/// Exact ownership always passes. Beyond that, the ADR 0032 day-forward
/// cutover means one day's artifacts can legitimately carry either the
/// coordinator's id (pre-cutover work, or a cross-device ownership race
/// where one device created `day_agent:<dayId>` before another device's
/// coordinator-owned artifacts synced in) or the day's own agent id — so
/// any Daily OS day owner reads across both, while foreign agents'
/// artifacts stay invisible.
bool canReadDailyOsDayArtifact({
  required String readerAgentId,
  required String ownerAgentId,
  required String dayId,
}) =>
    ownerAgentId == readerAgentId ||
    (isDailyOsDayOwner(readerAgentId) && ownsDailyOsDay(ownerAgentId, dayId));

/// Whether [agentId] may change or delete a day artifact of [dayId] that is
/// owned by [ownerAgentId].
///
/// Tighter than [canReadDailyOsDayArtifact]: besides its own, an agent changes
/// only what the coordinator wrote for the agent's own day — never a plan of
/// another day.
bool canChangeDailyOsDayArtifact({
  required String agentId,
  required String ownerAgentId,
  required String dayId,
}) =>
    ownerAgentId == agentId ||
    (ownerAgentId == dailyOsPlannerAgentId && agentId == perDayAgentId(dayId));

/// The id prefix of a task the planner proposed in the day chat.
const dayTaskProposalIdPrefix = 'day_task:';

/// The tool name a proposed task's one change item carries.
const dayTaskProposalToolName = 'create_task';

/// Whether [id] names a task the planner proposed rather than a plan change.
bool isDayTaskProposalId(String id) => id.startsWith(dayTaskProposalIdPrefix);

/// The id prefix of a day the planner drafted in the day chat, stored as
/// changes to the saved plan until the user saves it.
const planDraftIdPrefix = 'plan_draft:';

/// Whether [id] names a drafted day rather than changes to a live plan.
bool isPlanDraftId(String id) => id.startsWith(planDraftIdPrefix);
