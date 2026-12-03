import LottiMerge.IntervalUnion

/-!
# Splitting a range at local midnights

A model of `splitByLocalDay` in `lib/features/insights/logic/time_bucketing.dart`.
Lean cannot see Dart's time zones, so local midnight is an abstract function
`next` from an instant to the next boundary, with one premise: the boundary
lies strictly after the instant (`hnext`). `nextLocalMidnight` meets it in
every zone, including those where a DST start skips midnight: `DateTime(y, m,
d + 1)` then resolves forward to 01:00 (probed under `TZ=America/Santiago`,
`America/Asuncion`, `Asia/Beirut` and `America/Havana`). The Dart loop also
needs it to terminate. Proved for every `next` that meets it:

* `split_total`: the segments' durations add up to the range's, so no time is
  created or lost across a 23- or 25-hour day;
* `split_in_day`: every segment is non-empty and ends no later than the
  boundary after its start, so it lies within one local day;
* `split_covers`: the segments hold exactly the range's instants;
* `union_split`: merging the segments gives back the range, which ties the
  split to `mergeOverlappingRanges`.
-/

namespace LottiMerge.IntervalUnion

/-- `splitByLocalDay`: cut `[c, e)` at each boundary `next` names. -/
def split (next : Int → Int) (hnext : ∀ t, t < next t) (c e : Int) : List Iv :=
  if c < e then ⟨c, min (next c) e⟩ :: split next hnext (min (next c) e) e else []
termination_by (e - c).toNat
decreasing_by have := hnext c; omega

theorem split_total (next : Int → Int) (hnext : ∀ t, t < next t) (c e : Int) :
    total (split next hnext c e) = (e - c).toNat := by
  rw [split]
  split
  · have := hnext c
    have ih := split_total next hnext (min (next c) e) e
    simp [total, Iv.len] at ih ⊢
    omega
  · simp [total]; omega
termination_by (e - c).toNat
decreasing_by have := hnext c; omega

theorem split_in_day (next : Int → Int) (hnext : ∀ t, t < next t) (c e : Int) :
    ∀ i ∈ split next hnext c e, i.s < i.e ∧ i.e ≤ next i.s := by
  rw [split]
  split
  · intro i hi
    simp only [List.mem_cons] at hi
    rcases hi with rfl | hi
    · have := hnext c; simp; omega
    · exact split_in_day next hnext (min (next c) e) e i hi
  · intro i hi; simp at hi
termination_by (e - c).toNat
decreasing_by have := hnext c; omega

theorem split_covers (next : Int → Int) (hnext : ∀ t, t < next t) (c e t : Int) :
    covers (split next hnext c e) t ↔ c ≤ t ∧ t < e := by
  rw [split]
  split
  · have := hnext c
    have ih := split_covers next hnext (min (next c) e) e t
    constructor
    · intro ⟨i, hi, ht⟩
      simp only [List.mem_cons] at hi
      rcases hi with rfl | hi
      · simp [Iv.mem] at ht; omega
      · have := ih.1 ⟨i, hi, ht⟩; omega
    · intro ⟨h1, h2⟩
      by_cases hlt : t < min (next c) e
      · exact ⟨_, List.mem_cons_self, h1, hlt⟩
      · obtain ⟨i, hi, ht⟩ := ih.2 ⟨by omega, h2⟩
        exact ⟨i, List.mem_cons_of_mem _ hi, ht⟩
  · constructor
    · intro ⟨_, hi, _⟩; simp at hi
    · intro h; omega
termination_by (e - c).toNat
decreasing_by have := hnext c; omega

theorem union_split (next : Int → Int) (hnext : ∀ t, t < next t) (c e : Int) (h : c < e) :
    union (split next hnext c e) = [⟨c, e⟩] := by
  have hone : union [⟨c, e⟩] = [⟨c, e⟩] := by
    simp [union, nonEmpty, h, run, step]
  rw [← hone]
  apply union_ext
  intro t
  rw [split_covers]
  simp [covers, Iv.mem]

end LottiMerge.IntervalUnion
