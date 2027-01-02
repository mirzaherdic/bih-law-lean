import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2515: allowance of a civil servant on a selection commission for work in working hours: a right (civil service law čl. 24 st. 4) vs no right (pay law čl. 39 st. 3)

Zakon o državnoj službi u institucijama Bosne i Hercegovine and Zakon o plaćama i naknadama u institucijama Bosne i
Hercegovine, both the Parliamentary Assembly's unofficial consolidations with the later laws applied in `corpus/`.
Formalized in MH-1878. **Rejected**: the later law prevails.

The provisions.
* Civil service law čl. 24 st. 4: 'Članovi komisije imaju pravo na naknadu za svoj rad koju utvrđuje i isplaćuje Agencija.'
  St. 2: five members, two of them civil servants of the institution, three from the Agency's list of experts.
* Pay law čl. 39 st. 3: 'Članovi upravnih odbora, nadzornih i drugih radnih tijela, koji su zaposleni u institucijama koje se
  finansiraju iz budžeta institucija BiH, Federacije BiH, Republike Srpske, Brčko Distrikta BiH i kantona, izuzimajući
  visokoškolske ustanove, nemaju pravo na naknadu za rad u takvim tijelima koji obavljaju tokom radnog vremena.'

Dates. Čl. 24 st. 4 is the text of 12/02, adopted by 19/02 (in force 2 August 2002); 18/24 inserted st. 6 and left st. 4.
Čl. 39 st. 3 was written by 88/15 (in force 25 November 2015). No clause orders the two: čl. 24 has no reservation, and pay
law čl. 60 tač. a does not list čl. 24.

Priority. The conditions cross. Čl. 24 st. 4 covers every member of these commissions, also an expert no budget institution
employs, and all their work, also outside working hours; čl. 39 st. 3 covers every working body, but only members employed in
budget institutions and only work in working hours. Neither is strictly narrower, so *lex posterior* decides (`settled`).
What is left of čl. 24 st. 4 is the right of the other members and for work outside working hours (`right_remains`).

Readings not taken. (1) Comparing only the part of čl. 24 st. 4 on budget employees in working hours makes it the narrower
rule and the conflict genuine (`genuine_if_split`); st. 4 makes no such split. (2) A selection commission is no 'drugo radno
tijelo': then nothing collides (`no_collision_if_no_working_body`).
-/

namespace BihLaw.Findings.Bih2515

open BihLaw

/-- Work of one member of a body. -/
structure Work where
  /-- A selection commission the Agency appointed (civil service law čl. 24 st. 1). -/
  selectionCommission : Bool
  /-- A management or supervisory board or another working body (pay law čl. 39). -/
  workingBody : Bool
  /-- The member is employed in an institution financed from one of the budgets of čl. 39 st. 3, not a higher education one. -/
  budgetEmployee : Bool
  inWorkingHours : Bool
  deriving Repr

/-- The allowance paid for the work, in fening. -/
abbrev Allowance := Nat

def civilServiceLaw : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24",
    article := "čl. 24 st. 4" }

def payLaw : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article := "čl. 39 st. 3" }

/-- Civil service law čl. 24 st. 4. Condition: work as a member of a selection commission. Allowed: an allowance. -/
def right : Norm Work Allowance :=
  { source := civilServiceLaw
    enacted := 20020802
    scope := fun w => w.selectionCommission = true
    deontic := .permission fun _ a => 0 < a }

/-- Pay law čl. 39 st. 3. Conditions: a working body, a member employed in a budget institution (not in higher education),
work in working hours. Compliant: no allowance. -/
def noRight : Norm Work Allowance :=
  { source := payLaw
    enacted := 20151125
    scope := fun w => w.workingBody = true ∧ w.budgetEmployee = true ∧ w.inWorkingHours = true
    deontic := .duty fun _ a => a = 0 }

/-- A civil servant of a ministry interviews candidates on a working day. -/
def witness : Work :=
  { selectionCommission := true, workingBody := true, budgetEmployee := true, inWorkingHours := true }

/-- The two rules do collide in the witness. -/
theorem collide : Collide right noRight witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, 1, Nat.one_pos,
    fun h => Nat.one_ne_zero h⟩

/-- Čl. 24 st. 4 is not narrower: it also covers work outside working hours. -/
theorem not_narrower : ¬ MoreSpecific right noRight := fun h =>
  Bool.noConfusion (h.1 { witness with inWorkingHours := false } rfl).2.2

/-- Nor is čl. 39 st. 3: it also covers other working bodies. -/
theorem not_narrower' : ¬ MoreSpecific noRight right := fun h =>
  Bool.noConfusion (h.1 { witness with selectionCommission := false } ⟨rfl, rfl, rfl⟩)

/-- *Lex posterior*: the pay law's rule of 2015 prevails and no rule points back. -/
theorem settled : Settled noRight right := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_narrower hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · exact Rank.noConfusion h
    · exact h

theorem not_genuine : ¬ GenuineConflict right noRight :=
  fun ⟨_, hg⟩ => not_genuine_of_settled (Or.inr settled) hg

/-- The right stays, without any collision, for a member no budget institution employs and for work outside working hours. -/
theorem right_remains (w : Work) (h : w.budgetEmployee = false ∨ w.inWorkingHours = false) : ¬ Collide right noRight w := by
  intro ⟨_, ⟨⟨_, hb, hh⟩, _⟩, _⟩
  rcases h with h | h
  · rw [h] at hb; exact Bool.noConfusion hb
  · rw [h] at hh; exact Bool.noConfusion hh

/-- Reading not taken: a selection commission is no working body of čl. 39. -/
theorem no_collision_if_no_working_body (w : Work) (h : w.workingBody = false) : ¬ Collide right noRight w := by
  intro ⟨_, ⟨⟨hw, _⟩, _⟩, _⟩
  rw [h] at hw
  exact Bool.noConfusion hw

/-- Reading not taken: čl. 24 st. 4 compared only for work that čl. 39 st. 3 covers too. -/
def rightSplit : Norm Work Allowance :=
  { right with scope := fun w => w.selectionCommission = true ∧ noRight.scope w }

/-- Then it is strictly narrower and earlier, the rules disagree and the conflict would be genuine. -/
theorem genuine_if_split : GenuineConflict rightSplit noRight :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, collide.2.1, collide.2.2⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2, { witness with selectionCommission := false }, ⟨rfl, rfl, rfl⟩,
        fun h => Bool.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih2515
