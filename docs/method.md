# Method: from articles to certified conflicts

The pipeline has five stages. Each stage writes files in this repository, so every
conclusion can be traced back to the official text.

1. **Corpus**: official texts, split into articles (`corpus/`).
2. **Norm extraction**: each article's norms in a structured form (`corpus/<…>/norms.jsonl`).
3. **Candidates**: pairs of norms that may conflict (`findings/findings.json`, status `candidate`).
4. **Formalization**: a Lean theorem proving the conflict between the formal versions
   (`BihLaw/Findings/<Id>.lean`, the finding stays `candidate` with `lean` set), or a rejection with its reason.
5. **Cross-check**: a second formalization made independently, in another session that has not seen the
   first, proves it too (`BihLaw/Findings/<Id>CrossCheck.lean`, status `certified`). See "Cross-check".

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

## Cross-check

A single formalization is the weakest point of the pipeline: two careful formalizations of the same
provision often differ, sometimes because the provision is disputed, often because one of them dropped
or merged a condition (a 2026 study, arXiv 2605.25186, found about half of nine models' formalizations
of the same ten EU provisions not logically equivalent). So a conflict is `certified` only when **two
formalizations made independently** both prove it.

1. **Formalizing session** (a "Certify" issue): formalizes and proves the conflict as above, sets
   `lean` (module and theorem) and leaves the finding `candidate`. It then files one
   "Cross-check: BIH-xxxx, BIH-yyyy" issue for the findings it proved (at most 5 per issue), with
   `python3 scripts/cross_check_issue.py BIH-xxxx BIH-yyyy > body.md` and
   `python3 scripts/queue.py add --title "Cross-check: BIH-xxxx, BIH-yyyy" --body-file body.md`.
   The body gives each finding's one-sentence claim (its title) and the articles it cites, and
   nothing of the first formalization.
2. **Cross-check session** (a fresh session, on that issue): sees the articles' text in `corpus/` and
   the claim, and **not** the first Lean module, the finding's `explanation`/`explanation_bs`, its
   `FINDINGS.md` entry, or the PR and `docs/progress.md` line of the session that proved it. It writes
   its own module `BihLaw/Findings/<Id>CrossCheck.lean` (namespace `BihLaw.Findings.<Id>CrossCheck`,
   imported from `BihLaw/Findings.lean`), following "Formalizing a candidate", and commits it
   **before** opening the first module.
3. **Compare.** Then it opens the first module and compares: both must prove the conflict, and their
   `applies` must cover the same legal conditions (the same scope, definitions, exceptions and
   thresholds, whatever the field names). Every difference, and which reading is right and why, goes
   into the finding's `explanation`. A formalization error found in the first module is fixed there.
4. **Outcome.**
   - Both prove the conflict and no condition either leaves out removes it: set `lean.cross_check`
     (`module`, `theorem`, `issue`) and status `certified`.
   - The second cannot prove the conflict, or shows a condition the first left out that removes it:
     the finding goes back to (or stays) `candidate` with the doubt in `explanation`, or becomes
     `rejected` with the reason. Keep both modules if they still build; `lean` is left set.
   - The two differ on a reading the text leaves open (a real dispute rather than an error): the
     finding stays `candidate`, both readings described in `explanation`.

The twelve findings certified before this rule (MH-260) stay `certified` until their cross-check
(MH-265, MH-266, MH-267). `UNCHECKED` in `scripts/check_findings.py` lists them with those issues;
each cross-check session removes its ids, and the last one removes the list.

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
  "lean": { "module": "BihLaw.Findings.Bih0007", "theorem": "BihLaw.Findings.Bih0007.conflict",
            "cross_check": { "module": "BihLaw.Findings.Bih0007CrossCheck",
                             "theorem": "BihLaw.Findings.Bih0007CrossCheck.conflict", "issue": "MH-130" } },
  "found_in": "MH-123",
  "found_at": "2026-12-14"
}
```

- `quote`: the original-language words of the article that carry the norm, copied
  exactly from the official text. Short: the operative sentence, not the whole article.
- `severity`: `high` if people or authorities cannot comply with both in common cases
  (deadlines, sanctions, rights); `medium` for real but narrow cases; `low` for drafting
  slips with little practical effect.
- `lean` is set by the session that proves the conflict; the finding stays `candidate` until
  `lean.cross_check` is set by the cross-check session (`issue`: that session's issue). `certified`
  needs both; `scripts/check_findings.py` enforces it.
- `status: rejected` needs `rejected_reason`. Keep rejected candidates: they stop the next
  session from re-proposing them.

After any change run `python3 scripts/render_report.py` so `FINDINGS.md` stays current.

## Mechanical errors

Besides conflicts, the project records **mechanical errors**: cross-references whose target does not exist in the
text (MH-258), dates that do not exist, deadlines already past when the act was published and words repeated by
typo (MH-259), modelled on the DVNS Law project. `python3 scripts/lint/run.py` reads every
`corpus/*/*/articles.jsonl` and writes `findings/lint.json`, one entry per error:

| Category | Example |
|---|---|
| `broken_internal_ref` | "člana 312 ovog zakona" where the act has no čl. 312; "stav 4. ovog člana" in an article with three paragraphs |
| `ref_to_deleted` | a reference to an article whose whole text is "(brisano)" / "(brisan Amandmanom C)" |
| `broken_external_ref` | "člana 12. Zakona o …" where that act is in `corpus/` (same legal order, title matched exactly) and has no čl. 12 |
| `impossible_date` | "31. aprila", "30. veljače", "31. априла", "29.02.2019." |
| `expired_at_publication` | "najkasnije do 31. decembra 2019. godine" in an act first published in 2020 |
| `repeated_word` | "u roku od godinu dana dana stupanja na snagu" |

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
- Dates (`scripts/lint/text.py`): digits with a year ("30.06.2016.") or followed by "tekuće/naredne/… godine", and
  month names in Bosnian, Croatian and Serbian, Latin or Cyrillic, in any case form ("decembra", "prosinca",
  "септембром"). February of an unknown year may have 29 days. A date in digits is `probable` (digits can be
  something else); a date with a month name is `certain`.
- Deadlines: only a date with a year after a strong deadline word (najkasnije, najdalje, najduže, zaključno sa,
  u roku do) counts. "do <date>" alone is as often a cut-off ("diplome izdate do 6. aprila 1992. godine") and is
  left out. "do juna 2004" and "do kraja 2019. godine" are read as the last day of the month or year. The
  deadline is compared with the act's **first** publication: `meta.json` `"published": {"issue", "date", "source"}`,
  else a date printed right after the first issue in `"gazette"` ("31/23 (28. 4. 2023)") unless that issue is a
  consolidated text. A provision added by a later amendment was published later still, so a deadline past at the
  first issue was past then too; a deadline in an act with no publication date is counted as unresolved. Add
  `published` (read from the gazette or its act list, never guessed) when a deadline needs it; `fetch_act.py` keeps
  it on a re-fetch, and a recipe that writes `meta.json` itself must write it too (`rs_education.py`).
- Repeated words: the same word twice on one line, one space apart. Roman numerals ("I I"), point labels, "da da"
  (often "da da" = "that (he) gives") and repetitions across a line break are left out. An entry is `probable`
  unless the repetition was read on the gazette page (`GAZETTE_CHECKED` in `text.py`, with where it was read).
- `future_break` (a provision the text says stops applying on a stated date, still cited by another): candidates are
  listed by `run.py --show future` for a reader and never recorded, since whether the citing provision relies on
  the sunset one after that date is a reading, not a mechanical fact.
- The text checks' certificates (`BihLaw/Lint/Text.lean`): `ImpossibleDate` and `ExpiredAtPublication` on the day,
  month, year and publication date read, and `RepeatedWord` on the whole paragraph copied from `articles.jsonl`
  (cut as before ++ word ++ " " ++ word ++ after), each proved by `decide +kernel` through a soundness lemma.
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
