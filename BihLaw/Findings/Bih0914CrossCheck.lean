import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0914, cross-check (MH-1174)

Second formalization, written without reading `BihLaw.Findings.Bih0914` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1174 and the text in
`corpus/canton-hercegovacko-neretvanski/zakon-o-policijskim-sluzbenicima-hercegovacko-neretvanskog-kantona/`.

**The text.**

* Čl. 31 st. 2: "Tijekom izvršavanja policijskih zadaća na morskim ili kopnenim plovnim putevima, policijski službenik ima pravo
  uporabiti vatreno oružje ako se plovilo za kojim se vrši potjera ne zaustavi nakon što mu je upućen vidljiv ili čujan signal da
  se zaustavi i to sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav signal."
* Čl. 28 st. 2: "Vatreno i specijalno oružje ne može se koristiti samo iz razloga spriječavanja bijega osobe, osim ukoliko je to
  jedini način obrane od izravnog napada ili opasnosti."
* Čl. 29 st. 1 (other means tried or of no promise), čl. 30 (lives of others, minors) and čl. 8 (proportionality) limit any use of
  firearms. The situation type holds only cases in which they are met, so they restrict both norms alike.

**The collision** is the same however the two are modelled: a chased vessel ignores the signal, the persons on it flee, and there
is no attack or danger. Čl. 31 st. 2 allows the shot, čl. 28 st. 2 forbids it.

**Whether it is genuine depends on how čl. 28 st. 2 is read**, and the text leaves that open:

1. *A rule for a class of cases*: those in which the flight of a person is the only ground for the weapon. Čl. 31 st. 2 is not
   narrower, for its words also cover a chased vessel that gives another ground (it attacks, or carries out a serious crime). The
   conditions cross, and the conflict is genuine (`conflict`).
2. *A general limit on every use of firearms*, on the reason they are used for. It then governs every case of čl. 31 st. 2, which is
   strictly narrower and prevails as the special rule (`settled_if_general_limit`). For this reading: čl. 31 st. 2 is the special provision
   on vessels, and the cases outside the collision are already allowed by čl. 29 st. 2, so a čl. 31 st. 2 that gave way to
   čl. 28 st. 2 would add almost nothing.
-/

namespace BihLaw.Findings.Bih0914CrossCheck

open BihLaw

/-- An officer considers using a firearm; čl. 8, 29 st. 1 and 30 do not stand in the way. -/
structure Situation where
  /-- police tasks on sea or inland waterways -/
  onWaterway : Bool
  /-- a vessel is being chased -/
  vesselChased : Bool
  /-- a visible or audible signal to stop, from a distance at which it can undoubtedly be received and understood -/
  clearSignal : Bool
  /-- the vessel stopped after the signal -/
  stopped : Bool
  /-- a person is fleeing -/
  personFlees : Bool
  /-- there is a ground for the weapon besides preventing the flight (čl. 29 st. 2) -/
  otherGround : Bool
  /-- the weapon is the only defence against a direct attack or danger -/
  onlyDefence : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | useFirearm
  | refrain
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o policijskim službenicima Hercegovačko-neretvanske županije"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 9/07, 9/12, 7/19, 5/22, 12/22, 5/23, 12/25"
    article }

/-- Čl. 31 st. 2. -/
def vessel : Norm Situation Conduct where
  source := src "čl. 31 st. 2"
  enacted := 20071122
  scope s := s.onWaterway = true ∧ s.vesselChased = true ∧ s.clearSignal = true ∧ s.stopped = false
  deontic := .permission fun _ c => c = .useFirearm

/-- 'osim ukoliko je to jedini način obrane od izravnog napada ili opasnosti' -/
def onlyDefenceException : Exception Situation :=
  { source := src "čl. 28 st. 2", holds := fun s => s.onlyDefence = true }

/-- Čl. 28 st. 2, reading 1: where preventing a person's flight is the only ground, no firearm. -/
def noShotAtFlight : Norm Situation Conduct where
  source := src "čl. 28 st. 2"
  enacted := 20071122
  scope s := s.personFlees = true ∧ s.otherGround = false
  exceptions := [onlyDefenceException]
  deontic := .duty fun _ c => c = .refrain

/-- Čl. 28 st. 2, reading 2: whenever a firearm may come into use, it is not used if flight is the only reason. -/
def generalLimit : Norm Situation Conduct where
  source := src "čl. 28 st. 2"
  enacted := 20071122
  scope _ := True
  exceptions := [onlyDefenceException]
  deontic := .duty fun s c => c = .useFirearm → ¬ (s.personFlees = true ∧ s.otherGround = false)

/-- A boat on the Neretva, chased by the police, does not stop after a clear signal; the persons on it flee, nobody is attacked or
in danger. -/
def fleeingBoat : Situation :=
  { onWaterway := true, vesselChased := true, clearSignal := true, stopped := false, personFlees := true
    otherGround := false, onlyDefence := false }

/-- Reading 1: čl. 31 st. 2 allows a shot at the fleeing boat, čl. 28 st. 2 forbids it. Neither is narrower: a chased vessel that also
attacks is only under čl. 31 st. 2, a person fleeing on land only under čl. 28 st. 2. -/
theorem conflict : GenuineConflict vessel noShotAtFlight := by
  refine ⟨fleeingBoat, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩, .useFirearm, rfl, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { fleeingBoat with otherGround := true }) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := { fleeingBoat with onWaterway := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro e he
    simp only [noShotAtFlight, List.mem_singleton] at he
    subst he
    simp [onlyDefenceException, fleeingBoat]
  · intro h
    cases h

/-- Reading 2 collides on the same boat … -/
theorem collide_if_general_limit : Collide vessel generalLimit fleeingBoat := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ⟨trivial, ?_⟩, .useFirearm, rfl, fun h => h rfl ⟨rfl, rfl⟩⟩
  intro e he
  simp only [generalLimit, List.mem_singleton] at he
  subst he
  simp [onlyDefenceException, fleeingBoat]

/-- … but čl. 31 st. 2 is then the special rule and prevails: no defect. -/
theorem settled_if_general_limit : Settled vessel generalLimit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { fleeingBoat with onWaterway := false }, trivial, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0914CrossCheck
