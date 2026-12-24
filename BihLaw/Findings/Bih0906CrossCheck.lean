import BihLaw.Defects

/-!
# BIH-0906, cross-check (MH-1167)

A second formalization, written from the articles without opening the first: the contractor's duty to keep the
decision on entry in the court register on site (Zakon o prostornom uređenju i građenju, čl. 127) governs contractors who are natural persons,
for whom no court can issue such a decision.
-/

namespace BihLaw.Findings.Bih0906CrossCheck

/-- The contractor, čl. 94 st. 1: "Građenjem građevine i vršenjem drugih zahvata u prostoru može se baviti pravna i
fizička osoba registrirana za obavljanje te djelatnosti (u daljnjem tekstu: izvođač)." -/
inductive Contractor where
  | legalPerson
  | naturalPerson
  deriving DecidableEq

/-- The registers in which the law of the Federation enters those who carry on a business. -/
inductive Register where
  | court
  | craft
  deriving DecidableEq

/-- What the contractor builds or carries out, as čl. 94 st. 3 sorts it. -/
inductive Work where
  | individualDwelling
  | auxiliary
  | other
  deriving DecidableEq

/-- A building site and its contractor. Areas are in square metres, measured as the article measures them. -/
structure Site where
  contractor : Contractor
  /-- Registered for the building activity (čl. 94 st. 1). -/
  registered : Bool
  /-- A legal person's staffing condition (čl. 94 st. 2) is met. -/
  staffed : Bool
  work : Work
  area : Nat

/-- What the contractor keeps on site: here, whether the decision on entry in the court register is there. -/
structure Documents where
  courtDecision : Bool

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26", article }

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

/-- Who may build what. čl. 94 st. 2: legal persons with the qualified staff it names. čl. 94 st. 3: "Građenjem
građevina mogu se baviti fizičke osobe registrirane za obavljanje te djelatnosti i to za individualne stambene i
stambeno - poslovne objekte korisne površine do 300m2 ili pomoćne objekte korisne površine do 150m2." -/
def MayBuild (s : Site) : Prop :=
  match s.contractor with
  | .legalPerson => s.staffed = true
  | .naturalPerson => (s.work = .individualDwelling ∧ s.area ≤ 300) ∨ (s.work = .auxiliary ∧ s.area ≤ 150)

/-- čl. 127, first indent: "Izvođač na gradilištu mora imati sljedeću dokumentaciju: - rješenje o upisu u sudski registar".
The scope: a contractor registered for the activity, doing work the act lets that contractor do.
The article has no exception. Complying means having the decision on site, which is possible only if it exists. -/
def courtDecisionOnSite : Norm Site Documents :=
  { source := cantonal "čl. 127",
    scope := fun s => s.registered = true ∧ MayBuild s,
    deontic := .duty fun s c => c.courtDecision = true ∧ CourtDecisionExists s }

/-- In every site the duty governs whose contractor is a natural person, no conduct complies. -/
theorem impossible_for_natural_person {s : Site} (ha : courtDecisionOnSite.applies s)
    (hn : s.contractor = .naturalPerson) : ImpossibleDutyAt courtDecisionOnSite s := by
  refine ⟨ha, fun c hc => ?_⟩
  have h := hc.2.2
  rw [hn] at h
  exact absurd h (by decide)

/-- Witness: a craftsman registered in the Obrtni registar for building works builds an individual dwelling of 200 m2
useful area in Gradačac for a client. The duty governs the site
(čl. 127; čl. 172 st. 2 fines the 'izvođač fizička osoba' for lacking it), and the document it asks for cannot exist. -/
theorem defect : ImpossibleDuty courtDecisionOnSite :=
  ⟨⟨.naturalPerson, true, false, .individualDwelling, 200⟩, impossible_for_natural_person
    (Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [MayBuild]⟩) rfl⟩

/-- Control: a legal person entered in the court register can comply, so the compliance condition is not false by
itself; the defect lies in extending the duty to natural persons. -/
theorem legal_person_can_comply {s : Site} (ha : courtDecisionOnSite.applies s)
    (hl : s.contractor = .legalPerson) :
    ∃ c : Documents, c.courtDecision = true ∧ CourtDecisionExists s :=
  ⟨⟨true⟩, rfl, ha.1.1, by rw [hl]; rfl⟩

end BihLaw.Findings.Bih0906CrossCheck
