# Method: from articles to certified conflicts

The pipeline has four stages. Each stage writes files in this repository, so every
conclusion can be traced back to the official text.

1. **Corpus**: official texts, split into articles (`corpus/`).
2. **Norm extraction**: each article's norms in a structured form (`corpus/<…>/norms.jsonl`).
3. **Candidates**: pairs of norms that may conflict (`findings/findings.json`, status `candidate`).
4. **Certification**: a Lean theorem proving the conflict between the formal versions
   (`BihLaw/Findings/*.lean`, status `certified`), or a rejection with its reason.

## What counts as a conflict

A conflict needs **one situation governed by both norms** in which **no conduct honours both**
(`DutyConflict`), or in which one norm **allows** what the other **forbids** (`PermissionConflict`).

Look for:

| Scope | Example |
|---|---|
| `intra_act` | Art. 12 gives 8 days to appeal, Art. 40 of the same law gives 15 for the same decisions. |
| `amendment` | An amendment changes a deadline in one article but leaves a cross-reference fixing the old one. |
| `law_vs_bylaw` | A rulebook requires a document the law it implements says may not be required. |
| `law_vs_law` | Two laws of the same legal order regulate the same situation differently, neither saying which prevails. |
| `entity_vs_state` | An entity law regulates a matter the state law governs, in a way the state law forbids. |
| `cross_jurisdiction` | Only where both norms really govern the same situation (e.g. a state law that binds entity bodies). |

These are **not** conflicts:

- FBiH and RS (or two cantons) regulating the same matter differently. They are separate
  legal orders; a difference is a divergence, not a contradiction. Record nothing.
- A special rule that expressly or by settled principle overrides a general one
  (*lex specialis*), or a later rule that expressly repeals an earlier one. Note the
  override rule in the candidate and reject it, unless the override itself is unclear.
- Norms whose situations cannot overlap once both are read in full (definitions, scope
  articles, transitional provisions). Read the definitions and scope articles first.

`competence` findings (a body regulating outside its constitutional competence) cannot be
proved in this framework. Record them as `candidate` with kind `competence`, never `certified`.

## Formalizing a candidate

One module per finding: `BihLaw/Findings/Bih0007.lean` for `BIH-0007`, namespace
`BihLaw.Findings.Bih0007`, imported from `BihLaw/Findings.lean`.

1. Choose the smallest situation type `S` and conduct type `C` that captures both norms.
   Use `structure`s with `Bool`/`Nat` fields named after the articles' own terms.
2. Write each norm as a `Duty` or `Permission` with its `Source` (exact act title, gazette
   numbers of the consolidated version you read, article and paragraph).
3. `applies` must encode **every** condition of the article, including scope and
   definitions it relies on. Leaving a condition out is the most common way to invent a
   conflict. Write a doc comment above each norm quoting the conditions you encoded.
4. Prove the theorem: `fixes_conflict` for two different fixed values, otherwise a
   witness situation and a short proof (`omega`, `decide`, `simp`). No `sorry`, no `axiom`.
5. Above the theorem, a doc comment in English: the witness situation in words, and why it
   falls under both articles.

## Recording a finding

`findings/findings.json` holds one object per finding (schema checked by
`scripts/check_findings.py`):

```json
{
  "id": "BIH-0007",
  "title": "Appeal deadline: 8 days in Art. 12 vs 15 days in Art. 40",
  "kind": "duty_conflict",
  "scope": "intra_act",
  "status": "certified",
  "severity": "medium",
  "norms": [
    { "jurisdiction": "fbih", "rank": "law", "act": "Zakon o …", "gazette": "Službene novine FBiH 2/98, 48/99",
      "article": "čl. 12 st. 1", "url": "https://…", "quote": "Rok za žalbu je osam dana …" }
  ],
  "explanation": "Plain English: who is affected, what each article requires, why both cannot be followed.",
  "explanation_bs": "Optional, in Bosnian.",
  "lean": { "module": "BihLaw.Findings.Bih0007", "theorem": "BihLaw.Findings.Bih0007.conflict" },
  "found_in": "MH-123",
  "found_at": "2026-12-14"
}
```

- `quote`: the original-language words of the article that carry the norm, copied
  exactly from the official text. Short: the operative sentence, not the whole article.
- `severity`: `high` if people or authorities cannot comply with both in common cases
  (deadlines, sanctions, rights); `medium` for real but narrow cases; `low` for drafting
  slips with little practical effect.
- `status: rejected` needs `rejected_reason`. Keep rejected candidates: they stop the next
  session from re-proposing them.

After any change run `python3 scripts/render_report.py` so `FINDINGS.md` stays current.

## Mechanical errors

Besides conflicts, the project records **mechanical errors**: cross-references whose target does not exist in the
text (MH-258, modelled on the DVNS Law project). `python3 scripts/lint/run.py` reads every
`corpus/*/*/articles.jsonl` and writes `findings/lint.json`, one entry per error:

| Category | Example |
|---|---|
| `broken_internal_ref` | "člana 312 ovog zakona" where the act has no čl. 312; "stav 4. ovog člana" in an article with three paragraphs |
| `ref_to_deleted` | a reference to an article whose whole text is "(brisano)" / "(brisan Amandmanom C)" |
| `broken_external_ref` | "člana 12. Zakona o …" where that act is in `corpus/` (same legal order, title matched exactly) and has no čl. 12 |

- A reference is resolved only when its chain ends in an anchor: "ovog člana", "ovog zakona" (the noun must name
  the act's own kind: zakona, statuta, ustava, pravilnika, uredbe, odluke, uputstva, protokola), the exact title of
  another corpus act, or a parenthesis holding nothing but the chain ("(član 49. stav 2.)", as penal provisions
  cite; read as this act and marked `probable`). Everything else is counted as unresolved and never reported.
- Articles and paragraphs are checked; points (tačka) and indents (alineja) are parsed but not yet checked.
- Paragraphs are counted as the act numbers them. Where an article's paragraphs are not all numbered, the count is
  the largest any reading of the printed text gives, and the entry is `probable`; so is an entry whose provision
  our own consolidation (`scripts/corpus/amend.py`) edited.
- Each entry has a Lean certificate: `scripts/lint/gen_lean.py` copies each cited act's article list and paragraph
  counts into `BihLaw/Lint/Generated/Facts/`, and writes one theorem per entry (`BrokenRef` or `RefToDeleted`,
  defined in `BihLaw/Lint/Core.lean`) proved by `decide +kernel` through a soundness lemma. `lake build` checks
  them all; `scripts/check_findings.py` checks that each entry's quote is verbatim and its theorem exists.
- A mechanical error is not a conflict and gets no `BIH-` id. If a wrong reference also makes two norms collide,
  record that as a finding as usual.
- After ingesting or re-consolidating acts, run `python3 scripts/lint/run.py --issue MH-<n> <jurisdiction>/<slug> …`
  on them, read every new entry against `articles.jsonl`, and commit `findings/lint.json`, the generated Lean files
  and `FINDINGS.md`. Ids of entries already recorded are kept.

## Honesty rules

- Never cite an act, article or gazette you have not read in the corpus. If the text is
  not available, the candidate waits; it is not guessed.
- Prefer the official consolidated text. When only the original plus amendments exist,
  apply the amendments yourself and say so in the finding's `explanation`.
- When unsure whether situations overlap, the finding stays `candidate` with the doubt
  written in `explanation`. A wrong certified finding costs more than a missed one.
