import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0526: bylaws and schools' general acts to be aligned "U roku do 30 dana od dana stupanja na snagu ovog zakona", a period that ended before the duties were written

Republika Srpska, Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied in `corpus/`, no official consolidated text), čl. 173a (the one 59/26 čl. 5 inserted:
"Poslije člana 173. dodaje se novi član 173a. koji glasi:"; the act has a second čl. 173a, from 92/20 čl. 26, which is
BIH-0527) and čl. 176a (59/26 čl. 6), both in GLAVA XVIII (transitional and final provisions): within 30 days "od
dana stupanja na snagu ovog zakona" the minister must align the bylaws, and the schools their general acts, "sa
odredbama ovog zakona".

**The reading.** Inside the act, "ovaj zakon" is the Zakon o srednjem obrazovanju i vaspitanju, whose entry into
force čl. 179 fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
Srpske“." (41/18 published 16 May 2018, act list of Službeni glasnik Republike Srpske 41/2018, read for BIH-0444;
in force 24 May 2018). Read so (`Reading.act`, the reading of BIH-0409, certified in MH-537), the 30 days ended on
23 June 2018, eight years before the National Assembly adopted 59/26 (17 June 2026, Broj: 02/1-021-798/26, "Datum:
17. jun 2026. godine" in the adopted text) and before it entered into force (4 July 2026, the eighth day after
publication on 26 June 2026, its čl. 7). 59/26 has seven articles: čl. 1–3 change čl. 104 st. 7, čl. 111 st. 2 and 4
and čl. 112 st. 7, 9 and 10, čl. 4–6 insert čl. 171a, 173a and 176a, and čl. 7 only fixes its entry into force; it
has no period of its own. The other reading (`Reading.amendingLaw`) counts from 59/26's entry into force; the duties
are then meetable (`amendingLaw_meetable`, `schools_amendingLaw_meetable`). `meta.json` records that the corpus reads
'ovog zakona' in čl. 171a, 173a (59/26) and 176a as the amending law, the evident intent; the finding rests on the
first reading and says so. This is the shape of BIH-0443 (the same 59/26 wording in the Zakon o osnovnom vaspitanju
i obrazovanju).
-/

namespace BihLaw.Findings.Bih0526

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 41/18: published 16 May 2018 (act list of Službeni glasnik Republike Srpske 41/2018, read in MH-545), in force on
the eighth day (čl. 179). -/
def published41 : Date := ⟨2018, 5, 16⟩
def inForce41 : Date := published41.addDays 8
theorem inForce41_eq : inForce41 = ⟨2018, 5, 24⟩ := by decide +kernel

/-- 59/26: adopted by the National Assembly on 17 June 2026 (Broj: 02/1-021-798/26, the adopted text), published on
26 June 2026 (`meta.json` notes), in force on the eighth day after publication (its čl. 7). -/
def adopted59 : Date := ⟨2026, 6, 17⟩
def published59 : Date := ⟨2026, 6, 26⟩
def inForce59 : Date := published59.addDays 8
theorem inForce59_eq : inForce59 = ⟨2026, 7, 4⟩ := by decide +kernel

/-- The last day of the 30 days "od dana stupanja na snagu ovog zakona", on each reading. -/
def deadline : Reading → Date
  | .act => inForce41.addDays 30
  | .amendingLaw => inForce59.addDays 30

theorem deadline_act : deadline .act = ⟨2018, 6, 23⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2026, 8, 3⟩ := by decide +kernel

/-- The minister or a school on a day, and the act it must align. -/
structure Situation where
  /-- the addressee is the minister ("ministar", čl. 173a) -/
  minister : Bool
  /-- the addressee is a school ("škole", čl. 176a) -/
  school : Bool
  /-- the day of the situation -/
  day : Date
  /-- the bylaw (for the minister) or the general act (for a school) departs from a provision as 59/26 wrote it
  (59/26 čl. 1–3: six months of work outside school in čl. 104 st. 7, the six-month internship of čl. 111 st. 2 and 4,
  the examination fees of čl. 112 st. 7 and 9 and the commission fees of st. 10) -/
  departsFrom59 : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26",
    article }

/-- čl. 173a (59/26): "U roku do 30 dana od dana stupanja na snagu ovog zakona ministar će uskladiti podzakonske akte
sa odredbama ovog zakona." ("ministar će uskladiti": the future tense of the act's transitional provisions states a
duty, as in čl. 173 "Ministar će u roku od godinu dana … donijeti pravilnike").

Conditions encoded: the addressee is the minister, on a day the article governs (from 59/26's entry into force,
4 July 2026; the article did not exist before). No exception is written elsewhere (čl. 175 keeps older bylaws in use
until those of čl. 172–174 are adopted; it does not dispense with aligning).

Complying (conduct: the day the minister adopts the aligning bylaw): a bylaw that departs from no provision 59/26
wrote needs nothing (counting it as complying only helps compliance); otherwise the aligning bylaw is adopted on a
calendar day no later than the last day of the 30 days, and not before the provisions it is aligned with were
adopted by the National Assembly (17 June 2026): a bylaw cannot be brought into line with provisions that are not
yet a law's. Any later bound (publication, entry into force) only makes compliance harder. -/
def alignAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 173a",
    enacted := 20260704,
    scope := fun s => s.minister = true ∧ inForce59 ≤ s.day,
    deontic := .duty fun s d =>
      s.departsFrom59 = false ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted59 ≤ d) }

/-- The article on the reading the finding rests on. -/
def align : Norm Situation Date := alignAt .act

/-- The witness: the minister on 4 July 2026, the day čl. 173a (59/26) enters into force, with a bylaw under the act
that departs from a provision 59/26 wrote (the rulebook on the professional examination of čl. 112 st. 17, say,
still stating a fee or an internship 59/26 replaced). The article governs it; complying would need the aligning
bylaw adopted by 23 June 2018 and not before 17 June 2026, and no day is both. -/
def witness : Situation := { minister := true, school := false, day := ⟨2026, 7, 4⟩, departsFrom59 := true }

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

/-- čl. 176a: "U roku do 30 dana od dana stupanja na snagu ovog zakona škole su dužne uskladiti svoje opšte akte sa
odredbama ovog zakona."

Conditions encoded: the addressee is a school, on a day the article governs (from 4 July 2026). čl. 176 (nine months
from the bylaws of čl. 172–174) is another duty on schools, not an exception to this one. Complying: a general act
that departs from no provision 59/26 wrote needs nothing; otherwise the aligning act is adopted on a calendar day no
later than the last day of the 30 days and not before 59/26 was adopted (17 June 2026). -/
def schoolsAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 176a",
    enacted := 20260704,
    scope := fun s => s.school = true ∧ inForce59 ≤ s.day,
    deontic := .duty fun s d =>
      s.departsFrom59 = false ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted59 ≤ d) }

/-- čl. 176a on the same reading is impossible too, for a school on 4 July 2026 whose general act departs from a
provision 59/26 wrote. -/
theorem defect_176a : ImpossibleDuty (schoolsAt .act) := by
  refine (impossibleDuty_iff (n := schoolsAt .act) rfl).2
    ⟨{ witness with minister := false, school := true }, ⟨⟨rfl, by decide +kernel⟩, by simp [schoolsAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted59) (by decide +kernel) ⟨h1, h2⟩

theorem schools_amendingLaw_meetable : ¬ ImpossibleDuty (schoolsAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := schoolsAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2026, 7, 20⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0526
