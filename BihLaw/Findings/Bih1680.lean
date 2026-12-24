import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1680: driving a motor vehicle under the influence of a psychoactive medicine marked as not to be used before driving, 100–300 KM (čl. 235 st. 1 tač. 25) vs 2.000–3.000 KM as reckless driving (čl. 42a st. 2 tač. 4, 234b st. 1)

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini (Službeni glasnik BiH 6/06 to 35/26, the Parliamentary Assembly's
unofficial consolidation of July 2026). Formalized in MH-1247.

Modelling choices.
* Both points punish the breach of one rule, čl. 173 (a driver under the influence of 'opojnih droga, ili drugih opojnih sredstava ili lijekova
  na kojima je označeno …' may not drive): čl. 42a forbids nothing, it says which driving counts as reckless. One misdemeanour, one fine.
* The substances, by the words of the two points: a narcotic ('opojne droge', 'narkotici'), another psychoactive substance, a medicine marked
  as not to be used before and while driving. A medicine can be both of the last two; čl. 220 st. 1 speaks of 'psihoaktivnih lijekova na kojima
  je označeno da se ne smiju upotrebljavati prije i za vrijeme vožnje'.
* **The conditions cross.** Čl. 235 tač. 25 reaches the driver of any vehicle, a cyclist too; čl. 42a reaches psychoactive substances that are
  neither narcotics nor marked medicines. The witness is a marked psychoactive medicine, where the conditions cross however finely the lists
  are divided (`conflict_medicines_alone`). For **narcotics alone**, taken as a rule of its own, čl. 234b is strictly narrower (motor vehicles
  only) and prevails, as for alcohol in BIH-1679 (`settled_narcotics_alone`); the finding is not about them.
* **Extreme negligence.** Čl. 234b st. 1 speaks of a driver who 'krajnjom nepažnjom ozbiljno narušava sigurnost drugih učesnika u saobraćaju'.
  Čl. 42a st. 2 deems the driving reckless, but does not name this degree of fault. The words are kept as an open term the court determines, a
  hypothesis of `conflict`; `conflict_if_deemed` needs none, on the reading that čl. 42a st. 2 settles it.
* A range bounds the court or the officer who issues the order, and leaves the amount within it to them. As in BIH-0096 the higher range is
  the permission, the lower the duty; the amount used lies above the lower range's ceiling, so a rule on mitigation (left to the entity or
  Brčko law of the court, state Zakon o prekršajima čl. 8 st. 2) does not reach it.
* The ranges of st. 1 are for offences that caused no accident (each penal article has its own range for those that did), so both scopes
  exclude an accident.
-/

namespace BihLaw.Findings.Bih1680

open BihLaw

/-- A driver checked for drugs or medicines. -/
structure Case where
  /-- Drives a vehicle in road traffic. -/
  drives : Bool
  /-- The vehicle is a motor vehicle (čl. 9 tač. 30). -/
  motorVehicle : Bool
  /-- Under the influence of a narcotic ('opojne droge', 'narkotici'). -/
  narcotic : Bool
  /-- Under the influence of another psychoactive substance. -/
  otherPsychoactive : Bool
  /-- Under the influence of a medicine marked as not to be used before and while driving. -/
  markedMedicine : Bool
  /-- The offence caused a traffic accident. -/
  accident : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26", article }

/-- Čl. 234b st. 1: the fault and the danger the article names. -/
def extremeNegligence : OpenTerm Case :=
  { term := "krajnjom nepažnjom ozbiljno narušava sigurnost drugih učesnika u saobraćaju"
    source := src "čl. 234b st. 1"
    decidedBy := "the police officer who issues the misdemeanour order, or the court"
    why := "the law does not define extreme negligence or say whether the driving listed in čl. 42a st. 2 always amounts to it" }

/-- Čl. 234b st. 1 with čl. 42a st. 2 tač. 4: 'Novčanom kaznom u iznosu od 2.000,00 KM do 3.000,00 KM kaznit će se za prekršaj vozač motornog
vozila koji krajnjom nepažnjom ozbiljno narušava sigurnost drugih učesnika u saobraćaju na način da se njegovo postupanje karakterizira kao
obijesna vožnja (član 42a).'; 'kada vozač upravlja vozilom … pod uticajem narkotika ili drugih psihoaktivnih supstanci.'

Conditions encoded: a driver of a motor vehicle under the influence of `substance`, no accident, and `extra` (the fault). Allowed: 2.000 to
3.000 KM. -/
def recklessWith (substance extra : Case → Prop) : Norm Case Nat :=
  { source := src "čl. 234b st. 1, čl. 42a st. 2 tač. 4"
    scope := fun s => s.drives = true ∧ s.motorVehicle = true ∧ substance s ∧ s.accident = false ∧ extra s
    deontic := .permission fun _ c => 2000 ≤ c ∧ c ≤ 3000 }

/-- Čl. 234b as written: narcotics or other psychoactive substances, with the open term. -/
def reckless : Norm Case Nat :=
  recklessWith (fun s => s.narcotic = true ∨ s.otherPsychoactive = true) extremeNegligence.Holds

/-- Čl. 235 st. 1 tač. 25: 'Novčanom kaznom u iznosu od 100,00 KM do 300,00 KM kaznit će se za prekršaj: … vozač koji upravlja vozilom pod
djelovanjem opojnih droga ili lijekova na kojima je označeno da se ne smiju upotrebljavati prije i za vrijeme vožnje (član 173.);'.
Conditions encoded: a driver of any vehicle under the influence of `substance`, no accident. Compliant: 100 to 300 KM. -/
def ordinaryWith (substance : Case → Prop) : Norm Case Nat :=
  { source := src "čl. 235 st. 1 tač. 25"
    scope := fun s => s.drives = true ∧ substance s ∧ s.accident = false
    deontic := .duty fun _ c => 100 ≤ c ∧ c ≤ 300 }

/-- Čl. 235 tač. 25 as written: narcotics or marked medicines. -/
def ordinary : Norm Case Nat := ordinaryWith (fun s => s.narcotic = true ∨ s.markedMedicine = true)

/-- A driver of a car under the influence of a strong sedative marked as not to be used before driving. -/
def witness : Case :=
  { drives := true, motorVehicle := true, narcotic := false, otherPsychoactive := true, markedMedicine := true, accident := false }

/-- A driver of a car under a psychoactive substance that is neither a narcotic nor a marked medicine: čl. 234b only. -/
def unmarked : Case := { witness with markedMedicine := false }

/-- A cyclist under the same medicine: čl. 235 only. -/
def cyclist : Case := { witness with motorVehicle := false }

/-- The general form: any two readings of the substances under which the witness falls under both points and each point has a case of its own. -/
theorem genuine_of (sub sub' extra : Case → Prop) (hw : sub witness) (hw' : sub' witness) (he : extra witness)
    (hu : sub unmarked) (hu' : ¬ sub' unmarked) (heu : extra unmarked) (hc : sub' cyclist) :
    GenuineConflict (recklessWith sub extra) (ordinaryWith sub') :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hw, rfl, he⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, hw', rfl⟩,
      2500, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := unmarked) ⟨rfl, rfl, hu, rfl, heu⟩ (fun h => hu' h.2.1))
      (not_moreSpecific_of (t := cyclist) ⟨rfl, hc, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem unmarked_not_ordinary : ¬ (unmarked.narcotic = true ∨ unmarked.markedMedicine = true) := by decide

/-- The witness in words: a driver of a car is stopped, without an accident, under the influence of a strong sedative whose package says that
it may not be used before and while driving. Čl. 235 st. 1 tač. 25 names marked medicines: 100 to 300 KM. The sedative is a psychoactive
substance, so čl. 42a st. 2 tač. 4 counts the driving as reckless, and if the officer or court finds the fault čl. 234b st. 1 names, the fine
is 2.000 to 3.000 KM: 2.500 KM is allowed by one and above the other's ceiling. The second hypothesis, the same finding for a driver on an
unmarked substance, shows only that čl. 234b has cases outside čl. 235, so that it is not the narrower rule. -/
theorem conflict (h : Determined [extremeNegligence] witness) (h' : Determined [extremeNegligence] unmarked) :
    GenuineConflict reckless ordinary :=
  genuine_of _ _ _ (Or.inr rfl) (Or.inr rfl) (h _ (List.mem_cons_self _ _)) (Or.inr rfl) unmarked_not_ordinary
    (h' _ (List.mem_cons_self _ _)) (Or.inr rfl)

/-- Without the hypotheses, where čl. 42a st. 2 is read to deem the listed driving extremely negligent too. -/
theorem conflict_if_deemed :
    GenuineConflict (recklessWith (fun s => s.narcotic = true ∨ s.otherPsychoactive = true) (fun _ => True)) ordinary :=
  genuine_of _ _ _ (Or.inr rfl) (Or.inr rfl) trivial (Or.inr rfl) unmarked_not_ordinary trivial (Or.inr rfl)

/-- The conflict stays when each list is divided and only 'other psychoactive substances' and 'marked medicines' are compared. -/
theorem conflict_medicines_alone :
    GenuineConflict (recklessWith (fun s => s.otherPsychoactive = true) (fun _ => True))
      (ordinaryWith (fun s => s.markedMedicine = true)) :=
  genuine_of _ _ _ rfl rfl trivial rfl (by decide) trivial rfl

/-- Control: for narcotics alone čl. 234b is strictly narrower and prevails, whatever `extra` is. -/
theorem settled_narcotics_alone (extra : Case → Prop) :
    Settled (recklessWith (fun s => s.narcotic = true) extra) (ordinaryWith (fun s => s.narcotic = true)) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.2.1, h.2.2.2.1⟩,
      { cyclist with narcotic := true }, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two misdemeanours

State Zakon o prekršajima (41/07 to 65/20) čl. 21 st. 1: 'Ukoliko okrivljeni, jednom ili sa više radnji, počini više prekršaja, novčana
kazna bit će utvrđena za svaki pojedini prekršaj …'. It presupposes several misdemeanours. Here one rule, čl. 173, is
broken once, so it has nothing to join; the theorem below shows that the finding rests on this reading. -/

/-- A fine fixed for one of two misdemeanours: `underHigher` tells which point it is fixed under. -/
structure Fixing where
  underHigher : Bool
  amount : Nat

/-- The higher range, bounding only the fine for its own misdemeanour. -/
def higherIfTwo : Norm Case Fixing :=
  { source := reckless.source
    scope := reckless.scope
    deontic := .permission fun _ f => f.underHigher = true ∧ 2000 ≤ f.amount ∧ f.amount ≤ 3000 }

/-- The lower one, bounding only the fine for its own misdemeanour. -/
def lowerIfTwo : Norm Case Fixing :=
  { source := ordinary.source
    scope := ordinary.scope
    deontic := .duty fun _ f => f.underHigher = false → 100 ≤ f.amount ∧ f.amount ≤ 300 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide higherIfTwo lowerIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih1680
