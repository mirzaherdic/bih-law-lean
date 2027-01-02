import BihLaw.Defeasible

/-!
# BIH-0567, cross-check (MH-3697): a governing board of 3 to 5 members, and parity of three sides

Županija Posavska, Zakon o predškolskom odgoju i obrazovanju čl. 62 st. 4 (as 6/26 worded it) against čl. 63 st. 1.
Written without opening the first formalization.
-/

namespace BihLaw.Findings.Bih0567CrossCheck

open BihLaw

/-- The founder appoints the Upravno vijeće of a preschool institution (čl. 61 st. 1), public or private (čl. 16): neither
provision distinguishes them. The three sides of čl. 63 st. 1 exist: the parents have founded their council
(čl. 71 st. 1). -/
structure Appointment where
  /-- the day of the appointment, as YYYYMMDD -/
  day : Nat

/-- How many members each of the three sides of čl. 63 st. 1 has. No article gives a seat to anybody else; čl. 62 st. 3
calls them 'subjekti koji čine Upravno vijeće'. -/
structure Board where
  founder : Nat
  parents : Nat
  staff : Nat

def Board.size (b : Board) : Nat := b.founder + b.parents + b.staff

/-- Parity: each side has as many members as each other side. -/
def Board.Parity (b : Board) : Prop := b.founder = b.parents ∧ b.parents = b.staff

def source (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law
    act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj"
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26"
    article := article }

/-- The day 6/26 entered into force (its čl. 22): before it the board had 5 to 7 members. -/
def inForce : Nat := 20260517

/-- Čl. 62 st. 4: 'Upravno vijeće broji 3 do 5 članova čiji mandat traje četiri godine.' The conduct is the number of
members the founder fixes, and the founder may fix any in the range. -/
def size : Norm Appointment Nat :=
  { source := source "čl. 62 st. 4", enacted := inForce, scope := fun a => inForce ≤ a.day
    deontic := .permission fun _ n => 3 ≤ n ∧ n ≤ 5 }

/-- Čl. 63 st. 1: 'Članovi Upravnog vijeća imenuju se prema načelu paritetne zastupljenosti osnivača, vijeća roditelja i
stručnog osoblja predškolske ustanove.' The number must be one a board in parity can have. -/
def parity : Norm Appointment Nat :=
  { source := source "čl. 63 st. 1", enacted := inForce, scope := fun a => inForce ≤ a.day
    deontic := .duty fun _ n => ∃ b : Board, b.size = n ∧ b.Parity }

theorem unsettled : ¬ Settled size parity ∧ ¬ Settled parity size :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A board in parity has a number of members divisible by three. -/
theorem size_of_parity {b : Board} (h : b.Parity) : b.size = 3 * b.staff := by
  have h1 := h.1
  have h2 := h.2
  simp only [Board.size]
  omega

/-- Of the numbers in the range only three can be in parity. -/
theorem parity_only_three {b : Board} (h : b.Parity) (h3 : 3 ≤ b.size) (h5 : b.size ≤ 5) : b.size = 3 := by
  have := size_of_parity h
  omega

/-- A founder appoints a board on 1 September 2026. -/
def witness : Appointment := { day := 20260901 }

theorem witness_day : inForce ≤ witness.day := by decide

/-- **Conflict.** The founder fixes five members. Čl. 62 st. 4 allows it; five cannot be shared equally among the founder,
the parents' council and the professional staff, as čl. 63 st. 1 asks. Four members likewise. -/
theorem conflict : GenuineConflict size parity := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_day, Norm.applies_of_no_exceptions rfl witness_day,
    5, ⟨by decide, by decide⟩, ?_⟩, unsettled⟩
  rintro ⟨b, hs, hp⟩
  have := size_of_parity hp
  omega

/-- The same with four. -/
theorem four_fails : ¬ ∃ b : Board, b.size = 4 ∧ b.Parity := by
  rintro ⟨b, hs, hp⟩
  have := size_of_parity hp
  omega

/-! ## Controls -/

/-- A board of three, one member for each side, keeps both. -/
theorem three_keeps_both : ∃ b : Board, b.size = 3 ∧ b.Parity := ⟨⟨1, 1, 1⟩, rfl, rfl, rfl⟩

/-- 'Prema načelu' read more loosely: no side has over one member more than another. -/
def Board.NearParity (b : Board) : Prop :=
  b.founder ≤ b.parents + 1 ∧ b.founder ≤ b.staff + 1 ∧ b.parents ≤ b.founder + 1 ∧ b.parents ≤ b.staff + 1 ∧
    b.staff ≤ b.founder + 1 ∧ b.staff ≤ b.parents + 1

/-- Under that reading every number in the range can be kept and nothing collides. The article does not say how near is
enough, and 'paritetna' means equal. -/
theorem no_collision_if_near (a : Appointment) :
    ¬ Collide size { parity with deontic := .duty fun _ n => ∃ b : Board, b.size = n ∧ b.NearParity } a := by
  rintro ⟨_, _, n, ⟨h3, h5⟩, hn⟩
  apply hn
  have : n = 3 ∨ n = 4 ∨ n = 5 := by omega
  rcases this with rfl | rfl | rfl
  · exact ⟨⟨1, 1, 1⟩, rfl, by simp [Board.NearParity]⟩
  · exact ⟨⟨2, 1, 1⟩, rfl, by simp [Board.NearParity]⟩
  · exact ⟨⟨2, 2, 1⟩, rfl, by simp [Board.NearParity]⟩

/-- Čl. 62 st. 4 read only as two limits, with no freedom to choose inside them: a board of three keeps both. -/
theorem no_collision_if_only_limits (a : Appointment) :
    ¬ Collide { size with deontic := .duty fun _ n => 3 ≤ n ∧ n ≤ 5 } parity a :=
  fun h => h.2.2 3 ⟨⟨by decide, by decide⟩, three_keeps_both⟩

end BihLaw.Findings.Bih0567CrossCheck
