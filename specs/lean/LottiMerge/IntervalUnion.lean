/-!
# Interval union

A model of `mergeOverlappingRanges` in `lib/utils/time_range_utils.dart`, the
one union of time ranges behind `calculateUnionDuration`, the insights
buckets and the goal time facts. Time is an integer instant; a range
`[s, e)` holds the instants `s ≤ t < e`, so an empty or inverted range holds
none. The Dart drops those, sorts the rest by start, then folds: a range that
starts at or before the last merged end extends it, any other starts a new
one. Proved for every input:

* `union_normal`: the result is sorted, every range non-empty, and each ends
  strictly before the next starts (no overlap, no touching);
* `union_covers`: it holds exactly the instants the input holds;
* `total_le_sum`, `len_le_total`: its duration is at most the sum of the
  input durations and at least the longest one;
* `union_idem`, `union_perm`: merging twice changes nothing, and the input
  order does not matter;
* `run_sorted_eq`: neither does how the sort orders ranges with equal starts,
  so Dart's unstable `List.sort` gives the same result as this stable one.

A duration here is `(e - s).toNat`, so an inverted range counts 0. The Dart
gives it a negative `Duration`; the properties in
`test/utils/time_range_utils_test.dart` compare against the clamped sum.
-/

namespace LottiMerge.IntervalUnion

structure Iv where
  s : Int
  e : Int
  deriving DecidableEq

def Iv.len (i : Iv) : Nat := (i.e - i.s).toNat

def Iv.mem (i : Iv) (t : Int) : Prop := i.s ≤ t ∧ t < i.e

def covers (l : List Iv) (t : Int) : Prop := ∃ i ∈ l, i.mem t

def total (l : List Iv) : Nat := (l.map Iv.len).sum

/-- The fold over sorted ranges, `c` being the range being extended. -/
def step : Iv → List Iv → List Iv
  | c, [] => [c]
  | c, x :: xs => if x.s ≤ c.e then step ⟨c.s, max c.e x.e⟩ xs else c :: step x xs

def run : List Iv → List Iv
  | [] => []
  | x :: xs => step x xs

def nonEmpty (i : Iv) : Bool := decide (i.s < i.e)

def byStart (a b : Iv) : Bool := decide (a.s ≤ b.s)

def union (l : List Iv) : List Iv := run ((l.filter nonEmpty).mergeSort byStart)

/-- Sorted, non-empty, and every range ends strictly before the next starts. -/
def Normal : List Iv → Prop
  | [] => True
  | [a] => a.s < a.e
  | a :: b :: r => a.s < a.e ∧ a.e < b.s ∧ Normal (b :: r)

def Sorted (l : List Iv) : Prop := l.Pairwise (fun a b => a.s ≤ b.s)

/-! ## The fold -/

theorem step_head (c : Iv) (xs : List Iv) : ∃ e r, step c xs = ⟨c.s, e⟩ :: r := by
  induction xs generalizing c with
  | nil => exact ⟨c.e, [], rfl⟩
  | cons x xs ih =>
    unfold step
    split
    · exact ih _
    · exact ⟨c.e, _, rfl⟩

theorem step_normal (c : Iv) (xs : List Iv) (hc : c.s < c.e)
    (hxs : ∀ x ∈ xs, x.s < x.e) : Normal (step c xs) := by
  induction xs generalizing c with
  | nil => exact hc
  | cons x xs ih =>
    unfold step
    split
    · exact ih _ (by simp; omega) (fun y hy => hxs y (by simp [hy]))
    · have hx := ih x (hxs x (by simp)) (fun y hy => hxs y (by simp [hy]))
      obtain ⟨e, r, hr⟩ := step_head x xs
      rw [hr] at hx ⊢
      exact ⟨hc, show c.e < x.s by omega, hx⟩

/-- Every instant of the output is an instant of the input. -/
theorem step_sub (c : Iv) (xs : List Iv) (t : Int) :
    covers (step c xs) t → c.mem t ∨ covers xs t := by
  induction xs generalizing c with
  | nil => intro ⟨i, hi, ht⟩; simp [step] at hi; subst hi; exact .inl ht
  | cons x xs ih =>
    unfold step
    split
    · intro h
      rcases ih _ h with ⟨h1, h2⟩ | ⟨i, hi, ht⟩
      · by_cases hlt : t < c.e
        · exact .inl ⟨h1, hlt⟩
        · exact .inr ⟨x, by simp, by simp at h2; omega, by simp at h2; omega⟩
      · exact .inr ⟨i, by simp [hi], ht⟩
    · intro ⟨i, hi, ht⟩
      simp at hi
      rcases hi with rfl | hi
      · exact .inl ht
      · rcases ih x ⟨i, hi, ht⟩ with h | ⟨j, hj, ht'⟩
        · exact .inr ⟨x, by simp, h⟩
        · exact .inr ⟨j, by simp [hj], ht'⟩

/-- On sorted input, every input range lies inside one output range. -/
theorem step_contains (c : Iv) (xs : List Iv) (hc : ∀ x ∈ xs, c.s ≤ x.s)
    (hs : Sorted xs) : ∀ i ∈ c :: xs, ∃ o ∈ step c xs, o.s ≤ i.s ∧ i.e ≤ o.e := by
  induction xs generalizing c with
  | nil => intro i hi; simp at hi; subst hi; exact ⟨i, by simp [step], by omega, by omega⟩
  | cons x xs ih =>
    have hs' : Sorted xs := (List.pairwise_cons.1 hs).2
    have hx : ∀ y ∈ xs, x.s ≤ y.s := (List.pairwise_cons.1 hs).1
    unfold step
    split
    · have ih' := ih ⟨c.s, max c.e x.e⟩ (fun y hy => hc y (by simp [hy])) hs'
      obtain ⟨o, ho, h1, h2⟩ := ih' ⟨c.s, max c.e x.e⟩ (by simp)
      simp only at h1 h2
      have hcx := hc x (by simp)
      intro i hi
      simp only [List.mem_cons] at hi
      rcases hi with hi | hi | hi
      · subst hi; exact ⟨o, ho, by omega, by omega⟩
      · subst hi; exact ⟨o, ho, by omega, by omega⟩
      · exact ih' i (by simp [hi])
    · intro i hi
      simp at hi
      rcases hi with rfl | hi
      · exact ⟨i, by simp, by omega, by omega⟩
      · obtain ⟨o, ho, h⟩ := ih x hx hs' i (by simpa using hi)
        exact ⟨o, by simp [ho], h⟩

theorem step_total (c : Iv) (xs : List Iv) : total (step c xs) ≤ c.len + total xs := by
  induction xs generalizing c with
  | nil => simp [step, total]
  | cons x xs ih =>
    unfold step
    split
    · have := ih ⟨c.s, max c.e x.e⟩
      simp [total, Iv.len] at this ⊢
      omega
    · have := ih x
      simp [total, Iv.len] at this ⊢
      omega

/-! ## Normal lists are determined by the instants they hold -/

theorem normal_tail {a : Iv} {r : List Iv} (h : Normal (a :: r)) : Normal r := by
  match r, h with
  | [], _ => trivial
  | _ :: _, h => exact h.2.2

theorem normal_lower {a : Iv} {r : List Iv} (h : Normal (a :: r)) (t : Int) :
    covers (a :: r) t → a.s ≤ t := by
  induction r generalizing a with
  | nil => intro ⟨i, hi, ht⟩; simp at hi; subst hi; exact ht.1
  | cons b r ih =>
    intro ⟨i, hi, ht⟩
    simp at hi
    rcases hi with rfl | hi
    · exact ht.1
    · have := ih h.2.2 ⟨i, by simpa using hi, ht⟩
      have := h.1; have := h.2.1
      omega

/-- An instant of the tail lies after the head's end. -/
theorem normal_after {a : Iv} {r : List Iv} (h : Normal (a :: r)) (t : Int) :
    covers r t → a.e < t := by
  match r, h with
  | [], _ => intro ⟨_, hi, _⟩; simp at hi
  | b :: r, h =>
    intro hc
    have := normal_lower h.2.2 t hc
    have := h.2.1
    omega

theorem normal_unique (A B : List Iv) (hA : Normal A) (hB : Normal B)
    (h : ∀ t, covers A t ↔ covers B t) : A = B := by
  induction A generalizing B with
  | nil =>
    match B, hB with
    | [], _ => rfl
    | b :: _, hB =>
      have hb : b.s < b.e := by cases ‹List Iv› <;> simp [Normal] at hB <;> omega
      obtain ⟨_, hi, _⟩ := (h b.s).2 ⟨b, by simp, Int.le_refl _, hb⟩
      simp at hi
  | cons a A ih =>
    match B, hB with
    | [], _ =>
      have ha : a.s < a.e := by cases A <;> simp [Normal] at hA <;> omega
      obtain ⟨_, hi, _⟩ := (h a.s).1 ⟨a, by simp, Int.le_refl _, ha⟩
      simp at hi
    | b :: B, hB =>
      have ha : a.s < a.e := by cases A <;> simp [Normal] at hA <;> omega
      have hb : b.s < b.e := by cases B <;> simp [Normal] at hB <;> omega
      have haB := normal_after hA
      have hbB := normal_after hB
      -- Equal starts: each list's least instant is its head's start.
      have hs : a.s = b.s := by
        have h1 := normal_lower hB a.s ((h a.s).1 ⟨a, by simp, Int.le_refl _, ha⟩)
        have h2 := normal_lower hA b.s ((h b.s).2 ⟨b, by simp, Int.le_refl _, hb⟩)
        omega
      -- Equal ends: the shorter head's end would be held by one list only.
      have he : a.e = b.e := by
        rcases Int.lt_trichotomy a.e b.e with hlt | heq | hlt
        · obtain ⟨i, hi, ht⟩ := (h a.e).2 ⟨b, by simp, by omega, hlt⟩
          simp at hi
          rcases hi with rfl | hi
          · exact absurd ht.2 (by omega)
          · exact absurd (haB a.e ⟨i, hi, ht⟩) (by omega)
        · exact heq
        · obtain ⟨i, hi, ht⟩ := (h b.e).1 ⟨a, by simp, by omega, hlt⟩
          simp at hi
          rcases hi with rfl | hi
          · exact absurd ht.2 (by omega)
          · exact absurd (hbB b.e ⟨i, hi, ht⟩) (by omega)
      have hab : a = b := by cases a; cases b; simp_all
      subst hab
      congr 1
      apply ih B (normal_tail hA) (normal_tail hB)
      intro t
      constructor
      · intro hc
        have ht := haB t hc
        obtain ⟨i, hi, hti⟩ := (h t).1 ⟨_, List.mem_cons_of_mem _ hc.choose_spec.1, hc.choose_spec.2⟩
        simp at hi
        rcases hi with rfl | hi
        · exact absurd hti.2 (by omega)
        · exact ⟨i, hi, hti⟩
      · intro hc
        have ht := hbB t hc
        obtain ⟨i, hi, hti⟩ := (h t).2 ⟨_, List.mem_cons_of_mem _ hc.choose_spec.1, hc.choose_spec.2⟩
        simp at hi
        rcases hi with rfl | hi
        · exact absurd hti.2 (by omega)
        · exact ⟨i, hi, hti⟩

/-! ## The union -/

theorem run_normal (l : List Iv) (h : ∀ x ∈ l, x.s < x.e) : Normal (run l) := by
  cases l with
  | nil => trivial
  | cons x xs => exact step_normal x xs (h x (by simp)) (fun y hy => h y (by simp [hy]))

/-- On sorted input, the fold holds exactly the input's instants. -/
theorem run_covers (l : List Iv) (hs : Sorted l) (t : Int) : covers (run l) t ↔ covers l t := by
  cases l with
  | nil => simp [run, covers]
  | cons x xs =>
    constructor
    · intro h
      rcases step_sub x xs t h with h | ⟨i, hi, ht⟩
      · exact ⟨x, by simp, h⟩
      · exact ⟨i, by simp [hi], ht⟩
    · intro ⟨i, hi, ht⟩
      obtain ⟨o, ho, h1, h2⟩ :=
        step_contains x xs (List.pairwise_cons.1 hs).1 (List.pairwise_cons.1 hs).2 i hi
      exact ⟨o, ho, by simp [Iv.mem] at ht ⊢; omega, by simp [Iv.mem] at ht ⊢; omega⟩

theorem covers_perm {l l' : List Iv} (p : l.Perm l') (t : Int) : covers l t ↔ covers l' t :=
  ⟨fun ⟨i, hi, ht⟩ => ⟨i, p.mem_iff.1 hi, ht⟩, fun ⟨i, hi, ht⟩ => ⟨i, p.mem_iff.2 hi, ht⟩⟩

theorem covers_filter (l : List Iv) (t : Int) : covers (l.filter nonEmpty) t ↔ covers l t := by
  constructor
  · intro ⟨i, hi, ht⟩; exact ⟨i, (List.mem_filter.1 hi).1, ht⟩
  · intro ⟨i, hi, ht⟩
    exact ⟨i, List.mem_filter.2 ⟨hi, by simp [nonEmpty, Iv.mem] at ht ⊢; omega⟩, ht⟩

theorem sorted_input (l : List Iv) : Sorted ((l.filter nonEmpty).mergeSort byStart) := by
  have := List.pairwise_mergeSort (le := byStart)
    (by intro a b c h1 h2; simp [byStart] at *; omega)
    (by intro a b; simp [byStart]; omega) (l.filter nonEmpty)
  exact this.imp (by intro a b h; simpa [byStart] using h)

theorem nonEmpty_input (l : List Iv) : ∀ x ∈ (l.filter nonEmpty).mergeSort byStart, x.s < x.e := by
  intro x hx
  have := List.mem_filter.1 ((List.mergeSort_perm _ _).mem_iff.1 hx)
  simpa [nonEmpty] using this.2

theorem union_normal (l : List Iv) : Normal (union l) := run_normal _ (nonEmpty_input l)

theorem union_covers (l : List Iv) (t : Int) : covers (union l) t ↔ covers l t := by
  rw [union, run_covers _ (sorted_input l), covers_perm (List.mergeSort_perm _ _), covers_filter]

/-- Two inputs that hold the same instants merge to the same list. -/
theorem union_ext (l l' : List Iv) (h : ∀ t, covers l t ↔ covers l' t) : union l = union l' :=
  normal_unique _ _ (union_normal l) (union_normal l')
    (fun t => by rw [union_covers, union_covers, h])

theorem union_idem (l : List Iv) : union (union l) = union l :=
  union_ext _ _ (union_covers l)

theorem union_perm {l l' : List Iv} (p : l.Perm l') : union l = union l' :=
  union_ext _ _ (covers_perm p)

/-- Any sorted arrangement of the non-empty input folds to the same result, so
the stability of the sort does not matter. -/
theorem run_sorted_eq (l ys : List Iv) (p : ys.Perm (l.filter nonEmpty)) (hs : Sorted ys) :
    run ys = union l :=
  normal_unique _ _
    (run_normal _ (fun x hx => by
      simpa [nonEmpty] using (List.mem_filter.1 (p.mem_iff.1 hx)).2))
    (union_normal l)
    (fun t => by rw [run_covers _ hs, covers_perm p, covers_filter, union_covers])

theorem total_le_sum (l : List Iv) : total (union l) ≤ total l := by
  have hrun : ∀ ys, total (run ys) ≤ total ys := by
    intro ys; cases ys with
    | nil => simp [run, total]
    | cons x xs => have := step_total x xs; simp [run, total] at this ⊢; omega
  have hperm : total ((l.filter nonEmpty).mergeSort byStart) = total (l.filter nonEmpty) :=
    ((List.mergeSort_perm _ _).map Iv.len).sum_nat
  have hfilter : ∀ m : List Iv, total (m.filter nonEmpty) ≤ total m := by
    intro m; induction m with
    | nil => simp [total]
    | cons x xs ih =>
      simp only [List.filter_cons]; split <;> simp [total] at ih ⊢ <;> omega
  exact Nat.le_trans (hrun _) (hperm ▸ hfilter l)

theorem len_le_total (l : List Iv) (i : Iv) (hi : i ∈ l) : i.len ≤ total (union l) := by
  by_cases hne : i.s < i.e
  · have hin : i ∈ (l.filter nonEmpty).mergeSort byStart :=
      (List.mergeSort_perm _ _).mem_iff.2 (List.mem_filter.2 ⟨hi, by simpa [nonEmpty] using hne⟩)
    generalize hys : (l.filter nonEmpty).mergeSort byStart = ys at hin
    have hs : Sorted ys := hys ▸ sorted_input l
    unfold union; rw [hys]
    cases ys with
    | nil => simp at hin
    | cons x xs =>
      obtain ⟨o, ho, h1, h2⟩ :=
        step_contains x xs (List.pairwise_cons.1 hs).1 (List.pairwise_cons.1 hs).2 i hin
      have hle : ∀ m : List Iv, o ∈ m → o.len ≤ total m := by
        intro m hm; induction m with
        | nil => simp at hm
        | cons y ys ih =>
          simp at hm
          rcases hm with rfl | hm
          · simp [total]
          · have := ih hm; simp [total] at this ⊢; omega
      have := hle _ ho
      simp [run, Iv.len] at this ⊢
      omega
  · simp [Iv.len]; omega

end LottiMerge.IntervalUnion
