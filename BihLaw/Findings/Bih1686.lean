import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1686: stopping or parking in a tunnel, 50 KM (čl. 237 st. 1 tač. 21, čl. 123) vs 40 KM (čl. 238 st. 1 tač. 14, čl. 73 tač. 5)

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini (Službeni glasnik BiH 6/06 to 35/26, the Parliamentary Assembly's
unofficial consolidation of July 2026). Formalized in MH-1248.

Modelling choices.
* Čl. 123: 'Vozač koji se vozilom kreće kroz tunel ne smije zaustavljati niti parkirati vozilo, polukružno okretati vozilo ili se kretati unazad u
  tunelu.' Čl. 73: 'Vozač ne smije zaustaviti ili parkirati vozilo naročito: … 5) u tunelima, na mostovima, …'. For stopping and parking in a tunnel
  the act states one prohibition twice: the same act of the same person at the same place. One misdemeanour (on two: `no_collision_if_two`).
* **The conditions cross.** Čl. 237 tač. 21 covers also turning round and reversing in a tunnel; čl. 238 tač. 14 covers stopping and parking at all
  the places of čl. 73 and 74. Divided into their items the two rules on stopping in a tunnel have the same conditions, so *lex specialis* does
  not decide on that view either (`conflict_if_divided`).
* 'Zaustavljanje' and 'parkiranje' leave out a stop made to obey a sign or a rule (čl. 9 tač. 39 and 84). A stop forced by a breakdown is
  left out: the witness parks by choice. The place for forced stops in a tunnel (čl. 9 tač. 58) is no exception written in either article.
* Both fines are fixed amounts. The higher is written as what the court or officer may impose, the lower as what they must; a rule on
  mitigation (state Zakon o prekršajima čl. 8 st. 2, the law of the court) could lower 50 KM but never raises 40 KM.
* The amounts are for offences without an accident (čl. 237 st. 2, čl. 238 st. 2). The special 200 KM of čl. 238 tač. 14a is for
  places for disabled persons.
-/

namespace BihLaw.Findings.Bih1686

open BihLaw

inductive Place where
  | tunnel
  /-- Another place where čl. 73, or for parking only čl. 74, forbids the act: a bridge, a pedestrian crossing, a pavement, …; not a place for
  disabled persons (čl. 238 st. 1 tač. 14a). -/
  | otherForbidden
  | elsewhere
  deriving DecidableEq, Repr

/-- What the driver does. -/
inductive Act where
  /-- Stops or parks the vehicle by choice. -/
  | stopsOrParks
  | turnsRound
  | reverses
  deriving DecidableEq, Repr

structure Case where
  place : Place
  act : Act
  /-- The offence caused a traffic accident. -/
  accident : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26", article }

/-- Čl. 237 st. 1 tač. 21: 'Novčanom kaznom u iznosu od 50,00 KM kaznit će se za prekršaj: … vozač koji vozilom na putu kroz tunel izvodi radnje čije
je izvođenje u tunelu zabranjeno (član 123.);'. Conditions encoded: stopping, parking, turning round or reversing in a tunnel, no accident.
Allowed: 50 KM. -/
def tunnelRule : Norm Case Nat :=
  { source := src "čl. 237 st. 1 tač. 21, čl. 123"
    scope := fun s => s.place = .tunnel ∧ s.accident = false ∧
      (s.act = .stopsOrParks ∨ s.act = .turnsRound ∨ s.act = .reverses)
    deontic := .permission fun _ c => c = 50 }

/-- Čl. 238 st. 1 tač. 14: 'Novčanom kaznom u iznosu od 40,00 KM kaznit će se za prekršaj: … vozač koji zaustavi ili parkira svoje vozilo protivno
odredbama čl. 73. i 74.;'. Conditions encoded: stopping or parking in a tunnel or at another place of čl. 73 or 74, no accident.
Compliant: 40 KM. -/
def parkingRule : Norm Case Nat :=
  { source := src "čl. 238 st. 1 tač. 14, čl. 73 tač. 5"
    scope := fun s => s.act = .stopsOrParks ∧ s.accident = false ∧ (s.place = .tunnel ∨ s.place = .otherForbidden)
    deontic := .duty fun _ c => c = 40 }

/-- A driver parks in a tunnel. -/
def witness : Case := { place := .tunnel, act := .stopsOrParks, accident := false }

/-- A driver turns round in a tunnel: čl. 237 only. -/
def turnsInTunnel : Case := { witness with act := .turnsRound }

/-- A driver parks on a bridge: čl. 238 only. -/
def onBridge : Case := { witness with place := .otherForbidden }

/-- The witness in words: a driver going through a tunnel parks there for ten minutes to make a telephone call, and causes no accident. Čl. 123 and
čl. 73 tač. 5 both forbid it; čl. 237 st. 1 tač. 21 sets 50 KM and čl. 238 st. 1 tač. 14 sets 40 KM. One act, no clause on priority, and each point
has cases the other lacks. -/
theorem conflict : GenuineConflict tunnelRule parkingRule :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
      50, rfl, fun h => absurd h (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := turnsInTunnel) ⟨rfl, rfl, Or.inr (Or.inl rfl)⟩ (fun h => absurd h.1 (by decide)))
      (not_moreSpecific_of (t := onBridge) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => absurd h.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Stopping or parking in a tunnel, no accident: the item the two points share. -/
def inTunnel (s : Case) : Prop := s.place = .tunnel ∧ s.act = .stopsOrParks ∧ s.accident = false

/-- With each point divided into its items, the two rules on stopping in a tunnel have equal conditions and still conflict. -/
theorem conflict_if_divided :
    GenuineConflict { tunnelRule with scope := inTunnel } { parkingRule with scope := inTunnel } :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      50, rfl, fun h => absurd h (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two misdemeanours

State Zakon o prekršajima (41/07 to 65/20) čl. 21 st. 1: 'Ukoliko okrivljeni, jednom ili sa više radnji, počini više prekršaja, novčana
kazna bit će utvrđena za svaki pojedini prekršaj …'. It presupposes several misdemeanours. Read as breaches of two
rules, čl. 123 and čl. 73, the points would each bound their own fine; the finding rests on reading them as one prohibition stated twice. -/

/-- A fine fixed for one of two misdemeanours: `underHigher` tells which point it is fixed under. -/
structure Fixing where
  underHigher : Bool
  amount : Nat

/-- The higher fine, bounding only the fine for its own misdemeanour. -/
def higherIfTwo : Norm Case Fixing :=
  { source := tunnelRule.source
    scope := tunnelRule.scope
    deontic := .permission fun _ f => f.underHigher = true ∧ f.amount = 50 }

/-- The lower one, bounding only the fine for its own misdemeanour. -/
def lowerIfTwo : Norm Case Fixing :=
  { source := parkingRule.source
    scope := parkingRule.scope
    deontic := .duty fun _ f => f.underHigher = false → f.amount = 40 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide higherIfTwo lowerIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih1686
