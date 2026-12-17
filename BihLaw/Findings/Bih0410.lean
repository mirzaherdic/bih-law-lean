import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0410: the regulation under čl. 5в due within six months of 24 May 2013, six years before čl. 5в existed

Republika Srpska, Закон о уређењу простора и грађењу (Službeni glasnik Republike Srpske 40/13, 2/15, 106/15,
3/16, 104/18, 84/19; amendments applied in `corpus/`), čl. 194 st. 1: "Влада ће у року од шест мјесеци од дана
ступања на снагу овог закона донијети: а) пропис из члана 5в. овог закона, …". 84/19 čl. 29 added item а) and
relettered the items of 40/13 (б) to г)), and left the lead-in of 40/13 unchanged. čl. 5в st. 1 ("Влада Републике
Српске доноси уредбу о електронском поступку …"), the regulation's legal basis, was inserted by 84/19 čl. 1.

**The reading.** The lead-in is the text of 40/13; for the items of 40/13 its six months ran from the act's entry
into force (čl. 199: "Овај закон ступа на снагу осмог дана од дана објављивања …"; 24 May 2013), and one lead-in
names one day. Read so (`Reading.act`), item а) was due by 24 November 2013, while 84/19 was adopted on
27 September 2019 (Broj: 02/1-021-924/19) and entered into force on 18 October 2019 (published 10 October 2019,
in force on the eighth day; `meta.json`). The same holds for st. 5 item в) (also added by 84/19 čl. 29 under a lead-in
of 40/13: the rulebook of čl. 91 st. 8, inserted by 84/19 čl. 12) and, on the reading of BIH-0409, for st. 8 (inserted
by 84/19 čl. 29, its own sentence naming the period: the Fund's rulebook of čl. 90а st. 4, inserted by 84/19 čl. 11).
Counted from 84/19's entry into force (`Reading.amendingLaw`) each is meetable.
-/

namespace BihLaw.Findings.Bih0410

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths inForce40 inForce40_eq Reading)

/-- 84/19: adopted 27 September 2019, published 10 October 2019, in force on the eighth day after publication
(its čl. 30; `meta.json` notes). -/
def adopted84 : Date := ⟨2019, 9, 27⟩
def published84 : Date := ⟨2019, 10, 10⟩
def inForce84 : Date := published84.addDays 8
theorem inForce84_eq : inForce84 = ⟨2019, 10, 18⟩ := by decide

def start : Reading → Date
  | .act => inForce40
  | .amendingLaw => inForce84

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2013, 11, 24⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2020, 4, 18⟩ := by decide

/-- The addressee (the Government, the minister or the Fund) on a day. -/
structure Situation where
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о уређењу простора и грађењу",
    gazette := "Službeni glasnik Republike Srpske 40/13, 2/15 (Odluka Ustavnog suda RS), 106/15, 3/16 (ispravka), 104/18 (Odluka Ustavnog suda RS), 84/19",
    article }

/-- A duty to adopt an implementing act "у року од шест мјесеци од дана ступања на снагу овог закона", inserted by
84/19, whose legal basis 84/19 also inserted.

Conditions encoded: a day on which the provision governs (from 84/19's entry into force, 18 October 2019; the item
did not exist before). The addressee is fixed by the provision and has no further condition; no exception is
written elsewhere.

Complying (conduct: the day the act is adopted): a calendar day no later than the last day of the period, and not
before the provision that is the act's legal basis was adopted by the National Assembly (27 September 2019): an act
"из члана 5в." (of čl. 91 st. 8, of čl. 90а st. 4) is one adopted on that provision, which did not exist before.
Any later bound (its entry into force) only makes compliance harder. -/
def adoptAt (article : String) (r : Reading) : Norm Situation Date :=
  { source := src article,
    enacted := 20191018,
    scope := fun s => inForce84 ≤ s.day,
    deontic := .duty fun _ d => d.Valid ∧ d ≤ deadline r ∧ adopted84 ≤ d }

/-- čl. 194 st. 1, lead-in and item а): "Влада ће у року од шест мјесеци од дана ступања на снагу овог закона
донијети: а) пропис из члана 5в. овог закона," (legal basis: čl. 5в st. 1, "Влада Републике Српске доноси уредбу о
електронском поступку размјене и обраде докумената и података приликом издавања локацијских услова, грађевинске и
употребне дозволе."). -/
def regulation : Norm Situation Date := adoptAt "čl. 194 st. 1" .act

/-- čl. 194 st. 5, lead-in and item в): "Министар ће у року од шест мјесеци од дана ступања на снагу овог закона
донијети: … в) правилник из члана 91. став 8. овог закона," (legal basis: čl. 91 st. 8, "… министар доноси
Правилник о редовним прегледима техничких система за гријање, вентилацију и хлађење зграде."). -/
def rulebookMinister : Norm Situation Date := adoptAt "čl. 194 st. 5" .act

/-- čl. 194 st. 8: "Фонд ће у року од шест мјесеци од дана ступања на снагу овог закона донијети правилник из члана
90а. став 4. овог закона." (legal basis: čl. 90а st. 4 and 5, the Register's rulebook). Read as BIH-0409 reads
čl. 191a. -/
def rulebookFund : Norm Situation Date := adoptAt "čl. 194 st. 8" .act

/-- The witness: the addressee on 18 October 2019, the day the item enters into force. -/
def witness : Situation := ⟨⟨2019, 10, 18⟩⟩

/-- Each of these duties, read with the act's entry into force, governs the witness and no adoption day meets
it: due by 24 November 2013, possible only from 27 September 2019. -/
theorem impossible (article : String) : ImpossibleDuty (adoptAt article .act) := by
  refine (impossibleDuty_iff (n := adoptAt article .act) rfl).2 ⟨witness, ⟨show inForce84 ≤ witness.day by decide, by simp [adoptAt]⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  exact not_between (a := deadline .act) (b := adopted84) (by decide) ⟨h1, h2⟩

theorem defect : ImpossibleDuty regulation := impossible _

theorem defect_st5 : ImpossibleDuty rulebookMinister := impossible _

theorem defect_st8 : ImpossibleDuty rulebookFund := impossible _

/-- Control: counted from 84/19's entry into force (to 18 April 2020), each duty can be met in every situation it
governs (adoption on 15 January 2020, for instance). -/
theorem amendingLaw_meetable (article : String) : ¬ ImpossibleDuty (adoptAt article .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt article .amendingLaw) rfl
    fun _ _ => ⟨⟨2020, 1, 15⟩, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih0410
