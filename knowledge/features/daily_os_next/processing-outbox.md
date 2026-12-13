---
type: Feature Module
title: Day processing outbox
description: A device-local job table with viewer-relative claim priority, atomic claiming, fenced mutations, and a one-off migration off the file store.
resource: ../../../lib/database/day_processing_db.drift
tags: [daily-os, outbox, jobs, durability, adr-0044]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-09-24T09:00:00Z }
stale_after: 2026-12-24
sources:
  - id: job-spec
    resource: ../../../specs/tla/DayProcessingJob.tla
    title: TLA+ model of one agent job, its claims and its wakes
    last_modified: 2026-09-24
  - id: adr-0070
    resource: ../../../docs/adr/0070-model-checked-digest-recovery-and-processing-jobs.md
    title: ADR 0070 — Model-checked digest recovery and processing jobs
    last_modified: 2026-09-24
  - id: schema
    resource: ../../../lib/database/day_processing_db.drift
    title: Outbox schema and indexes
    last_modified: 2026-07-25
  - id: repo
    resource: ../../../lib/features/daily_os_next/services/day_processing_outbox_repository.dart
    title: DayProcessingOutboxRepository
    last_modified: 2026-07-29
  - id: executor
    resource: ../../../lib/features/daily_os_next/services/day_agent_job_executor.dart
    title: DayAgentJobExecutor
    last_modified: 2026-09-24
  - id: job-wiring
    resource: ../../../lib/features/daily_os_next/state/day_agent_job_wiring.dart
    title: Durable job wake tokens
    last_modified: 2026-09-24
  - id: adr-0044
    resource: ../../../docs/adr/0044-day-processing-outbox-storage.md
    title: ADR 0044 — Day processing outbox storage
    last_modified: 2026-07-25
---

# A table, not a file per job

The outbox is a table in its own database (`day_processing.sqlite`), not the
file-per-job store ADR 0031 introduced. It lives outside the journal and agent
databases because **every column describes *this* device's progress** — claim
tokens, leases, attempt counters — and must never sync.

Job kinds: `transcribeAudio`, `parseCapture`, `draftPlan`, `refinePlan`, each
behind a sealed `DayProcessingPayload`.

## Why durable jobs replaced in-memory polling

`RealDayAgent.draftDayPlan` / `proposePlanDiff` used to poll on a timer after
firing a wake directly. A process kill between enqueue and drain **lost the
request outright**, and the UI's only progress signal was silence until a 60 s
timeout. Both now go through the same outbox transcription uses.

# Bounded by two independent mechanisms

Terminal jobs are retained deliberately — Activity and startup repair read them
as the local processing ledger. Retention caps how far back it reaches, while
partial indexes keep even rows inside that window off every hot path, so **query
cost never depends on ledger size**:

| Index | Covers | Serves |
|-------|--------|--------|
| `idx_day_processing_jobs_pending` | `status NOT IN ('succeeded','cancelled')`, keyed `(created_at, id)` | Claim selection, the review fence, the runtime's schedule probe |
| `idx_day_processing_jobs_day` | `(day_id, kind, created_at)` | Activity's day-scoped read |
| `idx_day_processing_jobs_retention` | Terminal rows by `completed_at` | The retention sweep |

**Consequently there is no `getAll()`.** The three readers that once scanned
everything are bounded: `DayActivityRepository.getForDay(dayId, kinds: …)`,
`DayAudioReviewFence.getPendingByKind(transcribeAudio)`, and
`DayProcessingRuntime.getSchedulable()`. Claim cost tracks outstanding work
rather than install age.

# What Activity shows, and how agent jobs join

The Activity timeline is a projection over three sources — journal recordings,
outbox jobs, and agent captures — and its join key is the **activity entry id**.
Only `transcribeAudio` carries one, so it is the only kind that joins *to* a
card.

Agent jobs (`parseCapture` / `draftPlan` / `refinePlan`) carry no activity entry
id by design: the recording they came from is not what they are about. They are
projected as **rows of their own, keyed by the durable job id** — which the
outbox already derives deterministically (`draft_<dayId>`, `parse_<captureId>`),
so a retried job updates one row rather than accumulating a card per attempt.

**Only stalled agent jobs earn a row.** `queued` and `running` are in flight and
already visible through the plan surface's progress affordance; surfacing them
here would be noise. Three states earn one — not because none of them recovers
by itself, but because in each the day is waiting on something the user cannot
otherwise see:

| Status | Recovers alone? | Why it earns a row |
|--------|-----------------|--------------------|
| `failed` | No | Deterministic — nothing will retry it |
| `waitingForUser` | No | Needs a prerequisite only the user can supply (e.g. a configured planning model) |
| `waitingForNetwork` | **Yes** | The runtime probes it and re-queues on connectivity restore, but the wait is otherwise invisible; the row says what is pending and offers to force the attempt |

**Notification coverage is narrower than the timeline's.** `DayPlanReadyNotifier`
reacts only to `draftPlan`/`refinePlan` reaching `succeeded` or `failed`, and
only while the app is in the background; it ignores `waitingForUser`,
`waitingForNetwork`, and every `parseCapture` outcome. So Activity is the only
surface that shows those — which is the gap it was added to close, not a
duplicate of the notification. What the notifier writes is a `dayPlanOutcome`
inbox row — one per job and outcome, a later one for the same day retracting
the earlier — that the notification scheduler projects to the OS banner and
the bell keeps until dealt with. The row is
[device-local](../notifications.md#two-rows-never-leave-the-device), like
this ledger.

The row is placed at `requestedAt`, not `updatedAt`. While the device is offline
the runtime probes each waiting job on a timer, re-queuing and re-parking it,
and both transitions rewrite `updatedAt` — ordering by it made the row jump to
the newest timeline position on every probe with no attempt having run.

A failed `parseCapture` earns a row only while its capture is still **present
and unparsed**. Nothing reschedules a failed job, so a capture that was since
deleted — or parsed here or on a peer that synced the result — would otherwise
keep offering Retry for an intent that no longer exists or work already done.

Retries go through the existing `retryNow`, which re-queues the job and clears
its error state — so retrying removes the row: the work is in flight again.

**`onJobOutcome` fires for every outcome of a claimed attempt** — succeeded,
failed, re-queued, or parked waiting for the network — not only terminal ones.
`failed` is deliberately *not* terminal, since a retry can resurrect it, so the
previous terminal-only contract (`onJobFinished`) withheld precisely the outcome
the plan-failure notification exists to report. Delivery is not the place to
decide what is worth saying; the listener filters, and the name now says so.

# Claiming

**Order is tiered.** All agent job kinds share one serial drain lane, so without
an ordering rule a 30-second draft for a day nobody is looking at would block a
capture just recorded for today:

1. Anything that has already waited past `dayProcessingPriorityAging`
   (15 minutes) — so a busy foreground cannot starve another day.
2. The day the user has selected.
3. Today.
4. Tomorrow.
5. Everything else.

Ties fall through to FIFO by `(created_at, id)`, which preserves ordering
*within* a day: a capture's parse still runs before that day's draft.

Priority is **viewer-relative**, so it is a query-time expression rather than a
stored column, evaluated over the candidate set the pending partial index already
bounds. `DayProcessingOutboxProcessor.priority` is a resolver called per claim
(not per drain), reading the selected-date provider through `ref.read` — so
navigating between days takes effect on the next job without rebuilding the
long-lived runtime.

The claim and schedulable selectors repeat the pending index predicate
`status NOT IN ('succeeded', 'cancelled')` verbatim alongside their narrower
drainable-status predicate. SQLite does not infer that the narrower status set
implies the partial-index predicate; without the explicit clause it scans the
retained ledger and builds a temporary ordering table.

**Claiming is one atomic statement** —
`UPDATE … WHERE id = (SELECT … ORDER BY created_at, id LIMIT 1) RETURNING …` —
so there is no window in which a second claimer can take a row between it being
chosen and owned.

**Mutations by a claim holder are fenced on `claim_token`**, so a worker whose
claim was revoked — reviewed text satisfied the job, or its recording was deleted
— cannot overwrite the terminal state.

# Retention

Terminal rows whose `completed_at` is older than `dayProcessingLedgerRetention`
(90 days) are removed by the runtime's once-per-start `prune` step. It runs
before the repair, is retried until it succeeds, and is never repeated in the
same runtime, however often a failing repair is retried.

The same step cancels agent work still waiting for a day before yesterday:
parses, drafts and refines in `queued`, `waitingForNetwork`, `waitingForUser`
or `failed` (`cancelAgentJobsBefore`). A plan for a day that is over has no
use, and each such job is a paid planner run. Run late, oldest first under the
aging rule, they would also go ahead of the user's current request. Yesterday
is kept, so a refine made just before midnight survives a restart. Running jobs
and transcriptions are never cancelled this way.

**No non-terminal row is ever eligible regardless of age.** A job parked in
`failed`, `waitingForUser` or `waitingForNetwork` is outstanding user intent that
`retryNow` or a re-enqueue can still resurrect.

# Migration off the file store

`initializeDayProcessingOutbox` runs the one-off cutover during app start,
**before the runtime starts and before any enqueue path is wired up** — that
quiescing is the write barrier, since a transaction cannot span the filesystem.

It imports every job file and verifies **by identity** — the set of ids on disk,
re-scanned until stable, because a row count can match while the ids differ — then
commits the sentinel into `day_processing_migrations` **in the same transaction
as the confirming scan**, so the import and the cutover marker share one
durability domain.

Verification is one-directional: a table row with no file behind it is **kept**,
because no code path deletes a job file to express intent.
`DayProcessingLegacyFileStore` is the read-only remnant, keeping the
partial-recovery and quarantine logic the table does not need, and goes when the
job files are deleted a release later.

# Overlapping attempts share one execution

`DayAgentJobExecutions` coalesces overlapping attempts by job id and UTC
`requestedAt`. Its provider outlives processing-runtime rebuilds, so a revoked
claim and its replacement await the same execution and outcome. Each claimant
still reports through the repository's claim-token fence. Completed or failed
executions leave the registry, allowing later retries; a new request timestamp
is independent.

This covers the entire artifact check, agent lookup and wake wait. Checking
only for a live wake before enqueue was insufficient: another attempt could
start and finish while the first awaited its reads, leaving neither a live wake
nor a fresh artifact check. The focused `DayJobPreparation` model checks that
interleaving without assuming inference takes longer than local reads.

# The job executor

![The job executor](diagrams/processing-outbox-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant UI as RealDayAgent
  participant Outbox as DayProcessingOutboxRepository
  participant Runtime as DayProcessingRuntime
  participant Executor as DayAgentJobExecutor
  participant Wake as WakeOrchestrator

  UI->>Outbox: enqueueDraftPlan(dayId, payload) / enqueueRefinePlan(...)
  UI->>Runtime: nudge()
  Runtime->>Executor: drain agent-job lane -> claim job
  Executor->>Executor: artifact pre-check (idempotent re-claim)
  Executor->>Wake: enqueueManualWake(resolved agentId, tokens)
  Wake-->>Executor: runCompletions event (completed/failed/aborted)
  Executor->>Outbox: markSucceeded(resultEntityId) / markFailure(class)
  Outbox-->>UI: changes stream fires
  UI->>UI: _awaitJobTerminal resolves, then projects plan/diff
```

</details>

`DayAgentJobExecutor`:

- **Resolves the target agent at execution time**, never persisting it on the
  job, so ownership can change between enqueue and drain without breaking
  anything.
- **Runs an artifact pre-check before spending any tokens.** A re-claim after a
  crash sees the already-written plan or diff and succeeds without re-inferring.
- **Attaches to its request's wake while that wake is live.** Before
  enqueueing, it asks `WakeOrchestrator.liveRunKeyWithToken` for a wake
  carrying the job's `processing_job:` token that is still queued, held by the
  drain, running, or running on after an abort, and awaits that one instead.
  It looks again after its remaining reads, with nothing awaited between
  that look and the enqueue, so two attempts racing after a retry tap
  cannot both enqueue. See
  [one inference per request](#one-inference-per-request).
- Otherwise enqueues the wake and awaits `WakeOrchestrator.runCompletions` —
  the broadcast stream of `WakeRunCompletion { runKey, agentId, status, error }`
  emitted at every finalization point. It subscribes before looking for a live
  wake, so a completion that lands in between is buffered, not lost.
- **A wait that times out on a live wake defers without counting an attempt**
  (`local`, `Wake still running`): no new inference was spent, and the next
  attempt attaches again. A timeout on a wake that is no longer live counts
  and is capped by `maxAttempts` like any retryable failure.
- **Defers a refine job behind an in-flight draft** with a short retry rather
  than racing it.
- Maps the workflow's forced-tool-retry and output-ceiling exceptions to
  `providerBusy` (worth one more attempt) and caps retries (`maxAttempts`,
  default 5) by downgrading to `deterministic` — because unlike transcription's
  free backoff, **every agent retry spends model tokens**. The output wrapper
  rejects a truncated stream before buffered tool calls execute, so the retry
  never follows a half-written plan.

Every agent-job wake also carries
`processing_job:<jobId>@<requestedAtMicros>`. The per-attempt `runKey` remains
the provenance key for plans and diffs, while this durable **intent** scope
governs side effects that may happen before the terminal artifact. In
particular, `raise_day_status` upserts
`day_status:<dayId>:job:<intentScope>`: a retry can revise the status from its
failed attempt, but cannot append a duplicate escalation. Re-arming a
deterministic job changes `requestedAt`, so a later independent user request
gets a new append-only status event instead of overwriting the earlier
request's history.

The outbox retains `last_failure_class` and `last_error` when a retry later
succeeds. `attempts` still counts failed provider requests, and a new user
request that re-arms the deterministic job clears all three fields. This makes
a successful eval row explain that it recovered from a classified timeout
instead of hiding the first attempt.

## One inference per request

The claim fence protects the **row**, not the inference. A claim's lease is
three minutes and is never renewed, and the executor waits three minutes for
its wake — but a wake can sit behind its agent's single flight, or run on after
the ten-minute run cap aborted it, for up to `hungExecutorAfter` (30 minutes).
Three paths used to re-claim the job while its wake was still live and enqueue
a second one for the same request: the attempt's own timeout followed by a
retry, a lapsed lease taken over by another lane (a provider rebuild leaves the
old runtime's drain running), and a `retryNow` tap. Both inferences ran; a
refine produced two ChangeSets. `specs/tla/DayProcessingJob.tla` found all
three; attaching to the live wake closes them (ADR 0070).

The live wake is found by the request's token, not by recorded run keys, so a
wake whose run key has not been persisted yet is found too. Two cases stay
open, both documented in `specs/tla/README.md`: an executor past
`hungExecutorAfter` no longer counts as live, so its request can run again;
and a wake that commits its artifact before `recordRunKey` lands, followed by a
crash, leaves a never-attempted refine without provenance, so its re-claim runs
the refine again.

![One inference per request](diagrams/processing-outbox-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Running"]}
  [*] --> Queued
  Queued --> Running: fenced claim
  Running --> Running: lease lapsed, another lane re-claims
  Running --> Succeeded: artifact of this request found
  Running --> Queued: retryable failure, or wake still running
  Running --> WaitingForNetwork: offline
  WaitingForNetwork --> Queued: connectivity restored
  Running --> WaitingForUser: inference setup required
  Running --> Failed: deterministic, or maxAttempts reached
  Queued --> Cancelled: user cancels
  Running --> Cancelled: user cancels
  Failed --> Queued: retryNow or a re-armed request
  WaitingForUser --> Queued: retryNow
  Succeeded --> Queued: re-armed draft or parse request
  Cancelled --> Queued: re-armed draft or parse request
  Succeeded --> [*]
  Cancelled --> [*]
  note right of Running
    Every write of a claim holder is fenced
    on claim_token; a revoked holder's
    outcome is dropped.
  end note
```

</details>

## Two independent drain lanes

`drainDayProcessingLanes` runs `drain(kinds: {transcribeAudio})` and
`drain(kinds: dayAgentJobKinds)` **concurrently**, so a slow agent wake never
blocks the transcription lane or vice versa.

That needs one more rule than running them side by side. The runtime looks for
new work only after a whole pass ends, and a pass ends only when **both** lanes
are idle; meanwhile its own outbox subscription is paused and a `nudge()` joins
the pass in flight. So a lane that runs dry does not return: it listens to
`changes` and drains again when one arrives, and stops only once every lane is
idle. Without it, a draft requested while a transcription retry was running
waited for that transcription, with nothing running in its own lane.

Every outcome the processor reports also reaches the drafting screen:
`dayAgentJobAttemptOf` turns a `draftPlan` outcome into a `DayAgentJobAttempt`
(attempts, cap, whether it will retry and when, last error) on the wake-progress
bus. A `local` deferral — the executor coming back while its wake still runs —
is not an attempt and is not published.

## Connectivity preflight

Before each attempt the processor asks whether the device is online, so an
offline device parks a job as `waitingForNetwork` instead of paying for a full
wake that can only fail. The check is advisory, and three rules keep it from
becoming the reason nothing runs:

- **It fails open.** `dayProcessingIsOnline` bounds the platform call at five
  seconds and answers *online* when it throws or does not answer. On Linux
  without NetworkManager, connectivity_plus throws
  `DBusServiceUnknownException` on every call; a real outage still surfaces
  from the request itself as a classified network failure.
- **It runs inside the attempt's error boundary.** A preflight that escaped
  `processNext` left the claimed row `running` under its lease, re-claimed every
  lease period, forever — no wake, no outcome, no error.
- **Any named or unnamed link counts** (`reachesNetwork` in
  `lib/utils/network_reachability.dart`, shared with sync): only `none` and
  Bluetooth are offline. WireGuard and Tailscale interfaces report `other`.

The runtime's connectivity stream follows the same rule and absorbs its
errors; the periodic network probe re-checks waiting jobs either way.

## Coalescing differs per kind

| Kind | Job id | Behaviour |
|------|--------|-----------|
| `draftPlan` | `draftJobId(dayId)` — deterministic | **Re-armable**: a repeated request re-arms a terminal job with fresh `requestedAt`/payload, or attaches to an already-`running` job as-is |
| `refinePlan` | `refine_<dayId>_<suffix>` | **Never coalesced** — each refine carries distinct user input and produces its own ChangeSet |
| `parseCapture` | `parseJobId(captureId)` — deterministic | One job per capture: a queued/running job attaches; a stuck or terminal job is re-armed with fresh attempts |

`submitCapture` and `retryCapture` enqueue through the outbox plus a deferred
runtime nudge instead of firing a volatile wake directly — the executor enqueues
the actual wake when the job runs, so **a process kill between capture submit and
parse no longer loses the parse**.

## Awaiting a terminal state

`RealDayAgent._awaitJobTerminal` subscribes to the outbox's `changes` stream —
event-driven, not a poll — and races only a periodic cancellation/soft-cap check
(1 s tick, 10 min soft cap) against it. There is **never** a fixed-interval
re-read of job state.

A caller's `isCancelled` firing leaves the durable job running; a fresh request
for the same day re-enqueues, which coalesces onto (draft) or attaches to
(refine) the still-live job, so the eventual result is not lost.

`failed` and `waitingForUser` end the wait — both need explicit user action.
`waitingForNetwork` is waited through, since the outbox retries it automatically.

# Transcription job lifecycle

![Transcription job lifecycle](diagrams/processing-outbox-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Running"]}
  [*] --> Queued
  Queued --> Running: fenced claim
  Running --> WaitingForNetwork: offline / socket failure
  WaitingForNetwork --> Queued: interface event / safety probe / manual retry
  Running --> WaitingForUser: inference setup required
  WaitingForUser --> Queued: manual retry after setup
  Running --> Failed: deterministic provider response
  Failed --> Queued: manual retry
  Running --> Succeeded: receipt attached to JournalAudio
  Running --> Queued: lease expires / retryable failure / asset not synced yet
  Succeeded --> [*]
```

</details>

`DayProcessingRuntime` repairs journal/outbox gaps by rebuilding jobs from
persisted `dayContext` provenance, reclaims expired leases, resumes network waits
on interface changes and periodic safety probes, and writes a job-correlated
`AudioTranscript` receipt **before** acknowledging success.

**The repair is not a gate.** It runs before the runtime's first drain, and a
repair that throws is retried on the next pass while that pass drains anyway.
Within the repair, a recording whose durable job disagrees with its journal
provenance (`DayProcessingIntentConflict`) is skipped, not fatal. Both rules
exist because the opposite once stopped every Daily OS job on a device. The
capture screen enqueued a transcription with its local, microsecond-precise
clock, while the row stored UTC milliseconds. The repair's immutability check
compared the two with `DateTime` equality, which also compares the UTC flag, so
it threw for every recording. The repair never completed, the drain never ran,
and every parse and draft stayed `queued` with no attempts. A transcription
job's capture time is now stored in the row's own shape (UTC, milliseconds),
and the check compares instants.
