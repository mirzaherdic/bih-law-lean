import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0529: regulations on agricultural land and forests to be aligned "у року од шест мјесеци од дана ступања на снагу овог закона", a period that ended before the duty was written

Republika Srpska, Закон о стварним правима (Službeni glasnik Republike Srpske 124/08, 3/09, 58/09, 95/11, 60/15,
18/16, 107/19, 1/21, 119/21, 21/26; amendments applied in `corpus/`, no official consolidated text), čl. 355 st. 3:
"Прописи о грађевинском земљишту, пољопривредном земљишту, шумама и шумском земљишту и други прописи који уређују
имовинска права на непокретностима, ускладиће се са Законом у року од шест мјесеци од дана ступања на снагу овог
закона." 95/11 čl. 13 replaced the paragraph whole (edit '95/11 čl. 13', replace_paragraph). The 124/08 paragraph,
read by MH-533 in the Assembly's adopted text, covered only building land, within three months of the start of
application: the duty for the regulations on agricultural land, forests and forest land and other property
regulations is new in 95/11.

**The reading.** Inside the act, "овај закон" is the Закон о стварним правима, whose entry into force čl. 357 fixes:
"Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”." (124/08
published 27 December 2008, `meta.json` `published`; in force 4 January 2009). Read so (`Reading.act`), the six
months ended on 4 July 2009, two years before 95/11 existed: its text was harmonised by the joint commission of the
National Assembly and the Council of Peoples and signed on 13 September 2011 (Broj: 01-1342/11, the gazette page;
`meta.json` notes), published on 21 September 2011 and in force on the eighth day, 29 September 2011 (`meta.json`
notes: each amending law is in force on the eighth day after publication). Counted from 95/11's entry into force
(`Reading.amendingLaw`) the duty is meetable (`amendingLaw_meetable`). The finding rests on the first reading.
-/

namespace BihLaw.Findings.Bih0529

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

/-- 124/08: published 27 December 2008 (act list of the gazette, `meta.json` `published`), in force on the eighth
day (čl. 357). -/
def published124 : Date := ⟨2008, 12, 27⟩
def inForce124 : Date := published124.addDays 8
theorem inForce124_eq : inForce124 = ⟨2009, 1, 4⟩ := by decide +kernel

/-- 95/11: its text fixed on 13 September 2011 (Broj: 01-1342/11 on the gazette page; the decree says the joint
commission harmonised it that day), published 21 September 2011 (act list of the gazette), in force on the eighth
day after publication (its last article; `meta.json` notes). -/
def adopted95 : Date := ⟨2011, 9, 13⟩
def published95 : Date := ⟨2011, 9, 21⟩
def inForce95 : Date := published95.addDays 8
theorem inForce95_eq : inForce95 = ⟨2011, 9, 29⟩ := by decide +kernel

def start : Reading → Date
  | .act => inForce124
  | .amendingLaw => inForce95

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2009, 7, 4⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2012, 3, 29⟩ := by decide +kernel

/-- A body that makes a regulation of the kinds the paragraph names, on a day, and that regulation. -/
structure Situation where
  /-- the regulation is one on agricultural land, forests and forest land, or another regulation governing property
  rights in real estate ("пољопривредном земљишту, шумама и шумском земљишту и други прописи који уређују имовинска
  права на непокретностима"), the kinds 95/11 added; building land is left out, its duty being older -/
  newlyCovered : Bool
  /-- the addressee is the body that makes that regulation (the paragraph names none: "ускладиће се", the future of
  the act's final provisions stating a duty; for a law the National Assembly, for a bylaw the Government or the
  ministry that adopted it) -/
  maker : Bool
  /-- the day of the situation -/
  day : Date
  /-- the regulation departs from the act as 95/11 left it: from a provision 95/11 wrote (čl. 324–326 on the
  conversion of rights in social and state property, čl. 330, 330a, 346, 349a) or by relying on one it deleted
  (čl. 350–354, among them čl. 350 'Пољопривредно и друго земљиште …' and čl. 351 'Забрана терета и дугорочног
  закупа') -/
  departsFrom95 : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о стварним правима",
    gazette := "Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26",
    article }

/-- čl. 355 st. 3 (quoted above).

Conditions encoded: a regulation of a kind 95/11 brought under the paragraph, its maker as addressee, on a day the
paragraph in its 95/11 wording governs (from 95/11's entry into force, 29 September 2011). No exception is written
elsewhere.

Complying (conduct: the day the maker adopts the aligning regulation): a regulation that departs from nothing 95/11
wrote or deleted needs nothing (counting it as complying only helps compliance); otherwise the aligning regulation
is adopted on a calendar day no later than the last day of the six months, and not before the text of 95/11 was
fixed (13 September 2011): a regulation cannot be brought into line with provisions that are not yet a law's. Any
later bound (publication, entry into force) only makes compliance harder. -/
def alignAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 355 st. 3",
    enacted := 20110929,
    scope := fun s => s.newlyCovered = true ∧ s.maker = true ∧ inForce95 ≤ s.day,
    deontic := .duty fun s d =>
      s.departsFrom95 = false ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted95 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def align : Norm Situation Date := alignAt .act

/-- The witness: the maker of a regulation on agricultural land on 29 September 2011, the day 95/11 enters into force,
whose regulation departs from the act as 95/11 left it. The paragraph governs it; complying would need an aligning
regulation adopted by 4 July 2009 and not before 13 September 2011, and no day is both. -/
def witness : Situation := { newlyCovered := true, maker := true, day := ⟨2011, 9, 29⟩, departsFrom95 := true }

theorem defect : ImpossibleDuty align := by
  refine (impossibleDuty_iff (n := align) rfl).2
    ⟨witness, ⟨⟨rfl, rfl, by decide +kernel⟩, by simp [align, alignAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted95) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 95/11's entry into force (to 29 March 2012), the duty can be met in every situation it
governs (an aligning regulation adopted on 15 December 2011, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (alignAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := alignAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2011, 12, 15⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0529
