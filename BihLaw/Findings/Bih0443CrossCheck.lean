import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0443, cross-check (MH-554)

Second formalization, written without reading `BihLaw.Findings.Bih0443` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-554 and the text in
`corpus/rs/zakon-o-osnovnom-vaspitanju-i-obrazovanju/` (81/22 with 59/26 applied by the project, not an
official consolidation; the dates are those its `meta.json` records; 59/26 read from the Assembly's adopted
text, no gazette page of it was found).

**The texts** (Zakon o osnovnom vaspitanju i obrazovanju, Službeni glasnik Republike Srpske 81/22, 59/26),
GLAVA XIX "PRELAZNE I ZAVRŠNE ODREDBE":

* čl. 201a, inserted by 59/26 čl. 5 "after čl. 201" (the edit list,
  `scripts/corpus/amendments/rs-zakon-o-osnovnom-vaspitanju-i-obrazovanju.json`): "U roku do 30 dana od dana
  stupanja na snagu ovog zakona ministar će uskladiti podzakonske akte sa odredbama ovog zakona."
* čl. 205a, inserted by 59/26 čl. 6 "after čl. 205": "U roku do 30 dana od dana stupanja na snagu ovog zakona
  škole su dužne uskladiti svoje opšte akte sa odredbama ovog zakona."
* čl. 207: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
  Srpske“."
* čl. 201 (the minister's bylaws "u roku od godinu dana od dana stupanja na snagu ovog zakona", among them
  item 15) "polaganju stručnog ispita u osnovnoj školi (član 123. stav 1)"), čl. 205 and čl. 206 ("Stupanjem na
  snagu ovog zakona prestaje da važi Zakon o osnovnom obrazovanju i vaspitanju … 44/17 …") use "ovog zakona"
  for the act of 2022.
* What 59/26 changed (the edit list): čl. 114 st. 5, the internship of čl. 122 st. 2 and 4 (one year → six
  months), the fees of čl. 123 st. 7, 10 and 11 (the professional examination, whose rulebook čl. 123 st. 1
  has the minister adopt), and the transitional čl. 198a, 201a, 205a.

**Dates** (`meta.json`): 81/22 published 25 August 2022, so in force on 2 September 2022 (čl. 207, eighth day,
the day of publication not counted: `Date.addDays 8`); 30 days from that day end on 2 October 2022
(`periodEnd`). 59/26 published 26 June 2026 and in force on the eighth day after publication, 4 July 2026
(`dutyStart`), the day čl. 201a and 205a join the act. The proof holds for any count of the 30 days that ends
before 4 July 2026 (`impossible_of_periodEnd`).

**What complying means.** The minister amends a bylaw under the act so that it is in line with the act as
59/26 left it (`aligns`), on a day `alignDay` within the period. What is possible: čl. 201a governs only from
4 July 2026, and the provisions to align with are those 59/26 put in that day. The situation is a bylaw of the
minister under the act that on 4 July 2026 still states a rule 59/26 replaced (`notAlignedAtStart`, for
instance the rulebook on the professional examination with the one-year internship or the old fees): it is
aligned on that day or later (`dutyStart ≤ alignDay`). The same for a school's general act under čl. 205a.

**The defect.** The minister must align such a bylaw by 2 October 2022 and can do so only from 4 July 2026: no
conduct complies (`defect`). Every such bylaw is a case (`impossibleAt_of_notAligned`). čl. 205a is impossible
the same way for a school whose general act is not in line (`schools_defect`).

**Reading.** čl. 201a and 205a are articles *of the act*: 59/26 inserts them among the act's transitional and
final provisions, and "sa odredbama ovog zakona" in the same sentence is the act (bylaws are aligned with the
act they implement). So "stupanja na snagu ovog zakona" is the act's entry into force under čl. 207. The
corpus's `meta.json` notes that these articles mean the amending law 59/26, "kept as published"; read so, the
duty is meetable (`amending_law_reading_meetable`), and the legislator very likely meant that. The finding
rests on the text as written. "ministar će uskladiti" is read as a duty (the future tense of a transitional
article binds the minister, as "Ministar će … donijeti" in čl. 201). No exception is written.
-/

namespace BihLaw.Findings.Bih0443CrossCheck

open BihLaw

/-- 81/22, published 25 August 2022 (`meta.json` notes). -/
def published81_22 : Date := ⟨2022, 8, 25⟩

/-- The act's entry into force (čl. 207): the eighth day after publication. -/
def inForce81_22 : Date := published81_22.addDays 8

theorem inForce81_22_eq : inForce81_22 = ⟨2022, 9, 2⟩ := by decide

/-- 30 days from the act's entry into force. -/
def periodEnd : Date := inForce81_22.addDays 30

theorem periodEnd_eq : periodEnd = ⟨2022, 10, 2⟩ := by decide +kernel

/-- 59/26, published 26 June 2026 (`meta.json` notes). -/
def published59_26 : Date := ⟨2026, 6, 26⟩

/-- 59/26's entry into force, the eighth day after publication: the day čl. 201a and 205a join the act. -/
def dutyStart : Date := published59_26.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2026, 7, 4⟩ := by decide

/-- Who must align which act under the transitional articles of 59/26. -/
inductive Addressee where
  /-- čl. 201a: "ministar", for "podzakonske akte" -/
  | minister
  /-- čl. 205a: "škole", for "svoje opšte akte" -/
  | school
  | other
  deriving DecidableEq, Repr

/-- An act to be aligned, on the day čl. 201a and 205a enter into force. -/
structure Situation where
  addressee : Addressee
  /-- čl. 201a: a bylaw ("podzakonski akt") under the act, of the minister -/
  bylawUnderAct : Bool
  /-- čl. 205a: a general act ("opšti akt") of the school -/
  generalActOfSchool : Bool
  /-- the act is not in line with "odredbama ovog zakona" (as 59/26 left them) on 4 July 2026 -/
  notAlignedAtStart : Bool

/-- What the addressee does: the day it amends the act, and whether the amendment brings it in line. -/
structure Conduct where
  alignDay : Date
  aligns : Bool

def zovo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o osnovnom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 81/22, 59/26", article }

/-- Complying when the period ends on `p`: the act is brought in line, on a day the duty governs and within
the period. -/
def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.aligns = true ∧ dutyStart ≤ c.alignDay ∧ c.alignDay ≤ p

/-- čl. 201a, with the period ending on `p`. Conditions: the minister, a bylaw under the act, not yet in line
("ministar će uskladiti podzakonske akte sa odredbama ovog zakona"). No exception is written. -/
def ministerDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zovo "čl. 201a"
    enacted := 20260704
    scope := fun s => s.addressee = .minister ∧ s.bylawUnderAct = true ∧ s.notAlignedAtStart = true
    deontic := .duty (CompliantBy p) }

/-- čl. 201a as written: 30 days from the act's entry into force, 2 October 2022. -/
def ministerDuty : Norm Situation Conduct := ministerDutyBy periodEnd

/-- čl. 205a, with the period ending on `p`: "škole su dužne uskladiti svoje opšte akte sa odredbama ovog
zakona". -/
def schoolDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zovo "čl. 205a"
    enacted := 20260704
    scope := fun s => s.addressee = .school ∧ s.generalActOfSchool = true ∧ s.notAlignedAtStart = true
    deontic := .duty (CompliantBy p) }

def schoolDuty : Norm Situation Conduct := schoolDutyBy periodEnd

/-- The witness: the minister's rulebook on the professional examination, still with the one-year internship
or the old fees on 4 July 2026. -/
def witness : Situation :=
  { addressee := .minister, bylawUnderAct := true, generalActOfSchool := false, notAlignedAtStart := true }

theorem no_complying {p : Date} (hp : p < dutyStart) (s : Situation) (c : Conduct) :
    ¬ CompliantBy p s c := by
  intro ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

/-- Every bylaw of the minister not in line on 4 July 2026 is a case, for any period end before that day. -/
theorem impossibleAt_of_notAligned {p : Date} (hp : p < dutyStart) (s : Situation)
    (ha : s.addressee = .minister) (hb : s.bylawUnderAct = true) (hn : s.notAlignedAtStart = true) :
    ImpossibleDutyAt (ministerDutyBy p) s :=
  ⟨⟨⟨ha, hb, hn⟩, fun _ h => by cases h⟩, no_complying hp s⟩

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (ministerDutyBy p) :=
  ⟨witness, impossibleAt_of_notAligned hp witness rfl rfl rfl⟩

/-- čl. 201a as written is an impossible duty: the period ended on 2 October 2022, the duty arose on 4 July
2026. -/
theorem defect : ImpossibleDuty ministerDuty := by
  show ImpossibleDuty (ministerDutyBy periodEnd)
  exact impossible_of_periodEnd (by rw [periodEnd_eq, dutyStart_eq]; decide)

/-- čl. 205a as written is impossible the same way, for a school whose general act is not in line. -/
theorem schools_defect : ImpossibleDuty schoolDuty := by
  refine ⟨{ addressee := .school, bylawUnderAct := false, generalActOfSchool := true,
            notAlignedAtStart := true }, ⟨⟨rfl, rfl, rfl⟩, fun _ h => by cases h⟩, ?_⟩
  exact no_complying (by rw [periodEnd_eq, dutyStart_eq]; decide) _

/-- The reading not taken: 30 days from 59/26's entry into force, 3 August 2026. Read so, the minister complies
by aligning the bylaw on 4 July 2026. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (ministerDutyBy ⟨2026, 8, 3⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2026, 8, 3⟩) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, rfl, Nat.le_refl _, by rw [dutyStart_eq]; decide⟩

end BihLaw.Findings.Bih0443CrossCheck
