---
type: Feature Module
title: Project and event agents
description: The digest-shaped project agent whose changes only mark its report stale, refreshed in one synced update slot on one device, and the leaner event agent that writes recaps under a hard human-authorship invariant.
resource: ../../../lib/features/agents/workflow/project_agent_workflow.dart
tags: [agents, project-agent, event-agent, digest, notifications]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-23T20:26:56Z }
stale_after: 2027-03-13
sources:
  - id: adr-0113
    resource: ../../../docs/adr/0113-project-agents-update-in-synced-slots.md
    title: ADR 0113 — project agents update in synced slots
    last_modified: 2026-10-03
  - id: cadence
    resource: ../../../lib/features/agents/service/project_update_cadence.dart
    title: ProjectUpdateCadence — arming, re-planning and consuming update slots
    last_modified: 2026-10-03
  - id: slots
    resource: ../../../lib/features/agents/wake/project_update_slots.dart
    title: The update-slot grid, intervals and record ids
    last_modified: 2026-10-03
  - id: governor-spec
    resource: ../../../specs/tla/ProjectWakeGovernor.tla
    title: TLA+ model of how much work a project agent does
    last_modified: 2026-10-03
  - id: activity-monitor
    resource: ../../../lib/features/agents/service/project_activity_monitor.dart
    title: ProjectActivityMonitor — marks reports stale and arms
    last_modified: 2026-12-13
  - id: adr-0112
    resource: ../../../docs/adr/0112-a-daily-wake-budget-bounds-every-agent-wake.md
    title: ADR 0112 — automation defaults off; a daily budget bounds every wake
    last_modified: 2026-10-02
  - id: automation-policy
    resource: ../../../lib/features/agents/model/agent_automation_policy.dart
    title: Project-agent automation policy
    last_modified: 2026-10-02
  - id: project-execution
    resource: ../../../lib/features/agents/workflow/project_agent_execute.dart
    title: Project wake persistence and recommendation replacement
    last_modified: 2026-10-03
  - id: project-next-steps
    resource: ../../../lib/features/agents/service/project_recommendation_service.dart
    title: Current next steps, legacy migration, and individual decisions
    last_modified: 2026-09-05
  - id: project-workflow
    resource: ../../../lib/features/agents/workflow/project_agent_workflow.dart
    title: ProjectAgentWorkflow
    last_modified: 2026-12-23
  - id: project-proposals
    resource: ../../../lib/features/agents/workflow/project_proposal_reconciler.dart
    title: The guards that stop proposals accumulating
    last_modified: 2026-09-10
  - id: event-workflow
    resource: ../../../lib/features/agents/workflow/event_agent_workflow.dart
    title: EventAgentWorkflow — the recap, its embedding under the event, deferred proposals
    last_modified: 2026-11-02
  - id: event-duration
    resource: ../../../lib/features/agents/workflow/event_duration_evidence.dart
    title: EventDurationEvidence — what a suggested event time is checked against
    last_modified: 2026-12-22
  - id: event-context
    resource: ../../../lib/features/agents/workflow/event_agent_context_builder.dart
    title: EventAgentContextBuilder — the linked-entries digest, the event's language, the language and note rules
    last_modified: 2026-11-02
  - id: episode
    resource: ../../../lib/features/agents/workflow/episode_paragraph.dart
    title: episodeRules — how both agents write the paragraph
    last_modified: 2026-12-23
  - id: episode-facts
    resource: ../../../lib/features/agents/workflow/project_episode_facts.dart
    title: ProjectEpisodeFacts — a finished project as a whole
    last_modified: 2026-12-23
  - id: event-language
    resource: ../../../lib/features/agents/tools/event_language_handler.dart
    title: EventLanguageHandler — fills an empty language from the first voice memo
    last_modified: 2026-11-02
  - id: event-dispatcher
    resource: ../../../lib/features/agents/workflow/event_tool_dispatcher.dart
    title: EventToolDispatcher — follow-up tasks, people and notes on confirm
    last_modified: 2026-11-02
  - id: project-service
    resource: ../../../lib/features/agents/service/project_agent_service.dart
    title: ProjectAgentService (creation, inference setup and announcement)
    last_modified: 2026-10-03
  - id: project-mutations
    resource: ../../../lib/logic/repositories/project_agent_mutation_coordinator.dart
    title: Shared project category, provisioning, and retirement exclusion
    last_modified: 2026-09-05
  - id: event-service
    resource: ../../../lib/features/agents/service/event_agent_service.dart
    title: EventAgentService (creation, content gate and announcement)
    last_modified: 2026-08-02
  - id: providers
    resource: ../../../lib/features/agents/state/agent_providers.dart
    title: Wake executor routing, content checkers and persistedStateChangedNotifier
    last_modified: 2026-09-05
  - id: sync-runtime
    resource: ../../../lib/features/sync/matrix/sync_event_processor_agent_handlers.dart
    title: Synced project-agent runtime reconciliation
    last_modified: 2026-10-03
  - id: project-detail-record
    resource: ../../../lib/features/projects/state/project_detail_record_provider.dart
    title: Project detail report read model
    last_modified: 2026-09-05
  - id: project-tool-dispatcher
    resource: ../../../lib/features/agents/workflow/project_tool_dispatcher.dart
    title: ProjectToolDispatcher — derived task ids and the status compare-and-set
    last_modified: 2026-09-27
  - id: project-proposal-service
    resource: ../../../lib/features/agents/service/project_proposal_service.dart
    title: ProjectProposalService — Undo of the decision its session made
    last_modified: 2026-09-27
  - id: adr-0097
    resource: ../../../docs/adr/0097-idempotent-effects-for-every-change-set-tool.md
    title: ADR 0097 — Idempotent effects for every change-set tool
    last_modified: 2026-09-27
---

Project recommendation replacement owns retirement of the previous recommendation
sets for a run. The subsequent staged-retraction pass excludes
`recommend_next_steps` items, avoiding a second write/decision and a false
“already retracted” race against the workflow's own replacement. Other staged
suggestion retractions still use their normal ownership checks.

# Project agents

A project agent is **digest-shaped**. Its defining problem is that a project has
many linked tasks, and waking on every one of their edits would be both
expensive and useless.

`ProjectAgentService.createProjectAgent()`:

1. Serializes with category edits and destructive mutation of the same project,
   then verifies the journal project still exists with the requested category.
2. Enforces one project agent per project.
3. Re-reads the template and validates that it is an active project-agent
   template whose category scope still applies to the requested project scope.
4. Creates identity and state, with the inference setup described below.
5. Sets `slots.activeProjectId` and marks the explicit creation work pending.
6. Marks the report stale; the creation wake is durable through its wake
   intent, so no deadline is written.
7. Creates `agent_project` and `template_assignment` links.
8. Rechecks the journal project and category; a sync tombstone or scope change
   compensates by deleting the just-created agent before it can be announced,
   subscribed, or woken.
9. Announces itself (see below).
10. Registers the project subscription.
11. Enqueues the explicit creation wake.

## Inference profile at creation

A project agent is created with the profile it is handed, and a handed profile
is stored as a typed `AgentInferenceSetup` (`configured`, `baseProfileId` =
that profile). Typed setups never fall through to template or legacy defaults.
One the user picked is authoritative; one copied from the category follows it
— each wake resolves the category's current profile, else the Settings
default ([agents that follow their category](../ai/profile-resolution.md#agents-that-follow-their-category)).

- **New project** (`ProjectCreateForm`): `setupOrigin: categorySnapshot` and
  the category id as origin entity, so `categoryFollowingSetup` writes a
  configured setup that follows the category — the same default a new task's
  agent takes from its category (see [task agents](task-agents.md)). A
  category without a default still gets that setup: the agent runs on the
  Settings default until the category names a profile, never on the
  template's built-in model.
- **Assign agent** on a project without one: the profile picked in the
  creation modal, `setupOrigin: user`.
- **No profile and no category origin** — only an agent created by an older
  build: no typed setup, so the legacy chain in `ProfileResolver` applies —
  template profile, then the template's built-in model (the seeded templates
  carry `models/gemini-3-flash-preview`), then the device's Settings default.

![Inference profile at creation](diagrams/project-and-event-agents-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Resolve"]}
  Create["createProjectAgent(profileId, setupOrigin)"] --> Origin{"setupOrigin categorySnapshot?"}
  Origin -->|yes| Follow["categoryFollowingSetup<br/>configured · follows the category"]
  Origin -->|no| Has{"profileId?"}
  Has -->|yes| Typed["AgentInferenceSetup<br/>configured · baseProfileId"]
  Has -->|no| Legacy["inferenceSetup = null<br/>legacy chain"]
  Follow --> Resolve["ProfileResolver.resolveSetup"]
  Typed --> Resolve
  Legacy --> Chain["template profile → template model → Settings default"]
```

</details>

Project deletion and synced scope reconciliation hold the same per-project
coordinator as provisioning. Deletion lives in `ProjectLifecycleService`; its
cross-store compensation is documented in [Projects](../projects.md).
Scope reconciliation verifies the current journal scope after waiting and reads
identities and assigned templates inside the agent transaction, preserving
unrelated preferences. Missing, deleted, wrong-kind, or category-incompatible
templates retire their agents without granting access to the new category.
Local category changes are rejected while any live agent or linked task exists.
Agent and journal data use separate databases, so the coordinator provides
local exclusion; pre/post-create scope checks cover stale category input and
independent tombstones or category changes arriving through sync.
Because a peer can still apply its tombstone or category move after that final check,
`ProjectActivityMonitor` also listens to `syncUpdateStream` for project rows.
Reconciliation shares the per-project mutation coordinator. When the announced
project is absent, it rechecks absence immediately before each retirement,
cancels queued/running work, and attempts every linked agent even if one fails.
A project restored during link lookup instead receives scope reconciliation.
Surviving projects retain only agents whose templates permit the synced category. This is reconciliation only: synced edits never enter the
local activity path and therefore never arm a new wake.

The monitor tracks batches from both streams. A failed local project lookup
is logged without interrupting later batches. `stop()` detaches both listeners
and waits for the batches already delivered, including queued mutations.

## Announcing a newly created agent

`projectAgentProvider` and `eventAgentProvider` key their refresh on the
**project / event** id, and nothing in the agent write path emits it — identity,
state and links all go through `AgentSyncService`, which does not notify. Without
an announcement the agent stays invisible until something unrelated pings the
domain entity, in practice the creation wake completing a full inference round
trip.

Both services therefore ping the domain id alongside the agent id through the
`onPersistedStateChanged` callback they already hold:

```dart
onPersistedStateChanged
  ?..call(identity.agentId)
  ..call(eventId);
```

The callback is wired to `persistedStateChangedNotifier`, which routes to
`UpdateNotifications.notifyUiOnly` — so both ids coalesce into one 100 ms batch
and stay off `localUpdateStream`, keeping the orchestrator from reading the agent
system's own write as domain content changing and stacking a second wake on the
creation wake. Its parameter is named `id` rather than `agentId` because it is
whatever token the watchers key on, task ids included. Task agents solve the same problem one layer up, by calling
`notifyUiOnly` directly — see [task agents](task-agents.md).

## Stale reports and update slots

A project agent never wakes because something changed. A change makes its
report **stale**; the report is refreshed in the agent's next **update slot**,
on one device, at most once per slot
([ADR 0113](../../../docs/adr/0113-project-agents-update-in-synced-slots.md),
model-checked in `specs/tla/ProjectWakeGovernor.tla`).

Staleness is the agent state's two max-joined watermarks, `reportStaleAt` and
`reportFreshAt`; a report is stale while `reportStaleAt >= reportFreshAt`.
Both sync, and a join never lowers either, so staleness converges on every
device whichever order the writes arrive in.

![Stale reports and update slots](diagrams/project-and-event-agents-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Stale"]}
  [*] --> Stale: created (no report yet)
  Fresh --> Stale: project-linked change
  Stale --> SlotPending: arm (automation on, no slot pending)
  SlotPending --> Running: slot fires on one device
  Stale --> Running: Update now
  SlotPending --> Running: Update now
  SlotPending --> Stale: automation off (slots consumed)
  Running --> Fresh: success, no change during the run
  Running --> SlotPending: change during the run, or failure (re-arm)
  Fresh --> FreshSlotPending: Update now ran ahead of a pending slot
  FreshSlotPending --> Fresh: slot fires, no inference, consumed
```

</details>

- **What marks a report stale.** `ProjectActivityMonitor` listens to the local
  update stream — direct project edits, task links, edits to linked tasks and
  their entries — and writes `slots.pendingProjectActivityAt` and
  `reportStaleAt = max(stored, now)` in one transaction that re-reads the row,
  so it cannot lower a later watermark a peer wrote meanwhile. It then asks
  the cadence to arm. Project-agent subscriptions are `reportStaleOnly`: a
  match marks the report stale and queues nothing. Creation writes
  `reportStaleAt = now`; the creation wake itself is durable through its wake
  intent.
- **Arming** (`ProjectUpdateCadence.arm`). In one transaction: if the agent
  is a project agent whose automation is allowed, no slot of it is pending,
  and its report is stale, it writes a pending `ScheduledWakeEntity` for the
  next slot. The record id is derived from the agent and the slot's start, so
  every device that arms "the next slot" arms the same row; a slot that
  already has a record (consumed early) is skipped, up to 48 ahead. Arming is
  inert — it starts no work — and idempotent, so every path that might have
  noticed staleness calls it: the monitor, the end of a run, sync arrival of
  the identity, state or `agent_project` link, startup restoration, resume,
  and turning automation on.
- **The grid** (`project_update_slots.dart`). Slots are cut from the agent's
  update interval, anchored at 06:00 local time: hourly slots start on the
  hour, an eight-hour one at 06:00, 14:00 and 22:00, a daily one at 06:00.
  `AgentConfig.updateIntervalMinutes` is synced on the identity; null, or a
  value outside `ProjectUpdateSlots.choices` (1, 2, 4, 8 hours, a day), reads
  as hourly.
- **Firing.** The scheduled-wake manager fires a slot through its lease —
  claim, settle, confirm — and two further rules found by TLC: it claims and
  fires only while the [`SyncLeaseGate`](wake-orchestration.md#update-slots-are-leased-and-gated)
  is open, and it fires only the earliest pending slot of an agent and then
  consumes all of them. A run reads the agent as of its start, so it covers
  every change any pending slot was armed for.
- **The drain refuses anything else.** An automatic project wake that does
  not carry `ProjectUpdateSlots.triggerToken` — a subscription match, a
  restored intent, anything that queued automatic work by another route — is
  refused as `notAnUpdateSlot`. Explicit wakes ("Update now", creation) run,
  and every wake still passes the
  [daily wake budget](wake-orchestration.md#the-daily-wake-budget).
- **A slot over a fresh report runs no inference.** An "Update now" or a
  peer's run that freshened the report first read everything the slot was
  armed for. The drain refuses the slot's wake before the budget is claimed
  (`reportAlreadyFresh`), so it costs nothing of the day's allowance; the
  workflow repeats the check for a report freshened between the claim and
  its read, returning success without capturing input or calling the model.
- **A refused slot is re-armed.** The manager consumes a slot before its wake
  reaches the drain, so a refusal — the day's budget used up, a claim that
  could not be written — re-arms (`rearmAfterRefusal`): for the next budget
  day after a budget refusal, the next slot otherwise.
- **The end of a run.** Success stamps `reportFreshAt` with the run's start
  (when the run wrote a report) and, for a slot update, `lastDailyWakeAt`;
  a change that landed during the run is newer, keeps the report stale and
  re-arms. A failure counts in `consecutiveFailureCount`, leaves the report
  stale and re-arms, so a failing agent retries once per slot, bounded by the
  budget. Both paths call the cadence after the state write.
- **Automation off.** Turning automation off, disabling inference, or a
  resumed agent whose automation is off consumes every pending slot
  (`ProjectUpdateCadence.consumeAll`); the stale mark stays for the card to
  show. A paused agent's slot that still fires is refused by the drain
  (`agentInactive`), and the pause itself halts running work.
- **The automation policy** is shared by the monitor, the cadence, startup and
  sync restoration. A project agent with no stored preference has automation
  **off**, exactly as the switch shows it: until 2026-10 the runtime read a
  missing value as on while the switch showed off
  ([ADR 0112](../../../docs/adr/0112-a-daily-wake-budget-bounds-every-agent-wake.md)).
  Startup restoration re-reads the identity after its bulk listing, so a
  concurrent pause or opt-out controls the runtime it restores; sync
  reconciliation re-reads it inside the transaction that reads the state.

The agent internals countdown shows the next pending slot
(`projectNextUpdateProvider`); project agents have no Skip, since consuming a
slot only to have the next change arm another skips nothing.

## Legacy deadlines

Builds before update slots scheduled project wakes with device-local
deadlines: a one-shot `scheduledWakeAt` for the next 06:00, and the
subscription throttle's `nextWakeAt`. Neither is honoured any more, and each
is retired wherever it is met:

- `ProjectAgentService.restoreSubscriptions` clears both and the in-memory
  throttle before arming.
- `ScheduledWakeManager` retires a due project state schedule without firing
  it — never-woken creation rows and rows with pending activity included —
  re-reading the row in the write transaction, so a deadline cleared meanwhile
  writes nothing.
- Sync reconciliation of an identity, state or link clears them, and a first
  state import strips a peer's scheduling fields (`scheduledWakeAt`,
  `nextWakeAt`, `sleepUntil`); `activeProjectId` marks the row as project
  state before its identity has arrived.

Each retirement is a raw local write that keeps the synced `updatedAt` and
vector clock, so scheduling maintenance cannot become a newer synced version
of otherwise stale state.

Older-client identity rewrites may omit automation, inference-setup, budget
and interval fields. Sync apply overlays those absent fields from the local
identity for both task and project agents; explicit incoming values still win.
A legacy rewrite can therefore rename or otherwise update a project agent
without silently undoing its local automation opt-out, disabled inference
setup, wake budget or update interval.
Older project-state payloads may likewise omit `pendingProjectActivityAt`.
Sync apply detects field presence before deserialization: omission preserves
the receiving device's pending marker, while an explicit null still records
that the originating device consumed the work and cancels the receiving
device's queued automatic wake. Outbox bundles retain each raw child envelope
beside its deserialized message, including file-backed manifest children, so
bundling cannot erase that omission signal.

During the final state transition, `pendingProjectActivityAt` is cleared **only
when no newer activity arrived during the wake**. Activity and report-freshness
writers both re-read the latest state inside their write transactions, so
either update preserves fields the other committed while it was waiting.

## Wake flow

`ProjectAgentWorkflow.execute()` loads state and resolves `activeProjectId`;
for an update slot it re-reads the state and returns without inference when
the report is already fresh. Otherwise it loads the project entity and prior
observations, resolves template/version and inference profile, builds
a directory of linked tasks, reads the proposal
ledger for the project, runs the conversation with `ProjectAgentStrategy`, and
persists token usage, final thought, report, observations, staged
retractions, the deduplicated deferred change set and updated state.
State that lacks `activeProjectId` enters the same shared failure path as a
missing project or provider: the failure is counted and the next slot armed.

The compacted project log comes first, followed by project context, the
linked task directory and the full previous report. Without compaction,
recent project entries and observations follow the report.

`ProjectAgentContextBuilder` orders visible linked tasks by blocked, active
and closed status, then deadline, most recent update and ID. A page admits
up to 30 rows in 12,000 UTF-8 bytes including framing. Only ID, title, status
and an optional task-agent one-liner appear inline. Counts and `next` expose
omissions. `timeSpent` (HH:MM) is the time tracked on **all** visible tasks,
not just the page's, counted by the same union as the
[project list's total](../projects.md#the-overview-is-grouped-dtos); a failed
read leaves it out and the wake goes on. The read-only `read_project_tasks` accepts a listed ID for a
briefing or a page reference issued in this wake. It rechecks the project,
current links, deletion, category and privacy on each read. A changed roster
invalidates pagination. Private tasks never return detailed briefings.

Project reports follow the same inline task-link contract as task reports: when
linked-task context includes a task id, the report may point at `/tasks/<taskId>`
rather than relegating internal navigation to the external Links block.

## Tools and recommendations

Immediate local tools: `update_project_report`, `record_observations`, —
only on a wake that has open proposals — `retract_suggestions`, and — only
once a summary checkpoint has folded part of the log — `search_memory`, the
agent's recall over its own captured entries and observations (ADR 0173,
[memory and compaction](memory-and-compaction.md)).

Deferred mutations: `update_project_status`, `create_task`. Both are
idempotent across devices (ADR 0097): `create_task` derives its task's id
from the item's effect key and writes nothing when that task exists, and
`update_project_status` records the status it was proposed against — the
canonical word and the status entry's id — and applies only while the
project still holds it. The Undo (`ProjectProposalService`) deletes the
created task or restores the replaced status — while the item still shows it
confirmed, so it cannot be confirmed again meanwhile — then reopens the item
under a new effect key so confirming it again creates anew; a refused revert
leaves the item confirmed. A reopen that fails after the revert keeps the
memo, and the retry finds the task already gone or the status already
restored and reopens the item. It acts only while the item still shows the
decision its own session made; see
[task agents](task-agents.md#applying-an-item-on-two-devices).

### Proposals do not accumulate

A pending `ChangeSet` outlives the wake that wrote it: it sits in the project
card's **Proposed changes** band until the user decides it. Wakes used to be
blind to that and wrote a fresh set every time, so an agent that believed a
project should be Active proposed exactly that on every wake — one report was
seen carrying thirteen identical "Update project status to Active" rows, none
of which the agent could take back.

Four guards, deliberately separate, because each catches a different mistake:

| Guard | Where | Catches |
|---|---|---|
| `normalizeProjectProposalArgs` | `ProjectAgentStrategy`, as the call is queued | a status **alias** — `on_track`, `blocked`, `done` — which the apply path and the row both collapse anyway, so storing the raw word made two identical-looking proposals compare as different everywhere downstream |
| `projectStatusProposalIsRedundant` | `ProjectAgentStrategy`, at the tool call | a status the project already has — applying it is a no-op, and the model is told so inside the wake rather than losing the call silently |
| `reconcileProjectProposals` | `project_agent_execute.dart`, at persist time | a proposal matching one still open (by structural fingerprint **or** rendered summary), one the user already rejected, and a duplicate proposed twice in one wake — on both keys, so two `create_task` calls sharing a title but not their optional args collapse to one row rather than creating the task twice |
| `retract_suggestions` | `SuggestionRetractionService`, shared with the task agent | one the *agent* judges stale — the project moved on, the user did it by hand |

Normalization comes first on purpose: it is what makes the comparisons below
it correct without any of them having to know about status aliases. `on_hold`
keeps its reason, which is user-facing text the apply path treats as a real
change, so two holds for different reasons stay two proposals.

The first three are deterministic and hold whatever the model does. The fourth
needs the model to know what is open, so `ProjectAgentContextBuilder` reads
`AgentRepository.getProposalLedger(agentId, taskId: projectId)` before the
conversation and renders an **Open Proposal Guard** section — one line per open
proposal carrying the `fp=…` fingerprint `retract_suggestions` addresses it by
— as the last block of the user message, after the trigger tokens. The tool is
withheld when nothing is open, so an agent with nothing to withdraw cannot
hallucinate a fingerprint. A ledger read that fails is non-fatal: the wake runs
without the guard rather than not at all.

The redundancy check compares through `canonicalProjectStatusOf`, the reverse
of the `canonicalProjectStatus` alias table, so `on_track` is recognised as the
`active` the project already is. `on_hold` also compares its reason: the same
reason is redundant, a new one is a real change.

Retractions are **staged, not written**, while the conversation runs, and
applied inside the wake's persistence transaction alongside the proposals that
replace them — the band never reads empty between a withdrawal and its
replacement. A fingerprint the agent retracts *and* re-proposes in the same
wake is skipped (`skipFingerprints`): the re-proposal has already been dropped
as a duplicate, so applying the retraction would make a stable row vanish and
reappear under the user's finger.

![Proposals do not accumulate](diagrams/project-and-event-agents-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Confirmed"]}
  [*] --> Proposed: model calls a deferred tool
  Proposed --> Normalized: status alias resolved to its canonical value
  Normalized --> Refused: status the project already has
  Normalized --> Dropped: already open, or already rejected
  Normalized --> Written: genuinely new
  Written --> Open
  Open --> Open: later wake re-proposes it (dropped)
  Open --> Retracted: agent calls retract_suggestions
  Open --> Confirmed: user confirms
  Open --> Rejected: user rejects
  Rejected --> Rejected: later wake re-proposes it (dropped, sticky)
  Refused --> [*]
  Dropped --> [*]
```

</details>

The final `recommend_next_steps` call in a conversation replaces any earlier
payloads in that run, then is published as
individual `ProjectRecommendationEntity` rows by
`ProjectRecommendationService.replaceForRun` inside the successful wake's
transaction. Each run supplies a complete replacement, including an empty list;
failed wakes retain the last list. Stable IDs derived from agent, project, run
and position make replay idempotent without reviving user decisions.
Each publication also persists an immutable `ProjectRecommendationRunEntity`
with membership, even for an empty list. After sync the latest `(createdAt, id)`
run wins. The timestamp is the wake start time, so a timed-out executor finishing
after a newer wake cannot replace its result. Older completions make no writes.
The provider durably supersedes known losing runs and displays only the winner.
Rows whose run snapshot has not arrived remain hidden without being retracted,
so out-of-order delivery cannot destroy the eventual winner. Actions recheck
membership before consuming a suggestion.

The recommendations provider upgrades legacy pending batches transactionally.
It materializes only the newest pending run unless a newer recommendation list
already exists, and retracts pending recommendation items across old change sets.
A newer report without a corresponding batch also makes old batches stale.
Other tools and previously decided items retain their state. Final retractions
use the shared change-set resolution timestamp contract. This is a durable
migration, not a display-only filter.

Confirm and dismiss operate on individual active recommendations. Creating a
task claims the recommendation before dispatching `create_task` through
`ProjectToolDispatcher`, preserving title, rationale, priority and project scope.
Known failures restore it for retry unless a newer run or report has superseded the
step. Failed rollback and unexpected exceptions leave the claim consumed because
task persistence may already have committed. Successful task
creation remains consumed even if optional agent assignment returns a warning.
Individual confirmation, dismissal, and successful task creation record a
single-item resolved change set and user decision with the original summary and
arguments, preserving the existing template-feedback extraction path. Failed
creation does not emit acceptance feedback. A successful creation also stores
the new task's id on the step (`createdTaskId`), which is what lets a surface
link an added step to its task and tell "added" apart from "marked done".

The detail surface reads the newest run through
`ProjectRecommendationService.currentRunSnapshot` (exposed as
`projectNextStepsProvider`): every step of the winning run in the agent's
order — open, added, done or dismissed — plus the run's start time. Decided
rows therefore keep their place until the next run replaces the list; only
open rows of a known losing run are superseded by that read.

A decision on a step of the current run can be undone. `restoreRecommendation`
reopens a dismissed or added step and clears its timestamps and task link. The
recorded decision is rewritten as *deferred*, dated at the undo so the rewrite
wins last-writer-wins on other devices, and its single-item source change set
is tombstoned; feedback extraction reads the verdict off the decision, so
tombstoning the set alone would have left the undone verdict training the
template. For an added step the created task is soft-deleted through the
injected `taskRemover` *before* the step reopens, and the remover proves the
deletion by reading the tombstone back rather than trusting the repository's
return value; if the task still reads, the step stays resolved so a retry
cannot leave it orphaned. The current-run check is repeated inside the restore
transaction: a run that wins while the task is being removed leaves the
replaced step out of the snapshot instead of bringing it back to life. Steps
replaced by a newer run cannot be restored.

![Proposals do not accumulate](diagrams/project-and-event-agents-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["active"]}
  [*] --> active: successful analyst run
  active --> resolved: confirm or claim for task creation
  active --> dismissed: dismiss
  active --> superseded: next successful analyst run
  resolved --> active: task creation reports retryable failure
  resolved --> active: undo (created task removed first)
  dismissed --> active: undo
  resolved --> superseded: failed creation after newer run or report
```

</details>

Legacy confirmed change-set decisions still use
`recordConfirmedRecommendations`; newly generated next steps bypass that batch
confirmation path.

# The episode

Both agents write one paragraph the user reads again years from now: when it
was, who was along, how long it took, where, and what went wrong on the way
([ADR 0213](../../../docs/adr/0213-an-episode-is-told-in-one-paragraph.md)). It
is `AgentReportEntity.episode`, an optional argument of the call that publishes
the report. The [time tunnel](../time_tunnel.md#what-each-drawn-thing-reads)
shows it on the opened card; no other page does.

- **`episodeRules`** in `episode_paragraph.dart` is the one text both prompts
  carry: only what the record says, silence about the rest, no place guessed
  from a photo, no length from photo times, and the user is "you".
- **An event** gets it with every recap, in the event's language. The Event
  Context already has the time, the people and the notes.
- **A project** gets it once it is completed or archived. `ProjectEpisodeFacts`
  then adds *How it went* to the project context: its start and end, the time
  tracked on its tasks (overlaps count once), and up to 40 events, each with its
  people and its agent's one-liner. An event counts when it is linked with the
  project itself or with one of its tasks, from either side, and once when it is
  both. One that is linked with another project directly belongs there
  ([ADR 0219](../../../docs/adr/0219-an-event-belongs-to-a-project-directly.md)).
  A project without tasks tells its events all the same, and one that was added
  after its first event starts with that event. While the project runs nothing is
  read, and `ProjectAgentStrategy` drops an episode the model wrote anyway.
- **Nothing private gets in**, unless the project itself is private. That goes for
  an event, a note, tracked time and a person: an event one of whose people is
  private is named without its one-liner, which could tell who was there.
  What the agent captured, noted, reported and proposed earlier may hold something
  private too (`_mayRememberPrivate`): an entry that is linked or was captured,
  an event of its tasks, or somebody who was at one of its events. It counts while it is hidden,
  and after it, or the task or event that led to it, was taken off or deleted; a
  purged or missing one always counts, as nothing says what it was. The project is then told without its log, its observations,
  its previous report, its proposals and `search_memory`, and the log is not
  summarized in that run. Its open entries are listed instead. Private entries that
  are hidden at the moment stay out of a private project as well, as they do of
  everything a model reads.
- **A finished project is told anew when one of its events changes**
  (`finishedProjectsWithEvent`), or when an event is linked to it or to a task of
  it, or taken off. A link that was removed is no longer read, but its write names
  both ends, so the project is still in the batch.
- **An episode that would be lost is asked for once more.** When the last report
  had one and the new one leaves it out (`lostEpisode`), the workflow sends one
  more request with the report tool alone (`episodeMissingPrompt`), with a turn of
  its own. What comes of that stands either way: when it fails, the report is
  kept.
- **An event that lies ahead or was called off** has none.
- **A report without one is accepted**, and nothing goes back to write the
  paragraph of an older event: it comes with the agent's next run.

# Event agents

An event agent narrates a first-class Event — a trip, a birthday, a gathering —
into a short living recap. An event mostly happens **once**, so the agent is a
*recap writer*, not a continuous watcher.

It is deliberately leaner than the project agent: no compaction or input-capture
log, no daily digest, no health band. It
borrows the task agent's content gate so a bare-title event does not burn an
inference run.

## The human-authorship invariant

> **Rating and cover are human-only.** The event's star rating, how new it was
> and its cover photo are the user's own authorship of their memory.

This is enforced at three independent layers, not by directive: the event agent
has **no tool** that can set them, the context builder never renders them, and no
workflow code path writes the `JournalEvent`. By construction there is no
rating/cover tool to misuse.

## Creation and the content gate

`EventAgentService.createEventAgent()` enforces one agent per event, validates
the template kind, creates identity and state, sets `slots.activeEventId` and the
`awaitingContent` flag, creates `agent_event` and `template_assignment` links,
announces itself (see [above](#announcing-a-newly-created-agent)), mirrors
`awaitingContent` into the orchestrator, registers a subscription on the **bare
`eventId`**, and enqueues a creation wake.

The shared gate (`wake_batch_router._shouldSkipForAwaitingContent`) dispatches
per active slot: an `activeEventId` agent routes to `eventContentChecker`, with
**no cross-slot fallback**. The checker treats an event as having content when it
has note text **or** a linked photo/note — a bare title does not pass.

![Creation and the content gate](diagrams/project-and-event-agents-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Narrating"]}
  [*] --> AwaitingContent: event agent created (auto-attach)
  AwaitingContent --> AwaitingContent: creation wake suppressed (bare title)
  AwaitingContent --> Narrating: photo/note added — gate clears
  Narrating --> Idle: recap published, awaitingContent cleared
  Idle --> Narrating: direct event edit / linked entry change
```

</details>

The gate clears in the router on detection and again in the workflow's success
transaction.

## Wake flow

`EventAgentWorkflow.execute()` loads the reconciled agent state and resolves
`activeEventId`, loads the latest recap and the event entity, loads prior
observations, resolves template/version and profile, builds context (title,
status, when — saying so when no duration is recorded — note, plus a
linked-entries digest of photos, notes, voice-memo transcripts and linked
tasks), runs `EventAgentStrategy`, and persists usage,
final thought, recap report and head, observations, and the updated state —
clearing `awaitingContent` and emitting the `wakeCompleted` milestone.

A photo in the digest is its caption **and what its image analysis saw** — the
newest `imageAnalysis` response's `oneLiner`, else its `tldr`, never the full
response. Analyses hang off the photo rather than the event, so
`EventAgentContextBuilder` resolves them for every photo in one
`fetchAiResponsesForImages` read through `JournalRepository.getBulkLinkedEntities`;
a failed read degrades to captions alone. When the read succeeded and some
photos have no `imageAnalysis` response at all, the Photos block opens with
*Not analysed yet: N of M*, so the model knows that part of the record is
open, that the event card offers the run, and not to guess what those photos
show. This matters because image analysis
runs automatically for a photo added to an event (the event is its subject),
and the analysis landing notifies the event id and wakes the agent — a wake
that would otherwise see nothing new. Its `oneLiner` is what the page shows in
the hero, its `tldr` what the recap card — the card every agent
shares — shows (see
[events](../events.md#the-hero-is-the-interaction-surface)).

Each photo also carries **its time and `isTimestampFromGps`**, oldest first,
and each voice memo **when it was recorded**. The flag is true only when the
photo has an `ImageData.gpsTimestamp`: the satellite clock's own date and time
in its EXIF, which is then the time shown. It says nothing about where — no
coordinate, geohash or other EXIF value reaches the model — and a photo that
has a location but no satellite time reads false. See
[Suggesting when it was](#suggesting-when-it-was).

The digest opens with **who it was with**: the people whose live
`RelationshipLink` runs to the event (see
[events](../events.md#who-it-was-with)), as names with a differing nickname
in parentheses. The builder reads them through
`JournalRepository.getTypedLinksForTaskIds` rather than the relationships
feature, which ranks above agents; a failed read degrades to no people. A
change to who was there writes a link, which notifies the event id and wakes
the agent, so the recap can name them.

The Event Context names the event's **language** — `EventData.languageCode`
with its English name, or *not set* — and the scaffold's *Language* rule binds
every word the agent publishes to it: the recap's three tiers and every
suggestion, even when a photo analysis or a note reads in another language
(see [Setting the language](#setting-the-language)).

After the report is persisted, the workflow embeds it for search
(`embedAgentReport`, shared with the task agent) **keyed to the event**: the
report's vectors carry the event id as their subject, so a meaning search for
who was there or what happened resolves to the event (see
[embeddings and search](../ai/embeddings-and-search.md)). Only while
embeddings are on and the model is installed; a failure is logged and the
wake stands.

## Tools

Immediate local, reusing the task agent's scope-agnostic contract:
`update_report` (`oneLiner` / `tldr` / `content`, and the
[episode](#the-episode)), `record_observations` — and
three of its own: the reads `list_people` and `list_event_people`, and
`set_event_language`, which only ever fills an empty field. Deferred, for the
user to confirm or dismiss:
`suggest_person`, `suggest_note`, `suggest_event_duration` and
`suggest_follow_up_task` (`eventDeferredTools`).

### Setting the language

An event has a language once it has a voice memo. While
`EventData.languageCode` is empty and the event has a transcribed voice memo,
the agent calls `set_event_language` with the language the memos are spoken
in, and `EventLanguageHandler` stores it as the agent's
(`languageSource: agent`). The handler refuses without a voice memo, refuses a
code outside `SupportedLanguage`, and **never changes a language that is set**
— the user's pick from the hero's language pill, or the agent's own earlier
one; the call then reports the language that stands, so the model writes in
it. The write goes through `JournalRepository.changeEventData`, conditional on
the stored row, so a language the user picked between the agent's read and its
write is kept.

![Setting the language](diagrams/project-and-event-agents-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["UserSet"]}
  [*] --> Unset
  Unset --> Unset: set_event_language without a voice memo (refused)
  Unset --> AgentSet: set_event_language after the first voice memo
  Unset --> UserSet: user picks a language
  AgentSet --> AgentSet: set_event_language (reports the language, no write)
  AgentSet --> UserSet: user picks another language
  UserSet --> UserSet: set_event_language (reports the language, no write)
  AgentSet --> Unset: user clears it
  UserSet --> Unset: user clears it
```

</details>

The language reaches every AI-written word about the event, each through its
own path: the recap and suggestions through the Event Context above; the
analyses of its photos through `frameImageAnalysis` (see
[image analysis in event context](../events.md#what-a-photo-shows)); and the
summaries of its recordings through the event's `RecordingContext` header,
whose `languageCode` the audio-summary skill writes in. An analysis written
before the language was set keeps its language; *Analyze* on the photo's
entry runs it again.

### Suggesting a note

The user rarely writes down what happened. When the voice memos, photos and
notes tell it and the event has no note of the user's own that says it, the
agent proposes one with `suggest_note`: a few plain sentences in the first
person, in the event's language. The strategy refuses an empty one, a
second in the same wake, and one while an earlier wake's note still awaits
the user (`EventAgentWorkflow.hasPendingNote` reads the agent's pending change
sets for the event), so repeated wakes cannot stack notes the user might
accept twice. The row inside the agent's card reads "Note · Add
this note to the event" in the reader's language, with the note itself under
it as `FoldedWords` — read in full before it becomes the user's own. On
confirm, `EventToolDispatcher` creates it as a text entry linked from the
event, in the event's category, under an id derived from the change item, so
two devices confirming, or a re-run after a crash, write one note; it refuses
while the event is gone. Before this tool the agent's account of what
happened could only land in `record_observations`, which no surface shows.

### Suggesting who was there

When the event's notes, voice-memo transcripts or photo captions name
someone, the agent calls `list_people`: the [`EventPeopleDirectory`](../../../lib/features/agents/workflow/event_people_directory.dart),
read once per wake — everyone on the People page through the private filter,
one line each with id, name and nickname, and where each stands for this
event. **The agent does the matching**; the directory only says who exists.
For each person the event shows was there it calls `suggest_person`.
`list_event_people` answers from the same read the names, with a differing
nickname, of only the people with the event — *No one is with this event
yet.* when there are none; a private person stays out while private entries
are hidden, as in `list_people`.

![Suggesting who was there](diagrams/project-and-event-agents-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
    participant M as Model
    participant S as EventAgentStrategy
    participant D as EventPeopleDirectory
    participant U as Event page
    participant X as EventToolDispatcher
    M->>S: list_people(query?)
    S->>D: load (once per wake)
    D-->>M: "- pip: Pip Penguin (called \"Pip\")", standings
    M->>S: suggest_person(personId, mention)
    S->>D: byId + standingOf
    alt unknown, with the event, suggested, dismissed, or twice this wake
        S-->>M: refused — nothing queued
    else open
        S->>S: queue with personName
        S-->>U: pending ChangeSet row
        U->>X: confirm
        X->>X: ensureLink(person → event, RelationshipLink)
    end
```

</details>

The strategy checks every `suggest_person` against the directory before
queuing it, so an id the model made up, or a person already with the event
(their live `RelationshipLink`), already suggested (a pending item of this
agent's change sets for the event), or dismissed (a rejected
`ChangeDecision` for the event) never reaches the user — a dismissal is
never re-proposed. Those reads take `EventPeopleDirectory.historyWindow`
rather than the repository's display windows, which follow-up proposals
also fill. A queued suggestion carries the person's name for the row,
which renders "Add · Pip Penguin was there" in the reader's language, with
the quoted words that named them under it. Because the row carries a name,
`eventSuggestionListProvider` shows a person suggestion — row or history —
only while that person is in the private-filtered People read, and re-reads
on a privacy toggle. On confirm, `EventToolDispatcher`
writes the person → event `RelationshipLink` through `ensureLink`, so two
devices confirming, or a re-run after a crash, write one link; a live link
the user once hid is shown again, since the People row leaves hidden links
out; it refuses while the event or the person is gone. The link is the one the event page's
People row reads and writes ([events](../events.md#who-it-was-with)), so the
person appears there and the event on their timeline.

### Suggesting when it was

An event is often created, and recapped, days after it took place, so neither
its own time nor the recording's says when it was. `suggest_event_duration`
proposes a start and an end, with a rationale the row shows in full. The
model judges what the words and photos mean;
[`EventDurationEvidence`](../../../lib/features/agents/workflow/event_duration_evidence.dart)
refuses what they cannot carry:

- **A recording names the day.** `dateQuote` must be found, case and spacing
  aside, in a voice memo linked to the event. No such words, no suggestion.
- **Each end is stated or photographed.** An end with a quote must be found in
  a voice memo; one without must lie within 15 minutes of a photo that has a
  `gpsTimestamp`. A screenshot, or a picture WhatsApp or Signal stripped of
  its EXIF, has none, so its save time can never be an end.
- **Inside the named days**, and at most until 06:00 of the night after the
  last one. Photos of the days after do not extend the event.
- **Two photos make a duration** only when at least 15 minutes apart.

What the user said outranks what was inferred. A queued suggestion that quotes
a time carries `statedAt`, when the newest recording it quotes was made. It
replaces any photo-based suggestion and any older statement, decided or not;
a photo-based one replaces only a photo-based one still pending. The replaced
pending item is retracted in the transaction that stores the new one
(`SuggestionRetractionService.applyStaged`), so the card never holds two times.

![Suggesting when it was](diagrams/project-and-event-agents-8.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Stated"]}
  [*] --> Inferred: day named, both ends near GPS-timed photos
  [*] --> Stated: day named, a time quoted
  Inferred --> Inferred: more photos, while pending
  Inferred --> Stated: a recording states a time
  Stated --> Stated: a newer recording corrects it
```

</details>

Nothing changes until the user confirms. `EventToolDispatcher` then writes the
range with `JournalRepository.updateJournalEntityDate`, as the page's date line
does, and it stays editable there. That write wakes the agent again; the
decided suggestion is what keeps the wake from proposing another.

**Limits.** `gpsTimestamp` is read at import, so a photo imported before
the field existed has none and never counts, and a photo the camera wrote no
satellite time into does not either, even with a correct `DateTimeOriginal`:
no field records which clock `capturedAt` came from. Android can
withhold GPS EXIF from gallery picks while the app lacks media-location
access, which this does not request. The satellite time is that of the camera's last fix and can lag
the shutter. That the quoted words really name a date, and the right one, is
the model's reading; the rationale is there for the user to check it.

### Follow-ups

Deferred: `suggest_follow_up_task` — proposes a concrete follow-up the event
implies. It accumulates as a pending `ChangeSet` keyed by the event id, surfaces
inside the event agent's card as a ✓/✕ row, and on accept is applied by
`EventToolDispatcher`, which creates a follow-up task linked to the event and
inheriting its category and default profile. Rejection only records the decision.

The strategy refuses a follow-up whose title — case and runs of spacing aside —
is that of a live task linked from the event (a follow-up confirmed earlier, or
one the user added), of this agent's follow-up still awaiting the user, or of
one they dismissed (`EventAgentWorkflow.followUpTitles`, read once per wake
over `EventPeopleDirectory.historyWindow`), and a second with the same title in
one wake; an empty title is refused, and a failed read refuses rather than
risk a duplicate. A confirmed follow-up whose task was deleted since may be
proposed again. On accept the task takes an id derived from the change item,
so a replayed or two-device confirm creates one task (ADR 0097).

Accepting a follow-up does **not** re-wake the agent — the new task is its own
entity. A future status write-action that edited the event itself would re-wake
it through the event subscription.

### A complete record

What the agent works towards, stated in its scaffold (*A complete record*) and
reachable only through the tools above — there is no stored completion flag:

| Part of the record | Reached by | When it is the user's |
| --- | --- | --- |
| A recap of what happened | `update_report`, every wake | — |
| The event's language, once it has a voice memo | `set_event_language` | a language that is set |
| Who was there | `list_people`, `list_event_people`, `suggest_person` | confirming, or a person they do not keep |
| What happened, written down | `suggest_note` | confirming |
| When it was, if a recording names the day | `suggest_event_duration` | confirming, or a time they set |
| The follow-ups it implies | `suggest_follow_up_task` | confirming |
| Every photo analysed or captioned | automation, or the card's backfill row | running a missing analysis |

Rating, cover and status stay out of it: they are the user's
([the human-authorship invariant](#the-human-authorship-invariant)).
Each wake does what is still open and stops, publishing the recap and
suggesting nothing already done, awaiting the user, or dismissed. The
strategy enforces part of that: it refuses a person already with the event,
suggested or dismissed; a note while another awaits the user; and a
follow-up already linked, awaiting the user, or dismissed. A dismissed note
or one the user's own note already covers is left to the scaffold's
instruction. What waits
on the user goes into `record_observations` for a later wake. An event with
nothing to narrate yet gets a short recap that says so and no suggestions.

![A complete record](diagrams/project-and-event-agents-9.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Complete"]}
  [*] --> Empty: agent attached, nothing linked
  Empty --> Open: photo, note or voice memo linked
  Open --> AwaitingUser: suggestions queued, analyses offered
  AwaitingUser --> Open: user confirms or dismisses, media added
  Open --> Complete: every part reached or decided
  Complete --> Open: new media or a new person linked
```

</details>

## Auto-attach

`autoAssignCategoryEventAgent` creates a content-awaiting event agent when an
event is created in a category whose `Category.defaultEventTemplateId` is set,
and `EntryController.updateCategoryId` does the same when an event without an
agent is given such a category. Either way — with an agent, a new one, or none
— setting the category then catches up the media the event already holds
([inference backfill](../ai/inference-backfill.md)): the category's default
profile analyses a photo added from then on with no agent, so photos added
before the category must not be left out.

Event agents' subscriptions live in the orchestrator's memory only, so
`EventAgentService.restoreSubscriptions` re-registers each active agent's
event subscription at start (with its content gate and pending deadline),
after the task, contributed and project passes in `agentInitialization`;
without it an event agent slept through every photo added after a restart.
This is independent of the task agents' `defaultTemplateId`, so enabling task
agents does not implicitly spawn event agents.

An event without an agent — created before its category had a default, or in a
category without one — gets one by hand from the recap card's *Assign Agent*
row (`AssignAgentCta.event` in
`lib/features/agents/ui/ai_summary_card/assign_agent_cta_part.dart`), the same
row and picker a task without an agent offers. `assignableAgentTemplates`
offers the category's event-agent templates, or every event-agent template
when the category scopes none; the picked template and profile go to
`createEventAgent` with the default content gate, so the creation wake runs at
once on an event that already has a photo or note and waits on a bare one.
