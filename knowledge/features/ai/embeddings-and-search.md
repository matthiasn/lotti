---
type: Feature Module
title: Embeddings and semantic search
description: Local vector search over per-category ObjectBox shards filled by the on-device EmbeddingGemma model, what gates it, and how the index keeps up with the journal.
resource: ../../../lib/features/ai/service/embedding_service.dart
tags: [ai, embeddings, vector-search, objectbox, onnx, on-device, tla]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-11-02T18:00:00Z }
stale_after: 2027-02-01
sources:
  - id: related-task-finder
    resource: ../../../lib/features/ai/repository/related_task_finder.dart
    title: RelatedTaskFinder — related by meaning, under the measured cutoff
    last_modified: 2026-11-29
  - id: embedding-service
    resource: ../../../lib/features/ai/service/embedding_service.dart
    title: EmbeddingService
    last_modified: 2026-11-29
  - id: reconciler
    resource: ../../../lib/features/ai/service/embedding_reconciler.dart
    title: EmbeddingReconciler, run by the service at start
    last_modified: 2026-11-02
  - id: processor
    resource: ../../../lib/features/ai/service/embedding_processor.dart
    title: EmbeddingProcessor and its per-entity lock
    last_modified: 2026-11-02
  - id: backfill
    resource: ../../../lib/features/ai/state/embedding_backfill_controller.dart
    title: EmbeddingBackfillController
    last_modified: 2026-11-29
  - id: store
    resource: ../../../lib/features/ai/database/objectbox_embedding_store.dart
    title: ObjectBox-backed embedding store
    last_modified: 2026-11-02
  - id: sharded-store
    resource: ../../../lib/features/ai/database/sharded_embedding_store.dart
    title: ShardedEmbeddingStore, its index rebuild and its directory
    last_modified: 2026-11-02
  - id: retired-stores
    resource: ../../../lib/features/ai/database/sharded_embedding_store_migration.dart
    title: The retired model's stores, deleted at start
    last_modified: 2026-10-30
  - id: search
    resource: ../../../lib/features/ai/repository/vector_search_repository.dart
    title: VectorSearchRepository
    last_modified: 2026-10-30
  - id: embedding-repository
    resource: ../../../lib/features/ai/on_device_embedding/on_device_embedding_repository.dart
    title: OnDeviceEmbeddingRepository, the one embedding provider
    last_modified: 2026-10-30
  - id: embedding-model
    resource: ../../../lib/features/ai/on_device_embedding/embedding_model.dart
    title: The pinned EmbeddingGemma files and their terms
    last_modified: 2026-10-30
  - id: pinned-files
    resource: ../../../lib/features/ai/model_files/pinned_model_files.dart
    title: Verified, coalesced model downloads
    last_modified: 2026-10-30
  - id: model-section
    resource: ../../../lib/features/ai/ui/settings/embedding_model_section.dart
    title: The model's download in the generate-embeddings flow
    last_modified: 2026-10-30
  - id: report-writer
    resource: ../../../lib/features/agents/workflow/agent_report_embedding.dart
    title: embedAgentReport — the task and event agents' report embedding, keyed to its subject
    last_modified: 2026-11-29
  - id: gemma-tokenizer
    resource: ../../../lib/features/ai/on_device_embedding/gemma_tokenizer.dart
    title: GemmaTokenizer, EmbeddingGemma's tokenizer in Dart
    last_modified: 2026-10-30
  - id: gemma-embedder
    resource: ../../../lib/features/ai/on_device_embedding/gemma_embedder.dart
    title: GemmaEmbedder, EmbeddingGemma on the bundled ONNX Runtime
    last_modified: 2026-10-30
  - id: register
    resource: ../../../lib/features/ai/database/embedding_register.dart
    title: EmbeddingRegister, the version every store and removal writes
    last_modified: 2026-10-30
  - id: spec
    resource: ../../../specs/tla/EmbeddingFreshness.tla
    title: EmbeddingFreshness TLA+ model
    last_modified: 2026-10-30
---

The AI feature owns local embeddings and vector search — the one place where the
app stores data outside Drift. The index is a **regenerable local cache**: each
device embeds what it writes, and where sync is set up it shares those
vectors with the user's other devices and stores theirs
([embedding vectors sync](embedding-vector-sync.md)). The vectors come from one
model running on the device, EmbeddingGemma-300m
([ADR 0144](../../../docs/adr/0144-on-device-embeddings-use-embeddinggemma.md)),
the only embedding provider
([ADR 0148](../../../docs/adr/0148-embeddings-run-only-on-the-device.md));
nothing leaves the device to embed text.

![embeddings and search](diagrams/embeddings-and-search-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Store"]}
  Change["localUpdateStream"] --> Service["EmbeddingService"]
  Backfill["EmbeddingBackfillController"] --> Extract
  Report["Task or event agent report"] --> Extract
  Service --> Extract["EmbeddingProcessor"]
  Extract --> Chunk["TextChunker.chunk()"]
  Chunk --> Embed["OnDeviceEmbeddingRepository.embedDocument()"]
  Embed --> Store["EmbeddingStore / ShardedEmbeddingStore"]
  Query["Search query"] --> QueryEmbed["OnDeviceEmbeddingRepository.embedQuery()"]
  QueryEmbed --> Search["VectorSearchRepository.search*()"]
  Store --> Search
  Search --> Resolve["Resolve tasks or entries"]
```

</details>

| Component | Role |
|-----------|------|
| `EmbeddingService` | Listens to local update notifications and performs real-time embedding work, retrying ids that failed |
| `EmbeddingBackfillController` | The manual backfill of whole categories from settings |
| `EmbeddingProcessor` | Hashes content, chunks text, generates embeddings, writes atomically; one run per entity at a time |
| `OnDeviceEmbeddingRepository` | The one provider: the model's download and its embeddings, as a document or as a query |
| `GemmaEmbedder` / `GemmaTokenizer` | The model on the bundled ONNX Runtime, and its tokenizer in Dart |
| `PinnedModelFiles` | Verified, coalesced downloads of pinned model files, shared with the speech models |
| `EmbeddingStore` | Storage abstraction |
| `ShardedEmbeddingStore` | Production implementation, backed by **per-category ObjectBox shards** in one directory per model |
| `VectorSearchRepository` | Embeds the query and resolves hits back to tasks or entries |

**Search by meaning never stands alone.** The tasks and journal pages run it
beside the full-text search on every query and list what it adds after the
word matches, under a "Related by meaning" heading (ADR 0149); there is no mode
switch. That page side is
[browse, search and linking](../journal/browse-and-linking.md#one-search-the-words-then-the-meaning).

## Related tasks

`RelatedTaskFinder` (`repository/related_task_finder.dart`) is what the task
agent's `find_related_tasks` searches with
([task agents](../agents/task-agents.md#linked-and-related-tasks-are-read-on-demand)).
It wraps `searchRelatedTasks` with what "related" means for a link: within
**0.55** cosine distance of the query, not the task itself, holding no live
link to it — any type, either direction, hidden ones included — and still
existing. Tasks are read fresh on every search; only ids and distances are
reused, and only for searches that ran (`VectorSearchResult.searched`), so a
missing model is never remembered as "nothing found".

The cutoff is measured, not guessed: with the shipped EmbeddingGemma q4 model
over the demo world's note and paraphrase queries in eleven languages
([`tool/embedding_eval`](../../../tool/embedding_eval/README.md)'s corpus,
466 queries), the right task's median distance is 0.53 and the nearest wrong
task's 0.63. At 0.55, 57 % of right matches pass and 13 % of nearest wrong
ones; nine in ten nearest hits under it are the right task. A related task
offered wrongly costs more than one never offered, so it favours precision.

# Constraints

- **Always on; no config flag gates it.** Embedding, sharing vectors and
  search by meaning were each behind a flag until they became part of the app;
  the retired flag rows are deleted at start (`retiredConfigFlags`). What gates
  the pipeline now is the platform and the model below.
- **Requires the model on this device.** Every writer checks it: the service
  per batch, the backfill per run, and the agent's report writer per report. Until the user downloads it, nothing
  is embedded and vector search finds nothing. See
  [Model availability](#model-availability).
- **macOS, iOS, Linux and Android only.** The pipeline starts where the ONNX
  plugin runs inference off the thread that draws the app
  (`OnDeviceEmbeddingRepository.isPlatformSupported`). The Windows plugin
  answers on the platform thread, so there nothing is registered, and the
  generate-embeddings tile and vector search stay hidden as they do when the
  store fails to open.
- **Queries and documents are embedded differently.** The model was trained
  with a prompt for each (`task: search result | query: ` and
  `title: none | text: `), so search embeds with `embedQuery` and every writer
  with `embedDocument`.
- **Only local writes are embedded as they happen.** The service listens to
  `localUpdateStream`, so an edit that arrives by sync, or one an agent makes
  (routed through `notifyUiOnly`), is not re-embedded until the entry is next
  edited locally or a backfill covers it. Where sync is set up, a synced
  edit arrives with the vectors its writer made instead. See
  [Keeping up with the journal](#keeping-up-with-the-journal).
- **Every store and every removal is a version** of the entry's register
  (`EmbeddingRegister`), written in the same ObjectBox transaction as its
  chunks; a removal is a tombstone. See
  [embedding vectors sync](embedding-vector-sync.md).
- **An event is embedded as its title over its note** (`kEntityTypeEvent`),
  re-embedded on every `EVENT` notification. Who was there and what happened
  live in its agent's recap, embedded as a report keyed to the event, so the
  event's own text stays a pure function of the event and hashes the same on
  every device. The rating is never part of it.
- Tasks can be embedded with **label-enriched** text, not just raw title and
  body. Private labels are named whatever the device's privacy toggle says,
  so every device builds the same text.
- **An agent report is embedded whole**: its one-liner, TLDR and body, a
  blank line apart (`EmbeddingContentExtractor.extractAgentReportText`), so a
  task — or an event — is found by anything its current report says. The
  task agent's and the event agent's wakes embed a report as they write it,
  through the one `embedAgentReport`, keyed to their subject; reports
  written before this keep the body-only vectors until the subject's next
  report.
- **A subject — a task or an event — has at most one report in the
  index.** Once a new report is embedded, every other report embedded for
  its subject is deleted (`EmbeddingStore.agentReportIdsForTask`, keyed by
  the subject id), not just the one it replaced: a report whose own
  embedding was skipped — model missing, text too short — would otherwise
  leave the one before it searchable for good. A failed or skipped embed
  deletes nothing, so the subject stays findable by its last embedded
  report. The cleanup runs in `EmbeddingProcessor.processAgentReport` under
  the subject's lock, so an earlier report's run cannot delete a newer
  report's vector.
- Agent reports are stored with `taskId` metadata — the report's subject, a
  task or an event — so a search hit can resolve back to it: the task search
  resolves a report to its task (and passes over an event's), the journal
  search (`searchRelatedEntries`) resolves an event's recap to the event and
  leaves a task's report to the task search, deduplicating the event and its
  recap into one hit at the better distance.

Embedding indexing participates in [work attribution](attribution.md): it begins
before its first chunk and finalizes a typed `embeddingVector` output after the
store replacement succeeds. It records **no interactions**: no provider is
called and nothing is consumed.

# Model availability

The model is about 218 MB — `onnx/model_q4.onnx`, its `.onnx_data` weights and
`tokenizer.json` from `onnx-community/embeddinggemma-300m-ONNX`, pinned by
revision with each file's size and SHA-256 (`embeddingGemma`). It is downloaded
only when the user asks, from the "generate embeddings" flow in Maintenance,
which shows its name, size and the Gemma Terms of Use it is distributed under.
The backfill there stays disabled until the model is on this device.

![Model availability](diagrams/embeddings-and-search-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Installed"]}
  [*] --> Checking: the flow opens
  Checking --> Missing: files absent or not matching
  Checking --> Installed: every file verified
  Missing --> Downloading: Download
  Downloading --> Installed: every file verified
  Downloading --> Failed: request, size or checksum failed
  Failed --> Downloading: Try again
```

</details>

- **Files are published only when verified.** `PinnedModelFiles` streams each
  file to a `.part`, refuses one past its pinned size, checks the SHA-256 and
  only then renames it into
  `<application support>/embedding_models/<id>/<revision>`. Concurrent installs
  share one download, and a removal is refused while one runs. Speech models
  use the same class, under `sherpa_models`.
- **The embedder is loaded once, on first use.** `OnDeviceEmbeddingRepository`
  loads `GemmaEmbedder` on the first embedding and keeps it; a load that fails
  is tried again on the next call. The app registers one instance, so the
  service, the backfill, search and the report writer share it.
- **A missing model is routine, not an error.** Every embedding call throws
  `EmbeddingModelNotInstalledException` until the download is done. The
  service and the report writer check for the model before they start and do
  nothing without it; search returns no hits and logs nothing.

`GemmaEmbedder` decodes the tokenizer in a background isolate, adds the prompt,
cuts the input at 512 tokens and returns the unit-length 768-dimensional
`sentence_embedding`, refusing a vector that is zero or not finite. The session
uses half the cores, at most four. On Linux the plugin runs inference on a
worker thread (a Lotti patch), because the GTK main thread also runs the app's
UI isolate; `integration_test/embedder_parity_test.dart` checks its vectors
against Python's and measures that stall. The tokenizer is ported to Dart, so
the app needs no native tokenizer library, and
[`tool/embedding_eval`](../../../tool/embedding_eval/README.md), which chose
the model and which any later model change runs through first, checks the port
token for token against Hugging Face `tokenizers`.

# One store per model

A store's HNSW index has the width of the model that filled it
(`kEmbeddingDimensions`, 768, baked into the ObjectBox entity), so each model
gets a directory of its own: `objectbox_embeddings_embeddinggemma-300m-q4`. The
stores of the retired model — mxbai-embed-large through Ollama, 1024 wide, in
`objectbox_embeddings` and then `objectbox_embeddings_sharded` — cannot be
opened with the current entity and match no query the current model makes;
`deleteRetiredEmbeddingStores` removes them at start, and the backfill
rebuilds the index. Every directory is a `rebuild` store in the
[backup catalog](../backup-and-restore.md).

# Keeping up with the journal

Three writers feed one store with no shared queue: the service, the manual
backfill, and the task agent's report writer. Each run reads the journal,
waits on the model, then writes. Only the start-time reconcile corrects a
stale row later, so every rule here is about the row a run leaves behind when
it is the last one. The
protocol is model-checked in
[`EmbeddingFreshness`](../../../specs/tla/README.md#embeddingfreshness--the-index-keeps-up-with-the-journal).

- **One run per entity at a time.** `EmbeddingProcessor` holds a per-entity
  lock from the journal read to the store write, so a run that read an older
  version can never land after one that read a newer version. Every local edit
  queues a run that starts after it, so the last run reads the latest text.
- **Gone means no vectors.** A run that finds the entry deleted (the read hides
  soft-deleted rows) or its text under the 20-character minimum deletes the
  entry's vectors — a deleted task's or event's report vectors too. Search
  also skips hits whose entry no longer exists, which covers vectors left by
  deletions made before this rule.
- **Each start reconciles the store.** The service's first batch with the
  model downloaded queues every entry whose stored vectors no
  longer match it — deleted, its text changed without an edit (a label
  renamed), chunks missing — gives the vectors stored before registers
  existed a register, and retires the report vectors of deleted tasks and
  events (`EmbeddingReconciler`; why it matters across devices is in
  [embedding vector sync](embedding-vector-sync.md#reconciling-at-start)).
- **Reports follow their subject.** Every run over a task or an event moves
  its report embeddings to its category, whether or not it has a vector of
  its own. The report writer reads the subject's category and writes under
  the subject's lock, so a recategorisation is either seen by the writer or
  processed after the report is stored.
- **Failures are retried, in memory.** A failed id is kept and queued again
  after `EmbeddingService.retryDelay` (5 minutes). An id is dropped after
  `EmbeddingService.maxFailedAttempts` (3) failures in a row, so an entity that
  fails the same way every time is not retried for as long as the app runs;
  its next edit starts a fresh count. A restart loses the pending and retry
  sets; the backfill is the repair.
- **No model, no work.** A batch that finds the model missing drops its pending ids, and one whose model disappears mid-batch stops there.
  The backfill after the download is the repair.
- **A crash between two shards keeps the newer copy.** A replace or a move
  writes the new shard before deleting the old copy. If the process dies in
  between, `_rebuildIndexes` keeps the copy whose chunks were written last
  (`createdAt`; a move re-stamps it), rather than the shard whose name sorts
  last.

![Keeping up with the journal](diagrams/embeddings-and-search-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Settled"]}
  [*] --> Pending: local change notification, or the start-time reconcile
  Pending --> Processing: _processNext takes the id
  Processing --> Settled: stored, moved, unchanged or deleted
  Processing --> Retrying: processEntity threw
  Processing --> [*]: threw for the maxFailedAttempts-th time in a row
  Retrying --> Pending: retry timer (retryDelay)
  Pending --> [*]: model missing, stop() or restart
  Retrying --> [*]: stop() or restart
  Settled --> Pending: next local change
```

</details>

Open questions the model leaves as residuals:

- **Synced edits arrive with their vectors** where sync is set up
  ([embedding vectors sync](embedding-vector-sync.md)). An entry whose writer
  never embedded it — Windows, no model — is still not
  embedded on the receiver until a local edit or a backfill.
- **The model id is stored with each chunk but never compared.** A store
  directory per model keeps a change of model from mixing vectors, but within
  one directory nothing checks the id.
