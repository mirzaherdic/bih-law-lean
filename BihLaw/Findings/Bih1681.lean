import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1681: damaging road equipment, 400–1.000 KM (čl. 234a st. 1 tač. 1, čl. 3 st. 2) vs 100–300 KM (čl. 235 st. 1 tač. 22, čl. 132 st. 2)

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini (Službeni glasnik BiH 6/06 to 35/26, the Parliamentary Assembly's
unofficial consolidation of July 2026). Formalized in MH-1247.

Modelling choices.
* Čl. 3 st. 2: 'Učesnici u saobraćaju ne smiju ometati saobraćaj, oštećivati puteve, objekte i opremu na putu.' Čl. 132 st. 2: 'Zabranjeno je
  neovlašteno postavljanje, uklanjanje, oštećivanje i izmjena značenja saobraćajne signalizacije kao i opreme puta.' For damage to equipment
  the act states one prohibition twice: the same act on the same thing. One misdemeanour, one fine (on two: `no_collision_if_two`).
* 'Oprema na putu' and 'oprema puta' are the same thing (čl. 4 st. 2 'opreme na putevima', čl. 131 st. 1 'opremu puta'; čl. 14 counts 'saobraćajni
  znakovi i oprema' as parts of the public road). Whether a sign is also 'oprema na putu' is left out: the witness damages equipment.
* Čl. 234a tač. 1 says 'lice', but refers to čl. 3 st. 2, which binds 'učesnici u saobraćaju' (čl. 9 tač. 76: 'osoba koja na bilo koji način
  učestvuje u saobraćaju'); that condition is encoded.
* **The conditions cross.** Čl. 234a covers the road as a whole (carriageway, structures, equipment) and obstruction, for participants; čl. 235
  covers equipment and signs, also their removal and changed meaning, for everyone. If čl. 234a tač. 1 were divided into a rule for each object,
  its rule for equipment would be narrower by the person and would prevail (`settled_if_divided`). That reading is not taken: 'puteve, objekte
  i opremu na putu' names one thing, the road with its parts, and by the object it is čl. 235 that is the special rule. The two criteria
  point to different fines.
* A range bounds the court or the officer who issues the order, and leaves the amount within it to them. As in BIH-0096 the higher range is
  the permission, the lower the duty; the amount used lies above the lower range's ceiling, so a rule on mitigation (left to the entity or
  Brčko law of the court, state Zakon o prekršajima čl. 8 st. 2) does not reach it.
* The ranges of st. 1 are for offences that caused no accident (each penal article has its own range for those that did), so both scopes
  exclude an accident.
* A blow by a moving vehicle that damages equipment is a traffic accident (čl. 9 tač. 56), so the witness is a pedestrian. The higher fine of
  čl. 235 st. 5, for covering one of the two scripts of an inscription, is an exception to the range of st. 1 (added in the cross-check, MH-1506).
-/

namespace BihLaw.Findings.Bih1681

open BihLaw

/-- What is damaged. -/
inductive Thing where
  | carriageway
  | structure
  | equipment
  | sign
  deriving DecidableEq, Repr

/-- What is done. -/
inductive Act where
  | obstructsTraffic
  | damages (t : Thing)
  | removes (t : Thing)
  | changesMeaning
  deriving DecidableEq, Repr

structure Case where
  /-- Takes part in traffic (čl. 9 tač. 76). -/
  participant : Bool
  act : Act
  /-- Acts without authority ('neovlašteno', čl. 132 st. 2). -/
  unauthorised : Bool
  /-- One of the two scripts of an inscription is painted over or covered (čl. 235 st. 5). -/
  scriptCovered : Bool
  /-- The offence caused a traffic accident. -/
  accident : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26", article }

/-- Čl. 234a st. 1 tač. 1: 'Novčanom kaznom u iznosu od 400,00 KM do 1.000,00 KM kaznit će se za prekršaj: … lice koje ometa saobraćaj, oštećuje
puteve, objekte i opremu na putu (član 3. stav (2));'. Conditions encoded: a participant in traffic who obstructs traffic or damages the road,
its structures or equipment, no accident. Allowed: 400 to 1.000 KM. -/
def road : Norm Case Nat :=
  { source := src "čl. 234a st. 1 tač. 1"
    scope := fun s => s.participant = true ∧ s.accident = false ∧
      (s.act = .obstructsTraffic ∨ s.act = .damages .carriageway ∨ s.act = .damages .structure ∨ s.act = .damages .equipment)
    deontic := .permission fun _ c => 400 ≤ c ∧ c ≤ 1000 }

/-- Čl. 235 st. 5: for tač. 22 'kojim je prefarban ili na drugi način prekriven natpis na jednom od dva prisutna pisma' the fine is 400 to
1.000 KM, not that of st. 1. -/
def scriptException : Exception Case :=
  { source := src "čl. 235 st. 5", holds := fun s => s.scriptCovered = true }

/-- Čl. 235 st. 1 tač. 22: 'Novčanom kaznom u iznosu od 100,00 KM do 300,00 KM kaznit će se za prekršaj: … lice koje ukloni ili ošteti saobraćajnu
signalizaciju ili opremu puta, ili izmijeni značenje saobraćajne signalizacije (član 132. stav (2));'. Conditions encoded: anyone who without
authority removes or damages signs or equipment or changes the meaning of signs, no accident; exception: st. 5. Compliant: 100 to 300 KM. -/
def equipment : Norm Case Nat :=
  { source := src "čl. 235 st. 1 tač. 22"
    scope := fun s => s.unauthorised = true ∧ s.accident = false ∧
      (s.act = .damages .equipment ∨ s.act = .damages .sign ∨ s.act = .removes .equipment ∨ s.act = .removes .sign ∨
        s.act = .changesMeaning)
    exceptions := [scriptException]
    deontic := .duty fun _ c => 100 ≤ c ∧ c ≤ 300 }

/-- A pedestrian breaks a guard rail. -/
def witness : Case := { participant := true, act := .damages .equipment, unauthorised := true, scriptCovered := false, accident := false }

/-- A pedestrian breaks up the carriageway: čl. 234a only. -/
def carriageway : Case := { witness with act := .damages .carriageway }

/-- A person removes a sign: čl. 235 only. -/
def signRemoved : Case := { witness with act := .removes .sign }

theorem equipment_applies : equipment.applies witness := by
  refine ⟨⟨rfl, rfl, Or.inl rfl⟩, ?_⟩
  intro e he h
  cases he with
  | head => exact Bool.noConfusion h
  | tail _ h' => cases h'

/-- The witness in words: a pedestrian walking along the road breaks a guard rail on purpose. As a participant in traffic who damages equipment
on the road the offender falls under čl. 234a st. 1 tač. 1 (400 to 1.000 KM), and as a person who damages the equipment of the road under čl. 235
st. 1 tač. 22 (100 to 300 KM). 500 KM is allowed by the first and above the ceiling of the second; no amount lies in both ranges. One act, no
clause on priority, and each point has cases the other lacks. -/
theorem conflict : GenuineConflict road equipment :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inr (Or.inr rfl))⟩,
      equipment_applies,
      500, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := carriageway) ⟨rfl, rfl, Or.inr (Or.inl rfl)⟩ (fun h => absurd h.2.2 (by decide)))
      (not_moreSpecific_of (t := signRemoved) ⟨rfl, rfl, Or.inr (Or.inr (Or.inr (Or.inl rfl)))⟩ (fun h => absurd h.2.2 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- No amount honours both ranges. -/
theorem ranges_disjoint (c : Nat) : ¬ ((400 ≤ c ∧ c ≤ 1000) ∧ (100 ≤ c ∧ c ≤ 300)) := by omega

/-- The reading not taken: the rule on equipment alone of čl. 234a tač. 1, with 'neovlašteno' read into it (damage is never authorised). -/
def roadEquipmentOnly : Norm Case Nat :=
  { road with scope := fun s => s.participant = true ∧ s.accident = false ∧ s.unauthorised = true ∧ s.act = .damages .equipment }

/-- On that reading čl. 234a prevails, being narrower by the person. -/
theorem settled_if_divided : Settled roadEquipmentOnly equipment :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2.1, h.2.1, Or.inl h.2.2.2⟩,
      { witness with participant := false }, ⟨rfl, rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two misdemeanours

State Zakon o prekršajima (41/07 to 65/20) čl. 21 st. 1: 'Ukoliko okrivljeni, jednom ili sa više radnji, počini više prekršaja, novčana
kazna bit će utvrđena za svaki pojedini prekršaj …'. It presupposes several misdemeanours. Read as
breaches of two rules, čl. 3 st. 2 and čl. 132 st. 2, the two points would each bound their own fine; the finding rests on reading them as one
prohibition stated twice. -/

/-- A fine fixed for one of two misdemeanours: `underHigher` tells which point it is fixed under. -/
structure Fixing where
  underHigher : Bool
  amount : Nat

/-- The higher range, bounding only the fine for its own misdemeanour. -/
def higherIfTwo : Norm Case Fixing :=
  { source := road.source
    scope := road.scope
    deontic := .permission fun _ f => f.underHigher = true ∧ 400 ≤ f.amount ∧ f.amount ≤ 1000 }

/-- The lower one, bounding only the fine for its own misdemeanour. -/
def lowerIfTwo : Norm Case Fixing :=
  { source := equipment.source
    scope := equipment.scope
    exceptions := equipment.exceptions
    deontic := .duty fun _ f => f.underHigher = false → 100 ≤ f.amount ∧ f.amount ≤ 300 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide higherIfTwo lowerIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih1681
