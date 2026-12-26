import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-2487: the register of employees due 'u roku od dvije godine od dana stupanja na snagu ovog zakona' (state Zakon o državnoj službi čl. 62a st. 8), a period that ended before the article was written

Zakon o državnoj službi u institucijama Bosne i Hercegovine (Službeni glasnik BiH 12/02, 19/02 to 18/24; an unofficial consolidation to
93/17, with 18/24 applied in `corpus/`). Formalized in MH-1858, on the shape of BIH-0409 and BIH-0534.

* Čl. 62a st. 1: 'Registar zaposlenih predstavlja kadrovsku evidenciju zaposlenih koju vodi Agencija u saradnji s institucijama …'
* Čl. 62a st. 8: 'Registar zaposlenih bit će uspostavljen najkasnije u roku od dvije godine od dana stupanja na snagu ovog zakona.'
* Čl. 70: 'Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u "Službenom glasniku BiH".'

Čl. 62a was inserted by 18/24 čl. 18, published on 15 March 2024 and in force on the eighth day after publication (its čl. 19).
19/02, the act's text as the Parliamentary Assembly adopted it, was published on 25 July 2002 (`meta.json`, `published`).

**The reading.** Inside the act, 'ovaj zakon' is the act the article stands in, whose entry into force čl. 70 fixes (`Reading.act`): the
two years ended on 2 August 2004. Counted from the entry into force of 18/24 (`Reading.amendingLaw`), which is plainly what was meant, they
ended on 23 March 2026 and the duty could be met. The finding rests on the first reading. Counting from the High Representative's
earlier text (12/02) would only move the end back.
-/

namespace BihLaw.Findings.Bih2487

open BihLaw
open BihLaw.Findings.Bih0409 (plusMonths not_between Reading)

/-- 19/02: published on 25 July 2002, in force on the eighth day (čl. 70). -/
def published19 : Date := ⟨2002, 7, 25⟩
def inForce19 : Date := published19.addDays 8
theorem inForce19_eq : inForce19 = ⟨2002, 8, 2⟩ := by decide +kernel

/-- 18/24: published on 15 March 2024, in force on the eighth day after publication (its čl. 19). -/
def published18 : Date := ⟨2024, 3, 15⟩
def inForce18 : Date := published18.addDays 8
theorem inForce18_eq : inForce18 = ⟨2024, 3, 23⟩ := by decide +kernel

def start : Reading → Date
  | .act => inForce19
  | .amendingLaw => inForce18

/-- The last day of the two years. -/
def deadline (r : Reading) : Date := plusMonths (start r) 24

theorem deadline_act : deadline .act = ⟨2004, 8, 2⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2026, 3, 23⟩ := by decide +kernel

/-- The body that keeps the register, as čl. 62a finds it on the day it comes into force. -/
structure Situation where
  /-- the addressee is the Agency for Civil Service, which keeps the register with the institutions (st. 1) -/
  agency : Bool
  /-- a register such as čl. 62a describes exists already on that day -/
  registerExists : Bool

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24",
    article }

/-- Čl. 62a st. 8 (quoted above; 'bit će uspostavljen', the future of the transitional provisions, states a duty).

Condition encoded: the addressee. The Council of Ministers' regulation of st. 7 is a step on the way, not a condition; leaving it out only
helps compliance. No exception is written elsewhere.

Complying (conduct: the day the register is set up): a register that exists already needs nothing, whenever it was set up; otherwise it is
set up on a calendar day not before čl. 62a came into force and no later than the last day of the two years. An Agency that has no
register on 23 March 2024 can only set it up from then on. -/
def registerIn (r : Reading) : Norm Situation Date :=
  { source := src "čl. 62a st. 8",
    enacted := 20240323,
    scope := fun s => s.agency = true,
    deontic := .duty fun s d => s.registerExists = true ∨ (d.Valid ∧ d ≤ deadline r ∧ inForce18 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def register : Norm Situation Date := registerIn .act

/-- The witness: the Agency on 23 March 2024 without a register of employees. -/
def witness : Situation := { agency := true, registerExists := false }

/-- The duty governs the witness; the register would have to be set up by 2 August 2004 and not before 23 March 2024. -/
theorem defect : ImpossibleDuty register := by
  refine ⟨witness, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := inForce18) (by decide +kernel) ⟨h1, h2⟩

/-- The period had ended even before 18/24 was published. -/
theorem ended_before_publication : deadline .act < published18 := by decide +kernel

/-- Control: counted from the entry into force of 18/24 the duty can be met, for instance on 1 June 2025. -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (registerIn .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := registerIn .amendingLaw) rfl
    fun _ _ => ⟨⟨2025, 6, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih2487
