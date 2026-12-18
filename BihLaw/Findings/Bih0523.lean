import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0523: two rulebooks due "u roku od šest mjeseci od dana stupanja na snagu ovog zakona" (čl. 179a st. 1), a period that ended four years before the article was written

Republika Srpska, Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12, 110/16, 22/18
(Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23; amendments applied in `corpus/`, no official
consolidated text), čl. 179a st. 1, inserted into chapter XIV "Ovlašćenje za donošenje podzakonskih akata" by 110/16
čl. 23: "Direktor Uprave donijeće u roku od šest mjeseci od dana stupanja na snagu ovog zakona: a) Pravilnik o
polaganju stručnog ispita … iz člana 10. stav 2. ovog zakona i b) Pravilnik o sadržaju i načinu vođenja registra
cijena nepokretnosti iz člana 118a. ovog zakona." čl. 118a ("(7) Direktor donosi pravilnik o sadržaju i načinu
vođenja registra cijena nepokretnosti."), the legal basis of item b), was inserted by 110/16 čl. 21.

**The reading.** Inside the act, "ovaj zakon" is the Zakon o premjeru i katastru Republike Srpske, whose entry into
force čl. 201 fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
Srpske”." (6/12 published 26 January 2012, `meta.json` `published`; in force 3 February 2012). Read so
(`Reading.act`, the reading of BIH-0409 and BIH-0445), the six months ended on 3 August 2012, four years before the
National Assembly adopted 110/16 (13 October 2016, Broj: 02/1-021-1174/16) and before it entered into force
(30 December 2016, the eighth day after publication on 22 December 2016, its čl. 24; `meta.json`). 110/16 states no
period of its own. Counted from 110/16's entry into force (`Reading.amendingLaw`) the duty is meetable.
-/

namespace BihLaw.Findings.Bih0523

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

/-- 6/12: published 26 January 2012 (the issue's masthead, `meta.json` `published`), in force on the eighth day
(čl. 201). -/
def published6 : Date := ⟨2012, 1, 26⟩
def inForce6 : Date := published6.addDays 8
theorem inForce6_eq : inForce6 = ⟨2012, 2, 3⟩ := by decide

/-- 110/16: adopted by the National Assembly on 13 October 2016 (Broj: 02/1-021-1174/16), published on 22 December
2016, in force on the eighth day after publication (its čl. 24; `meta.json` notes). -/
def adopted110 : Date := ⟨2016, 10, 13⟩
def published110 : Date := ⟨2016, 12, 22⟩
def inForce110 : Date := published110.addDays 8
theorem inForce110_eq : inForce110 = ⟨2016, 12, 30⟩ := by decide

def start : Reading → Date
  | .act => inForce6
  | .amendingLaw => inForce110

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2012, 8, 3⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2017, 6, 30⟩ := by decide

/-- The director of the Uprava on a day, and the rulebook of item b) (čl. 118a st. 7). -/
structure Situation where
  /-- the addressee is the director of the Uprava ("Direktor Uprave") -/
  director : Bool
  /-- the day of the situation -/
  day : Date
  /-- the director has already adopted the rulebook on the register of real-estate prices of čl. 118a -/
  adopted : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

/-- čl. 179a st. 1, lead-in and item b): "Direktor Uprave donijeće u roku od šest mjeseci od dana stupanja na snagu
ovog zakona: … b) Pravilnik o sadržaju i načinu vođenja registra cijena nepokretnosti iz člana 118a. ovog zakona."

Conditions encoded: the addressee is the director of the Uprava, on a day the paragraph governs (from 110/16's entry
into force, 30 December 2016; the article did not exist before). No exception is written elsewhere: st. 2 ("Do
usklađivanja podzakonskih akata sa ovim zakonom primjenjivaće se propisi doneseni na osnovu važećeg Zakona …") keeps
older bylaws in use and does not lift the duty. The duty covers two rulebooks; adopting the one of item b) in time is
necessary to comply, so the compliance condition below is weaker than the paragraph's and its impossibility is the
paragraph's.

Complying (conduct: the day the director adopts the rulebook of item b)): a director who already has it needs
nothing (counting it as complying only helps compliance); otherwise it is adopted on a calendar day no later than the
last day of the six months, and not before its legal basis, čl. 118a, was adopted by the National Assembly
(13 October 2016): a rulebook "iz člana 118a." is one adopted on that article, which did not exist before. Any later
bound (publication, entry into force) only makes compliance harder. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 179a st. 1",
    enacted := 20161230,
    scope := fun s => s.director = true ∧ inForce110 ≤ s.day,
    deontic := .duty fun s d =>
      s.adopted = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted110 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the director of the Uprava on 30 December 2016, the day čl. 179a enters into force, without the
rulebook on the register of real-estate prices. The paragraph governs it; complying would need that rulebook adopted
by 3 August 2012 and not before 13 October 2016, and no day is both. -/
def witness : Situation := { director := true, day := ⟨2016, 12, 30⟩, adopted := false }

theorem defect : ImpossibleDuty adopt := by
  refine (impossibleDuty_iff (n := adopt) rfl).2 ⟨witness, ⟨⟨rfl, by decide⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted110) (by decide) ⟨h1, h2⟩

/-- Control: counted from 110/16's entry into force (to 30 June 2017), the duty can be met in every situation it
governs (the rulebook adopted on 1 March 2017, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2017, 3, 1⟩, Or.inr ⟨by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0523
