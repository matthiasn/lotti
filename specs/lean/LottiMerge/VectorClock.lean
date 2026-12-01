/-!
# Vector clocks

A model of `lib/classes/vector_clock.dart`. A clock maps each node to its
counter, or to `none` when the node never wrote. Proved for every clock, not
for a bounded sample:

* `join` (`VectorClock.merge`) is commutative, associative and idempotent;
* it is the least upper bound of the order `compare` decides, in which an
  absent node ranks below every counter, 0 included (ADR 0080);
* `canon` (`VectorClock.compareCanonically`) extends that order: a clock that
  dominates another is also greater canonically.
-/

namespace LottiMerge

/-- The larger of two optional counters; `none` is below every counter.
`VectorClock.merge` reads an absent node as 0 and keeps the node when either
side has it, which is the same thing. -/
def optMax : Option Nat → Option Nat → Option Nat
  | none, y => y
  | x, none => x
  | some a, some b => some (max a b)

/-- The earlier of two optional times, `none` meaning "not yet":
`NotificationMerge.earliestNonNull`. -/
def optMin : Option Nat → Option Nat → Option Nat
  | none, y => y
  | x, none => x
  | some a, some b => some (min a b)

theorem optMax_comm (x y : Option Nat) : optMax x y = optMax y x := by
  cases x <;> cases y <;> simp [optMax] <;> omega

theorem optMax_assoc (x y z : Option Nat) :
    optMax (optMax x y) z = optMax x (optMax y z) := by
  cases x <;> cases y <;> cases z <;> simp [optMax] <;> omega

theorem optMax_idem (x : Option Nat) : optMax x x = x := by
  cases x <;> simp [optMax]

theorem optMin_comm (x y : Option Nat) : optMin x y = optMin y x := by
  cases x <;> cases y <;> simp [optMin] <;> omega

theorem optMin_assoc (x y z : Option Nat) :
    optMin (optMin x y) z = optMin x (optMin y z) := by
  cases x <;> cases y <;> cases z <;> simp [optMin] <;> omega

theorem optMin_idem (x : Option Nat) : optMin x x = x := by
  cases x <;> simp [optMin]

/-- A clock over the nodes `N`. -/
abbrev Clock (N : Type) := N → Option Nat

variable {N : Type}

/-- `VectorClock.merge`: the per-node maximum. -/
def join (a b : Clock N) : Clock N := fun n => optMax (a n) (b n)

theorem join_comm (a b : Clock N) : join a b = join b a :=
  funext fun n => optMax_comm (a n) (b n)

theorem join_assoc (a b c : Clock N) : join (join a b) c = join a (join b c) :=
  funext fun n => optMax_assoc (a n) (b n) (c n)

theorem join_idem (a : Clock N) : join a a = a :=
  funext fun n => optMax_idem (a n)

/-- `VectorClock._rank`, shifted up by one so it stays a `Nat`: an absent node
ranks below counter 0. -/
def rank : Option Nat → Nat
  | none => 0
  | some k => k + 1

theorem rank_optMax (x y : Option Nat) : rank (optMax x y) = max (rank x) (rank y) := by
  cases x <;> cases y <;> simp [optMax, rank] <;> omega

/-- `b` holds everything `a` holds: `compare` returns `b_gt_a` or `equal`. -/
def Le (a b : Clock N) : Prop := ∀ n, rank (a n) ≤ rank (b n)

theorem le_join_left (a b : Clock N) : Le a (join a b) := by
  intro n; simp only [join, rank_optMax]; omega

theorem le_join_right (a b : Clock N) : Le b (join a b) := by
  intro n; simp only [join, rank_optMax]; omega

/-- The join is the *least* clock above both: a merged clock claims no write
that neither side made. -/
theorem join_least {a b c : Clock N} (ha : Le a c) (hb : Le b c) : Le (join a b) c := by
  intro n; simp only [join, rank_optMax]; have := ha n; have := hb n; omega

/-- `compareCanonically` over the nodes `ns`, in their sorted order: the sign
of the first node whose ranks differ. -/
def canon (a b : Clock N) : List N → Ordering
  | [] => .eq
  | n :: ns =>
    if rank (a n) < rank (b n) then .lt
    else if rank (b n) < rank (a n) then .gt
    else canon a b ns

/-- `compareCanonically` extends `compare`: when `b` dominates `a` on every
node of `ns` and differs on one, `b` is greater canonically. -/
theorem canon_extends {a b : Clock N} (ns : List N)
    (hle : ∀ n ∈ ns, rank (a n) ≤ rank (b n))
    (hne : ∃ n ∈ ns, rank (a n) ≠ rank (b n)) : canon a b ns = .lt := by
  induction ns with
  | nil => simp at hne
  | cons m ms ih =>
    have hm := hle m (by simp)
    unfold canon
    by_cases hlt : rank (a m) < rank (b m)
    · simp [hlt]
    · have heq : rank (a m) = rank (b m) := by omega
      have hgt : ¬ rank (b m) < rank (a m) := by omega
      simp only [hlt, hgt, ↓reduceIte]
      apply ih (fun n hn => hle n (by simp [hn]))
      obtain ⟨n, hn, hdiff⟩ := hne
      simp only [List.mem_cons] at hn
      rcases hn with rfl | hn
      · exact absurd heq hdiff
      · exact ⟨n, hn, hdiff⟩

end LottiMerge
