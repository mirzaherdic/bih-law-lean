import BihLaw.Defeasible
import Logic.Kernel.Law

/-!
# BihLaw.Definitions

The Lean predicates of the defect kind `definition_defect` (`docs/method.md` "Defects other than
conflicts", MH-346, MH-349, MH-363): the definitions of one term in one scope **fail**, either because no
meaning satisfies them all (`DefinitionUnsatisfiable`) or because several do and differ
(`DefinitionIndeterminate`).

Both wrap Lexifina's shape (`Logic.Kernel.Law`, vendored byte-identical, `docs/lexifina.md`): a set of
definitions is a `Logic.Defs Term (Thing → Bool)`, each term's meaning given the meanings of all terms;
`Logic.Paradox` says no assignment of meanings satisfies them, `Logic.Circular` that two do and differ on
a term. This module adds what a BiH finding needs on top:

* **Sources.** A `DefinitionSet` is a list of `Definition`s, each with its `Source`, the words that set
  its scope ("u smislu ovog zakona") and its own words, quoted. A term may have **several** definitions
  in one scope (the act defines it twice): an assignment satisfies the set when every definition holds,
  so two definitions that disagree on a thing admit no meaning. `DefinitionSet.toDefs` turns the list
  into one `Logic.Defs` (`satisfied_iff` proves it means exactly that), so the predicates are Lexifina's.
* **Only defined terms are terms.** Every term of `Term` has a definition in the set (`defined`). A word
  the set uses but does not define (a fact, or a term of another act) is a field of `Thing`, never a
  `Term`: an undefined term could take any meaning and would make every set look indeterminate.
* **Readings.** What the result rests on that the text leaves to a reader (which of two definitions a
  use takes; whether a circle is read inductively, as its least meaning, or as any meaning that
  satisfies it) is stated, as an open term is for a conflict: each such choice is a `Reading` in the
  set's `readings` (the words, verbatim, their source, the reading taken and why), and where the text
  allows more than one, the set is written as a function of the choice and the theorem names the
  choice it rests on (`DefinitionUnsatisfiable (sector .general)` in `BihLaw/DefinitionsDemo.lean`). The
  finding's `defect.reading` says the same in words, and a cross-check must prove the same failure on the
  same reading.

## The inductive reading

A circle through which a term is built up step by step (a body supervised by a public body is public)
is satisfied by many meanings, the smallest of which is the usual reading of such a chain. `Circular`
alone does not show a defect there: `LeastMeaning` names that smallest meaning, and where it exists an
`indeterminate` finding must say, in its reading, why the act does not take it
(`docs/method.md`). Where no least meaning exists (`NoLeastMeaning`, two meanings neither of which is
below the other and nothing below both), the inductive reading cannot pick one either.

## Open terms

Meanings here are `Bool`-valued: a definition that rests on an open term ('opravdani razlozi') cannot
be written in this shape without deciding the term, which is forbidden (`docs/method.md` "Open terms").
Such a definition defect stays a candidate.
-/

namespace BihLaw.Definitions

open Logic

/-- One definition of a term, as the act writes it. -/
structure Definition (Term Thing : Type) where
  /-- The term defined. -/
  term : Term
  /-- Where the definition is written (act, gazette, article, paragraph, point). -/
  source : Source
  /-- The words that set its scope, verbatim ("u smislu ovog zakona"), or "" where the act gives none and
  the definition holds for the whole act. -/
  scope : String
  /-- The definition's words, verbatim. -/
  quote : String
  /-- Whether a thing falls under the term, given the meanings of all terms (`Logic.Defs.meaning`). -/
  meaning : (Term → Thing → Bool) → Thing → Bool

/-- A reading the text leaves open and the formalization takes: the words, where they are, the reading
taken and why. The counterpart of an `OpenTerm` for a definition defect. -/
structure Reading where
  /-- The words read, verbatim ("a nije ugovorni organ u smislu ovog zakona"). -/
  words : String
  source : Source
  /-- The reading taken ("'ugovorni organ' here takes the meaning of čl. 2 st. 1 tač. b"). -/
  taken : String
  /-- Why the text allows it, and what the other reading gives. -/
  why : String

/-- The definitions of one scope that a finding is about: every definition of each term in that scope,
and the readings the formalization takes. -/
structure DefinitionSet (Term Thing : Type) where
  defs : List (Definition Term Thing)
  /-- Every term has a definition in the set: words the set does not define are fields of `Thing`. -/
  defined : ∀ t, ∃ d ∈ defs, d.term = t
  readings : List Reading := []

variable {Term Thing : Type}

/-- An assignment of meanings satisfies the set: every definition holds, given the assignment. -/
def DefinitionSet.Satisfied (D : DefinitionSet Term Thing) (m : Term → Thing → Bool) : Prop :=
  ∀ d ∈ D.defs, m d.term = d.meaning m

/-! ## The set as one `Logic.Defs` -/

/-- The value a list of definitions gives a thing: their common value if all agree; if there are none,
the assignment's own (`defined` rules that out); if they disagree, the opposite of the assignment's, so
that no assignment satisfies them there. -/
def agree : List Bool → Bool → Bool
  | [], v => v
  | b :: rest, v => if rest.all (· == b) then b else !v

theorem eq_agree_iff (bs : List Bool) (v : Bool) : v = agree bs v ↔ ∀ b ∈ bs, b = v := by
  cases bs with
  | nil => simp [agree]
  | cons b rest =>
    by_cases h : rest.all (· == b) = true
    · simp only [agree, h, if_true]
      have hr : ∀ c ∈ rest, c = b := by
        intro c hc
        have := List.all_eq_true.1 h c hc
        simpa using this
      constructor
      · intro hv c hc
        cases List.mem_cons.1 hc with
        | inl e => rw [e, hv]
        | inr e => rw [hr c e, hv]
      · intro hall
        exact (hall b (List.mem_cons_self _ _)).symm
    · simp only [agree, h]
      constructor
      · intro hv
        cases v <;> simp at hv
      · intro hall
        exfalso
        apply h
        apply List.all_eq_true.2
        intro c hc
        have e₁ := hall c (List.mem_cons_of_mem _ hc)
        have e₂ := hall b (List.mem_cons_self _ _)
        simp [e₁, e₂]

/-- The set as Lexifina's `Logic.Defs`: each term's meaning is what all its definitions agree on. -/
def DefinitionSet.toDefs [DecidableEq Term] (D : DefinitionSet Term Thing) : Defs Term (Thing → Bool) where
  meaning t m := fun x =>
    agree ((D.defs.filter (fun d => decide (d.term = t))).map (fun d => d.meaning m x)) (m t x)

/-- `toDefs` means exactly the set: an assignment satisfies it as `Logic.Defs` iff every definition holds. -/
theorem satisfied_iff [DecidableEq Term] (D : DefinitionSet Term Thing) (m : Term → Thing → Bool) :
    D.toDefs.Satisfied m ↔ D.Satisfied m := by
  constructor
  · intro h d hd
    funext x
    have hx : m d.term x = D.toDefs.meaning d.term m x := congrFun (h d.term) x
    have := (eq_agree_iff _ _).1 hx (d.meaning m x)
      (List.mem_map.2 ⟨d, List.mem_filter.2 ⟨hd, decide_eq_true rfl⟩, rfl⟩)
    exact this.symm
  · intro h t
    funext x
    apply (eq_agree_iff _ _).2
    intro b hb
    obtain ⟨d, hd, rfl⟩ := List.mem_map.1 hb
    obtain ⟨hmem, ht⟩ := List.mem_filter.1 hd
    have ht : d.term = t := of_decide_eq_true ht
    subst ht
    exact (congrFun (h d hmem) x).symm

/-! ## The predicates -/

/-- **No meaning.** No assignment of meanings satisfies the definitions (`Logic.Paradox`): a term defined,
through a circle, as excluding itself, or two definitions of one term in one scope that disagree on a
thing. -/
def DefinitionUnsatisfiable [DecidableEq Term] (D : DefinitionSet Term Thing) : Prop :=
  Nonempty (Paradox D.toDefs)

/-- **Several meanings.** Two assignments satisfy the definitions and differ on a term
(`Logic.Circular`). A defect only on a reading that says why the act does not pick one of them (the
least, where it exists: `LeastMeaning`). -/
def DefinitionIndeterminate [DecidableEq Term] (D : DefinitionSet Term Thing) : Prop :=
  Nonempty (Circular D.toDefs)

/-- The definitions fix the meanings: any two satisfying assignments agree (`Logic.Defs.Determined`). -/
def DefinitionSet.Determined [DecidableEq Term] (D : DefinitionSet Term Thing) : Prop :=
  D.toDefs.Determined

/-- Some assignment satisfies the definitions. -/
def DefinitionSet.Satisfiable (D : DefinitionSet Term Thing) : Prop :=
  ∃ m, D.Satisfied m

variable [DecidableEq Term]

theorem unsatisfiable_iff (D : DefinitionSet Term Thing) :
    DefinitionUnsatisfiable D ↔ ∀ m, ¬ D.Satisfied m := by
  constructor
  · intro ⟨p⟩ m hm
    exact p.none_satisfies m ((satisfied_iff D m).2 hm)
  · intro h
    exact ⟨⟨fun m hm => h m ((satisfied_iff D m).1 hm)⟩⟩

/-- Prove a definition unsatisfiable: every assignment that satisfies the definitions contradicts itself
(usually on one thing, the witness). -/
theorem unsatisfiable_of {D : DefinitionSet Term Thing} (h : ∀ m, D.Satisfied m → False) :
    DefinitionUnsatisfiable D :=
  (unsatisfiable_iff D).2 h

/-- Prove a definition indeterminate: two satisfying assignments that differ on a term at a thing (the
witness). -/
theorem indeterminate_of {D : DefinitionSet Term Thing} {m₁ m₂ : Term → Thing → Bool}
    (h₁ : D.Satisfied m₁) (h₂ : D.Satisfied m₂) (t : Term) (x : Thing) (hx : m₁ t x ≠ m₂ t x) :
    DefinitionIndeterminate D :=
  ⟨{ first := m₁, second := m₂, first_ok := (satisfied_iff D m₁).2 h₁,
     second_ok := (satisfied_iff D m₂).2 h₂, term := t,
     differ := fun h => hx (congrFun h x) }⟩

theorem indeterminate_iff (D : DefinitionSet Term Thing) :
    DefinitionIndeterminate D ↔ ∃ m₁ m₂, D.Satisfied m₁ ∧ D.Satisfied m₂ ∧ ∃ t, m₁ t ≠ m₂ t := by
  constructor
  · intro ⟨c⟩
    exact ⟨c.first, c.second, (satisfied_iff D _).1 c.first_ok, (satisfied_iff D _).1 c.second_ok,
      c.term, c.differ⟩
  · intro ⟨m₁, m₂, h₁, h₂, t, ht⟩
    exact ⟨{ first := m₁, second := m₂, first_ok := (satisfied_iff D m₁).2 h₁,
             second_ok := (satisfied_iff D m₂).2 h₂, term := t, differ := ht }⟩

theorem determined_iff (D : DefinitionSet Term Thing) :
    D.Determined ↔ ∀ m₁ m₂, D.Satisfied m₁ → D.Satisfied m₂ → ∀ t, m₁ t = m₂ t := by
  constructor
  · intro h m₁ m₂ h₁ h₂
    exact h m₁ m₂ ((satisfied_iff D m₁).2 h₁) ((satisfied_iff D m₂).2 h₂)
  · intro h m₁ m₂ h₁ h₂
    exact h m₁ m₂ ((satisfied_iff D m₁).1 h₁) ((satisfied_iff D m₂).1 h₂)

/-- Prove the definitions fix the meanings (the repaired controls). -/
theorem determined_of {D : DefinitionSet Term Thing}
    (h : ∀ m₁ m₂, D.Satisfied m₁ → D.Satisfied m₂ → ∀ t, m₁ t = m₂ t) : D.Determined :=
  (determined_iff D).2 h

/-- Determined definitions are not indeterminate: rejects an `indeterminate` candidate. -/
theorem not_indeterminate_of_determined {D : DefinitionSet Term Thing} (h : D.Determined) :
    ¬ DefinitionIndeterminate D :=
  fun ⟨c⟩ => c.undetermined h

/-- A meaning that satisfies the definitions: rejects an `unsatisfiable` candidate. -/
theorem not_unsatisfiable_of_satisfied {D : DefinitionSet Term Thing} {m : Term → Thing → Bool}
    (h : D.Satisfied m) : ¬ DefinitionUnsatisfiable D :=
  fun hu => (unsatisfiable_iff D).1 hu m h

theorem not_unsatisfiable_of_satisfiable {D : DefinitionSet Term Thing} (h : D.Satisfiable) :
    ¬ DefinitionUnsatisfiable D :=
  fun hu => h.elim fun _ hm => not_unsatisfiable_of_satisfied hm hu

/-- The two failures exclude each other: an indeterminate set has meanings, an unsatisfiable one none.
A finding names one (`defect.failure`). -/
theorem DefinitionIndeterminate.not_unsatisfiable {D : DefinitionSet Term Thing}
    (h : DefinitionIndeterminate D) : ¬ DefinitionUnsatisfiable D := by
  obtain ⟨m, _, hm, _⟩ := (indeterminate_iff D).1 h
  exact not_unsatisfiable_of_satisfied hm

/-! ## The inductive reading -/

/-- `m₁` is below `m₂`: whatever falls under a term in `m₁` falls under it in `m₂`. -/
def Below (m₁ m₂ : Term → Thing → Bool) : Prop :=
  ∀ t x, m₁ t x = true → m₂ t x = true

/-- The least meaning: it satisfies the definitions and is below every meaning that does. The usual
reading of a chain built up step by step ("a body supervised by a public body"). -/
def LeastMeaning (D : DefinitionSet Term Thing) (m : Term → Thing → Bool) : Prop :=
  D.Satisfied m ∧ ∀ m', D.Satisfied m' → Below m m'

/-- No least meaning: the inductive reading cannot pick one either. -/
def NoLeastMeaning (D : DefinitionSet Term Thing) : Prop :=
  ∀ m, ¬ LeastMeaning D m

omit [DecidableEq Term] in
/-- Two satisfying meanings that disagree in opposite directions on one thing, with nothing satisfying
below both there, leave no least meaning. -/
theorem noLeastMeaning_of {D : DefinitionSet Term Thing} {m₁ m₂ : Term → Thing → Bool}
    (h₁ : D.Satisfied m₁) (h₂ : D.Satisfied m₂)
    (hnone : ∀ m, D.Satisfied m → Below m m₁ → Below m m₂ → False) : NoLeastMeaning D :=
  fun m ⟨hm, hl⟩ => hnone m hm (hl m₁ h₁) (hl m₂ h₂)

end BihLaw.Definitions
