import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0277, cross-check (MH-634)

Second formalization, written without reading `BihLaw.Findings.Bih0277` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/canton-unsko-sanski/zakon-o-visokom-obrazovanju-na-podrucju-unsko-sanskog-kantona/` (Službeni glasnik
Unsko-sanskog kantona 26/24, no amending law) and
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07 with 59/09
applied by hand; 59/09 changed only čl. 6 and čl. 61).

**The cantonal law.** Zakon o visokom obrazovanju na području USK (26/24), čl. 91 st. 1 tač. e: "za vanrednog
profesora može biti biran kandidat koji:
- ima proveden najmanje jedan izborni period u zvanju docenta,
- ima najmanje pet naučnih radova iz oblasti za koju se bira, objavljenih u naučnim časopisima i zbornicima sa
  recenzijom nakon izbora u zvanje docenta,
- ima objavljenu knjigu (naučnu knjigu ili univerzitetski udžbenik) ili patent, odnosno originalni metod u
  odgovarajućoj naučnoj oblasti, priznat kao zaštićena intelektualna svojina, nakon izbora u zvanje docenta,
- ima učešće u najmanje jednom domaćem ili međunarodnom projektu nakon sticanja zvanja docenta,
- ima mentorstvo kandidata za stepen drugog ciklusa;"

čl. 91 st. 2–3 replace the mentorship by further papers where it could not be met for objective reasons (not used:
the witness has the mentorship). čl. 95 st. 1: a senate rulebook with the minister's consent sets "bliži uslovi".
čl. 139 st. 2: an election begun under the earlier regulations ends under them (`Exception`).

**The state law.** Okvirni zakon o visokom obrazovanju u BiH (59/07, 59/09), čl. 28: "Minimalni uslovi za izbor
akademskog osoblja u naučnonastavna zvanja na visokoškolskoj ustanovi su: … vanredni profesor: proveden najmanje
jedan izborni period u zvanju docenta, te najmanje pet naučnih radova objavljenih u priznatim publikacijama,
objavljena knjiga i originalni stručni uspjeh kao što je projekat, patent ili originalni metod, sve nakon izbora u
zvanje docenta, mentorstvo kandidata za stepen drugog ciklusa;" čl. 63 st. 1: the cantonal laws are to be
harmonised with it.

**Readings.**

* "može biti biran kandidat koji …" (USK) is a permission: a candidate meeting the list may lawfully be elected.
  "Minimalni uslovi" (state) is a duty: no candidate below them is elected.
* USK "knjigu … ili patent, odnosno originalni metod" is a disjunction: a book, or a patent or original method
  recognised as protected intellectual property. State "objavljena knjiga i originalni stručni uspjeh" requires
  both a book and an original achievement (a project, patent or original method being examples).
* "naučnih radova … objavljenih u naučnim časopisima i zbornicima sa recenzijom" (USK) and "objavljenih u priznatim
  publikacijama" (state) are kept as two counts; the witness meets both.
* A stricter senate rulebook (čl. 95 st. 1) could require a book, but it would be a bylaw; the cantonal law itself
  allows the election, so the collision is between the laws.

**The collision.** The election of an associate professor at a university in the canton, begun under the 2024
law: the candidate has served one election period as docent and, since being elected docent, has five papers in
peer-reviewed journals (recognised publications), a patent recognised as protected intellectual property, a
project and the mentorship of a second-cycle candidate, but no published book. USK čl. 91 st. 1 tač. e allows the
election; state čl. 28 requires a published book (`conflict`).

**Priority.** Cantonal against state law; neither yields: genuine (`unsettled_of_order_ne`).

**Controls.** With a published book the candidate meets both (`no_collision_with_book`); an election begun under
the earlier law is excepted from the cantonal norm (`no_collision_old_procedure`).
-/

namespace BihLaw.Findings.Bih0277CrossCheck

open BihLaw

/-- An election to the title of associate professor (vanredni profesor) at a university in the canton, and the
candidate's record since being elected docent. -/
structure Situation where
  /-- election periods served as docent -/
  docentPeriods : Nat
  /-- scientific papers in the field, in peer-reviewed journals and proceedings (USK) -/
  papersPeerReviewed : Nat
  /-- scientific papers in recognised publications (state) -/
  papersRecognised : Nat
  /-- published books (scientific book or university textbook) -/
  books : Nat
  /-- a patent or original method recognised as protected intellectual property -/
  patentOrMethod : Bool
  /-- domestic or international projects participated in -/
  projects : Nat
  /-- mentorship of a second-cycle candidate -/
  mentorshipSecondCycle : Bool
  /-- the election began under the regulations in force before the 2024 law (USK čl. 139 st. 2) -/
  begunUnderEarlierLaw : Bool
  deriving Repr, DecidableEq

/-- Whether the candidate is elected. -/
structure Conduct where
  elect : Bool
  deriving Repr, DecidableEq

def uskSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

/-- The USK minimum conditions (čl. 91 st. 1 tač. e). -/
def uskConditions (s : Situation) : Prop :=
  1 ≤ s.docentPeriods ∧ 5 ≤ s.papersPeerReviewed ∧ (1 ≤ s.books ∨ s.patentOrMethod = true) ∧
    1 ≤ s.projects ∧ s.mentorshipSecondCycle = true

instance (s : Situation) : Decidable (uskConditions s) := by unfold uskConditions; infer_instance

/-- The state minimum conditions (čl. 28): a book **and** an original achievement such as a project, patent or
original method. -/
def stateConditions (s : Situation) : Prop :=
  1 ≤ s.docentPeriods ∧ 5 ≤ s.papersRecognised ∧ 1 ≤ s.books ∧
    (1 ≤ s.projects ∨ s.patentOrMethod = true) ∧ s.mentorshipSecondCycle = true

instance (s : Situation) : Decidable (stateConditions s) := by unfold stateConditions; infer_instance

/-- USK čl. 91 st. 1 tač. e: "za vanrednog profesora može biti biran kandidat koji: … ima objavljenu knjigu
(naučnu knjigu ili univerzitetski udžbenik) ili patent, odnosno originalni metod …, priznat kao zaštićena
intelektualna svojina, nakon izbora u zvanje docenta, …". Conditions: all five indents. Allows the election.
Exception (čl. 139 st. 2): an election begun under the earlier regulations. -/
def uskPermission : Norm Situation Conduct :=
  { source := uskSrc "čl. 91 st. 1 tač. e",
    scope := uskConditions,
    exceptions := [{ source := uskSrc "čl. 139 st. 2", holds := fun s => s.begunUnderEarlierLaw = true }],
    deontic := .permission fun _ c => c.elect = true }

/-- State čl. 28: "vanredni profesor: … objavljena knjiga i originalni stručni uspjeh kao što je projekat, patent
ili originalni metod, sve nakon izbora u zvanje docenta, …". Condition: an election to associate professor at a
university. Duty: a candidate is elected only if the minimum conditions are met. -/
def stateMinimum : Norm Situation Conduct :=
  { source := stateSrc "čl. 28",
    scope := fun _ => True,
    deontic := .duty fun s c => c.elect = true → stateConditions s }

/-- The witness: one period as docent, five papers (peer-reviewed, in recognised publications), a protected
patent, one project, a second-cycle mentorship, no book; the election begun under the 2024 law. -/
def witness : Situation :=
  { docentPeriods := 1, papersPeerReviewed := 5, papersRecognised := 5, books := 0, patentOrMethod := true,
    projects := 1, mentorshipSecondCycle := true, begunUnderEarlierLaw := false }

theorem collide : Collide uskPermission stateMinimum witness := by
  refine ⟨⟨show uskConditions witness by decide, ?_⟩, ⟨trivial, fun e he => by cases he⟩,
    ⟨⟨true⟩, rfl, ?_⟩⟩
  · intro e he
    simp [uskPermission] at he
    subst he
    intro h; cases h
  · intro h
    exact absurd (h rfl).2.2.1 (by decide)

theorem unsettled : ¬ Settled uskPermission stateMinimum ∧ ¬ Settled stateMinimum uskPermission :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- A docent after one election period with five papers, a protected patent, a project and a second-cycle
mentorship, but no published book, standing for associate professor at a university in the canton: USK čl. 91
st. 1 tač. e allows the election (a book or a patent), state čl. 28 forbids it (a book and an original
achievement). Cantonal against state law, no priority clause: genuine. -/
theorem conflict : GenuineConflict uskPermission stateMinimum :=
  ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- With a published book the candidate meets the state minimum too. -/
theorem no_collision_with_book : ¬ Collide uskPermission stateMinimum { witness with books := 1 } := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn fun _ => show stateConditions { witness with books := 1 } by decide

/-- An election begun under the earlier law is excepted from the cantonal norm (čl. 139 st. 2). -/
theorem no_collision_old_procedure :
    ¬ Collide uskPermission stateMinimum { witness with begunUnderEarlierLaw := true } := by
  intro ⟨ha, _, _⟩
  exact ha.2 _ (List.Mem.head _) rfl

end BihLaw.Findings.Bih0277CrossCheck
