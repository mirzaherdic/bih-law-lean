import BihLaw.Lint.Facts
/-!
# BihLaw.Lint.Core

What a mechanical error is, and the checkers the generated certificates run.

* `Resolves a t`: the target `t` exists in the act whose facts are `a`.
* `Listed a t`: the target can be looked up at all. Always true for articles and paragraphs; for a point or indent
  (MH-262), the cited paragraph has a list of items of that kind (one style, regularly labelled), so that a missing
  label means a missing item and not a list the facts do not record.
* `BrokenRef a r`: `a` are the facts of the act `r` points to, `r`'s target can be looked up there, and it is not
  there (no such article, the article has fewer paragraphs than the one cited, or the paragraph's list has no item
  with that label).
* `RefToDeleted a r`: `r` points to an article of `a` whose whole text is a deletion note.

Each generated theorem is `checkBroken_sound (by decide)` or `checkDeleted_sound (by decide)`: the Boolean checker
runs on the extracted facts in the kernel, and the soundness lemma turns its `true` into the proposition.
-/

namespace BihLaw.Lint

/-- The target exists in act `a`. -/
def Resolves (a : ActFacts) : Target → Prop
  | .article p i => p = a.path ∧ ∃ f ∈ a.articles, f.id = i
  | .paragraph p i n => p = a.path ∧ ∃ f ∈ a.articles, f.id = i ∧ 1 ≤ n ∧ n ≤ f.paragraphs
  | .point p i n k l => p = a.path ∧ ∃ x ∈ a.items, x.article = i ∧ x.paragraph = n ∧ x.kind = k ∧ l ∈ x.labels

/-- The target can be looked up in act `a`: for a point or indent, the cited paragraph lists items of that kind. -/
def Listed (a : ActFacts) : Target → Prop
  | .article _ _ => True
  | .paragraph _ _ _ => True
  | .point _ i n k _ => ∃ x ∈ a.items, x.article = i ∧ x.paragraph = n ∧ x.kind = k

/-- A broken reference: `a` is the act the reference names, the target can be looked up there, and it does not
exist there. -/
def BrokenRef (a : ActFacts) (r : Ref) : Prop :=
  r.target.act = a.path ∧ Listed a r.target ∧ ¬ Resolves a r.target

/-- A reference to a deleted article: the article exists in `a` but its whole text is a deletion note. -/
def RefToDeleted (a : ActFacts) (r : Ref) : Prop :=
  r.target.act = a.path ∧ ∃ f ∈ a.articles, f.id = r.target.id ∧ f.deleted = true

/-- Boolean version of `Resolves`. -/
def resolves (a : ActFacts) : Target → Bool
  | .article p i => p == a.path && a.articles.any (fun f => f.id == i)
  | .paragraph p i n => p == a.path && a.articles.any (fun f => f.id == i && 1 ≤ n && n ≤ f.paragraphs)
  | .point p i n k l => p == a.path &&
      a.items.any (fun x => x.article == i && x.paragraph == n && x.kind == k && x.labels.any (· == l))

/-- Boolean version of `Listed`. -/
def listed (a : ActFacts) : Target → Bool
  | .article _ _ => true
  | .paragraph _ _ _ => true
  | .point _ i n k _ => a.items.any (fun x => x.article == i && x.paragraph == n && x.kind == k)

/-- Boolean check for `BrokenRef`. -/
def checkBroken (a : ActFacts) (r : Ref) : Bool :=
  r.target.act == a.path && listed a r.target && !resolves a r.target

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
  | point p i n k l =>
    obtain ⟨hp, x, hx, hi, hn, hk, hl⟩ := h
    simp only [resolves, Bool.and_eq_true, beq_iff_eq, List.any_eq_true]
    exact ⟨hp, x, hx, ⟨⟨⟨hi, hn⟩, hk⟩, l, hl, rfl⟩⟩

theorem listed_sound (a : ActFacts) (t : Target) (h : listed a t = true) : Listed a t := by
  cases t with
  | article p i => trivial
  | paragraph p i n => trivial
  | point p i n k l =>
    simp only [listed, Bool.and_eq_true, beq_iff_eq, List.any_eq_true] at h
    obtain ⟨x, hx, ⟨hi, hn⟩, hk⟩ := h
    exact ⟨x, hx, hi, hn, hk⟩

/-- Soundness: when the checker says a reference is broken, it is. -/
theorem checkBroken_sound {a : ActFacts} {r : Ref} (h : checkBroken a r = true) : BrokenRef a r := by
  simp only [checkBroken, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true'] at h
  refine ⟨h.1.1, listed_sound a r.target h.1.2, fun hr => ?_⟩
  have := resolves_complete a r.target hr
  rw [h.2] at this
  exact Bool.false_ne_true this

/-- Soundness: when the checker says a reference points to a deleted article, it does. -/
theorem checkDeleted_sound {a : ActFacts} {r : Ref} (h : checkDeleted a r = true) : RefToDeleted a r := by
  simp only [checkDeleted, Bool.and_eq_true, beq_iff_eq, List.any_eq_true] at h
  obtain ⟨hp, f, hf, hi, hd⟩ := h
  exact ⟨hp, f, hf, hi, hd⟩

/-! ## Examples (fictional act)

A fictional act whose čl. 3 st. 2 lists points a) to c) and whose čl. 4 has three indents: point d) and indent 4 are
broken, point b) is not, and a point of a paragraph with no list (st. 1) cannot be certified at all. -/

private def exampleAct : ActFacts where
  path := "example/act"
  articles := [⟨"čl. 3", 2, false⟩, ⟨"čl. 4", 1, false⟩]
  items := [⟨"čl. 3", 2, .letter, ["a", "b", "c"]⟩, ⟨"čl. 4", 1, .indent, ["1", "2", "3"]⟩]

example : BrokenRef exampleAct
    { act := "example/act", article := "čl. 5", quote := "stava 2. tačka d) člana 3. ovog zakona",
      target := .point "example/act" "čl. 3" 2 .letter "d" } :=
  checkBroken_sound (by decide +kernel)

example : BrokenRef exampleAct
    { act := "example/act", article := "čl. 5", quote := "člana 4. alineja 4. ovog zakona",
      target := .point "example/act" "čl. 4" 1 .indent "4" } :=
  checkBroken_sound (by decide +kernel)

example : ¬ BrokenRef exampleAct
    { act := "example/act", article := "čl. 5", quote := "stava 2. tačka b) člana 3. ovog zakona",
      target := .point "example/act" "čl. 3" 2 .letter "b" } :=
  fun h => h.2.2 ⟨rfl, _, List.mem_cons_self _ _, rfl, rfl, rfl, by decide⟩

example : ¬ BrokenRef exampleAct
    { act := "example/act", article := "čl. 5", quote := "stava 1. tačka d) člana 3. ovog zakona",
      target := .point "example/act" "čl. 3" 1 .letter "d" } := by
  intro ⟨_, ⟨x, hx, _, hn, _⟩, _⟩
  simp only [exampleAct, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hx
  rcases hx with rfl | rfl <;> simp_all

end BihLaw.Lint
