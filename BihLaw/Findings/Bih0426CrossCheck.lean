import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0426, cross-check (MH-564)

Second formalization, written without reading `BihLaw.Findings.Bih0426` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-564 and the text in
`corpus/rs/zakon-o-penzijskom-i-invalidskom-osiguranju/` (134/11 with the later laws and decisions
applied by the project, not an official consolidation; the dates are those its `meta.json` records).

**The texts** (Zakon o penzijskom i invalidskom osiguranju, Službeni glasnik Republike Srpske 134/11,
82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS),
105/24 (odluka Ustavnog suda RS)):

* čl. 179a, inserted into the act by 103/15 čl. 21 ("after čl. 179", the corpus edit list), in part
  "XI Prelazne i završne odredbe": "Fond će svoje opšte akte uskladiti sa odredbama ovog zakona u roku od
  60 dana od dana stupanja na snagu ovog zakona."
* čl. 185: "Ovaj zakon stupa na snagu narednog dana od dana objavljivanja u „Službenom glasniku Republike
  Srpske“."
* čl. 7 st. 2 defines the addressee: "Fondu za penzijsko i invalidsko osiguranje Republike Srpske (u daljem
  tekstu: Fond)".
* čl. 179 (134/11) already obliged the Fund to align "svoju organizaciju i opšte akte" with the act "u roku
  od 90 dana od dana stupanja na snagu ovog zakona", i.e. with the act of 2011.
* 103/15 rewrote, among others, čl. 19, 20, 42 st. 3, 46 st. 3, 47, 87 st. 2, 102, 112 st. 4, 141, 152 and
  deleted čl. 93 and 157–159: the provisions the general acts are to be aligned with.

**Dates** (`meta.json`): 134/11 published 31 December 2011, so in force on 1 January 2012 (čl. 185, "narednog
dana": `Date.addDays 1`); 60 days from that day end on 1 March 2012 (`periodEnd`, 2012 a leap year). 103/15
published 16 December 2015 and in force on 1 January 2016 (its čl. 22, as `meta.json` records; 103/15 is in
`corpus/` only through its edit list), the day čl. 179a joins the act (`dutyStart`). The proof holds for any
count of the 60 days that ends before 1 January 2016 (`impossible_of_periodEnd`); it needs only that 103/15
entered into force after 1 March 2012 (it was published in December 2015).

**What complying means.** The Fund aligns its general acts with the provisions of the act (`aligned`), on a
day `alignDay` within the period. What is possible: čl. 179a governs only from 1 January 2016, and the
provisions to align with include those 103/15 wrote, which were no law before it. The situation is the Fund on
1 January 2016 with general acts not in line with the provisions 103/15 wrote (`notAlignedAtStart`): the
alignment is made on that day or later (`dutyStart ≤ alignDay`).

**The defect.** The Fund must align its acts by 1 March 2012 and can align them only from 1 January 2016:
no conduct complies (`defect`).

**Reading.** čl. 179a is an article *of the act* (103/15 inserts it among the act's transitional and final
provisions and does not keep it as its own), so "stupanja na snagu ovog zakona" is the act's entry into force
under čl. 185, as "sa odredbama ovog zakona" in the same sentence is the act's provisions. Read as the entry
into force of 103/15, the duty is meetable (`amending_law_reading_meetable`): the legislator very likely
meant that, and the corpus's own note on čl. 179a says so. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0426CrossCheck

open BihLaw

/-- 134/11, published 31 December 2011 (`meta.json` "published", the act list). -/
def published134_11 : Date := ⟨2011, 12, 31⟩

/-- The act's entry into force (čl. 185): the day after publication. -/
def inForce134_11 : Date := published134_11.addDays 1

theorem inForce134_11_eq : inForce134_11 = ⟨2012, 1, 1⟩ := by decide

/-- "u roku od 60 dana od dana stupanja na snagu ovog zakona", read in the act. -/
def periodEnd : Date := inForce134_11.addDays 60

theorem periodEnd_eq : periodEnd = ⟨2012, 3, 1⟩ := by decide +kernel

/-- 103/15's entry into force (its čl. 22, `meta.json`): the day čl. 179a joins the act. -/
def dutyStart : Date := ⟨2016, 1, 1⟩

/-- The Fund under čl. 179a, on the day the article enters into force. -/
structure Situation where
  /-- "Fond": the Fond za penzijsko i invalidsko osiguranje Republike Srpske (čl. 7 st. 2) -/
  fund : Bool
  /-- its general acts ("svoje opšte akte") are not in line with the provisions 103/15 wrote on the day
  čl. 179a enters into force -/
  notAlignedAtStart : Bool

/-- What the Fund does: the day it aligns its general acts, and whether they are then in line with the
act's provisions. -/
structure Conduct where
  alignDay : Date
  aligned : Bool

def zpio (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

/-- Complying with čl. 179a when the period ends on `p`: the general acts are brought in line with the
act, on a day the duty governs and within the period. -/
def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.aligned = true ∧ dutyStart ≤ c.alignDay ∧ c.alignDay ≤ p

/-- čl. 179a, with the period ending on `p`. Condition: the Fund, whose general acts are to be aligned. No
exception is written. -/
def alignDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zpio "čl. 179a"
    enacted := 20160101
    scope := fun s => s.fund = true ∧ s.notAlignedAtStart = true
    deontic := .duty (CompliantBy p) }

/-- čl. 179a as written: 60 days from the act's entry into force, 1 March 2012. -/
def alignDuty : Norm Situation Conduct := alignDutyBy periodEnd

/-- The witness: the Fund on 1 January 2016 with general acts not in line with 103/15. -/
def witness : Situation := { fund := true, notAlignedAtStart := true }

theorem impossibleAt_of_notAligned {p : Date} (hp : p < dutyStart) (s : Situation)
    (hf : s.fund = true) (hn : s.notAlignedAtStart = true) :
    ImpossibleDutyAt (alignDutyBy p) s := by
  refine ⟨⟨⟨hf, hn⟩, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

/-- For any count of the 60 days that ends before 1 January 2016. -/
theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (alignDutyBy p) :=
  ⟨witness, impossibleAt_of_notAligned hp witness rfl rfl⟩

/-- čl. 179a as written is an impossible duty: the period ended on 1 March 2012, the duty arose on
1 January 2016. -/
theorem defect : ImpossibleDuty alignDuty := by
  show ImpossibleDuty (alignDutyBy periodEnd)
  rw [periodEnd_eq]
  exact impossible_of_periodEnd (by decide)

/-- The reading not taken: 60 days from 103/15's entry into force. Read so, the Fund complies by aligning
its acts on 1 January 2016. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (alignDutyBy (dutyStart.addDays 60)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (dutyStart.addDays 60)) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, rfl, Nat.le_refl _, by decide +kernel⟩

end BihLaw.Findings.Bih0426CrossCheck
