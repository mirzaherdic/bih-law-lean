# Method: recording a finding

Part of the method (`docs/method.md`). Read whenever an issue adds or changes a finding.
The defect kinds are in `defects.md`.

## Recording a finding

Each finding is one file, `findings/records/BIH-0007.json` (schema checked by `scripts/check_findings.py`). Write it only
through `scripts/findings_store.py`, which validates it first and writes nothing when something is wrong:

```bash
python3 scripts/findings_store.py add new.json              # an object or a list; leave `id` out: it gets a free one
python3 scripts/findings_store.py reserve 5 --issue MH-123  # when the ids are needed before (modules, notes)
python3 scripts/findings_store.py update BIH-0007 change.json   # only the changed fields; null removes one; `-` reads stdin
python3 scripts/findings_store.py withdraw BIH-0007         # only a finding that never was on main
```

Never pick an id by looking for the highest one (other sessions do the same at that moment), and never edit
`findings/findings.json`: it is generated from the records for readers outside, and a hand edit there is refused. A list
(`norms`, `open_terms`) is replaced whole by `update`. Merges, branches from before MH-958 and rollback:
`documentation/findings-storage.md`.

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
  "explanation_bs": "In Bosnian. Optional, but required before the finding goes to a lawyer (CLAUDE.md, Language).",
  "lean": { "module": "BihLaw.Findings.Bih0007", "theorem": "BihLaw.Findings.Bih0007.conflict",
            "cross_check": { "module": "BihLaw.Findings.Bih0007CrossCheck",
                             "theorem": "BihLaw.Findings.Bih0007CrossCheck.conflict", "issue": "MH-130" } },
  "open_terms": [ { "term": "iz opravdanih razloga", "article": "čl. 9 st. 1",
                    "decided_by": "the authority deciding the appeal, under court review",
                    "why": "the law gives no criteria" } ],
  "found_in": "MH-123",
  "found_at": "2026-12-14"
}
```

- `quote`: the original-language words of the article that carry the norm, copied
  exactly from the official text. Short: the operative sentence, not the whole article.
  `scripts/check_findings.py` checks it (MH-371): the act is the one in `corpus/<jurisdiction>/` whose
  `meta.json` title is `act` (and `gazette`, where two share a title), and the quote is verbatim in the
  provision `article` cites, read as `scripts/corpus/check_norms.py` reads norms (whitespace may differ,
  " … " joins pieces in order; a point may be quoted with its paragraph's lead-in; a sub-point or indent,
  "podtač. 5", "alineja 1", is checked against its point; an entry not numbered "čl.", such as "Amandman
  CXXIII", is cited by its name, optionally with a note in brackets). A norm whose act is not in `corpus/`
  or whose provision the reader cannot resolve (a paragraph number printed twice) is listed in the
  finding's `quote_exceptions` (`norm`: its 1-based number, `reason`); its quote must then still be in the
  cited article, and an entry the check no longer needs is reported. A rejected finding on a paragraph a judgment
  emptied ("(ne primjenjuje se)") keeps its quote with such an entry that names the judgment (MH-1152).
- `severity`: `high` if people or authorities cannot comply with both in common cases
  (deadlines, sanctions, rights); `medium` for real but narrow cases; `low` for drafting
  slips with little practical effect.
- `lean` is set by the session that proves the conflict; the finding stays `candidate` until
  `lean.cross_check` is set by the cross-check session (`issue`: that session's issue). `certified`
  needs both; `scripts/check_findings.py` enforces it.
- `kind`: `duty_conflict` or `permission_conflict` for conflicts, `competence` (`conflicts.md`), or a kind of "Defects
  other than conflicts" (`defects.md`) with its `defect` object.
- `open_terms` only when the theorem rests on an `OpenTerm` (`formalizing.md`, "Open terms"); otherwise leave it out.
- `legal_review` only from a lawyer (see "Four separate axes").
- `status: rejected` needs `rejected_reason`. Keep rejected candidates: they stop the next
  session from re-proposing them.

After any change run `python3 scripts/check_all.py --regenerate` so `FINDINGS.md` and the ledger stay current.

## Four separate axes

A finding is described along four axes that do not imply each other:

1. **Kind**: the shape of the defect (`duty_conflict`, `permission_conflict`, `competence`, the kinds of `defects.md`).
2. **Proof status**: `candidate`; proven once (`candidate` with `lean`); `certified` (two independent
   formalizations, `lean.cross_check`); `rejected` (with the reason, a `Settled` theorem where possible). Only kinds
   with a proof predicate get past `candidate`.
3. **Interpretation**: what the result rests on that the text leaves to someone: `open_terms` (a body decides the
   term), a definition defect's `defect.reading`, and readings the text leaves open, written in `explanation`. A certified conflict that rests on an open
   term is a conflict only if the body determines the term so.
4. **Human legal review**: `legal_review` (`reviewer`, `date` `YYYY-MM-DD`, `verdict` `agrees`/`disagrees`/`unsure`,
   `note`), set only by a lawyer who has read the finding, never by an agent session. Certified means proved twice
   from formal versions of the text; it does not mean reviewed, and compiling proves nothing about whether a
   formal version says what the article says.
   Review packets for 20 certified conflicts, and how a lawyer's response is recorded, are in
   `documentation/legal-review/` (MH-658); no finding may be described as reviewed before its response is received.
