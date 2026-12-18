import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0524: the Government to adopt the IGPRS programme "U roku od tri mjeseca od dana stupanja na snagu ovog zakona", a period that ended before the duty was written

Republika Srpska, Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12, 110/16, 22/18
(Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23; amendments applied in `corpus/`, no official
consolidated text), čl. 179b st. 1, inserted into chapter XIV "Ovlašćenje za donošenje podzakonskih akata" by 62/18
čl. 20 (edit '62/18 čl. 20', `insert_article` after čl. 179a): "U roku od tri mjeseca od dana stupanja na snagu ovog
zakona Vlada Republike Srpske donijeće Program uspostavljanja infrastrukture geoprostornih podataka Republike Srpske
(IGPRS)."

**The reading.** Inside the act, "ovaj zakon" is the Zakon o premjeru i katastru Republike Srpske, whose entry into
force čl. 201 fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
Srpske”." (6/12 published 26 January 2012, `meta.json` `published`, the issue's masthead; in force 3 February 2012).
Read so (`Reading.act`, the reading of BIH-0409, certified in MH-537), the three months ended on 3 May 2012, six years
before the National Assembly adopted 62/18 (21 June 2018, Broj: 02/1-021-672/18, `meta.json`) and before it entered
into force (18 July 2018, the eighth day after publication on 10 July 2018, its čl. 22). 62/18 has no period of its
own: its čl. 1–21 are amending instructions (čl. 21 inserted čl. 185a, later annulled by U-74/18) and its čl. 22 only
fixes its entry into force. The other reading (`Reading.amendingLaw`) counts from 62/18's entry into force; the duty
is then meetable (`amendingLaw_meetable`). The finding rests on the first reading.
-/

namespace BihLaw.Findings.Bih0524

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

/-- 6/12: published 26 January 2012 (the issue's masthead, `meta.json` `published`), in force on the eighth day
(čl. 201). -/
def published6 : Date := ⟨2012, 1, 26⟩
def inForce6 : Date := published6.addDays 8
theorem inForce6_eq : inForce6 = ⟨2012, 2, 3⟩ := by decide

/-- 62/18: adopted by the National Assembly on 21 June 2018 (Broj: 02/1-021-672/18), published on 10 July 2018, in
force on the eighth day after publication (its čl. 22; `meta.json` notes). -/
def adopted62 : Date := ⟨2018, 6, 21⟩
def published62 : Date := ⟨2018, 7, 10⟩
def inForce62 : Date := published62.addDays 8
theorem inForce62_eq : inForce62 = ⟨2018, 7, 18⟩ := by decide

def start : Reading → Date
  | .act => inForce6
  | .amendingLaw => inForce62

/-- The last day of the three months, counted to the day of the same number in the third month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 3

theorem deadline_act : deadline .act = ⟨2012, 5, 3⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2018, 10, 18⟩ := by decide

/-- The Government on a day, and the IGPRS programme. -/
structure Situation where
  /-- the addressee is the Government of Republika Srpska ("Vlada Republike Srpske") -/
  government : Bool
  /-- the day of the situation -/
  day : Date
  /-- a Program uspostavljanja infrastrukture geoprostornih podataka Republike Srpske (IGPRS) is adopted -/
  hasProgramme : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

/-- čl. 179b st. 1: "(1) U roku od tri mjeseca od dana stupanja na snagu ovog zakona Vlada Republike Srpske donijeće
Program uspostavljanja infrastrukture geoprostornih podataka Republike Srpske (IGPRS)." ("donijeće": the future tense
of the act's provisions on bylaws states a duty, as čl. 179a "Direktor Uprave donijeće u roku od šest mjeseci").

Conditions encoded: the addressee is the Government, on a day the article governs (from 62/18's entry into force,
18 July 2018; the article did not exist before). No exception is written elsewhere in the act (čl. 179v st. 3,
from 90/23, keeps the old bylaws of čl. 179, 179a and 179b in use until they are aligned; it does not dispense with
the programme).

Complying (conduct: the day the Government adopts the programme): a Government that already has an IGPRS programme
needs nothing (counting that as complying only helps compliance: a programme adopted before 62/18 counts here);
otherwise the programme is adopted on a calendar day no later than the last day of the three months, and not before
the National Assembly adopted the provision that calls for it (21 June 2018): a Government without the programme on
a day on or after 62/18's entry into force adopts it after that day in any case, so this bound only helps
compliance. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 179b st. 1",
    enacted := 20180718,
    scope := fun s => s.government = true ∧ inForce62 ≤ s.day,
    deontic := .duty fun s d =>
      s.hasProgramme = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted62 ≤ d) }

/-- The article on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the Government on 18 July 2018, the day čl. 179b enters into force, with no IGPRS programme. The
article governs it; complying would need the programme adopted by 3 May 2012 and not before 21 June 2018, and no day
is both. -/
def witness : Situation := { government := true, day := ⟨2018, 7, 18⟩, hasProgramme := false }

theorem defect : ImpossibleDuty adopt := by
  refine (impossibleDuty_iff (n := adopt) rfl).2 ⟨witness, ⟨⟨rfl, by decide⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted62) (by decide) ⟨h1, h2⟩

/-- Control: counted from 62/18's entry into force (to 18 October 2018), the duty can be met in every situation it
governs (the programme adopted on 1 October 2018, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2018, 10, 1⟩, Or.inr ⟨by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0524
