import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1685: joining a road reserved for motor vehicles while towing a broken-down vehicle, 50–250 KM (čl. 236 st. 1 tač. 17) vs 40 KM (čl. 238 st. 1 tač. 32)

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini (Službeni glasnik BiH 6/06 to 35/26, the Parliamentary Assembly's
unofficial consolidation of July 2026). Formalized in MH-1248.

Modelling choices.
* Čl. 118: 'Na autoput se ne smije uključiti motorno vozilo koje vuče drugo motorno vozilo koje se zbog neispravnosti ne može kretati.' Čl. 122
  applies čl. 116 to 121 'i na saobraćaj na putu rezerviranom za saobraćaj motornih vozila i brzom putu'. Both points cite these two provisions:
  the same rule, the same act, one misdemeanour (on two: `no_collision_if_two`).
* The citations are lists of provisions any of which may be broken. Nobody can break čl. 117, 118 and 120 by one act, and čl. 122 has no
  prohibition of its own: with čl. 118 it means čl. 118 as extended to the two other kinds of road.
* **The conditions cross.** Čl. 236 tač. 17 covers the towing driver on a motorway, a reserved road and an expressway (čl. 9 tač. 2, 8 and 11 define
  them apart); čl. 238 tač. 32 covers reserved roads only, but also stopping, turning round, reversing and the use of lanes.
* If both points are divided, into a rule for each kind of road and each act, the two rules on joining a reserved road while towing have the same
  conditions, because čl. 236 names that road itself by citing čl. 122: still no *lex specialis* (`conflict_if_divided`). Only if čl. 238 alone
  is divided is its rule narrower, by the kind of road, and prevails (`settled_if_one_divided`); not taken, as nothing in the text supports
  dividing one point and not the other. Both points stand so since 6/06.
* A range bounds the court or the officer who issues the order, and leaves the amount within it to them. As in BIH-0096 the higher fine is
  the permission, the lower the duty; the amount used lies above the lower ceiling, so a rule on mitigation (left to the entity or Brčko
  law of the court, state Zakon o prekršajima čl. 8 st. 2) does not reach it.
* The base amounts are for offences without an accident (čl. 236 st. 2; čl. 238 st. 2). For čl. 236 direct danger to another participant also
  leads to the higher range of st. 2; that is written as an exception.
-/

namespace BihLaw.Findings.Bih1685

open BihLaw

inductive Road where
  | motorway
  | reserved
  | expressway
  | other
  deriving DecidableEq, Repr

/-- What the driver of a motor vehicle does. -/
inductive Act where
  /-- Joins the road towing a motor vehicle that cannot move because of a defect (čl. 118). -/
  | joinsTowing
  /-- Stops where it is not allowed (čl. 117 st. 1). -/
  | stops
  /-- Turns round or reverses (čl. 117 st. 3). -/
  | turnsOrReverses
  /-- Uses a lane closed to heavy vehicles (čl. 120). -/
  | wrongLane
  deriving DecidableEq, Repr

structure Case where
  road : Road
  act : Act
  /-- The offence put another participant in direct danger. -/
  danger : Bool
  /-- The offence caused a traffic accident. -/
  accident : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26", article }

/-- Čl. 236 st. 1 tač. 17: 'Novčanom kaznom u iznosu od 50,00 KM do 250,00 KM kaznit će se za prekršaj: … vozač motornog vozila koje vuče drugo
motorno vozilo ako postupi protivno odredbama člana 118. stav (1) i člana 122.;'. Conditions encoded: joining a motorway, a reserved road or an
expressway while towing a broken-down motor vehicle, no accident; exception: direct danger. Allowed: 50 to 250 KM. -/
def towing : Norm Case Nat :=
  { source := src "čl. 236 st. 1 tač. 17"
    scope := fun s => s.act = .joinsTowing ∧ (s.road = .motorway ∨ s.road = .reserved ∨ s.road = .expressway) ∧ s.accident = false
    exceptions := [{ source := src "čl. 236 st. 2", holds := fun s => s.danger = true }]
    deontic := .permission fun _ c => 50 ≤ c ∧ c ≤ 250 }

/-- Čl. 238 st. 1 tač. 32: 'Novčanom kaznom u iznosu od 40,00 KM kaznit će se za prekršaj: … vozač motornog vozila koji na putu rezerviranom za
saobraćaj motornih vozila postupi protivno odredbama člana 117. st. (1) i (3) i člana 118. stav (1) i čl. 120. i 122.;'. Conditions encoded: any
of the four acts on a reserved road, no accident. Compliant: 40 KM. -/
def reservedRoad : Norm Case Nat :=
  { source := src "čl. 238 st. 1 tač. 32"
    scope := fun s => s.road = .reserved ∧ s.accident = false ∧
      (s.act = .joinsTowing ∨ s.act = .stops ∨ s.act = .turnsOrReverses ∨ s.act = .wrongLane)
    deontic := .duty fun _ c => c = 40 }

/-- A car towing a broken-down car joins a reserved road. -/
def witness : Case := { road := .reserved, act := .joinsTowing, danger := false, accident := false }

/-- The same on a motorway: čl. 236 only. -/
def onMotorway : Case := { witness with road := .motorway }

/-- A driver turns round on a reserved road: čl. 238 only. -/
def turnsRound : Case := { witness with act := .turnsOrReverses }

theorem no_danger : ∀ e ∈ towing.exceptions, ¬ e.holds witness := by
  intro e he h
  simp only [towing, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.noConfusion h

theorem collide : Collide towing reservedRoad witness :=
  ⟨⟨⟨rfl, Or.inr (Or.inl rfl), rfl⟩, no_danger⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
    100, ⟨by decide, by decide⟩, fun h => absurd h (by decide)⟩

/-- The witness in words: a driver whose car tows a broken-down car drives onto a road marked as reserved for motor vehicles, endangering
nobody. Čl. 118 with čl. 122 forbids it; čl. 236 st. 1 tač. 17 sets 50 to 250 KM, čl. 238 st. 1 tač. 32 exactly 40 KM. 100 KM is allowed by the
first and is not the amount of the second. One act, no clause on priority, and each point has cases the other lacks. -/
theorem conflict : GenuineConflict towing reservedRoad :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := onMotorway) ⟨rfl, Or.inl rfl, rfl⟩ (fun h => absurd h.1 (by decide)))
      (not_moreSpecific_of (t := turnsRound) ⟨rfl, rfl, Or.inr (Or.inr (Or.inl rfl))⟩ (fun h => absurd h.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- No amount honours both. -/
theorem fines_disjoint (c : Nat) : ¬ ((50 ≤ c ∧ c ≤ 250) ∧ c = 40) := by omega

/-- Joining a reserved road while towing a broken-down vehicle, no accident: the item the two points share. -/
def joinsReserved (s : Case) : Prop := s.road = .reserved ∧ s.act = .joinsTowing ∧ s.accident = false

/-- With both points divided into their items the conditions are equal and the conflict stands. -/
theorem conflict_if_divided :
    GenuineConflict { towing with scope := joinsReserved } { reservedRoad with scope := joinsReserved } :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl⟩, no_danger⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      100, ⟨by decide, by decide⟩, fun h => absurd h (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading not taken, only čl. 238 divided: its rule on čl. 118 is narrower by the kind of road and prevails. -/
theorem settled_if_one_divided : Settled { reservedRoad with scope := joinsReserved } towing :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.1, Or.inr (Or.inl h.1), h.2.2⟩,
      onMotorway, ⟨rfl, Or.inl rfl, rfl⟩, fun h => absurd h.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two misdemeanours

State Zakon o prekršajima (41/07 to 65/20) čl. 21 st. 1: 'Ukoliko okrivljeni, jednom ili sa više radnji, počini više prekršaja, novčana
kazna bit će utvrđena za svaki pojedini prekršaj …'. It presupposes several misdemeanours. Here both points punish
the breach of čl. 118 with čl. 122, so there is one; the finding rests on that. -/

/-- A fine fixed for one of two misdemeanours: `underHigher` tells which point it is fixed under. -/
structure Fixing where
  underHigher : Bool
  amount : Nat

/-- The higher fine, bounding only the fine for its own misdemeanour. -/
def higherIfTwo : Norm Case Fixing :=
  { source := towing.source
    scope := towing.scope
    exceptions := towing.exceptions
    deontic := .permission fun _ f => f.underHigher = true ∧ 50 ≤ f.amount ∧ f.amount ≤ 250 }

/-- The lower one, bounding only the fine for its own misdemeanour. -/
def lowerIfTwo : Norm Case Fixing :=
  { source := reservedRoad.source
    scope := reservedRoad.scope
    deontic := .duty fun _ f => f.underHigher = false → f.amount = 40 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide higherIfTwo lowerIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih1685
