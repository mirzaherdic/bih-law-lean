import BihLaw.Defeasible

/-!
# BIH-2395, cross-check (MH-2698)

Second formalization, written from the claim and the articles' text only, before the first module was opened.

A municipal communal inspector of Srednjobosanski kanton has ordered measures by a decision (čl. 51 st. 4 of the
cantonal law) and has established a misdemeanour of their competence. Čl. 57 st. 1 of that law obliges them to file a request
for misdemeanour proceedings with the court. Čl. 53 st. 2 of the FBiH Zakon o prekršajima lets a request be filed only
where the conditions of čl. 54 for a misdemeanour order are not met.
-/

namespace BihLaw.Findings.Bih2395CrossCheck

/-- The ways of establishing a misdemeanour that čl. 54 st. 1 of the FBiH law lists. -/
inductive Established where
  /-- tač. 1: 'neposrednim opažanjem od ovlaštene službene osobe prilikom inspekcije, nadzora i pregleda', or from
  official records, notes or written reports of other bodies. -/
  | directObservation
  /-- tač. 2: data from a device for surveillance or measuring. -/
  | device
  /-- tač. 3: in inspection or other supervision, by examining documents, premises and goods, or in another lawful or
  indirect way. -/
  | inspectionOfPapersOrPremises
  /-- tač. 4: the offender's admission. -/
  | admission
  /-- None of the four. -/
  | otherwise
  deriving DecidableEq

/-- How the regulation breached lays the fine down (čl. 22 st. 1 and 2, čl. 54 st. 2 of the FBiH law). -/
inductive Fine where
  | fixed
  | formula
  | range
  deriving DecidableEq

structure Situation where
  /-- The person acting is the 'općinski komunalni inspektor' (cantonal law čl. 42). -/
  communalInspector : Bool
  /-- They belong to an 'ovlašteni organ' (FBiH law čl. 3 st. 1 tač. 1: b 'nadležni inspekcijski organi'). -/
  authorisedBody : Bool
  /-- They adopted 'rješenje u smislu stava (4) člana 51.', ordering measures and a time limit. -/
  orderedMeasures : Bool
  /-- There is a misdemeanour of the body's competence ('prekršaj iz njegove nadležnosti'). -/
  offence : Bool
  established : Established
  fine : Fine
  /-- 'Kada ovlašteni organ odluči izreći minimalnu novčanu kaznu, odnosno zaštitnu mjeru u najkraćem trajanju ili
  zaštitnu mjeru oduzimanja predmeta': the body holds such a sanction to be enough. -/
  minimumDecided : Bool

/-- What the inspector does about the misdemeanour. -/
structure Conduct where
  filesRequest : Bool
  issuesOrder : Bool

/-- The conditions of čl. 54 for a misdemeanour order. St. 1: 'Ovlašteni organ izdat će prekršajni nalog ukoliko
ustanovi da je prekršaj iz njegove nadležnosti utvrđen na jedan od sljedećih načina'. St. 2: 'samo u slučajevima kada
odgovarajući zakon ili drugi propis određuje fiksnu novčanu kaznu, kada novčana kazna može biti izračunata
korištenjem matematičke formule, ili kada ovlašteni organ odluči izreći minimalnu novčanu kaznu, …'. -/
def orderConditions (s : Situation) : Prop :=
  s.authorisedBody = true ∧ s.offence = true ∧ s.established ≠ .otherwise ∧
    (s.fine = .fixed ∨ s.fine = .formula ∨ s.minimumDecided = true)

def cantonalSource : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .law
  act := "Zakon o komunalnim djelatnostima"
  gazette := "Službene novine Srednjobosanskog kantona 13/13"
  article := "čl. 57 st. 1"

def federalSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o prekršajima"
  gazette := "Službene novine Federacije BiH 63/14, 19/25"
  article := "čl. 53 st. 2"

/-- Čl. 57 st. 1: 'Inspektor koji je donio rješenje u smislu stava (4) člana 51. ovoga zakona dužan je nadležnom sudu
podnijeti zahtjev za pokretanje prekršajnoga postupka.' Conditions: the communal inspector (čl. 42), the decision of
čl. 51 st. 4. The article names no offence; a request must state one (FBiH law čl. 62 st. 1 tač. 2), so the offence is
read as a condition too. `enacted` is left out: the corpus copy prints no publication date, and across legal orders no
rule uses it. -/
def mustFile : Norm Situation Conduct where
  source := cantonalSource
  scope s := s.communalInspector = true ∧ s.orderedMeasures = true ∧ s.offence = true
  deontic := .duty fun _ c => c.filesRequest = true

/-- Čl. 53 st. 2: 'Zahtjev za pokretanje prekršajnog postupka podnijet će se samo u slučajevima kada ne postoje uvjeti
za izdavanje prekršajnog naloga određeni u članu 54. ovog zakona.' It governs every misdemeanour of an authorised body,
also under cantonal and municipal regulations (čl. 12 st. 1). A request is lawful only without the conditions of čl. 54.
In force 14 August 2014 (63/14 of 6 August 2014, čl. 114). -/
def requestOnlyWithoutOrder : Norm Situation Conduct where
  source := federalSource
  enacted := 20140814
  scope s := s.authorisedBody = true ∧ s.offence = true
  deontic := .duty fun s c => c.filesRequest = true → ¬ orderConditions s

/-- The inspector saw the misdemeanour during an inspection, ordered measures by a decision, and holds the minimum of the
range (as in čl. 53 to 56 of the cantonal law) to be enough. -/
def witness : Situation where
  communalInspector := true
  authorisedBody := true
  orderedMeasures := true
  offence := true
  established := .directObservation
  fine := .range
  minimumDecided := true

/-- The two collide wherever the measures were ordered and the conditions of an order are met. -/
theorem collide_of_orderConditions {s : Situation} (hi : s.communalInspector = true)
    (hm : s.orderedMeasures = true) (ho : orderConditions s) :
    Collide mustFile requestOnlyWithoutOrder s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hi, hm, ho.2.1⟩,
    Norm.applies_of_no_exceptions rfl ⟨ho.1, ho.2.1⟩, fun _ h => h.2 h.1 ho⟩

theorem unsettled :
    ¬ Settled mustFile requestOnlyWithoutOrder ∧ ¬ Settled requestOnlyWithoutOrder mustFile :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- **The conflict.** In `witness` the inspector has ordered measures, so čl. 57 st. 1 obliges them to file a request.
The misdemeanour was seen directly in an inspection (čl. 54 st. 1 tač. 1) and the body has decided on the minimum fine
(čl. 54 st. 2), so the conditions of an order are met and čl. 53 st. 2 forbids the request. The laws are of two legal
orders and neither has a clause giving way. Čl. 113 st. 2 of the FBiH law ('U slučaju da su drugi zakoni u Federaciji u
suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon') names the law to apply; across legal orders it does not
settle the pair (`docs/method/conflicts--fines-and-penalties.md`). -/
theorem conflict : GenuineConflict mustFile requestOnlyWithoutOrder :=
  ⟨witness, collide_of_orderConditions rfl rfl
    ⟨rfl, rfl, by decide, Or.inr (Or.inr rfl)⟩, unsettled⟩

/-! ## Controls -/

/-- Nothing collides where the conditions of an order are not met: the inspector files the request. -/
theorem no_collision_without_orderConditions {s : Situation} (h : ¬ orderConditions s) :
    ¬ Collide mustFile requestOnlyWithoutOrder s :=
  fun hc => hc.2.2 ⟨true, false⟩ ⟨rfl, fun _ => h⟩

/-- Čl. 57 st. 1 read as a duty only to start proceedings, in whichever of the two ways of čl. 53 st. 1 the federal law
prescribes. -/
def mustStartEitherWay : Norm Situation Conduct :=
  { mustFile with deontic := .duty fun _ c => c.filesRequest = true ∨ c.issuesOrder = true }

/-- On that reading nothing collides. It is not the text's: 'nadležnom sudu podnijeti zahtjev' names the second way. -/
theorem no_conflict_if_either_way : ¬ GenuineConflict mustStartEitherWay requestOnlyWithoutOrder :=
  fun ⟨_, hc, _⟩ => hc.2.2 ⟨false, true⟩ ⟨Or.inr rfl, fun h => by cases h⟩

/-! ### The decision on the minimum taken as conduct

The minimum fine is a condition of an order only once the body 'odluči' on it. If that decision is counted as conduct the
inspector is free to choose, they can decide against the minimum and file the request. -/

/-- Conduct with the decision on the minimum in it. -/
structure ConductWithDecision extends Conduct where
  decidesMinimum : Bool

def mustFile' : Norm Situation ConductWithDecision where
  source := cantonalSource
  scope := mustFile.scope
  deontic := .duty fun _ c => c.filesRequest = true

def requestOnlyWithoutOrder' : Norm Situation ConductWithDecision where
  source := federalSource
  enacted := 20140814
  scope := requestOnlyWithoutOrder.scope
  deontic := .duty fun s c =>
    c.filesRequest = true → ¬ orderConditions { s with minimumDecided := c.decidesMinimum }

/-- On that reading a fine with a range gives no collision. -/
theorem no_collision_range_if_decision_is_conduct {s : Situation} (h : s.fine = .range) :
    ¬ Collide mustFile' requestOnlyWithoutOrder' s := by
  intro hc
  refine hc.2.2 ⟨⟨true, false⟩, false⟩ ⟨rfl, ?_⟩
  intro _ ho
  rcases ho.2.2.2 with hf | hf | hf
  · exact Fine.noConfusion (h.symm.trans hf)
  · exact Fine.noConfusion (h.symm.trans hf)
  · cases hf

/-- The conflict stays, on that reading too, for a fixed fine, which čl. 22 st. 1 allows. Every fine of the cantonal law
(čl. 53 to 56) has a range, so this is a misdemeanour of a municipal decision the inspector applies (čl. 51 st. 2, 59). -/
theorem conflict_fixed_fine_if_decision_is_conduct :
    GenuineConflict mustFile' requestOnlyWithoutOrder' :=
  ⟨{ witness with fine := .fixed, minimumDecided := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => h.2 h.1 ⟨rfl, rfl, fun e => Established.noConfusion e, Or.inl rfl⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2395CrossCheck
