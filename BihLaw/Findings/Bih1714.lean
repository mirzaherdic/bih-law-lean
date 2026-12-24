import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-1714: every registered residence to be checked "u roku od pet godina od dana stupanja na snagu ovog zakona", a period that ended before the article was written

State Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine (Službeni glasnik BiH 32/01, 56/08, 58/15), čl. 8a
st. 1: "Nadležni organi dužni su, u roku od pet godina od dana stupanja na snagu ovog zakona, za svakog državljanina s
evidentiranim prebivalištem izvršiti provjeru ispunjenosti uslova iz člana 8. st. 2., 3. i 4."

This wording was written by 58/15 (sluzbenilist.ba, read again in MH-1263): čl. 3 replaces čl. 8a, which 56/08 čl. 4 had
inserted with another content (annulment of a false registration); čl. 2 replaces čl. 8, whose st. 2 to 4 hold the
conditions to be checked. It was adopted on 15 July 2015 (second House, its preamble), published on 21 July 2015 (act list
of the gazette) and entered into force "osmog dana od dana objavljivanja" (its čl. 10). It has no period of its own.

**The reading.** Inside the act, "ovaj zakon" is the residence law, whose entry into force čl. 38 fixes: "Ovaj zakon stupa
na snagu 30 dana od dana objavljivanja u “ Službenom glasniku BiH“" (32/01, published 28 December 2001; in force 27
January 2002). Read so (`Reading.act`), the five years ended on 27 January 2007, eight years before 58/15 was adopted.
Counted from the entry into force of 58/15 (`Reading.amendingLaw`), which the legislature evidently meant, the duty is
meetable. The finding rests on the first reading, as BIH-0409 and BIH-0534.
-/

namespace BihLaw.Findings.Bih1714

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths Reading)

/-- 32/01: published 28 December 2001 (`meta.json` `published`), in force 30 days later (čl. 38). -/
def published32 : Date := ⟨2001, 12, 28⟩
def inForce32 : Date := published32.addDays 30
theorem inForce32_eq : inForce32 = ⟨2002, 1, 27⟩ := by decide +kernel

/-- 58/15: adopted 15 July 2015, published 21 July 2015, in force on the eighth day (its čl. 10). -/
def adopted58 : Date := ⟨2015, 7, 15⟩
def published58 : Date := ⟨2015, 7, 21⟩
def inForce58 : Date := published58.addDays 8
theorem inForce58_eq : inForce58 = ⟨2015, 7, 29⟩ := by decide +kernel

def start : Reading → Date
  | .act => inForce32
  | .amendingLaw => inForce58

/-- The last day of the five years. -/
def deadline (r : Reading) : Date := plusMonths (start r) 60

theorem deadline_act : deadline .act = ⟨2007, 1, 27⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2020, 7, 29⟩ := by decide +kernel

/-- An authority on a day, and one citizen in its register. -/
structure Situation where
  /-- the addressee is a competent authority of čl. 5 st. 1 -/
  competentAuthority : Bool
  /-- the day of the situation -/
  day : Date
  /-- the citizen's residence has been in the register since before 58/15 entered into force -/
  registered : Bool
  /-- the authority has already checked the conditions of čl. 8 st. 2, 3 and 4 for this citizen -/
  checked : Bool

/-- čl. 8a st. 1, first sentence (quoted above), for one citizen ("za svakog državljanina").

Conditions encoded: a competent authority, on a day the article governs (from 58/15's entry into force, 29 July 2015), and
a citizen with a registered residence. Only residences registered before that day are taken: a later one is checked when it
is registered (čl. 8 st. 2). No exception is written elsewhere; st. 2 and 3 say how to check, not whom.

Complying (conduct: the day the check is done): nothing more is needed where it has been done; otherwise it is done on a
calendar day no later than the last day of the five years, and not before the article and the conditions of čl. 8 st. 2 to
4 were adopted (15 July 2015): conditions no law yet sets cannot be checked. Any later bound only makes it harder. -/
def checkAt (r : Reading) : Norm Situation Date :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 32/01, 56/08, 58/15",
        article := "čl. 8a st. 1" }
    enacted := 20150729
    scope := fun s => s.competentAuthority = true ∧ inForce58 ≤ s.day ∧ s.registered = true
    deontic := .duty fun s d =>
      s.checked = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted58 ≤ d) }

/-- The article on the reading the finding rests on. -/
def check : Norm Situation Date := checkAt .act

/-- The witness: a competent authority on 29 July 2015, the day čl. 8a st. 1 enters into force, with a registered citizen
not yet checked. The check would have to be done by 27 January 2007 and not before 15 July 2015. -/
def witness : Situation :=
  { competentAuthority := true, day := ⟨2015, 7, 29⟩, registered := true, checked := false }

theorem defect : ImpossibleDuty check := by
  refine (impossibleDuty_iff (n := check) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel, rfl⟩, by simp [check, checkAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted58) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 58/15's entry into force (to 29 July 2020), the duty can be met in every situation it governs. -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (checkAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := checkAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2016, 2, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih1714
