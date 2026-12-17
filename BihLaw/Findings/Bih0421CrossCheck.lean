import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0421, cross-check (MH-550)

Second formalization, written without reading `BihLaw.Findings.Bih0421` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-550 and the text in
`corpus/rs/zakon-o-radu/` (1/16 with the later acts applied by the project, not an official
consolidation; the dates are those its `meta.json` records).

**The texts** (Zakon o radu, Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog
suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26):

* čl. 271a, inserted into the act by 66/18 čl. 5 ("after čl. 271", the corpus edit list), in
  Glava XXII "Prelazne i završne odredbe" of the act: "U roku od 30 dana od dana stupanja na snagu
  ovog zakona poslodavci koji sa radnicima imaju zaključene ugovore o radu na iznos plate nakon
  oporezivanja (neto plate) dužni su uskladiti postojeće ugovore o radu sa odredbama čl. 121. i 123.
  ovog zakona tako da postojeće iznose plata uvećaju za iznos poreza na dohodak u skladu sa odredbama
  zakona kojim se oporezuje dohodak."
* čl. 273: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
  Srpske“."
* čl. 271b (inserted with čl. 271a by 66/18 čl. 5) sets the same "30 dana od dana stupanja na snagu
  ovog zakona" for the makers of bylaws to align them with čl. 121 and 123: the same words, read the
  same way; it is not a condition of čl. 271a.
* čl. 264 st. 1 t. 32), added by 66/18 čl. 4, makes it an offence of the employer "ukoliko ne postupi
  u skladu sa odredbom člana 271a. ovog zakona": the time limit is enforced.
* čl. 121 and 123 as 66/18 čl. 1 and 2 worded them: the wage "je plata prije oporezivanja porezom na
  dohodak" (čl. 121 st. 3) and "U elementima za određivanje plate … sadržan je porez na dohodak"
  (čl. 123 st. 3). These are the provisions the contracts are to be aligned with.

**Dates** (`meta.json`): 1/16 published 12 January 2016, so in force on 20 January 2016 (čl. 273,
eighth day, the day of publication not counted: `Date.addDays 8`); 30 days from that day end on
19 February 2016 (`periodEnd`). 66/18 published 17 July 2018 and in force on 1 August 2018, the day
čl. 271a joins the act (`dutyStart`; the gazette page of 66/18's last article is not in `corpus/`, the
date is the one `meta.json` records). The proof holds for any count of the 30 days that ends before
1 August 2018 (`impossible_of_periodEnd`), so it rests neither on the count nor on the exact day 66/18
entered into force, only on its being after 19 February 2016 (it was published in 2018).

**What complying means.** The employer amends its existing contracts so that the wage is raised by the
income tax (`raisesByTax`), on a day `alignDay` within the period. What is possible: čl. 271a governs
only from 1 August 2018, and the alignment it asks for is "sa odredbama čl. 121. i 123." as 66/18 worded
them that day. The situation is an employer whose contracts still fix the net wage on 1 August 2018
(`netContractsAtStart`): the contracts it must align exist then and are not yet aligned, so an alignment
is made on that day or later (`dutyStart ≤ alignDay`).

**The defect.** An employer with net-wage contracts on 1 August 2018 must align them by 19 February 2016
and can align them only from 1 August 2018: no conduct complies (`defect`). Every such employer is a case
(`impossibleAt_of_net`).

**Reading.** čl. 271a is an article *of the act* (66/18 inserts it into the Zakon o radu, among the act's
transitional and final provisions, and does not keep it as an article of its own), so "stupanja na snagu
ovog zakona" is the act's entry into force under its čl. 273, as "ovog zakona" in "čl. 121. i 123. ovog
zakona" in the same sentence is the act. Read instead as the entry into force of 66/18, the duty is
meetable (`amending_law_reading_meetable`): the legislator very likely meant that, and an inspector or a
court applying čl. 264 st. 1 t. 32) may read it so. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0421CrossCheck

open BihLaw

/-- 1/16, published 12 January 2016 (`meta.json` notes). -/
def published1_16 : Date := ⟨2016, 1, 12⟩

/-- The act's entry into force (čl. 273): the eighth day after publication. -/
def inForce1_16 : Date := published1_16.addDays 8

theorem inForce1_16_eq : inForce1_16 = ⟨2016, 1, 20⟩ := by decide

/-- 30 days from the act's entry into force. -/
def periodEnd : Date := inForce1_16.addDays 30

theorem periodEnd_eq : periodEnd = ⟨2016, 2, 19⟩ := by decide +kernel

/-- 66/18's entry into force (`meta.json`): the day čl. 271a joins the act. -/
def dutyStart : Date := ⟨2018, 8, 1⟩

/-- An employer under čl. 271a, on the day the article enters into force. -/
structure Situation where
  /-- "poslodavci" -/
  employer : Bool
  /-- "imaju zaključene ugovore o radu na iznos plate nakon oporezivanja (neto plate)": contracts
  that still fix the net wage on the day čl. 271a enters into force -/
  netContractsAtStart : Bool

/-- What the employer does: the day it amends the existing contracts, and whether the amendment raises
the wage by the income tax ("tako da postojeće iznose plata uvećaju za iznos poreza na dohodak"). -/
structure Conduct where
  alignDay : Date
  raisesByTax : Bool

def zor (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26",
    article }

/-- Complying with čl. 271a when the period ends on `p`: the contracts are amended so as to raise the
wage by the income tax, on a day the duty governs and within the period. -/
def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.raisesByTax = true ∧ dutyStart ≤ c.alignDay ∧ c.alignDay ≤ p

/-- čl. 271a, with the period ending on `p`. Conditions: an employer with employment contracts on the
net wage ("na iznos plate nakon oporezivanja (neto plate)"). No exception is written. -/
def alignDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zor "čl. 271a"
    enacted := 20180801
    scope := fun s => s.employer = true ∧ s.netContractsAtStart = true
    deontic := .duty (CompliantBy p) }

/-- čl. 271a as written: 30 days from the act's entry into force, 19 February 2016. -/
def alignDuty : Norm Situation Conduct := alignDutyBy periodEnd

/-- The witness: an employer whose contracts fix the net wage on 1 August 2018. -/
def witness : Situation := { employer := true, netContractsAtStart := true }

/-- Every employer with net-wage contracts on the day čl. 271a enters into force is a case, for any count
of the 30 days that ends before that day. -/
theorem impossibleAt_of_net {p : Date} (hp : p < dutyStart) (s : Situation)
    (he : s.employer = true) (hn : s.netContractsAtStart = true) :
    ImpossibleDutyAt (alignDutyBy p) s := by
  refine ⟨⟨⟨he, hn⟩, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (alignDutyBy p) :=
  ⟨witness, impossibleAt_of_net hp witness rfl rfl⟩

/-- čl. 271a as written is an impossible duty: the period ended on 19 February 2016, the duty arose on
1 August 2018. -/
theorem defect : ImpossibleDuty alignDuty := by
  show ImpossibleDuty (alignDutyBy periodEnd)
  rw [periodEnd_eq]
  exact impossible_of_periodEnd (by decide)

/-- The reading not taken: 30 days from 66/18's entry into force, 31 August 2018. Read so, an employer complies by
raising the wages on 1 August 2018. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (alignDutyBy ⟨2018, 8, 31⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2018, 8, 31⟩) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, rfl, Nat.le_refl _, by decide⟩

end BihLaw.Findings.Bih0421CrossCheck
