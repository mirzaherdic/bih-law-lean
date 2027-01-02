# Amendment regression lint (pilot MH-353; points, indents, renumbering clauses and a draft MH-365)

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
# looking ahead at a real bill (MH-365, below)
python3 scripts/lint/amendment.py \
    --base corpus/state/zakon-o-radu-u-institucijama-bosne-i-hercegovine/articles.jsonl \
    --meta corpus/state/zakon-o-radu-u-institucijama-bosne-i-hercegovine/meta.json \
    --edits scripts/lint/drafts/state-zakon-o-radu-u-institucijama-bosne-i-hercegovine-prijedlog-2026.json \
    --pilot scripts/lint/pilots/state-zakon-o-radu-u-institucijama-bosne-i-hercegovine-prijedlog-2026.json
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
     paragraph N before is, word for word (a printed "(N)" or "N." ignored), paragraph M ≠ N after. It still
     resolves, so the existence lint cannot see it. Points and indents too (MH-365): a reference to "st. N tačka L"
     or "alineja L" of a paragraph whose lead-in (its first line) the amendment kept, whose item L before is, word for
     word, item M ≠ L after. An item is compared without its label and without its closing ";", ".", "," or a
     trailing "i" / "ili" / "te", which an amendment that adds an item after it changes. Only lists the linter
     reads as regular (`run.py` `items_of`: a, b, c, … or 1, 2, 3, …, indents by position) are followed; the linter
     records each point and indent it resolves (`Linter.item_refs`).
   - *references followed*: how many references into the edited articles resolved, before and after, to a paragraph
     and to a point or indent; "nothing new" means something only when this is not zero.
   Both texts go through one parser in one run, so a difference is a difference of text, never of the parser.
   Looking back, the defects after are also compared with `findings/lint.json`; a difference there is parser or
   corpus drift since the entries were recorded, listed apart, never counted as a legislative fix.
5. **Renumbering clauses** (MH-365). An amending act usually states the shift itself: "Dosadašnji st. 3., 4. i 5.
   postaju st. 4., 5. i 6.", "Dosadašnja tačka l) postaje tačka m)", "Dosadašnje alineje 3. i 4. postaju alineje 4.
   i 5.". It is written as data on the edit that carries it out, a note `amend.py` does not apply (the printed
   numbers are changed by `replace` edits of their own):

   ```json
   "renumber": {"clause": "Dosadašnja tačka l) postaje tačka m).", "unit": "point", "paragraph": 3,
                "from": ["l"], "to": ["m"]}
   ```

   (`unit` is `paragraph`, `point` or `indent`; `paragraph` is the paragraph's number before the amendment, not
   needed for paragraphs or for an article of one paragraph; `article` defaults to the edit's; a list of notes is
   allowed.) The tool computes where each unit's text before the amendment is after it, word for word, and says for
   each clause *agrees*, *does not agree* (the text is at another number: "2 → 4: the text of 2 before is 3 after,
   not 4"), or *cannot be checked* (the text is gone or changed). Shifts in edited articles that no clause states are
   listed apart, as facts: whether a drafter had to state them is not decided here.
6. **Dates.** A defect list belongs to a text, not to a day. `--pilot` gives the base act's and the amendment's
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
paragraphs and čl. 5 four after 61/06. 61/06 also renumbers the indents of čl. 21 st. 1; no provision of the act, and
no other FBiH act in `corpus/`, cites čl. 21, so the renumbering leaves no stale reference (checked by hand in MH-353).
Since MH-365 the tool follows indents and reads the clause, recorded on the recipe's edit for 61/06 čl. 5 as read in
the register copy ('Dosadašnje alineje 3., 4., 5. i 6. u članu 21. u stavu 1. postaju alineje 4., 5., 6. i 7.'): it
agrees with the computed shift (re-run 2026-12-16). No finding or lint entry changed.

## Draft: Prijedlog zakona o izmjenama i dopunama Zakona o radu u institucijama BiH (MH-365)

**The draft.** The Council of Ministers' bill amending the state Zakon o radu u institucijama Bosne i Hercegovine
(15 articles), read on the Parliamentary Assembly's site on 2026-12-16: parlament.ba `olaw/OLawDetails?lawId=137684`,
document 'b Tehnicke ispravke zakona.pdf' (Council of Ministers' letter of 9.3.2026 with the text corrected in its
čl. 6, which now inserts čl. 16a, 16b and 16c). Its status on that page: Predstavnički dom 'Usvojen', 41. sjednica,
22.7.2026; Dom naroda 'Procedura'; final status 'Procedura'. So it is a bill, not a law; amendments tabled in the
Predstavnički dom ('Amandmani-SDP', 'Amandman - Miroslav Vujicic') were not read, and the text the House adopted may
differ from the proposal used here. Chosen because its base act is in `corpus/` as it stands (88/23, the parlament.ba
consolidation of June 2025; the gazette's act lists show no later amending act, `meta.json`) and because it carries
two renumbering clauses, one for paragraphs and one for points. A shorter bill on the same act (Rejhana Dervišević's,
`lawId=135032`, adopted by the Predstavnički dom 15.10.2025) has points but no renumbering clause.

**Edits.** `scripts/lint/drafts/state-zakon-o-radu-u-institucijama-bosne-i-hercegovine-prijedlog-2026.json`, 20
edits, one or more per article of the bill (čl. 15, entry into force, is no edit): three insertions of words or
points by `replace`, two inserted paragraphs (čl. 1 st. 3, čl. 6 st. 2), four inserted articles (13a, 16a, 16b, 16c),
seven articles replaced (30, 36, 37, 43, 100, 102 and point d of čl. 2 by `replace`), two deletions of words (čl. 11,
čl. 92), and the three renumbered paragraph numbers of čl. 1. Every edit applies: the bill names no article,
paragraph, point or words that are not in the act. The PDF is a scan with an OCR text layer; the edits were
transcribed from that layer with its systematic misreadings put right ('dlan' → 'član', 'rijedi' → 'riječi', '5' →
'š', 'l' → '1' in numbers, '2t' → '28', 'lt' → '18'), and spellings that are the bill's own are kept ('stvaa 3.' in
čl. 43 st. 4, 'koristitit', 'kog kojeg', 'članak 46.'). The page images were not compared (no renderer on the
runner); commas the layer may have lost are as it shows them.

**Report** (2026-12-16, the command above):

```
Defects: 3 before, 3 after; new 0 (stale 0), persisting 3, resolved 0.
Persisting:
  broken_internal_ref (probable) … čl. 12: 'stava 2. tač. od g) do k) ovog člana' -> čl. 12 st. 2 tač. g
  broken_internal_ref (probable) … čl. 12: 'stava 2. tač. od g) do k) ovog člana' -> čl. 12 st. 2 tač. k
  broken_internal_ref (certain) … čl. 73: 'člana 95. stav 4. ovoga zakona' -> čl. 95 st. 4
References into the edited articles that resolved: 29 before, 44 after (to a paragraph: 18 before, 29 after; to a
point or indent: 0 before, 1 after).
Unresolved chains (not defects): 6 before, 6 after; 0 new, 0 gone.
Renumbering clauses: 2; 2 agree with the computed shift, 0 do not.
  Prijedlog čl. 1: čl. 1 paragraphs 3 → 4, 4 → 5, 5 → 6 ('Dosadašnji st. 3. 4. i 5. postaju novi st. 4. 5. i 6.'): agrees
  Prijedlog čl. 11: čl. 60 st. 3 points l → m ('Dosadašnja tačka l) postaje tačka m).'): agrees
Shifts in edited articles that no clause states (facts, not defects): none
```

**Dates.** All unknown, and nothing is assumed: the bill is not adopted or published, so its publication, entry into
force ('osmog dana od dana objavljivanja u „Službenom glasniku BiH“', its čl. 15) and application are open terms;
the base act's dates are not recorded in `meta.json`. The comparison is between two texts only.

**Reading.** The bill breaks no reference mechanically: nothing in the act or in the other state acts in `corpus/`
cites čl. 1 st. 3 to 5 or čl. 60 st. 3 tač. l), the two places it renumbers, and both clauses say exactly what the
text does. The three persisting defects are the act's own (`findings/lint.json`). What the report cannot see, and
was noted by hand: čl. 43 st. 4 of the bill writes 'iz stvaa 3. ovog člana' — the parser does not read a misspelt
'stava' as a reference, so it is neither checked nor counted as unresolved; the new čl. 6 st. 2 is printed '2.' while
čl. 6's present text has no number and the bill does not say that it becomes st. 1; the new čl. 102 st. 1 lists
points a) to z) and then 'aa)', 'bb)', which the linter did not read as a regular list (it does since MH-377; nothing
cites those points, so the report is unchanged). None of these is a finding,
and no legal conclusion follows from the report.

## Fixture

`scripts/lint/fixtures/amendment/` is a fictional act (no legal text) with one defect of its own (čl. 1 cites a
čl. 12 that does not exist) and two drafts:

- `edits-stale.json` inserts a paragraph in čl. 2 after st. 1, deletes čl. 4 ('(brisano)') and deletes čl. 6 st. 2.
  New, all stale: `shifted_ref` čl. 3 → čl. 2 st. 3 (now st. 4), `ref_to_deleted` čl. 5 → čl. 4,
  `broken_internal_ref` čl. 7 → čl. 6 st. 2; persisting: čl. 1 → čl. 12.
- `edits-fixed.json` makes the same changes and corrects the three references (čl. 3 'stav 4.', čl. 5 'člana 3.',
  čl. 7 deleted): nothing new; čl. 1 → čl. 12 persists.

`articles-items.jsonl` (MH-365) is a second fictional act: čl. 1 st. 1 lists points a) to c), st. 2 two indents; čl. 2
cites 'stav 1. tačka c)', čl. 3 'stav 2. alineja 2.', čl. 5 'člana 4. stav 3.'.

- `edits-items-stale.json` inserts point b) (clause: tač. b) and c) become c) and d)), an indent at the head of
  st. 2 (no clause), and st. 2 of čl. 4 (clause, wrong on purpose: st. 2 and 3 become st. 4 and 5). New, all stale:
  three `shifted_ref` (tač. c → d, al. 2 → 3, st. 3 → 4); the point clause agrees, the paragraph clause does not;
  the indent shift is listed as stated by no clause.
- `edits-items-fixed.json` states all three shifts rightly and corrects the three references: nothing new, three
  clauses agree.

## In maintenance (MH-510)

`scripts/maintenance/delta.py` runs this comparison on every act a maintenance round changed, against the act before
the round taken from git, so the text before needs no undoing (`amend.invert`'s limit does not apply there): only the
round's new edits are applied, and they must give `corpus/` word for word. It adds the dates, the findings, the norms
and the ledger entries the amendment touches (`docs/method/maintenance.md`, "Maintenance: amendments").

## Limits

- Mechanical only: a reference that resolves can be wrong in meaning; a "resolved" defect is only gone from the
  text. No legal conclusion follows from the report alone, and norms (`norms.jsonl`) are not re-extracted: a search
  for defined norms on the text after is not part of the pilot.
- Undoing needs edits that record what they replaced; most recipes contain at least one that does not.
- Points and indents are followed only in lists the linter reads as regular, and only within a paragraph whose
  lead-in the amendment kept; a point of a paragraph that itself moved is followed only through the paragraph.
- A renumbering clause is read from the edit file, where a person writes it; the tool does not parse the amending
  act's text. A clause on a unit whose text the same amendment changes cannot be checked.
- A misspelt reference word ('stvaa' for 'stava') is no reference to the parser: it is neither checked nor counted.
- Expiry checks (`expired_at_publication`) use the act's first publication for both texts; text an amendment inserts
  should be dated by the amendment's publication.
- An article renumbered by an amendment cannot be written as an `amend.py` edit yet; deletion can.

## Drafts (prospective bill linting)

A draft amending law must first be written as `amend.py` edits, in `scripts/lint/drafts/` (never in
`scripts/corpus/amendments/`, which builds `corpus/`), with its title, status and dates in `scripts/lint/pilots/`.
`scripts/corpus/gazette_diff.py` proposes `replace` edits from an amending text; the instructions ('briše se',
'dodaje se novi stav', 'postaje') name the rest, and its renumbering clauses become `renumber` notes. Where to find
bills: parlament.ba lists the state bills of the current and earlier terms (`olaw/GetOLawsByStatus?SearchTerm=…&
MandateId=7&Status=-1`; each bill's page links its PDFs, mostly scans with an OCR layer); the National Assembly of RS
lists its bills under `la/akti/zakoni-u-proceduri` (ZIPs with DOCX, or legacy `.doc`, which
`scripts/corpus/doc_text.py` reads).

## A constitution or law whose edits cannot be undone (MH-2878, MH-2835, MH-2836, MH-2842, MH-3022, MH-3024, MH-3065)

The first form stops at an edit that does not record the text it replaced. For the constitutions of Kanton 10, Bosansko-podrinjski, Sarajevo, Tuzlanski,
Unsko-sanski and Zeničko-dobojski kanton `scripts/lint/constitution_base.py` takes the first text from the ingest recipe, checks that the edits applied to it give
`corpus/` word for word, and writes both files for the second form (`--base`, `--edits`). Another act with an ingest recipe that keeps its first text can be added the same way.
MH-2835 added four laws the same way, `fbih-kz`, `fbih-zkp`, `fbih-zdm` and `fbih-ziks` (criminal code, criminal procedure, juveniles, execution of sanctions);
MH-2836 added `state-kz`, `rs-kz`, `rs-zkp`, `rs-zdm`, `rs-ziks`, `brcko-kz` and `brcko-zkp`.
MH-3022 added the education acts of Tuzlanski (`tk-…`) and Zeničko-dobojski kanton (`zdk-…`; list in the script's docstring; `tk-odrasli` takes about three minutes);
MH-3024 added 16 of Kanton 10, Hercegovačko-neretvanski, Srednjobosanski and Zapadnohercegovački kanton (keys: `BY_COMMAND` in the script). For these acts it also writes one folder per
amending act (`--base`, `--edits` and `--meta` in it): a shift is found word for word, so a later rewording of the same paragraph hides it from the run over all amendments.
In the second form the articles `meta.json` calls repealed are taken as repealed only in the text after.
MH-2842 added `fbih-zop`, `rs-zop`, `brcko-zop` (misdemeanour laws), `k10-zjrm`, `tk-zjrm` (public order) and `hnk-zjo` (gatherings).
MH-3065 added fourteen acts on social protection, families, disability and veterans (the keys are in `SOCIAL`). Their recipes keep no function for the first text alone: the recipe's own `main()` is run with
only the wanted act in its `ACTS`. An act path in place of a key takes an act whose edits can all be
undone, to get the same folder per amending act. An amendment that prints an article whole, as a correction does, can raise a false `shifted_ref` in that article: read its new text before you believe it.
