---
type: Feature Module
title: Sync receive path
description: The Drift-backed inbound queue, the anchored catch-up bridge, per-room draining, and why marker advancement must be monotonic.
resource: ../../../lib/features/sync/queue
tags: [sync, inbound-queue, catch-up, matrix]
status: stable
generated: { by: claude-code/opus-5-6, at: 2026-12-28T00:06:41Z }
stale_after: 2027-03-13
sources:
  - id: descriptor-recovery
    resource: ../../../lib/features/sync/matrix/sync_event_processor_descriptor_cache.dart
    title: Exact attachment discovery after a restart or missed descriptor
    last_modified: 2026-10-24
  - id: descriptor-fetcher
    resource: ../../../lib/features/sync/matrix/sync_descriptor_fetcher.dart
    title: The SDK-backed descriptor lookup the recovery goes through
    last_modified: 2026-10-24
  - id: tla-spec
    resource: ../../../specs/tla/InboundQueue.tla
    title: TLA+ model of the inbound queue, its walks and its marker
    last_modified: 2026-09-27
  - id: adr-0084
    resource: ../../../docs/adr/0084-model-checked-inbound-queue.md
    title: ADR 0084 — model-checked inbound queue
    last_modified: 2026-09-25
  - id: adr-0101
    resource: ../../../docs/adr/0101-equal-milliseconds-at-the-catch-up-boundary.md
    title: ADR 0101 — equal milliseconds at the catch-up boundary
    last_modified: 2026-09-27
  - id: metrics-panel
    resource: ../../../lib/features/sync/ui/matrix_stats/matrix_metrics_panel.dart
    title: Serialized Matrix metrics refreshes
    last_modified: 2026-09-05
  - id: queue
    resource: ../../../lib/features/sync/queue
    title: Inbound queue pipeline
    last_modified: 2026-12-13
  - id: event-trust
    resource: ../../../lib/features/sync/matrix/sync_event_trust.dart
    title: SyncEventTrust — which senders inbound sync accepts
    last_modified: 2026-10-03
  - id: adr-0116
    resource: ../../../docs/adr/0116-inbound-sync-trusts-only-key-sharing-peers.md
    title: ADR 0116 — inbound sync trusts only key-sharing peers
    last_modified: 2026-10-03
  - id: processor
    resource: ../../../lib/features/sync/matrix/sync_event_processor.dart
    title: SyncEventProcessor
    last_modified: 2026-08-06
  - id: attachment-index
    resource: ../../../lib/features/sync/matrix/pipeline/attachment_index.dart
    title: Exact and path attachment lookup
    last_modified: 2026-12-13
  - id: agent-resolution
    resource: ../../../lib/features/sync/matrix/sync_event_processor_agent_handlers.dart
    title: Exact file-backed payload resolution
    last_modified: 2026-09-12
  - id: journal-resolution
    resource: ../../../lib/features/sync/matrix/smart_journal_entity_loader.dart
    title: Exact journal payload resolution
    last_modified: 2026-08-06
  - id: bundle-resolution
    resource: ../../../lib/features/sync/matrix/sync_event_processor_outbox_bundle.dart
    title: Exact bundle manifest resolution
    last_modified: 2026-08-06
  - id: tuning
    resource: ../../../lib/features/sync/tuning.dart
    title: SyncTuning
    last_modified: 2026-10-02
  - id: record-counts-poller
    resource: ../../../lib/features/sync/state/deep_backfill_controller.dart
    title: Change-driven record counts and held embedding versions on the Sync health page
    last_modified: 2026-12-13
  - id: backfill-stats-controller
    resource: ../../../lib/features/sync/state/backfill_stats_controller.dart
    title: Sync health stats refresh, paused off screen
    last_modified: 2026-12-13
  - id: deep-backfill-store
    resource: ../../../lib/features/sync/deep_backfill/deep_backfill_store.dart
    title: Per-table counts and change notifications
    last_modified: 2026-10-02
---

# The queue pipeline is the only receive path

`MatrixService` composes `SyncEngine`, `SyncRoomManager`,
`QueuePipelineCoordinator` and `SyncEventProcessor`. The retained
`MatrixStreamConsumer` is a thin façade: it seeds startup state for the
processor, attaches the `sync.limited` diagnostic via
`MatrixStreamSignalBinder`, and surfaces metrics for the Matrix Stats UI.
**Ingestion itself belongs entirely to the queue pipeline** — there is no second
legacy path to compare against.

![The queue pipeline is the only receive path](diagrams/receive-path-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Apply"]}
  Event["Matrix event"] --> Decode["Decode SyncMessage"]
  Decode --> Resolve["Resolve inline or file-backed payload"]
  Resolve --> Apply["SyncEventProcessor applies to local stores"]
  Apply --> Sequence["SyncSequenceLogService.recordReceivedEntry(...)"]
  Sequence --> Gap{"Missing counters?"}
  Gap -->|no| Done["Continue ordered processing"]
  Gap -->|yes| Request["BackfillRequestService.nudge()"]
  Request --> Room["Encrypted Matrix room"]
  Room --> Response["BackfillResponseHandler"]
```

</details>

# Components

Agent runtime restoration also runs when required rows arrive after their
identity, so an early restoration pass does not strand work until a restart or
periodic scan. The relationship retry contract is documented in
[Relationships](../relationships.md).

All under `lib/features/sync/queue/`:

| Component | Role |
|-----------|------|
| `InboundQueue` | Drift-backed queue in `sync_db` — `inbound_event_queue` plus a per-room `queue_markers` table |
| `InboundWorker` | Per-room drain loop. Waits for `UserActivityGate` idle time before each batch; a batch it has started — up to ten single messages or one 50-child bundle, inline descriptor downloads included — runs to completion. Runs on the UI isolate (`IsolateApplyLoop`) and leases and acknowledges through an `InboundQueueGateway` whose owner is the sync isolate ([the sync isolate](isolate.md#how-the-hand-off-works)). Live admission, bridge walks and the `fromSync` notification fan-out are not gated (see [the sync isolate](isolate.md#what-runs-regardless-of-activity)) |
| `InboundQueueSettlement` | The rule book an acknowledgement is recorded by — commit, the per-reason backoff ladders, the attempt and wall-clock budgets — applied by the sync isolate, the queue's owner |
| `BridgeCoordinator` | Subscribes to `Client.onSync`; runs anchored catch-up walks and retries durable ciphertext floors after to-device traffic. Single-flight |
| `QueueApplyAdapter` | Bridges the worker to `SyncEventProcessor.prepare` / `apply`. Rebuilds a Room-free `SyncEnvelope` from the row's stored JSON; neither it nor the worker touches an SDK `Room` ([the sync isolate](isolate.md#applying-without-a-room)) |
| `QueuePipelineCoordinator` | The producer side, in the sync isolate: owns the `InboundQueue` connection there, the `BridgeCoordinator`, the `QueueMarkerSeeder` and the live producer subscription; exposed as `MatrixService.queueCoordinator`. The `InboundWorker` and its `QueueApplyAdapter` are `IsolateApplyLoop`'s, on the UI isolate |
| `QueueMarkerSeeder` | One-shot migration copying legacy `lastReadMatrixEventTs`/`Id` into `queue_markers`. Never overwrites an existing row |

Two primitives carry the durability guarantees:

- **`event_id` UNIQUE** on the queue table is the *sole* cross-producer dedupe
  primitive. Live ingestion and bridge walks can both offer the same event; the
  constraint decides.
- **`lease_until`** is a durable worker lease that survives crashes.

`AttachmentIndex` holds `AttachmentDescriptor`s — what the apply path reads
of an attachment event, without the SDK `Event` — and has two lookup
contracts. Latest-by-path remains the compatibility path for envelopes from
peers that know only `jsonPath`. Exact lookup retains every attachment by
Matrix event id, so a newer attachment at a reused path cannot replace the
generation named by an envelope carrying `attachmentEventId`. The bytes a
descriptor points at, and the purge of the client's cached copy, go through
`SyncAttachmentFetcher` ([the sync isolate](isolate.md#applying-without-a-room)). If that exact event has not been observed yet, prepare
stays retryable and does not fall back to a different descriptor or a mutable
disk cache. Recording the matching attachment still emits the canonical path
signal, which wakes the pending queue row without weakening the exact-id check.
The same rule is enforced for journal JSON, agent entity/link JSON,
notifications, and outbox bundle manifests. Exact descriptors must also declare
the same normalized `relativePath` as the envelope; a mismatched immutable id is
malformed rather than a reason to read some other file.

The index broadcasts the descriptor it recorded. Both `pathRecorded` and
`attachmentsObserved` derive from that event. If two versions land at the
same path before listeners run, each size still belongs to its own version.
This matters when deciding whether another device has already sent a large
enough copy to satisfy a media request.

The index is volatile. If preparation needs an exact descriptor that is absent,
`SyncEventProcessor` asks its `SyncDescriptorFetcher` for that event by ID in
the envelope's room. `MatrixDescriptorFetcher` answers through the SDK's
database/server lookup and retries decryption of cached ciphertext. If cached
plaintext lacks a nonempty attachment path, it fetches the same event directly
from the room endpoint so an incomplete cache cannot trap every retry. The wire
event ID and optional room ID are checked before constructing an SDK event
(which assigns its supplied room), and the processor checks the resulting
descriptor's identity again before indexing it and retrying preparation once.
This repairs a restart or missed file event even
when the durable cursor has already passed the descriptor. Existing canonical
data that satisfies preparation needs no lookup. Missing, still-encrypted or
temporarily unavailable descriptors produce `PendingSyncDescriptorException`.
`QueueApplyAdapter` maps this to `pendingDescriptor`: the worker retries every
30 seconds without the generic attempt cap or the attachment-arrival age limit.
Descriptor-cache download/decode failures after exact discovery use the same
recovery state, with one exception: media the homeserver answers with
`M_NOT_FOUND` (purged or expired) throws `UnrecoverableSyncPayloadException`,
so prepare yields nothing and the row is skipped rather than parked. As a
backstop, a `pendingDescriptor` row is abandoned (`pendingDescriptorTimeout`)
only once both a day has passed since it was queued and a day's worth of
30-second descriptor retries (2880) has run, so neither a long app shutdown nor
an offline day alone drops it. Those retries are counted in the row's own
`descriptor_attempts` column (sync DB v33), because `attempts` also grows with
generic and barrier retries; a row that retried for a day is not dropped on its
first descriptor miss. Resurrection resets both counters, and
abandoned rows stay resurrectable. Local cache writes preserve their original filesystem error and
use bounded generic retries. Only an envelope without an `attachmentEventId`
writes one: the payload of an exact descriptor, and every entity inside a
bundle's manifest, is applied from memory.
An envelope already older than ten minutes at restart therefore stays active
until exact-ID discovery succeeds or the backstop above gives up; it does not depend on another timeline event
or a manual retry. This requires the referenced event to remain retrievable and
its decryption keys eventually to arrive. Neither a newer file at the same path
nor the mutable disk cache may substitute for the named generation.

Per-room markers advance only after a successful slice commit, so a crash
mid-drain simply re-leases the same rows on restart. Resurrection flips a row
back to `enqueued` only while the UPDATE still finds it eligible — abandoned,
under the hard cap, and matching the pass's path or reason: its SELECT runs
outside the UPDATE's transaction, and a row another pass re-armed and the
worker applied or abandoned again in between must stay as it is.

# Inbound trust

Every door into the pipeline asks `SyncEventTrust` first
([ADR 0116](../../../docs/adr/0116-inbound-sync-trusts-only-key-sharing-peers.md)).
The Matrix SDK decrypts any Megolm event whose key reached this device, never
checks the sending device, and passes plaintext through unchanged, so without
this check anyone able to post into the room — the account holder or the
homeserver's operator — could inject payloads. Inbound acceptance mirrors
outbound key sharing: an event is trusted only when a device this one would
encrypt to (`DeviceKeys.encryptToDevice` under `shareKeysWith`) created the
session that decrypted it.

![Inbound trust](diagrams/receive-path-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Trusted"]}
    Event["Decrypted event"] --> Src{"originalSource is ciphertext,<br/>Megolm, and decrypted?"}
    Src -->|no| NotEnc["notEncrypted"]
    Src -->|yes| Session{"KeyManager has a valid session<br/>for this room?"}
    Session -->|no| Unknown["unknownSession"]
    Session -->|yes| Fwd{"forwarding chain empty?"}
    Fwd -->|no| Forwarded["forwardedSession"]
    Fwd -->|yes| Own{"sender key is this device's?"}
    Own -->|yes, own user| Trusted["trusted"]
    Own -->|yes, other user| Mismatch["senderMismatch"]
    Own -->|no| Listed{"sender's listed device<br/>with that Curve25519 key?"}
    Listed -->|"claimed ed25519 differs"| Mismatch
    Listed -->|"listed, encryptToDevice"| Remember["remember in trusted_sync_senders"] --> Trusted
    Listed -->|"listed, not encryptToDevice"| Forget["forget from trusted_sync_senders"] --> Untrusted["untrustedDevice"]
    Listed -->|not listed| Ledger{"remembered as trusted?"}
    Ledger -->|yes| Trusted
    Ledger -->|no| UnknownDevice["unknownDevice"]
```

</details>

- **The sender is the session's key, never the event's claim.** The device is
  found by the Curve25519 key the Megolm session was received under
  (`SessionKey.senderKey`), looked up among the *event sender's* devices only.
  The event's own `sender_key` and `device_id` fields are plaintext.
- **Forwarded sessions are refused.** A forwarded key records the forwarder,
  not the creator. Lotti never requests or forwards room keys.
- **Doors.** Payloads: `InboundQueue.enqueueBatch` drops them as
  `rejectedUntrusted` (rule F8), after the ciphertext (F3) and type (F4)
  checks, so every producer is covered. Descriptors: the coordinator's
  attachment hook neither indexes nor downloads an untrusted one, and exact-id
  recovery checks a fetched descriptor before indexing it — without a policy
  the processor skips the lookup entirely.
- **Dropped, or held until the device is trusted.** A forgery — plaintext, a
  forwarded or unknown session, a device that is not the sender's — never
  enters the queue, so the marker may pass it like a non-payload event. A
  payload from a device that is only not trusted *yet* (`untrustedDevice`, or
  `unknownDevice` whose keys have not arrived) is stored as an abandoned row
  under `untrustedReason`. Device verification
  (`MatrixServiceOps.refreshDeviceKeysAndResumeSync`) and every queue start
  run `InboundQueue.readmitUntrusted`, which checks each held event of the
  current room again, page by page, and re-arms the ones now trusted, so what
  a device sent before its verification still applies. A room change during
  the checks stops it: each page's re-arm asks, inside its transaction,
  whether the room is still the one the last prune kept ([ADR 0134](../../../docs/adr/0134-sessions-rooms-and-trust-recover.md)). No other resurrection — "Retry
  all", an attachment landing — touches a held row.
- **Rows from before the gate are fetched again.** The gate checks at enqueue,
  so rows already queued when an install upgrades past sync DB v34 were never
  checked. That migration drops the ones never applied after lowering each
  room's `resume_floor_ts` to the oldest of them; the next resume walk fetches
  those events again, and they enter through the gate. Applied rows stay: they
  are the dedup ledger that keeps the walk from replaying history.
- **One worker-isolate inflation at a time.** A gzip attachment may inflate to
  at most `SyncTuning.maxDecodedAttachmentBytes`, and decodes on the worker
  isolate run one after another, so that limit also bounds the inflated output
  held at once. Small inputs decode inline and synchronously, so they never
  overlap.
- **Attachment downloads run in the sync isolate, off the UI isolate.**
  `AttachmentIngestor` starts each queued download as soon as a slot is free:
  the worker has no user to yield to. Each active path occupies one slot.
  Disposal clears queued paths and releases idle waiters. An SDK download
  can finish later, after its slot has already been cleared.
  A descriptor fetched inline during
  `prepare` crosses the port behind the apply loop's gate for its entry. The
  Matrix client is built with
  `MatrixNativeImplementations`
  (`lib/features/sync/matrix/matrix_native_implementations.dart`), so the
  SDK's SHA-256 check and AES-CTR pass over a ciphertext of 64 KiB or more run
  on a spawned isolate that loads vodozemac for itself. Smaller files, which
  covers nearly every synced JSON entry, decrypt inline because spawning an
  isolate would cost more than the decryption. The SDK default runs every
  decryption on the calling isolate.
- **Trust outlives a logout.** The SDK forgets a logged-out device's keys.
  `trusted_sync_senders` (sync DB v34, device-local, never written by sync)
  keeps senders found trusted, and is consulted only for a sender the SDK no
  longer lists, so history from a device that logged out while this one was
  offline still applies. A listed device is judged by its current state, and
  one found untrusted is removed from the record.

# Live ingestion

`QueuePipelineCoordinator` uses two admission paths. Attachment descriptors and
unresolved ciphertext are handled immediately, in `timelineEvents` stream order.
Plaintext payloads are admitted from the corresponding complete `Client.onSync`
room update. `QueueResponseAdmission` snapshots the response before awaiting,
serializes response processing, and claims a limited response's missing range
before enqueuing its payloads. A later payload therefore cannot advance the
marker past an unclaimed gap.

![Live ingestion](diagrams/receive-path-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Queue"]}
    Timeline[SDK timeline event] --> Kind{Event kind}
    Kind -->|Descriptor| Index[Record descriptor and schedule download]
    Kind -->|Ciphertext| Floor[Retain resume floor]
    Kind -->|Payload| Response[Wait for its complete room response]
    Sync[SDK onSync room update] --> Snapshot[Snapshot response events]
    Snapshot --> Lane[Serialized response admission]
    Lane --> Limited{Limited timeline?}
    Limited -->|Yes| Claim[Claim range above applied marker]
    Limited -->|No| Decode[Resolve room and decrypt events]
    Claim --> Decode
    Decode --> Queue[Enqueue payloads]
    Decode -->|Failure| Repair[Retain entire response range and request bridge]
```

</details>

Response admission does not use SDK `processing` signals or release events from
another response. Synthetic SDK sync passes (including late Megolm key updates)
can only admit the events they contain. Descriptors remain immediate even while
a response's gap claim is pending; the global barrier in reverted #4502 held
those descriptors and correlated with Matrix integration failures.

If room resolution is unavailable, admission retains a catch-up claim. If
resolution, decryption or admission throws, it retains the oldest timestamp of
the entire response and requests a bridge pass before the next response can
advance the queue. Failed floor writes remain pending in memory and are retried
before later inserts. Normal shutdown and failed-start unwind both wait for
in-flight admissions before stopping the worker and bridge.

For an event still typed `m.room.encrypted`, the coordinator first lowers the
room's durable `queue_markers.resume_floor_ts`, then skips the event.
**Pre-decryption ciphertext never lands in `inbound_event_queue.raw_json`**:
round-tripping it through `Event.toJson` / `Event.fromJson` would not preserve a
usable decrypted payload. If the floor write fails transiently, the observation
remains process-local and every later queue insertion or floor read retries it;
no later plaintext can enter the queue and advance the marker until the floor
is durable. The key-trigger marker read goes through the same retrying accessor
before deciding whether catch-up is needed, so a later room key can persist a
previously failed observation and immediately schedule its recovery walk.

The Matrix SDK owns the in-memory ciphertext and decryption attempts. Its sync
handler calls `decryptRoomEvent`, retains failures in its pending-decryption
queue, and processes to-device keys before publishing `Client.onSync`. Lotti
does not maintain a second retry cache. When any to-device traffic arrives
while a durable floor exists, `BridgeCoordinator` reruns catch-up; pagination
can still return a cached encrypted `Event`, so `QueueBootstrapSink` makes one
fresh `decryptRoomEvent` attempt before classifying it. Successful plaintext is
queued; ciphertext that remains unresolved keeps the floor. When that fresh
attempt reveals an attachment descriptor, the queue sink synchronously hands
the decrypted event to `AttachmentAwareBootstrapSink` before type
classification. The descriptor then enters the same bounded attachment worker
pool as plaintext page events, so its JSON can land and wake a companion payload
from `pendingAttachment`; the descriptor itself remains excluded from the
inbound event queue.

A plaintext insert that throws is recorded the same way: `_safeEnqueue` lowers
the floor to the event and requests a bridge pass. The live stream never
delivers an event twice, so dropping it would lose it as soon as a later event
applied and moved the anchor past it.

The same rule applies to bootstrap pages. `QueueBootstrapSink` lowers each
room's floor before appending later plaintext from that page, re-decrypts each
still-encrypted event at most once per visit, counts unresolved ciphertext as
observed pagination progress, and tracks the oldest unresolved timestamp seen
by that walk. Ciphertext without a usable room id is logged and excluded from
floor reconciliation instead of creating an unreachable empty-string marker.
This has no fixed capacity and no attempt timer.

# Catch-up: the anchored forward walk

On coordinator startup, an explicit room save, a manual rescan, or a joined-room
`timeline.limited == true`, `BridgeCoordinator` runs a catch-up walk anchored on
the per-room `last_applied_event_id` marker.

Catch-up is single-flight. Organic sync triggers that arrive during a walk
coalesce into one rerun. Explicit `bridgeNow()` callers await that entire rerun
cascade, so returning from a manual rescan is a reliable synchronisation point
for the bridge itself; attachment downloads remain independently queued.

The preferred path is an **anchored forward walk**
(`CatchUpStrategy.collectForwardForBootstrap`): force a server
`/context/{eventId}` request with `room.getTimeline(eventContextId: marker,
limit: 0)`, then walk `/messages?dir=f`. It is used only when the durable
`resume_floor_ts` is absent or newer than the applied anchor. A floor at or
behind the anchor means known-missing work exists outside the strictly-forward
window, so anchoring there would skip it.

**The zero cache limit was required by Matrix SDK 7.0.0**, and has not been
re-verified since; `pubspec.yaml` now pins
`matrix: ^10.0.0`, and four in-code comments still name 7.0.0
(`bootstrap_forward_strategy.dart`, `bootstrap_backward_strategy.dart`, and twice
in `queue_pipeline_coordinator.dart`). Treat the workaround as load-bearing until
someone re-checks it — not as a fact about the pinned version. Without it,
an
anchor already present in the SDK database suppresses the context request,
leaves the timeline without a forward token, and can make a reconnect
incorrectly report completion with no bootstrap events. This is a subtle failure
— it looks like a successful catch-up that silently delivered nothing.

If a homeserver omits a forward-pagination token from a non-empty context
window, or a forward page returns no new events, the walk re-anchors at its
newest event and probes until the server returns nothing newer.

The fallback is a timestamp-bounded **backward** walk
(`collectHistoryForBootstrap`), used for fresh clients, unresolvable anchors,
and unsafe anchors. It walks back to `BridgeMarker.backwardWalkBound`, the
lower of the millisecond below `resume_floor_ts` and `last_applied_ts`: an
unsafe anchor walks to just below the floor, and a claim one millisecond above
the marker never narrows the walk past the millisecond it was taken in, even
after something newer has applied (see the equal-millisecond note below).
Both directions feed the same enqueue path with
`producer=bootstrap` via `InboundQueue.appendBootstrapPage`. When the boundary
timestamp spans pages, the backward walk continues until that entire
millisecond bucket is exhausted. It retains only the event IDs emitted at the
current oldest timestamp, so newly loaded collisions are delivered once
without an unbounded all-history seen-set. Equal-timestamp continuation uses
the same round-trip cap as stale-cache continuation; reaching the cap reports an incomplete walk and keeps the floor for a later retry. `BridgeCoordinator` retries an incomplete walk until one completes: three quick retries ten seconds apart, then each wait twice the last, up to five minutes. Once the quick retries are spent, the backfill completion hook runs after each pass ([ADR 0129](../../../docs/adr/0129-sync-repairs-instead-of-giving-up.md)). Bridge and
gap-recovery backward walks also have a wall-clock budget.

![Catch-up: the anchored forward walk](diagrams/receive-path-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["WalkComplete"]}
  [*] --> NoFloor
  NoFloor --> FloorRecorded: encrypted event skipped, live insert failed, or range claimed
  FloorRecorded --> FloorLowered: older unresolved event observed or older range claimed
  FloorLowered --> FloorLowered: newer unresolved event observed
  FloorRecorded --> FloorRecorded: forward walk checkpoints its cursor
  FloorRecorded --> WalkIncomplete: catch-up stops before coverage
  FloorLowered --> WalkIncomplete: catch-up stops before coverage
  WalkIncomplete --> FloorRecorded: retry starts from durable floor
  FloorRecorded --> WalkComplete: walk covers floor
  FloorLowered --> WalkComplete: walk covers floor
  WalkComplete --> FloorRecorded: walk still observes ciphertext
  WalkComplete --> NoFloor: walk observes no unresolved ciphertext
```

</details>

## Claiming the range above the marker

The anchor must never pass an event that is neither queued nor inside the
range the next catch-up fetches. Walks break that on their own: a backward
walk pages the tip first, so its newest event can apply and become the anchor
while older pages are still unfetched, and a forward walk that stops on its
budget or an error leaves a remainder that the next live event applies past.
A retry, or the startup walk after a crash, would then walk forward from the
new anchor and skip the rest for good.

So the range above the marker is **claimed** before anything newer can apply
there: the floor drops to one millisecond above `last_applied_ts`
(`InboundQueue.claimAboveMarker`). One above, so the claim alone keeps the anchor
safe and the forward walk remains the normal path; once something newer
applies past it, the next walk goes backward to the claim.

- `startImpl` claims before it subscribes to the live stream and starts the
  worker, covering what arrived while the app was down.
- A limited sync claims the gap at once, before requesting its pass, so a pass
  that has to wait for an in-flight walk cannot re-read a marker the post-gap
  slice already moved.
- Every walk claims at its start in the room's lane, walk-locally, so its own
  completion still clears it.
- A claim whose marker read throws is retained in the queue, like a failed
  floor write, and resolved against the marker as it then is before any
  queue insert or floor read.
- A forward walk **checkpoints** after each page: the floor moves to the
  millisecond of the page's newest event, or to the oldest ciphertext the walk
  still holds. A retry after a capped or failed forward walk then resumes
  forward from the anchor while the walk's rows stay below that millisecond,
  and otherwise walks backward only over the remainder.

**Equal milliseconds.** Several events can share an `originServerTs`, and
event ids say nothing about their timeline order. Four rules keep an
uncaptured event in the boundary millisecond inside the next walk
([ADR 0101](../../../docs/adr/0101-equal-milliseconds-at-the-catch-up-boundary.md)):

- The forward walk never compares event ids. It emits an event that is newer
  than everything it has emitted, the anchor included, or that shares the
  newest timestamp and has not been emitted yet; it remembers only the ids
  of that newest millisecond. A walk that ordered a millisecond by id dropped
  an event after the anchor whose id sorted before it, and, across pages, a
  later event whose id sorted before the page's newest.
- The marker moves only to a newer millisecond. A commit in the marker's own
  millisecond leaves it alone, so the anchor is the first event applied in
  its millisecond, and a forward walk from it cannot step over an event of
  that millisecond that a claim was made for.
- A checkpoint is the cursor's millisecond, not one above it: the rest of that
  millisecond can still be ahead of the walk, and a later event of it that
  applies first must not become a safe anchor.
- The backward walk's bound is one millisecond below the floor. After a claim
  at `last_applied_ts + 1`, once something newer applies, only the floor
  remembers the claimed millisecond, and the walk must cover all of it. For a
  ciphertext or checkpoint floor the extra millisecond is re-fetched and
  dropped by the `event_id` UNIQUE constraint.

One window is left open: the SDK publishes a limited sync's slice on
`onTimelineEvent` before `onSync`, so a post-gap event can apply before the
bridge claims the gap. The options and the model's counterexample are in
[ADR 0084](../../../docs/adr/0084-model-checked-inbound-queue.md).

A completed walk compare-and-sets the floor revision it observed at walk start
with the sink's oldest still-encrypted event, or clears it when the walk
observes none. Live ciphertext observations increment the revision, even when
their millisecond timestamp equals the current floor. Walk-local observations
persist the floor before page payloads are queued but do not increment the
revision, so the walk cannot invalidate its own completion CAS. If live traffic
observes ciphertext while pagination is in flight, the comparison fails and
the concurrent durable observation wins. An incomplete walk never reconciles
the floor. The sink and completion both belong to the same room-specific walk,
so switching rooms while pagination is in flight cannot erase another room's
recovery state. Bridge, manual full-history, and gap-recovery walks share a
per-room serialization lane. A bridge that waited behind another walk refreshes
its durable marker inside that lane before choosing forward or backward
pagination, so it cannot act on the stale pre-wait anchor snapshot.

# Draining

`InboundWorker` leases, prepares and settles up to
`SyncTuning.inboundWorkerBatchSize` = 10 entries together, in queue order. A
backlog of single messages would otherwise pay a network round trip and two
queue commits for each. Three kinds of entry are always a batch of their own
(`InboundQueueEntry.leasesAlone`, applied by `peekBatchReady`), and the batch
before them ends there:

- **an outbox bundle**, which already packs up to `outboxBundleMaxSize`
  children into one entry. Twenty of them at once held up to 1000 decoded
  entities in memory and stalled phones (PR #3038).
- **an onboarding snapshot's end**, which applies only once no older entry is
  active. Entries of its own batch would still be leased, so it would wait for
  itself.
- **a message that names a `jsonPath` but no `attachmentEventId`**, from an older
  peer. Its payload goes through the file at that path, so two versions prepared
  side by side could read back each other's and record a receipt for a version
  that never applied.

Settling a batch is one transaction that commits its entries in queue order,
so to the marker, and to `specs/tla/InboundQueue.tla`, it is a run of
single-entry commits. A crash before it leaves every entry of the batch leased
and replays them.

![Draining](diagrams/receive-path-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Apply"],"dir":"TB"}
    Tick["Worker tick"] --> Gate["activityGate.waitUntilIdle"]
    Gate --> Peek["queue.peekBatchReady(maxBatch = 10)"]
    Peek --> Empty{"batch empty?"}
    Empty -->|yes| Wait["wait for depthChanges or 5s tick"]
    Wait --> Tick
    Empty -->|no| Window["runWithDeferredMissingEntries →"]
    Window --> PrepareAll["adapter.prepareBatch (Future.wait)"]
    PrepareAll --> Apply["SyncEventProcessor.apply per entry<br/>(cached prepared payload)"]
    Apply --> Outcome["act on its outcome<br/>(next diagram)"]
    Outcome --> NextEntry["next entry in batch"]
    NextEntry --> WindowClose{"batch drained?"}
    WindowClose -->|no| Apply
    WindowClose -->|yes| Emit["window closes → at most one<br/>onMissingEntriesDetected emission"]
    Emit --> Tick
```

</details>

Each entry's outcome decides what becomes of its queue row before the worker
moves on:

![Draining](diagrams/receive-path-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Outcome"]}
    Outcome{"outcome"}
    Outcome -->|applied| Commit["queue.commitApplied<br/>(status→applied, ledger row retained;<br/>marker advance if monotonic)"]
    Outcome -->|retriable/missingBase| Retry["scheduleRetry with backoff"]
    Outcome -->|decryptionPending| DecryptRetry["scheduleRetry (short backoff)"]
    Outcome -->|pendingAttachment| AttachmentRetry["scheduleRetry until arrival deadline"]
    Outcome -->|pendingBarrier| PeriodicRetry["scheduleRetry without age or attempt cap"]
    Outcome -->|pendingDescriptor| DescriptorRetry{"queued ≥ 24 h and<br/>≥ 2880 descriptor retries?"}
    DescriptorRetry -->|no| PeriodicRetry
    DescriptorRetry -->|yes| Skip
    Outcome -->|permanentSkip| Skip["markSkipped"]
    Outcome -->|undecodable| SkipU["markSkipped(undecodable)<br/>resurrected at queue start"]
    Commit --> NextEntry["next entry in batch"]
    Retry --> NextEntry
    DecryptRetry --> NextEntry
    AttachmentRetry --> NextEntry
    PeriodicRetry --> NextEntry
    Skip --> NextEntry
```

</details>

Each batch is wrapped in `SyncSequenceLogService.runWithDeferredMissingEntries`,
so per-slice gap detections coalesce into **one** `onMissingEntriesDetected`
emission rather than a storm.

A throw inside one iteration — a peek, or the batch's queue transaction, which
rolls back and leaves its row leased until the lease expires — is logged, and
the loop waits one idle tick (or for `stop()`) and carries on. Nothing else
restarts the worker while the coordinator runs, so a loop that ended on an
error would strand every queued row until the next restart.

## Prepare outside the transaction, receipt after commit

`QueueApplyAdapter` runs `prepare` outside writer transactions — the P1 freeze
fix (#2981). Prepare is I/O-bound (attachment
downloads, gzip decode, JSON decode); running it inside a write transaction held
the writer lock for the length of a network round trip.

`bindPrepareBatch()` exposes a parallel prepare hook the worker invokes with a
whole batch before the apply loop, collapsing the critical path to the slowest
entry rather than the sum. Missing media is the exception: a photo or a video is
held in memory whole while it downloads, so `SmartJournalEntityLoader` fetches
media one at a time across the batch.

A bundle's journal entities are decoded from the manifest and handed to apply as
they are, with no file in between; one JSON file per child used to cost an fsync
each. A stored version that covers the child's clock takes its place. A payload
older than its envelope claims is not applied: prepare looks for the version the
envelope names, and the bundle is retried until there is one.

Prepared payloads are cached by `eventId` and consumed one at a time by apply.
An event that does not decode as a sync message this build knows maps to `undecodable`, skipped under that reason; the queue resurrects those rows each time it starts, so an updated build applies them. So does any other failure inside prepare that is not an `IOException` — a payload field a newer build added, a logic error — rather than a `permanentSkip`: the resurrection cap (50) bounds one that never applies. A `MatrixException` there (a rate limit, a server error on the download) is `retriable`. An outbox bundle with an undecodable part — a manifest this build cannot read, or a child that failed to decode or prepare — applies the children that did decode and is then skipped as `undecodable` (`PreparedSyncEvent.hasUndecodableParts`), so the next start applies it whole again; every child tolerates the replay. Outcomes caught at prepare time (`permanentSkip`, `undecodable`, `pendingAttachment`,
`pendingDescriptor`, `retriable`) also survive in the cache, so apply surfaces them without re-running
prepare.

Journal entities, entry links and entity definitions own their narrow
JournalDb transactions (a definition since [ADR 0135](../../../docs/adr/0135-ordering-and-restores-hold.md)).
Their sequence receipt is written to SyncDatabase only after the domain commit
returns. The adapter must not wrap these handlers or outbox bundles in another
journal transaction: a nested savepoint can succeed before an outer commit
fails, leaving a receipt whose payload rolled back. Other families use their
own database. Config flags also own their commit so cache publication cannot
precede an outer rollback; the adapter retains the outer journal transaction
only for backfill requests and responses.

One receipt is one `sync_db` transaction, whatever the number of hosts and
covered counters in the clock. If it fails, nothing of it is stored and
`SyncSequenceCache` forgets every host, since it was updated along the way.

Receipt write errors propagate to the queue's retriable outcome for journal
entities, entry links, agents, notifications and consumption events. Replay
retries receipt even when the domain row is already present. Bundle application
stops at any failed child and retries the containing delivery; earlier committed
children tolerate replay. Each child's post-commit effects finish before moving
to the next child. The worker's attempt limit still applies, so prolonged
failure can require sequence repair.

The adapter conformance tests use the real processor, JournalDb and SyncDatabase
with both individual and bundled links. SQLite fault injection covers a refused
receipt insert and a deferred constraint that fails the payload commit, then
verifies retry restores the payload and its receipt without a false acknowledgement.

## Measuring a backlog

`test/features/sync/benchmark/` drains a synthetic backlog, as single messages
or as bundles, through the real isolate, queue, worker, processor and file-backed
databases, and prints where the time went ([how to run it](../../../test/README.md#sync-backlog-benchmark)).
What it showed in December 2026 is that commits decide the cost, not lookups:
under `synchronous = NORMAL` it is the checkpoint that fsyncs
([pragmas](../../architecture/persistence.md)). The always-on gate counts instead of
timing: `sync_sequence_receiver_test.dart` holds a receipt to one commit, and to a
constant number of statements while a counter stays missing.

# Marker advancement is monotonic

`commitApplied` delegates to `_advanceMarkerIfNewer`, which advances
`last_applied_ts` / `last_applied_event_id` only when a clamped candidate
timestamp **strictly** beats the stored one; a commit in the stored
millisecond leaves the marker as it is. The candidate is clamped against the
oldest still-active row for the room, so the marker never crosses an unapplied
gap.

Ciphertext has no row and therefore does not participate in that in-memory
clamp. Its separate durable `queue_markers.resume_floor_ts` closes the gap:
every skipped encrypted event lowers the floor before later plaintext can
advance the applied marker, and `_runBootstrap` rejects a forward anchor at or
ahead of it. The current or next process therefore walks backward to the floor
instead of stepping over work known to be unresolved. Only a completed walk
may clear the floor, and only a completed walk or a forward walk's checkpoint
may raise it.

`QueueMarkerAdvancer` performs that comparison inline on the timestamps alone.
A null stored event id therefore does not erase a non-zero timestamp or let an
older durable event regress the marker, and an equal timestamp never moves the
anchor.

The net effect: an out-of-order apply — a live event at ts=100 applied first,
then a bridge event at ts=60 from the same burst — cannot regress the marker.

The clamp keeps `last_applied_ts` meaning "applied", but it is not what keeps
events from being lost: a row it holds the marker behind is already in the
queue. Loss is prevented by the claims above; the model checks this
(`NoSilentLoss` holds without the clamp).

# Lifecycle

![Lifecycle](diagrams/receive-path-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Running"]}
    [*] --> Stopped
    Stopped --> Starting: coordinator.start()
    Starting --> Running: marker seeded · stranded rows pruned · range above marker claimed · live subscriptions + bridge started · onStarted opens leases
    Starting --> Stopped: a subscription, the bridge or onStarted throws<br/>(unwound, startable again)
    Running --> Running: plaintext → enqueueLive<br/>ciphertext → lower durable floor + skip
    Running --> Stopped: coordinator.stop()
```

</details>

Stopping the bridge waits for gap claims and marker reads as well as the
active history walk. The worker's stop signal wakes the drain loop and
shutdown waits for the loop itself. The coordinator waits for every active
attachment path write, including overlapping batches that finish out of
order. It also waits for those writes when unwinding a failed start.

A room change marks active rows from the old Matrix room as abandoned via
`InboundQueue.pruneStrandedEntries`. That maintenance query uses **literal**
active statuses (`enqueued`, `leased`, `retrying`) so SQLite can prove the
partial `idx_inbound_event_queue_active_status_room` predicate and scan only
active rows instead of the whole applied/abandoned ledger.

# Observability and manual recovery

Every committed apply emits
`queue.commit pipeline=queue eventId=… originTs=… markerAdvanced=…` from
`InboundQueue.commitApplied`, which a log analyser can use to track apply rates.

The Sync health page (`BackfillSettingsBody`, still at
`/settings/sync/backfill`) hosts the operator surface. Each section watches
only what it shows, so a signal several times a second rebuilds one card, not
the page:

- `deepBackfillRecordCountsProvider` leads the page with the records per
  synced type. Every `SyncTuning.recordCountsRefreshInterval` (one second)
  it re-counts only the types whose table drift reported written to
  (`DeepBackfillService.recordChanges`, from each store's `changes`), and
  every `SyncTuning.recordCountsFullRecountInterval` (30 s) all of them, for
  the writes drift does not report (`customStatement`, other connections).
  A `COUNT(*)` is a full scan of the table's smallest index: counting every
  table each second was the top slow query on a desktop that left the page
  on a background tab. The desktop shell keeps every tab mounted offstage in
  an `IndexedStack` with `TickerMode` off, so the provider outlives the
  visit; Riverpod pauses a `ConsumerWidget`'s subscriptions under a disabled
  `TickerMode`, which reaches the provider as `ref.onCancel` (and
  `ref.onResume` on return). The poller — and `BackfillStatsController`'s
  30-second stats refresh, for the same reason — therefore runs only while
  its page is on screen *and* the app is visible, skips a tick whose
  previous count is still running, and stops when the page goes (auto-dispose).
  On return the poller counts all types immediately or, if a scan is still
  running, once when it finishes. Cancelling its stream stops the timer and
  waits for the current scan and the change subscription to finish.
  A manual stats refresh supersedes a slower background read, so its counts
  and errors cannot be overwritten by the old read. Pausing alone would not stop
  either: a paused subscription silences the listener, not the provider's
  own timer.

  ![Observability and manual recovery](diagrams/receive-path-8.svg)

  <details>
  <summary>Mermaid source</summary>

  ```mermaid
  stateDiagram-v2
    %% draw: {"focal":["Paused"]}
      [*] --> Counting: created, count every type
      Idle --> Counting: tick, full recount due (30 s passed or last full count failed)
      Idle --> Counting: tick, some types changed, count only those
      Idle --> Idle: tick, nothing changed
      Counting --> Counting: tick skipped, changes recorded as pending
      Counting --> Idle: counts published over the last ones
      Counting --> Idle: count failed, error published, its types stay pending
      Idle --> Paused: page off screen or app hidden, timer stopped
      Counting --> Paused: page off screen or app hidden, in-flight count still publishes
      Paused --> Paused: changes recorded, nothing counted
      Paused --> Counting: page on screen and app visible, count every type
      Idle --> Disposed: page gone
      Counting --> Disposed: page gone
      Paused --> Disposed: page gone
      Disposed --> [*]
  ```

  </details>
- `heldEmbeddingVersionsCountProvider` adds, under the embeddings count, the
  embedding versions this device received but holds until its own text
  hashes the same (`HeldEmbeddingVersions.watchCount`, through
  `EmbeddingVectorsSync.watchHeldVersionCount`), in the warning tone and only
  while there are any. A held version's receipt is recorded, so the sequence
  log never reports it missing, and a deep backfill only delivers it to the
  hold again: this row is the one place a lower embedding count than a
  peer's is explained
  ([embedding vector sync](../ai/embedding-vector-sync.md#receiving)).
- `_QueueDepthScope` subscribes to `InboundQueue.depthChanges` (seeded by a
  one-shot `depthSnapshot()`) and publishes the latest signal through a
  `ValueListenable`: its subtree builds once, and only the status row
  (inbound total) and the recovery group listen. The abandoned count goes
  out through a second `ValueListenable<int>` that notifies only when it
  changes; the statistics ledger's *Skipped* row listens to that alone, so
  the rest of the ledger never rebuilds on a depth signal. It counts
  skipped Matrix messages, not entries, and a large count is routine, so it
  sits in the ledger in the low-emphasis tone rather than in the status row.
  The manual retry stays where it was: while the count is non-zero, the
  recovery group offers *Retry skipped events* (`InboundQueue.resurrectAll`).
  That re-queues only abandoned rows below the resurrection cap (50) and
  never untrusted ones, so it can return 0 while the count stays non-zero.
  Untrusted rows come back through `readmitUntrusted` at queue start, and
  path-driven resurrection (`resurrectByPaths`) re-queues others on its own.
- The desktop Settings destination reuses the same live depth through
  `inboundQueueDepthProvider` for its neutral outlined `↓ count` badge.
- `_AdvancedRecoveryGroup` drives
  `QueuePipelineCoordinator.triggerBridge()` (kick catch-up), retry of skipped
  rows, and the reset / retire-stuck backfill controls.

The Matrix metrics panel polls every five seconds while foregrounded. Initial,
periodic, and manual metrics loads share one in-flight guard. Periodic ticks skip
an outstanding load; refresh, retry, and rescan actions request at most one
trailing load so changes made during the outstanding probe are observed without
parallel aggregate queries. Disposal discards an outstanding result and prevents
its trailing refresh; completion of an earlier retry/rescan action also cannot
refresh providers after disposal. The underlying queue depth emitter separately coalesces
mutation-driven depth snapshots; its bounded aggregate excludes applied history,
while an explicit full statistics read also counts the applied ledger.

![Observability and manual recovery](diagrams/receive-path-9.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Loading: initial load, foreground tick, or manual refresh
    Loading --> Loading: periodic tick skips, manual action marks rerun
    Loading --> Loading: completed probe with pending manual rerun
    Loading --> Idle: completed probe without rerun, or failure
    Idle --> Disposed: dispose
    Loading --> Disposed: dispose, discard result and pending rerun
    Disposed --> [*]
```

</details>

`QueuePipelineCoordinator.collectHistory` exists but is wired into no production
UI; it is exercised only by tests.
