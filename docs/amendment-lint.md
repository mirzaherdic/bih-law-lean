# Amendment regression lint (pilot, MH-353)

What does an amendment do to an act's mechanical defects? `scripts/lint/amendment.py` lints the act's text before
and after the amendment in one run, with the same parser, and compares the two defect lists. It builds on
`scripts/corpus/amend.py` (edits) and `scripts/lint/run.py` (the linter); it is no new parser, and it writes nothing
to `corpus/` or `findings/`.

```bash
# looking back: an amendment already consolidated in corpus/ by amend.py
python3 scripts/lint/amendment.py fbih/zakon-o-koncesijama --pilot scripts/lint/pilots/fbih-zakon-o-koncesijama.json
# looking ahead: a draft written as amend.py edits, applied to the act as it stands (here a fictional act)
python3 scripts/lint/amendment.py --base scripts/lint/fixtures/amendment/articles.jsonl \
    --meta scripts/lint/fixtures/amendment/meta.json --edits scripts/lint/fixtures/amendment/edits-stale.json
```

`--json OUT` writes the report as JSON too. Tests: `python3 -m unittest scripts/lint/test_amendment.py` (in CI with
the linter tests).

## What it does

1. **Two texts.** Looking back, the text before is rebuilt by undoing the act's edits, last first
   (`amend.invert`): a `replace` (back from its new to its old text, which must occur exactly as often as the edit
   says, so older text is never taken for it), an `insert_paragraph`, an `insert_article`. Edits that do not record
   what they replaced (`replace_paragraph`, `replace_article`, `delete_paragraph`, `set_title`, a `replace` that
   deletes) cannot be undone; for those acts the text before must be read from its gazette. The edits are then
   applied again to the rebuilt text, which must give `corpus/` back word for word. Looking ahead, the text before
   is the act as given and the text after is it with the edits applied.
2. **Instructions hit their targets.** Every edit applies exactly as written (`amend.apply`: the article, paragraph
   and words it names exist, `expect` matches, `count` is right), or the run stops naming the edit: "amendment
   instruction misses its target: edit 1 (Nacrt čl. 1, delete_paragraph): no article 'čl. 9'".
3. **Both texts linted** by `run.py` against the rest of `corpus/` (so references to other acts resolve as now), with
   the acts of the same legal order that cite this one (their references into it).
4. **Compared** by the identity (category, citing act, citing article, target, quote), then without the quote:
   - *new*: only after; *stale* when the citing article was not edited (the amendment broke a reference it did not
     touch), *in edited text* otherwise; each lists the edits that changed the citing or the cited article;
   - *persisting*, *resolved*; *unresolved chains* (references the linter cannot anchor, not defects) by count;
   - `shifted_ref` (probable, new): a reference printed alike before and after to "st. N" of an article whose
     paragraph N before is, word for word (a printed "(N)" ignored), paragraph M ≠ N after. It still resolves, so the
     existence lint cannot see it. Paragraphs only: points and indents are not followed.
   Both texts go through one parser in one run, so a difference is a difference of text, never of the parser.
   Looking back, the defects after are also compared with `findings/lint.json`; a difference there is parser or
   corpus drift since the entries were recorded, listed apart, never counted as a legislative fix.
5. **Dates.** A defect list belongs to a text, not to a day. `--pilot` gives the base act's and the amendment's
   publication, entry into force and start of application, each with its evidence (read, or reckoned as
   `BihLaw/Temporal.lean` reckons 'osmog dana od dana objavljivanja'); a date not given is printed as unknown and
   nothing is assumed (an open term, as in `Temporal.lean`).

## Pilot: FBiH Zakon o koncesijama 40/02 and the Zakon o dopunama 61/06

Chosen because its recipe (`scripts/corpus/amendments/fbih-zakon-o-koncesijama.json`, 6 edits) undoes exactly: 4
inserted paragraphs and 2 replacements. The rebuilt 40/02 text was compared with the official source itself: the
Government of FBiH register's copy of 40/02 (fbihvlada.gov.ba, 2002/zakoni/37_bos.htm), fetched on 2026-12-16 and
split by `scripts/corpus/procurement.py`'s own steps without the amendment: identical, all 41 articles. The 61/06
dates were read in its register copy (2006/zakoni/41bos.htm, čl. 6: in force 'narednog dana od dana objavljivanja').

Result (2026-12-16): 0 defects before, 0 after; nothing new, persisting or resolved, no shifted reference. Two new
unresolved chains, both in text 61/06 inserted, with no 'ovog Zakona' after them: čl. 9 st. 4 'članu 10. st. 4., 5.
i 7' and čl. 21 st. 1 '… predviđenim članom 5. stav 4.'. Read by hand as this act, both resolve: čl. 10 has seven
paragraphs and čl. 5 four after 61/06. 61/06 also renumbers the indents of čl. 21 st. 1 ('Dosadašnje alineje 3., 4.,
5. i 6. … postaju alineje 4., 5., 6. i 7.'); no provision of the act, and no other FBiH act in `corpus/`, cites
čl. 21, so the renumbering leaves no stale reference (checked by hand: the tool does not follow indents). No finding
or lint entry changed.

## Fixture

`scripts/lint/fixtures/amendment/` is a fictional act (no legal text) with one defect of its own (čl. 1 cites a
čl. 12 that does not exist) and two drafts:

- `edits-stale.json` inserts a paragraph in čl. 2 after st. 1, deletes čl. 4 ('(brisano)') and deletes čl. 6 st. 2.
  New, all stale: `shifted_ref` čl. 3 → čl. 2 st. 3 (now st. 4), `ref_to_deleted` čl. 5 → čl. 4,
  `broken_internal_ref` čl. 7 → čl. 6 st. 2; persisting: čl. 1 → čl. 12.
- `edits-fixed.json` makes the same changes and corrects the three references (čl. 3 'stav 4.', čl. 5 'člana 3.',
  čl. 7 deleted): nothing new; čl. 1 → čl. 12 persists.

## Limits

- Mechanical only: a reference that resolves can be wrong in meaning; a "resolved" defect is only gone from the
  text. No legal conclusion follows from the report alone, and norms (`norms.jsonl`) are not re-extracted: a search
  for defined norms on the text after is not part of the pilot.
- Undoing needs edits that record what they replaced; most recipes contain at least one that does not.
- Points and indents are not followed for `shifted_ref`; an amending act's own renumbering clauses ('postaju
  alineje …', 'dosadašnji stav 3. postaje stav 4.') are not read.
- Expiry checks (`expired_at_publication`) use the act's first publication for both texts; text an amendment inserts
  should be dated by the amendment's publication.
- An article renumbered by an amendment cannot be written as an `amend.py` edit yet; deletion can.

## Next steps for drafts (prospective bill linting)

A draft amending law (parliament sites publish them, e.g. RS 'javna rasprava' texts) must first be written as
`amend.py` edits: `scripts/corpus/gazette_diff.py` proposes `replace` edits from an amending text, and its
instructions ('briše se', 'dodaje se novi stav', 'postaje') name the rest. Then the looking-ahead form reports what
the draft would break before it is adopted. Filed as a follow-up: one draft of an act in `corpus/`, its edits
written and checked, and the report kept.
