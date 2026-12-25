---
type: Feature Module
title: Coordinator and day-agent protocol
description: Two durable synced entities instead of RPC — binding day directives downward, typed status events upward, and a digest wake that consumes them.
resource: ../../../lib/features/daily_os_next/agents/service/day_agent_directive_service.dart
tags: [daily-os, coordination, directives, digest, rollups]
status: stable
generated: { by: claude-code/sonnet-5.6, at: 2026-12-25T13:47:11Z }
stale_after: 2027-03-18
sources:
  - id: digest-recovery-spec
    resource: ../../../specs/tla/DigestRecovery.tla
    title: TLA+ model of the digest's crash recovery
    last_modified: 2026-09-24
  - id: adr-0070
    resource: ../../../docs/adr/0070-model-checked-digest-recovery-and-processing-jobs.md
    title: ADR 0070 — Model-checked digest recovery and processing jobs
    last_modified: 2026-09-24
  - id: agents
    resource: ../../../lib/features/daily_os_next/agents
    title: Directive, status and digest services
    last_modified: 2026-12-23
  - id: runtime-maintenance
    resource: ../../../lib/features/daily_os_next/agents/state/daily_os_runtime_maintenance.dart
    title: DailyOsRuntimeMaintenance — the beforeWakeScan contributor
    last_modified: 2026-12-05
  - id: adr-0032
    resource: ../../../docs/adr/0032-hierarchical-day-agent-coordination.md
    title: ADR 0032 — Hierarchical day-agent coordination
    last_modified: 2026-08-02
  - id: adr-0048
    resource: ../../../docs/adr/0048-one-device-runs-the-coordinator-digest.md
    title: ADR 0048 — One device runs the coordinator digest
    last_modified: 2026-08-02
  - id: scheduled-wake-manager
    resource: ../../../lib/features/agents/wake/scheduled_wake_manager.dart
    title: ScheduledWakeManager — lease, fire and consume
    last_modified: 2026-12-13
  - id: tla-lease
    resource: ../../../specs/tla/ScheduledWakeLease.tla
    title: TLA+ model of the scheduled-wake lease
    last_modified: 2026-09-25
  - id: adr-0069
    resource: ../../../docs/adr/0069-model-checked-scheduled-wake-leases.md
    title: ADR 0069 — Model-checked scheduled-wake leases and chat recovery
    last_modified: 2026-09-24
  - id: adr-0019
    resource: ../../../docs/adr/0019-attention-negotiation-protocol.md
    title: ADR 0019 — Attention negotiation protocol
    last_modified: 2026-07-29
---

The coordinator and per-day agents coordinate through **two durable, synced
entities — no RPC** (ADR 0016/0018/0019). Everything is an append-only or
last-write-wins register that converges on its own.

## A per-day agent is retired when its day is done

A `day_agent:<dayId>` is created for the day it plans and stays active for
that day plus a **one-day handover**, so a chat turn or an already armed
pre-warm the morning after can still give the coordinator anything its day left
unreported. Then
`DayAgentService.retirePastDayAgents` sets it dormant and clears its
`scheduledWakeAt`.

Both halves are load-bearing. The lifecycle flip is what `ScheduledWakeManager`
keys on — its `_isActiveAgent` guard already skips a non-active agent and
clears the stale wake. Clearing the deadline stops the row surfacing at all,
because `getDueScheduledAgentStates` filters on `scheduledWakeAt` **only, not
lifecycle**: a finished day still holding a deadline is otherwise due on every
tick, forever.

Retirement runs **ahead of every due-record pass**, not only at start-up. It is
wired into `ScheduledWakeManager.beforeCheck` through the shared
`AgentRuntimeMaintenance` registry (ADR of #3836):
`DailyOsRuntimeMaintenance` (`agents/state/daily_os_runtime_maintenance.dart`)
implements the `AgentRuntimeMaintenance` interface, is registered in
`agentRuntimeMaintenanceProvider`, and the wake manager calls
`beforeWakeScan()` on every contributor at the top of each `_checkAndEnqueue`
— the immediate one in `start()` and every hourly tick after it. That
indirection is what lets `features/agents` call the pre-check without importing
this feature; the composition root wires the contributor in. Ordering is the
whole point: a finished agent is still `active` until the pass runs, so
retiring afterwards would let it fire on the very tick that was about to retire
it. Covering the ticks and not just start-up is what catches a desktop session
left open across the handover boundary, where the boundary arrives on a tick
and no relaunch ever comes.

The repair repeats if it crosses local midnight. Retirement's cutoff is a
calendar date while the due query reads the clock *after* the repair, so a pass
that straddles the boundary would decide the two on different days — leaving an
agent active for exactly the pass that should have retired it.

`restoreSubscriptions` retires as well, before it takes its snapshot of active
agents — otherwise start-up would re-hydrate runtime state for agents it is
about to retire. Retirement, stale planner-record expiry and digest repair are
isolated pre-checks: a failure in one is logged without suppressing the others
or the due-record scan. The expiry (`expireStalePlannerWakeRecords`) covers what
retirement cannot: the coordinator is never retired, so its pending
`day:<dayId>` records for days past the handover are marked consumed here. A
pre-inference gate (`isStalePlannerDay`; digest and chat wakes excepted) and
`set_next_wake` apply the same cutoff.
Stale retirement costs one wake, while skipping the pass would strand every
genuinely due record behind it.

Without this the active set grew by one per day of use and
`restoreSubscriptions` re-hydrated every one of them on each launch — model
spend on days that are over, and the pressure behind much of the bounding work
in `lotti3-hkb`.

![A per-day agent is retired when its day is done](diagrams/coordination-protocol-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Dormant"]}
  [*] --> Active: day agent created for its day
  Active --> Active: its own day, plus one handover day
  Active --> Dormant: retirePastDayAgents — lifecycle flip + scheduledWakeAt cleared
  Dormant --> [*]: stays readable, never wakes on its own
```

</details>

**Retired is not deleted, and not revived.** The day's artifacts stay where
they are and the day stays readable. `getOrCreateDayAgentForDate` returns a
dormant agent **as-is**: reactivating there looks helpful but cannot tell
retirement apart from a deliberate pause — `AgentService.pauseAgent` writes the
same `dormant` — so it would silently resume an agent the user switched off.

**Both wake paths are guarded, not just one.** `set_next_wake` persists a
*standalone* `ScheduledWakeEntity`, not `AgentStateEntity.scheduledWakeAt`, Chat
wakes, the only wakes now started directly for a per-day agent, are not offered
the tool, but per-day records armed earlier or synced in still arrive on this
path. Since
`getDueScheduledWakeRecords` also filters on the deadline alone, the manager
checks lifecycle in **both** loops and marks a non-active agent's due record
consumed. Clearing only the state field would have left retirement doing
nothing for the path that matters.

A pre-warm overwrites the day's pending record by carrying that record's
vector clock (ADR 0069). A local write is resolved against the persisted row
(ADR 0068), and one built from a null clock is concurrent with it; the
scheduled-wake resolver then keeps the later deadline, so a pre-warm moved
earlier was resolved straight back to the old time, here and on every peer.

![A per-day agent is retired when its day is done](diagrams/coordination-protocol-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant SWM as ScheduledWakeManager
  participant Coord as Coordinator (digest wake)
  participant Dir as DayDirectiveEntity
  participant Day as Per-day agent
  participant Status as DayStatusEventEntity

  SWM->>Coord: due digest record fires (06:00, workspace coordinator:digest)
  Coord->>Coord: <digest> = status events since last digest + directives + attention window
  Coord->>Coord: ensureWeekRollups (last 4 complete weeks) -> <recent_weeks>
  Coord->>Dir: issue_day_directive (today + tomorrow, revisable register)
  Coord->>Coord: dailyWakeCompleted milestone + re-arm tomorrow's digest record
  Day->>Dir: read newest revision at wake start -> <day_directive> section
  Day->>Day: draft/refine bound by the commitment contract
  Day->>Status: raise_day_status(attentionNeeded | dayClosed) when warranted
  Status-->>Coord: getDayStatusEventsSince(watermark) at the next digest
```

</details>

# Downward: `DayDirectiveEntity`

One **revisable register per day** (`day_directive:<dayId>`), coordinator-authored
only — `DayAgentDirectiveService` rejects other issuers, and the tool is only
*offered* on coordinator wakes.

It carries distilled commitments (source, window, minutes, evidence refs), a
capacity budget (available and already-scheduled minutes, energy bands),
carry-over items, bounded constraints and attention notes — **never transcripts**.

Bounded by validation: ≤12 commitments and carry-over items, ≤8 notes and ≤8
constraints, 280 characters per note, constraint and carry-over reason (titles
are not length-bounded), windows inside the day. Revisions upsert the
deterministic id with a fresh `directiveRevisionId` under last-write-wins,
preserving `createdAt`.

The per-day wake reads it **by primary key — no projection table** — and renders
`<day_directive>` in the byte-stable prompt prefix, after `<knowledge_index>`.

**The drafting contract makes it binding.** Every commitment is either placed,
traded away in a diff naming the collision, or escalated via `raise_day_status`
with `status: attentionNeeded` and `directiveUnsatisfiable` among its `reasons`.
Requested minutes reconcile against the capacity budget before drafting.

# Upward: `DayStatusEventEntity`

Append-only typed events (`day_status:<dayId>:<uuid>`):

| Status | Reasons |
|--------|---------|
| `onTrack` | — |
| `attentionNeeded` | `overCommitted`, `directiveUnsatisfiable`, `userDivergence`, `processingBlocked` |
| `dayClosed` | — |

`raise_day_status` may only target **the wake's own day** (`wakeDayId` threaded
through the tool dispatch), caps at one event per wake via a per-`runKey` guard,
requires typed reasons with `attentionNeeded`, and bounds notes at 500
characters.

It is a **new entity variant, not an `AgentMessageKind`**, so status stays out of
the compaction fold and scans via the type/subtype index — `getDayStatusEventsSince`
is cross-agent, oldest-first, served by `idx_agent_entities_active_type_created`.

# The digest wake

The coordinator's consumption point: a `digest:<dayId>` token wake on the
`coordinator:digest` workspace — **its own lane, never coalescing with day
work**.

It assembles `<digest>` from status events since the last digest (watermark = the
newest `dailyWakeCompleted` milestone, with a 48-hour fallback), today's and
tomorrow's current directives, and the two-day attention window.

**Digest rules: react by revising directives — never by drafting plans.**

Every coordinator digest wake, successful or not, also starts yesterday's per-task
notes without waiting for them (`onDayOver` → `DayTaskNotesService.ensure`; see
[task lines](task-lines.md)).

Completion writes the watermark milestone and deterministically re-arms
tomorrow's digest record. `DayAgentService.restoreSubscriptions` bootstraps the
first record, and recovers a missed re-arm, whenever the coordinator identity is
active.

## One device per window, elected by the register itself

The digest record is one synced entity with a deterministic id, so **every**
device saw it come due and every device ran the inference — N devices, N charges,
one result. The writes converge (week rollups are registers recomputed from
source), so this was spend and battery rather than correctness, but it recurred
every window forever.

`ScheduledWakeManager` leases any record its `requiresLease` predicate marks as
shared work: the coordinator digest, goal and relationship escalations, the
recovery of an unanswered goal or front-agent chat message, and project update
slots (which also pass a sync gate) (see
[goal agents](../goals.md)). The predicate is wired in `agent_providers.dart`.
The cycle is claim → settle → confirm:

![One device per window, elected by the register itself](diagrams/coordination-protocol-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Claimed"]}
  [*] --> Unclaimed: record due
  Unclaimed --> Claimed: write leaseHostId = me, leaseUntil = now + 30m
  Unclaimed --> [*]: its wake is already owed here — consumed, not fired
  Claimed --> Claimed: settle not elapsed — wait
  Claimed --> Fires: after 3m, the surviving claim is still mine
  Claimed --> Skips: after 3m, another host survived
  Claimed --> Unclaimed: leaseUntil passed — claimant went away
  Fires --> [*]: status flips to consumed, every device stops
```

</details>

**No coordinator is needed because the record is already a last-write-wins
register** (ADR 0048). Concurrent claims converge to exactly one surviving host
— that convergence *is* the election — and the settle is what gives it time to
happen before anyone acts on it. A crossing claim moves the deadline forward,
which restarts the settle for both sides, so the winner is unambiguous.

`leaseUntil` is stored in **UTC**, and the settle is measured from it (minus the
lease duration) rather than from `updatedAt`. Entities cross devices as JSON, and
`toIso8601String()` on a local `DateTime` writes no offset, so a peer would
re-read the same wall-clock components in its own zone: a west-to-east claim
would look already expired and be taken over at once — both devices firing, the
duplicate the lease exists to prevent — while the reverse direction would stretch
thirty minutes into hours.

The lease expires. A device that claims and then crashes or goes offline
*before consuming the record* delays the window rather than dropping it: past
`leaseUntil` any device takes over. A device with no sync host fires unleased —
it has no peers to race.

Takeover is timely because every "not yet" branch arms its own one-shot
re-check: the periodic tick is hourly, so a lease expiring at 06:34 would
otherwise wait until 07:00. Those re-checks are timers that fire once, so
`_checkAndEnqueue` **coalesces** a trigger arriving during an in-flight pass and
re-runs once when that pass finishes, rather than dropping it on the
already-running guard — which would lose the trigger outright, not delay it.

The re-run re-reads everything and skips only the rows this invocation already
acted on. Both halves are load-bearing. It must re-read, because a state that
became due *during* a long pass is exactly what the re-run is for. And it must
skip what it handled, because neither write is guaranteed to have landed — the
wake clears `scheduledWakeAt` asynchronously, and a record's consume-write can
fail outright and leave it pending. `enqueueManualWake` supersedes only work
still *queued*, so firing a row twice bills twice. Rows are marked handled
before the work, not after: a partial failure waits for the next invocation
rather than being retried microseconds later.

A record the lease *deferred* is deliberately left unmarked. It armed the very
one-shot re-check the coalesced re-run is answering, so treating it as handled
would make the re-run skip the record it was woken for — and confirmation or
takeover would wait for the next hourly tick, which is the delay this whole
mechanism exists to remove. Only records actually fired, or consumed as stale or
already owed, are marked.

Generations bound the loop at both ends. A `stop()` mid-pass cancels the queued
re-run, since the schedule it belonged to is gone. A trigger raised by a
*restart* — `start()`'s immediate check landing while the old pass winds down —
is handed to a fresh invocation instead of being dropped, or the restarted
manager would wait a full interval for its first scan. That handoff inherits
the old pass's handled rows: work enqueued just before `stop()` can still look
due until its asynchronous state update lands, and forgetting it at the
generation boundary would bill the restarted scan twice. The set crosses only
this in-flight handoff; an independent later scan starts clean.

The lease recovers the **claim**, not the run — the run is recovered separately.
Both completion paths re-arm a *pending* record, on success and on failure
alike, so a **consumed** record means the process died mid-digest — or that
the consume write landed after a fast run's re-arm, which the watermark check
below tells apart.
`ensureCoordinatorDigestWake` then re-arms the slot it already passed rather
than tomorrow's, which makes the record due immediately.

It runs from the wake manager's `beforeCheck`, not only from
`restoreSubscriptions`. The restore pass happens well after the manager's first
scan, so a record armed there would sit due until the next hourly tick — and a
user who opens the app briefly after a crash would still get no briefing.
That frequent pre-check is **repair-only**: it never creates an absent cadence.
Startup restoration owns first bootstrap after synced state has had time to
arrive, so an early local absence cannot race a real row that is still syncing.
An existing consumed row from an older local day is different: it can never
surface in the due query again, so the periodic repair advances it to the next
slot. Otherwise one peer's preserved consumed row would disable every later
digest until that app restarted.

Five bounds keep the retry from costing more than it saves:

- **The coordinator is active.** A retained dormant or destroyed identity is
  history, not authority to restart scheduled work.
- **No digest work is live locally.** The consumed row is written before
  inference begins, so its missing completion watermark is expected while the
  digest is queued, is held by a drain pass that took it out of the queue but
  has not started it, holds the runner lock, or continues as an uncancellable
  executor after an abort released that lock. The workspace-scoped
  `WakeOrchestrator.hasPendingOrActiveWake` probe covers all four states; it
  used to miss the drain-held one, and a retry landing there digested the day
  twice.
- **This device ran it.** On a peer, the consumed row can arrive before the
  milestone that followed it, so an absent local watermark there means "not
  synced yet", not "interrupted". Only the host in `leaseHostId` may read its
  own silence as a crash; an unleased record has no claimant to check.
- **It ran today**, judged by `consumedAt` rather than `scheduledAt` — an
  overdue catch-up keeps the slot it was armed for even though the workflow
  re-anchors it to today. The manager stamps `consumedAt` at the record's
  enqueue boundary, not from the pass-level clock captured before due-state and
  lease work, so a long pass crossing midnight records the day the digest
  actually fires. This is a local-calendar comparison only; a backward
  wall-clock adjustment within that day does not invalidate the evidence.
- **No `dailyWakeCompleted` watermark between the start of `consumedAt`'s
  local day and `now`.** A record can read `consumed` over a digest that did
  finish: the run commits its milestone and re-arm in one transaction, and the
  wake manager's consume write — issued right after the enqueue — can land
  after it and replace the re-armed row. The window is bounded above because
  synced history can carry a future-dated milestone from a skewed peer clock,
  which an open-ended test would read as proof today's run finished. It starts
  at the day, not at `consumedAt`, because the run stamps its milestone from
  its own clock: a backward step between the fire and the run put a finished
  digest's milestone just before `consumedAt`, and the retry billed it again.

The consumed record is the digest's **only** crash recovery. Digest wakes are
never `WakeIntentStore` intents (see
[wake orchestration](../agents/wake-orchestration.md)): with both, a crash
mid-digest ran the record's retry and the restored intent, and an intent whose
settle had not reached disk replayed a digest that had completed. TLC checks
the single-path design in `specs/tla/DigestRecovery.tla` — at least one
digest a day across crashes, at most one, and no inference once the day's
briefing exists (ADR 0070).

![One device per window, elected by the register itself](diagrams/coordination-protocol-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Consumed"]}
  [*] --> Pending: bootstrap or re-arm
  Pending --> Pending: lease claim, settle, takeover
  Pending --> Consumed: this device fires it
  Consumed --> Pending: the run completes or fails, next slot
  Consumed --> Pending: retry, interrupted here today
  Consumed --> Pending: advance, watermark today or an older day
  Consumed --> Consumed: preserve, live work or another claimant
  note right of Consumed
    The run re-arms in its own transaction,
    so a late consume write can hide a
    finished digest; the watermark reveals it.
  end note
```

</details>

The retry is the consumed record carried forward by `copyWith`, not a fresh
row. It keeps the same `scheduledAt`, and consumption is **terminal** for a
wake window (see the resolver above) — a row stamped from a null clock would be
*concurrent* with the consumed version and lose to it on every peer. Carrying
the clock forward makes the pending row causally dominate, so it never reaches
the concurrent path. The lease fields are cleared: the claim belonged to the run
that died, and the retry re-elects.

Every ambiguous same-day consumed row is preserved, not overwritten. Queued,
running, or detached local work, another host's claim, an unreadable message
log, or an unreadable local host all answer "leave it alone" — because of the
two failure modes, the duplicate digest is the one that bills. A proven
completion, like a record from an older local day, advances both during startup
restoration and during the periodic repair, so a long-running session does not
lose the cadence.

**The lease bounds cost, not correctness.** Devices partitioned from sync while
their model providers stay reachable can each hold a locally-consistent claim and
both fire. That is redundant spend rather than a wrong answer — the digest's
writes are registers recomputed from source — and closing the window entirely
would need a consensus round this app has no coordinator for. A device back
from a crash, or from sleep, is partitioned in exactly this sense: its first
scan acts on its own replica before sync has caught up. A fencing token would
not help either — the resource a stale claimant spends is a model call, which
has no side that could reject the token.

### Firing, then consuming

The model in `specs/tla/ScheduledWakeLease.tla`
([ADR 0069](../../../docs/adr/0069-model-checked-scheduled-wake-leases.md))
fixes the order of the three writes a fire makes, because they land in two
databases:

1. `enqueueManualWake` queues the wake and records its intent in memory.
2. `flushWakeIntents` waits until that intent is on disk in the settings
   database. Consuming first would let a crash keep the consume and lose the
   intent — the window gone on every device. A failed flush leaves the record
   pending. The already-owed paths also flush before consuming, so a later
   scan cannot mistake an in-memory intent for a durable one. If the wake
   finishes meanwhile, its completion receipt prevents another fire until the
   record can be consumed (see [wake intents](../agents/wake-orchestration.md)).
3. The consume re-reads the row in a transaction and flips it only while it is
   still the fired window and pending, carrying the current row's clock. The
   due-query snapshot it used to write back could regress a replica to a window
   a newer one had already replaced.

A process that died between steps 2 and 3 leaves the record pending while its
wake is owed — restorable at the next start. The scan asks
`WakeOrchestrator.owesWake` for this window — the record id and deadline its
fire tagged onto the job's intent — before claiming and again after the lease
wait, and consumes such a record without firing it. The window, not the
workspace and tokens, is the match: the record's next window often carries the
same ones, and must not be mistaken for a run still owed. Claiming would wait
out a settle in
which the restored run can finish, settle its intent and let the record fire
the window a second time. The startup scan runs before `restoreWakeIntents`,
which is what lets it see the owed wake first.

None of this applies to the digest. Its wake is never an intent, so the flush
has nothing to wait for, the window tag lands nowhere, and `owesWake` is
always false for it: its consumed record is its single recovery path, as
above. The owed-wake guard covers the records whose wakes are intents, among
them goal and relationship escalations, goal and front-agent chat recovery,
project update slots, and the per-day agents' device-local records.

A later window of the same record id — a second goal escalation the same day
— causally follows the consumed one and is due a millisecond after it; see
[goal agents](../goals.md).

## A digest anchors to the day it runs on, not the day it was scheduled for

The record's `digest:<dayId>` token is minted when the *next* digest is armed, so
a record that stays pending through its slot — device asleep, offline, or the app
not running — fires carrying a day that may already be over. `resolvePlannerWakeDay`
would then hand the wake a dead workspace and the coordinator would issue
directives for a day nobody can act on.

`reanchorDigestTriggerTokens` rewrites a stale `digest:` token to today's day id
before the workspace is resolved. A current or future token is left alone: firing
early is clock skew, not staleness, and pulling the anchor backwards would digest
a day twice.

**Missed windows collapse into one run rather than replaying one digest per
skipped day.** The catch-up still sees everything back to its watermark, so a
week offline surfaces that week's escalations in the single catch-up digest —
*provided a previous digest completed*. With no `dailyWakeCompleted` milestone
at all (a fresh install, or every prior attempt failed), the watermark falls
back to 48 hours plus the 12-hour sync slack, and escalations older than that
are not rendered before the watermark advances past them. That bound belongs to
the watermark fallback, not to re-anchoring.

The re-arm is bounded by the day just digested (`nextDigestTimeAfterDay`), not
merely by `now`. A catch-up that runs at 03:00 re-anchors to today, and the plain
next slot would be *today* at 06:00 — a second digest for the day just digested.

**Only a run that actually digested applies that bound** — which is not the same
as a run that reported success. `AgentSyncService` rethrows a buffered outbox
failure *after* its transaction commits, so a digest can be durably complete and
still be reported as failed; the failure path therefore reads the
`dailyWakeCompleted` milestone back from the log for its own run key rather than
trusting the result. When nothing committed it re-arms unbounded and keeps
today's 06:00 retry, because skipping to tomorrow would cost the user today's
briefing over a transient error.

The resulting invariant is **at most one digest per day per record history** —
it is enforced by one device consuming and re-arming the record in sequence, and
says nothing about two devices holding the same pending record before either
`consumed` flip has synced. That second question is the lease's, above: it
narrows the window to the settle period rather than closing it, which bounds
cost rather than establishing exclusion.

## Severity ranking, not arrival order

When more events exist than the digest renders (50), selection is severity-ranked
by `selectDigestStatusEvents`:

1. `attentionNeeded` > `dayClosed` > `onTrack`
2. `directiveUnsatisfiable` > `overCommitted` > `processingBlocked` >
   `userDivergence`
3. Newer beats older within a tier
4. Ascending id as the final deterministic tiebreak for equal timestamps

The section then carries `statusEventsTruncated: true`.

**Ranking sees every event since the watermark.** The oldest-first query refetches
with a doubled limit whenever a page fills (ceiling 2000), because a fixed-size
fetch would drop the newest events *pre-ranking* and the advancing watermark
would then skip them forever.

# Weekly rollups

A digest wake first refreshes `WeekRollupEntity` registers
(`week_rollup_v2:<Monday>`, coordinator-owned) for the **last 4 complete weeks**:
planned minutes per category (dropped blocks excluded), recorded minutes per
category (empty-string key = uncategorized), and days-with-plans.

**Every week is recomputed from source on every digest.** That is what makes
plain last-write-wins converge: a late-synced entry, and an incomplete aggregate
that won a concurrent-LWW race on another device, both self-heal at the next
digest.

Cost stays bounded by batching — one plan read and one recorded-time read span
all four weeks, bucketed per week — unchanged aggregates skip the write (steady
state writes nothing), and tombstones are never resurrected.

The rollups render as `<recent_weeks>` (names resolved, newest first), so the
digest can spot month-scale pacing trends without re-reading a month of raw
entities.

## Bucketing is canonical, or LWW does not converge

"Recomputed from source on every digest" only self-heals when every device
computes the *same* value from that source. Device-local bucketing broke that:
`weekStartFor(span.start)` resolved through the reading device's zone, so a
laptop and a phone in different zones produced different totals for the same
past week and flapped the register between them forever — a convergence bug
wearing the costume of a bucketing bug.

Two rules make the computation a property of the data rather than of the reader:

**The fix rests on how `dateFrom` crosses the wire.** It is a local-typed
timestamp serialized with `toIso8601String()`, which emits **no zone suffix**,
and the receiver parses it back as local. Its *components* are therefore the
recording device's wall clock on every device that holds the entry — while the
instant it denotes is reader-relative, because each device resolves those
components in its own zone. Reading the components is what makes the answer a
property of the data; converting first (`toUtc()`, `toLocal()`) turns it back
into a reader-relative instant, which was the bug.

| Input | Canonical rule |
|-------|----------------|
| Recorded minutes | `recordedWallClock(span.start)` — `dateFrom`'s calendar components, read as-is |
| Planned minutes | already stable: keyed by date-only `dayplan-<date>` ids, never by an instant |
| Week key | `canonicalWeekStart` reads calendar **components** and returns a UTC-typed midnight; `weekRollupEntityId` hashes those, never a converted instant |
| Week label | `isoCalendarDate` formats those components; a converting read renders the canonical Monday as the preceding Sunday west of UTC |
| Recorded length | `canonicalRecordedDuration` subtracts the two ends' components. `dateTo - dateFrom` on the parsed values is reader-relative for the same reason the bucket was, so a DST-crossing interval is 60 minutes in one zone and 120 in another — and both would be stamped canonical |
| Planned length | `canonicalWallClockDuration` over the block's `startTime`/`endTime`, which are zone-less for the same reason |

**Canonical durations are confined to the rollup.** The rendered week context is
read on one device, beside a timeline lane that uses elapsed time, so switching
it too would make a DST-crossing entry read as 120 minutes in `<recent_days>`
and 60 in the timeline.

`Metadata.utcOffset` is deliberately **not** consulted. It records the offset of
the entry's *latest stamp* (`createdAt`, then each `updatedAt`, ADR 0114), not
of `dateFrom`, so a backfilled, cross-DST or cross-zone-touched entry carries an
offset that does not apply to its own timestamp — and it is absent on older
entries, which would put them on a different rule from everything else. The
components need neither.

The spanning read still widens a day at each end: for the ordinary local-typed
timestamp the stored instant and the components agree, but a UTC-typed
`dateFrom` (imported data) can sit up to 14 hours off the reader-local range.
Bucketing discards whatever falls outside.

**Which weeks** to compute still follows the reading device's calendar — "recent"
means recent to the user. Two devices straddling a Monday boundary may therefore
compute different *sets*, but never different *values*, so nothing flaps.

![Bucketing is canonical, or LWW does not converge](diagrams/coordination-protocol-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  state "v1 week_rollup:<Monday>" as V1
  state "v2 week_rollup_v2:<Monday>" as V2
  [*] --> V1: written by a build before the canonical rule
  [*] --> V2: written by this build, stamped recordedLocal
  V1 --> V1: never rewritten — inert, and never read again
  V1 --> V2: tombstone only, carried onto the new generation
  V2 --> V2: recompute (write skipped when unchanged and stamped)
```

</details>

The generations are **separate rows**, not one row migrated in place: nothing
rewrites a v1 register. A week gets a fresh v2 register computed from source,
and the v1 row is consulted only for its tombstone.

**The register id carries a generation: `week_rollup_v2:<Monday>`.** During a
staggered upgrade a device still on the previous build recomputes the *old* id
with the old reader-local rule and writes it back unstamped; had both
generations shared an id, the two builds would have overwritten each other for
as long as the rollout lasted — the exact loop this change exists to end.
Old-generation rows are inert with one exception: their **tombstones** are
still read, and carried forward. A week the user deliberately deleted must not come back to life
because the id generation changed underneath it, so `ensureWeekRollups` checks
the v1 id's tombstone before creating a v2 register — and, when a peer that had
not yet received that tombstone already created a live v2 row, applies the
deletion to it rather than merely skipping the recompute.

`WeekRollupEntity.bucketingRule` records which rule produced a register:
`recordedLocal` for canonical, null for legacy. The steady-state
skip-when-unchanged check requires the stamp as well as matching numbers —
matching numbers on a legacy register are a coincidence, not evidence.

`recentWeekRollups` renders **canonical registers only**. `ensureWeekRollups` is
fail-soft, so a refresh that threw part-way can leave legacy registers live
beside migrated ones; rendering both would feed the digest two bucketing rules
in one section without saying so. A failed migration therefore shows up as an
absent week rather than as a wrong trend.

# The other two upward channels

They predate this protocol and still carry their own traffic:

- **Day summaries** — `write_day_summary` → `<recent_days>`, carrying the
  distilled narrative. See [wake context](wake-prompt.md).
- **`propose_knowledge`** — coordinator-keyed even on per-day wakes, so durable
  learnings land in the coordinator's confirm loop directly.

# Visibility: the status chip

The Day page header shows a `DayAgentStatusChip` when the day's agent has
something to say.

![Visibility: the status chip](diagrams/coordination-protocol-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["attention"]}
  [*] --> idle
  idle --> working: wake for this day starts
  working --> idle: wake ends, newest event onTrack or none
  idle --> attention: attentionNeeded event arrives
  idle --> celebrating: dayClosed event arrives
  working --> attention: wake ends, newest event attentionNeeded
  working --> celebrating: wake ends, newest event dayClosed
  attention --> working: wake for this day starts
  celebrating --> working: wake for this day starts
  attention --> celebrating: newer dayClosed event
  celebrating --> attention: newer attentionNeeded event
  note right of working
    A running wake always wins;
    otherwise the NEWEST status
    event decides (onTrack or
    none means idle).
  end note
```

</details>

Idle renders nothing. The tooltip adds per-day token spend **for per-day
identities only** — coordinator-owned days show none, because the coordinator's
lifetime aggregate would misattribute other days. Tapping opens the agent internals
side panel (`AgentInternalsPanel`), as the header menu's "Agent details" entry
does — the same row and panel the goal and person pages offer.

Both facts come from `state/day_agent_persona_provider.dart`:
`dayAgentPersonaStateProvider` (the ADR §7 persona contract the character
animation will bind to) and `dayAgentTokenSpendProvider` (`getTokenUsageForAgent`
by agent id — **no new storage**).
