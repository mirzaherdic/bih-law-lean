/-!
# BihLaw.Patterns.Shares: floors on the parts of one finite whole (MH-352, experimental)

The arithmetic template behind `BihLaw.Collective`'s controls: rules that each give a part of one
whole (a fund, a budget line, a number of seats) a floor. Exact natural-number arithmetic only, in a
unit fine enough that every amount is whole (basis points for shares, fening for money).

* `floors_compliable_iff`: parts can be chosen that meet every floor and together stay within the
  whole **exactly when the floors add up to at most the whole**. Deciding joint compliance of such
  rules costs one sum, for any number of rules; checking pairs costs a sum per pair and can pass while
  the joint test fails (`floors_pair_iff`).
* `minPart`, `le_part_iff`: a floor given as a percentage of an amount ("najmanje 40 % sredstava") is
  met by a whole number of fening `x` exactly when `x` is at least the percentage rounded **up**. A
  joint test on amounts must add these rounded floors, not the percentages: three floors of 40 %,
  40 % and 10 % of one fening cannot be met together although the percentages add up to 90
  (`rounding_matters`).

Floors only. Ceilings on parts never make floors and the whole harder to meet unless a ceiling is
below its own floor; parts that must use up the whole exactly, floors that depend on other parts, and
rules that govern different wholes are not covered here (a rule on another fund simply does not
govern the situation, `BihLaw.CollectiveDemo`).
-/

namespace BihLaw.Patterns

/-- `Dominates ls xs`: as many parts as floors, and each part at least its floor. -/
def Dominates : List Nat → List Nat → Prop
  | [], [] => True
  | l :: ls, x :: xs => l ≤ x ∧ Dominates ls xs
  | _, _ => False

theorem dominates_refl : ∀ ls : List Nat, Dominates ls ls
  | [] => trivial
  | l :: ls => ⟨Nat.le_refl l, dominates_refl ls⟩

theorem sum_le_of_dominates : ∀ ls xs : List Nat, Dominates ls xs → ls.sum ≤ xs.sum
  | [], [], _ => Nat.le_refl 0
  | l :: ls, x :: xs, ⟨h, hs⟩ => by
    simp only [List.sum_cons]
    exact Nat.add_le_add h (sum_le_of_dominates ls xs hs)
  | [], _ :: _, h => h.elim
  | _ :: _, [], h => h.elim

/-- Floors on the parts of a whole `W` can all be met **exactly when they add up to at most `W`**. -/
theorem floors_compliable_iff (ls : List Nat) (W : Nat) :
    (∃ xs, Dominates ls xs ∧ xs.sum ≤ W) ↔ ls.sum ≤ W :=
  ⟨fun ⟨xs, hd, hw⟩ => Nat.le_trans (sum_le_of_dominates ls xs hd) hw,
   fun h => ⟨ls, dominates_refl ls, h⟩⟩

/-- Two floors can be met together exactly when they add up to at most the whole. -/
theorem floors_pair_iff (l₁ l₂ W : Nat) :
    (∃ xs, Dominates [l₁, l₂] xs ∧ xs.sum ≤ W) ↔ l₁ + l₂ ≤ W := by
  rw [floors_compliable_iff]
  simp only [List.sum_cons, List.sum_nil, Nat.add_zero]

/-- The smallest whole number of units that is at least `p` hundredths of `W` (`p` % of `W`,
rounded up). -/
def minPart (p W : Nat) : Nat := (p * W + 99) / 100

/-- `x` units are at least `p` % of `W` exactly when `x` is at least `minPart p W`. -/
theorem le_part_iff (p W x : Nat) : p * W ≤ 100 * x ↔ minPart p W ≤ x := by
  unfold minPart
  omega

/-- Rounding matters: 40 %, 40 % and 10 % of one fening are met only by one fening each, three in
all. -/
theorem rounding_matters :
    [40, 40, 10].sum ≤ 100 ∧ ¬ ([minPart 40 1, minPart 40 1, minPart 10 1].sum ≤ 1) := by
  decide

end BihLaw.Patterns
