---
type: Feature Module
title: Sync send path
description: Outbox staging as one immutable row per version, the dequeue-time collapse of an entity's rows into one send, bundling into one gzipped Matrix envelope, and the retry lifecycle.
resource: ../../../lib/features/sync/outbox
tags: [sync, outbox, bundling, retries]
status: stable
generated: { by: codex/gpt-6, at: 2026-12-13T19:02:28Z }
stale_after: 2027-03-13
sources:
  - id: outbox
    resource: ../../../lib/features/sync/outbox
    title: Outbox service, processor, repository
    last_modified: 2026-12-13
  - id: outbox-db
    resource: ../../../lib/database/sync_db_outbox.dart
    title: SyncDatabase outbox queue — claim, release, mark
    last_modified: 2026-09-25
  - id: outbox-spec
    resource: ../../../specs/tla/Outbox.tla
    title: TLA+ model of the outbox — append, collapse, claim, send, prune
    last_modified: 2026-09-25
  - id: adr-0085
    resource: ../../../docs/adr/0085-model-checked-outbox.md
    title: ADR 0085 — model-checked outbox (merge superseded by 0086)
    last_modified: 2026-09-25
  - id: adr-0086
    resource: ../../../docs/adr/0086-append-only-outbox.md
    title: ADR 0086 — append-only outbox, collapse at send time
    last_modified: 2026-09-25
  - id: outbox-causality
    resource: ../../../specs/tla/OutboxCausality.tla
    title: Two-host fork through staging, collapse, receive and acknowledgement
    last_modified: 2026-09-25
  - id: outbox-collapse
    resource: ../../../lib/features/sync/outbox/outbox_collapse.dart
    title: The collapse rules
    last_modified: 2026-09-25
  - id: payload-sender
    resource: ../../../lib/features/sync/matrix/matrix_payload_sender.dart
    title: MatrixPayloadSender — wire encoding
    last_modified: 2026-10-02
  - id: agent-payload-sender
    resource: ../../../lib/features/sync/matrix/matrix_payload_sender_notifications.dart
    title: Agent and notification payload encoding
    last_modified: 2026-08-06
  - id: media-repair
    resource: ../../../lib/features/sync/media
    title: Media self-healing — request and response
    last_modified: 2026-09-05
  - id: attachment-policy
    resource: ../../../lib/features/sync/model/sync_attachment_policy.dart
    title: shouldSendJournalAttachments — the media-send decision
    last_modified: 2026-07-28
  - id: tuning
    resource: ../../../lib/features/sync/tuning.dart
    title: SyncTuning
    last_modified: 2026-10-02
---

# Staging

`OutboxService` stages local work in `sync_db` as **one immutable row per
version** — never merged — and nudges a `ClientRunner`-driven
`OutboxProcessor`, which collapses an entity's rows when it sends
([ADR 0086](../../../docs/adr/0086-append-only-outbox.md)).

![Staging](diagrams/send-path-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Local as "Local change"
  participant Outbox as "OutboxService"
  participant Repo as "OutboxRepository"
  participant Proc as "OutboxProcessor"
  participant Matrix as "MatrixService"

  Local->>Outbox: enqueueMessage(syncMessage)
  Outbox->>Repo: append a pending row for this version
  Outbox->>Proc: nudge runner
  Proc->>Repo: claimNextBatch() [CAS pending→sending]
  Proc->>Repo: collapsibleRows(entity) + claimRows(superseded)
  Proc->>Matrix: sendMatrixMsg(newest version, covering the rest)
  alt send succeeds
    Proc->>Repo: markSent() every collapsed row
    Proc->>Repo: hasMorePending()
  else rejected as too large
    Proc->>Repo: one-child bundle (inline body), markFailed() (otherwise) or releaseClaims() (bundle)
  else send fails
    Proc->>Repo: markRetry(), error once retries reach the cap
  end
```

</details>

Sends are nudged by connectivity regain, Matrix login completion, outbox
row-count changes, and a watchdog for pending-but-idle queues. The runner waits
for `UserActivityGate` idle time before each `sendNext()`; inside it,
`_drainOutbox()` checks `canProcess` again before every pass and after the
post-drain settle, and stops with the retry backoff if the user became active in
between. A pass already running — one `processQueue()` call — is not
interrupted. What feeds the queue — the enqueue writers, the 10 s watchdog, the
daily prune — is not gated.

Each scheduled send retains its own timer, so staggered reconnect retries
keep their deadlines. Watchdog ticks skip a check already in progress, and
the startup and periodic prune share a single active pass. Disposal cancels
the timers and waits for queued sends, the watchdog and the prune before
releasing the service's dependencies.

# Media attachments: one decision, two places

Whether a `SyncJournalEntity` send carries the entry's image, video or audio blob is
decided by `shouldSendJournalAttachments`
(`lib/features/sync/model/sync_attachment_policy.dart`). Media rides along when
the entry is new to every peer (`SyncEntryStatus.initial`), when the payload
opts in via `SyncJournalEntity.includeAttachments`, or when the
`resend_attachments` config flag is on. An ordinary edit sends JSON only — the
blob is immutable for the life of the entry and the peer already has it. A file
above the server's upload limit is not sent (`fitsServer`); its entry is, and the
[video](../journal/videos.md#sync-and-purge) says that it stays on its device.

Two collaborators consult that one function, and they must agree:

| Where | What it does with the answer |
| --- | --- |
| `OutboxEnqueueWriter` | Resolves the media file and stamps the row's `filePath` |
| `OutboxProcessor` collapse | Sets `includeAttachments` on the send when any collapsed row has a `filePath` |
| `MatrixPayloadSender.sendJournalEntityPayload` | Uploads the blob as a second file event |

The enqueue-time half is not redundant. `filePath` is what excludes a row from
dequeue-time bundling (below), and a bundle ships a JSON manifest only. A row
whose message asks for media but whose `filePath` is null would be packed into a
bundle and its blob dropped with no error anywhere. It is also how the collapse
knows a row still owes the blob: an audio entry and the location update that
follows it before the first send go out as one send of the update, with the
audio; a later edit ships JSON only, so the blob goes up exactly once.

`includeAttachments` exists for the flows that hand an entire history to a peer
holding none of it — the historical re-send
(`HistoricalSyncService.reSyncInterval`) and backfill responses
(`BackfillResponseHandler`). Both are necessarily
`update` sends: the entry is not new on the sending device. Before the flag
existed, both shipped JSON without blobs, so a freshly provisioned device
received every entry's text and none of its media, while entries created after
it joined arrived complete.

`MatrixPayloadSender` also uploads blobs for any media-bearing bundle child that
reaches it anyway — defence in depth against a row enqueued by an older build,
where the attachment decision had not yet moved to enqueue time.

**Embedding vectors travel alone too, without a `filePath`.** Their row's
subject starts with `embeddingVectorsOutboxSubjectPrefix`, which
`claimNextOutboxBatch` treats as it treats a media row: sent on its own, and the
end of the bundle before it. The vectors file is written at enqueue, one per
version; `sendEmbeddingVectorsPayload` uploads it gzipped and the sender deletes
it once the text event is sent. A queued version whose file is already gone is
sent without one — an exact copy went out, or a newer version replaced it — and
its receivers record only the receipt
([embedding vectors sync](../ai/embedding-vector-sync.md)).

## Self-healing: repairing a blob that never arrived

The policy above governs sends this device chooses to make. A device can still
end up holding an entry whose blob it never received — it joined after the
upload, a download failed, a peer ran a build that predates the policy. Nothing
in the apply path treats that as an error: the JSON is the authoritative state
and the entry must apply regardless, so the miss would otherwise be observed on
every load and dropped.

`lib/features/sync/media/` closes that loop.

![Self-healing: repairing a blob that never arrived](diagrams/send-path-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Loader as "SmartJournalEntityLoader"
  participant Repair as "MediaRepairService"
  participant Room as "Matrix room"
  participant Peer as "MediaRequestHandler (peer)"
  participant Ingest as "AttachmentIngestor (here)"

  Loader->>Loader: _ensureMediaOnMissing(entity)
  Note over Loader: AttachmentIndex has no descriptor<br/>for this path
  Loader->>Repair: onMissingMedia(entryId, relativePath)
  Repair->>Repair: debounce + dedupe + cap
  Repair->>Repair: first attempt: latestSenderOfEntry
  Repair->>Room: SyncMediaRequest(entryIds, requesterId, holders)
  Room->>Peer: broadcast
  Peer->>Peer: entry known? blob on disk?
  Peer->>Peer: named another holder? wait mediaAnswerGrace, drop on a complete answer
  Peer->>Room: SyncJournalEntity(includeAttachments: true)
  Room->>Ingest: m.file (the blob)
  Ingest->>Ingest: write to disk unless the local copy is as large
```

</details>

Three properties are load-bearing:

- **The request travels by entry id, not by path.** The responder resolves the
  id through `JournalDb` and derives the media path itself, so no wire-supplied
  path is ever resolved against a peer's filesystem. It also means the answer is
  an ordinary journal-entity send — no media-specific upload path exists to
  drift out of step with the policy above.
- **There is no response envelope.** The blob arrives as a plain attachment
  event and `AttachmentIngestor` writes it, the same way any attachment lands.
  The requester never learns a request succeeded; it stops asking because the
  file now exists and the loader stops reporting it missing.
- **The request is broadcast, names a likely holder, and answers are
  optional.** The device that created the entry is often the one that is
  offline, so the request goes to the room. A first attempt names, per entry,
  the host that most recently sent this device a version of it
  (`SyncDatabase.latestSenderOfEntry`, from the sequence log's
  `originating_host_id`) in `SyncMediaRequest.holders`; a retry names
  nobody. The named holder answers at once. Any other holder holds its answer
  back for `SyncTuning.mediaAnswerGrace` and drops it only when an attachment
  for the same file arrives declaring at least the size of its own copy
  (`AttachmentIndex.attachmentsObserved`). So a blob is usually uploaded
  once, an offline holder delays the repair by the grace rather than
  stalling it, and since the ingestor writes only a larger file, a complete
  answer still follows a short one an old holder sent. A peer that lacks the
  file stays silent rather than answering with nothing; a build before this
  ignores `holders` and answers at once
  ([ADR 0137](../../../docs/adr/0137-a-short-media-copy-is-fetched-again.md)).

This loop sees a file that is missing when its entry is loaded, and one
shorter than its attachment event declares (`AttachmentDescriptor.declaredSize`
in `matrix/pipeline/attachment_descriptor.dart`) while that event is still
indexed:
the loader logs `smart.media.truncated` and downloads it again. A file whose
event is gone, or that belongs to an entry nobody opens, is found by the
manual deep-backfill round instead, which compares file sizes between devices
([files behind image and audio entries](sequence-and-backfill.md#files-behind-image-and-audio-entries)).
Both paths resolve the file through `entryMedia`
(`lib/features/sync/media/entry_media.dart`), as the enqueue and the upload do.

Bounds live in `SyncTuning` (`mediaRepair*`): a debounce window so a catch-up's
burst of misses becomes one request, a batch cap so a backlog drains across
successive requests, an attempt cap so a blob no peer holds is eventually
abandoned, and a tracking cap so the pending set cannot grow without limit.
The attempt counts are kept in `SettingsDb` (`mediaRepairAttempts`), so a
restart does not reset the cap and request the same unanswerable blobs on
every launch. They are saved only once the request is queued: a failed
enqueue costs no attempt, in memory or on disk. Flushes run one at a time,
so an older flush cannot store its counts over a newer one's.

A failed host lookup is logged and leaves the ids pending. Reporting the
same missing file again starts a new debounce window only if no timer is
running. Reports during a window keep its original deadline. An enqueue
failure restores the batch and its attempt budget for the normal retry.

Media repair disposal cancels the debounce and clears pending ids and
attempt counts. A late lookup cannot enqueue a request or restore cleared
state. Shutdown waits for the settings read and any active send and save
before closing the outbox and settings database.

![Self-healing: repairing a blob that never arrived](diagrams/send-path-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Active"]}
  [*] --> Active
  Active --> Disposed: dispose cancels debounce and clears state
  Disposed --> [*]
```

</details>

# Collapse at send time

Enqueue never reads the outbox: every version of every entity is appended as
its own row, keyed by the entity's outbox entry id and carrying its own
counter, so concurrent enqueues of one entity cannot overwrite each other.

The processor coalesces instead. For each entity with a row in the claimed
batch, `OutboxProcessor._collapse` reads the entity's other `pending` and
`error` rows (`collapsibleOutboxRows`) — only rows of the same payload family
*and* outbox entry id, because two families can share an id (an agent entity
and an agent link) — picks the newest version and claims
every row that version supersedes (`claimOutboxRows`, a compare-and-set on the
status it read). The rules live in `outbox_collapse.dart`:

- **Newest by clock.** Journal entities, entry links and agent entities and
  links are ordered by vector clock, so an enqueue that arrived out of order
  never sends an older payload over a newer one. A config flag has no clock; it is ordered by its version stamp, two rows without one (from an older build) by enqueue order, and a row without one ranks below any stamped row of the same flag, into whose send it folds.
  Of the versions no other row supersedes, the newest is the one enqueued
  last. It is not a pairwise reduce: "newer by clock, else by enqueue order"
  is not transitive when one row is concurrent with two ordered ones, and a
  reduce picked by the order the rows were listed in (`newestOf`).
- **Cover everything folded in.** The send carries the newest payload with
  every other collapsed row's clock as a covered clock, so each counter
  reaches peers exactly as if its row had been sent. A row whose clock is
  concurrent with the newest is not folded; it is sent on its own. Missing,
  empty or malformed clocks also cannot prove supersession, so those
  snapshots travel separately. AI configurations never collapse: each
  version is its own send, ordered on the receiver by its stamp.
- **Carry the attachment if any folded row owed it** (see above). A bundle
  ships JSON only, so a bundled send does not fold in rows that owe an
  attachment; they go out alone.
- **Settle superseded failures.** An `error` row that the newest version
  supersedes is folded in and marked sent with it, so the monitor's Retry can
  never resend a stale value after a newer one went out.

Every collapsed row is marked sent with the send, or retried with it. A
row outside the batch that cannot be decoded is skipped, not allowed to fail
the send; it fails on its own when claimed. Retry pacing follows the rows the
pass claimed: a folded-in `error` row is past the cap already and does not
turn the retries of newer rows into a zero-delay loop.
`specs/tla/Outbox.tla` model-checks the rules. `OutboxCausality.tla` adds
a two-host fork, a successor of both branches, and the path to applied
payloads and sequence acknowledgements. Its bounds and exclusions are in
the [formal specs](../../../specs/tla/README.md#outboxcausality--a-version-fork-through-the-send-and-receive-boundary).

# File payload identity follows the claimed generation

Every JSON-backed send records the successful Matrix file-event id in the text
envelope as `attachmentEventId`. The relative path remains the cache location
and the compatibility key for older peers; it is no longer the identity of a
new payload generation.

Before accepting an upload, `MatrixPayloadSender` reads its exact event from
`getOneRoomEvent`, bypassing the SDK's optimistic local echo. It decrypts an
encrypted event and checks the event/room identity, the SDK's MIME-derived
message type, relative path, encoding marker and Matrix media URL. The URL must
contain a server name (including optional port or bracketed IPv6) and one
nonempty media ID using only letters, digits, `_` and `-`, as required by the
[Matrix MXC URI format](https://spec.matrix.org/latest/client-server-api/#matrix-content-mxc-uris).
User information, query strings, fragments and extra path segments are rejected
for both plaintext and encrypted file URLs. An empty or
mismatched descriptor, lookup failure, missing encryption service or decryption
failure fails the send before publishing its referencing envelope or
acknowledging the outbox row.
Lookup and decryption each use `SyncTuning.attachmentDownloadTimeout`; failures
follow the existing retry budget. A later attempt uploads a new descriptor.

For an encrypted attachment, a present `file` field must contain the complete
v2 descriptor emitted by the SDK: the AES-256-CTR octet key and its operations,
an extractable-key marker, a 32-byte key, a 16-byte IV and a 32-byte SHA-256 hash.
Encoded lengths are checked after base64/base64url decoding. A malformed `file`
field cannot fall back to a plaintext URL. Decode errors become a constant send
failure without logging encryption material.

This costs one server read per uploaded file, including bundle manifests and
media. It validates descriptor metadata, not downloaded bytes or the correctness
of the SDK's cryptography, and does not repair an already-published unusable
descriptor. The model's successful-upload boundary relies on these runtime
checks; eventual delivery still assumes a usable upload within the retry policy.

![File payload identity follows the claimed generation](diagrams/send-path-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Sender as "MatrixPayloadSender"
  participant Room as "Matrix room"
  Sender->>Room: sendFileEvent(bytes, metadata)
  Room-->>Sender: eventId
  Sender->>Room: getOneRoomEvent(roomId, eventId)
  Room-->>Sender: stored event
  Sender->>Sender: decrypt and validate descriptor
  alt valid descriptor
    Sender->>Room: referencing sync envelope
  else unusable descriptor or failed lookup
    Sender-->>Sender: fail send and leave outbox unacknowledged
  end
```

</details>

Agent outbox rows make the send-side half explicit. A pending
`SyncAgentEntity` retains the serialized entity inline even though the sender
strips it from the wire text after upload. The uploader uses those inline bytes,
not the mutable `/agent_entities/<id>.json` sidecar. If a newer local update
overwrites that sidecar after the old row is claimed, the in-flight row still
uploads its own payload and stamps the event id returned for those exact bytes.
Legacy rows that contain only `jsonPath` continue to read the sidecar so mixed
versions remain sendable. The notification sender snapshots its file bytes
before upload and reconciles the envelope against that same snapshot; outbox
bundles use a fresh UUID path and stamp the manifest upload id.

**A journal payload is always the stored row**, deletion tombstones
included, serialized in memory at send time (ADR 0087). Nothing writes the
entry to a file, and a JSON file an older build left at `jsonPath` is
ignored. The row must cover the queued vector clock and every covered clock
before upload: a payload older than the queued version would cover a newer
counter than it carries. An absent row or an older or concurrent clock keeps
the outbox item retryable; neither acknowledges an unsent generation. A bundle
holds its children to the same rule: a child whose row does not cover its
queued versions, and whose queued version no open conflict carries with
every covered clock, fails the whole bundle into retry rather than adopting
the row's clock ([ADR 0135](../../../docs/adr/0135-ordering-and-restores-hold.md)). The
upload keeps `jsonPath` as its `relativePath`, so older receivers see no
difference.

# Item lifecycle

![Item lifecycle](diagrams/send-path-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["sent"]}
    [*] --> pending: appended, one row per version
    pending --> sending: claimed, or collapsed into a newer send
    sending --> sent: delivered (markSent)
    sending --> pending: failure below the cap (markRetry, retries++)
    sending --> error: failure at the cap (retries reach maxRetries)
    sending --> sending: inline body too large, resent as a one-child bundle
    sending --> error: single send too large as a bundle or file (markFailed)
    sending --> pending: bundle rejected as too large, released uncounted
    sending --> pending: orphaned claim released before the next drain
    sending --> sending: expired lease reclaimed
    error --> sending: collapsed into a newer version's send
        error --> pending: manual Retry / Retry all (re-queue)
    error --> pending: drained outbox, out of retries 15 min ago (requeueFailed, one attempt)

    sent --> [*]: pruned after 7 days
    error --> [*]: Remove (won't sync)
```

</details>

`DatabaseOutboxRepository.maxRetries` defaults to **10**. Retry delay is 5 s,
error delay 15 s, send timeout 20 s, claim lease 1 minute
(`SyncTuning`). A failed send (the sender returns `false`, throws, or times
out) and a throwing `markSent` both take the `markRetry` path, so a delivered
row can be sent again: a duplicate, never a loss.

**`error` is not terminal.** Settings, flags, preferences and AI configuration
carry no sequence counter, so no backfill recovers a row of theirs that ran out
of retries — a few minutes offline used to strand it until someone tapped
Retry. Each time the processor finds the queue drained, it hands every row that ran out of retries and failed more than `SyncTuning.outboxFailedRequeueAfter` (15 minutes) ago back to `pending` with one attempt left (`OutboxRepository.requeueFailed`), and drains again at once. The watchdog runs such a pass once the oldest of them has waited that long. A row refused by size is set aside past the cap (`markFailed`) and stays failed, since the same payload fails the same way every time. A row that keeps
failing costs one attempt per window; a bundle that failed whole recovers row
by row the same way.

**A payload too large to send is never retried verbatim.** The size checks are
deterministic, so the sender throws `SyncMessageTooLargeException` instead of
returning `false`: the Matrix SDK refuses a request body over 60 000 bytes
(`EventTooLarge`) before it goes out, and a gzipped manifest over
`SyncTuning.outboxBundleMaxBytes` is refused before upload. The processor
treats that as final:

- **A single send over the inline body limit** travels once more as the only child of an outbox bundle (`sendTooLargeInline … → resending as a one-child bundle`), whose gzipped manifest upload admits up to `SyncTuning.outboxBundleMaxBytes` ([ADR 0129](../../../docs/adr/0129-sync-repairs-instead-of-giving-up.md)). The exception's `inlineBody` says which limit was hit.
- **A single send too large otherwise** — a bundle, a file, a manifest — has its rows flipped straight to `error` (`OutboxRepository.markFailed`), logged as `sendDropped … reason=tooLarge`, and the queue moves on at once. The row stays in the monitor; its Retry fails the same way.
- **A bundle** says nothing about any one of its rows. They return to the queue
  without counting an attempt (`releaseClaims`, logged as `bundleTooLarge`), and
  the next claims take one row each until that many have gone out, so only a
  row too large on its own is dropped. The count is stored in settings (`OUTBOX_SINGLE_CLAIMS_REMAINING`) as it changes and read back on the first pass, so a restart in the middle keeps sending the rows singly.

Producers that know their size keep under the limits up front: backfill
requests are split at `SyncTuning.maxInlineBackfillRequestJsonBytes` when they
are enqueued, and deep-backfill lists travel as an attachment.

A claim can end without any mark: the process dies between the send and
`markSent`, or `markSent` and `markRetry` both throw. Its rows stay `sending`.
`sendNext` releases every `sending` row to `pending`
(`OutboxRepository.releaseOrphanedClaims`) before it claims. `sendNext`
chains its calls, whoever makes them, so each drain starts only after the one
before it finished, and only a drain claims: no claim of this service is in
flight there. The orphan is resent in its turn, before newer
rows of its entity. Left to its one-minute lease, it would go out after them
and an older payload would land last. The lease stays as a second guard.

The release is sound only because no other drain can still be running, and a
profile switch or closed-generation restart brings the same profile back
within the same process. So `sendNext` returns at once once the service is
disposed, and `dispose` awaits the tail of its chain — every drain queued so
far, each stopping after its current pass — before it cancels anything else. Otherwise the old
generation's send could land after the new generation released and resent its
row together with a newer version. The old generation's late marks cannot
touch the new one's rows: `ServiceDisposer` closes its `SyncDatabase` first.

One ordering is **not** guaranteed (ADR 0085's residual, kept by ADR 0086):
a send the processor abandoned at its timeout can still land after a newer
version. No receiver depends on that order any more: receivers that order by
vector clock drop the stale copy, and config flags and AI configurations carry
a version stamp the receiver compares
([ADR 0094](../../../docs/adr/0094-ai-config-versions-are-stamped.md);
`PeerHoldsNewest` in `Outbox.tla`). Only a sender or receiver from before
those stamps still sees arrival order. Two narrower cases
are documented in ADR 0086: a bundled send leaves a failed row that owes an
attachment alone, so a later Retry sends that older journal version (and its
blob) after the newer one; and removing the newer row, then retrying an
older one, is the user's own reversal.

# Dequeue-time bundling

When `claimNextBatch(maxSize: SyncTuning.outboxBundleMaxSize)` — 50 — returns
more than one row, the processor wraps them in a `SyncOutboxBundle` and ships
the batch as **one** Matrix envelope. A single-row batch routes through the
per-row send instead.

**Media-attachment rows (`filePath != null`) always travel alone.** The boundary
rule lives in `claimNextBatch`, so a bundle can never carry audio or image
bytes.

Claim order is priority, then `createdAt`, then `id` — so user-visible journal
entities and entry links drain ahead of older normal-priority agent or backfill
rows, while order within a priority stays stable.

![Dequeue-time bundling](diagrams/send-path-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Proc as "OutboxProcessor"
  participant Repo as "OutboxRepository"
  participant Sender as "MatrixPayloadSender"
  participant DB as "JournalDb"
  participant Room as "Matrix room"

  Proc->>Repo: claimNextBatch(maxSize: 50)
  Repo-->>Proc: List<OutboxItem>
  Proc->>Sender: send(SyncOutboxBundle)
  Sender->>DB: journalEntityMapForIdsIncludingDeleted(ids)
  DB-->>Sender: {id: JournalEntity, …}
  Sender->>Sender: build manifest + gzip
  Sender->>Room: m.file (manifest, encoding=gzip)
  Sender->>Room: m.text (stripped envelope)
  Room-->>Sender: ack
  Sender-->>Proc: success
  Proc->>Repo: markSentBatch(items)
```

</details>

`MatrixPayloadSender.sendOutboxBundlePayload` builds the wire form:

1. **Bulk-load** every `SyncJournalEntity` child's `JournalEntity` via
   `JournalDb.journalEntityMapForIdsIncludingDeleted` in one `WHERE id IN (…)`
   query. This outbound-only read includes soft-deleted rows because their
   tombstones must reach peers; ordinary application bulk reads still hide
   them. The database is the system of record — the sender never reads
   per-child JSON files from disk.
2. **Reconcile** each child envelope's `vectorClock` against the DB version.
3. **Emit one manifest**:
   `{version: 1, entries: [{envelope: <SyncMessage>, payload: <JournalEntity?>}]}`.
   Inline-payload families (`SyncEntryLink`, `SyncAiConfig`,
   `SyncAiConfigDelete`, `SyncSavedTaskFilter`, `SyncSavedTaskFilterDelete`,
   `SyncEntityDefinition`, `SyncThemingSelection`, `SyncBackfillRequest`,
   `SyncBackfillResponse`) and agent envelopes carry their data inside the
   freezed envelope and need no separate `payload`.
4. **Gzip on a worker isolate** and upload as a single `m.file` event with
   `relativePath: /outbox_bundles/<uuid>.json`, upload name `<uuid>.json.gz` and
   `extraContent.encoding = "gzip"`. No temp file ever touches disk.
5. **Send the thin envelope** — `children: []`, `jsonPath` pointing at the
   uploaded cache path.

## Size cap and failure

The post-gzip cap `SyncTuning.outboxBundleMaxBytes` is **8 MiB**, and it is a
send-side guard only. When the gzipped manifest exceeds it,
`sendOutboxBundlePayload` throws `SyncMessageTooLargeException`, and the
processor sends the bundle's rows one at a time
([item lifecycle](#item-lifecycle)). Re-queueing them for another bundle would
fail identically: the next claim takes the same rows.

Any other failed manifest send (`null`) re-queues the rows through
`markRetryBatch` and re-bundles from outbox state on the next drain — no
on-disk artifact survives across attempts.

A journal child absent even from the including-deleted lookup was hard-purged,
not merely soft-deleted. The sender aborts that bundle rather than silently
acknowledging a manifest that omitted the child. Soft deletion therefore no
longer sends every valid sibling through the retry loop; genuinely missing
payloads still surface through the existing retry/error diagnostics.

## Receiver side

`SyncEventProcessor._resolveOutboxBundleManifest` reverses it:

1. Reuse the descriptor pipeline; `decodeAttachmentBytes` gunzips transparently.
2. Bulk-load the local `JournalEntity` map for every `SyncJournalEntity` id in
   the manifest — one query, no N+1.
3. Per entry, run a clock dominance check against the database. When the local
   copy already covers the incoming clock, **leave the on-disk JSON cache
   alone** so `SmartJournalEntityLoader` returns the canonical local entity.
   Otherwise write the inlined payload to its declared `jsonPath` so the apply
   pipeline reads it as a cache hit and skips the descriptor index.
4. Hand the reconstructed children to `OutboxBundleUnpacker.prepare`.

The manifest is dropped (`null`) when `version` is absent or unequal to
`SyncTuning.outboxBundleManifestVersion`, or when `entries` is missing. The
receiver has no outbox rows to re-queue, so a dropped manifest surfaces its
missing children through per-`(host, counter)` backfill.

# Agent wake writes

Agent wake execution installs **no** wake-scoped sync interceptor. Each
`AgentRepository` write inside a wake commits immediately, receives a vector
clock at write time, and enqueues its own `SyncAgentEntity` or `SyncAgentLink`
row. The generic bundler coalesces them at dequeue time like anything else.

![Agent wake writes](diagrams/send-path-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Wake as "Wake executor"
  participant Sync as "AgentSyncService"
  participant Repo as "AgentRepository"
  participant Outbox as "OutboxService"

  Wake->>Sync: upsertEntity / upsertLink
  Sync->>Repo: persist stamped entity/link
  Sync->>Outbox: enqueueMessage(SyncAgentEntity / SyncAgentLink)
  Outbox->>Outbox: row stored, drains via OutboxProcessor
```

</details>

An earlier design coalesced wake writes into a `SyncAgentBundle` envelope
flushed at the terminal edge of the wake scope. The wire variant remains
parseable so older peers interoperate, but the producer no longer builds it. If
a peer is missing a child that an in-flight legacy bundle dropped, gap detection
reopens it and backfill pulls each child individually.

# Outbox monitor

*Settings → Sync → Outbox* is the user-facing view. It reads a **one-shot
snapshot** (`getOutboxItems`) with pull-to-refresh, deliberately not a live
`watch()` — the queue churns hundreds of rows per minute during sync.

The page opens with a plain-language summary driven by the pure
`summarizeOutbox()`: "Everything's synced", "Sending N…", "N waiting to send",
"N couldn't send" (with a one-tap **Retry all**), or — when sync is off — "N
will send when you reconnect", so an offline user is reassured rather than
alarmed.

Each row is an `OutboxMessageCard` with a status pill (waiting / sending /
failed / sent → warning / info / error / success). Failed items add a
reassurance ("still saved on this device") plus **Retry** (safe, no
confirmation) and **Remove** (guarded by a confirmation spelling out that the
change won't reach other devices). Per-row diagnostics and the daily-volume
chart hide behind a "show technical details" toggle.

Manual actions write straight to `SyncDatabase`.

# Directional queue badges

The Settings destination carries compact queue depth rather than a separate
sidebar status row. `SyncQueueCounts` reads
`outboxPendingCountProvider` for the outgoing `↑ count` pill and reuses
`inboundQueueDepthProvider` for the incoming `↓ count` pill. Both use the
neutral outlined badge tone because queued work is normal operation, and each
direction disappears independently at zero. The former per-packet pulse
signaler and its opt-in config flag no longer exist.
