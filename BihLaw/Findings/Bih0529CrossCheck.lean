import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0529, cross-check (MH-571)

Second formalization, written without reading `BihLaw.Findings.Bih0529` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-571 and the text in
`corpus/rs/zakon-o-stvarnim-pravima/` (124/08 with the Ispravka 3/09, 58/09, 95/11, 60/15, 107/19, 21/26 and three
decisions of the Constitutional Court of RS applied by the project, not an official consolidation; its `meta.json`
and the edit list `scripts/corpus/amendments/rs-zakon-o-stvarnim-pravima.json`), and, for the 2008 wording of
čl. 355 st. 3, the National Assembly's adopted text of 124/08 the corpus was built from (narodnaskupstinars.net,
`Zakon_o_stvarnim_pravima_0.zip`, first in `meta.json` `source_urls`).

**The texts** (Закон о стварним правима, Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11,
60/15, 18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26),
"ПЕТИ ДИО / II - ЗАВРШНЕ ОДРЕДБЕ":

* čl. 355 st. 3, as 95/11 čl. 13 replaced it (edit list, `replace_paragraph` by "95/11 čl. 13"): "Прописи о
  грађевинском земљишту, пољопривредном земљишту, шумама и шумском земљишту и други прописи који уређују имовинска
  права на непокретностима, ускладиће се са Законом у року од шест мјесеци од дана ступања на снагу овог закона."
* čl. 355 st. 3 as adopted in 2008 (124/08): "Propisi o građevinskom zemljištu će se usaglasiti s odredbama ovog
  zakona u roku od tri mjeseca od dana početka primjene ovog zakona." Building land only, three months, counted
  from the start of application. Regulations on agricultural land, on forests and forest land and the other
  regulations on property rights in immovables come under the duty only with 95/11.
* čl. 357: "Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”."
  (As adopted it went on "a počeće se primjenjivati dana 01.07.2009. godine"; 58/09 moved that day to 1 January
  2010; the clause is no longer in the text, `meta.json`. It does not matter, below.)
* čl. 355 st. 2 and čl. 356 st. 1 use "ступањем на снагу овог закона" / "до дана ступања на снагу овог закона" for
  the act's own entry into force.

**Dates** (`meta.json`). 124/08 published 27 December 2008, so the act is in force on 4 January 2009 (čl. 357,
`Date.addDays 8`); six months from that day end on 4 July 2009 (`periodEnd`, counted by hand; no count of six
months is longer than 184 days, `periodEnd_le`). 95/11 published 21 September 2011; each amending law is in force
on the eighth day after publication (its last article, `meta.json`): 29 September 2011 (`dutyStart`), the day the
present st. 3 joins the act. The proof needs only that the period ends before that day
(`impossible_of_periodEnd`); so it holds also for six months counted from either start of application the act
once set (1 July 2009, 1 January 2010: `application_date_reading`).

**Who is bound.** St. 3 is passive ("ускладиће се"): the duty lies on whoever makes the regulation; the formal
version need not name the body, as compliance is the regulation's alignment. The situation is a regulation of one
of the kinds st. 3 lists (`kind`), not aligned with the act on 29 September 2011 (`alignedAtStart = false`).

**What complying means.** The regulation is aligned with the act ("ускладиће се са Законом"): already aligned
when the duty arises (left disjunct of `CompliantBy`), or aligned (`aligns`) on a day `alignDay` within the
period. What is possible: st. 3 in this wording governs from 29 September 2011, so an alignment under it falls
on that day or later (`dutyStart ≤ alignDay`).

**The defect.** A regulation on agricultural land not aligned on 29 September 2011 had to be aligned by 4 July
2009 and can be aligned under the duty only from 29 September 2011: no conduct complies (`defect`). The same for
a regulation on forests (`defect_forests`) and for the other kinds (`impossibleAt_of_notAligned`).

**Reading.** St. 3 is a paragraph *of the act* (95/11 replaces st. 3 of čl. 355 of the Закон о стварним
правима), so "ступања на снагу овог закона" is the act's entry into force under čl. 357, as in čl. 355 st. 2 and
čl. 356 st. 1. Read instead as 95/11's entry into force, the duty is meetable (`amending_law_reading_meetable`):
the legislature very likely meant that. For building land a reader might hold that the 2008 duty went on; the
witness class (agricultural land, forests) is one the 2008 wording never reached, so that question does not
touch it. No exception is written.
-/

namespace BihLaw.Findings.Bih0529CrossCheck

open BihLaw

/-- 124/08, published 27 December 2008 (`meta.json` `published`, from the gazette's act list). -/
def published124_08 : Date := ⟨2008, 12, 27⟩

/-- The act's entry into force (čl. 357): the eighth day after publication. -/
def inForce124_08 : Date := published124_08.addDays 8

theorem inForce124_08_eq : inForce124_08 = ⟨2009, 1, 4⟩ := by decide +kernel

/-- Six months from 4 January 2009 ("у року од шест мјесеци од дана ступања на снагу овог закона"). -/
def periodEnd : Date := ⟨2009, 7, 4⟩

/-- No count of six months from 4 January 2009 ends later than 184 days after it. -/
theorem periodEnd_le : periodEnd ≤ inForce124_08.addDays 184 := by decide +kernel

theorem longest_count_eq : inForce124_08.addDays 184 = ⟨2009, 7, 7⟩ := by decide +kernel

/-- 95/11, published 21 September 2011 (`meta.json` notes). -/
def published95_11 : Date := ⟨2011, 9, 21⟩

/-- 95/11 in force on the eighth day after publication: st. 3 in its present wording governs from this day. -/
def dutyStart : Date := published95_11.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2011, 9, 29⟩ := by decide +kernel

/-- The kinds of regulation st. 3 lists. -/
inductive Kind where
  /-- "Прописи о грађевинском земљишту" -/
  | buildingLand
  /-- "пољопривредном земљишту" -/
  | agriculturalLand
  /-- "шумама и шумском земљишту" -/
  | forests
  /-- "други прописи који уређују имовинска права на непокретностима" -/
  | otherPropertyRights
  /-- any other regulation -/
  | unrelated
  deriving DecidableEq

/-- A regulation on the day st. 3 in its present wording enters into force. -/
structure Situation where
  kind : Kind
  /-- the regulation is already aligned with the act ("са Законом") on that day -/
  alignedAtStart : Bool

/-- What is done with the regulation: aligned with the act, and on which day. -/
structure Conduct where
  alignDay : Date
  /-- "ускладиће се са Законом" -/
  aligns : Bool

def zsp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Закон о стварним правима",
    gazette := "Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26",
    article }

/-- Complying with čl. 355 st. 3 when the period ends on `p`: the regulation already aligned, or aligned on a day
the duty governs and within the period. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.alignedAtStart = true ∨ (c.aligns = true ∧ dutyStart ≤ c.alignDay ∧ c.alignDay ≤ p)

/-- čl. 355 st. 3 (95/11), with the period ending on `p`. Its one condition: a regulation of a kind it lists
("Прописи о грађевинском земљишту, пољопривредном земљишту, шумама и шумском земљишту и други прописи који уређују
имовинска права на непокретностима"). No exception. -/
def alignDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zsp "čl. 355 st. 3"
    enacted := 20110929
    scope := fun s => s.kind ≠ .unrelated
    deontic := .duty (CompliantBy p) }

/-- čl. 355 st. 3 as written: six months from the act's entry into force, 4 July 2009. -/
def alignDuty : Norm Situation Conduct := alignDutyBy periodEnd

/-- The witness: a regulation on agricultural land not aligned with the act on 29 September 2011. -/
def witness : Situation := { kind := .agriculturalLand, alignedAtStart := false }

/-- A regulation of any listed kind, not aligned on the day the duty arises, is a case, for any period that ends
before that day. -/
theorem impossibleAt_of_notAligned {p : Date} (hp : p < dutyStart) (s : Situation)
    (hk : s.kind ≠ .unrelated) (hn : s.alignedAtStart = false) :
    ImpossibleDutyAt (alignDutyBy p) s := by
  refine ⟨⟨hk, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨_, h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (alignDutyBy p) :=
  ⟨witness, impossibleAt_of_notAligned hp witness (by decide +kernel) rfl⟩

/-- čl. 355 st. 3 as written is an impossible duty: the period ended on 4 July 2009, the duty to align a
regulation on agricultural land arose on 29 September 2011. -/
theorem defect : ImpossibleDuty alignDuty :=
  impossible_of_periodEnd (by decide +kernel)

/-- A regulation on forests and forest land not aligned on 29 September 2011 is a case too. -/
theorem defect_forests : ImpossibleDutyAt alignDuty { kind := .forests, alignedAtStart := false } :=
  impossibleAt_of_notAligned (by decide +kernel) _ (by decide +kernel) rfl

/-- The longest count of six months (184 days, to 7 July 2009): still impossible. -/
theorem longest_count : ImpossibleDuty (alignDutyBy (inForce124_08.addDays 184)) :=
  impossible_of_periodEnd (by decide +kernel)

/-- Six months from the later start of application the act once set (1 January 2010, 58/09): still impossible. -/
theorem application_date_reading : ImpossibleDuty (alignDutyBy ⟨2010, 7, 1⟩) :=
  impossible_of_periodEnd (by decide +kernel)

/-- The reading not taken: six months from 95/11's entry into force, 29 March 2012. Read so, the regulation is
aligned in time by aligning it on 29 September 2011. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (alignDutyBy ⟨2012, 3, 29⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2012, 3, 29⟩) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, Or.inr ⟨rfl, Nat.le_refl _, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0529CrossCheck
