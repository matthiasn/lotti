---
type: Feature Module
title: Day processing outbox
description: A device-local transcription job table with viewer-relative claim priority, atomic claiming, fenced mutations, a startup purge of retired kinds, and a one-off migration off the file store.
resource: ../../../lib/database/day_processing_db.drift
tags: [daily-os, outbox, jobs, durability, adr-0044]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-12-18T18:00:00Z }
stale_after: 2027-03-18
sources:
  - id: schema
    resource: ../../../lib/database/day_processing_db.drift
    title: Outbox schema and indexes
    last_modified: 2026-07-25
  - id: repo
    resource: ../../../lib/features/daily_os_next/services/day_processing_outbox_repository.dart
    title: DayProcessingOutboxRepository
    last_modified: 2026-12-18
  - id: startup
    resource: ../../../lib/features/daily_os_next/services/day_processing_startup.dart
    title: Outbox startup — migration, then the retired-kind purge
    last_modified: 2026-12-18
  - id: adr-0181
    resource: ../../../docs/adr/0181-each-days-plan-is-a-chat-with-its-planner.md
    title: ADR 0181 — Each day's plan is a chat with its planner
    last_modified: 2026-12-07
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

The one job kind is `transcribeAudio`. The capture parse, plan draft and
plan refine kinds went when the planning chat replaced that path (ADR 0181);
the planner's wakes now run through the wake orchestrator alone.

## Rows of retired kinds

A row's `kind` must decode, so `initializeDayProcessingOutbox` calls
`deleteRetiredKinds` right after the file-store migration and before anything
reads the table: every row whose `kind` is not a current
`DayProcessingJobKind` goes, whatever its state. The schema is unchanged, so
no Drift migration runs and an older backup still restores. A leftover agent
wake carrying a `processing_job:` token is still skipped by the wake
orchestrator's own recovery, which leaves such wakes to their owner.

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

# What Activity shows

The Activity timeline is a projection over journal recordings and outbox jobs,
joined on the **activity entry id** each transcription job carries.

Retries go through `retryNow`, which re-queues the job and clears its error
state.

# Claiming

**Order is tiered.** Jobs drain serially, so without an ordering rule a backlog
for a day nobody is looking at would hold up a recording just made today:

1. Anything that has already waited past `dayProcessingPriorityAging`
   (15 minutes) — so a busy foreground cannot starve another day.
2. The day the user has selected.
3. Today.
4. Tomorrow.
5. Everything else.

Ties fall through to FIFO by `(created_at, id)`, which preserves recording
order *within* a day.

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

# Connectivity preflight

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

# Transcription job lifecycle

![Transcription job lifecycle](diagrams/processing-outbox-1.svg)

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
and every job stayed `queued` with no attempts. A transcription
job's capture time is now stored in the row's own shape (UTC, milliseconds),
and the check compares instants.
