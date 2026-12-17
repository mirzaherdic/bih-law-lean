import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0428: the Banking Agency to adopt the bylaws the law provides for "u roku od šest mjeseci od dana stupanja na snagu ovog zakona", a period that ended eight years before the duty was written

Republika Srpska, Zakon o bankama Republike Srpske (Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24,
45/25; amendments applied in `corpus/`, no official consolidated text), čl. 291a st. 1, inserted into the
transitional and final provisions (Glava XIV) by 45/25 čl. 44: "Agencija će donijeti podzakonske propise predviđene
ovim zakonom u roku od šest mjeseci od dana stupanja na snagu ovog zakona."

**The reading.** Inside the act, "ovaj zakon" is the Zakon o bankama Republike Srpske of 2017, whose entry into force
čl. 296 fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavlјivanja u „Službenom glasniku Republike Srpske”."
(4/17 published 17 January 2017, `meta.json` `published`; in force 25 January 2017). Read so (`Reading.act`), the six
months ended on 25 July 2017, almost eight years before the National Assembly adopted 45/25 (15 May 2025) and before
it entered into force (7 June 2025, the eighth day after publication on 30 May 2025, its čl. 46). 45/25 has 46
articles: čl. 1 to 43 amend or insert provisions of the law, čl. 44 and 45 insert čl. 291a and 292a, čl. 46 fixes its
entry into force ("osim čl. 12, 13. i 14, koji stupaju na snagu šest mjeseci od dana stupanja na snagu ovog zakona",
the later entry into force of three amending articles, which sets no period for the bylaws); no provision of its own
sets the period of čl. 291a (read in the Assembly's adopted text, Broj: 02/1-021-650/25). The other reading
(`Reading.amendingLaw`) counts from 45/25's entry into force; the duty is then meetable (`amendingLaw_meetable`). The
finding rests on the first reading, as BIH-0409, BIH-0410 and BIH-0421 to BIH-0423 do.
-/

namespace BihLaw.Findings.Bih0428

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths Reading)

/-- 4/17: published 17 January 2017 (`meta.json` `published`), in force on the eighth day (čl. 296). -/
def published4 : Date := ⟨2017, 1, 17⟩
def inForce4 : Date := published4.addDays 8
theorem inForce4_eq : inForce4 = ⟨2017, 1, 25⟩ := by decide +kernel

/-- 45/25: adopted by the National Assembly on 15 May 2025 (Broj: 02/1-021-650/25, the adopted text), published on
30 May 2025 (`meta.json` notes), in force on the eighth day after publication (its čl. 46). -/
def adopted45 : Date := ⟨2025, 5, 15⟩
def published45 : Date := ⟨2025, 5, 30⟩
def inForce45 : Date := published45.addDays 8
theorem inForce45_eq : inForce45 = ⟨2025, 6, 7⟩ := by decide +kernel

def start : Reading → Date
  | .act => inForce4
  | .amendingLaw => inForce45

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2017, 7, 25⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2025, 12, 7⟩ := by decide +kernel

/-- The Agency on a day, and a bylaw the law provides for. -/
structure Situation where
  /-- čl. 291a st. 1: "Agencija" (the Agencija za bankarstvo Republike Srpske) -/
  agency : Bool
  /-- the bylaw is one a provision written by 45/25 provides for (čl. 230 st. 9, added by 45/25 čl. 35: "Agencija
  donosi akt kojim propisuje način i postupak, te razrađuje uslove otpisa ili konverzije elemenata kapitala i
  prihvatljivih obaveza iz ovog člana.") -/
  providedBy45 : Bool
  /-- the bylaw is already adopted; then nothing is asked -/
  adopted : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25",
    article }

/-- čl. 291a st. 1 (quoted above).

Conditions encoded: the addressee is the Agency, for a bylaw the law provides for, on a day the paragraph governs
(from 45/25's entry into force, 7 June 2025; it did not exist before). No exception is written elsewhere: st. 2
keeps the earlier bylaws in force until the new ones are adopted, which presupposes the duty and does not remove it;
st. 3 (alignment with the capital adequacy rate of čl. 37 st. 9) is a separate duty counted from another day.

Complying (conduct: the day the bylaw is adopted): a bylaw already adopted needs nothing (counting it as complying
only helps compliance); otherwise it is adopted on a calendar day no later than the last day of the six months, and
not before the provision that provides for it was adopted by the National Assembly (15 May 2025, for the bylaws
45/25 provides for): a bylaw "predviđen ovim zakonom" cannot be adopted on a provision that is not yet a law's. Any
later bound (publication, entry into force) only makes compliance harder. -/
def bylawsAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 291a st. 1",
    enacted := 20250607,
    scope := fun s => s.agency = true ∧ s.providedBy45 = true ∧ inForce45 ≤ s.day,
    deontic := .duty fun s d => s.adopted = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted45 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def bylaws : Norm Situation Date := bylawsAt .act

/-- The witness: the Agency on 7 June 2025, the day čl. 291a enters into force, with the act of čl. 230 st. 9 (write
down or conversion of capital items and eligible liabilities) not yet adopted. The paragraph governs it; complying
would need the act adopted by 25 July 2017 and not before 15 May 2025, and no day is both. -/
def witness : Situation := { agency := true, providedBy45 := true, adopted := false, day := ⟨2025, 6, 7⟩ }

theorem defect : ImpossibleDuty bylaws := by
  refine (impossibleDuty_iff (n := bylaws) rfl).2
    ⟨witness, ⟨⟨rfl, rfl, by decide +kernel⟩, by simp [bylaws, bylawsAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted45) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 45/25's entry into force (to 7 December 2025), the duty can be met in every situation it
governs (the bylaw adopted on 1 October 2025, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (bylawsAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := bylawsAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2025, 10, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0428
