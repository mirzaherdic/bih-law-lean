import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0447: courts to hand untouched estate cases to notaries "u roku od 30 dana od dana stupanja na snagu ovog zakona", a period that ended before the duty was written

Republika Srpska, Zakon o vanparničnom postupku (Službeni glasnik Republike Srpske 36/09, 91/16, 16/23, 27/24;
amendments applied in `corpus/`, no official consolidated text), čl. 155 st. 1, as 91/16 čl. 11 replaced the whole
article (the former čl. 155 began "Kad na području suda"): the court entrusts to notaries, under čl. 94 st. 3, the
estate cases "u kojima nije preduzeo nijednu procesnu radnju do dana stupanja na snagu ovog zakona", "u roku od 30
dana od dana stupanja na snagu ovog zakona". 91/16 čl. 3 had made the entrusting a duty in čl. 94 st. 3 ("Sud
povjerava notaru …"; in 36/09 it was a power, "Sud može povjeriti notaru").

**The reading.** Inside the act, "ovaj zakon" is the Zakon o vanparničnom postupku, whose entry into force čl. 242
fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike Srpske“." (36/09
published 7 May 2009, `meta.json` `published`; in force 15 May 2009). Read so (`Reading.act`, the reading of BIH-0409,
certified in MH-537), both phrases of st. 1 name 15 May 2009: the cases are those the court left untouched until
then, and the 30 days ended on 14 June 2009, seven years before the National Assembly adopted 91/16 (13 October 2016,
Broj: 02/1-021-1175/16, `meta.json`) and before it entered into force (5 November 2016, the eighth day after
publication on 28 October 2016, its čl. 15). 91/16 has no period of its own: its čl. 15 only fixes its entry into
force. The other reading (`Reading.amendingLaw`) counts both from 91/16's entry into force; the duty is then meetable
(`amendingLaw_meetable`). The finding rests on the first reading.
-/

namespace BihLaw.Findings.Bih0447

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 36/09: published 7 May 2009 (act list of the gazette, `meta.json` `published`), in force on the eighth day
(čl. 242). -/
def published36 : Date := ⟨2009, 5, 7⟩
def inForce36 : Date := published36.addDays 8
theorem inForce36_eq : inForce36 = ⟨2009, 5, 15⟩ := by decide +kernel

/-- 91/16: adopted by the National Assembly on 13 October 2016 (Broj: 02/1-021-1175/16), published on 28 October
2016, in force on the eighth day after publication (its čl. 15; `meta.json` notes). -/
def adopted91 : Date := ⟨2016, 10, 13⟩
def published91 : Date := ⟨2016, 10, 28⟩
def inForce91 : Date := published91.addDays 8
theorem inForce91_eq : inForce91 = ⟨2016, 11, 5⟩ := by decide +kernel

/-- The day "stupanja na snagu ovog zakona" names, on each reading. -/
def start : Reading → Date
  | .act => inForce36
  | .amendingLaw => inForce91

/-- The last day of the 30 days. -/
def deadline (r : Reading) : Date := (start r).addDays 30

theorem deadline_act : deadline .act = ⟨2009, 6, 14⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2016, 12, 5⟩ := by decide +kernel

/-- An estate case on a day. -/
structure Situation where
  /-- an estate case ("ostavinski predmet") pending before a basic court (čl. 94 st. 1) and not entrusted to a
  notary before the situation's day -/
  pendingWithCourt : Bool
  /-- the day of the court's first procedural step in the case (for a case the court has not touched, any day
  after the situation's day) -/
  firstStep : Date
  /-- the day of the situation -/
  day : Date
  /-- a notar has his official seat in the court's area (st. 6: "Na području osnovnih sudova gdje nisu imenovani
  notari, ostavinske postupke sprovode nadležni sudovi.") -/
  notaryInArea : Bool
  /-- an heir demands that the proceedings be conducted only before the court (čl. 94 st. 3: "osim u slučaju kada
  neki od nasljednika zahtijeva sprovođenje postupka isključivo pred sudom") -/
  heirDemandsCourt : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o vanparničnom postupku",
    gazette := "Službeni glasnik Republike Srpske 36/09, 91/16, 16/23, 27/24",
    article }

/-- st. 6: where no notary is appointed in the court's area, the courts conduct the estate proceedings. -/
def noNotary : Exception Situation :=
  { source := src "čl. 155 st. 6", holds := fun s => s.notaryInArea = false }

/-- čl. 94 st. 3, to which st. 1 refers ("u skladu sa odredbama člana 94. stav 3."): no entrusting when an heir
demands that the court conduct the proceedings. -/
def heirObjects : Exception Situation :=
  { source := src "čl. 94 st. 3", holds := fun s => s.heirDemandsCourt = true }

/-- čl. 155 st. 1: "(1) Sud će ostavinske predmete, u kojima nije preduzeo nijednu procesnu radnju do dana stupanja
na snagu ovog zakona, povjeriti na sprovođenje notarima, u skladu sa odredbama člana 94. stav 3. ovog zakona, u roku
od 30 dana od dana stupanja na snagu ovog zakona." ("Sud će … povjeriti": the future tense states a duty, as in
čl. 94 st. 3 "Sud povjerava notaru").

Conditions encoded: an estate case pending before a basic court and not yet entrusted to a notary; the court took
no procedural step in it until the day "stupanja na snagu ovog zakona" (on that day included: the narrower reading
of "do dana", which only shrinks the scope); a day the article governs (from 91/16's entry into force, 5 November
2016; the article in this wording did not exist before). Exceptions: no notary in the area (st. 6), an heir demands
the court (čl. 94 st. 3).

Complying (conduct: the day the court entrusts the case to a notary): the case is entrusted on a calendar day no
later than the last day of the 30 days, and not before 91/16, which wrote the duty to entrust of čl. 94 st. 3 that
st. 1 applies, was adopted by the National Assembly (13 October 2016). For a case still pending with the court and
not entrusted on a day from 5 November 2016 on, the entrusting cannot lie earlier in any case. Any later bound
(publication, entry into force) only makes compliance harder. -/
def entrustAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 155 st. 1",
    enacted := 20161105,
    scope := fun s => s.pendingWithCourt = true ∧ start r < s.firstStep ∧ inForce91 ≤ s.day,
    exceptions := [noNotary, heirObjects],
    deontic := .duty fun _ d => d.Valid ∧ d ≤ deadline r ∧ adopted91 ≤ d }

/-- The article on the reading the finding rests on. -/
def entrust : Norm Situation Date := entrustAt .act

/-- The witness: an estate case pending on 5 November 2016 before a basic court in whose area notaries have their
seats, in which the court has taken no procedural step at all (none by 15 May 2009, none since), and no heir has
demanded the court. The article governs it; complying would need the case entrusted by 14 June 2009 and not before
13 October 2016, and no day is both. -/
def witness : Situation :=
  { pendingWithCourt := true, firstStep := ⟨2016, 11, 6⟩, day := ⟨2016, 11, 5⟩, notaryInArea := true,
    heirDemandsCourt := false }

theorem defect : ImpossibleDuty entrust := by
  refine (impossibleDuty_iff (n := entrust) rfl).2 ⟨witness, ⟨⟨rfl, by decide +kernel, by decide +kernel⟩, ?_⟩, ?_⟩
  · intro e he
    simp [entrust, entrustAt] at he
    rcases he with rfl | rfl <;> simp [noNotary, heirObjects, witness]
  · intro d ⟨_, h1, h2⟩
    exact not_between (a := deadline .act) (b := adopted91) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 91/16's entry into force (to 5 December 2016), the duty can be met in every situation it
governs (the case entrusted on 20 November 2016, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (entrustAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := entrustAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2016, 11, 20⟩, by decide +kernel, by decide +kernel, by decide +kernel⟩

end BihLaw.Findings.Bih0447
