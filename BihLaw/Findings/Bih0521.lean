import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409
import BihLaw.Findings.Bih0520

/-!
# BIH-0521: four rulebooks due "у року од шест мјесеци од дана ступања на снагу овог закона" (čl. 78a), a period that ended twelve years before the article was written

Republika Srpska, Закон о пољопривредном земљишту (Službeni glasnik Republike Srpske 93/06, 86/07, 14/10, 5/12,
58/19, Službeni glasnik BiH (U-8/19), 119/21, 106/22; amendments applied in `corpus/`, no official consolidated
text), čl. 78a, inserted into the transitional and final provisions (part IX) by 58/19 čl. 30: "Министар у року од
шест мјесеци од дана ступања на снагу овог закона доноси: а) … (члан 10. став 2), б) Правилник о методологији за
успостављање и праћење стања пољопривредног земљишта (члан 16а. став 5), в) … (члан 30. став 7), г) … (члан 70. став
5)." čl. 16a st. 5 ("Министар, уз сагласност министарства надлежног за заштиту животне средине, доноси правилник
којим се прописује методологија за успостављање и праћење стања пољопривредног земљишта."), the legal basis of item
б), was inserted by 58/19 čl. 8.

**The reading.** Inside the act, "овај закон" is the Закон о пољопривредном земљишту, whose entry into force čl. 83
fixes: "Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”." (93/06
published 26 September 2006; in force 4 October 2006). Read so (`Reading.act`, the reading of BIH-0409), the six
months ended on 4 April 2007, twelve years before the National Assembly adopted 58/19 (27 June 2019, Broj:
02/1-021-649/19) and before it entered into force (17 July 2019, the eighth day after publication on 9 July 2019;
`meta.json`). 58/19 states no period of its own. Counted from 58/19's entry into force (`Reading.amendingLaw`) the
duty is meetable.
-/

namespace BihLaw.Findings.Bih0521

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)
open BihLaw.Findings.Bih0520 (inForce93 inForce93_eq)

/-- 58/19: adopted by the National Assembly on 27 June 2019 (Broj: 02/1-021-649/19), published on 9 July 2019, in
force on the eighth day after publication (its last article; `meta.json` notes). -/
def adopted58 : Date := ⟨2019, 6, 27⟩
def published58 : Date := ⟨2019, 7, 9⟩
def inForce58 : Date := published58.addDays 8
theorem inForce58_eq : inForce58 = ⟨2019, 7, 17⟩ := by decide

def start : Reading → Date
  | .act => inForce93
  | .amendingLaw => inForce58

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2007, 4, 4⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2020, 1, 17⟩ := by decide

/-- The minister on a day, and the rulebook of item б) (čl. 16a st. 5). -/
structure Situation where
  /-- the addressee is the minister ("Министар"; čl. 10 st. 2) -/
  minister : Bool
  /-- the day of the situation -/
  day : Date
  /-- the minister has already adopted the rulebook of čl. 16a st. 5 -/
  adopted : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о пољопривредном земљишту",
    gazette := "Službeni glasnik Republike Srpske 93/06, 86/07, 14/10, 5/12, 58/19, Službeni glasnik BiH (U-8/19), 119/21, 106/22",
    article }

/-- čl. 78a, lead-in and item б): "Министар у року од шест мјесеци од дана ступања на снагу овог закона доноси: …
б) Правилник о методологији за успостављање и праћење стања пољопривредног земљишта (члан 16а. став 5)," (the
present tense "доноси" of a transitional article states a duty, as "Министар ће … донијети" in čl. 78).

Conditions encoded: the addressee is the minister, on a day the article governs (from 58/19's entry into force,
17 July 2019; the article did not exist before). No exception is written elsewhere in the act. The duty covers four
rulebooks; adopting the one of item б) in time is necessary to comply, so the compliance condition below is weaker
than the article's and its impossibility is the article's.

Complying (conduct: the day the minister adopts the rulebook of item б)): a minister who already has it needs
nothing (counting it as complying only helps compliance); otherwise it is adopted on a calendar day no later than
the last day of the six months, and not before its legal basis, čl. 16a st. 5, was adopted by the National Assembly
(27 June 2019): a rulebook "(члан 16а. став 5)" is one adopted on that paragraph, which did not exist before. Any
later bound (publication, entry into force) only makes compliance harder. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 78a",
    enacted := 20190717,
    scope := fun s => s.minister = true ∧ inForce58 ≤ s.day,
    deontic := .duty fun s d =>
      s.adopted = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted58 ≤ d) }

/-- The article on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the minister on 17 July 2019, the day čl. 78a enters into force, without the rulebook of čl. 16a
st. 5. The article governs it; complying would need that rulebook adopted by 4 April 2007 and not before 27 June
2019, and no day is both. -/
def witness : Situation := { minister := true, day := ⟨2019, 7, 17⟩, adopted := false }

theorem defect : ImpossibleDuty adopt := by
  refine (impossibleDuty_iff (n := adopt) rfl).2 ⟨witness, ⟨⟨rfl, by decide⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted58) (by decide) ⟨h1, h2⟩

/-- Control: counted from 58/19's entry into force (to 17 January 2020), the duty can be met in every situation it
governs (the rulebook adopted on 1 October 2019, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2019, 10, 1⟩, Or.inr ⟨by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0521
