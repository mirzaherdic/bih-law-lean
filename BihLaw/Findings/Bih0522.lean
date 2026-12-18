import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0522: bylaws and preschool institutions' general acts to be aligned "U roku do 30 dana od dana stupanja na snagu ovog zakona", a period that ended before the duties were written

Republika Srpska, Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25, 59/26;
amendments applied in `corpus/`, no official consolidated text), čl. 112a and čl. 114a st. 2, inserted into GLAVA XI
(transitional and final provisions) by 59/26 čl. 5 and 6: within 30 days "od dana stupanja na snagu ovog zakona" the
minister must align the bylaws, and the preschool institutions their general acts, "sa odredbama ovog zakona".

**The reading.** Inside the act, "ovaj zakon" is the Zakon o predškolskom vaspitanju i obrazovanju, whose entry into
force čl. 116 fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
Srpske“." (100/25 published 18 November 2025, `meta.json` `published`; in force 26 November 2025). Read so
(`Reading.act`, the reading of BIH-0409 and BIH-0443), the 30 days ended on 26 December 2025, before the National
Assembly adopted 59/26 (17 June 2026, Broj: 02/1-021-796/26) and six months before it entered into force (4 July
2026, the eighth day after publication on 26 June 2026, its čl. 7; `meta.json`). 59/26 states no period of its own:
its čl. 7 only fixes its entry into force. The other reading (`Reading.amendingLaw`) counts from 59/26's entry into
force; the duties are then meetable (`amendingLaw_meetable`, `institutions_amendingLaw_meetable`). `meta.json`
records that the corpus reads 'ovog zakona' in čl. 112a and 114a as the amending law, the evident intent (čl. 114
st. 1 already gives the institutions a year from 26 November 2025 to align their general acts with the act); the
finding rests on the first reading and says so.
-/

namespace BihLaw.Findings.Bih0522

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 100/25: published 18 November 2025 (the issue's masthead, `meta.json` `published`), in force on the eighth day
(čl. 116). -/
def published100 : Date := ⟨2025, 11, 18⟩
def inForce100 : Date := published100.addDays 8
theorem inForce100_eq : inForce100 = ⟨2025, 11, 26⟩ := by decide +kernel

/-- 59/26: adopted by the National Assembly on 17 June 2026 (Broj: 02/1-021-796/26, the adopted text), published on
26 June 2026 (`meta.json` notes), in force on the eighth day after publication (its čl. 7). -/
def adopted59 : Date := ⟨2026, 6, 17⟩
def published59 : Date := ⟨2026, 6, 26⟩
def inForce59 : Date := published59.addDays 8
theorem inForce59_eq : inForce59 = ⟨2026, 7, 4⟩ := by decide +kernel

/-- The last day of the 30 days "od dana stupanja na snagu ovog zakona", on each reading. -/
def deadline : Reading → Date
  | .act => inForce100.addDays 30
  | .amendingLaw => inForce59.addDays 30

theorem deadline_act : deadline .act = ⟨2025, 12, 26⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2026, 8, 3⟩ := by decide +kernel

/-- The minister or a preschool institution on a day, and the act it must align. -/
structure Situation where
  /-- the addressee is the minister ("ministar", čl. 112a) -/
  minister : Bool
  /-- the addressee is a preschool institution ("predškolske ustanove", čl. 114a st. 2) -/
  institution : Bool
  /-- the day of the situation -/
  day : Date
  /-- the bylaw (for the minister; čl. 112 st. 2 keeps the bylaws under the earlier law in use until the new ones)
  or the general act (for an institution) departs from a provision as 59/26 wrote it (59/26 čl. 1–4: six months
  instead of a year of work experience or internship in čl. 65 st. 3, 66 st. 1, 67 st. 2 and 69 st. 1) -/
  departsFrom59 : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26",
    article }

/-- čl. 112a: "U roku do 30 dana od dana stupanja na snagu ovog zakona ministar će uskladiti podzakonske akte sa
odredbama ovog zakona." ("ministar će uskladiti": the future tense of the act's transitional provisions states a
duty, as in čl. 112 st. 1 "Ministar će u roku od godinu dana … donijeti").

Conditions encoded: the addressee is the minister, on a day the article governs (from 59/26's entry into force,
4 July 2026; the article did not exist before). No exception is written elsewhere.

Complying (conduct: the day the minister adopts the aligning bylaw): a bylaw that departs from no provision 59/26
wrote needs nothing (counting it as complying only helps compliance); otherwise the aligning bylaw is adopted on a
calendar day no later than the last day of the 30 days, and not before the provisions it is aligned with were
adopted by the National Assembly (17 June 2026): a bylaw cannot be brought into line with provisions that are not
yet a law's. Any later bound (publication, entry into force) only makes compliance harder. -/
def alignAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 112a",
    enacted := 20260704,
    scope := fun s => s.minister = true ∧ inForce59 ≤ s.day,
    deontic := .duty fun s d =>
      s.departsFrom59 = false ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted59 ≤ d) }

/-- The article on the reading the finding rests on. -/
def align : Norm Situation Date := alignAt .act

/-- The witness: the minister on 4 July 2026, the day čl. 112a enters into force, with a bylaw that departs from a
provision 59/26 wrote (a rule on the internship or the professional examination, čl. 112 st. 1 t. 15, still stating
the year 59/26 cut to six months). The article governs it; complying would need the aligning bylaw adopted by
26 December 2025 and not before 17 June 2026, and no day is both. -/
def witness : Situation := { minister := true, institution := false, day := ⟨2026, 7, 4⟩, departsFrom59 := true }

theorem defect : ImpossibleDuty align := by
  refine (impossibleDuty_iff (n := align) rfl).2 ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [align, alignAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted59) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 59/26's entry into force (to 3 August 2026), the duty can be met in every situation it
governs (an aligning bylaw adopted on 20 July 2026, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (alignAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := alignAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2026, 7, 20⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

/-- čl. 114a st. 2: "U roku do 30 dana od dana stupanja na snagu ovog zakona predškolske ustanove su dužne svoje
opšte akte uskladiti sa odredbama ovog zakona."

Conditions encoded: the addressee is a preschool institution, on a day the paragraph governs (from 4 July 2026).
Complying: a general act that departs from no provision 59/26 wrote needs nothing; otherwise the aligning act is
adopted on a calendar day no later than the last day of the 30 days and not before 59/26 was adopted (17 June
2026). -/
def institutionsAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 114a st. 2",
    enacted := 20260704,
    scope := fun s => s.institution = true ∧ inForce59 ≤ s.day,
    deontic := .duty fun s d =>
      s.departsFrom59 = false ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted59 ≤ d) }

/-- čl. 114a st. 2 on the same reading is impossible too, for a preschool institution on 4 July 2026 whose general
act departs from a provision 59/26 wrote. -/
theorem defect_114a : ImpossibleDuty (institutionsAt .act) := by
  refine (impossibleDuty_iff (n := institutionsAt .act) rfl).2
    ⟨{ witness with minister := false, institution := true }, ⟨⟨rfl, by decide +kernel⟩, by simp [institutionsAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted59) (by decide +kernel) ⟨h1, h2⟩

theorem institutions_amendingLaw_meetable : ¬ ImpossibleDuty (institutionsAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := institutionsAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2026, 7, 20⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0522
