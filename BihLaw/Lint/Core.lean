import BihLaw.Lint.Facts
/-!
# BihLaw.Lint.Core

What a mechanical error is, and the checkers the generated certificates run.

* `Resolves a t`: the target `t` exists in the act whose facts are `a`.
* `Listed a t`: the target can be looked up at all. Always true for articles and paragraphs; for a point or indent
  (MH-262), the cited paragraph has a list of items of that kind (regularly labelled; the top level of a nested list),
  so that a missing label means a missing item and not a list the facts do not record, or it prints no item of that
  kind at all (`Unlisted`, MH-269), so that every label of that kind is missing.
* `BrokenRef a r`: `a` are the facts of the act `r` points to, `r`'s target can be looked up there, and it is not
  there (no such article, the article has fewer paragraphs than the one cited, or the paragraph's list has no item
  with that label).
* `RefToDeleted a r`: `r` points to an article of `a` whose whole text is a deletion note, or that is printed without
  text and recorded as repealed by a footnote of the source (`meta.json` `repealed`, MH-271).

Each generated theorem is `checkBroken_sound (by decide)` or `checkDeleted_sound (by decide)`: the Boolean checker
runs on the extracted facts in the kernel, and the soundness lemma turns its `true` into the proposition.
-/

namespace BihLaw.Lint

/-- The target exists in act `a`. -/
def Resolves (a : ActFacts) : Target → Prop
  | .article p i => p = a.path ∧ ∃ f ∈ a.articles, f.id = i
  | .paragraph p i n => p = a.path ∧ ∃ f ∈ a.articles, f.id = i ∧ 1 ≤ n ∧ n ≤ f.paragraphs
  | .point p i n k l => p = a.path ∧ ∃ x ∈ a.items, x.article = i ∧ x.paragraph = n ∧ x.kind = k ∧ l ∈ x.labels

/-- The cited paragraph exists and prints no item label of the cited kind at any level, as a line or in its text
(MH-269): "stava (2) tačke d) i e)" where st. 2 is one sentence, or "tačka b)" in a paragraph numbered 1) to 8). -/
def Unlisted (a : ActFacts) : Target → Prop
  | .point _ i n k _ => (∃ f ∈ a.articles, f.id = i ∧ 1 ≤ n ∧ n ≤ f.paragraphs) ∧
      ∀ x ∈ a.kinds, x.article = i → x.paragraph = n → k ∉ x.kinds
  | _ => False

/-- The target can be looked up in act `a`: for a point or indent, the cited paragraph lists items of that kind, or
it prints no item of that kind at all (`Unlisted`, MH-269), so that no label of that kind is there. -/
def Listed (a : ActFacts) : Target → Prop
  | .article _ _ => True
  | .paragraph _ _ _ => True
  | .point p i n k l => (∃ x ∈ a.items, x.article = i ∧ x.paragraph = n ∧ x.kind = k) ∨ Unlisted a (.point p i n k l)

/-- The facts agree with themselves: the kind of every list in `items` is among the kinds its paragraph prints. The
generated facts of each act prove it (`consistent`), so `Unlisted` rules out every label (`not_resolves_of_unlisted`).
-/
def Consistent (a : ActFacts) : Prop :=
  ∀ x ∈ a.items, ∃ y ∈ a.kinds, y.article = x.article ∧ y.paragraph = x.paragraph ∧ x.kind ∈ y.kinds

/-- A broken reference: `a` is the act the reference names, the target can be looked up there, and it does not
exist there. -/
def BrokenRef (a : ActFacts) (r : Ref) : Prop :=
  r.target.act = a.path ∧ Listed a r.target ∧ ¬ Resolves a r.target

/-- A reference to a deleted article: the article exists in `a` but is deleted (its whole text is a deletion note, or
it has no text and `meta.json` `repealed` records the footnote repealing it, MH-271). -/
def RefToDeleted (a : ActFacts) (r : Ref) : Prop :=
  r.target.act = a.path ∧ ∃ f ∈ a.articles, f.id = r.target.id ∧ f.deleted = true

/-- Boolean version of `Resolves`. -/
def resolves (a : ActFacts) : Target → Bool
  | .article p i => p == a.path && a.articles.any (fun f => f.id == i)
  | .paragraph p i n => p == a.path && a.articles.any (fun f => f.id == i && 1 ≤ n && n ≤ f.paragraphs)
  | .point p i n k l => p == a.path &&
      a.items.any (fun x => x.article == i && x.paragraph == n && x.kind == k && x.labels.any (· == l))

/-- Boolean version of `Unlisted`. -/
def unlisted (a : ActFacts) : Target → Bool
  | .point _ i n k _ => a.articles.any (fun f => f.id == i && 1 ≤ n && n ≤ f.paragraphs) &&
      a.kinds.all (fun x => !(x.article == i && x.paragraph == n) || !x.kinds.any (· == k))
  | _ => false

/-- Boolean version of `Listed`. -/
def listed (a : ActFacts) : Target → Bool
  | .article _ _ => true
  | .paragraph _ _ _ => true
  | .point p i n k l => a.items.any (fun x => x.article == i && x.paragraph == n && x.kind == k) ||
      unlisted a (.point p i n k l)

/-- Boolean version of `Consistent`. -/
def checkConsistent (a : ActFacts) : Bool :=
  a.items.all (fun x => a.kinds.any (fun y => y.article == x.article && y.paragraph == x.paragraph &&
    y.kinds.any (· == x.kind)))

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

theorem unlisted_sound (a : ActFacts) (t : Target) (h : unlisted a t = true) : Unlisted a t := by
  cases t with
  | article p i => simp [unlisted] at h
  | paragraph p i n => simp [unlisted] at h
  | point p i n k l =>
    simp only [unlisted, Bool.and_eq_true, beq_iff_eq, List.any_eq_true, List.all_eq_true, decide_eq_true_eq,
      Bool.or_eq_true, Bool.not_eq_true'] at h
    obtain ⟨⟨f, hf, ⟨hi, h1⟩, h2⟩, hall⟩ := h
    refine ⟨⟨f, hf, hi, h1, h2⟩, fun x hx hxi hxn hk => ?_⟩
    rcases hall x hx with hne | hno
    · simp [hxi, hxn] at hne
    · have : x.kinds.any (· == k) = true := List.any_eq_true.mpr ⟨k, hk, beq_self_eq_true k⟩
      rw [hno] at this
      exact Bool.false_ne_true this

theorem listed_sound (a : ActFacts) (t : Target) (h : listed a t = true) : Listed a t := by
  cases t with
  | article p i => trivial
  | paragraph p i n => trivial
  | point p i n k l =>
    simp only [listed, Bool.or_eq_true] at h
    rcases h with h | h
    · simp only [Bool.and_eq_true, beq_iff_eq, List.any_eq_true] at h
      obtain ⟨x, hx, ⟨hi, hn⟩, hk⟩ := h
      exact Or.inl ⟨x, hx, hi, hn, hk⟩
    · exact Or.inr (unlisted_sound a _ h)

/-- Soundness of the consistency check. -/
theorem checkConsistent_sound {a : ActFacts} (h : checkConsistent a = true) : Consistent a := by
  simp only [checkConsistent, List.all_eq_true, List.any_eq_true, Bool.and_eq_true, beq_iff_eq] at h
  intro x hx
  obtain ⟨y, hy, ⟨hi, hn⟩, k, hk, hkx⟩ := h x hx
  exact ⟨y, hy, hi, hn, hkx ▸ hk⟩

/-- In consistent facts, a point of a paragraph that prints no item of its kind does not exist, whatever its label. -/
theorem not_resolves_of_unlisted {a : ActFacts} {t : Target} (hc : Consistent a) (h : Unlisted a t) :
    ¬ Resolves a t := by
  cases t with
  | article p i => exact h.elim
  | paragraph p i n => exact h.elim
  | point p i n k l =>
    intro ⟨_, x, hx, hi, hn, hk, _⟩
    obtain ⟨y, hy, hyi, hyn, hyk⟩ := hc x hx
    exact h.2 y hy (hyi.trans hi) (hyn.trans hn) (hk ▸ hyk)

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

A fictional act whose čl. 3 st. 2 lists points a) to c), whose čl. 4 has three indents, and whose čl. 6 lists points
1) to 2) with lettered sub-points under 1): point d) and indent 4 are broken, point b) is not. St. 1 of čl. 3 prints
no items, so any point of it is broken (MH-269); so is a lettered point of čl. 5, which prints numbered points
only. A lettered point of čl. 6 cannot be certified: its paragraph prints letters, in
the sub-points, and the facts record no list of them. -/

private def exampleAct : ActFacts where
  path := "example/act"
  articles := [⟨"čl. 3", 2, false⟩, ⟨"čl. 4", 1, false⟩, ⟨"čl. 5", 1, false⟩, ⟨"čl. 6", 1, false⟩]
  items := [⟨"čl. 3", 2, .letter, ["a", "b", "c"]⟩, ⟨"čl. 4", 1, .indent, ["1", "2", "3"]⟩,
            ⟨"čl. 5", 1, .number, ["1", "2", "3"]⟩, ⟨"čl. 6", 1, .number, ["1", "2"]⟩]
  kinds := [⟨"čl. 3", 2, [.letter]⟩, ⟨"čl. 4", 1, [.indent]⟩, ⟨"čl. 5", 1, [.number]⟩,
            ⟨"čl. 6", 1, [.number, .letter]⟩]

example : Consistent exampleAct := checkConsistent_sound (by decide +kernel)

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

example : BrokenRef exampleAct
    { act := "example/act", article := "čl. 4", quote := "stava 1. tačka a) člana 3. ovog zakona",
      target := .point "example/act" "čl. 3" 1 .letter "a" } :=
  checkBroken_sound (by decide +kernel)

example : BrokenRef exampleAct
    { act := "example/act", article := "čl. 4", quote := "člana 5. tačka b) ovog zakona",
      target := .point "example/act" "čl. 5" 1 .letter "b" } :=
  checkBroken_sound (by decide +kernel)

example : ¬ BrokenRef exampleAct
    { act := "example/act", article := "čl. 4", quote := "člana 6. tačka b) ovog zakona",
      target := .point "example/act" "čl. 6" 1 .letter "b" } := by
  intro ⟨_, hl, _⟩
  rcases hl with ⟨x, hx, _, hn, hk⟩ | ⟨_, hno⟩
  · simp only [exampleAct, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hx
    rcases hx with rfl | rfl | rfl | rfl <;> simp_all
  · exact hno ⟨"čl. 6", 1, [.number, .letter]⟩ (by simp [exampleAct]) rfl rfl (by decide)

end BihLaw.Lint
