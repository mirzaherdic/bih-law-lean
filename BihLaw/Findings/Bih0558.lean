import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0558: the Ministry to adopt two rulebooks for secondary schools "u roku od šest mjeseci od dana stupanja na snagu ovoga Zakona", a period that ended in 2004, nearly twenty years before the duty was written

Županija Posavska, Zakon o srednjem školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22,
7/24; the later laws applied in `corpus/`, no official consolidation of them), čl. 4a st. 2, inserted by 7/24 čl. 5:
"Pravilnik o prepoznavanju, prevenciji i zaštiti od diskriminacije u srednjoj školi i Pravilnik o postupanju srednje
škole u slučaju nasilja, Ministarstvo dužno je donijeti u roku od šest mjeseci od dana stupanja na snagu ovoga
Zakona." ("Ministarstvo": the Ministarstvo prosvjete, znanosti, kulture i sporta Županije Posavske, čl. 2a st. 1 as 7/24
čl. 2 worded it.)

**The reading.** Inside the act, "ovaj Zakon" is the Zakon o srednjem školstvu, whose entry into force čl. 92 fixes:
"Ovaj Zakon stupa na snagu osmog dana od dana objave u „Narodnim novinama Županije Posavske“." (čl. 92 of the law as
published too; the consolidated text 12/19 lists it as 3/04, čl. 93 tač. a). The law appeared in Narodne novine
Županije Posavske 3/04, the issue of 27 April 2004 (its masthead, "Orašje, 27. travnja 2004. godine"; adopted by the
Assembly on 24 April 2004, Broj 01-02-81/04; the register of 2004 lists it in issue 3), so it entered into force on
5 May 2004 and the six months ended on 5 November 2004 (`Reading.act`). Counted instead from the consolidated text 12/19
(15 November 2019; its čl. 94 applies it from publication, the eighth day after is taken here as the later bound) they
ended in May 2020 (`Reading.consolidated`, `consolidated_impossible`). Both are years before the Assembly adopted 7/24
(21 May 2024, Broj 01-02-53/24). 7/24 has 30 articles: čl. 1 to 29 amend or insert provisions of the law, čl. 30 fixes
its entry into force ("narednog dana od dana objave", the issue of 31 May 2024, so 1 June 2024); no provision of its own
sets the period (read in the gazette issue 7/24). Counted from 7/24's entry into force (`Reading.amendingLaw`) the duty
is meetable (`amendingLaw_meetable`). The finding rests on the first reading, as BIH-0425 does.
-/

namespace BihLaw.Findings.Bih0558

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths)

/-- 3/04: the issue of 27 April 2004 (its masthead), in force on the eighth day after publication (čl. 92). -/
def published3 : Date := ⟨2004, 4, 27⟩
def inForce3 : Date := published3.addDays 8
theorem inForce3_eq : inForce3 = ⟨2004, 5, 5⟩ := by decide +kernel

/-- 12/19 – prečišćeni tekst: 15 November 2019 (`meta.json` notes); the eighth day after it is the later bound. -/
def published12 : Date := ⟨2019, 11, 15⟩
def start12 : Date := published12.addDays 8
theorem start12_eq : start12 = ⟨2019, 11, 23⟩ := by decide +kernel

/-- 7/24: adopted by the Assembly on 21 May 2024 (Broj 01-02-53/24), the issue of 31 May 2024 (its masthead), in force
the next day (its čl. 30). -/
def adopted7 : Date := ⟨2024, 5, 21⟩
def published7 : Date := ⟨2024, 5, 31⟩
def inForce7 : Date := published7.addDays 1
theorem inForce7_eq : inForce7 = ⟨2024, 6, 1⟩ := by decide +kernel

/-- Which entry into force "stupanja na snagu ovoga Zakona" in čl. 4a st. 2 names. -/
inductive Reading where
  /-- the act the paragraph stands in (čl. 92), as published in 3/04: 5 May 2004 -/
  | act
  /-- the consolidated text 12/19, at the latest: 23 November 2019 -/
  | consolidated
  /-- the amending law 7/24 that inserted it: 1 June 2024 -/
  | amendingLaw
  deriving DecidableEq

def start : Reading → Date
  | .act => inForce3
  | .consolidated => start12
  | .amendingLaw => inForce7

/-- The last day of the six months, the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2004, 11, 5⟩ := by decide +kernel
theorem deadline_consolidated : deadline .consolidated = ⟨2020, 5, 23⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2024, 12, 1⟩ := by decide +kernel

/-- The Ministry on a day. -/
structure Situation where
  /-- the addressee is the Ministarstvo prosvjete, znanosti, kulture i sporta Županije Posavske -/
  ministry : Bool
  /-- both rulebooks the paragraph names were already in force before it was written: a Ministry that has them needs
  to do nothing -/
  hasRulebooks : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o srednjem školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 7/24",
    article }

/-- čl. 4a st. 2 (quoted above).

Conditions encoded: the addressee is the Ministry, on a day the paragraph governs (from 7/24's entry into force,
1 June 2024; it did not exist before). No exception is written elsewhere.

Complying (conduct: the day the rulebooks are adopted): a Ministry that already has both rulebooks needs nothing
(counting it as complying only helps compliance); otherwise the rulebooks are adopted on a calendar day no later than
the last day of the six months, and not before the Assembly adopted the paragraph that calls for them (21 May 2024):
the rulebooks implement čl. 4a. Any later bound (publication, entry into force) only makes compliance harder. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 4a st. 2",
    enacted := 20240601,
    scope := fun s => s.ministry = true ∧ inForce7 ≤ s.day,
    deontic := .duty fun s d => s.hasRulebooks = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted7 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the Ministry on 1 June 2024, the day čl. 4a enters into force, without the two rulebooks. The
paragraph governs it; complying would need them adopted by 5 November 2004 and not before 21 May 2024, and no day is
both. -/
def witness : Situation := { ministry := true, hasRulebooks := false, day := ⟨2024, 6, 1⟩ }

theorem impossibleAt (r : Reading) (hr : deadline r < adopted7) : ImpossibleDuty (adoptAt r) := by
  refine (impossibleDuty_iff (n := adoptAt r) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline r) (b := adopted7) hr ⟨h1, h2⟩

theorem defect : ImpossibleDuty adopt := impossibleAt .act (by decide +kernel)

/-- On the consolidated-text reading the period still ended four years before the duty was written. -/
theorem consolidated_impossible : ImpossibleDuty (adoptAt .consolidated) :=
  impossibleAt .consolidated (by decide +kernel)

/-- Control: counted from 7/24's entry into force (to 1 December 2024), the duty can be met in every situation it
governs (rulebooks adopted on 1 September 2024, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2024, 9, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0558
