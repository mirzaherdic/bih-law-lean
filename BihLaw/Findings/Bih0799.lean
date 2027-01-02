import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0799: a graduate of a social-sciences faculty as director of a health institution: allowed, with a deputy who has a health degree (ŽZH Zakon o zdravstvenoj zaštiti čl. 61 st. 5 tač. a, čl. 61a st. 1) vs 'mora imati medicinski, stomatološki odnosno farmaceutski fakultet' (FBiH Zakon o zdravstvenoj zaštiti čl. 66 st. 6)

Canton: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22; the amending laws applied in `corpus/`, no official consolidation). Federation: Zakon o
zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13; čl. 66 is the text of 46/10). Formalized in MH-3122.

Do the two add up? Cantonal čl. 61 st. 5 is a list of conditions ('mora imati'), and two lists of conditions normally add up: a board honours both by appointing a doctor (so BIH-2053). Read alone, čl. 61 st. 5 tač. a would be
met that way. But čl. 61a st. 1, inserted by 23/20 (in force 26 September 2020), rules on the very case that the appointed director 'nema završen fakultet zdravstvenog usmjerenja': then a deputy with such a faculty is appointed. With the federal
condition added, that paragraph would never have a lawful case (`deputy_rule_idle_if_added`). So the two provisions are read together as allowing the appointment. An inference; the reading as bare conditions is
`no_collision_if_conditions_only`.

The federal rule.
* Čl. 66 st. 6 has no exception for the faculty. St. 8 postpones only the knowledge of health management. St. 7 lets the federal minister regulate only the kind of 'fakulteta zdravstvenog usmjerenja'. The rulebook issued under it (Službene novine
  Federacije BiH 77/17, 61/21, čl. 2 to 7) names no faculty of another orientation; it adds the pharmaceutical-biochemical one, which does not matter for the witness.
* Čl. 234 st. 3 and 4 (founder's rights not taken over yet) are an exception, as in BIH-0973, BIH-0974 and BIH-0798.
* A caretaker (čl. 67, 'vršilac dužnosti') is another office and is left out.

Two legal orders and no clause: nothing settles the pair. No constitutional priority is encoded, as in BIH-0458.
-/

namespace BihLaw.Findings.Bih0799

/-- The kind of faculty a candidate has finished. -/
inductive Faculty where
  | medical
  | dental
  | pharmaceutical
  /-- Another faculty of health orientation, as nursing. -/
  | otherHealth
  /-- 'fakultet društvenog smjera'. -/
  | socialSciences
  | other
  deriving DecidableEq, Repr

/-- 'fakultet zdravstvenog usmjerenja' (čl. 61a st. 1). -/
def Faculty.health : Faculty → Bool
  | .medical | .dental | .pharmaceutical | .otherHealth => true
  | _ => false

/-- 'medicinski, stomatološki odnosno farmaceutski fakultet' (federal čl. 66 st. 6). -/
def Faculty.federalList : Faculty → Bool
  | .medical | .dental | .pharmaceutical => true
  | _ => false

/-- Cantonal čl. 61 st. 5 tač. a. -/
def Faculty.cantonalList (f : Faculty) : Bool := f.federalList || f == .socialSciences

/-- A candidate for director of a health institution in the Županija Zapadnohercegovačka, chosen after a public announcement and with the consent the founder's body gives (cantonal čl. 61 st. 1 to 4). -/
structure Candidacy where
  faculty : Faculty
  /-- The degree is of the VII level or has at least 300 ECTS points (cantonal čl. 61 st. 5 tač. a). -/
  levelVII : Bool
  /-- 'najmanje pet godina radnog iskustva u struci'. -/
  yearsInProfession : Nat
  /-- The other conditions of the founding act and statute, and the announcement and consent. -/
  otherConditions : Bool
  /-- An institution of 2010 whose founder's rights have not been taken over yet (federal čl. 234 st. 3). -/
  rightsNotTakenOver : Bool
  deriving Repr

/-- What the board does. -/
structure Decision where
  appointed : Bool
  /-- A deputy with a health faculty and five years in the profession is appointed (cantonal čl. 61a st. 1). -/
  deputyWithHealthDegree : Bool
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22", article }

def federalSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- The conditions of cantonal čl. 61 st. 5. -/
def CantonalConditions (c : Candidacy) : Prop :=
  c.faculty.cantonalList = true ∧ c.levelVII = true ∧ 5 ≤ c.yearsInProfession ∧ c.otherConditions = true

/-- Cantonal čl. 61 st. 5 tač. a: 'Ravnatelj zdravstvene ustanove mora imati: a) završen medicinski, stomatološki, farmaceutski odnosno fakultet društvenog smjera', with čl. 61a st. 1: 'Ukoliko je u zdravstvenoj ustanovi izabran
ravnatelj koji nema završen fakultet zdravstvenog usmjerenja treba se imenovati zamjenik ravnatelja sa završenim fakultetom zdravstvenog usmjerenja te najmanje pet godina radnog iskustva u struci.'

Allowed: the appointment, with such a deputy where the director has no health faculty. -/
def cantonalPermission : Norm Candidacy Decision :=
  { source := cantonSrc "čl. 61 st. 5 tač. a, čl. 61a st. 1"
    enacted := 20200926
    scope := CantonalConditions
    deontic := .permission fun c d => d.appointed = true ∧ (c.faculty.health = false → d.deputyWithHealthDegree = true) }

/-- Federal čl. 234 st. 4: 'Od dana preuzimanja osnivačkih prava nad zdravstvenim ustanovama … imenovaće organe upravljanja, rukovođenja i nadzora zdravstvene ustanove u skladu s ovim zakonom'. -/
def beforeTakeover : Exception Candidacy :=
  { source := federalSrc "čl. 234 st. 3-4", holds := fun c => c.rightsNotTakenOver = true }

/-- Federal čl. 66 st. 6: 'Direktor zdravstvene ustanove mora imati medicinski, stomatološki odnosno farmaceutski fakultet, najmanje pet godina radnog iskustva u struci …'. Compliant: nobody without such a faculty is appointed. -/
def federalBar : Norm Candidacy Decision :=
  { source := federalSrc "čl. 66 st. 6"
    enacted := 20100810
    scope := fun c => c.faculty.federalList = false
    exceptions := [beforeTakeover]
    deontic := .duty fun _ d => d.appointed = false }

/-- Witness: an economist with a degree of the VII level and eight years in the profession. -/
def witness : Candidacy :=
  { faculty := .socialSciences, levelVII := true, yearsInProfession := 8, otherConditions := true, rightsNotTakenOver := false }

theorem federal_applies : federalBar.applies witness :=
  ⟨rfl, by simp [federalBar, beforeTakeover, witness]⟩

/-- The witness in words: in 2027 the board of a dom zdravlja the Županija founded appoints as director, after a public announcement and with the Minister's consent, an economist with eight years in the profession, and a doctor as deputy.
Cantonal čl. 61 st. 5 tač. a with čl. 61a st. 1 allows it; federal čl. 66 st. 6 asks for a medical, dental or pharmaceutical faculty. -/
theorem conflict : GenuineConflict cantonalPermission federalBar :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩, federal_applies, ⟨true, true⟩, ⟨rfl, fun _ => rfl⟩, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Were the federal condition only added to the cantonal ones, čl. 61a st. 1 would have no lawful case: whoever has a faculty of the federal list has a health faculty. -/
theorem deputy_rule_idle_if_added (f : Faculty) (h : f.federalList = true) : f.health = true := by
  cases f <;> first | rfl | exact Bool.noConfusion h

/-- Control: a doctor, dentist or pharmacist may be appointed under both laws. -/
theorem no_collision_health_director (c : Candidacy) (h : c.faculty.federalList = true) : ¬ Collide cantonalPermission federalBar c := by
  intro ⟨_, ⟨hf, _⟩, _⟩
  exact Bool.noConfusion (h.symm.trans hf)

/-- Control: nothing collides while the founder's rights have not been taken over. -/
theorem no_collision_before_takeover (c : Candidacy) (h : c.rightsNotTakenOver = true) : ¬ Collide cantonalPermission federalBar c :=
  not_collide_of_defeated_right ⟨beforeTakeover, List.mem_singleton.2 rfl, h⟩

/-- Cantonal čl. 61 st. 5 read as conditions only: nobody who does not meet them is appointed. -/
def cantonalConditionsOnly : Norm Candidacy Decision :=
  { source := cantonSrc "čl. 61 st. 5"
    scope := fun c => ¬ CantonalConditions c
    deontic := .duty fun _ d => d.appointed = false }

/-- The reading not taken: two lists of conditions add up. -/
theorem no_collision_if_conditions_only (c : Candidacy) : ¬ Collide cantonalConditionsOnly federalBar c :=
  fun ⟨_, _, h⟩ => h ⟨false, false⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0799
