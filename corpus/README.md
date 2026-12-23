# Corpus

Official texts of BiH legislation, split into articles.

```
corpus/
  SOURCES.md                      where each legal order's texts come from
  sources/<jurisdiction>.md       where single acts' texts came from, one section per ingest issue (MH-642)
  sources/README.md               index of those sections: one row per section, added by the ingest issue (MH-768)
  INDEX.md                        one row per ingested act: code, title, gazette, version date, status
  MAINTENANCE.md                  amendment checks of the ingested acts, one section per maintenance round
  <jurisdiction>/<act-slug>/
    meta.json                     title, jurisdiction, rank, gazette refs, source URL(s), fetched_at, consolidated: bool
    articles.jsonl                one {"article": "čl. 12", "part": "DIO …", "section": "1. …", "heading": "(…)", "paragraphs": ["(1) …", "(2) …"]} per line
    norms.jsonl                   extracted norms (docs/method.md stage 2)
    amending_acts.jsonl           final articles of the amending acts, verbatim, for the validity dates (MH-358)
    raw/                          downloaded originals (git-ignored)
```

`<jurisdiction>` is `state`, `fbih`, `rs`, `brcko` or `canton-<name>`; `<act-slug>` is the
lower-case ASCII title, e.g. `zakon-o-upravnom-postupku`.

Every act directory also has `domains.json` (MH-955): `domains` (names of `corpus/legal-domains.json`, the main one first, then every other the act also
belongs to), `reviewed_in` and, where the choice is not plain, `note`. Assign them when you ingest the act, from its text:
`fetch_act.py --domain … --issue …`, or `python3 scripts/corpus/legal_domains.py set` (`suggest` shows what the title and
the first articles say; `list` the names). The findings website files a finding under the main domain of each act it cites.
If no name fits, add one with its `covers` to `legal-domains.json`. The preflight fails on an act without domains.
An act a finding cites that is not in the corpus yet is listed in `corpus/external-acts.json`, with its domains and reason.

Text stays in its original language and script (Latin or Cyrillic) exactly as published.
Normalise only whitespace and hyphenation. Old gazette pages set in a "YU" font (about 1997-2010) draw letters on
ASCII code points, and the Latin and the Cyrillic YU fonts give the same text layer ("Slu`beni glasnik"): before
decoding one, run `python3 scripts/corpus/yu_fonts.py FILE.pdf`, which tells them apart by font name and glyph
widths. Text in a Cyrillic YU font ("CirTimes …", "Times-C") is read in Cyrillic with `yu_font.cyrillic_paragraphs`,
text in a Latin one with `yu_font.decode`; the act's notes name the font and its verdict (MH-407). An act built from a Latin text (an Assembly's adopted text) whose gazette prints it in Cyrillic is written in Cyrillic by `rs_education`'s option `"cyrillic"` and checked word for word against the gazette pages read in Cyrillic, its edit list in Cyrillic (RS Zakon o premjeru i katastru nepokretnosti, MH-413; RS Zakon o stvarnim pravima, MH-412). Latin look-alike letters a page types inside Cyrillic words ('употребa', 'кoje') or as the words 'je', 'a' are read as Cyrillic (gazette page option `lookalikes`), while a unit the page prints in the other script than the conversion gives ('8 m' in Latin letters where the page prints 'м' elsewhere, 'кW') is recorded as printed by `script_fixes`, which may change the script only (RS Zakon o uređenju prostora i građenju, MH-490; its notes: `corpus/notes/rs.md`). A 'Microsoft: Print To PDF' copy whose Cyrillic letters are drawn as vector outlines (one filled path per glyph, Latin, digits and spaces as text) is read glyph by glyph by `scripts/corpus/outline_text.py`: list and draw its glyph shapes (`--clusters`, `--sheet`), label each once in a table under `scripts/corpus/outline_glyphs/` (tied to the file's SHA-256), and the reader does the rest; check the words not in the corpus and every rare shape (MH-414, RS Uredba 71/23). A ruled table in such a copy (an annex) is read cell by cell: the rules are stroked paths and the glyphs filled ones, so the cells come from the stroked segments alone (`scripts/corpus/rs_rehabilitation_annexes_49_23.py`, the List of the RS rehabilitation rulebook 49/23, MH-473). Official texts of laws are not protected by
copyright in BiH, but commercial consolidated editions and their notes can be: take text from
official gazettes and parliament or government sites, not from paid databases.

A scan with no text layer is transcribed by hand from renderings (`scripts/corpus/transcribed/`, one file per act, `=== str. N` page markers) and checked by its recipe against what a text layer of the same act gives (another language version, an official page). `scripts/corpus/g4.py` renders CCITT fax pages; `--place` draws a mixed raster page (a JPEG background with CCITT masks over it, as office scanners write them) with each image where the page puts it and the background's dark marks, which can hold list dashes (`jpeg_gray.py`; MH-524).

`articles.jsonl` and `meta.json` are written by `scripts/corpus/fetch_act.py` (see its `--help`;
sources and URL patterns per legal order are in `SOURCES.md`). `article` is always in Latin
(`čl. 12`, `čl. 12a`) so ids stay ASCII-friendly, also for Cyrillic texts; `part` (the enclosing
division titles, outermost first, joined by " / ": `PRVI DIO - OPĆE ODREDBE / I - OSNOVNA NAČELA`),
`section` (a numbered title over one or more articles, as in the administrative procedure laws:
`3. Rok za žalbu`, or `4. … / a) …` with a lettered sub-title) and `heading` (the article's own
title) appear only when the act has them; `paragraphs` keep the act's text, one entry per numbered
paragraph, list items joined by newlines.

Constitutions add a few entries and id forms (MH-55): the preamble is the entry `"article": "preambula"`;
annexes and amendments printed after the articles are `"Aneks I"` (or `"Aneks"`) and `"Amandman I"`; the BiH
Constitution numbers articles in Roman numerals (`čl. IV`, paragraphs `"1. Kontinuitet\n…"` as it cites
"član IV, stav 4"); the FBiH Constitution numbers them anew in each chapter and lettered section and cites
them so (`čl. IV.B.7`, `čl. IX.11f`), and text under a section title outside any article is `čl. VI.A`. Where
the source does not number paragraphs (RS Constitution), each line that is not a list item is one paragraph.
Decisions of the High Representative amending a constitution are acts of their own (MH-59): `"preambula"` holds the
recitals, `"odluka"` a decision's operative text where it has no numbered articles (otherwise `"čl. 1"` …), `"Amandmani"`
(with `heading`) the enacting sentence above the amendments, and `"Amandman CX"` each amendment, its instruction and
quoted text one line per paragraph; they are not applied to the constitution's text, whose `meta.json` notes map each
amendment to the article it changes. `meta.json` `articles` counts numbered articles only. Where a consolidated text
prints an article's heading with no text and states its repeal only in a footnote (FBiH Constitution čl. IV.A.9, IV.B.6,
IV.B.8, IV.B.10, V.12, IX.10), `articles.jsonl` keeps the heading with `"paragraphs": []` and `meta.json` carries
`repealed`: `{"čl. IV.B.6": {"by": "Amendment XLVI", "footnote": "37) Odredbe ovog člana prestale su da važe na osnovu
Amandmana XLVI."}, …}`, the footnote copied verbatim from the source (MH-271; `fetch_act.py --repealed`, which refuses an
article that has text). `scripts/lint` reads such an article as deleted, so a reference to it is `ref_to_deleted`.
Articles another act repeals ('stavljaju se van snage članovi od 161 do 224 Zakona o registru zemljišta …', Brčko 2/12
čl. 90) are kept the same way: an `amend.py` edit `repeal` empties them after the amending acts before it are applied, and
`repealed` records each with `by` naming the repealing act and article, `footnote` holding that article's words
verbatim and `"kind": "act"` (MH-392, Brčko Zakon o registru zemljišta i prava na zemljištu). An article a decision of a constitutional court annulled as a whole, in an act consolidated by hand, is kept the same way, its paragraphs removed by edits named after the decision, and `repealed` records it with the decision (`by`) and the decision's operative sentence, verbatim, as `footnote` (RS Zakon o penzijskom i invalidskom osiguranju čl. 95 and 166, MH-393; `rs_education.py` "annulled"). `meta.json` may carry `notes`: which amendments a
consolidated text includes, what was checked against the official amending acts, and quirks of
the source text kept as published. `"paragraphs_by_position": true` says that the act numbers no paragraph, cites its paragraphs by position ("stavak 2. ovog članka") and that each entry of `paragraphs` is one paragraph as the source prints it, list items ("1.", "2.", … included) joined to it by line breaks: `scripts/lint` then reads "stavak N" as the N-th entry and checks its points, where without it the lines printed "N." might be paragraphs and such references stay unchecked (MH-521, Županija Posavska Zakon o zdravstvenoj zaštiti, whose paragraphs are the Word paragraphs of the source).

An act with no articles that is divided into numbered chapters, each with paragraphs "(1)", "(2)", …, and cited by chapter, paragraph and item ("u poglavlju VIII … u stavu (1) tačka a)"), has one entry per chapter, `"article": "čl. VIII"` with the chapter's title as `heading`, and an unnumbered closing part is an entry named as printed (`"Završne odredbe"`; USK Pedagoški standardi i normativi za predškolski odgoj i obrazovanje, MH-435, `scripts/corpus/usk_preschool_standards.py`; its norm conventions: `corpus/conventions/education.md`).

Annexes of a bylaw printed after its signature that are short and normative are entries after the articles, named as the act names them (`"Prilog I"`, with the annex's title as `heading`; FBiH Odluka o izračunavanju kapitala banke, MH-322). An annex an amending act replaced is the entry in its new version; where the earlier version is still needed (a transitional article citing the act by its first gazette number), it follows as a further entry named with that gazette number in brackets (`"Prilog 1 (69/24)"` after `"Prilog 1"`; RS rulebook on medical rehabilitation, MH-467). check_findings.py reads a bracketed note after an entry's name, so a finding citing `Prilog 1 (69/24)` is checked against both entries.

Annexes printed as tables (MH-462). An annex entry whose paragraphs are table rows, their cells joined by " | " (the RS List of medical devices, `Prilog 1`, MH-456), is cited in `norms.jsonl` by row and by note: `Prilog 1 tač. 5.2.3` is the row numbered "3." under the last group or subgroup title printed above it ("5.2. Ортодонски апарат"), and `Prilog 1 napomena 1.1.2` the paragraph printed over the table's width after the rows of 1.1.2. A row number printed again under the same title gets `@2` (`Prilog 1 tač. 1.6.1@2`: the rows the List starts again at "1." after the note under 1.6, with no title of their own). Header rows (whose first cell is no row number) and titles are not cited. Ids are `#prilog-1-t5.2.3`, `#prilog-1-n1.1.2` (further norms `.2`, …); the whole entry is `Prilog 1` (`#prilog-1`). `check_norms.annex_units` reads the rows and notes. A table annex that any norm cites needs a norm on each row and note, in the annex's order; `coverage.py` leaves annex entries out. Findings cite a row the same way (`check_findings.py`).

International treaties (MH-244) go under the legal order that ratified them (`state`) with rank `law`, as the schema has
no rank for treaties; `meta.json` notes say that the act is a treaty and which gazette published its ratification (or that
it could not be read). The treaty's preamble is `"preambula"`, its articles `"čl. 1"` …; where the ratification decision
and the treaty's text are published together, the decision is the entry `"odluka"` (enacting sentence, title and its own
articles, the treaty's text in its "Član 2." following as the other entries). The closing formula ("Sačinjeno u …") is left
out. Built by `scripts/corpus/death_penalty_protocols.py`.

Where no official consolidated text exists, the act is the original gazette text with each amending act applied by
`scripts/corpus/amend.py` from an edit list in `scripts/corpus/amendments/<jurisdiction>-<act-slug>.json` (one entry per
change, naming the amending provision; checked on every run), and `meta.json` says `"consolidated": false` with notes on
how each amendment was read (MH-57: `scripts/corpus/rs_zoup.py` rebuilds the RS Zakon o opštem upravnom postupku). Text
inserted by an amendment keeps the amendment's wording, so an amended article can mix ekavian and ijekavian forms.

`"consolidated": true` says only that the project did not apply the amendments itself. Such an act also carries
`consolidation` (MH-673), which says what the text is: `status` `official` (the body empowered to do so established
the consolidated text, e.g. a gazette's 'prečišćeni tekst' by an Assembly's commission), `unofficial` (a text the
source marks 'neslužbeni', for internal use or 'tehnički', or a consolidation by a body that cannot make an official
one: a tax administration, an inspectorate, a municipality), `not_stated` (the notes do not show which) or
`as_published` (one gazette issue, no amendment); `by` and `by_bs`, who established or published it, in English and
Bosnian; `label`, the source's own title words where it labels itself, and `evidence`, the words of the notes that show
the status, both verbatim from `notes`. `scripts/corpus/test_consolidation.py` checks it on every act, and the
lawyer-review packets print it (`scripts/legal_review/packets.py`): never call a consolidation official unless
`status` says so.

`norms.jsonl` lines:

```json
{"id": "fbih/zakon-o-upravnom-postupku#cl-12-1", "article": "čl. 12 st. 1",
 "modality": "obligation|prohibition|permission|definition|competence",
 "addressee": "who must/may act", "action": "what", "conditions": ["when it applies"],
 "values": {"deadline_days": 8}, "refs": ["čl. 40"], "quote": "operative sentence, verbatim"}
```

Conventions (MH-56), checked by `python3 scripts/corpus/check_norms.py` (also run by CI):

- One line per norm, in the act's article order; every article has at least one line, except
  articles whose whole text is "(brisano)" and entries that are not numbered articles (`preambula`, `odluka`, `Aneks I`,
  `Amandman I`: they have no id form; MH-244). A paragraph with several norms (a duty and an
  exception, two deadlines) gets several lines.
- `article`: `čl. N`, `čl. N st. P` (paragraph "(P)"), `čl. N st. P tač. T` (list item "T)") or
  `čl. N tač. T` (list item of an article without numbered paragraphs). Use `čl. N` alone for an
  article without numbered paragraphs, or for an unnumbered paragraph; items numbered "1." rather
  than "1)" stay on the paragraph as further norms (`.2`, `.3`, …). Where an act numbers no
  paragraph of an article but cites them by position ("stav 2. ovog člana", the RS laws), `st. P`
  is the P-th paragraph of `paragraphs`, and points printed "(T)" are `tač. T` (MH-60).
- `id`: `<jurisdiction>/<act-slug>#cl-N[-P][-tT]`, built from `article` (`čl. 290 st. 1 tač. 3`
  is `#cl-290-1-t3`); further norms on the same provision add `.2`, `.3`, …
- `modality`: `obligation` (must / shall, including "rješenje se donosi" phrased passively),
  `prohibition` (must not; also conduct a penal provision fines), `permission` (may, has the
  right to), `definition` (terms, what the act or a provision covers, when it applies or enters
  into force), `competence` (which body decides, a power conferred on a body).
- `addressee`, `action`, `conditions`: plain English so that norms of acts in different
  languages and scripts compare; Bosnian/Serbian/Croatian key terms may follow in
  parentheses, e.g. "conclusion (zaključak)". Addressees use these words where they fit:
  `authority` (the organ conducting the procedure: organ, organ uprave, institution with
  public powers acting under the act), `first-instance authority`, `second-instance authority`,
  `competent authority`, `requested authority`, `supervisory authority`, `official` (službena
  osoba / službeno lice), `head of authority`, `party`, `legal representative`, `proxy`
  (punomoćnik), `witness`, `expert witness`, `interpreter`, `enforcement debtor`
  (izvršenik), `enforcement creditor`, `responsible person`, `any person`. `conditions`
  lists every condition the provision states (and the exceptions it names), one per entry.
- `values`: numbers that later stages compare: `deadline_days`, `deadline_months`,
  `deadline_years`, `deadline_hours`, `deadline_days_min` / `deadline_days_max` (a limit the
  authority sets within bounds), `fine_min_km`, `fine_max_km`, `fine_km` (a fixed fine),
  `fine_max_dm` (fines still in Deutsche Mark in the FBiH text), `amount_km`, `count`, `count_min`, …
  (snake_case, unit last); `deadline_from` (a string) names the event a deadline runs from and is
  left out when the provision names none. Numbers or strings only.
- `refs`: articles of the same act it cites (`čl. 33 st. 1`), or other acts by title.
- `quote`: the operative words, copied verbatim from the provision named in `article`
  (whitespace may differ); " … " joins pieces that appear in this order.
- Constitutions (MH-63): `article` uses the act's ids (`čl. I st. 7 tač. d` in the BiH Constitution, whose
  paragraphs are printed "7. Državljanstvo" and items "d)"; `čl. IV.B.7 tač. a`, `čl. II.A.2 st. 2 tač. b` in the
  FBiH Constitution; Arabic numbers in the RS Constitution and the Brčko Statute); ids keep them
  (`#cl-I-7-td`, `#cl-IV.B.7-ta`). FBiH items printed "1." inside one paragraph (čl. V.11, VI.7, IV.C.6) are
  further norms on the article, the item named in `action`; a paragraph printed "4)" inside paragraph (2)
  (čl. IV.C.4) is `tač. 4`. Read FBiH articles with the amendments `meta.json` maps to them.
- Partial extraction: where only some provisions are extracted (the four constitutions, MH-63: the provisions
  compared for candidates), `meta.json` carries `norms_partial` with the reason; the checker then skips the
  coverage rule and checks everything else. `fetch_act.py` keeps the note when an act is re-fetched.
- Excerpts (MH-584): where only some chapters of a long act are ingested (RS Krivični zakonik: GLAVA XI, XII, XIV, XV,
  XVI, XXV), `meta.json` carries `excerpt`: `{"chapters": [the 'part' of each kept chapter], "left_out": [[1, 122], [139,
  164], …], "note": …}`, the article numbers not ingested as ranges (a lettered article after one of them, '156a', is left
  out too). The whole text is still compared with its source; the edit list holds only the edits on the kept chapters,
  and the notes name the amending acts whose edits all fall outside them. `scripts/lint` does not report a reference to an
  article left out (`run.left_out`), but still one to a number the act does not have. Built by `rs_education.build`
  with `"chapters"`.
- Draft text (MH-867): where a provision could be read only in the bill, and the bill cites an article that the act as published
  does not have (ŽZH Zakon o plaćama i naknadama policijskih službenika 14/26), `meta.json` carries `draft_refs`:
  `[{"article": the citing article, "quote": the citation, "note": why}]`. `scripts/lint` counts that one citation as
  unresolved instead of reporting it as the law's mistake (`run.draft_ref`). Never for a text read in the gazette; remove it when
  the page is read.

The conventions for kinds of act (the addressees and value keys of a domain's laws and bylaws: labour, taxes, public
procurement, banking and AML, health, pensions, education, property, asylum, internal affairs) are in
`corpus/conventions/<domain>.md`, and notes on single acts in `corpus/notes/<jurisdiction>.md` (index at the end of
this file). An extraction reads the file of its domain and the notes on its acts; a convention cited by its issue
("the bylaw conventions of MH-70") is found in the index.

## Coverage by paragraph and list item (MH-345)

One norm per article does not show that the article's other paragraphs and list items were read.
`python3 scripts/corpus/coverage.py [ACT_DIR …]` (read-only; `--summary`, `--json`, `--limit N`) splits each numbered
article into units keyed as norms cite them (`čl. 12 st. 2`, `čl. 12 st. 2 tač. b`, `čl. 12 tač. b` in an article of
one paragraph; `čl. 12@2` for a second article printed with the same number; `čl. 12 ¶3` for a paragraph no `st.`
reaches: unnumbered among numbered ones, or repeating an earlier printed number). Lists printed "1.", with dashes, in
Cyrillic letters or irregularly have no `tač.` form, so their paragraph is the smallest unit. A norm is linked to the
unit its `article` names and to each unit its verbatim `quote` copies (12 characters or more); a norm on the article or
paragraph alone is never taken as coverage of the units inside it. Each paragraph and item is `linked`, `reviewed`
(a review record covers it), `unread` (no norm on it or around it: in an act with `norms_partial`, reported as partial)
or `ambiguous` (only a unit around it has a norm, or a list without `tač.` form has fewer norms than items). The
classes are exclusive: a unit with a linked norm is `linked` even when a review record covers it too, so `reviewed`
counts only units a record alone reads; a record on such a paragraph still settles its list without `tač.` form
(MH-360). A line that starts with "(N)" and continues a sentence ("u roku od trideset\n(30) dana", a line break of the
source) is not a list item; a number printed with no space before its word ("18.trudnici") is. Deleted
provisions and entries that are not numbered articles are left out. The report never fails; `--check` fails only on an
invalid review record (run by the corpus tests).

Review records go in `coverage.jsonl` next to `norms.jsonl`, one per line, only after the provision was read:

```json
{"provision": "čl. 53 st. 3", "status": "covered", "norms": ["state/zakon-o-javnim-nabavkama#cl-53-3"],
 "note": "Read in MH-345: items a) to s): the action lists all eighteen …", "issue": "MH-345"}
{"provision": "čl. 12 st. 3", "status": "no_norm", "note": "Read: only names the annex the form is printed in", "issue": "MH-…"}
```

- `covered`: the named norms (ids in this act's norms.jsonl, on the same article) carry the unit and the units inside it,
  e.g. a norm on the paragraph whose `action` lists every item, or whose `conditions` hold every item of a list of
  conditions. Write it only when each item is really in the norm; otherwise add the missing norms.
- `no_norm`: the unit states nothing to extract (a lead-in "… sadrži:" whose items have their own norms, a heading-like
  sentence); `note` says why. A `no_norm` record on a unit a norm is linked to is invalid.
- `provision` is a key the report prints; after re-ingesting an act, run `--check` and fix keys that no longer exist.

A session that extracts norms runs the report on its acts and leaves no `unread` unit and no `ambiguous` unit without a
norm or a record. Acts extracted before MH-345 are remediated gradually (`documentation/coverage/`).

## Validity dates (MH-358)

`meta.json` `validity` says when an act governs, in the four dates of `BihLaw/Temporal.lean` (`docs/method/temporal.md`, "Temporal
scope"): `published` is the top-level `published` record (the gazette's act list); `in_force` ('stupa na snagu'),
`applies_from` ('a primjenjuje se od …') and `ends` are in `validity`. Only `applies_from` and `ends` decide whether a norm
governs on a day; `in_force` is kept for the reader. The banking and AML bylaws carry it (19 acts, `REQUIRED` in
`scripts/corpus/validity.py`); other acts may follow.

```json
"validity": {
  "in_force": {"date": "2026-01-08", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 37",
               "words": "Ova odluka stupa na snagu osmog dana od dana objavljivanja u …"},
  "applies_from": {"date": "2026-06-30", "evidence": "text", "article": "čl. 37",
                   "words": "a primjenjuje se od 30.06.2026. godine"},
  "ends": {"unrepealed": "which act lists were read, when, and which issues were not conclusive"},
  "provisions": [{"provisions": ["čl. 5", "čl. 16"], "by": "70/26",
                  "published": {"issue": "70/26", "date": "2026-07-28", "source": "…"},
                  "in_force": {…}, "applies_from": {"date": "2026-12-31", "evidence": "text", "article": "čl. 11", "words": "…"}}],
  "note": "…", "issue": "MH-358"
}
```

- A date is known, `{date, evidence, article, words}`, or unknown, `{"unknown": why, "decided_by": where it would be
  found}`; never guessed. `evidence` is `text` (the act's words give the day), `reckoned` (a `rule` counts it:
  `published_plus_8` for 'osmog dana od dana objavljivanja', the day of publication not counted, and only from a
  `published` date of the gazette's act list; `from_in_force` where the act names no other day of application) or
  `gazette` (an act list gives it, with `source`). `words` are copied verbatim from `article`: of `articles.jsonl`, or, in a
  `provisions` group with `by`, of that amending act's entry in `amending_acts.jsonl`.
- `ends` is `{"unrepealed": check}` while no repealing act was found (the history as read, not a guarantee), or a date
  with evidence, or unknown. Where a later act in `corpus/` repealed the act, `ends` names it in `repealed_by` (`act`, its
  `<jurisdiction>/<slug>`; the repealing `article` and `words`; its `published` record), and the end's own `article` and
  `words` are read in that act, a `published_plus_8` end counted from its publication (RS Pravilnik o medicinskoj
  rehabilitaciji 49/23, repealed by 69/24 from its entry into force, MH-447). A carry-over the later act keeps for some
  cases ('одлучиће се у складу са Правилником … 49/23') goes in `note`, not in the end.
- `provisions` lists provisions whose dates differ from the act's: the paragraphs an amending act wrote (`by`, with its
  own `published`, `in_force` and `applies_from`; the current wording of a provision listed under several amending acts is
  the latest one's), or an article with its own day of application. List `čl. N st. M` for each paragraph the amending
  act replaced, changed or inserted (MH-382); the whole article only where it replaced or inserted the whole article,
  or where the article has a single unnumbered paragraph. Where an inserted paragraph renumbers later ones, list the new
  paragraph and say in the group's `note` that the renumbering is the only change to the paragraphs after it: they keep
  the act's dates. A day in an article's conditions ('izloženosti
  restrukturirane nakon 01.01.2018.') is scope, not validity, and a deadline to align ('dužna je uskladiti … do') is not a
  day of application.
- `enacted_by` (MH-598): a consolidated text that keeps no final article of its own (USK Zakon o prostornom uređenju i
  građenju 8/25) reads the act's `in_force` and `applies_from` words in the final article of its first publication, an
  entry of `amending_acts.jsonl` (`"role": "enactment"`) named by `enacted_by`, which must be the `published` issue.
- `amending_acts.jsonl`: one line per amending act, `{"act": "70/26", "title", "number", "article": "čl. 11",
  "paragraphs": […], "source", "issue"}`, its final article as printed (from a transcription in
  `scripts/corpus/banking_bylaws.py` or the Agency's PDF text layer, named in `source`).

`python3 scripts/corpus/validity.py` (run by CI; `--list` prints the dates) checks that every known date is a calendar
day, that the words occur in the article named, that reckoned dates follow their rule, that published ≤ in force and
applies_from < ends, and that each provision exists; it lists application before entry into force (retroactive) for
review, and every unknown date. It warns about a whole article in a group with `by` when that amending act's edits in
`scripts/corpus/amendments/<jurisdiction>-<slug>.json` all name a paragraph of an article of several paragraphs.

`python3 scripts/corpus/validity_lean.py` (MH-368) turns each act's `validity` into a Lean module,
`BihLaw/Validity/Generated/<Act>.lean`: `act S` and one `groupN S` per `provisions` group, each a `Validity S` with
the evidence as recorded (`text`, `reckoned` with its rule, article and words, `gazette` from `published`; an unknown
date an `OpenTerm` with its `why` and `decided_by`; `unrepealed` with its check), and theorems that the known dates are
calendar days, reckoned dates follow their rule, the dates are `wellFormed` and, unless `validity.py` lists it for
review, not retroactive. It refuses to write while `validity.py` reports a problem. After changing a `validity`, run it
and commit its output; CI runs `validity_lean.py --check`, which fails on a stale, missing or stray module.

The dates that stay unknown (MH-358) are listed with their acts in `corpus/notes/rs.md` and `corpus/notes/fbih.md`.

## Conventions for kinds of act and notes on single acts (MH-638)

These blocks of the norm conventions and the notes on single acts were moved, unchanged, from this file to the file
named; the rules above apply to them. `scripts/telemetry/test_corpus_readme.py` checks that every block of the old
file is in exactly one place.

| Block (opening words) | File in `corpus/` |
|---|---|
| Labour laws (MH-69): addressees `employer` (poslodavac), `worker` (the… | `conventions/labour.md` |
| Labour bylaws (MH-70) use the labour addressees and add `selection com… | `conventions/labour.md` |
| Tax acts (MH-76, the tax bylaws; the same words as MH-75 drafted for t… | `conventions/tax.md` |
| Public procurement and concession laws (MH-112) use these addressees w… | `conventions/public-procurement.md` |
| Public procurement bylaws (MH-113) use the procurement addressees and… | `conventions/public-procurement.md` |
| Banking and AML laws (MH-119) use these addressees where they fit: `ba… | `conventions/banking.md` |
| Banking and AML bylaws (MH-120) use the banking and AML addressees of… | `conventions/banking.md` |
| Health insurance and health care laws (MH-125) use these addressees wh… | `conventions/health.md` |
| Health insurance bylaws (MH-126) use the MH-125 addressees and the byl… | `conventions/health.md` |
| The cantonal health care law of Kanton 10 / Hercegbosanska županija (MH-231; `canton-10/… | `conventions/health.md` |
| Pension and disability insurance laws (MH-131) use these addressees wh… | `conventions/pensions.md` |
| Pension and disability insurance bylaws (MH-132: the four RS bylaws in… | `conventions/pensions.md` |
| Education laws (MH-144) use these addressees where they fit: `school`… | `conventions/education.md` |
| Cantonal education laws (MH-148, the Unsko-sanski kanton laws on prima… | `conventions/education.md` |
| Cantonal pedagogical standards (MH-435, the USK Pedagoški standardi i… | `conventions/education.md` |
| Cantonal education laws of Županija Posavska (MH-157: Zakon o osnovnom… | `conventions/education.md` |
| Cantonal education laws of Tuzlanski kanton (MH-166: Zakon o osnovnom… | `conventions/education.md` |
| Cantonal education laws of Zeničko-dobojski kanton (MH-175: Zakon o osno… | `conventions/education.md` |
| Cantonal preschool, adult education and research laws of Zeničko-dobojski kanton (MH-744: Zakon o predškolskom… | `conventions/education.md` |
| The Zeničko-dobojski kanton University law (MH-745: Zakon o Javnoj ustanovi Univerzitet u Zenici… | `conventions/education.md` |
| Cantonal education laws of Bosansko-podrinjski kanton Goražde (MH-184: Z… | `conventions/education.md` |
| Cantonal preschool and adult education laws of Bosansko-podrinjski kanton Goražde (MH-759: Zakon o predškolskom… | `conventions/education.md` |
| Cantonal education laws of Srednjobosanski kanton (MH-193: Zakon o visok… | `conventions/education.md` |
| Cantonal preschool, adult education and recognition laws of Srednjobosanski kanton (MH-767: Zakon o predškolskom… | `conventions/education.md` |
| Cantonal education laws of Hercegovačko-neretvanski kanton (MH-202: Zakon… | `conventions/education.md` |
| HNK secondary school law (MH-779: Zakon o srednjoškolskom odgoju i obrazovanju 8/00, 4/04, 5/04, 8/06, the Ministry's… | `conventions/education.md` |
| Cantonal education laws of Županija Zapadnohercegovačka / Zapadnohercegovački kanton (MH-211: Zakon o… | `conventions/education.md` |
| Cantonal preschool, adult education, recognition and education inspection laws of Zapadnohercegovački kanton (MH-795:… | `conventions/education.md` |
| The vocational secondary education law of Županija Zapadnohercegovačka (MH-794: Zakon o srednjem… | `conventions/education.md` |
| The textbook law of Županija Zapadnohercegovačka / Zapadnohercegovački kanton (MH-865: Zakon o udžbenicima… | `conventions/education.md` |
| Cantonal education laws of Kanton Sarajevo (MH-220: Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi… | `conventions/education.md` |
| Cantonal preschool and adult education laws of Kanton Sarajevo (MH-808: Zakon o predškolskom odgoju i… | `conventions/education.md` |
| Textbook, scientific research and student organisation laws of Kanton Sarajevo (MH-874: Zakon o udžbenicima… | `conventions/education.md` |
| Cantonal education laws of Kanton 10 / Hercegbosanska županija (MH-229: Zakon o osnovnom školstvu and Zakon o… | `conventions/education.md` |
| The Kanton 10 / Hercegbosanska županija preschool, adult education, recognition, education inspection and research laws (MH-827;… | `conventions/education.md` |
| The Ministry of Civil Affairs' instructions on scientific research (MH-886: Službeni glasnik BiH 47/12 (two), 17/15… | `conventions/education.md` |
| Education bylaws (MH-145: the thirteen RS bylaws under the Zakon o sre… | `conventions/education.md` |
| Property and inheritance laws (MH-137) use these addressees where they… | `conventions/property.md` |
| Property and inheritance bylaws (MH-138: the 16 bylaws in `corpus/`, B… | `conventions/property.md` |
| Asylum law (MH-415, state Zakon o azilu) uses these addressees: `Minis… | `conventions/asylum.md` |
| Cantonal internal affairs laws (MH-152, the USK Zakon o unutrašnjim po… | `conventions/internal-affairs.md` |
| Županija Posavska internal affairs laws (MH-161, the Zakon o unutarnji… | `conventions/internal-affairs.md` |
| FBiH internal affairs and appointments laws (MH-499, the Zakon o unutr… | `conventions/internal-affairs.md` |
| Tuzlanski kanton internal affairs laws (MH-170, the Zakon o unutarnjim… | `conventions/internal-affairs.md` |
| Tuzlanski kanton police salaries law (MH-737, the Zakon o plaćama i naknadama policijskih službenika… | `conventions/internal-affairs.md` |
| Zeničko-dobojski kanton internal affairs laws (MH-179, the Zakon o unu… | `conventions/internal-affairs.md` |
| Zeničko-dobojski kanton police salaries law (MH-750, the Zakon o plaćama i naknadama policijskih službenika… | `conventions/internal-affairs.md` |
| Bosansko-podrinjski kanton Goražde internal affairs laws (MH-188, the Za… | `conventions/internal-affairs.md` |
| Srednjobosanski kanton / Kanton Središnja Bosna police officials law (MH-197, the Zakon o p… | `conventions/internal-affairs.md` |
| Srednjobosanski kanton / Kanton Središnja Bosna interior law (MH-773, the Zakon o unutarnjim poslovima 3/97 with 8/02,… | `conventions/internal-affairs.md` |
| Hercegovačko-neretvanski kanton internal affairs law (MH-206, the Zakon o unutrašnjim poslovima… | `conventions/internal-affairs.md` |
| Hercegovačko-neretvanski kanton / Hercegovačko-neretvanska županija police officials law (MH-785, the Zakon o policijskim službenicima 9/07… | `conventions/internal-affairs.md` |
| Zapadnohercegovački kanton / Županija Zapadnohercegovačka internal affairs laws (MH-215, the Zakon o unutarnjim poslovima 12/03… | `conventions/internal-affairs.md` |
| Zapadnohercegovački kanton / Županija Zapadnohercegovačka police salaries law (MH-797, the Zakon o plaćama i naknadama… | `conventions/internal-affairs.md` |
| Zapadnohercegovački kanton / Županija Zapadnohercegovačka civil service laws and budget users' pay law (MH-869, 16/08, 6/21, 14/26)… | `conventions/internal-affairs.md` |
| Zapadnohercegovački kanton law on the organisation of administration bodies (MH-948, 9/06, 6/20)… | `conventions/internal-affairs.md` |
| Kanton Sarajevo internal affairs laws (MH-224, the Zakon o unutrašnjim poslovima Kantona Sarajevo 1/16 with 26/19, 31/19,… | `conventions/internal-affairs.md` |
| Kanton Sarajevo civil service law (MH-822, the Zakon o državnoj službi u Kantonu Sarajevo 31/16 with 45/19, 6/25)… | `conventions/internal-affairs.md` |
| Bosansko-podrinjski kanton Goražde and Županija Posavska civil service laws (MH-934, the Закон о државној служби 3/18 with 6/20, 5/24; the Zakon o državnim službenicima i namještenicima 9/13 … 6/17)… | `conventions/internal-affairs.md` |
| Unsko-sanski kanton civil service law (MH-933, the Zakon o državnoj službi u Unsko-sanskom kantonu 14/17 with 15/20, 27/25)… | `conventions/internal-affairs.md` |
| Tuzlanski kanton civil service law (MH-932, the Zakon o državnoj službi u Tuzlanskom kantonu 11/24 – prečišćeni tekst)… | `conventions/internal-affairs.md` |
| Acts applying the FBiH civil service law (MH-935, the Zeničko-dobojski Zakon o preuzimanju 3/12 and the Hercegovačko-neretvanski… | `conventions/internal-affairs.md` |
| Kanton Sarajevo pay laws (MH-881, the Zakon o plaćama i naknadama u organima vlasti 5/19 with 40/22, 6/25; the kept čl. 84–96 of the police law 25/06)… | `conventions/internal-affairs.md` |
| Kanton 10 / Hercegbosanska županija internal affairs laws (MH-233, the Zakon o unutarnjim poslovima Kantona 10 and the… | `conventions/internal-affairs.md` |
| Kanton 10 / Hercegbosanska županija police salaries law (MH-828, the Zakon o plaćama i naknadama policijskih službenika… | `conventions/internal-affairs.md` |
| Road traffic law (MH-870, the state Zakon o osnovama sigurnosti saobraćaja na putevima) uses these… | `conventions/traffic-and-identity.md` |
| Identity cards and personal names (MH-870, the state Zakon o ličnoj karti and the FBiH Zakon o ličnom… | `conventions/traffic-and-identity.md` |
| Travel documents, the unique personal number and registers (MH-890, the… | `conventions/traffic-and-identity.md` |
| Kanton 10 / Hercegbosanska županija budget users' pay law (MH-885, the Zakon o plaćama i naknadama korisnika Proračuna… | `conventions/internal-affairs.md` |
| Border control and Border Police (MH-878, the state Zakon o graničnoj kontroli and Zakon o Graničnoj… | `conventions/border-and-residence.md` |
| Aliens (MH-966, the state Zakon o strancima) uses the asylum law's addressees… | `conventions/border-and-residence.md` |
| Residence (MH-878, the state Zakon o prebivalištu i boravištu) uses… | `conventions/border-and-residence.md` |
| Classified information (MH-899, the state Zakon o zaštiti tajnih podataka) uses… | `conventions/internal-affairs.md` |
| Misdemeanour law (MH-939, the FBiH Zakon o prekršajima) uses these… | `conventions/misdemeanours.md` |
| The Izborni zakon BiH numbers its articles per chapter and is cited so… | `notes/state.md` |
| The state Zakon o ministarstvima i drugim organima uprave BiH (MH-479,… | `notes/state.md` |
| The state Zakon o osnovama sigurnosti saobraćaja na putevima u BiH (MH-870) | `notes/state.md` |
| The state Zakon o ličnoj karti državljana BiH (MH-870) | `notes/state.md` |
| The state Zakon o putnim ispravama BiH (MH-890) | `notes/state.md` |
| The state Zakon o jedinstvenom matičnom broju (MH-890) | `notes/state.md` |
| The state border control, Border Police, residence and aliens laws (MH-878) | `notes/state.md` |
| The state Zakon o zaštiti tajnih podataka (MH-899) | `notes/state.md` |
| The FBiH Pravilnik o bližim uvjetima prostora, opreme i kadra za osniv… | `notes/fbih.md` |
| The FBiH Zakon o organizaciji organa uprave (MH-513, 35/05) uses these… | `notes/fbih.md` |
| The FBiH Zakon o inspekcijama (MH-530, 73/14 with the judgment U-1/15,… | `notes/fbih.md` |
| The FBiH Zakon o prostornom planiranju i korištenju zemljišta na nivou… | `notes/fbih.md` |
| The FBiH Zakon o računovodstvu i reviziji u FBiH (MH-615, 15/21) uses… | `notes/fbih.md` |
| The FBiH Zakon o obrtu i srodnim djelatnostima (MH-754, 75/21) uses… | `notes/fbih.md` |
| The FBiH Zakon o apotekarskoj djelatnosti (MH-802, 40/10) uses… | `notes/fbih.md` |
| The FBiH pharmacy rulebooks (MH-873, 44/12 and 41/12) use… | `notes/fbih.md` |
| The FBiH Zakon o državnoj službi (cantons only through a cantonal law, čl. 74a) and Zakon o namještenicima (MH-792) | `notes/fbih.md` |
| The FBiH Zakon o plaćama i naknadama u organima vlasti (MH-864, 45/10 with 111/12, 20/17) | `notes/fbih.md` |
| The FBiH Zakon o plaćama i naknadama policijskih službenika (MH-896, 45/10; binds the cantons through čl. 31–35) | `notes/fbih.md` |
| The FBiH Zakon o porezu na dohodak čl. 27 st. 7 cites st. (5) as 7/13… | `notes/fbih.md` |
| The replaced decisions named in the final articles (e.g. FBiH 44/19, 3… | `notes/fbih.md` |
| The FBiH Zakon o ličnom imenu (MH-870) | `notes/fbih.md` |
| The FBiH decrees on the building site and on technical properties of buildings (MH-912; 25a/22 … 59/25, 29/07 … 99/14) | `notes/fbih.md` |
| The FBiH Zakon o matičnim knjigama (MH-890) | `notes/fbih.md` |
| The FBiH Zakon o prekršajima (MH-939) | `notes/fbih.md` |
| The RS Правилник о условима за избор у научно-наставна, умјетничко-нас… | `notes/rs.md` |
| The RS Zakon o poljoprivrednom zemljištu (MH-483, Cyrillic) uses the M… | `notes/rs.md` |
| The RS Zakon o uređenju prostora i građenju (MH-502 čl. 1–85, MH-503 č… | `notes/rs.md` |
| The RS Zakon o legalizaciji bespravno izgrađenih objekata (MH-503, Cyr… | `notes/rs.md` |
| The RS Zakon o sportu Republike Srpske (MH-433, extracted in part for… | `notes/rs.md` |
| RS Одлука о израчунавању капитала банака (6/24) `applies_from`: čl. 14… | `notes/rs.md` |
| RS Одлука о великим изложеностима (106/25) `applies_from`: čl. 22 st.… | `notes/rs.md` |
| The Posavski health bylaws (MH-522; Croatian text: 'članak', 'stavak',… | `notes/canton-posavski.md` |
| The Posavski Zakon o prostornom uređenju i građenju Županije Posavske (M… | `notes/canton-posavski.md` |
| The Posavski Zakon o državnim službenicima i namještenicima (MH-934; 9/13 with 11/13, 2/14, 6/17)… | `notes/canton-posavski.md` |
| The TK Zakon o zdravstvenoj zaštiti Tuzlanskog kantona (MH-168; 12/25,… | `notes/canton-tuzlanski.md` |
| The ZDK Zakon o prostornom uređenju i građenju (MH-181; 17/23, Bosnian edition, with 12/26 applied… | `notes/canton-zenicko-dobojski.md` |
| The ZDK Zakon o unutrašnjim poslovima (MH-179; 13/18 … 8/23, `canton-… | `notes/canton-zenicko-dobojski.md` |
| The BPK Zakon o unutrašnjim poslovima (MH-188; 6/15, `canton-bosansko-… | `notes/canton-bosansko-podrinjski.md` |
| The HNK Zakon o unutrašnjim poslovima (`canton-hercegovacko-neretvanski/zakon-o-unutrasnjim-poslovima-hercegovacko-neretvanskog-kantona`… | `notes/canton-hercegovacko-neretvanski.md` |
| The SBK Zakon o policijskim službenicima Kantona Središnja Bosna (MH-197; Croatian edition, 12/06… | `notes/canton-srednjobosanski.md` |
| The USK Pravilnik o uvjetima za rad Kantonalne bolnice (MH-477; space,… | `notes/canton-unsko-sanski.md` |
| The USK Pedagoški standardi i normativi za osnovno obrazovanje (MH-444… | `notes/canton-unsko-sanski.md` |
| The USK Pedagoški standardi i normativi za srednje obrazovanje (MH-452… | `notes/canton-unsko-sanski.md` |
| The USK Zakon o državnoj službi u Unsko-sanskom kantonu (MH-933; 14/17, 15/20, 27/25; 16/17 not applied)… | `notes/canton-unsko-sanski.md` |
| The ZDK health care laws (MH-177; the Zakon o uvjetima koje treba ispunjava… | `notes/canton-zenicko-dobojski.md` |
| The ZDK preschool, adult education and research laws (MH-744; 12/26, 5/14 with 13/18, 11/17 with 16/22… | `notes/canton-zenicko-dobojski.md` |
| The ZDK Zakon o Javnoj ustanovi Univerzitet u Zenici (MH-745; the official consolidated text 1/18 with… | `notes/canton-zenicko-dobojski.md` |
| The ZDK health insurance institute's founding law (MH-746; 11/97 with 2/98, 11/98… | `notes/canton-zenicko-dobojski.md` |
| The ŽZH health care laws (MH-213; the Zakon o zdravstvenoj zaštiti, Narodne… | `notes/canton-zapadnohercegovacki.md` |
| The ŽZH spatial planning and construction laws (MH-217; the Zakon o građenju and the Zakon o prostornom uređenju 7/24… | `notes/canton-zapadnohercegovacki.md` |
| The ŽZH preschool, adult education, recognition and education inspection laws (MH-795; 7/98, 17/15, 17/18 and 7/14… | `notes/canton-zapadnohercegovacki.md` |
| The ŽZH textbook law (MH-865; 3/09 with 11/24 applied… | `notes/canton-zapadnohercegovacki.md` |
| The ŽZH civil service laws and the budget users' pay law (MH-869; 16/08 … 8/13, 6/21, 14/26)… | `notes/canton-zapadnohercegovacki.md` |
| The ŽZH Zakon o organizaciji tijela uprave (MH-948; 9/06 with 6/20 applied)… | `notes/canton-zapadnohercegovacki.md` |
| The BPK preschool and adult education laws (MH-759; 15/09 with 7/14, 5/15 with 12/19 and 7/26… | `notes/canton-bosansko-podrinjski.md` |
| The BPK Zakon o prostornom uređenju i građenju (MH-190; the official consolidated text 7/13 with 16/13, 6/15, 7/17,… | `notes/canton-bosansko-podrinjski.md` |
| The BPK Zakon o Kantonalnom zavodu zdravstvenog osiguranja (MH-758; 8/97 with 8/99 and 5/16… | `notes/canton-bosansko-podrinjski.md` |
| The BPK Zakon o državnoj službi (MH-934; 3/18 with 6/20, 5/24, Cyrillic and Latin)… | `notes/canton-bosansko-podrinjski.md` |
| The SBK preschool, adult education and recognition laws (MH-767; 10/17 with 11/21, 5/17 with 10/21, 8/26… | `notes/canton-srednjobosanski.md` |
| The SBK Zakon o osnovnoj školi (MH-765; 11/01 with 17/04, from scans that lack two pages: čl. 6–12 and 92–99 missing… | `notes/canton-srednjobosanski.md` |
| The SBK Zakon o srednjoj školi (MH-766; 11/01 with 17/04, from scans; the amending law 15/12 missing, čl. 64 outdated… | `notes/canton-srednjobosanski.md` |
| The SBK Zakon o unutarnjim poslovima (MH-773; Croatian edition, 3/97 with 8/02, 10/02, 17/02, 2/03, 4/05… | `notes/canton-srednjobosanski.md` |
| The SBK Zakon o prostornom uređenju and Zakon o građenju (MH-199; 11/14 and 10/14, each with its amending law 1/25… | `notes/canton-srednjobosanski.md` |
| The HNK Zakon o policijskim službenicima (MH-784; Croatian edition, 9/07 with 9/12 … 12/25: leads read at ingest… | `notes/canton-hercegovacko-neretvanski.md` |
| The HNK Zakon o osnovnom odgoju i obrazovanju (MH-778; the unofficial consolidation to 7/16 with 7/22 from the Assembly's minutes… | `notes/canton-hercegovacko-neretvanski.md` |
| The HNK Zakon o gradnji (MH-208; Narodne novine HNŽ 4/13, the Croatian edition, with the Zakon o dopuni 16/25… | `notes/canton-hercegovacko-neretvanski.md` |
| The HNK preschool, education inspection, recognition and adult education laws (MH-780; 5/00, 4/04 with 9/22, 5/05, 4/18… | `notes/canton-hercegovacko-neretvanski.md` |
| The HNK Zakon o prostornom uređenju (MH-786; Narodne novine HNŽ 4/04, transcribed from a scan, with 4/14 and 16/25… | `notes/canton-hercegovacko-neretvanski.md` |
| The HNK Zakon o srednjoškolskom odgoju i obrazovanju (MH-779; an unofficial consolidation, disputed provisions without norms… | `notes/canton-hercegovacko-neretvanski.md` |
| The ŽZH Zakon o unutarnjim poslovima (MH-215; 12/03 with 1/04, 16/08, 14/16, 15/21, `canton-… | `notes/canton-zapadnohercegovacki.md` |
| The Kanton 10 school laws (MH-229; Zakon o osnovnom školstvu and Zakon o srednjem školstvu, 12/04 with 12/08… | `notes/canton-10.md` |
| The Kanton 10 preschool, adult education, recognition, education inspection and research laws (MH-827; 8/09, 1/17, 11/06… | `notes/canton-10.md` |
| The Kanton 10 internal affairs laws (MH-233; Zakon o unutarnjim poslovima Kantona 10 and Zakon o… | `notes/canton-10.md` |
| The Kanton 10 spatial planning and construction laws (MH-235; Zakon o prostornom uređenju 12/14 and Zakon o… | `notes/canton-10.md` |
| The Kanton 10 police pay law and civil servants law (MH-828; 8/22 with 1/24, and 1/14 with 5/16, 1/22… | `notes/canton-10.md` |
| The Kanton 10 budget users' pay law (MH-885; 8/22 with the correction 9/22 and 1/24… | `notes/canton-10.md` |
| The Kanton 10 labour law (MH-898; 10/22, as published… | `notes/canton-10.md` |
| The KS Zakon o državnoj službi u Kantonu Sarajevo (MH-822; 31/16 … 6/25, `canton-sarajevo/zakon-o-drzavnoj-sluzbi…`… | `notes/canton-sarajevo.md` |
| The TK Zakon o državnoj službi u Tuzlanskom kantonu (MH-932; 11/24 – prečišćeni tekst, `canton-tuzlanski/zakon-o-drzavnoj-sluzbi-u-tuzlanskom-kantonu`)… | `notes/canton-tuzlanski.md` |
| The KS Zakon o plaćama i naknadama u organima vlasti and the kept police pay provisions (MH-881; 5/19 … 6/25; 25/06, 4/08 čl. 84–96)… | `notes/canton-sarajevo.md` |
| The ZDK Zakon o preuzimanju Zakona o državnoj službi u FBiH (MH-935; 3/12)… | `notes/canton-zenicko-dobojski.md` |
| The HNK Uredba o primjeni Zakona o državnoj službi u FBiH (MH-935; 1/12, 1/14)… | `notes/canton-hercegovacko-neretvanski.md` |
| The SBK Zakon o preuzimanju Zakona o državnoj službi u FBiH (MH-935; 7/11, not found)… | `notes/canton-srednjobosanski.md` |
