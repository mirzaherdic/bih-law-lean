import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0409, cross-check (MH-537)

Second formalization, written without reading `BihLaw.Findings.Bih0409` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-537 and the text in
`corpus/rs/zakon-o-uredjenju-prostora-i-gradjenju/` (40/13 with the later acts applied by the project;
the dates of publication are those its `meta.json` records from the gazette's act lists).

**The texts** (Закон о уређењу простора и грађењу, Službeni glasnik Republike Srpske 40/13, 2/15,
106/15, 3/16, 104/18, 84/19):

* čl. 191a, inserted into the act by 106/15 čl. 19 ("after čl. 191", the corpus edit list): "Јединице
  локалне самоуправе дужне су да у року од три мјесеца од дана ступања на снагу овог закона ускладе
  своје одлуке о уређењу простора и грађевинском земљишту са одредбама овог закона."
* čl. 199: "Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике
  Српске”."
* čl. 69 st. 1 and čl. 191: the decision on spatial arrangement and building land is a decision of the
  local assembly ("одлуком скупштине јединице локалне самоуправе").

**Dates** (`meta.json`): 40/13 published 16 May 2013, so in force on 24 May 2013 (čl. 199, eighth day,
the day of publication not counted: `Date.addDays 8`); 106/15 published 23 December 2015 and in force on
the eighth day after (its last article, as `meta.json` records), 31 December 2015. Three months from
24 May 2013 end on 24 August 2013 (`periodEnd`); the proof holds for any way of counting the months that
ends the period before 31 December 2015 (`impossible_of_periodEnd`), so it does not rest on the count.

**What complying means.** The unit's assembly adopts an aligning decision on a day `alignDay` within the
period. What is possible: čl. 191a governs only from the day 106/15 put it into the act, 31 December 2015,
and it asks for alignment with "одредбама овог закона", the provisions 106/15 had just changed. A unit whose
decision is not in line with them on that day can align it only by a decision adopted on that day or
later (`duty106Start ≤ alignDay`). A unit whose decision is already in line has nothing to do and complies
(`inLineAtStart`).

**The defect.** A unit whose decision is not in line with the act as amended when čl. 191a enters into force
must align it by 24 August 2013 and can align it only from 31 December 2015: no conduct complies
(`defect`). Every such unit is a case (`impossibleAt_of_not_in_line`).

**Reading.** čl. 191a is an article *of the act* (106/15 inserts it into the Zakon o uređenju prostora i
građenju rather than keeping it as a transitional article of its own), so "ступања на снагу овог закона"
is the act's entry into force under its čl. 199, and "одредбама овог закона" the act's provisions. Read
instead as the entry into force of 106/15, the duty is meetable (`amending_law_reading_meetable`): the
legislator very likely meant that, and a body applying čl. 191a may read it so. The finding rests on the
text as written.
-/

namespace BihLaw.Findings.Bih0409CrossCheck

open BihLaw

/-- 40/13, published 16 May 2013 (gazette act list, `meta.json` `published`). -/
def published40_13 : Date := ⟨2013, 5, 16⟩

/-- The act's entry into force (čl. 199): the eighth day after publication. -/
def inForce40_13 : Date := published40_13.addDays 8

theorem inForce40_13_eq : inForce40_13 = ⟨2013, 5, 24⟩ := by decide

/-- 106/15, published 23 December 2015 (`meta.json`). -/
def published106_15 : Date := ⟨2015, 12, 23⟩

/-- 106/15's entry into force, the eighth day after publication: the day čl. 191a joins the act. -/
def duty106Start : Date := published106_15.addDays 8

theorem duty106Start_eq : duty106Start = ⟨2015, 12, 31⟩ := by decide

/-- Three months from 24 May 2013. -/
def periodEnd : Date := ⟨2013, 8, 24⟩

/-- A local self-government unit under čl. 191a. -/
structure Situation where
  /-- "Јединице локалне самоуправе" -/
  lsgUnit : Bool
  /-- it has a decision on spatial arrangement and building land (čl. 69 st. 1, čl. 191) -/
  hasDecision : Bool
  /-- the decision is already in line with the act as amended on the day čl. 191a enters into force -/
  inLineAtStart : Bool

/-- The day the unit's assembly adopts the aligning decision. -/
structure Conduct where
  alignDay : Date

def zupg (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о уређењу простора и грађењу",
    gazette := "Službeni glasnik Republike Srpske 40/13, 2/15 (Odluka Ustavnog suda RS), 106/15, 3/16 (ispravka), 104/18 (Odluka Ustavnog suda RS), 84/19",
    article }

/-- Complying with čl. 191a when the period ends on `p`: the decision is in line already, or the
assembly aligns it within the period, on a day the duty governs. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.inLineAtStart = true ∨ (duty106Start ≤ c.alignDay ∧ c.alignDay ≤ p)

/-- čl. 191a, with the period ending on `p`. Conditions: a local self-government unit with a decision on
spatial arrangement and building land. -/
def alignDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zupg "čl. 191a"
    enacted := 20151231
    scope := fun s => s.lsgUnit = true ∧ s.hasDecision = true
    deontic := .duty (CompliantBy p) }

/-- čl. 191a as written: three months from the act's entry into force, 24 August 2013. -/
def alignDuty : Norm Situation Conduct := alignDutyBy periodEnd

/-- The witness: a municipality whose decision is not in line with the act as amended on 31 December
2015. -/
def witness : Situation := { lsgUnit := true, hasDecision := true, inLineAtStart := false }

/-- Every unit not in line when čl. 191a enters into force is a case, for any count of the three months
that ends before 31 December 2015. -/
theorem impossibleAt_of_not_in_line {p : Date} (hp : p < duty106Start) (s : Situation)
    (hu : s.lsgUnit = true) (hd : s.hasDecision = true) (hn : s.inLineAtStart = false) :
    ImpossibleDutyAt (alignDutyBy p) s := by
  refine ⟨⟨⟨hu, hd⟩, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p : Date} (hp : p < duty106Start) : ImpossibleDuty (alignDutyBy p) :=
  ⟨witness, impossibleAt_of_not_in_line hp witness rfl rfl rfl⟩

/-- čl. 191a as written is an impossible duty: the period ended on 24 August 2013, the duty arose on
31 December 2015. -/
theorem defect : ImpossibleDuty alignDuty :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: three months from 106/15's entry into force, 31 March 2016. Read so, a
unit complies by aligning on 31 December 2015. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (alignDutyBy ⟨2016, 3, 31⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2016, 3, 31⟩) rfl
    fun _ _ => ⟨⟨duty106Start⟩, Or.inr ⟨Nat.le_refl _, by decide⟩⟩

end BihLaw.Findings.Bih0409CrossCheck
