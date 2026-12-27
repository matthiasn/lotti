---
type: Feature Module
title: Sequence log and backfill
description: Causal accounting over (hostId, counter) pairs, bounded initial-onboarding suppression, why burned and unresolvable are deliberately different, and the deep-backfill round that repairs what counters cannot see.
resource: ../../../lib/features/sync/sequence
tags: [sync, sequence-log, backfill, gap-detection, deep-backfill]
status: stable
generated: { by: codex/gpt-6, at: 2026-12-13T18:45:42Z }
stale_after: 2027-03-13
sources:
  - id: sequence-heads
    resource: ../../../lib/features/sync/backfill/sync_sequence_head_tracker.dart
    title: Volatile origin heads and bounded automatic repair
    last_modified: 2026-09-26
  - id: periodic-recovery
    resource: ../../../lib/features/sync/backfill/sync_recovery_service.dart
    title: Periodic durable-intent recovery and awaited shutdown
    last_modified: 2026-12-13
  - id: tla-spec
    resource: ../../../specs/tla/SyncSequence.tla
    title: TLA+ model of the sequence log and backfill protocol
    last_modified: 2026-09-23
  - id: pipeline-spec
    resource: ../../../specs/tla/SyncPipeline.tla
    title: Composed sync pipeline, payload application and sequence repair
    last_modified: 2026-09-25
  - id: settlement-spec
    resource: ../../../specs/tla/OwnCounterSettlement.tla
    title: TLA+ model of settlement reads and durable resends
    last_modified: 2026-09-24
  - id: vc-service
    resource: ../../../lib/services/vector_clock_service.dart
    title: VectorClockService reservations, intent, pending map and counter numbering
    last_modified: 2026-09-25
  - id: metadata-service
    resource: ../../../lib/logic/services/metadata_service.dart
    title: Journal entry ids chosen before the clock is reserved
    last_modified: 2026-09-24
  - id: adr-0065
    resource: ../../../docs/adr/0065-model-checked-sync-sequence-reservations.md
    title: ADR 0065 — model-checked sync sequence reservations
    last_modified: 2026-09-23
  - id: adr-0077
    resource: ../../../docs/adr/0077-a-reservation-names-the-id-written.md
    title: ADR 0077 — a reservation names the id that is written
    last_modified: 2026-09-24
  - id: sequence
    resource: ../../../lib/features/sync/sequence
    title: SyncSequenceLogService
    last_modified: 2026-09-23
  - id: sequence-db
    resource: ../../../lib/database/sync_db_sequence.dart
    title: Sequence-log persistence, mapping repair and guarded own binding
    last_modified: 2026-09-23
  - id: journal-receive
    resource: ../../../lib/features/sync/matrix/sync_event_processor_journal_handlers.dart
    title: Journal receive and sequence mapping
    last_modified: 2026-08-06
  - id: agent-receive
    resource: ../../../lib/features/sync/matrix/sync_event_processor_agent_handlers.dart
    title: Agent receive and sequence mapping
    last_modified: 2026-08-06
  - id: notification-receive
    resource: ../../../lib/features/sync/matrix/sync_event_processor_notification_handlers.dart
    title: Notification receive and sequence mapping
    last_modified: 2026-08-06
  - id: consumption-receive
    resource: ../../../lib/features/sync/matrix/sync_event_processor_consumption_handlers.dart
    title: Consumption-event receive and sequence mapping
    last_modified: 2026-07-05
  - id: backfill-response
    resource: ../../../lib/features/sync/backfill/backfill_response_handler.dart
    title: Backfill payload proof, response handling and own-counter settlement
    last_modified: 2026-09-24
  - id: status
    resource: ../../../lib/database/sync_sequence_status.dart
    title: SyncSequenceStatus
    last_modified: 2026-06-06
  - id: backfill
    resource: ../../../lib/features/sync/backfill
    title: Backfill request and response services
    last_modified: 2026-12-13
  - id: onboarding-sync
    resource: ../../../lib/features/sync/onboarding/onboarding_sync_service.dart
    title: OnboardingSyncService
    last_modified: 2026-08-03
  - id: onboarding-db
    resource: ../../../lib/database/sync_db_onboarding.dart
    title: Durable onboarding suppression storage
    last_modified: 2026-08-03
  - id: re-sync-ui
    resource: ../../../lib/features/sync/ui/re_sync_modal.dart
    title: Historical sync selection and retry UI
    last_modified: 2026-08-05
  - id: historical-sync
    resource: ../../../lib/features/sync/services/historical_sync_service.dart
    title: Historical sync staging and failed-row retry
    last_modified: 2026-08-05
  - id: watermarks
    resource: ../../../lib/database/sync_db_watermarks.dart
    title: The contiguous-prefix watermark, counted from counter 1
    last_modified: 2026-09-25
  - id: sync-db-migration
    resource: ../../../lib/database/sync_db.dart
    title: Sync database migrations — v30 drops watermarks cached across a counter-0 row
    last_modified: 2026-09-25
  - id: adr-0080
    resource: ../../../docs/adr/0080-a-present-counter-ranks-above-an-absent-host.md
    title: ADR 0080 — a present counter ranks above an absent host, and new hosts start at 1
    last_modified: 2026-09-25
  - id: journal-replication-spec
    resource: ../../../specs/tla/JournalReplication.tla
    title: TLA+ model of journal entry replication and conflicts
    last_modified: 2026-09-25
  - id: deep-backfill
    resource: ../../../lib/features/sync/deep_backfill
    title: Deep backfill — inventory rounds, the batch diff and per-type stores
    last_modified: 2026-09-27
  - id: deep-backfill-spec
    resource: ../../../specs/tla/DeepBackfill.tla
    title: TLA+ model of the deep-backfill inventory round
    last_modified: 2026-09-27
  - id: deep-backfill-requests
    resource: ../../../lib/database/sync_db_deep_backfill.dart
    title: Outstanding deep-backfill requests (sync DB v31; v32 adds the media size asked for)
    last_modified: 2026-09-27
  - id: deep-backfill-media-spec
    resource: ../../../specs/tla/DeepBackfillMedia.tla
    title: TLA+ model of the files behind image and audio entries in a deep-backfill round
    last_modified: 2026-09-27
  - id: entry-media
    resource: ../../../lib/features/sync/media/entry_media.dart
    title: The one resolution of an entry's media file every sync path shares
    last_modified: 2026-09-27
  - id: attachment-saver
    resource: ../../../lib/features/sync/matrix/pipeline/attachment_saver.dart
    title: Received files replace a local copy only when larger
    last_modified: 2026-09-27
  - id: adr-0083
    resource: ../../../docs/adr/0083-model-checked-journal-replication.md
    title: ADR 0083 — model-checked journal replication
    last_modified: 2026-09-25
---

# The accounting layer

`SyncSequenceLogService` records which `(hostId, counter)` pairs are known
locally and tracks each through a lifecycle. It is what turns "we replicate
events" into "we can prove nothing was lost".

`SyncSequenceStatus` has nine values:

| Status | Meaning |
|--------|---------|
| `received` | Received and processed successfully |
| `missing` | Gap detected — expected but not yet received |
| `requested` | A backfill request has been sent |
| `backfilled` | Arrived via backfill after being marked missing |
| `deleted` | The responder has no row for the payload. For a journal entry that means one purged by a build before ADR 0095; a purge now keeps a tombstone, which is served like any version. Only a device that held the payload says so: a relay whose own row for the counter is still `missing` or `requested` stays silent, since `deleted` is terminal at the requester. A device that purged such an entry refuses a late copy it held at least as new ([ADR 0131](../../../docs/adr/0131-current-builds-repair-what-old-builds-left.md)) |
| `unresolvable` | Receiver gave up — **reopenable** |
| `reserved` | A local vector-clock counter is reserved, not yet written |
| `burnPending` | A reservation was released without a payload; the broadcast is not out yet |
| `burned` | Authoritatively confirmed to carry no payload — **terminal**, except an own counter an older build burned under the wrong id while a payload carries it, which a one-time startup sweep rebinds (ADR 0131) |

## Counters start at 1

A host hands out counters `1, 2, 3, …` (`firstVectorClockCounter`), which is
what the protocol assumes throughout: a watermark of 0 means "nothing resolved
yet", gap detection materializes `watermark + 1 .. counter - 1`, and the
contiguous-prefix watermark counts from 1. `SyncSequence.tla` models the same
numbering.

Hosts that builds before
[ADR 0080](../../../docs/adr/0080-a-present-counter-ranks-above-an-absent-host.md)
created handed out 0 first, and continue from wherever they are. Their counter
0 sits outside the prefix: the watermark rebuild ignores rows below 1 (reading
one as the first of the prefix shifted every later row by one, so a contiguous
run read as 0 and a run with a hole read past it), and gap detection never
marks it missing. Sync database schema v30 dropped the watermarks the old
rebuild had cached for such hosts, so each is rebuilt on its next read. Because gap detection never marks it missing, no peer requests a lost counter 0 of such a host; instead the host resends its own counter-0 payload once at startup after it updates (`BackfillResponseHandler.resendOwnCounterZero`, [ADR 0130](../../../docs/adr/0130-legacy-sync-rows-are-repaired-without-asking.md)).
It is usually superseded, being that host's first write, and the next version
of the same payload carries its clock. A device that never handed out a
counter moves its watermark from 0 to 1 at startup and skips 0 altogether.

**Restored stores keep counters unique.** The next counter is kept in
`SettingsDb`; at startup `VectorClockService` raises it above the highest
counter of this host the sequence log records
(`highestRecordedCounterForHost`), so settings restored from an older backup
never hand out a counter a payload already carries. A sync database restored
from a backup lacks the rows written after its snapshot, and an own counter
with no row is answered as burned: the sequence log population runs once more
after such a restore (the `sync.sqlite.restored` marker
`restoreDatabaseFromBackup` writes), recording every counter the stored
payloads carry again — journal entries, links, agent rows, notifications,
consumption events, entity definitions and AI configurations. Reservations wait for that pass
(`VectorClockService.holdReservationsWhile`), and the catch-up runs once more
after it, so a counter only a stored payload records is not handed out before
the log knows it ([ADR 0135](../../../docs/adr/0135-ordering-and-restores-hold.md)).

# Own-host reservations

A local write reserves its counter *before* the write path gets it, so a crash
between reservation and write leaves an auditable row rather than an invisible
hole. The caller names the payload the counter is for — its id and payload
type — whenever it knows it, and every write path in the app does. The
`reserved` row records that name as an **intent**: not a binding, but enough
to prove later whether the write landed, from the payload's own vector clock.

The name must be the id the write lands under, because settlement only ever
looks at the name. For journal entries `MetadataService.createMetadata` picks
the id — a caller's explicit `id`, a uuidV5 of `uuidV5Input`, or a fresh v1 —
and reserves the clock naming it, so a create path with a caller-chosen id
passes that id in. Replacing the id afterwards with `copyWith(id: ...)` is a
defect: the counter would be settled by an id that was never written, burned
although its entry is on disk, or bound to an unrelated entity whose clock
happens to cover it
([ADR 0077](../../../docs/adr/0077-a-reservation-names-the-id-written.md)).
The outbox bind overwrites the name with the id it actually sent, so the
mismatch only surfaces after a crash, or a swallowed enqueue failure, before
that bind.

If the sequence-log insert fails, the reservation — intent included — is
recorded in the settings database instead, next to the watermark, and startup
moves it into the log (`migrateUnrecordedReservations`) before its own
settlement pass. Incoming backfill requests can race that migration. Settlement
treats a settings record as a `reserved` row. Only when both stores refuse does
reserving throw, and then no write uses the counter.

`VectorClockService` also keeps the reservations this process has neither
bound nor released in a process-local **pending** map. Only a pending counter
can still land, and a crash forgets the map, so "not pending" means no live
write will ever settle the counter.

A row becomes `received` only once the payload is durably in the outbox: the
enqueue writer binds each counter right after its outbox insert, and the write
paths no longer bind before enqueueing. A crash between the payload commit and
the enqueue therefore leaves the row `reserved`, where startup finds it —
before, the early bind hid such a write for good.

![Own-host reservations](diagrams/sequence-and-backfill-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Missing"]}
  [*] --> Reserved: reserve VC counter, naming the payload
  Reserved --> Received: outbox enqueue binds it
  Reserved --> BurnPending: reservation released
  Reserved --> Received: settled, payload clock covers the counter
  Reserved --> Burned: settled, no live write and payload never landed
  BurnPending --> Received: settled, payload clock covers the counter
  BurnPending --> Burned: settled, unresolvable marker enqueued

  Missing --> Requested: backfill batch sent
  Requested --> Backfilled: verified payload arrives
  Requested --> Deleted: responder confirms purge
  Requested --> Burned: peer applies originator's unresolvable=true
  Requested --> Unresolvable: backfill retries exhausted
  Missing --> Unresolvable: amnesty aged out
  Unresolvable --> Requested: later hint reopens
  Unresolvable --> Missing: ask peers again

  Burned --> [*]: terminal non-event
  Deleted --> [*]
  Backfilled --> [*]
```

</details>

## Settling an own counter

`BackfillResponseHandler.settleOwnCounter` is the single decision for an own
counter nothing has bound yet — no row, `reserved`, or `burnPending`. The
backfill responder, the VC release handler, startup and periodic reconciliation
all use it:

1. If the reservation names its payload — on the row, in its settings
   fallback record, or in the pending map — and that payload's own-host clock
   covers the counter, the write landed or a later write of the same payload
   superseded it. The payload is resent first — durably, a failed enqueue
   throws — and only then is the counter bound (never over a `received` or
   `burned` row). A failed or interrupted resend therefore leaves the row
   unsettled for the next recovery pass or request; binding first would hide it
   behind `received` with nothing sent. Each settlement queues the current
   payload independently of batch deduplication: an earlier best-effort attempt
   may have failed silently, and even an earlier successful resend may contain
   an older version of the same payload. After a successful durable resend,
   its key is added to the batch set for ordinary responses. The outbox writer
   may have bound the row itself, in which case the guarded settlement bind
   loses and the ordinary response path re-reads the row without duplicating
   that resend. Journal enqueue also propagates a failed read of the stored
   row, and refuses a missing one. The reservation stays retryable until the
   row can be queued.
2. Otherwise, if the counter is pending, or the payload's store is not wired
   yet (the agent repository arrives after sync starts), it is deferred.
   Wiring the store settles the orphans that waited for it.
3. Otherwise, if a `reserved` row names no payload, nothing can prove it
   either way and it is deferred until the requester gives up.
4. Otherwise no payload carries the counter. The authoritative burn marker
   must reach the durable outbox through `enqueueMessageOrThrow` before the
   sequence row becomes `burned`. The ordinary enqueue API logs and swallows
   persistence failures, so it cannot establish this precondition. A failure
   leaves the reservation retryable by the next periodic pass or request.

`SyncRecoveryService` runs at startup and every backfill request interval while
the real sync stack is alive. Each pass first migrates fallback reservations
from SettingsDb, then settles own counters. Migration failure does not prevent
settlement of rows already in the sequence log. Passes never overlap; a failed
pass is logged and the next timer tick retries. This local durability repair
does not depend on a peer requesting the counter or on automatic backfill being
enabled. Active writes and unavailable stores remain protected by the settlement
guards above. The unnamed-reservation audit runs once after a successful pass.

Startup tracks the first pass, and `ServiceDisposer` drains active recovery
before closing the outbox or databases. Manual requests, periodic passes and
queue-drain nudges share one active backfill pass. A drain during a pass
queues one follow-up. Shutdown stops the timer, drops that follow-up and
waits for both the active pass and cancellation of the queue-depth listener.
These drains have no timeout because the pass still needs its stores.
A slow pass therefore delays shutdown or a profile switch until it finishes;
the later GetIt disposal hook then observes an already-drained service.
Stopping or suspending the app stops progress; the guarantee still assumes
the app eventually runs with usable stores and fair timer scheduling.

If both the sequence-row lookup and the settings fallback lookup miss,
settlement re-reads the sequence log before deciding. Migration inserts that
row before removing the fallback, so it can move the intent between the first
two reads. The re-read recovers the moved intent, including unnamed reservations
and already-settled rows. A read failure propagates and leaves recovery retryable.

Pending is read before the payload clock: a counter that is not pending can
never become pending again, so its payload cannot land between the two reads
and turn the burn into a false one.

A release — a rejected write, a throwing scope, `commitWhen: false` — first
marks the row `burnPending` and records the reservation's payload on it, and
only then leaves the pending map, so a request answered in between still knows
what to look for. The burn handler then settles the counter, so a release can
never burn a counter whose payload landed anyway: that happens when a step
after the commit throws and an outer scope reads the write as failed.

Startup reconciliation settles every `burnPending` row and every `reserved`
row that names its payload. Unnamed `reserved` rows are still only audited:
without a name, a crash between the payload write and its binding cannot be
told apart from a write that never happened.

`SyncSequenceCache` remembers a successful binding for five minutes and makes a
repeated call idempotent; a later call reaches the database again in case
lifecycle state changed. Counted `sequence.recordSent.write` and
`sequence.recordSent.duplicate` diagnostics preserve the ratio between useful
writes and redundant attempts without logging every binding.

## The formal model

[`specs/tla/SyncSequence.tla`](../../../specs/tla/SyncSequence.tla)
model-checks this lifecycle with TLC for one originator and its peers, under
bounded crashes and injected faults. Within its configured bounds, it checks
that committed payloads are never burned, received rows are backed by data,
and `burned` is terminal. It records each reservation's name separately from
the entity its write targets; letting the two differ (`MisnamedReservations`)
reproduces both the false burn and the wrong-entity bind, so every checked-in
configuration keeps them equal. Its liveness configurations additionally check that
committed writes reach every peer and requests eventually settle, under the
model's fairness and fault assumptions.

[`specs/tla/OwnCounterSettlement.tla`](../../../specs/tla/OwnCounterSettlement.tla)
expands the abstract settlement into separate intent reads, migration writes,
outbox enqueue and binding. It checks migration races and earlier batch answers
that silently fail or contain an older payload version. These bounded models
check the design, not all executions of the Dart implementation; deterministic
handler regressions exercise those same interleavings in the code.
`SyncPipeline` adds a shared state machine spanning reservation, durable outbox,
attachments, room history, typed application, sequence receipts and backfill.
Requests, resends, hints and burns use the same queues as ordinary traffic.
Its [scope and environment obligations](../../../specs/tla/README.md#syncpipeline--the-composed-sync-protocol)
separate bounded end-to-end model checks from implementation conformance and
from unconditional delivery claims; in particular, a lost unobserved tail
cannot be repaired by sequence gaps alone.
[`specs/tla/README.md`](../../../specs/tla/README.md) lists each configuration's
scope, assumptions and mutation checks.

# `burned` versus `unresolvable`

Both mean "no payload will arrive here", and the split is deliberate.

**`burned` is the authoritative non-event.** The originating host — or a peer
applying that host's `unresolvable=true` broadcast, since the originator is
authoritative for its own counters — confirms the counter carries no payload.
Like a voided number in a monotonic invoice sequence. Terminal, never reopened.

**`unresolvable` is the receiver's give-up.** A `missing` or `requested` row
exhausted backfill retries (`retireExhaustedRequestedEntries`) or aged past the
7-day amnesty (`retireAgedOutRequestedEntries`). The payload may still be
recoverable from some peer, so it stays reopenable by a fresh origin head, a
later hint or the "ask peers again" action.

Both count as resolved for the contiguous-prefix watermark
(`SyncSequenceStatusX.isResolved` — the single source of truth mirrored by the
watermark CTEs and the `idx_sync_sequence_log_resolved_host_counter` partial
index), so neither blocks progress.

# Gap detection rules

- Detection runs for hosts already seen online, plus the current originating
  host. A counter from a never-seen host is recorded but not turned into a gap.
- Sent entries from this device are recorded so peers can request them later.
- **Later vector clocks do not automatically close gaps.** Explicit coverage is
  required — see [vector clocks](vector-clocks-and-conflicts.md).
- A counter is answered only from the entity it was spent on. A later entry of
  the same host whose clock covers the counter is not a substitute: a clock
  shows the host wrote that entry at or after the counter, not that the
  counter was spent on it.
- Each host's contiguous resolved watermark is persisted in
  `sync_sequence_watermarks`. Migrated hosts warm that row lazily on the first
  `getLastCounterForHost`, so startup does not recompute every historic host
  with the compatibility `ROW_NUMBER` scan.
- Advancing a watermark walks every resolved row above it, so it first probes
  `current + 1` by primary key and stops there when that counter is absent or
  unresolved. A watermark held behind a hole that never fills would otherwise
  rescan the whole log above it after every bulk insert, inside the sync
  database's write transaction.

## Payload proof and contradictory mappings

For every exact-attachment, sequence-tracked file payload, the vector clock
decoded from the named attachment generation is the proof source. Journal and
notification envelopes distinguish that clock from the envelope's announced
clock; agent entity and link receipts already derive their recorded clock from
the decoded payload. A `(hostId, counter)` mapping is recorded only when the
payload clock reaches the announced counter. Covered clocks are subject to the
same proof before they can suppress gap detection. An attachment whose payload
is behind its envelope therefore creates neither a mapping nor a synthetic gap,
and replaying the same stale event remains a no-op.

After applying an exact payload, the receiver compares every historical row
bound to the same payload id and type with the canonical local payload clock.
Bindings beyond that clock are retired explicitly:

- `received` and `backfilled` rows become reopenable `unresolvable` rows;
- actionable rows retain their lifecycle status so a genuine payload can still
  arrive; and
- every contradictory row loses both its payload id and mutable path hint.

The repair is idempotent because repaired rows no longer match the payload
binding query. In-memory watermark and materialization caches are cleared when
any row changes. Exact journal, notification, agent entity, and agent link
events use this proof-and-repair path. Legacy path-only envelopes retain the
historical behavior for mixed-version peers because they cannot prove which
generation a mutable sidecar path returned.

# Discovering a lost final update

After own-counter settlement, each recovery pass queues the highest settled own
counter in the optional `requesterSequenceHead` field of an empty
`backfillRequest`. Old peers accept the existing message shape and ignore the
extra field. The outbox coalesces pending and leased announcements by host;
a later tick publishes a newer head after that immutable row drains. Receiving
an announcement never nudges another announcement.

`SyncSequenceHeadTracker` retains the greatest observed head for each origin
for three request intervals. This is volatile discovery state, never a receipt.
The next automatic pass materializes absent counters **through the head itself**
in bounded slices. Its scan cursor progresses independently of unresolved old
gaps, and rotates hosts when the pass budget cannot cover everyone. A failed
slice does not advance the cursor. Expiration or a restart forgets the cursor;
a later announcement reconstructs discovery from durable sequence rows.

While an origin keeps announcing, bounded repair can revisit old, exhausted or
`unresolvable` gaps. The oldest attempts are selected first, with the existing
retry cooldown and pending/leased request deduplication. The durable outbox
insert comes before a guarded status update that cannot overwrite a concurrent
receipt, burn or deletion. Reopening a retired gap also shortens its cached
resolved watermark. Without a fresh origin, normal age and retry limits apply.
Head repairs and eligible ordinary gaps share each batch by alternating unique
candidates. The first source rotates across competing passes, so even a batch
limit of one gives both sources capacity.

Bridge walking, onboarding preflight and active snapshot coverage still suppress
automatic requests. Promised snapshot ranges do not advance the scan cursor:
an aborted transfer must leave the missing range discoverable. A serialized
onboarding check at enqueue prevents a newly adopted range from racing dispatch.

![Discovering a lost final update](diagrams/sequence-and-backfill-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Origin as Origin recovery
  participant Outbox as Durable outbox and room
  participant Tracker as Receiver head tracker
  participant Repair as Automatic backfill
  participant DB as Receiver sequence log
  Origin->>Outbox: enqueue settled own head
  Outbox->>Tracker: observe head, refresh expiry
  Repair->>Tracker: materialize bounded slice
  Tracker->>DB: insert absent counters through head
  Repair->>Tracker: load eligible repair batch
  Tracker->>DB: read gaps and queued requests
  Repair->>Outbox: durably enqueue requests
  Repair->>DB: guarded requested update
  Note over Tracker,DB: Announcements never create receipts
```

</details>

The source must eventually run and reannounce, automatic backfill must be
enabled, and the receiver must get processing opportunities while heads are
fresh. Named payloads or their authoritative deletion/burn records must remain
available. This does not promise repair after permanent source loss or purging
all copies. The composed model's exact bounds and clock abstraction are listed
in the [formal model scope](../../../specs/tla/README.md#syncpipeline--the-composed-sync-protocol).

# Requesting

`BackfillRequestService` sends bounded batches of missing counters on a
2-minute interval (`backfillRequestInterval`, up to
`backfillProcessingBatchSize` = 2000 per pass, each counter requested at most
`backfillMaxRequestCount` = 10 times), supports a manual full historical
backfill, and can re-request entries previously requested but never resolved.

A pass's batch is not necessarily one Matrix event. A request travels inline
— base64 JSON in the event body, then Megolm-encrypted — and the Matrix SDK
rejects a send body over 60 000 bytes with `EventTooLarge`, a deterministic failure. A request queued too large before the split goes out as a one-child bundle (see the send path). The outbox
enqueue writer therefore splits a request whose JSON exceeds
`SyncTuning.maxInlineBackfillRequestJsonBytes` (30 000, about 440 entries)
into consecutive rows in one transaction (`splitBackfillRequestEntries`, exact
byte accounting, order kept). Each row's subject records its own entry count,
and the pending-request filter reads every `backfillRequest:` row, so the
pieces dedupe like one request.

Ordinary `missing` rows retain the 10-minute ordering debounce. Fresh origin
heads use the bounded discovery path above without that debounce. A queue-drain
nudge bypasses only that debounce: a row already marked `requested` must be at
least one hour past `lastRequestedAt` before another automatic request. Rows
that entered `requested` without that timestamp use `updatedAt` as the retry
anchor, so every suppressed or failed request eventually becomes eligible.
Manual full backfill and the explicit re-request action bypass this automatic
cooldown.

Backfill observability deliberately distinguishes work from polling. Gap
detections, ranges, filtered queued rows and sent-request counts are logged for
every actionable event, including manual full-history backfill. The frequent
`no actionable entries` and `no missing entries` outcomes are counted samples,
so a no-op storm is still visible by its cumulative total without producing a
line for every timer or drain nudge.

# Initial-onboarding suppression

The full *All* transfer opened from the Add Device sheet coordinates a
target-specific suppression round. Other re-sync ranges and manual backfill do
not use it. When the joining device consumes a peer handover, it persists an
inbound `awaitingBegin` preflight **before Matrix login starts background
timeline processing**. Automatic backfill is blanket-blocked during this short
phase, closing the queue-drain race that previously allowed one 250-counter
request before the sender's Begin arrived. A user-triggered full backfill or
re-request remains available throughout.

The inviting device captures the exact verified Matrix user/device pair,
persists an outbound round, queues `onboardingSnapshotBegin`, and waits for that
device's durable `onboardingSnapshotAccepted` before staging history. If the
inviter chooses a partial transfer, dismisses the history sheet, or closes Add
Device after verification without opening history, it instead queues an
empty-range Begin followed by a complete End. Add Device hands cleanup to the
history sheet only once that sheet opens, and the history sheet disarms its own
cleanup only after `beginOutbound` succeeds. The empty Begin atomically adopts
the provisional gate but claims no covered counters, so automatic backfill is
no longer blocked while the partial or declined flow continues.

Once a full round is active, the sender fetches undecoded rows and performs
decode, preparation, persistence and enqueue inside each retained item action.
One malformed payload therefore cannot abort the rest of its page. Failed rows
are logged and retained in the result while later work continues. Hidden journal
links remain part of the replicated history. Journal entries complete first;
the sender then reads serialized link rows in bounded source-ID pages, so it can
check later-page endpoint outcomes without retaining every link payload for the
whole interval. Journal and agent links are
dependent items: a link is retained without enqueue when either in-range
endpoint fails, and retry preserves entity-before-link ordering. The End barrier
is not queued while any failures remain: the sheet summarizes them and retry
acts only on those retained rows. A successful retry completes the round;
dismissing the sheet during staging, retry or the partial summary aborts it,
and a disposed sheet cannot later enqueue End.

**Embedding vectors follow End, never precede it.** Once the full round's End
is enqueued, the sheet sends the current version of every vectors register
(`HistoricalSyncService.sendEmbeddingVectors`): they are low priority, and
staged before End they would delay it. A register that cannot be enqueued is a
`ReSyncItemType.embeddingVectors` failure, retried with the others; its retry
never queues End again, because the round is already complete
([embedding vectors sync](../ai/embedding-vector-sync.md)).

![Initial-onboarding suppression](diagrams/sequence-and-backfill-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Active"]}
  [*] --> AwaitingAcceptance: sender persists begin
  AwaitingAcceptance --> Active: target persists lease and accepts
  AwaitingAcceptance --> Ending: acceptance times out, abort queued
  Active --> Ending: sender queues end barrier
  Ending --> Completed: Matrix sends complete end
  Ending --> Aborted: Matrix sends aborted end, cooldown remains
  Active --> [*]: lease timestamp expires
  Ending --> [*]: lease timestamp expires
  Completed --> [*]
  Aborted --> [*]: original lease expires
  note right of AwaitingAcceptance: Sender-side lifecycle
```

</details>

![Initial-onboarding suppression](diagrams/sequence-and-backfill-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Adopted"]}
  [*] --> AwaitingBegin: handover persists gate before login
  AwaitingBegin --> Adopted: targeted Begin atomically installs range lease
  AwaitingBegin --> Adopted: empty Begin releases declined or partial transfer
  AwaitingBegin --> Cancelled: login or room setup fails
  AwaitingBegin --> [*]: fixed one-hour expiry
  Adopted --> [*]
  Cancelled --> [*]
  note right of AwaitingBegin: Receiver-side preflight lifecycle
```

</details>

The persisted state strings also include receiver preflight states
`awaitingBegin`, `adopted`, and `cancelled`, alongside round states
`awaitingAcceptance`, `active`, `ending`, `completed`, and `aborted`.
`awaitingBegin` is a durable blanket gate with no claimed sender host or
coverage. Preflight checks are scoped to the currently logged-in Matrix user,
so a stale row from a previous account cannot block the active account. The
targeted Begin installs its bounded range row and marks every unexpired
matching-user preflight `adopted` in one database transaction. A restart
therefore preserves the gate, while a failed provisioning attempt cancels its
own gate before restoring any previous Matrix session. Preflight creation runs
before that session is changed, so a creation failure leaves the previous
account connected. If no Begin or explicit empty-range release ever arrives,
expiry releases automatic repair after one hour.

`ending` keeps sender-side filtering alive while the
low-priority end barrier drains; the sender terminalizes it only when Matrix
confirms that event was sent. If End shares an outbox bundle, the transport
callback receives the original logical bundle and inspects its children; the
wire bundle has already moved those children into an attachment. Sender echoes
are consumed by the sent-event registry and are not a lifecycle signal. On the
receiver, an inbound round is
only `active` and transitions directly to `completed` or `aborted` when its
matching End arrives. A completed round stops suppressing immediately. An
aborted round deliberately remains suppressive until its original lease
expires, giving a failed full transfer the same hour-scale cooldown as a
disconnected sender. Partial transfers use the empty-range release instead.
Expiry is not another stored state:
suppression queries require `expiresAt` to remain in the future. The fixed,
non-renewing lease is one hour.
A duplicate begin can re-acknowledge a still-active round, but never renews its
timestamps or reopens a completed, aborted or expired round. A restart
therefore preserves the same bound; a disconnected sender cannot suppress
repair forever.

The begin freezes a `coverageUpperBounds` map from every origin host in the
sender's resolved sequence history to that host's highest included counter.
While the inbound lease is active, automatic request selection omits counters
at or below those per-host bounds before applying per-host quotas. Once the
sender learns the accepting device's host id, it likewise ignores already-sent
backfill requests from that exact device for every covered origin range before
applying the response cap. Requests from other devices, unknown origin hosts
and counters above the snapshot remain actionable.

Automatic request processing checks the blanket preflight before reading
missing rows. Its authoritative final preflight/range check and the durable
outbox enqueue run inside the same process-local serialization gate used by
preflight and targeted-Begin installation. Begin therefore linearizes either
before that final check or after the outbox row exists; it cannot land between
the check and persistence. The final check also reloads range coverage, so a
pass that started reading before Begin filters the newly covered counters
before it can enqueue. Once acceptance is durable,
sender-side processing also filters any older request from the target host that
reached the room just before Begin.

Begin and Accepted use a dedicated negative priority ahead of the normal
high-priority queue. Negative-priority rows are standalone dequeue boundaries,
so neither a pre-existing history backlog nor unrelated children in the same
transport bundle can consume the one-minute acceptance timeout. Before history
is staged, the sender emits its own authoritative `burned`
counters at or below its origin-host bound as compact ranges, with at most 250
represented counters per event. It cannot claim burns for other origin hosts;
any genuine residual gaps there become eligible when the barrier or lease ends.
The recipient converts only unresolved rows to terminal `burned`;
payload-backed terminal rows win over a contradictory manifest. The receiver
also caps an inbound terminal event at 250 counters before touching the
database.

After all journal and agent rows are staged, `onboardingSnapshotEnd` is queued
at low priority. Existing high, normal and earlier low outbox rows therefore
send first. The receiver treats End, whether direct or nested in an outbox
bundle, as a second, durable inbound barrier: if an older row in the same room
is still enqueued, leased or retrying — including an attachment wait whose next
due time is in the future — the containing event remains retrying without the
generic attempt cap. It can release suppression only after those older rows
commit or become abandoned. A completed End then calls `nudgeAfterDrain`,
bypassing the normal ten-minute missing-row debounce while still respecting
prior-request cooldowns. If another backfill pass is active, the drain nudge is
coalesced and runs immediately after that pass finishes instead of being
dropped. If the sender crashes before staging the end, the one-hour lease
releases repair instead. An explicit abort also waits out that original lease;
it does not turn a staging failure into an immediate request storm. This
intentionally risks delaying a genuinely missing counter for up to an hour;
the trade is bounded convergence in exchange for avoiding thousands of
redundant 250-counter requests on a slow onboarding device.

# Responding

`BackfillResponseHandler` answers with one of four outcomes:

| Outcome | When |
|---------|------|
| Exact payload resend | The responder still has it |
| `deleted` | The responder has no row for the payload — for a journal entry, one purged by a build before ADR 0095. A soft deletion, or a purge's tombstone of one, is resent like any payload. Only a device that held the payload says so: a relay whose own row for the counter is still `missing` or `requested` stays silent, since `deleted` is terminal at the requester |
| `unresolvable` | **Only ever sent by the originating host for its own counter.** The receiving peer classifies an incoming `unresolvable=true` as the terminal `burned` state — the wire flag is unchanged, so old and new peers interoperate |
| A newer payload of the counter's own entity, with a mapping hint | The entity's clock has moved past the counter |

A request for one of the responder's own counters that nothing has bound yet
is answered through [settling](#settling-an-own-counter): a covered intent is
durably resent and then bound, a pending or unnamed reservation is left unanswered without
starting the cooldown, and anything else is burned.

Responses are rate-limited and cooled down per `(hostId, counter)` — 5-minute
cooldown, a 1-minute rate window — so repair traffic cannot turn into its own
feedback loop.

An exact sequence row is not sufficient evidence by itself. Before resend, the
handler loads the current payload and distinguishes absence from an absent
vector clock. A missing payload follows the per-type `deleted` path. A
soft-deleted payload is not missing: journal entries, agent entities and agent
links are loaded with their deletion and resent like any version, so a lost
deletion reaches the requester (ADR 0081, ADR 0083); `deleted` means the row is
gone. A present
payload whose clock is null, lacks the requested host, or is behind the counter
is rejected before any resend. The originating host answers that rejection with
only `unresolvable`; a relay stays silent, as it does for a foreign counter it
holds no row for. A relay used to search later resolved rows of the same host
and answer with the first whose clock covered the counter. That entry was
usually another entity: the requester recorded the counter as received under
it, never asked again, and the change written at that counter never arrived.
`SyncPipeline.tla` verifies a hint against the counter's own entity
(`VerifyHint`), and the requester now refuses a hint for an entity other than
the one its row names, both when it stores the hint and when it verifies one;
the first recorded mapping stands, since current builds only answer from the
counter's own row and a disagreeing answer comes from an older relay. A payload of the counter's own entity whose clock is
ahead is a valid superseding answer and travels with a mapping hint.

Within a response batch, resend deduplication uses `(payloadType, payloadId)`.
An agent entity, journal entry, link, or notification with the same raw ID must
not suppress another family's resend. Full notifications and state updates are
also separate keys. Repeated counters for the same family and ID still share
one payload resend; each counter keeps its own hint/receipt handling.

The hint and payload may arrive in either order. A first-arriving hint remains
`missing` or `requested` with its payload id until the payload is locally
available. The later receive path verifies it with the decoded payload clock;
an already-present payload is verified immediately. Duplicate hint, payload,
and replay processing does not downgrade a resolved row.

# Deep backfill

Counter backfill can only repair a hole between `(hostId, counter)` pairs a
device has recorded, and a responder only answers a counter its own log maps
to a payload. History an installation never recorded — the populate sweep
records only each row's current clock, gap detection skips hosts it has not
seen, and a record a device never heard of leaves no counter to be missing —
is out of its reach. Deep backfill compares the records themselves. It is a
manual round, started from *Settings → Sync → Maintenance*, and the protocol
is model-checked in [`specs/tla/DeepBackfill.tla`](../../../specs/tla/DeepBackfill.tla)
before it was built; its README section lists the nine design rules and the
counterexample each prevents.

`DeepBackfillService.runRound` pages every registered store by id and
enqueues `SyncMessage.deepBackfillInventory` batches of
`SyncTuning.deepBackfillBatchSize` records, each record an id and its clock —
tombstones included, since a deletion is a clocked version. An agent record
also names its agents (`agentIds`), and the requester leaves out the records
of an agent it deleted, which it would refuse
([ADR 0128](../../../docs/adr/0128-deletions-stick-across-purges-retypes-restores-and-backfill.md)). A batch also
names its id range `[rangeStart, rangeEnd)` and the open conflict versions in
it. **The ranges of a round tile the whole keyspace**: the first is unbounded
below, the last above, each starts where the previous ended (a one-row
lookahead reads the next page's first id), and a store without rows sends one
empty batch covering everything. Only then can a peer tell "the advertiser
has no row for this" from "this record is in another batch".

![Deep backfill](diagrams/sequence-and-backfill-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant A as Advertiser
  participant B as Peer
  A->>B: deepBackfillInventory (ids, clocks, range, open conflicts)
  Note over B: one range read per table,<br/>diffDeepBackfillBatch in memory
  B->>A: deepBackfillRequest (ids B lacks or holds older/concurrent)
  B-->>A: payloads B holds newer, concurrent, or alone (push)
  A-->>B: current row and open conflicts of each requested id (answer)
  Note over A,B: every payload goes through the type's own write decision
```

</details>

Each peer diffs a batch in `DeepBackfillService.handleInventory`: one range
query per table (`DeepBackfillStore.range`, a primary-key scan) and, for
journal entries, one over open conflicts; then `diffDeepBackfillBatch`
decides in memory. There is no per-record lookup.

| This device holds | Advertised | Action |
|-------------------|------------|--------|
| no row, a clockless row, or an older version | a version | request it |
| a newer version | a version | push it |
| a concurrent version | a version | request theirs and push ours, unless either side already holds the other as an open conflict |
| any row | nothing, inside the range | push it, with media |
| — | an open conflict version this device does not keep | request it |
| an open conflict version the advertiser does not keep | — | push it |

Conflict versions travel like rows: a concurrent version held on one device
only as an open conflict would otherwise never reach a third device whose row
equals the others'. The journal send path serves a queued version that the
row does not cover from the entry's open conflict of exactly that version
(`JournalDb.openConflictVersion`), which is how an answer or push carries it.
The conflict must cover every covered clock too; one that misses any fails
the send like an uncovered row.

A request goes only to the advertiser, and only it answers
(`handleRequest`), with the current row of each record — a deletion as much
as a live one — through the ordinary payload message of its type
(`DeepBackfillStore.enqueueCurrent`). Answers and pushes are ordinary sync
messages, received through each type's existing write decision; nothing on
the receive side is new.

**Outstanding requests** are rows of `deep_backfill_requests` (sync DB v31),
keyed by advertiser, payload type and id, holding the clocks asked for. They
are durable, so a restart does not ask twice, and a record is not requested
again while one is open. An answer carries nothing that ties it to its
request — a payload's `originatingHostId` names the version's origin — so a
request is **settled by coverage**: once the local row or an open conflict
covers every clock it asked for, whoever delivered it. Settlement runs when
the next batch from that advertiser is diffed, which is the only moment the
outstanding set decides anything. A request expires after
`SyncTuning.deepBackfillRequestExpiry`, and the rows are recorded before the
request is enqueued, so a crash in between delays a record rather than
asking for it twice.

A batch sent on its own carries its record lists in a gzipped attachment
under `/deep_backfill/` (`MatrixPayloadSender.sendDeepBackfillPayload`); the
receiver's prepare step loads them and clears the attachment. Inside an
outbox bundle the lists ride inline in the bundle's own manifest. A message
whose lists could not be loaded still names its attachment, and the service
ignores it — an empty inventory would read as "the advertiser holds nothing
in this range" and push the whole range back.

The stores (`deep_backfill_stores.dart`, `allDeepBackfillStores`) cover
journal entries, entry links, agent entities and links, notifications, AI
consumption events, entity definitions — one store over their six tables
(`DefinitionDeepBackfillStore`) — and AI configurations, read from
`ai_config_versions` so hard deletions are listed and resent too
(`AiConfigDeepBackfillStore`, ADR 0136) — and embedding-vector registers, read
from the vector store with their tombstones
(`EmbeddingVectorsDeepBackfillStore`, ADR 0150) — all registered with the sync
stack. A store that does not `participates()` is neither advertised nor diffed
against a peer's inventory: a device that does not store vectors would
otherwise ask for every vector only to drop it. `runRound(only:)` advertises
some types alone — the vectors catch-up a device runs once per model, when it
first can store. Each reads its own
database, so none waits on another feature's runtime. Agent stores used to
join only once the agent runtime had wired itself into the processor; a
device whose agent start-up failed first advertised and counted no agent
records at all.
Rows without a clock (written before their type carried one) cannot be
ordered against anything, so a batch does not list them as versions. It
**names** them instead, in `unclocked`. Leaving them out was a defect: the
peer read "in the range, not listed" as "the advertiser has no row" and
pushed every such record back on every round, while the advertiser, already
holding it, changed nothing. A named clockless record is never pushed back,
and is asked for only where the peer holds no row at all; that request, for
the empty clock `unclockedVersion`, is settled by holding any row. Giving those rows clocks is the real repair: every device stamps its clockless entry links once at startup ([ADR 0130](../../../docs/adr/0130-legacy-sync-rows-are-repaired-without-asking.md)), and the **Vector clocks** recovery action stamps clockless entry links (`backfillEntryLinkClocks`, keeping each link's
`updatedAt` so a stamp never outranks a genuine edit) alongside agent
entities and links. The sequence log is not reconstructed — a
deep-backfilled version is recorded like any received payload.

## Files behind image and audio entries

A record the peer holds no row for travels with its file (`absent` on the
request, `advertiserLacks` on a push). What the clocks cannot show is a record
both devices hold at the same version while one lacks the file or holds it cut
short — an interrupted transfer, a lost file. The round therefore also carries
the file's size, as model-checked in
[`specs/tla/DeepBackfillMedia.tla`](../../../specs/tla/DeepBackfillMedia.tla)
(its README section lists the five design rules and their counterexamples):

- **The inventory lists each file's size.** `DeepBackfillStore.mediaSizes`
  reads, for every live image, video and audio entry in a batch's range, the length of
  its file — 0 when it is missing — and `runRound` sets it as the record's
  `DeepBackfillRecord.mediaSize`. A row without a clock is only named in
  `unclocked`, so its size travels in `unclockedMediaSizes`: files are
  compared whatever the clocks say, legacy rows included. A deletion makes no
  claim on its file and is left out, as is a file too large for the server. The path is resolved by `entryMedia`
  (`lib/features/sync/media/entry_media.dart`), the one resolution the enqueue,
  the upload and the media request answer share, so the size advertised is the
  size of the file an answer would carry.
- **The diff compares sizes, whatever the clocks say.** A smaller local copy is
  requested (`DeepBackfillDiff.mediaRequests`; `media: true` on the request
  record, asking for no version when the clocks are equal); a larger one is
  pushed back with its file (`mediaPushes`). Sizes only: same-size corruption
  is out of scope, and no file is hashed.
- **An answer carries the file whatever the resend-attachments setting says.**
  A request record flagged `media` joins `withMedia`, which the journal store
  enqueues with `includeAttachments`; the attachment policy honours that
  without reading the flag.
- **A file request is settled by size.** The request row records the size
  asked for (`media_size`, sync DB v32), and `deepBackfillRequestSettled`
  waits until the local copy is at least that large — or the record is no
  live media row any more.
- **A received file never shrinks a local one.** `AttachmentIngestor` used to
  keep any existing non-empty file, so a truncated copy stayed truncated
  whatever arrived. It now downloads when the local media file is smaller than
  the size the event declares (`info.size`, the plaintext length) and writes
  only a larger file. JSON payloads keep the old rule: they are uploaded
  gzipped, so their declared size is not the local file's.

A peer on 1.1.33 or older lists no sizes and ignores the `media` flag: files are compared only between devices that both carry them. Nothing a current device sends heals such a peer's truncated file, since an old receiver keeps a file it already holds (ADR 0131).

![Files behind image and audio entries](diagrams/sequence-and-backfill-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Cmp"]}
  Inv["inventory: id, clock, mediaSize"] --> Cmp{"local size vs advertised"}
  Cmp -- smaller --> Req["request, media: true<br/>row records the size asked"]
  Cmp -- larger --> Push["push with includeAttachments"]
  Cmp -- equal --> Nothing["nothing"]
  Req --> Ans["answer with includeAttachments<br/>(resend flag not consulted)"]
  Ans --> Save{"received file larger<br/>than local?"}
  Push --> Save
  Save -- yes --> Write["atomic write"]
  Save -- no --> Keep["keep local copy"]
```

</details>

# Two statistics paths, on purpose

The backfill settings page reads its numbers two different ways, and the split
is a performance decision:

![Two statistics paths, on purpose](diagrams/sequence-and-backfill-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Commit"]}
  Commit["Sequence-log write commits"] --> Drift["Drift invalidates missing-count query"]
  Drift --> Provider["backfillMissingCountProvider"]
  Provider --> Status["Status row: Missing"]
  Provider --> Ledger["Sync statistics: Missing"]
  Timer["30-second foreground timer"] --> Aggregate["Full per-host diagnostics aggregate"]
```

</details>

- The **two visible Missing values** watch the focused
  `watchBackfillMissingCount()` query while the page is mounted. Drift re-runs
  that indexed count after committed `sync_sequence_log` changes, so it tracks
  a large inbound drain live without rebuilding every host/status bucket.
- The **full per-host `getBackfillStats()` aggregate** refreshes on a throttled
  30-second cadence, for diagnostics only.

Closing the page auto-disposes the provider and its database subscription.
