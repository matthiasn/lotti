import LottiMerge.VectorClock

/-!
# Merging concurrent versions of one row

A model of the three merges every device runs on two concurrent versions of
one entry, without sending anything back:

* `mergeConcurrentTaskDocumentVersions` (`lib/classes/task_document_merge.dart`),
* `mergeConcurrentTaskDocumentVersionRows` (same file),
* `mergeConcurrentPullRequestVersions` (`lib/classes/github/pull_request_order.dart`).

Each keeps the rest of the row from the version with the greater `Key`, and
joins four fields on its own: the shown version (`current`), the closings
of a report, the deletion time and the clock. A device stores the merged row and merges the next
version into it, so three devices that receive the same versions in
different orders converge only if the merge is commutative *and*
associative. `converges` proves that for every list of versions, in every
order. `clockKeyTieBreak_diverges` shows the rule this replaced, which broke
a tie by the clock's canonical key, failing for three versions.

## What the model abstracts

A `Key` is `(rank, time, content)` in lexicographic order:

* documents: `(0, updatedAt, content key)`;
* version rows: `(1 if deleted else 0, updatedAt, content key)`;
* pull requests: `(0, observation order, (updatedAt, content key))`.

The content key is `concurrentContentKey`: the row's JSON without the
fields the merge joins, keys sorted. Equal keys therefore mean equal content,
which is why `Key` can stand for the whole rest of the row. A string, an
observation or a pair of them stands here as its position in its order, a
`Nat`; any finite set
of versions maps into `Nat` that way without changing which is greater.
Version rows and pull requests leave `current` at `none` and `closedAs` empty. A version row also
leaves `deletedAt` at `none`: its deletion is part of what it keeps (the
rank, and the deletion time inside the content key), not a joined field.
-/

namespace LottiMerge

/-- `(rank, time, content)`, compared lexicographically. -/
abbrev Key := Nat × Nat × Nat

def KeyLt (a b : Key) : Prop :=
  a.1 < b.1 ∨ (a.1 = b.1 ∧ (a.2.1 < b.2.1 ∨ (a.2.1 = b.2.1 ∧ a.2.2 < b.2.2)))

instance (a b : Key) : Decidable (KeyLt a b) := by unfold KeyLt; infer_instance

/-- The greater key, the first on a tie (`>= 0 ? a : b` in the Dart). -/
def keyMax (a b : Key) : Key := if KeyLt a b then b else a

theorem keyMax_comm (a b : Key) : keyMax a b = keyMax b a := by
  obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b
  by_cases hab : KeyLt (a1, a2, a3) (b1, b2, b3) <;>
    by_cases hba : KeyLt (b1, b2, b3) (a1, a2, a3) <;>
    simp only [keyMax, hab, hba, ↓reduceIte] <;>
    (unfold KeyLt at *; simp only [Prod.mk.injEq] at *; omega)

theorem keyMax_assoc (a b c : Key) : keyMax (keyMax a b) c = keyMax a (keyMax b c) := by
  obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b; obtain ⟨c1, c2, c3⟩ := c
  by_cases hab : KeyLt (a1, a2, a3) (b1, b2, b3) <;>
    by_cases hbc : KeyLt (b1, b2, b3) (c1, c2, c3) <;>
    by_cases hac : KeyLt (a1, a2, a3) (c1, c2, c3) <;>
    simp only [keyMax, hab, hbc, hac, ↓reduceIte] <;>
    (unfold KeyLt at *; simp only [Prod.mk.injEq] at *; omega)

theorem keyMax_idem (a : Key) : keyMax a a = a := by
  unfold keyMax KeyLt; split <;> simp_all

/-- The closings of both sides: for each version the earlier of the two. -/
def earliest {N : Type} (a b : N → Option Nat) : N → Option Nat := fun v => optMin (a v) (b v)

theorem earliest_comm {N : Type} (a b : N → Option Nat) : earliest a b = earliest b a :=
  funext fun v => optMin_comm (a v) (b v)

theorem earliest_assoc {N : Type} (a b c : N → Option Nat) :
    earliest (earliest a b) c = earliest a (earliest b c) :=
  funext fun v => optMin_assoc (a v) (b v) (c v)

theorem earliest_idem {N : Type} (a : N → Option Nat) : earliest a a = a :=
  funext fun v => optMin_idem (a v)

/-- One stored version of a row. -/
structure Row (N : Type) where
  /-- The rest of the row, standing for itself through its key. -/
  key : Key
  /-- The shown version's position in `compareTaskDocumentVersionRefs`;
  `none`, no version, is older than any. -/
  current : Option Nat
  /-- For each version, when the user confirmed it as the final report, if they
  did: every closing stays, and of two for one version the first. The `Nat` is the position of
  the pair of its time and the title it confirmed. `N` names the versions as well as the devices. -/
  closedAs : N → Option Nat
  /-- When the row was deleted (unlinked), if it was. -/
  deletedAt : Option Nat
  clock : Clock N

variable {N : Type}

/-- The merge as it is now: every field is a maximum, a minimum or a join,
so the key of the merged row is the key of the version it kept. -/
def merge (a b : Row N) : Row N where
  key := keyMax a.key b.key
  current := optMax a.current b.current
  closedAs := earliest a.closedAs b.closedAs
  deletedAt := optMin a.deletedAt b.deletedAt
  clock := join a.clock b.clock

theorem merge_comm (a b : Row N) : merge a b = merge b a := by
  simp only [merge, keyMax_comm a.key, optMax_comm a.current,
    earliest_comm a.closedAs, optMin_comm a.deletedAt, join_comm a.clock]

theorem merge_assoc (a b c : Row N) : merge (merge a b) c = merge a (merge b c) := by
  simp only [merge, keyMax_assoc, optMax_assoc, earliest_assoc, optMin_assoc, join_assoc]

theorem merge_idem (a : Row N) : merge a a = a := by
  simp only [merge, keyMax_idem, optMax_idem, earliest_idem, optMin_idem, join_idem]

/-- Merging the same version again changes nothing: a repeated or replayed
delivery is harmless. -/
theorem merge_absorbs (a b : Row N) : merge (merge a b) b = merge a b := by
  rw [merge_assoc, merge_idem]

/-- Every device converges: a device that stored `init` and then received
the versions `l` ends with the same row as one that received them in any
other order `l'`. -/
theorem converges (init : Row N) {l l' : List (Row N)} (p : l.Perm l') :
    l.foldl merge init = l'.foldl merge init :=
  List.Perm.foldl_eq' p (fun x _ y _ => by
    intro z
    rw [merge_assoc, merge_comm x y, ← merge_assoc]) init

/-! ## The rule this replaced

Before, a tie on `(rank, time)` went to the version whose clock had the
greater `VectorClock.canonicalKey` string. The merged row carries the
joined clock, so the next merge compares a key that neither version had, and
the order of arrival decides. Nodes `A`, `B`, `C` are `0`, `1`, `2`.

The versions below are a history that can happen: `A` writes the first
version, `B` and `C` each edit that one (`a` and `c`, in the same second),
and `A` writes four more times without seeing either (`b`). -/

def nodeName : Fin 3 → Char
  | 0 => 'A'
  | 1 => 'B'
  | 2 => 'C'

/-- `VectorClock.canonicalKey`: `node:counter` pairs in node order, joined
by `,`, as characters. -/
def canonicalKey (c : Clock (Fin 3)) : List Char :=
  List.intercalate [','] <| ([0, 1, 2] : List (Fin 3)).filterMap fun n =>
    (c n).map fun k => [nodeName n, ':'] ++ Nat.toDigits 10 k

/-- `String.compareTo` below zero: code unit by code unit, a prefix first. -/
def charsLt : List Char → List Char → Bool
  | [], [] => false
  | [], _ :: _ => true
  | _ :: _, [] => false
  | a :: as, b :: bs =>
    if a.toNat < b.toNat then true
    else if b.toNat < a.toNat then false
    else charsLt as bs

/-- A merge that breaks a `(rank, time)` tie by `older`, otherwise as `merge`. -/
def tieMergeBy (older : Clock (Fin 3) → Clock (Fin 3) → Bool)
    (a b : Row (Fin 3)) : Row (Fin 3) :=
  let tied := a.key.1 = b.key.1 ∧ a.key.2.1 = b.key.2.1
  let kept :=
    if KeyLt (a.key.1, a.key.2.1, 0) (b.key.1, b.key.2.1, 0) then b
    else if tied ∧ older a.clock b.clock then b
    else a
  { kept with
    current := optMax a.current b.current
    closedAs := earliest a.closedAs b.closedAs
    deletedAt := optMin a.deletedAt b.deletedAt
    clock := join a.clock b.clock }

/-- The removed rule: `_clockKey(a).compareTo(_clockKey(b)) >= 0 ? a : b`. -/
def clockKeyTieMerge := tieMergeBy fun a b => charsLt (canonicalKey a) (canonicalKey b)

def versionA : Row (Fin 3) :=
  ⟨(0, 10, 1), none, fun _ => none, none, fun n => if n = 0 ∨ n = 1 then some 1 else none⟩
def versionB : Row (Fin 3) :=
  ⟨(0, 5, 2), none, fun _ => none, none, fun n => if n = 0 then some 5 else none⟩
def versionC : Row (Fin 3) :=
  ⟨(0, 10, 3), none, fun _ => none, none, fun n => if n = 0 ∨ n = 2 then some 1 else none⟩

/-- Two devices end with different content: `B` then `C` keeps `A`'s (the
joined `A:5,B:1` outranks `A:1,C:1`), while `C` then `B` keeps `C`'s
(`A:1,B:1` does not). Their clocks are equal, so no later merge reconciles
them. -/
theorem clockKeyTieBreak_diverges :
    (clockKeyTieMerge (clockKeyTieMerge versionA versionB) versionC).key ≠
      (clockKeyTieMerge (clockKeyTieMerge versionA versionC) versionB).key := by
  decide

/-- Breaking the tie by `compareCanonically` instead would fail the same way,
on the same history with `B` and `C` swapped: any clock-based tie-break reads
the joined clock. -/
def canonTieMerge := tieMergeBy fun a b => canon a b [0, 1, 2] = .lt

theorem canonTieBreak_diverges :
    (canonTieMerge (canonTieMerge versionC versionB) versionA).key ≠
      (canonTieMerge (canonTieMerge versionC versionA) versionB).key := by
  decide

/-- The current merge on the same three versions agrees. -/
theorem contentTieBreak_agrees :
    merge (merge versionA versionB) versionC = merge (merge versionA versionC) versionB := by
  rw [merge_assoc, merge_comm versionB, ← merge_assoc]

end LottiMerge
