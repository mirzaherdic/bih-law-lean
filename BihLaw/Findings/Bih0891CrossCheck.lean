import BihLaw.Defeasible

/-!
# BIH-0891, blind cross-check (MH-1163)

A firearm against a vessel that is chased on a waterway and does not stop: allowed by čl. 32 st. 2 of the Zakon o
policijskim službenicima Kantona 10, forbidden by čl. 29 st. 2 where the only reason is to prevent a person's flight.
Written from the claim and the articles in `corpus/` before the first formalization was opened.

The result depends on how čl. 29 st. 2 is read:

* 'samo iz razloga da bi se spriječio bijeg osobe' describes the case (flight is all there is to prevent): the
  conditions of the two provisions cross, and the conflict is genuine (`conflict`);
* the words describe the forbidden use, so that čl. 29 st. 2 speaks about every use of a firearm: čl. 32 st. 2 is
  the narrower rule and *lex specialis* settles the pair (`settled_if_reason_is_conduct`).

The first reading is taken: čl. 29 as a whole lists cases in which a means may not be used (st. 1 by the person it
would be used on, st. 2 and 3 by the aim), under the heading 'Izuzeće od uporabe određenih sredstava prisile'.
-/

namespace BihLaw.Findings.Bih0891CrossCheck

open BihLaw

/-- A police officer who could use a firearm. -/
structure Pursuit where
  /-- čl. 32 st. 2: 'Tijekom izvršavanja policijskih zadataka na plovnim putovima' -/
  taskOnWaterway : Bool
  /-- 'plovilo za kojim se vrši potjera' -/
  vesselPursued : Bool
  /-- 'upućen vidljiv ili čujan signal da se zaustavi' -/
  stopSignal : Bool
  /-- 'sa razdaljine s koje je nedvojbeno moguće primiti i razumjeti takav signal' -/
  signalReceivable : Bool
  /-- the vessel 'ne zaustavi' after the signal -/
  doesNotStop : Bool
  /-- čl. 29 st. 2: a person is in flight, and preventing it is the only reason to use the weapon -/
  flightOnlyReason : Bool
  /-- čl. 29 st. 2, čl. 31: the use is 'jedini način obrane od izravnoga napada ili opasnosti' -/
  onlyDefence : Bool
  /-- čl. 31 st. 1: the use 'bi ugrozila živote drugih ljudi' -/
  endangersOthers : Bool
  /-- čl. 31 st. 2: the use would be 'prema maloljetniku' -/
  againstMinor : Bool

inductive Act where
  | fire
  | holdFire
  deriving DecidableEq

def source (article : String) : Source where
  jurisdiction := .canton "10"
  rank := .law
  act := "Zakon o policijskim službenicima Kantona 10"
  gazette := "Narodne novine Hercegbosanske županije 11/23"
  article := article

/-! ## What only a body can determine -/

/-- Čl. 28 st. 1: 'Policijski službenik može uporabiti silu samo kada je to prijeko potrebno i isključivo u mjeri
potrebnoj radi ostvarenja zakonita cilja.' -/
def necessary : OpenTerm Pursuit where
  term := "prijeko potrebno"
  source := source "čl. 28 st. 1"
  decidedBy := "policijski komesar (čl. 33 st. 4), sud"
  why := "Whether force was strictly necessary for a lawful aim is judged on the circumstances of each use."

/-- Čl. 9 st. 1: 'Primjena policijskih ovlasti mora bili [biti] prikladna i razmjerna potrebi radi koje se poduzima.'
Čl. 30 st. 1 repeats that firearms are used 'Primjenjujući članak 9. ovoga Zakona'. -/
def proportionate : OpenTerm Pursuit where
  term := "prikladna i razmjerna potrebi radi koje se poduzima"
  source := source "čl. 9 st. 1"
  decidedBy := "policijski komesar (čl. 33 st. 4), sud"
  why := "Proportionality weighs the need against the harm in each case."

/-- Čl. 30 st. 1: a firearm may be used 'ako su već uporabljena sredstva prisile bila neučinkovita, ili ako uporaba
drugih sredstava prisile ne jamči uspjeh'. -/
def otherMeansFail : OpenTerm Pursuit where
  term := "uporaba drugih sredstava prisile ne jamči uspjeh"
  source := source "čl. 30 st. 1"
  decidedBy := "policijski komesar (čl. 33 st. 4), sud"
  why := "Whether other means of force would have promised success is an assessment of the circumstances."

/-! ## The two norms -/

/-- Čl. 32 st. 2: 'Tijekom izvršavanja policijskih zadataka na plovnim putovima, policijski službenik ima pravo
uporabiti vatreno oružje ako se plovilo za kojim se vrši potjera ne zaustavi nakon što mu je upućen vidljiv ili
čujan signal da se zaustavi i to sa razdaljine s koje je nedvojbeno moguće primiti i razumjeti takav signal.'

The general limits on force and firearms (čl. 9 st. 1, čl. 28 st. 1, čl. 30 st. 1, čl. 31) are exceptions. Not encoded:
čl. 30 st. 2, which gives a permission of its own (threats to life) and would, if read as the only cases in which
a firearm may be used, forbid the use here as well; čl. 32 st. 1, which is about a 'vozilo' and not a 'plovilo'; and the
warning of čl. 28 st. 3 and čl. 30 st. 3, 4, which governs how the use begins, not whether it is allowed. -/
def vessel : Norm Pursuit Act where
  source := source "čl. 32 st. 2"
  enacted := 20231230
  scope := fun s => s.taskOnWaterway = true ∧ s.vesselPursued = true ∧ s.stopSignal = true ∧
    s.signalReceivable = true ∧ s.doesNotStop = true
  exceptions :=
    [ { source := source "čl. 28 st. 1", holds := fun s => ¬ necessary.Holds s },
      { source := source "čl. 9 st. 1", holds := fun s => ¬ proportionate.Holds s },
      { source := source "čl. 30 st. 1", holds := fun s => ¬ otherMeansFail.Holds s },
      { source := source "čl. 31 st. 1", holds := fun s => s.endangersOthers = true ∧ s.onlyDefence = false },
      { source := source "čl. 31 st. 2", holds := fun s => s.againstMinor = true ∧ s.onlyDefence = false } ]
  deontic := .permission fun _ c => c = .fire

/-- 'osim ukoliko je to jedini način obrane od izravnoga napada ili opasnosti' (čl. 29 st. 2). -/
def defence : Exception Pursuit where
  source := source "čl. 29 st. 2"
  holds := fun s => s.onlyDefence = true

/-- Čl. 29 st. 2: 'Vatreno i specijalno oružje ne može se koristiti samo iz razloga da bi se spriječio bijeg osobe,
osim ukoliko je to jedini način obrane od izravnoga napada ili opasnosti.' It has no reservation for čl. 32; the
reservation 'Ukoliko nije drugačije određeno ovim Zakonom' stands only in čl. 28 st. 2, the general list of means and
aims ('sprečavanje bijega' among them), to which čl. 29 st. 2 is itself a limit. -/
def flight : Norm Pursuit Act where
  source := source "čl. 29 st. 2"
  enacted := 20231230
  scope := fun s => s.flightOnlyReason = true
  exceptions := [defence]
  deontic := .duty fun _ c => c ≠ .fire

/-- The people on a pursued vessel flee and ignore a signal they could receive; there is no attack or danger, no one
else is at risk and nobody on board is a minor. -/
def witness : Pursuit := ⟨true, true, true, true, true, true, false, false, false⟩

theorem vessel_applies (h : Determined [necessary, proportionate, otherMeansFail] witness) :
    vessel.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he hh
  simp only [vessel, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl
  · exact hh (h necessary (by simp))
  · exact hh (h proportionate (by simp))
  · exact hh (h otherMeansFail (by simp))
  · exact absurd hh.1 (by decide)
  · exact absurd hh.1 (by decide)

theorem flight_applies : flight.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he hh
  cases List.mem_singleton.1 he
  exact Bool.false_ne_true hh

/-- **BIH-0891.** Witness: a vessel pursued on a waterway does not stop after a signal it could receive; the only
reason to fire is that the people on board are getting away; nobody attacks or is in danger. Čl. 32 st. 2 allows the
shot, čl. 29 st. 2 forbids it. The conditions cross: a pursued vessel may be a threat as well (only čl. 32 st. 2), and
a person may flee on land (only čl. 29 st. 2). Assumed: the shot is found otherwise necessary and proportionate, with
no promise of success from other means. -/
theorem conflict (h : Determined [necessary, proportionate, otherMeansFail] witness) :
    GenuineConflict vessel flight :=
  ⟨witness, ⟨vessel_applies h, flight_applies, .fire, rfl, fun hc => hc rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, true, true, true, true, false, false, false, false⟩)
        ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Bool.false_ne_true h))
      (not_moreSpecific_of (t := ⟨false, false, false, false, false, true, false, false, false⟩)
        rfl (fun h => Bool.false_ne_true h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other reading -/

/-- Čl. 29 st. 2 with the reason in the forbidden use: in every case, no firearm for the sole sake of stopping flight. -/
def flightAsConduct : Norm Pursuit Act where
  source := source "čl. 29 st. 2"
  enacted := 20231230
  scope := fun _ => True
  exceptions := [defence]
  deontic := .duty fun s c => ¬ (c = .fire ∧ s.flightOnlyReason = true)

/-- On that reading čl. 32 st. 2 is the special rule for pursued vessels, and prevails. -/
theorem settled_if_reason_is_conduct : Settled vessel flightAsConduct :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨false, false, false, false, false, true, false, false, false⟩, trivial,
      fun h => Bool.false_ne_true h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0891CrossCheck
