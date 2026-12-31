---
type: Architecture
title: Persistence layer
description: The eleven Drift/SQLite databases, attachment storage, how connections are opened and migrated, and how writes reach the UI.
resource: ../../lib/database
tags: [architecture, persistence, drift, sqlite, migrations]
status: stable
generated: { by: claude-code/opus-5-6, at: 2026-12-31T13:30:00Z }
stale_after: 2027-04-03
sources:
  - id: local-preferences
    resource: ../../lib/providers/local_preferences.dart
    title: Initial reads and immediate preference edits
    last_modified: 2026-12-14
  - id: adr-0079
    resource: ../../docs/adr/0079-recovery-never-replaces-a-live-database.md
    title: ADR 0079 — recovery never replaces a live database
    last_modified: 2026-09-25
  - id: screenshot-capture
    resource: ../../lib/utils/screenshots.dart
    title: Screenshot capture and process timeout
    last_modified: 2026-09-13
  - id: sync-db
    resource: ../../lib/database/sync_db.dart
    title: SyncDatabase
    last_modified: 2026-10-03
  - id: agent-db
    resource: ../../lib/database/agents/agent_database.dart
    title: AgentDatabase
    last_modified: 2026-08-01
  - id: notifications-db
    resource: ../../lib/database/notifications_db.dart
    title: NotificationsDb
    last_modified: 2026-08-01
  - id: consumption-db
    resource: ../../lib/features/ai_consumption/database/consumption_database.dart
    title: ConsumptionDatabase
    last_modified: 2026-07-21
  - id: day-processing-db
    resource: ../../lib/database/day_processing_db.dart
    title: DayProcessingDb
    last_modified: 2026-07-25
  - id: notifications
    resource: ../../lib/services/db_notification.dart
    title: UpdateNotifications token vocabulary
    last_modified: 2026-12-26
  - id: private-gate
    resource: ../../lib/database/database_config_flags.dart
    title: Config-flag cache and the private-visibility gate
    last_modified: 2026-07-26
  - id: db-common
    resource: ../../lib/database/common.dart
    title: openDbConnection, pragmas, backups
    last_modified: 2026-09-05
  - id: slow-query-logging
    resource: ../../lib/database/slow_query_logging.dart
    title: Executor and transaction timing diagnostics
    last_modified: 2026-09-05
  - id: journal-db
    resource: ../../lib/database/database.dart
    title: JournalDb
    last_modified: 2026-09-05
  - id: journal-migration
    resource: ../../lib/database/database_migration.dart
    title: JournalDb migration strategy
    last_modified: 2026-09-05
  - id: image-path-migration
    resource: ../../lib/features/journal/service/image_path_migration_service.dart
    title: ImagePathMigrationService
    last_modified: 2026-08-15
  - id: image-paths
    resource: ../../lib/utils/image_utils.dart
    title: Journal image path resolution
    last_modified: 2026-08-15
  - id: backup-catalog
    resource: ../../lib/features/backup_restore/domain/profile_backup_catalog.dart
    title: Profile backup storage catalog
    last_modified: 2026-08-06
  - id: update-notifications
    resource: ../../lib/services/db_notification.dart
    title: UpdateNotifications
    last_modified: 2026-12-26
  - id: journal-replication-spec
    resource: ../../specs/tla/JournalReplication.tla
    title: TLA+ model of journal entry replication and conflicts
    last_modified: 2026-09-25
  - id: adr-0083
    resource: ../../docs/adr/0083-model-checked-journal-replication.md
    title: ADR 0083 — model-checked journal replication
    last_modified: 2026-09-25
---

# One store per concern

Lotti is local-first: everything the user owns lives in the documents directory,
and nothing is required to leave the device. Rather than one monolithic schema,
the app runs **eleven Drift databases**, each with its own file, schema version
and migration history.

**Not every byte is in SQLite.** The databases hold structured data and metadata;
**audio recordings and images are separate files** under the documents directory,
referenced by path — the sync sender reads them through `AudioUtils.getAudioPath()`
and `getFullImagePath()` rather than pulling bytes out of a row. Backup and
migration work has to cover both, and embeddings are a third store again (below).

| Database | File | Schema | Owns |
|----------|------|--------|------|
| `JournalDb` | `db.sqlite` | 51 | Journal entities, tasks, links, tags, config flags — the primary store |
| `SyncDatabase` | `sync.sqlite` | 34 | Outbox, sequence log, host activity, inbound event queue, queue markers, onboarding rounds, deep-backfill requests, trusted sync senders |
| `AgentDatabase` | `agent.sqlite` | 24 | Agent state, reports, observations, change proposals, wake history |
| `EditorDb` | `editor_drafts_db.sqlite` | 2 | Unsaved rich-text editor drafts |
| `ConsumptionDatabase` | `ai_consumption.sqlite` | 4 | AI token usage and the interaction ledger |
| `SettingsDb` | `settings.sqlite` | 1 | Key/value app settings, sync watermarks, saved filters |
| `Fts5Db` | `fts5_db.sqlite` | 2 | Full-text search index, rebuildable from the journal ([Search index](../features/search/full-text-index.md)) |
| `NotificationsDb` | `notifications.sqlite` | 1 | Scheduled and delivered notifications |
| `OnboardingMetricsDb` | `onboarding_metrics.sqlite` | 1 | First-run and activation measurement |
| `HistoryDb` | `history.sqlite` | 1 | Append-only log of opened entities, never synced ([History](../features/history.md)) |
| `AiConfigDb` | `ai_config.sqlite` | 3 | Providers, models, prompts, inference profiles, skills and their version stamps and clocks |
| `DayProcessingDb` | `day_processing.sqlite` | 1 | Daily OS day-processing outbox |

Splitting by concern is what makes a heavy background writer — sync ingestion,
agent wake runs — unable to block a foreground journal read behind the same
write lock. It costs cross-database joins, which the app does not do: features
that need data from two stores read both and combine in Dart.

Embeddings are the exception to "everything is Drift". Vector search uses
**ObjectBox** (`lib/features/ai/database/objectbox_embedding_store.dart`),
because it provides on-device approximate nearest-neighbour search that SQLite
does not.

Label assignment tolerates SQLite constraint errors for duplicate assignments
and label definitions that have not arrived through sync. The classifier uses
the primary code's low byte, including extended codes transported through a
background isolate. Other SQL errors propagate so reconciliation transactions
roll back instead of committing a partial label set.

# Settings groups

`SettingsDb.saveSettingsItems` owns a transaction for a group of related keys.
It copies caller input, writes every field, then publishes all cached values
only after commit. On failure, both persisted and cached values remain at the
previous group. Callers must not wrap this API in an outer settings transaction:
cache publication belongs to the transaction it owns.

Cached single-key saves, removals and group saves reject calls from an outer
`SettingsDb.transaction` callback before entering their write queue. This avoids
a callback waiting on an outside writer blocked by its own transaction, and
prevents cache publication before the real commit. Raw SQL transactions remain
available; cached write groups use `saveSettingsItems`. The transaction marker
is scoped to this database instance, so another database is not restricted.

`saveSettingsItemsIfNewer` compares the persisted stamp and incoming stamp inside
that same write transaction. Equal stamps compare the payload values
lexicographically in sorted-key order. Its explicit payload-key set excludes
metadata such as a name's published marker. Losing versions leave both durable
state and cache untouched; identical payloads can still update their metadata.
A queued newer group is therefore observed before an older conditional write
makes its decision.

`saveLocalSettingsGroup` commits a local edit with a stamp equal to the greater
of the requested clock value and the persisted stamp plus one. Companion fields
are read in that transaction with defaults for missing keys. The immutable
returned snapshot is the only payload the caller publishes, so an intervening
received update cannot change the payload paired with that stamp. Failed commits
return no snapshot and publish neither cache nor outbound data. This API owns
its transaction under the same restriction as the other group APIs.

Single-key saves, removals and group saves share a write queue. Cache-based
no-op checks run inside that queue, so a local save cannot skip against an old
value while a group is still committing. Failed writes release the queue.
Closing rejects new writes and uncached reads. It waits for accepted writes
and every scheduled or running read batch before releasing the executor.
Cached values remain readable. Repeated close calls share that shutdown.
Cache generations advance at commit: a cold read racing a pending or failed
write can still return the prior persisted value, while a read completing after
commit resolves to the newly published cache.

The `LocalPreferences` extension on Riverpod's `Ref` shares an initial read for
each settings key and diagnostic source. Consumers show defaults until the
value arrives and retain any newer edits. `savePreference` enters the write
queue immediately and completes after the attempt. Failures are logged under
a fixed label so a project identifier in the storage key stays out of the label.

![Settings groups](diagrams/persistence-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Compare"]}
  Queue[Serialized write] --> Guard{Write kind?}
  Guard -->|unversioned| Write[Write transaction-local fields]
  Guard -->|received version| Compare[Compare stored stamp and payload in transaction]
  Guard -->|local edit| Stamp[Advance stamp and capture companion fields]
  Stamp --> Write
  Compare -->|loses| Release[Release write queue]
  Compare -->|wins or identical| Write
  Write --> Commit[Commit group]
  Write -->|failure| Rollback[Roll back and propagate error]
  Commit --> Cache[Publish cache]
  Cache --> Release
  Rollback --> Release
```

</details>

# Config flag versions

Journal schema 49 adds `config_flag_versions`, keyed by the existing flag name;
migration preserves flag values and leaves their prior version at zero.
`applyConfigFlagVersion` compares `(updatedAt, status, description)`, with false
before true and descriptions ordered lexicographically. Payload and stamp commit
in one owned transaction. Losing or identical received versions change nothing.
`saveLocalConfigFlag` advances beyond the persisted stamp even if the local clock
has not advanced; an identical local edit does not create a new version.

Both methods publish the flag cache only after their transaction commits. They
must not run inside an outer journal transaction: releasing a nested savepoint
would publish a cache value that the outer transaction could still roll back.
The inbound queue therefore lets flags own their transaction. SQLite regressions
exercise statement failure and a deferred constraint failing at the outer commit.

`PersistenceDefinitionOps` publishes the returned committed flag and stamp,
including description-only changes. Platform effects require a status change.
Outbox coalescing uses the same version tuple even when enqueue order is
reversed. A legacy row has no stamp, but every stamped row was written after it, so it ranks older and folds into the stamped send ([ADR 0130](../../docs/adr/0130-legacy-sync-rows-are-repaired-without-asking.md)).

Maintenance callers of `upsertConfigFlag` (rollouts and demo seeding) advance the
stored version without broadcasting; those deliberate local writes are outside
the cross-device convergence claim. Removing a retired flag cascades its stamp.

![Config flag versions](diagrams/persistence-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Kind"]}
  Input[Flag update] --> Read[Read flag and stamp in transaction]
  Read --> Kind{Local or received?}
  Kind -->|local change| Advance[Advance persisted stamp]
  Kind -->|received winner| Write[Write flag and stamp]
  Kind -->|no-op or losing version| Keep[Keep stored value]
  Advance --> Write
  Write --> Commit[Commit owned transaction]
  Write -->|failure| Rollback[Roll back and retry through caller]
  Commit --> Cache[Publish flag cache]
  Cache --> Return[Return committed snapshot]
```

</details>


# AI config versions

AI config schema 2 adds `ai_config_versions (id, stamp)`: the stamp of the
version each AI configuration last took, in epoch milliseconds
([ADR 0094](../../docs/adr/0094-ai-config-versions-are-stamped.md)). It is not
a foreign key of `ai_configs`: a stamp without its config is a deletion, and
it outlives the hard delete so a late copy of the deleted config cannot bring
it back. The migration stamps every existing row with its last local write
(`COALESCE(updated_at, created_at)`).

`AiConfigDb.saveConfig` and `deleteConfig` stamp a local version with the
current time, or one past the held stamp when the clock has not moved beyond
it, in the same transaction as the write, and return the stamp for the sync
message. `applyConfigVersion` writes a received version only when its stamp is
greater; on a tie a held deletion wins and two configs are ordered by their
payload JSON without the credential. `applyConfigDeletion` applies unless a
newer stamp is held. Nothing is written for a dropped version, the provider
credential included. `forgetConfig` removes the row and its stamp together,
for a removal that is never sent.

Schema 3 adds `ai_config_versions.vector_clock`
([ADR 0136](../../docs/adr/0136-ai-configurations-carry-vector-clocks.md)):
the join of the clocks of every version of the id this device has written or
received, as JSON. Every write passes the clock its message carries and the
row stores the join; `applyConfigVersion` and `applyConfigDeletion` join a
received clock even when they drop the version, so the version held answers
for the counters of every copy it superseded. A version written before schema
3, or never sent, holds none. `streamVersionsWithVectorClock` pages through
the table for the sequence log population after a restore.
# Opening a connection

Every database goes through `openDbConnection()`, so they share one set of
decisions:

![Opening a connection](diagrams/persistence-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Lazy"]}
  Call["openDbConnection(fileName, background, readPool, slowQueryThreshold)"] --> Lazy["LazyDatabase — nothing opens until first use"]
  Lazy --> Mem{"inMemoryDatabase?"}
  Mem -->|yes, tests| Memory["NativeDatabase.memory()"]
  Mem -->|no| Dir["Resolve documents dir, create parents,<br/>point sqlite3.tempDirectory at the temp dir"]
  Dir --> Bg{"background?"}
  Bg -->|yes| Isolate["NativeDatabase.createInBackground(readPool: n)"]
  Bg -->|no| Same["NativeDatabase() on the calling isolate"]
  Memory --> Intercept
  Isolate --> Intercept
  Same --> Intercept["interceptWith(SlowQueryInterceptor)"]
```

</details>

- **Background isolates by default.** `background: true` moves SQLite work off
  the UI isolate. Callers can opt into same-isolate connections with `false`;
  `SettingsDb` defaults to that mode, as do many focused tests.
- **`readPool` offloads heavy reads** to read-only isolates. It only takes
  effect when `background` is true, and `inMemoryDatabase: true` bypasses it —
  a test that wants to exercise a pool must be file-backed.

  | Database | `readPool` |
  |----------|-----------:|
  | `db.sqlite` (`JournalDb`) | 4 |
  | `agent.sqlite` (`AgentDatabase`) | 2 |
  | `notifications.sqlite` (`NotificationsDb`) | 2 |
  | `ai_consumption.sqlite` (`ConsumptionDatabase`) | 1 |
  | `day_processing.sqlite` (`DayProcessingDb`) | 1 |

  Anything not listed — including `sync.sqlite` — takes `openDbConnection`'s
  default of 0.

  **A pool is not a free win, and `readPool: 0` is not a substitute for a
  transaction.** A single executor serialises individual *statements*, not
  *sequences*: a read, an `await`, and a later write can still interleave with
  another caller's statements on the same executor. So a check-then-act pair
  that is not wrapped in a transaction is **already racy at 0**.

  What a pool changes is how easy the race is to hit. Pooled reads can also
  serve a snapshot taken before a queued write commits, which widens the window
  from "interleaved between statements" to "stale by a whole transaction".

  Giving `sync.sqlite` a pool was attempted and abandoned on those grounds
  (#3720): review surfaced four read-after-write pairs in the outbox,
  sequence-log and inbound-queue paths — none inside a transaction — that the
  pool would have made materially more likely to fire, without the PR
  addressing any of them. The durable fix for those sites is a transaction
  around the read and the write, which is worth doing whether or not a pool is
  ever added.
- **Pragmas are applied per connection** through the `setup` callback, so read-
  pool isolates inherit them:

  | Pragma | Value | Why |
  |--------|-------|-----|
  | `journal_mode` | `WAL` | Concurrent readers during writes |
  | `busy_timeout` | `5000` | Wait rather than fail on contention |
  | `synchronous` | `NORMAL` | WAL-appropriate durability/speed trade |
  | `wal_autocheckpoint` | `1000` pages | SQLite's default, set explicitly. The checkpoint is what fsyncs under `synchronous = NORMAL`. At 200 pages, the value until December 2026, a sync backlog took up to twice as long to apply, and its longest single commit was no shorter. |

- **`PRAGMA foreign_keys = ON` is connection-local**, so `JournalDb` re-applies
  it in `beforeOpen` on every connection, not once at migration time.

# Slow-query capture

Every connection is wrapped in a `SlowQueryInterceptor` with a default
threshold of **10 ms**. It times the awaited executor call even when logging
is off; file writing and additional wall-clock metadata are gated behind
*Settings → Advanced → Logging Domains*.

The measured duration includes executor scheduling, isolate transport, waiting
behind other work, and native SQLite execution. It is neither native SQL time
nor UI-blocked time. The optional `TIMING` row records `scope=executorAwait`,
`started`, `completed`, and `inFlightAtStart`. Both timestamps bracket the
executor call, before query-plan capture. `inFlightAtStart` counts outstanding
calls through that interceptor, including the new call; it is not the executor's
queue depth. Correlated completion times can expose shared stalls without
misattributing them to individual SQL statements. Wall-clock bounds can jump
with clock changes; the duration still comes from a monotonic stopwatch.

**The second tier is 200 ms.** A query crossing `superSlowThreshold` captures
**`EXPLAIN QUERY PLAN`** (selects only) and is duplicated into the daily
`super_slow_queries` file alongside `slow_queries`. The plan describes the SQL
access path; it does not explain scheduler, lock, I/O, or suspend delays. The
header timestamp is the later report time, which can include EXPLAIN latency.
The two files contain overlapping events and must not be summed as independent
work. Their percentiles describe only calls exceeding the logging threshold.

The background factory's setup callbacks expose SQLite setup or isolate startup,
not a per-call native timing hook. Exact queue/native attribution would need a
worker-side executor measurement with a correlation identifier transported
through the isolate protocol. The current metadata makes no such attribution.

## Transaction overlap

When logging is enabled as `beginTransaction` runs, the interceptor assigns a
local transaction ID and records its parent ID for nested transactions.
`transaction.open` times the first `ensureOpen` await, which includes acquiring
the executor's transaction turn. `transaction.commit` and
`transaction.rollback` time their respective executor awaits. They use
`scope=executorAwait`, just like queries.

The separate `operation=transaction`, `scope=transactionLifetime` record covers
the opening acknowledgement through the ending acknowledgement. Its statement
is the outcome (`COMMIT`, `ROLLBACK`, or `ROLLBACK_FAILED`), not another SQL
execution. It includes application work between queries and the end await;
it is not exact lock-hold time. Do not add these spans to statement duration
totals. All transaction records use the same reporting thresholds and duplicate
super-slow records to both files.

![Transaction overlap](diagrams/persistence-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Active"]}
  [*] --> Created: beginTransaction while logging enabled
  Created --> Opening: first ensureOpen
  Opening --> Active: opening acknowledged
  Opening --> [*]: opening fails
  Active --> Active: statements or failed commit
  Active --> [*]: successful commit or completed rollback attempt
```

</details>

`TRANSACTION` rows attach the owning `id`, optional `parent`, and
`activeAtStart` IDs to operations. Active means the opening acknowledgement
has arrived and the end has not; the transaction's own ID can appear in its
active list. These IDs belong to one interceptor instance, so correlate them
within that database connection and timing window, not across app sessions.
Overlap is evidence of concurrent transaction lifetime, not proof that it
blocked a query: read pools may bypass that executor. Transactions still
opening are excluded from the active list.

A failed commit retains its observation for Drift's subsequent rollback;
rollback completion releases it even if rollback throws. Reporter failures are
contained so diagnostics cannot turn an acknowledged BEGIN or COMMIT into an
application failure, or replace the original database exception.

Visibility is deliberately incomplete: transactions created before the gate
is enabled are not tracked, and unfinished transactions have no lifetime
record. Disabling logging suppresses output but completed transactions still
release their observations. The optional first-call stack setting captures
each transaction's initiating stack, reused for its opening and lifetime;
ordinary SQL retains one capture per unique statement. Stack rows are emitted
only in the super-slow file and retain application frames.

The threshold deliberately does not catch N+1 chains: each individual link sits
under the bar. Counting round-trips in tests catches those chains;
`JournalDb` coalesces adjacent entity lookups to reduce them. Deep-dive captures pass
`Duration.zero` to surface every query.

Own-host reservation and pending-burn audits select only `counter`, using the
existing `idx_sync_sequence_log_host_status` index and sorting that sparse
subset. This deliberately avoids SQLite choosing a host/counter history scan
merely to satisfy ordering. The query has no new index or migration cost.

The announced-head repair sweep (`getAnnouncedHeadRepairEntries` in
`lib/database/sync_db_backfill.dart`) is pinned to the same index with
`INDEXED BY`. Left to itself, SQLite prefers the primary key's counter range
even with fresh `ANALYZE` stats. The head tracker starts that range at 0, so
every page walked the host's whole history to find a few unresolved rows. It did
this on `sync.sqlite`'s single connection, the one that vector-clock
reservations inside agent and journal transactions wait on. Seeking
`(host_id, status)` makes the cost follow the host's unresolved rows instead.

# Conditional journal writes

`PersistenceLogic.updateDbEntity` and `createDbEntity` forward an optional
read-only `precondition` to `JournalDb.updateJournalEntity`.
`createHabitCompletionEntry` passes the condition through the creation path
for [Goals quick actions](../features/goals.md). A refused conditional insert
skips link creation, geolocation and reminder scheduling.

For updates, the callback runs inside the same journal
transaction as vector-clock comparison and the entity write. It may read this
journal’s rows and links through direct queries, but must not perform external
work or mutations. Shared/coalesced readers can join a wave outside the
transaction: use `entityById`, not `journalEntityById`, for the guarded snapshot.
A false result returns `overwritePrevented` without changing the row, conflicts
or labels. The persistence facade burns the unused clock reservation
and returns before search indexing, notifications, badges, and sync publication.
Those publication steps also skip other refused updates.

![Conditional journal writes](diagrams/persistence-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Compare"]}
  Request[Update entity] --> Transaction[Journal transaction]
  Transaction --> Guard{Precondition holds or absent?}
  Guard -->|No| Refuse[Return overwritePrevented]
  Guard -->|Yes| Compare[Compare vector clocks and apply write]
  Compare --> Applied{Write applied?}
  Applied -->|No| RefuseWrite[Return skip reason]
  Applied -->|Yes| Commit[Commit]
  Refuse --> Burn[Burn unused clock reservation]
  RefuseWrite --> Burn
  Commit --> Publish[Record sequence, notify, index, enqueue sync]
```

</details>

This is a local database condition, not a distributed lease. The relationship
proposal deletion policy built on it is documented in
[Relationships](../features/relationships.md#deferred-task-suggestions).

# Migrations

`JournalDb`, `SyncDatabase`, and `AgentDatabase` each have substantial migration
histories. The journal strategy lives in `database_migration.dart` and
`database_migration_recent.dart`:

1. `onUpgrade` takes a timestamped backup first — `backup/db.<ts>.sqlite` —
   unless the database is in-memory. A failed backup is logged, not fatal.
2. **Every version step, the index reconcile that ends them, and the
   version stamp run in one transaction.** Drift runs `onUpgrade` outside
   one and writes `user_version` only after `onUpgrade` and `beforeOpen`
   have both completed, so the transaction stamps `PRAGMA user_version`
   itself before committing (Drift's later write only repeats it). SQLite's
   DDL is transactional, so an interrupted upgrade rolls back to the version
   that was running instead of leaving a half-applied schema at the old
   `user_version` for the next launch to migrate again, and a kill after the
   commit cannot leave the new schema under the old stamp. That is why the
   steps no longer probe for tables before acting: on a database that
   shipped, every table a step needs exists, and a real schema bug should
   fail the upgrade loudly (the history verifier catches it in development).
   The probes that remain are conditional on an install's history:
   `_ensureLabelTables` for pre-release v26 installs, the v47 drop of the
   v20 `category_id` column, and `_addColumnUnlessPresent` around every
   column-adding step before v48 — those steps shipped without the
   transaction, so an install killed mid-step can already hold the column,
   and a duplicate-column refusal inside the atomic upgrade would roll it
   back on every launch. Steps from v48 on need no such check.
   `_columnExists` propagates a failing PRAGMA rather than reading it as
   "absent". Foreign-key enforcement is off during the upgrade (it cannot
   change inside a transaction) and on from `beforeOpen` onward.
3. Version steps run in order, adding tables, columns and partial indexes.
   Current index definitions may reference columns absent in historical
   schemas: the task priority index is created only after v29 adds priority
   columns, even for a journal upgrading from before v25.
4. Partial index DDL lives in top-level constants used by migrations. Callers
   can add `IF NOT EXISTS` with `replaceFirst` where needed.
5. `beforeOpen` repairs the specific indexes named there; it does not rebuild
   every index in the schema.

Every migration test starts from a schema that shipped, seeded through
`test/database/schema_fixtures.dart` (`createJournalSchema(sqlite, N)`).
Versions that were introduced and superseded inside one pull request (26,
27, 31–36) never existed on a device, so a test for a step in that range
starts from the last version that did (25 or 30) and lets the ladder run.
The one hand-written shape that remains is deliberate: the v28 tests in
`labels_migration_test.dart` seed the real v25 schema, add the pre-cascade
`label_definitions`/`labeled` tables by hand and stamp the database v27,
because that pre-release shape is exactly what the v28 rebuild exists to
repair and no shipped schema contains it. The v18 test in
`test/database/database_test.dart` exercises the complete upgrade and
verifies that its existing row survives with default priority.

**The real historical schemas are committed.** `test/database/schemas/`
holds `journal_v<N>.sql` for every journal version that ever shipped since
v18: the DDL of `database.drift` at the last commit where N was current,
extracted by `tool/db_schema/extract_journal_schema.dart` (Drift's own
`schema dump` does not build with the drift_dev this repository can resolve).
`test/database/journal_schema_history_test.dart` creates a database from each
file, upgrades it, and diffs tables, columns and indexes against a fresh
install — the check `SchemaVerifier` would run. Bumping `schemaVersion`
means running the tool for the new version and committing the file; the test
fails until you do. That test is what found the v24 drift below.

**Indexes are reconciled from the declared schema on every upgrade.**
`_reconcileIndexesWithSchema` ends `onUpgrade`: it drops explicit indexes on
Drift-managed tables that `database.drift` no longer declares, recreates
declared ones whose stored definition differs (compared through
`normaliseIndexDefinition`, which discards only case, whitespace, quoting
and the default `COLLATE BINARY`/`ASC`), and creates declared ones that are
missing. An index change — new, gone, or reshaped under the same name — is
therefore an edit to `database.drift` plus a version bump, never a
hand-written `CREATE INDEX` in a migration step. It exists because installs from before v25 (October
2025) still carried up to seventeen single-column indexes the original schema
created and later versions stopped declaring but never dropped, and lacked
the two date indexes a fresh install has; v47 is the release that ran it for
them. Tables Drift does not manage — `tag_entities` and `tagged`, left in
place when tags were removed — are not touched.

The indexes matter: `idx_journal_tasks_due_open` is keyed on the denormalized
`due_at` column added in v41, which replaced an expression index over
`json_extract(serialized,'$.data.due')`. The column lets the planner stream
`ORDER BY due_at ASC` straight from the index instead of parsing JSON per row.
Its sibling `idx_journal_tasks_due` (v54) covers every task with a due date,
whatever its status, for the one read that needs done tasks too: the Daily OS
agenda's tasks due on a day (`getTasksDueOnAnyStatus`). Without statistics the
planner prefers the broad `idx_journal_browse` for both, so both reads pin
their index with `INDEXED BY` and fall back to an unpinned query, logged, if
SQLite rejects the pin.

`idx_journal_place_unnamed` (v55) holds the rows whose coordinates still have
no `country`; it is what [naming places](device-location.md#the-name-of-the-place)
asks for after every write, and is empty most of the time.

SQLite's cost estimate counts the declared width of the row, so **a new column
on `journal` can change the plan of a query that never mentions it**. The third
of v55's columns made `checklistItemsNaming` leave
`idx_journal_checklist_item_home` for `idx_journal_browse`; it is pinned now.

They also cost: every journal upsert rewrites the row, so each index is paid
for on every write. v46 dropped nine that duplicated an index SQLite already
had — the single-column DESC twins of the `date_from`/`date_to` indexes (an
index is walked in either direction), the `idx_*_definitions_id` indexes on
primary keys, the single-column `linked_entries` indexes shadowed by their
composite prefixes, and the lone boolean `idx_linked_entries_hidden`. A new
index needs a query that the planner demonstrably picks it for; the EXPLAIN
tests under `test/database/` are where that is shown.

# Write atomicity

Three write paths do a check before they write, and each runs the check and
the write in **one Drift transaction**. Drift serialises transactions on the
write connection, so the second of two concurrent writes to the same row waits
for the first and then sees its result — a pooled read snapshot cannot slip
between the check and the write.

- **`JournalDb.updateJournalEntity`** reads the stored row — its deletion
  included — compares vector clocks, upserts, records or resolves the conflict
  row, and reconciles the `labeled` table inside the transaction (the outcomes
  are in [vector clocks and conflicts](../features/sync/vector-clocks-and-conflicts.md#the-journal-write-decision)). Two concurrent writes of one id with
  concurrent clocks therefore end with one applied and one recorded in
  `conflicts`, never a silent overwrite. **The row is the only stored copy of
  the entity**: nothing writes it to a JSON file, and sync serializes the
  payload from the row when it sends (ADR 0087). The sync inbound handler wraps
  the same call together with the entity's embedded links in an outer
  transaction; the inner one nests, so a failed link rolls the whole receive
  back and the event is retried.
- **`JournalDb.upsertEntryLink`** runs its equality pre-read, the
  `(from_id, to_id, type)` duplicate check, the tombstone replacement and the
  upsert the same way, so a local link creation racing the same link arriving by
  sync is blocked as a duplicate instead of colliding on the UNIQUE constraint.
  A failing pre-read propagates; it is not swallowed.
- **Definition upserts** (`upsertEntityDefinition` and the five typed
  variants) refuse a definition that is **strictly older** than the stored one.
  Definitions replicate as whole documents and every local edit path refreshes
  `updatedAt`, so "the later edit wins" — and this gate is where that rule is
  enforced against a delayed sync event or a historical re-send. When both
  sides carry a vector clock that orders them the clock decides; otherwise
  `updatedAt` does, an exact tie applies the incoming copy, and the stored row
  is read by id with no `deleted`/`private` filter so an older live copy cannot
  resurrect a newer deletion. The gate returns 0 for a refused write, and both
  callers honour it: the sync apply path neither reindexes nor announces a
  refused definition, and `PersistenceDefinitionOps` rebuilds a refused local
  edit from the stored stamp — a timestamp strictly above the stored one, the
  stored vector clock carried over — and writes it again, so a user's action
  applies and wins on every peer; an edit refused twice is reported as unsaved
  and never announced or synced.

# From write to UI

Journal writes announce themselves to the UI through
`UpdateNotifications`, which fans one write out to three streams:

![From write to UI](diagrams/persistence-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Notify"]}
  Write["Repository / PersistenceLogic write"] --> Notify["UpdateNotifications.notify(affectedIds, fromSync:)"]
  Notify --> Batch["Debounce: 100 ms local, 1 s sync"]
  Batch --> All["updateStream — everything"]
  Batch --> Local["localUpdateStream — local writes only"]
  Batch --> Sync["syncUpdateStream — sync arrivals only"]
  All --> UI["Riverpod providers, list and detail widgets"]
  Local --> Wake["Agent wake orchestration"]
  Sync --> Audio["Synced-audio auto-trigger dispatcher"]
```

</details>

Picking the right stream is a correctness decision, not a preference:

- **`localUpdateStream`** drives agent wakes. If wakes listened to everything,
  a synced change would wake an agent on the receiving device for work the
  originating device already did.
- **`syncUpdateStream`** drives the synced-audio auto-trigger. If it listened to
  local edits, typing in a linked task would re-process the same audio.
- **`updateStream`** is for UI. `notifyUiOnly` exists to refresh widgets without
  reaching the wake orchestrator at all.

Notifications are **batched** — 100 ms for local writes, 1 s for sync arrivals —
so a bulk import or a sync catch-up produces a handful of rebuilds rather than
thousands.

## What a notification carries

The payload is a `Set<String>` of **routing keys**, and they are heterogeneous —
this is the part that surprises people. `JournalEntityExtension.affectedIds` seeds
the set with the **entity's own id**, adds **related ids** (a habit completion adds
its `habitId`, a checklist its items), *and* adds a static type token; a task-agent
notification carries `agentId` and `taskId` the same way. So a listener may be
matching an id, a type, or a change class:

| Kind | Examples |
|------|----------|
| **Entity ids** | the written entity's `id`, plus linked ids the write touched |
| Static type tokens — **most** `JournalEntity` variants, not all sixteen | `TEXT_ENTRY`, `TASK`, `AUDIO`, `IMAGE`, `EVENT`, `SURVEY`, `WORKOUT`, `HABIT_COMPLETION`, `AI_RESPONSE`, `DAY_PLAN`, `RATING`, `PROJECT`. `checklist`, `checklistItem`, `measurement` and `quantitative` have no token of their own |
| Definition and settings changes | `CATEGORIES_CHANGED`, `HABITS_CHANGED`, `DASHBOARDS_CHANGED`, `MEASURABLES_CHANGED`, `LABELS_CHANGED`, `LABEL_USAGE_CHANGED`, `SETTINGS_CHANGED`, `PRIVATE_FLAG_TOGGLED` |
| Cross-cutting | `LINK_CHANGED`, `AGENT_CHANGED`, `AI_CONSUMPTION_CHANGED`, `INBOX_CHANGED` |
| **Dynamic, prefixed** | `PROJECT_ENTITY_UPDATE:<projectId>`, and `PROPAGATED::<token>` and `AGENT_WRITE::<token>` below |

**No entity *data* travels** — only identifiers and labels — so a listener always
re-reads. What it must not assume is that a key is one of the static tokens: two of
the five kinds are computed at emit time.

**The `PROPAGATED::` prefix is additive, and it exists for the wake orchestrator.**
When a write is a *fan-out* — the project that gained a task because someone linked
one, rather than the task that was edited — the emitter puts **both** forms in the
same set: the bare token *and* `PROPAGATED::<token>`. The bare one is kept
deliberately, so consumers reacting to the legacy form keep refreshing.

So a UI provider matching only the bare token is **correct and complete** — it
cannot miss a fan-out, because the bare token is always there too. The prefix is
for the one consumer that needs to tell the two apart:
`WakeBatchRouter` **can** defer a propagated-only match to the next morning, so a
project agent does not spend tokens every time a task appears under it.

**That deferral is opt-in per subscription, not a global rule.** `WakeOrchestrator`
defaults `deferPropagatedMatches` to `true`, and subscriptions that need immediacy
pass `false` — task agents and the sync event handlers both opt out.

`agentExecutionZoneKey` is the other half of the same concern. Writes made *inside*
an agent's own execution run in a zone carrying that key, which
`PersistenceLogic` reads as `isAgentExecution` — so an agent's own writes do not
feed back as a reason to wake it again. Writes that still go through `notify` there,
such as a new link, reach `localUpdateStream` with `AGENT_WRITE::<token>` beside each
token nothing else announced in the same batch. That is how the
[wake orchestrator](../features/agents/wake-orchestration.md#suppression-is-pre-registered)
tells an agent's own write from a user's change to the same entity. `updateStream`
never carries the marker.

# Private visibility is gated three different ways

`_JournalDbConfigFlags` owns the in-memory config-flag cache and
`_queryWithPrivateFilter`, which dispatches a read to an all-private or a
filtered variant:

![Private visibility is gated three different ways](diagrams/persistence-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["F"]}
  Q["a read that gates"] --> G["_queryWithPrivateFilter"]
  G --> F{"config flag 'private' on?"}
  F -->|yes| All["allPrivate() — the unfiltered query"]
  F -->|no| Filt["filtered([false]) — non-private rows only"]
```

</details>

**That helper is only one of three mechanisms**, which is why grepping for it
undercounts the gate badly:

| Mechanism | Where |
|-----------|-------|
| `_queryWithPrivateFilter` | `journal_queries`, `definitions`, `project_queries`, `links_ratings` |
| **`privateStatuses` passed as a parameter**, so the caller decides | `task_queries`, `task_query_builders`, `task_due_queries` |
| **Raw SQL reading the flag directly** | `insights_queries` uses a `private_flag` CTE; every `data_queries` series read, the calendar range read and the import-flag count carry a direct `config_flags` subquery in their `.drift` query, as does `getHabitCompletionRecordsInRange` |

Of the ten query-bearing mixins, **nine gate on private one of these ways**. The
exception is `_JournalDbEntityOps`, which is maintenance and write operations
rather than a read path.

## What is genuinely not filtered

`test/architecture/private_visibility_gate_test.dart` is the enforcement. It
parses every named query in `database.drift` and, with the analyzer, every
Dart declaration under `lib/` that reads journal rows — raw SQL, or
`select(journal)` bare or qualified — and fails the build for any that
neither applies a filtering predicate on the column (`private IN …`, the
`COALESCE(…private, FALSE) IN` form, `.private.isIn(`; a mere mention in a
select list or an ORDER BY does not count), nor dispatches on the flag
(`_queryWithPrivateFilter`, `_matchesAllPrivateStates`), nor sits in its
allowlist with a reason. A reader whose predicate is optional (a nullable
`privateStatuses` parameter) is a builder: it is not judged itself, and each
of its callers must dispatch or supply, on every call, statuses the audit can
prove non-null from the unresolved AST (a list literal, the awaited
visible-statuses lookup, a non-nullable parameter, or a local bound to one of
those). SQL comments are stripped before a predicate is looked for. An
allowlist entry that stops being an exception fails the build too. What the
allowlist holds:

- **By-id reads.** `journalEntityById` / `entityById`, their tombstone-inclusive
  twin `entityByIdIncludingDeleted` (the stored row the write decision, backfill
  and the conflict page order versions against, ADR 0083), the id-batch variants
  that resolve ids the caller already holds (checklist items, editor drafts,
  coalesced by-id reads, tombstone lookups), task estimates and project-id
  maps by id, the rating attached to an entry.
- **Sync and maintenance.** Outbox bundles and historical re-sync (every
  device holds every row), the sequence-log population stream, the purge walk,
  the search reindex (hits resolve through the gated id-batch read), the demo
  reseed inventory.
- **Counts.** `countAllJournalEntries` and `countJournalEntries` — totals
  for progress reporting and the About page, not rows. The import badge count
  gates like any list, since it is derived from entries the badge leads to.
- **Nothing else the user sees.** Every list, series and range read gates:
  the calendar range read, the Daily OS day audio list and the data series
  behind dashboards and health charts included, since 2026-09-05. What is not
  a display read stays unfiltered on purpose, because the flag is a display
  preference: the health import's checkpoints (`latestQuantByType`,
  `findLatestWorkout`), and the `…IncludingPrivate` twins of the measurement,
  habit-completion and quantitative reads used by the search reindex, the
  sleep repair sweep and the auto-completion write guard — a guard that could
  not see a private skip would write a second completion over it — and the
  linked-entries twin (`getLinkedEntitiesIncludingPrivate`, on `JournalDb`
  and `JournalRepository`) read by the event agent's follow-up guard, so a
  private linked task still counts as one the agent must not suggest again;
  by a category move (`EntryCategoryMove`), so a private note or memo moves
  with what it is linked from while private entries are hidden; and by the
  inference catch-up (`InferenceBackfillQueue.enqueueAllMissing`), which
  shows nothing. Its bulk twin (`getBulkLinkedEntitiesIncludingPrivate`) is
  how the backfill detector reads what a photo or recording already has, so
  an analysis hidden as private still counts and is never paid for twice.
  `getHolderIdsOfClosedDocuments` returns ids only, so that the events page's *No
  final report* filter leaves out an event whose report is hidden. The chart
  controllers and the Daily OS activity projection refetch on
  `PRIVATE_FLAG_TOGGLED`, so a cached chart does not keep showing rows the
  user just hid.

So the shape is: **lists, searches and batches thin out private entries; fetching
one entity you already have the id for does not.** That is coherent with what the
flag is for — it changes what browsing surfaces, not what you can open when you
already hold the identifier.

Two consequences worth holding on to:

- **The gate is a read filter, not encryption, and not a boundary.** The row is
  stored like any other, a detail page shows it, and a deep link to one resolves.
  See [security and privacy](security-and-privacy.md).
- **A new list or search query must gate deliberately**, by one of the three
  mechanisms above. Nothing in the type system obliges it, so a read that queries
  the journal tables directly simply returns private rows — and looks like a
  working query. The audit test above is what turns that into a failing build
  rather than a review comment.

# Backups and maintenance

## Journal image paths and screenshot repair

`JournalImage.data.imageDirectory` stores a platform-neutral,
documents-relative directory with forward slashes and leading/trailing
separators, for example `/images/2026-08-15/`. It is not an absolute filesystem
path. Writers strip the metadata-only leading separator and construct physical
paths with `path.join`; AI image readers resolve only this canonical location
inside the documents directory.

Image and audio directories and file names arrive by sync, so a peer can put
`..` in them. The resolvers keep their plain normalized join, and these sinks
refuse a path outside the documents directory rather than rewriting it: the
attachment ingestor, the image-path migration, AI image inference, and the
entry header's reveal-in-file-manager and share actions, which check with
`isInsideDocuments` (`lib/utils/document_path_guard.dart`). That guard also
refuses segments made only of dots and spaces, which `p.isWithin` accepts but
Win32 trims back to `..`.

`takeScreenshot` uses `ScreenshotHost` for commands, portal access and window
operations, with `clock.now()` supplying the capture date. The command timeout
covers output draining and process exit together; timeout kills the process
and cancels both pipe subscriptions. Output is forwarded per chunk without
binding the global sinks, so a child holding a pipe open cannot block a retry.
A `finally` block restores the window. A restoration error is logged without
replacing the capture result or original error. `createScreenshot` accepts an
optional capture callback and persists the returned metadata through
`JournalRepository.createImageEntry` before requesting geolocation.

A legacy screenshot writer persisted `images/...` and concatenated it directly
to the documents path. A profile rooted at `Documents` therefore wrote the file
under the sibling `Documentsimages` directory. Inline rendering historically
used the same malformed concatenation, so the screenshot remained visible,
while AI's containment check correctly rejected it as outside the profile.

Settings → Advanced → Maintenance exposes the explicit, repeatable **Repair
screenshot storage** pass implemented by `ImagePathMigrationService`. It scans
all non-deleted `JournalImage` rows, including private, starred, and every flag
state. For each legacy file it:

1. copies to a uniquely named temporary file in the canonical target directory;
2. verifies length and SHA-256 before atomically renaming the temporary file;
3. persists the canonical metadata through `PersistenceLogic`; and
4. deletes the legacy file only after the metadata write succeeds.

If a crash or persistence failure interrupts the pass, the legacy source is
retained and a later run can finish safely. Existing canonical files are never
overwritten with different bytes; conflicts, genuinely missing files, invalid
paths, and failures are counted and reported without aborting the whole pass.
The normal display resolver retains a read-only legacy fallback until repair,
so affected screenshots do not disappear from existing journal entries.

`createDbBackup(fileName)` snapshots a database to
`backup/<stem>.<yyyy-MM-dd_HH-mm-ss-S>.sqlite` — `db.…` for the journal,
`sync.…` and `agent.…` for the others — with `VACUUM INTO` on a private
connection, run off the caller's isolate. The snapshot therefore holds every
committed transaction, including those still in the WAL that a plain copy of
the main file would miss, and arrives compacted. A file SQLite cannot open
(the corrupt store a user is about to reset) is copied byte for byte with its
WAL instead, and the fallback is logged, so a reset is never blocked on a
backup. It runs automatically before a **journal, sync or agent migration**
(`backupBeforeMigration`, which logs a failure and continues rather than
refusing to open the app) and on demand from
*Settings → Advanced → Maintenance*. Once a snapshot is complete, older
snapshots of the same source beyond the three newest are deleted, WAL
sidecar included, so `backup/` holds at most three snapshots per store (plus
the `-wal` sidecar a raw-copy fallback keeps beside its snapshot); the
snapshot just written is always among the three, even if the device clock
has moved backwards since the previous one, and a failed snapshot never costs
an existing one.
Those snapshots are also the recovery path. Every database opened through
`openDbConnection` is probed before its connection is built
(`recoverDatabaseIfUnreadable`): opening the file and reading its schema
cookie costs nothing that grows with the database, and a header SQLite can no
longer read means every query after it would fail. When that happens the
newest readable snapshot of the same store is copied to a scratch path and
only moved into place once that copy has succeeded — a copy that fails
partway must not leave the live path empty, or the open that follows would
create a blank database there and the corruption would never surface. The
damaged file is kept as `<name>.corrupt-<timestamp>` because it holds
whatever the snapshot does not, and its `-wal` and `-shm` companions move
with it under the same name: they have to leave the live path, since SQLite
would replay a WAL it finds beside the restored snapshot, but an unreadable
file's WAL holds exactly the commits the snapshot is missing. A damaged snapshot is skipped for an older
one, and a store with no snapshot is left exactly as it was, so the failure
surfaces where it always did. Recovery is best effort: a failure inside it is
logged and the normal open proceeds.

Because a wrong "unreadable" verdict replaces a database with an older copy,
the probe (`isReadableDatabaseFile`) takes two looks that must agree
([ADR 0079](../../docs/adr/0079-recovery-never-replaces-a-live-database.md)).
The first opens the file `immutable`. It reads only the main file, takes no
lock, never touches the `-wal`, and almost every launch stops here. Nothing
guarantees the probe's process is alone with the file: the desktop builds
have no single-instance lock, and a second handle on a store in the same
process runs the probe too. An immutable read of a main file in the middle
of another connection's checkpoint can see a torn page. So a failing first
look is confirmed read-only (`mode=ro`) under SQLite's normal locking, with
a busy timeout. That reader sees a consistent snapshot and takes whatever
the main file does not yet hold from the WAL, so a database any connection
can read passes it. A lock it cannot get counts as readable. The file is
checked again right before it is moved aside, and a file that reads by then
stays in place.

A snapshot is judged by its main file alone (the immutable look), because
only the main file is installed. A raw-copy snapshot's `-wal` stays in
`backup/`, and a read through it could pass a snapshot whose main file alone
cannot be read. Recoverers of one file take turns: they hold an exclusive OS
lock on `backup/<name>.recovery-lock` against other app instances, and they
wait in an in-process queue, because an OS lock does not exclude a second
holder in the same process. A recoverer that waited finds the other one's
restore readable at its final recheck, and leaves it in place.

Neither look uses a read-write connection: closing one beside a file that
is not a database deletes the `-wal` and `-shm`, which hold the commits a
restore keeps. A read-only connection leaves the `-wal` in place and may
rebuild the `-shm`, which is only an index of the WAL. Every probe
connection is closed before it returns. The probe once left that close to
the garbage collector, which then deleted the WAL at an arbitrary moment; in
one CI run that was in the middle of the restore that was about to keep it.

*Settings → Advanced → Maintenance* also runs `PRAGMA quick_check` across the
journal, sync, agent, editor and search stores on demand
(`Maintenance.checkIntegrity`), naming the stores that report problems. It
repairs nothing — the point is to tell a user whose app is behaving strangely
whether the files under it are sound.

Planner statistics are refreshed on the way out rather than on a schedule:
`ServiceDisposer` closes every registered database through `optimizeAndClose`,
which issues `PRAGMA optimize` first. `ANALYZE` otherwise runs only inside
migration steps, so statistics would age with the data while the schema stands
still, and the index comments in `database.drift` record how sensitive this
schema's plans are to stale ones. `PRAGMA optimize` re-analyses only what
SQLite believes has gone stale and does nothing on a connection that barely
queried, so shutdown is where it costs the user nothing. The statement is
bounded by its own one-second deadline and the close runs from a `finally`:
these connections carry a 5s `busy_timeout`, and an optimize waiting on a
lock must not consume the disposer's per-operation budget and leave a native
handle open into engine teardown — the exact race the disposer exists to
prevent. A failure there is logged and the close proceeds.

`createDbBackup` is a **legacy per-database fallback**, not a supported profile
backup. It has no store identity, manifest, checksum, media coverage,
encryption, coordinated quiescence, or restore path. The corruption fallback's
raw copy is not safe while WAL-backed writers are active.

The implementation-consumable profile inventory now lives in
`ProfileBackupCatalog`. It includes authoritative databases, media and sync
sidecars; marks FTS, ObjectBox embeddings and waveform previews rebuildable;
excludes logs, sibling guest worlds, the device-global profile registry and the
legacy `backup/` directory. It also excludes the legacy Daily OS file outbox
after its mandatory startup import into `day_processing.sqlite`, including
recovered atomic scratch files retained for rollback. SQLite journal companions
remain a hard rejection because they show that strict quiescence has not been
proven. `QuiescedProfileSnapshotService`
can then copy a closed profile into a partial stage, rehash the source, validate
SQLite integrity and schema versions, verify the manifest against the payload,
and publish with one rename. It does not stop writers; lifecycle orchestration
must satisfy that precondition. The full contract and remaining runtime layers
are in [backup and restore](../features/backup-and-restore.md).

`lib/database/maintenance.dart` owns physical database upkeep. Two shapes,
chosen by what the services holding a database can survive:

- **Empty through the live connection** — `clearEditorDb`, `clearSyncDb`
  delete every row of every table (enumerated from `sqlite_master`, so the
  raw-SQL `sync_sequence_watermarks` is included), `VACUUM`, and then call
  `notifyUpdates` for those tables, because raw statements bypass Drift's
  stream invalidation and the outbox count behind the sync badge would
  otherwise keep its pre-reset value. Every service keeps a valid handle and
  the reset takes effect immediately. `clearEditorDb` also calls
  `EditorStateService.resetDrafts`, since drafts live in memory with a
  debounced write and would otherwise be restored into an open editor or
  written back moments later. Unlinking the file instead would leave those
  handles writing into a ghost inode until restart and an orphaned `-wal`
  beside the file created on the next launch, ready to be replayed into it.
- **Close, then delete with companions** — `deleteAgentDb` backs up, closes
  the registered `AgentDatabase`, removes the file with `-wal`, `-shm` and
  `-journal`, and its caller quits the app, because every holder is now on a
  closed handle. `recreateFts5` does the same for the search index and then
  registers a fresh instance.

The `sent`-outbox purge lives here too. Historical re-send orchestration
belongs to Sync and lives in
`lib/features/sync/services/historical_sync_service.dart`; it uses database
and repository row APIs without making queueing, retry, or Sync result types
part of the database maintenance layer. **The deleted-entry purge is not in
either service** — `purgeDeleted` lives in
`lib/database/database_entity_ops.dart` alongside the rest of `JournalDb`'s
entity operations, which is where to look for it.

The purge does not remove a deleted journal row. It compacts it to a tombstone that keeps the id, dates, vector clock and deletion — and for an image or audio recording the path of its file (ADR 0131) — so the deletion still replicates ([ADR 0095](../../docs/adr/0095-a-purge-keeps-the-deletion.md)).
Deleted definitions, dashboards and measurable types included, keep the rows
their deletion wrote, whose clocks refuse an older copy
([ADR 0128](../../docs/adr/0128-deletions-stick-across-purges-retypes-restores-and-backfill.md)). A tombstone carries
`meta.purgedAt`, and the purge's walks select only deleted rows without one
(`json_extract`, guarded by `json_valid` so one unreadable row cannot fail the
statement), so a second purge neither rewrites nor counts them.

The purge's walk and the FTS rebuild are **rowid keyset scans**, not `OFFSET`
pages. The purge reads not-yet-purged deleted rows 500 at a time with
`rowid > ?` and rewrites each chunk to tombstones **in the transaction that
read it**, so a row restored or replaced by a newer version since the read
cannot be overwritten with a tombstone of the stale one. Only after the chunk
commits does it delete the media of the rows it compacted, and any JSON file
an older build wrote beside them: an entry restored meanwhile keeps its files.
The search index rebuild (`Fts5Db.catchUp`, which `recreateFts5` drives)
reads live rows the same way, 500 at a time through
`JournalDb.liveEntitiesAfterRowId`, and writes each batch in one index
transaction together with the rowid it reached, so a rebuild cut short
resumes there. A row inserted or deleted concurrently is seen or not by the
next batch, and its change notification indexes it either way
([Search index](../features/search/full-text-index.md)). An `OFFSET` page re-scans every
earlier row, which made a rebuild quadratic in the journal's size. Counts
come from `COUNT(*)`, progress is reported once the journal is compacted
(purge) or after each percent (rebuild), and nothing sleeps to make it
visible.

# Where to look

| Concern | File |
|---------|------|
| Connection, pragmas, backup helpers | [`lib/database/common.dart`](../../lib/database/common.dart) |
| Primary store and its query mixins | [`lib/database/database.dart`](../../lib/database/database.dart) |
| Migration steps | [`lib/database/database_migration.dart`](../../lib/database/database_migration.dart), [`database_migration_recent.dart`](../../lib/database/database_migration_recent.dart) |
| Sync-side tables | [`lib/database/sync_db.dart`](../../lib/database/sync_db.dart) |
| Change notification | [`lib/services/db_notification.dart`](../../lib/services/db_notification.dart) |
| Slow-query interceptor | [`lib/database/slow_query_logging.dart`](../../lib/database/slow_query_logging.dart) |
| Maintenance operations | [`lib/database/maintenance.dart`](../../lib/database/maintenance.dart) |
| Historical Sync staging and retry | [`lib/features/sync/services/historical_sync_service.dart`](../../lib/features/sync/services/historical_sync_service.dart) |
| Journal image paths and legacy screenshot repair | [`lib/utils/image_utils.dart`](../../lib/utils/image_utils.dart), [`lib/features/journal/service/image_path_migration_service.dart`](../../lib/features/journal/service/image_path_migration_service.dart) |
| Profile backup inventory, manifest and staging | [Backup and restore](../features/backup-and-restore.md) |

Related: [bootstrap and dependency injection](bootstrap-and-di.md) for when each
database is registered, [the sync feature](../features/sync/) for what fills
`sync.sqlite`.
