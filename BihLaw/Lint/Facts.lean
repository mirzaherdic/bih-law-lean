/-!
# BihLaw.Lint.Facts

The facts the cross-reference linter (`scripts/lint/run.py`, MH-258) reads from the corpus text, in a form Lean can
compute with. The data itself is generated per act by `scripts/lint/gen_lean.py` into
`BihLaw/Lint/Generated/Facts/*.lean` (one `def act : ActFacts` per act, from its `articles.jsonl`), and each
reported error is a reference (`Ref`) in `BihLaw/Lint/Generated/*.lean`.

Lean checks that the reference cannot be resolved **in these facts**. Whether the facts are the act's text is checked
by reading `articles.jsonl`: the article list and paragraph counts are copied from it by the generator, and each
entry in `findings/lint.json` quotes the citing words verbatim.
-/

namespace BihLaw.Lint

/-- One article of an act: its id as in `articles.jsonl` (`"čl. 17a"`, `"čl. IV.B.7"`), the number of paragraphs it
has as the act numbers them, and whether its whole text is a deletion note ("(brisano)", "(brisan Amandmanom C)"). -/
structure ArticleFact where
  id : String
  paragraphs : Nat
  deleted : Bool
  deriving Repr, DecidableEq

/-- An act of the corpus: its path under `corpus/` (`"rs/zakon-o-radu"`) and every numbered article, in order. -/
structure ActFacts where
  path : String
  articles : List ArticleFact
  deriving Repr

/-- What a reference points to: an article, or a paragraph (1-based) of an article, of the act at `act`. -/
inductive Target where
  | article (act : String) (id : String)
  | paragraph (act : String) (id : String) (n : Nat)
  deriving Repr, DecidableEq

/-- The act a target lies in. -/
def Target.act : Target → String
  | .article a _ => a
  | .paragraph a _ _ => a

/-- The article a target lies in. -/
def Target.id : Target → String
  | .article _ i => i
  | .paragraph _ i _ => i

/-- A reference as printed: the citing act and article, the citing words verbatim, and what they point to. -/
structure Ref where
  act : String
  article : String
  quote : String
  target : Target
  deriving Repr

end BihLaw.Lint
