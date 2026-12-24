# Lean proofs

Lean 4 proofs of algebraic laws the app relies on, for **every** input. They
sit next to the TLA+ models in [`../tla`](../tla/README.md), and the two do
different jobs:

| | TLA+ (TLC) | Lean |
|---|---|---|
| Checks | a protocol: every interleaving of actions across devices, crashes and lost messages | a pure function: a law such as "merge is associative" |
| Scope | exhaustive within small bounds (a few writes, two or three devices) | all inputs, no bound |
| Fits | outbox, wakes, replication, pairing | merges, clock order, comparators, interval math |

A model in a TLA+ spec usually simplifies the fields a merge reads; the
`PullRequestSnapshot` digest, for example, is injective by construction, so
TLC never sees two versions of one observation that differ in their comment
counts. Lean is where those details are proved.

## Running

```sh
make lean_check     # specs/lean/lean.sh: lake build; fails on any error, warning or sorry
```

`lean-toolchain` pins the Lean release. `lean.sh` uses `lake` from `PATH`
when there is one ([elan](https://github.com/leanprover/elan) reads the pin);
otherwise, on Linux, it downloads that release once, checks its SHA-256 and
caches it in `LEAN_TOOLS_DIR` (default `~/.cache/lotti-lean`), as `tlc.sh`
does for TLA+. The proofs use core Lean
only, no Mathlib, so a build takes seconds. CI runs it
(`.github/workflows/lean-check.yml`) on every pull request that touches this
directory or the Dart it models.

## What is proved

### `LottiMerge/VectorClock.lean` — `lib/classes/vector_clock.dart`

| Theorem | Claim |
|---|---|
| `join_comm`, `join_assoc`, `join_idem` | `VectorClock.merge` is a join |
| `le_join_left`, `le_join_right`, `join_least` | it is the least upper bound of the order `compare` decides, an absent node ranking below counter 0 (ADR 0080) |
| `canon_extends` | `compareCanonically` ranks a dominating clock higher |

### `LottiMerge/ConcurrentMerge.lean` — the concurrent-version merges

Models `mergeConcurrentTaskDocumentVersions`,
`mergeConcurrentTaskDocumentVersionRows`, `mergeConcurrentPullRequestVersions`
and the journal's merge of two deletions (`_mergeDeletions`): the rest of the row from the version
with the greater key `(rank, time, content)`, and the shown version, the
closings, the deletion time and the clock joined field by field.

| Theorem | Claim |
|---|---|
| `merge_comm`, `merge_assoc`, `merge_idem`, `merge_absorbs` | the merge is a semilattice join |
| `converges` | any permutation of the same versions, merged one by one into the stored row, gives the same row: every device converges |
| `clockKeyTieBreak_diverges` | the previous rule, a tie broken by the clock's `canonicalKey` string, gives two devices different content under one clock, for three versions from a history that can happen |
| `canonTieBreak_diverges` | breaking the tie by `compareCanonically` instead fails the same way: any clock-based tie-break reads the joined clock |

The model's assumptions are in the file's header. The one the code must keep
is that the key is read from fields the merge does not change: the content
key (`concurrentContentKey`) leaves out exactly the joined fields.

### `LottiMerge/Receive.lean` — `JournalDb.updateJournalEntity`

The journal does not merge every pair: a dominating version replaces the
stored row, a dominated one is dropped, and only a concurrent pair is
merged. That mixes causality with the merge key.

| Theorem | Claim |
|---|---|
| `merge_of_succeeds` | a version that `Succeeds` another (holds its clock, a key no lower, its shown version no older, its deletion kept) is what the merge keeps |
| `receive_eq_merge` | within a set of admissible rows where every causal successor `Succeeds`, receiving is merging |
| `receive_converges` | and, if the merge keeps rows admissible, every device converges on the receive path, in any order |
| `stampedSuccessor_converges` | the premises are not vacuous: a real history, stamped as `updateMetadata` stamps, and all its merges meet them (`decide`) |
| `unstampedSuccessor_diverges` | a successor stamped before what it edits breaks it: one device keeps the predecessor's row, another a third version |

The premise is about the admissible rows, not every row: the dominance test
reads only clocks, so over all rows a dominating clock could carry any key.
Which rows are admissible is the write path's invariant, proved for every
history in `WriteHistory.lean` below.

`Succeeds` is the obligation on the write path. The key starts with the
instant `updatedAt` names (`editInstant`: its components with its
`utcOffset`, a missing offset read as UTC so every device agrees), so `MetadataService.updateMetadata` stamps an edit after that
instant even when this device's clock is behind. A first draft compared clock
faces instead; `RelationshipCadence.tla`'s conformance test failed on it. A pull request's key starts
with the server's observation time instead, which only grows (`GuardNewer` in
`PullRequestSnapshot.tla`).

### `LottiMerge/WriteHistory.lean` — every write history is admissible

Discharges `receive_converges`' premise for every history a device can
produce, not one example. Hosts each hold at most one row and a counter global
to the host (other entries' writes advance it); a host edits the row it holds
or creates one, spending its next counter, and receives any version or merge
of versions (backfill resends a stored row) through `receive`. An edit must be
`WriteFrom` the row it edits: every other clock entry kept, stamped no earlier
(`updateMetadata`'s clamp on `editInstant`), a shown version no older and a
deletion kept. Nothing else about a write is constrained.

| Theorem | Claim |
|---|---|
| `succeeds_of_rle` | the merge's own order, `merge a b = b`, is `Succeeds` |
| `adm_key` | among versions and their merges, a row whose clock holds another's ranks at or above it, given that versions do (`causal`) |
| `inv_step`, `reachable_inv` | every step keeps the invariant: versions are ordered by the counters they hold, a host's row is at or above everything it wrote, and no clock entry is ahead of its host's counter |
| `reachable_succeeds` | so in every reachable state, a dominating row `Succeeds` the row it dominates |
| `reachable_converges` | and `receive_converges` holds without premises: devices receiving any reachable history's rows converge in any order |

`unstampedSuccessor_diverges` (`Receive.lean`) is the witness that the clamp is
needed. The Dart mirror is in `test/database/journal_db_convergence_test.dart`:
over realistic histories, every pair of sent rows where one clock holds the
other merges to the dominating row, through the journal's real merge. Without
the clamp it fails.

### `LottiMerge/IntervalUnion.lean` — `mergeOverlappingRanges`

The one union of time ranges (`lib/utils/time_range_utils.dart`), behind
`calculateUnionDuration`, the insights buckets and the goal time facts. Time is
an integer instant and a range `[s, e)` holds `s ≤ t < e`, so an empty or
inverted range holds nothing; the function drops those, sorts by start, and
folds touching or overlapping ranges together.

| Theorem | Claim |
|---|---|
| `union_normal` | the result is sorted, every range non-empty, and each ends strictly before the next starts |
| `union_covers` | it holds exactly the instants the input holds |
| `total_le_sum`, `len_le_total` | its duration is at most the sum of the input durations and at least the longest one |
| `union_idem`, `union_perm` | merging the result changes nothing, and the input order does not matter |
| `run_sorted_eq` | any sorted arrangement of equal starts folds to the same result, so Dart's unstable sort is safe |

The last four follow from `normal_unique`: a sorted, gapped list is
determined by the instants it holds. A duration is `(e - s).toNat`, so an
inverted range counts 0; the Dart property compares against that clamped sum.

### `LottiMerge/DaySplit.lean` — `splitByLocalDay`

Insights cut an entry at each local midnight before bucketing it by day. Lean
cannot see time zones, so the next local midnight is an abstract function with
one premise: it lies strictly after the instant. `nextLocalMidnight` meets it
in every zone, including those where a DST start skips midnight (Dart resolves
it forward to 01:00; probed under `America/Santiago`, `America/Asuncion`,
`Asia/Beirut` and `America/Havana`), and the Dart loop needs it to terminate.

| Theorem | Claim |
|---|---|
| `split_total` | the segments add up to the range's duration: a 23- or 25-hour day loses or creates nothing |
| `split_in_day` | every segment is non-empty and ends by the boundary after its start |
| `split_covers` | the segments hold exactly the range's instants |
| `union_split` | merging the segments gives back the range |

The glados mirror is in `test/features/insights/logic/time_bucketing_test.dart`.

### `LottiMerge/InputFrontier.lean` — `projectInputFrontier`

An agent's input frontier (ADR 0020): per source, the latest capture or
retraction by `(createdAt, id)`, written by wakes on any device.

| Theorem | Claim |
|---|---|
| `later_comm`, `later_assoc` | the later of two operations is a semilattice join |
| `frontier_perm` | the frontier depends on the operations a device holds, not their arrival order |
| `latest_ge` | the operation the frontier reads ranks at or above every other on its source |
| `stamped_successor_wins` | an operation stamped by `inputFrontierStamp` outranks every operation its wake read, in any log that holds it |
| `unclamped_keeps_source`, `stamped_retracts` | a retraction stamped by a clock behind the capturing device's sorts first and the source stays; stamped, it takes the source out (`decide`) |

The glados mirrors are in `test/features/agents/projection/input_frontier_test.dart`.

## How the bugs were found

The proofs say what must hold; finding where the code broke it took a
simulation as well. A throwaway test let four hosts write and sync one entry
at random, with host-global counters, so every set of versions came from a
history that can happen, then delivered the versions in many orders. Clocks
picked by hand are easy to get wrong in a way that cannot happen, which a
first draft of this work did. Over 4,000 histories: the removed clock
tie-break diverged in 310 with monotone stamps, the content-only deletion key
in 994, and only `(updatedAt, content)` with the `updateMetadata` clamp in
none.

## Residuals

- Change sets (`mergeConcurrentChangeSets`) are not modelled in Lean, and
  `ChangeSetLifecycle.tla` holds a fixed set of items per row, so neither sees
  concurrent appends. Simulation with the real code found two divergences. The
  whole-row fallback when two devices append different items at one index is
  fixed (ADR 0177: items merge by proposal, with a three-way glados property
  over every arrival order). So is the set status (#5236): it kept the greater
  of two closed statuses but re-derived it from the items against an open
  one, which is not associative. Expiry is now sticky and the status otherwise
  derives from the merged items, and the same property varies it. So is
  `resolvedAt`: cleared on an open row, a resolved version merged first with
  an open one and then with a resolver kept an earlier time than another
  arrival order. It is now the latest resolution time, kept on every row and
  never cleared by a write; readers use it only while the set is resolved.

## Proofs and the code

A proof covers the Lean model, not the Dart. Each law is also a glados
property test against the Dart function (`test/classes/task_document_merge_test.dart`,
`test/classes/github/pull_request_order_test.dart`,
`test/utils/time_range_utils_test.dart`,
`test/features/insights/logic/time_bucketing_test.dart`,
`test/features/agents/projection/input_frontier_test.dart`,
`test/database/journal_db_convergence_test.dart`), so a change to the Dart
that breaks a law fails a test even when nobody touches the proof. A change
to modelled code updates the model in the same pull request, as for TLA+.

[`../tla/LEDGER.md`](../tla/LEDGER.md) records what the Lean proofs caught,
in the same table as TLC's findings.
