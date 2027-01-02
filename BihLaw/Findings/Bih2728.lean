import BihLaw.Defects

/-!
# BIH-2728: an educator loses the status with a final grade below three (FBiH training programme for 2026, point 23.5): rejected

Formalized in MH-3080.

* Point 23.5 (`čl. 23 st. 5`): 'Edukator koji jednom bude ocijenjen konačnom ocjenom nižom od tri gubi status edukatora i skida se s Liste certifikovanih edukatora.'
* Point 23.4: 'Konačna ocjena predstavlja zbir aritmetičkih svih pojedinačnih ocjena podijeljen s brojem kriterija.'
* Point 23.3: 'svaki pojedini polaznik ocijeni edukatora ocjenom od 1 do 5 prema svakom od kriterija iz tačke 23. 2.'; point 23.2 has five criteria.
* Point 18: groups of 'minimalno 6 … i maksimalno 16 … polaznika'.

**Reading.** 'Aritmetičkih' is an adjective without its noun. Read with 'sredina' (arithmetic means), the final grade is the sum of the five means, one for each
criterion, divided by five. It lies between 1 and 5, as the single grades do, and a grade below three occurs (`not_dead`). Three signs point to it: the word
'aritmetičkih' has no meaning without the noun; dividing by the number of criteria, and not of grades, gives a grade only if what is added is one number for each criterion;
and the limit of three is the middle of the scale of point 23.3. An inference: with the word struck out, the sum of all grades divided by five is at least six in every group
of point 18 (`dead_if_plain_sum`).
-/

namespace BihLaw.Findings.Bih2728

/-- The questionnaires of one group on one educator: how many trainees filled them in, and for each of the five criteria (point 23.2 a to e) the sum of their grades. -/
structure Evaluation where
  trainees : Nat
  a : Nat
  b : Nat
  c : Nat
  d : Nat
  e : Nat
  deriving Repr

def Evaluation.total (v : Evaluation) : Nat := v.a + v.b + v.c + v.d + v.e

/-- `n` grades of 1 to 5 add up to between `n` and `5 n`. -/
def InRange (n x : Nat) : Prop := n ≤ x ∧ x ≤ 5 * n

/-- Points 18 and 23.3: a group of 6 to 16, each of whom grades each criterion from 1 to 5. -/
def Evaluation.Valid (v : Evaluation) : Prop :=
  6 ≤ v.trainees ∧ v.trainees ≤ 16 ∧ InRange v.trainees v.a ∧ InRange v.trainees v.b ∧ InRange v.trainees v.c ∧
    InRange v.trainees v.d ∧ InRange v.trainees v.e

/-- The final grade with 'sredina': (a/n + b/n + c/n + d/n + e/n) / 5 < 3, multiplied out. -/
def MeanBelowThree (v : Evaluation) : Prop := v.total < 3 * 5 * v.trainees

/-- The final grade as a plain sum of all grades: (a + b + c + d + e) / 5 < 3, multiplied out. -/
def SumBelowThree (v : Evaluation) : Prop := v.total < 3 * 5

/-- Whether the educator stays on the list. -/
structure Outcome where
  onList : Bool
  deriving Repr

/-- Point 23.5 with 18, 23.3 and 23.4 (quoted above), for a way of reckoning the final grade. -/
def lossOfStatus (below : Evaluation → Prop) : Norm Evaluation Outcome :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Program osnovnih i dodatnih edukacija hranitelja u Federaciji Bosne i Hercegovine za 2026. godinu",
        gazette := "not in the gazette: website of the Federal Ministry of Labour and Social Policy, broj 05-31/11-671/26 of 20. 2. 2026",
        article := "čl. 23 st. 5" }
    enacted := 20260225
    scope := fun v => v.Valid ∧ below v
    deontic := .duty fun _ o => o.onList = false }

/-- Six trainees each give a 2 on every criterion: each mean is 2, the final grade is 2, and the educator loses the status. -/
theorem not_dead : ¬ DeadRule (lossOfStatus MeanBelowThree) :=
  not_deadRule_of_scope (s := ⟨6, 12, 12, 12, 12, 12⟩)
    (show Evaluation.Valid _ ∧ MeanBelowThree _ by
      simp [Evaluation.Valid, InRange, MeanBelowThree, Evaluation.total])

/-- With 'sredina' the final grade stays on the scale of point 23.3, from 1 to 5. -/
theorem mean_on_scale (v : Evaluation) (h : v.Valid) : 5 * v.trainees ≤ v.total ∧ v.total ≤ 5 * (5 * v.trainees) := by
  simp only [Evaluation.Valid, InRange] at h
  simp only [Evaluation.total]
  omega

/-- Control: as a plain sum of all grades divided by five, the final grade is never below three, and the rule would be dead. -/
theorem dead_if_plain_sum : DeadRule (lossOfStatus SumBelowThree) := by
  intro v ⟨h, hs⟩
  simp only [Evaluation.Valid, InRange] at h
  simp only [SumBelowThree, Evaluation.total] at hs
  omega

end BihLaw.Findings.Bih2728
