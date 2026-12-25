---
type: Feature Module
title: Projection kernel
description: "A pure, deterministic fold over an event *set* — proving that projected state is the same regardless of arrival order or branching."
resource: ../../../lib/features/agents/projection
tags: [agents, projection, determinism, convergence]
status: stable
generated: { by: claude-code/sonnet-5.6, at: 2026-12-25T13:45:52Z }
stale_after: 2027-03-13
sources:
  - id: sync-service
    resource: ../../../lib/features/agents/sync/agent_sync_service.dart
    title: reconciledAgentState and head recovery
    last_modified: 2026-12-05
  - id: spec-message-log
    resource: ../../../specs/tla/AgentMessageLog.tla
    title: TLA+ model of the message DAG
    last_modified: 2026-09-24
  - id: adr-0071
    resource: ../../../docs/adr/0071-model-checked-agent-message-log.md
    title: ADR 0071 — Model-checked agent message log and compaction
    last_modified: 2026-09-24
  - id: message-dag
    resource: ../../../lib/features/agents/sync/agent_message_dag.dart
    title: AgentMessageDag — head order and tip walks over the local message DAG
    last_modified: 2026-12-05
  - id: adr-0076
    resource: ../../../docs/adr/0076-model-checked-agent-head.md
    title: ADR 0076 — The agent head is a register over the message DAG
    last_modified: 2026-09-24
  - id: src
    resource: ../../../lib/features/agents/projection
    title: Projection kernel source
    last_modified: 2026-12-12
---

A **pure, deterministic** projection over an event-set view of the agent log:
given a *set* of agent events, produce a canonical linear order and fold it into
derived state.

The thesis it proves:

> The same event set yields equal projected state regardless of arrival order or
> branching.

**If that permutation-invariance holds, the "log is the agent / convergent DAG"
design is real** — which is why this exists as its own testable kernel rather than
as logic scattered through the wake path.

![projection](diagrams/projection-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Kahn"]}
  subgraph Inputs["The same event set, two arrival orders"]
    A["Device A received: e3, e1, e2"]
    B["Device B received: e1, e2, e3"]
  end

  A --> CO["canonicalOrder(events)"]
  B --> CO

  CO --> Dup{"two distinct events<br/>share an id?"}
  Dup -->|yes| DupEx["throw DuplicateEventIdException"]
  Dup -->|no| Kahn["Kahn topological sort over causalParents<br/>ready set ordered by (hostId, id)"]

  Kahn --> Stuck{"every event emitted?"}
  Stuck -->|no — edges form a cycle| CycEx["throw ProjectionCycleException"]
  Stuck -->|yes| Ordered["one canonical linear extension"]

  Ordered --> Fold["project(ordered)"]
  Fold --> Result["AgentProjection<br/>headIds · latestReportId · danglingParentIds"]

  Result --> Equal(["Both devices compute an equal AgentProjection"])
```

</details>

Three properties of that pipeline carry the whole design:

- **The tie-break is total.** Among events whose present parents are all emitted,
  the smallest `(hostId, id)` goes next — so concurrent branches, which the partial
  order leaves genuinely unordered, still linearise identically everywhere.
- **A dangling parent is not an error.** A `causalParents` id that is absent from
  the input — a partial sync window, or a parent compacted away — imposes no edge,
  so the event is treated as a root and the id is reported in
  `danglingParentIds`. It never throws.
- **The fold reads only structure.** `headIds`, `latestReportId` and
  `danglingParentIds` come from event ids, `kind` and the parent graph — never
  from vector clocks or wall-clock time. Nothing in the output can depend on when
  an event happened to arrive.

It is the foundation under [state-as-projection and fork
healing](memory-and-compaction.md): multi-head tolerance is only safe if
the fold cannot depend on which head arrived first.

Over an agent's whole message log it has two production callers:
`ForkHealer.maybeHealFork`, and `AgentSyncService._recoverHead`, which picks the
head an append chains off while the synced head pointer is unset (ADR 0071).
Both depend on the log staying acyclic — on a cycle `canonicalOrder` throws, the
healer skips the agent and the recovery starts a new root. That the append,
join and sync paths keep it acyclic, and every `msgprev-<id>` bound to one
parent, is model-checked in `specs/tla/AgentMessageLog.tla`.

The head pointer a set head appends from is kept moving forward without the
projection. `AgentMessageDag` walks the same edges forward from one head —
the `messagePrev` edges of present, live rows, which is all the fold sees —
to order two synced heads before a state merge and to advance a pointer that
trails the log to a tip before an append (ADR 0076). A walk from a head that
is still a tip reads one batch of links and stops, so an append pays one
indexed query for it.

# Above the kernel: `DerivedAgentState`

The kernel is deliberately small. `DerivedAgentState` (`derived_agent_state.dart`)
is the **storage-coupled composite** built on top of it, and the fold **is** on the
wake critical path today:

`AgentSyncService.reconciledAgentState` — called at the start of every task,
project, event, improver and day-agent wake — loads the `system` messages (milestone markers among them)
and the agent's outbound links, runs `reconcileAgentState` (which calls
`deriveAgentState`) over the cached row, and returns the reconciled value. So a
watermark or active slot the cache lost to last-writer-wins under a partition
**self-heals before the agent decides anything**, and the healed row is persisted
only when something actually diverged.

Three boundaries make that precise:

- **The reconcile is not a blind "log wins".** Watermarks take `max(derived,
  cache)` because they are monotonic; active slots take `derived ?? cache`. Fields
  the log does not own — `recentHeadMessageId`, the G-counters, device-local
  scheduling — stay on the cache by construction.
- **Only the wake path reads this way.** UI and service reads stay on the raw cache
  via `AgentRepository.getAgentState`, which is eventual and self-healing.
- **It loads markers, not the whole log — but it is not free.**
  `getMessagesByKind(agentId, system)` passes no limit, and a milestone marker is
  appended on every completed wake (plus retractions, fork joins and the task
  agent's system-prompt row on each of its wakes), so the read and the fold **grow with the number of wakes**. Far smaller than the full message
  log, and still linear in history — worth knowing before adding work to this path.

The wake's fold sees no `messagePrev` edges — `getLinksFrom(agentId)` returns the
agent's own links, and those edges start at message ids — so a cycle synced from
a peer cannot reach it. Should the fold throw anyway, the wake falls back to the
cached row and logs, rather than aborting.

One piece of history worth knowing, because it misled this concept twice: the
composite's header used to read *"drives no production read; B6 flips reads onto
this fold"* — a sentence that outlived the cutover it predicted. It now describes
the shipped state, and `agent_sync_service.dart` remains the authority for the read
path:

- It calls `project(canonicalOrder(...))` for the structural part — heads and the
  latest report, neither of which the reconcile reads (and the message log holds
  no report events, so `latestReportId` is null here) — and aggregates the rest
  **directly off the messages and links**:
  milestone watermarks as `max(createdAt)`, active slots from the agent's
  association links.
- Every field is a pure function of the log's *set*, so the convergence property
  the kernel proves extends to the composite: two devices holding the same
  messages and links derive an equal state regardless of arrival order. That is
  the guarantee **the mutable cache cannot make** under last-write-wins.

The projection is plain Dart with no I/O, so it can be exercised with property
tests over shuffled event sets — the only honest way to test a claim about
permutation invariance.
