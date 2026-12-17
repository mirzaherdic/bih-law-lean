import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0446: the Government and local assemblies to adopt the regulations on building rights without charge "у року од шест мјесеци од дана ступања на снагу овог закона", a period that ended before the duty was written

Republika Srpska, Закон о стварним правима (Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11,
60/15, 18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26;
amendments applied in `corpus/`, no official consolidated text), čl. 348a st. 4, inserted into the final provisions
(ПЕТИ ДИО, II) by 60/15 čl. 3: the Government and the assembly of a local self-government unit adopt the regulations
of st. 3 (an уредба of the Government for real property of the Republic, a правилник of the local assembly for the
unit's real property) "у року од шест мјесеци од дана ступања на снагу овог закона".

**The reading.** Inside the act, "овај закон" is the Закон о стварним правима, whose entry into force čl. 357 fixes:
"Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”." (124/08 published
27 December 2008, `meta.json` `published`; in force 4 January 2009). Read so (`Reading.act`, the reading of BIH-0409,
certified in MH-537), the six months ended on 4 July 2009, six years before the National Assembly adopted 60/15
(16 July 2015, Broj: 02/1-021-898/15, `meta.json`) and before it entered into force (7 August 2015, the eighth day
after publication on 30 July 2015). The start of application čl. 357 once added (1 July 2009, moved to 1 January 2010
by 58/09, both gone after U-105/20) concerned application, not entry into force; counted from 1 January 2010 the six
months would still end in 2010. The other reading (`Reading.amendingLaw`) counts from 60/15's entry into force; the
duty is then meetable (`amendingLaw_meetable`). The finding rests on the first reading.
-/

namespace BihLaw.Findings.Bih0446

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

/-- 124/08: published 27 December 2008 (act list of the gazette, `meta.json` `published`), in force on the eighth day
(čl. 357). -/
def published124 : Date := ⟨2008, 12, 27⟩
def inForce124 : Date := published124.addDays 8
theorem inForce124_eq : inForce124 = ⟨2009, 1, 4⟩ := by decide

/-- 60/15: adopted by the National Assembly on 16 July 2015 (Broj: 02/1-021-898/15), published on 30 July 2015, in
force on the eighth day after publication (`meta.json` notes). -/
def adopted60 : Date := ⟨2015, 7, 16⟩
def published60 : Date := ⟨2015, 7, 30⟩
def inForce60 : Date := published60.addDays 8
theorem inForce60_eq : inForce60 = ⟨2015, 8, 7⟩ := by decide

def start : Reading → Date
  | .act => inForce124
  | .amendingLaw => inForce60

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2009, 7, 4⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2016, 2, 7⟩ := by decide

/-- The Government or a local assembly on a day, and its regulation under st. 3. -/
structure Situation where
  /-- the addressee is the Government ("Влада") or the assembly of a local self-government unit ("скупштина
  јединице локалне самоуправе") -/
  addressee : Bool
  /-- the day of the situation -/
  day : Date
  /-- the addressee has adopted its regulation of st. 3 (the уредба on building rights without charge on real
  property of the Republic, or the local правилник), the conditions and manner of establishing the right of st. 1
  and 2 that 60/15 created -/
  hasRegulation : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о стварним правима",
    gazette := "Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26",
    article }

/-- čl. 348a st. 4: "(4) Прописе из става 3. овог члана, Влада и скупштина јединице локалне самоуправе донијеће у
року од шест мјесеци од дана ступања на снагу овог закона." with st. 3: "(3) Детаљније услове и начин оснивања права
грађења на непокретностима из ст. 1. и 2. овог члана, уредбом прописује Влада за непокретности у својини Републике,
односно правилником скупштине јединице локалне самоуправе за непокретности у својини јединице локалне самоуправе."
("донијеће": the future tense states a duty, as čl. 348 st. 11 for the regulations of its st. 10).

Conditions encoded: the addressee is the Government or a local assembly, on a day the article governs (from 60/15's
entry into force, 7 August 2015; the article did not exist before). No exception is written elsewhere in the act.

Complying (conduct: the day the addressee adopts its regulation): an addressee that already has it needs nothing
(counting that as complying only helps compliance); otherwise the regulation is adopted on a calendar day no later
than the last day of the six months, and not before the provisions it implements were adopted by the National
Assembly (16 July 2015): a regulation of the conditions of a building right without charge "из ст. 1. и 2." cannot be
adopted under paragraphs that are not yet a law's. Any later bound (publication, entry into force) only makes
compliance harder. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 348a st. 4",
    enacted := 20150807,
    scope := fun s => s.addressee = true ∧ inForce60 ≤ s.day,
    deontic := .duty fun s d =>
      s.hasRegulation = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted60 ≤ d) }

/-- The article on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the Government on 7 August 2015, the day čl. 348a enters into force, without the уредба of st. 3.
The article governs it; complying would need the уредба adopted by 4 July 2009 and not before 16 July 2015, and no
day is both. -/
def witness : Situation := { addressee := true, day := ⟨2015, 8, 7⟩, hasRegulation := false }

theorem defect : ImpossibleDuty adopt := by
  refine (impossibleDuty_iff (n := adopt) rfl).2 ⟨witness, ⟨⟨rfl, by decide⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted60) (by decide) ⟨h1, h2⟩

/-- Control: counted from 60/15's entry into force (to 7 February 2016), the duty can be met in every situation it
governs (the regulation adopted on 1 December 2015, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2015, 12, 1⟩, Or.inr ⟨by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0446
