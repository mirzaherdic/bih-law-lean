import BihLaw.Lint.Facts
/-!
# BihLaw.Lint.Core

What a mechanical error is, and the checkers the generated certificates run.

* `Resolves a t`: the target `t` exists in the act whose facts are `a`.
* `BrokenRef a r`: `a` are the facts of the act `r` points to, and `r`'s target is not there
  (no such article, or the article has fewer paragraphs than the one cited).
* `RefToDeleted a r`: `r` points to an article of `a` whose whole text is a deletion note.

Each generated theorem is `checkBroken_sound (by decide)` or `checkDeleted_sound (by decide)`: the Boolean checker
runs on the extracted facts in the kernel, and the soundness lemma turns its `true` into the proposition.
-/

namespace BihLaw.Lint

/-- The target exists in act `a`. -/
def Resolves (a : ActFacts) : Target → Prop
  | .article p i => p = a.path ∧ ∃ f ∈ a.articles, f.id = i
  | .paragraph p i n => p = a.path ∧ ∃ f ∈ a.articles, f.id = i ∧ 1 ≤ n ∧ n ≤ f.paragraphs

/-- A broken reference: `a` is the act the reference names, and its target does not exist there. -/
def BrokenRef (a : ActFacts) (r : Ref) : Prop :=
  r.target.act = a.path ∧ ¬ Resolves a r.target

/-- A reference to a deleted article: the article exists in `a` but its whole text is a deletion note. -/
def RefToDeleted (a : ActFacts) (r : Ref) : Prop :=
  r.target.act = a.path ∧ ∃ f ∈ a.articles, f.id = r.target.id ∧ f.deleted = true

/-- Boolean version of `Resolves`. -/
def resolves (a : ActFacts) : Target → Bool
  | .article p i => p == a.path && a.articles.any (fun f => f.id == i)
  | .paragraph p i n => p == a.path && a.articles.any (fun f => f.id == i && 1 ≤ n && n ≤ f.paragraphs)

/-- Boolean check for `BrokenRef`. -/
def checkBroken (a : ActFacts) (r : Ref) : Bool :=
  r.target.act == a.path && !resolves a r.target

/-- Boolean check for `RefToDeleted`. -/
def checkDeleted (a : ActFacts) (r : Ref) : Bool :=
  r.target.act == a.path && a.articles.any (fun f => f.id == r.target.id && f.deleted)

theorem resolves_complete (a : ActFacts) (t : Target) (h : Resolves a t) : resolves a t = true := by
  cases t with
  | article p i =>
    obtain ⟨hp, f, hf, hi⟩ := h
    simp only [resolves, Bool.and_eq_true, beq_iff_eq, List.any_eq_true]
    exact ⟨hp, f, hf, hi⟩
  | paragraph p i n =>
    obtain ⟨hp, f, hf, hi, h1, h2⟩ := h
    simp only [resolves, Bool.and_eq_true, beq_iff_eq, List.any_eq_true, decide_eq_true_eq]
    exact ⟨hp, f, hf, ⟨⟨hi, h1⟩, h2⟩⟩

/-- Soundness: when the checker says a reference is broken, it is. -/
theorem checkBroken_sound {a : ActFacts} {r : Ref} (h : checkBroken a r = true) : BrokenRef a r := by
  simp only [checkBroken, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true'] at h
  refine ⟨h.1, fun hr => ?_⟩
  have := resolves_complete a r.target hr
  rw [h.2] at this
  exact Bool.false_ne_true this

/-- Soundness: when the checker says a reference points to a deleted article, it does. -/
theorem checkDeleted_sound {a : ActFacts} {r : Ref} (h : checkDeleted a r = true) : RefToDeleted a r := by
  simp only [checkDeleted, Bool.and_eq_true, beq_iff_eq, List.any_eq_true] at h
  obtain ⟨hp, f, hf, hi, hd⟩ := h
  exact ⟨hp, f, hf, hi, hd⟩

end BihLaw.Lint
