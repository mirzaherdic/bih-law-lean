import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0440: cantonal assemblies to align their laws "u roku od šest mjeseci od dana stupanja na snagu ovoga zakona", a period that ended before the duty was written

Federation of BiH, Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine
(Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24; amendments applied in
`corpus/`, no official consolidated text), čl. 116a, inserted into the transitional and final provisions (part IX)
by 4/10 čl. 44 ("Iza člana 116. dodaje se novi član 116a."): the cantonal assemblies must align the cantonal laws
on spatial planning "sa odredbama ovog zakona u roku od šest mjeseci od dana stupanja na snagu ovoga zakona".

**The reading.** Inside the act, "ovaj zakon" is the Zakon o prostornom planiranju i korištenju zemljišta, whose
entry into force čl. 118 fixes: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u ”Službenim novinama
Federacije BiH”." (2/06 published 18 January 2006, `meta.json` `published`; in force 26 January 2006). Read so
(`Reading.act`, the reading of BIH-0409), the six months ended on 26 July 2006, three and a half years before 4/10
was published (27 January 2010, act list of Službene novine FBiH 4/10) and entered into force (4 February 2010, the
eighth day, its čl. 46). 4/10 has no period of its own: its čl. 45 mandates the consolidated text and čl. 46 fixes
its entry into force. The other reading (`Reading.amendingLaw`) counts from 4/10's entry into force; the duty is then
meetable (`amendingLaw_meetable`). The finding rests on the first reading.
-/

namespace BihLaw.Findings.Bih0440

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

/-- 2/06: published 18 January 2006 (act list of the gazette, `meta.json` `published`), in force on the eighth day
(čl. 118). -/
def published2 : Date := ⟨2006, 1, 18⟩
def inForce2 : Date := published2.addDays 8
theorem inForce2_eq : inForce2 = ⟨2006, 1, 26⟩ := by decide

/-- 32/08: published 4 June 2008 (act list of Službene novine FBiH 32/08). 4/10 čl. 1 amends the act "br. 2/06,
72/07 i 32/08", so its provisions were adopted after this day: the earliest day the provisions 4/10 wrote can be
taken to exist. The day of their adoption by the two Houses is not printed on the register's page; any later floor
(adoption, publication on 27 January 2010, entry into force) only makes compliance harder. -/
def published32 : Date := ⟨2008, 6, 4⟩

/-- 4/10: published 27 January 2010 (act list of Službene novine FBiH 4/10), in force on the eighth day (its
čl. 46: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja"). -/
def published4 : Date := ⟨2010, 1, 27⟩
def inForce4 : Date := published4.addDays 8
theorem inForce4_eq : inForce4 = ⟨2010, 2, 4⟩ := by decide

def start : Reading → Date
  | .act => inForce2
  | .amendingLaw => inForce4

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2006, 7, 26⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2010, 8, 4⟩ := by decide

/-- A canton's assembly on a day, and its cantonal law on spatial planning. -/
structure Situation where
  /-- the addressee is a cantonal assembly ("Skupštine kantona") -/
  cantonalAssembly : Bool
  /-- the day of the situation -/
  day : Date
  /-- the canton's spatial-planning law departs from a provision as 4/10 wrote it (for instance the zoning plan
  4/10 čl. 2 and 7 added to the planning documents, čl. 6 and 22a–22c, or the location information of 4/10 čl. 22,
  čl. 46a–46e) -/
  departsFrom4 : Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
    article }

/-- čl. 116a: "Skupštine kantona dužne su uskladiti kantonalne zakone iz oblasti prostornog uređenja sa odredbama
ovog zakona u roku od šest mjeseci od dana stupanja na snagu ovoga zakona"

Conditions encoded: the addressee is a cantonal assembly, on a day the article governs (from 4/10's entry into
force, 4 February 2010; the article did not exist before). No exception is written elsewhere in the act.

Complying (conduct: the day the assembly adopts the aligning cantonal law): a canton whose law departs from no
provision 4/10 wrote needs nothing (counting every such canton as complying only helps compliance); otherwise the
aligning law is adopted on a calendar day no later than the last day of the six months, and not before the
provisions it is aligned with can exist (after 32/08 of 4 June 2008, which 4/10 amends): a law cannot be brought
into line with provisions that are not yet a law's. -/
def alignAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 116a",
    enacted := 20100204,
    scope := fun s => s.cantonalAssembly = true ∧ inForce4 ≤ s.day,
    deontic := .duty fun s d =>
      s.departsFrom4 = false ∨ (d.Valid ∧ d ≤ deadline r ∧ published32 ≤ d) }

/-- The article on the reading the finding rests on. -/
def align : Norm Situation Date := alignAt .act

/-- The witness: a cantonal assembly on 4 February 2010, the day čl. 116a enters into force, whose spatial-planning
law departs from a provision 4/10 wrote. The article governs it; complying would need an aligning law adopted by
26 July 2006 and not before 4 June 2008, and no day is both. -/
def witness : Situation := { cantonalAssembly := true, day := ⟨2010, 2, 4⟩, departsFrom4 := true }

theorem defect : ImpossibleDuty align := by
  refine (impossibleDuty_iff (n := align) rfl).2 ⟨witness, ⟨⟨rfl, by decide⟩, by simp [align, alignAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := published32) (by decide) ⟨h1, h2⟩

/-- Control: counted from 4/10's entry into force (to 4 August 2010), the duty can be met in every situation it
governs (an aligning law adopted on 1 June 2010, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (alignAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := alignAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2010, 6, 1⟩, Or.inr ⟨by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0440
