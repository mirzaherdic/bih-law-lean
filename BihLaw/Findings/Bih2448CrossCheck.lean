import BihLaw.Defeasible

/-!
# BIH-2448, cross-check (MH-2274)

Second formalization, written without reading `BihLaw.Findings.Bih2448` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2274 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 10 st. 1: the employee "za čijim radom je prestala potreba, zbog smanjenja obima posla ili ukidanja organa"; st. 2: "Listu
  prekobrojnih utvrđuje ministar … i policijski komesar u Upravi policije … svako iz svoje nadležnosti, uz saglasnost sindikata, prije
  donošenja rješenja o prekobrojnosti, polazeći od stručne spreme, ocjene rada, …"
* Law čl. 75 st. 1: surplus through a) reorganisation, b) less work, c) a security obstacle; st. 2: "Listu prekobrojnosti utvrđuje policijski
  komesar uz prethodno pribavljeno mišljenje Sindikata, prije donošenja rješenja o stavljanu policijskog službenika na raspolaganje,
  polazeći od stručne spreme, ocjene rada, …"

**Reading.** The law gives the decision to the commissioner and asks only for an opinion, which does not bind. Where it wants agreement it
says so ('uz saglasnost policijskog službenika', čl. 70 st. 1 tač. b; 'uz saglasnost Vlade Kantona', čl. 110 st. 5). So the opinion is
enough, and the agreement forbids what the law allows. The ground both texts share is less work.

**Conduct.** Whether the commissioner sets the list (with the criteria both texts name alike).

**Priority.**
* Law čl. 108: "Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori … primjenjuju se na policijskog službenika
  ukoliko nije drugačije određeno ovim Zakonom." The law does not give way to the agreement; where it speaks, it is the norm to apply.
  The agreement is made for these very officers, so the clause does not make its rule lawful (`docs/method/conflicts--pay-and-collective-agreements.md`).
* Agreement čl. 3 st. 2 speaks of an employee's right; the union's consent is a right of the union, and the clause stands in the lower act.

-/

namespace BihLaw.Findings.Bih2448CrossCheck

open BihLaw

/-- The collective agreement of the ministry and the police of Bosansko-podrinjski kanton Goražde. It is to be 'u skladu sa zakonom i
drugim propisima' (FBiH Zakon o radu čl. 141 st. 1), so it stands below a law: rank `bylaw`, the lowest the schema has. In force from
4. 2. 2026, applied from 1. 2. 2026 to 31. 12. 2026 and at most 90 days longer (čl. 71, 73). -/
def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26"
    article := article }

/-- The police officers' law of the canton. -/
def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21"
    article := article }

/-- Why there is a surplus: the grounds of law čl. 75 st. 1 and agreement čl. 10 st. 1. -/
inductive Ground where
  | reorganisation
  | lessWork
  | securityObstacle
  | bodyAbolished
  deriving DecidableEq, Repr

structure Situation where
  /-- the surplus is of police officers in the Uprava policije of the canton -/
  officers : Bool
  /-- the list is made while the agreement is applied (čl. 71, 73) -/
  agreementApplied : Bool
  ground : Ground
  /-- the union's opinion was obtained beforehand -/
  opinionObtained : Bool
  /-- the unions consent to the list -/
  consent : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | setList
  | noList
  deriving DecidableEq, Repr

/-- Law čl. 75 st. 2: after the opinion the commissioner may set the list, whatever the opinion says. -/
def law : Norm Situation Conduct where
  source := lawSource "čl. 75 st. 2"
  scope s := s.officers = true ∧ s.ground ≠ .bodyAbolished ∧ s.opinionObtained = true
  deontic := .permission fun _ c => c = .setList

/-- Agreement čl. 10 st. 2 (with st. 1): no list without the unions' consent. -/
def agreement : Norm Situation Conduct where
  source := kuSource "čl. 10 st. 2"
  scope s := s.officers = true ∧ s.agreementApplied = true ∧ (s.ground = .lessWork ∨ s.ground = .bodyAbolished)
  deontic := .duty fun s c => c = .setList → s.consent = true

/-- Less work in the police, the union's opinion obtained and against the list, consent refused. The law lets the commissioner set the
list, the agreement forbids it. -/
theorem conflict : GenuineConflict law agreement := by
  refine ⟨⟨true, true, .lessWork, true, false⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩, .setList, rfl, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  intro h
  exact absurd (show false = true from h rfl) (by decide)

/-- The law's 'utvrđuje' read as a task the commissioner has to carry out: the two are then duties that collide. -/
def lawAsDuty : Norm Situation Conduct := { law with deontic := .duty fun _ c => c = .setList }

theorem conflict_as_duty : GenuineConflict lawAsDuty agreement := by
  refine ⟨⟨true, true, .lessWork, true, false⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  intro c h
  exact absurd (h.2 h.1) (by decide)

/-- Control: the law read as a mere requirement (no list without the opinion), to which the agreement adds another. Setting no list
honours both. -/
def lawAsRequirement : Norm Situation Conduct :=
  { law with
    scope := fun s => s.officers = true ∧ s.ground ≠ .bodyAbolished
    deontic := .duty fun s c => c = .setList → s.opinionObtained = true }

theorem no_conflict_if_requirement : ¬ GenuineConflict lawAsRequirement agreement := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h .noList ⟨fun e => absurd e (by decide), fun e => absurd e (by decide)⟩

end BihLaw.Findings.Bih2448CrossCheck
