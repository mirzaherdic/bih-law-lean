import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0520: the lease rulebook added to čl. 78 due "у року од шест мјесеци од дана ступања на снагу овог закона", a period that ended before the item was written

Republika Srpska, Закон о пољопривредном земљишту (Službeni glasnik Republike Srpske 93/06, 86/07, 14/10, 5/12,
58/19, Službeni glasnik BiH (U-8/19), 119/21, 106/22; amendments applied in `corpus/`, no official consolidated
text), čl. 78: "Министар ће у року од шест мјесеци од дана ступања на снагу овог закона донијети прописе: … ђ)
Правилник о условима и начину давања у закуп пољопривредног земљишта у својини Републике". 5/12 čl. 21 added the
item (as е); 58/19 čl. 29 deleted item а) and relettered it ђ)) and changed the lead-in's "Министарство ће" to
"Министар ће", leaving its period, the text of 93/06, as it was. čl. 59 st. 4 ("Министар доноси правилник којим се
прописују услови и начин давања у закуп пољопривредног земљишта у својини Републике."), the rulebook's legal basis,
is in the text 5/12 čl. 11 wrote when it replaced čl. 59 whole.

**The reading.** The lead-in is the text of 93/06; for the items of 93/06 its six months ran from the act's entry
into force (čl. 83: "Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике
Српске”."; 93/06 published 26 September 2006, `meta.json` `published`; in force 4 October 2006), and one lead-in
names one day. Read so (`Reading.act`, the reading of BIH-0410), item ђ) was due by 4 April 2007, while 5/12 was
adopted on 15 December 2011 (Broj: 01-2019/11) and entered into force on 31 January 2012 (published 23 January
2012, in force on the eighth day; `meta.json`). 5/12 states no period of its own for the item. Counted from 5/12's
entry into force (`Reading.amendingLaw`) it is meetable.
-/

namespace BihLaw.Findings.Bih0520

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

/-- 93/06: published 26 September 2006 (act list of the gazette, `meta.json` `published`), in force on the eighth
day (čl. 83). -/
def published93 : Date := ⟨2006, 9, 26⟩
def inForce93 : Date := published93.addDays 8
theorem inForce93_eq : inForce93 = ⟨2006, 10, 4⟩ := by decide

/-- 5/12: adopted by the National Assembly on 15 December 2011 (Broj: 01-2019/11), published on 23 January 2012,
in force on the eighth day after publication (its last article; `meta.json` notes). -/
def adopted5 : Date := ⟨2011, 12, 15⟩
def published5 : Date := ⟨2012, 1, 23⟩
def inForce5 : Date := published5.addDays 8
theorem inForce5_eq : inForce5 = ⟨2012, 1, 31⟩ := by decide

def start : Reading → Date
  | .act => inForce93
  | .amendingLaw => inForce5

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2007, 4, 4⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2012, 7, 31⟩ := by decide

/-- The minister on a day, and the lease rulebook. -/
structure Situation where
  /-- the addressee is the minister ("Министар"; čl. 10 st. 2: the minister of agriculture, forestry and water
  management) -/
  minister : Bool
  /-- the day of the situation -/
  day : Date
  /-- the minister has already adopted the rulebook of čl. 59 st. 4 -/
  adopted : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о пољопривредном земљишту",
    gazette := "Službeni glasnik Republike Srpske 93/06, 86/07, 14/10, 5/12, 58/19, Službeni glasnik BiH (U-8/19), 119/21, 106/22",
    article }

/-- čl. 78, lead-in and item ђ): "Министар ће у року од шест мјесеци од дана ступања на снагу овог закона донијети
прописе: … ђ) Правилник о условима и начину давања у закуп пољопривредног земљишта у својини Републике"
(legal basis: čl. 59 st. 4).

Conditions encoded: the addressee is the minister, on a day the item governs (from 5/12's entry into force,
31 January 2012; the item did not exist before). No exception is written elsewhere in the act.

Complying (conduct: the day the minister adopts the rulebook): a minister who already has the rulebook needs nothing
(counting it as complying only helps compliance); otherwise the rulebook is adopted on a calendar day no later than
the last day of the six months, and not before its legal basis, čl. 59 st. 4 as 5/12 wrote it, was adopted by the
National Assembly (15 December 2011): before 5/12 čl. 59 gave the decisions on leasing to the Government and no
basis for such a rulebook. Any later bound (publication, entry into force) only makes compliance harder. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 78",
    enacted := 20120131,
    scope := fun s => s.minister = true ∧ inForce5 ≤ s.day,
    deontic := .duty fun s d =>
      s.adopted = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted5 ≤ d) }

/-- The item on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the minister on 31 January 2012, the day item ђ) (then е)) enters into force, without the lease
rulebook. The item governs it; complying would need the rulebook adopted by 4 April 2007 and not before 15 December
2011, and no day is both. -/
def witness : Situation := { minister := true, day := ⟨2012, 1, 31⟩, adopted := false }

theorem defect : ImpossibleDuty adopt := by
  refine (impossibleDuty_iff (n := adopt) rfl).2 ⟨witness, ⟨⟨rfl, by decide⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted5) (by decide) ⟨h1, h2⟩

/-- Control: counted from 5/12's entry into force (to 31 July 2012), the duty can be met in every situation it
governs (the rulebook adopted on 1 March 2012, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2012, 3, 1⟩, Or.inr ⟨by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0520
