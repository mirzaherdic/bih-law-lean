import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0528, cross-check (MH-570)

Second formalization, written without reading `BihLaw.Findings.Bih0528` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-570 and the text in `corpus/rs/zakon-o-stvarnim-pravima/`
(124/08 with its Ispravka, amending laws and Constitutional Court decisions applied by the project, not an official
consolidation; `meta.json`, edit list `scripts/corpus/amendments/rs-zakon-o-stvarnim-pravima.json`).

**The texts** (Закон о стварним правима, Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15,
18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26):

* čl. 348 st. 11, added by 60/15 čl. 2 (edit list: `insert_paragraph` after st. 10) to the act's article "Располагање
  непокретностима у својини Републике и јединица локалне самоуправе" in its final provisions: "Прописе из става 10. овог
  члана, Влада и скупштина јединице локалне самоуправе донијеће у року од три мјесеца од дана ступања на снагу овог
  закона." Conditions: the addressee (the Government for Republic property, the assembly of a local self-government unit
  for its own property) and the regulation st. 10 asks of it. No exception to st. 11 is written (st. 6 and the clause
  "ако посебним законом није другачије одређено" qualify st. 1, not st. 11).
* čl. 348 st. 10 (60/15 čl. 2): "Детаљније услове и начин за отуђење непокретности из става 7. овог члана, … уредбом
  прописује Влада за непокретности у својини Републике, односно правилником скупштине јединице локалне самоуправе за
  непокретности у својини јединице локалне самоуправе." st. 7 (60/15 čl. 2): "Изузетно од става 1. овог члана,
  непокретности … могу се отуђити испод тржишне цијене или без накнаде, а у циљу реализације инвестиционог пројекта …".
  The power and the regulations exist only from 60/15.
* čl. 357: "Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”." (Its
  former words on a later start of application, 1 July 2009 and then 1 January 2010 by 58/09, are gone, as `meta.json`
  reads U-105/20 (119/21); st. 11 counts from "ступања на снагу" anyway, and a period counted from either date of
  application would also have ended long before 2015: `impossible_of_periodEnd`.)

**Dates.** 124/08 published 27 December 2008 (meta.json `published`; act list of 124/2008, `gazette_toc.py`, checked again
in MH-570); in force on 4 January 2009 (čl. 357, `Date.addDays 8`); three months from that day end on 4 April 2009
(`periodEnd`, counted by hand as the same day three months later). 60/15 published 30 July 2015 (meta.json notes), in force
on the eighth day (its last article): 7 August 2015 (`dutyStart`).

**What complying means.** The addressee adopts its regulation (`adopts`) on a day not later than the period's end. What
the legal order makes possible: st. 11 governs only from 7 August 2015; a regulation not adopted on that day
(`notAdoptedAtStart`, the claim's situation, true of every case since st. 7 and 10 came with 60/15) can be adopted only on
that day or later.

**Reading.** st. 11 is a paragraph *of the act* (60/15 adds it to the act's čl. 348, whose st. 2, worded by 95/11, also
counts "у року од три мјесеца од ступања на снагу овог закона", and the act's own final articles use "овог закона" for the
act of 2008: čl. 355, 357). So "ступања на снагу овог закона" is the act's entry into force under čl. 357. Read as the
entry into force of 60/15 the duty is meetable (`amending_law_reading_meetable`); the legislator very likely meant that.
-/

namespace BihLaw.Findings.Bih0528CrossCheck

open BihLaw

/-- 124/08, published 27 December 2008 (meta.json). -/
def published124_08 : Date := ⟨2008, 12, 27⟩

/-- The act's entry into force (čl. 357). -/
def inForce124_08 : Date := published124_08.addDays 8

theorem inForce124_08_eq : inForce124_08 = ⟨2009, 1, 4⟩ := by decide

/-- Three months from 4 January 2009. -/
def periodEnd : Date := ⟨2009, 4, 4⟩

/-- 60/15, published 30 July 2015 (meta.json notes). -/
def published60_15 : Date := ⟨2015, 7, 30⟩

/-- 60/15 in force on the eighth day: čl. 348 st. 11 governs from this day. -/
def dutyStart : Date := published60_15.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2015, 8, 7⟩ := by decide

/-- Who is addressed, with the property its regulation covers. -/
inductive Addressee where
  /-- the Government, for property of the Republic (an uredba) -/
  | government
  /-- the assembly of a local self-government unit, for the unit's property (a pravilnik) -/
  | localAssembly
  | other
  deriving DecidableEq

/-- An addressee on the day 60/15 enters into force. -/
structure Situation where
  addressee : Addressee
  /-- its regulation of st. 10 on the conditions and manner of disposal under st. 7 is not adopted on 7 August 2015 -/
  notAdoptedAtStart : Bool

/-- Adopting the regulation on a day. -/
structure Conduct where
  adopts : Bool
  day : Date

def zsp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Закон о стварним правима",
    gazette := "Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26",
    article }

/-- Complying with a period ending on `p`: the regulation is adopted on a day up to `p`; one not adopted when the duty
arose is adopted on the duty's first day or later. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  c.adopts = true ∧ c.day ≤ p ∧ (s.notAdoptedAtStart = true → dutyStart ≤ c.day)

/-- čl. 348 st. 11 with a period ending on `p`: "Прописе из става 10. овог члана, Влада и скупштина јединице локалне
самоуправе донијеће у року од три мјесеца од дана ступања на снагу овог закона." Condition: the addressee is the
Government or a local assembly (st. 10 gives each its regulation). No exception. -/
def dutyBy (p : Date) : Norm Situation Conduct :=
  { source := zsp "čl. 348 st. 11"
    scope := fun s => s.addressee = .government ∨ s.addressee = .localAssembly
    deontic := .duty (CompliantBy p) }

/-- čl. 348 st. 11 as written: three months from 4 January 2009. -/
def duty : Norm Situation Conduct := dutyBy periodEnd

/-- The witness: the Government on 7 August 2015 without the uredba of st. 10. -/
def witness : Situation := { addressee := .government, notAdoptedAtStart := true }

theorem impossibleAt {p : Date} (hp : p < dutyStart) (s : Situation)
    (ha : s.addressee = .government ∨ s.addressee = .localAssembly) (hn : s.notAdoptedAtStart = true) :
    ImpossibleDutyAt (dutyBy p) s := by
  refine ⟨⟨ha, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  have h3 := h2 hn
  rw [Date.le_def] at h1 h3
  rw [Date.lt_def] at hp
  omega

/-- Any period ending before 7 August 2015 makes the duty impossible (also one counted from 1 July 2009 or 1 January
2010, the former dates of application). -/
theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (dutyBy p) :=
  ⟨witness, impossibleAt hp witness (Or.inl rfl) rfl⟩

/-- čl. 348 st. 11 as written is an impossible duty: the three months ended on 4 April 2009, the duty arose on
7 August 2015. -/
theorem defect : ImpossibleDuty duty :=
  impossible_of_periodEnd (by decide)

/-- The same for a local assembly and its pravilnik. -/
theorem defect_localAssembly :
    ImpossibleDutyAt duty { addressee := .localAssembly, notAdoptedAtStart := true } :=
  impossibleAt (by decide) _ (Or.inr rfl) rfl

/-- The reading not taken: three months from 60/15's entry into force, 7 November 2015. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (dutyBy ⟨2015, 11, 7⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2015, 11, 7⟩) rfl
    fun _ _ => ⟨⟨true, ⟨2015, 11, 7⟩⟩, rfl, Nat.le_refl _, fun _ => by decide⟩

end BihLaw.Findings.Bih0528CrossCheck
