---
type: Feature Module
title: Sync message model
description: The thirty-one SyncMessage families, which ten are sequence-tracked, and how onboarding control messages stay outside causal payload accounting.
resource: ../../../lib/classes/sync/sync_message.dart
tags: [sync, wire-format, sync-message]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-11-03T08:00:00Z }
stale_after: 2027-05-03
sources:
  - id: sync-message
    resource: ../../../lib/classes/sync/sync_message.dart
    title: SyncMessage freezed union
    last_modified: 2026-10-30
  - id: companion-customization
    resource: ../../../lib/features/companion/state/companion_customization_controller.dart
    title: The companion's customization, sent and reloaded
    last_modified: 2026-11-01
  - id: payload-type
    resource: ../../../lib/classes/sync_sequence_payload_type.dart
    title: SyncSequencePayloadType
    last_modified: 2026-10-30
  - id: apply
    resource: ../../../lib/features/sync/matrix/sync_event_processor_apply.dart
    title: Apply path
    last_modified: 2026-10-30
  - id: settings-model
    resource: ../../../specs/tla/SyncSettings.tla
    title: Conditional convergence of untracked settings
    last_modified: 2026-10-19
  - id: saved-filter-model
    resource: ../../../specs/tla/SavedTaskFilterSync.tla
    title: Saved task filter delivery and convergence
    last_modified: 2026-09-26
  - id: saved-filter-repository
    resource: ../../../lib/logic/repositories/saved_task_filters_repository.dart
    title: SavedTaskFiltersRepository ledger, order and tombstones
    last_modified: 2026-10-29
  - id: attachment-index
    resource: ../../../lib/features/sync/matrix/pipeline/attachment_index.dart
    title: AttachmentIndex exact and legacy lookup
    last_modified: 2026-10-26
  - id: agent-resolution
    resource: ../../../lib/features/sync/matrix/sync_event_processor_agent_handlers.dart
    title: Exact agent attachment resolution
    last_modified: 2026-10-30
  - id: journal-resolution
    resource: ../../../lib/features/sync/matrix/smart_journal_entity_loader.dart
    title: Exact journal attachment resolution
    last_modified: 2026-10-24
  - id: bundle-resolution
    resource: ../../../lib/features/sync/matrix/sync_event_processor_outbox_bundle.dart
    title: Exact outbox manifest resolution
    last_modified: 2026-10-11
  - id: payload-sender
    resource: ../../../lib/features/sync/matrix/matrix_payload_sender.dart
    title: File-backed payload upload and event-id binding
    last_modified: 2026-10-30
  - id: agent-payload-sender
    resource: ../../../lib/features/sync/matrix/matrix_payload_sender_notifications.dart
    title: Claimed agent payload upload
    last_modified: 2026-09-19
  - id: embedding-vectors-receive
    resource: ../../../lib/features/sync/matrix/sync_event_processor_embedding_vectors.dart
    title: Exact embedding-vector attachment resolution
    last_modified: 2026-10-30
  - id: embedding-vectors-sender
    resource: ../../../lib/features/sync/matrix/matrix_payload_sender_embedding_vectors.dart
    title: Embedding-vector attachment upload and file deletion
    last_modified: 2026-10-30
---

# Families

Everything on the wire is a `SyncMessage` — a freezed union with thirty-one
variants:

`journalEntity`, `entityDefinition`, `entryLink`, `aiConfig`,
`syncNodeProfile`, `aiConfigDelete`, `savedTaskFilter`,
`savedTaskFilterDelete`, `configFlag`, `themingSelection`, `dailyOsUserName`,
`companionCustomization`,
`gitHubAccount`, `notification`, `notificationStateUpdate`,
`embeddingVectors`, `onboardingSnapshotBegin`, `onboardingSnapshotAccepted`,
`onboardingTerminalCounters`, `onboardingSnapshotEnd`, `backfillRequest`,
`deepBackfillInventory`, `deepBackfillRequest`, `backfillResponse`,
`mediaRequest`, `agentWakeCoordination`, `agentEntity`, `agentLink`,
`consumptionEvent`, `agentBundle`, `outboxBundle`.

## Initial-onboarding controls

The four `onboarding*` variants coordinate one target device's bounded
full-history transfer. They carry no vector clock and never become sequence-log
payload rows. Begin freezes per-origin-host counter bounds and a fixed lease;
accepted returns the target's host identity; terminal counters carry bounded
inclusive ranges for the sender host's authoritative burns; end carries
`complete` or `aborted`.
Their persistence, ordering and suppression semantics live in
[sequence log and backfill](sequence-and-backfill.md#initial-onboarding-suppression).

## Sequence-tracked payloads

Only a subset participates in `(hostId, counter)` accounting — the ten
members of `SyncSequencePayloadType`:

`journalEntity`, `entryLink`, `agentEntity`, `agentLink`, `notification`,
`notificationStateUpdate`, `consumptionEvent`, `entityDefinition`, `aiConfig`,
`embeddingVectors`.

The enum's ordinal is **persisted** in the sequence log, so existing values
must never be reordered. New values are appended at the end only —
`consumptionEvent`, `entityDefinition`, `aiConfig` and then `embeddingVectors`
were added that way.

Sequence-tracked payloads may carry:

- `originatingHostId` — the host that created or modified this payload version.
- `coveredVectorClocks` — the counters this payload semantically replaces.

`coveredVectorClocks` is not decoration. `SyncSequenceLogService` pre-marks
covered counters before normal gap detection, so a newer payload can *prove*
older counters were superseded rather than lost. See
[sequence log and backfill](sequence-and-backfill.md).

## `agentBundle` is receive-only legacy

The variant still exists so messages from peers predating the wake-bundle
removal continue to parse, but the receiver no-ops them and the producer never
builds new ones. Agent-wake writes hit the outbox as individual
`agentEntity` / `agentLink` rows, and the generic dequeue-time bundler
coalesces them (see [send path](send-path.md)). Children of any in-flight legacy
bundle resurface through per-`(host, counter)` backfill on demand.

# Embedding vectors: a tracked register

`embeddingVectors` carries one version of an entry's vectors under one model,
the register `<entityId>|<modelId>`
([ADR 0150](../../../docs/adr/0150-embedding-vectors-sync-as-a-tracked-register.md)):
the register's own clock, the entry's clock when it was embedded, the content
hash, a tombstone flag, and the complete chunk set as a gzipped JSON
attachment, one file per version. Its row travels alone, never in a bundle.
How it is written, sent and merged is
[embedding vectors sync](../ai/embedding-vector-sync.md).

# Entity definitions: sequence-tracked

`entityDefinition` carries a category, label, habit, dashboard, measurable or
speech dictionary entry, its vector clock and the `originatingHostId` that
sent it. It is recorded in the sequence log under
`SyncSequencePayloadType.entityDefinition` on both ends, so a lost version is
asked for and answered like any tracked payload. How the clocks are written
and settled is in [definition clocks](definition-clocks.md).

# Saved task filters: per-item, not sequence-tracked

Saved task-filter definitions carry no vector clock and no
`originatingHostId`, and are not sequence-tracked, so backfill cannot repair a
lost one. Delivery rests instead on a durable intent ledger in `SettingsDb`
(`SAVED_TASK_FILTERS_SYNC_LEDGER`, beside the `SAVED_TASK_FILTERS` blob), and
convergence on a total order of revisions. `specs/tla/SavedTaskFilterSync.tla`
model-checks both: every filter reaches every device, and devices that have
applied the same rows agree.

![Saved task filters: per-item, not sequence-tracked](diagrams/message-model-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Owe"]}
  Edit["Local create / rename / update / delete"] --> Owe["ledger: id owed"]
  Owe --> Write["write blob (+ tombstone on delete)"]
  Write --> Flush["flush: enqueueMessageOrThrow"]
  Flush -->|accepted| Clear["ledger: id cleared"]
  Flush -->|throws| Retry["stays owed; retry timer, next write, next start"]
  Retry --> Flush
  Clear --> Wire["Matrix"]
  Wire --> Apply["apply path, fromSync: true"]
  Apply --> Order{"newer than the stored revision<br/>and than its tombstone?"}
  Order -->|no| Drop["drop"]
  Order -->|yes| Upsert["store; notify; controller reloads"]
```

</details>

What each piece guarantees:

- **What is owed is durable.** The id enters the ledger before the write and
  leaves it only once the outbox accepted its row. A failed enqueue or a crash
  after the write leaves it owed; `flushPending` resends the current revision
  (or tombstone) after every write, on a retry timer, and at startup. A device
  with no ledger owes every filter it holds — the filters saved before saved
  filters synced, which no build ever sent.
- **One total order of revisions.** `updatedAt` first (a missing stamp ranks
  lowest), then the filters' canonical JSON, so equal stamps from two devices
  settle the same way on both. A local write is stamped past the revision it
  replaces, so a device whose clock runs behind cannot write an edit its peers
  would discard as stale.
- **Deletes are tombstones.** `savedTaskFilterDelete` carries `deletedAt`,
  stamped no earlier than the revision it removes. A receiver keeps the
  tombstone even for an id it has not received yet, rejects any revision at or
  before it, and ignores a delete older than the stored revision. A delete
  without `deletedAt`, from an older build, removes unconditionally.
  Tombstones are small and never collected.
- **`fromSync` breaks the echo.** An applied remote change owes nothing.
- **Reorders never touch content.** `saveOrder` takes ids and applies them to
  what is stored, so a filter sync wrote after the controller loaded keeps its
  place. Order is per-device and never synced; neither are the derived
  per-filter task counts.
- **The controller follows the store.** `SavedTaskFiltersController` reloads
  on `SAVED_TASK_FILTERS_CHANGED`, so a synced filter appears without a
  restart.
- **An in-class async lock serialises every read-modify-write**, local and
  inbound, over the single JSON blob.
- **Decoding degrades rather than drops.** An enum value from a newer build
  decodes to the default (`TasksFilter`'s `unknownEnumValue`), and one
  undecodable stored entry is skipped rather than blanking the list. A message that still cannot be decoded is skipped under the reason `undecodable`, and the queue tries it again at each start, so a build that learns it applies it ([ADR 0129](../../../docs/adr/0129-sync-repairs-instead-of-giving-up.md)).

The `SyncStep.savedTaskFilters` maintenance step (*Settings → Sync → Sync
Entities*) still re-enqueues every stored definition; receivers treat the
copies as no-ops.

# Settings without sequence recovery

`gitHubAccount` carries the user's GitHub token and its login, or a
disconnection, into the receiver's keychain rather than a database
(`GitHubTokenStorage.applyIfNewer`, which the processor reaches through its
`SyncedGitHubAccountSink`, wired in `get_it_sync.dart`, so sync does not
depend on GitHub): one keystore value holds the token, the
login and the stamp, so it is written in one step, and the later stamp wins,
an equal one decided by content. The token is a `SyncSecret`, whose
`toString` is redacted, so the message never prints it; the outbox and apply
log lines carry only the stamp. `specs/tla/GitHubAccountSync.tla` models it
with changes made on the devices themselves; see
[GitHub pull requests](../github.md).

`themingSelection`, `dailyOsUserName` and `companionCustomization` use the
versioned settings group
comparison in the [settings group contract](../../architecture/persistence.md#settings-groups).
`configFlag` uses the [flag version contract](../../architecture/persistence.md#config-flag-versions).
Its optional wire stamp falls back to the Matrix event timestamp for old senders.
Older receivers still overwrite on arrival, so a current receiver answers an unstamped flag, or a stamped one older than the version it holds, by sending that version: the newest is then the last to arrive at the old build ([ADR 0131](../../../docs/adr/0131-current-builds-repair-what-old-builds-left.md)). Two current builds never answer each other, since a copy as new as the one held is no cause.
They have no sequence-gap repair. "Send settings" repairs them by hand: its `SyncStep.preferences` step re-sends the theme, the greeting name, the companion's customization and every versioned flag with the stamp the stored value holds, and receivers keep the newer value (`preferenceResendMessages`). It also re-sends the GitHub account, connected or disconnected, through `preferenceResendExtrasProvider`, which the composition root binds (ADR 0133). Theme, name and customization apply persists the values,
freshness stamp and (for the name and the customization) bootstrap marker in
one settings transaction. The customization travels as the companion's own
JSON string, which sync stores without reading, so sync never depends on the
[companion](../companion.md); a build that predates the variant cannot decode
it and skips it.
Failures propagate to the inbound queue's bounded retry policy; notifications
are emitted only after successful persistence. Cache publication follows the
[settings group contract](../../architecture/persistence.md#settings-groups).

Local theme, name and customization edits use that same serialized store before
publishing their committed snapshot. The greeting's and the customization's
publication markers can bootstrap an unpublished value on reload; theme publication has the separate
[controller lifetime boundary](../theming.md#the-sync-boundary).

`SyncPreferenceEdits` checks local edits interleaved with remote receives and
debounced theme/name publication or immediate flag publication, assuming
publication and delivery eventually succeed.
Its [bounds and mutation controls](../../../specs/tla/README.md#syncpreferenceedits--local-edits-and-debounced-publication)
are separate from the receive transaction model.

`SyncSettings` checks their conditional convergence, including equal timestamps
and a failed write. Disabling flag versions reproduces the previous arrival-order
divergence. The assumptions and
configurations are in the [formal specs](../../../specs/tla/README.md#syncsettings--the-boundary-for-settings-without-sequence-recovery).

# AI configurations

`aiConfig` and `aiConfigDelete` carry an optional `versionStamp`, the stamp the
sender's `AiConfigDb` gave that version or deletion; the maintenance resend
(`SyncStep.aiSettings`) carries the stored one. The receiver keeps a version
only if its stamp is greater than the one it holds, so a send that timed out
and lands after a newer version, a monitor Retry of an older row, or a replay
is dropped, and a copy sent before a hard delete does not bring the config
back. A message from an older sender has no stamp and is ordered by the Matrix event's server timestamp, as a config flag's is, and is answered with the version held here, as is a stamped one older than it (ADR 0131). The storage contract is in
[AI config versions](../../architecture/persistence.md#ai-config-versions);
the decision is
[ADR 0094](../../../docs/adr/0094-ai-config-versions-are-stamped.md).

Both messages are also sequence-tracked, under `aiConfig`
([ADR 0136](../../../docs/adr/0136-ai-configurations-carry-vector-clocks.md)).
Every sent write spends the sender's next counter on top of the clock held for
the id, and carries that `vectorClock` with the `originatingHostId`; the outbox
binds the counter at enqueue. The clock does not order versions — the stamp
does — but a receiver records it, kept or not, so a lost version shows up as a
gap and is asked for. A backfill answer, "Send settings", the owed flush and
the ADR 0131 answer all send the version held now under the clock held: the
join of every copy that device has met, which a hard deletion keeps too. A
copy from a build before ADR 0136 carries no clock and is not tracked.

Every write owes its message until the outbox accepts it, as saved filters
do: `AiConfigRepository` records the id in `AiConfigSyncLedger` through `AiConfigSyncSender.owing` before the write commits (a flush meanwhile leaves the id owed rather than settle it with the version before the write), sends through `AiConfigSyncSender`, and settles the id once the row is staged, and
`flushPending` sends what the device holds
for an owed id — the row with its stamp, or the hard deletion the stamp alone
records — at startup and a minute after a failed enqueue. The maintenance
resend carries hard deletions too (`hardDeletionStamps`), since they have no
row to replay. The decision is
[ADR 0127](../../../docs/adr/0127-ai-configuration-changes-are-owed-until-sent.md).

# File-backed payloads

Journal entities, notifications, embedding-vector versions and agent payloads
can travel by reference: the envelope carries a `jsonPath` and the bytes ride
as a Matrix attachment. Those payloads
are resolved through the attachment index and loader before they are applied,
which is why attachment ordering and dedupe are load-bearing for sync
correctness rather than a storage detail.

The transition away from mutable-path identity is backward compatible. A
file-backed envelope may also carry `attachmentEventId`, the Matrix event id of
the exact JSON attachment generation it represents. When that field is present,
journal, agent, notification, embedding-vector and outbox-manifest resolution
looks up only that event and waits when it has not arrived; it never reads another descriptor or
the on-disk cache at the same `jsonPath`. `AttachmentIndex` therefore retains
every observed event by id while still exposing latest-by-path lookup for legacy
envelopes. Older peers omit the field and continue through the path-first,
disk-fallback compatibility path. The field is additive and generated decoders
ignore unknown keys, so older receivers can still read current envelopes and
use their `jsonPath`; they simply cannot enforce exact-generation identity.
Exact causality therefore activates per envelope when a current sender includes
the id and a current receiver understands it, without a flag-day upgrade.

Embedding vectors have no legacy path: the variant is newer than the field, so
a version is read only through its `attachmentEventId`. A version sent without
an attachment, because the sender's file was already gone, carries no vectors,
and the receiver still records its receipt.

The wire field stays optional for mixed-version rollout, but every current JSON
attachment sender populates it from the successful upload: journal entities,
notifications, embedding vectors, agent entities and links, and outbox bundle
manifests. Agent
rows carry their exact serialized payload inline while pending, so the sender
uploads those claimed bytes before stripping the large entity from the wire
envelope; a newer enqueue overwriting the stable sidecar cannot change the
generation already claimed for send. A legacy file-only agent outbox row still
reads its sidecar as a compatibility fallback. Journal payloads are serialized
from the stored row when they are sent. Exact journal payloads are parsed
directly from their referenced attachment rather than written through the
mutable stable-path cache; outbox manifests retain their existing cache write
because each current sender allocates a fresh UUID path per manifest.

An inline `agentEntity` envelope must contain a nested JSON map, never the Dart
union object. `SyncMessage.agentEntity` therefore supplies an explicit
`JsonKey.toJson` encoder that calls `AgentDomainEntity.toJson`; this keeps direct
envelope serialization correct even though the agent union wraps its generated
decoder with compatibility repairs and domain validation.

A journal entity's media blob is a *second* file event, sent alongside the JSON
only when the payload calls for it — `status == initial`,
`includeAttachments == true`, or the `resend_attachments` flag. The decision and
why it is taken at enqueue time as well as at send time are in
[sync send path](send-path.md#media-attachments-one-decision-two-places).

## Attachment encoding

An attachment event may carry a `com.lotti.encoding` key declaring an on-wire
encoding. The only defined value is `gzip`: the downloaded bytes
(`SyncAttachmentFetcher.download`, the SDK's `downloadAndDecryptAttachment`
underneath) are a gzip stream and must be inflated before the file is
written. `relativePath` remains the logical target path,
unchanged by the encoding.

| Direction | Rule |
|-----------|------|
| Receive | Decode the header unconditionally, but never past `SyncTuning.maxDecodedAttachmentBytes` (128 MiB, 16× the bundle cap). Decoding streams through the inflater and aborts the moment its output crosses that line, throwing `AttachmentTooLargeException`, a `FormatException`, so every caller treats a decompression bomb like the corrupt gzip it effectively is: the queue skips it permanently, and the descriptor-recovery path classifies it `UnrecoverableSyncPayloadException` rather than parking it as a pending descriptor that would be decoded again every 30 s. |
| Send | Gzip any attachment whose `relativePath` ends in `.json` — the sole gate is `relativePath.toLowerCase().endsWith('.json')` in `MatrixPayloadSender`. The upload name gains a `.gz` suffix and the event carries the header. A payload receivers would refuse is refused at the source with `SyncMessageTooLargeException`: a `.json` file over the decoded limit, or a gzipped document (bundle, backfill batch) whose ISIZE trailer declares more than it — so the outbox drops or splits it instead of sending what no peer will apply. |
| Send (media) | Verbatim. Images and audio are already compressed and would not benefit; no header, no suffix. |
