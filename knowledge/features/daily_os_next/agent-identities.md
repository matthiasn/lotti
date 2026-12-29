---
type: Feature Module
title: Day-agent identities
description: One durable coordinator plus one agent per day, who owns a day once it is over, and why workspaces are not identities.
resource: ../../../lib/features/daily_os_next/agents
tags: [daily-os, agents, identity, adr-0022, adr-0032]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-29T23:50:00Z }
stale_after: 2027-02-01
sources:
  - id: identity
    resource: ../../../lib/classes/day_agent_identity.dart
    title: perDayAgentId, isPerDayAgentId, dayIdOfPerDayAgent
    last_modified: 2026-08-07
  - id: agents
    resource: ../../../lib/features/daily_os_next/agents
    title: Day-agent services and workflow
    last_modified: 2026-12-29
  - id: adr-0022
    resource: ../../../docs/adr/0022-long-lived-daily-os-planner.md
    title: ADR 0022 — Long-lived Daily OS planner
    last_modified: 2026-06-09
  - id: adr-0032
    resource: ../../../docs/adr/0032-hierarchical-day-agent-coordination.md
    title: ADR 0032 — Hierarchical day-agent coordination
    last_modified: 2026-08-02
  - id: adr-0238
    resource: ../../../docs/adr/0238-a-day-that-can-be-planned-has-its-own-agent.md
    title: ADR 0238 — A day that can still be planned has its own agent
    last_modified: 2026-12-29
---

# Two roles, one kind

![Two roles, one kind](diagrams/agent-identities-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Coordinator"]}
  Coordinator["daily_os_planner (coordinator)<br/>knowledge, weekly evolution"]
  DayA["day_agent:dayplan-2026-07-20"]
  DayB["day_agent:dayplan-2026-07-21"]
  Coordinator -. coordinator-keyed knowledge .-> DayA
  Coordinator -. coordinator-keyed knowledge .-> DayB
  DayA -->|wake, single-flight per agentId| WorkflowA["DayAgentWorkflow"]
  DayB -->|wake, single-flight per agentId| WorkflowB["DayAgentWorkflow"]
```

</details>

ADR 0032 splits planning into a **coordinator** (`daily_os_planner`) that owns
cross-day learning, durable knowledge and weekly evolution, and one **per-day
agent** (`day_agent:<dayId>`) per day going forward.

Both run under the identical `AgentKinds.dayAgent` kind and the same
`DayAgentWorkflow`. They are distinguished **only by id shape** — `perDayAgentId`,
`isPerDayAgentId`, `isDailyOsDayOwner`.

# The coordinator

`DayAgentService.getOrCreatePlannerAgent()` is the single creation entry point.
It mints the planner under the **deterministic** id `daily_os_planner`, so two
devices that independently create it converge through last-write-wins instead of
diverging into two identities. It is idempotent.

The planner pins **no** `activeDayId` slot and writes **no** per-day `agent_day`
link. A wake's day is carried explicitly by its trigger tokens:
`resolvePlannerWakeDay` reads `planning_day:<dayId>` and the day-carrying mode
tokens `drafting:` / `refine:` / `digest:`, and a capture-only wake
(`capture_submitted:<captureId>` names a capture, not a day) falls back to the
capture's own `dayId`. The `day:<dayId>` workspace key on the queued `WakeJob`
is a queue partition only — `DayAgentWorkflow.execute` never reads it.
`DayAgentWorkflow` resolves the day strictly from those tokens and **fails the
wake when no day can be resolved, or when they disagree**; there is no slot
fallback.

This is what ADR 0022 established: a day the planner owns is an explicit
**workspace, not a separate mind**. (The `kind` string stays `day_agent` for
storage compatibility with the pre-0022 model.)

`dayAgentIdForDate(date)` → `dayplan-YYYY-MM-DD` is therefore a **workspace id,
not an identity**. That string is reused across storage namespaces without
colliding: the legacy journal `DayPlanEntry.id`, the `planning_day:` token,
`CaptureEntity.dayId`, and `DayPlanEntity.dayId`. The drafted plan is stored
under `day_agent_plan:<dayId>` so the agent draft never overwrites the journal
row, and the `agentId` discriminator separates planner identity from plan.

# Day-forward cutover, no migration

`getOrCreateDayAgentForDate(date)` creates a `day_agent:<dayId>` identity
**lazily, on the day's first chat turn**. Today and every day ahead always get
one. A day gone by gets one only when the coordinator does not own it.

Ownership is a cheap probe: a non-deleted `day_agent_plan:<dayId>` written by the
coordinator, or any coordinator capture whose `dayId` matches. A **past** day for
which either is true stays with the coordinator, and nothing old is seeded or
re-parented onto a new identity.

The probe must never decide about a day that can still be planned: the planning
chat refuses a day that belongs to the coordinator, so one plan of the
coordinator's would lock the day out of its own chat. The coordinator's own wakes
get no planning tools for the same reason
([ADR 0238](../../../docs/adr/0238-a-day-that-can-be-planned-has-its-own-agent.md)).
What the coordinator did write for the day is the day agent's to read, change,
save and delete (`canChangeDailyOsDayArtifact`); a sibling day's agent may read
it, but not change it.

`getDayAgentForDate(date)` is the read-only counterpart: per-day identity if one
exists, else the coordinator, else `null`.

## What the split buys

**Two concurrent wakes, for free.** `WakeRunner` is single-flight *per agentId*,
so distinct day-agent ids run concurrently under the orchestrator's existing
bounded drain with no new code.

**A log that does not grow with app age.** A per-day agent's
`CaptureEntity`/observation history is exactly that day's, so ADR 0016's
projection fold stays bounded — unlike the coordinator's, which accumulates
forever and owns every pre-cutover day.

## What stays coordinator-keyed

- **Durable knowledge.** A per-day wake reads `knowledge_index` /
  `knowledge_statements` under `dailyOsPlannerAgentId`, not its own id, and any
  `propose_knowledge` call from a per-day wake **persists under the coordinator
  id too** — so proposals land in the coordinator's weekly confirm loop instead
  of being stranded per-day.
- **Week lookback spans owners.** `DayAgentWeekContextService.buildForDay`
  accepts plan and summary rows from any `isDailyOsDayOwner` agent, since
  neighbouring days in the same week can be owned by different identities across
  the cutover.

## UI keying

`dayAgentIsRunningProvider(date)` is true while **either** the per-day agent for
that date **or** the coordinator is running *in that day's workspace*
(`agentIsRunningInWorkspaceProvider` keyed on `dayAgentWorkspaceKey(dayId)`, so
a coordinator wake for another day does not count) — covering post-cutover and
pre-cutover days with one provider. Reconcile's running indicator and step bar,
`ReconcileController` and `dayAgentPersonaStateProvider` key off it. The
Drafting and Refine action-bar shaders key off their own phases
(`DraftingPhase.drafting`, `RefinePhase.thinking`), and `capturesForDateProvider`
watches `agentUpdateStreamProvider` rather than this provider.

`capturesForDateProvider` unions captures from the resolved owner *and* the
coordinator, deduped by id, so an offline peer syncing in a pre-cutover capture
after the day-agent exists still shows up.

# Legacy migration

Migration from the pre-0022 per-day `day_agent` identity model runs on **every**
`getOrCreatePlannerAgent` resolve — idempotent and best-effort, not only on first
creation. That matters because a legacy `day_agent` can sync in from another
device *after* the planner exists, or be stranded by an interrupted first pass.
After the first successful pass the active-`day_agent` query is empty and it
returns immediately.

For each other active `day_agent` identity that is a bare pre-ADR-0022
`dayplan-…` id (ADR 0032's per-day agents are excluded by `isPerDayAgentId`):

1. Archive it — in one transaction per agent, `scheduledWakeAt` is cleared so
   it is never re-woken or restored, then the lifecycle flips to dormant.
2. Re-parent its recent (≤14-day) `dayPlan` / `capture` / `parsedItem` /
   `changeSet` entities to the planner id via normal synced upserts, so
   pre-flip plans stay visible.

Each legacy agent is migrated under its **own** try/catch, so one failure neither
blocks planner creation nor stops the others.

# Day-scoped reads

Opening a day used to load **every** capture and **every** day-status event the
owning agent had ever recorded, then filter in Dart. That cost grew with the
user's whole history on the main day surface, and it bit hardest on
planner-owned days.

The cause was the projected `subtype` column: `capture` stored the capture's own
id (redundant with the primary key) and `dayStatusEvent` its status name, so
neither could serve a day-scoped query — while `dayPlan`/`daySummary`/
`dayDirective` already stored the day and were indexed.

Both now store the **day workspace**, so `capturesForDateProvider` and
`dayAgentPersonaStateProvider` read through `idx_agent_entities_agent_type_sub`
instead of scanning.

A capture carrying no explicit `dayId` — synced from a peer old enough to predate
it — derives one from `capturedAt` in local time, the same rule `captureDayId`
applies on read, so legacy rows land on the right day rather than needing a
Dart-side fallback scan; the repository materializes that fallback before
storage (`agent_db_conversions.dart`). **Schema v17 backfills existing rows
through that same Dart projection**, not a SQL `json_extract` update, because a
backfilled value that disagreed with the writer would silently drop rows out of
their day. Schema v18 (`persistLegacyCaptureDayIds`) then writes the derived day
into the serialized `dayId` itself, treating the stored subtype as the
authority — re-deriving from `capturedAt` after a timezone change could
disagree with it.

# Implementation status

The `DayDirectiveEntity`/`DayStatusEvent` protocol is live, and so is
**dormancy for closed days**: a per-day agent stays active through the
following day (`dayAgentHandoverDays` = 1) and is retired from the day after
that, described in [coordination protocol](coordination-protocol.md). ADR 0032's
Amendments section carries the full list of where implementation diverged from
the original text.
