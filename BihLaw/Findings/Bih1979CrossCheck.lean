import BihLaw.Defeasible

/-!
# BIH-1979, cross-check (MH-1763)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A candidate for the registrars' exam applies to the Federal Ministry of the Interior. The rulebook has the candidate get
and enclose a certificate from the register of births; the law on administrative procedure and the law on registers
have the ministry obtain those data itself.
-/

namespace BihLaw.Findings.Bih1979CrossCheck

/-- Who keeps the register in which the candidate's birth is entered. -/
inductive RegisterKeeper where
  /-- a municipal or city service of the Federation (law on registers čl. 7 st. 1) -/
  | federationMunicipality
  /-- a body outside the Federation: the other entity, Brčko District, another state -/
  | outsideFederation
  /-- the birth is entered in no register -/
  | none
  deriving DecidableEq

/-- An application for the exam. -/
structure Situation where
  /-- a candidate has applied to the ministry to take the exam (rulebook čl. 6 st. 1) -/
  appliesForExam : Bool
  /-- the ministry decides the application by an administrative decision (rulebook čl. 6 st. 4) -/
  decidedByDecision : Bool
  birthRegister : RegisterKeeper
  /-- the ministry needs the name and the date and place of birth for the matter -/
  birthDataNeeded : Bool
  /-- a special federal law regulates this question of the procedure differently -/
  specialFederalLaw : Bool

/-- Who gets the proof of the birth data for the file. -/
inductive Supplier where
  | candidate
  | ministry
  | nobody
  deriving DecidableEq

/-- How the birth data come into the file. -/
structure Conduct where
  certificateFrom : Supplier

def rulebookSource : Source where
  jurisdiction := .fbih
  rank := .bylaw
  act := "Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara"
  gazette := "Službene novine Federacije BiH 83/14, 101/14, 32/17"
  article := "čl. 6 st. 3 tač. 3"

/-- Čl. 6 st. 3: 'Kandidat je dužan uz zahtjev iz stava 1. ovog člana priložiti sljedeće akte: … 3) uvjerenje iz matične
knjige rođenih koje sadrži lično ime (ime oca ili majke), datum i mjesto rođenja kandidata.' Every candidate, whatever
register the birth is in; the candidate has to get the certificate. -/
def encloseCertificate : Norm Situation Conduct where
  source := rulebookSource
  scope s := s.appliesForExam = true
  deontic := .duty fun _ c => c.certificateFrom = .candidate

def procedureSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o upravnom postupku"
  gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22"
  article := article

/-- Čl. 2: 'Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim federalnim zakonom,
urediti drukčije nego što su uređena ovim zakonom'. A minister's rulebook is no federal law. -/
def bySpecialLaw : Exception Situation where
  source := procedureSource "čl. 2"
  holds s := s.specialFederalLaw = true

/-- Čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i
druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti.'

The law binds 'organi uprave Federacije' when they decide 'o pravima, obavezama ili pravnim interesima građana' (čl. 1
st. 1). The registers are 'osnovne službene evidencije o ličnim stanjima građana' and certificates from them are public
documents (law on registers čl. 2 st. 1, čl. 3 st. 1). 'Organi uprave' are those of čl. 1 st. 1, all of the Federation,
so a register kept elsewhere is left out: the narrower reading. -/
def noDocumentsFromParty : Norm Situation Conduct where
  source := procedureSource "čl. 158 st. 4"
  scope s := s.appliesForExam = true ∧ s.decidedByDecision = true ∧ s.birthRegister = .federationMunicipality ∧
    s.birthDataNeeded = true
  exceptions := [bySpecialLaw]
  deontic := .duty fun _ c => c.certificateFrom = .ministry

/-- Čl. 6 st. 3 of the law on registers: 'Kada organi uprave i drugi organi ili pravna lica rješavaju po zahtjevu građana
ili po službenoj dužnosti o određenim pravima i dužnostima građana, a za rješavanje tih zahtjeva potrebne su činjenice
ili podaci iz matičnih knjiga, dužni su dokaz o tim činjenicama i podacima pribaviti po službenoj dužnosti od organa
uprave općine i grada nadležnog za matične knjige'. -/
def obtainFromRegister : Norm Situation Conduct where
  source :=
    { jurisdiction := .fbih
      rank := .law
      act := "Zakon o matičnim knjigama"
      gazette := "Službene novine Federacije BiH 37/12, 80/14"
      article := "čl. 6 st. 3" }
  scope s := s.appliesForExam = true ∧ s.decidedByDecision = true ∧ s.birthRegister = .federationMunicipality ∧
    s.birthDataNeeded = true
  deontic := .duty fun _ c => c.certificateFrom = .ministry

/-- A candidate born and registered in a municipality of the Federation applies. The ministry needs the data: the record
of the exam and the ministry's register of candidates must hold the date and place of birth (rulebook čl. 14 st. 3,
čl. 21 st. 1). -/
def application : Situation where
  appliesForExam := true
  decidedByDecision := true
  birthRegister := .federationMunicipality
  birthDataNeeded := true
  specialFederalLaw := false

/-- The rulebook has the candidate of `application` get the certificate; čl. 158 st. 4 forbids asking a party for it and
has the ministry obtain the data. A bylaw against a law, and no federal law departs from čl. 158 here. -/
theorem conflict : GenuineConflict encloseCertificate noDocumentsFromParty := by
  refine ⟨application, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    cases he with
    | head => intro h; exact absurd (show application.specialFederalLaw = true from h) (by decide)
    | tail _ h => cases h
  · intro c ⟨h, h'⟩
    have h₁ : c.certificateFrom = .candidate := h
    have h₂ : c.certificateFrom = .ministry := h'
    rw [h₁] at h₂
    cases h₂

/-- The same application against the law the rulebook was issued under. -/
theorem conflict_registers_law : GenuineConflict encloseCertificate obtainFromRegister := by
  refine ⟨application, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h, h'⟩
  have h₁ : c.certificateFrom = .candidate := h
  have h₂ : c.certificateFrom = .ministry := h'
  rw [h₁] at h₂
  cases h₂

/-- Control: for a birth registered outside the Federation nothing collides on the reading used here. -/
theorem no_conflict_outside (s : Situation) (h : s.birthRegister = .outsideFederation) :
    ¬ GenuineConflictAt encloseCertificate noDocumentsFromParty s := by
  intro hg
  have h' := hg.1.2.1.1.2.2.1
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih1979CrossCheck
