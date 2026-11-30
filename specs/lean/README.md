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
`mergeConcurrentTaskDocumentVersionRows` and
`mergeConcurrentPullRequestVersions`: the rest of the row from the version
with the greater key `(rank, time, content)`, and the shown version, the
deletion time and the clock joined field by field.

| Theorem | Claim |
|---|---|
| `merge_comm`, `merge_assoc`, `merge_idem`, `merge_absorbs` | the merge is a semilattice join |
| `converges` | any permutation of the same versions, merged one by one into the stored row, gives the same row: every device converges |
| `clockKeyTieBreak_diverges` | the previous rule, a tie broken by the clock's `canonicalKey` string, gives two devices different content under one clock, for three versions from a history that can happen |
| `canonTieBreak_diverges` | breaking the tie by `compareCanonically` instead fails the same way: any clock-based tie-break reads the joined clock |

The model's assumptions are in the file's header. The one the code must keep
is that the key is read from fields the merge does not change: the content
key (`concurrentContentKey`) leaves out exactly the joined fields.

## Proofs and the code

A proof covers the Lean model, not the Dart. Each law is also a glados
property test against the Dart function (`test/classes/task_document_merge_test.dart`,
`test/classes/github/pull_request_order_test.dart`), so a change to the Dart
that breaks a law fails a test even when nobody touches the proof. A change
to modelled code updates the model in the same pull request, as for TLA+.

[`../tla/LEDGER.md`](../tla/LEDGER.md) records what the Lean proofs caught,
in the same table as TLC's findings.
