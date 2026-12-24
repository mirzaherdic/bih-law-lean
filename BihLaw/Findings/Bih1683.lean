import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1683: mobile phone used while riding a moped or motorcycle, 200–400 KM (čl. 235a st. 1 tač. 1, čl. 33) vs 40 KM (čl. 238 st. 1 tač. 22, čl. 100 tač. 8)

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini (Službeni glasnik BiH 6/06 to 35/26, the Parliamentary Assembly's
unofficial consolidation of July 2026). Formalized in MH-1247.

Modelling choices.
* Čl. 33 st. 1: 'Za vrijeme kretanja vozila u saobraćaju na javnom putu vozač ne smije koristiti mobilni telefon odnosno druge uređaje za
  komuniciranje ako nema odnosno ne koristi opremu koja omogućava komuniciranje bez angažiranja ruku za vrijeme vožnje.' Čl. 100: 'Vozač bicikla,
  mopeda, lakog motocikla i motocikla … ne smije: … 8) upotrebljavati mobilni telefon.' For a rider who holds a phone the act states one
  prohibition twice: the same act of the same person. One misdemeanour, one fine (on two: `no_collision_if_two`).
* Only the phone is modelled: the other devices of čl. 33 (and the exemption of čl. 33 st. 3, which concerns them alone) and the other points of
  čl. 100 are different acts, left out of both norms alike.
* **The conditions cross.** Čl. 33 binds the driver of any vehicle, but only on a public road, in motion and without hands-free equipment;
  čl. 100 binds riders only, but forbids every use of the phone, hands-free too, and on any road (čl. 9 tač. 10: also an uncategorised one).
  So čl. 100 is not the narrower rule although it is written for riders.
* Čl. 33 st. 2 counts a stop at a sign or light as motion; `inMotion` is meant so. It is a condition of čl. 33 only. Čl. 238 tač. 22 says 'lahkog
  motocikla ili motocikla'; the witness is a motorcycle.
* A range bounds the court or the officer who issues the order, and leaves the amount within it to them. As in BIH-0096 the higher range is
  the permission, the lower the duty; the amount used lies above the lower range's ceiling, so a rule on mitigation (left to the entity or
  Brčko law of the court, state Zakon o prekršajima čl. 8 st. 2) does not reach it.
* The ranges of st. 1 are for offences that caused no accident (each penal article has its own range for those that did), so both scopes
  exclude an accident.
  Here the lower rule is a fixed amount, 40 KM.
-/

namespace BihLaw.Findings.Bih1683

open BihLaw

/-- A driver who uses a mobile phone. -/
structure Case where
  /-- The vehicle is a bicycle, moped, light motorcycle or motorcycle (čl. 100). -/
  twoWheeler : Bool
  /-- Uses a mobile phone while driving. -/
  usesPhone : Bool
  /-- With equipment that allows communication without the hands. -/
  handsFree : Bool
  /-- On a public road (čl. 9 tač. 13), not an uncategorised one. -/
  publicRoad : Bool
  /-- The vehicle moves in traffic, in the sense of čl. 33 st. 1 and 2. -/
  inMotion : Bool
  /-- The offence caused a traffic accident. -/
  accident : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26", article }

/-- Čl. 235a st. 1 tač. 1: 'Novčanom kaznom u iznosu od 200,00 KM do 400,00 KM kaznit će se za prekršaj: … vozač koji prilikom upravljanja vozilom
koristi mobilni telefon ili drugi uređaj protivno odredbama člana 33. ovog zakona;'. Conditions encoded: a driver of any vehicle in motion on
a public road who uses a phone without hands-free equipment, no accident. Allowed: 200 to 400 KM. -/
def anyDriver : Norm Case Nat :=
  { source := src "čl. 235a st. 1 tač. 1, čl. 33 st. 1"
    scope := fun s => s.usesPhone = true ∧ s.handsFree = false ∧ s.publicRoad = true ∧ s.inMotion = true ∧ s.accident = false
    deontic := .permission fun _ c => 200 ≤ c ∧ c ≤ 400 }

/-- Čl. 238 st. 1 tač. 22 with čl. 100 tač. 8: 'Novčanom kaznom u iznosu od 40,00 KM kaznit će se za prekršaj: … vozač bicikla, mopeda ili lahkog
motocikla ili motocikla koji postupi protivno odredbama člana 100.;'. Conditions encoded: a rider who uses a phone, no accident.
Compliant: 40 KM. -/
def rider : Norm Case Nat :=
  { source := src "čl. 238 st. 1 tač. 22, čl. 100 tač. 8"
    scope := fun s => s.twoWheeler = true ∧ s.usesPhone = true ∧ s.accident = false
    deontic := .duty fun _ c => c = 40 }

/-- A motorcyclist holding a phone on a public road. -/
def witness : Case :=
  { twoWheeler := true, usesPhone := true, handsFree := false, publicRoad := true, inMotion := true, accident := false }

/-- The driver of a car holding a phone: čl. 235a only. -/
def carDriver : Case := { witness with twoWheeler := false }

/-- A motorcyclist who talks through a set in the helmet: čl. 238 only. -/
def helmetSet : Case := { witness with handsFree := true }

/-- The witness in words: a motorcyclist rides on a public road with a phone in one hand, talking, and causes no accident. Čl. 33 st. 1 and
čl. 100 tač. 8 both forbid it; čl. 235a st. 1 tač. 1 sets 200 to 400 KM, čl. 238 st. 1 tač. 22 exactly 40 KM. 300 KM is allowed by the first and
is not the amount of the second. One act, no clause on priority, and each rule has cases the other lacks. -/
theorem conflict : GenuineConflict anyDriver rider :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      300, ⟨by decide, by decide⟩, fun h => absurd h (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := carDriver) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := helmetSet) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: with a set in the helmet only čl. 238 governs. -/
theorem no_collision_hands_free : ¬ Collide anyDriver rider helmetSet :=
  fun h => Bool.noConfusion h.1.1.2.1

/-! ## Were they two misdemeanours

State Zakon o prekršajima (41/07 to 65/20) čl. 21 st. 1: 'Ukoliko okrivljeni, jednom ili sa više radnji, počini više prekršaja, novčana
kazna bit će utvrđena za svaki pojedini prekršaj …'. It presupposes several misdemeanours. Read as
breaches of two rules, čl. 33 and čl. 100, the two points would each bound their own fine; the finding rests on reading them as one
prohibition stated twice. -/

/-- A fine fixed for one of two misdemeanours: `underHigher` tells which point it is fixed under. -/
structure Fixing where
  underHigher : Bool
  amount : Nat

/-- The higher range, bounding only the fine for its own misdemeanour. -/
def higherIfTwo : Norm Case Fixing :=
  { source := anyDriver.source
    scope := anyDriver.scope
    deontic := .permission fun _ f => f.underHigher = true ∧ 200 ≤ f.amount ∧ f.amount ≤ 400 }

/-- The lower one, bounding only the fine for its own misdemeanour. -/
def lowerIfTwo : Norm Case Fixing :=
  { source := rider.source
    scope := rider.scope
    deontic := .duty fun _ f => f.underHigher = false → f.amount = 40 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide higherIfTwo lowerIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih1683
