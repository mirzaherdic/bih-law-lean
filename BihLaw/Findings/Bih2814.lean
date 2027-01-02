import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-2814: the decision on lawful interception due 'u roku od mjesec dana od dana stupanja na snagu ovog zakona' (state Zakon o komunikacijama čl. 4 st. 4), a month that ended before the paragraph was written

Zakon o komunikacijama (Službeni glasnik BiH 31/03, 75/06, 32/10, 98/12; consolidated by the project in `corpus/`). Formalized in MH-2001,
on the shape of BIH-0534 and BIH-2487.

* Čl. 4 st. 3, second sentence: 'Posebne obaveze tih lica u pogledu osiguravanja kapaciteta koji će omogućiti ovlaštenim agencijama da vrše
  zakonito presretanje telekomunikacija te kapaciteta za čuvanje i osiguravanje telekomunikacionih podataka propisuje svojom odlukom Vijeće
  ministara Bosne i Hercegovine, na prijedlog Ministarstva sigurnosti.'
* Čl. 4 st. 4: 'Vijeće ministara Bosne i Hercegovine će odluku iz stava 3. ovog člana donijeti u roku od mjesec dana od dana stupanja na snagu
  ovog zakona.'
* Čl. 50 st. 1: 'Ovaj zakon stupa na snagu osam dana nakon objavljivanja u "Službenom glasniku BiH".'

31/03 was published on 21 October 2003 (`meta.json`, `published`). St. 3 and 4 were inserted by 75/06 čl. 1, published on 19 September 2006
(act list of the gazette) and in force on the eighth day after publication (its čl. 2, read in MH-1660), which sets no period of its own.

**The reading.** Inside the act, 'ovaj zakon' is the act the paragraph stands in, whose entry into force čl. 50 fixes (`Reading.act`): the month
ended on 29 November 2003. Counted from the entry into force of 75/06 (`Reading.amendingLaw`), which is plainly what was meant, it ended on
27 October 2006 and the duty could be met. The finding rests on the first reading.
-/

namespace BihLaw.Findings.Bih2814

open BihLaw
open BihLaw.Findings.Bih0409 (plusMonths not_between Reading)

/-- 31/03: published on 21 October 2003, in force eight days after publication (čl. 50 st. 1). -/
def published31 : Date := ⟨2003, 10, 21⟩
def inForce31 : Date := published31.addDays 8
theorem inForce31_eq : inForce31 = ⟨2003, 10, 29⟩ := by decide +kernel

/-- 75/06: published on 19 September 2006, in force on the eighth day after publication (its čl. 2). -/
def published75 : Date := ⟨2006, 9, 19⟩
def inForce75 : Date := published75.addDays 8
theorem inForce75_eq : inForce75 = ⟨2006, 9, 27⟩ := by decide +kernel

def start : Reading → Date
  | .act => inForce31
  | .amendingLaw => inForce75

/-- The last day of the month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 1

theorem deadline_act : deadline .act = ⟨2003, 11, 29⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2006, 10, 27⟩ := by decide +kernel

/-- A body on a day. -/
structure Situation where
  /-- the addressee is the Council of Ministers of BiH -/
  council : Bool
  /-- the day of the situation -/
  day : Date
  /-- a decision such as čl. 4 st. 3 describes existed already when the paragraph came into force -/
  hasDecision : Bool

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o komunikacijama",
    gazette := "Službeni glasnik BiH 31/03, 75/06, 32/10, 98/12", article }

/-- Čl. 4 st. 4 (quoted above; 'će … donijeti', the future of the transitional provisions, states a duty).

Conditions encoded: the addressee, on a day the paragraph governs (from 27 September 2006). The proposal of the Ministry of Security (st. 3) is
a step of the procedure, not a condition of the duty; leaving it out only helps compliance. No exception is written elsewhere.

Complying (conduct: the day the decision is adopted): a decision that existed already needs nothing; otherwise it is adopted on a calendar day no
later than the last day of the month and not before the paragraph that orders it came into force. -/
def adoptIn (r : Reading) : Norm Situation Date :=
  { source := src "čl. 4 st. 4",
    enacted := 20060927,
    scope := fun s => s.council = true ∧ inForce75 ≤ s.day,
    deontic := .duty fun s d => s.hasDecision = true ∨ (d.Valid ∧ d ≤ deadline r ∧ inForce75 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptIn .act

/-- The witness: the Council of Ministers on 27 September 2006, without the decision. -/
def witness : Situation := { council := true, day := ⟨2006, 9, 27⟩, hasDecision := false }

/-- **BIH-2814.** The duty governs the witness; the decision would have to be adopted by 29 November 2003 and not before 27 September 2006. -/
theorem defect : ImpossibleDuty adopt := by
  refine ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide +kernel⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := inForce75) (by decide +kernel) ⟨h1, h2⟩

/-- The month had ended before 75/06 was even published, so a decision prepared on the published text would be late too. -/
theorem ended_before_publication : deadline .act < published75 := by decide +kernel

/-- Control: counted from the entry into force of 75/06 the duty can be met, for instance on 16 October 2006. -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptIn .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptIn .amendingLaw) rfl
    fun _ _ => ⟨⟨2006, 10, 16⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih2814
