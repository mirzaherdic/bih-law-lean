import BihLaw.Defeasible

/-!
# BIH-1877, cross-check (MH-1709)

Second, independent formalization, written from the claim and the articles alone.

* Zakon o putnim ispravama BiH čl. 18 st. 2: for a minor one parent applies "uz saglasnost drugog roditelja";
  st. 3 lists the cases in which the document is issued by way of exception.
* Uputstvo (55/09, 12/14) čl. 5 and 6: for a child born out of wedlock whose other parent refuses consent, the
  authority asks the social service for an opinion "o opravdanosti izdavanja putne isprave bez saglasnosti
  drugog roditelja" and then decides on the application by a rješenje.

The instruction is read as empowering the authority to grant the application: an opinion on whether issuing
without consent is justified has no use if the application can only be refused. The law's list has no case of a
refusal of consent, and čl. 18 st. 4 leaves to the bylaw only how the conditions "iz stava 3." are established.
-/

namespace BihLaw.Findings.Bih1877CrossCheck

/-- An application for a travel document for a child. -/
structure Situation where
  /-- 'maloljetna … lica' (law čl. 18 st. 2), 'maloljetna osoba' (instruction čl. 5). -/
  minor : Bool
  /-- 'zahtjev … podnosi jedan od roditelja' (čl. 18 st. 2), not another legal representative. -/
  parentApplies : Bool
  /-- 'rođena u vanbračnoj zajednici' (instruction čl. 5). -/
  bornOutOfWedlock : Bool
  /-- The other parent gave consent ('saglasnost drugog roditelja'). -/
  otherConsents : Bool
  /-- 'drugi roditelj odbija dati saglasnost' (instruction čl. 5). -/
  otherRefuses : Bool
  /-- 'vodi kao nestala osoba' (čl. 18 st. 3 tač. a). -/
  otherMissing : Bool
  /-- 'nepoznatog prebivališta ili boravišta' (tač. b). -/
  otherResidenceUnknown : Bool
  /-- 'nedostupan organu nadležnom za izdavanje putne isprave' (tač. c). -/
  otherUnreachable : Bool
  /-- 'odlukom suda, dodijeljeno starateljstvo nad djetetom' (tač. d). -/
  courtGaveCustody : Bool
  /-- The same decision makes the travel document depend on both parents' consent (tač. d; instruction čl. 4). -/
  courtRequiresBoth : Bool
  /-- The social service gave its written opinion (instruction čl. 5 and 6). -/
  opinionReceived : Bool

/-- What the authority decides on the application. -/
inductive Decision where
  | issue
  | refuse
  deriving DecidableEq

def law (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o putnim ispravama Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13"
  article := article

def instruction (article : String) : Source where
  jurisdiction := .state
  rank := .bylaw
  act := "Uputstvo o načinu utvrđivanja ispunjavanja uvjeta za izdavanje putne isprave iz člana 18. stav (3) Zakona o putnim ispravama BiH"
  gazette := "Službeni glasnik BiH 55/09, 12/14"
  article := article

/-- Čl. 18 st. 2: "Za maloljetna odnosno poslovno nesposobna lica zahtjev za izdavanje putnih isprava podnosi
jedan od roditelja uz saglasnost drugog roditelja, odnosno drugi zakonski zastupnik." On one parent's
application the document is not issued without the other's consent.

Exceptions, st. 3 ("Izuzetno od odredbi iz prethodnog stava putna isprava će se izdati u slijedećim
slučajevima"): a) the other parent is recorded as missing, b) of unknown residence, c) unreachable for the
authority, d) a court gave one parent custody, unless its decision makes the document depend on both parents'
consent (the sentence has one negation too many; instruction čl. 4 reads it so). The witness has no court
decision, so no reading of d) matters. -/
def consentRequired : Norm Situation Decision where
  source := law "čl. 18 st. 2"
  scope s := s.minor = true ∧ s.parentApplies = true
  exceptions := [
    { source := law "čl. 18 st. 3 tač. a", holds := fun s => s.otherMissing = true },
    { source := law "čl. 18 st. 3 tač. b", holds := fun s => s.otherResidenceUnknown = true },
    { source := law "čl. 18 st. 3 tač. c", holds := fun s => s.otherUnreachable = true },
    { source := law "čl. 18 st. 3 tač. d"
      holds := fun s => s.courtGaveCustody = true ∧ s.courtRequiresBoth = false }]
  deontic := .duty fun s d => d = .issue → s.otherConsents = true

/-- Čl. 5: "Ukoliko je maloljetna osoba za koju se podnosi zahtjev za izdavanje putne isprave rođena u
vanbračnoj zajednici, a drugi roditelj odbija dati saglasnost za izdavanje putne isprave, nadležni organ će od
nadležne Službe socijalne zaštite po mjestu prebivališta maloljetne osobe, zatražiti pismeno mišljenje o
opravdanosti izdavanja putne isprave bez saglasnosti drugog roditelja." Čl. 6: "Nadležni organ će poslije
dobijanja pismenog mišljenja nadležne Službe socijalne zaštite, u slučajevima predviđenim u članu 4. i 5. ovog
uputstva, rješenjem odlučiti o zahtjevu za izdavanje putne isprave maloljetnoj osobi." Either decision is open
to the authority. -/
def decideOnOpinion : Norm Situation Decision where
  source := instruction "čl. 5 i 6"
  scope s :=
    s.minor = true ∧ s.parentApplies = true ∧ s.bornOutOfWedlock = true ∧ s.otherRefuses = true ∧
    s.opinionReceived = true
  deontic := .permission fun _ d => d = .issue ∨ d = .refuse

/-- A mother applies for a passport for her minor child born out of wedlock. The father, whose address is known
and who answers the authority, refuses consent; no court has decided on custody; the social service has given
its opinion. -/
def witness : Situation where
  minor := true
  parentApplies := true
  bornOutOfWedlock := true
  otherConsents := false
  otherRefuses := true
  otherMissing := false
  otherResidenceUnknown := false
  otherUnreachable := false
  courtGaveCustody := false
  courtRequiresBoth := false
  opinionReceived := true

theorem consent_applies : consentRequired.applies witness := by
  simp [Norm.applies, consentRequired, witness]

theorem decide_applies : decideOnOpinion.applies witness := by
  simp [Norm.applies, decideOnOpinion, witness]

/-- In `witness` the instruction lets the authority issue the passport on the social service's opinion, while the
law forbids it: consent is missing and none of the cases of čl. 18 st. 3 is present. A bylaw does not displace
its law by being narrower or later. -/
theorem conflict : GenuineConflict decideOnOpinion consentRequired :=
  ⟨witness, ⟨decide_applies, consent_applies, .issue, Or.inl rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_rank_ne (by simp [decideOnOpinion, consentRequired, law, instruction]) id id⟩

end BihLaw.Findings.Bih1877CrossCheck
