# Method: mechanical errors (the cross-reference and text linter)

Part of the method (`docs/method.md`). Read for every ingest issue, every issue that changes `articles.jsonl`,
maintenance rounds, and any change to `scripts/lint/`. The procedure is the last bullets of "Mechanical errors"
(run `scripts/lint/run.py --issue`, read every new entry); the rest says what the linter reads, to check an entry against.

## Mechanical errors

Besides conflicts, the project records **mechanical errors**: cross-references whose target does not exist in the
text (MH-258), dates that do not exist, deadlines already past when the act was published and words repeated by
typo (MH-259), modelled on the DVNS Law project. `python3 scripts/lint/run.py` reads every
`corpus/*/*/articles.jsonl` and writes one entry per error to `findings/lint/<jurisdiction>/<act>.json`, one file per act that prints
errors, and all of them to the generated `findings/lint.json` (`documentation/findings-storage.md`, "Lint entries"):

| Category | Example |
|---|---|
| `broken_internal_ref` | "člana 312 ovog zakona" where the act has no čl. 312; "stav 4. ovog člana" in an article with three paragraphs; "stava 1. tačka g) ovog člana" where st. 1 lists points a) to f) |
| `ref_to_deleted` | a reference to an article whose whole text is "(brisano)" / "(brisan Amandmanom C)" |
| `broken_external_ref` | "člana 12. Zakona o …" where that act is in `corpus/` (same legal order, title matched exactly) and has no čl. 12 |
| `impossible_date` | "31. aprila", "30. veljače", "31. априла", "29.02.2019." |
| `expired_at_publication` | "najkasnije do 31. decembra 2019. godine" in an act first published in 2020 |
| `repeated_word` | "u roku od godinu dana dana stupanja na snagu" |

- A reference is resolved only when its chain ends in an anchor: "ovog člana", "ovog zakona" (the noun must name
  the act's own kind: zakona, statuta, ustava, pravilnika, uredbe, odluke, uputstva, protokola), the exact title of
  another corpus act, or a parenthesis holding nothing but the chain ("(član 49. stav 2.)", as penal provisions
  cite; read as this act and marked `probable`; not in a list introduced by "primjenjuju se … odredbe Zakona o X:", whose
  articles are X's, MH-1964; nor before a law or constitution named right after it, "(član 11a.) Ustava Kantona Sarajevo", MH-2042). Everything else is counted as unresolved and never reported.
- A parenthesis right before "Krivičnog zakona" or "Kaznenog zakona" ("(čl. od 213. do 220.) Krivičnog zakona Federacije …") cites that code, not this act (MH-2030).
  So does the parenthesis of each item "a) silovanje (član 203.)," in a list whose introduction names krivična djela and that code (MH-2824).
  A list introduced by "krivična djela propisana Krivičnim zakonikom …:" ("1. teško ubistvo (član 125. stav 2),") cites that code too, unless the introduction also names "ovim zakonom" (MH-2825); so does a list that runs on in the same line (MH-2826).
  One item printed "(c)" in a list "a)", "b)" that it continues exactly is item c) of that list; "(a)" and "(i)" can open sub-items and are left alone.
- Anchor rules for chains with none (MH-263), each read as this act and marked `probable`; `--show rules` lists every
  chain so resolved:
  - `penal`: in an article that sets a fine, a chain that ends its clause (";", ")", "]", end of line, ", u vezi s")
    with no act named before it on that line ("suprotno odredbi člana 58 stava 3;"), nor an act's abbreviation closing the
    parenthesis after ", u vezi s" ("(čl. 48. i 202, u vezi s članom 3. ZCPBiH)", MH-2203);
  - `roman_self`: in the FBiH Constitution, an id of more than one part ("članom IV. C. 10. (1)") not followed by an
    act's name (no other corpus act numbers so; "(1)" after the id is its paragraph);
  - `title`: the act's own title after the chain, also with "BiH" for "Bosne i Hercegovine" ("članova 1.8а, 1.8b ili
    1.8с Izbornog zakona BiH"), unless a gazette follows (an earlier act of the same title); another act's title followed by a gazette with none
    of that act's issues ("Zakona o zdravstvenoj zaštiti ("Službene novine Federacije BiH", broj 29/97)", corpus: 46/10) is unresolved (MH-3092);
    so is the title of an act published after the last words of a citing act that no longer applies (`validity.ends`, MH-3131);
  - `ustava`: "Ustava" with no qualifier after the chain in a constitution's own text ("čl. 85. do 89. Ustava").
- Labels are read as printed with two normalisations: in a text mostly in Latin letters, a Cyrillic letter that looks
  like a Latin one is read by shape ("1.8с" is 1.8c); an article's letter after a dot is its suffix ("IX.11.a.",
  "1.7.a" are IX.11a, 1.7a; "IV.A.18.a)" is left unread). In an act numbered 1, 2, 3, … the letter after a dot is
  read so only when a separator or an anchor follows it ("čl. 6, 86.c, 86.d i 86.e ovog zakona" are čl. 86c, 86d,
  86e; "5.a)" stays a point; MH-274). The FBiH Constitution also cites the numbered subsection
  before the article ("IV.5.17.a", "V.4.11", as Amendment CXXVI does with "IV.6.18.a" and "V.2.7b"): such an id is the
  only article of that chapter with that number in a subsection of that number (čl. IV.A.17a, čl. V.11), and its
  entries are `probable`; `--show sections` lists them.
- Printing slips read over (MH-270): "t." for tačka before a label closed by ")" ("stav 1. t. 1) i 2)"); lettered
  points with a dot ("tačka a.", "tač. g., h. i l."; list items "k.otkaznom roku" too); stray dots ("članom 73..",
  "stav (1).", "tačka g).", "stav. 4.", "čl. 60. do. 62."); "f)i g)"; a line break right after "do" ("čl. 80. do\n86.");
  ranges with "od … do" ("tačke od 6. do 11.", "člana 81. do člana 85."); ", odnosno" between groups; a point number
  in quotation marks ("tačkama 1, 6 i “10”"). ", odnosno iz" right before an article keyword joins two chains under
  one anchor ("iz člana 208. stav (1), odnosno iz člana 235. stav (1) ovog zakona", MH-274); "i uvjerenja iz" and
  the like are not read, as there the first chain belongs to another noun. Other separators still stay on one line.
- Short form (MH-421): some state laws print the paragraph in parentheses right after the article number and the
  point after it, without "stav" or "tačka" ("člana 41. (1) a) ovog zakona", "člana 42. (1) i (2)", "čl. 21. (1), 23.
  i 53. (1) a)", "čl. 41. (1) d) i 54. (2)", "stava (1) a), b) ovog člana", state Zakon o azilu). Each reads as
  "člana N. stav (P) tačka t)". In such a list a bare number is an article ("23." above), read only when another
  article or an anchor follows it; a paragraph after a space is read only up to two digits (no years). "(1)" of an
  article with one unnumbered paragraph is that paragraph, so nothing is reported for it.
- Paragraphs printed "1)" (MH-540): the FBiH Zakon o inspekcijama numbers its paragraphs "1)", "2)", … and cites them so
  ("stava 1) ovog člana", "st. 1), 2) i 3) ovog člana", "člana 110. st. 2) i 3) ovog zakona", "stav 2) tačka 1)"), its
  items "(2)" too ("stava 1) tačka (2) ovog člana"). A paragraph "N)" is read with its ")" only when another label "N)", a
  point, indent or article keyword, or an anchor follows, so that a ")" closing a parenthesis around the chain ("(član 49.
  stav 2)") stays outside it. An article whose every paragraph opens "1)", "2)", … in order is numbered, and the first
  line's "3)" is the paragraph's own number, so items "1)" … "10)" under it are its list, "3)" included (čl. 90 st. 3). A
  point list stops where its label style changes: in "tačka 1) i (8) tačka 2) Zakona" the "(8)" is a paragraph. Across
  the corpus this resolved 69 more chains and changed no entry.
- A keyword repeated after a list separator ("," / "i" / "ili" / "odnosno") starts a new chain (MH-273): "člana 7.2a,
  člana 7.3 stav (1) tačka 3) i 7)" is čl. 7.2a and čl. 7.3 st. 1 t. 3 and 7, not points of both articles (Izborni
  zakon BiH čl. 6.4, 6.6). A repeated article keeps no lower levels; a repeated paragraph or point keeps the levels
  above it ("članom 179. stav 1. tačka 2) i stav 2." is st. 2 of čl. 179). A chain that begins below the article keeps
  one list when its first keyword repeats ("stava 1. i stava 2. člana 5.": the article that follows is the article of
  both paragraphs).
- Articles, paragraphs, points (tačka) and indents (alineja) are checked (points and indents from MH-262, MH-269). A
  paragraph's items are the lines after its first that start "1)", "a)", "1.", "a.", "(1)", "(a)" or a dash ("-", "–",
  "•"), as `corpus/README.md` keeps lists, also after an opening quotation mark ("„e) …", amended text an unofficial
  consolidation quotes; MH-73); a point cited by number is looked up among numbered points, by letter among
  lettered ones, and an indent by its position among the dashes. A nested list (points with sub-points "1) … a) …",
  points with indents) is read by its top level: the lines in the style of its first item; lines in other styles are
  sub-items of the item above them and are not checked. A point is reported when the cited paragraph's top-level
  items are all of that kind and regularly labelled (1, 2, 3, …; letters a, b, c, … each the next of the one before
  in the Latin alphabet, the BiH one without q, w, x, y, the one with diacritics, or the Cyrillic azbuka, so a gap
  such as "k), 1), m)" for a misprinted "l)" leaves the list unread), and none has the label. A list that runs
  through a whole alphabet may go on with its letters doubled in the same order ("…, v), z), aa), bb)", FBiH Zakon o
  bankama čl. 2; MH-377). Labels printed inside the last item's line(s) that continue the run exactly, outside
  citations, are items too (MH-385): "c) izvedbeni projekat i d) projekat izvedenog stanja." lists a) to d) (KS Zakon o
  prostornom uređenju čl. 95), "z) …, aa) …, bb) …" goes on to bb) (state procurement Uputstvo čl. 20). Reading them,
  rather than leaving such a list unread, keeps the point checks of its other items and the coverage item units of
  its lines (only item lines have a `tač.` unit; the labels inside a line stay in the unit of the line). A label that
  does not continue the run (a sub-item "a)" inside "c)", a gap, "tačke cc) ovoga člana") is passed over; tripled
  labels ("aaa)") are not read, and no citation of one is parsed.
- A point cited in a paragraph that prints **no item of its kind** at any level, as a line or inside its text outside
  citations (MH-269), is reported too, as `probable`: no items at all ("stava (2) tačke d) i e)" where st. 2 is one
  sentence and st. 3 has the points, Izborni zakon BiH čl. 3.8), or items of the other kind only ("tačka b)" into a
  list numbered 1) to 8), RS Zakon o radu čl. 265). Such a reference is wrong as printed, but often a number left
  over from an amendment, and what was meant is a reading. Only when the paragraph is cited or the article has a
  single paragraph, and not for a number no greater than the article's paragraph count when no paragraph is cited:
  "tačka" sometimes names a paragraph (Brčko ZUP čl. 274, "članu 59 tačkama 3 i 4", means čl. 59 st. 3 and 4). Indents
  are left out of this reading (dashes also run inside sentences as punctuation).
- Counted as unresolved, never reported: irregular labels, a letter cited where the letters are only sub-items of a
  numbered list (or the reverse), a point of an indent or of several articles or paragraphs at once, "stav 1" of an
  article whose entries and paragraph count differ (RS ZUP čl. 129 and 248 print one entry of points "1)" … that
  another reading counts as paragraphs), and letters in another script than the list (the Izborni zakon BiH prints
  Cyrillic "с" and "а" among Latin items and citations, which transliteration would read as "s" and "a"). Without a
  cited paragraph, the point is in the article's only paragraph, or its only paragraph with a list. "stav 2" of an
  article whose paragraphs are not all numbered is its second entry, and only when the entries match the count; such
  an entry is `probable`. `python3 scripts/lint/run.py --show points` lists every point reference checked and the list
  it was read against.
- Paragraphs are counted as the act numbers them. Where an article's paragraphs are not all numbered, the count is
  the largest any reading of the printed text gives, and the entry is `probable`; so is an entry whose provision
  our own consolidation (`scripts/corpus/amend.py`) edited. An act whose `meta.json` sets `paragraphs_by_position` (it numbers no
  paragraph, cites them by position, and its entries are the paragraphs as the source prints them, `corpus/README.md`)
  has "stavak N" read as its N-th entry, so the lines "1.", "2.", … inside an entry are its points and are checked
  (MH-521, Županija Posavska Zakon o zdravstvenoj zaštiti: 8 point references checked that were skipped before).
- An article another act repealed (`meta.json` `repealed` with `"kind": "act"`, `corpus/README.md`) is deleted, so a
  reference to it is `ref_to_deleted`; the repealing clause's own citation of it, where that act is in `corpus/` too, is
  not (its words are the record's `footnote`; 71/12 čl. 18 on the Pravilnik o medicinskim sredstvima 4/10, MH-668).
- A citation that stands only in the bill an act's text was taken from, where the gazette page was not read, is recorded in
  `meta.json` `draft_refs` (`corpus/README.md`, "Draft text") and counted as unresolved: it is not the law's mistake (MH-867).
- Croatian forms (MH-495, MH-521): "članak", "članka", "članku", "člankom", "članci", "članaka", "člancima"; "stavak",
  "stavka", "stavku", "stavkom", "stavci", "stavaka", "stavcima"; "točka" … "točkama", "toč."; "ovog(a) članka" is the
  article's own anchor and "ovog(a) Zakona" (any case) the act's. A keyword must end with its word: "članak 38." is
  not "člana" + "k 38.", and "stavlja" holds no "stav".
- Each entry has a Lean certificate: `scripts/lint/gen_lean.py` copies each cited act's article list, paragraph
  counts, list item labels (paragraphs whose items are regularly labelled; the top level of a nested list) and the
  kinds of item labels each paragraph prints (`ItemKinds`, MH-269) into `BihLaw/Lint/Generated/Facts/`, with a theorem
  `consistent` that every list's kind is among its paragraph's kinds, and writes one theorem per entry (`BrokenRef` or
  `RefToDeleted`, defined in `BihLaw/Lint/Core.lean`) proved by `decide +kernel` through a soundness lemma. For a point
  or indent, `BrokenRef` also states that the target can be looked up (`Listed`): the cited paragraph lists items of
  that kind, so the missing label is a missing item, or it prints no item of that kind at all (`Unlisted`), so no
  label of that kind is there (`not_resolves_of_unlisted`). `lake build` checks
  them all; `scripts/check_findings.py` checks that each entry's quote is verbatim and its theorem exists.
- Dates (`scripts/lint/text.py`): digits with a year ("30.06.2016.") or followed by "tekuće/naredne/… godine", and
  month names in Bosnian, Croatian and Serbian, Latin or Cyrillic, in any case form ("decembra", "prosinca",
  "септембром"). February of an unknown year may have 29 days. A date in digits is `probable` (digits can be
  something else); a date with a month name is `certain`.
- Deadlines: only a date with a year after a strong deadline word (najkasnije, najdalje, najduže, zaključno sa,
  u roku do) counts. "do <date>" alone is as often a cut-off ("diplome izdate do 6. aprila 1992. godine") and is
  left out. A strong word can also close a period the provision counts ("poseban staž … računa se … a najdalje do 19.
  juna 1996. godine"): such a date, once read in its sentence, is listed in `text.py` `PERIOD_ENDS` and left out (MH-393). "do juna 2004" and "do kraja 2019. godine" are read as the last day of the month or year. The
  deadline is compared with the act's **first** publication: `meta.json` `"published": {"issue", "date", "source"}`,
  else a date printed right after the first issue in `"gazette"` ("31/23 (28. 4. 2023)") unless that issue is a
  consolidated text. A provision added by a later amendment was published later still, so a deadline past at the
  first issue was past then too; a deadline in an act with no publication date is counted as unresolved. Add
  `published` (read from the gazette or its act list, never guessed) when a deadline needs it; `fetch_act.py` keeps
  it on a re-fetch, and a recipe that writes `meta.json` itself must write it too (`rs_education.py`).
- Repeated words: the same word twice on one line, one space apart. Roman numerals ("I I"), point labels, "da da"
  (often "da da" = "that (he) gives"), the end of a hyphenated word ("PDV-u u roku", MH-73), repetitions across a
  line break and two cells of one table row that print
  the same word (`TABLE_CELLS` in `text.py`, with the row: "TETANUS TETANUS", Bosnian and Latin names; MH-283) and
  two different words spelled alike (`TWO_WORDS`, with the sentence: "u svojoj poreznoj prijavi prijavi poreznu obavezu",
  noun and verb; MH-288) are left out. An entry is `probable`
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
  on them, read every new entry against `articles.jsonl`, and commit the act's file in `findings/lint/`, `findings/lint.json`, the
  generated Lean files and `FINDINGS.md`. Ids of entries already recorded are kept; new ones are reserved, so parallel
  sessions never take the same. Never edit an entry or an id by hand.
- Amendment regression lint (pilot, MH-353; `docs/amendment-lint.md`): `python3 scripts/lint/amendment.py` lints an
  act before and after an amendment in one run (the text before rebuilt by undoing `amend.py` edits, or a draft's
  edits applied to the act as it stands) and lists defects as new (stale where the citing text was not edited),
  persisting and resolved, plus `shifted_ref` (a reference to "st. N" whose paragraph the amendment moved). It
  writes nothing to `corpus/` or `findings/`; its output is a review aid, not an entry or a finding. Maintenance runs it
  on every amended act through `scripts/maintenance/delta.py` (`maintenance.md`).
