import BihLaw.Defeasible

/-!
# BIH-1625, cross-check (MH-1490)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

An owner in Bosansko-podrinjski kanton Goražde asks for a permit to remove a building and does not enclose a photocopy
of the up-to-date cadastral plan.
The cantonal law has the body call on the owner to supply it, and dismiss the request without it; the federal law on
administrative procedure forbids asking a party for public documents on facts of which administrative bodies keep
official records.
-/

namespace BihLaw.Findings.Bih1625CrossCheck

/-! ## The request and its enclosures -/

/-- The body the owner's request is before. -/
inductive Body where
  | federalMinistry
  | cantonalMinistry
  /-- 'organ uprave nadležan za poslove građenja u jedinici lokalne samouprave' (čl. 143 st. 2) -/
  | localService
  /-- a body that is none of those of čl. 1 of the law on administrative procedure -/
  | other
  deriving DecidableEq

/-- The enclosures of čl. 143 st. 3: 'fotokopiju ažurnog katastarskog plana sa podacima o korisnicima predmetne i
susjednih parcela; dokaz o pravu vlasništva građevine; 3 primjerka projekta uklanjanja građevine; saglasnosti za
uklanjanje nadležnih tijela ili drugih pravnih lica ako se tim uklanjanjem može ugroziti javni interes (…), materijalna
dobra, život i zdravlje ljudi, okolina; procjena uticaja na okolinu u skladu sa posebnim zakonom ili odgovarajuća
okolinska dozvola …; dokaz o uplati administrativne takse'. -/
inductive Doc where
  | cadastralPlan
  | proofOfOwnership
  | removalProject
  | consents
  | environmentalAssessment
  | feeReceipt
  deriving DecidableEq

/-- Who keeps an official record ('službena evidencija') of the facts a document is about. -/
inductive Keeper where
  | administrativeBody
  /-- 'institucije koje imaju javne ovlasti' (čl. 1 st. 3 of the law on administrative procedure) -/
  | institutionWithPublicPowers
  /-- a court (the land register), or nobody -/
  | neither
  deriving DecidableEq

/-- The body's file on one request. -/
structure Situation where
  body : Body
  /-- the body is the one competent for this building (čl. 143 st. 2) -/
  competent : Bool
  /-- the owner asks for a permit to remove the building or a part of it -/
  ownerRequestsRemovalPermit : Bool
  /-- the removal is ordered by an inspection ruling (no permit is then needed, čl. 143 st. 1) -/
  orderedByInspection : Bool
  /-- the removal may endanger the public interest, property, life and health or the surroundings -/
  mayEndanger : Bool
  /-- a special law asks for an environmental assessment or permit -/
  environmentalLawApplies : Bool
  enclosed : Doc → Bool
  /-- the document is a certificate or another public document ('uvjerenja i druge javne isprave') -/
  publicDocument : Doc → Bool
  /-- who keeps the official record of the facts in the document -/
  recordKeeper : Doc → Keeper
  /-- the body has established that prescribed enclosures are missing -/
  shortfallEstablished : Bool
  /-- days since the owner received the written notice; `none`: not yet notified -/
  daysSinceNotice : Option Nat
  /-- the time limit, in days, the body left the owner in the notice -/
  daysLeft : Nat
  /-- the owner told the body in writing, in time, that the conditions cannot be met -/
  impossibilityNotified : Bool
  /-- a special federal law regulates this question of the procedure differently -/
  specialFederalLaw : Bool

/-- The enclosure is prescribed for this request; two items carry a condition of their own. -/
def Prescribed (s : Situation) : Doc → Prop
  | .consents => s.mayEndanger = true
  | .environmentalAssessment => s.environmentalLawApplies = true
  | _ => True

def Lacks (s : Situation) (d : Doc) : Prop := Prescribed s d ∧ s.enclosed d = false

/-- What the body does with the request. -/
structure Conduct where
  /-- the day after the request on which the body notifies the owner in writing; `none`: it does not -/
  noticeDay : Option Nat
  /-- the documents it calls on the owner to supply -/
  callsFor : Doc → Bool
  /-- the documents whose data it obtains itself, ex officio -/
  obtains : Doc → Bool
  /-- the documents for whose absence it dismisses the request -/
  dismissesForLackOf : Doc → Bool

/-- The body makes the party get the document: it calls for it, or dismisses the request for want of it. -/
def Demands (c : Conduct) (d : Doc) : Prop := c.callsFor d = true ∨ c.dismissesForLackOf d = true

/-! ## The law of the canton -/

def cantonalSource (article : String) : Source where
  jurisdiction := .canton "Bosansko-podrinjski"
  rank := .law
  act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde"
  gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26"
  article := article

/-- The cantonal procedure governs: the owner's request, not a removal ordered by inspection, before the
competent body. Čl. 143 st. 2: 'Odobrenje za uklanjanje izdaje organ uprave nadležan za poslove građenja u jedinici
lokalne samouprave, a za građevine iz člana 63. stav (2) ovog Zakona odobrenje za uklanjanje građevine izdaje
Ministarstvo, na zahtjev vlasnika građevine.' -/
def Governs (s : Situation) : Prop :=
  s.ownerRequestsRemovalPermit = true ∧ s.orderedByInspection = false ∧ s.competent = true ∧
    (s.body = .localService ∨ s.body = .cantonalMinistry)

/-- čl. 144 st. 3: 'Kada nadležni organ utvrdi da nisu dostavljeni propisani dokumenti uz zahtjev za izdavanje odobrenja
za uklanjanje, dužan je o tome pismeno izvijestiti podnosioca zahtjeva, najkasnije u roku od 10 dana od dana podnošenja
zahtjeva, te ga pozvati da zahtjev dopuni.'
'Propisani dokumenti' are those of čl. 143 st. 3. The call to complete the request reaches every one that is missing. -/
def callOnOwner : Norm Situation Conduct where
  source := cantonalSource "čl. 144 st. 3"
  scope s := Governs s ∧ s.shortfallEstablished = true ∧ (∃ d, Lacks s d) ∧ s.daysSinceNotice = none
  deontic := .duty fun s c =>
    (∃ n, c.noticeDay = some n ∧ n ≤ 10) ∧ ∀ d, Lacks s d → c.callsFor d = true

/-- The time left to the owner has run out: the one the body set, 'a najkasnije' 15 days from the notice. -/
def TimeExpired (s : Situation) : Prop := ∃ n, s.daysSinceNotice = some n ∧ min s.daysLeft 15 < n

/-- čl. 144 st. 4: 'Ukoliko podnosilac zahtjeva u ostavljenom roku, a najkasnije u roku od 15 dana od dana prijema pismene
obavijesti, ne ispuni sve uvjete ili pismeno ne obavijesti nadležni organ o nemogućnosti ispunjavanja potrebnih uvjeta
u zadatom roku, nadležni organ će zaključkom odbaciti zahtjev.'
Read with both omissions required ('ne ispuni … ili … ne obavijesti'), the narrower reading: an owner who told the
body in time that a condition cannot be met is outside the paragraph. -/
def dismissRequest : Norm Situation Conduct where
  source := cantonalSource "čl. 144 st. 4"
  scope s := Governs s ∧ s.shortfallEstablished = true ∧ (∃ d, Lacks s d) ∧ TimeExpired s ∧
    s.impossibilityNotified = false
  deontic := .duty fun s c => ∀ d, Lacks s d → c.dismissesForLackOf d = true

/-! ## The federal law on administrative procedure -/

def procedureSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o upravnom postupku"
  gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22"
  article := article

/-- Čl. 1 st. 1: 'Po ovom zakonu dužni su postupati organi uprave Federacije Bosne i Hercegovine … i organi uprave
kantona, kao i gradske i općinske službe za upravu i drugi organi … kad u upravnim stvarima, neposredno primjenjujući
propise, rješavaju o pravima, obavezama ili pravnim interesima građana, pravnih lica ili drugih stranaka.' A removal
permit is such a matter; the cantonal law says so too (čl. 144 st. 1: 'U postupku izdavanja odobrenja za uklanjanje
građevine primjenjuje se Zakon o upravnom postupku'). -/
def BoundByProcedureLaw (s : Situation) : Prop :=
  s.body ≠ .other ∧ s.ownerRequestsRemovalPermit = true

/-- A certificate or other public document about facts of which 'organi uprave i institucije iz člana (1) stav (3)
ovog zakona vode službene evidencije'. -/
def OnOfficialRecord (s : Situation) (d : Doc) : Prop :=
  s.publicDocument d = true ∧ s.recordKeeper d ≠ .neither

/-- Čl. 2: 'Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim federalnim zakonom,
urediti drukčije nego što su uređena ovim zakonom'. A cantonal law is no such law, and čl. 1 st. 2 lets a canton
only add rules 'koja moraju biti sukladna ovom zakonu'; so the norm below yields to no cantonal norm. -/
def bySpecialFederalLaw : Exception Situation where
  source := procedureSource "čl. 2"
  holds s := s.specialFederalLaw = true

/-- Čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju
uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona
vode službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti.' Čl. 14: 'Organ je dužan po
službenoj dužnosti pribavljati podatke o činjenicama o kojima se vodi službena evidencija.' -/
def obtainExOfficio : Norm Situation Conduct where
  source := procedureSource "čl. 158 st. 4"
  scope s := BoundByProcedureLaw s ∧ ∃ d, Lacks s d ∧ OnOfficialRecord s d
  exceptions := [bySpecialFederalLaw]
  deontic := .duty fun s c => ∀ d, Lacks s d → OnOfficialRecord s d → ¬ Demands c d ∧ c.obtains d = true

/-! ## The conflict -/

/-- An owner applies to the competent body for a permit to remove a building and encloses everything but the copy of
the cadastral plan; no consent or environmental document is needed.

Why that copy is a public document on an official record: where the real property cadastre is established, the
municipal administration keeps the data and the plans (Zakon o premjeru i katastru nekretnina čl. 168 st. 1–2), must
issue copies (čl. 169 st. 1), and 'Izvodi, uvjerenja, kopije i drugi podaci iz katastra nekretnina imaju značaj javne
isprave' (čl. 96); the cadastre holds the data on 'vlasnicima odnosno korisnicima nekretnina' (čl. 46 st. 1).
Elsewhere the plans and the cadastral file 'imaju snagu javne isprave' (Zakon o premjeru i katastru zemljišta čl. 9
st. 1), the municipal body keeps them (st. 2) and issues 'kopiju plana' (čl. 11 st. 1). The law on administrative
procedure gives documents issued from an official record the same quality (čl. 169 st. 3: 'Takva uvjerenja, odnosno
druge isprave imaju značaj javne isprave'). The land register is kept by a court, so the proof of ownership is not
counted here. -/
def withoutPlan : Situation where
  body := .localService
  competent := true
  ownerRequestsRemovalPermit := true
  orderedByInspection := false
  mayEndanger := false
  environmentalLawApplies := false
  enclosed d := decide (d ≠ .cadastralPlan)
  publicDocument d := decide (d = .cadastralPlan)
  recordKeeper d := if d = .cadastralPlan then .administrativeBody else .neither
  shortfallEstablished := true
  daysSinceNotice := none
  daysLeft := 15
  impossibilityNotified := false
  specialFederalLaw := false

/-- The same file sixteen days after the owner received the notice, the plan still missing and no word from the
owner. -/
def afterTheTimeLimit : Situation := { withoutPlan with daysSinceNotice := some 16 }

theorem plan_lacking : Lacks withoutPlan .cadastralPlan := ⟨trivial, rfl⟩

theorem plan_on_record : OnOfficialRecord withoutPlan .cadastralPlan := ⟨rfl, by decide⟩

theorem not_excepted {s : Situation} (h : s.specialFederalLaw = false) :
    ∀ e ∈ obtainExOfficio.exceptions, ¬ e.holds s := by
  intro e he
  cases he with
  | head =>
    intro h'
    have h'' : s.specialFederalLaw = true := h'
    rw [h] at h''
    cases h''
  | tail _ h => cases h

theorem obtain_applies : obtainExOfficio.applies withoutPlan :=
  ⟨⟨⟨by decide, rfl⟩, .cadastralPlan, plan_lacking, plan_on_record⟩, not_excepted rfl⟩

theorem obtain_applies_after : obtainExOfficio.applies afterTheTimeLimit :=
  ⟨⟨⟨by decide, rfl⟩, .cadastralPlan, plan_lacking, plan_on_record⟩, not_excepted rfl⟩

/-- Norms of two legal orders, neither giving way to the other: no reconciling rule decides them. -/
theorem unsettled (a : Norm Situation Conduct) (ha : a.source.jurisdiction = .canton "Bosansko-podrinjski")
    (hy : ∀ src, ¬ a.yields src) : ¬ Settled a obtainExOfficio ∧ ¬ Settled obtainExOfficio a :=
  unsettled_of_order_ne (by rw [ha]; decide) (hy _) (fun h => h)

/-- The owner's request lacks only the cadastral plan (`withoutPlan`). Under čl. 144 st. 3 the body must call on the
owner to supply it; under čl. 158 st. 4 it may not ask the owner for it and obtains the data itself. No handling of
the request does both, and the cantonal law is not one that may depart from the federal one (čl. 2). -/
theorem conflict : GenuineConflict callOnOwner obtainExOfficio := by
  refine ⟨withoutPlan, ⟨?_, obtain_applies, ?_⟩, unsettled _ rfl (fun _ h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl
      ⟨⟨rfl, rfl, rfl, Or.inl rfl⟩, rfl, ⟨.cadastralPlan, plan_lacking⟩, rfl⟩
  · intro c ⟨hcall, hobtain⟩
    exact (hobtain .cadastralPlan plan_lacking plan_on_record).1 (Or.inl (hcall.2 .cadastralPlan plan_lacking))

/-- The second step (`afterTheTimeLimit`): the plan has not come and the owner has said nothing. čl. 144 st. 4 has the
request dismissed for want of the plan; that makes the party get it on pain of losing the request, which čl. 158
st. 4 forbids. -/
theorem conflict_dismissal : GenuineConflict dismissRequest obtainExOfficio := by
  refine ⟨afterTheTimeLimit, ⟨?_, obtain_applies_after, ?_⟩, unsettled _ rfl (fun _ h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl
      ⟨⟨rfl, rfl, rfl, Or.inl rfl⟩, rfl, ⟨.cadastralPlan, plan_lacking⟩, ⟨16, rfl, by decide⟩, rfl⟩
  · intro c ⟨hdismiss, hobtain⟩
    exact (hobtain .cadastralPlan plan_lacking plan_on_record).1 (Or.inr (hdismiss .cadastralPlan plan_lacking))

end BihLaw.Findings.Bih1625CrossCheck
