---
type: Feature Module
title: Daily OS
description: The day-planning runtime — one coordinator plus per-day agents, a durable processing outbox, and the per-day planning chat.
resource: ../../../lib/features/daily_os_next
tags: [daily-os, planning, day-agent, calendar]
status: stable
generated: { by: claude-code/fable-5.1, at: 2026-10-27T01:00:00Z }
stale_after: 2027-02-01
sources:
  - id: src
    resource: ../../../lib/features/daily_os_next
    title: Daily OS Next source
    last_modified: 2026-10-24
  - id: day-plan
    resource: ../../../lib/classes/day_plan.dart
    title: Shared day-plan aggregate
    last_modified: 2026-09-16
  - id: adr-0022
    resource: ../../../docs/adr/0022-long-lived-daily-os-planner.md
    title: ADR 0022 — Long-lived Daily OS planner
    last_modified: 2026-06-09
  - id: adr-0032
    resource: ../../../docs/adr/0032-hierarchical-day-agent-coordination.md
    title: ADR 0032 — Hierarchical day-agent coordination
    last_modified: 2026-08-02
---

Daily OS Next is **the** Daily OS surface: `CalendarRoot` — the `/calendar` tab
root — mounts `DailyOsNextRoot` directly. The legacy `features/daily_os`
implementation has been removed.

The surface is on by default behind the historical `enable_daily_os_page`
config row. The row seeds `true` when absent, and an install that seeded it
`false` and never set it is switched on once
([ADR 0197](../../../docs/adr/0197-goal-coaching-is-on-by-default.md)).
`NavService` omits the `/calendar` destination while it is off; its switch in
*Settings → Sections* (the surface toggles moved off the Config Flags page in
#4397; `ConfigFlagPlacement.sectionFlags` lists them) adds the destination and
its global navigation command reactively. Onboarding eligibility watches that same flag,
so an already-running app re-evaluates the walkthrough immediately when the
surface is enabled.

The one shared piece is the day-plan aggregate in `lib/classes/day_plan.dart`.
That model is already the durable representation of a day, so Daily OS Next
extends it rather than creating a second store: agent code reuses `DayPlanData`,
`PlannedBlock`, `PinnedTaskRef` and `dayPlanId`, and does not depend on the old
UI controllers.

# Shape of the module

```text
lib/features/daily_os_next/
├── agents/     # day-agent workflow, services, domain, prompt building
├── database/   # the outbox's row type; day_processing.sqlite itself is
│               # lib/database/day_processing_db.dart
├── logic/      # day-agent interface + RealDayAgent (service writes), plan,
│               # briefing models, pure predicates
├── services/   # processing jobs, outbox repository, job executor
├── state/      # Riverpod providers, selected date, runtime wiring
├── ui/         # Day page, planning chat pane, timeline, editors
└── util/
```

The day-agent layer reuses the shared agent infrastructure from
[`features/agents`](../agents/) and adds only Daily OS runtime surface area. The
wake executor routes `AgentKinds.dayAgent` to `DayAgentWorkflow`, but that
workflow lives here, not in the agents feature.

# Planning a day

![Planning a day](diagrams/overview-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Chat"]}
  [*] --> Loading: route enters date
  Loading --> DayPlan: plan exists
  Loading --> DayEmpty: no plan (timeline still shows tracked time)
  DayEmpty --> Chat: Plan, or the empty Agenda row
  DayPlan --> Chat: Plan
  Chat --> DayPlan: the planner drafts, or a proposed change is accepted
  DayPlan --> DayEmpty: plan deleted
```

</details>

A day is planned in its [planning chat](planning-chat.md): the user tells the
day's planner what the day needs, and the planner drafts the plan — or, once it
is committed, proposes changes — with its own tools, while the plan shows on
the Day page beside the conversation.

While the flag is on, `DailyOsNextRoot` always renders
`DayPage` for the selected date — the real plan when one exists, otherwise the
empty Day surface. The selected local plan date lives in
`dailyOsNextSelectedDateProvider`; the desktop sidebar's month calendar drives
the same provider.

**The root surface is identical on every no-plan day.** `DayPage` mounts in
*empty mode* with a synthetic `DraftPlan.emptyForDay`, so recorded sessions and
events stay visible on the Day timeline — the default projection, plan or not —
without creating a plan first. Empty mode says so honestly — the header
briefing reads "There's no plan for this day yet…" and the Agenda view's
capacity strip reads "No plan yet" — and hides the delete-plan menu entry. The
action is the same on both: **Plan** — in the Day footer on desktop,
on the shell's bottom launcher row on a phone — and nothing signs a day off
([ADR 0184](../../../docs/adr/0184-a-day-plan-needs-no-sign-off.md)). Without an
inference route it is a single "Set up Daily OS" action instead.

Background agent or sync updates reload **stale-while-revalidate**: the root
keeps rendering the last Day surface while the provider re-fetches, and only
shows a loading shell on the initial route load. The same contract applies inside
the planning chat — if an `AsyncValue`
still has a previous value, that value is rendered rather than a spinner.

# Concepts

* [Agent identities](agent-identities.md) - the coordinator, per-day agents, and the day-forward cutover.
* [Wake context and prompt](wake-prompt.md) - tagged plaintext sections, prefix-stable ordering, the task corpus, knowledge tiers and week context.
* [Capture and planning](capture-and-planning.md) - the planner's tools, the draft/refine services and the review fence.
* [Planning chat](planning-chat.md) - each day's plan as a conversation with its planner.
* [Processing outbox](processing-outbox.md) - the device-local job table, claiming order, retention and the job executor.
* [Task lines of a day](task-lines.md) - one line per task and past day.
* [Coordination protocol](coordination-protocol.md) - directives, status events, the digest wake and week rollups.
* [Dependency-aware planning](dependency-aware-planning.md) - how typed `blocks` links reach the planner.
* [UI surfaces](ui-surfaces.md) - the Day page, the chat beside it, timeline editing and the onboarding walkthrough substrate.
* [Evaluation and benchmarks](evaluation.md) - measuring what the model plans and that storage does not degrade.

# Inference settings

Daily OS inference is split across two synced ownership levels:

![Inference settings](diagrams/overview-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Resolver"]}
  Settings["Settings → Daily OS"] -->|choose profile| Template["Shepherd template.profileId"]
  Template -->|template snapshot| Planner["daily_os_planner AgentInferenceSetup"]
  Internals["Planner internals"] -->|optional profile / direct model| Planner
  Planner --> Resolver["ProfileResolver"]
  Resolver --> Context["Assembled tasks, captures, plans, and preferences"]
  Context --> Provider["User-selected provider endpoint"]
```

</details>

The `Shepherd` template's `profileId` is the general default; the
`daily_os_planner` identity's typed `AgentInferenceSetup` is the optional
instance override. `updateDefaultInferenceProfile` updates an existing planner
**only while it still follows a template snapshot**, so a later default change
never replaces a user-owned profile or direct model override. Clearing the
override copies the current template profile back as a new snapshot.

The settings page lists every configured inference **profile** (the route
label it shows is derived from the profile's thinking model) and maintains **no
provider denylist** — the selected endpoint determines the privacy boundary.
Daily OS *sends* its assembled planning context to that provider. The
on-device/remote description is decided by host alone: `localhost`, `::1` or
127/8 is on-device, every other endpoint is described as remote with its
provider and host (`state/daily_os_inference_providers.dart`). The Day surface links to these settings
from its overflow menu, offers setup instead of the planner when no route resolves, and shows a
non-blocking preferred-name prompt when inference is ready but personalization is
missing.

# Preferences

`DailyOsPreferencesController` persists personalization in `SettingsDb`. The
display name is edited in *Settings → Daily OS* and reaches the planner in the
chat context (`preferredName`), so it can address the user by it.
It **syncs**: an edit stamps a last-write timestamp and enqueues a debounced
`SyncMessage.dailyOsUserName`, and an inbound change reloads under last-write-wins.

The same page holds the **planning time limit**, how long one day draft may take
before the attempt is abandoned: 30 seconds, or 1, 2 or 5 minutes for a slower
(typically local) model. It is device-local — it follows the hardware that runs
inference. The day-agent workflow reads the stored value from `SettingsDb` when
each wake starts its inference (`DayAgentWorkflow.inferenceTimeouts`, wired in
`dayAgentWorkflowProvider`), not from the preferences controller's state: that
state is the default until its asynchronous load lands, which would pin a
draft started right after launch to 30 seconds. Only the draft bound is
user-set; the other wake kinds keep their fixed bounds.

A name that exists locally but was never published — a pre-sync name, or one
edited while the outbox was unavailable — is bootstrapped once on load, stamped
as the oldest-possible write so an explicit edit elsewhere always wins.

# Day-plan category availability

Availability is strictly opt-in via the category editor's "Day planning" switch
(`CategoryDefinition.isAvailableForDayPlan`). Pure predicates in
`logic/day_plan_availability.dart` define the universe:

- `isCategoryAvailableForDayPlan` is the per-category predicate;
  `filterDayPlanCategories` (active, non-deleted, flag on) is the universe.
- The universe supplies the block editor's category options (`DayPage`),
  and `DayAgentPlanEditor` rejects a block category change to a category that
  is not available for day planning.

**Category constraints are not yet wired into the planner identity.**
`AgentIdentity.allowedCategoryIds` treats an **empty** set as allow-all, so
passing the strict — possibly empty — opt-in set would invert the semantics.
Wiring the agent layer needs an explicit "constrained" marker first (the
planner is still created with an empty `allowedCategoryIds`). The per-wake
prompt derives its `touchedScopes` instead — from attention claims, the baseline
plan's categories, standing agreements, decided tasks' categories and project
scopes (`_touchedScopes` in `agents/workflow/day_agent_context_builder.dart`).

