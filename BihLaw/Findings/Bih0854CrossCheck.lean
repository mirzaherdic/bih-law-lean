import BihLaw.Defeasible

/-!
# BIH-0854, cross-check (MH-1155)

Written from the claim and the text in `corpus/` alone. Zakon o policijskim službenicima Kantona Sarajevo
(Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26): čl. 31 st. 2 gives the officer the right to use a
firearm when a chased vessel does not stop after a signal; čl. 28 st. 2 forbids using one only to prevent a
person's flight.

Readings, stated:

* 'samo iz razloga da bi se spriječio bijeg lica' is a condition of the prohibition, so it is part of its scope.
  Čl. 31 st. 2 has no condition about the reason: a chased vessel may be fired at to stop its persons escaping or
  for another reason as well (it carries a hostage, it is about to ram). So neither scope contains the other.
  `settled_if_reason_ignored` shows what depends on this: against a prohibition covering every flight, whatever
  the reason, čl. 31 st. 2 would be the special rule and the pair would be settled.
* The other limits on firearms are kept as exceptions to the permission: čl. 8 st. 1, čl. 27 st. 1, čl. 29 st. 1 and
  čl. 30 st. 1 and 2. 'Sprečavanje bijega' is itself one of the aims čl. 27 st. 3 allows, so they do not remove the
  case by themselves. 'Prikladna i proporcionalna' and 'neophodno potrebno' are open terms: the theorem holds if the
  use is judged to meet them. (The blind version, commit d920207cc, wrote these two as `Bool`s the witness set to
  true, with čl. 29 st. 1 in the scope; changed after the comparison with the first module, because an open term may
  not be encoded so.)
* Čl. 29 st. 2 ('može upotrijebiti vatreno oružje ako nema drugog načina da …') is a separate ground for using a
  firearm, not a condition of čl. 31 st. 2, which states its own case with 'ima pravo upotrijebiti'.
-/

namespace BihLaw.Findings.Bih0854CrossCheck

open BihLaw

/-- One occasion on which an officer considers firing. -/
structure Occasion where
  /-- the officer is one the law governs (čl. 2, čl. 2a) -/
  governedOfficer : Bool
  /-- 'u toku izvršavanja policijskih zadataka na plovnim putevima' -/
  policeTaskOnWaterway : Bool
  /-- 'plovilo za kojim se vrši potjera' -/
  vesselChased : Bool
  /-- 'upućen vidljiv ili čujan signal da se zaustavi': visible -/
  visibleSignal : Bool
  /-- … or audible -/
  audibleSignal : Bool
  /-- 'sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav signal' -/
  signalUnmistakable : Bool
  /-- 'ne zaustavi nakon što mu je upućen … signal' -/
  vesselStopped : Bool
  /-- a person is fleeing ('bijeg lica'), here aboard the vessel -/
  personFleeing : Bool
  /-- the only reason for firing would be to prevent that flight ('samo iz razloga') -/
  onlyReasonPreventFlight : Bool
  /-- 'jedini način odbrane od izravnog napada ili opasnosti' -/
  onlyDefence : Bool
  /-- the person fleeing is 'lice lišeno slobode' -/
  deprivedOfLiberty : Bool
  /-- the person fleeing is an 'osuđeno lice koje bježi iz ustanove za izvršavanje krivičnih sankcija' -/
  convictEscapingInstitution : Bool
  /-- firing would endanger 'živote drugih ljudi' (čl. 30 st. 1) -/
  endangersOthers : Bool
  /-- firing would be 'prema maloljetniku' (čl. 30 st. 2) -/
  againstMinor : Bool
  /-- other means were ineffective or do not guarantee success (čl. 29 st. 1) -/
  otherMeansInsufficient : Bool
  deriving DecidableEq

/-- What the officer does. -/
inductive Act where
  | fires
  | doesNotFire
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o policijskim službenicima Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26"
    article := article }

/-- Čl. 8 st. 1: 'Primjena policijskih ovlaštenja mora biti prikladna i proporcionalna potrebi radi koje se
poduzima.' -/
def proportionate : OpenTerm Occasion :=
  { term := "prikladna i proporcionalna", source := src "čl. 8 st. 1"
    decidedBy := "the police officer; the head of the police body on review (čl. 32 st. 4); the courts"
    why := "the law gives no measure of proportionality" }

/-- Čl. 27 st. 1: 'Policijski službenik može upotrijebiti silu samo kada je to neophodno potrebno i isključivo u
mjeri potrebnoj radi ostvarenja zakonitog cilja, u skladu sa stavom (3) ovog člana.' St. 3 names 'sprečavanje
bijega' among the aims. -/
def necessary : OpenTerm Occasion :=
  { term := "neophodno potrebno", source := src "čl. 27 st. 1"
    decidedBy := "the police officer; the head of the police body on review (čl. 32 st. 4); the courts"
    why := "the law gives no criteria for when force is necessary" }

/-- Čl. 30 st. 1: 'Upotreba vatrenog oružja nije dozvoljena ako bi ugrozila živote drugih ljudi, osim ako je to
jedini način odbrane sebe ili drugoga od izravnog napada ili opasnosti.' -/
def othersEndangered : Exception Occasion :=
  { source := src "čl. 30 st. 1", holds := fun o => o.endangersOthers = true ∧ o.onlyDefence = false }

/-- Čl. 30 st. 2: 'Upotreba vatrenog oružja nije dozvoljena prema maloljetniku, osim ako je to jedini način
odbrane sebe ili drugoga od izravnog napada ili opasnosti.' -/
def minor : Exception Occasion :=
  { source := src "čl. 30 st. 2", holds := fun o => o.againstMinor = true ∧ o.onlyDefence = false }

/-- Čl. 8 st. 1: no use that is not 'prikladna i proporcionalna'. -/
def disproportionate : Exception Occasion :=
  { source := src "čl. 8 st. 1", holds := fun o => ¬ proportionate.Holds o }

/-- Čl. 27 st. 1: no use that is not 'neophodno potrebno'. -/
def unnecessary : Exception Occasion :=
  { source := src "čl. 27 st. 1", holds := fun o => ¬ necessary.Holds o }

/-- Čl. 29 st. 1: a firearm only 'ako su već upotrijebljena sredstva sile bila neefikasna, ili ako upotreba drugih
sredstava sile ne garantira uspjeh'. -/
def otherMeansSuffice : Exception Occasion :=
  { source := src "čl. 29 st. 1", holds := fun o => o.otherMeansInsufficient = false }

/-- Čl. 31 st. 2: 'U toku izvršavanja policijskih zadataka na plovnim putevima, policijski službenik ima pravo
upotrijebiti vatreno oružje ako se plovilo za kojim se vrši potjera ne zaustavi nakon što mu je upućen vidljiv ili
čujan signal da se zaustavi i to sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti takav signal.'
The limits other articles put on it (čl. 8 st. 1, čl. 27 st. 1, čl. 29 st. 1, čl. 30) are its exceptions. Entry into
force: 21. 9. 2018. -/
def vesselPermission : Norm Occasion Act :=
  { source := src "čl. 31 st. 2"
    enacted := 20180921
    scope := fun o => o.governedOfficer = true ∧ o.policeTaskOnWaterway = true ∧ o.vesselChased = true ∧
      (o.visibleSignal = true ∨ o.audibleSignal = true) ∧ o.signalUnmistakable = true ∧
      o.vesselStopped = false
    exceptions := [disproportionate, unnecessary, otherMeansSuffice, othersEndangered, minor]
    deontic := .permission fun _ x => x = .fires }

/-- Čl. 28 st. 2: '… osim ukoliko je to jedini način odbrane od izravnog napada ili opasnosti …' -/
def defence : Exception Occasion :=
  { source := src "čl. 28 st. 2", holds := fun o => o.onlyDefence = true }

/-- Čl. 28 st. 2: '… ili se radi o bijegu lica lišenog slobode …' -/
def detainee : Exception Occasion :=
  { source := src "čl. 28 st. 2", holds := fun o => o.deprivedOfLiberty = true }

/-- Čl. 28 st. 2: '… ili osuđenog lica koje bježi iz ustanove za izvršavanje krivičnih sankcija.' -/
def convict : Exception Occasion :=
  { source := src "čl. 28 st. 2", holds := fun o => o.convictEscapingInstitution = true }

/-- Čl. 28 st. 2: 'Vatreno oružje i specijalne vrste oružja ne mogu se koristiti samo iz razloga da bi se spriječio
bijeg lica, osim ukoliko …' (the three exceptions above). -/
def flightProhibition : Norm Occasion Act :=
  { source := src "čl. 28 st. 2"
    enacted := 20180921
    scope := fun o => o.governedOfficer = true ∧ o.personFleeing = true ∧ o.onlyReasonPreventFlight = true
    exceptions := [defence, detainee, convict]
    deontic := .duty fun _ x => x = .doesNotFire }

/-- A chased vessel keeps going after a clear signal; an adult aboard, neither detained nor an escaped convict, is
fleeing; nobody is attacked or endangered; stopping the flight is the only reason to fire. -/
def fleeingVessel : Occasion :=
  { governedOfficer := true, policeTaskOnWaterway := true, vesselChased := true, visibleSignal := true
    audibleSignal := true, signalUnmistakable := true, vesselStopped := false, personFleeing := true
    onlyReasonPreventFlight := true, onlyDefence := false, deprivedOfLiberty := false
    convictEscapingInstitution := false, endangersOthers := false, againstMinor := false
    otherMeansInsufficient := true }

/-- The same vessel, fired at for another reason too: only čl. 31 st. 2 speaks. -/
def otherReason : Occasion := { fleeingVessel with onlyReasonPreventFlight := false }

/-- A person fleeing on land, no vessel: only čl. 28 st. 2 speaks. -/
def flightOnLand : Occasion :=
  { fleeingVessel with policeTaskOnWaterway := false, vesselChased := false }

theorem permission_applies (h : Determined [proportionate, necessary] fleeingVessel) :
    vesselPermission.applies fleeingVessel := by
  have h₁ : proportionate.Holds fleeingVessel := h _ (by simp)
  have h₂ : necessary.Holds fleeingVessel := h _ (by simp)
  refine ⟨by simp [vesselPermission, fleeingVessel], ?_⟩
  intro e he
  simp only [vesselPermission, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl
  · exact fun hn => hn h₁
  · exact fun hn => hn h₂
  · exact fun hn => Bool.noConfusion hn
  · exact fun hn => Bool.noConfusion hn.1
  · exact fun hn => Bool.noConfusion hn.1

theorem prohibition_applies : flightProhibition.applies fleeingVessel := by
  simp [Norm.applies, flightProhibition, defence, detainee, convict, fleeingVessel]

/-- **Witness** `fleeingVessel`: it meets every condition of čl. 31 st. 2 (a task on a waterway, a chase, a clear
signal, no stop), and firing only to stop the flight is what čl. 28 st. 2 forbids outside its three exceptions, none
of which holds. If the shot is judged proportionate and necessary (`h`, open terms), one provision allows it and the
other forbids it. The two are in one act, neither is narrower
than the other and neither refers to the other. -/
theorem conflict (h : Determined [proportionate, necessary] fleeingVessel) :
    GenuineConflict vesselPermission flightProhibition := by
  refine ⟨fleeingVessel, ⟨permission_applies h, prohibition_applies, .fires, rfl, ?_⟩, ?_⟩
  · intro h
    cases h
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherReason)
        (by simp [vesselPermission, otherReason, fleeingVessel])
        (by simp [flightProhibition, otherReason, fleeingVessel]))
      (not_moreSpecific_of (t := flightOnLand)
        (by simp [flightProhibition, flightOnLand, fleeingVessel])
        (by simp [vesselPermission, flightOnLand, fleeingVessel]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: in each exception of čl. 28 st. 2 there is no conflict. -/
theorem no_conflict_in_exceptions {o : Occasion}
    (h : o.onlyDefence = true ∨ o.deprivedOfLiberty = true ∨ o.convictEscapingInstitution = true) :
    ¬ GenuineConflictAt vesselPermission flightProhibition o := by
  refine not_genuine_of_defeated (Or.inr ?_)
  rcases h with h | h | h
  · exact ⟨defence, by simp [flightProhibition], h⟩
  · exact ⟨detainee, by simp [flightProhibition], h⟩
  · exact ⟨convict, by simp [flightProhibition], h⟩

/-! ### What rests on the words 'samo iz razloga' -/

/-- Not the text: the prohibition with the reason left out of its conditions and an unstopped chase counted as a
flight in itself, so that it speaks of every flight. -/
def everyFlight : Norm Occasion Act :=
  { flightProhibition with
    scope := fun o => o.governedOfficer = true ∧
      (o.personFleeing = true ∨ (o.vesselChased = true ∧ o.vesselStopped = false)) }

/-- Read so, čl. 31 st. 2 would be *lex specialis* and the pair settled. The finding therefore rests on the reason
being a condition of čl. 28 st. 2, as its text writes it. -/
theorem settled_if_reason_ignored : Settled vesselPermission everyFlight := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, flightOnLand, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro o ho
    exact ⟨ho.1, Or.inr ⟨ho.2.2.1, ho.2.2.2.2.2⟩⟩
  · simp [everyFlight, flightOnLand, fleeingVessel]
  · simp [vesselPermission, flightOnLand, fleeingVessel]

end BihLaw.Findings.Bih0854CrossCheck
