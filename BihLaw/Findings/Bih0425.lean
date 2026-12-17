import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0425: management boards of health institutions to align their acts "u roku od 60 dana od dana stupanja na snagu ovog Zakona", a period that ended nine years before the duty was written

Županija Posavska, Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26;
amendments applied in `corpus/`, no official consolidated text), čl. 133a, inserted into the transitional and final
provisions (XVII) by 1/13 čl. 9: "Upravno vijeće zdravstvene ustanove dužno je u roku od 60 dana od dana stupanja na
snagu ovog Zakona uskladiti sve akte zdravstvenih ustanova u skladu sa ovim Zakonom."

**The reading.** Inside the act, "ovaj Zakon" is the Zakon o zdravstvenoj zaštiti of 2003, whose entry into force
čl. 136 fixes: "Ovaj Zakon stupa na snagu osmoga dana nakon objave u "Narodnim novinama Županije Posavske"." (6/03, the
issue of 3 December 2003, `meta.json` `published`; in force 11 December 2003). Read so (`Reading.act`), the 60 days
ended on 9 February 2004, nine years before the Assembly of the Županija adopted 1/13 (31 January 2013, Broj
01-02-88/12) and before it entered into force (15 February 2013, the eighth day after the issue of 7 February 2013,
its čl. 10). 1/13 has ten articles: čl. 1 to 8 amend or insert provisions of the law, čl. 9 inserts čl. 133a and 133b,
čl. 10 fixes its entry into force; no provision of its own sets the period (read in the gazette issue 1/13). The other
reading (`Reading.amendingLaw`) counts from 1/13's entry into force; the duty is then meetable
(`amendingLaw_meetable`). The finding rests on the first reading, as BIH-0409, BIH-0410 and BIH-0421 to BIH-0423 do.
-/

namespace BihLaw.Findings.Bih0425

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 6/03: the issue of 3 December 2003 (`meta.json` `published`), in force on the eighth day after publication
(čl. 136). -/
def published6 : Date := ⟨2003, 12, 3⟩
def inForce6 : Date := published6.addDays 8
theorem inForce6_eq : inForce6 = ⟨2003, 12, 11⟩ := by decide +kernel

/-- 1/13: adopted by the Assembly of the Županija on 31 January 2013 (Broj 01-02-88/12, its gazette text), the issue
of 7 February 2013 (`meta.json` notes), in force on the eighth day after publication (its čl. 10). -/
def adopted1 : Date := ⟨2013, 1, 31⟩
def published1 : Date := ⟨2013, 2, 7⟩
def inForce1 : Date := published1.addDays 8
theorem inForce1_eq : inForce1 = ⟨2013, 2, 15⟩ := by decide +kernel

/-- The last day of the 60 days "od dana stupanja na snagu ovog Zakona", on each reading. -/
def deadline : Reading → Date
  | .act => inForce6.addDays 60
  | .amendingLaw => inForce1.addDays 60

theorem deadline_act : deadline .act = ⟨2004, 2, 9⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2013, 4, 16⟩ := by decide +kernel

/-- The management board of a health institution on a day. -/
structure Situation where
  /-- čl. 133a: "Upravno vijeće zdravstvene ustanove" -/
  board : Bool
  /-- the institution's acts depart from a provision as 1/13 wrote it (čl. 40 st. 2 on the board's composition,
  čl. 40a on its powers, čl. 41 st. 1 on the public announcement, čl. 42 on the director's conditions and mandate,
  čl. 43a on the director, čl. 72a on professional secrecy, čl. 76 on the traineeship): acts already in line need
  nothing -/
  departsFrom1 : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26",
    article }

/-- čl. 133a (quoted above).

Conditions encoded: the addressee is the management board of a health institution, on a day the article governs
(from 1/13's entry into force, 15 February 2013; the article did not exist before). No exception is written
elsewhere.

Complying (conduct: the day the acts are aligned): acts that depart from no provision 1/13 wrote need nothing
(counting every such board as complying only helps compliance); otherwise the aligning act is adopted on a calendar
day no later than the last day of the 60 days, and not before the provisions it is aligned with were adopted by the
Assembly of the Županija (31 January 2013): an act cannot be brought into line with provisions that are not yet a
law's. Any later bound (publication, entry into force) only makes compliance harder. -/
def alignAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 133a",
    enacted := 20130215,
    scope := fun s => s.board = true ∧ inForce1 ≤ s.day,
    deontic := .duty fun s d => s.departsFrom1 = false ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted1 ≤ d) }

/-- The article on the reading the finding rests on. -/
def align : Norm Situation Date := alignAt .act

/-- The witness: the management board of a health institution on 15 February 2013, the day čl. 133a enters into
force, whose statute does not yet give the board the powers čl. 40a lists (or the director the conditions čl. 42 as
1/13 worded it sets). The article governs it; complying would need the acts aligned by 9 February 2004 and not before
31 January 2013, and no day is both. -/
def witness : Situation := { board := true, departsFrom1 := true, day := ⟨2013, 2, 15⟩ }

theorem defect : ImpossibleDuty align := by
  refine (impossibleDuty_iff (n := align) rfl).2 ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [align, alignAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted1) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 1/13's entry into force (to 16 April 2013), the duty can be met in every situation it
governs (acts aligned on 1 March 2013, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (alignAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := alignAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2013, 3, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0425
