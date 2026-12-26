import BihLaw.Defeasible

/-!
# BIH-2070, cross-check (MH-1824)

Second formalization, written without reading `BihLaw.Findings.Bih2070` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1824 and the text in `corpus/`.

* FBiH Zakon o građevinskom zemljištu čl. 97: "Ovaj zakon stupa na snagu 16. maja 2003. godine i bez odlaganja se objavljuje u
  'Službenim novinama Federacije BiH'." Published in 67/05 on 30. 11. 2005 (`meta.json`, `published`).
* FBiH Constitution čl. IV.A.20 st. 1 d): "Zakoni stupaju na snagu kako je u njima utvrđeno, ali ne ranije nego što budu
  objavljeni u službenom glasilu Federacije".

**Readings.** The same text had been imposed by the High Representative's Decision 147/03 of 16. 5. 2003, published in 25/03 on
12. 6. 2003 (the corpus notes in `meta.json`; the Decision itself is not quoted here). That explains the date. It does not remove
the conflict: the law of Parliament was published only in 67/05, and 16. 5. 2003 is also before the earlier publication
(`conflict_if_first_publication_counts`). Whether the Decision gave the text effect before then is another question: čl. 97
speaks of 'ovaj zakon'. 'Kako je u njima utvrđeno' leaves a law its own date only from its publication on ('ali ne ranije'), so the
Constitution does not give way to čl. 97.
-/

namespace BihLaw.Findings.Bih2070CrossCheck

open BihLaw

def zakon : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)"
    article := "čl. 97" }

def ustav : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := "čl. IV.A.20 st. 1 tač. d)" }

/-- A law of the Federation. Days are `YYYYMMDD`. -/
structure Situation where
  /-- it is the building land law of 67/05 -/
  buildingLandLaw : Bool
  /-- the day it was published in the official gazette of the Federation -/
  published : Nat
  /-- the day its own text lays down for its entry into force -/
  ownDate : Nat
  deriving DecidableEq, Repr

/-- Čl. 97: this law only. In force on 16. 5. 2003. The conduct is the day from which it is treated as in force. -/
def ownDateNorm : Norm Situation Nat where
  source := zakon
  enacted := 20051130
  scope s := s.buildingLandLaw = true
  deontic := .duty fun _ day => day = 20030516

/-- Čl. IV.A.20 st. 1 d): every law of the Federation. On its own date, but not before its publication. -/
def notBeforePublication : Norm Situation Nat where
  source := ustav
  scope _ := True
  deontic := .duty fun s day => s.published ≤ day ∧ (s.published ≤ s.ownDate → day = s.ownDate)

/-- The law as published in 67/05. -/
def witness : Situation := ⟨true, 20051130, 20030516⟩

theorem unsettled : ¬ Settled ownDateNorm notBeforePublication ∧ ¬ Settled notBeforePublication ownDateNorm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law must be in force from 16. 5. 2003 under čl. 97 and not before 30. 11. 2005 under the Constitution. The ranks differ, so
neither the special nor the later norm settles it. -/
theorem conflict : GenuineConflict ownDateNorm notBeforePublication := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩, unsettled⟩
  intro day ⟨h1, h2, _⟩
  have h3 : 20051130 ≤ day := h2
  have h4 : day = 20030516 := h1
  omega

/-- Counting from the publication of the imposed text in 25/03 (12. 6. 2003), the two still collide. -/
theorem conflict_if_first_publication_counts :
    GenuineConflictAt ownDateNorm notBeforePublication ⟨true, 20030612, 20030516⟩ := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩, unsettled⟩
  intro day ⟨h1, h2, _⟩
  have h3 : 20030612 ≤ day := h2
  have h4 : day = 20030516 := h1
  omega

/-- *Lex superior*: the Constitution is the norm to apply. -/
theorem constitution_prevails : PrevailsBy .superior notBeforePublication ownDateNorm :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

end BihLaw.Findings.Bih2070CrossCheck
