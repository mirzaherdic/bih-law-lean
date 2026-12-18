import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0425, cross-check (MH-564)

Second formalization, written without reading `BihLaw.Findings.Bih0425` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-564 and the text in
`corpus/canton-posavski/zakon-o-zdravstvenoj-zastiti/` (6/03 with 1/13, 13/19 and 7/26 applied by the
project, not an official consolidation; the dates are those its `meta.json` records). The law does not
number its paragraphs; each article cited here has one.

**The texts** (Zakon o zdravstvenoj zaštiti, Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26):

* čl. 133a, inserted into the act by 1/13 čl. 9 ("after čl. 133", the corpus edit list), in part
  "XVII Prijelazne i završne odredbe": "Upravno vijeće zdravstvene ustanove dužno je u roku od 60 dana od
  dana stupanja na snagu ovog Zakona uskladiti sve akte zdravstvenih ustanova u skladu sa ovim Zakonom."
* čl. 136: "Ovaj Zakon stupa na snagu osmoga dana nakon objave u "Narodnim novinama Županije Posavske"."
* čl. 133b (inserted with čl. 133a by 1/13 čl. 9): "U roku od 90 dana od dana stupanja na snagu ovog
  zakona provest će se svi oglasi za imenovanje Upravnih vijeća koja su imenovana prije stupanja na snagu
  ovog Zakona, a čiji su sastavi u suprotnosti sa odredbama ovoga Zakona." The same words, read the same
  way; not a condition of čl. 133a.
* čl. 40 st. 1 "Zdravstvenom ustanovom upravlja Upravno vijeće." and čl. 40a (inserted by 1/13 čl. 2),
  the board's remit, among it "donošenje statuta zdravstvene ustanove" and "donošenje općih akata o
  unutarnjem uređenju i sistematizaciji poslova i druge opće akte": the board is the body that adopts the
  acts to be aligned. 1/13 also rewrote the board's composition (čl. 40 st. 2, replaced again by 13/19),
  the director's appointment and conditions (čl. 41, 42, 43a), professional secrecy (čl. 72a) and the
  internship (čl. 76, 77a): the provisions the acts are to be aligned with "u skladu sa ovim Zakonom" as
  1/13 left it.
* čl. 133 st. 2 (6/03) already obliged the board, "u roku od 60 dana od dana stupanja na snagu ovoga
  Zakona", to adopt the statute under the law as it stood in 2003.

**Dates** (`meta.json`): 6/03 is the issue of 3 December 2003, so the law entered into force on
11 December 2003 (čl. 136, eighth day after publication: `Date.addDays 8`); 60 days from that day end on
9 February 2004 (`periodEnd`). 1/13 is the issue of 7 February 2013 and entered into force on the eighth
day after publication (its čl. 10, as `meta.json` records; 1/13 is in `corpus/` only through its edit list):
15 February 2013, the day čl. 133a joins the act (`dutyStart`). The proof holds for any count of the 60
days that ends before 15 February 2013 (`impossible_of_periodEnd`); it needs only that 1/13 entered into
force after 9 February 2004 (it was published in 2013).

**What complying means.** The board brings all acts of the institution in line with the law (`aligned`),
on a day `alignDay` within the period. What is possible: čl. 133a governs only from 15 February 2013, and the
law to align with is the law as 1/13 amended it, whose provisions were no law before 1/13. The situation is
a health institution of the Županija with a management board whose acts are not in line with the law as
amended by 1/13 on 15 February 2013 (`actsNotAlignedAtStart`): the alignment is made on that day or later
(`dutyStart ≤ alignDay`).

**The defect.** Such a board must align the acts by 9 February 2004 and can align them only from
15 February 2013: no conduct complies (`defect`). Every such board is a case (`impossibleAt_of_notAligned`).

**Reading.** čl. 133a is an article *of the law*: 1/13 inserts it into the Zakon o zdravstvenoj zaštiti
among its transitional and final provisions, so "stupanja na snagu ovog Zakona" (capital Z, as in čl. 136
"Ovaj Zakon") is the law's entry into force under čl. 136, as "u skladu sa ovim Zakonom" in the same sentence
is the law. Read as the entry into force of 1/13, the duty is meetable (`amending_law_reading_meetable`):
the legislator very likely meant that. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0425CrossCheck

open BihLaw

/-- 6/03, the issue of 3 December 2003 (`meta.json` "published", the masthead). -/
def published6_03 : Date := ⟨2003, 12, 3⟩

/-- The law's entry into force (čl. 136): the eighth day after publication. -/
def inForce6_03 : Date := published6_03.addDays 8

theorem inForce6_03_eq : inForce6_03 = ⟨2003, 12, 11⟩ := by decide

/-- "u roku od 60 dana od dana stupanja na snagu ovog Zakona", read in the law. -/
def periodEnd : Date := inForce6_03.addDays 60

theorem periodEnd_eq : periodEnd = ⟨2004, 2, 9⟩ := by decide +kernel

/-- 1/13, the issue of 7 February 2013 (`meta.json` notes). -/
def published1_13 : Date := ⟨2013, 2, 7⟩

/-- 1/13's entry into force (its čl. 10, eighth day): the day čl. 133a joins the law. -/
def dutyStart : Date := published1_13.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2013, 2, 15⟩ := by decide

/-- A health institution's management board under čl. 133a, on the day the article enters into force. -/
structure Situation where
  /-- "zdravstvene ustanove": a health institution under the law (of the Županija, čl. 1) -/
  healthInstitution : Bool
  /-- "Upravno vijeće zdravstvene ustanove": the institution has its board (čl. 40 st. 1) -/
  hasBoard : Bool
  /-- "sve akte zdravstvenih ustanova": the institution's acts are not in line with the law as 1/13
  amended it on the day čl. 133a enters into force -/
  actsNotAlignedAtStart : Bool

/-- What the board does: the day it aligns the acts, and whether they are then in line with the law
("u skladu sa ovim Zakonom"). -/
structure Conduct where
  alignDay : Date
  aligned : Bool

def zzz (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26",
    article }

/-- Complying with čl. 133a when the period ends on `p`: all acts of the institution are brought in line
with the law, on a day the duty governs (the provisions 1/13 wrote exist) and within the period. -/
def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.aligned = true ∧ dutyStart ≤ c.alignDay ∧ c.alignDay ≤ p

/-- čl. 133a, with the period ending on `p`. Conditions: the management board ("Upravno vijeće") of a
health institution ("zdravstvene ustanove"), whose acts are to be aligned. No exception is written. -/
def alignDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zzz "čl. 133a"
    enacted := 20130215
    scope := fun s => s.healthInstitution = true ∧ s.hasBoard = true ∧ s.actsNotAlignedAtStart = true
    deontic := .duty (CompliantBy p) }

/-- čl. 133a as written: 60 days from the law's entry into force, 9 February 2004. -/
def alignDuty : Norm Situation Conduct := alignDutyBy periodEnd

/-- The witness: the board of a health institution whose acts are not in line with the law as amended on
15 February 2013. -/
def witness : Situation := { healthInstitution := true, hasBoard := true, actsNotAlignedAtStart := true }

/-- Every such board is a case, for any count of the 60 days that ends before 15 February 2013. -/
theorem impossibleAt_of_notAligned {p : Date} (hp : p < dutyStart) (s : Situation)
    (hi : s.healthInstitution = true) (hb : s.hasBoard = true) (hn : s.actsNotAlignedAtStart = true) :
    ImpossibleDutyAt (alignDutyBy p) s := by
  refine ⟨⟨⟨hi, hb, hn⟩, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (alignDutyBy p) :=
  ⟨witness, impossibleAt_of_notAligned hp witness rfl rfl rfl⟩

/-- čl. 133a as written is an impossible duty: the period ended on 9 February 2004, the duty arose on
15 February 2013. -/
theorem defect : ImpossibleDuty alignDuty := by
  show ImpossibleDuty (alignDutyBy periodEnd)
  rw [periodEnd_eq]
  exact impossible_of_periodEnd (by rw [dutyStart_eq]; decide)

/-- The reading not taken: 60 days from 1/13's entry into force. Read so, a board complies by aligning the
acts on 15 February 2013. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (alignDutyBy (dutyStart.addDays 60)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (dutyStart.addDays 60)) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, rfl, Nat.le_refl _, by decide +kernel⟩

end BihLaw.Findings.Bih0425CrossCheck
