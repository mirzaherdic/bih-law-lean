import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0422, cross-check (MH-550)

Second formalization, written without reading `BihLaw.Findings.Bih0422` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-550 and the text in
`corpus/rs/zakon-o-radu/` (1/16 with the later acts applied by the project, not an official
consolidation; the dates are those its `meta.json` records).

**The texts** (Zakon o radu, Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog
suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26):

* čl. 271g, inserted into the act by 119/21 čl. 18 ("after čl. 271v", the corpus edit list), in
  Glava XXII "Prelazne i završne odredbe" of the act: "Poslodavci koji sa radnicima imaju zaključene
  ugovore o radu na iznos plate prije oporezivanja dužni su da, u roku od 30 dana od dana stupanja na
  snagu ovog zakona, postojeće ugovore o radu usklade sa odredbama ovog zakona na način da postojeći
  iznos plate prije oporezivanja uvećaju za iznos doprinosa u skladu sa propisima o doprinosima koji su
  važili do 31. decembra 2021. godine."
* čl. 273: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
  Srpske“."
* čl. 271v and čl. 268a, inserted by the same 119/21 (čl. 18 and 17), use the same "od dana stupanja na
  snagu ovog zakona" (30 days for the bylaws, 60 days for the minister's Pravilnik o sadržaju pismenog
  obračuna plate): the same words, read the same way; neither is a condition of čl. 271g.
* The provisions to be aligned with, as 119/21 worded them: čl. 120 st. 1 "Radnik ostvaruje pravo na
  bruto platu, u skladu sa zakonom i kolektivnim ugovorom." (119/21 čl. 1) and čl. 121 st. 1 "Plata iz
  člana 120. stav 1. ovog zakona sastoji se od osnovne plate i uvećanja plate …, poreza na dohodak i
  doprinosa." (119/21 čl. 2).

**Dates** (`meta.json`): 1/16 published 12 January 2016, so in force on 20 January 2016 (čl. 273, eighth
day, the day of publication not counted); 30 days from that day end on 19 February 2016 (`periodEnd`).
119/21 published 29 December 2021 and in force on 1 January 2022 (`dutyStart`; its own last article is
not in `corpus/`, the date is the one `meta.json` records). The proof holds for any count of the 30 days
that ends before 1 January 2022 (`impossible_of_periodEnd`), so it rests only on 119/21 entering into force
after 19 February 2016.

**What complying means.** The employer amends its existing contracts so that the pre-tax wage is raised by
the contributions (`raisesByContributions`), on a day `alignDay` within the period. What is possible:
čl. 271g governs only from 1 January 2022, and it asks for alignment "sa odredbama ovog zakona", the
gross-wage rule 119/21 had just written into čl. 120 and 121. The situation is an employer whose contracts
still fix the pre-tax wage on 1 January 2022 (`preTaxContractsAtStart`): they exist then and are not yet
aligned, so an alignment is made on that day or later (`dutyStart ≤ alignDay`).

**The defect.** An employer with pre-tax-wage contracts on 1 January 2022 must align them by 19 February
2016 and can align them only from 1 January 2022: no conduct complies (`defect`). Every such employer is a
case (`impossibleAt_of_preTax`).

**Reading.** čl. 271g is an article *of the act* (119/21 inserts it into the Zakon o radu among the act's
transitional and final provisions), so "stupanja na snagu ovog zakona" is the act's entry into force under
its čl. 273, as "odredbama ovog zakona" in the same sentence are the act's provisions. Read instead as the
entry into force of 119/21, the duty is meetable (`amending_law_reading_meetable`): the legislator very
likely meant that, and a body applying čl. 271g may read it so. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0422CrossCheck

open BihLaw

/-- 1/16, published 12 January 2016 (`meta.json` notes). -/
def published1_16 : Date := ⟨2016, 1, 12⟩

/-- The act's entry into force (čl. 273): the eighth day after publication. -/
def inForce1_16 : Date := published1_16.addDays 8

theorem inForce1_16_eq : inForce1_16 = ⟨2016, 1, 20⟩ := by decide

/-- 30 days from the act's entry into force. -/
def periodEnd : Date := inForce1_16.addDays 30

theorem periodEnd_eq : periodEnd = ⟨2016, 2, 19⟩ := by decide +kernel

/-- 119/21's entry into force (`meta.json`): the day čl. 271g joins the act. -/
def dutyStart : Date := ⟨2022, 1, 1⟩

/-- An employer under čl. 271g, on the day the article enters into force. -/
structure Situation where
  /-- "Poslodavci" -/
  employer : Bool
  /-- "imaju zaključene ugovore o radu na iznos plate prije oporezivanja": contracts that still fix the
  pre-tax wage on the day čl. 271g enters into force -/
  preTaxContractsAtStart : Bool

/-- What the employer does: the day it amends the existing contracts, and whether the amendment raises the
pre-tax wage by the contributions ("postojeći iznos plate prije oporezivanja uvećaju za iznos doprinosa"). -/
structure Conduct where
  alignDay : Date
  raisesByContributions : Bool

def zor (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26",
    article }

/-- Complying with čl. 271g when the period ends on `p`: the contracts are amended so as to raise the pre-tax
wage by the contributions, on a day the duty governs and within the period. -/
def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.raisesByContributions = true ∧ dutyStart ≤ c.alignDay ∧ c.alignDay ≤ p

/-- čl. 271g, with the period ending on `p`. Conditions: an employer with employment contracts on the pre-tax
wage ("na iznos plate prije oporezivanja"). No exception is written. -/
def alignDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zor "čl. 271g"
    enacted := 20220101
    scope := fun s => s.employer = true ∧ s.preTaxContractsAtStart = true
    deontic := .duty (CompliantBy p) }

/-- čl. 271g as written: 30 days from the act's entry into force, 19 February 2016. -/
def alignDuty : Norm Situation Conduct := alignDutyBy periodEnd

/-- The witness: an employer whose contracts fix the pre-tax wage on 1 January 2022. -/
def witness : Situation := { employer := true, preTaxContractsAtStart := true }

/-- Every employer with pre-tax-wage contracts on the day čl. 271g enters into force is a case, for any count
of the 30 days that ends before that day. -/
theorem impossibleAt_of_preTax {p : Date} (hp : p < dutyStart) (s : Situation)
    (he : s.employer = true) (hn : s.preTaxContractsAtStart = true) :
    ImpossibleDutyAt (alignDutyBy p) s := by
  refine ⟨⟨⟨he, hn⟩, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (alignDutyBy p) :=
  ⟨witness, impossibleAt_of_preTax hp witness rfl rfl⟩

/-- čl. 271g as written is an impossible duty: the period ended on 19 February 2016, the duty arose on
1 January 2022. -/
theorem defect : ImpossibleDuty alignDuty := by
  show ImpossibleDuty (alignDutyBy periodEnd)
  rw [periodEnd_eq]
  exact impossible_of_periodEnd (by decide)

/-- The reading not taken: 30 days from 119/21's entry into force, 31 January 2022. Read so, an employer complies by raising
the wages on 1 January 2022. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (alignDutyBy ⟨2022, 1, 31⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2022, 1, 31⟩) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, rfl, Nat.le_refl _, by decide⟩

end BihLaw.Findings.Bih0422CrossCheck
