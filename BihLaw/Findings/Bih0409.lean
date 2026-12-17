import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0409: local decisions to be aligned "у року од три мјесеца од дана ступања на снагу овог закона", a period that ended before the duty was written

Republika Srpska, Закон о уређењу простора и грађењу (Službeni glasnik Republike Srpske 40/13, 2/15, 106/15,
3/16, 104/18, 84/19; amendments applied in `corpus/`), čl. 191a, inserted into the transitional provisions by 106/15
čl. 19: local self-government units must align their decisions on spatial arrangement and building land with "одредбама
овог закона" within three months "од дана ступања на снагу овог закона".

**The reading.** Inside the act, "овај закон" is the Закон о уређењу простора и грађењу, whose entry into force
čl. 199 fixes: "Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”."
(40/13 published 16 May 2013, `meta.json` `published`; in force 24 May 2013). Read so (`Reading.act`), the three
months ended on 24 August 2013, more than two years before the National Assembly adopted 106/15 (10 December 2015)
and before it entered into force (31 December 2015, the eighth day after publication on 23 December 2015; dates from
`meta.json`). The other reading (`Reading.amendingLaw`) counts from 106/15's entry into force; the duty is then
meetable (`amendingLaw_meetable`). The finding rests on the first reading.
-/

namespace BihLaw.Findings.Bih0409

open BihLaw

/-- Two dates in the wrong order leave no day between them. -/
theorem not_between {a b d : Date} (h : a < b) : ¬ (d ≤ a ∧ b ≤ d) := by
  intro ⟨h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at h
  omega

/-- `k` months after `d`: the day with the same number `k` months later (used only where that day exists). -/
def plusMonths (d : Date) (k : Nat) : Date :=
  { year := d.year + (d.month - 1 + k) / 12, month := (d.month - 1 + k) % 12 + 1, day := d.day }

/-- 40/13: published 16 May 2013 (act list of the gazette, `meta.json` `published`), in force on the eighth day
(čl. 199). -/
def published40 : Date := ⟨2013, 5, 16⟩
def inForce40 : Date := published40.addDays 8
theorem inForce40_eq : inForce40 = ⟨2013, 5, 24⟩ := by decide

/-- 106/15: adopted by the National Assembly on 10 December 2015 (Broj: 02/1-021-1562/15), published on
23 December 2015, in force on the eighth day after publication (its last article; `meta.json` notes). -/
def adopted106 : Date := ⟨2015, 12, 10⟩
def published106 : Date := ⟨2015, 12, 23⟩
def inForce106 : Date := published106.addDays 8
theorem inForce106_eq : inForce106 = ⟨2015, 12, 31⟩ := by decide

/-- Which entry into force "ступања на снагу овог закона" in čl. 191a names. -/
inductive Reading where
  /-- the act the article stands in (čl. 199): 24 May 2013 -/
  | act
  /-- the amending law 106/15 that inserted it: 31 December 2015 -/
  | amendingLaw
  deriving DecidableEq

def start : Reading → Date
  | .act => inForce40
  | .amendingLaw => inForce106

/-- The last day of the three months, counted to the day of the same number in the third month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 3

theorem deadline_act : deadline .act = ⟨2013, 8, 24⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2016, 3, 31⟩ := by decide

/-- A local self-government unit on a day, and its decision on spatial arrangement and building land (čl. 69
st. 1: "одлуком скупштине јединице локалне самоуправе о уређењу простора и грађевинском земљишту"). -/
structure Situation where
  /-- the addressee is a local self-government unit -/
  lsg : Bool
  /-- the day of the situation -/
  day : Date
  /-- the unit's decision departs from a provision as 106/15 wrote it (106/15 čl. 3 changed what the decision of
  čl. 69 st. 1 may prescribe in čl. 75 st. 2; čl. 4 deleted čl. 84 and 85 of chapter III on building land) -/
  departsFrom106 : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о уређењу простора и грађењу",
    gazette := "Službeni glasnik Republike Srpske 40/13, 2/15 (Odluka Ustavnog suda RS), 106/15, 3/16 (ispravka), 104/18 (Odluka Ustavnog suda RS), 84/19",
    article }

/-- čl. 191a: "Јединице локалне самоуправе дужне су да у року од три мјесеца од дана ступања на снагу овог закона
ускладе своје одлуке о уређењу простора и грађевинском земљишту са одредбама овог закона."

Conditions encoded: the addressee is a local self-government unit, on a day the article governs (from 106/15's
entry into force, 31 December 2015; the article did not exist before). No exception is written elsewhere.

Complying (conduct: the day the unit's assembly adopts the aligning decision): a decision that departs from no
provision 106/15 wrote needs nothing (counting every such unit as complying only helps compliance); otherwise the
aligning decision is adopted on a calendar day no later than the last day of the three months, and not before
the provisions it is aligned with were adopted by the National Assembly (10 December 2015): a decision cannot be
brought into line with provisions that are not yet a law's. Any later bound (publication, entry into force) only
makes compliance harder. -/
def alignAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 191a",
    enacted := 20151231,
    scope := fun s => s.lsg = true ∧ inForce106 ≤ s.day,
    deontic := .duty fun s d =>
      s.departsFrom106 = false ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted106 ≤ d) }

/-- The article on the reading the finding rests on. -/
def align : Norm Situation Date := alignAt .act

/-- The witness: a local self-government unit on 31 December 2015, the day čl. 191a enters into force, whose
decision departs from a provision 106/15 wrote. The article governs it; complying would need an aligning
decision adopted by 24 August 2013 and not before 10 December 2015, and no day is both. -/
def witness : Situation := { lsg := true, day := ⟨2015, 12, 31⟩, departsFrom106 := true }

theorem defect : ImpossibleDuty align := by
  refine (impossibleDuty_iff (n := align) rfl).2 ⟨witness, ⟨⟨rfl, by decide⟩, by simp [align, alignAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted106) (by decide) ⟨h1, h2⟩

/-- Control: counted from 106/15's entry into force, the duty can be met in every situation it governs (an
aligning decision adopted on 15 January 2016, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (alignAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := alignAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2016, 1, 15⟩, Or.inr ⟨by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0409
