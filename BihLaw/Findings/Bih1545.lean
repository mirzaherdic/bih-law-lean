import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1545: one-off supplement for exceptional results: the commissioner, up to five times a year (KU čl. 31 st. 1–2) vs the minister on the commissioner's proposal, twice a year (KS 25/06 čl. 88 st. 1–2)

Formalized in MH-1070.

Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (Službene novine Kantona Sarajevo 13/26; "KU"), čl. 31:
* st. 1: 'Na osnovu izvanrednih i objektivno ocijenjenih radnih rezultata policijskog službenika, policijski komesar istom može dodijeliti
  jednokratni dodatak na platu u iznosu do 30% od osnovne plate.'
* st. 2: 'Dodatak iz stava (1) ovog člana može se isplatiti istom policijskom službeniku najviše pet puta godišnje, s tim da se isti ne može
  isplaćivati kolektivno svim policijskim službenicima, osim ukoliko su svi učestvovali …'
* st. 3: 'Dodatak iz stava (1) ovog člana policijskom komesaru može dodijeliti ministar.'

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 25/06, 4/08; "25/06"), čl. 88:
* st. 1: 'Na osnovu izvanrednih i objektivno ocijenjenih radnih rezultata policijskog službenika ministar na prijedlog policijskog komesara može
  odlučiti o jednokratnom dodatku na plaću tom službeniku do 30% od osnovne plaće.'
* st. 2: 'Dodatak za izvanredne radne rezultate može se isplatiti istom policijskom službeniku dva puta godišnje.'

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26; "38/18"): čl. 133 st. 2 keeps
čl. 84–96 of 25/06 applied; by čl. 93 collective agreements apply 'ukoliko nije drugačije određeno ovim zakonom'.

**The two clauses.** 38/18 čl. 93 is decided as in BIH-1543: it does not settle the pair; read as an exception it would remove it
(`not_genuine_if_excluded`). KU čl. 3 st. 3 (the most favourable right) speaks of a right from employment and not of who decides, so it is not encoded
for čl. 31 st. 1; for the number of payments it is, with no effect across ranks.

**Two differences, two theorems.**
* Who decides (`conflict`, the finding's theorem). The law gives the decision to the minister and the commissioner only the proposal. That excludes
  a grant by the commissioner alone: a body has the powers a regulation gives it, and the required proposal would be pointless otherwise.
* How often (`conflict_number`). 'dva puta godišnje' has no 'najviše', but is read as a limit: as a mere example the paragraph would say nothing.
  The finding's theorem does not rest on this reading; its witness is a first payment.

Modelling choices.
* Situation: a police officer of the canton between 1. 1. 2026 and 31. 12. 2027 (KU čl. 81), and whether that officer is the commissioner (KU čl. 31 st. 3).
* 'izvanredni i objektivno ocijenjeni radni rezultati' stands in both articles in the same words, and only the deciding body can say whether
  results are such: one open term, in both scopes.
* The ban on collective payment to all officers (KU čl. 31 st. 2) does not touch a grant to one officer, which is the conduct modelled.
-/

namespace BihLaw.Findings.Bih1545

open BihLaw BihLaw.Patterns

/-- A police officer of Kanton Sarajevo in the period of KU čl. 81. -/
structure Officer where
  /-- the police commissioner, whose supplement KU čl. 31 st. 3 leaves to the minister -/
  isCommissioner : Bool
  deriving Repr

inductive Body where
  | commissioner
  | minister
  deriving DecidableEq, Repr

/-- The decision granting one officer a one-off supplement for exceptional results. -/
structure Grant where
  decidedBy : Body
  /-- made 'na prijedlog policijskog komesara' -/
  onCommissionersProposal : Bool
  /-- share of the basic salary -/
  amount : Qty .basisPoint

def lawAct : String := "Zakon o policijskim službenicima Kantona Sarajevo (25/06)"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 13/26", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := lawAct,
    gazette := "Službene novine Kantona Sarajevo 25/06, 4/08", article }

/-- The ground of the supplement, in the same words in KU čl. 31 st. 1 and 25/06 čl. 88 st. 1. -/
def exceptionalResults : OpenTerm Officer :=
  { term := "izvanrednih i objektivno ocijenjenih radnih rezultata"
    source := lawSource "čl. 88 st. 1"
    decidedBy := "the body that decides on the supplement, under court review"
    why := "neither act says which results are exceptional or how they are assessed" }

/-- KU čl. 31 st. 1 (quoted above): the commissioner may grant up to 30 %.

Conditions: the ground (open term); the officer is not the commissioner (st. 3). -/
def agreementGrant : Norm Officer Grant :=
  { source := agreementSource "čl. 31 st. 1"
    enacted := 20260325
    scope := fun o => exceptionalResults.Holds o ∧ o.isCommissioner = false
    deontic := .permission fun _ g => g.decidedBy = .commissioner ∧ g.amount ≤ pct 30 }

/-- 25/06 čl. 88 st. 1, kept applied by 38/18 čl. 133 st. 2 (quoted above): a grant is the minister's, on the commissioner's proposal, up to 30 %.

Condition: the ground (open term). -/
def lawGrant : Norm Officer Grant :=
  { source := lawSource "čl. 88 st. 1"
    enacted := 20180921
    scope := fun o => exceptionalResults.Holds o
    deontic := .duty fun _ g => g.decidedBy = .minister ∧ g.onCommissionersProposal = true ∧ g.amount ≤ pct 30 }

def witness : Officer := { isCommissioner := false }

/-- An officer with exceptional results, **if** the results are determined to be such: the agreement lets the commissioner grant the supplement alone,
the law leaves it to the minister. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict (h : Determined [exceptionalResults] witness) : GenuineConflict agreementGrant lawGrant := by
  have ht := h exceptionalResults (List.mem_singleton.2 rfl)
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨ht, rfl⟩, Norm.applies_of_no_exceptions rfl ht,
    ⟨.commissioner, false, pct 30⟩, ⟨rfl, Nat.le_refl _⟩, ?_⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro hc
  exact absurd hc.1 (by decide)

/-- KU čl. 31 st. 2 (quoted above): it may be paid to one officer up to five times a year. Conditions as for st. 1. -/
def agreementNumber : Norm Officer (Qty .count) :=
  { source := agreementSource "čl. 31 st. 2"
    enacted := 20260325
    scope := fun o => exceptionalResults.Holds o ∧ o.isCommissioner = false
    overrides := fun src => src.act = lawAct
    deontic := mayUpTo fun _ => ⟨5⟩ }

/-- 25/06 čl. 88 st. 2 (quoted above), read as a limit: at most twice a year. Condition as for st. 1. -/
def lawNumber : Norm Officer (Qty .count) :=
  { source := lawSource "čl. 88 st. 2"
    enacted := 20180921
    scope := fun o => exceptionalResults.Holds o
    deontic := atMost fun _ => ⟨2⟩ }

/-- The number of payments, with 'dva puta godišnje' read as a limit: a third payment in the year is allowed by the agreement and not by the law. -/
theorem conflict_number (h : Determined [exceptionalResults] witness) : GenuineConflict agreementNumber lawNumber := by
  have ht := h exceptionalResults (List.mem_singleton.2 rfl)
  exact ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨ht, rfl⟩, Norm.applies_of_no_exceptions rfl ht,
    clash_mayUpTo_atMost (by decide)⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for the commissioner's own supplement the agreement's st. 1 does not apply, and nothing collides. -/
theorem no_collision_commissioner (o : Officer) (h : o.isCommissioner = true) : ¬ Collide agreementGrant lawGrant o := by
  intro hc
  have h' : o.isCommissioner = false := hc.1.1.2
  rw [h] at h'
  exact absurd h' (by decide)

/-- Control, the other reading of 38/18 čl. 93: it takes what the police law regulates out of the agreement. -/
def agreementExcluded : Norm Officer Grant :=
  { agreementGrant with exceptions := [
      { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o policijskim službenicima Kantona Sarajevo",
                    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article := "čl. 93" }
        holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded lawGrant :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih1545
