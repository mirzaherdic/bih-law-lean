import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3208, cross-check (MH-2204)

Second formalization, written without reading `BihLaw.Findings.Bih3208` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2204 and the text in
`corpus/canton-unsko-sanski/zakon-o-policijskim-sluzbenicima-unsko-sanskog-kantona/`.

**The two provisions.**

* čl. 31 st. 2: "U toku izvršavanja policijskih zadataka na morskim ili kopnenim plovnim putevima, policijski službenik ima pravo upotrijebiti vatreno oružje ako se plovilo za kojim se vrši potjera ne zaustavi nakon što mu je upućen vidljiv ili čujan signal da se zaustavi i to sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav signal."
* čl. 28 st. 2: "Vatreno i specijalno oružje ne može se koristiti samo iz razloga da bi se spriječio bijeg osobe, osim ukoliko je to jedini način odbrane od izravnog napada ili opasnosti."

**What else the act says.** The general limits on force and on firearms bind a shot at a vessel too, so they are written as
exceptions of the permission: čl. 8 st. 1 (proportionate), čl. 27 st. 1 (necessary), čl. 29 st. 1 (other means fail), čl. 30 st. 1 (lives of
others), čl. 30 st. 2 (a minor), and the warning of čl. 27 st. 3. čl. 29 st. 2 gives two grounds for a firearm (defence against a grave danger,
a serious crime) and does not say 'samo'; it is read as a separate permission, and the closed reading is a control.
Čl. 31 st. 1 is about a 'vozilo u pokretu'; the article names vehicles and vessels apart, so it does not reach a vessel.
čl. 27 st. 2 lets force prevent an escape 'ukoliko nije drugačije određeno ovim Zakonom': that clause makes čl. 27 st. 2 give way, and says nothing
about the order between čl. 31 st. 2 and čl. 28 st. 2. No clause of the act orders these two.

**The collision.** A chased vessel ignores a clear signal and sails away; nobody is attacked or in danger. čl. 31 st. 2 allows the shot,
čl. 28 st. 2 forbids it, for the only reason for it is to prevent the escape.

**Whether it is genuine depends on how čl. 28 st. 2 is read**, and the text leaves that open:

1. *A rule for the uses whose only reason is an escape*: the conditions cross and the conflict is genuine (`conflict`).
2. *A limit on every use of a firearm*: čl. 31 st. 2 is then strictly narrower and prevails as the special rule
   (`settled_if_general_limit`).
-/

namespace BihLaw.Findings.Bih3208CrossCheck

open BihLaw

/-- Why the officer would fire. -/
inductive Reason where
  /-- only to prevent a person's escape -/
  | escapeOnly
  /-- a ground of čl. 29 st. 2: a grave danger to life or body, or a serious crime -/
  | dangerOrCrime
  /-- any other reason, or several -/
  | other
  deriving DecidableEq, Repr

/-- A police officer of the canton considers using a firearm. -/
structure Situation where
  /-- 'U toku izvršavanja policijskih zadataka na morskim ili kopnenim plovnim putevima' -/
  policeTaskOnWater : Bool
  /-- a vessel is being chased -/
  vesselChased : Bool
  /-- a visible or audible signal to stop was given -/
  signalGiven : Bool
  /-- from a distance at which it can undoubtedly be received and understood -/
  signalReceivable : Bool
  /-- the vessel stopped after the signal -/
  stopped : Bool
  reason : Reason
  /-- the weapon is the only defence against a direct attack or danger -/
  onlyDefence : Bool
  /-- other means of force were used in vain or promise no success -/
  otherMeansFail : Bool
  /-- the shot would endanger the lives of other people -/
  endangersOthers : Bool
  /-- the shot would be at a minor -/
  atProtectedPerson : Bool
  /-- the warning, and the time to obey it, were given where the act requires them -/
  warnedAsRequired : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | useFirearm
  | refrain
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst"
    article }

/-- čl. 27 st. 1: 'samo kada je to neophodno potrebno i isključivo u mjeri potrebnoj radi ostvarenja zakonitog cilja'. -/
def necessary : OpenTerm Situation where
  term := "samo kada je to neophodno potrebno i isključivo u mjeri potrebnoj radi ostvarenja zakonitog cilja"
  source := src "čl. 27 st. 1"
  decidedBy := "the officer, then the director of the police administration (čl. 32 st. 4) and the courts"
  why := "whether the force is needed, and no more than needed, is weighed case by case"

/-- čl. 8 st. 1: 'mora biti prikladna i proporcionalna potrebi radi koje se poduzima'. -/
def proportionate : OpenTerm Situation where
  term := "mora biti prikladna i proporcionalna potrebi radi koje se poduzima"
  source := src "čl. 8 st. 1"
  decidedBy := "the officer, then the director of the police administration (čl. 32 st. 4) and the courts"
  why := "whether a shot is in proportion to the need to stop the vessel is weighed case by case"

/-- The general limits on force and firearms, each taking cases out of the permission. -/
def limits : List (Exception Situation) :=
  [ { source := src "čl. 8 st. 1", holds := fun s => ¬ proportionate.Holds s },
    { source := src "čl. 27 st. 1", holds := fun s => ¬ necessary.Holds s },
    { source := src "čl. 29 st. 1", holds := fun s => s.otherMeansFail = false },
    { source := src "čl. 30 st. 1", holds := fun s => s.endangersOthers = true ∧ s.onlyDefence = false },
    { source := src "čl. 30 st. 2", holds := fun s => s.atProtectedPerson = true ∧ s.onlyDefence = false },
    { source := src "čl. 27 st. 3", holds := fun s => s.warnedAsRequired = false } ]

/-- čl. 31 st. 2: on the water, a chased vessel that does not stop after a visible or audible signal given from a distance at which it
can be received and understood. The officer 'ima pravo' to use a firearm. -/
def vessel : Norm Situation Conduct where
  source := src "čl. 31 st. 2"
  scope s := s.policeTaskOnWater = true ∧ s.vesselChased = true ∧ s.signalGiven = true ∧
    s.signalReceivable = true ∧ s.stopped = false
  exceptions := limits
  deontic := .permission fun _ c => c = .useFirearm

/-- 'osim ukoliko je to jedini način odbrane od izravnog napada ili opasnosti' -/
def onlyDefenceException : Exception Situation :=
  { source := src "čl. 28 st. 2", holds := fun s => s.onlyDefence = true }

/-- čl. 28 st. 2, reading 1: where the only reason is to prevent a person's escape, no firearm. -/
def noShotAtEscape : Norm Situation Conduct where
  source := src "čl. 28 st. 2"
  scope s := s.reason = .escapeOnly
  exceptions := [onlyDefenceException]
  deontic := .duty fun _ c => c = .refrain

/-- čl. 28 st. 2, reading 2: a limit on every use of a firearm; it is not used if the only reason is an escape. -/
def generalLimit : Norm Situation Conduct where
  source := src "čl. 28 st. 2"
  scope _ := True
  exceptions := [onlyDefenceException]
  deontic := .duty fun s c => c = .useFirearm → s.reason ≠ .escapeOnly

/-- čl. 31 st. 2 if čl. 29 st. 2 were a closed list of grounds that binds it too. -/
def vesselIfGroundsClosed : Norm Situation Conduct :=
  { vessel with exceptions := { source := src "čl. 29 st. 2", holds := fun s => s.reason ≠ .dangerOrCrime } :: limits }

/-- A chased boat with adults aboard, suspected of a minor offence, does not stop after a clear signal and sails away. Nobody is attacked or in
danger, other means have failed, the officer has warned, and the shot would endanger no one else. -/
def fleeingBoat : Situation :=
  { policeTaskOnWater := true, vesselChased := true, signalGiven := true, signalReceivable := true, stopped := false
    reason := .escapeOnly, onlyDefence := false, otherMeansFail := true, endangersOthers := false
    atProtectedPerson := false, warnedAsRequired := true }

theorem vessel_applies (h : Determined [necessary, proportionate] fleeingBoat) : vessel.applies fleeingBoat := by
  have hn : necessary.Holds fleeingBoat := h _ (by simp)
  have hp : proportionate.Holds fleeingBoat := h _ (by simp)
  refine ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [vessel, limits, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl
  · exact fun hx => hx hp
  · exact fun hx => hx hn
  all_goals simp [fleeingBoat]

theorem not_defence : ∀ e ∈ [onlyDefenceException], ¬ e.holds fleeingBoat := by
  intro e he
  simp only [List.mem_singleton] at he
  subst he
  simp [onlyDefenceException, fleeingBoat]

/-- Reading 1. The fleeing boat falls under both: čl. 31 st. 2 allows the shot, čl. 28 st. 2 forbids it. Neither is narrower: a chased
vessel from which shots are fired is only under čl. 31 st. 2, a person fleeing on land only under čl. 28 st. 2. It holds if the use is judged
necessary and proportionate. -/
theorem conflict (h : Determined [necessary, proportionate] fleeingBoat) : GenuineConflict vessel noShotAtEscape := by
  refine ⟨fleeingBoat, ⟨vessel_applies h, ⟨rfl, not_defence⟩, .useFirearm, rfl, fun hc => Conduct.noConfusion hc⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { fleeingBoat with reason := .dangerOrCrime }) ⟨rfl, rfl, rfl, rfl, rfl⟩
      (fun hr => Reason.noConfusion hr))
    (not_moreSpecific_of (t := { fleeingBoat with policeTaskOnWater := false }) rfl (fun hs => Bool.noConfusion hs.1))
    (fun _ hx => hx) (fun _ hx => hx) (fun _ hx => hx) (fun _ hx => hx)

/-- Reading 2 collides on the same boat … -/
theorem collide_if_general_limit (h : Determined [necessary, proportionate] fleeingBoat) :
    Collide vessel generalLimit fleeingBoat :=
  ⟨vessel_applies h, ⟨trivial, not_defence⟩, .useFirearm, rfl, fun hc => hc rfl rfl⟩

/-- … but čl. 31 st. 2 is then the special rule and prevails: no defect. -/
theorem settled_if_general_limit : Settled vessel generalLimit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { fleeingBoat with policeTaskOnWater := false }, trivial, fun hs => Bool.noConfusion hs.1⟩
    (fun _ hx => hx) (fun _ hx => hx) (fun _ hx => hx)

/-- Control: if the grounds of čl. 29 st. 2 were closed and bound čl. 31 st. 2 too, nothing would collide. -/
theorem no_collision_if_grounds_closed (s : Situation) : ¬ Collide vesselIfGroundsClosed noShotAtEscape s := by
  intro hc
  have hr : s.reason = .escapeOnly := hc.2.1.1
  refine hc.1.2 _ (List.mem_cons_self ..) ?_
  simp [hr]

end BihLaw.Findings.Bih3208CrossCheck
