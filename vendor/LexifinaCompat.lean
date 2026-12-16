import BihLaw
import Logic.Kernel.Law
import Logic.Schemes.Boundary
import Logic.Schemes.Figures

/-!
# Lexifina compatibility check (MH-343)

Builds the vendored Lexifina module `Logic.Kernel.Law` (`vendor/lexifina/`, CC0, pinned commit in
`docs/lexifina.md`) in one environment with the whole BiH proof base, so a name clash or a toolchain
incompatibility breaks `lake build`. Only `BihLaw.Search` imports `Logic` (MH-348); nothing here is a finding.

The example is fictional: two rules over the same case give different appeal deadlines. It shows the
upstream definitions are usable from BiH code; it says nothing about any BiH law.

The second part (MH-350) bridges the numerical templates of `BihLaw.Patterns.Numeric` to the vendored
schemes `Logic.Schemes.Boundary` and `Logic.Schemes.Figures` they were adapted from: the templates'
bands cover the same values as upstream's closed and strict splits, and two BiH class rules that
collide give upstream's `Figures` contradiction. The BiH finding is still proved only by its
`GenuineConflict` theorems; upstream's inconsistency knows nothing of exceptions or priority.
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

/-! ## Numerical templates and upstream schemes (MH-350) -/

open BihLaw.Patterns in
/-- A band "do a" / "najviše a" covers what upstream's closed split's lower rule covers (`x ≤ a`), and
"od a" / "jednaka ili veća od a" what its upper rule covers (`a ≤ x`). -/
theorem closed_bands_agree {u : QUnit} (a x : Nat) :
    ((Band.mk .none (.atMost ⟨a⟩) : Band u).Contains ⟨x⟩ ↔ x ≤ a) ∧
      ((Band.mk (.atLeast ⟨a⟩) .none : Band u).Contains ⟨x⟩ ↔ a ≤ x) :=
  ⟨⟨fun h => h.2, fun h => ⟨trivial, h⟩⟩, ⟨fun h => h.1, fun h => ⟨h, trivial⟩⟩⟩

open BihLaw.Patterns in
/-- "manja od a" and "veća od a" cover what upstream's strict split's rules cover (`x < a`, `a < x`). -/
theorem strict_bands_agree {u : QUnit} (a x : Nat) :
    ((Band.mk .none (.below ⟨a⟩) : Band u).Contains ⟨x⟩ ↔ x < a) ∧
      ((Band.mk (.above ⟨a⟩) .none : Band u).Contains ⟨x⟩ ↔ a < x) :=
  ⟨⟨fun h => h.2, fun h => ⟨trivial, h⟩⟩, ⟨fun h => h.1, fun h => ⟨h, trivial⟩⟩⟩

open BihLaw BihLaw.Patterns in
/-- Two BiH class rules that both govern `s` with different outcomes make upstream's two-figure law
(each rule covering the situations it governs, exceptions included) inconsistent. -/
theorem classRules_inconsistent {S : Type} {u v : QUnit} (a b : ClassRule S u v) (s : S)
    (ha : a.toNorm.applies s) (hb : b.toNorm.applies s) (hne : a.outcome ≠ b.outcome) :
    ¬ (Logic.Figures.law a.toNorm.applies b.toNorm.applies a.outcome b.outcome
        a.source.article b.source.article).Consistent :=
  (Logic.Figures.contradiction _ _ _ _ _ _ s ha hb hne).inconsistent

/-- The regression example: ZJN čl. 108 st. 1 tač. f and g, as encoded in `BihLaw.Patterns.Bih0075`,
read as upstream's two figures, are inconsistent at 9 000 000,00 KM. -/
theorem bih0075_figures_inconsistent :
    ¬ (Logic.Figures.law BihLaw.Patterns.Bih0075.classF.toNorm.applies
        BihLaw.Patterns.Bih0075.classG.toNorm.applies BihLaw.Patterns.Bih0075.classF.outcome
        BihLaw.Patterns.Bih0075.classG.outcome "čl. 108 st. 1 tač. f" "čl. 108 st. 1 tač. g").Consistent :=
  classRules_inconsistent _ _ _ BihLaw.Patterns.Bih0075.collide.1 BihLaw.Patterns.Bih0075.collide.2.1
    (by decide)

end LexifinaCompat
