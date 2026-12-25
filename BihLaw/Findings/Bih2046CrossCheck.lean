import BihLaw.Defects

/-!
# BIH-2046, cross-check (MH-1476)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A craftsman (natural person) who plasters a hospital in Županija Posavska is an 'izvođač' and must have on the
site 'rješenje o upisu u sudski registar' (čl. 139 st. 1). The court register enters legal persons and subjects
whose entry a special law of the Federation orders; the law on crafts orders entry in the Obrtni registar.
-/

namespace BihLaw.Findings.Bih2046CrossCheck

/-! ## Who builds -/

/-- The forms of a person who may stand on a site as contractor, by what decides entry in the court register. -/
inductive Form where
  /-- 'svi oblici privrednih društava i njihovog povezivanja, javna preduzeća, institucije koje imaju javne
  ovlasti, ustanove, javne korporacije, poslovna udruženja, zadruge, zadružni savezi' (registration law, čl. 5 st. 2) -/
  | listedSubject
  /-- 'drugo pravno lice koje se osniva u skladu sa zakonima Federacije, a radi sticanja dobiti' (čl. 3 tač. 9) -/
  | otherLegalPersonForProfit
  /-- a legal person whose entry a special law or a law of a canton orders (čl. 6 st. 1 and 2) -/
  | legalPersonEnteredByLaw
  /-- a legal person none of these provisions reaches -/
  | otherLegalPerson
  /-- 'obrtnik je fizičko lice koje obavlja djelatnost u svoje ime i za svoj račun' (crafts law, čl. 2 tač. b) -/
  | craftsman
  /-- any other natural person -/
  | otherNaturalPerson
  deriving DecidableEq

def Form.LegalPerson : Form → Prop
  | .craftsman | .otherNaturalPerson => False
  | _ => True

inductive Register where
  | court
  | crafts
  deriving DecidableEq

/-- What the contractor's registration covers. -/
inductive Registration where
  | none
  /-- 'registrirana za obavljanje te djelatnosti' (čl. 99 st. 1), 'registrirani za obavljanje djelatnosti
  građenja' (st. 2) -/
  | construction
  /-- 'registrirane samo za obavljanje određenih vrsta zanatskih radova u okviru djelatnosti građenja' (st. 4) -/
  | craftWorksOnly
  deriving DecidableEq

/-- The object built. -/
inductive Building where
  /-- 'individualni stambeni objekat' -/
  | dwelling
  /-- 'stambeno poslovni objekat' -/
  | dwellingBusiness
  | hospital
  | other
  deriving DecidableEq

/-- How a contractor takes part in the building (čl. 99 st. 4: 'samostalno ili kao podugovarači pravne osobe
registrirane za djelatnost građenja'). -/
inductive Role where
  | alone
  | subcontractorOfRegisteredLegalPerson
  | otherSubcontractor
  deriving DecidableEq

/-- A person carrying out works, and the works. -/
structure Site where
  form : Form
  registration : Registration
  /-- holds the Ministry's authorisation ('ovlaštenje Ministarstva'), in st. 4 the one for the craft in question -/
  authorised : Bool
  /-- the works are of the kinds of craft works the person is registered for -/
  worksOfOwnCraft : Bool
  role : Role
  building : Building
  /-- useful area in m² -/
  usefulArea : Nat
  /-- a building permit is needed (čl. 121) -/
  permitNeeded : Bool
  /-- works of 'građenje' are being carried out on a 'gradilište' (čl. 2 tač. 14, which includes
  'građevinsko-zanatske radove', and tač. 44) -/
  buildingUnderWay : Bool

/-! ## Sources -/

def zpArt (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

/-! ## The contractor (čl. 99) -/

/-- čl. 99 st. 2: 'Fizičke osobe - obrtnici, registrirani za obavljanje djelatnosti građenja mogu se baviti
građenjem individualnih stambenih objekata korisne površine do 300 m² i stambeno poslovnih objekata korisne
površine do 300 m² i svih objekata za koje nije potrebno ishoditi odobrenje za građenje.' -/
def CraftsmanMayBuildWhole (s : Site) : Prop :=
  s.registration = .construction ∧
    (((s.building = .dwelling ∨ s.building = .dwellingBusiness) ∧ s.usefulArea ≤ 300) ∨ s.permitNeeded = false)

/-- čl. 99 st. 4: 'Fizičke osobe – obrtnici, koje su registrirane samo za obavljanje određenih vrsta zanatskih
radova u okviru djelatnosti građenja, u smislu osnovnog zanimanja, mogu sudjelovati u građenju i samostalno ili
kao podugovarači pravne osobe registrirane za djelatnost građenja samo ako imaju ovlaštenje za dotične vrste
zanatskih radova.' No limit on the object. The paragraph calls these craftsmen 'takvi izvođači'. -/
def CraftsmanMayDoCraftWorks (s : Site) : Prop :=
  s.registration = .craftWorksOnly ∧ s.worksOfOwnCraft = true ∧
    (s.role = .alone ∨ s.role = .subcontractorOfRegisteredLegalPerson)

/-- čl. 99 st. 1: 'Građenjem građevine … može se baviti samo pravna i fizička osoba registrirana za obavljanje te
djelatnosti (u daljnjem tekstu: izvođač), uz uvjet da posjeduje ovlaštenje Ministarstva.' Natural persons are
the craftsmen of st. 2 and 4.

čl. 2 st. 1 tač. 47 calls the 'izvođač' a 'pravna osoba'. The abbreviation of čl. 99 st. 1 ('u daljnjem tekstu')
covers the articles after it, st. 4 says 'takvi izvođači' of craftsmen, and čl. 188 st. 4 fines 'fizička osoba –
obrtnik kao izvođač radova' for the breaches of st. 1, among them having no documents of čl. 139 on the site. So
the word in čl. 139 covers craftsmen. The other reading is `narrow` below. -/
def IsContractor (s : Site) : Prop :=
  s.authorised = true ∧
    ((s.form.LegalPerson ∧ s.registration = .construction) ∨
      (s.form = .craftsman ∧ (CraftsmanMayBuildWhole s ∨ CraftsmanMayDoCraftWorks s)))

/-! ## The register -/

/-- The law on crafts orders the craftsman's entry in the Obrtni registar, and in no other: 'Obrtni registar je
informacioni sistem za upravljanje procesom registracije … o obrtima, kojim upravlja Federalno ministarstvo …,
čiji upis je obavezan u skladu sa ovim zakonom' (čl. 2 tač. c); 'Konačno rješenje … nadležni organ izdaje kroz
Obrtni registar' (čl. 12 st. 3), the organ being municipal or of a city (čl. 2 tač. h). A search of the whole act
finds registration at a court only for the chambers (čl. 55 st. 2, čl. 62 st. 3), which are legal persons. -/
def CraftsLawOrders (f : Form) (r : Register) : Prop :=
  f = .craftsman ∧ r = .crafts

/-- Who can be entered in the court register: 'poslovni subjekt, odnosno pravno lice čiji je upis obavezan po ovom
zakonu … Subjekti upisa … su i subjekti čiji je upis određen posebnim zakonom Federacije' (registration law, čl. 3
tač. 9); the list of čl. 5 st. 2, ending 'i drugi subjekti određeni posebnim zakonom'; čl. 6 (legal persons whose
entry a special law or a cantonal law orders). For a craftsman the special law is the law on crafts. -/
def CourtEntryPossible (f : Form) : Prop :=
  f = .listedSubject ∨ f = .otherLegalPersonForProfit ∨ f = .legalPersonEnteredByLaw ∨ CraftsLawOrders f .court

theorem no_court_entry_for_craftsman : ¬ CourtEntryPossible .craftsman := by
  simp [CourtEntryPossible, CraftsLawOrders]

/-! ## The duty -/

/-- The documents the contractor has on the site. -/
structure Documents where
  /-- the decision on the contractor's own entry in the court register -/
  ownCourtDecision : Bool
  /-- the decision on the entry of the legal person it works for -/
  mainContractorsCourtDecision : Bool
  /-- a decision on the contractor's entry in the Obrtni registar -/
  craftsDecision : Bool
  authorisation : Bool
  /-- every other document of the list (contracts, appointments, permit, projects, building diary, …) -/
  otherListed : Bool

/-- 'objekte manjeg značaja' (čl. 139 st. 2). -/
def minorObject : OpenTerm Site :=
  { term := "objekte manjeg značaja", source := zpArt "čl. 139 st. 2",
    decidedBy := "the Ministry (its decree on the least documentation on a site) and the building inspector",
    why := "the act does not say which objects are of minor importance" }

/-- 'mala gradilišta' (čl. 139 st. 2). -/
def smallSite : OpenTerm Site :=
  { term := "mala gradilišta", source := zpArt "čl. 139 st. 2",
    decidedBy := "the Ministry (its decree on the least documentation on a site) and the building inspector",
    why := "the act does not say how large a small site is" }

/-- čl. 139 st. 2: 'Za objekte manjeg značaja i mala gradilišta izvođač ne mora imati sve dokumente navedene u
prethodnom stavku.' Read widely: either one is enough, and any document may then be missing. -/
def lessDocuments : Exception Site :=
  { source := zpArt "čl. 139 st. 2", holds := fun s => minorObject.Holds s ∨ smallSite.Holds s }

/-- čl. 139 st. 1: 'Izvođač na gradilištu, mora imati: – rješenje o upisu u sudski registar te ovlaštenje
Ministarstva za obavljanje djelatnosti građenja građevina ili pojedinih dijelova građevine, – ugovor o izvođenju
radova …'. Every contractor, for the whole list; 'te' joins the decision and the authorisation. A decision on
entry can be had only if the contractor can be entered. -/
def documentsOnSite : Norm Site Documents :=
  { source := zpArt "čl. 139 st. 1"
    enacted := 20160726
    scope := fun s => IsContractor s ∧ s.buildingUnderWay = true
    exceptions := [lessDocuments]
    deontic := .duty fun s c =>
      (c.ownCourtDecision = true ∧ CourtEntryPossible s.form) ∧
      (c.authorisation = true ∧ s.authorised = true) ∧ c.otherListed = true }

/-- No craftsman the duty governs can meet it, whatever the object. -/
theorem unmeetable_for_craftsman (s : Site) (h : s.form = .craftsman) :
    documentsOnSite.deontic.Unmeetable s := by
  intro c hc
  have h1 := hc.1.2
  rw [h] at h1
  exact no_court_entry_for_craftsman h1

/-- A plasterer registered in the Obrtni registar and authorised for that craft plasters a hospital of 8.000 m²
in Orašje as the subcontractor of a registered building company. -/
def plasterer : Site :=
  { form := .craftsman, registration := .craftWorksOnly, authorised := true, worksOfOwnCraft := true,
    role := .subcontractorOfRegisteredLegalPerson, building := .hospital, usefulArea := 8000,
    permitNeeded := true, buildingUnderWay := true }

theorem plasterer_in_scope : documentsOnSite.scope plasterer :=
  ⟨⟨rfl, .inr ⟨rfl, .inr ⟨rfl, rfl, .inr rfl⟩⟩⟩, rfl⟩

/-- The plasterer is a contractor under čl. 99 st. 4 on a site, so čl. 139 st. 1 governs, unless the hospital is an
object of minor importance or its site a small one (st. 2; the two hypotheses). The decision on entry in the court
register it must have there cannot exist. -/
theorem defect (hObject : ¬ minorObject.Holds plasterer) (hSite : ¬ smallSite.Holds plasterer) :
    ImpossibleDuty documentsOnSite := by
  refine ⟨plasterer, ⟨plasterer_in_scope, ?_⟩, unmeetable_for_craftsman _ rfl⟩
  intro e he
  simp only [documentsOnSite, List.mem_singleton] at he
  subst he
  exact fun h => h.elim hObject hSite

/-! ## Controls: what the finding rests on -/

/-- A building company meets the duty: the defect is the craftsman's alone. -/
theorem company_can_comply (s : Site) (hf : s.form = .listedSubject) (ha : s.authorised = true) :
    ¬ documentsOnSite.deontic.Unmeetable s :=
  fun h => h ⟨true, false, false, true, true⟩ ⟨⟨rfl, .inl hf⟩, ⟨rfl, ha⟩, rfl⟩

/-- The other reading of 'izvođač' (čl. 2 tač. 47, only legal persons), here with the forms the registration law
enters: nothing is impossible. čl. 99 st. 1 and čl. 188 st. 4 speak against it. -/
def narrow : Norm Site Documents :=
  { documentsOnSite with
    scope := fun s => documentsOnSite.scope s ∧ s.form.LegalPerson ∧ s.form ≠ .otherLegalPerson }

theorem narrow_possible : ¬ ImpossibleDuty narrow := by
  refine not_impossibleDuty_of_meetable rfl fun s ha => ⟨⟨true, false, false, true, true⟩, ⟨rfl, ?_⟩, ⟨rfl, ?_⟩, rfl⟩
  · obtain ⟨⟨_, hl, hn⟩, _⟩ := ha
    cases hf : s.form <;> simp_all [CourtEntryPossible, Form.LegalPerson]
  · exact ha.1.1.1.1

/-- If the list asked a craftsman for the decision of its own register ('rješenje o upisu u odgovarajući
registar'), the plasterer could comply. -/
def RepairedCompliant (s : Site) (c : Documents) : Prop :=
  ((c.ownCourtDecision = true ∧ CourtEntryPossible s.form) ∨
    (c.craftsDecision = true ∧ CraftsLawOrders s.form .crafts)) ∧
  (c.authorisation = true ∧ s.authorised = true) ∧ c.otherListed = true

theorem repaired_possible : ∃ c, RepairedCompliant plasterer c :=
  ⟨⟨false, false, true, true, true⟩, .inr ⟨rfl, rfl, rfl⟩, ⟨rfl, rfl⟩, rfl⟩

/-- If the decision of the building company it works for were enough, a subcontractor could comply. čl. 139 st. 1
asks each 'izvođač' for the decision with its authorisation ('te ovlaštenje Ministarstva'), so for its own; and a
craftsman working alone ('samostalno') has no such company. -/
def CompanysDecisionCompliant (s : Site) (c : Documents) : Prop :=
  (c.ownCourtDecision = true ∧ CourtEntryPossible s.form ∨
    c.mainContractorsCourtDecision = true ∧ s.role = .subcontractorOfRegisteredLegalPerson) ∧
  (c.authorisation = true ∧ s.authorised = true) ∧ c.otherListed = true

theorem companys_decision_possible : ∃ c, CompanysDecisionCompliant plasterer c :=
  ⟨⟨false, true, false, true, true⟩, .inr ⟨rfl, rfl⟩, ⟨rfl, rfl⟩, rfl⟩

theorem companys_decision_not_alone (c : Documents) : ¬ CompanysDecisionCompliant { plasterer with role := .alone } c := by
  intro h
  rcases h.1 with h1 | h1
  · exact no_court_entry_for_craftsman h1.2
  · exact absurd h1.2 (by decide)

end BihLaw.Findings.Bih2046CrossCheck
