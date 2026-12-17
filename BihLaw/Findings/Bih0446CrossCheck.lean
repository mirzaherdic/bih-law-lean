import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0446, cross-check (MH-555)

Second formalization, written without reading `BihLaw.Findings.Bih0446` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-555 and the text in
`corpus/rs/zakon-o-stvarnim-pravima/` (124/08 with the Ispravka 3/09, 58/09, 95/11, 60/15, 107/19, 21/26 and three
decisions of the Constitutional Court of RS applied by the project, not an official consolidation; see its
`meta.json` and the edit list `scripts/corpus/amendments/rs-zakon-o-stvarnim-pravima.json`).

**The texts** (Закон о стварним правима, Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11,
60/15, 18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26),
in "ПЕТИ ДИО / II - ЗАВРШНЕ ОДРЕДБЕ" of the act:

* čl. 348a, inserted by 60/15 čl. 3 (st. 2 replaced by 21/26 čl. 1). St. 1: "Ради отклањања посљедица елементарних
  непогода и стамбеног збрињавања угроженог становништва, на непокретностима у својини Републике или јединице
  локалне самоуправе може се основати право грађења, без накнаде." St. 3: "Детаљније услове и начин оснивања права
  грађења на непокретностима из ст. 1. и 2. овог члана, уредбом прописује Влада за непокретности у својини
  Републике, односно правилником скупштине јединице локалне самоуправе за непокретности у својини јединице локалне
  самоуправе." St. 4: "Прописе из става 3. овог члана, Влада и скупштина јединице локалне самоуправе донијеће у
  року од шест мјесеци од дана ступања на снагу овог закона."
* čl. 357: "Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”."
  (Its second clause on the start of application, 1 July 2009, moved to 1 January 2010 by 58/09, is gone on the
  ingest's reading of U-105/20; see below for why it does not matter.)
* čl. 348 st. 2 and 11 and čl. 356 use "ступања на снагу овог закона" for the act; čl. 348 st. 11 (also 60/15)
  in the same form as čl. 348a st. 4.

**Dates.** 124/08 published 27 December 2008 and 60/15 on 30 July 2015 (meta.json, from the act lists). The act is
in force on 4 January 2009 (čl. 357, `Date.addDays 8`); six months end on 4 July 2009 (`periodEnd`, counted by
hand). 60/15 enters into force on the eighth day (meta.json): 7 August 2015 (`dutyStart`).

**What complying means.** The Government adopts the uredba of st. 3 (`adopts`) on a day within the period. What is
possible: st. 4 governs only from 7 August 2015, and the basis of the uredba (st. 3) exists only from then; in the
situation the uredba is not adopted on that day (`notAdoptedAtStart`), so any adoption falls on that day or later.

**The defect.** The Government had to adopt the uredba by 4 July 2009 and can do so only from 7 August 2015
(`defect`); any period end before 7 August 2015 gives the same (`impossible_of_periodEnd`), so it does not matter
whether the six months run from the entry into force or from either date of application the act once set
(1 July 2009 or 1 January 2010, `application_date_reading`). The local assemblies are bound alike (`defect_local`).

**Reading.** čl. 348a is an article *of the act*: 60/15 inserts it among the act's final provisions, and "овог
члана" and "овог закона" in it name the article and the act. So "ступања на снагу овог закона" is the act's entry
into force under čl. 357. Read as the entry into force of 60/15 the duty is meetable
(`amending_law_reading_meetable`); the legislator very likely meant that. No exception is written; st. 1 and 2 are
permissions to establish the right, not exceptions to st. 4.
-/

namespace BihLaw.Findings.Bih0446CrossCheck

open BihLaw

/-- 124/08, published 27 December 2008 (meta.json). -/
def published124_08 : Date := ⟨2008, 12, 27⟩

/-- The act's entry into force (čl. 357). -/
def inForce124_08 : Date := published124_08.addDays 8

theorem inForce124_08_eq : inForce124_08 = ⟨2009, 1, 4⟩ := by decide

/-- Six months from 4 January 2009. -/
def periodEnd : Date := ⟨2009, 7, 4⟩

/-- 60/15, published 30 July 2015 (meta.json). -/
def published60_15 : Date := ⟨2015, 7, 30⟩

/-- 60/15 in force on the eighth day after publication: čl. 348a governs from this day. -/
def dutyStart : Date := published60_15.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2015, 8, 7⟩ := by decide

/-- "Влада … за непокретности у својини Републике, односно … скупштине јединице локалне самоуправе за непокретности
у својини јединице локалне самоуправе". -/
inductive Body where
  | government
  | localAssembly
  | other
  deriving DecidableEq

structure Situation where
  body : Body
  /-- the regulation of st. 3 that this body must adopt (an uredba, or a pravilnik) is not adopted on the day
  čl. 348a enters into force -/
  notAdoptedAtStart : Bool

structure Conduct where
  adoptDay : Date
  adopts : Bool

def zsp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Закон о стварним правима",
    gazette := "Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26",
    article }

def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.adopts = true ∧ dutyStart ≤ c.adoptDay ∧ c.adoptDay ≤ p

/-- čl. 348a st. 4 with the period ending on `p`: "Прописе из става 3. овог члана, Влада и скупштина јединице
локалне самоуправе донијеће у року од шест мјесеци од дана ступања на снагу овог закона." Conditions: the
Government or a local assembly, its regulation of st. 3 not yet adopted. No exception. -/
def dutyBy (p : Date) : Norm Situation Conduct :=
  { source := zsp "čl. 348a st. 4"
    scope := fun s => (s.body = .government ∨ s.body = .localAssembly) ∧ s.notAdoptedAtStart = true
    deontic := .duty (CompliantBy p) }

/-- čl. 348a st. 4 as written: six months from 4 January 2009. -/
def duty : Norm Situation Conduct := dutyBy periodEnd

/-- The witness: the Government on 7 August 2015 without the uredba of st. 3. -/
def witness : Situation := { body := .government, notAdoptedAtStart := true }

theorem impossibleAt_of_notAdopted {p : Date} (hp : p < dutyStart) (s : Situation)
    (hb : s.body = .government ∨ s.body = .localAssembly) (hn : s.notAdoptedAtStart = true) :
    ImpossibleDutyAt (dutyBy p) s := by
  refine ⟨⟨⟨hb, hn⟩, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (dutyBy p) :=
  ⟨witness, impossibleAt_of_notAdopted hp witness (.inl rfl) rfl⟩

/-- čl. 348a st. 4 as written is an impossible duty: the period ended on 4 July 2009, the duty arose on
7 August 2015. -/
theorem defect : ImpossibleDuty duty :=
  impossible_of_periodEnd (by decide)

/-- A local assembly without its pravilnik is a case too. -/
theorem defect_local : ImpossibleDutyAt duty { body := .localAssembly, notAdoptedAtStart := true } :=
  impossibleAt_of_notAdopted (by decide) _ (.inr rfl) rfl

/-- Six months from the later of the two dates of application the act once set (1 January 2010): still impossible. -/
theorem application_date_reading : ImpossibleDuty (dutyBy ⟨2010, 7, 1⟩) :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: six months from 60/15's entry into force, 7 February 2016. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (dutyBy ⟨2016, 2, 7⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2016, 2, 7⟩) rfl
    fun _ _ => ⟨⟨⟨2016, 2, 7⟩, true⟩, rfl, by decide, Nat.le_refl _⟩

end BihLaw.Findings.Bih0446CrossCheck
