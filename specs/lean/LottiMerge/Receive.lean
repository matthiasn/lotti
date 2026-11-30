import LottiMerge.ConcurrentMerge

/-!
# Receiving a version: dominance, then the merge

`JournalDb.updateJournalEntity` does not merge every pair. A version whose
clock dominates the stored one replaces it, one the stored clock dominates
is dropped, and only a concurrent pair is merged (`_mergeConcurrent`). That
mixes two orders: causality, on the clocks, and the merge key.

`receive_eq_merge` proves the two agree, so receiving inherits `converges`,
when every field of a successor is at least its predecessor's in the merge's
own order (`Succeeds`). For the key that means an edit is stamped after what
it edits, which `MetadataService.updateMetadata` guarantees by stamping just
after the previous `updatedAt` when this device's clock is behind. Time here
is the instant a stamp names (`storedInstant`: its components with its
`utcOffset`), which is what the merges and the clamp both compare.
`unstampedSuccessor_diverges` shows the result failing without that.
-/

namespace LottiMerge

variable {N : Type}

theorem join_of_le {a b : Clock N} (h : Le a b) : join a b = b := by
  funext n
  have := h n
  simp only [join]
  cases ha : a n <;> cases hb : b n <;> simp_all [optMax, rank] <;> omega

/-- `b` is a successor of `a` that the merge ranks no lower in any field: a
later or equal key, a shown version no older, a deletion kept (at no later
time), and a clock that holds `a`'s. -/
structure Succeeds (a b : Row N) : Prop where
  clock : Le a.clock b.clock
  key : ¬ KeyLt b.key a.key
  current : optMax a.current b.current = b.current
  deleted : optMin a.deletedAt b.deletedAt = b.deletedAt

theorem keyMax_of_not_lt {a b : Key} (h : ¬ KeyLt b a) : keyMax a b = b := by
  obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b
  unfold keyMax
  by_cases hab : KeyLt (a1, a2, a3) (b1, b2, b3)
  · simp [hab]
  · simp only [hab, ↓reduceIte]
    unfold KeyLt at h hab
    simp only at h hab
    simp only [Prod.mk.injEq]
    refine ⟨?_, ?_, ?_⟩ <;> omega

theorem merge_of_succeeds {a b : Row N} (h : Succeeds a b) : merge a b = b := by
  obtain ⟨k, c, d, cl⟩ := b
  simp only [merge, keyMax_of_not_lt h.key, h.current, h.deleted, join_of_le h.clock]

/-- The receive path, given a test `dom a b` that holds only when `b`'s clock
holds `a`'s (`VectorClock.compare`). -/
def receive (dom : Clock N → Clock N → Bool) (stored v : Row N) : Row N :=
  if dom stored.clock v.clock then v
  else if dom v.clock stored.clock then stored
  else merge stored v

/-- Where every causal successor `Succeeds` its predecessor, receiving is
merging: dominance never disagrees with the merge. -/
theorem receive_eq_merge (dom : Clock N → Clock N → Bool)
    (succ : ∀ a b : Row N, dom a.clock b.clock = true → Succeeds a b)
    (stored v : Row N) : receive dom stored v = merge stored v := by
  unfold receive
  split
  · next h => exact (merge_of_succeeds (succ _ _ h)).symm
  · split
    · next _ h => rw [merge_comm]; exact (merge_of_succeeds (succ _ _ h)).symm
    · rfl

/-- So every device converges on the receive path too. -/
theorem receive_converges (dom : Clock N → Clock N → Bool)
    (succ : ∀ a b : Row N, dom a.clock b.clock = true → Succeeds a b)
    (init : Row N) {l l' : List (Row N)} (p : l.Perm l') :
    l.foldl (receive dom) init = l'.foldl (receive dom) init := by
  have : receive dom = merge := funext fun s => funext fun v => receive_eq_merge dom succ s v
  rw [this]; exact converges init p

/-! ## A successor stamped before what it edits

`A` deletes the entry again (`w0`, `A:3`), `C` syncs that and deletes it
too (`w1`, `A:3,C:1`) on a clock that is behind, and `B` deletes the first
version (`w2`, `A:1,B:1`). The merge is the current one; only the stamp of
`w1` breaks `Succeeds`. -/

/-- `VectorClock.compare` reporting that `b` holds `a`, over three nodes. -/
def domFin3 (a b : Clock (Fin 3)) : Bool :=
  ([0, 1, 2] : List (Fin 3)).all fun n => decide (rank (a n) ≤ rank (b n))

def clockOf (a b c : Option Nat) : Clock (Fin 3)
  | 0 => a
  | 1 => b
  | 2 => c

def w0 : Row (Fin 3) := ⟨(0, 2, 0), none, none, clockOf (some 3) none none⟩
def w1 : Row (Fin 3) := ⟨(0, 1, 1), none, none, clockOf (some 3) none (some 1)⟩
def w2 : Row (Fin 3) := ⟨(0, 1, 2), none, none, clockOf (some 1) (some 1) none⟩

/-- One device keeps `w0`, the other `w2`. -/
theorem unstampedSuccessor_diverges :
    ([w0, w2, w1].foldl (receive domFin3) w0).key ≠
      ([w1, w2, w0].foldl (receive domFin3) w1).key := by
  decide

end LottiMerge
