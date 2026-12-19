import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0564: the Ministry to adopt the preschool anti-discrimination rulebook "u roku od šest mjeseci od dana stupanja na snagu ovoga Zakona", a period that ended in 2009, seventeen years before the duty was written

Županija Posavska, Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj (Narodne novine Županije Posavske
8/08, 10/16, 11/22, 6/26; the amending laws applied in `corpus/`, no consolidated text), čl. 5 st. 3, written by 6/26
čl. 4, which replaced čl. 5 whole: "Ministarstvo prosvjete, znanosti, kulture i sporta Županije Posavske (u daljnjem
tekstu: Ministarstvo) dužno je donijeti Pravilnik o prepoznavanju, prevenciji i zaštiti od diskriminacije u
predškolskim ustanovama u roku od šest mjeseci od dana stupanja na snagu ovoga Zakona." (čl. 5 as 8/08 worded it held no
duty to adopt a bylaw.)

**The reading.** Inside the act, "ovaj Zakon" is the Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj,
whose entry into force čl. 97 fixes: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u " Narodnim novinama
Županije Posavske."" The act appeared in 8/08, the issue of 4 December 2008 (`meta.json` `published`, its masthead), so
it entered into force on 12 December 2008 and the six months ended on 12 June 2009 (`Reading.act`), seventeen years
before the Assembly adopted 6/26 (22 April 2026, Broj 01-02-28/26). 6/26 has 22 articles: čl. 1 to 20 amend or insert
provisions of the law, čl. 21 charges the Ministry with a consolidated text within a year "od dana stupanja na snagu
ovoga Zakona" and authorises the Assembly's committee to establish it, čl. 22 fixes its entry into force ("narednog dana
od dana objave", the issue of 16 May 2026, so 17 May 2026); no provision of its own sets the period of čl. 5 st. 3 (read
in the gazette issue 6/26). Counted from 6/26's entry into force (`Reading.amendingLaw`) the duty is meetable
(`amendingLaw_meetable`). The finding rests on the first reading, as BIH-0425 does; that 6/26's own čl. 21 uses "ovoga
Zakona" for the amending law shows what the Assembly meant, but čl. 21 stands in the amending law and čl. 5 st. 3 in the
act.
-/

namespace BihLaw.Findings.Bih0564

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths)

/-- 8/08: the issue of 4 December 2008 (`meta.json` `published`), in force on the eighth day after publication
(čl. 97). -/
def published8 : Date := ⟨2008, 12, 4⟩
def inForce8 : Date := published8.addDays 8
theorem inForce8_eq : inForce8 = ⟨2008, 12, 12⟩ := by decide +kernel

/-- 6/26: adopted by the Assembly on 22 April 2026 (Broj 01-02-28/26), the issue of 16 May 2026 (its masthead), in force
the next day (its čl. 22). -/
def adopted6 : Date := ⟨2026, 4, 22⟩
def published6 : Date := ⟨2026, 5, 16⟩
def inForce6 : Date := published6.addDays 1
theorem inForce6_eq : inForce6 = ⟨2026, 5, 17⟩ := by decide +kernel

/-- Which entry into force "stupanja na snagu ovoga Zakona" in čl. 5 st. 3 names. -/
inductive Reading where
  /-- the act the paragraph stands in (čl. 97): 12 December 2008 -/
  | act
  /-- the amending law 6/26 that wrote it: 17 May 2026 -/
  | amendingLaw
  deriving DecidableEq

def start : Reading → Date
  | .act => inForce8
  | .amendingLaw => inForce6

/-- The last day of the six months, the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2009, 6, 12⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2026, 11, 17⟩ := by decide +kernel

/-- The Ministry on a day. -/
structure Situation where
  /-- the addressee is the Ministarstvo prosvjete, znanosti, kulture i sporta Županije Posavske -/
  ministry : Bool
  /-- the rulebook the paragraph names was already in force before it was written: a Ministry that has it needs to do
  nothing -/
  hasRulebook : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26",
    article }

/-- čl. 5 st. 3 (quoted above).

Conditions encoded: the addressee is the Ministry, on a day the paragraph governs (from 6/26's entry into force,
17 May 2026; it did not exist before). No exception is written elsewhere.

Complying (conduct: the day the rulebook is adopted): a Ministry that already has it needs nothing (counting it as
complying only helps compliance); otherwise the rulebook is adopted on a calendar day no later than the last day of the
six months, and not before the Assembly adopted the paragraph that calls for it (22 April 2026): the rulebook implements
čl. 5. Any later bound (publication, entry into force) only makes compliance harder. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 5 st. 3",
    enacted := 20260517,
    scope := fun s => s.ministry = true ∧ inForce6 ≤ s.day,
    deontic := .duty fun s d => s.hasRulebook = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted6 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the Ministry on 17 May 2026, the day čl. 5 st. 3 enters into force, without the rulebook. The paragraph
governs it; complying would need the rulebook adopted by 12 June 2009 and not before 22 April 2026, and no day is
both. -/
def witness : Situation := { ministry := true, hasRulebook := false, day := ⟨2026, 5, 17⟩ }

theorem defect : ImpossibleDuty adopt := by
  refine (impossibleDuty_iff (n := adopt) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted6) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 6/26's entry into force (to 17 November 2026), the duty can be met in every situation it
governs (the rulebook adopted on 1 September 2026, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2026, 9, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0564
