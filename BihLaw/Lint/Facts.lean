/-!
# BihLaw.Lint.Facts

The facts the cross-reference linter (`scripts/lint/run.py`, MH-258) reads from the corpus text, in a form Lean can
compute with. The data itself is generated per act by `scripts/lint/gen_lean.py` into
`BihLaw/Lint/Generated/Facts/*.lean` (one `def act : ActFacts` per act, from its `articles.jsonl`), and each
reported error is a reference (`Ref`) in `BihLaw/Lint/Generated/*.lean`.

Lean checks that the reference cannot be resolved **in these facts**. Whether the facts are the act's text is checked
by reading `articles.jsonl`: the article list, paragraph counts and list item labels are copied from it by the
generator, and each entry in `findings/lint.json` quotes the citing words verbatim.
-/

namespace BihLaw.Lint

/-- One article of an act: its id as in `articles.jsonl` (`"čl. 17a"`, `"čl. IV.B.7"`), the number of paragraphs it
has as the act numbers them, and whether it is deleted: its whole text is a deletion note ("(brisano)", "(brisan
Amandmanom C)"), or it is printed without text and its repeal, stated only in a footnote of the source, is recorded in
the act's `meta.json` `repealed` (MH-271: FBiH Constitution čl. IV.B.6, IV.B.8, …). -/
structure ArticleFact where
  id : String
  paragraphs : Nat
  deleted : Bool
  deriving Repr, DecidableEq

/-- The kind of a list item (MH-262): a point (tačka) printed with a number ("1)", "1.", "(1)") or a letter ("a)",
"a.", "(a)"), or an indent (alineja, printed "-", "–", "•"), which is cited by its position. -/
inductive ItemKind where
  | number
  | letter
  | indent
  deriving Repr, DecidableEq

/-- The list items of one paragraph (MH-262): the article, the paragraph (1-based: the `n`-th entry of `paragraphs` in
`articles.jsonl`), the kind of its items and their labels in order ("1", "2", … for numbers; "a", "b", … for letters,
transliterated from Cyrillic; "1", "2", … by position for indents). Only paragraphs whose items are regularly labelled
are listed (numbers 1, 2, 3, …; letters a, b, c, … in alphabet order); in a nested list the items are those of its
top level, the lines in the style of its first item, and the sub-items in other styles are left out (MH-269). A
paragraph with no items or with irregular labels has none. -/
structure ItemList where
  article : String
  paragraph : Nat
  kind : ItemKind
  labels : List String
  deriving Repr

/-- The kinds of item labels one paragraph prints (MH-269): at any level of a list (sub-items included), as lines or
inside its text outside citations ("a)", "(2)"); capital letters count as letters. A paragraph that prints none has
no entry, so a point of a kind not listed for its paragraph is in no list of that paragraph. -/
structure ItemKinds where
  article : String
  paragraph : Nat
  kinds : List ItemKind
  deriving Repr

/-- An act of the corpus: its path under `corpus/` (`"rs/zakon-o-radu"`), every numbered article, in order, the
list items of its paragraphs (in a nested list, its top level, MH-269), and the kinds of item labels each paragraph
prints. -/
structure ActFacts where
  path : String
  articles : List ArticleFact
  items : List ItemList := []
  kinds : List ItemKinds := []
  deriving Repr

/-- What a reference points to: an article, a paragraph (1-based) of an article, or an item of a paragraph (a point
or indent of kind `kind` labelled `label`) of the act at `act`. -/
inductive Target where
  | article (act : String) (id : String)
  | paragraph (act : String) (id : String) (n : Nat)
  | point (act : String) (id : String) (n : Nat) (kind : ItemKind) (label : String)
  deriving Repr, DecidableEq

/-- The act a target lies in. -/
def Target.act : Target → String
  | .article a _ => a
  | .paragraph a _ _ => a
  | .point a _ _ _ _ => a

/-- The article a target lies in. -/
def Target.id : Target → String
  | .article _ i => i
  | .paragraph _ i _ => i
  | .point _ i _ _ _ => i

/-- A reference as printed: the citing act and article, the citing words verbatim, and what they point to. -/
structure Ref where
  act : String
  article : String
  quote : String
  target : Target
  deriving Repr

end BihLaw.Lint
