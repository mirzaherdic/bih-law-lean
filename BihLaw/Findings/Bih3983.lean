import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3983: employment contract of academic staff for a fixed term, the period of election (Okvirni zakon o visokom obrazovanju čl. 33 st. 4) vs a contract of indefinite duration where the statute provides for it (Unsko-sanski kanton, Zakon o visokom obrazovanju čl. 110 st. 2)

Formalized in MH-3214, after the certified BIH-0663, BIH-0734 and BIH-0793.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07 with
59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 33:
* st. 2: 'Redovni profesor zaključuje ugovor o radu na neodređeno vrijeme.'
* st. 4: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na period na koji je
  izabran. Nakon isteka tog perioda visokoškolska ustanova dužna je zaključiti novi ugovor o radu sa svakim članom akademskog
  osoblja koji je izabran u isto ili više akademsko zvanje.'

Zakon o visokom obrazovanju na području Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 26/24, in force
26 September 2024; no amending law), čl. 110:
* st. 2: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na neodređeno ili određeno vrijeme u skladu sa
  statutom visokoškolske ustanove, uz obavezu provođenja ponovnog izbora u isto ili izbora u više zvanje po isteku perioda na
  koje su izabrani.'
* st. 3: 'U slučaju da lica iz stava (2) ovog člana koja su zaključila ugovor o radu na određeno vrijeme, ne budu izabrana u isto
  ili više zvanje, prestaje im radni odnos.'

Modelling choices.
* Situation: a member of the academic staff concluding a contract with an institution in the canton: the period of election,
  permanent election, and whether the institution's statute provides for contracts of indefinite duration. The statutes are not
  in the corpus: the conflict exists under a statute that uses the permission.
* Conduct: the contract: its term (`none`: indefinite), whether it ends if the person is not elected again, and whether a new
  election is to be held when the period ends.
* How 'na određeno vrijeme, i to na period na koji je izabran' is read (`FormReading`):
  - `.legalForm`, the reading of the certified mirrors: the contract is a fixed-term one. The article opposes it to 'na neodređeno
    vrijeme' (st. 2) and has a new contract follow each election.
  - `.endsWithoutElection`: enough that employment ends without a new election. Here, unlike in BIH-0663, the two still collide:
    st. 2 asks only that the election be held, and st. 3 ends the employment of those with a fixed-term contract alone, so the
    permission covers an indefinite contract that goes on. That last step is read from the silence of st. 3.
  - `.electionHeld`: enough that the election is held. Then nothing collides (`no_collision_electionHeld`).
* Permanent election (framework čl. 33 st. 2, written for everyone elected permanently, as in BIH-0663) and theological
  institutions (čl. 65) are exceptions of the framework norm.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog
  zakona'). The cantonal law says that it sets its standards 'u skladu sa relevantnim odredbama i principima Okvirnog
  zakona' (čl. 1 st. 2): a statement of aim, no clause by which a norm of it yields. Two legal orders:
  `unsettled_of_order_ne`. Whether the State could bind the cantons in higher education is a constitutional question this
  module does not decide (as in the certified BIH-0326, BIH-0663 and BIH-0836).
-/

namespace BihLaw.Findings.Bih3983

/-- A member of the academic staff concluding a contract with an institution in Unsko-sanski kanton. -/
structure Staff where
  /-- The period of election in months (a docent: 60). -/
  electedMonths : Nat
  /-- Elected permanently ('trajno'). -/
  permanent : Bool
  /-- The institution's statute provides for contracts of indefinite duration for this staff (VIS čl. 110 st. 2). -/
  statuteIndefinite : Bool
  /-- The institution is a theological one (framework čl. 65). -/
  theological : Bool
  deriving Repr

/-- The contract concluded. -/
structure Contract where
  /-- Its term in months; `none`: 'na neodređeno vrijeme'. -/
  term : Option Nat
  /-- It ends if the person is not elected to the same or a higher title. -/
  endsWithoutElection : Bool
  /-- A new election is to be held when the period ends. -/
  electionHeld : Bool
  deriving Repr

/-- How framework čl. 33 st. 4 is read. -/
inductive FormReading where
  | legalForm
  | endsWithoutElection
  | electionHeld
  deriving Repr, DecidableEq

/-- What the framework asks of the contract on each reading. -/
def FormReading.meets : FormReading → Staff → Contract → Prop
  | .legalForm, s, c => c.term = some s.electedMonths
  | .endsWithoutElection, s, c => c.term = some s.electedMonths ∨ c.endsWithoutElection = true
  | .electionHeld, s, c => c.term = some s.electedMonths ∨ c.electionHeld = true

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

/-- The cantonal law on higher education (in force 26 September 2024, čl. 145). -/
def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.'
The cantonal laws have no such clause. -/
def theologicalInstitution : Exception Staff :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 33 st. 2: 'Redovni profesor zaključuje ugovor o radu na neodređeno vrijeme.' -/
def permanentlyElected : Exception Staff :=
  { source := frameworkSource "čl. 33 st. 2", holds := fun s => s.permanent = true }

/-- Framework čl. 33 st. 4: 'zaključuje ugovor o radu … na određeno vrijeme, i to na period na koji je izabran'.

Conditions encoded: academic staff concluding a contract (the situation type). Exceptions: st. 2, čl. 65. Compliant: as the
reading says. -/
def framework (r : FormReading) : Norm Staff Contract :=
  { source := frameworkSource "čl. 33 st. 4"
    scope := fun _ => True
    exceptions := [permanentlyElected, theologicalInstitution]
    deontic := .duty fun s c => r.meets s c }

/-- VIS čl. 110 st. 2: 'na neodređeno ili određeno vrijeme u skladu sa statutom …, uz obavezu provođenja ponovnog izbora'.

Conditions encoded: academic staff; a statute that provides for the indefinite contract. Allowed: a contract of indefinite
duration with the new election to be held. -/
def uskIndefinite : Norm Staff Contract :=
  ({ source := uskSource "čl. 110 st. 2"
     applies := fun s => s.statuteIndefinite = true
     allows := fun _ c => c.term = none ∧ c.electionHeld = true } : Permission Staff Contract).toNorm

/-- Witness: a docent elected in 2026 for five years at an institution whose statute provides for contracts of indefinite
duration. -/
def witness : Staff := { electedMonths := 60, permanent := false, statuteIndefinite := true, theological := false }

theorem framework_applies (r : FormReading) : (framework r).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  rcases List.mem_cons.mp he with h | h
  · subst h; exact Bool.noConfusion
  · cases List.mem_singleton.mp h
    exact Bool.noConfusion

/-- The cantonal law lets the docent and the institution conclude a contract of indefinite duration; the framework requires one
for the five years of the election. Two legal orders, no deferring clause: genuine, with 'na određeno vrijeme' as the form of
the contract. -/
theorem conflict : GenuineConflict uskIndefinite (framework .legalForm) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, framework_applies _,
    ⟨{ term := none, endsWithoutElection := false, electionHeld := true }, ⟨rfl, rfl⟩, by
      intro h
      change (none : Option Nat) = some 60 at h
      cases h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Also if it is enough for the framework that employment ends without a new election: the cantonal permission does not ask
for that. -/
theorem conflict_endsWithoutElection : GenuineConflict uskIndefinite (framework .endsWithoutElection) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, framework_applies _,
    ⟨{ term := none, endsWithoutElection := false, electionHeld := true }, ⟨rfl, rfl⟩, by
      intro h
      change (none : Option Nat) = some 60 ∨ false = true at h
      rcases h with h | h <;> cases h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If it is enough that the new election is held, nothing collides in any situation. -/
theorem no_collision_electionHeld (s : Staff) : ¬ Collide uskIndefinite (framework .electionHeld) s := by
  intro ⟨_, _, c, ⟨_, h⟩, hn⟩
  exact hn (Or.inr h)

/-- Control: for a full professor, elected permanently, the framework itself provides the indefinite contract. -/
theorem no_collision_permanent (r : FormReading) :
    ¬ Collide uskIndefinite (framework r) { witness with permanent := true } := by
  intro ⟨_, ⟨_, h⟩, _⟩
  exact h permanentlyElected (List.mem_cons.mpr (Or.inl rfl)) rfl

/-- Control: under a statute that does not provide for it, čl. 110 st. 2 does not allow the indefinite contract. -/
theorem no_collision_other_statute (r : FormReading) :
    ¬ Collide uskIndefinite (framework r) { witness with statuteIndefinite := false } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih3983
