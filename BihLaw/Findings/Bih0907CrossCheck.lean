import BihLaw.Defects

/-!
# BIH-0907, cross-check (MH-1167)

A second formalization, written from the articles without opening the first: the contractor's duty to keep the
decision on entry in the court register on site (Zakon o gradnji, čl. 48 tač. a) governs contractors who are natural persons,
for whom no court can issue such a decision.
-/

namespace BihLaw.Findings.Bih0907CrossCheck

/-- The contractor, čl. 19 st. 1: "Gradnjom odnosno izvođenjem radova na građevini, prema ovome Zakonu, može se baviti
pravna ili fizička osoba registrirana za obavljanje te djelatnosti (u daljnjem tekstu: izvođač)." -/
inductive Contractor where
  | legalPerson
  | naturalPerson
  deriving DecidableEq

/-- The registers in which the law of the Federation enters those who carry on a business. -/
inductive Register where
  | court
  | craft
  deriving DecidableEq

/-- A building site and its contractor. -/
structure Site where
  contractor : Contractor
  /-- Registered for the building activity (čl. 19 st. 1). -/
  registered : Bool
  /-- Holds the licence for this kind of work where the ministry's rules ask for one (čl. 19 st. 8), or none is asked. -/
  licensed : Bool

/-- What the contractor keeps on site: here, whether the decision on entry in the court register is there. -/
structure Documents where
  courtDecision : Bool

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o gradnji",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25", article }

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

/-- What more the act asks of a contractor. čl. 19 sets no limit by kind of person, building or area; st. 8 leaves to the
ministry's rules the conditions each contractor must meet "da bi dobili odgovarajuću licencu". -/
def MayBuild (s : Site) : Prop := s.licensed = true

/-- čl. 48: "Izvođač na gradilištu mora imati: a) rješenje o upisu u sudski registar".
The scope: a contractor registered for the activity, doing work the act lets that contractor do.
The article has no exception. Complying means having the decision on site, which is possible only if it exists. -/
def courtDecisionOnSite : Norm Site Documents :=
  { source := cantonal "čl. 48 tač. a",
    scope := fun s => s.registered = true ∧ MayBuild s,
    deontic := .duty fun s c => c.courtDecision = true ∧ CourtDecisionExists s }

/-- In every site the duty governs whose contractor is a natural person, no conduct complies. -/
theorem impossible_for_natural_person {s : Site} (ha : courtDecisionOnSite.applies s)
    (hn : s.contractor = .naturalPerson) : ImpossibleDutyAt courtDecisionOnSite s := by
  refine ⟨ha, fun c hc => ?_⟩
  have h := hc.2.2
  rw [hn] at h
  exact absurd h (by decide)

/-- Witness: a craftsman registered in the Obrtni registar for building works builds a dwelling house in Čapljina for a
client. The duty governs the site
(čl. 48 tač. a; čl. 19 st. 1 names the natural person as contractor; čl. 86 st. 4 fines natural persons only for
st. 1 al. b, c and i, not for missing documentation, al. l, which leaves the duty of čl. 48 without a fine, not without
an addressee), and the document it asks for cannot exist. -/
theorem defect : ImpossibleDuty courtDecisionOnSite :=
  ⟨⟨.naturalPerson, true, true⟩, impossible_for_natural_person
    (Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [MayBuild]⟩) rfl⟩

/-- Control: a legal person entered in the court register can comply, so the compliance condition is not false by
itself; the defect lies in extending the duty to natural persons. -/
theorem legal_person_can_comply {s : Site} (ha : courtDecisionOnSite.applies s)
    (hl : s.contractor = .legalPerson) :
    ∃ c : Documents, c.courtDecision = true ∧ CourtDecisionExists s :=
  ⟨⟨true⟩, rfl, ha.1.1, by rw [hl]; rfl⟩

end BihLaw.Findings.Bih0907CrossCheck
