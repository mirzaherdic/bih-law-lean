import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1679 (rejected): driving with more than 1,50 g/kg of alcohol, 400–1.000 KM (čl. 234a st. 1 tač. 4) vs 2.000–3.000 KM as reckless driving (čl. 42a st. 2 tač. 4, 234b st. 1)

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini (Službeni glasnik BiH 6/06 to 35/26, the Parliamentary Assembly's
unofficial consolidation of July 2026). Formalized in MH-1247.

Modelling choices.
* Both points punish the breach of one rule, the ban of čl. 174 on driving under the influence of alcohol: čl. 42a forbids nothing, it says
  which driving counts as reckless. So there is one misdemeanour and one fine, and the ranges do collide (`collide`).
* Čl. 42a st. 2 tač. 4 joins two different facts by 'ili': alcohol above 1,50 g/kg, and the influence of narcotics or other psychoactive
  substances. The rule compared here is the one for alcohol; a driver who took drugs only is no case of either point on alcohol.
* **The doubt on extreme negligence.** Čl. 234b st. 1 speaks of a driver who 'krajnjom nepažnjom ozbiljno narušava sigurnost drugih učesnika
  u saobraćaju'. Whether that must be shown beside the alcohol or is given with it (čl. 42a st. 2: 'smatra se') does not matter: `extra` stands
  for any such further condition, and the theorems hold for every `extra`, the empty one included.
* Even with no further condition čl. 234b is strictly narrower. It reaches 'vozač motornog vozila' who drives; čl. 234a tač. 4 reaches the
  driver of any vehicle (a bicycle: čl. 9 tač. 3, 79, 81), one who has only begun to drive, and the driving instructor.
* A range bounds the court or the officer who issues the order, and leaves the amount within it to them. As in BIH-0096 the higher range is
  the permission, the lower the duty; the amount used lies above the lower range's ceiling, so a rule on mitigation (left to the entity or
  Brčko law of the court, state Zakon o prekršajima čl. 8 st. 2) does not reach it.
* The ranges of st. 1 are for offences that caused no accident (each penal article has its own range for those that did), so both scopes
  exclude an accident.
-/

namespace BihLaw.Findings.Bih1679

open BihLaw

/-- A person checked for alcohol. -/
structure Case where
  /-- Drives a vehicle in road traffic ('upravlja vozilom'). -/
  drives : Bool
  /-- Has begun to drive ('počne upravljati'). -/
  begins : Bool
  /-- A driving instructor training a candidate. -/
  instructs : Bool
  /-- The vehicle is a motor vehicle (čl. 9 tač. 30). -/
  motorVehicle : Bool
  /-- Alcohol in the blood, in hundredths of g/kg. -/
  alcohol : Nat
  /-- The offence caused a traffic accident. -/
  accident : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26", article }

/-- Čl. 234b st. 1 with čl. 42a st. 2 tač. 4: 'Novčanom kaznom u iznosu od 2.000,00 KM do 3.000,00 KM kaznit će se za prekršaj vozač motornog
vozila koji krajnjom nepažnjom ozbiljno narušava sigurnost drugih učesnika u saobraćaju na način da se njegovo postupanje karakterizira kao
obijesna vožnja (član 42a).'; 'kada vozač upravlja vozilom s koncentracijom alkohola većom od 1,50 g/kg'.

Conditions encoded: a driver of a motor vehicle who drives with more than 1,50 g/kg, no accident, and `extra`, whatever čl. 234b st. 1 is held
to ask for besides. Allowed: 2.000 to 3.000 KM. -/
def reckless (extra : Case → Prop) : Norm Case Nat :=
  { source := src "čl. 234b st. 1, čl. 42a st. 2 tač. 4"
    scope := fun s => s.drives = true ∧ s.motorVehicle = true ∧ 150 < s.alcohol ∧ s.accident = false ∧ extra s
    deontic := .permission fun _ c => 2000 ≤ c ∧ c ≤ 3000 }

/-- Čl. 234a st. 1 tač. 4: 'Novčanom kaznom u iznosu od 400,00 KM do 1.000,00 KM kaznit će se za prekršaj: … vozač koji upravlja ili počne
upravljati vozilom u saobraćaju na putu ili instruktor vožnje dok osposobljava kandidata …, kod kojeg se utvrdi količina alkohola u krvi preko
1.5 g/kg (član 174. (2));'. Compliant: 400 to 1.000 KM. -/
def ordinary : Norm Case Nat :=
  { source := src "čl. 234a st. 1 tač. 4"
    scope := fun s => (s.drives = true ∨ s.begins = true ∨ s.instructs = true) ∧ 150 < s.alcohol ∧ s.accident = false
    deontic := .duty fun _ c => 400 ≤ c ∧ c ≤ 1000 }

/-- A driver of a car stopped with 1,80 g/kg. -/
def carDriver : Case :=
  { drives := true, begins := false, instructs := false, motorVehicle := true, alcohol := 180, accident := false }

/-- A cyclist stopped with 1,80 g/kg: only čl. 234a. -/
def cyclist : Case := { carDriver with motorVehicle := false }

/-- The collision exists: čl. 234b allows 2.500 KM, above the ceiling of čl. 234a. -/
theorem collide (extra : Case → Prop) (h : extra carDriver) : Collide (reckless extra) ordinary carDriver :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl, h⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide, rfl⟩,
    2500, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem more_specific (extra : Case → Prop) : MoreSpecific (reckless extra) ordinary :=
  ⟨fun _ h => ⟨Or.inl h.1, h.2.2.1, h.2.2.2.1⟩,
    cyclist, ⟨Or.inl rfl, by decide, rfl⟩, fun h => Bool.noConfusion h.2.1⟩

/-- *Lex specialis* within the act: the drunk driver of a motor vehicle is fined under čl. 234b, whatever `extra` is. -/
theorem settled (extra : Case → Prop) : Settled (reckless extra) ordinary :=
  settled_specialis_within_act rfl rfl rfl (more_specific extra) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine (extra : Case → Prop) : ¬ GenuineConflict (reckless extra) ordinary :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled extra)) h

end BihLaw.Findings.Bih1679
