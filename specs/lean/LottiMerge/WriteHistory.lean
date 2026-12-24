import LottiMerge.Receive

/-!
# Every write history is admissible

`receive_converges` (`Receive.lean`) proves that devices receiving versions of
one entry converge in any order, on a premise: within the rows a write history
can produce, every causal successor `Succeeds` its predecessor. This file
discharges that premise for every history, not one example.

## The model

Hosts `N` each hold at most one stored row of the entry and a counter that is
global to the host: other entries' writes advance it too (`tick`). A host
writes by extending the row it holds (`edit`) or, holding none, by creating
one (`create`); either way it spends its next counter on the new version's
own clock entry. Writes are the versions in `W`, with their writer. A host
receives any version or merge of versions (`recv`, `recvNew`) through
`receive`, the journal's dominance-then-merge: backfill and deep backfill
resend a device's stored row, which may already be a merge.

What `edit` asks of the Dart is `WriteFrom`: the new version keeps every other
host's clock entry, is stamped no earlier than what it edits
(`MetadataService.updateMetadata`'s clamp on `editInstant`), shows a version no
older, and keeps a deletion. Nothing else constrains a write: its content, its
time beyond the clamp and its deletion are free.

## The argument

`RLe a b` is the merge's own order, `merge a b = b`. The invariant
(`Inv`) is that a version that holds another's writer's counter ranks at or
above it (`causal`); that a host's stored row ranks at or above every version
it wrote (`own`); and that no clock entry is ahead of its host's counter
(`fresh`), so a new version is never held by an older one. From `causal`,
`adm_key` lifts the order from versions to every merge of them: a row whose
clock holds another's ranks at or above it. That is `Succeeds`
(`succeeds_of_rle`), so `receive_converges` holds in every reachable state
(`reachable_converges`).

`unstampedSuccessor_diverges` (`Receive.lean`) remains the witness that the
clamp is needed: without `WriteFrom.key`, `causal` fails at the first edit
stamped before what it edits.
-/

namespace LottiMerge.WriteHistory

open LottiMerge

variable {N : Type}

/-! ## The merge order -/

/-- `b` ranks at or above `a` in every field the merge reads. -/
def RLe (a b : Row N) : Prop := merge a b = b

theorem rle_refl (a : Row N) : RLe a a := merge_idem a

theorem rle_trans {a b c : Row N} (h1 : RLe a b) (h2 : RLe b c) : RLe a c := by
  unfold RLe at *
  rw [← h2, ← merge_assoc, h1]

theorem rle_merge_left (a b : Row N) : RLe a (merge a b) := by
  unfold RLe; rw [← merge_assoc, merge_idem]

theorem rle_merge_right (a b : Row N) : RLe b (merge a b) := by
  unfold RLe; rw [merge_comm a b, ← merge_assoc, merge_idem]

theorem rle_merge_least {a b c : Row N} (ha : RLe a c) (hb : RLe b c) :
    RLe (merge a b) c := by
  unfold RLe at *; rw [merge_assoc, hb, ha]

theorem keyLt_asymm {a b : Key} (h : KeyLt a b) : ¬KeyLt b a := by
  unfold KeyLt at *; omega

theorem keyLt_irrefl (a : Key) : ¬KeyLt a a := by unfold KeyLt; omega

/-- The merge order is `Succeeds`: what `receive_eq_merge` asks for. -/
theorem succeeds_of_rle {a b : Row N} (h : RLe a b) : Succeeds a b := by
  unfold RLe at h
  have hk := congrArg Row.key h
  have hc := congrArg Row.clock h
  have hcur := congrArg Row.current h
  have hclosed := congrArg Row.closedAs h
  have hdel := congrArg Row.deletedAt h
  simp only [merge] at hk hc hcur hclosed hdel
  refine ⟨fun n => ?_, fun hlt => ?_, hcur, hclosed, hdel⟩
  · have := congrFun hc n
    simp only [join] at this
    rw [← this, rank_optMax]
    omega
  · unfold keyMax at hk
    simp only [show ¬KeyLt a.key b.key from keyLt_asymm hlt, ↓reduceIte] at hk
    rw [hk] at hlt
    exact keyLt_irrefl _ hlt

/-! ## Histories -/

/-- What an edit of the stored row `r` by host `h`, spending counter `c`,
must be: what `MetadataService.updateMetadata` writes. -/
structure WriteFrom (r x : Row N) (h : N) (c : Nat) : Prop where
  own : x.clock h = some c
  rest : ∀ n, n ≠ h → x.clock n = r.clock n
  /-- Stamped no earlier than what it edits: the clamp on `editInstant`. -/
  key : ¬KeyLt x.key r.key
  current : optMax r.current x.current = x.current
  /-- A report keeps every closing through every later write. -/
  closed : earliest r.closedAs x.closedAs = x.closedAs
  deleted : optMin r.deletedAt x.deletedAt = x.deletedAt

/-- A first version, written by host `h` with counter `c`. -/
structure Fresh (x : Row N) (h : N) (c : Nat) : Prop where
  own : x.clock h = some c
  rest : ∀ n, n ≠ h → x.clock n = none

structure St (N : Type) where
  cnt : N → Nat
  store : N → Option (Row N)
  /-- Every version written so far, with its writer. -/
  W : List (Row N × N)

def setAt [DecidableEq N] {α : Type} (f : N → α) (h : N) (v : α) : N → α :=
  fun n => if n = h then v else f n

def bump [DecidableEq N] (cnt : N → Nat) (h : N) : N → Nat := setAt cnt h (cnt h + 1)

/-- The versions of `W` and every merge of them. -/
inductive Adm (W : List (Row N × N)) : Row N → Prop
  | version {v : Row N} {h : N} : (v, h) ∈ W → Adm W v
  | merge {a b : Row N} : Adm W a → Adm W b → Adm W (merge a b)

theorem Adm.mono {W : List (Row N × N)} {a : Row N} (p : Row N × N)
    (h : Adm W a) : Adm (p :: W) a := by
  induction h with
  | version hv => exact .version (List.mem_cons_of_mem _ hv)
  | merge _ _ ha hb => exact .merge ha hb

/-- One step of a history, receiving with the clock test `dom`. -/
inductive Step [DecidableEq N] (dom : Clock N → Clock N → Bool) : St N → St N → Prop
  | edit {s : St N} {h : N} {r x : Row N} (hr : s.store h = some r)
      (hw : WriteFrom r x h (s.cnt h)) :
      Step dom s ⟨bump s.cnt h, setAt s.store h (some x), (x, h) :: s.W⟩
  | create {s : St N} {h : N} {x : Row N} (hr : s.store h = none)
      (hw : Fresh x h (s.cnt h)) :
      Step dom s ⟨bump s.cnt h, setAt s.store h (some x), (x, h) :: s.W⟩
  | recv {s : St N} {g : N} {r u : Row N} (hr : s.store g = some r)
      (hu : Adm s.W u) :
      Step dom s ⟨s.cnt, setAt s.store g (some (receive dom r u)), s.W⟩
  | recvNew {s : St N} {g : N} {u : Row N} (hr : s.store g = none)
      (hu : Adm s.W u) :
      Step dom s ⟨s.cnt, setAt s.store g (some u), s.W⟩
  /-- Another entry's write spends the host's counter. -/
  | tick {s : St N} {h : N} : Step dom s ⟨bump s.cnt h, s.store, s.W⟩

def init (cnt : N → Nat) : St N := ⟨cnt, fun _ => none, []⟩

inductive Reachable [DecidableEq N] (dom : Clock N → Clock N → Bool) : St N → Prop
  | init (cnt : N → Nat) : Reachable dom (init cnt)
  | step {s t : St N} : Reachable dom s → Step dom s t → Reachable dom t

/-! ## From versions to their merges -/

/-- A row of `Adm W` that holds a version's writer counter ranks at or above
the version. -/
theorem adm_above {W : List (Row N × N)}
    (causal : ∀ v h u g, (v, h) ∈ W → (u, g) ∈ W →
      rank (v.clock h) ≤ rank (u.clock h) → RLe v u)
    {b : Row N} (hb : Adm W b) :
    ∀ v h, (v, h) ∈ W → rank (v.clock h) ≤ rank (b.clock h) → RLe v b := by
  induction hb with
  | version hu => exact fun v h hv hle => causal v h _ _ hv hu hle
  | @merge a b _ _ ih1 ih2 =>
    intro v h hv hle
    have : rank ((merge a b).clock h) = max (rank (a.clock h)) (rank (b.clock h)) := by
      simp only [merge, join, rank_optMax]
    rw [this] at hle
    by_cases h1 : rank (v.clock h) ≤ rank (a.clock h)
    · exact rle_trans (ih1 v h hv h1) (rle_merge_left a b)
    · exact rle_trans (ih2 v h hv (by omega)) (rle_merge_right a b)

theorem rank_join (a b : Clock N) (n : N) :
    rank (join a b n) = max (rank (a n)) (rank (b n)) := by
  simp only [join, rank_optMax]

/-- A row of `Adm W` whose clock holds another's ranks at or above it: the
order the receive path reads agrees with the merge's. -/
theorem adm_key {W : List (Row N × N)}
    (causal : ∀ v h u g, (v, h) ∈ W → (u, g) ∈ W →
      rank (v.clock h) ≤ rank (u.clock h) → RLe v u)
    {a b : Row N} (ha : Adm W a) (hb : Adm W b) (hle : Le a.clock b.clock) :
    RLe a b := by
  induction ha with
  | @version v h hv => exact adm_above causal hb v h hv (hle h)
  | @merge a1 a2 _ _ ih1 ih2 =>
    have h1 : Le a1.clock b.clock := fun n => by
      have := hle n
      simp only [merge] at this
      rw [rank_join] at this
      omega
    have h2 : Le a2.clock b.clock := fun n => by
      have := hle n
      simp only [merge] at this
      rw [rank_join] at this
      omega
    exact rle_merge_least (ih1 h1) (ih2 h2)

/-- No clock entry of a merge of versions is ahead of its host's counter. -/
theorem adm_fresh {W : List (Row N × N)} {cnt : N → Nat}
    (fresh : ∀ u g n, (u, g) ∈ W → rank (u.clock n) ≤ cnt n)
    {a : Row N} (ha : Adm W a) (n : N) : rank (a.clock n) ≤ cnt n := by
  induction ha with
  | version hv => exact fresh _ _ n hv
  | merge _ _ ih1 ih2 =>
    simp only [merge]
    rw [rank_join]
    omega

/-! ## The invariant -/

structure Inv (s : St N) : Prop where
  /-- A version that holds another version's writer counter ranks at or
  above it. -/
  causal : ∀ v h u g, (v, h) ∈ s.W → (u, g) ∈ s.W →
    rank (v.clock h) ≤ rank (u.clock h) → RLe v u
  /-- A host's stored row ranks at or above every version it wrote. -/
  own : ∀ v h, (v, h) ∈ s.W → ∃ r, s.store h = some r ∧ RLe v r
  /-- No clock entry is ahead of its host's counter. -/
  fresh : ∀ u g n, (u, g) ∈ s.W → rank (u.clock n) ≤ s.cnt n
  /-- Every stored row is a merge of versions. -/
  stored : ∀ h r, s.store h = some r → Adm s.W r
  /-- A version holds its writer's counter. -/
  signed : ∀ v h, (v, h) ∈ s.W → 0 < rank (v.clock h)

theorem inv_init (cnt : N → Nat) : Inv (init cnt) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> intros <;> simp_all [init]

/-! ## Every step keeps it -/

section Steps

variable [DecidableEq N]

theorem setAt_self {α : Type} (f : N → α) (h : N) (v : α) : setAt f h v h = v := by
  simp [setAt]

theorem setAt_ne {α : Type} (f : N → α) {h n : N} (v : α) (hn : n ≠ h) :
    setAt f h v n = f n := by
  simp [setAt, hn]

theorem le_bump (cnt : N → Nat) (h n : N) : cnt n ≤ bump cnt h n := by
  unfold bump setAt; split <;> simp_all

theorem bump_self (cnt : N → Nat) (h : N) : bump cnt h h = cnt h + 1 := by
  simp [bump, setAt]

theorem bump_ne (cnt : N → Nat) {h n : N} (hn : n ≠ h) : bump cnt h n = cnt n := by
  simp [bump, setAt, hn]

/-- An edit ranks at or above the row it edits. -/
theorem write_rle {r x : Row N} {h : N} {c : Nat} (hw : WriteFrom r x h c)
    (hc : rank (r.clock h) ≤ c) : RLe r x := by
  obtain ⟨k, cur, sl, del, cl⟩ := x
  unfold RLe merge
  simp only [Row.mk.injEq]
  refine ⟨keyMax_of_not_lt hw.key, hw.current, hw.closed, hw.deleted, funext fun n => ?_⟩
  simp only [join]
  by_cases hn : n = h
  · subst hn
    have := hw.own
    simp only at this
    rw [this]
    cases hrc : r.clock n with
    | none => rfl
    | some k' =>
      rw [hrc] at hc
      simp only [rank] at hc
      simp only [optMax, Option.some.injEq]
      omega
  · have := hw.rest n hn
    simp only at this
    rw [this, optMax_idem]

theorem inv_step (dom : Clock N → Clock N → Bool)
    (hdom : ∀ a b, dom a b = true → Le a b) {s t : St N}
    (I : Inv s) (st : Step dom s t) : Inv t := by
  cases st with
  | @edit h r x hr hw =>
    have hra : Adm s.W r := I.stored h r hr
    have hrx : RLe r x := write_rle hw (adm_fresh I.fresh hra h)
    have hxh : rank (x.clock h) = s.cnt h + 1 := by rw [hw.own]; rfl
    refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · intro v h1 u g1 hv hu hle
      dsimp only at *
      simp only [List.mem_cons, Prod.mk.injEq] at hv hu
      rcases hv with ⟨hv1, hv2⟩ | hv <;> rcases hu with ⟨hu1, hu2⟩ | hu <;>
        (try subst v) <;> (try subst h1) <;> (try subst u) <;> (try subst g1)
      · exact rle_refl _
      · have := I.fresh u g1 h hu; omega
      · by_cases hh : h1 = h
        · subst hh
          obtain ⟨r', hr', hvr⟩ := I.own v h1 hv
          rw [hr] at hr'; cases hr'
          exact rle_trans hvr hrx
        · rw [hw.rest h1 hh] at hle
          exact rle_trans (adm_above I.causal hra v h1 hv hle) hrx
      · exact I.causal v h1 u g1 hv hu hle
    · intro v h1 hv
      dsimp only at *
      simp only [List.mem_cons, Prod.mk.injEq] at hv
      rcases hv with ⟨hv1, hv2⟩ | hv
      · subst v; subst h1; exact ⟨x, setAt_self _ _ _, rle_refl _⟩
      · by_cases hh : h1 = h
        · subst hh
          obtain ⟨r', hr', hvr⟩ := I.own v h1 hv
          rw [hr] at hr'; cases hr'
          exact ⟨x, setAt_self _ _ _, rle_trans hvr hrx⟩
        · obtain ⟨r', hr', hvr⟩ := I.own v h1 hv
          exact ⟨r', by rw [setAt_ne _ _ hh]; exact hr', hvr⟩
    · intro u g n hu
      dsimp only at *
      simp only [List.mem_cons, Prod.mk.injEq] at hu
      rcases hu with ⟨hu1, hu2⟩ | hu
      · subst u; subst g
        by_cases hn : n = h
        · subst hn; rw [hxh, bump_self]; exact Nat.le_refl _
        · rw [hw.rest n hn, bump_ne _ hn]
          exact adm_fresh I.fresh hra n
      · exact Nat.le_trans (I.fresh u g n hu) (le_bump _ _ _)
    · intro h1 r1 hs
      dsimp only at *
      by_cases hh : h1 = h
      · subst hh
        rw [setAt_self] at hs; cases hs
        exact .version (List.mem_cons_self ..)
      · rw [setAt_ne _ _ hh] at hs
        exact (I.stored h1 r1 hs).mono _
    · intro v h1 hv
      dsimp only at *
      simp only [List.mem_cons, Prod.mk.injEq] at hv
      rcases hv with ⟨hv1, hv2⟩ | hv
      · subst v; subst h1; rw [hxh]; omega
      · exact I.signed v h1 hv
  | @create h x hr hw =>
    have hxh : rank (x.clock h) = s.cnt h + 1 := by rw [hw.own]; rfl
    refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · intro v h1 u g1 hv hu hle
      dsimp only at *
      simp only [List.mem_cons, Prod.mk.injEq] at hv hu
      rcases hv with ⟨hv1, hv2⟩ | hv <;> rcases hu with ⟨hu1, hu2⟩ | hu <;>
        (try subst v) <;> (try subst h1) <;> (try subst u) <;> (try subst g1)
      · exact rle_refl _
      · have := I.fresh u g1 h hu; omega
      · by_cases hh : h1 = h
        · subst hh
          obtain ⟨r', hr', _⟩ := I.own v h1 hv
          rw [hr] at hr'; cases hr'
        · have h0 : rank (x.clock h1) = 0 := by rw [hw.rest h1 hh]; rfl
          have := I.signed v h1 hv
          omega
      · exact I.causal v h1 u g1 hv hu hle
    · intro v h1 hv
      dsimp only at *
      simp only [List.mem_cons, Prod.mk.injEq] at hv
      rcases hv with ⟨hv1, hv2⟩ | hv
      · subst v; subst h1; exact ⟨x, setAt_self _ _ _, rle_refl _⟩
      · by_cases hh : h1 = h
        · subst hh
          obtain ⟨r', hr', _⟩ := I.own v h1 hv
          rw [hr] at hr'; cases hr'
        · obtain ⟨r', hr', hvr⟩ := I.own v h1 hv
          exact ⟨r', by rw [setAt_ne _ _ hh]; exact hr', hvr⟩
    · intro u g n hu
      dsimp only at *
      simp only [List.mem_cons, Prod.mk.injEq] at hu
      rcases hu with ⟨hu1, hu2⟩ | hu
      · subst u; subst g
        by_cases hn : n = h
        · subst hn; rw [hxh, bump_self]; exact Nat.le_refl _
        · rw [hw.rest n hn]; simp [rank]
      · exact Nat.le_trans (I.fresh u g n hu) (le_bump _ _ _)
    · intro h1 r1 hs
      dsimp only at *
      by_cases hh : h1 = h
      · subst hh
        rw [setAt_self] at hs; cases hs
        exact .version (List.mem_cons_self ..)
      · rw [setAt_ne _ _ hh] at hs
        exact (I.stored h1 r1 hs).mono _
    · intro v h1 hv
      dsimp only at *
      simp only [List.mem_cons, Prod.mk.injEq] at hv
      rcases hv with ⟨hv1, hv2⟩ | hv
      · subst v; subst h1; rw [hxh]; omega
      · exact I.signed v h1 hv
  | @recv g r u hr hu =>
    have hra : Adm s.W r := I.stored g r hr
    have hm : receive dom r u = merge r u :=
      receive_eq_merge dom (Adm s.W)
        (fun a b ha hb hd => succeeds_of_rle (adm_key I.causal ha hb (hdom _ _ hd)))
        hra hu
    refine ⟨I.causal, ?_, I.fresh, ?_, I.signed⟩
    · intro v h1 hv
      dsimp only at *
      by_cases hh : h1 = g
      · subst hh
        obtain ⟨r', hr', hvr⟩ := I.own v h1 hv
        rw [hr] at hr'; cases hr'
        exact ⟨_, setAt_self _ _ _, by rw [hm]; exact rle_trans hvr (rle_merge_left _ _)⟩
      · obtain ⟨r', hr', hvr⟩ := I.own v h1 hv
        exact ⟨r', by rw [setAt_ne _ _ hh]; exact hr', hvr⟩
    · intro h1 r1 hs
      dsimp only at *
      by_cases hh : h1 = g
      · subst hh
        rw [setAt_self] at hs; cases hs
        rw [hm]; exact .merge hra hu
      · rw [setAt_ne _ _ hh] at hs
        exact I.stored h1 r1 hs
  | @recvNew g u hr hu =>
    refine ⟨I.causal, ?_, I.fresh, ?_, I.signed⟩
    · intro v h1 hv
      dsimp only at *
      by_cases hh : h1 = g
      · subst hh
        obtain ⟨r', hr', _⟩ := I.own v h1 hv
        rw [hr] at hr'; cases hr'
      · obtain ⟨r', hr', hvr⟩ := I.own v h1 hv
        exact ⟨r', by rw [setAt_ne _ _ hh]; exact hr', hvr⟩
    · intro h1 r1 hs
      dsimp only at *
      by_cases hh : h1 = g
      · subst hh
        rw [setAt_self] at hs; cases hs
        exact hu
      · rw [setAt_ne _ _ hh] at hs
        exact I.stored h1 r1 hs
  | @tick h =>
    exact ⟨I.causal, I.own, fun u g n hu => Nat.le_trans (I.fresh u g n hu) (le_bump _ _ _),
      I.stored, I.signed⟩

theorem reachable_inv (dom : Clock N → Clock N → Bool)
    (hdom : ∀ a b, dom a b = true → Le a b) {s : St N} (hs : Reachable dom s) :
    Inv s := by
  induction hs with
  | init cnt => exact inv_init cnt
  | step _ st ih => exact inv_step dom hdom ih st

/-! ## Convergence in every reachable state -/

/-- In every state a history can reach, the rows it can produce meet
`receive_eq_merge`'s premise: a row whose clock dominates another's
`Succeeds` it. -/
theorem reachable_succeeds (dom : Clock N → Clock N → Bool)
    (hdom : ∀ a b, dom a b = true → Le a b) {s : St N} (hs : Reachable dom s)
    {a b : Row N} (ha : Adm s.W a) (hb : Adm s.W b) (hd : dom a.clock b.clock = true) :
    Succeeds a b :=
  succeeds_of_rle (adm_key (reachable_inv dom hdom hs).causal ha hb (hdom _ _ hd))

/-- `receive_converges` without its premises: a device that holds a row of
any reachable history and receives that history's versions converges with
every other device receiving them, in any order. -/
theorem reachable_converges (dom : Clock N → Clock N → Bool)
    (hdom : ∀ a b, dom a b = true → Le a b) {s : St N} (hs : Reachable dom s)
    {init : Row N} (hi : Adm s.W init) {l l' : List (Row N)}
    (hl : ∀ x ∈ l, Adm s.W x) (p : l.Perm l') :
    l.foldl (receive dom) init = l'.foldl (receive dom) init :=
  receive_converges dom (Adm s.W)
    (fun _ _ ha hb hd => reachable_succeeds dom hdom hs ha hb hd)
    (fun _ _ ha hb => .merge ha hb) init hi hl p

end Steps

end LottiMerge.WriteHistory
