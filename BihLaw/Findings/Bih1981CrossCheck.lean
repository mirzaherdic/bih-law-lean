import BihLaw.Defeasible

/-!
# BIH-1981, cross-check (MH-1763)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

The Federal Minister of the Interior refuses a candidate admission to the registrars' exam. The minister's rulebook
gives an appeal to the Civil Service Appeals Board; the law on administrative procedure lets an appeal be lodged
against a decision of a body with none above it only when a law provides it and names the body.
-/

namespace BihLaw.Findings.Bih1981CrossCheck

/-- What the candidate is when the decision is taken. -/
inductive Status where
  /-- employed in no civil service body: the exam may be taken before employment (rulebook čl. 2 st. 3) -/
  | outsider
  | civilServant
  /-- 'namještenik' -/
  | employee
  deriving DecidableEq

/-- The body a decision comes from. -/
inductive Issuer where
  | federalMinister
  | other
  deriving DecidableEq

/-- A first-instance decision in an administrative matter. -/
structure Situation where
  issuer : Issuer
  firstInstance : Bool
  /-- it admits a candidate to the registrars' exam or refuses the application (rulebook čl. 6 st. 4) -/
  onExamAdmission : Bool
  candidate : Status
  /-- some administrative body of second instance stands above the issuer -/
  secondInstanceBody : Bool
  /-- days since the candidate received the decision -/
  daysSinceReceipt : Nat

/-- Whom the candidate appeals to; `none`: no appeal. -/
inductive Appeal where
  | none
  | appealsBoard
  | otherBody
  deriving DecidableEq

def rulebookSource : Source where
  jurisdiction := .fbih
  rank := .bylaw
  act := "Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara"
  gazette := "Službene novine Federacije BiH 83/14, 101/14, 32/17"
  article := "čl. 6 st. 6"

/-- Čl. 6 st. 6: 'Protiv rješenja iz stava 4. ovog člana može se izjaviti žalba Odboru državne službe za žalbe Federacije
Bosne i Hercegovine u roku od 15 dana od dana prijema rješenja.' Any candidate, employed or not. -/
def appealToBoard : Norm Situation Appeal where
  source := rulebookSource
  scope s := s.issuer = .federalMinister ∧ s.firstInstance = true ∧ s.onExamAdmission = true ∧
    s.daysSinceReceipt ≤ 15
  deontic := .permission fun _ c => c = .appealsBoard

/-- Whether a law gives this candidate an appeal against this decision, and to which body. Laws read:

* law on registers čl. 71 st. 1 and 2: decisions of municipal and city bodies, cantonal ministries 'i drugi organi (organ
  starateljstva)', to the Federal Ministry. The ministry's own decision is not among them, and the ministry cannot be
  the second instance over itself.
* law on the civil service čl. 65 st. 7: the Board decides appeals against decisions of the head of a civil service body
  'na zahtjev: a) državnog službenika na kojeg se sporna odluka … odnosi; b) organa državne službe gdje državni
  službenik obavlja svoju dužnost; c) Agencije'.
* law on employees čl. 16 st. 1: 'namještenik', against decisions on his or her rights and duties from employment
  (čl. 15); čl. 26: a candidate not taken into employment.

Civil servants and employees are counted here as having an appeal to the Board, the reading most favourable to the
rulebook; whether admission to the exam is such a decision is left open. An outsider has none. -/
def LawGives (s : Situation) (c : Appeal) : Prop :=
  s.candidate ≠ .outsider ∧ c = .appealsBoard

/-- Čl. 11 st. 2: 'Ako nema organa uprave drugog stupnja, žalba protiv prvostepenog rješenja može se izjaviti samo kad je to
zakonom predviđeno. Tim zakonom odredit će se i organ koji će rješavati po žalbi.'
Čl. 222 st. 1: 'Pravo žalbe protiv prvostepenih rješenja federalnih organa uprave i federalnih ustanova uređuje se
federalnim zakonom iz odgovarajuće upravne oblasti.' St. 4: 'Zakonima iz st. 1. i 2. ovog člana određuje se i organ koji
će rješavati o žalbi.' Čl. 224 st. 7: 'O žalbi protiv prvostepenih rješenja federalnih organa uprave i federalne ustanove
rješava federalni organ određen federalnim zakonom.' -/
def appealOnlyByLaw : Norm Situation Appeal where
  source :=
    { jurisdiction := .fbih
      rank := .law
      act := "Zakon o upravnom postupku"
      gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22"
      article := "čl. 11 st. 2, čl. 222 st. 1 i 4, čl. 224 st. 7" }
  scope s := s.issuer = .federalMinister ∧ s.firstInstance = true ∧ s.secondInstanceBody = false
  deontic := .duty fun s c => c = .none ∨ LawGives s c

/-- A person outside the civil service, who wants to pass the exam before looking for a registrar's post, received the
minister's refusal five days ago. -/
def refusedOutsider : Situation where
  issuer := .federalMinister
  firstInstance := true
  onExamAdmission := true
  candidate := .outsider
  secondInstanceBody := false
  daysSinceReceipt := 5

/-- The rulebook lets `refusedOutsider` appeal to the Board; no law gives that appeal, and the law on administrative
procedure leaves it to a law, not to a minister's rulebook. A bylaw against a law. -/
theorem conflict : GenuineConflict appealToBoard appealOnlyByLaw := by
  refine ⟨refusedOutsider, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, .appealsBoard, rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h
  rcases h with h | h
  · cases h
  · exact h.1 rfl

/-- Control: for a civil servant or an employee nothing collides, if the laws on them cover the decision. -/
theorem no_conflict_in_service (s : Situation) (h : s.candidate ≠ .outsider) :
    ¬ GenuineConflictAt appealToBoard appealOnlyByLaw s := by
  intro ⟨⟨_, _, c, hc, hn⟩, _⟩
  exact hn (Or.inr ⟨h, hc⟩)

end BihLaw.Findings.Bih1981CrossCheck
