import BihLaw.Defeasible

/-!
# BIH-2158, cross-check (MH-1944)

Second formalization, written from čl. 2, 32, 35, 36, 40, 48 and 69 without the first module.

**The count.** Čl. 32 st. 1 lists the educational measures: the sending to an educational centre stands in tač. a, the three
forms of intensified supervision in tač. b. A sending with a supervision added is two of them. Čl. 48 st. 1 allows 'samo jednu
odgojnu mjeru' for offences in concurrence and names one exception, čl. 40 st. 1 (special obligations beside a
supervision), not čl. 36 st. 6. The conditions cross: čl. 36 st. 6 also covers one offence, čl. 48 st. 1 every measure.
-/

namespace BihLaw.Findings.Bih2158CrossCheck

open BihLaw

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20",
    article := article }

/-- Čl. 32 st. 1: the educational measures. -/
inductive Measure where
  | reprimand | specialObligations | centre
  | supervisionParents | supervisionFamily | supervisionAuthority
  | institution | correctionalHome | treatmentInstitution
  deriving DecidableEq

/-- Čl. 32 st. 1 tač. b: "mjere pojačanog nadzora". -/
def Measure.Supervision (m : Measure) : Prop :=
  m = .supervisionParents ∨ m = .supervisionFamily ∨ m = .supervisionAuthority

/-- A juvenile (16 to 18 at the time of the offences, čl. 2 st. 3) on whom the court decides to impose educational
measures. -/
structure Case where
  /-- offences tried together ("u sticaju" from two on) -/
  offences : Nat
  /-- the court decides to send the juvenile to an educational centre (čl. 36 st. 1) -/
  sentToCentre : Bool
  /-- an adult at the time of the trial (čl. 69 st. 1) -/
  adultAtTrial : Bool

/-- The educational measures the court imposes. -/
abbrev Conduct := List Measure

/-- Čl. 69 st. 1 names the measures open against a person tried as an adult; the educational centre is not among them. -/
def triedAsAdult : Exception Case := ⟨source "čl. 69 st. 1", fun s => s.adultAtTrial = true⟩

/-- Čl. 36 st. 6: "Uz odluku o upućivanju u odgojni centar sud može izreći i neku od mjera pojačanog nadzora." -/
def supervisionAdded : Norm Case Conduct :=
  { source := source "čl. 36 st. 6"
    scope := fun s => 1 ≤ s.offences ∧ s.sentToCentre = true
    exceptions := [triedAsAdult]
    deontic := .permission fun _ c => ∃ m, m.Supervision ∧ c = [.centre, m] }

/-- Čl. 48 st. 1: "Ako je maloljetnik učinio više krivičnih djela u sticaju, a sud odluči da izrekne odgojnu mjeru,
cijenit će jedinstveno sva djela i izreći samo jednu odgojnu mjeru, osim u slučaju predviđenom u članu 40. stav (1)
ovog zakona": one measure, or a supervision with special obligations. -/
def onlyOne : Norm Case Conduct :=
  { source := source "čl. 48 st. 1"
    scope := fun s => 2 ≤ s.offences
    deontic := .duty fun _ c => (∃ m, c = [m]) ∨ ∃ m, m.Supervision ∧ c = [m, .specialObligations] }

/-- Two offences in concurrence, a juvenile still under age, sent to the centre. -/
def witness : Case := ⟨2, true, false⟩

theorem conflict : GenuineConflict supervisionAdded onlyOne := by
  refine ⟨witness, ⟨?_, ?_, [.centre, .supervisionAuthority], ?_, ?_⟩, ?_⟩
  · simp [Norm.applies, supervisionAdded, triedAsAdult, witness]
  · simp [Norm.applies, onlyOne, witness]
  · exact ⟨.supervisionAuthority, by simp [Measure.Supervision], rfl⟩
  · simp [Measure.Supervision]
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨1, true, false⟩) (by simp [supervisionAdded]) (by simp [onlyOne]))
      (not_moreSpecific_of (t := ⟨2, false, false⟩) (by simp [onlyOne]) (by simp [supervisionAdded]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2158CrossCheck
