import BihLaw.Defeasible

/-!
# BIH-3368, second formalization (MH-2489)

Written from the claim and the articles alone. Čl. 439 of the FBiH criminal procedure law gives compensation to a person
unlawfully deprived of liberty (st. 1 tač. c, st. 2), and st. 3 takes it from one whose own improper conduct caused the
deprivation. The European Convention čl. 5 st. 5 gives every victim of a deprivation of liberty contrary to čl. 5 a right to
compensation, with no such exclusion; so does the Covenant čl. 9 st. 5.
-/

namespace BihLaw.Findings.Bih3368CrossCheck

/-- A person who was deprived of liberty, suffered damage by it and claims compensation. -/
structure Situation where
  /-- "neosnovano lišena slobode … usljed pogreške ili nezakonitog rada organa" or "zadržana duže u pritvoru" (st. 1 tač. c). -/
  unlawfulByAuthority : Bool
  /-- Another case of st. 1 (tač. a, b, d): lawful detention that ended without a conviction, or was longer than the sentence. -/
  otherCaseOfSt1 : Bool
  /-- "lišena slobode bez zakonskog osnova", no detention ordered and the time not credited to a sentence (st. 2). -/
  noLegalBasis : Bool
  /-- "svojim nedopuštenim postupcima prouzrokovala lišenje slobode" (st. 3): the person did something the law forbids, and that
  is why they were deprived of liberty. -/
  causedByOwnForbiddenConduct : Bool
  deriving Repr, DecidableEq

/-- The answer to the claim. -/
structure Decision where
  compensated : Bool
  deriving Repr, DecidableEq

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, \
12/10, 8/13, 59/14, 74/20"
    article := "čl. 439 st. 3, st. 1 tač. c" }

def conventionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)"
    article := "čl. 5 st. 5" }

def covenantSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima"
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)"
    article := "čl. 9 st. 5" }

/-- The deprivation was unlawful in domestic law. The Convention čl. 5 st. 1 requires one "u skladu sa zakonom propisanim
postupkom", so it was contrary to čl. 5 too. -/
def Unlawful (s : Situation) : Prop := s.unlawfulByAuthority = true ∨ s.noLegalBasis = true

/-- Čl. 439 st. 3, first sentence: "Naknada štete ne pripada osobi koja je svojim nedopuštenim postupcima prouzrokovala lišenje
slobode." It covers every case of st. 1 and 2: the second sentence names st. 1 tač. a only for its further exclusions. In force
1. 8. 2003 (35/03, čl. 459). -/
def noCompensation : Norm Situation Decision :=
  { source := lawSource
    enacted := 20030801
    scope := fun s => (Unlawful s ∨ s.otherCaseOfSt1 = true) ∧ s.causedByOwnForbiddenConduct = true
    deontic := .duty fun _ d => d.compensated = false }

/-- Convention čl. 5 st. 5: "Svako ko je bio žrtva hapšenja ili lišavanja slobode protivno odredbama ovog člana ima pravo na
obeštećenje." In force for BiH 12. 7. 2002 (general knowledge, not read in corpus/; the proof does not use the date). BiH
Constitution čl. II st. 2: "Ovi akti imaju prioritet nad svim ostalim zakonima" (`outranks`). -/
def rightToCompensation : Norm Situation Decision :=
  { source := conventionSource
    enacted := 20020712
    scope := Unlawful
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ d => d.compensated = true }

/-- Covenant čl. 9 st. 5: "Svako lice koje je žrtva hapšenja ili pritvora ima pravo na naknadu štete." The translation leaves out
that the arrest must be unlawful; it is read here with that condition, the narrower reading. The Constitution's priority clause
does not name the Covenant, so no `outranks`. -/
def covenantRight : Norm Situation Decision :=
  { source := covenantSource
    scope := Unlawful
    deontic := .duty fun _ d => d.compensated = true }

/-- A suspect threatens a witness and is detained for it. When the detention order runs out, the prison keeps them two weeks
longer by mistake. The threat brought about the detention (st. 3); the last two weeks were unlawful (st. 1 tač. c). -/
def witness : Situation :=
  { unlawfulByAuthority := true, otherCaseOfSt1 := false, noLegalBasis := false, causedByOwnForbiddenConduct := true }

theorem clash (d : Decision) : ¬ (d.compensated = false ∧ d.compensated = true) := by
  intro ⟨h1, h2⟩; rw [h1] at h2; cases h2

/-- **BIH-3368.** The law refuses compensation to the suspect in the witness situation; the Convention gives it. -/
theorem conflict : GenuineConflict noCompensation rightToCompensation :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl (Or.inl rfl), rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same against the Covenant. -/
theorem conflict_covenant : GenuineConflict noCompensation covenantRight :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl (Or.inl rfl), rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Convention is the norm to apply. -/
theorem convention_first : PrevailsBy .superior rightToCompensation noCompensation :=
  ⟨Or.inr (Or.inr (show Rank.law ≠ .constitution by decide)), fun h => h⟩

/-- Control: after a lawful detention st. 3 collides with nothing in the Convention. -/
theorem no_conflict_if_lawful (s : Situation) (h : ¬ Unlawful s) :
    ¬ GenuineConflictAt noCompensation rightToCompensation s :=
  fun hg => h hg.1.2.1.1

/-- Control: nor where the person did not cause the deprivation. -/
theorem no_conflict_if_not_caused (s : Situation) (h : s.causedByOwnForbiddenConduct = false) :
    ¬ GenuineConflictAt noCompensation rightToCompensation s := by
  intro hg
  have h' := hg.1.1.1.2
  rw [h] at h'; cases h'

end BihLaw.Findings.Bih3368CrossCheck
