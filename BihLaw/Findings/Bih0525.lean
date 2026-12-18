import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0525: every geodetic organisation to align its business with the act "u roku od godinu dana od dana stupanja na snagu ovog zakona", on pain of annulment, a period that ended before the duty was written

Republika Srpska, Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12, 110/16, 22/18
(Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23; amendments applied in `corpus/`, no official
consolidated text), čl. 195 st. 2, inserted into chapter XVI (transitional and final provisions) by 90/23 čl. 46
("Poslije stava 1. dodaje novi stav 2. koji glasi:"; edit '90/23 čl. 46'): "Geodetska organizacija dužna je da
uskladi svoje poslovanje sa uslovima propisanim ovim zakonom u roku od godinu dana od dana stupanja na snagu ovog
zakona, a u protivnom, Uprava poništava rješenje o ispunjenosti uslova za rad i briše je iz evidencije geodetskih
organizacija."

**The reading.** Inside the act, "ovaj zakon" is the Zakon o premjeru i katastru Republike Srpske, whose entry into
force čl. 201 fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
Srpske”." (6/12 published 26 January 2012, `meta.json` `published`; in force 3 February 2012). Read so
(`Reading.act`, the reading of BIH-0409, certified in MH-537), the year ended on 3 February 2013, ten years before the
National Assembly adopted 90/23 (28 September 2023, Broj: 02/1-021-1052/23, the adopted text and `meta.json`) and
before it entered into force (17 October 2023, the eighth day after publication on 9 October 2023, its čl. 48). 90/23
has no period of its own for this duty: its čl. 47 charges the Legislative Committee with a consolidated text within
90 days and its čl. 48 fixes its entry into force. The other reading (`Reading.amendingLaw`) counts from 90/23's entry
into force; the duty is then meetable (`amendingLaw_meetable`). The finding rests on the first reading.

st. 1 (the 6/12 text, numbered by 90/23 čl. 46) gave organisations registered before 2012 five years; st. 2 has no
such limit and binds every geodetic organisation, with the sanction attached.
-/

namespace BihLaw.Findings.Bih0525

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

/-- 6/12: published 26 January 2012 (the issue's masthead, `meta.json` `published`), in force on the eighth day
(čl. 201). -/
def published6 : Date := ⟨2012, 1, 26⟩
def inForce6 : Date := published6.addDays 8
theorem inForce6_eq : inForce6 = ⟨2012, 2, 3⟩ := by decide

/-- 90/23: adopted by the National Assembly on 28 September 2023 (Broj: 02/1-021-1052/23, "Datum: 28. septembar 2023.
godine" in the adopted text; Vijeće naroda 6 October 2023), published on 9 October 2023, in force on the eighth day
after publication (its čl. 48; `meta.json` notes). -/
def adopted90 : Date := ⟨2023, 9, 28⟩
def published90 : Date := ⟨2023, 10, 9⟩
def inForce90 : Date := published90.addDays 8
theorem inForce90_eq : inForce90 = ⟨2023, 10, 17⟩ := by decide

def start : Reading → Date
  | .act => inForce6
  | .amendingLaw => inForce90

/-- The last day of the year, counted to the day of the same number twelve months later. -/
def deadline (r : Reading) : Date := plusMonths (start r) 12

theorem deadline_act : deadline .act = ⟨2013, 2, 3⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2024, 10, 17⟩ := by decide

/-- A geodetic organisation on a day. -/
structure Situation where
  /-- the addressee is a geodetic organisation ("geodetska organizacija"; the conditions for its work are those of
  čl. 17, its duties those of čl. 18) -/
  organisation : Bool
  /-- the day of the situation -/
  day : Date
  /-- the organisation's business meets the conditions "propisanim ovim zakonom" as they stand after 90/23 (among
  them čl. 17 st. 5 as 90/23 čl. 11 rewrote it: for cadastral classification and soil grading at least one employed
  or engaged "diplomirani inženjer poljoprivrede" with the state-administration examination and three years'
  experience, where the 6/12 text, then st. 4, asked for agricultural studies "u trajanju od najmanje dvije godine") -/
  meetsConditions : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

/-- čl. 195 st. 2: "(2) Geodetska organizacija dužna je da uskladi svoje poslovanje sa uslovima propisanim ovim
zakonom u roku od godinu dana od dana stupanja na snagu ovog zakona, a u protivnom, Uprava poništava rješenje o
ispunjenosti uslova za rad i briše je iz evidencije geodetskih organizacija." ("dužna je": a duty; the sanction is
the Uprava's consequence of not complying and is not modelled).

Conditions encoded: the addressee is a geodetic organisation, on a day the paragraph governs (from 90/23's entry into
force, 17 October 2023; it did not exist before). The paragraph names no other condition and no exception is written
elsewhere in the act; st. 1 (organisations registered before 2012, five years) does not carve cases out of st. 2.

Complying (conduct: the day the organisation brings its business into line): an organisation that already meets the
conditions needs nothing (counting that as complying only helps compliance); otherwise it comes into line on a
calendar day no later than the last day of the year, and not before the National Assembly adopted the conditions
90/23 wrote (28 September 2023): one cannot align with conditions that are not yet a law's. Any later bound
(publication, entry into force, the day it was found out of line) only makes compliance harder. -/
def alignAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 195 st. 2",
    enacted := 20231017,
    scope := fun s => s.organisation = true ∧ inForce90 ≤ s.day,
    deontic := .duty fun s d =>
      s.meetsConditions = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted90 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def align : Norm Situation Date := alignAt .act

/-- The witness: on 17 October 2023, the day st. 2 enters into force, a geodetic organisation licensed for cadastral
classification and soil grading under the earlier text whose agricultural employee has two-year agricultural
studies, not the degree of "diplomirani inženjer poljoprivrede" čl. 17 st. 5 now asks. The paragraph governs it;
complying would need it in line by 3 February 2013 and not before 28 September 2023, and no day is both. -/
def witness : Situation := { organisation := true, day := ⟨2023, 10, 17⟩, meetsConditions := false }

theorem defect : ImpossibleDuty align := by
  refine (impossibleDuty_iff (n := align) rfl).2 ⟨witness, ⟨⟨rfl, by decide⟩, by simp [align, alignAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted90) (by decide) ⟨h1, h2⟩

/-- Control: counted from 90/23's entry into force (to 17 October 2024), the duty can be met in every situation it
governs (the business brought into line on 1 March 2024, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (alignAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := alignAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2024, 3, 1⟩, Or.inr ⟨by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0525
