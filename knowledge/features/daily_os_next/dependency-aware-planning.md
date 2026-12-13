---
type: Feature Module
title: Dependency-aware planning
description: How typed `blocks` links reach the planner through three carriers and the prompt rules gated on the same field, without changing a dependency-free prompt by a single byte.
resource: ../../../lib/features/tasks/repository/task_dependency_resolver.dart
tags: [daily-os, dependencies, planning, adr-0043]
status: stable
generated: { by: claude-code/fable-5.1, at: 2026-10-27T01:00:00Z }
stale_after: 2027-02-01
sources:
  - id: resolver
    resource: ../../../lib/features/tasks/repository/task_dependency_resolver.dart
    title: TaskDependencyResolver
    last_modified: 2026-10-04
  - id: prompt-builder
    resource: ../../../lib/features/daily_os_next/agents/workflow/day_agent_prompt_builder.dart
    title: Prompt gates
    last_modified: 2026-10-06
  - id: decided-task-ref
    resource: ../../../lib/features/daily_os_next/agents/domain/day_agent_reconcile_models.dart
    title: DecidedTaskRef — status + blockedBy projection
    last_modified: 2026-10-04
  - id: plan-editor
    resource: ../../../lib/features/daily_os_next/agents/service/day_agent_plan_editor.dart
    title: hydrateDecidedTasks — batched blocker resolution
    last_modified: 2026-10-04
  - id: adr-0042
    resource: ../../../docs/adr/0042-typed-task-relationship-links.md
    title: ADR 0042 — Typed task relationship links
    last_modified: 2026-07-24
  - id: adr-0043
    resource: ../../../docs/adr/0043-dependency-aware-planning.md
    title: ADR 0043 — Dependency-aware planning
    last_modified: 2026-07-24
---

ADR 0042 gives tasks typed `blocks` links. This concept covers how the day-agent
planning surfaces consume that substrate, per ADR 0043.

![dependency aware planning](diagrams/dependency-aware-planning-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["DR"]}
  BL["blocks edges (linked_entries)"] --> DR["TaskDependencyResolver<br/>links + blocker statuses"]
  DR --> Corpus["DayAgentCorpusService<br/>blockedBy annotation<br/>renders inside capture only"]
  DR --> Decided["DecidedTaskRef<br/>status + blockedBy<br/>every drafting wake"]
  DR --> Rules["day_agent_prompt_builder<br/>blocked-work + digest rules"]
  Corpus --> Prompt["wake prompt"]
  Decided --> Prompt
  Rules --> Prompt
```

</details>

# The resolver

`TaskDependencyResolver` answers "which of these task ids are blocked, and by
what" in **two bounded batch queries** — one type-scoped `blocks`-link fetch, one
batch status load for the distinct blocker ids — plus, for the cycle flag
(ADR 0106), `findBlockersInCycle`, which walks outward one entity load and one
link fetch per hop until no new task is reached. Never per-task fan-out, always
one call against the whole id set, mirroring the batch-read discipline used by
the week-context service.

It is **independent of, and not shared code with**, the task feature's own
`TaskBlockersController` (single-task, UI-facing, autoDispose-Riverpod-backed).
The resolver is stateless, plain Dart, and batch-shaped for a corpus of up to
`maxCorpusTasks` ids.

## Serialization differs from the human-facing chip, on purpose

| Case | Corpus (model-facing) | Task detail header (human-facing) |
|------|----------------------|-----------------------------------|
| Blocker resolves to a task that still holds (not deleted, `DONE` or `REJECTED` — `blockerReleases` is false) | Serializes with title, status and **its own `categoryId`** | Tappable chip |
| Blocker link whose target cannot be loaded (a sync gap), or whose target lies outside the caller's `allowedCategoryIds` | `{"taskId": "<id>"}` with no `title`/`status`/`categoryId`, the `cycle` flag kept — **still a non-empty `blockedBy` entry** | A bare untappable "Blocker not synced yet" pill ("Blocked in a cycle" only when the cycle's blockers are also unresolved) |
| Blocker the task blocks in turn (a cycle two devices closed, ADR 0106) | The blocker gains `"cycle": true` | "Blocked in a cycle" |

The blocker's own `categoryId` is carried because the rule tells the model to
schedule that blocker, and `draft_day_plan` requires a `categoryId` on every
block. On a capture-less wake the nested blocker object is the model's *only*
description of it — there is no corpus row to read a category from. A block
that names a `taskId` is now filed under that task's category regardless of
what the model wrote (`categoryForPlannedBlock` in the plan parser, and the
same rule in the plan diff), so the carried category matters for blocks the
model places *without* a `taskId`; the rationale comment in
`task_dependency_resolver.dart` still describes the older independent
validation.

The corpus keeps the entry so "still blocked" is never silently downgraded to
"ready" just because the blocker has not synced yet. A bare id is a usable token
for a model; for a human it is not.

# One field drives everything

`dependencyResolver` is a **single nullable field** on `DayAgentWorkflow`, threaded
into **three** carriers of the blocked-work data, so that every wake carrying the
rules below also carries data they can apply to:

| Carrier | Assembled in (`agents/workflow/day_agent_planning_context.dart`) | Covers |
|---------|--------------|--------|
| `DayAgentCorpusService.buildTaskCorpusSnapshot` | `_captureContext` | corpus rows — wakes with a capture only (the corpus lives inside `<capture>`) |
| `DayAgentPlanService.hydrateDecidedTasks` → `DecidedTaskRef` | `_draftingContext` | tasks the user approved for placement, on **every** drafting wake (the ref also carries `estimateMinutes`, resolver or not) |
| `resolvePlannedTaskStates` → `drafting.baselinePlan.blocks[]` | `_baselineTaskStates` | tasks an **earlier draft** already scheduled |

That one field drives the annotation on all three paths and the prompt gates below, so
they **can never drift out of sync** — there is no separate "is this feature on"
flag.

## Why three carriers

The corpus alone was not enough, and the eval proved it. `<capture>` is absent on
a drafting wake with no capture — a scheduled pre-warm, or a plan-my-day trigger
on its own — so the rules arrived describing a `status` and `blockedBy` the model
was never shown. The `blockedWithoutCorpus` scenario failed `blockerBeforeBlocked`
on **every sample of every model** while its capture-carrying twin `blockedChain`
passed every one; after `DecidedTaskRef` gained the fields, both models stopped
placing the blocked leaf. See [evaluation](evaluation.md).

`DecidedTaskRef` serializes `status` (`toDbString`, e.g. `OPEN`, `BLOCKED`) and
`blockedBy` in exactly the spelling `DayAgentCorpusService.buildTaskCorpusSnapshot` uses, so the rule
reads the same against either carrier. Resolution is one batched
`resolveBlockedStatus` call per wake, keyed by the ids that survive category
filtering, and skipped entirely when none do.

The third carrier exists because a re-draft **replaces the whole block list**,
so the model re-affirms every baseline block — including one whose task became
blocked *after* that draft was written. Such a task is in neither `decidedTasks`
(the user did not approve it this wake) nor, on a capture-less wake, the corpus.
Folding it into `decidedTasks` would be wrong: the prompt defines that list as
tasks the *user* approved for placement, and a block the agent drafted earlier is
not that. So the annotation lands on the block. Baseline ids already resolved as
decided tasks are skipped, so the common re-draft costs no extra query.

It projects **`status` as well as `blockedBy`**, because ADR 0043's predicate is
a *union* — blocked means `"status": "BLOCKED"` **or** a non-empty `blockedBy` —
and the two halves come from different places. `TaskDependencyResolver` reports
only link-derived blockers, so a task a user marked blocked by hand has none at
all and would be invisible if blockers were the only thing projected. Entries
exist only for tasks that are actually blocked, so an ordinary re-draft of
unblocked work adds nothing.

**Everything is omitted rather than emitted empty**, on all three carriers: no
`blockedBy` when the resolver is null, no `blockedBy` key on an unblocked task
or block; `DecidedTaskRef` and baseline blocks also drop `status` without a
resolver, while a corpus row always carries its `status`. The same field gates the rules below, so a wake without
a resolver gets no rule *and* no annotation, and its prompt stays byte-identical
to pre-ADR-0043. An empty array would spend prompt bytes to say nothing and break
the prefix cache for it.

`day_agent_prompt_builder.dart` gates two prompt-contract additions on the same
field, both rendering the empty string when it is null — so a wake with no
resolver produces a **byte-identical** prompt to pre-ADR-0043, preserving the
prefix cache:

- **Blocked-work rules**, appended after the Refine rules for any planning
  wake (`isPlanningWake`: everything that is neither a capture nor a digest
  wake — drafting, refine, general and scheduled planning). A task is "blocked for planning" when *this wake shows it* with
  `"status": "BLOCKED"` (self-declared, ADR 0042 §4) **or** a non-empty
  `blockedBy` (computed) — wherever that appears: a corpus row, a
  `drafting.decidedTasks` entry, or a `drafting.baselinePlan` block. The rule
  names all three carriers deliberately; phrased against corpus rows alone it
  described nothing on a capture-less wake, which is the wake it most needed to
  govern. Place it only if the same plan schedules its blocker earlier the same
  day, or the block's `reason` explicitly names the blocker and why the work can
  proceed anyway.
- **The no-exception case**, stated rather than left to inference: when a task
  is shown as blocked but *what it is waiting on* was not shown, neither
  exception is reachable — one-hop resolution never renders the `blockedBy` of a
  task reached only as somebody else's blocker. The rule tells the model to
  leave such a task out rather than schedule work that cannot start, saying why
  in another block's `reason` or, when nothing else is placed, in a lone
  `buffer` block's `note` (an open-window draft cannot be empty). Preferring
  to place the blocker of a decided task still holds, unless that blocker is
  itself shown as blocked, in which case the same rule applies to it.
- **The cycle case**: a blocker marked `"cycle": true` is blocked by the task it
  blocks, so scheduling either first unblocks nothing. The rule tells the model
  to place neither on the strength of the other and to say in a `reason` that
  they block each other, so the user can close one or remove a link
  ([relationships](../tasks/relationships.md#cycles-guarded-on-one-device-reported-across-devices)).
- **A digest-rule bullet**, appended to the digest rules on coordinator digest
  wakes only (`directiveService` still gates the `<digest>` data, not this
  rule): a directive
  commitment on blocked-for-planning work should target the blocker instead, or
  name the blocker in an attention note so the per-day agent inherits the
  dependency context from the directive itself.

# Why the corpus annotates rather than filters

Capture matching (`match_to_corpus`) needs blocked tasks to stay matchable, so the
corpus never excludes anything. A row for a task with a live `blocks` link gains a
`blockedBy` array; a row with none gains **no extra key at all**.

See [wake context](wake-prompt.md) for where the corpus sits in the prompt, and
the tasks feature for the typed-link substrate itself.
