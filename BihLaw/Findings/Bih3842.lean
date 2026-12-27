import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-3842: the RS Minister of Finance to adopt the rulebook on tax depreciation under čl. 12a "u roku od 90 dana od dana stupanja na snagu ovog zakona", a period that ended in March 2016, before 1/17 wrote čl. 12a

RS Zakon o porezu na dobit, Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25. Formalized in MH-2583.

* čl. 61: "Ministar će u roku od 90 dana od dana stupanja na snagu ovog zakona donijeti: … 2) Pravilnik o amortizaciji stalnih sredstava u poreske svrhe
  (član 12a. stav 8),"
* čl. 64: "Ovaj zakon objavljuje se u „Službenom glasniku Republike Srpske“, a stupa na snagu 1. januara 2016. godine."
* 1/17 (the Assembly's adopted text, read in MH-2583): čl. 6 inserts čl. 12a, whose st. 8 (st. 9 since 58/19) has the Minister adopt the rulebook. Čl. 20: "U
  članu 61. tačka 2) mijenja se i glasi: …"; the opening words of čl. 61 stay. Čl. 22, the final article: "Ovaj zakon se objavljuje u „Službenom glasniku
  Republike Srpske“, a stupa na snagu 1. januara 2017. godine." No article of 1/17 sets a period of its own for bylaws. The Assembly adopted it on 28
  December 2016.

**The reading.** Words an amending law writes into an act speak of that act, and here the words "ovog zakona" are even those of 2015, which 1/17 left alone. They
mean the Zakon o porezu na dobit, in force since 1 January 2016 (`Reading.act`, as in BIH-0409, 0595 and 3833). The 90 days ended on 31 March 2016. The other
reading (`Reading.amendingLaw`) counts from 1/17; the duty can then be met (`amendingLaw_meetable`).

Until 1/17 the same point named another rulebook, "Pravilnik o primjeni godišnjih amortizacionih stopa (član 12. stav 12)". That duty could be met and is not
the one formalized here.
-/

namespace BihLaw.Findings.Bih3842

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- Čl. 64. -/
def inForceAct : Date := ⟨2016, 1, 1⟩

/-- 1/17 čl. 22. -/
def inForce17 : Date := ⟨2017, 1, 1⟩

/-- The day the Assembly adopted 1/17, and with it čl. 12a. -/
def adopted17 : Date := ⟨2016, 12, 28⟩

/-- The last of the 90 days, the day of entry into force not counted. -/
def deadline : Reading → Date
  | .act => inForceAct.addDays 90
  | .amendingLaw => inForce17.addDays 90

theorem deadline_act : deadline .act = ⟨2016, 3, 31⟩ := by decide +kernel

theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2017, 4, 1⟩ := by decide +kernel

/-- The Minister on a day. -/
structure Situation where
  /-- the addressee is the Minister of Finance ("Ministar") -/
  minister : Bool
  /-- a rulebook under čl. 12a st. 8 is already adopted -/
  rulebookAdopted : Bool
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25", article }

/-- Čl. 61 t. 2 (quoted above). Conditions: the addressee is the Minister, on a day the point is in force as 1/17 wrote it. Complying (conduct: the day the rulebook
is adopted): nothing is left to do where the rulebook is adopted; otherwise it is adopted on a calendar day within the 90 days, and not before the Assembly adopted
čl. 12a, the provision it is based on. A later bound (entry into force) only makes compliance harder. -/
def adoptRulebook (r : Reading) : Norm Situation Date :=
  { source := src "čl. 61 t. 2",
    scope := fun s => s.minister = true ∧ inForce17 ≤ s.day,
    deontic := .duty fun s d => s.rulebookAdopted = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted17 ≤ d) }

/-- The witness in words: the Minister on 1 January 2017, the day čl. 12a enters into force, with no rulebook under it. Complying would need the rulebook adopted by
31 March 2016 and not before 28 December 2016, and no day is both. -/
theorem defect : ImpossibleDuty (adoptRulebook .act) := by
  refine (impossibleDuty_iff (n := adoptRulebook .act) rfl).2 ⟨⟨true, false, inForce17⟩, ⟨⟨rfl, Nat.le_refl _⟩, by simp [adoptRulebook]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact Bool.noConfusion h
  · rw [deadline_act] at h1
    exact not_between (a := ⟨2016, 3, 31⟩) (b := adopted17) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 1/17's entry into force the duty can be met in every situation (on that very day, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptRulebook .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptRulebook .amendingLaw) rfl
    fun _ _ => ⟨inForce17, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih3842
