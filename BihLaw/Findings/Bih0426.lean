import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0426: the Pension Fund to align its general acts "u roku od 60 dana od dana stupanja na snagu ovog zakona", a period that ended almost four years before the duty was written

Republika Srpska, Zakon o penzijskom i invalidskom osiguranju (Službeni glasnik Republike Srpske 134/11, 82/13,
96/13, 103/15, 111/21, 15/22, 132/22, 43/23, 105/24; amendments applied in `corpus/`, no official consolidated text),
čl. 179a, inserted into the transitional and final provisions (XI) by 103/15 čl. 21: "Fond će svoje opšte akte
uskladiti sa odredbama ovog zakona u roku od 60 dana od dana stupanja na snagu ovog zakona."

**The reading.** Inside the act, "ovaj zakon" is the Zakon o penzijskom i invalidskom osiguranju of 2011, whose entry
into force čl. 185 fixes: "Ovaj zakon stupa na snagu narednog dana od dana objavljivanja u „Službenom glasniku
Republike Srpske“." (134/11 published 31 December 2011, `meta.json` `published`; in force 1 January 2012). Read so
(`Reading.act`), the 60 days ended on 1 March 2012, more than three years before the National Assembly adopted 103/15
(4 December 2015) and before it entered into force (1 January 2016, the day its čl. 22 fixes: "а ступа на снагу 1. јануара 2016. године", the
adopted text being Cyrillic). 103/15 has 22 articles: čl. 1 to 20 amend the law, čl. 21 inserts čl. 179a, čl. 22 provides
for publication and entry into force; no provision of its own sets the period (read in the Assembly's adopted text,
Broj: 02/1-021-1522/15). The other reading (`Reading.amendingLaw`) counts from 103/15's entry into force; the duty is
then meetable (`amendingLaw_meetable`). The finding rests on the first reading, as BIH-0409, BIH-0410 and BIH-0421 to
BIH-0423 do; BIH-0210 (rejected, no duty conflict between čl. 179 and 179a) took the other in passing.
-/

namespace BihLaw.Findings.Bih0426

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 134/11: published 31 December 2011 (`meta.json` `published`), in force on the next day (čl. 185). -/
def published134 : Date := ⟨2011, 12, 31⟩
def inForce134 : Date := published134.addDays 1
theorem inForce134_eq : inForce134 = ⟨2012, 1, 1⟩ := by decide +kernel

/-- 103/15: adopted by the National Assembly on 4 December 2015 (Broj: 02/1-021-1522/15, the adopted text),
published on 16 December 2015 (`meta.json` notes), in force on 1 January 2016 (its čl. 22). -/
def adopted103 : Date := ⟨2015, 12, 4⟩
def inForce103 : Date := ⟨2016, 1, 1⟩

/-- The last day of the 60 days "od dana stupanja na snagu ovog zakona", on each reading. -/
def deadline : Reading → Date
  | .act => inForce134.addDays 60
  | .amendingLaw => inForce103.addDays 60

theorem deadline_act : deadline .act = ⟨2012, 3, 1⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2016, 3, 1⟩ := by decide +kernel

/-- The Fund on a day. -/
structure Situation where
  /-- čl. 179a: "Fond" (the Fond za penzijsko i invalidsko osiguranje Republike Srpske) -/
  fund : Bool
  /-- the Fund's general acts depart from a provision as 103/15 wrote it (for instance čl. 11 t. v) without the
  residence in Brčko Distrikt, čl. 19 and 20 on voluntary insurance, the deleted čl. 45 st. 3 and 47 st. 2, čl. 102 st. 1 t. g), čl. 161 'po zakonu'):
  acts already in line need nothing -/
  departsFrom103 : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

/-- čl. 179a (quoted above).

Conditions encoded: the addressee is the Fund, on a day the article governs (from 103/15's entry into force,
1 January 2016; the article did not exist before). No exception is written elsewhere. čl. 179 (the Fund's
organisation and general acts within 90 days, from 134/11) is another duty and adds no condition.

Complying (conduct: the day the general acts are aligned): acts that depart from no provision 103/15 wrote need
nothing (counting it as complying only helps compliance); otherwise the aligning act is adopted on a calendar day no
later than the last day of the 60 days, and not before the provisions it is aligned with were adopted by the
National Assembly (4 December 2015): an act cannot be brought into line with provisions that are not yet a law's.
Any later bound (publication, entry into force) only makes compliance harder. -/
def alignAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 179a",
    enacted := 20160101,
    scope := fun s => s.fund = true ∧ inForce103 ≤ s.day,
    deontic := .duty fun s d => s.departsFrom103 = false ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted103 ≤ d) }

/-- The article on the reading the finding rests on. -/
def align : Norm Situation Date := alignAt .act

/-- The witness: the Fund on 1 January 2016, the day čl. 179a enters into force, with a general act that departs
from a provision 103/15 wrote. The article governs it; complying would need the act aligned by 1 March 2012 and not
before 4 December 2015, and no day is both. -/
def witness : Situation := { fund := true, departsFrom103 := true, day := ⟨2016, 1, 1⟩ }

theorem defect : ImpossibleDuty align := by
  refine (impossibleDuty_iff (n := align) rfl).2 ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [align, alignAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted103) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 103/15's entry into force (to 1 March 2016), the duty can be met in every situation it
governs (acts aligned on 1 February 2016, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (alignAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := alignAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2016, 2, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0426
