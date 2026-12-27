import BihLaw.Defeasible

/-!
# BIH-3489, cross-check (MH-2560)

Second formalization, written without reading `BihLaw.Findings.Bih3489` or the finding's explanation
(`docs/method/cross-check.md`). Krivični zakonik Republike Srpske:

* čl. 301 st. 4: "Pripadnik grupe ili terorističke organizacija koji otkrivanjem grupe ili terorističke organizacije ili na
  neki drugi način spriječi izvršenje planiranih djela, kazniće se kaznom zatvora do tri godine, a može se i osloboditi od
  kazne."
* čl. 301 st. 5: "Pripadnik grupe ili terorističke organizacija iz stava 1. ovog člana koji otkrije grupu ili terorističku
  organizaciju prije nego što je u njihovom sastavu ili za njih izvršio neko drugo krivično djelo, kazniće se kaznom zatvora
  do dvije godine, a može se i osloboditi od kazne."
* čl. 52 st. 1: the sentence is set "u granicama koje su zakonom propisane za to krivično djelo"; čl. 46 st. 1: at least three
  months.

Both paragraphs speak of the group of st. 1. st. 4 asks for the result (the planned acts prevented), st. 5 for the time (before
any other offence); revealing the group is one way to st. 4 and the condition of st. 5. The conditions cross, and no words order
the paragraphs. The court may release from punishment under both. That the milder one should be chosen for the accused is not
written in the article.
-/

namespace BihLaw.Findings.Bih3489CrossCheck

open BihLaw

/-- A person charged in connection with a terrorist group or organisation of čl. 301 st. 1. -/
structure Case where
  /-- "pripadnik grupe ili terorističke organizacije" -/
  member : Bool
  /-- revealed the group or organisation -/
  revealed : Bool
  /-- prevented the planned acts in another way -/
  preventedOtherwise : Bool
  /-- the revealing prevented the planned acts -/
  revealingPrevented : Bool
  /-- had already committed another offence in the group or for it when revealing it -/
  otherOffenceBefore : Bool
  deriving Repr, DecidableEq

/-- What the court imposes: prison in months, or release from punishment. -/
inductive Outcome where
  | prison (months : Nat)
  | release
  deriving Repr, DecidableEq

def code (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- st. 4 with čl. 52 st. 1: for a member who prevented the planned acts, by revealing the group or otherwise, the court may
impose any prison sentence up to three years, or release. -/
def prevented : Norm Case Outcome where
  source := code "čl. 301 st. 4"
  scope s := s.member = true ∧ ((s.revealed = true ∧ s.revealingPrevented = true) ∨ s.preventedOtherwise = true)
  deontic := .permission fun _ c => c = .release ∨ ∃ m, c = .prison m ∧ 3 ≤ m ∧ m ≤ 36

/-- st. 5: for a member who revealed the group before any other offence in it or for it, prison of at most two years, or
release. -/
def revealedEarly : Norm Case Outcome where
  source := code "čl. 301 st. 5"
  scope s := s.member = true ∧ s.revealed = true ∧ s.otherOffenceBefore = false
  deontic := .duty fun _ c => c = .release ∨ ∃ m, c = .prison m ∧ 3 ≤ m ∧ m ≤ 24

/-- A member who has committed no other offence tells the police of the group, and the planned attack is prevented. -/
def witness : Case :=
  { member := true, revealed := true, preventedOtherwise := false, revealingPrevented := true, otherOffenceBefore := false }

theorem unsettled : ¬ Settled prevented revealedEarly ∧ ¬ Settled revealedEarly prevented :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with otherOffenceBefore := true }) (by simp [prevented, witness])
      (by simp [revealedEarly, witness]))
    (not_moreSpecific_of (t := { witness with revealingPrevented := false }) (by simp [revealedEarly, witness])
      (by simp [prevented, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Both paragraphs cover the witness. Thirty months are within st. 4 and above the two years of st. 5. -/
theorem conflict : GenuineConflict prevented revealedEarly :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [prevented, witness]),
      Norm.applies_of_no_exceptions rfl (by simp [revealedEarly, witness]),
      .prison 30, Or.inr ⟨30, rfl, by decide, by decide⟩, by
        intro h
        rcases h with h | ⟨m, hm, _, hmax⟩
        · cases h
        · cases hm; omega⟩,
    unsettled⟩

end BihLaw.Findings.Bih3489CrossCheck
