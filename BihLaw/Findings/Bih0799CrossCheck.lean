import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0799, cross-check (MH-3701)

Second formalization, written without reading `BihLaw.Findings.Bih0799` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3701 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-zdravstvenoj-zastiti/` and `corpus/fbih/zakon-o-zdravstvenoj-zastiti/`.

**The texts.**

* ŽZH čl. 61 st. 5: "Ravnatelj zdravstvene ustanove mora imati: a) završen medicinski, stomatološki, farmaceutski
  odnosno fakultet društvenog smjera, (VII. stupnja … ili … najmanje 300 ECTS bodova) b) najmanje pet godina radnog
  iskustva u struci, c) te ispunjavati i druge uvjete propisane aktom o osnivanju, odnosno statutom."
* ŽZH čl. 61a st. 1: "Ukoliko je u zdravstvenoj ustanovi izabran ravnatelj koji nema završen fakultet zdravstvenog
  usmjerenja treba se imenovati zamjenik ravnatelja sa završenim fakultetom zdravstvenog usmjerenja …"
* FBiH čl. 66 st. 6: "Direktor zdravstvene ustanove mora imati medicinski, stomatološki odnosno farmaceutski fakultet,
  najmanje pet godina radnog iskustva u struci, znanje o zdravstvenom menadžmentu …, te ispunjavati i druge uslove
  propisane aktom o osnivanju, odnosno statutom." St. 8 and čl. 243: the knowledge of management is asked for only once
  the training has begun. St. 9: in specialist, hospital and public health institutions also a specialization.

**Readings.**

* ŽZH st. 5 is worded as a requirement, but with st. 2, 3 and čl. 61a it lets the board appoint a graduate of social
  sciences: čl. 61a regulates what follows when such a director "je … izabran". Read as a mere minimum beside the
  federal list it would leave čl. 61a without a case (`no_collision_if_minimum`).
* The deputy does not meet the federal condition, which is the director's own; the federal law knows no such deputy.
* The witness meets every other condition of both laws and runs a health centre, so st. 9 asks nothing.
-/

namespace BihLaw.Findings.Bih0799CrossCheck

open BihLaw

/-- The faculty the candidate finished. -/
inductive Faculty where
  | medical
  | dental
  | pharmacy
  /-- "fakultet društvenog smjera" -/
  | socialSciences
  | other
  deriving DecidableEq

/-- "medicinski, stomatološki odnosno farmaceutski fakultet" -/
def Faculty.health : Faculty → Prop
  | .medical | .dental | .pharmacy => True
  | _ => False

/-- A candidate for director of a health institution, on a public notice. -/
structure Candidate where
  inCanton : Bool
  foundedByCanton : Bool
  /-- the cantonal minister's prior consent -/
  consentGiven : Bool
  publicNotice : Bool
  faculty : Faculty
  /-- "VII. stupnja" or a second-cycle degree of at least 300 ECTS -/
  fullDegree : Bool
  /-- years of work in the profession -/
  years : Nat
  /-- knowledge of health management, proved as FBiH čl. 66 st. 6 asks -/
  management : Bool
  /-- conditions of the founding act and the statute -/
  statuteConditions : Bool
  /-- specialist, hospital or public health institution (FBiH čl. 66 st. 9) -/
  needsSpecialization : Bool
  specialization : Bool

inductive Board where
  | appoints
  | doesNotAppoint
  deriving DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22"
    article := "čl. 61 st. 5 tač. a, čl. 61a st. 1" }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 66 st. 6" }

/-- ŽZH čl. 61 st. 1, 3, 5 with čl. 61a: whoever meets the canton's conditions may be appointed, also a graduate of
social sciences. -/
def cantonal : Norm Candidate Board where
  source := cantonSource
  scope := fun s => s.inCanton = true ∧ s.publicNotice = true ∧ (s.foundedByCanton = true → s.consentGiven = true) ∧
    (s.faculty.health ∨ s.faculty = .socialSciences) ∧ s.fullDegree = true ∧ 5 ≤ s.years ∧
    s.statuteConditions = true
  deontic := .permission fun _ c => c = .appoints

/-- What FBiH čl. 66 st. 6 and 9 ask of the director. -/
def FederalConditions (s : Candidate) : Prop :=
  s.faculty.health ∧ 5 ≤ s.years ∧ s.management = true ∧ s.statuteConditions = true ∧
    (s.needsSpecialization = true → s.specialization = true)

/-- FBiH čl. 66 st. 6, "mora imati": for every health institution, no one without these conditions is appointed. -/
def federal : Norm Candidate Board where
  source := federalSource
  scope := fun _ => True
  deontic := .duty fun s c => c = .appoints → FederalConditions s

/-- An economist with ten years of work and training in health management, for a cantonal health centre. -/
def witness : Candidate :=
  { inCanton := true, foundedByCanton := true, consentGiven := true, publicNotice := true
    faculty := .socialSciences, fullDegree := true, years := 10, management := true, statuteConditions := true
    needsSpecialization := false, specialization := false }

/-- A graduate of a faculty of social sciences who meets every other condition of both laws stands for director of a
cantonal health centre. The canton lets the board appoint them; the Federation asks for a medical, dental or pharmacy
degree. Two legal orders, no clause giving way. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [cantonal, federal, cantonSource, federalSource])
    (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [cantonal, witness])
  · exact Norm.applies_of_no_exceptions rfl trivial
  · exact ⟨.appoints, rfl, fun h => (h rfl).1⟩

/-- Control: nothing collides for a candidate who meets the federal conditions. -/
theorem health_graduate_ok (s : Candidate) (h : FederalConditions s) : ¬ Collide cantonal federal s := by
  rintro ⟨_, _, c, _, hn⟩
  exact hn fun _ => h

/-- The reading not taken: the canton only sets a minimum and allows an appointment where the federal conditions are
met too. -/
def cantonalMinimum : Norm Candidate Board :=
  { cantonal with deontic := .permission fun s c => c = .appoints ∧ FederalConditions s }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_minimum (s : Candidate) : ¬ Collide cantonalMinimum federal s := by
  rintro ⟨_, _, c, ⟨_, h⟩, hn⟩
  exact hn fun _ => h

/-- But then no director without a health degree could ever be appointed, and čl. 61a would have no case. -/
theorem minimum_empties_61a (s : Candidate) (h : ¬ s.faculty.health) :
    ¬ ∃ c, c = Board.appoints ∧ FederalConditions s :=
  fun ⟨_, _, hf⟩ => h hf.1

end BihLaw.Findings.Bih0799CrossCheck
