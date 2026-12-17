import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0447, cross-check (MH-555)

Second formalization, written without reading `BihLaw.Findings.Bih0447` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-555 and the text in
`corpus/rs/zakon-o-vanparnicnom-postupku/` (36/09 with 91/16, 16/23 and 27/24 applied by the project, not an
official consolidation; see its `meta.json` and the edit list `scripts/corpus/amendments/rs-zakon-o-vanparnicnom-postupku.json`).

**The texts** (Zakon o vanparničnom postupku, Službeni glasnik Republike Srpske 36/09, 91/16, 16/23, 27/24):

* čl. 155, replaced as a whole by 91/16 čl. 11 (edit list: `replace_article`). St. 1: "Sud će ostavinske predmete,
  u kojima nije preduzeo nijednu procesnu radnju do dana stupanja na snagu ovog zakona, povjeriti na sprovođenje
  notarima, u skladu sa odredbama člana 94. stav 3. ovog zakona, u roku od 30 dana od dana stupanja na snagu ovog
  zakona." St. 6: "Na području osnovnih sudova gdje nisu imenovani notari, ostavinske postupke sprovode nadležni
  sudovi." (an exception: there the court does not hand cases over).
* čl. 94 st. 1: "Ostavinski postupak se provodi pred osnovnim sudom, odnosno pred notarom, kao povjerenikom suda."
  St. 3, replaced by 91/16 čl. 3 (before: "Sud može povjeriti notaru …", a discretion): "Sud povjerava notaru
  sprovođenje ostavinskog postupka, u skladu sa odredbama ovog zakona, u roku od osam dana od dana prijema
  smrtovnice iz člana 102. ovog zakona, osim u slučaju kada neki od nasljednika zahtijeva sprovođenje postupka
  isključivo pred sudom." Handing over "u skladu sa odredbama člana 94. stav 3." carries that exception into
  čl. 155 st. 1: a case in which an heir demands the procedure before the court alone is not handed over.
* čl. 242: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike Srpske“."
* čl. 241 ("Stupanjem na snagu ovog zakona, prestaje primjena preuzetog Zakona o vanparničnom postupku (… 10/89)")
  uses "ovog zakona" for the act of 2009.

**Dates.** 36/09 published 7 May 2009 and 91/16 on 28 October 2016 (meta.json, from the act lists). The act is in
force on 15 May 2009 (čl. 242, `Date.addDays 8`); 30 days from that day end on 14 June 2009 (`periodEnd`,
`Date.addDays 30`, `periodEnd_eq`). 91/16 enters into force on the eighth day (its čl. 15, meta.json): 5 November 2016
(`dutyStart`).

**What complying means.** The court hands the case to a notary (`handsOver`) on a day `handDay` within the
period. What is possible: the new čl. 155 st. 1 governs only from 5 November 2016, and in the situation the case is
not handed over on that day (`notHandedAtStart`), so any handing over falls on that day or later.

**The situation class.** An estate case pending before a basic court on 5 November 2016, not handed to a notary,
in which the court took no procedural step "do dana stupanja na snagu ovog zakona", read with the same words as
the act's entry into force, 15 May 2009 (`noStepByInForce`); in the court's area notaries are appointed (st. 6),
and no heir demands the procedure before the court alone (čl. 94 st. 3). The proof does not depend on how the
condition on steps is met (a case untouched since before May 2009, or, read literally, one the court received
later): only that it is.

**The defect.** Such a case had to be handed over by 14 June 2009 and can be handed over only from 5 November
2016 (`defect`); any period end before that day gives the same (`impossible_of_periodEnd`).

**Reading.** čl. 155 is an article *of the act* (91/16 replaces the act's own čl. 155, in glava IV, and does not
keep it as an article of its own; "člana 94. stav 3. ovog zakona" in the same sentence is the act). So both
"stupanja na snagu ovog zakona" are the act's entry into force under čl. 242. Read as the entry into force of
91/16, the duty is meetable (`amending_law_reading_meetable`); the legislator very likely meant that.
-/

namespace BihLaw.Findings.Bih0447CrossCheck

open BihLaw

/-- 36/09, published 7 May 2009 (meta.json). -/
def published36_09 : Date := ⟨2009, 5, 7⟩

/-- The act's entry into force (čl. 242). -/
def inForce36_09 : Date := published36_09.addDays 8

theorem inForce36_09_eq : inForce36_09 = ⟨2009, 5, 15⟩ := by decide

/-- 30 days from the act's entry into force (`periodEnd_eq`). -/
def periodEnd : Date := ⟨2009, 6, 14⟩

set_option maxRecDepth 8000 in
theorem periodEnd_eq : inForce36_09.addDays 30 = periodEnd := by decide

/-- 91/16, published 28 October 2016 (meta.json). -/
def published91_16 : Date := ⟨2016, 10, 28⟩

/-- 91/16 in force on the eighth day after publication: the new čl. 155 governs from this day. -/
def dutyStart : Date := published91_16.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2016, 11, 5⟩ := by decide

/-- An estate case before a basic court on the day the new čl. 155 enters into force. -/
structure Situation where
  /-- "Sud" in an estate case: the basic court (čl. 94 st. 1) -/
  basicCourt : Bool
  /-- an "ostavinski predmet" pending before it, not handed to a notary on that day -/
  notHandedAtStart : Bool
  /-- "u kojima nije preduzeo nijednu procesnu radnju do dana stupanja na snagu ovog zakona" -/
  noStepByInForce : Bool
  /-- notaries are appointed in the court's area (čl. 155 st. 6) -/
  notariesAppointed : Bool
  /-- "neki od nasljednika zahtijeva sprovođenje postupka isključivo pred sudom" (čl. 94 st. 3) -/
  heirDemandsCourt : Bool

/-- What the court does: the day it hands the case to a notary, and whether it does. -/
structure Conduct where
  handDay : Date
  handsOver : Bool

def zvp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o vanparničnom postupku",
    gazette := "Službeni glasnik Republike Srpske 36/09, 91/16, 16/23, 27/24",
    article }

def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.handsOver = true ∧ dutyStart ≤ c.handDay ∧ c.handDay ≤ p

/-- čl. 155 st. 6: no notaries appointed in the court's area. -/
def noNotaries : Exception Situation :=
  { source := zvp "čl. 155 st. 6", holds := fun s => s.notariesAppointed = false }

/-- čl. 94 st. 3, applied by "u skladu sa odredbama člana 94. stav 3.": an heir demands the court. -/
def heirException : Exception Situation :=
  { source := zvp "čl. 94 st. 3", holds := fun s => s.heirDemandsCourt = true }

/-- čl. 155 st. 1 with the period ending on `p`. Conditions: the basic court, an estate case not yet handed over,
no procedural step by the act's entry into force. Exceptions: čl. 155 st. 6 and čl. 94 st. 3. -/
def dutyBy (p : Date) : Norm Situation Conduct :=
  { source := zvp "čl. 155 st. 1"
    scope := fun s => s.basicCourt = true ∧ s.notHandedAtStart = true ∧ s.noStepByInForce = true
    exceptions := [noNotaries, heirException]
    deontic := .duty (CompliantBy p) }

/-- čl. 155 st. 1 as written: 30 days from 15 May 2009. -/
def duty : Norm Situation Conduct := dutyBy periodEnd

/-- The witness: an untouched estate case before a basic court with notaries in its area, no heir demanding the
court, on 5 November 2016. -/
def witness : Situation :=
  { basicCourt := true, notHandedAtStart := true, noStepByInForce := true, notariesAppointed := true,
    heirDemandsCourt := false }

theorem impossibleAt_of_case {p : Date} (hp : p < dutyStart) (s : Situation)
    (hc : s.basicCourt = true) (hh : s.notHandedAtStart = true) (hs : s.noStepByInForce = true)
    (hn : s.notariesAppointed = true) (he : s.heirDemandsCourt = false) :
    ImpossibleDutyAt (dutyBy p) s := by
  refine ⟨⟨⟨hc, hh, hs⟩, ?_⟩, ?_⟩
  · intro e he'
    simp only [dutyBy, List.mem_cons, List.mem_nil_iff, or_false] at he'
    rcases he' with rfl | rfl
    · simp [noNotaries, hn]
    · simp [heirException, he]
  · intro c ⟨_, h1, h2⟩
    rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (dutyBy p) :=
  ⟨witness, impossibleAt_of_case hp witness rfl rfl rfl rfl rfl⟩

/-- čl. 155 st. 1 as written is an impossible duty: the period ended on 14 June 2009, the duty arose on
5 November 2016. -/
theorem defect : ImpossibleDuty duty :=
  impossible_of_periodEnd (by decide)

/-- The exceptions matter: where no notary is appointed, or an heir demands the court, the duty does not govern. -/
theorem not_impossible_without_notaries :
    ¬ ImpossibleDutyAt duty { witness with notariesAppointed := false } :=
  not_impossibleDutyAt_of_defeated ⟨noNotaries, by simp [duty, dutyBy], rfl⟩

/-- The reading not taken: 30 days from 91/16's entry into force, 5 December 2016. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (dutyBy ⟨2016, 12, 5⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2016, 12, 5⟩) rfl
    fun _ _ => ⟨⟨⟨2016, 12, 5⟩, true⟩, rfl, by decide, Nat.le_refl _⟩

end BihLaw.Findings.Bih0447CrossCheck
