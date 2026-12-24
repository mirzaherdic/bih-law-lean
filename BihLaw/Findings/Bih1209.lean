import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-1209: the minister to adopt the methodology for combined and online work of kindergartens "u roku od 60 dana od dana stupanja na snagu ovog zakona", a period that ended in 2008, almost thirteen years before the duty was written

Kanton Sarajevo, Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene novine Kantona Sarajevo 26/08,
21/09, 33/21, 31/22; the amending laws applied in `corpus/`, no official consolidated text), čl. 67 st. 3, added by 33/21
čl. 11: "Ministar će u roku od 60 dana od dana stupanja na snagu ovog zakona donijeti metodologiju rada predškolskih ustanova
po kombinovanom i online modelu."

**The reading.** Inside the act, "ovaj zakon" is the Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo, whose
entry into force čl. 72 fixes: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u "Službenim novinama Kantona
Sarajevo"." In čl. 67 itself st. 1 ("u roku od šest mjeseci od dana stupanja na snagu ovog Zakona") and st. 2 ("u roku od tri
mjeseca od dana stupanja na snagu ovog Zakona"), text of 2008, count from that day; st. 3 uses the same words. 26/08 was
published on 24 July 2008, so the act entered into force on 1 August 2008 and the 60 days ended on 30 September 2008
(`Reading.act`), almost thirteen years before the Assembly adopted 33/21 (9 August 2021, Broj 01-02-30588/21).

33/21 has twelve articles: čl. 1 to 11 amend the act and čl. 12 is its own entry into force ("osmog dana od dana
objavljivanja"; published 19 August 2021, so 27 August 2021). It has no transitional rule that sets another period. Counted
from 33/21's entry into force (`Reading.amendingLaw`) the duty can be met (`amendingLaw_meetable`); the Assembly evidently
meant that: the combined and online model itself is new with 33/21 (čl. 26 st. 3, čl. 27 st. 4). The finding is about the
text as written and rests on the first reading, as BIH-0564 and BIH-0522 do.
-/

namespace BihLaw.Findings.Bih1209

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 26/08: published on 24 July 2008, in force on the eighth day after publication (čl. 72). -/
def published26 : Date := ⟨2008, 7, 24⟩
def inForce26 : Date := published26.addDays 8
theorem inForce26_eq : inForce26 = ⟨2008, 8, 1⟩ := by decide +kernel

/-- 33/21: adopted by the Assembly on 9 August 2021, published on 19 August 2021, in force on the eighth day after
publication (its čl. 12). -/
def adopted33 : Date := ⟨2021, 8, 9⟩
def published33 : Date := ⟨2021, 8, 19⟩
def inForce33 : Date := published33.addDays 8
theorem inForce33_eq : inForce33 = ⟨2021, 8, 27⟩ := by decide +kernel

/-- The day of "stupanja na snagu ovog zakona" on each reading. -/
def start : Reading → Date
  | .act => inForce26
  | .amendingLaw => inForce33

/-- The last of the 60 days, the day of entry into force not counted. -/
def deadline (r : Reading) : Date := (start r).addDays 60

theorem deadline_act : deadline .act = ⟨2008, 9, 30⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2021, 10, 26⟩ := by decide +kernel

/-- The minister on a day. -/
structure Situation where
  /-- the addressee is the minister of education of the canton ("Ministar će … donijeti") -/
  minister : Bool
  /-- a methodology for the combined and online work of preschool institutions was already in force before the paragraph
  was written: a minister who has it needs to do nothing -/
  hasMethodology : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22",
    article }

/-- čl. 67 st. 3 (quoted above).

Conditions encoded: the addressee is the minister, on a day the paragraph governs (from 33/21's entry into force, 27 August
2021; it did not exist before). No exception is written elsewhere. That the model may be used only "u izuzetnim okolnostima"
(čl. 26 st. 3, čl. 27 st. 4) limits its use, not the duty to adopt the methodology.

Complying (conduct: the day the methodology is adopted): a minister who already has it needs nothing (counting this as
complying only helps compliance); otherwise it is adopted on a calendar day no later than the last of the 60 days, and not
before the Assembly adopted the paragraph that calls for it (9 August 2021). Any later bound (publication, entry into force)
only makes compliance harder. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 67 st. 3",
    enacted := 20210827,
    scope := fun s => s.minister = true ∧ inForce33 ≤ s.day,
    deontic := .duty fun s d => s.hasMethodology = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted33 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the minister on 27 August 2021, the day čl. 67 st. 3 enters into force, without the methodology. -/
def witness : Situation := { minister := true, hasMethodology := false, day := ⟨2021, 8, 27⟩ }

/-- The minister on 27 August 2021 without the methodology is governed by čl. 67 st. 3; complying would need it adopted by
30 September 2008 and not before 9 August 2021, and no day is both. -/
theorem defect : ImpossibleDuty adopt := by
  refine (impossibleDuty_iff (n := adopt) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted33) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 33/21's entry into force (to 26 October 2021), the duty can be met in every situation it governs
(the methodology adopted on 1 October 2021, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2021, 10, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih1209
