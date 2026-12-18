---
type: Feature Module
title: Day-agent wake context and prompt
description: Tagged plaintext sections ordered stable-to-volatile for prefix caching, the bounded task corpus, two knowledge tiers, week context, and author-time memory links.
resource: ../../../lib/features/daily_os_next/agents/prompt/day_agent_prompt_sections.dart
tags: [daily-os, prompt, context, prefix-cache, memory]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-12-18T22:00:00Z }
stale_after: 2027-02-01
sources:
  - id: wake-trace
    resource: ../../../lib/features/daily_os_next/agents/workflow/day_agent_wake_trace.dart
    title: Per-wake step, turn and tool-call trace
    last_modified: 2026-11-03
  - id: wake-progress
    resource: ../../../lib/features/daily_os_next/agents/domain/day_agent_wake_progress.dart
    title: Live wake progress and the in-memory bus
    last_modified: 2026-11-03
  - id: tracing-inference
    resource: ../../../lib/features/daily_os_next/agents/workflow/day_agent_tracing_inference_repository.dart
    title: Provider-turn timing decorator
    last_modified: 2026-11-03
  - id: system-prompt
    resource: ../../../lib/features/daily_os_next/agents/workflow/day_agent_prompt_builder.dart
    title: Mode-specific system prompt and tool gating
    last_modified: 2026-10-06
  - id: inference-boundaries
    resource: ../../../lib/features/daily_os_next/agents/workflow/day_agent_workflow_models.dart
    title: Per-mode inference deadlines and output ceilings
    last_modified: 2026-12-18
  - id: sections
    resource: ../../../lib/features/daily_os_next/agents/prompt/day_agent_prompt_sections.dart
    title: Prompt section tags
    last_modified: 2026-10-03
  - id: week-context
    resource: ../../../lib/features/daily_os_next/agents/domain/week_context.dart
    title: Week-context renderer
    last_modified: 2026-10-04
  - id: memory-links
    resource: ../../../lib/features/agents/memory/memory_links.dart
    title: Author-time memory links
    last_modified: 2026-10-18
  - id: adr-0028
    resource: ../../../docs/adr/0028-tagged-plaintext-payload-and-day-summaries.md
    title: ADR 0028 — Tagged plaintext payload and day summaries
    last_modified: 2026-06-11
  - id: adr-0026
    resource: ../../../docs/adr/0026-author-time-memory-links.md
    title: ADR 0026 — Author-time memory links
    last_modified: 2026-06-09
---

# The system prompt matches the wake mode

The tool capability list is generated from the same `_isToolEnabled` decision
that builds the API tool schema. A wake is therefore never told about a tool it
cannot call.

Mode-specific behavioral prose follows the same boundary:

| Wake | System-prompt contract |
|---|---|
| Capture submitted | Capture matching rules, the dense-capture example, and the terminal `parse_capture_to_items` rule |
| Drafting | Planning and drafting rules, the overcommit example, and the terminal `draft_day_plan` rule |
| Refine | Planning and refine rules (and, with a dependency resolver, the blocked-work rules, as on every planning wake); no capture or full-draft contract |
| Coordinator digest | Digest, week-context, memory rules and the planning defaults; no capture or plan-mutation contract |
| General planning | Planning plus the configured week/memory capabilities, and the blocked-work rules with a resolver |

Capture omits memory prose and planning defaults, and drafting omits memory
prose (no memory tool is enabled on it) but keeps the planning defaults — the
gate is `isPlanningWake || isDigestWake` — when those tools or values cannot
affect the single terminal artifact. This is
both a correctness boundary and a latency boundary: an instruction-dense draft
wake no longer spends turns on capture parsing, reconcile, pattern summaries,
or memory work that its schema does not expose.

The durable outbox's internal
`processing_job:<jobId>@<requestedAtMicros>` trigger participates in wake
context and idempotency but is filtered out of `<trigger_tokens>` before the
user message is rendered. Status tools return only a model-safe acknowledgement,
not the internal event id derived from this scope. It is workflow provenance,
not model context.

One mode-specific inference deadline starts when the first provider stream is
subscribed, after local prompt/tool setup, and is shared by every provider turn
in that wake. Tool continuations and a forced terminal-tool retry receive only
the time remaining in the original budget; streamed reasoning never resets it.

Every provider turn also receives a mode-specific output ceiling:

| Wake | Maximum completion tokens | On a reasoning model |
|---|---:|---:|
| Capture parse | 4,096 | 4,096 |
| Day draft | 8,192 | 32,768 |
| Planning chat | 8,192 | 32,768 |
| Refine | 4,096 | 4,096 |
| Coordinator digest | 16,384 | 16,384 |
| Other day-agent wake | 4,096 | 4,096 |

The draft and chat ceilings are larger because a draft or chat turn can
serialize the complete block list. A reasoning model (`isReasoningModel` on its
row) gets 32,768 for both, because its reasoning counts against the ceiling.
Mistral 5 Nano reasoned 7–8k tokens on a first chat turn at `low` and failed
about one chat in three at 8,192. The wake's deadline (90 s for chat, the
user's draft deadline) still bounds how long such a turn can take. Digests receive extra headroom after repeated truncation at the
previous ceiling. The others produce smaller artifacts. These are injected through
`DayAgentOutputTokenBudgetPolicy`, then clamped around the resolved provider
repository by `DayAgentOutputTokenBudgetPolicy.ceilingFor`. A lower
`AiConfigModel.maxCompletionTokens` on the selected thinking model further
reduces the ceiling; callers can request less but cannot bypass
either maximum.

When reported effective completion usage exceeds 4,096 tokens, the wrapper logs
one `outputBudget` entry in `agentWorkflow` per provider turn. It records the
wake kind, peak completion and reasoning counts, effective total, threshold, and
applied ceiling, without response content. Gemini reasoning is added to its
completion count; OpenAI-compatible totals already include it. Duplicate usage
chunks are not summed, and a later stream failure still logs any reported peak.
The usual domain logging flag controls these diagnostic entries.

A response ending with `finish_reason: length` is truncated. Providers that omit
that reason are treated the same when reported completion usage reaches the
ceiling. The wrapper forwards all chunks but throws after the stream ends,
**before `ConversationRepository` dispatches buffered tool calls**. A parseable
but incomplete plan therefore cannot be persisted. The durable job classifies
this as provider work and retries; after the normal attempt limit it becomes a
deterministic failure rather than retrying forever. Cancel errors from a detached
HTTP request are absorbed during timeout teardown because the classified timeout
has already crossed the durable-job boundary.

# The wake trace

Every wake records where its time goes. `DayAgentWakeTrace` is started once the
wake's day resolves and finished by `execute` on every exit; the workflow moves
it between steps, `DayAgentTracingInferenceRepository` — outermost in the
repository chain, so a turn cut by the deadline or the output ceiling is
recorded as failed with the time it really ran — reports each provider turn
(time to first chunk, duration, prompt/completion/reasoning tokens), and the
strategy's tool dispatch is wrapped in `traceTool`.

![The wake trace](diagrams/wake-prompt-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["callingModel"]}
  [*] --> preparingContext: day resolved
  preparingContext --> compactingMemory: profile and model resolved
  compactingMemory --> assemblingPrompt: log folded and assembled
  assemblingPrompt --> callingModel: provider stream subscribed
  callingModel --> runningTool: model called a tool
  runningTool --> callingModel: next provider turn
  callingModel --> saving: conversation done
  runningTool --> saving: terminal tool persisted
  saving --> completed
  preparingContext --> failed
  compactingMemory --> failed
  assemblingPrompt --> failed
  callingModel --> failed: deadline, ceiling or provider error
  runningTool --> failed
  saving --> failed
  completed --> [*]
  failed --> [*]
```

</details>

Each change is published to `DayAgentWakeProgressBus`, an in-memory,
device-local fan-out keyed by day id that the drafting screen reads. Nothing in
it is persisted or synced, and it carries names, counts and durations only. On
finish the trace logs one `agentWorkflow` / `wakeTrace` line:

```text
wake trace: ok run=[id:…] kind=draft model=deepseek-v4-1-flash-1017 totalMs=5202
stepsMs={preparingContext=13 compactingMemory=8 assemblingPrompt=82
callingModel=5085 runningTool=10 saving=2} promptChars=2853 tokensIn=4926
tokensOut=1217 turns=1 [#0 ttfc=2473 ms=5079 in=4926 out=1217 reasoning=null]
tools=[draft_day_plan:9ms]
```

That line, taken from a live Mistral run of the `crowdedDay` scenario, is the
first thing to read when a draft is slow: it separates a slow fold, a slow
context load, a slow first token, a long tool loop and a slow save.

A wake that hangs never reaches that line, so the trace also logs the first
entry into each step — `wake step: run=[id:…] day=dayplan-… compactingMemory
after preparingContext=13ms` — and a hung wake's last `wake step` line names the
step it is stuck in. A wake that never starts writes no line at all: the delay
is then before the workflow, in the outbox lane or the wake queue, which the
drafting screen shows as "Waiting for the agent to start".

# The payload is tagged plaintext, not JSON

The user message is a set of `<snake_case>` sections rather than one
`jsonEncode`d map. Tags keep JSON's named sections and boundary integrity while
letting **prose** sections carry real newlines — which weak local models read far
better than newline-escaped run-on strings.

| Shape | Sections | Why |
|-------|----------|-----|
| **Prose** | `day_log`, `knowledge_index`, `knowledge_statements`, scalars | Readability for local models |
| **Pre-rendered prose** | `recent_days`, `week_ahead` | Rendered by the week-context renderer, which sanitizes its own interpolations; `addPreRendered` does not run the shared sanitizer again |
| **JSON inside the tag** | `attention_planning`, `capture`, `day_directive`, `day_entries`, `digest`, `drafting`, `planning_window`, `recent_weeks`, `refine`, `recent_observations`, `trigger_tokens` | Data-shaped and tool-facing — the model copies ids verbatim into tool calls |

**Every interpolation runs through a shared sanitizer** that neutralizes forged
tag boundaries — including the JSON-kept sections, since `jsonEncode` does not
escape `<` or `>`. Single-line interpolations additionally collapse whitespace so
a multi-line value cannot fabricate a section.

# Ordering is stable → volatile

Sections are ordered to maximise the cacheable prompt prefix for local KV-cache
and provider prefix-cache reuse. `DayAgentContextBuilder` appends them in exactly
this order, and a section with no content is **omitted rather than reordered or
emitted empty** — so the bands below always nest the same way:

![Ordering is stable → volatile](diagrams/wake-prompt-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  subgraph Prefix["Byte-stable prefix — reusable across every wake in the day"]
    direction TB
    A1["day_id"] --> A2["plan_date"]
    A2 --> A3["knowledge_index<br/>tier 1 — hook index, scope-independent"]
    A3 --> A4["day_directive<br/>coordinator's ledger, stable within a revision"]
    A4 --> A5["day_log<br/>compacted; the section the wake record splices around"]
    A5 --> A6["day_entries<br/>recording receipts, newest 32, truncation marked"]
  end

  subgraph DayStable["Day-stable"]
    B1["attention_planning<br/>claims and agreements"]
  end

  subgraph PerWake["Per-wake — varies with what this wake touches"]
    direction TB
    C1["knowledge_statements<br/>tier 2 — filtered to this wake's scopes"]
    C1 --> C2["recent_days"]
    C2 --> C3["week_ahead"]
    C3 --> C4["capture | drafting | refine<br/>only the mode that owns the wake"]
    C4 --> C5["recent_weeks · digest<br/>digest wakes only"]
    C5 --> C6["recent_observations<br/>only while no compacted log exists"]
  end

  subgraph Tail["Volatile tail"]
    direction TB
    D1["trigger_tokens<br/>sorted, so set order never churns"] --> D1b["planning_window"]
    D1b --> D2["current_local_time"]
  end

  A6 --> B1 --> C1
  C6 --> D1
```

</details>

Read top to bottom, each band is more volatile than the one above it, and the
cost of a cache miss falls as you descend — which is the whole reason for the
order.

**The two knowledge tiers are split by stability.** The always-on
`knowledge_index` — global and slow-changing — leads the prefix *before* the
large `day_log`, while the scope-filtered `knowledge_statements` vary by which
scopes the wake touches (capture vs drafting vs refine) and therefore trail the
`day_log`. A changing statement set must never evict the much larger `day_log`
prefix behind it.

Week context trails the knowledge statements because the today-so-far line churns
with tracked time. `current_local_time` sits last and lets same-day drafting
distinguish future plan slots from time that has already passed — but it is
**not** what a planning wake builds on. The guard evaluates at tool-execution
time, later than this value by however long the model thought, so the
`planning_window` section immediately before it carries the already-padded floor
(or says the day is closed) and the rules point the model there instead. See
[capture and planning](capture-and-planning.md).

**`day_entries` is a bounded index, not a log.** It carries recording receipts so
a later wake can recover a completed offline check-in immediately — capped at the
newest 32 of however many the day holds, with the omitted count rendered explicitly
rather than silently (see [day entries](#day-entries)). It closes the byte-stable
prefix — five sections precede it, thirteen follow — so a heavy capture day must not
be allowed to inflate it. Anything that grows this section pushes the whole
per-wake band out of cache.

## Prompt-record splice

Once the read flips to the compacted `day_log`, the whole `<day_log>…</day_log>`
section is a pure function of the synced event log. The persisted wake record
therefore stores only the non-derivable head and tail around it (`day-log-section`
wrap), and `WakePromptReconstructor` re-renders the section on demand for the
history UI. Records persisted before the tagged-plaintext conversion used a
`json-day-log-line` wrap and stay decodable. See
[agent memory](../agents/memory-and-compaction.md).

# The task corpus snapshot

`DayAgentCorpusService.buildTaskCorpusSnapshot` produces at most
`maxCorpusTasks` rows: open tasks for the wake's allowed categories plus every
task due on or before the plan date, deduped and capped, projected to
`{taskId, title, status, categoryId, due, estimateMinutes, priority}`.

It serves two masters, and that shapes one rule: capture matching
(`match_to_corpus`) needs blocked tasks to stay matchable, so **the corpus never
excludes anything — it only annotates**. A task with a live `blocks` link gains a
`blockedBy` array; a task with none gains **no extra key at all**, so a
dependency-free plan's corpus stays byte-identical to before, which matters for
prefix caching. See [dependency-aware planning](dependency-aware-planning.md).

The corpus renders **only inside the capture context**, so a wake without a
capture sees only its decided tasks.

# Week context and day summaries

## Facts versus testimony

`<recent_days>` renders one paragraph per day over a rolling last-7-days lookback
plus the plan date:

1. **Facts first** — deterministic, template-rendered planned-versus-recorded
   minutes per category (integer-tenths arithmetic, **never doubles**), named
   block-level misses, plan status, total.
2. **Then the agent's own contemporaneous day summary** as an `Agent note:` line
   — written with `write_day_summary`, also from what the user said in the day
   chat about how the day went.

Facts come exclusively from entities; the note is testimony rendered adjacent for
self-auditing. **On contradiction the facts line wins.**

`<week_ahead>` carries future days `[planDate+1 .. planDate+5]` that have plans,
plus claim deadlines within `[today, today+5)`.

All wording lives in **one** renderer (`agents/domain/week_context.dart`); the
service assembles inputs — one chunked `getEntitiesByIds` for the 29
deterministic plan/summary/tomorrow-note ids, recorded spans via the shared
`logic/recorded_time.dart` core over an end-of-day-bounded calendar query, claims
by visibility window — and is **fail-soft**: a load error logs and the wake
proceeds without the sections.

## Wall-clock day classification

`today := localDay(clock.now())`, **not the wake's workspace day**. Past days
render "Missed:", today renders "(today so far)" / "Still planned:", days after
today render "(upcoming)" — never "Missed:" and never fake "Nothing recorded."
rest-day lines for days that have not happened. A drafting-tomorrow wake
therefore sees tomorrow as upcoming.

## `write_day_summary`

Persists `AgentDomainEntity.daySummary` (`day_agent_summary:<dayId>`) — a keyed
mutable register, upserted in place within its window and preserving `createdAt`.

It is windowed to the **wall clock**: today or yesterday only, independent of the
wake workspace. This is the sole, ADR-governed exception to the workspace-day tool
guard, dispatched before the blanket dayId rejection.

## The workspace-day guard, and the blank id

A day-scoped call naming a day other than the wake's workspace is rejected
(ADR 0022 Decision 4): under one planner the model must never mutate another
day. A call naming **no** day is not rejected — for the plan tools it is
normalized to the wake's own `dayId` before dispatch.

The two rules are the same rule. If the only day a named call may carry is this
wake's, an unnamed one can mean nothing else; failing it instead cost whole
drafted plans, because `draft_day_plan` is terminal and the writer's
`dayId must not be empty` arrives after the model has already done the work.
Measured on `glm-5.3-flash`, a blank `dayId` was the single commonest rejection
in a day-planning run.

The fill is scoped to the plan tools. The other schemas declare
`additionalProperties: false`; most take no `dayId` at all, and the two that do
(`write_day_summary`, `surface_pending_decisions`) require the model to supply
it — the handler fills a blank only for plan tools.

Text is whitespace-normalized; over 500 characters it is rejected with an error
at the write path (the renderer separately truncates to 500 when displaying).
Concurrent versions resolve **earliest-createdAt wins** — the most
contemporaneous testimony is canonical.

**Channel partition:** `write_day_summary` is the sole channel for day
retrospectives; `record_observations` is forward-looking learnings only, never
day recaps.

## Caps and cost gating

Max 6 categories per day (by `max(planned, recorded)`), 5 named misses or
still-planned items, 10 deadline lines — each truncation renders a deterministic
overflow marker.

Week context builds **only** on wakes whose day came from day-carrying tokens
(planning-day / drafting / refine / digest / scheduled). Capture-submitted wakes
skip the 8-day journal + links + claims load.

# Recall

`search_memory` is the planner's recall and memory-linking tool, handled by
`DayAgentWorkflow._searchMemory` over `AgentLogCompactor`. Its parameters,
parsing and rendering are the shared helper in
`lib/features/agents/memory/memory_search.dart`, which goal agents recall
through as well; the planner supplies only its captures as the corpus.

- With `query` it keyword-scans the **full** immutable capture-and-observation
  log — including detail folded out of the current summary — newest-first and
  bounded.
- With `from` / `to` (local days, inclusive) it keeps only entries from that
  period, with keywords or alone.
- With `ids` it pulls up specific entries — the "follow a link" path.

**Recall is lazy**: per-wake assembly resolves only the tail, and `search_memory`
is the one reader that scans beyond it, and only when the agent explicitly
recalls. Submitted capture events and `search_memory` are filtered to the wake's
selected day, preventing the long-lived planner from mixing workspaces.

## Author-time memory links

Notes the agent writes — observations, knowledge — may cite a related entry
inline as `[[relation:id]]`, where relation is `refines`, `supersedes`,
`contradicts` or `relates`.

The token is **plain content of an append-only entry**, so it never mutates
history, never touches the cached prompt prefix, and stays convergent because the
cited id is the synced entity id.

`search_memory` resolves each hit's outgoing links and validates existence:

| Case | Rendering |
|------|-----------|
| Hallucinated id | `(not found)` — never followed |
| Non-`supersedes` link to a superseded entry | Forward-follows to the live version, rendered `relation:old → live` |
| Entry a newer note supersedes | Flagged |

Validation is widened with the planner's durable-knowledge keys (passed as
`extraKnownIds`), so a cross-tier link to a knowledge entry — for example a **Map
of Content** keyed `moc-<topic>` whose statement curates `[[relates:id]]` links —
resolves rather than reading as dead.

The result is a navigable, append-only memory graph with **no explicit edge store
and no in-place rewrite**. The system prompt fosters the Zettelkasten habits this
enables: atomic keyword-led notes, superseding rather than overwriting, distilling
captures into linked permanent observations, maintaining MOCs, and actually
following links via `search_memory(ids:)`.

# Day entries

Later planner wakes load metadata for every persisted day recording of that day,
plus bounded reviewed/correlated text, **even before a `CaptureEntity` exists** —
so a pending recording stays discoverable without fabricated transcript content.

**The load is unbounded; the section is not.** `loadForDay` returns every recording
for the day, and the context builder then renders only the **newest 32** into
`<day_entries>`, with the omitted count marked explicitly. Both statements are
about the same data at different stages: read "every persisted recording" as what
is *available* to the section, and 32 as what reaches the model.
