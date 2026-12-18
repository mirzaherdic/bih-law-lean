import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0424, cross-check (MH-564)

Second formalization, written without reading `BihLaw.Findings.Bih0424` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-564 and the text in
`corpus/rs/zakon-o-zdravstvenoj-zastiti/` (57/22 with 62/25 and 59/26 applied by the project, not an
official consolidation; the dates are those its `meta.json` records).

**The texts** (Zakon o zdravstvenoj zaštiti, Službeni glasnik Republike Srpske 57/22, 62/25, 59/26):

* čl. 223a, inserted into the act by 59/26 čl. 2 ("after čl. 223", the corpus edit list), without a
  title, in GLAVA XIX "Prelazne i završne odredbe":
  st. 1 "Postupci u vezi sa ostvarivanjem prava na pripravnički staž i trajanje pripravničkog staža, koji
  su započeti prije stupanja na snagu ovog zakona, okončaće se prema odredbama koje su važile do dana
  stupanja na snagu ovog zakona."
  st. 2 "U roku do 30 dana od dana stupanja na snagu ovog zakona zdravstvena ustanova će uskladiti svoje
  opšte akte sa odredbama ovog zakona."
* čl. 229: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
  Srpske“."
* čl. 227a (inserted by 59/26 čl. 3): "U roku do 30 dana od dana stupanja na snagu ovog zakona ministar
  će uskladiti podzakonske akte sa odredbama ovog zakona." The same words for the minister's bylaws, read
  the same way; not a condition of čl. 223a st. 2.
* čl. 134 st. 1 as 59/26 čl. 1 worded it (internship of three months for health workers with secondary
  education, six months for those with first-cycle professional studies; before, six and 12): the
  provision 59/26 wrote and the general acts are to be aligned with. čl. 223 st. 1 (57/22) already gave
  the institutions one year from 24 June 2022 to align their acts with the act as it then stood.

**Dates** (`meta.json`): 57/22 published 16 June 2022, so in force on 24 June 2022 (čl. 229, eighth day,
the day of publication not counted: `Date.addDays 8`); 30 days from that day end on 24 July 2022
(`periodEnd`). 59/26 published 26 June 2026 and in force on the eighth day after publication (its čl. 4,
as `meta.json` records; 59/26 itself is in `corpus/` only through its edit list): 4 July 2026, the day
čl. 223a joins the act (`dutyStart`). The proof holds for any count of the 30 days that ends before
4 July 2026 (`impossible_of_periodEnd`); it needs only that 59/26 entered into force after 24 July 2022.

**What complying means.** The institution aligns its general acts with the provisions of the act
(`aligned`), on a day `alignDay` within the period. What is possible: čl. 223a governs only from
4 July 2026, and the provisions to align with include čl. 134 st. 1 as 59/26 worded it, which was no
provision of any law before 59/26. The situation is a health institution whose general acts are not in line
with the act as 59/26 amended it on 4 July 2026 (`notAlignedAtStart`): the alignment is made on that day or
later (`dutyStart ≤ alignDay`).

**The defect.** Such an institution must align its acts by 24 July 2022 and can align them only from
4 July 2026: no conduct complies (`defect`). Every such institution is a case (`impossibleAt_of_notAligned`).

**Reading.** čl. 223a is an article *of the act*: 59/26 inserts it into the Zakon o zdravstvenoj zaštiti
among its transitional provisions, so "stupanja na snagu ovog zakona" is the act's entry into force under
its čl. 229, as "sa odredbama ovog zakona" in the same sentence is the act's provisions. Read as the entry
into force of 59/26, the duty is meetable (`amending_law_reading_meetable`), and st. 1 of the same article
(internship procedures begun before "stupanja na snagu ovog zakona" end under the earlier rules) reads most
naturally of 59/26's shorter internships: the legislator very likely meant that. On the literal reading st. 1
still has a meaning (it keeps the pre-2022 rules for procedures begun before 24 June 2022), so it does not
force the other reading. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0424CrossCheck

open BihLaw

/-- 57/22, published 16 June 2022 (`meta.json` "published", the masthead). -/
def published57_22 : Date := ⟨2022, 6, 16⟩

/-- The act's entry into force (čl. 229): the eighth day after publication. -/
def inForce57_22 : Date := published57_22.addDays 8

theorem inForce57_22_eq : inForce57_22 = ⟨2022, 6, 24⟩ := by decide

/-- "U roku do 30 dana od dana stupanja na snagu ovog zakona", read in the act. -/
def periodEnd : Date := inForce57_22.addDays 30

theorem periodEnd_eq : periodEnd = ⟨2022, 7, 24⟩ := by decide +kernel

/-- 59/26, published 26 June 2026 (`meta.json` notes). -/
def published59_26 : Date := ⟨2026, 6, 26⟩

/-- 59/26's entry into force (its čl. 4, eighth day): the day čl. 223a joins the act. -/
def dutyStart : Date := published59_26.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2026, 7, 4⟩ := by decide

/-- A health institution under čl. 223a st. 2, on the day the article enters into force. -/
structure Situation where
  /-- "zdravstvena ustanova" -/
  healthInstitution : Bool
  /-- its general acts ("svoje opšte akte") are not in line with the act as 59/26 amended it on the day
  čl. 223a enters into force -/
  notAlignedAtStart : Bool

/-- What the institution does: the day it aligns its general acts, and whether the acts are then in line
with the act's provisions ("sa odredbama ovog zakona"). -/
structure Conduct where
  alignDay : Date
  aligned : Bool

def zzz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službeni glasnik Republike Srpske 57/22, 62/25, 59/26",
    article }

/-- Complying with čl. 223a st. 2 when the period ends on `p`: the general acts are brought in line with
the act, on a day the duty governs (the provisions 59/26 wrote exist) and within the period. -/
def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.aligned = true ∧ dutyStart ≤ c.alignDay ∧ c.alignDay ≤ p

/-- čl. 223a st. 2, with the period ending on `p`. Condition: a health institution ("zdravstvena
ustanova") whose general acts are to be aligned. No exception is written. -/
def alignDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zzz "čl. 223a st. 2"
    enacted := 20260704
    scope := fun s => s.healthInstitution = true ∧ s.notAlignedAtStart = true
    deontic := .duty (CompliantBy p) }

/-- čl. 223a st. 2 as written: 30 days from the act's entry into force, 24 July 2022. -/
def alignDuty : Norm Situation Conduct := alignDutyBy periodEnd

/-- The witness: a health institution whose general acts are not in line with the amended act on
4 July 2026. -/
def witness : Situation := { healthInstitution := true, notAlignedAtStart := true }

/-- Every such institution is a case, for any count of the 30 days that ends before 4 July 2026. -/
theorem impossibleAt_of_notAligned {p : Date} (hp : p < dutyStart) (s : Situation)
    (he : s.healthInstitution = true) (hn : s.notAlignedAtStart = true) :
    ImpossibleDutyAt (alignDutyBy p) s := by
  refine ⟨⟨⟨he, hn⟩, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (alignDutyBy p) :=
  ⟨witness, impossibleAt_of_notAligned hp witness rfl rfl⟩

/-- čl. 223a st. 2 as written is an impossible duty: the period ended on 24 July 2022, the duty arose on
4 July 2026. -/
theorem defect : ImpossibleDuty alignDuty := by
  show ImpossibleDuty (alignDutyBy periodEnd)
  rw [periodEnd_eq]
  exact impossible_of_periodEnd (by rw [dutyStart_eq]; decide)

/-- The reading not taken: 30 days from 59/26's entry into force, 3 August 2026. Read so, an institution
complies by aligning its acts on 4 July 2026. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (alignDutyBy (dutyStart.addDays 30)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (dutyStart.addDays 30)) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, rfl, Nat.le_refl _, by decide +kernel⟩

end BihLaw.Findings.Bih0424CrossCheck
