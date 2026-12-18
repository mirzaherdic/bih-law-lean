import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0520, cross-check (MH-569)

Second formalization, written without reading `BihLaw.Findings.Bih0520`, the finding's explanation, its
`FINDINGS.md` entry or the certifying PR (docs/method.md, "Cross-check"). Written from the claim in MH-569
and the text in `corpus/rs/zakon-o-poljoprivrednom-zemljistu/` (93/06 with the amending laws and decision
U-8/19 applied by the project, not an official consolidation; dates from its `meta.json`) and the edit list
`scripts/corpus/amendments/rs-zakon-o-poljoprivrednom-zemljistu.json`.

**The texts** (Закон о пољопривредном земљишту, Službeni glasnik Republike Srpske 93/06, 86/07, 14/10,
5/12, 58/19, Službeni glasnik BiH (U-8/19), 119/21, 106/22):

* čl. 78 (lead-in and item ђ)): "Министар ће у року од шест мјесеци од дана ступања на снагу овог закона
  донијети прописе: … ђ) Правилник о условима и начину давања у закуп пољопривредног земљишта у својини
  Републике". The lead-in, with its period, is 93/06's ("Министарство ће …"; 5/12 čl. 21 put "Министар" for
  "Министарство"). 5/12 čl. 21 added the item as е) ("Правилник о условима и начину давања у закуп
  пољопривредног земљишта у својини Републике"); 58/19 čl. 29 deleted item а) and relettered б)–е) as а)–ђ).
* čl. 83: "Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике
  Српске”."

**Dates** (`meta.json`). 93/06 published 26 September 2006, so the act is in force on 4 October 2006
(čl. 83, eighth day: `Date.addDays 8`); six months from that day end on 4 April 2007 (`periodEnd`). 5/12
published 23 January 2012, in force on the eighth day (its last article, `meta.json`), 31 January 2012
(`dutyStart`), the day the item joins čl. 78. The proof holds for any count of the period that ends before
31 January 2012 (`impossible_of_periodEnd`), also any count up to a year (`defect_any_count_within_year`).

**What complying means.** The Minister adopts the rulebook on the conditions and manner of leasing
agricultural land in Republic ownership (`adoptsLeaseRulebook`) on a day within the period. What is
possible: the item, the only text that asks for this rulebook in čl. 78, exists only from 31 January 2012.
The situation is the Minister on that day with no such rulebook (`leaseRulebookAtStart = false`); a rulebook
already adopted counts as compliance (left disjunct), so the witness excludes it, and any adoption is made on
31 January 2012 or later.

**Scope.** One condition: the addressee is the Minister (of agriculture, forestry and water management:
"Министарство" is that ministry, čl. 9 st. 2). The duty is the item ђ) alone; the other items of čl. 78 are
separate rulebooks. No exception is written.

**Reading.** Item ђ) stands in čl. 78 of the act, so "ступања на снагу овог закона" in its lead-in is the
act's entry into force under čl. 83. Read as 5/12's entry into force the duty is meetable
(`amending_law_reading_meetable`, to 31 July 2012). The finding rests on the literal reading.
-/

namespace BihLaw.Findings.Bih0520CrossCheck

open BihLaw

/-- 93/06, published 26 September 2006 (`meta.json`). -/
def published93_06 : Date := ⟨2006, 9, 26⟩

/-- The act's entry into force (čl. 83): the eighth day after publication. -/
def inForce93_06 : Date := published93_06.addDays 8

theorem inForce93_06_eq : inForce93_06 = ⟨2006, 10, 4⟩ := by decide

/-- "у року од шест мјесеци од дана ступања на снагу овог закона": 4 April 2007. -/
def periodEnd : Date := ⟨2007, 4, 4⟩

theorem periodEnd_valid : periodEnd.Valid := by decide

/-- 5/12, published 23 January 2012 (`meta.json`). -/
def published5_12 : Date := ⟨2012, 1, 23⟩

/-- 5/12's entry into force (eighth day): the day item ђ) (then е)) joins čl. 78. -/
def dutyStart : Date := published5_12.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2012, 1, 31⟩ := by decide

structure Situation where
  /-- "Министар" -/
  minister : Bool
  /-- a "Правилник о условима и начину давања у закуп пољопривредног земљишта у својини Републике" already
  adopted on the day the duty arises -/
  leaseRulebookAtStart : Bool

structure Conduct where
  adoptDay : Date
  /-- "Правилник о условима и начину давања у закуп пољопривредног земљишта у својини Републике" -/
  adoptsLeaseRulebook : Bool

def zpz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о пољопривредном земљишту",
    gazette := "Službeni glasnik Republike Srpske 93/06, 86/07, 14/10, 5/12, 58/19, Službeni glasnik BiH (U-8/19), 119/21, 106/22",
    article }

/-- Complying with čl. 78 item ђ) when the period ends on `p`. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.leaseRulebookAtStart = true ∨
    (c.adoptsLeaseRulebook = true ∧ dutyStart ≤ c.adoptDay ∧ c.adoptDay ≤ p)

/-- čl. 78 item ђ), with the period ending on `p`. One condition: the addressee is the Minister. -/
def leaseDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zpz "čl. 78"
    enacted := 20120131
    scope := fun s => s.minister = true
    deontic := .duty (CompliantBy p) }

/-- čl. 78 item ђ) as written: six months from the act's entry into force, 4 April 2007. -/
def leaseDuty : Norm Situation Conduct := leaseDutyBy periodEnd

/-- The witness: the Minister on 31 January 2012 with no leasing rulebook. -/
def witness : Situation := { minister := true, leaseRulebookAtStart := false }

theorem impossibleAt_of_noRulebook {p : Date} (hp : p < dutyStart) (s : Situation)
    (hmin : s.minister = true) (hno : s.leaseRulebookAtStart = false) :
    ImpossibleDutyAt (leaseDutyBy p) s := by
  refine ⟨⟨hmin, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨_, h1, h2⟩
  · rw [hno] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (leaseDutyBy p) :=
  ⟨witness, impossibleAt_of_noRulebook hp witness rfl rfl⟩

/-- čl. 78 item ђ) as written is an impossible duty: the period ended on 4 April 2007, the duty arose on
31 January 2012. -/
theorem defect : ImpossibleDuty leaseDuty :=
  impossible_of_periodEnd (by rw [dutyStart_eq]; decide)

/-- Any count of the six months up to a year from the act's entry into force ends before 31 January 2012. -/
theorem defect_any_count_within_year {p : Date} (hp : p ≤ inForce93_06.addDays 366) :
    ImpossibleDuty (leaseDutyBy p) := by
  apply impossible_of_periodEnd
  have h : inForce93_06.addDays 366 < dutyStart := by rw [inForce93_06_eq, dutyStart_eq]; decide +kernel
  rw [Date.le_def] at hp
  rw [Date.lt_def] at h ⊢
  omega

/-- The reading not taken: six months from 5/12's entry into force, 31 July 2012: meetable. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (leaseDutyBy ⟨2012, 7, 31⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2012, 7, 31⟩) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, Or.inr ⟨rfl, Nat.le_refl _, by rw [dutyStart_eq]; decide⟩⟩

end BihLaw.Findings.Bih0520CrossCheck
