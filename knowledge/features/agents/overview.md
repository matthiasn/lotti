---
type: Feature Module
title: Agents
description: The persisted agent runtime — agent kinds, their startup wiring, lifecycle, and the boundary against the AI inference stack.
resource: ../../../lib/features/agents
tags: [agents, runtime, wake, ai]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-25T20:50:00Z }
stale_after: 2027-03-13
sources:
  - id: agents-src
    resource: ../../../lib/features/agents
    title: Agents feature source
    last_modified: 2026-12-12
  - id: constants
    resource: ../../../lib/classes/agents/agent_constants.dart
    title: AgentKinds and AgentLinkTypes
    last_modified: 2026-10-04
  - id: runtime-registry
    resource: ../../../lib/features/agents/state/agent_runtime_registry.dart
    title: AgentWakeRunner, AgentRuntimeMaintenance and the setup-sheet launcher
    last_modified: 2026-10-04
  - id: wake-executor
    resource: ../../../lib/features/agents/state/agent_wiring.dart
    title: wireWakeExecutor — kind routing and the registry lookup
    last_modified: 2026-10-06
  - id: import-guard
    resource: ../../../test/architecture/feature_import_direction_test.dart
    title: The enforced import direction between agents and daily_os_next
    last_modified: 2026-10-04
  - id: enums
    resource: ../../../lib/classes/agents/agent_enums.dart
    title: WakeReason and AgentLifecycle
    last_modified: 2026-10-04
  - id: adr-0001
    resource: ../../../docs/adr/0001-agent-capabilities-runtime-model.md
    title: ADR 0001 — Agent capabilities runtime model
    last_modified: 2026-02-27
---

The agents feature owns Lotti's **persisted agent runtime**. It does not
implement model inference — it combines the [`ai` feature's](../ai/) conversation
and profile infrastructure with agent-specific state, wake scheduling, sync and
human review gates.

The split of authority matters:

| Store | Authority over |
|-------|----------------|
| Journal database | Tasks, projects, checklist items, labels, time entries — the user's actual data |
| `agent.sqlite` | Reports, observations, change proposals, evolution sessions, token usage, wake history — the agent's *interpretation* and review state |

The journal remains authoritative. Wakes read it on demand; [query
conversations](query-chat.md) additionally retain historical source text for
verifiable saved quotations, gated by the source's current privacy metadata.

# Agent kinds

| Kind | Slot | Workflow | Trigger shape |
|------|------|----------|---------------|
| `task_agent` | `activeTaskId` | `TaskAgentWorkflow` | task notifications, creation, reanalysis, transcription-complete |
| `project_agent` | `activeProjectId` | `ProjectAgentWorkflow` | creation, manual reanalysis, update slots while the report is stale (synced and leased, every 1–24 h from 06:00; a direct project edit only marks the report stale) |
| `event_agent` | `activeEventId` | `EventAgentWorkflow` | creation (content-gated), reanalysis, direct event edits (subscribed at creation only — see below) |
| `template_improver` | `activeTemplateId` | `ImproverAgentWorkflow` | scheduled ritual |
| `day_agent` | day workspace (`day:<dayId>`), no single slot | `DayAgentWorkflow` | day-scoped pre-warms and capture wakes |
| `goal_agent` | goal spec head (no single slot) | `GoalAgentWorkflow` | deterministic cadence, signal subscriptions, escalation wakes |
| `relationship_agent` | relationship context | `RelationshipAgentWorkflow` | conversation and relationship activity |
| `category_agent` | deterministic category ID | query conversation only | explicit user question; no wake subscription |
| `biographer_agent` | deterministic id per month (`biographer_agent:2026-11`) | `MonthBiographer`, called directly ([Time tunnel](../time_tunnel.md#the-chapter-of-a-month)) | the user opens the conversation or writes in it; never woken |
| `front_agent` | the fixed id `front_agent`, one per user | `FrontAgentWorkflow` | a durable user turn (`front-chat-message:<id>` token) only; any other token is a no-op |

The day agent is the single long-lived Daily OS planner (ADR 0022). Its workflow
and service live in [`daily_os_next`](../daily_os_next/), not here — and
**nothing in `features/agents` imports them.** The goal agent is the
deterministic-first goal coach (ADRs 0053–0054); its workflow, evaluation and
service live in [`goals`](../goals.md), also outside this tree, and it plugs in
through the same registry mechanism as the day agent. So does the relationship
agent, whose workflow lives in
[`relationships`](../../../lib/features/relationships/workflow/relationship_agent_workflow.dart).
The front agent — the one agent the user talks to in one place, which
dispatches each request to the owner that should take it — lives in
[`front_agent`](../../../lib/features/front_agent) and plugs in the same way;
its concept and slices are in
[the single-entry-point plan](../../../docs/implementation_plans/2026-10-23_single_agent_entry_point.md).
The open-task corpus it routes against is shared with the day agent's capture
wake: [`open_task_corpus.dart`](../../../lib/features/agents/service/open_task_corpus.dart)
owns which open tasks are listed and in which order, and both features shape
their own rows from it.

## How an owning feature plugs a kind in

The first four kinds above are wired directly in `wireWakeExecutor`, because this
feature owns their workflows: the improver, project and event agents inline, the
task agent as the fallback after the registry lookup. `day_agent`, `goal_agent`,
`relationship_agent` and `front_agent` are not: they are contributed through the registries in
`agent_runtime_registry.dart`, which default to empty and are overridden in the
composition root (`buildProviderOverrides`, which spreads
`appFeatureWiringOverrides`; the sync attachment is added there only when
`SyncEventProcessor` is registered) — the one place allowed to see both
features.

| Registry | Contributes | Consumed by |
|----------|-------------|-------------|
| `agentWakeRunnersProvider` | one `AgentWakeRunner` per kind | `wireWakeExecutor`, consulted before the task-agent default |
| `agentRuntimeMaintenanceProvider` | `beforeWakeScan()` / `restoreSubscriptions()` hooks | `scheduledWakeManagerProvider`'s pre-check and the startup restoration pass |
| `agentResolvedSetupResolversProvider` | an `AgentResolvedSetupResolver` per kind that resolves its own inference setup (relationship and front agents) | `taskAgentResolvedSetup`, consulted before the template lookup |
| `agentSyncAttachmentProvider` | sync's `AgentSyncAttachment` (`SyncEventProcessorAgentAttachment`): the repository, then the wake runtime | `agentInitialization`, which attaches the repository before building any runtime provider |
| `promptLogWrapRenderersProvider` | per-`wrap`-kind prompt-log splices | `WakePromptReconstructor` |
| `dailyOsSetupSheetLauncherProvider` | the inference-setup sheet opener | the agent internals "current setup" row |

The dependency therefore points from the owning feature *inward* to the runtime,
never back out. That direction is enforced by a test
(`test/architecture/feature_import_direction_test.dart`), because it was
previously violated: `AgentDomainEntity` itself imported Daily OS domain models,
making the two features a cycle. The shared day vocabulary those variants need
now lives in [`lib/classes/`](../../domain/) instead.

A registry left un-overridden fails silently rather than loudly — an unregistered
kind falls through to the task-agent workflow, and an unrenderable wrap splices
its log verbatim — so the composition-root registrations are pinned by
`test/app_bootstrap_test.dart` (the `agent runtime registrations` group).

**Every kind keeps its private notes through one contract**,
[`agent_observations.dart`](../../../lib/features/agents/workflow/agent_observations.dart):
the task, project, event, day and relationship agents declare their
`record_observations`-style tool with `recordObservationsParameters` (a
non-empty list of `{text, priority?, category?}` objects, closed to other
properties, enums taken from the model) and parse it with
`parseRecordObservations`, which refuses an empty or all-blank call so the model
resends real notes. All of them — the goal agent too, whose one-note
`record_goal_observation` tool keeps its own contract — write through
`persistAgentObservations` (ids derived from the agent, run and position, so a
retried transaction rewrites rather than duplicates) and read back through
`recallAgentObservations`: the newest N in one batched payload read, newest
first, with id, time, text, priority and category; an unreadable note is left
out rather than shown as a placeholder, and a failed payload read recalls
nothing instead of failing the wake. Each agent keeps its own lookback and
rendering — the task agent's critical self-review section and chronological
journal, the day agent's fetch-40/keep-20 chronological replay, the goal
agent's FACTS list.

**The wake plumbing around the conversation is shared too**, so a fix lands in
every kind at once:

- [`resolveAgentTemplateContext`](../../../lib/features/agents/workflow/agent_template_context.dart)
  resolves the agent's template, its active version and the template's soul.
  It is null when there is no template or no active version, and it throws on
  a broken soul chain.
- [`persistWakeTokenUsage`](../../../lib/features/agents/workflow/wake_token_usage.dart)
  skips empty usage and writes one row per reported pass, attributed to
  the template when present. Dispatched continuations and retries count
  toward the main pass. The task report editor retains its own model and usage,
  including repair attempts. A failed write never fails or repeats the wake.
  [`AgentTokenUsageSummary`](../../../lib/features/agents/model/agent_token_usage.dart)
  combines all reported token totals. The cache hit rate divides reported
  cached tokens by input tokens from those same measured rows, including
  explicit misses. The usage table shows a dash for unknown cache data.
  Historical rows need no backfill.
- `ConversationManager.finalAssistantContent` (in
  [`conversation_manager.dart`](../../../lib/features/ai/conversation/conversation_manager.dart))
  is what the model last *said*. It skips tool-call-only turns whether the
  provider encodes their content as null or as an empty string.
- `AgentToolDefinition.toChatCompletionTool()` puts a declared tool on the wire
  unchanged. The task agent's tool surface is the one that rewrites
  descriptions and schemas first.
- The goal and relationship agents' failure paths share
  [`agent_wake_recovery.dart`](../../../lib/features/agents/workflow/agent_wake_recovery.dart).
  `isInteractiveReplyCommitted` checks for this run's `reply_to_user` carrier,
  so a turn already answered is not answered again on retry.
  `rearmConsumedEscalation` re-arms a consumed escalation pending at a later
  instant, with `updatedAt` kept at the moment of the rewrite even when the
  retry is deferred.
- Progress lines go through `AgentErrorLogging.logInfo`, beside `logError`.
- Every workflow deletes its in-memory conversation in a `finally`, because
  the repository's conversation map lives as long as the app.

**There is no persisted `meta_improver` kind.** A meta-improver is a
`template_improver` whose `recursionDepth > 0`. `recursionDepth` and the ritual
cadence `feedbackWindowDays` live on `AgentConfig` — configuration set at
creation, not mutable state — with a fallback to the legacy `AgentSlots` fields
for agents created before the re-home.

# Lifecycle

![Lifecycle](diagrams/overview-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Active"]}
  [*] --> Active: AgentService.createAgent()
  Active --> Dormant: pauseAgent()
  Dormant --> Active: resumeAgent() + runtime restore
  Active --> Destroyed: destroyAgent()
  Dormant --> Destroyed: destroyAgent()
  Destroyed --> [*]: optional local-only deleteAgent()
  Active --> [*]: deleteAgent() — destroys first
  Dormant --> [*]: deleteAgent() — destroys first
```

</details>

`pauseAgent()` also halts the agent in the orchestrator: a running wake is
aborted and queued wakes are dropped.

Resuming from `AgentControls` re-reads the persisted identity after
`resumeAgent()` and restores only what that row says: an agent that is still
`active` gets its task/project subscriptions back through
`TaskAgentService.restoreSubscriptionsForAgent`, and the identity is then
offered to every `AgentRuntimeMaintenance.onIdentityReceived` contributor, the
same hook the sync processor uses. That is how a goal or relationship agent —
kinds this feature does not import — listens to its signals again without a
restart. A resume that finds no agent restores nothing.

The enum also carries `created`, but current creation services instantiate
agents directly in `active`, so that value exists in the model without a normal
service path reaching it.

# Startup

`agentInitializationProvider` runs unconditionally at app start:

![Startup](diagrams/overview-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Start"]}
  Init["agentInitializationProvider"]
  Init --> Sync["agentSyncAttachmentProvider: attachRepository, then attachRuntime<br/>(only if SyncEventProcessor is registered)"]
  Sync --> Abandon["AgentRepository.abandonOrphanedWakeRuns()<br/>stale `running` rows → `abandoned`"]
  Init --> Wire["Assign one WakeOrchestrator.wakeExecutor<br/>that routes by agent kind"]
  Init --> Start["WakeOrchestrator.start(localUpdateStream)"]
  Init --> Sched["ScheduledWakeManager.start() — hourly poll"]
  Init --> Activity["ProjectActivityMonitor.start()"]
  Init --> Seed["Seed templates, profiles, souls<br/>(skills are built-in code, not seeded)"]
  Init --> Restore["Bulk-restore subscriptions and deferred wakes"]
  Restore -->|service snapshot failure| Abort["Fail initialization for retry<br/>one agentRuntime diagnostic"]
  Restore --> Intents["WakeOrchestrator.restoreWakeIntents()"]
  Init --> Resume["Resume interrupted change-set confirmations<br/>(task, project, event; failures contained)"]
  Init --> Sweep["AgentRetentionService.sweep() — not awaited"]
```

</details>

The diagram keeps to the steps a reader needs; `agent_providers.dart` also
wires project-slot refusals and the wake coordinator, and runs the seed
tombstone migration before seeding.

**Initialization stops and restarts; the orchestrator lives on.**
`agentInitializationProvider` watches the runtime providers, so it rebuilds
when one changes — at startup it does — and its disposal calls
`WakeOrchestrator.stop()` before the rebuild calls `start()` on the same
instance. `stop()` therefore only pauses listening and timers; it leaves
`runCompletions` open. Only `dispose()`, which `wakeOrchestratorProvider`
calls when the instance itself is discarded, closes it. Closing it on `stop()`
made every chat that waits on a run's completion (the front agent's, a goal's,
a person's) report a failed send at once after such a rebuild, while the wake
still ran and its reply landed later.

`ScheduledWakeManager` polls hourly for **both** due `scheduledWakeAt` state
values and due `ScheduledWakeEntity` records — the Daily OS planner's day-scoped
pre-warms (ADR 0022) and digest, project update slots, goal and relationship
escalations, and goal chat recovery. A project agent's legacy state-level
`scheduledWakeAt` is retired without firing.

Hourly is the coarse net, not the resolution. Both queries filter to what is
*already* due, so every pass ends by arming a one-shot re-check for the
nearest pending `ScheduledWakeEntity` due within the poll interval
(`_armNextDeadlineRecheck`) — one due later is left to the hourly tick, which
re-arms as the deadline comes closer, and a state-level `scheduledWakeAt` gets
no re-check. Without it a record due two minutes
from now waited up to an hour for the next tick, which is what a relationship
briefing's settle window does: it defers the refresh by two minutes on
purpose. The one timer serves every caller, so the **earliest** target wins —
a lease lapsing in ten seconds is never pushed out by a deadline armed for
two minutes' time.

Every pass — the hourly tick, the settle re-checks and a caller's
`requestCheck()` — runs in the zone `start()` was called in. A pass is
un-awaited and queries the agent database across many awaits, and drift routes
each query to the transaction executor of the zone it is issued in; a pass
started from inside a `runInTransaction` zone (a Phase A nudging right after a
write it has not yet committed) would otherwise have its later queries land on
that closed transaction and fail every before-scan hook at once. Callers should
still nudge only after their transaction has committed — the zone is the
backstop, not the contract.

Restoration turns a persisted `nextWakeAt` back into an in-memory `WakeJob`:
future deadlines re-arm the deferred drain timer, overdue deadlines enqueue
immediately and clear the persisted marker. A completed subscription wake only
writes a new `nextWakeAt` when follow-up work is still queued, so the wake
surfaces show pending work rather than a cooldown with nothing left to run.

The startup coordinator invokes task restoration, every
`AgentRuntimeMaintenance` contributor's restoration (day, goal, relationship)
and project restoration in parallel, then `restoreWakeIntents()`. Each service
bulk-loads its own inputs before entering its own per-agent loop: task and
project services load states and typed links, while the day service loads
states after discarding identities with no valid day context. **Event agents
have no startup restoration:** their direct-edit subscription is registered only
when the agent is created, and resuming one from `AgentControls` does not
re-register it either, so after a restart an event agent wakes only on
reanalysis. There is no
cross-service snapshot barrier, so one service may already have restored agents
when another service's preload fails. The coordinator records one
`agentRuntime` error and rethrows, keeping initialization failed and eligible
for retry instead of treating partial restoration as success. Re-running the
pass is safe because runtime subscription registration is idempotent. Failures
in in-memory subscription or wake registration after a successful service
snapshot remain isolated to the affected agent by a per-agent try/catch; the
project loop still re-reads each identity, retires legacy deadlines and arms
its update slot inside it.

Remote `agent_project` links are reconciled live as well as at startup. The
sync processor installs or removes the direct-project subscription when the
link changes and also queries existing links when a project-agent identity
arrives, so either sync ordering closes the snapshot-to-live-update gap.

**Skills are not seeded.** They live as code in
`lib/features/ai/skills/built_in_skills.dart` and are read from
`skillRegistryProvider` at runtime.

# Concepts

* [Wake orchestration](wake-orchestration.md) - how a change becomes a wake, and the three failure modes the design defends against.
* [Memory and compaction](memory-and-compaction.md) - the append-only input log, summary checkpoints, the prompt prefix invariant, and fork healing.
* [Task agents](task-agents.md) - the primary workflow: inference setup, automation, tool policy, proposals and confirmation.
* [Project and event agents](project-and-event-agents.md) - the digest-shaped and recap-shaped variants.
* [Templates, souls and evolution](templates-souls-evolution.md) - what an agent does versus who it is, and how both evolve.
* [Persistence and sync](persistence-and-sync.md) - the `agent.sqlite` entity and link model, plus what syncs and what stays local.
* [Projection kernel](projection.md) - the pure fold under the agent log, and the permutation-invariance proof that makes replay order irrelevant.
* [Scoped query conversations](query-chat.md) - isolated discovery, quotes, multi-chat persistence and privacy.
* [Chat input and reasoning](chat-input-and-reasoning.md) - the shared voice recorder, waveform and reasoning disclosure.
* [UI surfaces](ui-surfaces.md) - the AI summary card, internals panel, settings tabs and sidebar.

# Code reading guide

For the implementation path with the best signal-to-noise ratio:

1. `state/agent_providers.dart`
2. `wake/wake_orchestrator.dart`
3. `wake/wake_queue.dart`
4. `wake/wake_runner.dart`
5. `workflow/task_agent_workflow.dart`
6. `workflow/task_agent_strategy.dart`
7. `service/change_set_confirmation_service.dart`
8. `workflow/project_agent_workflow.dart`
9. `workflow/template_evolution_workflow.dart`
10. `workflow/improver_agent_workflow.dart`
11. `sync/agent_sync_service.dart`

Continue into [the AI feature](../ai/) for the inference stack these workflows
call.

# Known gap

**Profile-aware compaction watermarks.** Trigger and retain thresholds are
global 50k/20k defaults rather than derived from the resolved model's context
window and local-versus-hosted inference. The `budget` and `retainTokens`
parameters of `AgentWakeMemory.compactAndAssemble` are the seam.
