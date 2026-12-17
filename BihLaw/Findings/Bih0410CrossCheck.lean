import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0410, cross-check (MH-537)

Second formalization, written without reading `BihLaw.Findings.Bih0410` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-537 and the text in
`corpus/rs/zakon-o-uredjenju-prostora-i-gradjenju/` (40/13 with the later acts applied by the project;
the dates of publication are those its `meta.json` records from the gazette's act lists).

**The texts** (Закон о уређењу простора и грађењу, Službeni glasnik Republike Srpske 40/13, 2/15,
106/15, 3/16, 104/18, 84/19):

* čl. 194 st. 1: "Влада ће у року од шест мјесеци од дана ступања на снагу овог закона донијети:
  а) пропис из члана 5в. овог закона, б) пропис из члана 8. став 8. овог закона, в) пропис из члана 9.
  став 6. овог закона, г) пропис из члана 165. став 2. овог закона." The lead-in is the text of 40/13;
  84/19 čl. 29 inserted item а) and relettered the former а)–в) as б)–г) (the corpus edit list).
* čl. 5в st. 1, inserted by 84/19 čl. 1: "Влада Републике Српске доноси уредбу о електронском поступку
  размјене и обраде докумената и података приликом издавања локацијских услова, грађевинске и употребне
  дозволе."
* čl. 199: "Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике
  Српске”."

**Dates** (`meta.json`): 40/13 published 16 May 2013, in force 24 May 2013 (čl. 199: `Date.addDays 8`);
84/19 published 10 October 2019, in force on the eighth day after (its last article, as `meta.json`
records), 18 October 2019. Six months from 24 May 2013 end on 24 November 2013 (`periodEnd`); the proof
holds for any count of the months that ends the period before 18 October 2019 (`impossible_of_periodEnd`).

**What complying means.** The Government adopts the regulation "из члана 5в." within the period. What is
possible: the Government's power to adopt that regulation is čl. 5в st. 1, which is in the act only from
18 October 2019; a regulation adopted earlier is not one "из члана 5в." (`basisFrom ≤ adoptionDay`).

**The defect.** The Government on 18 October 2019, with no regulation under čl. 5в (none could exist), must
adopt it by 24 November 2013 and can adopt it only from 18 October 2019: no conduct complies (`defect`).

**Reading.** The time limit is the lead-in's, and the lead-in is the text 40/13 wrote for its own items:
"ступања на снагу овог закона" there is the act's entry into force under čl. 199, 24 May 2013, the day
from which the six months for items б)–г) (then а)–в)) have run. 84/19 put item а) under that same
lead-in, and one phrase of one sentence has one meaning for all its items. This is stronger than the
reading of a whole article inserted by an amending law (BIH-0409). Read as running from 84/19's entry into
force, the duty is meetable (`amending_law_reading_meetable`), but then the same words would set a
different day for items б)–г) of the same sentence. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0410CrossCheck

open BihLaw

/-- 40/13, published 16 May 2013 (gazette act list, `meta.json` `published`). -/
def published40_13 : Date := ⟨2013, 5, 16⟩

/-- The act's entry into force (čl. 199). -/
def inForce40_13 : Date := published40_13.addDays 8

theorem inForce40_13_eq : inForce40_13 = ⟨2013, 5, 24⟩ := by decide

/-- 84/19, published 10 October 2019 (`meta.json`). -/
def published84_19 : Date := ⟨2019, 10, 10⟩

/-- 84/19's entry into force: the day čl. 5в and item а) of čl. 194 st. 1 join the act. -/
def basisFrom : Date := published84_19.addDays 8

theorem basisFrom_eq : basisFrom = ⟨2019, 10, 18⟩ := by decide

/-- Six months from 24 May 2013. -/
def periodEnd : Date := ⟨2013, 11, 24⟩

/-- The addressee of čl. 194 st. 1 item а). -/
structure Situation where
  /-- "Влада" (of Republika Srpska, čl. 5в st. 1) -/
  government : Bool

/-- The day the Government adopts the regulation on the electronic procedure. -/
structure Conduct where
  adoptionDay : Date

def zupg (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о уређењу простора и грађењу",
    gazette := "Službeni glasnik Republike Srpske 40/13, 2/15 (Odluka Ustavnog suda RS), 106/15, 3/16 (ispravka), 104/18 (Odluka Ustavnog suda RS), 84/19",
    article }

/-- Complying with item а) when the period ends on `p`: the regulation of čl. 5в is adopted within the
period, on a day čl. 5в is in the act. -/
def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  basisFrom ≤ c.adoptionDay ∧ c.adoptionDay ≤ p

/-- čl. 194 st. 1 item а), with the period ending on `p`. Condition: the addressee is the Government. -/
def regulationDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zupg "čl. 194 st. 1"
    enacted := 20191018
    scope := fun s => s.government = true
    deontic := .duty (CompliantBy p) }

/-- Item а) as written: six months from the act's entry into force, 24 November 2013. -/
def regulationDuty : Norm Situation Conduct := regulationDutyBy periodEnd

/-- The witness: the Government of Republika Srpska on 18 October 2019. -/
def witness : Situation := { government := true }

theorem impossible_of_periodEnd {p : Date} (hp : p < basisFrom) :
    ImpossibleDuty (regulationDutyBy p) := by
  refine ⟨witness, ⟨rfl, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

/-- Item а) as written is an impossible duty: the period ended on 24 November 2013, the regulation's
legal basis exists from 18 October 2019. -/
theorem defect : ImpossibleDuty regulationDuty :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: six months from 84/19's entry into force, 18 April 2020. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (regulationDutyBy ⟨2020, 4, 18⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2020, 4, 18⟩) rfl
    fun _ _ => ⟨⟨basisFrom⟩, Nat.le_refl _, by decide⟩

end BihLaw.Findings.Bih0410CrossCheck
