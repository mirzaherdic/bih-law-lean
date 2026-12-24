import BihLaw.Defects

/-!
# BIH-0905, cross-check (MH-1167)

A second formalization, written from the articles without opening the first: the contractor's duty to keep the
decision on entry in the court register on site (Zakon o građenju, čl. 62 st. 1 tač. a) governs contractors who are natural persons,
for whom no court can issue such a decision.
-/

namespace BihLaw.Findings.Bih0905CrossCheck

/-- The contractor, čl. 24 st. 1: "… može se baviti pravna ili fizička osoba (obrtnik) registrirana za obavljanje te
djelatnosti (u daljnjem tekstu: izvođač)." -/
inductive Contractor where
  | legalPerson
  | naturalPerson
  deriving DecidableEq

/-- The registers in which the law of the Federation enters those who carry on a business. -/
inductive Register where
  | court
  | craft
  deriving DecidableEq

/-- What the contractor builds or carries out, as čl. 24 st. 3 sorts it. -/
inductive Work where
  | dwelling
  | auxiliary
  | craftSubcontract
  | art44
  | other
  deriving DecidableEq

/-- A building site and its contractor. Areas are in square metres, measured as the article measures them. -/
structure Site where
  contractor : Contractor
  /-- Registered for the building activity (čl. 24 st. 1). -/
  registered : Bool
  /-- A legal person's staffing condition (čl. 24 st. 2) is met. -/
  staffed : Bool
  /-- The contractor is the investor, a natural person, building a dwelling for own needs, with the qualifications
  of čl. 24 st. 4. -/
  ownNeeds : Bool
  /-- The useful area, which čl. 24 st. 4 measures (`area` is the gross developed area of st. 3). -/
  usefulArea : Nat
  work : Work
  area : Nat

/-- What the contractor keeps on site: here, whether the decision on entry in the court register is there. -/
structure Documents where
  courtDecision : Bool

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o građenju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article }

/-- Where the law of the Federation enters a contractor.
* Legal persons: the court register. Zakon o registraciji poslovnih subjekata u Federaciji Bosne i Hercegovine
  (Službene novine Federacije BiH 27/05, 68/05, 43/09, 63/14, 85/21), čl. 3 tač. 9: "Subjekt upisa - poslovni subjekt, odnosno pravno lice čiji
  je upis obavezan po ovom zakonu. … Subjekti upisa, u smislu ovog zakona, su i subjekti čiji je upis određen
  posebnim zakonom Federacije."; čl. 5 st. 2 lists companies, public enterprises, institutions, cooperatives "i drugi
  subjekti određeni posebnim zakonom"; čl. 6 st. 2 extends it by cantonal law to "pravnih lica" only.
* Natural persons: the Obrtni registar. No special law sends them to the court: Zakon o obrtu i srodnim
  djelatnostima u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 75/21), čl. 2 tač. a: a craft is
  "samostalno i trajno obavljanje dopuštenih i registrovanih privrednih djelatnosti … od strane fizičkih lica";
  tač. c: the Obrtni registar holds "podatke o obrtnicima i licima koja obavljaju srodnu djelatnost …, čiji upis je
  obavezan u skladu sa ovim zakonom"; čl. 38 st. 3 enters related activities there too. -/
def registerOf : Contractor → Register
  | .legalPerson => .court
  | .naturalPerson => .craft

/-- A decision on entry in the court register exists only for a contractor entered in that register: the
registration court issues the "rješenje o upisu subjekta upisa u registar" (Zakon o registraciji, čl. 49a st. 4,
čl. 59 st. 4). For a craftsman the decision is the municipal or city organ's "rješenje kojim se odobrava obavljanje
obrta", issued "kroz Obrtni registar" (Zakon o obrtu, čl. 2 tač. h, čl. 12 st. 1 and 3), which is not a court's. -/
def CourtDecisionExists (s : Site) : Prop :=
  s.registered = true ∧ registerOf s.contractor = .court

/-- Who may build what. čl. 24 st. 2: legal persons with the qualified staff it names. čl. 24 st. 3: "… mogu se baviti
fizičke osobe (obrtnik) registrirane za obavljanje te djelatnosti, i to za građenje stambenih i stambeno-poslovnih
objekata bruto razvijene površine do 300 m2, pomoćnih objekata bruto razvijene površine do 150 m2, za izvođenje
zanatskih radova kao podizvođačkih radova izvođača reguliranih ugovorom i za izvođenje zahvata u prostoru u skladu sa
odredbama u članku 44. ovog Zakona." -/
def MayBuild (s : Site) : Prop :=
  match s.contractor with
  | .legalPerson => s.staffed = true
  | .naturalPerson => (s.work = .dwelling ∧ s.area ≤ 300) ∨ (s.work = .auxiliary ∧ s.area ≤ 150) ∨
      s.work = .craftSubcontract ∨ s.work = .art44

/-- čl. 62 st. 2: "Izuzetno od stavka (1) ovog članka, izvođač iz članka 24. stavak (4) ovog Zakona, na gradilištu mora imati
sljedeću dokumentaciju", without the court decision; čl. 24 st. 4: "kada je investitor fizička osoba koja gradi za svoje
potrebe stambeni objekt do 150 m2 korisne površine, može graditi sam". -/
def selfBuilder : Exception Site :=
  { source := cantonal "čl. 62 st. 2", holds := fun s => s.contractor = .naturalPerson ∧ s.ownNeeds = true ∧ s.work = .dwelling ∧ s.usefulArea ≤ 150 }

/-- čl. 62 st. 4: the documentation for the objects of čl. 44 "primjenjuje se na odgovarajući način". Whether the court
decision is still asked for there is open, so these works are left out of the duty (the cautious reading). -/
def art44Works : Exception Site :=
  { source := cantonal "čl. 62 st. 4", holds := fun s => s.work = .art44 }

/-- čl. 62 st. 1: "Izvođač na gradilištu mora imati: a) rješenje o upisu u sudski registar sa popisom djelatnosti za koje je
izvođač registriran".
The scope: a contractor registered for the activity, doing work the act lets that contractor do.
The exceptions of st. 2 and 4 are kept apart. Complying means having the decision on site, which is possible only if it exists. -/
def courtDecisionOnSite : Norm Site Documents :=
  { source := cantonal "čl. 62 st. 1 tač. a",
    scope := fun s => s.registered = true ∧ MayBuild s,
    exceptions := [selfBuilder, art44Works],
    deontic := .duty fun s c => c.courtDecision = true ∧ CourtDecisionExists s }

/-- In every site the duty governs whose contractor is a natural person, no conduct complies. -/
theorem impossible_for_natural_person {s : Site} (ha : courtDecisionOnSite.applies s)
    (hn : s.contractor = .naturalPerson) : ImpossibleDutyAt courtDecisionOnSite s := by
  refine ⟨ha, fun c hc => ?_⟩
  have h := hc.2.2
  rw [hn] at h
  exact absurd h (by decide)

/-- Witness: a craftsman registered in the Obrtni registar for building works builds a dwelling house of 250 m2 in Široki
Brijeg for a client. The duty governs the site
(čl. 62 st. 1 tač. a; čl. 92 st. 4 with st. 1 tač. n fines the natural person as contractor for lacking it), and the document it asks for cannot exist. -/
theorem defect : ImpossibleDuty courtDecisionOnSite :=
  ⟨⟨.naturalPerson, true, false, false, 200, .dwelling, 250⟩, impossible_for_natural_person
    (⟨⟨rfl, by simp [MayBuild]⟩, by simp [courtDecisionOnSite, selfBuilder, art44Works]⟩) rfl⟩

/-- Control: a legal person entered in the court register can comply, so the compliance condition is not false by
itself; the defect lies in extending the duty to natural persons. -/
theorem legal_person_can_comply {s : Site} (ha : courtDecisionOnSite.applies s)
    (hl : s.contractor = .legalPerson) :
    ∃ c : Documents, c.courtDecision = true ∧ CourtDecisionExists s :=
  ⟨⟨true⟩, rfl, ha.1.1, by rw [hl]; rfl⟩

end BihLaw.Findings.Bih0905CrossCheck
