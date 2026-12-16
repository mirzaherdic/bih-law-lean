import BihLaw
import Logic.Kernel.Law

/-!
# Lexifina compatibility check (MH-343)

Builds the vendored Lexifina module `Logic.Kernel.Law` (`vendor/lexifina/`, CC0, pinned commit in
`docs/lexifina.md`) in one environment with the whole BiH proof base, so a name clash or a toolchain
incompatibility breaks `lake build`. Only `BihLaw.Search` imports `Logic` (MH-348); nothing here is a finding.

The example is fictional: two rules over the same case give different appeal deadlines. It shows the
upstream definitions are usable from BiH code; it says nothing about any BiH law.
-/

namespace LexifinaCompat

/-- A fictional law: one rule gives 8 days, another 15, for every case; different deadlines clash. -/
def twoDeadlines : Logic.Law Unit Nat where
  rules := [{ cite := "rule 1", covers := fun _ => True, yields := fun _ => 8 },
            { cite := "rule 2", covers := fun _ => True, yields := fun _ => 15 }]
  clash := fun a b => a ≠ b

/-- The upstream witness structure, instantiated. -/
def twoDeadlines_contradiction : Logic.Contradiction twoDeadlines where
  case := ()
  first := { cite := "rule 1", covers := fun _ => True, yields := fun _ => 8 }
  second := { cite := "rule 2", covers := fun _ => True, yields := fun _ => 15 }
  first_mem := List.Mem.head _
  second_mem := List.Mem.tail _ (List.Mem.head _)
  first_covers := trivial
  second_covers := trivial
  clash := fun h => nomatch h

/-- Upstream's theorem turns the witness into inconsistency. -/
theorem twoDeadlines_inconsistent : ¬ twoDeadlines.Consistent :=
  twoDeadlines_contradiction.inconsistent

/-- Repaired control: with one rule the fictional law is consistent. -/
def oneDeadline : Logic.Law Unit Nat where
  rules := [{ cite := "rule 1", covers := fun _ => True, yields := fun _ => 8 }]
  clash := fun a b => a ≠ b

theorem oneDeadline_consistent : oneDeadline.Consistent := by
  intro c o₁ o₂ ⟨r₁, h₁, _, y₁⟩ ⟨r₂, h₂, _, y₂⟩ hcl
  simp only [oneDeadline, List.mem_singleton] at h₁ h₂
  subst h₁; subst h₂
  exact hcl (y₁.symm.trans y₂)

end LexifinaCompat
