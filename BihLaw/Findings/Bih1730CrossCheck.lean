import BihLaw.Defeasible

/-!
# BIH-1730, cross-check (MH-1533)

Second, independent formalization, written from the claim and the articles without the first module.

One border crossing made on an invalid travel document of Bosnia and Herzegovina is a misdemeanour under two
state laws with different fine ranges: 100 to 400 KM (Zakon o putnim ispravama, čl. 25a st. 1 tač. 1) and 100 to
500 KM (Zakon o graničnoj kontroli, čl. 80 st. 3). A fine between 400 and 500 KM is allowed by the second and
outside what the first lets the court impose.

The earlier law is the more special one (an invalid document, against no valid document at all) and the later law
the more general one, so *lex specialis* and *lex posterior* point opposite ways.
-/

namespace BihLaw.Findings.Bih1730CrossCheck

/-- The document a crossing is made on. -/
structure Document where
  /-- One of the travel documents the Zakon o putnim ispravama regulates (čl. 1, čl. 4 st. 1 and 3). -/
  bihTravelDocument : Bool
  /-- Any other document čl. 5 tač. p) of the Zakon o graničnoj kontroli counts as a travel document: a recognised
  foreign one, an identity card an international agreement accepts, a document issued to an alien. -/
  otherRecognised : Bool
  valid : Bool
  /-- 'izdate na njegovo ime' -/
  inOwnName : Bool

/-- A person's crossing of the state border, completed or attempted. -/
structure Crossing where
  crosses : Bool
  attempts : Bool
  /-- The document the crossing is made on; `none`: without any. -/
  document : Option Document
  /-- Force majeure or unforeseen urgent circumstances (čl. 9 st. 4 of the Zakon o graničnoj kontroli). -/
  forceMajeure : Bool
  /-- A border permit for crossing outside the prescribed manner (čl. 9 st. 6, čl. 10 st. 1). -/
  borderPermit : Bool

/-- The fine imposed for the crossing, in fening. -/
abbrev Fine := Nat

def travelDocumentsLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
    article }

def borderControlLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o graničnoj kontroli",
    gazette := "Službeni glasnik BiH 7/25", article }

/-- Čl. 25a st. 1 tač. 1: "Novčanom kaznom u iznosu od 100 KM do 400 KM kaznit će se za prekršaj. 1. Ko pređe ili
pokuša da pređe preko granice Bosne i Hercegovine s nevažećom putnom ispravom." 'Putna isprava' is a document of
this law (čl. 1: "vrste i oblik putnih isprava Bosne i Hercegovine"; čl. 4 lists them). Whose name it bears is not
a condition. The item was written by 33/08 čl. 16, published on 22. 4. 2008, in force on the eighth day (its čl. 22). -/
def invalidDocumentFine : Norm Crossing Fine :=
  { source := travelDocumentsLaw "čl. 25a st. 1 tač. 1"
    enacted := 20080430
    scope := fun s => (s.crosses = true ∨ s.attempts = true) ∧
      ∃ d, s.document = some d ∧ d.bihTravelDocument = true ∧ d.valid = false
    deontic := .duty fun _ fine => 10000 ≤ fine ∧ fine ≤ 40000 }

/-- Čl. 80 st. 3: "Novčanom kaznom u iznosu od 100,00 KM do 500,00 KM kaznit će se za prekršaj fizičko lice ako
pređe ili pokuša preći državnu granicu bez važeće putne isprave izdate na njegovo ime (član 9. stav (2))." Čl. 5
tač. p) says what a travel document is. Read as the power to impose any fine in the range. Čl. 9 st. 4 ("Izuzetno, u
slučaju više sile ili nepredviđenih hitnih okolnosti, državna granica se može preći bilo kad i na bilo kojem mjestu")
and st. 6 (crossing "izvan utvrđenog načina prelaska" with a permit) are taken as exceptions, though neither
mentions documents, so that the witness does not depend on them. 7/25 was published on 14. 2. 2025, in force on
the eighth day (čl. 85). -/
def noValidDocumentFine : Norm Crossing Fine :=
  { source := borderControlLaw "čl. 80 st. 3"
    enacted := 20250222
    scope := fun s => (s.crosses = true ∨ s.attempts = true) ∧
      ¬ ∃ d, s.document = some d ∧ (d.bihTravelDocument = true ∨ d.otherRecognised = true) ∧
        d.valid = true ∧ d.inOwnName = true
    exceptions :=
      [{ source := borderControlLaw "čl. 9 st. 4", holds := fun s => s.forceMajeure = true },
       { source := borderControlLaw "čl. 9 st. 6", holds := fun s => s.borderPermit = true }]
    deontic := .permission fun _ fine => 10000 ≤ fine ∧ fine ≤ 50000 }

/-- A person crosses on their own expired BiH passport. -/
def witness : Crossing :=
  { crosses := true, attempts := false
    document := some { bihTravelDocument := true, otherRecognised := false, valid := false, inOwnName := true }
    forceMajeure := false, borderPermit := false }

/-- A crossing without any document: only čl. 80 st. 3 covers it. -/
def withoutDocument : Crossing := { witness with document := none }

/-- Crossing on an invalid document is a case of crossing without a valid one, and not the only case. -/
theorem specialis : PrevailsBy .specialis invalidDocumentFine noValidDocumentFine := by
  refine ⟨rfl, rfl, ?_, withoutDocument, ⟨Or.inl rfl, ?_⟩, ?_⟩
  · intro t ⟨hc, d, hd, _, hv⟩
    refine ⟨hc, ?_⟩
    intro ⟨e, he, _, hv', _⟩
    rw [hd] at he
    cases he
    rw [hv] at hv'
    cases hv'
  · intro ⟨_, h, _⟩
    cases h
  · intro ⟨_, _, h, _⟩
    cases h

theorem posterior : PrevailsBy .posterior noValidDocumentFine invalidDocumentFine :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- A person crosses the border at a crossing point on their own expired BiH passport, with no force majeure and no
permit. The document is a BiH travel document and invalid (čl. 25a st. 1 tač. 1), and the person has no valid one
for the crossing (čl. 80 st. 3). A fine of 450 KM is within the range of čl. 80 st. 3 and above the ceiling of
čl. 25a. The earlier rule is the special one and the later the general one, so neither is settled over the other. -/
theorem conflict : GenuineConflict noValidDocumentFine invalidDocumentFine := by
  refine ⟨witness, ⟨⟨⟨Or.inl rfl, ?_⟩, ?_⟩, ⟨⟨Or.inl rfl, _, rfl, rfl, rfl⟩, ?_⟩, 45000, ?_, ?_⟩, ?_⟩
  · intro ⟨_, h, _, hv, _⟩
    cases h
    cases hv
  · intro e he
    simp [noValidDocumentFine] at he
    rcases he with rfl | rfl <;> simp [witness]
  · intro e he
    cases he
  · exact ⟨by decide, by decide⟩
  · intro h
    exact absurd h.2 (by decide)
  · exact (unsettled_specialis_posterior specialis posterior).symm

end BihLaw.Findings.Bih1730CrossCheck
