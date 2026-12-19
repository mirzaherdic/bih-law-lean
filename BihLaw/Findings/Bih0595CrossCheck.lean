import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0595, cross-check (MH-682)

Second formalization, written without reading `BihLaw.Findings.Bih0595` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-682, the text in `corpus/fbih/zakon-o-doprinosima/`
(the Tax Administration of FBiH's unofficial consolidated text, compared with every amending act; `meta.json`), and
the amending law 14/08 and the original law 35/98 as the Government of FBiH's register posts them
(`fbihvlada.gov.ba/bosanski/zakoni/2008/zakoni/5bos.htm`, `…/1998/zakoni/45%20b%20zakon.htm`).

**The texts** (Zakon o doprinosima, Službene novine Federacije BiH 35/98, 54/00, 16/01, 37/01, 1/02, 17/06, 14/08,
91/15, 104/16, 34/18, 99/19, 4/21, 6/23, 33/25), "VIII - PRELAZNE I ZAVRŠNE ODREDBE":

* čl. 20 st. 1: "Federalni ministar finansija će u roku od 60 dana od dana stupanja na snagu ovog Zakona donijeti
  pravilnik o načinu obračunavanja i plaćanja doprinosa."
* čl. 20 st. 2 (same article, same amending act): "… koje su propisane kao množenik prosječne plaće i koeficijenta
  iz člana 6. tačka 10. i člana 8. stav 2. ovog Zakona." There "ovog Zakona" can only be the act: čl. 6 tač. 10 and
  čl. 8 st. 2 are its articles.
* čl. 23: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u ''Službenim novinama Federacije BiH''."
* 14/08 čl. 20: "Član 20. mijenja se i glasi: …" (st. 1 to 3 in the words above); its own čl. 23: "Ovaj Zakon stupa
  na snagu osmog dana od dana objavljivanja u \"Službenim novinama Federacije BiH\", a primjenjivat će se od
  1. januara 2009. godine." Before 14/08, čl. 20 of 35/98 read: "Uputstvo o nacinu obracuna i uplate doprinosa donijet
  ce Federalni ministar finansija … u roku od deset dana od dana stupanja na snagu ovog zakona" (the register's text,
  without diacritics): another act (an instruction, not a rulebook) and another period (10 days, not 60).

**Dates.** 35/98 published 3 September 1998 (`meta.json` `published`), in force on the eighth day (čl. 23,
`Date.addDays 8`): 11 September 1998; 60 days end on 10 November 1998 (`periodEnd`). 14/08 is in the issue of
24 March 2008 (`meta.json` notes, the gazette's act list), in force on the eighth day (its čl. 23): 1 April 2008
(`inForce14_08`), and applies from 1 January 2009 (`applies14_08`). The rewritten čl. 20 st. 1 exists in the act from
1 April 2008 at the earliest; the proof needs only that the period ends before the day the duty can first be met
(`impossible_of_start`), so it holds whether the duty governs from 14/08's entry into force (`defect`) or only from
its application (`defect_from_application`), and whatever day in 2008 14/08 was published
(`periodEnd_before_2008`).

**What complying means.** The Federal Minister of Finance adopts ("donijeti") a rulebook on the manner of calculating
and paying contributions ("pravilnik o načinu obračunavanja i plaćanja doprinosa", `adoptsRulebook`) on a day within
the period. What is possible: the rewritten čl. 20 st. 1 asks for that rulebook only from the day it governs, so the
adoption falls on that day or later. A rulebook already adopted under it on that day would count (left disjunct of
`CompliantBy`); the witness is the Minister with none (`rulebookAtStart = false`). The 1998 instruction
("Uputstvo") is not the rulebook the rewritten paragraph asks for, and nothing in the act counts it as one.

**The defect.** The Minister, with no such rulebook on 1 April 2008, had to adopt it by 10 November 1998 and can
adopt it only from 1 April 2008: no conduct complies (`defect`).

**Reading.** čl. 20 st. 1 is a paragraph *of the act*: 14/08 replaces čl. 20 of the act, and in the same article
"ovog Zakona" names the act (st. 2, st. 3 "člana 6. tačka 10., člana 8. stav 2. i člana 7. st. 2., 3. i 4. ovog
Zakona"); čl. 19 ("samo ovim zakonom") and čl. 21 use it so too. So "stupanja na snagu ovog Zakona" is the act's
entry into force under čl. 23. Read as 14/08's entry into force (60 days: 31 May 2008) or its application (60 days:
2 March 2009), the duty is meetable (`amending_law_reading_meetable`, `application_reading_meetable`); the legislature
very likely meant one of these (14/08 čl. 21 also turned čl. 21's "Danom stupanja na snagu ovog zakona" into "Danom
početka primjene ovog zakona", a change that has effect only if "ovog zakona" there points to 14/08's date of
application, since 35/98 applied from its entry into force). The consolidated text is unofficial, but čl. 20 st. 1
in it is word for word the text of 14/08 čl. 20 on the register's page. No exception is written: čl. 20 st. 3
("Izuzetno, od odredbe stava 2.") departs from st. 2 only.
-/

namespace BihLaw.Findings.Bih0595CrossCheck

open BihLaw

/-- 35/98, published 3 September 1998 (`meta.json` `published`). -/
def published35_98 : Date := ⟨1998, 9, 3⟩

/-- The act's entry into force (čl. 23). -/
def inForce35_98 : Date := published35_98.addDays 8

theorem inForce35_98_eq : inForce35_98 = ⟨1998, 9, 11⟩ := by decide +kernel

/-- 60 days from the act's entry into force. -/
def periodEnd : Date := inForce35_98.addDays 60

theorem periodEnd_eq : periodEnd = ⟨1998, 11, 10⟩ := by decide +kernel

/-- 14/08, in the issue of 24 March 2008 (`meta.json` notes). -/
def published14_08 : Date := ⟨2008, 3, 24⟩

/-- 14/08 in force on the eighth day (its čl. 23): the rewritten čl. 20 st. 1 is in the act from this day. -/
def inForce14_08 : Date := published14_08.addDays 8

theorem inForce14_08_eq : inForce14_08 = ⟨2008, 4, 1⟩ := by decide +kernel

/-- 14/08 "primjenjivat će se od 1. januara 2009. godine" (its čl. 23). -/
def applies14_08 : Date := ⟨2009, 1, 1⟩

/-- The Federal Minister of Finance on the day the rewritten čl. 20 st. 1 starts to govern. -/
structure Situation where
  /-- "Federalni ministar finansija" -/
  federalMinisterOfFinance : Bool
  /-- a "pravilnik o načinu obračunavanja i plaćanja doprinosa" already adopted under the rewritten paragraph on
  that day -/
  rulebookAtStart : Bool

/-- What the Minister does: the act adopted, and the day. -/
structure Conduct where
  adoptionDay : Date
  /-- "donijeti pravilnik o načinu obračunavanja i plaćanja doprinosa" -/
  adoptsRulebook : Bool

def zod (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o doprinosima",
    gazette := "Službene novine Federacije BiH 35/98, 54/00, 16/01, 37/01, 1/02, 17/06, 14/08, 91/15, 104/16, 34/18, 99/19, 4/21, 6/23, 33/25",
    article }

/-- Complying with čl. 20 st. 1 when the duty governs from `start` and the period ends on `p`: a rulebook already
adopted, or the rulebook adopted on a day the duty governs and within the period. -/
def CompliantBy (start p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.rulebookAtStart = true ∨
    (c.adoptsRulebook = true ∧ start ≤ c.adoptionDay ∧ c.adoptionDay ≤ p)

/-- čl. 20 st. 1, governing from `start`, with the period ending on `p`. Its one condition: the addressee is the
Federal Minister of Finance. No exception. -/
def rulebookDutyBy (start p : Date) : Norm Situation Conduct :=
  { source := zod "čl. 20 st. 1"
    enacted := 20080401
    scope := fun s => s.federalMinisterOfFinance = true
    deontic := .duty (CompliantBy start p) }

/-- čl. 20 st. 1 as written, read in the act: governing from 14/08's entry into force, the 60 days ending on
10 November 1998. -/
def rulebookDuty : Norm Situation Conduct := rulebookDutyBy inForce14_08 periodEnd

/-- The witness: the Federal Minister of Finance on the day the duty starts, with no rulebook under it. -/
def witness : Situation := { federalMinisterOfFinance := true, rulebookAtStart := false }

theorem impossibleAt_of_noRulebook {start p : Date} (hp : p < start) (s : Situation)
    (hm : s.federalMinisterOfFinance = true) (hn : s.rulebookAtStart = false) :
    ImpossibleDutyAt (rulebookDutyBy start p) s := by
  refine ⟨⟨hm, fun _ h => by cases h⟩, ?_⟩
  intro c hcomp
  rcases hcomp with h | ⟨_, h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_start {start p : Date} (hp : p < start) : ImpossibleDuty (rulebookDutyBy start p) :=
  ⟨witness, impossibleAt_of_noRulebook hp witness rfl rfl⟩

/-- The Minister, with no rulebook on 1 April 2008 (14/08 in force), had to adopt it by 10 November 1998 and can
adopt it only from 1 April 2008: čl. 20 st. 1 as written is an impossible duty. -/
theorem defect : ImpossibleDuty rulebookDuty :=
  impossible_of_start (by decide +kernel)

/-- The same if the rewritten paragraph governs only from 14/08's application, 1 January 2009. -/
theorem defect_from_application : ImpossibleDuty (rulebookDutyBy applies14_08 periodEnd) :=
  impossible_of_start (by decide +kernel)

/-- Whatever day of 2008 14/08 was published, the period ended years before. -/
theorem periodEnd_before_2008 : periodEnd < (⟨2008, 1, 1⟩ : Date) := by decide +kernel

/-- The reading not taken: 60 days from 14/08's entry into force, 31 May 2008. Read so, the Minister complies by
adopting the rulebook on 1 April 2008. -/
theorem amending_law_reading_meetable :
    ¬ ImpossibleDuty (rulebookDutyBy inForce14_08 (inForce14_08.addDays 60)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy inForce14_08 (inForce14_08.addDays 60)) rfl
    fun _ _ => ⟨⟨inForce14_08, true⟩, Or.inr ⟨rfl, Nat.le_refl _, by decide +kernel⟩⟩

theorem amending_law_periodEnd_eq : inForce14_08.addDays 60 = ⟨2008, 5, 31⟩ := by decide +kernel

/-- The other reading not taken: 60 days from 14/08's application, 2 March 2009; meetable too. -/
theorem application_reading_meetable :
    ¬ ImpossibleDuty (rulebookDutyBy applies14_08 (applies14_08.addDays 60)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy applies14_08 (applies14_08.addDays 60)) rfl
    fun _ _ => ⟨⟨applies14_08, true⟩, Or.inr ⟨rfl, Nat.le_refl _, by decide +kernel⟩⟩

theorem application_periodEnd_eq : applies14_08.addDays 60 = ⟨2009, 3, 2⟩ := by decide +kernel

end BihLaw.Findings.Bih0595CrossCheck
