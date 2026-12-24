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
is the instant a stamp names (`editInstant`: its components with its
`utcOffset`, none read as UTC), which the merges and the clamp both compare.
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
later or equal key, a shown version no older, closings and a deletion kept (at no
later time), and a clock that holds `a`'s. -/
structure Succeeds (a b : Row N) : Prop where
  clock : Le a.clock b.clock
  key : ¬ KeyLt b.key a.key
  current : optMax a.current b.current = b.current
  closed : earliest a.closedAs b.closedAs = b.closedAs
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
  obtain ⟨k, c, s, d, cl⟩ := b
  simp only [merge, keyMax_of_not_lt h.key, h.current, h.closed, h.deleted, join_of_le h.clock]

/-- The receive path, given a test `dom a b` that holds only when `b`'s clock
holds `a`'s (`VectorClock.compare`). -/
def receive (dom : Clock N → Clock N → Bool) (stored v : Row N) : Row N :=
  if dom stored.clock v.clock then v
  else if dom v.clock stored.clock then stored
  else merge stored v

/-- Within a set of rows `adm` (the versions a write history can produce, and
their merges), where every causal successor `Succeeds` its predecessor,
receiving is merging: dominance never disagrees with the merge. The premise
is about `adm`, not every row: `dom` reads only clocks, so over all rows it
could not hold. -/
theorem receive_eq_merge (dom : Clock N → Clock N → Bool) (adm : Row N → Prop)
    (succ : ∀ a b, adm a → adm b → dom a.clock b.clock = true → Succeeds a b)
    {stored v : Row N} (hs : adm stored) (hv : adm v) :
    receive dom stored v = merge stored v := by
  unfold receive
  split
  · next h => exact (merge_of_succeeds (succ _ _ hs hv h)).symm
  · split
    · next _ h => rw [merge_comm]; exact (merge_of_succeeds (succ _ _ hv hs h)).symm
    · rfl

theorem foldl_receive_eq_merge (dom : Clock N → Clock N → Bool) (adm : Row N → Prop)
    (succ : ∀ a b, adm a → adm b → dom a.clock b.clock = true → Succeeds a b)
    (closed : ∀ a b, adm a → adm b → adm (merge a b)) :
    ∀ (l : List (Row N)) (init : Row N), adm init → (∀ x ∈ l, adm x) →
      l.foldl (receive dom) init = l.foldl merge init
  | [], _, _, _ => rfl
  | x :: xs, init, hi, hl => by
    have hx := hl x (by simp)
    simp only [List.foldl, receive_eq_merge dom adm succ hi hx]
    exact foldl_receive_eq_merge dom adm succ closed xs _ (closed _ _ hi hx)
      (fun y hy => hl y (by simp [hy]))

/-- So, if the merge keeps a row in `adm`, every device that starts from an
admissible row and receives admissible versions converges, in any order. -/
theorem receive_converges (dom : Clock N → Clock N → Bool) (adm : Row N → Prop)
    (succ : ∀ a b, adm a → adm b → dom a.clock b.clock = true → Succeeds a b)
    (closed : ∀ a b, adm a → adm b → adm (merge a b))
    (init : Row N) (hi : adm init) {l l' : List (Row N)} (hl : ∀ x ∈ l, adm x)
    (p : l.Perm l') :
    l.foldl (receive dom) init = l'.foldl (receive dom) init := by
  rw [foldl_receive_eq_merge dom adm succ closed l init hi hl,
    foldl_receive_eq_merge dom adm succ closed l' init hi
      (fun x hx => hl x (p.mem_iff.mpr hx))]
  exact converges init p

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

def w0 : Row (Fin 3) := ⟨(0, 2, 0), none, fun _ => none, none, clockOf (some 3) none none⟩
def w1 : Row (Fin 3) := ⟨(0, 1, 1), none, fun _ => none, none, clockOf (some 3) none (some 1)⟩
def w2 : Row (Fin 3) := ⟨(0, 1, 2), none, fun _ => none, none, clockOf (some 1) (some 1) none⟩

/-- One device keeps `w0`, the other `w2`: `w1` dominates `w0` but ranks
below it, so these rows lie outside any `adm` the theorems accept. -/
theorem unstampedSuccessor_diverges :
    ([w0, w2, w1].foldl (receive domFin3) w0).key ≠
      ([w1, w2, w0].foldl (receive domFin3) w1).key := by
  decide

/-! ## The premise holds for a real history

The same history with `w1` stamped after `w0`, as `updateMetadata` stamps
it. Its versions and every merge of them form an `adm` that meets both
premises, checked by `decide`, so the theorems above are not vacuous. -/

def w1Stamped : Row (Fin 3) := ⟨(0, 3, 1), none, fun _ => none, none, clockOf (some 3) none (some 1)⟩

/-- The versions and every merge of them. -/
def stampedRows : List (Row (Fin 3)) :=
  [w0, w1Stamped, w2, merge w0 w1Stamped, merge w0 w2, merge w1Stamped w2,
    merge (merge w0 w1Stamped) w2]

/-- Equal fields, closings and clocks compared one by one: decidable, unlike `=` on rows
that hold functions. -/
def SameRow (x r : Row (Fin 3)) : Prop :=
  x.key = r.key ∧ x.current = r.current ∧ x.deletedAt = r.deletedAt ∧
    (∀ n, x.closedAs n = r.closedAs n) ∧ ∀ n, x.clock n = r.clock n

instance (x r : Row (Fin 3)) : Decidable (SameRow x r) := by
  unfold SameRow; infer_instance

theorem SameRow.eq {x r : Row (Fin 3)} (h : SameRow x r) : x = r := by
  obtain ⟨k, c, s, d, cl⟩ := x; obtain ⟨k', c', s', d', cl'⟩ := r
  obtain ⟨hk, hc, hd, hs, hcl⟩ := h
  simp only at hk hc hd hs hcl
  subst hk hc hd
  rw [funext hs, funext hcl]

instance (a b : Clock (Fin 3)) : Decidable (Le a b) := by
  unfold Le; infer_instance

instance (a b : Row (Fin 3)) : Decidable (Succeeds a b) :=
  decidable_of_iff
    (Le a.clock b.clock ∧ ¬ KeyLt b.key a.key ∧
      optMax a.current b.current = b.current ∧
      (∀ n, earliest a.closedAs b.closedAs n = b.closedAs n) ∧
      optMin a.deletedAt b.deletedAt = b.deletedAt)
    ⟨fun ⟨h1, h2, h3, h4, h5⟩ => ⟨h1, h2, h3, funext h4, h5⟩,
      fun h => ⟨h.1, h.2, h.3, congrFun h.4, h.5⟩⟩

/-- A row of the stamped history. -/
def Stamped (r : Row (Fin 3)) : Prop := ∃ x ∈ stampedRows, SameRow x r

theorem stamped_mem {r : Row (Fin 3)} (h : Stamped r) : r ∈ stampedRows := by
  obtain ⟨x, hx, hs⟩ := h; rw [← hs.eq]; exact hx

theorem stamped_succ_rows :
    ∀ a ∈ stampedRows, ∀ b ∈ stampedRows,
      domFin3 a.clock b.clock = true → Succeeds a b := by
  decide

theorem stamped_closed_rows :
    ∀ a ∈ stampedRows, ∀ b ∈ stampedRows, ∃ x ∈ stampedRows, SameRow x (merge a b) := by
  decide

/-- Both premises hold on the stamped history, so it converges by
`receive_converges`: in any order, from any of its rows. -/
theorem stampedSuccessor_converges (init : Row (Fin 3)) (hi : init ∈ stampedRows)
    {l l' : List (Row (Fin 3))} (hl : ∀ x ∈ l, x ∈ stampedRows) (p : l.Perm l') :
    l.foldl (receive domFin3) init = l'.foldl (receive domFin3) init :=
  receive_converges domFin3 Stamped
    (fun a b ha hb => stamped_succ_rows a (stamped_mem ha) b (stamped_mem hb))
    (fun a b ha hb => stamped_closed_rows a (stamped_mem ha) b (stamped_mem hb))
    init ⟨init, hi, by unfold SameRow; simp⟩
    (fun x hx => ⟨x, hl x hx, by unfold SameRow; simp⟩) p

end LottiMerge
