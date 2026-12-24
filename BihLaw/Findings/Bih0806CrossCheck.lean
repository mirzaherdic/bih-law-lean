import BihLaw.Defeasible

/-!
# BIH-0806, blind cross-check (MH-1138)

A firearm against a vessel that does not stop when chased: allowed by čl. 31 st. 2 of the Zakon o policijskim
službenicima of the Županija Zapadnohercegovačka, forbidden by čl. 28 st. 2 where the only reason is to prevent a
person's flight. Written from the claim and the articles in `corpus/` before the first formalization was opened.

The result depends on where čl. 28 st. 2 puts the words 'samo iz razloga sprječavanja bijega osobe':

* as a condition of the case (the officer has no other reason), the two provisions cross and the conflict is
  genuine (`conflict`);
* as a description of the forbidden use, čl. 28 st. 2 speaks of every use of a firearm, čl. 31 st. 2 is the
  narrower rule, and *lex specialis* settles the pair (`settled_if_reason_is_conduct`).
-/

namespace BihLaw.Findings.Bih0806CrossCheck

open BihLaw

/-- A police officer with a firearm at hand. -/
structure Encounter where
  /-- čl. 31 st. 2: 'Tijekom izvršavanja policijskih zadataka na plovnim putovima' -/
  policeTaskOnWaterway : Bool
  /-- 'plovilo za kojim se vrši potjera' -/
  vesselChased : Bool
  /-- 'nakon što mu je upućen vidljiv ili čujan signal da se zaustavi' -/
  signalGiven : Bool
  /-- 'sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav signal' -/
  signalWithinRange : Bool
  /-- 'se … ne zaustavi' -/
  vesselStops : Bool
  /-- čl. 28 st. 2: a person is fleeing, and preventing it is the only reason there is to use the weapon -/
  onlyReasonFlight : Bool
  /-- čl. 28 st. 2, čl. 30: 'jedini način odbrane od izravnog napada ili opasnosti' -/
  onlyDefence : Bool
  /-- čl. 30 st. 1: the use 'bi ugrozila živote drugih ljudi' -/
  endangersOthers : Bool
  /-- čl. 30 st. 2: the use would be 'prema maloljetniku' -/
  againstMinor : Bool

inductive Conduct where
  | useFirearm
  | refrain
  deriving DecidableEq

def source (article : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke"
  gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25"
  article := article

/-- Čl. 27 st. 1: 'Policijski službenik može uporabiti silu samo kada je to prijeko potrebno i isključivo u mjeri
potrebnoj radi ostvarenja zakonitog cilja.' -/
def necessary : OpenTerm Encounter where
  term := "prijeko potrebno"
  source := source "čl. 27 st. 1"
  decidedBy := "policijski komesar (čl. 32 st. 4), sud"
  why := "Whether force was strictly necessary for a lawful aim is judged on the circumstances of each use."

/-- Čl. 8 st. 1: 'Primjena policijskih ovlasti mora biti prikladna i razmjerna potrebi radi koje se poduzima.' -/
def proportionate : OpenTerm Encounter where
  term := "prikladna i razmjerna potrebi radi koje se poduzima"
  source := source "čl. 8 st. 1"
  decidedBy := "policijski komesar (čl. 32 st. 4), sud"
  why := "Proportionality is a weighing of the need against the harm in each case."

/-- Čl. 31 st. 2: 'Tijekom izvršavanja policijskih zadataka na plovnim putovima, policijski službenik ima pravo
uporabiti vatreno oružje ako se plovilo za kojim se vrši potjera ne zaustavi nakon što mu je upućen vidljiv ili
čujan signal da se zaustavi i to sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav signal.'
The general limits of čl. 8 st. 1, čl. 27 st. 1 and čl. 30 are exceptions. Čl. 28 st. 2 is the other norm. -/
def vessel : Norm Encounter Conduct where
  source := source "čl. 31 st. 2"
  scope := fun s => s.policeTaskOnWaterway = true ∧ s.vesselChased = true ∧ s.signalGiven = true ∧
    s.signalWithinRange = true ∧ s.vesselStops = false
  exceptions :=
    [ { source := source "čl. 27 st. 1", holds := fun s => ¬ necessary.Holds s },
      { source := source "čl. 8 st. 1", holds := fun s => ¬ proportionate.Holds s },
      { source := source "čl. 30 st. 1", holds := fun s => s.endangersOthers = true ∧ s.onlyDefence = false },
      { source := source "čl. 30 st. 2", holds := fun s => s.againstMinor = true ∧ s.onlyDefence = false } ]
  deontic := .permission fun _ c => c = .useFirearm

/-- 'osim ukoliko je to jedini način odbrane od izravnog napada ili opasnosti' (čl. 28 st. 2). -/
def defence : Exception Encounter where
  source := source "čl. 28 st. 2"
  holds := fun s => s.onlyDefence = true

/-- Čl. 28 st. 2: 'Vatreno i specijalno oružje ne može se koristiti samo iz razloga sprječavanja bijega osobe, osim
ukoliko je to jedini način odbrane od izravnog napada ili opasnosti.' The reason is read as a condition of the
case. -/
def flight : Norm Encounter Conduct where
  source := source "čl. 28 st. 2"
  scope := fun s => s.onlyReasonFlight = true
  exceptions := [defence]
  deontic := .duty fun _ c => c ≠ .useFirearm

/-- The people on board flee on a waterway and ignore the signal; nobody is attacked or endangered. -/
def witness : Encounter := ⟨true, true, true, true, false, true, false, false, false⟩

theorem vessel_applies (h : Determined [necessary, proportionate] witness) : vessel.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he hh
  simp only [vessel, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · exact hh (h necessary (by simp))
  · exact hh (h proportionate (by simp))
  · exact absurd hh.1 (by decide)
  · exact absurd hh.1 (by decide)

/-- **BIH-0806**, on the reading that the reason is a condition of the case. Witness: a chased vessel on a waterway
does not stop after a signal it could receive; the only reason to shoot is that the people on board are getting
away; nobody attacks. Čl. 31 st. 2 allows the shot, čl. 28 st. 2 forbids it. The conditions cross: a chased vessel may
also be a threat (only čl. 31 st. 2), a person may flee on foot (only čl. 28 st. 2). It is assumed that the shot is
otherwise necessary and proportionate. -/
theorem conflict (h : Determined [necessary, proportionate] witness) : GenuineConflict vessel flight := by
  refine ⟨witness, ⟨vessel_applies h, ⟨rfl, ?_⟩, .useFirearm, rfl, fun hc => hc rfl⟩, ?_⟩
  · intro e he hh
    cases List.mem_singleton.1 he
    exact Bool.false_ne_true hh
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, true, true, true, false, false, false, false, false⟩)
        ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Bool.false_ne_true h))
      (not_moreSpecific_of (t := ⟨false, false, false, false, false, true, false, false, false⟩)
        rfl (fun h => absurd h.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## The other reading -/

/-- Čl. 28 st. 2 with the reason in the forbidden conduct: whatever the case, the weapon is not used where flight is
the only reason. -/
def flightAsConduct : Norm Encounter Conduct where
  source := source "čl. 28 st. 2"
  scope := fun _ => True
  exceptions := [defence]
  deontic := .duty fun s c => ¬ (c = .useFirearm ∧ s.onlyReasonFlight = true)

/-- On that reading čl. 31 st. 2, which speaks only of chased vessels, is the special rule for them and prevails. -/
theorem settled_if_reason_is_conduct : Settled vessel flightAsConduct :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨false, false, false, false, false, true, false, false, false⟩, trivial,
      fun h => absurd h.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0806CrossCheck
