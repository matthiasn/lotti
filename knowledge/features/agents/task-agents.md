---
type: Feature Module
title: Task agents
description: The primary agent workflow — inference setup resolution, the automation switch, evidence-first execution, tool policy, and the proposal/confirmation loop.
resource: ../../../lib/features/agents/workflow/task_agent_workflow.dart
tags: [agents, task-agent, tools, proposals, inference]
status: stable
generated: { by: claude-code/fable-5.2, at: 2026-12-19T23:00:00Z }
stale_after: 2027-03-13
sources:
  - id: document-proposal
    resource: ../../../lib/features/agents/workflow/proposed_document_handler.dart
    title: Proposed document dispatch and recovery
    last_modified: 2026-12-13
  - id: task-agent-service
    resource: ../../../lib/features/agents/service/task_agent_service.dart
    title: Task agent assignment and runtime recovery
    last_modified: 2026-12-12
  - id: adr-0166
    resource: ../../../docs/adr/0166-the-task-agent-writes-its-report-as-sections.md
    title: ADR 0166 — The task agent writes its report as sections
    last_modified: 2026-11-22
  - id: report-sections
    resource: ../../../lib/classes/agents/agent_report_section.dart
    title: AgentReportSection — the report body as sections, and its Markdown form
    last_modified: 2026-11-22
  - id: adr-0159
    resource: ../../../docs/adr/0159-the-task-agent-says-when-it-could-not-meet-a-request.md
    title: ADR 0159 — The task agent says when it could not meet a request
    last_modified: 2026-11-06
  - id: wake-output-writer
    resource: ../../../lib/features/agents/workflow/wake_output_writer.dart
    title: WakeOutputWriter — one wake's outputs in one transaction
    last_modified: 2026-11-06
  - id: related-tasks
    resource: ../../../lib/features/agents/workflow/related_task_lookup.dart
    title: RelatedTaskLookup — the related-task search and the drill-down allowlist of one wake
    last_modified: 2026-11-02
  - id: linked-task-directory
    resource: ../../../lib/features/agents/workflow/linked_task_directory.dart
    title: LinkedTaskDirectory — the budgeted Linked Tasks section and its ids
    last_modified: 2026-11-02
  - id: adr-0155
    resource: ../../../docs/adr/0155-the-task-agent-finds-related-tasks-on-demand.md
    title: ADR 0155 — The task agent finds related tasks on demand
    last_modified: 2026-11-01
  - id: adr-0157
    resource: ../../../docs/adr/0157-linked-tasks-reach-the-wake-as-one-liners.md
    title: ADR 0157 — Linked tasks reach the wake as one-liners, deeper on demand
    last_modified: 2026-11-02
  - id: report-policy
    resource: ../../../lib/features/agents/workflow/task_agent_report_policy.dart
    title: Shared publication policy for prompts and execution
    last_modified: 2026-11-15
  - id: planning-tools
    resource: ../../../lib/features/agents/tools/task_planning_tool_definitions.dart
    title: Evidence-backed requests for planner attention
    last_modified: 2026-11-06
  - id: prompt-builder
    resource: ../../../lib/features/agents/workflow/task_agent_prompt_builder.dart
    title: Stock and compact task-agent scaffolds
    last_modified: 2026-12-20
  - id: evidence-synthesis
    resource: ../../../lib/features/agents/workflow/task_agent_evidence_synthesis.dart
    title: Evidence-first task and report tool contracts
    last_modified: 2026-11-14
  - id: context-builder
    resource: ../../../lib/features/agents/workflow/task_agent_context_builder.dart
    title: Task wake context and report publication state
    last_modified: 2026-11-14
  - id: time-entry-update
    resource: ../../../lib/features/agents/tools/time_entry_update_handler.dart
    title: TimeEntryUpdateHandler — one text/range edit for every time entry
    last_modified: 2026-09-22
  - id: retired-tools
    resource: ../../../lib/classes/agents/retired_tool_calls.dart
    title: upgradeRetiredTaskAgentToolCall — the retired running-timer tool
    last_modified: 2026-09-22
  - id: checklist-provenance
    resource: ../../../lib/classes/checklist_item_data.dart
    title: Durable checklist approval receipts
    last_modified: 2026-09-22
  - id: checklist-update
    resource: ../../../lib/features/ai/functions/lotti_checklist_update_handler.dart
    title: Trusted approval stamping and execution guard
    last_modified: 2026-09-22
  - id: checklist-repository
    resource: ../../../lib/logic/repositories/checklist_repository.dart
    title: Field-time stamping on every checklist item write
    last_modified: 2026-09-22
  - id: proposal-builder
    resource: ../../../lib/features/agents/workflow/change_set_builder.dart
    title: Live background proposal protection and dependency-aware consolidation
    last_modified: 2026-09-24
  - id: workflow
    resource: ../../../lib/features/agents/workflow/task_agent_workflow.dart
    title: TaskAgentWorkflow
    last_modified: 2026-09-18
  - id: strategy
    resource: ../../../lib/features/agents/workflow/task_agent_strategy.dart
    title: TaskAgentStrategy
    last_modified: 2026-09-22
  - id: confirmation
    resource: ../../../lib/features/agents/service/change_set_confirmation_service.dart
    title: ChangeSetConfirmationService
    last_modified: 2026-10-04
  - id: dispatch-intents
    resource: ../../../lib/features/agents/service/change_dispatch_intents.dart
    title: ChangeDispatchIntents — confirmations in flight, resumed at the next start
    last_modified: 2026-10-05
  - id: change-dispatch-recovery-spec
    resource: ../../../specs/tla/ChangeDispatchRecovery.tla
    title: ChangeDispatchRecovery — a confirmed change applied whole, across a crash
    last_modified: 2026-10-04
  - id: adr-0121
    resource: ../../../docs/adr/0121-a-confirmed-change-is-finished-after-a-crash.md
    title: ADR 0121 — A confirmed change is finished after a crash
    last_modified: 2026-10-04
  - id: resolution-store
    resource: ../../../lib/features/agents/service/change_set_resolution_store.dart
    title: Shared confirmation state, one-item transitions and chat-deletion fence
    last_modified: 2026-09-24
  - id: retraction
    resource: ../../../lib/features/agents/service/suggestion_retraction_service.dart
    title: SuggestionRetractionService — staged retractions in one transaction
    last_modified: 2026-09-24
  - id: change-set-lifecycle-spec
    resource: ../../../specs/tla/ChangeSetLifecycle.tla
    title: ChangeSetLifecycle — every writer of a set, across devices, model-checked
    last_modified: 2026-09-24
  - id: adr-0067
    resource: ../../../docs/adr/0067-model-checked-change-set-lifecycle.md
    title: ADR 0067 — Model-checked change-set lifecycle
    last_modified: 2026-09-24
  - id: change-effect
    resource: ../../../lib/features/agents/tools/change_effect.dart
    title: ChangeEffect — the effect key, derived entity ids, the field bases and the applied record
    last_modified: 2026-09-27
  - id: task-tool-dispatcher
    resource: ../../../lib/features/agents/workflow/task_tool_dispatcher.dart
    title: TaskToolDispatcher — the applied record and the compare-and-set before any handler runs
    last_modified: 2026-10-04
  - id: adr-0075
    resource: ../../../docs/adr/0075-idempotent-change-set-tools.md
    title: ADR 0075 — Idempotent change-set tools
    last_modified: 2026-09-24
  - id: adr-0098
    resource: ../../../docs/adr/0098-field-changes-record-their-effect.md
    title: ADR 0098 — Field changes record their effect on the task
    last_modified: 2026-09-27
  - id: adr-0097
    resource: ../../../docs/adr/0097-idempotent-effects-for-every-change-set-tool.md
    title: ADR 0097 — Idempotent effects for every change-set tool
    last_modified: 2026-09-27
  - id: directed-relation
    resource: ../../../lib/classes/directed_relation.dart
    title: DirectedRelation
    last_modified: 2026-08-01
  - id: adr-0004
    resource: ../../../docs/adr/0004-task-agent-tool-execution-policy.md
    title: ADR 0004 — Task agent tool execution policy
    last_modified: 2026-04-19
  - id: adr-0006
    resource: ../../../docs/adr/0006-change-set-deferred-tool-confirmation.md
    title: ADR 0006 — Change set deferred tool confirmation
    last_modified: 2026-02-28
  - id: adr-0052
    resource: ../../../docs/adr/0052-agent-directive-constitution.md
    title: ADR 0052 — An agent's constitution is code, not an evolvable directive
    last_modified: 2026-08-08
  - id: adr-0051
    resource: ../../../docs/adr/0051-agenda-gated-tool-exposure.md
    title: ADR 0051 — Gate tool exposure on what the wake already knows
    last_modified: 2026-08-08
  - id: tool-gate
    resource: ../../../lib/features/agents/tools/task_agent_tool_gate.dart
    title: TaskAgentWakeFacts / visibleTaskAgentToolNames — the per-wake tool gate
    last_modified: 2026-09-22
  - id: project-tools
    resource: ../../../lib/features/agents/tools/task_project_tool_definitions.dart
    title: get_category_projects, set_task_project and create_task_project — choosing or creating the task's project
    last_modified: 2026-11-02
  - id: project-create
    resource: ../../../lib/features/agents/tools/task_project_create_handler.dart
    title: TaskProjectCreateHandler — the confirmed new project, active, with the task in it
    last_modified: 2026-11-02
  - id: project-cue
    resource: ../../../lib/features/agents/workflow/task_agent_execute.dart
    title: TaskAgentExecute — the `## Project` cue for a task in no project
    last_modified: 2026-11-01
  - id: project-options
    resource: ../../../lib/features/agents/workflow/task_project_options.dart
    title: TaskProjectOption — the category's projects, read and matched for the agent
    last_modified: 2026-10-31
  - id: pull-request-tools
    resource: ../../../lib/features/agents/tools/task_pull_request_tool_definitions.dart
    title: get_unlinked_pull_requests, link_pull_request and refresh_pull_requests
    last_modified: 2026-12-20
  - id: pull-request-candidates
    resource: ../../../lib/features/agents/workflow/task_pull_request_candidates.dart
    title: rankPullRequestsForTask — unlinked pull requests ranked against the task
    last_modified: 2026-11-01
  - id: pull-request-link-source
    resource: ../../../lib/features/agents/model/pull_request_link_source.dart
    title: PullRequestLinkSource — the port the github feature implements
    last_modified: 2026-11-01
  - id: staged-exposure
    resource: ../../../lib/features/agents/tools/task_agent_staged_tool_exposure.dart
    title: TaskAgentStagedToolExposure — withhold update_report from turn one
    last_modified: 2026-08-08
  - id: retirement
    resource: ../../../lib/features/agents/service/task_agent_retirement.dart
    title: TaskAgentRetirement — one live task agent per task, across devices
    last_modified: 2026-09-27
  - id: task-agent-assignment-spec
    resource: ../../../specs/tla/TaskAgentAssignment.tla
    title: TaskAgentAssignment — task agents assigned on two devices, model-checked
    last_modified: 2026-09-27
  - id: adr-0104
    resource: ../../../docs/adr/0104-one-task-agent-per-task.md
    title: ADR 0104 — One task agent per task
    last_modified: 2026-09-27
---

# Creation

`TaskAgentService.createTaskAgent()` resolves the template id first, preferring
the seeded Laura template when the caller supplies no id. Steps 1–5 share an
agent-sync transaction.

1. Validate the template and check for an existing local task agent. See
   [one agent per task](#one-agent-per-task-across-devices) for simultaneous
   assignments on different devices.
2. Resolve inference settings.
3. Create the identity and state. Disabled inference starts dormant.
4. Set `slots.activeTaskId` and `awaitingContent`.
5. Create the `agent_task` and `template_assignment` links.
6. After commit, announce the assignment to UI observers.
7. For an active agent with inference enabled, register its task subscription
   and mirror its cadence, automatic updates and content gate.
8. Enqueue one creation wake for that eligible agent using the task id.

`AgentSyncService.runInTransaction` can throw while flushing the outbox
after the database commits. On failure after both writes, `_recoverAssignment`
looks up the fresh task link by id and checks both endpoints. It reads
the state, then the identity so it sees any preferences changed during
the state lookup. If the identity exists and the state still names the
task, it calls the same `_finishAssignment` as a successful return without
another await. The original error still reaches the caller. A retry hits the
duplicate check before staging any link, so it cannot enqueue another wake.

![Creation](diagrams/task-agents-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["C"]}
    A[Write assignment] -->|Commit and flush succeed| B[Finish local setup]
    A -->|Error after staging links| C{Live link, identity and task state agree?}
    C -->|Yes| B
    C -->|No or read fails| D[Propagate original error]
    A -->|Validation or write fails| D
    B --> E[Notify UI]
    E --> F{Active with inference enabled?}
    F -->|Yes| G[Subscribe, mirror settings and enqueue creation wake]
    F -->|No| H[Return identity or propagate original error]
    G --> H
```

</details>

## The category seeds automatic updates

Step 3 seeds `AgentConfig.automaticUpdatesEnabled` from the caller's argument,
filled from `CategoryDefinition.automaticAgentWakesEnabled`. It hardcoded `false`
before the category could express a preference, so **an absent category value
still produces exactly that**. One caller overrides the seed:
`assignCategoryDefaultTaskAgent(automaticUpdatesEnabled: true)` for
[onboarding's first task](../onboarding.md), whose blank-task creation wake is
dropped and which only a transcript wake can then title.

**Seeding sets the agent's *starting* preference only.** The per-task switch in
the agent's internals panel owns it from then on, and a later category edit does
not reach back into existing agents.

**Moving the task to another category re-seeds it.** A task that keeps its
agent through a move gets the switch an agent created in the new category would
start with (`_followCategoryAutomaticUpdates`, from
`assignStoredTaskCategoryAgent`). The write goes through
`TaskAgentService.updateAutomaticUpdates`, so the orchestrator follows the
switch, and switching on owes the usual single catch-up wake when the report is
stale or missing. Re-picking the task's own category changes nothing, and an
agent whose inference setup the user switched off is not switched on.

**How often an enabled agent wakes is a different, live setting** — its wake
cadence: the task's own choice under that switch, else the category's, else the
device default (*at most hourly*). Unlike the seed, a category's cadence reaches
every task that has not chosen its own, existing ones too. See
[task-agent wake cadence](wake-orchestration.md#task-agent-wake-cadence).

Step 7 calls `enableAutomaticUpdatesRuntime` or
`disableAutomaticUpdatesRuntime` according to the saved preference. This
keeps the orchestrator's `_automaticUpdatesDisabledAgents` set in sync
from the first session.

Three paths forward category defaults with `setupOrigin: categorySnapshot`
and the category id. Update all three when adding a category default.

- `assignCategoryDefaultTaskAgent()` serves UI task creation (File → New →
  Task included, via `createTaskWithCategoryAgent`, which reads the stored
  task back because a task linked to an entry takes the entry's category only
  in the stored copy), onboarding, day agent captures and block
  actions, the relationship agent and the event agent's
  `suggest_follow_up_task`. A task without an agent that is moved into a
  category gets that category's agent the same way, whether it had no
  category before or one without an agent (`assignStoredTaskCategoryAgent`,
  from the task header's `EntryController.updateCategoryId` and the day
  chat row's `CategoryCrumb`).
- `ProjectToolDispatcher._tryAutoAssignTaskAgent()` handles project tasks.
- `FollowUpTaskHandler._tryAutoAssignAgent()` handles follow-up tasks.

The manual *Assign agent* action uses `setupOrigin: user` because the user
selects a template and profile.

## Why the announcement exists

`taskAgentProvider` — what the AI summary card watches — keys its refresh on the
**task** id, and nothing in the agent write path emitted that token: identity,
state and links all go through `AgentSyncService`, which does not notify at all.
Callers make it worse by design, `unawaited`-ing `autoAssignCategoryAgent` and
navigating immediately, so the provider's first read usually lands before the
agent exists.

The only notification that ever carried the task id was `_notifyWakeCompletion`,
which fires when a wake *finishes* — a full inference round trip after creation.
The card therefore sat empty for seconds on a freshly created task, reading as
"no agent was assigned".

`createTaskAgent` now calls `UpdateNotifications.notifyUiOnly({agentId, taskId,
agentNotification})` immediately after commit and before the creation wake is
enqueued. **`notifyUiOnly` keeps it off `localUpdateStream`**, so the orchestrator
does not read the agent system's own write as task content changing and stack a
second wake on the creation wake.

# One agent per task, across devices

Step 1's check reads only this device's links. When two devices assign the
same task before either holds the other's agent, both create one: the
follow-up tool does exactly that when a follow-up is confirmed on two devices,
since each auto-assigns to the same derived task id, and so do two manual
assignments. `TaskAgentRetirement` resolves the pair once the agents meet
([ADR 0104](../../../docs/adr/0104-one-task-agent-per-task.md)):

- **The rank is the card's.** Among the task's live `agent_task` links whose
  identity the device holds — live or destroyed — the first by
  `orderedPrimaryFirst` (`createdAt`, then id, newest first) is the task's
  agent. That is the agent `getTaskAgentForTask` shows.
- **Every other live agent of the task is retired**: written `destroyed`
  through `AgentSyncService`, in the same transaction as the rank read. The
  retirement syncs like any destroy; the loser's subscriptions go, the drain
  engine never runs it again, and its history stays.
- **The pass runs at three points**: after `SyncEventProcessor` applies an
  `agent_task` link or a task agent's identity
  (`retireSupersededTaskAgents`, wired by sync's
  `SyncEventProcessorAgentAttachment.attachRuntime`); at
  startup, first thing in `restoreSubscriptions`, over every task with links
  from more than one agent (`getTaskIdsWithSeveralAgentLinks`), which also
  clears what older builds left; and in `wireWakeExecutor`'s gate before a
  task agent's wake, which retires a loser instead of running it.

![One agent per task, across devices](diagrams/task-agents-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Live"]}
    [*] --> Live: createTaskAgent
    Live --> Live: a pass ranks it first
    Live --> Destroyed: a pass ranks another link first (retired)
    Live --> Destroyed: the user destroys it
    Destroyed --> [*]: deleteAgent (local hard delete)
```

</details>

Gotchas:

- A link whose identity has not arrived does not rank; the identity's arrival
  triggers the pass that ranks it.
- A destroyed agent ranked first still retires the live ones below it — the
  card shows the destroyed agent, so nothing may work unseen behind it.
- A loser may already have woken before its device held the winner; that
  wake's report and proposals stay.
- Under clock skew, an assignment made on a clock behind a concurrent agent
  that was then destroyed can be retired in its favour; `specs/tla/README.md`
  has the counterexample. The user assigns again.

`specs/tla/TaskAgentAssignment.tla` model-checks the rule; its conformance
trace drives two real devices through `TaskAgentService`.

# Inference setup

A task agent owns a nullable typed `AgentInferenceSetup`.

![Inference setup](diagrams/task-agents-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Snapshot"]}
  Config["AgentConfig.inferenceSetup"] --> Legacy{"null?"}
  Legacy -->|yes| LegacyChain["agent profile → version profile → template profile → legacy model"]
  Legacy -->|no| Mode{"mode"}
  Mode -->|disabled| Stop["No inference / visible no-profile state"]
  Mode -->|configured| Override{"direct thinking override resolves?"}
  Override -->|yes| Direct["AiConfigModel.id route"]
  Override -->|no| Base["base profile thinking route"]
  Direct --> Snapshot["Immutable InferenceRunSnapshot"]
  Base --> Snapshot
  Snapshot --> Wake["TaskAgentWorkflow"]
  Snapshot --> Provenance["ReportInferenceProvenance v1"]
```

</details>

- `null` means a **legacy instance** and preserves the historic resolution chain.
- Once a setup is written it is **authoritative**: `disabled` never falls
  through, while `configured` resolves a direct thinking-model override first and
  its base profile second.
- The direct override stores an `AiConfigModel.id`, **not** a provider-native
  model id.
- The same `ProfileResolver.resolveDetailed` result drives both wake execution
  and the AI-summary identity header, so the two can never disagree.

New agents record where their setup came from (`user`, category, or template).
A configured setup copied from the category follows it: every wake resolves
the category's current profile, else the Settings default
([agents that follow their category](../ai/profile-resolution.md#agents-that-follow-their-category)).
Category assignment with no default profile creates the same following setup
(`categoryFollowingSetup`), never a disabled one, and never takes the
template's profile: the agent runs on the Settings default until the category
names a profile. Agents an earlier build created switched off that way are
handed back to their category at startup
(`resumeTaskAgentsSwitchedOffForCategory`); only *Turn off AI* (`user`
origin) keeps an agent off.

Task-agent wakes pass the resolved profile's `thinkingModel?.geminiThinkingMode`
into `CloudInferenceWrapper`. Thinking level is profile-driven — there is no
Gemini-Flash-specific override or hard-coded budget in this feature.

# Freshness watermarks

`reportStaleAt` and `reportFreshAt` are **monotonic** watermarks that merge by
latest timestamp during sync conflict resolution. Stale and fresh persistence
share one serialized write chain per agent, so an older async state snapshot
cannot overwrite a later watermark.

A report is stale when the stale watermark is later than the fresh watermark. A
successful wake records **its start time** as `reportFreshAt`, so a task edit
that arrives during inference remains visibly stale and is not erased by the
older wake finishing later.

![Freshness watermarks](diagrams/task-agents-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Stale"]}
  [*] --> Fresh
  Fresh --> Stale: matching change while automation is off
  Stale --> Refreshing: user chooses Update now
  Refreshing --> Fresh: wake succeeds and no later change exists
  Refreshing --> Stale: matching change arrives after wake start
  Fresh --> Scheduled: matching change while automation is on
  Scheduled --> Refreshing: countdown expires or user wakes now
```

</details>

# The automation switch

`TaskAgentService.updateAutomaticUpdates()` owns every transition. Two guards run
inside the write transaction: the agent must exist, and **enabling is rejected
outright when `config.inferenceSetup.mode` is `disabled`** — there is nothing to
run inference with. Runtime effects apply only to an `active` agent.

![The automation switch](diagrams/task-agents-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["OnWaking"]}
    [*] --> Off
    Off --> Off: enable rejected<br/>(inference setup disabled)
    Off --> OnCaughtUp: enable + report fresh<br/>(no wake enqueued)
    Off --> OnWaking: enable + report stale or absent<br/>(one catch-up wake)
    OnWaking --> OnCaughtUp: wake completes<br/>(reportFreshAt advances)
    OnCaughtUp --> OnWaking: subscription match<br/>(scheduled wake)
    OnCaughtUp --> Off: disable
    OnWaking --> Off: disable<br/>(mark report stale, clear countdown)
```

</details>

Enabling schedules **one catch-up wake** rather than replaying accumulated
changes, and skips even that when the report is already current — so flipping the
switch right after a manual wake costs no tokens. An agent that has never
produced a report always wakes, otherwise its card would stay empty until the
next task edit. The wake is enqueued after the runtime is enabled and
subscriptions are restored, so it cannot race its own scheduling.

Disabling clears the countdown and queued automatic jobs. If that countdown
represented a pending report refresh, the report is marked stale **first**, so
removing the timer cannot leave the card claiming an older report is current.
Subscriptions keep observing and keep marking the report stale while automation
is off.

New task agents persist `automaticUpdatesEnabled` as `false`; a missing legacy
value also resolves to `false`.

# Wake flow

`TaskAgentWorkflow.execute()`:

1. Load agent state, resolve `activeTaskId`.
2. Load the latest report and prior observation messages.
3. Build task JSON through `AiInputRepository`.
4. Build linked-task context: one-liners only, within a budget
   (`LinkedTaskDirectory`), and the ids it lists.
5. Resolve the assigned template and active version.
6. Resolve the effective inference profile with `ProfileResolver`.
7. Fetch pending change sets for the task.
8. Build the system prompt and user message.
9. Create a conversation and persist the user message into the agent log.
10. Run the conversation with `TaskAgentStrategy`.
11. When a supported report route applies, scan the new report for known
    regressions and conditionally rewrite it.
12. Persist executor and editor token usage under their respective model ids.
13. Persist the final thought, report, observations, change set and updated state.
14. Optionally embed the persisted report.

## Prompt composition

Blocks are ordered **stable-first** so the header stays byte-identical across
wakes and a prompt prefix cache can restore it:

![Prompt composition](diagrams/task-agents-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Wake"]}
  Brief["Category knowledge brief (user-written)"] --> Wake["TaskAgentWorkflow wake"]
  Task["Current task"] --> Wake
  Project["Parent project (oneLiner + tldr)"] --> Wake
  Linked["Linked tasks (id, metadata, one-liner,<br/>at most 30 rows, 12,000 chars)"] --> Wake
  PRs["Linked pull requests (refreshed from GitHub per wake)"] --> Wake
  Wake -.->|only when a note refers to other work| Find["find_related_tasks<br/>(on-device search)"]
  Find -.-> Hits["Up to 5 tasks: id, title, status, one-liner"]
  Linked -.->|on demand| Tldr["get_task_tldr"]
  Hits -.->|on demand| Tldr
  Tldr -.-> Summary["The task agent's TL;DR"]
  Tldr -.->|still not enough| Report["get_task_report"]
  Report -.-> Full["The full latest report"]
```

</details>

The wake prompt is assembled from current task JSON, report existence,
prior observations, linked-task context, pending change sets, active
`AttentionRequestEntity` claims (loaded through
`getAttentionClaimsForTarget` so the prompt never scans the append-only source
table), the active running timer, and editable historical time entries.

These context details are load-bearing:

- **The category knowledge brief opens the stable prefix.** When the task's
  category carries a `knowledgeBrief`, the user message opens with a
  `## Category Knowledge` section holding it verbatim, read through the one
  seam every prompt injector shares (`AiInputRepository.buildCategoryKnowledge`).
  It opens the message, *ahead* of the task log: it is typed by a person and
  changes rarer than the append-only log, so it belongs in the cached header, at
  the price of voiding every task's prefix once per edit.
  The scaffold (`taskAgentScaffoldCategoryKnowledge`) tells the agent the brief
  is the user's own words, outranks inference about the domain, is applied
  silently and is never something to restate or propose changes to. Blank or
  absent means no section at all — see
  [categories](../categories.md#the-knowledge-brief).
- **The people a task is with sit in the volatile tail, after the linked
  tasks.** `TaskAgentContextBuilder.buildPeopleContext` reads the
  `RelationshipLink`s to the task (`JournalDb.relationshipLinkSources`), the
  people private-filtered as the task header shows them, and writes a
  `## People` line per person — name, the nickname where it differs, then
  the TL;DR (else the one-liner) of their relationship agent's current
  report, read by its deterministic id (`relationshipAgentIdFor`). Another
  agent's report, so it changes out-of-band like the linked-task one-liners
  and stays out of the cached prefix. Contact channels never enter it; a
  task with nobody gets no section, and a failed read drops only the section.
- **Linked pull requests are refreshed for the wake and sit in the
  volatile tail.** `TaskAgentWorkflow` asks `PullRequestContextService` for the
  task's pull requests, which refreshes each from GitHub (at most eight seconds
  each) and renders a `## Pull Requests` section after `## Linked Tasks` and
  `## People`
  — GitHub changes it out-of-band, so it never enters the cached prefix. A pull
  request whose refresh failed appears by name only, with no state, so the
  agent cannot derive a checklist suggestion from stale data; the section's
  own guidance tells it to propose completions from current pull requests
  through `update_checklist_items`, naming the pull request in the reason,
  and to keep a merge item for every open pull request, checked only once it
  is merged. The
  refresh runs inside the wake's agent-execution zone, so a changed snapshot it
  stores notifies the UI only and cannot wake the agent again. No section
  on a device without a GitHub token or without linked pull requests; a
  failure is logged and
  leaves it out. `refresh_pull_requests` reads again one the wake could not, and
  `get_unlinked_pull_requests` finds pull requests to link (see
  [Pull request tools](#pull-request-tools)). See
  [GitHub pull requests](../github.md).
- **Report existence is explicit on every wake.** A missing report requires an
  initial publication. With an existing report, the context asks for a new or
  corrected task fact before republishing: repeated status, different wording,
  and housekeeping alone are not material progress. Trigger ids identify what
  to inspect, not proof that the situation changed. The prior report's prose is
  deliberately omitted so stale conclusions cannot feed back as evidence.
  That omission also hides the report's baseline, so the executor computes
  which facts the report states wrongly itself and names them in a
  `## Material Change Since Last Report` section — see
  [wrong facts override restraint](#wrong-facts-override-restraint).
  No-change wakes skip optional label/language tidying while honoring explicit
  requests. Both scaffolds initialize a missing language when a report is
  required; they do not require that write on an otherwise unchanged wake.
  The raw report-tool description has the same first-report/material-change
  gate; it does not require publication on every wake. The scaffold, tool
  descriptions and context use `TaskAgentReportPolicy` for publication,
  language and decision-section wording. The executor uses the same policy
  to exclude label/language-only housekeeping from forced publication, and to
  force publication when a fact the last report states is no longer true.
- **Label lists and correction examples sit in the volatile tail**, after the
  task state. Both are rewritten rather than appended to: `## Available Labels`
  drops a label once it is assigned (`TaskLabelHandler.buildLabelContext`), and
  the category's correction examples are newest first and capped. In the head
  they voided the cached log after every label decision.
- **Requests to Mistral carry the agent id as `prompt_cache_key`**
  (`CloudInferenceWrapper.promptCacheKey`), the routing hint Mistral documents
  for requests that share a prefix. The id is a random UUID, so it carries no
  content; other providers are sent nothing.
- **Every wake logs a prompt fingerprint** (`promptFingerprint`, subdomain
  `cache`): truncated hashes of the tool list, the system prompt, the
  message head before the log and the log itself, plus the log's length and
  the active fold summary. The log grows between wakes, so a changed log hash
  at an unchanged length is a rewrite. When a wake's opening request misses the cache, the first field
  that differs from the previous wake names the block that changed; no prompt
  text is logged. The per-request token counts it is read against are the
  `consumption_events` rows (`wake_run_key`, `turn_index`,
  `cached_input_tokens`).
- **Every wake logs the route it ran on and how its conversation went**
  (subdomain `execute`, then `TaskAgentWorkflow`). `route:` names the model,
  provider type, profile and resolution source the profile resolved to — a
  setup that follows its category resolves afresh each wake, so this can move
  without the agent's config changing, and the earlier `templateModel=` is
  only the template's own. `Wake completed` carries
  `wakeConversationTrace` (`wake_conversation_trace.dart`): one bracket per
  assistant turn with the tool names it called, `[text]` for the reply that
  ends the wake, and whether a report was published, missing or not needed.
  A wake that did nothing reads `turns [text], report not needed`.
- **A reply without a tool call ends the wake**
  (`TaskAgentStrategy.getContinuationPrompt` is only asked after tool calls),
  and the prompt says so in `TaskAgentReportPolicy.publicationRule`. The
  observation rule's "most wakes record nothing" is worded as "never means
  doing nothing", because a model can read permission to skip notes as
  permission to skip the wake's tool calls and answer in prose on turn one.
- **Observations follow one contract** (`task_observation_contract.dart`):
  `taskObservationRule` is interpolated into both scaffolds, and the
  `record_observations` handler applies `applyTaskObservationContract` against
  the wake's recalled observations and its own earlier calls. A routine or
  notable note over 280 characters, a repeat (after normalising case, spacing
  and punctuation) and a fourth non-critical note in one call are skipped, and
  the reply names each; critical notes are only ever skipped as repeats, since
  they feed template evolution. In compacted mode `## Prior Critical
  Observations` lists only the critical notes no longer in the log's visible
  tail, so a note in the tail is not repeated there; a fold summary may still
  restate one, and the legacy fallback still shows them in both
  `## Prior Critical Observations` and `## Agent Journal`.
- **Parent project context** carries only the project agent's latest `oneLiner`
  and `tldr` — the full report body is omitted to keep wake prefill small.
- **Linked-task context carries one-liners only, within a budget.** Each
  `## Linked Tasks` row holds the linked task's metadata, its `relations` and
  its agent's `oneLiner` (`latestTaskAgentReportOneLiner`); the TL;DR and the
  report body stay out, and the agent reads them on demand (see
  [Linked and related tasks are read on demand](#linked-and-related-tasks-are-read-on-demand)).
  `latestSummary` payloads are stripped before submission.
- **The running timer is scoped.** If the timer's source task matches the wake's
  task, the agent gets full details (entryId, started, tracked range, elapsed
  minutes, entry text) and is steered toward `update_time_entry` with that
  `entryId` and a `summary` alone, instead of a parallel `create_time_entry`. If
  the timer belongs to a *different* task, only the tracked range is exposed —
  no id, no other-task identity, no entry text — so the agent can avoid
  proposing overlapping intervals without learning about another task. The
  "Editable Time Entries" section lists the completed entries; the running
  timer appears only in its own section, but its id is editable all the same.
  `TimeService` only says which entry is running and for which task; the
  entry's text and start are read from the database, so a text confirmed on
  another device reaches the next wake (see
  [the stored entry](#time-entry-text-proposals-follow-the-entry-not-the-timer)).

Reports may include Markdown links to known task ids as `[Title](/tasks/<taskId>)`
when the context exposed the id. The trailing Links block stays reserved for
external URLs; internal task links belong inline.

# Evidence-first inference

Evidence-first is the **permanent execution contract** for every task-agent wake
— no config lookup, no second legacy prompt path. The resolved inference profile
still selects the executor model.

![Evidence-first inference](diagrams/task-agents-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Workflow"]}
  Provider["agentWorkflowProvider"] --> Workflow["TaskAgentWorkflow"]
  Profile["Inference profile: Qwen or Mistral"] --> Workflow
  Workflow --> Prompt["Active directive + evidence protocol"]
  Workflow --> Tools["Evidence-aware update_report description"]
  Workflow --> Sampling{"Exact evaluated Qwen or Mistral?"}
  Sampling -->|yes| Zero["Temperature 0.0"]
  Sampling -->|no| Default["Temperature 0.3"]
  Custom["Custom report directive"] -->|preserved| Prompt
  Prompt --> Executor["Primary conversation"]
  Tools --> Executor
  Zero --> Executor
  Default --> Executor
  Executor --> Route{"Executor route"}
  Route -->|other model| Persist["Persist executor report"]
  Route -->|Mistral| Facts["ID-free current anchors + successful mutations"]
  Route -->|Qwen direct| DirectValidate{"Known regressions found?"}
  DirectValidate -->|no| Persist
  DirectValidate -->|yes| Facts
  Custom --> Editor
  Facts --> Editor["Directive-aware forced Qwen update_report"]
  Editor --> Validate{"Known regressions found?"}
  Validate -->|no| PersistEdited["Persist edited report"]
  Validate -->|yes, max 2 repairs| Persist
```

</details>

Common changes across the path:

- `TaskAgentPromptBuilder` replaces **only** the seeded/default report directive
  with the evaluated compact directive and appends the evidence-synthesis
  protocol. An explicitly customized template directive remains authoritative.
  Because that substitution means the stored text is never what the agent
  received, `EvolutionContextBuilder` shows a task agent's evolution session the
  **effective** directive via `TaskAgentPromptBuilder.effectiveReportDirective`.
  `propose_directives` takes a complete rewrite rather than a delta, so a
  session shown the seeded text would rewrite a contract that was never in
  effect and have it adopted wholesale.
- **Whether a directive is Lotti's own is decided by provenance, not by text.**
  `AgentAuthors.isSystemAuthored(version.authoredBy)` — exactly `system` —
  settles both checks before any comparison; the exact-match against the seeded
  constant is only the fallback for versions whose author cannot settle it.
  Comparing text alone misclassified every install seeded before a constant was
  last edited as *customised*, which disabled the model-tuned report contract for
  it and left the superseded "call `update_report` every wake" text in force.
  `system:config_change` deliberately does **not** count as system authorship —
  it marks a version that copied directives forward, so on an evolved template it
  sits on evolved text — and that copy-forward now preserves the original author.
- The **general** directive follows the same rule via
  `effectiveGeneralDirective`: the seeded `taskAgentGeneralDirective` resolves to
  empty because the scaffold's constitution already asserts user sovereignty,
  tool discipline, the no-op rules, checklist sovereignty, priority/due-date
  sovereignty and input handling. Only an evolved or hand-written directive is
  rendered, and it is appended after the constitution — it adds, never replaces
  (ADR 0052). Both scaffolds behave identically here; the compact one already
  did.
- **Precedence is stated in the prompt, and the template's instruction wins.**
  `TaskAgentPromptBuilder.templateDirectivePrecedence` precedes a template's own
  directive: the scaffold is *default behaviour* for cases no instruction covers,
  and a directive that changes a default is the feature, not a conflict. Only
  two things stand regardless, because they are not preferences — no fabrication,
  and the agent never undoes the user's own actions on its own judgement (a
  directive may lift that only by saying when to act on the user's behalf). An
  override is expected to **declare** what it replaces and why; an undeclared
  contradiction is still followed but recorded as an observation, which is what
  carries it into the next evolution session. A *customised* report directive
  additionally gets `reportDirectivePrecedence`, scoping it to the report's shape
  and voice rather than to whether a report is published at all. Neither
  statement appears for a stock template, so the shipped prompt is unchanged
  (ADR 0052).
- The compact contract treats a concrete, committed multi-step plan as checklist
  intent even without the words "create a checklist"; it does **not** treat
  speculation or a description of current state as authority.
- Owners and dates inside an action stay **in that checklist item** — they do not
  authorize owner or task-due-date field mutations without an explicit request.
- The common evidence protocol distinguishes a goal from its concrete steps:
  each distinct action appears once, without an extra umbrella-goal item.
  The batch tool resolves references such as "implement it" into that goal's
  concrete action before separating distinct review and delivery steps.
- `TaskAgentContextBuilder` adds evidence requirements to `update_report` and
  explicit authority boundaries to checklist, due-date and status mutation
  descriptions. Report-tool guidance treats tool receipts as private execution
  evidence: creating or confirming checklist/metadata proposals is omitted from
  report fields. Proposal confirmation is not a task blocker or next action
  unless reviewing that proposal is itself the user's task.
  Current dates and estimates remain report facts under custom layouts. The
  report tool asks the model to evaluate conditional sections explicitly:
  retain a requested evidence heading when a URL exists; omit decision sections
  unless the user has an unresolved choice they can make now. External approvals
  and decisions dependent on future results belong with pending work.
  Custom-directive guidance requires evidence of a specific missing input only
  the user can provide now before drafting an optional decision section. It
  selects the required and evidence-triggered headings before drafting prose;
  information elsewhere does not replace a requested conditional section.
  A shared section rule follows the custom directive and also appears in the
  report tool and its content field. It explains that conditional additions
  extend a base heading list, even when the base list says "exactly"; a URL
  activating a requested source section requires that additional heading.
  The model builds the heading outline before drafting and checks the final
  content against it before publishing. Checklist updates require copying the
  existing item's exact ID from current context, never deriving it from a title;
  an item that cannot be found must not receive an update.
  Custom instructions remain verbatim, after the general evidence protocol,
  between the precedence statement and this final structure check. Built-in
  report instructions retain their existing position.
  Optional headings
  do not justify inventing acceptance criteria or requesting confirmation of
  criteria the user has already stated.
  Praise alone belongs in observations and does not establish completion,
  approval, or a material report change. Current-state reports retain current
  metadata values; retired estimates and superseded dates stay in observations.
- Planner attention requires a specific scheduling request or evidence of a
  near-term need for planner time. Metadata edits and the mere presence of a
  deadline, estimate, or priority do not establish that need.
  The tool contrasts a metadata-only request with an explicit reservation
  request to make that boundary concrete. Investigation and checklist follow-up
  alone stay on the task without timing urgency or a reservation request; the
  model must not invent a deadline or time window to justify planner attention.
- A first report, a report omitted after a successful material mutation, or
  one omitted while a fact the last report states is no longer true (status,
  due date, estimate) gets a forced report call. An existing report with only label/language housekeeping
  is preserved, as is a true no-op. The same gate controls retry, report-editor
  audit and missing-report diagnostics.

**Scaffold routing matches exact model IDs.** Compact scaffolds,
model-specific directives and temperature `0.0` apply to the exact evaluated
ids `qwen3.5-122b-a10b`, `mistral-small-4-119b-instruct`,
`deepseek-v4.1-flash`, and `glm-5.3-flash`. The Flash profiles share Qwen's
stricter report grounding: task status and checkmarks do not establish an
outcome, and absent metadata and excluded scope stay out of the report.
Custom report directives remain verbatim. Other model IDs keep the common
scaffold and `0.3` until evaluated explicitly. This profile selection does not
override reasoning effort.

## One turn for the changes

A wake's changes rarely depend on each other: a title, a language, the running
timer's text and a checklist are all decided from the context the wake starts
with. The strategy stores what a turn proposed once the whole turn is handled
(`flushChangeSet`, see [Proposals and confirmation](#proposals-and-confirmation)),
so calls made together reach the task card together. Split over turns they
arrive seconds apart, and each extra turn is another request carrying the whole
context. A day of real wakes showed the split in about half the wakes that made
more than one kind of change: the short metadata calls first, the checklist or
`record_observations` a turn later.

`TaskAgentPromptBuilder.oneTurnRule` tells the model to send every change of a
wake as parallel tool calls in one assistant turn, `record_observations`
included. It sits in step 2 of the full scaffold's job list, the step that
sends the model to its tools; the same instruction used to be one clause of the
`Confidence` rule further down. Two things stay out of that turn: `update_report`
follows alone as the final step, and a call that needs an earlier call's result
waits for it.

The compact scaffold does not carry the rule and is unchanged. Its models
rarely split, and with the rule in their Wake Protocol Qwen 3.5 and Mistral
Small 4 sent `update_report` in the same turn as the changes — 13 and 20 of 38
cases, from 4 and 2 — which the scaffold's own Tool Discipline line forbids.

Measured on Melious with `deepseek-v4.1-flash-1214` (full scaffold, temperature
0.3, the task-conversation suite, 2026-12-19): cases making two or more kinds of
change split them over turns in 19 of 92 before and 16 of 144 after, with the
pass rate unchanged (178 of 190, then 266 of 285). Turns per case moved from
1.85 to 1.83, inside the run-to-run spread, so the eval shows the suggestions
arriving together more often but no saving in requests worth claiming. The
suite's contexts are far smaller than a real wake's, where the split was more
common. The eval's `turns` trace is how to read this per case
([model evaluation](../ai/model-evaluation.md)).

## Wrong facts override restraint

The context leans against republishing: different wording, another wake or
housekeeping is no reason for a new report. That restraint stops at a wrong
fact. Because the report's prose is withheld, the model cannot see that the
report it would leave standing says "due today" three days later, or still
calls a closed task IN PROGRESS. `TaskAgentReportPolicy.factDriftsSinceReport`
compares what the report was written against with the task now and returns one
`ReportFactDrift` per fact that no longer holds:

| Fact | Baseline | Wrong when |
|------|----------|------------|
| Status | the status in effect at the report's `createdAt`, from the task's timestamped `statusHistory` | it differs from the current status |
| Due date | the snapshot's `due`, or for a report older than the snapshot the current due date | the date changed, or — for an open task — its relation to the day moved: later → tomorrow → today → overdue |
| Estimate | the snapshot's `estimateMinutes`; none without a snapshot, since estimates keep no history | it differs from the current estimate |

The snapshot is `TaskAgentReportPolicy.taskFactsSnapshot`, written by
`WakeOutputWriter` into every new report's `provenance` under `taskFacts`, as
the task stood when the wake started. A non-empty result does two things: the
context lists each fact as it was and as it is now, and `requiresReport` turns
true (`reportFactsDrifted`), so a model that still answers "no material change"
gets the forced `update_report` retry. Nothing reads the report's prose; a
relative phrase within one relation ("due in five days" two days on) is not
caught.

Nothing else wakes the agent when only the date moves, so a wake whose agent
has automatic updates on arms the next relation change as the device-local
`scheduledWakeAt` (`TaskAgentReportPolicy.nextDueBoundary`, local midnight).
Switching automatic updates on arms it too (`armTaskDueDateWake`), since a
report written with automation off armed nothing and a fresh report owes no
catch-up wake.
`ScheduledWakeManager` fires it as an automation wake and clears it as it fires,
so a wake that fails or is refused — automation turned off since — does not
repeat; the wake's own commit arms the next boundary, or none. An open task
with a due date costs at most three such wakes, and an overdue, closed or
undated task none.

![Wrong facts override restraint](diagrams/task-agents-8.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Overdue"]}
  [*] --> Later: due in 2+ days
  [*] --> Tomorrow
  [*] --> Today
  [*] --> Overdue
  Later --> Tomorrow: midnight before the due day
  Tomorrow --> Today: midnight of the due day
  Today --> Overdue: midnight after the due day
  Overdue --> [*]: no boundary left to arm
```

</details>

Every arrow is a scheduled wake and a forced report. A new due date re-enters
the diagram on the next wake's commit; closing the task leaves it.

## Publication filter

Every task report passes `TaskAgentReportPolicy.withoutPublicationNoise` on its
way to persistence, after any editor pass and for every executor. It removes
only text that says nothing:

- a sentence, coordinate clause, trailing clause or bullet that merely reports
  absent metadata ("No estimate or due date is set");
- a Markdown section whose body is only "none" or is empty;
- a links section (`Links`, `Verweise`, `Liens`, `Enlaces`, … — one name per
  shipped language) whose body holds no link, whatever it says instead. The
  "none" check above only knows English, so "Keine Links gefunden" would
  otherwise publish an empty Links section on a German task.

Headings follow the task language like the prose does:
`TaskAgentReportPolicy.languageRule`, rendered in both scaffolds, tells the
model to translate the section headings a directive names, and
`conditionalSectionRule` asks for each required heading "translated into the
task language" rather than in the directive's English spelling. No widget
writes a report heading; they are all model-written Markdown, so this is where
a German task's report becomes German.

A sentence that carries anything else is kept whole, including a subordinate
clause that cannot stand alone ("No deadline is set yet, though the March
cutoff will drive the timing"), and a draft filtered down to nothing is
published unchanged: an empty report would skip the publication a required wake
owes and leave the previous report looking fresh.

The report contract already forbids absent-metadata notes and empty sections,
yet every efficient model still wrote them; on 2026-09-15..18 that single
sentence failed 7 of the 12 failed `task-workflow` gym samples across all three
models. Prompt wording did not move it, so the filter cleans the published text
instead of rejecting the report.

## The report is written as sections

`update_report` takes `oneLiner`, `tldr` and `sections` (ADR 0166). A section
has a `kind` — `points`, `checklist` or `text` — an optional `title`, and
either `items` (`{text, done}`) or `text`; row and paragraph text is inline
Markdown. Both built-in directives describe the report in sections, and a
heading a custom directive names becomes a section title.

Both directives open the report with an untitled `text` section on where the
task stands — its decision, outcome, deadline and purpose, estimate or risk —
and call `checklist` *the report's* pending actions, never the task's
checklist. Without that, the live matrix (18 production scenarios,
2026-11-23) found Mistral Large 4 and GLM 5.3 Flash shortening reports by
about a third (median 529 → 351 and 563 → 372 characters) and writing some as
a bare action list (3 and 2 of 16). With it, both write a situation paragraph
followed by the checklist (median 452 and 479). A missing section `kind` is
read from the section's shape, and the forced-report retry asks for
`sections` too.

![The report is written as sections](diagrams/task-agents-9.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Draft"]}
  Tool["update_report(sections)"] --> Parse["parseAgentReportSections"]
  Raw["update_report(content) — schema ignored"] --> Draft
  Parse --> Draft["TaskAgentReportDraft: sections + Markdown content"]
  Draft --> Editor{"Report editor route?"}
  Editor -->|edited| Draft
  Editor -->|as written| Clean["withoutPublicationNoiseSections"]
  Clean --> Writer["WakeOutputWriter: sanitize, content = rendered sections"]
  Writer --> Entity["AgentReportEntity(content, sections)"]
```

</details>

- `TaskAgentStrategy` keeps the parsed sections; `content` becomes their
  Markdown (`renderAgentReportSectionsMarkdown`). A call carrying only a
  `content` string still yields a Markdown report with no sections, and the
  last call of a wake wins either way.
- The report editor reads the draft as Markdown and answers with sections, so
  its regression checks keep reading `content`.
- `TaskAgentReportPolicy.withoutPublicationNoiseSections` applies the Markdown
  noise filters section by section; the stored text is then rendered from the
  cleaned, sanitized sections, so the card and every text reader agree.
- Every other reader — internals, embeddings, read-aloud, the companion's
  report tools — reads `content`, unchanged in form.

## The isolated report editor

For the exact Melious `mistral-small-4-119b-instruct` executor:

- Mistral remains the only model allowed to inspect task context and call
  mutation tools.
- `TaskAgentStrategy` records **only** mutations that applied successfully or
  were successfully queued. Failed, denied, duplicate and redundant calls never
  become report facts.
- A fresh, report-only Qwen conversation receives the active report directive,
  the Mistral draft, and **ID-free** material facts. Mutations override current
  anchors because they describe the post-wake state.
- Qwen is forced to call only `update_report`; it never receives journal ids, the
  full task prompt, or mutation tools.
- Evolved and manually customized report directives remain authoritative for
  voice, structure, emphasis and presentation; grounding, privacy and
  successful-mutation constraints still take precedence.
- Candidates are checked for lost dates or estimates, active-risk loss, locale
  register, fake link sections, process narration, unsupported priority claims,
  and causal claims inferred from a user checkmark.
- Direct Qwen uses a **separate, narrower** detector derived from captured
  regressions. It is not a semantic validator, quality score, or parser for
  arbitrary evolved directives; standalone words such as `Goal`, `Checklist` and
  `No blockers` do not trigger it.
- **Direct Qwen does not rate its own work.** A local rule match triggers an
  isolated rewrite with specific correction codes, written to the `reportEditor`
  domain log without report text or task data.
- Up to two repair attempts receive the sanitized rejected candidate and the
  exact failed checks; a candidate leaking deferred scope is withheld entirely.
  After three invalid attempts, or any editor failure, the executor's original
  draft remains the report.
- `TaskAgentReportEditor.routeFor` is the one place these routes are chosen.
  Every other executor, including DeepSeek and GLM, publishes its report as
  written: the editor is never used to rewrite a stronger model's report.
- Executor and editor usage persist separately, so model-level cost accounting
  stays accurate.
- Report provenance records the editor as `finalizer` with its outcome. Only an
  accepted revision makes the editor the `finalContentAuthor`, so the model
  identity row credits the model that wrote the published text.

# Tool policy

The tool list a wake advertises is **not a constant**. Two complementary
mechanisms narrow it behind the `narrowToolSurface` flag (off by default,
additive): a per-wake **fact gate** that drops tools the wake cannot legitimately
use, and a **staged exposure** that withholds `update_report` from the opening
turn. With the flag off, `TaskAgentWakeFacts.permissive` and a single fixed tool
list reproduce today's behaviour exactly, so both can be evaluated side by side
before either becomes default (ADR 0051).

## Agenda-gated exposure (ADR 0051)

`visibleTaskAgentToolNames(TaskAgentWakeFacts)` drops a tool when the fact that
makes it usable is absent. `_resolveWakeFacts` computes each fact from state the
wake already loads — no extra inference turn, inverting the rejected "ask the
model what it intends" design whose arithmetic doubled input to save a fraction
of the payload.

| Tool | Withheld when |
|-----|---------------|
| `update_checklist_items` | the task has no checklist items |
| `update_time_entry` | the task has no time entry linked — its own running timer counts; a timer on another task does not (it reaches the prompt only as an opaque range, so there is no id to update — offering the tool would invite a hallucinated one) |
| `assign_task_labels` | no label definitions exist for the category |
| `retract_suggestions` | the proposal ledger holds no open proposals |
| `resolve_attention_request` | this agent holds no active attention claim on the task |
| `get_category_projects`, `set_task_project` | the task's category has no projects, or the workflow has no `ProjectRepository` |
| `get_unlinked_pull_requests`, `link_pull_request` | the task's category names no GitHub repository, this device holds no token, or the workflow has no `PullRequestLinkSource` (`canListFor`, local reads only) |
| `read_document`, `write_document_version`, `propose_document` | the workflow has no `TaskDocumentSource` — the documents feature is not wired (`hasDocumentSource`) |
| `read_document`, `write_document_version` | the task holds no document (`hasDocuments`): there is nothing to read or revise, and a first one is proposed with `propose_document` |
| `refresh_pull_requests` | the task links no pull request, or the workflow has no `PullRequestContextSource`. A merged one keeps it offered: the wake's own refresh may have timed out and shown it as not refreshed, then stored it as merged in the background before the facts were read |
| `find_related_tasks` | search by meaning cannot run on this device (`hasRelatedTaskSearch`) |
| `search_memory` | no summary checkpoint has folded any of the agent's log (`hasFoldedHistory`): the whole log is in the prompt, so a recall could only return what the agent is reading |
| `get_task_tldr`, `get_task_report` | search by meaning cannot run *and* the wake's Linked Tasks section lists no task (`hasLinkedTasks`) — there is then no task they may read |

The table is applied only under `narrowToolSurface`, which the shipped wake
leaves off — except the pull request, related-task and `search_memory` rows.
Those are not
payload trimming but whether the tools exist for the task at all, so they are
decided on every wake, from local reads only: a task in a category without a
GitHub repository is never offered `get_unlinked_pull_requests` or
`link_pull_request`, and a wake with neither a search nor a linked task is
never offered the drill-down.

Tools with no precondition — `set_task_title`, `update_task_estimate`,
`update_task_due_date`, `update_task_priority`, `set_task_status`,
`set_task_language`, `add_multiple_checklist_items`, `create_follow_up_task`,
`link_task`, `create_task_project`, `record_observations`, `request_attention`,
`flag_unmet_request`, `migrate_checklist_items` — are always offered. `create_task_project` is
deliberately not under the projects row: a category with no projects is where a
project the user names is most likely missing. `migrate_checklist_items` is
only meaningful after `create_follow_up_task`, but that happens mid-wake and
the tool list is fixed for the turn, so it cannot be gated on it.

Every fact defaults to **permissive**: a caller that has not been taught to
compute one gets the tool, so adding a gate can never silently remove a
capability from a wake that was not updated. A gate has to be asked for.

`hasNewerContentThanReport` is deliberately left permissive in `_resolveWakeFacts`.
A note that arrives saying nothing new is still newer than the report, and
whether its content matters is a judgement the timestamps cannot make, so gating
`update_report` on it would withhold the tool from wakes that genuinely need it.
`update_report` is narrowed by the **staged exposure** below instead — a
structural fix that does not require the app to judge materiality.

## Staged exposure

`TaskAgentStagedToolExposure` withholds `update_report` from the **opening
turn** only, so the wake does the work before it reports on it. The shipped
directive is evidence-first — establish what changed, then report it — and a
model that can publish on turn one can satisfy the wake protocol before looking
at anything; weaker models do exactly that. From the second turn onward the
full list is advertised, so nothing is permanently unreachable and a wake can
always finish its report. `record_observations` is deliberately *not* withheld:
observations are the agent's private notes for later wakes, and a model that
wants to note something on its first turn should be able to.

A wake with genuinely nothing to do is unaffected: finishing with a plain-text
note and no tool call is available on the first turn and is still the correct
ending. The one case that pays a turn is a report-only wake, where nothing needs
changing but the report does — that model must wait for turn two to publish.
Whether that trade is worth it is a measurement, not an assumption, which is
why both mechanisms sit behind `narrowToolSurface` rather than shipping on by
default.

## Locally short-circuited tools

Twelve tools are short-circuited **locally** in `TaskAgentStrategy` and never
reach `AgentToolExecutor`: `update_report`, `record_observations`,
`flag_unmet_request`, `find_related_tasks`, `search_memory`, `get_task_tldr`,
`get_task_report`, `get_category_projects`, `get_unlinked_pull_requests`,
`refresh_pull_requests`, `read_document`, `retract_suggestions`.

`search_memory` is the agent's recall over its own log (ADR 0173): the
captured entries, its observations and the resolved proposal verdicts,
folded ones included, by keyword, by period or by id. A fold replaces the
oldest part of the log with a summary and those entries are not read again
([memory and compaction](memory-and-compaction.md)); this is how the agent
reads one when the summary states it too briefly to act on.

Three run immediately but route through `AgentToolExecutor` → `TaskToolDispatcher`:

- `write_document_version` — writes a version of one of the task's documents,
  after the strategy's own checks ([Task documents](#task-documents)). It is
  the one immediate tool that changes what the user reads, which is why it is
  a named pre-approved change (ADR 0167, decision 3).
- `request_attention` — writes an evidence-backed `AttentionRequestEntity` into
  the synced agent log. Intentionally immediate because it is an auditable claim
  for the day planner, not a user-visible mutation.
- `resolve_attention_request` — writes an `AttentionClaimDispositionEntity` for
  one of this agent's own active planner requests.

**Deferred (user-gated) task tools:** `set_task_title`,
`update_task_estimate`, `update_task_due_date`, `update_task_priority`,
`set_task_status`, `set_task_language`, `add_multiple_checklist_items`,
`update_checklist_items`, `assign_task_labels`, `create_follow_up_task`,
`link_task`, `set_task_project`, `create_task_project`, `link_pull_request`,
`migrate_checklist_items`, `create_time_entry`, `update_time_entry`,
`propose_document`.

`set_task_status` may propose DONE — the user saying the task is done or closed
is their decision, so the agent proposes it instead of flagging an unmet
request — and the proposal row leads with a large check in bold accent text,
since closing is the one terminal suggestion. It still applies only on the
user's confirm. REJECTED stays user-only (`TaskStatusHandler.userOnlyStatuses`).

It also proposes IN PROGRESS for an OPEN task that time is tracked on, the one
status it may propose without the user asking. `TaskAgentContextBuilder` adds a
`## Status` section after the time-entry sections for a task that is OPEN and
whose status history holds nothing but OPEN. A task the user moved back to OPEN
keeps that status, so it gets no section at all. The section carries one of two
notices:

- `taskTimeTrackedWhileOpenNotice` when a timer runs for the task or its linked
  entries count towards its time spent
  (`TaskProgressRepository.sumTimeSpentFromEntities`, the task header's own sum);
- `taskOpenWithoutTrackedTimeNotice` otherwise. A task dictated with its time
  recording stays OPEN until that entry is confirmed, and a wake after the
  confirm (one runs unless automatic updates are off or the cadence is "only
  after recordings") would come too late.

A failed read leaves the section out. `TaskAgentPromptBuilder.inProgressCueRule`,
in the full scaffold and as the compact scaffold's one exception to its
explicit-request-only status rule, tells the agent to propose IN PROGRESS when
the section says time is tracked, or when it says none is and the agent proposes
`create_time_entry` in the same wake. It holds off when the task log says the
work is blocked, waiting or on hold. Without the section, tracked time is no
reason to change the status. Like every `set_task_status` proposal, this one
shows in the card's *Status changes* band and never in Confirm all (see
[UI surfaces](ui-surfaces.md)).

The one-call-per-wake rule stops a small model burning its turns on one tool.
`AgentToolRegistry.repeatableDeferredTools` is its carve-out, and the strategy
and its "consider using" hint both read that one set: the batch tools,
`create_follow_up_task`, `link_task`, `update_time_entry` — each of whose
calls names one entry, so the running timer's text and a completed entry's
correction are two calls — and `propose_document`, since a request for
several documents is one proposal each.

`create_time_entry` is a batch tool. The model sends every session of one
dictation as `{"entries": [...]}` in a single call, and the builder explodes the
array into one `create_time_entry` item per session, each carrying that
session's flat `startTime` / `endTime` / `summary` — so every dictated block
is its own confirmable suggestion, and persisted items, the dispatcher and
`TimeEntryHandler` keep the single-session form they always had. Creating
takes no id: the entries land on the wake's task, and only `update_time_entry`
takes an `entryId`. Before this, the tool took one session and was single-use,
so a dictation naming four blocks needed four wakes and a user asking for "the
next one" each time. A model still sending the old flat form is wrapped into a
one-element batch (`wrapFlatCreateTimeEntryCall`). At queue time the builder
rejects only what no apply could survive — a missing `startTime`, and a second
running timer in one wake, since `TimeEntryHandler` refuses to start a timer
while one runs; every other time rule stays with the apply-time handler.

## Saying a request was not met

A wake can complete while the user's request does not. Before
`create_time_entry` took a batch, five dictated time blocks needed ten-plus
wakes, each one completing normally; the only trace was in the agent's private
observations. The app cannot tell that case from a good wake — nothing failed —
so the agent says it (ADR 0159): `flag_unmet_request {reason, details}`,
always offered, immediate, and short-circuited in the strategy like
`record_observations`.

- `reason` is one sentence to the user, in the task's language, kept by the
  strategy (`extractUnmetRequestReason`; the last call of a wake wins).
- `details` is filed as an observation, `critical` and `grievance`, prefixed
  `Unmet request:` — what the card's *See observations* opens on, and what
  template evolution reads with the other grievances.
- A call missing either is answered with an error and raises nothing.

`WakeOutputWriter` writes the flag in the same state transform as `lastWakeAt`,
stamping `unmetRequestAt` with the **commit** time, not the wake's start, and
past both watermarks (`decisionStampAfter`, ADR 0111): the flag is compared
against `unmetRequestClearedAt`, and a clear the user made while the wake ran —
here, or on a device whose clock runs ahead — must not hide the flag that wake
raises. *Clear* is likewise stamped past the flag it acknowledges. A wake that fails
after the call commits nothing, so it raises nothing.

![Saying a request was not met](diagrams/task-agents-10.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Standing"]}
  [*] --> NeverFlagged
  NeverFlagged --> Standing: wake commits flag_unmet_request
  Standing --> Standing: a later wake flags again (newer stamp and reason)
  Standing --> Cleared: user taps Clear (unmetRequestClearedAt)
  Cleared --> Standing: a later wake flags again
```

</details>

A completed wake never moves `Standing` to `Cleared` — completed wakes are what
hid the problem. Once the agent has ever flagged, the wake payload carries a
`## Unmet Request` section in the volatile tail: in `Standing` it tells the
agent not to flag the same request again; in `Cleared` it says when the user
cleared it and to flag again only for a new ask. The prompt names the tool in
both scaffolds and tells the model when it is *not* for: work merely waiting on
someone, or a proposal awaiting the user's confirmation.

## Typed-relationship tools (ADR 0042)

`link_task {relation, targetTaskId}` records one typed edge between the wake's
task and an existing task; `create_follow_up_task` accepts the same optional
`relation` so a spoken "this task is blocked by a new task X" creates X and
the canonical `blocks` edge in one confirmable proposal. The `relation` values
are the eleven `DirectedRelation.wireName` values exposed by
`relationshipDirectedOptions` (`lib/classes/directed_relation.dart`),
read with the current task as subject. Inverse phrases swap `fromId`/`toId`
before persisting, so the stored direction always matches the picker's (see
[typed relationships](../tasks/relationships.md)).

Both are deferred and multi-use per wake (they join the batch tools in the
single-use carve-out). `link_task` proposals are validated **fail-closed at
queue time** in the strategy: an unparseable relation, a self-link, or a
`targetTaskId` that does not resolve to a live task is rejected with
model-facing feedback, and a relationship the pair already holds (canonical
`fromId|toId|type` triple) is suppressed rather than queued. On apply,
`TaskLinkHandler` re-validates, treats an already-existing edge as a no-op
success, and surfaces the `blocks` cycle-guard refusal from
`PersistenceLogic.createLink` as an explicit error.

The wake's `## Linked Tasks` rows carry a `relations` array — the directed
phrases from the current task's perspective, produced by one
`linksForEntryIdsBidirectional` query — so the model reads existing
relationships in exactly the vocabulary it would use to propose new ones, and
the prompt forbids re-proposing a listed relation.

There are no other immediate task-mutating tools. Immediate non-local writes go
through `AgentToolExecutor`, which enforces the agent's allowed category set,
captures post-write vector clocks when a journal entity changes, and persists
audit messages for tool actions and results. A confirmed proposal does not: the
confirmation service hands it straight to `TaskToolDispatcher.dispatchApproved`,
so there is no category re-check or audit message at apply time. The change-set
decision is its record.

## Project assignment tools

A task belongs to at most one project, and only to one of its own category.
Two tools let the agent choose it, and a third creates the one the user names
when the category does not have it yet.

**The wake lists the candidates when a task has none.** The task details
never name the task's project, and `Parent Project Context` is absent both for
a task in no project and for one whose project has no report yet — so on its
own the model could not tell an unassigned task from an assigned one, and it
reached for `get_category_projects` only when the task's notes named a project.
Now `TaskAgentExecute` reads once per wake whether the task's category has
projects (the same answer the tool gate uses) and, if so, whether the task has
a live project link (`getLinkedProjectForTask`, past the private gate, so a task
filed under a hidden project is not unassigned). For a task in none, the
volatile tail carries a `## Project` section: `taskNeedsProjectNotice`, then the
`get_category_projects` JSON itself (`loadTaskProjectOptions` →
`renderTaskProjectOptions`: same category and privacy, each project's report
one-liner and TLDR), between the parent-project slot and the linked tasks, after
the cached log prefix. A failing read leaves the section out and the wake runs.
`TaskAgentPromptBuilder.projectCueRule` — in both the full and the compact
scaffold, since the section reaches every model — tells the agent to judge from
the task's own title, notes and checklist whether one listed project covers its
work, propose it by id with `set_task_project`, and propose nothing when none
clearly fits. A declined proposal stays declined under the Open Proposal Guard.

The candidates are inline, as `## Available Labels` are, because a bare
"this task has no project" was not enough: in the live penguin wake eval
(`projectFit`), glm-5.3 received that sentence and never called
`get_category_projects`; with the list in the payload it proposed the right
project. `projectRestraint` checks the other side — only unrelated projects, so
proposing any is the failure. Measured 2026-11-01 on Melious, three samples
each: with the section, glm-5.3, Kimi K3 and Qwen 3.6 27B (compact scaffold)
proposed the right project 9/9 and no project 9/9 under restraint; with the
section off, glm-5.3 proposed none 3/3.

- `get_category_projects {}` is **read-only**, answered in the strategy from
  `loadTaskProjectOptions`: every project of the task's category, sorted by
  title, as JSON with its id, title, status, the `oneLiner` and `tldr` of its
  project agent's latest report, and `isCurrentProject`. Only projects whose
  private flag matches the task's are listed, since `linkTaskToProject` refuses
  any other link. It reads the local database only, through
  `ProjectRepository`'s privacy filter, so a project hidden from the user is
  hidden from the agent too.
- `set_task_project {projectId}` is **deferred** and single-use per wake. It is
  validated fail-closed at queue time against the same list: a `projectId` that
  is neither an id nor the unique title of one of the category's projects is
  rejected, and the task's current project is suppressed rather than queued. A
  title is resolved to its id, and the queued args carry `projectId` and
  `projectTitle`, so the review row names the project in the reader's language.
  The item's `targetBase` records the project the task belonged to then
  (`{projectId: <id or null>}`).
  If the list cannot be read, the proposal is kept by id, as `link_task` keeps
  one whose title lookup failed.
- `create_task_project {title}` is **deferred** and single-use per wake, for a
  project the user explicitly names that the category does not have
  (`TaskAgentPromptBuilder.createProjectCueRule`, in both scaffolds). It and
  `set_task_project` exclude each other within a wake: a task belongs to one
  project. At queue time the title is normalized (`normalizeProjectTitle`:
  trimmed, inner whitespace collapsed, the user's spelling kept); a task with no
  category is rejected, and a title already in the list — compared by
  `projectTitleKey`, without case or whitespace differences — is not queued:
  the model is pointed at `set_task_project` with its id, or told the task is
  already in it. The item's `targetBase` records the task's project as for
  `set_task_project`. `matchTaskProjectOption` compares titles by the same key.

On confirming `create_task_project`, `TaskProjectCreateHandler` creates the
project in the task's category with the task's private flag (a link across
either is refused) and status `active` — it is made for a task, so it already
has work in it — then moves the task in with `linkTaskToProject`. The project's
id derives from the change item's effect key (`ChangeEffect.entityInput`), so a
second device confirming the same item finds it rather than creating another;
one deleted since stays deleted. A same-titled project of the category made or
synced in after the proposal is joined instead of duplicated. A refused move
fails the item with the project left in place, and the next confirmation only
retries the move. The same `targetBase` check runs first, so a late
confirmation creates nothing once the task is in another project. No project
agent is provisioned here, unlike the create modal.

On confirming `set_task_project`, `TaskToolDispatcher` calls
`ProjectRepository.linkTaskToProject`, which replaces any project the task
had. A project of another category — the task may have moved since the
proposal — fails the item rather than linking it. Before that, the dispatcher
compares `targetBase` with the task's live project link
(`getLinkedProjectForTask`, past the private gate): if it moved on, nothing is
applied, so a second device confirming late cannot undo a move made since. The query chat's planner
offers neither `set_task_project` nor `create_task_project`: its task context
carries no project ids, so it could not tell a new project from an existing one.

![Project assignment tools](diagrams/task-agents-11.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant M as Model
  participant S as TaskAgentStrategy
  participant B as ChangeSetBuilder
  participant U as User
  participant D as TaskToolDispatcher
  participant P as ProjectRepository
  Note over M: for a task in none, "#35;#35; Project" already lists these projects
  M->>S: get_category_projects
  S->>P: projects of the task's category
  S-->>M: JSON: id, title, status, oneLiner, tldr, isCurrentProject
  M->>S: set_task_project {projectId}
  S->>S: match id or title, skip the current project
  S->>B: addItem(projectId, projectTitle)
  U->>D: confirm
  D->>P: linkTaskToProject
  Note over M: the user names a project the list does not hold
  M->>S: create_task_project {title}
  S->>S: normalize, refuse no category or an existing title
  S->>B: addItem(title)
  U->>D: confirm
  D->>P: same title in the category? else createProject (active, derived id)
  D->>P: linkTaskToProject
```

</details>

## Pull request tools

The agent finds the pull request that implements its task, and reads its linked
ones again when the wake could not read one. Agents rank below the github feature, so
the agent depends on two ports and the composition root (`app_bootstrap.dart`)
wires the github implementations: `PullRequestLinkSource`
(`lib/features/agents/model/pull_request_link_source.dart`, implemented by
`PullRequestLinkSuggestions`) and the existing `PullRequestContextSource`.

- `get_unlinked_pull_requests {}` is **read-only**. It lists the open pull
  requests of the task's category repository that no task holds — the picker's
  list, `PullRequestService.openPullRequests` — and ranks them against the
  task's title and description in `rankPullRequestsForTask`
  (`task_pull_request_candidates.dart`): the task terms each shares, a term
  weighted by where it appears (title 3, branch or label 2, description 1) and
  by its rarity across the listed pull requests (`ln(1 + n / df)`). Matching
  runs on the device: GitHub is sent the repository and nothing of the task.
  The ranking only orders and annotates — the response lists the ten best,
  zero-scored ones included, with title, branch, labels, author, age and a
  300-character description excerpt, so a task written in another language
  than its pull request still finds it through the model's own judgement. The
  listing is memoised for the wake, so the read and every proposal share one
  GitHub request.
- `link_pull_request {number}` is **deferred** and single-use per wake. It is
  validated fail-closed at queue time against that listing: a number outside
  it is linked by now, closed or invented. The queued args carry `owner`,
  `repo`, `number` and `title`, so the link needs no listing at confirmation
  and the review row reads "Link pull request #7 “Count igloos”" in the
  reader's language. On confirmation `TaskToolDispatcher` calls
  `PullRequestLinkSource.link`, which goes through `PullRequestService.link`
  like the picker: the pull request is read from GitHub, and one another task
  took meanwhile is refused rather than linked twice
  (`specs/tla/PullRequestAssignment.tla`). One this task holds already counts
  as done. The query chat's planner does not offer it: its context carries no
  listing.
- `refresh_pull_requests {}` is **read-only**. The wake already starts with
  every linked pull request read, at most eight seconds each; this reads them
  again mid-wake — for one whose refresh then timed out or failed and so
  showed as not refreshed. The prompt and the tool description send the model
  to it for that case only. Both reads take one path
  (`PullRequestContextService.forTask(agentRefresh: true)`, the wake through
  `contextFor`, the tool through `refreshOpenFor`): one stored as merged is
  shown as stored and current without asking GitHub (a merge is final), and
  for each one merged or closed the read waits until its summary is settled
  (`PullRequestService.settleSummary`, at most ninety seconds), so the agent
  decides checklist changes from what the pull request did, under the
  section's own rules. Until 2026-12-19 only the tool waited, and the model
  was told to call it whenever a linked pull request was open — a round trip
  that repeated a read made seconds earlier. In the `open_pull_request` eval
  scenario `deepseek-v4.1-flash-1214` opened 4 of 10 wakes with that call
  under the old guidance and 0 of 10 under this one.

![Pull request tools](diagrams/task-agents-12.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant M as Model
  participant S as TaskAgentStrategy
  participant L as PullRequestLinkSource
  participant G as GitHub
  participant U as User
  participant D as TaskToolDispatcher
  M->>S: get_unlinked_pull_requests
  S->>L: unlinkedFor(task), once per wake
  L->>G: GET pulls (repository only)
  L-->>S: open pull requests no task holds
  S->>S: rank against the task's title and description
  S-->>M: JSON: ten best, with shared terms
  M->>S: link_pull_request {number}
  S->>S: number in the listing?
  S->>S: queue owner, repo, number, title
  U->>D: confirm
  D->>L: link
  L->>G: read the pull request, check holders again
```

</details>

## Task documents

A task's markdown documents are owned by the documents feature, which ranks
above agents; the agent reaches them through the `TaskDocumentSource` port
(`lib/features/agents/model/task_document_source.dart`), wired in
`app_bootstrap.dart`. See [Task documents](../documents.md) for the documents
themselves (ADR 0167).

- **Context.** The wake reads the task's documents once
  (`_taskDocumentDirectory`, empty when unwired or the read fails) and lists
  them by id, quoted title and version in a `## Documents` section in the
  volatile tail, after Pull Requests (`renderTaskDocumentDirectory`). Their
  text never enters the context unread — a deliberate exception to omitting
  the prior report's prose, since a document is the user's work product.
- **`read_document {documentId, cursor?}`** is **read-only**, handled in the strategy
  (`task_agent_document_handlers.dart`). It answers with the version's
  markdown fenced as the user's data, or a sentence for an unknown id or a
  failed read. A paged read authorizes a revision only after the final
  page of the same version. The write still checks the current version.
- **`write_document_version {documentId, markdown, changeSummary}`** is
  **not deferred**: it writes during the wake, and the version is the
  document's text at once (ADR 0167, decision 3). It only revises: the
  agent never creates a document (ADR 0189). The strategy validates it
  fail-closed first (`_handleWriteDocumentVersion`): the text must be
  there, and `documentId` must name a document the section listed — a call
  without one is refused with a pointer to `propose_document`. What stands in for a confirmation is
  checked there too: a document that has text must have been read with
  `read_document` in this wake, the version is written over the version
  that read returned — never an id the model names — and a wake writes one
  version per document. The call then runs
  through the tool executor (category policy, the action and result
  messages) and the wake's `TaskToolDispatcher`, which is given the port for
  it. A write the document refuses because it moved on meanwhile tells the
  agent to read again, and the read is required again before another try.
  A successful write is recorded among the wake's mutations without its
  text.
- **`propose_document {newTitle, request, skillId?}`** is how every new
  document is created (ADR 0187, ADR 0189): the agent names the skill the
  Documents section lists that fits — the general writing skill when none
  other does — and leaves it out only when it cannot tell. The writing
  skills are listed whenever the library is wired. A later revision is an
  ordinary `write_document_version`; `read_document` of a skill-written
  version returns the skill's instructions after the text.
  `_queueProposeDocumentProposal` refuses it without a title
  and a request, without a skill library, or for a `skillId` the library
  does not hold, and queues the canonical arguments with the wake's
  `profileId`. A wake may call it once per document asked for; its answer
  says so, and a second call under a title already proposed is dropped as
  a duplicate. Nothing is written or charged until the user presses
  Generate on the proposal's review card. It is in `individualConfirmTools`
  and its `skillId`, `modelId`, `profileId` and `sources` are
  `confirmTimeChoices`: `confirmItem`
  writes the user's choices into the item's arguments in the claim itself,
  and refuses any other argument. The dispatch
  ([`applyProposedDocument`](../../../lib/features/agents/workflow/proposed_document_handler.dart))
  stores a saved draft first. Otherwise a tombstone or a current version
  completes the effect. A synced document without its first version still
  needs text. With no draft or completed effect, recovery records an
  uncertain outcome and waits for another Generate press.
  Before a paid call, dispatch persists the repeat-cost warning. If that
  write fails, no call starts. A refusal before inference removes only a
  newly reserved warning. A failed draft save leaves the warning in place.
  The handler makes the call through the
  [`TaskDocumentGenerator`](../../../lib/features/agents/model/task_document_generator.dart)
  port, saves the text in
  [`ProposedDocumentDrafts`](../../../lib/features/agents/service/proposed_document_drafts.dart)
  (device-local settings rows), then clears the warning and stores the
  version with `apply(firstDraft: true)` under an id derived from the effect
  and the draft. The shared runner finalizes attribution before rejecting an
  empty document body, including a trailing body heading without text.

  ![Task documents](diagrams/task-agents-13.svg)

  <details>
  <summary>Mermaid source</summary>

  ```mermaid
  flowchart TD
    Dispatch --> Draft{Local draft?}
    Draft -->|yes| Store[Store the saved text]
    Draft -->|no| Done{Deleted or has a current version?}
    Done -->|yes| Finish[Complete without a call]
    Done -->|no| Resumed{Resumed at startup?}
    Resumed -->|yes| Warn[Warn and wait for Generate]
    Resumed -->|no| Reserve[Persist the repeat-cost warning]
    Reserve -->|saved| Call[Generate text]
    Call -->|draft saved| Store
    Call -->|no saved text after a paid call| Warn
  ```

  </details>
  `specs/tla/ProposedDocumentRecovery.tla` checks that every paid call
  answers a Generate press.
- **Only when asked.** The system prompt's `## Documents` rules and the tool
  description say so: a request in a note, voice note or chat message, never
  new material on its own — and that the write is not a proposal. Writing
  or reading a document does not by itself require a new report
  (`TaskAgentReportPolicy`).
- **Gating.** Both tools need the port; `read_document` also needs a
  document. The query chat's planner offers the write on its own terms (see
  [Query chat](query-chat.md) and
  [Writing an agent version](../documents.md#writing-an-agent-version)).

## Linked and related tasks are read on demand

Of other tasks, only the linked ones enter the wake up front, and only as
one-liners: injecting their TL;DRs into every wake polluted the context
window, and so did injecting siblings'. Everything deeper is fetched when the
model decides it needs it ([ADR 0155](../../../docs/adr/0155-the-task-agent-finds-related-tasks-on-demand.md),
[ADR 0157](../../../docs/adr/0157-linked-tasks-reach-the-wake-as-one-liners.md)).

**Task state is prepared once per wake.** The unchanged-input check and
the compact Markdown header use the same materialized task, checklist,
labels and time data. Only the visible variant renders time spent. Neither
loads inline journal entries or image analyses. Capture supplies the log
and shares the outgoing entries with time cues and tool availability.
Capture failure still permits the full JSON fallback. The linked directory
skips legacy summary resolution, which the full JSON path still requests.
These reads confer no write authority.

**The Linked Tasks section is budgeted.**
`TaskAgentContextBuilder.buildLinkedTasksContext` reads both link directions
(`linked_from`, `linked_to`), annotates each row's `relations`, adds the
linked task's agent one-liner, and hands the rows to `LinkedTaskDirectory`,
which holds the section to at most 30 rows and 12,000 characters (about 3,000
tokens) however many tasks are linked: titles are clipped to 160 characters
and one-liners to 240, each row is one compact JSON line, and the frame —
an `omitted` entry at its longest included — is reserved before any row is
admitted. When not all rows fit, open tasks are chosen before `DONE` and
`REJECTED` ones, then newer before older, the id breaking ties so the choice
is the same on every wake; a row too large for what is left is skipped, not a
stop. Chosen rows keep their arrival order, and an `omitted` entry counts the
rest and says their ids are not available. A failing read yields no section.

**One report per task, for the row and for the drill-down.**
`AgentRepository.getUsableTaskReportsForTaskIds` picks it: the task's
`agent_task` links newest first, and the first agent whose current report has
a non-empty body — so a newest agent that has not reported yet does not hide
an older one's. The Linked Tasks rows, `find_related_tasks`' one-liners and
both drill-down tools read through it, so a row that shows a one-liner can
always be read deeper. (`getLatestTaskReportsForTaskIds`, which the task UI
reads, follows the primary link only.)

**What can be read, and how deep:**

1. **`find_related_tasks {query}`** — the model writes a query from what a
   note says about other work it does not link yet. `RelatedTaskLookup.find`
   runs the on-device search by meaning through `RelatedTaskFinder` — with
   its measured 0.55 cutoff, see
   [embeddings and search](../ai/embeddings-and-search.md#related-tasks) —
   scoped to the agent's `allowedCategoryIds`, leaving
   out the task itself, every task already linked to it and every private
   task. It answers with at most five: id, title, status and their agent's
   one-liner.
2. **`get_task_tldr {taskId}`** — the agent's TL;DR of one task, with its
   title, status and one-liner, for when the one-liner is not enough.
3. **`get_task_report {taskId}`** — that task's whole latest report, for when
   the TL;DR is not enough either.
4. A link is then proposed through `link_task`, validated and confirmed like
   any other.

**The drill-down allowlist.** `get_task_tldr` and `get_task_report` read only
a task this wake has shown: one the Linked Tasks section lists
(`LinkedTaskDirectory.taskIds`, handed to the lookup as
`RelatedTaskLookup.linkedIds`) or one a search of this wake returned
(`RelatedTaskLookup.foundIds`) — `RelatedTaskLookup.canRead`. Any other id is
refused before anything is read, as are the current task and an empty id. A
linked task the budget left out is therefore unreadable in that wake, and an
id the model guessed reaches nothing.

**A private task is never read deeper.** The linked-entity queries follow the
user's *show private entries* setting, so with it on a private linked task is
in the section — with its one-liner, as before. Both drill-down tools answer
for it with a note (`RelatedTaskLookup.privateNote`) instead of its TL;DR or
report, without reading the report at all: like a search, which never returns
a private task, the drill-down sends nothing more of one to the provider.

![Linked and related tasks are read on demand](diagrams/task-agents-14.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant W as TaskAgentExecute
  participant D as LinkedTaskDirectory
  participant M as Model
  participant S as TaskAgentStrategy
  participant L as RelatedTaskLookup
  participant F as RelatedTaskFinder
  W->>D: linked rows (one-liners)
  D-->>W: budgeted section + taskIds
  W->>L: linkedIds = taskIds, finder if search can run
  W-->>M: wake with ## Linked Tasks
  opt a note refers to other work
    M->>S: find_related_tasks {query}
    S->>L: find(taskId, query)
    L->>F: search, agent's categories
    F-->>L: matches under the cutoff, not linked
    L-->>M: id, title, status, one-liner (no private tasks)
  end
  M->>S: get_task_tldr {taskId}
  S->>S: refuse ids neither linked nor found
  S->>L: tldr(taskId)
  L-->>M: TLDR
  opt the TLDR is not enough
    M->>S: get_task_report {taskId}
    S->>L: report(taskId)
    L-->>M: the full latest report
  end
```

</details>

A result lives only in the wake that fetched it: the persisted tool message
records the tool name and any error, not the answer, and the next wake builds
its context afresh. `find_related_tasks` is gated on `hasRelatedTaskSearch`
and the drill-down on `hasRelatedTaskSearch || hasLinkedTasks`, both computed
on every wake — narrowed or not — so neither is offered where it could read
nothing. The prompt tells the model to search only when a note refers to
other work, to propose only for a hit the note clearly means, and that the
one-liner usually suffices: the TL;DR when it does not, the report only when
the TL;DR does not either.

## The initial-field carve-out

`set_task_title` and `set_task_language` can run on the **immediate** path on
first population. When the current field is null or empty-after-trim, the call
routes through `AgentToolExecutor` like any immediate tool, so a freshly dictated
task gets a meaningful name without an empty-looking suggestion sitting in the
panel awaiting approval.

Both share `_shouldAutoApplyInitialField`, which deliberately **re-runs the
metadata resolver on every call** rather than trusting the cached snapshot — so a
field populated by a concurrent user edit, a prior auto-apply in the same wake,
or a synced edit from another device is seen before dispatch.

If `AgentToolExecutor` rejects the autonomous write with a category-policy
denial, the strategy converts the same call back into a normal change-set
proposal instead of returning the denial to the model.

The first language is checked against what the user said. Left to detect it, a
model now and then answers in another language: DeepSeek V4.1 Flash gave 2 of 9
English notes a German title. So while `languageCode` is null,
[`TaskWords`](../../../lib/features/agents/workflow/task_words.dart) reads the
task's text and its linked entries, or the title where they have no words, and
[`languageOfWords`](../../../lib/features/agents/util/language_of_words.dart)
counts the small words of 17 languages in them, answering null when no language
clearly leads.

- **Before the wake**, a `## Task Language` section in the volatile tail names
  that language, or the one the app is shown in while nothing was said. When the
  words leave it open, it says only where to take the language from. It is left
  out when the entries could not be read.
- **Before a turn's calls run**, `_objectionToTurn` checks its
  `set_task_language`. A choice the words contradict is sent back with the right
  one, and so is every text for the user written along with it (`_writtenForTheUser`):
  the title is applied and the report ends the wake at once, so neither could be
  corrected afterwards. A title from an earlier turn can be proposed anew. While
  nothing was said, only the language is sent back.
- **Repeated in a later turn, the choice stands**, since the user may have asked
  for that language. Repeated within one turn it is a duplicate, made before the
  model saw the answer.

After a successful auto-apply or policy fallback, the strategy marks the tool
name in `_usedDeferredTools`, so a repeat call in the same wake cannot re-apply
on the pre-write snapshot. The dispatcher itself stays simple: it is the single
write path for both auto-applied values and user-confirmed edits, so the
"don't overwrite a populated field" invariant lives at the **strategy** boundary,
not the mutation boundary where it would block legitimate edits.

# Proposals and confirmation

## Chat checklist approval provenance

`ChangeSetConfirmationService` recognizes the persisted chat-owned set identity
(`query-chat:<questionId>:actions`, with the corresponding `runKey` and chat
`threadId`). Its trusted `ApprovedTaskToolDispatch` channel carries a typed
`ChecklistItemProvenance` separately from model-generated tool arguments:

- `approvedBy: user` is the human actor; `approvalHost` is their local sync host.
  Lotti has no separate signed-in human account ID for this action.
- `approvedAt` and `decisionId` come from the persisted human confirmation
  decision; `changeSetId`, `conversationId` and `originatingMessageId` trace the
  saved proposal back to the question event.
- `approvalMode` records the gesture: `confirmItem` — a chat row's own
  confirm, or Accept on a set of one item — uses `individual`; `confirmAll` —
  chat's Accept all — uses `confirm_all`. A status change is never in a
  `confirmAll`; it is always `individual`.
- `source: chat_suggestion`, `appliedBy: task_agent` and `agentId` distinguish
  human authorization from the executing agent. No model identity is invented.

Creation, updates and migration append receipts to the checklist item's
`approvalHistory` in the **same journal write as the change**, including sync
serialization. Migration retains existing history on the copy and source.
Each receipt records the values it set — `isChecked`, `title` and
`isArchived` — and leaves the fields the change did not touch null. A
chat-approved creation records the title it created; an approved migration
records the source's archival. An explicit approval of an already-matching
value still stamps human intent. Failed writes leave no new receipt on the item. Rejection creates
no checklist receipt. Chat deletion can remove the referenced chat event but
neither removes the journal receipt nor requires retaining the user's words.
Legacy and direct UI edits create no receipt; absent history decodes as empty.

Three getters on `ChecklistItemData` answer "is this field's current value
the user's approved choice?". Each takes the newest receipt that names the
field and counts it only when it is a user-approved chat suggestion whose value
still matches the item:

| Getter | Also requires | Superseded by |
|---|---|---|
| `checkedStateApproval` | `checkedBy` is user and `checkedAt` equals `approvedAt` | any later toggle, direct or agent |
| `titleApproval` | `titleSetAt` equals `approvedAt` | any later rename, even back to the approved title |
| `archivedStateApproval` | `archivedSetAt` equals `approvedAt` | any later archive or restore, even back to the approved state |

`titleSetAt` and `archivedSetAt` are the counterparts of `checkedAt`: without
them a value comparison alone would revive an approval after an edit away and
back. `ChecklistItemData.stampedAfter` keeps them, and `ChecklistRepository`
applies it on every create and update — the single path every checklist writer
takes — so no handler or controller has to remember: a field set by a receipt
added in that write takes its approval time, a field changed without one takes
the write time.

A later rename keeps the checked-state protection, and each field keeps its
own; none of them erases the audit history. `currentChatApproval` is the newest
of the three still standing, which is what the checklist row credits to the
user. The AI input repository maps each standing receipt to
`AiChecklistApproval` — `checkedStateApproval`, `titleApproval` and
`archivedStateApproval` on the action item. Only the approval timestamp and
mode enter generic prompt JSON, plus the checked value on the checked-state
approval. The sync host and conversation, question, change-set, decision and
agent identifiers stay in the journal receipt. Compact markdown marks each as
explicit user-approved chat state, title, archival or restore, and the scaffold
forbids reversing any of them for missing log evidence.

This is also enforced without relying on model obedience: the wake wires
`approvedChecklistItemResolver`, a live journal read, into `ChangeSetBuilder`,
and both singular and exploded batch update paths reject a proposal that would
change a protected checked state, title (compared after whitespace
normalisation) or archival, naming every such field in the rejection. A
handler-level check also blocks stale background proposals at execution, even
if their `reason` sounds persuasive: it drops each protected field, still
applies the unprotected rest, and the dispatcher reports a non-retryable
failure so the confirmation service retracts the proposal. A fresh
human-approved chat instruction can change that state. The "chat approval end to end" scenario in
[`task_tool_dispatcher_db_test.dart`](../../../test/features/agents/workflow/task_tool_dispatcher_db_test.dart)
runs the whole chain against a real journal: a per-item confirm and an Accept
all through `QueryChatActionService`, the receipts read back, a wake builder
wired with `journalChecklistItemResolver` rejecting both reversals, a stale
reversal refused at execution, and a direct edit ending the approval. Unprotected legacy/agent edits remain eligible for
proposals and retain the existing user-sovereignty reason checks at execution.

![Chat checklist approval provenance](diagrams/task-agents-15.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Approval"]}
    Question[User question] --> Proposal[Saved chat proposal]
    Proposal --> Approval[Human confirms item or set]
    Approval --> Decision[Persist human decision]
    Decision --> Receipt[Typed receipt outside model arguments]
    Receipt --> Write[Journal mutation and approval history]
    Write --> Wake[Next wake reads live checklist]
    Wake --> Protected{Proposed field has a standing approval?}
    Protected -->|yes| Reject[Reject opposing proposal]
    Protected -->|no| Review[Existing anomaly review rules]
```

</details>


`ChangeSetBuilder` owns the deferred path. It explodes batch tools into
individually reviewable items, deduplicates identical proposals within a wake,
lets a newer time-entry edit supersede an older pending one (retracting it — see
[time-entry text proposals](#time-entry-text-proposals-follow-the-entry-not-the-timer)),
and suppresses proposals that would not change current state.

The builder **flushes at every turn boundary that queued a proposal**, not once
at the end of the wake. A wake spends most of its wall clock on round trips the
user cannot see — the separate `update_report` turn, its forced retry, and any
report-editor pass — so holding proposals until `WakeOutputWriter` ran meant
the agent had decided what to suggest a full inference or three before anything
appeared. `TaskAgentStrategy.flushChangeSet` closes that gap; the end-of-wake
build is now a final flush that picks up whatever the last turn staged.

A flush is only half the job: writing the change set does **not** refresh the
UI. The suggestion providers re-query when `agentUpdateStreamProvider` emits,
`AgentSyncService.upsertEntity` does not notify, and `_notifyWakeCompletion`
(`agent_wiring.dart`) fires only after `execute` returns. So each flush calls
`UpdateNotifications.notifyUiOnly` itself — `notifyUiOnly`, never `notify`,
because `notify` also feeds `localUpdateStream`, which drives wake
orchestration and would let a wake re-trigger itself. Without that call the
whole feature is invisible.

The final report has the same post-commit requirement. `WakeOutputWriter`
calls `UpdateNotifications.notifyUiOnly` after the encompassing transaction
commits, with the agent id, active task id and shared agent topic. When the
subsequent outbox flush fails, the writer confirms the report is durable before
notifying and then preserves the original sync error. Task headers and
linked-task tagline batches therefore refresh immediately after a local wake
publishes a report, without feeding the local wake-orchestration stream or
exposing a report that rolled back.

The `incremental` flag separates the two modes. A mid-wake flush is narrow on
purpose; the end-of-wake build is the only one allowed to reshape existing
sets:

|  | incremental flush | end-of-wake build |
| --- | --- | --- |
| Dedups against | pre-wake sets + own set | same |
| Writes to | own set only | consolidates eligible sets into one survivor; unresolved follow-up groups stay in place |
| Split groups | held back | released |
| Inbox alert | never | always, exactly once |
| Runs relative to `applyStaged` | before | after |
| Transaction | its own (`runInTransaction` at the call site) | `WakeOutputWriter`'s |

Repeated flushes are safe by construction:

- The builder tracks the **fingerprints** it has already written, and appends
  only what is new. Fingerprints rather than a positional watermark because
  `_items` is not append-only — a fresh `update_time_entry` proposal drops an
  earlier one it supersedes.
- An incremental flush **never writes to a pre-wake set**. Consolidating early
  would retire it, which marks its pending items retracted and copies them into
  the survivor as pending — and `applyStaged` then skips the original row it
  staged, because it is no longer pending, leaving the copy open forever. Only
  the final build consolidates, and by then retractions have landed.
- A set the user resolved mid-wake is **never appended to**. Pending queries
  return only `pending`/`partiallyResolved`, so a proposal added to a resolved
  row would persist but be invisible in both the UI and the ledger. The flush
  opens a fresh set instead.
- **Split groups are held back** until the end of the wake. A
  `create_follow_up_task` and the `migrate_checklist_item`s targeting its
  placeholder share a `groupId`; surfacing the follow-up alone would let the
  user reject it mid-wake, and `cascadeRejectMigrationItems` only sees the
  items present at that moment — migrations flushed afterwards would reference
  a rejected placeholder and could never be confirmed.
- Items dropped by dedup are deliberately **not** marked flushed, so an item an
  early flush suppressed against a still-open proposal gets one more chance
  once that proposal is retracted.
- A failed flush advances nothing: the items stay staged and the end-of-wake
  build writes them. Each flush runs in its own transaction, so a failure part
  way through cannot leave a superseded-edit `ChangeDecisionEntity` behind for
  the retry to duplicate.
- **The inbox alert fires once, from the final build only.** An incremental
  flush must not raise it: a second flush appending to the same set reuses
  its id as the `idSeed`, so a row the user
  already dismissed could never be revived for the later suggestions. The
  final build alerts even when it has nothing left to persist — otherwise a
  wake whose proposals all landed mid-conversation would never ring the bell.
  `raiseInboxAlert` **re-reads the set** before alerting: the card has been on
  screen since the first flush, so the user may have resolved items on it, and
  the snapshot this builder wrote would report an inflated count or raise a
  fresh active row for a card they already cleared. Alerting stays
  fire-and-forget — a failed re-read skips the alert rather than failing the
  wake.
- **Superseded time-entry edits are resolved by the final build.** The
  replacements come from accepted proposals, including those already
  flushed, not just what the current pass is writing: on a consolidation-only build the replacement was
  already flushed, so keying on the new items alone would leave a pre-wake
  proposal for the same entry pending. The wake's own current items never
  match, so a replacement cannot retract itself — but one an earlier turn
  flushed and a later turn replaced does, even inside the builder's own set.
  The final build also retracts obsolete edits inside retained dependency
  sets, records the decisions, and writes those sets back in place. Retraction
  does not move or retire their unresolved follow-up groups.
- **A wake that dies after a flush still alerts.** `WakeOutputWriter` never
  runs, so the workflow's failure path calls `raiseInboxAlert` itself;
  otherwise committed, on-screen suggestions would never ring the bell.
  Consolidation is deliberately *not* attempted there — it retires the pre-wake
  sets, and the staged retractions that must land first die with the wake. The
  next successful wake consolidates eligible sets. That failure-path alert
  is **skipped** when a pre-wake set is still pending: the failed wake has not
  consolidated its duplicates, so it preserves the existing alert until a
  successful final build can publish the complete count.

A wake with pre-existing proposals can therefore show a second card while it
runs. The final build folds eligible sets into one survivor, while unresolved
follow-up groups keep their original cards until their dependencies resolve.
Even when all proposals were flushed earlier, the final build still checks for
consolidation and supersession and raises the task-wide alert.

Retractions keep their end-of-wake placement for the opposite reason they used
to: proposals now land *first*, so the suggestion list can never read empty
between a retraction and its replacement.

![Chat checklist approval provenance](diagrams/task-agents-16.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Agent as TaskAgentStrategy
  participant Builder as ChangeSetBuilder
  participant Store as agent.sqlite
  participant User as User
  participant Card as AiSummaryCard
  participant Confirm as ChangeSetConfirmationService
  participant Dispatch as TaskToolDispatcher
  participant Journal as Journal DB
  participant Intents as ChangeDispatchIntents
  participant Inbox as ChangeSetNotificationService

  loop each turn that queued a proposal
    Agent->>Builder: queue deferred tool proposals
    Builder->>Store: flush new items into ChangeSetEntity(pending)
    Store-->>Card: suggestions appear while the wake runs
  end
  Agent->>Builder: final flush at end of wake
  User->>Card: confirm, reject, or Confirm all
  Card->>Confirm: confirm or reject pending item(s)
  Confirm->>Store: reload persisted change set
  Confirm->>Intents: record the dispatch, device-local
  Confirm->>Store: claim item, pending to confirmed, and persist ChangeDecisionEntity, in one transaction
  alt item no longer pending
    Store-->>Confirm: claim lost, nothing written or dispatched
    Confirm->>Intents: clear the record
  end
  Confirm->>Dispatch: dispatch confirmed tool
  Dispatch->>Journal: apply mutation
  Journal-->>Confirm: ToolExecutionResult
  alt success
    Confirm->>Confirm: post-confirm hook, a throw is only logged
  else deterministic non-retryable failure
    Confirm->>Store: persist auto-retraction decision
    Confirm->>Store: mark item retracted
  else retryable failure
    Confirm->>Store: revert item to pending
  end
  Confirm->>Intents: clear the record, the outcome written
  Confirm->>Inbox: sync seeded task-suggestion notification
```

</details>

`ChangeSetConfirmationService` applies one item at a time: re-read the persisted
change set (avoiding stale UI snapshots), **claim the item** —
`ChangeSetResolutionStore.claimChangeSetItem` moves it from `pending` to
`confirmed`, and the decision is persisted in the same transaction, so a
failed decision write rolls the claim back; a caller that finds the item no
longer pending stops without dispatching — then dispatch, revert
retryable failures to `pending`, and auto-retract deterministic failures the
dispatcher marks non-retryable. This includes an `update_time_entry` whose
arguments alone can never apply, version-fenced goal revisions whose base
version is stale or whose legacy contract cannot be applied safely, and any
task tool whose task was deleted since the proposal — `TaskToolDispatcher`
tells a deleted task from a missing one by its tombstone, and only the
deleted one is final. Nothing is special-cased by tool name.

`AgentSyncService.runInTransaction` can throw after commit when the sync
outbox flush fails. `_claimDecision` checks whether this caller's newly minted
decision ID survived before continuing dispatch or rejection side-effects.
A completed transaction body or another caller's confirmed status is not proof
of ownership. If the decision is absent, the error propagates without applying
the change; a failed decision write still rolls back the claim.

The claim is what makes a double tap, or a "Confirm all" racing a single
confirm, apply a change once: before it, both callers could read `pending` and
both dispatch. Once a dispatch has succeeded the item stays `confirmed` even if
the post-confirm hook throws — reverting it would invite a retry that applies
the change a second time. A reject claims the item the same way, `pending` to
`rejected` together with its decision, so a reject that read the item before
a confirm applied it cannot overwrite the applied change, and label
suppression and the migration cascade run only for a rejection that happened.
`specs/tla/ChangeSetConfirm.tla` model-checks these rules (`AtMostOnceApply`,
`RejectedMeansNotApplied`, `ConfirmedMeansApplied`), and a Glados trace in the
service's suite drives the real service through generated interleavings of
the same shape. That spec keeps two residuals, which its README names: a
tool that throws *after* its effect landed is reverted to `pending`, and a
crash between the claim and the dispatch leaves the item `confirmed` without
its effect. The first is harmless since the tools became idempotent per item
(below): a retry applies nothing twice.

The second is closed by recording the dispatch. `ChangeDispatchIntents`
writes a device-local settings row naming the set and the item before the
claim, and removes it once the outcome is written; a call that loses the
claim leaves it to the one that won, which recorded the same item. At
the next start, agent initialization calls `resumeInterrupted` on the task,
project and event agents' confirmation services: a recorded item still
`confirmed` is dispatched again with its stored arguments and effect key —
the post-confirm hook is not run again — and any other record is dropped. A
resume that throws keeps its record for the next start and never holds
initialization back. A chat set's dispatch carries the user's approval and
is not recorded. A resumed dispatch carries `ChangeEffect.resumed`, so a
tool whose effect costs money can tell a restart from the user's press
(`propose_document` does). `specs/tla/ChangeDispatchRecovery.tla` checks that an item
shown confirmed, with nothing in flight, has its whole effect
(`ConfirmedMeansComplete`); the decision is ADR 0121.

`ChangeDispatchIntents` holds the settings database itself, resolved when
the provider builds the service, never looked up through the provider's
`Ref` on use. The task service's provider is `autoDispose` and the
suggestion card reads it once, so its `Ref` is already disposed when a
confirmation records its dispatch after the first `await`; a lookup there
throws `UnmountedRefException` and fails every confirmation before its claim.

## The whole set, and every device showing it

The claim protects one item from its own concurrent confirms. The set has more
writers than that, and until ADR 0067 only the claim was a transaction: a
failed dispatch's revert, the non-retryable auto-retraction, the follow-up
task's rewrite of its migration's `targetTaskId`, the migration cascade and a
staged retraction each read the whole set, awaited, and wrote the whole set
back — putting a sibling claimed in between back to `pending` after its
change was applied. Now every one of them is a transaction over a fresh read
that changes only what it owns:

| Writer | Transition |
|--------|------------|
| confirm / reject (`claimChangeSetItem`) | `pending` → `confirmed` / `rejected` |
| failed dispatch | `confirmed` → `pending` (retryable) or `retracted` (non-retryable), only if still the `confirmed` it claimed (same revision, so an item reopened and confirmed again meanwhile is left alone); the agent retraction decision is written in the same transaction, and only when the move happens |
| reopen (the user's Undo) | the decision it read → `pending` (same revision), with the verdict neutralised in the same transaction; an Undo's revert runs first, and a refused one writes nothing |
| migration cascade | each matching migration claimed like a user rejection |
| sibling rewrite (`persistResolvedIdToSiblings`) | the migrations' `targetTaskId`, status untouched; a migration resolved from the in-memory mapping was claimed with its target already written, so the rewrite passes it by |
| staged retraction (`applyStaged`) | `pending` → `retracted`, re-validated in its transaction |

`ChangeSetResolutionStore.transitionChangeSetItem` is the one path for a status
change of a stored set, and every change bumps the item's `revision`, which is
what lets sync merge concurrent versions item by item instead of dropping one
device's decisions — see
[vector clocks and conflicts](../sync/vector-clocks-and-conflicts.md#change-sets-merge-item-by-item).
`specs/tla/ChangeSetLifecycle.tla` model-checks the writers and the sync
together, with two devices and sync delivered in any order, and the user's
reopen with each decision in its own attempt slot (ADR 0067).

## Applying an item on two devices

No local transaction stops two devices that have not synced from both
claiming the same item, and both dispatch. Instead of coordinating them, the
effect of every change-set tool is idempotent across devices (ADR 0075,
ADR 0097), so the second dispatch changes nothing:

- **create-style:** `create_follow_up_task`, `create_time_entry`,
  `add_checklist_item(s)`, `migrate_checklist_item(s)`, the event agent's
  `suggest_follow_up_task` and the project agent's `create_task`;
- **task fields:** `set_task_title`, `set_task_status`,
  `update_task_priority`, `update_task_estimate`, `update_task_due_date` and
  `set_task_language`, when the proposal recorded its `base` — task-agent and
  query-chat proposals do;
- **other entities' fields:** `update_checklist_item`, `update_time_entry`
  and the project agent's `update_project_status`, when the proposal
  recorded its `targetBase`;
- **labels:** `assign_task_label(s)` adds nothing the user has taken off the
  task, because taking a label off suppresses it;
- `link_task` needs nothing — one link per endpoints and type.
- `set_task_project`, when the proposal recorded its `targetBase` — the
  task's project link is the field it compares.

![Applying an item on two devices](diagrams/task-agents-17.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Derived"]}
  Confirm[claim on this device] --> Key["effect key: item.effectKey, else changeSetId:index"]
  Key --> Dispatch[dispatch with ChangeEffect: key, base and targetBase]
  Dispatch --> Kind{tool}
  Kind -->|creates an entity| Derived["id = uuidV5 of change-effect:key:role"]
  Derived --> Exists{"id already in the journal, deleted included?"}
  Exists -->|yes, live| Tail["write what hangs off it where missing: link, project, agent"]
  Tail --> Noop[success, same id reported]
  Exists -->|yes, deleted| Noop
  Exists -->|no| Create[create under the derived id]
  Create -->|insert refused: the other device's entity arrived| Noop
  Kind -->|sets a task field| Mark{"task records the key in appliedChangeEffects?"}
  Mark -->|yes: applied here or on a device it synced from| Skip[success, nothing applied]
  Mark -->|no| Cas{"field still holds the proposal's base?"}
  Cas -->|yes| Apply["set the field and record the key, in one write"]
  Cas -->|no: applied elsewhere, or edited since| Skip
  Kind -->|sets another entity's field| TCas{"recorded targetBase fields still match?"}
  TCas -->|yes| TApply[apply]
  TCas -->|no| Skip
  Kind -->|adds a label| Supp{"label suppressed: the user took it off?"}
  Supp -->|no| Add[add]
  Supp -->|yes| Skip
```

</details>

- **The key is the item, not the decision.** Each device mints its own
  decision; what both share is the synced row. `ChangeItemEffect.effectKeyIn`
  is the item's `effectKey` — set only on a copy a wake consolidates, to its
  original's key — or else `<change set id>:<index>`.
  `ChangeSetConfirmationService` passes it with the item's `base` and
  `targetBase` as `ChangeEffect`'s reserved dispatch arguments, replacing
  whatever a proposal carried under those names; `TaskToolDispatcher` and
  `ProjectToolDispatcher` strip them before any handler sees its arguments.
  The key stays the same for every decision of the item — except after an
  Undo that takes the effect back (below).
- **Create-style tools derive their ids** through
  `MetadataService.deterministicId`: `create_follow_up_task` (the task — the
  late device reports the same id, so its migrations resolve to it),
  `create_time_entry` (no second timer starts), `add_checklist_item(s)` (one
  id per position, and the first checklist of a task that has none),
  `migrate_checklist_item(s)` (the copy and the target's first checklist; the
  source is archived either way), the event agent's `suggest_follow_up_task`
  and the project agent's `create_task` (whose failed project link rolls the
  task back and retracts the item: the derived id is spent). An entity
  deleted since counts as created: a late application must not bring back
  what the user removed. A live one may be missing what its creator wrote
  after it — the app died in between, on this device or the other — so the
  tool writes those rows where they are missing: the follow-up task's link,
  project and agent, the project agent's task's project link and agent, the
  event follow-up's and the time entry's link. A task filed in another
  project since stays there (ADR 0121). The first checklist
  is the exception, since items need somewhere to go:
  `ChecklistRepository.derivedChecklistFor` reuses a live one under the
  derived id — listing it on the task, whose update can arrive after the
  checklist — and steps past a deleted one to the next derived id. It is
  resolved only when an item still needs creating, so a repeated
  confirmation whose items all exist creates no checklist, and does not
  relink one either: the creator's own task update lists it, and a second
  listing would race it into a task conflict. The listing on the reuse path
  can raise that conflict; it is kept so that a creator that crashed between
  the checklist and its listing does not leave a new item out of sight. A
  checklist whose creator crashed before listing it stays unlisted until
  someone adds an item to it (ADR 0075).
- **Set-style tools compare and set.** When the task agent queues a proposal
  to set the title, status, priority, estimate, due date or language, it
  records the value the task holds, read fresh, in `ChangeItem.base`; the
  task's query chat records it from the task it loaded for the answer. The
  dispatcher applies the change only while the task still holds it. A field
  that moved on — applied already on another device, or edited since — is
  left alone and the dispatch reports success: a failure would revert or
  retract the item over a confirm that landed elsewhere. The flip side: a
  user who edits a field and then confirms the older proposal for it sees
  the proposal confirmed and the field unchanged.
- **A field change applies once, and records that it did.** The value
  compare cannot tell a field the user put back to the base from one never
  touched, so the tool also writes the effect key into the task's
  `appliedChangeEffects`, in the same write — and version — as the field it
  sets, and the dispatcher skips any change whose key the task already
  records. The record syncs with the value, so a device that received the
  change and then saw the user restore the base leaves the restore alone.
  Every write over a stored task keeps the stored record
  (`TaskDataOnStored.withEffectsOf`, joined in by `updateTaskImpl`,
  `JournalRepository.updateJournalEntity` and the common writer
  `PersistenceUpdates.updateJournalEntity`), so a screen's stale copy cannot
  drop it.
- **A field tool compares on the stored row.** The dispatcher's compare runs
  on the task it read for the call; the handler's write runs later, so it
  goes through `writeTaskField`, which applies the change only while the
  field on the stored row still reads what the tool's copy read, in the same
  transaction as the write, and reports "nothing applied" otherwise
  (`specs/tla/TaskFieldWrites.tla`, ADR 0103). The write sets that one field
  on the stored task, so a field the user or sync set meanwhile is kept. Resolving a journal conflict keeps both sides' records, whichever
  side's fields the user keeps. A reopened field item confirmed again is a no-op once its change
  landed, as a reopened create-style item already was (ADR 0098).
- **Proposals that edit another entity compare and set there**
  (`ChangeItem.targetBase`, ADR 0097): an `update_checklist_item` records the
  title, check or archive it changes with the stamp the item keeps of that
  field's last change (`titleSetAt`, `checkedAt`, `archivedSetAt`), an `update_time_entry` the range
  and text it changes, and the project agent's `update_project_status` the
  status with its entry's id. The stamps close the ABA a value cannot see: a
  user who unchecks an item the agent checked has restored the value, but not
  the stamp. The task agent reads the base through the builder's
  `checklistItemBaseResolver` and the strategy's `resolveTimeEntryFields`;
  the query chat from the item data and `timeEntryFields` it loaded. It is a
  field of its own, not part of `base`, because a build that predates it
  would read an unknown `base` entry as an edit and apply nothing.
- **A label add is remove-wins.** Taking a label off a task in the picker
  (`LabelsRepository.updateLabels`) suppresses it, and the agent's write
  (`LabelsRepository.assignLabels`) skips a label suppressed on the task as
  stored, in the write itself, so a late add — on a device that received the
  removal, or here after the user took the label off since the processor read
  the task — adds nothing (ADR 0123).
- **An Undo that takes the effect back rekeys the item.** The project agent's
  Undo deletes the task its confirmation created and reopens the item through
  `reopenItem` with a revert, which writes the item under
  `ChangeItemEffect.undoneIn` — `<key>/undone@<revision>` — so confirming it
  again creates a new task instead of finding the deleted one. The Undo names
  the decision it undoes by its key: `reopenItem(effectKey:)` reopens
  nothing when the item shows a later decision synced from another device,
  whose task the memo does not name.
- **The revert runs before the reopen.** While it runs the item still shows
  it confirmed, so nothing can claim it: reopened first, under its new key, it
  could be confirmed in between — here or on a device it synced to — and that
  confirmation would create a second task beside the one not yet deleted, for
  good if the revert is then refused. A refused revert writes nothing; after
  one that succeeded, the item is reopened only while it still holds the
  revision read before the revert.
- **Every revert is idempotent.** A reopen can still fail after its revert
  succeeded — the decision read or the transaction throws — leaving the item
  confirmed with its effect taken back and the Undo offered again. The
  retry runs the revert once more, over the state it left, and it reports
  success: `projectTaskRemover` reports a task that is already gone as
  removed, a status already restored needs no restore, and the relationship
  agent's Undo recognises the tombstone of its unchanged receipt. A task the
  user changed before it was deleted still refuses. Without this, the item
  would stay confirmed for good with its task gone (`RevertIdempotent`,
  `UndoFinishes` in `ChangeSetLifecycleUndoRetry`).

What stays open, from ADR 0075, ADR 0097 and ADR 0098: both devices creating the entity before
either has received the other's leaves one id with a journal `Conflict` row
(their creation timestamps differ); an item whose
dispatch failed and reverted on one device reads pending though the other
device applied it (confirming again is a no-op); a consolidated copy stays
pending beside its applied original. The ABA stays open only for time
entries, which keep no stamp of a field's last change and record no applied
key (ADR 0097).

For [chat-owned approvals](query-chat.md#task-actions-and-inline-approval), a
missing persisted set is terminal: the resolution store returns an empty
tombstone and refuses status writes instead of reviving the caller's snapshot.

It also resolves follow-up-task placeholder ids across later migration items and
suppresses rejected label assignments so the same label is not immediately
re-proposed. After a decision it hands the fresh change set to
`ChangeSetNotificationService`: it counts pending items across every retained
change set for the task agent. While any remain, it refreshes the current open
inbox row, even when the decision belongs to an older set whose notification
was already retired. Only when no pending items remain does it mark every open
suggestion notification acted-on (or retract them after an agent retraction),
syncing that lifecycle to other devices. End-of-wake alerts use the same total
count with the wake’s change-set seed.

## Time-entry text proposals follow the entry, not the timer

There is one proposal for the text of a time entry, `update_time_entry`, and
whether a timer is ticking on that entry does not decide whether it applies.
The proposal is written on the device where the agent woke — often the desktop
the timer runs on — and confirmed wherever the user reads it: a phone, the same
desktop after a restart, or after the timer stopped. `TimeEntryUpdateHandler`
therefore checks only what the arguments name (the entry exists, is a journal
entry, is linked from the task) and what a running timer rules out:

![Time-entry text proposals follow the entry, not the timer](diagrams/task-agents-18.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Here"]}
  Confirm[User confirms update_time_entry] --> Args{Arguments valid?}
  Args -->|no| Dead[Fail, nonRetryable: retracted]
  Args -->|yes| Entry{Entry here and linked?}
  Entry -->|no: not synced yet| Retry[Fail, retryable: stays pending]
  Entry -->|yes| Here{Timer running on THIS device?}
  Here -->|yes, edits start or end| Locked[Fail, retryable: stop the timer first]
  Here -->|yes, text only| Live[Write text, stamp end now, refresh TimeService snapshot]
  Here -->|no| Range{Edits start or end?}
  Range -->|yes| Check{End after start?}
  Check -->|no| Retry
  Check -->|yes| Write[Write the edit]
  Range -->|no| Write
```

</details>

- **A text edit is never range-checked.** A timer ticking on another device
  syncs here with its start as its end, so a range check on a text-only edit
  refused exactly the case the tool exists for.
- **A timer running on this device takes text only.** Its end is live and its
  start anchors the ticking duration; the wake context tells the agent so, the
  strategy rejects a range edit of the running timer before queuing it
  (`resolveRunningTimerId`), and the handler refuses one that slips through.
- **The wake reads the stored entry.** The "Active Running Timer" section
  takes the timer's text and start from the database, not from the
  `TimeService` snapshot: a text confirmed on another device arrives by sync
  and never passes through this device's service, and a wake shown the old
  text would propose the new one again — confirmed items deliberately do not
  block a re-proposal. The snapshot stands in only when the read fails. The
  handler still replaces the snapshot on the device it runs on, which is what
  keeps the running indicator current there; the indicator on a device whose
  timer was edited elsewhere keeps its old text until the timer restarts.

A newer edit of the same entry **supersedes** an older pending one when it sets
every field the older one would (`supersedesTimeEntryEdit`): a better wording
replaces the earlier text, but a text revision never swallows a pending
end-time correction, and an identical re-proposal is a duplicate rather than a
replacement. The builder retracts superseded items with an agent
`ChangeDecisionEntity`, and the suggestion list hides one a newer open
suggestion supersedes until that retraction lands.

The tool used to be two: `update_running_timer {timerId, summary}` beside
`update_time_entry`. Proposals under the retired name still exist — persisted
before the merge, or written by an older build on a synced device — so
`upgradeRetiredTaskAgentToolCall` rewrites them to
`update_time_entry {entryId, summary}` wherever a call is interpreted: the
strategy (so an echoed old name is still deferred, never executed), the
dispatcher and the chat validator (so a persisted one still applies), the
supersede check, the change-set display key, and the proposal ledger's sticky
rejections (so a text the user turned down under the old name is not proposed
again under the new one). The function lives in the model layer, with the
names spelled out, because the change-set model and the ledger key on it and
neither depends on the tool registry; a registry test pins the successor to a
live, deferred tool. They render as the same text revision.

# The proposal ledger and agent-autonomous retraction

Every wake receives the task's ledger from `AgentRepository.getProposalLedger`.
Each entry carries a stable fingerprint (`toolName + args`).

Retraction via `retract_suggestions` is **two-phase**, so it commits atomically
with the wake's new proposals:

- **`plan(...)`** runs while the LLM is mid-turn. It looks each fingerprint up
  across pending change sets and returns per-entry outcomes (`retracted` /
  `notOpen` / `notFound`) plus the matched items as `StagedRetraction`s. It
  **persists nothing**. The strategy accumulates staged retractions and feeds
  `plan` the keys staged so far, so repeated calls in one wake stay idempotent
  without an intervening write.
- **`applyStaged(...)`** runs at end-of-wake inside the same transaction as
  `ChangeSetBuilder.build()`, and just before it so the builder's dedup sees the
  freshly-retracted statuses. It groups by parent change set and applies each in
  a single re-read → flip-all → write, re-validating every target by bounds,
  status and fingerprint.

**Why deferring the write matters:** the old behaviour persisted each retraction
the instant the tool was called, so the card dropped the retracted rows seconds
before the replacement proposals landed. Staging collapses that into one
end-of-wake update — the list transitions straight from the old set to the new
one. It is also strictly safer, since each retraction re-reads its parent and
skips anything a concurrent user decision already resolved.

## The churn guard

Weaker models routinely retract an open proposal **and** re-propose an identical
one in the same wake. Even committed atomically, that swaps a stable suggestion
for a brand-new change item — which, right after the user confirmed a sibling,
looks like accepting one suggestion wiped the rest.

The workflow passes `ChangeSetBuilder.proposedFingerprints` as
`applyStaged(..., skipFingerprints: …)`: any staged retraction whose target
shares a fingerprint with something proposed this wake is dropped, and the
matching new proposal is then dropped by the builder's dedup against the
still-open original. The original is left untouched. Stale retractions and true
supersedes (a different fingerprint) are unaffected.

The agent is separately instructed to retract **only when that proposal itself is
stale** — never to withdraw the rest of a batch because the user acted on one
sibling.

![The churn guard](diagrams/task-agents-19.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["confirmed"]}
  [*] --> pending: ChangeSetBuilder.build()
  pending --> confirmed: user swipe-confirm
  pending --> rejected: user swipe-reject
  pending --> deferred: user defers the decision
  pending --> retracted: agent retract_suggestions
  pending --> retracted: consolidated into the survivor, or superseded
  confirmed --> pending: dispatch failed, retryable
  confirmed --> retracted: dispatch failed, non-retryable
  confirmed --> pending: user Undo (reopenItem)
  rejected --> pending: user Undo (reopenItem)
  confirmed --> [*]
  rejected --> [*]
  deferred --> [*]
  retracted --> [*]

  note right of retracted
    Actor: agent. Decision persisted with
    verdict=retracted and a free-text reason.
    Does not block later re-proposal after
    the task context materially changes.
  end note
```

</details>

`ChangeSetBuilder` excludes both `confirmed` and `retracted` items from its dedup
basis while keeping `pending`, `rejected` and `deferred` sticky. The agent can
therefore re-propose something it previously retracted if circumstances change,
but cannot re-propose a user rejection without materially different args.

Ledger reads are defensive: an item is exposed as open only when the parent set
is still `pending` or `partiallyResolved` **and** the effective item state is
still `pending`. Decision rows close stale embedded snapshots before the prompt
or UI sees them, and retired resolved-set rows with no decision are filtered out.

A set with a pending migration that still names a sibling follow-up
placeholder is excluded from consolidation. Its original id remains the
address for target rewriting and rejection cascading, and its follow-up stays
beside the migration for the confirmation service's placeholder guard. This
also protects entirely pending groups and does not depend on `groupId`. An
incremental flush can still append to the wake's own set. Once the target has
been rewritten or the migration decided, a later final build can consolidate
the set. Until then, the task can show more than one pending card.

When eligible pending change sets are consolidated, the newest becomes the
survivor and pending items in retired sets are marked `retracted` first — so no
resolved parent row contains an actionable-looking pending child. Only pending
items move into the survivor; a decided item stays in the set it was decided
in. A copy would not follow its original: a claimed item whose dispatch is
still running can fail and revert the original to `pending`, and a copy made
as `confirmed` would go on claiming a change that never landed. The card lists
only pending items, so it looks the same. A copy keeps its original's
`effectKey` (see *Applying an item on two devices*), so confirming it on one
device and the original on another creates one entity. The two rules compose:
a retained dependency group is never copied, so its items keep their own
position as their key.

Feedback-extraction heuristics read `rejectionReason` to detect user grievances
and are explicitly decoupled from `retractionReason`, so agent self-talk never
pollutes the user feedback signal.
