import BihLaw.Defeasible

/-!
# BIH-3169, second formalization (MH-2399)

Written from the claim and the articles alone. Čl. 15 st. 3 of the state law on the prohibition of discrimination puts the
burden of proof on the other side where a person holds that they suffered discrimination because no reasonable accommodation
was made. St. 8 takes only st. 1 out of misdemeanour and criminal proceedings. The European Convention čl. 6 st. 2 presumes
the accused innocent until guilt is proved according to law.

Two questions are left to a court and are hypotheses of the theorem: whether this misdemeanour is a 'krivično djelo' in the
Convention's sense, and whether a statutory reversal of the burden can itself be proof 'po zakonu'.
-/

namespace BihLaw.Findings.Bih3169CrossCheck

inductive Proceedings where
  | civil
  | misdemeanour
  | criminal
  deriving Repr, DecidableEq

/-- A court is about to decide; the evidence has been taken. -/
structure Situation where
  proceedings : Proceedings
  /-- The proceedings are under the discrimination law: the lawsuit of čl. 12, or a misdemeanour of čl. 19 to 21. -/
  underDiscriminationLaw : Bool
  /-- "lice smatra da je snosilo posljedice diskriminacije zbog propuštanja razumnog prilagođavanja" (st. 3). -/
  accommodationClaim : Bool
  /-- The evidence proves that the accused (the other side) did it. -/
  proved : Bool
  /-- The other side has proved that there was no such discrimination. -/
  disproved : Bool
  deriving Repr, DecidableEq

/-- The decision: whether the other side is held responsible. -/
structure Decision where
  responsible : Bool
  deriving Repr, DecidableEq

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16"
    article := "čl. 15 st. 3, 8" }

def conventionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)"
    article := "čl. 6 st. 2" }

/-- Is the misdemeanour a criminal offence for the Convention? -/
def criminalOffence : OpenTerm Situation :=
  { term := "optužen za krivično djelo"
    source := conventionSource
    decidedBy := "the court deciding on the misdemeanour, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "the Convention does not define the term, and domestic law calls the act a misdemeanour" }

/-- Is a burden the law itself shifts to the accused a way of proving guilt 'according to law'? -/
def shiftedBurdenIsProof : OpenTerm Situation :=
  { term := "dok se njegova krivica po zakonu ne dokaže"
    source := conventionSource
    decidedBy := "the court deciding on the misdemeanour, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "the text does not say how far a law may presume guilt or leave the accused to disprove it" }

/-- Čl. 15 st. 3: "U slučajevima kada lice smatra da je snosilo posljedice diskriminacije zbog propuštanja razumnog
prilagođavanja, teret dokazivanja leži na protivnoj strani." St. 8: "Odredba stava (1) ovog člana ne primjenjuje se u
prekršajnim i krivičnim postupcima": st. 3 is not named, so it holds there too. The burden means that the side bearing it
loses when it has not proved its case. In misdemeanour proceedings the side opposite the person discriminated against is the
accused. St. 3 stands as in 59/09, in force 5. 8. 2009. -/
def shiftedBurden : Norm Situation Decision :=
  { source := lawSource
    enacted := 20090805
    scope := fun s => s.underDiscriminationLaw = true ∧ s.accommodationClaim = true
    deontic := .duty fun s d => s.disproved = false → d.responsible = true }

/-- Convention čl. 6 st. 2: "Svako ko je optužen za krivično djelo smatra se nevinim dok se njegova krivica po zakonu ne
dokaže." In force for BiH 12. 7. 2002
(general knowledge, not read in corpus/; any day before 5. 8. 2009 gives the same result). BiH Constitution čl. II st. 2: "Ovi akti imaju prioritet nad svim ostalim
zakonima" (`outranks`). -/
def presumption : Norm Situation Decision :=
  { source := conventionSource
    enacted := 20020712
    scope := fun s => s.proceedings = .criminal ∨ (s.proceedings = .misdemeanour ∧ criminalOffence.Holds s)
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun s d => s.proved = false → ¬ shiftedBurdenIsProof.Holds s → d.responsible = false }

/-- An employer is charged with the misdemeanour of čl. 19 for not adapting the workplace of an employee with a disability.
The evidence shows neither that it failed to nor that it did not. -/
def witness : Situation :=
  { proceedings := .misdemeanour, underDiscriminationLaw := true, accommodationClaim := true
    proved := false, disproved := false }

/-- The law is the later one; the Convention stands above it. A charge of theft falls under the Convention alone. -/
theorem unsettled : ¬ Settled shiftedBurden presumption ∧ ¬ Settled presumption shiftedBurden := by
  have h := unsettled_of_outranks (a := presumption) (b := shiftedBurden)
    (show Rank.law ≠ .constitution by decide) (fun h => h) (show (20020712 : Nat) ≤ 20090805 by decide)
    (not_moreSpecific_of (t := { witness with proceedings := .criminal, underDiscriminationLaw := false })
      (Or.inl rfl) (fun h => absurd h.1 (show ¬ (false = true) by decide)))
    (fun h => h) (fun h => h)
  exact ⟨h.2, h.1⟩

/-- **BIH-3169.** If the misdemeanour is a criminal offence for the Convention, and the shifted burden is not itself proof
according to law, the court must hold the employer responsible (čl. 15 st. 3) and must not (čl. 6 st. 2). -/
theorem conflict (hc : criminalOffence.Holds witness) (hp : ¬ shiftedBurdenIsProof.Holds witness) :
    GenuineConflict shiftedBurden presumption := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (Or.inr ⟨rfl, hc⟩), ?_⟩, unsettled⟩
  intro d h
  have h1 : d.responsible = true := h.1 rfl
  have h2 : d.responsible = false := h.2 rfl hp
  rw [h1] at h2; cases h2

/-- Control: were st. 3 only a case of st. 1, st. 8 would exclude it too, and nothing would collide here. -/
theorem no_conflict_if_st8_reaches_st3 (s : Situation) (h : s.proceedings ≠ .civil) :
    ¬ GenuineConflictAt
      { shiftedBurden with exceptions := [⟨lawSource, fun s => s.proceedings ≠ .civil⟩] } presumption s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h⟩)

/-- Control: if a shifted burden counts as proof according to law, one decision honours both. -/
theorem no_conflict_if_burden_is_proof (s : Situation) (h : shiftedBurdenIsProof.Holds s) :
    ¬ GenuineConflictAt shiftedBurden presumption s :=
  fun hg => hg.1.2.2 ⟨true⟩ ⟨fun _ => rfl, fun _ hn => absurd h hn⟩

/-- Control: in a lawsuit the presumption of innocence does not apply. -/
theorem no_conflict_in_lawsuit (s : Situation) (h : s.proceedings = .civil) :
    ¬ GenuineConflictAt shiftedBurden presumption s := by
  intro hg
  rcases hg.1.2.1.1 with h' | ⟨h', _⟩ <;> rw [h] at h' <;> cases h'

end BihLaw.Findings.Bih3169CrossCheck
