import BihLaw.Defeasible

/-!
# BIH-1561, cross-check (MH-1430)

Second formalization, written without reading `BihLaw.Findings.Bih1561` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1430 and the texts in `corpus/`.

**The texts.**
* Canton, čl. 53 st. 4: "Primanja i ostale naknade sudaca neće biti umanjivane tijekom njihove službe na Županijskom i općinskom sudu."
* FBiH, čl. V.11 tač. 3 (cantonal courts) and čl. VI.7 tač. 4 (municipal courts), last sentence: "Plaća i druge naknade sudiji ne mogu
  biti umanjeni za vrijeme vršenja sudijske funkcije, osim kao posljedica disciplinskog postupka u skladu sa zakonom."

**Reading.** The canton's sentence has no exception; the federal one has the same prohibition with one. 'Osim kao posljedica
disciplinskog postupka' lets the pay be reduced where disciplinary proceedings conducted by law end so. That is a permission within the
bounds of the law: whether the law knows such a measure, and how large it may be, is a condition of the norm (`cut`, the amount the
decision sets in accordance with the law). Without such a measure in the law the permission would have no case. The canton's sentence cannot be read
as leaving disciplinary measures aside: it speaks of any reduction during service, and the federal text shows that the drafters of the
same guarantee counted a disciplinary reduction as a reduction. The one-time reduction by a law passed by 10 January 2006 (čl. IX.11f)
is another matter.

-/

namespace BihLaw.Findings.Bih1561CrossCheck

open BihLaw

inductive Court where
  | cantonal
  | municipal
  deriving DecidableEq, Repr

structure Situation where
  /-- the court, in Zapadnohercegovački kanton, at which the judge serves -/
  court : Court
  /-- the pay is for a time in which the judge is in office -/
  inOffice : Bool
  /-- monthly pay and compensations before any reduction, in fening -/
  pay : Nat
  /-- disciplinary proceedings, conducted in accordance with the law, ended in a measure -/
  disciplined : Bool
  /-- the reduction, in fening, which that measure sets in accordance with the law -/
  cut : Nat
  deriving DecidableEq, Repr

/-- Constitution of the canton: 1/96 with the amendments to 17/11 applied. -/
def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution
    act := "Ustav Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11"
    article := article }

/-- Constitution of the Federation, amendments I–CIX; CX–CXXXI (79/22, 31/23) do not touch the provisions cited. -/
def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- FBiH Constitution čl. V.4: "Ustavi kantona moraju biti u skladu sa ovim ustavom." -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = .canton "Zapadnohercegovački" ∧ src.rank = .constitution

/-- Canton, čl. 53 st. 4: the amount paid is not below the pay. Conduct: the amount paid for the month, in fening. -/
def canton : Norm Situation Nat where
  source := cantonSource "čl. 53 st. 4"
  scope s := s.inOffice = true
  deontic := .duty fun s c => s.pay ≤ c

/-- FBiH, čl. V.11 tač. 3 and čl. VI.7 tač. 4, the exception 'osim kao posljedica disciplinskog postupka u skladu sa zakonom': the
amount paid may be lower, by no more than the measure sets. -/
def federal : Norm Situation Nat where
  source := fbihSource "čl. V.11 tač. 3; čl. VI.7 tač. 4"
  scope s := s.inOffice = true ∧ s.disciplined = true ∧ 0 < s.cut ∧ s.cut ≤ s.pay
  outranks := overCantonConstitution
  deontic := .permission fun s c => s.pay - s.cut ≤ c

/-- Every lawful disciplinary reduction of a judge's pay is a collision. -/
theorem conflict_at (s : Situation) (hc : canton.scope s) (hf : federal.scope s) : GenuineConflictAt federal canton s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hf, Norm.applies_of_no_exceptions rfl hc,
    s.pay - s.cut, Nat.le_refl _, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  intro h
  have h₁ : s.pay ≤ s.pay - s.cut := h
  have h₂ : 0 < s.cut := hf.2.2.1
  have h₃ : s.cut ≤ s.pay := hf.2.2.2
  omega

/-- A judge of the cantonal court with a pay of 4.000 KM is disciplined, and the measure lowers it by 400 KM. The federal Constitution
lets the court pay 3.600 KM; the canton's forbids it. -/
theorem conflict : GenuineConflict federal canton :=
  ⟨⟨.cantonal, true, 400000, true, 40000⟩, conflict_at _ rfl ⟨rfl, rfl, by decide, by decide⟩⟩

/-- Without a disciplinary measure the federal permission does not apply, and the two constitutions agree. -/
theorem no_conflict_without_measure (s : Situation) (h : s.disciplined = false) : ¬ GenuineConflictAt federal canton s := by
  intro hg
  have h₁ : s.disciplined = true := hg.1.1.1.2.1
  rw [h] at h₁
  cases h₁

/-- *Lex superior* (čl. V.4 of the FBiH Constitution) says which norm to apply; it does not make the collision go away. -/
theorem federal_prevails (s : Situation) (hc : canton.scope s) (hf : federal.scope s) : Prevails federal canton s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hf, Norm.applies_of_no_exceptions rfl hc,
    ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, canton, federal, cantonSource, fbihSource])
  | posterior => exact absurd h.1 (by simp [SameOrder, canton, federal, cantonSource, fbihSource])
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.1 (by simp [SameOrder, canton, federal, cantonSource, fbihSource])
    · exact absurd h.1 (by simp [canton, cantonSource])
    · exact h
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih1561CrossCheck
