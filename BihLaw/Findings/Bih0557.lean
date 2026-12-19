import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0557: the Ministry to adopt the implementing rules on extended stay in primary schools "u roku od tri mjeseca od dana stupanja na snagu ovoga Zakona", a period that ended in 2004, nearly nineteen years before the duty was written

Županija Posavska, Zakon o osnovnom školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22,
14/22, 7/23, 7/24; the later laws applied in `corpus/`, no official consolidation of them), čl. 33a st. 6, inserted by
7/23 čl. 2: "Provedbene propise iz stavaka 3. i 4. ovoga članka, Ministarstvo je dužno donijeti u roku od tri mjeseca od
dana stupanja na snagu ovoga Zakona." The implementing rules are the rulebook on the conditions and organisation of
extended stay (st. 3: "Uvjete i način organizacije i realizacije produženog boravka u osnovnoj školi propisuje ministar
pravilnikom.") and the framework programme (st. 4: "Okvirni program rada produženog boravka u osnovnoj školi … donosi
Ministarstvo."), both written by 7/23 čl. 2 too. ("Ministarstvo": the Ministarstvo prosvjete, znanosti, kulture i sporta
Županije Posavske, čl. 3a st. 2.)

**The reading.** Inside the act, "ovaj Zakon" is the Zakon o osnovnom školstvu, whose entry into force čl. 95 st. 1
fixes: "Ovaj Zakon stupa na snagu osmog dana od dana objave u „Narodnim novinama Županije Posavske“." (čl. 96 of the
law as published; the consolidated text 12/19 lists it as 3/04, čl. 96 tač. a). The law appeared in Narodne novine
Županije Posavske 3/04, the issue of 27 April 2004 (its masthead, "Orašje, 27. travnja 2004. godine"; adopted by the
Assembly on 24 April 2004, Broj 01-02-80/04; the register of 2004 lists it in issue 3), so it entered into force on
5 May 2004 and the three months ended on 5 August 2004 (`Reading.act`). Counted instead from the consolidated text 12/19
(15 November 2019; its čl. 97 applies it from publication, the eighth day after is taken here as the later bound) they
ended in February 2020 (`Reading.consolidated`, `consolidated_impossible`). Both are years before the Assembly adopted 7/23
(7 June 2023, Broj 01-02-60/23). 7/23 has 9 articles: čl. 1 to 8 amend or insert provisions of the law, čl. 9 fixes its
entry into force ("narednog dana od dana objave", the issue of 16 June 2023, so 17 June 2023); no provision of its own
sets the period (read in the gazette issue 7/23). Counted from 7/23's entry into force (`Reading.amendingLaw`) the duty
is meetable (`amendingLaw_meetable`). The finding rests on the first reading, as BIH-0425 does.
-/

namespace BihLaw.Findings.Bih0557

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths)

/-- 3/04: the issue of 27 April 2004 (its masthead), in force on the eighth day after publication (čl. 95 st. 1, čl. 96
as published). -/
def published3 : Date := ⟨2004, 4, 27⟩
def inForce3 : Date := published3.addDays 8
theorem inForce3_eq : inForce3 = ⟨2004, 5, 5⟩ := by decide +kernel

/-- 12/19 – prečišćeni tekst: 15 November 2019 (`meta.json` notes); the eighth day after it is the later bound. -/
def published12 : Date := ⟨2019, 11, 15⟩
def start12 : Date := published12.addDays 8
theorem start12_eq : start12 = ⟨2019, 11, 23⟩ := by decide +kernel

/-- 7/23: adopted by the Assembly on 7 June 2023 (Broj 01-02-60/23), the issue of 16 June 2023 (its masthead), in force
the next day (its čl. 9). -/
def adopted7 : Date := ⟨2023, 6, 7⟩
def published7 : Date := ⟨2023, 6, 16⟩
def inForce7 : Date := published7.addDays 1
theorem inForce7_eq : inForce7 = ⟨2023, 6, 17⟩ := by decide +kernel

/-- Which entry into force "stupanja na snagu ovoga Zakona" in čl. 33a st. 6 names. -/
inductive Reading where
  /-- the act the paragraph stands in (čl. 95 st. 1), as published in 3/04: 5 May 2004 -/
  | act
  /-- the consolidated text 12/19, at the latest: 23 November 2019 -/
  | consolidated
  /-- the amending law 7/23 that inserted it: 17 June 2023 -/
  | amendingLaw
  deriving DecidableEq

def start : Reading → Date
  | .act => inForce3
  | .consolidated => start12
  | .amendingLaw => inForce7

/-- The last day of the three months, the day of the same number in the third month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 3

theorem deadline_act : deadline .act = ⟨2004, 8, 5⟩ := by decide +kernel
theorem deadline_consolidated : deadline .consolidated = ⟨2020, 2, 23⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2023, 9, 17⟩ := by decide +kernel

/-- The Ministry on a day. -/
structure Situation where
  /-- the addressee is the Ministarstvo prosvjete, znanosti, kulture i sporta Županije Posavske -/
  ministry : Bool
  /-- the rulebook of st. 3 and the framework programme of st. 4 were both already in force before the paragraph was
  written: a Ministry that has them needs to do nothing -/
  hasRulebooks : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24",
    article }

/-- čl. 33a st. 6 (quoted above).

Conditions encoded: the addressee is the Ministry, on a day the paragraph governs (from 7/23's entry into force,
17 June 2023; it did not exist before). No exception is written elsewhere.

Complying (conduct: the day the implementing rules are adopted): a Ministry that already has both needs nothing
(counting it as complying only helps compliance); otherwise they are adopted on a calendar day no later than the last
day of the three months, and not before the Assembly adopted st. 3 and 4, which they implement (7 June 2023). Any later bound (publication, entry into force) only makes compliance harder. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 33a st. 6",
    enacted := 20230617,
    scope := fun s => s.ministry = true ∧ inForce7 ≤ s.day,
    deontic := .duty fun s d => s.hasRulebooks = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted7 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the Ministry on 17 June 2023, the day čl. 33a enters into force, with neither the rulebook of st. 3
nor the framework programme of st. 4. The paragraph governs it; complying would need them adopted by 5 August 2004 and
not before 7 June 2023, and no day is both. -/
def witness : Situation := { ministry := true, hasRulebooks := false, day := ⟨2023, 6, 17⟩ }

theorem impossibleAt (r : Reading) (hr : deadline r < adopted7) : ImpossibleDuty (adoptAt r) := by
  refine (impossibleDuty_iff (n := adoptAt r) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline r) (b := adopted7) hr ⟨h1, h2⟩

theorem defect : ImpossibleDuty adopt := impossibleAt .act (by decide +kernel)

/-- On the consolidated-text reading the period still ended three years before the duty was written. -/
theorem consolidated_impossible : ImpossibleDuty (adoptAt .consolidated) :=
  impossibleAt .consolidated (by decide +kernel)

/-- Control: counted from 7/23's entry into force (to 17 September 2023), the duty can be met in every situation it
governs (rules adopted on 1 September 2023, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2023, 9, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0557
