import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0445: the Government to adopt two fee acts "u roku od šest mjeseci od dana stupanja na snagu ovog zakona", a period that ended before the duty was written

Republika Srpska, Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12, 110/16, 22/18
(Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23; amendments applied in `corpus/`, no official
consolidated text), čl. 179v st. 1, inserted into chapter XIV "Ovlašćenje za donošenje podzakonskih akata" by 90/23
čl. 43: the Government of Republika Srpska adopts, "u roku od šest mjeseci od dana stupanja na snagu ovog zakona",
the Uredba on the fees of the members of the examination commission (čl. 10 st. 10) and the Odluka on the fees of
the exposure commissions (čl. 71 st. 7). st. 2 puts the director of the Uprava under the same period for seven
rulebooks.

**The reading.** Inside the act, "ovaj zakon" is the Zakon o premjeru i katastru Republike Srpske, whose entry into
force čl. 201 fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
Srpske”." (6/12 published 26 January 2012, `meta.json` `published`, the issue's masthead; in force 3 February 2012).
Read so (`Reading.act`, the reading of BIH-0409, certified in MH-537), the six months ended on 3 August 2012, eleven
years before the National Assembly adopted 90/23 (28 September 2023, Broj: 02/1-021-1052/23, `meta.json`) and before
it entered into force (17 October 2023, the eighth day after publication on 9 October 2023, its čl. 48). 90/23 has
no period of its own: its čl. 47 (the consolidated text) and čl. 48 (entry into force) are its only articles outside
the act. The other reading (`Reading.amendingLaw`) counts from 90/23's entry into force; the duty is then meetable
(`amendingLaw_meetable`). The finding rests on the first reading.
-/

namespace BihLaw.Findings.Bih0445

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

/-- 6/12: published 26 January 2012 (the issue's masthead, `meta.json` `published`), in force on the eighth day
(čl. 201). -/
def published6 : Date := ⟨2012, 1, 26⟩
def inForce6 : Date := published6.addDays 8
theorem inForce6_eq : inForce6 = ⟨2012, 2, 3⟩ := by decide

/-- 90/23: adopted by the National Assembly on 28 September 2023 (Broj: 02/1-021-1052/23; Vijeće naroda 6 October
2023), published on 9 October 2023, in force on the eighth day after publication (its čl. 48; `meta.json` notes). -/
def adopted90 : Date := ⟨2023, 9, 28⟩
def published90 : Date := ⟨2023, 10, 9⟩
def inForce90 : Date := published90.addDays 8
theorem inForce90_eq : inForce90 = ⟨2023, 10, 17⟩ := by decide

def start : Reading → Date
  | .act => inForce6
  | .amendingLaw => inForce90

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2012, 8, 3⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2024, 4, 17⟩ := by decide

/-- The Government on a day, and the Uredba of čl. 10 st. 10. -/
structure Situation where
  /-- the addressee is the Government of Republika Srpska ("Vlada Republike Srpske") -/
  government : Bool
  /-- the day of the situation -/
  day : Date
  /-- the Government has adopted the Uredba o visini naknade za članove Komisije za polaganje stručnog ispita of
  čl. 10 st. 10 (a paragraph 90/23 čl. 5 inserted, with the commission of st. 4–6 and the fee right of st. 9) -/
  hasUredba : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

/-- čl. 179v st. 1: "(1) Vlada Republike Srpske, u roku od šest mjeseci od dana stupanja na snagu ovog zakona,
donijeće: a) Uredbu o visini naknade za članove Komisije za polaganje stručnog ispita iz člana 10. stav 10. ovog
zakona, b) Odluku o visini naknade za rad komisija za izlaganje iz člana 71. stav 7. ovog zakona." ("donijeće": the
future tense of the act's provisions on bylaws states a duty, as čl. 179a "Direktor Uprave donijeće u roku od šest
mjeseci").

Conditions encoded: the addressee is the Government, on a day the article governs (from 90/23's entry into force,
17 October 2023; the article did not exist before). No exception is written elsewhere in the act (st. 3 keeps the
old bylaws of čl. 179, 179a and 179b in use until they are aligned; it does not touch the acts of st. 1).

Complying (conduct: the day the Government adopts the Uredba of item a): a Government that already has it needs
nothing (counting that as complying only helps compliance); otherwise the Uredba is adopted on a calendar day no
later than the last day of the six months, and not before the provision it implements, čl. 10 st. 10, was adopted
by the National Assembly (28 September 2023): an Uredba "iz člana 10. stav 10." cannot be adopted under a paragraph
that is not yet a law's. Any later bound (publication, entry into force) only makes compliance harder. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 179v st. 1",
    enacted := 20231017,
    scope := fun s => s.government = true ∧ inForce90 ≤ s.day,
    deontic := .duty fun s d =>
      s.hasUredba = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted90 ≤ d) }

/-- The article on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the Government on 17 October 2023, the day čl. 179v enters into force, without the Uredba of čl. 10
st. 10. The article governs it; complying would need the Uredba adopted by 3 August 2012 and not before 28 September
2023, and no day is both. -/
def witness : Situation := { government := true, day := ⟨2023, 10, 17⟩, hasUredba := false }

theorem defect : ImpossibleDuty adopt := by
  refine (impossibleDuty_iff (n := adopt) rfl).2 ⟨witness, ⟨⟨rfl, by decide⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted90) (by decide) ⟨h1, h2⟩

/-- Control: counted from 90/23's entry into force (to 17 April 2024), the duty can be met in every situation it
governs (the Uredba adopted on 1 February 2024, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2024, 2, 1⟩, Or.inr ⟨by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0445
