/-!
# The agent's input frontier

A model of `projectInputFrontier` (`lib/features/agents/projection/input_frontier.dart`,
ADR 0020): an agent's log holds captures of a source (a `messagePayload`
link naming the content) and retractions of it (a system message), written
by wakes on any device. The frontier keeps, per source, the latest operation
by `(createdAt, id)`: a capture puts its content there, a retraction takes
the source out. The Dart sorts and folds latest-wins; that is the latest
operation per source, which is what is modelled.

Two laws:

* `frontier_perm`: the frontier depends on the set of operations, not on the
  order they arrived in, so every device holding the same log agrees.
* `stamped_successor_wins`: an operation stamped by `inputFrontierStamp`,
  after every operation its wake read, outranks each of them in any log that
  holds it. Without the stamp a device whose clock is behind writes a
  retraction that sorts before the capture it retracts, and the source stays
  on every device (`unclamped_keeps_source`).

## What the model abstracts

An operation's `(createdAt, id)` is `(time, tie)`, both `Nat`: any finite set
of instants and ids maps into `Nat` without changing their order. Ids are
UUIDs, so two operations never share `(time, tie)`; the model breaks a tie on
the rest of the operation instead, which keeps `later` a total order without
that premise. A content digest is a `Nat` as well.
-/

namespace LottiMerge.InputFrontier

/-- A capture (`ref = some digest`) or retraction (`ref = none`) of `entry`. -/
structure Op where
  time : Nat
  tie : Nat
  entry : Nat
  ref : Option Nat
  deriving DecidableEq, Repr

/-- `none` below every digest. -/
def refCode : Option Nat → Nat
  | none => 0
  | some d => d + 1

theorem refCode_inj {a b : Option Nat} (h : refCode a = refCode b) : a = b := by
  cases a <;> cases b <;> simp_all [refCode]

/-- `(time, tie)` first, as the Dart sorts; the rest only orders what the Dart
never sees, two operations with one id. -/
def Lt (a b : Op) : Prop :=
  a.time < b.time ∨ (a.time = b.time ∧ (a.tie < b.tie ∨ (a.tie = b.tie ∧
    (a.entry < b.entry ∨ (a.entry = b.entry ∧ refCode a.ref < refCode b.ref)))))

instance (a b : Op) : Decidable (Lt a b) := by unfold Lt; infer_instance

/-- The later of two operations. -/
def later (a b : Op) : Op := if Lt a b then b else a

theorem op_eq_of_not_lt {a b : Op} (h1 : ¬Lt a b) (h2 : ¬Lt b a) : a = b := by
  obtain ⟨a1, a2, a3, a4⟩ := a
  obtain ⟨b1, b2, b3, b4⟩ := b
  unfold Lt at h1 h2
  simp only at h1 h2
  have h12 : a1 = b1 := by omega
  have h22 : a2 = b2 := by omega
  have h32 : a3 = b3 := by omega
  have h42 : refCode a4 = refCode b4 := by omega
  rw [h12, h22, h32, refCode_inj h42]

theorem lt_trans {a b c : Op} (h1 : Lt a b) (h2 : Lt b c) : Lt a c := by
  unfold Lt at *; omega

theorem lt_asymm {a b : Op} (h : Lt a b) : ¬Lt b a := by
  unfold Lt at *; omega

theorem later_comm (a b : Op) : later a b = later b a := by
  unfold later
  by_cases hab : Lt a b <;> by_cases hba : Lt b a <;> simp only [hab, hba, ↓reduceIte]
  · exact absurd hba (lt_asymm hab)
  · exact op_eq_of_not_lt hab hba

theorem later_assoc (a b c : Op) : later (later a b) c = later a (later b c) := by
  unfold later
  by_cases hab : Lt a b <;> by_cases hbc : Lt b c <;> by_cases hac : Lt a c <;>
    simp only [hab, hbc, hac, ↓reduceIte]
  all_goals first
    | rfl
    | exact absurd (lt_trans hab hbc) hac
    | (exfalso; unfold Lt at *; omega)

/-- One step of the fold for source `e`: keep the later operation on `e`. -/
def step (e : Nat) (acc : Option Op) (o : Op) : Option Op :=
  if o.entry = e then
    match acc with
    | none => some o
    | some p => some (later p o)
  else acc

/-- The latest operation on `e` among `ops`. -/
def latestOn (e : Nat) (ops : List Op) : Option Op := ops.foldl (step e) none

/-- What the frontier holds for `e`: the latest operation's content, or
nothing when it is a retraction or there is none. -/
def frontier (ops : List Op) (e : Nat) : Option Nat := (latestOn e ops).bind Op.ref

/-! ## Every device agrees -/

theorem step_right_comm (e : Nat) (acc : Option Op) (x y : Op) :
    step e (step e acc x) y = step e (step e acc y) x := by
  unfold step
  by_cases hx : x.entry = e <;> by_cases hy : y.entry = e <;> cases acc <;>
    simp only [hx, hy, ↓reduceIte, later_comm x y]
  rw [later_assoc, later_comm x y, ← later_assoc]

/-- The frontier depends on which operations a device holds, not on the
order they arrived in. -/
theorem frontier_perm {l l' : List Op} (p : l.Perm l') (e : Nat) :
    frontier l e = frontier l' e := by
  unfold frontier latestOn
  rw [List.Perm.foldl_eq' p (fun x _ y _ z => step_right_comm e z x y) none]

/-! ## The latest operation outranks every other on its source -/

theorem lt_irrefl (a : Op) : ¬Lt a a := by unfold Lt; omega

theorem not_lt_trans {a b c : Op} (h1 : ¬Lt c b) (h2 : ¬Lt b a) : ¬Lt c a := by
  unfold Lt at *; omega

theorem later_ge_left (a b : Op) : ¬Lt (later a b) a := by
  unfold later; split
  · exact lt_asymm ‹_›
  · exact lt_irrefl a

theorem later_ge_right (a b : Op) : ¬Lt (later a b) b := by
  unfold later; split
  · exact lt_irrefl b
  · intro h; unfold Lt at *; omega

theorem fold_bound (e : Nat) :
    ∀ (L : List Op) (acc : Option Op) (m : Op), L.foldl (step e) acc = some m →
      (∀ a, acc = some a → ¬Lt m a) ∧ (∀ x ∈ L, x.entry = e → ¬Lt m x) := by
  intro L
  induction L with
  | nil =>
    intro acc m h
    simp only [List.foldl] at h
    subst h
    exact ⟨fun _ ha => by cases ha; exact lt_irrefl _, fun _ hx => by cases hx⟩
  | cons y ys ih =>
    intro acc m h
    simp only [List.foldl] at h
    obtain ⟨hacc, hys⟩ := ih _ m h
    have hy : y.entry = e → ∃ a', step e acc y = some a' ∧ ¬Lt a' y := by
      intro hy
      cases acc with
      | none => exact ⟨y, by simp [step, hy], lt_irrefl y⟩
      | some p => exact ⟨later p y, by simp [step, hy], later_ge_right p y⟩
    refine ⟨fun a ha => ?_, fun x hx hxe => ?_⟩
    · subst ha
      by_cases hye : y.entry = e
      · exact not_lt_trans (hacc (later a y) (by simp [step, hye]))
          (later_ge_left a y)
      · exact hacc a (by simp [step, hye])
    · cases hx with
      | head =>
        obtain ⟨a', ha', hle⟩ := hy hxe
        exact not_lt_trans (hacc a' ha') hle
      | tail _ hmem => exact hys x hmem hxe

/-- The operation the frontier reads for `e` ranks at or above every
operation on `e` in the log. -/
theorem latest_ge {L : List Op} {e : Nat} {m x : Op}
    (h : latestOn e L = some m) (hx : x ∈ L) (hxe : x.entry = e) : ¬Lt m x :=
  (fold_bound e L none m h).2 x hx hxe

/-! ## `inputFrontierStamp` -/

/-- `inputFrontierStamp`: the writer's clock `t`, moved past each operation
it read that is not before it. -/
def stamp (t : Nat) (seen : List Op) : Nat :=
  seen.foldl (fun s o => if o.time < s then s else o.time + 1) t

theorem stamp_cons (t : Nat) (o : Op) (os : List Op) :
    stamp t (o :: os) = stamp (if o.time < t then t else o.time + 1) os := rfl

theorem le_stamp : ∀ (seen : List Op) (t : Nat), t ≤ stamp t seen
  | [], _ => Nat.le_refl _
  | o :: os, t => by
    rw [stamp_cons]
    have h := le_stamp os (if o.time < t then t else o.time + 1)
    have h2 : t ≤ (if o.time < t then t else o.time + 1) := by split <;> omega
    omega

theorem lt_stamp : ∀ (seen : List Op) (t : Nat), ∀ o ∈ seen, o.time < stamp t seen
  | [], _, _, h => by cases h
  | p :: ps, t, o, ho => by
    rw [stamp_cons]
    cases ho with
    | head =>
      have h := le_stamp ps (if p.time < t then t else p.time + 1)
      have h2 : p.time < (if p.time < t then t else p.time + 1) := by split <;> omega
      omega
    | tail _ hmem => exact lt_stamp ps _ o hmem

/-- An operation stamped after every operation its wake read decides its
source in any log that holds it: none of those can be the latest. -/
theorem stamped_successor_wins {L seen : List Op} {o p m : Op} {t : Nat}
    (hstamp : o.time = stamp t seen) (hp : p ∈ seen) (ho : o ∈ L)
    (h : latestOn o.entry L = some m) : m ≠ p := by
  intro hmp
  have hlt : p.time < o.time := by rw [hstamp]; exact lt_stamp seen t p hp
  have hge := latest_ge h ho rfl
  rw [hmp] at hge
  exact hge (Or.inl hlt)

/-! ## Without the stamp

Device `A`, its clock a day ahead, captures source `0` with digest `7` at
`10`. Device `B` syncs it, finds the source gone and retracts it at its own
`9`. The fold puts the capture last, and every device keeps the source. -/

def capture : Op := ⟨10, 1, 0, some 7⟩
def behindRetraction : Op := ⟨9, 2, 0, none⟩

theorem unclamped_keeps_source : frontier [capture, behindRetraction] 0 = some 7 := by
  decide

/-- Stamped as `inputFrontierStamp` stamps it, the same retraction takes the
source out. -/
theorem stamped_retracts :
    frontier [capture, { behindRetraction with time := stamp 9 [capture] }] 0 = none := by
  decide

end LottiMerge.InputFrontier
