# Corpus

Official texts of BiH legislation, split into articles.

```
corpus/
  SOURCES.md                      where each legal order's texts come from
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

Text stays in its original language and script (Latin or Cyrillic) exactly as published.
Normalise only whitespace and hyphenation. Old gazette pages set in a "YU" font (about 1997-2010) draw letters on
ASCII code points, and the Latin and the Cyrillic YU fonts give the same text layer ("Slu`beni glasnik"): before
decoding one, run `python3 scripts/corpus/yu_fonts.py FILE.pdf`, which tells them apart by font name and glyph
widths. Text in a Cyrillic YU font ("CirTimes …", "Times-C") is read in Cyrillic with `yu_font.cyrillic_paragraphs`,
text in a Latin one with `yu_font.decode`; the act's notes name the font and its verdict (MH-407). An act built from a Latin text (an Assembly's adopted text) whose gazette prints it in Cyrillic is written in Cyrillic by `rs_education`'s option `"cyrillic"` and checked word for word against the gazette pages read in Cyrillic, its edit list in Cyrillic (RS Zakon o premjeru i katastru nepokretnosti, MH-413; RS Zakon o stvarnim pravima, MH-412). Latin look-alike letters a page types inside Cyrillic words ('употребa', 'кoje') or as the words 'je', 'a' are read as Cyrillic (gazette page option `lookalikes`), while a unit the page prints in the other script than the conversion gives ('8 m' in Latin letters where the page prints 'м' elsewhere, 'кW') is recorded as printed by `script_fixes`, which may change the script only (RS Zakon o uređenju prostora i građenju, MH-490). A 'Microsoft: Print To PDF' copy whose Cyrillic letters are drawn as vector outlines (one filled path per glyph, Latin, digits and spaces as text) is read glyph by glyph by `scripts/corpus/outline_text.py`: list and draw its glyph shapes (`--clusters`, `--sheet`), label each once in a table under `scripts/corpus/outline_glyphs/` (tied to the file's SHA-256), and the reader does the rest; check the words not in the corpus and every rare shape (MH-414, RS Uredba 71/23). A ruled table in such a copy (an annex) is read cell by cell: the rules are stroked paths and the glyphs filled ones, so the cells come from the stroked segments alone (`scripts/corpus/rs_rehabilitation_annexes_49_23.py`, the List of the RS rehabilitation rulebook 49/23, MH-473). Official texts of laws are not protected by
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

The Izborni zakon BiH numbers its articles per chapter and is cited so ("član 1.5 stav (2)"): its ids are `čl. 1.5`, `čl. 1.2b`,
`čl. 9.12a` (suffix letters in Latin lower case), norms ids `#cl-1.5-2`, `#cl-1.1a-t9`; `part` joins the chapter and sub-chapter
titles (`POGLAVLJE 9 - … / Potpoglavlje A - …`), and `scripts/corpus/election_law.py` builds it (MH-243).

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

An act with no articles that is divided into numbered chapters, each with paragraphs "(1)", "(2)", …, and cited by chapter, paragraph and item ("u poglavlju VIII … u stavu (1) tačka a)"), has one entry per chapter, `"article": "čl. VIII"` with the chapter's title as `heading`, and an unnumbered closing part is an entry named as printed (`"Završne odredbe"`; USK Pedagoški standardi i normativi za predškolski odgoj i obrazovanje, MH-435, `scripts/corpus/usk_preschool_standards.py`).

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
- Labour laws (MH-69): addressees `employer` (poslodavac), `worker` (the act's own term follows: radnik,
  zaposlenik, uposlenik), `job applicant` (kandidat), `trade union` (sindikat), `representative trade union`,
  `works council` (vijeće zaposlenika / savjet radnika), `employers' association`, `labour inspector` (inspektor
  rada), `minister`, `ministry`, `government`, `court`, `head of institution` (rukovodilac institucije, state law);
  a worker group the article singles out follows the word: `worker (under 18)`, `worker (pregnant)`. Value keys
  besides deadlines and fines: `hours_per_week`, `hours_per_week_max`, `hours_per_day`, `hours_per_year_max`,
  `leave_days`, `leave_days_min`, `leave_weeks`, `notice_days`, `notice_days_min`, `notice_days_max`,
  `age_years`, `age_years_min`, `age_years_max`, `percent`, `percent_min`, `percent_max`, `months_min` /
  `months_max` (a period of service or probation), `hours_per_day_max`, `hours_per_week_min`,
  `hours_per_month_min`, `leave_days_max`, `fine_multiplier` (the text doubles the fine), `fine_min_km` /
  `fine_max_km` per addressee (a second norm for the responsible person). FBiH čl. 122–136 and čl. 150–155 are
  extracted from the text that stands, and every norm from them carries a condition that the article ceased to
  apply (Zakon o reprezentativnosti sindikata i udruženja poslodavaca, 103/21, čl. 34, and Zakon o mirnom
  rješavanju radnih sporova, 49/21, čl. 32).
- Labour bylaws (MH-70) use the labour addressees and add `selection committee (komisija)`, `selection committee
  member`, `public employment service`, `competent authority (organ uprave)` for the local self-government body that
  issues work booklets or keeps a register, and `ministry (…)` with the ministry's name. In acts printed in Cyrillic the
  quote stays Cyrillic and the terms in parentheses are transliterated to Latin ("worker (under 18; mlađi radnik)"), so
  they compare with the laws. Passive provisions with no named actor ("радна књижица штампа се …") name the body that
  performs the act under the bylaw. Lists of the content of a form, register sheet or notice are one norm on the
  paragraph, the items summarised in `action`; a list of alternative cases (exceptions, grounds, fines) gets one norm per
  item. Further value keys: `period_months` (a reference period, e.g. the twelve months an allowance is averaged over),
  `retention_years_min`, `applies_from` (an ISO date), `count_max`.
- Tax acts (MH-76, the tax bylaws; the same words as MH-75 drafted for the tax laws) use these addressees where they
  fit: `taxpayer` (the act's own term follows: porezni obveznik, poreski obveznik, obveznik PDV-a, obveznik akcize,
  obveznik indirektnih poreza), `registered taxpayer` (registered in the VAT or indirect taxes register), `tax
  authority` (with its name: Uprava za indirektno oporezivanje, Porezna uprava FBiH, Poreska uprava RS, Porezna uprava
  Brčko distrikta; its regional centre or branch office (regionalni centar, kantonalni porezni ured, ispostava) follows
  where the bylaw names it), `tax inspector` (inspektor), `official` (ovlašteno službeno lice), `director` (direktor of
  the tax authority), `Governing Board` (Upravni odbor UIO), `withholding agent` (isplatilac / platilac prihoda who
  withholds tax), `employer`, `tax debtor` (porezni dužnik), `guarantor` (jamac / garant), `bank`, `importer`,
  `exporter`, `producer`, `recipient of supply`, `minister`, `ministry`, `government`, `court`, `responsible person`,
  `any person`, `other authority` (other public bodies that must supply data). Bylaws add `excise warehouse keeper`
  (ovlašteni držalac akciznog skladišta), `related persons` (povezana lica / povezane osobe), `requester of an
  opinion` (podnosilac zahtjeva za mišljenje) and `applicant` (podnosilac zahtjeva for a certificate, a refund or
  registration). Value keys besides deadlines and fines: `rate_percent` (a tax rate), `percent` / `percent_max` /
  `percent_min` (other shares), `threshold_km` (a registration, turnover or exemption threshold), `amount_km` /
  `amount_km_max` / `amount_km_min` (other fixed sums, per unit where the action says so), `amount_eur`,
  `interest_percent`, `count`, `count_max`, `age_years`, `period_days` (e.g. 183 days of stay), `period_months`,
  `period_years`, `period_years_min` / `period_years_max`, `hours_per_month_max`, `retention_years_min`,
  `applies_from` (an ISO date). A tariff (an excise table, a rate schedule, an amortisation group) is one norm per rate.
  The bylaw conventions of MH-70 apply: Cyrillic quotes stay Cyrillic with Latin terms in parentheses, passive
  provisions name the body that acts, the content of a form or register is one norm on the paragraph, alternative
  cases one norm each; a provision that restates the law it implements is extracted like any other, the law cited in
  `refs` ("Zakon o porezu na dobit čl. 12") where the bylaw names it.
- Public procurement and concession laws (MH-112) use these addressees where they fit: `contracting authority`
  (ugovorni organ), `sectoral contracting authority` (sektorski ugovorni organ), `contracting authority or sectoral
  contracting authority` where the text names both, `economic operator` (privredni subjekat), `tenderer` (ponuđač),
  `candidate` (kandidat, who asked to take part), `group of tenderers` (grupa ponuđača), `supplier` (dobavljač, the
  operator awarded the contract), `selected tenderer`, `procurement committee` (komisija za nabavke), `central
  purchasing body` (centralni nabavni organ), `Public Procurement Agency` (Agencija za javne nabavke), `Procurement
  Review Body` (Ured za razmatranje žalbi, URŽ), `appellant` (žalilac), `Council of Ministers`, `Court of BiH`,
  `responsible person`, `any person`; concessions: `concession grantor` (koncedent; the act's own term follows where
  it differs, e.g. nadležni organ), `concessionaire` (koncesionar), `Concessions Commission` (Komisija za koncesije,
  with its legal order: BiH, FBiH, RS, Brčko distrikt), `tenderer` (ponuđač), `initiator` (podnosilac
  samoinicijativne ponude), `government` (Vijeće ministara, Vlada FBiH / RS / Brčko distrikta), `ministry (…)`,
  `municipality`, `inspector`. Value keys besides deadlines and fines: `threshold_km` (a value class or threshold;
  `threshold_km_min` where the class starts there), `amount_km` / `amount_km_max` / `amount_km_min`, `percent` /
  `percent_max` / `percent_min` (a guarantee, a share), `count` / `count_min` / `count_max` (e.g. the minimum number of
  candidates invited), `period_years` / `period_years_max` (a concession's or contract's duration), `period_months`,
  `period_days`, `retention_years_min`, `applies_from` (an ISO date). A provision that applies only from a later event
  (ZJN čl. 4a and 4b from BiH's accession to the EU, 59/22 čl. 59) carries that as a condition.
- Public procurement bylaws (MH-113) use the procurement addressees and the bylaw conventions of MH-70 and MH-76 (a
  list of a notice's, document's or register's content is one norm on the paragraph; lists of duties, powers, sources
  or exempt cases one norm per item; the law cited in `refs` as "Zakon o javnim nabavkama čl. 87 st. 3"). They add
  `JP NIO Službeni list BiH (publisher of the official gazette)`, `ministry (Ministarstvo finansija i trezora BiH)`,
  `Competition Council of BiH (Konkurencijsko vijeće BiH)`, `public procurement officer` (službenik za javne nabavke,
  lice), `registered user of the Portal`, `applicant`, `procurement committee member`, `director of the Public
  Procurement Agency`, the roles of a joint procurement (`contracting authority (lead of the joint procurement;
  Provoditelj zajedničke nabavke)`, `contracting authority (member of the joint procurement)`, `contracting authority
  (served by a central purchasing body)`) and `e-Procurement system (sistem e-Nabavke, run by the Public Procurement
  Agency)` for what the system does automatically. Further value keys: `deadline_date` (a calendar date, ISO where the
  year is fixed, else in words: "31 March of the current year"), `deadline_hours_min`, `period_minutes` /
  `period_minutes_min` / `period_minutes_max` (an e-Auction's duration), `multiplier_max` (a turnover cap as a multiple
  of the contract value), `hours_per_year`, `hours_min` (training hours), `reports_per_year_min`. Working days are
  `deadline_days` with "working days (radni dani)" in `action`.
- Banking and AML laws (MH-119) use these addressees where they fit: `bank` (banka), `bank (with its organ)` where the
  text names the organ that acts: `supervisory board` (nadzorni odbor), `management board` (uprava), `audit committee`
  (odbor za reviziju), `internal audit` (interna revizija), `compliance function` (funkcija kontrole usklađenosti),
  `risk management function`; `member of a bank's organ` (član nadzornog odbora / uprave), `founder` (osnivač),
  `shareholder`, `qualifying holder` (lice sa kvalifikovanim učešćem / vlasnik kvalifikovanog učešća), `acquirer` (sticalac),
  `branch of a foreign bank` (filijala strane banke), `foreign bank`, `representative office` (predstavništvo), `banking group`,
  `parent entity`, `client` (klijent / korisnik bankarskih usluga, the act's own term follows), `depositor` (deponent),
  `guarantor`, `external auditor` (društvo za reviziju / eksterni revizor), `banking agency` with its name (Agencija za
  bankarstvo FBiH, Agencija za bankarstvo RS; also `banking agency (FBiH or RS)` where a Brčko or state text names either),
  `Agency's management board` (Upravni odbor Agencije), `Agency's director` (direktor), `Agency employee`, `temporary
  administrator` (privremeni upravnik / privremeni upravnik banke), `special administrator`, `liquidator` (likvidacioni
  upravnik), `bankruptcy administrator` (stečajni upravnik), `Deposit Insurance Agency` (Agencija za osiguranje depozita BiH),
  `Central Bank of BiH` (Centralna banka BiH), `Governing Board` (Upravno vijeće Centralne banke), `Governor` (guverner),
  `Council of Ministers`, `Presidency of BiH`, `Parliamentary Assembly of BiH`, `Parliament of the FBiH`, `National Assembly
  of RS`, `government` (Vlada FBiH / RS / Brčko distrikta), `ministry (…)`, `court`, `ombudsman for banking` (ombudsmen za
  bankarski sistem); AML: `obliged entity` (obveznik), `obliged entity (bank)` and the like where the text names a category,
  `AML officer` (ovlašteno lice) and `deputy AML officer`, `FIU` (Finansijsko-obavještajno odjeljenje, FOO, of SIPA),
  `supervisory body` (nadzorni organ: the banking agencies, securities commissions, insurance agencies, tax authorities and
  the others the act lists; the body's name follows where the text names one), `customer` (stranka), `beneficial owner`
  (stvarni vlasnik), `politically exposed person`, `lawyer`, `notary`, `auditor`, `prosecutor`, `competent authority`,
  `responsible person`, `any person`. Value keys besides deadlines and fines: `capital_km_min` (a minimum capital),
  `amount_km` / `amount_km_min` / `amount_km_max`, `amount_eur` / `amount_eur_min`, `threshold_km` / `threshold_eur` (e.g. a
  cash transaction reported or a customer identified from that sum), `percent` / `percent_min` / `percent_max` (capital
  ratios, holding shares, exposure limits), `ratio_min`, `count` / `count_min` / `count_max` (e.g. board members),
  `period_years` / `period_years_min` / `period_years_max` (a term of office), `period_months`, `period_days`,
  `retention_years_min` / `retention_years` (records kept), `deadline_date`, `applies_from` (an ISO date), `age_years_min`,
  `work_experience_years_min` and `ects_credits_min` (a board member's or ombudsman's qualifications), `count_per_year_min` /
  `reports_per_year_min`, `notice_days_min` / `notice_months_max` and the like, `extension_months_max`, `fine_multiplier` (a
  repeated offence). List items labelled with two letters ("aa)", "fff)") or with đ, ž, lj have no `tač.` form: they are
  further norms on the paragraph (or article), the item named at the start of `action` ("(tač. aa) …").
  Penal provisions: one norm per listed conduct (modality `prohibition`), with the fine range of the legal person in
  `fine_min_km` / `fine_max_km`; the responsible person's (or natural person's) range is a further norm on the paragraph
  that names it. A provision that applies only during a transitional period carries that period as a condition.
- Banking and AML bylaws (MH-120) use the banking and AML addressees of MH-119 and the bylaw conventions of MH-70, MH-76
  and MH-113. A bank's organ, committee or function follows the word: `bank (risk committee)`, `bank (head of internal
  audit)`, `bank (general meeting; skupština)`, `bank employee (compliance function)`; likewise `obliged entity (senior
  management; najviše rukovodstvo)`, `member of a bank's organ (nomination committee)`. They add `Agency's director`,
  `Agency employee (ovlašteno lice)`, `applicant (podnosilac zahtjeva)`, `founder (applicant)`, `procurator (prokurista)`,
  `independent valuer` (procjenitelj), `issuer of covered bonds`, and for the NPO Uputstvo `non-profit organisation
  (neprofitna organizacija)`, `Standing Coordination Body (Stalni koordinacioni organ)`, `registration authority`, `ministry
  (Ministarstvo pravde BiH)`; scope and entry-into-force articles may name `this Decision` / `this Pravilnik`. A table that
  maps classes to numbers (risk weights by credit quality step, haircuts, conversion factors, minimum loss rates by days
  past due, the large-exposure charge factors) is one norm on the paragraph that carries it (or one per row group), the
  mapping written out in `action` and each number in `values` with the class last; formulas are one norm saying in words
  what is computed. Value keys besides MH-119's: `risk_weight_percent` (`_min`, `_cqs_1` … `_cqs_6`, and other classes),
  `conversion_factor_percent_<low|medium_low|medium|high>_risk`, `haircut_percent_…` (`haircut_percent_min_<collateral>` for
  the credit-risk floors), `ecl_percent` (`_min`, `_max`, `_min_stage_1`, `_min_dpd_<from>_<to>`), `factor_percent_excess_<from>_<to>`,
  `capital_charge_percent_days_<from>_<to>`, `pfe_factor_percent_…`, `specific_risk_percent_…`, `weight_percent_…` and
  `assumed_rate_change_percent_…` (market risk bands and zones), `ratio_percent_min`, `multiplier`, `days_past_due_min` /
  `days_past_due_max`, `count_per_year`, `count_per_month_min`, `count_per_year_max`, `period_days_max`, `period_months_max`,
  `recovery_period_months`. A provision an amending decision inserts or changes from a later date (RS 70/26 and 103/26 from
  31. 12. 2026) carries `applies_from` and a condition saying what applies until then; a changed number is the new one, the
  old one under `<key>_until_2026_12_30`. A reference that names no existing provision is quoted and cited as printed, with a condition
  "reference as printed: … (no such provision)". Paragraphs printed twice with one number (FBiH Odluka o superviziji čl. 24,
  Uputstvo čl. 19) are cited on the article, with a condition naming the printed paragraph. Two articles printed with one number (FBiH
  Odluka o … saglasnosti za izbor … članova nadzornog odbora i uprave banke 90/17: "Član 10." twice, MH-324) are two entries with that
  id, as the RS Zakon o srednjem obrazovanju does with čl. 173a; norms of the one without numbered paragraphs sit on `čl. N` with a
  condition naming it.
- Health insurance and health care laws (MH-125) use these addressees where they fit: `insured person` (osiguranik /
  osigurano lice, the act's own term follows), `family member of the insured person` (član porodice osiguranika),
  `contribution payer` (obveznik uplate / plaćanja doprinosa; the act's term follows), `employer` (poslodavac),
  `health insurance fund` with its name (Zavod zdravstvenog osiguranja i reosiguranja Federacije BiH, `cantonal health
  insurance institute` (kantonalni zavod zdravstvenog osiguranja), Fond zdravstvenog osiguranja Republike Srpske, Fond
  zdravstvenog osiguranja Brčko distrikta), `health care institution` (zdravstvena ustanova; its kind follows where the
  text names one: dom zdravlja, bolnica, klinički centar, apoteka, zavod za javno zdravstvo), `private practice`
  (privatna praksa), `health care provider` (davalac zdravstvenih usluga / zdravstvena ustanova i privatna praksa,
  where the text names both), `health worker` (zdravstveni radnik; `health worker (doctor)` and the like where the
  text names a profession), `health associate` (zdravstveni saradnik), `chosen doctor` (izabrani doktor / izabrani
  ljekar / porodični doktor), `patient` (pacijent), `head of health care institution` (direktor), `governing board`
  (upravni odbor), `supervisory board` (nadzorni odbor), `expert council` (stručni savjet / stručni kolegij), `ethics
  committee` (etički komitet), `chamber` (komora, with its name), `medical commission` (ljekarska komisija / komisija
  for assessing incapacity), `institute of public health` (Zavod za javno zdravstvo FBiH, Institut za javno zdravstvo
  RS, the cantonal institutes), `accreditation agency` (AKAZ, Agencija za sertifikaciju, akreditaciju i unapređenje
  kvaliteta zdravstvene zaštite RS), `health inspector` (zdravstveni / sanitarni inspektor), `ministry` with its name
  (Federalno ministarstvo zdravstva, `cantonal ministry of health`, Ministarstvo zdravlja i socijalne zaštite RS),
  `Department of Health` (Odjeljenje za zdravstvo i ostale usluge Brčko distrikta), `minister`, `government`
  (Vlada FBiH / RS / Brčko distrikta), `canton`, `Assembly` (Parlament FBiH, Narodna skupština RS, Skupština Brčko
  distrikta), `Mayor` (gradonačelnik), `municipality` / `local self-government unit` (jedinica lokalne samouprave),
  `founder` (osnivač of an institution), `court`, `responsible person`, `any person`; a group the article singles out
  follows the word: `insured person (pensioner)`, `insured person (unemployed)`, `patient (minor)`.
  Value keys besides deadlines and fines: `rate_percent` (a contribution rate), `percent` / `percent_min` /
  `percent_max` (a share of a base, a sick-pay compensation, a co-payment), `copayment_km` / `copayment_km_max`,
  `amount_km` / `amount_km_min` / `amount_km_max`, `age_years` / `age_years_min` / `age_years_max`, `period_days` /
  `period_days_max` (e.g. days of sick leave paid by the employer), `period_months`, `period_years` /
  `period_years_max` (a term of office), `count` / `count_min` / `count_max` (e.g. board members, population per team),
  `work_experience_years_min`, `retention_years_min`, `hours_per_week`, `applies_from` (an ISO date), `deadline_date`.
  A provision an amending act inserted or changed from a later date carries `applies_from`; a provision that applies
  only during a transitional period carries the period as a condition. Penal provisions: one norm per listed conduct
  (modality `prohibition`) with the legal person's range in `fine_min_km` / `fine_max_km`; the responsible person's,
  private practitioner's or natural person's range is a further norm on the paragraph that names it.
  Lists printed with bullets ('•'), dashes or '1.' (no `tač.` form) get one norm per item on the paragraph, the item named in
  `action` ("(item 3) …"); the contents of a statute, plan or study are one norm and a `covered` record. A reference an
  amending act left pointing at a renumbered or missing provision is quoted as printed, cited in `refs` as printed, with a
  condition "reference as printed: … (the provision meant is …)"; "ovog zakona" in an article an amending act inserted is
  read as the amending act where it dates a deadline, and the condition says so. Articles printed "Član 24 brisan Zakonom o
  izmjenama …" (Brčko Zakon o zdravstvenom osiguranju 19/20) are deleted articles like "Član brisan …" (`check_norms.REPEALED`).
- Health insurance bylaws (MH-126) use the MH-125 addressees and the bylaw conventions of MH-70, MH-76 and MH-113. The
  fund's or ministry's organ follows the word: `health insurance fund (director; direktor Fonda)`, `health insurance fund
  (head of branch office)`, `health insurance fund (Commission …)`, `medical commission (first-instance; …)` / `(second-
  instance; …)`; they add `supplier of medical devices (isporučilac)`, `producer of the medical device`, `controller
  (kontrolor Fonda)` and `Expert Commission (Stručno povjerenstvo)`. A staffing standard (a team's composition) is one
  norm per paragraph or item, each post a value `<profession>_count` (a fraction is the share of one full-time post:
  `nurse_higher_education_count: 0.5`), with the population or caseload it serves in `count` / `count_min` /
  `count_max`, `visits_per_insured_person_per_year`, `visit_duration_minutes`, `cases_per_1000_insured_persons`,
  `per_mille`, `beds_count_min` / `beds_count_max`, `population_min` / `population_max`; a co-payment schedule is one norm
  per rate (`copayment_km`, `percent`). Further keys: `document_age_months_max` (findings no older than),
  `quantity_multiplier`, `weight_kg_min`, `code` (a string: the code of a device in the List), `count_per_year` /
  `count_per_year_min`, `period_hours`, `day_of_month`, `start_date` and `period_from` (a date in words: "1 January of the
  following year"). Points of a decision, order or instruction stored as `čl. N` / `čl. I` (FBiH Odluka o osnovnom paketu,
  Naredba, RS Uputstvo) are cited so. A provision an amending bylaw inserted or changed carries a condition naming it and
  `applies_from` where the date differs from the act's (counted as the act says: 'osmog dana od dana objavljivanja' is the
  eighth day after publication). A provision that only points to an annex not in `corpus/` carries the condition "the
  annex is not ingested"; a passive provision that names no body gets the body that acts under the bylaw with a condition
  saying the text names none. The repealed RS rulebook on medical rehabilitation 49/23 (MH-447; its slug ends in `-49-23`, as
  its successor 69/24 has the same title) is extracted like the others; every norm of its čl. 1–17 carries a condition
  naming its repeal by 69/24 from 14. 8. 2024 and the cases 69/24 čl. 16 and 17 keep under it.
  The List of medical devices (Prilog 1 of the RS Pravilnik o uslovima i postupku za obezbjeđivanje medicinskih sredstava,
  MH-462) is written by `scripts/corpus/rs_medical_devices_norms.py` from `rs_medical_devices_norms.json` (English keyed by
  the cell text as printed): one `competence` norm per device row, the addressee the proposer ('Медицинско средство
  предлаже'); `action` names the device, the prescribing columns, the duration or quantity and the contracted supplier;
  `values` carry `code`, `chosen_doctor`, `doctor_specialist`, `fund_decision`, `return_required`,
  `functionality_assessment`, `repair_possible` ("yes" / "no" for 'ДА' / 'НЕ' or an empty cell; `chosen_doctor` "yes
  (doctor of dentistry)" as row 5.1.1 prints it) and the numbers of the duration or quantity (`duration_months`,
  `duration_months_age_under_18`, `duration_months_age_18_to_65`, `duration_months_age_over_65`, `duration_months_age_over_18`,
  `duration_months_age_from_18` and other age bands named so, `duration_years`, `count_per_day` / `_month` / `_year`,
  `count_per_year_group_N` for the numbered patient groups of the diabetes rows, `order_period_months` /
  `order_period_months_max` (the period one order covers), `prescription_period_days_max`); `conditions` are the medical
  indications, one per bullet; `refs` the articles of the column 'Члан из Правилника'; the quote is the whole row. The
  column 'Израда – стандард материјала' (make and material standard) is in the quote only. The notes' norms are written by
  hand in the data file; a passive note that names no body gets the Fund with a condition saying so.
- The Posavski health bylaws (MH-522; Croatian text: 'članak', 'stavak', 'točka'; the minister's rulebooks 3/25, 9/13, 7/04
  and 12/26, the Naputak o radnom vremenu 11/25 and the board-fee decision 4/23, whose points I–IV are `čl. I`–`čl. IV`) use
  the MH-125 addressees in the words of the law's norms (`ministry (Ministarstvo zdravstva i socijalne politike Županije
  Posavske)`, `minister (…)`, `head of health care institution (ravnatelj …)`, `chamber (nadležna komora)`, `governing board
  (Upravno vijeće)`) and add `intern (pripravnik)`, `candidate (kandidat)`, `examination board (ispitno povjerenstvo)`,
  `secretary of the examination board (tajnik povjerenstva)`, `health worker (higher or secondary education; …)`,
  `private practitioner (nositelj privatne prakse)`, `worker (djelatnik)` and `employer (health care institution)` for the
  working-hours instruction, `authorised official of the Ministry`. 9/13 numbers no paragraph (`st. P` by position, as the
  law). Lists printed '1.' or with dashes get one norm per item on the paragraph ("(item N) …"). Value keys besides the
  MH-125 ones: `period_years_min`, `deadline_days_min` (a resit 'najranije u roku od 30 dana'), `fraction` ("1/3" of full
  working hours), `break_minutes`, `hours_min`, `period_hours_min`, `days_per_week`, times as strings (`start_time`,
  `end_time`, `first_shift_start` … `third_shift_end`, `first_turn_start` …, `second_shift_start_two_teams`) and the board
  fees `amount_km_chair` / `amount_km_member`. A provision that only points to an annex not ingested (3/25 Prilog 1–7)
  carries the condition "the annex is not ingested"; a reference to the repealed rulebook 4/04 (9/13 čl. 4, 7, 11) carries
  the repeal by 3/25 čl. 28 as a condition.
- The USK Pravilnik o uvjetima za rad Kantonalne bolnice (MH-477; space, equipment and staff of the cantonal hospital)
  numbers no paragraph, so `st. P` is the P-th printed line that is not a list item (`line_paragraphs`), as the act's
  own 'stava 1. ovog člana' counts. Addressees: `health care institution (bolnica: Kantonalna bolnica)`, a department or
  service after a semicolon (`…; Odjel za urologiju`), `minister (cantonal minister of health; ministar)`, `expert
  commission (stručna komisija)`. Its general building and space conditions (čl. 4, 20, 22, 23, 37, 44, 51) have one norm
  per bullet, as do čl. 61 and 89; a department's inventory of rooms or equipment (čl. 3, 34, 35, 40, 41, 46, 49, 50, 52–55, 69–88) is one norm
  on the paragraph whose `action` names every item in order, with a `covered` record. Areas are `area_m2_min`, lighting
  `lux_min` / `lux_max`. Its references to bullet lists by letter or number ('tačke c) i d) člana 22') and to articles
  that name no equipment ('opremom utvrđenom u članu 38.') are quoted as printed with a condition "reference as
  printed: …" giving the reading taken, or saying that the provision meant is not clear.
- The FBiH Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u
  zdravstvenim ustanovama (5/20, Croatian text: 'članak', 'stavak', 'točka'; MH-514 čl. 1–88, MH-515 čl. 89–222) follows MH-477. Addressees: `health care institution (zdravstvena ustanova)` for the general conditions (čl. 1–17),
  `health care institution (dom zdravlja)` with the activity, room or centre after a semicolon (`…; djelatnost obiteljske
  medicine`, `…; zubotehnički laboratorij`, `…; Centar za rani rast i razvoj`), `health care institution (ustanova za
  palijativnu njegu)`, `health care institution (inpatient; stacionarna ustanova)` (čl. 5 st. 4), `health care institution
  (bolnica)` (čl. 13 st. 2), and `secondary health care (sekundarna razina zdravstvene zaštite)` for the definitions of čl. 88.
  General building conditions (čl. 2) have one norm per item; a room list (čl. 19 st. 2, 20, 25 st. 1, 27, 30 st. 1 and 4,
  35, 38, 42, 45, 54, 57 st. 1, 60 st. 1, 63, 67 st. 1, 72 st. 1, 78 st. 2, 85 st. 1) is one norm on the paragraph naming every
  item in order, with a `covered` record, and an item that carries its own condition or number (čl. 19 st. 2 tač. g, h; 45
  tač. a; 67 st. 1 tač. a, g; 85 st. 1 tač. f) has a further norm of its own. An equipment inventory printed in one paragraph
  is one norm whose `action` names every item in order (in English, the act's misprints noted: 'Ischiara', 'ortoreter'), with
  the condition 'inventory of equipment (minimum, čl. 1 st. 2)'; inventories lettered by room (čl. 31, 58) have one norm per
  item. A staffing standard is one norm per paragraph or item (MH-126): `<profession>_count` (`doctor_count`, `nurse_count`,
  `nurse_higher_education_count`, `nurse_secondary_education_count`, `doctor_specialist_paediatrics_count`, …; `_min` where
  the text says 'najmanje'; one of each post read, with a condition, where the text lists posts without numbers), and ratios
  as `beds_per_doctor`, `beds_per_nurse`, `patients_per_doctor`, `patients_per_nurse_team`, `patients_per_physiotherapist`,
  `hours_per_day`, `nurse_higher_education_percent`. 'U pravilu' is the condition 'as a rule (u pravilu)' on an obligation;
  'preporučena' oprema (čl. 34 st. 1 tač. a) a `permission` with the condition 'recommended (preporučena), not required'.
  Lighting is `lux_min` / `lux_max` (`lux` for a single figure; čl. 4 st. 2 prints the unit once, at the end), areas
  `area_m2_min` / `area_m2_above`, further keys `width_cm_min`, `air_changes_per_hour_min` / `_max`, `probes_count_min`,
  `instrument_sets_count_min`, `tube_sizes_count_min`, `bathtubs_count_min`, `beds_count_max`, `current_ma_min` / `_max`,
  `voltage_kv_min` / `_max`, `rectifiers_count_min` / `_max`, `wavelength_nm_min` / `_max`, `analyses_per_hour_min`. The
  provisions the Pravilnik o izmjenama i dopunama 1/26 wrote (applied in MH-516, its Bosnian text: 'član', 'stav', 'tačka')
  carry a condition naming the 1/26 article, its entry into force (17 January 2026) and day of application (1 January 2027,
  `applies_from`; čl. 118a, 155 st. 3 and 157 st. 3 from 17 January 2026, čl. 76 st. 2 tač. d from 1 July 2027) and that the
  5/20 wording, not in the corpus, applies until then, as the Naredba's 1/26 norms do (MH-411); `health care institution
  (dom zdravlja; …)` takes the activity as 1/26 names it (`patronažna djelatnost / zdravstvena njega u zajednici`,
  `djelatnost imunizacije`, `centar za unapređenje mentalnog zdravlja djece i omladine`, `Centar za promociju zdravlja i
  prevenciju bolesti`), čl. 118a has `health care institution (ordinacija za minimalne invazivne i nehirurške zahvate)` and
  `chamber (…)`, and čl. 217 and 218 as 1/26 wrote them have `minister (cantonal or federal minister of health, by
  competence; …)` and the appeal of 15 days as a `permission`; čl. 89 st. 7 (the old st. 8, renumbered by 1/26) keeps its
  norm with a condition saying so. References that name another title or no existing paragraph (čl. 52 st. 1
  'Zakonom o zaštiti od zračenja i radijacijskoj sigurnosti'; čl. 31 'stavak (1)' in an article without paragraphs) are
  quoted as printed with a condition 'reference as printed: …'.
  Chapters IV–VII (MH-515) add `health care institution (poliklinika)`, `(stomatološka poliklinika)`, `(bolnica)`,
  `(kantonalna bolnica)`, `(opća bolnica)`, `(specijalna bolnica)`, `(lječilište)`, `(zavod)`, `(Zavod za javno zdravstvo
  Federacije BiH)`, `(Zavod za transfuzijsku medicinu Federacije BiH)`, `(zavod za javno zdravstvo kantona)`, `(zavod za
  medicinu rada kantona)`, `(zavod za bolesti ovisnosti kantona)`, `(zavod za sportsku medicinu kantona)`, each with the
  surgery, laboratory, department or space after a semicolon as the text names it (`(poliklinika; ordinacija interne
  medicine)`, `(bolnica; operacijski blok)`, `(opća bolnica; odjel pedijatrije)`); the verification procedure (čl. 215–218)
  has `health care institution (zdravstvena ustanova)`, `competent ministry of health (nadležno ministarstvo zdravstva)`,
  `minister (competent minister of health; nadležni ministar zdravstva)` and `expert commission (stručno povjerenstvo)`. A
  definition article ('Bolnica je zdravstvena ustanova koja …') is a `definition` norm on the institution. Hospital numbers
  are values (MH-496 compares them with the USK rulebook): per-bed areas `area_m2_min` (čl. 145, one norm per item, item f)
  with `distance_between_beds_cm` / `distance_from_wall_cm`), theatres `count_min` with `beds` / `beds_per_additional_theatre`
  (čl. 139 st. 3, the USK keys), `beds_count_min` / `beds_count_max`, `beds_per_bathtub`, `icu_beds_count`,
  `area_m2_per_bed_min`, `area_m2_per_additional_bed_pair`. Staffing lists whose lead-in says 'najmanje' (čl. 155 st. 1, 194,
  205) give every post as `<profession>_count_min` and ratios as `patients_per_<post>_max` / `beds_per_nurse_max`; čl. 155 st. 1
  is a `permission` on the lead-in ('može se oformiti … ukoliko glede kadra ima najmanje', as čl. 21) and one `obligation` per
  item, items f)–q) with the condition that the hospital has that department (čl. 149 requires only five). Dash lists inside
  lettered items are one norm per dash on the item, named "(item N)"; the documents of a verification request (čl. 215 st. 2)
  one norm per item and per dash. Temperatures whose degree sign the text layer lost ('+40C' for +4 °C, čl. 121 st. 2) are
  read with a condition; čl. 191 'hladnjak na 30°C' (no sign) is left unclear. References with no article (čl. 97 'u domu
  zdravlja', čl. 124, 146 st. 1) give the articles read in `refs` with a condition; 'reference as printed' marks čl. 130 tač. b
  ('točkom a) stavka 1.' in an article without paragraphs) and čl. 215 st. 3 ('stavka (1) točka d)'; st. (2) tač. d) meant);
  čl. 202 (headed 'Oprema zavoda za medicinu rada', naming the zavod za javno zdravstvo kantona) is read as the zavod za
  medicinu rada with a condition 'addressee as printed: …'.
- Pension and disability insurance laws (MH-131) use these addressees where they fit: `insured person` (osiguranik;
  the category the act names follows: `insured person (employee; osiguranik zaposlenik / osiguranik radnik)`, `insured
  person (self-employed)`, `insured person (farmer)`, `insured person (religious official)`, `insured person (voluntary
  insurance)`), `beneficiary` (korisnik prava; `beneficiary (pensioner; korisnik penzije)` where the text names a
  pension), `family member` (član porodice; `family member (surviving spouse)`, `family member (child)` where the text
  singles one out), `contribution payer` (obveznik doprinosa / obveznik obračunavanja i uplate doprinosa), `employer`
  (poslodavac), `pension insurer` with its name (Federalni zavod za penzijsko i invalidsko osiguranje, "nosilac
  osiguranja"; Fond za penzijsko i invalidsko osiguranje Republike Srpske, "Fond"), `pension insurer (its organ)` where
  the text names one: `pension insurer (director)`, `pension insurer (governing board; upravni odbor)`, `pension insurer
  (supervisory board)`; `medical assessment body` (Institut za medicinsko vještačenje zdravstvenog stanja, FBiH; organ
  vještačenja Fonda, RS), `tax authority` with its name (Porezna uprava FBiH, Poreska uprava RS), `ministry` with its name
  (Federalno ministarstvo rada i socijalne politike, Ministarstvo rada i boračko-invalidske zaštite RS, the ministries of
  finance), `minister`, `government` (Vlada FBiH / RS), `Parliament` (Parlament FBiH, Narodna skupština RS), `court`,
  `inspector`, `responsible person`, `any person`. Value keys besides deadlines and fines: `age_years` / `age_years_min` /
  `age_years_max`, `insurance_period_years_min` (staž osiguranja), `pension_service_years_min` (penzijski staž),
  `insurance_period_months_min`, `period_years` / `period_months` / `period_days`, `percent` / `percent_min` /
  `percent_max` (a share of a base, a degree of disability, an increase of service), `rate_percent` (a contribution
  rate), `points` (bodovi) and `coefficient` (a personal or general coefficient, a value of a point), `amount_km` /
  `amount_km_min` / `amount_km_max`, `count`, `count_max`, `applies_from` / `applies_until` (ISO dates), `deadline_date`;
  a schedule (age and service by year, the reduction of the pensionable age, the share of the base per degree of
  disability) is one norm per row, the row's year or class last in the key (`age_years_min_2026`, `age_months_min_2014`: the
  age in whole months, so rows with extra months compare; `percent_degree_3`). Further keys: `pension_service_years_below`
  (an exclusive upper bound, "manje od"), `period_from` / `period_until` (ISO dates of a period counted, e.g. the war
  service of 18. 9. 1991 to 23. 12. 1995), `cutoff_date`, `retroactive_period_months` ("za tri mjeseca unazad"),
  `multiplier` (service counted double), `coefficient_min` / `coefficient_max`, `points_per_year` and the like. Penal provisions follow
  MH-119; a provision applying only during a transitional period carries the period as a condition; a provision a
  Constitutional Court decision annulled (RS čl. 95, 166, and parts of čl. 141 and 164) is extracted from the text that
  stands, with a condition naming the decision where a part was annulled.
- Pension and disability insurance bylaws (MH-132: the four RS bylaws in `corpus/`; no FBiH one is ingested) use the
  MH-131 addressees and the bylaw conventions of MH-70, MH-76, MH-113 and MH-126. The Uredba o medicinskom vještačenju
  names the Fund's organs: `medical assessment body (first instance; organ vještačenja u prvom stepenu)`, `(second
  instance; …)`, `(expert at first instance; vještak u prvostepenom postupku)`, `(expert at second instance; …)`, `(review
  body; organ za reviziju)`, `(review experts; …)`, `(head; rukovodilac organa vještačenja)`, `(expert who gave the finding;
  …)`; `pension insurer (deciding body at first instance; organ rješavanja u prvom stepenu)`, `(… second instance …)`,
  `pension insurer (director; direktor Fonda)`, `pension insurer (extraordinary control commission; …)`; and `family doctor
  (doktor porodične medicine)`, `health institution (zdravstvena ustanova)`, `applicant (podnosilac zahtjeva)`. The
  rulebook on increased-duration jobs adds `commission (Komisija za utvrđivanje radnih mjesta …)`, `authorised organisation
  (ovlašćena organizacija)` and `labour inspector`, `trade union`, `worker` as in MH-69; the two lists' 'иновира се' names
  the minister with a condition that the text names no actor. The forms (Прилог 1) and lists (Прилог 2, the lists of
  diseases and impairments, the Methodology) are not ingested: norms pointing to them carry "the annex (…) is not
  ingested", and the lists' norms carry the doubt of the 103/25 amendments whose text was not found. The contents of a
  form or record are one norm on the paragraph (`covered` records where the items are Cyrillic letters); a
  'Подносилац захтјева из члана 3. став 2.' that fits only the employer is kept with a condition saying so. Further
  value keys: `work_experience_years_min`, `age_years_below` (an exclusive bound, 'испод 50 година'),
  `months_effective` / `months_credited_min` / `months_credited_max` (12 months counted as 13 to 18),
  `document_age_months_max`, `count_min`.
- Education laws (MH-144) use these addressees where they fit: `school` (škola; the kind follows where the text names
  one: `school (primary; osnovna škola)`, `school (secondary)`, `school (vocational; stručna škola)`, `school (music)`,
  `school (private)`), `school (its organ)` where the text names the organ that acts: `school (director; direktor)`,
  `school (school board; školski odbor)`, `school (teachers' council; nastavničko vijeće)`, `school (class council;
  odjeljensko vijeće)`, `school (parents' council; savjet roditelja)`, `school (pupils' council; savjet / vijeće učenika)`,
  `school (secretary)`; `institution` (ustanova / obrazovna ustanova where the text does not say school), `teacher`
  (the act's term follows: nastavnik, učitelj, profesor; `teacher (class teacher; odjeljenski starješina / razrednik)`),
  `professional associate` (stručni saradnik: pedagog, psiholog, bibliotekar), `school employee` (zaposleni / radnik
  škole), `pupil` (učenik; a group the article singles out follows: `pupil (with special educational needs)`, `pupil
  (adult; vanredni učenik)`), `parent` (roditelj, also staratelj / hranitelj / usvojitelj where the text names them),
  `founder` (osnivač); higher education: `higher education institution` (visokoškolska ustanova; `university`
  (univerzitet), `college (visoka škola)`, `faculty (fakultet)`, `academy (akademija)` where the text names one), its organs
  `higher education institution (rector)`, `(senate)`, `(governing board; upravni odbor)`, `(dean)`, `(teaching and
  research council; nastavno-naučno vijeće)`, `(students' parliament; studentski parlament)`, `(ethics committee)`;
  `academic staff member` (akademsko osoblje; the title follows: `academic staff member (full professor; redovni
  profesor)`, `(associate)`), `student` (`student (first cycle)`, `student (part-time; vanredni student)`), `candidate for
  enrolment` (kandidat za upis), `candidate for appointment` (kandidat for an academic title or a post), `selection
  committee` (komisija za izbor / konkursna komisija), `accreditation agency` with its name (Agencija za razvoj visokog
  obrazovanja i osiguranje kvaliteta, HEA; Agencija za akreditaciju visokoškolskih ustanova Republike Srpske),
  `recognition centre` (Centar za informisanje i priznavanje dokumenata iz oblasti visokog obrazovanja, CIP),
  `Rectors' Conference` (Rektorska konferencija), `Agency for Pre-primary, Primary and Secondary Education` (APOSO),
  `pedagogical institute` (Republički pedagoški zavod RS; Pedagoška institucija Brčko distrikta), `council` with its name
  (Savjet za razvoj visokog obrazovanja, Savjet za razvoj predškolskog …, Savjet za visoko obrazovanje), `Conference of
  Ministers of Education`, `competent education authority` (nadležne obrazovne vlasti of the framework laws: the entity,
  cantonal and Brčko bodies competent for education), `ministry` with its name (Ministarstvo civilnih poslova BiH,
  Ministarstvo prosvjete i kulture RS, Ministarstvo za naučnotehnološki razvoj, visoko obrazovanje i informaciono društvo
  RS), `Department of Education` (Odjeljenje za obrazovanje Vlade Brčko distrikta), `minister`, `government` (Vijeće
  ministara BiH, Vlada RS / Brčko distrikta), `Assembly` (Parlamentarna skupština BiH, Narodna skupština RS, Skupština
  Brčko distrikta), `Mayor` (gradonačelnik), `local self-government unit` (jedinica lokalne samouprave), `educational
  inspector` (prosvjetni inspektor), `employer`, `court`, `responsible person`, `any person`. Value keys besides deadlines
  and fines: `age_years` / `age_years_min` / `age_years_max` (school age, enrolment), `count` / `count_min` / `count_max`
  (pupils per class, board members, members of a commission), `period_years` / `period_years_max` (a term of office, a
  title's duration), `period_months`, `period_days`, `hours_per_week` / `hours_per_week_max` (working hours),
  `lessons_per_week` / `lessons_per_week_max` (nastavni časovi), `lesson_minutes`, `work_experience_years_min`,
  `teaching_days_min` / `teaching_days_max` (nastavni dani in a school year), `ects_credits` / `ects_credits_min` /
  `ects_credits_max`, `study_years` / `study_years_min` / `study_years_max`, `grade_min` / `grade_max` (ocjena), `percent` /
  `percent_min` / `percent_max`, `amount_km` / `amount_km_min` / `amount_km_max`, `deadline_date`, `applies_from` /
  `applies_until` (ISO dates), `count_per_year` / `count_per_year_max` (e.g. examination periods); also used:
  `grade` with `average_min` / `average_max` (a final grade and the average that gives it), `grade_average_min` (a
  candidate's average), `reelections_max`, `papers_min` / `monographs_min` / `mentorships_min` (selection conditions),
  `teaching_weeks`, `lessons_per_day_max`, `retention` (`"permanent"`). Penal provisions
  follow MH-119 (one norm per listed conduct, the legal person's range in `fine_min_km` / `fine_max_km`, the responsible
  person's a further norm). A provision applying only during a transitional period carries the period as a condition.
  Lists printed "1.", with dashes or bullets, get one norm per item on the paragraph, the item named at the start of
  `action` ("(item 3) …"), except the contents of a statute, plan, programme, register or certificate, which are one norm
  and a `covered` record. Preschool and adult education laws (MH-418) add `preschool institution` (predškolska ustanova;
  `(public)`, `(private)` and its organs as for schools: `preschool institution (governing board; upravni odbor)`, `(director)`,
  `(professional council; stručno vijeće)`, `(professional team; stručni aktiv)`, `(parents' council; vijeće roditelja)`),
  `educator (odgajatelj)`, `child`, `user of services (korisnik usluga; parent)`, `adult education provider (organizator
  obrazovanja odraslih)` (`(formal)`, `(non-formal)` where the text says so), `adult learner (polaznik)`, `adult (odrasli)`,
  `adult education institute (Zavod za obrazovanje odraslih)` (RS; its `Examination Centre (Ispitni centar …)`), `expert
  commission (ekspertna komisija)`, `examination committee (ispitna komisija)`, `andragogical staff member (andragoški
  radnik)`, `head of the Department (šef Odjeljenja za obrazovanje)` (Brčko), `employment service` (Zavod za zapošljavanje);
  value keys `age_months_min`, `age_months_min_creche` / `age_years_max_creche` / `age_years_min_kindergarten`,
  `multiplier` (a fee as a multiple of the lowest net salary), `area_m2_per_learner_min`, `computers_per_learner_min`.
  The Brčko preschool law (MH-424) adds `preschool institution (assistant director; pomoćnik direktora)`, `appointing body
  (čl. 35 st. 2 and 3)` where a passive provision names none, `preschool employee (zaposlenik predškolske ustanove)`,
  `contractor (lice angažovano ugovorom o privremenim i povremenim poslovima)`; value keys `hours_min` / `hours_per_day_max`
  (the compulsory programme), `hours_per_week_direct_work`, `service_years_min` / `service_years_below` (staž of retained staff).
  The RS Zakon o predškolskom vaspitanju i obrazovanju (MH-423) defines "ustanove" (čl. 3 st. 3) as preschool institutions,
  primary schools, schools for children with developmental disabilities, centres for social work and social protection
  institutions: its norms say `institution (ustanova)` where the text says "ustanova" and `preschool institution` only for
  "predškolska ustanova"; further addressees are the act's own bodies (`educational staff member (vaspitno-obrazovni
  radnik)`, `assistant to the educator (saradnik za vaspitača)`, `extended stay leader (voditelj produženog boravka)`,
  `resource centre for inclusive education`, `playroom (igraonica)`, `Public Child Protection Fund (…)`); value keys
  with `_above` are exclusive lower bounds ('više od': `work_experience_years_above`, `hours_per_day_above`,
  `absence_days_above`, `groups_above`), `priority_rank` and `level` order the items of a ranked list.
  In the RS Zakon o srednjem obrazovanju i vaspitanju, the second `čl. 173a` (92/20) has ids
  `#cl-173a.2`, `#cl-173a.3`, … with `article` `čl. 173a`, and a condition naming it ("second čl. 173a, inserted by
  92/20"); the first (59/26) keeps `#cl-173a`. The state framework laws' lists of principles and aims are one norm per item.
- Cantonal education laws (MH-148, the Unsko-sanski kanton laws on primary, secondary and higher education) use the
  MH-144 addressees, with the cantonal bodies named: `ministry (Ministarstvo obrazovanja, nauke, kulture i sporta USK)`,
  `government (Vlada USK)`, `Assembly (Skupština USK)`, `pedagogical institute (Pedagoški zavod USK)`, `council (Savjet za
  visoko obrazovanje)`, `educational inspector`, `canton` (the cantonal budget); further school organs follow the MH-144
  form (`school (assistant director; pomoćnik direktora)`, `school (secretary)`, `school (acting director)`), the school's
  kind `school (primary; osnovna škola)`, `school (secondary; srednja škola)`, `school (public)`, `school (private)`;
  `trainee teacher (pripravnik)`, `teaching assistant` (asistent u nastavi), `subject-teachers' group (stručni aktiv)`,
  `pupils' residence (dom učenika)`, `centre for pupils with developmental difficulties (centar)`; in higher education the
  organs `higher education institution (council of the organisational unit; vijeće organizacione jedinice)`, `(rector, or
  director of a college)`, `(dean, or director of the organisational unit)`, and `academic staff member (<title>)`
  (`academic staff member (docent)`, `(associate; asistent)`). Further value keys: `distance_km` (free transport),
  `duration_years` / `duration_weeks`, `period_years_min` / `period_months_max`, `reelection_count_max`,
  `election_periods_min`, `count_min_publications`, `count_min_books` and the like (selection conditions),
  `grade_average_min_alt` (an average on the other grading scale, "8,0 ili 3,5"), `prison_months_min` /
  `prison_months_max` (a conviction that bars employment), `lessons_per_day_max`, `lessons_per_week_max`. Lists that mix
  one- and two- or three-letter labels ("a)" … "z)", "aa)" … "hh)", "aaa)" … "hhh)") cite the one-letter items `tač. a` …
  `tač. z` (also "q)", "w)", "x)", "y)", which the primary law uses); the longer labels have no `tač.` form
  (check_norms): each such item is a further norm on the paragraph, the item named at the start of `action` ("(tač. aa)
  …") and its `quote` copied from the item's own words, so that `coverage.py` links it. The secondary law's čl. 164
  prints its paragraphs (1)–(4) and then (1)–(3) again: the second run is cited on `čl. 164` with a condition naming the
  printed paragraph. "Ovaj propis" in the secondary law means the law itself. Leads noticed while reading:
  `documentation/leads/mh-148-usk-education.md`. The canton's preschool, adult education and University laws (MH-422) follow the same forms: `preschool
  institution` (predškolska ustanova; `(public)`, `(private)`, and its organs `preschool institution (director; direktor)`,
  `(governing board; upravni odbor)`, `(supervisory board; nadzorni odbor)`, `(professional council; stručno vijeće)`,
  `(professional group; stručni aktiv)`, `(parents' council; vijeće roditelja)`, `(secretary)`), `preschool institution
  employee (zaposlenik)`, `educator (odgajatelj)`, `playroom (igraonica)`, `child (<group>)`; `adult education provider
  (organizator obrazovanja odraslih)`, `adult learner (polaznik)`, `expert commission (ekspertna komisija)`, `Adult
  Education Council (Vijeće za obrazovanje odraslih)`; `University (Univerzitet u Bihaću)` and its organs `University
  (governing board; Upravni odbor)`, `(senate; Senat)`, `(rector; rektor)`, `(vice-rector; prorektor)`, `organisational
  unit (council; vijeće)`, `organisational unit (dean, or director; dekan/direktor)`, `founder (Skupština USK)`. Provisions
  of the University law that 25/17 or 19/25 changed carry a condition "as amended by" / "as replaced by" / "inserted by"
  the amending law with its entry into force. Further value keys: `year_of_life` (`_min`, `_max`), `age_months_min`,
  `hours_total`, `hours_per_day_min` / `_max`, `first_half_from` … `second_half_until` (the pedagogical year's halves),
  `count_from_founder` and the like (a board's members by who appoints them), `ects_credits_min`, `diameter_mm`,
  `founded_on`, `fraction_min` (a string, "1/3"), `education_level_max`, `grade_min` / `grade_max`, `lessons_min`. Leads:
  `documentation/leads/mh-422-usk-education.md`.
  The canton's laws on scientific research and on the recognition of foreign educational qualifications (MH-428, both
  4/21) add `council (Savjet za nauku)` (and `… member`, `… president`), `research institute (naučnoistraživački
  institut; as an organisational unit or as an institution)` and its organs `research institute (council; vijeće)`,
  `(director)`, `(acting director)`, `(professional service; stručna služba)` (written `research institute as an
  institution (…)` where the provision concerns only the institute founded as an institution), `founder (osnivač) of a
  research institute as an institution`, `registrar commission (komisija matičara)`, `professional commission (stručna
  komisija)`, `research staff member (naučnoistraživačko osoblje)` with its title in English (`(scientific adviser)`,
  `(senior research associate)`, `(research associate)`, `(professional adviser)`, `(senior professional associate)`,
  `(professional associate)`: naučni savjetnik … stručni saradnik), `candidate for <title>`; and `recognition authority
  (nadležni organ za priznavanje)` (the Ministry or the higher education institution, čl. 9 and 16), `applicant
  (podnosilac zahtjeva)`, `holder of a foreign educational document`. Further value keys: `percent_min_doctors` /
  `percent_min_masters` (an institute's staff or council), `share_members` (a string, "1/3"), `count_min_papers`,
  `period_months_min_exclusive` ('dužem od tri mjeseca'), `consecutive_terms_max`, `deadline_days_comment` (a second
  time limit in one sentence, for the comment), `applies_until`. Leads: `documentation/leads/mh-428-usk-research-recognition.md`.
- Cantonal pedagogical standards (MH-435, the USK Pedagoški standardi i normativi za predškolski odgoj i obrazovanje) use the MH-148 and MH-422 addressees and cite chapters as articles (`čl. IX st. 2`, `čl. VIII st. 1 tač. a`; ids `#cl-IX-2`, `#cl-VIII-1-ta`); the unnumbered paragraph 31/21 added after chapter XII st. (9) is cited on `čl. XII` with a condition naming it. Further addressees: `nursery (jaslice)`, `preschool institution (kindergarten; dječji vrtić)`, the institution's posts `preschool institution (coordinator; koordinator)`, `(secretary-cashier; sekretar-blagajnik)`, `(bookkeeper; knjigovođa)`, `preschool institution employee (economist; ekonom)` and the other technical posts, `nurse (medicinska sestra/tehničar)`, `professional associate (pedagogue; pedagog)`, `(psychologist)`, `(social worker)`, `(speech therapist-audiologist; logoped-audiolog)`, `(assistant in the educational process; pomoćnik u odgojno-obrazovnom procesu/asistent)`, `health worker (zdravstveni radnik)`, `body adopting a preschool programme`. A staffing table is one norm per row, each post a value `<post>_count` (a fraction is a share of a post: `paediatrician_count: 0.03`) with the groups or children it serves (`groups`, `groups_min` / `groups_max`, `children`, `area_m2`); a group-size table one norm per row (`count`, `count_min`, `count_max`, and `count_mild_difficulties`, `count_severe_difficulties` with their `_min` / `_max` for a group that includes a child with difficulties); a table of weekly hours one norm on the paragraph, the tasks in `action`, `hours_per_week` and the larger items as `hours_per_week_<task>`, with a condition where the hours listed do not add up to the total printed. Further keys: `area_m2_per_child_indoor_min` / `_outdoor_min`, `age_years_above`, `year_of_life`, `hours_total_min`, `period_school_years_max`, `reduction_count`, `meals` with `programme_hours` (`_min`, `_max`, `_above`), `temperature_c` (`_min`, `_max`), `water_temperature_c`, `air_changes_per_hour`, `air_speed_m_per_s_max`, `fraction` (a string, "2/3"), `education_level`, `work_experience_years_above` / `_below`. Provisions an amending act changed carry "as amended by" / "as replaced by" / "inserted by" with its gazette number and day of entry into force (all three entered into force on adoption).
- The USK Pedagoški standardi i normativi za osnovno obrazovanje (MH-444, 20/24) number their articles ("Član 1." …
  "Član 83.") and are cited so (`čl. 30 st. 4 tač. h`); the sentence printed under chapter IV's title outside any article
  is the entry `"Poglavlje IV"` (no norm). They use the MH-148 and MH-435 addressees and add `school (primary; osnovna
  škola)` with its posts `school (secretary-cashier; sekretar-blagajnik)`, `(bookkeeper; knjigovođa)`, `school employee
  (caretaker; domar)`, `(stoker; ložač)`, `(driver; vozač)`, `(cleaner; radnik na održavanju higijene)`, `teacher
  (extended stay; nastavnik u produženom boravku)`, `teaching assistant (pomoćnik u nastavi / asistent)`, `coordinator of
  satellite schools (koordinator područnih škola)`, `centre for the development of inclusive practices (Centar za razvoj
  inkluzivnih praksi)` with `(head; koordinator / voditelj Centra)` and its therapists (`(speech therapist; logoped)`,
  `(occupational therapist; radni terapeut)`, `(sensory therapist; senzorni terapeut)`, …), `mobile professional team
  (mobilni stručni tim)` and `… member`, `expert body (Stručno tijelo za procjenu, praćenje i upućivanje djece s
  teškoćama ili invaliditetom; …)`. Tables follow MH-435 (staffing one norm per row, `<post>_count`; group sizes
  `count_min` / `count_opt` / `count_max`; weekly hours one norm on the paragraph with `hours_per_week_<task>` and a
  condition where the printed hours do not add up to 40); an equipment list is one norm per paragraph or lettered
  sub-list, the main items in `action` and a single standing-out count in `values` (`computers_count`,
  `laptops_count`, …), with a `covered` record where the list has no `tač.` form; area tables use
  `area_m2_per_pupil_min` / `_opt`. Sub-lists numbered "(1)" … again inside a paragraph (čl. 69 st. 2) sit on the
  article with a condition naming the printed number. Lists of a cabinet's equipment in čl. 57–65 carry the condition
  "class teaching (razredna nastava)", in čl. 67–81 "subject teaching (predmetna nastava)". Oddities of the printed
  text (hours that do not add up in čl. 15 st. 4 and čl. 48, the words out of order in čl. 35 st. 2, the mislabelled
  tables of čl. 30) are conditions of the norms concerned.
- The USK Pedagoški standardi i normativi za srednje obrazovanje (MH-452, 2/23 with 23/23 and 28/24) follow the MH-444
  forms with `school (secondary; srednja škola)`, `school centre (školski centar)`, `pupils' residence (dom učenika /
  đački dom)`, the associates `professional associate (pedagogue-psychologist; pedagog-psiholog)`, `(psychologist;
  psiholog)`, `(librarian; bibliotekar)`, `(teaching aids operator; rukovalac nastavnom tehnikom)` and the class teacher
  `class teacher (razrednik)`. Class-number tables use `classes_min` / `_opt` / `_max` (and `art_classes_…` for the art
  schools' 'klase'; a range printed '12-16' is `_min_low` / `_min_high`), group sizes `count_min` / `count_opt` /
  `count_max` (ranges `count_min_low` / `_high`), a share of a post per class `<post>_count_per_class`, pupil bands
  `pupils_below` / `pupils_min` / `pupils_max` / `pupils_above`. Provisions an amending act changed carry "inserted by"
  / "as amended by" / "as replaced by" with the gazette number and the day of entry into force (23/23: 27. 10. 2023, on
  publication; 28/24: 2. 9. 2024, on adoption); the paragraphs 28/24 adds without a printed number (čl. 15 st. 7, čl. 16
  st. 4) say so in a condition. Empty table cells (čl. 4 st. 1 tač. a, čl. 10 st. 2), hours that do not add up (čl. 13 st.
  8 against st. 2 and 9; čl. 19 st. 3 and čl. 20 st. 5 rows without hours) and the crossed phrases of čl. 19 st. 2–3 are
  conditions of the norms concerned. Leads: `documentation/leads/mh-452-usk-secondary-standards.md`.
- Cantonal education laws of Županija Posavska (MH-157: Zakon o osnovnom školstvu and Zakon o srednjem školstvu, 12/19 –
  prečišćeni tekst with later amending laws, and Zakon o visokom obrazovanju 1/10, 4/11; Croatian, ijekavian) use the
  MH-144 and MH-148 addressees with the canton's bodies named: `ministry (Ministarstvo prosvjete, znanosti, kulture i
  sporta Županije Posavske)` (the older text says "športa"), `minister`, `government (Vlada Županije Posavske)`,
  `Assembly (Skupština Županije Posavske)`, `canton (Županija Posavska; its budget)`, `pedagogical institute (Zavod za
  školstvo)`, `local self-government unit (municipal/city council; Općinsko/Gradsko vijeće)`, `local self-government
  unit (municipal/city administration body for education; Općinsko/Gradsko tijelo uprave)`, `employment service (Služba
  za upošljavanje Županije)`; school organs in their Croatian names (`school (director; ravnatelj)`, `school (school
  board; Školski odbor)`, `school (teachers' council; Učiteljsko / Nastavničko vijeće)`, `school (class council;
  Razredno vijeće)`), `teacher (učitelj)` in primary and `teacher (nastavnik)` in secondary schools, `teaching assistant
  (asistent u nastavi)`, `pupils' residence (učenički dom)`; in higher education `higher education institution
  (visokoškolska ustanova)`, `university (sveučilište)`, `college (visoka škola)` and the organs `(governing board;
  upravni odbor)`, `(senate; senat)`, `(rector, or director of a college; rektor / ravnatelj visoke škole)`,
  `organisational unit (ustrojbena jedinica)` with its `(council; …vijeće)` and `(dean, or director; dekan /
  ravnatelj)`, `students' representative body (studentsko predstavničko tijelo)`, `registrar commission (povjerenstvo
  matičara)`, `expert commission (ekspertno povjerenstvo)`. The school laws number no paragraph: `čl. N st. P` is the P-th entry of `paragraphs`, as the acts
  cite them ("stavak 3. ovoga članka"); `scripts/corpus/zp_education.py` reads the paragraphs from the justified layout.
  Articles printed "Članak 2.a" have the id `čl. 2a`. Provisions an amending law wrote or changed carry "as amended by"
  / "as replaced by" / "inserted by" with its gazette number and day of entry into force; paragraphs it only renumbered
  carry none. "Ovoga Zakona" in an article an amending law inserted is read as that amending law (a deadline counted
  from its entry into force). Leads noticed while reading: `documentation/leads/mh-157-zp-education.md`.
  The canton's Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj (8/08, 10/16, 11/22, 6/26) and Zakon o
  obrazovanju odraslih (10/19, 4/26) (MH-528) number their paragraphs '(1)', so `st. P` is the printed number; they use
  the MH-418 addressees with the canton's bodies above, `preschool institution (governing board; Upravno vijeće)` (the
  'Upravni odbor' until 6/26), `local self-government unit (municipal/city administration body for education;
  Općinska/Gradska služba nadležna za odgoj i obrazovanje)`, `cantonal ministry of health`, `adult education provider
  (formal; organizator formalnog obrazovanja odraslih)`, `programme deliverer (izvođač programa)`, `Chamber of Commerce
  (Gospodarska komora Županije Posavske)`, `Tripartite Advisory Council (Tripartitno savjetodavno vijeće)`. List labels
  printed out of step with the items (8/08 čl. 20 st. 2, Word's numbering; 6/26's čl. 28 st. 3) stay as printed: the
  first line of a split item carries the item's norm, the next label's line a norm on what it completes. Value keys
  `age_years_above`, `work_experience_years_above` / `_below` (exclusive bounds), `level_max` (a level of education).
  Leads: `documentation/leads/mh-528-zp-preschool-adult.md`.
- Education bylaws (MH-145: the thirteen RS bylaws under the Zakon o srednjem obrazovanju i vaspitanju and the three state
  acts of the Agency for Development of Higher Education and Quality Assurance) use the MH-144 addressees and the bylaw
  conventions of MH-70, MH-76, MH-113 and MH-126 (Cyrillic quotes stay Cyrillic, copied from `articles.jsonl` by script
  because several texts mix in Latin look-alike letters; terms in parentheses transliterated; passive provisions name the
  body that acts, with a condition that the text names none; the contents of a form, register, record, contract or
  diploma one norm on the paragraph with a `covered` record where its items have no `tač.` form; duties, powers,
  prohibitions, documents to submit and alternative cases one norm per item). Examinations: `examination board (ispitni
  odbor)` (the final and matura examinations) with `(president; predsjednik ispitnog odbora)`, `(secretary; sekretar
  ispitnog odbora)`, `examination board member`; `examination committee (ispitna komisija / komisija za polaganje ispita)`
  with `(president)`, `(examiner; ispitivač)`, `(permanent member; stalni član)`, `examination committee member`; `teacher
  (on duty; dežurni nastavnik)`, `teacher (mentor; nastavnik-mentor)`, `teacher (subject teacher; predmetni nastavnik)`,
  `pupil (regular; redovan učenik)`, `pupil (final grade)`, `pupil (music performer; muzički izvođač)`, `pupil (music
  associate – theorist; muzički saradnik – teoretičar)`; the parts of an examination as addressees of definitions
  (`matura examination (maturski ispit)`, `matura work`, `oral examination`, `examination slip (listić)`). Staff and work:
  `teacher (<kind of school or post>)` (`teacher (gimnazija; nastavnik)`, `teacher (practical teaching; master craftsman or
  specialist)`, `teacher (head of a subject teachers' group; rukovodilac stručnog aktiva)`, `teacher (mentor to a trainee;
  mentor pripravniku)`), `professional associate (coordinator of practical training; koordinator praktične nastave)`,
  `(social worker; socijalni radnik)`, `(special educator and rehabilitator; defektolog / specijalni edukator i
  rehabilitator)`, `school employee (worker outside teaching; radnik van nastave)`, `school (satellite class; područno
  odjeljenje)`, `work standards (standardi rada)`, `pedagogical norms (pedagoški normativi)`, `professional-pedagogical
  supervision (stručno-pedagoški nadzor)`. Hiring and dual education: `selection committee (komisija za prijem radnika)`
  and `selection committee member`, `job applicant (kandidat)`, `issuer of the certificate of service`, `mentor (mentor)`,
  `pupil (in the dual system or practical training at an employer)`, `employer (poslodavac)`, `Chamber of Commerce
  (Privredna komora Republike Srpske)`, `Union of Employers (Unija poslodavaca Republike Srpske)`, `Chamber of Crafts and
  Entrepreneurship (Zanatsko-preduzetnička komora Republike Srpske)`; documentation: `form (Obrazac broj N)` for a form's
  printed specification (modality `definition`), `Register (Registar)`, `accreditation agency (authorised person;
  ovlaštena osoba)`, `religious community (nadležna vjerska zajednica)`. Further value keys: `points` / `points_min` /
  `points_max` (a scored hiring criterion, per `period_months` of service where the text says so), `priority_rank` (tie-break
  orders), `absence_hours_min` / `_max` / `_above` (unexcused lessons for a conduct grade), `percent_above`, `grade`,
  `grade_completed`, `decimals`, `fraction_min` ("2/3", a quorum), `duration_lessons`, `duration_minutes_max`,
  `period_weeks_min` / `period_days_min` (an examination period's earliest start after teaching ends), `period_school_years`,
  `deadline_date_august`, `count_above_pupils` / `count_above_candidates` (slips printed beyond the number of pupils),
  `count_per_day_max`, `count_per_week_max`, `pupils_per_day_max`, `preparation_hours_per_lesson` (40-hour week rulebook čl. 5),
  `hours_per_week_per_school_max`, `hours_per_year_teaching_weeks_min`, `lessons_per_week_increase_max`, `hours_per_week_options`
  (a string, "20 or 40"), `accounting_classes` / `accounting_classes_min` (obračunska odjeljenja of the financing rulebook) and
  staffing as `<post>_count` (`cleaner_count`, `staff_count_per_accounting_class`), `work_time_percent` (a post's share of full
  time), `pupils_per_post`, `<item>_count` for equipment (Uredba čl. 9: `computers_count`, `video_projectors_count`, …),
  `format_mm` (a string, "250 x 353"), `page_count`, `paper_weight_g_per_m2`, `emblem_diameter_mm`. The work standards of
  teachers and professional associates (75/23 čl. 5–11) are one `definition` norm per key task (sub-items "1." of each `tač.`,
  further norms on the item), not obligations: čl. 4 st. 2 calls them a generic framework that does not cover all specific
  duties; their competences are in Prilog 1, not ingested. The state Agency's accreditation criteria, printed after the
  signature as the entry `Kriteriji` (no id form), are one norm per criterion point on `čl. 1 st. 2`, the paragraph that
  makes them part of the decision (`#cl-1-2.2` …, in criteria order): the quote is that paragraph's sentence, the only text
  `check_norms.py` accepts there, and the point's own words are kept verbatim in a condition "Kriteriji, criterion N
  (<title as printed>), point M, verbatim: '…'" (copied by script and checked against the entry). Every norm of the RS Uredba o
  pedagoškim normativima (4/11, adopted under the 74/08 law) carries the condition that it applies under the 2018 law's čl. 175
  only so far as it is not contrary to that law, and a second condition naming the 2018 article it was compared with and the
  result ("not contrary", "possibly contrary …", or no provision found); only čl. 12 item а (religious communities set the
  norms of religious schools, against the 2018 law's čl. 16 st. 2) was found possibly contrary. Cyrillic lettered items (а),
  б), …) have no `tač.` form and are further norms on the article. Provisions an amending rulebook inserted or changed (58/24,
  74/22, 70/23, 80/25) carry "inserted by" / "as amended by" / "as replaced by" with the gazette number and the day of entry
  into force, counted as each act says (the eighth day after publication); čl. 11 of the financing rulebook is read as
  corrected by the Ispravka 5/24. References printed wrongly are quoted as printed with a condition naming the provision
  meant (vocational matura rulebook čl. 26 → čl. 21, LINT-00071). Leads: `documentation/leads/mh-145-education-bylaws.md`.
- The RS Правилник о условима за избор у научно-наставна, умјетничко-наставна, наставна и сарадничка звања (MH-484, 69/23
  with 53/24) uses the MH-144 and MH-145 words. Each article of minimum conditions (čl. 7–26) is one `permission` of the
  `candidate for appointment (kandidat)` on the article, every item a condition '(item N) …' (sub-items printed '1.' inside
  it), quoted from the lead-in and the first line of each item, its law article in `refs` (Zakon o visokom obrazovanju čl.
  81–85). Lists of what a supplementary condition, an artistic reference or a category of journal comprises (čl. 27, 39 st. 2)
  are one `definition` per item; definitions of journals, meetings, textbooks and monographs (čl. 29–37) take the defined thing
  as addressee. Value keys besides MH-144's: `election_periods_min`, `papers_international_min`,
  `papers_prominent_international_min`, `supplementary_conditions_min`, `references_min`, `categories_min`,
  `artistic_achievements_min`, `heterocitations_min`, `reviewers_min`, `reviewers_external_min`, `pages_per_author_min`,
  `characters_per_page`, `self_citations_per_author_min`, `percent_max`. Provisions 53/24 wrote carry 'as replaced by' /
  'inserted by' with its entry into force (26. 6. 2024) and what the 69/23 wording said. Leads:
  `documentation/leads/mh-484-rs-election-rulebook.md`.
- Property and inheritance laws (MH-137) use these addressees where they fit (the act's own term in parentheses):
  inheritance: `testator` (ostavitelj / ostavilac / zavještalac), `heir` (`heir (statutory)`, `heir (testamentary)`,
  `heir (forced; nužni nasljednik)`), `legatee` (isporukoprimac / legatar), `spouse`, `descendant`, `child`, `parent`,
  `adoptee`, `adoptive parent`, `sibling`, `donee` (poklonoprimac), `executor of the will` (izvršitelj / izvršilac
  testamenta), `testamentary witness`, `authorised person` (for the international will), `estate administrator`
  (staratelj zaostavštine / upravitelj nasljedstva), `maintenance provider` / `maintenance recipient` (davalac /
  primalac izdržavanja), `ancestor (predak; ustupilac)` (assignment of property in life), `creditor of the heir`,
  `guardianship authority` (organ starateljstva), `court` (ostavinski sud; `court (judge; sudija)`), `notary` (as the
  court's commissioner), `record-keeper (zapisničar)`, `Notary Chamber`, `Judicial Commission of Brčko District`
  (keeper of the register of wills), `municipality` / `Brčko District` / `Republika Srpska` as heir of last resort;
  property: `owner`, `co-owner` (suvlasnik), `joint owner` (zajednički vlasnik / zajedničar), `unit owner` (etažni
  vlasnik), `community of unit owners`, `building manager` (upravitelj / upravnik), `possessor` (`possessor (in good
  faith)`, `indirect possessor`, `co-possessor`, `possession helper`), `acquirer`, `finder`, `neighbour`, `builder`,
  `servitude holder` (`servitude holder (usufructuary; plodouživalac)`, `(holder of the right of use)`, `(holder of the
  right of residence)`), `owner of the servient property` / `owner of the dominant property`, `holder of a real
  burden`, `holder of the building right` (nosilac prava građenja), `pledgee` / `mortgagee`, `pledgor`, `holder of the
  land debt`, `creditor`, `debtor`; land registers and cadastre: `land register office` (with the court that keeps it:
  zemljišnoknjižni ured, Osnovni sud Brčko distrikta), `land register clerk` (zemljišnoknjižni referent), `land register
  judge`, `applicant` (predlagač / podnosilac zahtjeva), `registered right holder` / `right holder (imalac prava na
  nepokretnosti)`, `cadastre authority` with its name (Republička uprava za geodetske i imovinsko-pravne poslove and
  its `područna jedinica`; općinski organ uprave nadležan za poslove katastra; Odjeljenje za javni registar Brčko
  distrikta), `director of the cadastre authority` (direktor Uprave), `geodetic organisation`, `licensed surveyor`,
  `commission` (komisija za izlaganje / Vijeće za izlaganje podataka), `investor`, `contractor`, `minister`, `ministry`,
  `government`, `court`, `notary`, `responsible person`, `any person`. A legal effect the act states ("nasljednik stiče
  …", "služnost prestaje …", "upis ima dejstvo …") is a `definition` unless the text imposes a duty or a prohibition,
  grants a right or power ("može", "ima pravo") or confers competence on a body. Value keys besides deadlines and fines:
  `period_years` / `period_years_min` / `period_years_max` (prescription, dosjelost, outer limits), `period_months`,
  `period_months_min` / `period_months_max`, `period_weeks_max`, `period_days_max`, `deadline_years_max`,
  `deadline_months_max`, `deadline_days_min` / `deadline_days_max`, `deadline_date` (in words: "31 January of each
  year"), `share` / `share_min` / `share_max` (a fraction as a string, "1/2"), `kinship_degree_max` ("do četvrtog
  stepena": 4), `count` / `count_min` / `count_max` (witnesses, commission members), `notice_months`,
  `extension_days_min`, `age_years_min`, `amount_km`, `percent` / `percent_min`, `applies_from` (an ISO date: from the
  text, or reckoned from the `published` date in `meta.json` by "osmog dana od dana objavljivanja", the day of
  publication not counted), the cadastre law's licence requirements `work_experience_years_min`,
  `work_experience_months_min`, `ects_credits_min`, `study_years_min`, `count_min_first_order_licence`,
  `count_min_second_order_licence`. The RS Zakon o zemljišnim knjigama numbers paragraphs "1.", "2." (`st. 1`,
  `st. 2`); it and the RS Zakon o održavanju premjera i katastra zemljišta apply only in part (`meta.json`): norms are
  extracted from the whole text and do not mark which provisions still apply; norms of the land register law naming
  the court as keeper of the register carry a condition citing the cadastre law čl. 190–191. RS Zakon o nasljeđivanju
  čl. 12 st. 3 is quoted in the 1/09 wording, its norms carrying the doubt of the Ispravka 55/09 (MH-399).
  Articles kept with no text whose repeal `meta.json` records under `repealed` (Brčko Zakon o registru zemljišta
  čl. 161–224, RS Zakon o održavanju premjera čl. 6, 7) need no norm (`check_norms.py`, MH-131). Leads noticed while reading:
  `documentation/leads/mh-137-property.md`. The RS Zakon o stvarnim pravima and Zakon o premjeru i katastru
  nepokretnosti were extracted after their re-recording in Cyrillic (MH-412, MH-413) in MH-417, with the same
  conventions: lists lettered "а)", "б)" in Cyrillic have no `tač.` form, so each item is a norm on its paragraph
  ("(item а) …"); the ZSP paragraphs left numbered (1), (4) by Constitutional Court decisions (čl. 324, 326, 356) are
  cited by the printed number; the Zakon o premjeru i katastru nepokretnosti, which applies only in part, is extracted
  whole like the other two RS laws above. Norms of provisions an amending law worded "од дана ступања на снагу овог
  закона" carry the doubt whether the 2009 law or the amending law is meant.
- The RS Zakon o poljoprivrednom zemljištu (MH-483, Cyrillic) uses the MH-137 conventions and these addressees: `Ministry
  (Ministarstvo poljoprivrede, šumarstva i vodoprivrede)`, `minister (…)`, `government (Vlada Republike Srpske)`, `municipal
  assembly (skupština opštine)`, `assembly of the local self-government unit (…)`, `competent authority of the local
  self-government unit (nadležni organ jedinice lokalne samouprave)`, `local self-government unit (…)`, `owner or user of
  agricultural land (vlasnik, odnosno korisnik poljoprivrednog zemljišta)`, `investor (investitor)`, `lessor (zakupodavac)`,
  `lessee (zakupoprimac)`, `maker of the Osnova (nosilac izrade osnove)`, `agricultural inspector (poljoprivredni inspektor)`;
  penal provisions name `legal person (preduzeće i drugo pravno lice)`, `entrepreneur (preduzetnik)`, `natural person`, and
  the responsible persons. Lists lettered in Cyrillic have no `tač.` form: duties, powers, exemptions, documents to
  submit, inspector's powers and offences are one norm per item on the paragraph ("(item а) …"); the content of the
  programme of use (čl. 54 st. 3) and of the lease contract (čl. 61) is one norm with a `covered` record. Passive
  provisions name the body that acts with the condition "the text is passive and names no actor". Provisions an
  amending law replaced or inserted carry "as replaced by" / "inserted by" with its gazette number and day of entry
  into force (eighth day after publication); čl. 78a and 80a carry the doubt whether "ovog zakona" means the 2006
  law or the amending law. Value keys besides the MH-137 ones: `multiplier` with `cadastral_class` (or `_min` / `_max`,
  Roman numerals as strings) for the change-of-purpose fee (čl. 33), `area_ha_min`, `area_m2_max`,
  `period_economic_years_above`, `count_min_doctors`, `percent_republic` / `percent_municipality` / `percent_local`.
  čl. 53 (annulled, U-8/19) has no norm. Leads: `documentation/leads/mh-483-agricultural-land.md`.
- The RS Zakon o uređenju prostora i građenju (MH-502 čl. 1–85, MH-503 čl. 86–199; Cyrillic) uses the
  MH-483 conventions and these addressees: `Ministry (Ministarstvo za prostorno uređenje, građevinarstvo i ekologiju)`,
  `minister (ministar nadležan za poslove prostornog uređenja i građenja)`, `government (Vlada Republike Srpske)`, `National
  Assembly (…)`, `competent assembly (nadležna skupština)`, `assembly of the local self-government unit (…)`, `bearer of
  preparation (nosilac pripreme)`, `maker of the document (nosilac izrade)`, `investor (investitor)`, `party (stranka)`, the
  administrative authorities as the text names them, and the document itself (`spatial planning document (dokument
  prostornog uređenja)`, `parcellation plan (plan parcelacije)`, …) for what a plan is, contains or must lay down.
  Lists lettered in Cyrillic: definitions, duties, powers, documents to attach, structures for which the Ministry
  issues location conditions (čl. 60 st. 2) and licence requirements (čl. 44) are one norm per item and sub-item ("(item
  г 1) …"); the content of a plan, decision, notice, register or contract (čl. 29–37, 40, 47 st. 4, 54, 63 st. 2,
  78 st. 4) is one norm with a `covered` record, as are cumulative conditions listed in one norm's `conditions` (čl. 8
  st. 2, 4, čl. 9 st. 3). Passive provisions name the body the context gives with "the text is passive and names no
  actor". Provisions 106/15 or 84/19 changed carry "as amended by" / "as replaced by" / "inserted by" with the amending
  article and day of entry into force (31 December 2015, 18 October 2019). Value keys besides the MH-137 ones:
  `coefficient_kr` (čl. 80), `percent_increase_max` (rent, čl. 82), `height_m_min` / `height_m_max`, `area_m2_below`,
  `count_flats_max`, `count_storeys_above_ground_max`, `distance_m_min`, `interval_km_min`, `voltage_kv_min`,
  `power_kw_max_excepted`. Part 2 (MH-503) adds the participants in building as the text names them: `contractor
  (izvođač)`, `designer (projektant)`, `reviser (revident)`, `supervisory body (nadzorni organ)`, `Fund (Fond za zaštitu
  životne sredine i energetsku efikasnost Republike Srpske)`, `Chamber of Engineers (Komora)`, `commission for the technical
  inspection (komisija za tehnički pregled)`, `competent urban-planning and construction inspector (nadležni
  urbanističko-građevinski inspektor)`. The content of a design or permit (čl. 99, 105, 123 st. 2, 132, 149 st. 4) is one
  norm with a `covered` record; the inspector's powers (čl. 171 st. 1), the contractor's and supervisor's duties (čl. 117,
  119), licence requirements and offences are one norm per item. Penal provisions (čl. 176–188а) follow MH-119: one
  `prohibition` per listed conduct with `fine_min_km` / `fine_max_km`, the responsible person's range a further norm on its
  paragraph, and the protective measure (ban on the licensed activity up to six months) a `permission` of `court
  (misdemeanour court)`. čl. 195 (SFRY technical regulations applied until the rulebooks are adopted) is one norm per
  listed regulation. Further value keys: `validity_years`, `update_interval_years`, `interval_years`, `experience_years_min`,
  `ects_credits`, `area_m2_max_excepted`, `count_storeys_max`, `count_storeys_above`, `height_m_above`, `power_kw_above`,
  `percent_energy_below`, `weight_kg_max`, `capacity_l_max`, `volume_m3_max`. Chapter V (čl. 151–168, deleted by 84/19 čl.
  21) has no norm. Leads: `documentation/leads/mh-483-agricultural-land.md` (MH-502 and MH-503 sections).
- The RS Zakon o legalizaciji bespravno izgrađenih objekata (MH-503, Cyrillic) uses the addressees of the Zakon o uređenju
  prostora i građenju and `investor or owner of the illegal structure (investitor, odnosno vlasnik bespravnog objekta)`,
  `authority of the local self-government unit competent for legalisation (…)`, `Republic Administration for Geodetic and
  Property Affairs (…)`. Items are printed "1)" and have the `tač.` form (`čl. 6 st. 3 tač. 4`). The content of the as-built
  design (čl. 6 st. 5) is one norm quoting every item. čl. 8 as 93/22 čl. 2 replaced it and čl. 1а, 12 st. 2, 16 st. 1–2 carry
  "as replaced by" / "inserted by" 93/22 (in force 29 September 2022); dates the act fixes are in `cutoff_date`
  (1991-12-31, 2013-12-31, 2016-12-31, 2018-07-18, its entry into force).
- Property and inheritance bylaws (MH-138: the 16 bylaws in `corpus/`, Brčko 3, FBiH 1, RS 12) use the MH-137 addressees
  and the bylaw conventions of MH-70 and MH-76. Further addressees: wills registers: `Judicial Commission of Brčko District
  (Pravosudna komisija Brčko distrikta BiH)` (`… keeper of the Register`; its `(authorised person of the Register; ovlaštena
  osoba Registra)`, `(responsible person of the Register; odgovorna osoba Registra)`, `(Expert Service; Stručna služba)`),
  `President of the Judicial Commission of Brčko District (predsjednik Pravosudne komisije)`, `authorised user of the
  Register (ovlašteni korisnik)`, `diplomatic-consular mission of BiH (diplomatsko-konzularno predstavništvo)`, `Ministry of
  Foreign Affairs of BiH`, `party to an inheritance contract or renunciation agreement (ugovorna strana)`, `Notary Chamber
  (Notarska komora Republike Srpske)` (`… keeper of the Register of wills`, `(authorised employee; …)`), `lawyer (advokat)`,
  `notary (payer of the fee; obveznik plaćanja)`, `payer of the fee (obveznik plaćanja naknade)`; land registers: `head of
  the land register office (rukovoditelj zemljišnoknjižnog ureda / rukovodilac zemljišnoknjižne kancelarije)`, `president
  of the court (predsjednik suda)`, `court (land register court; zemljišnoknjižni sud)`, `land register clerk (competent;
  nadležni referent)`, `official (the employee receiving requests)`, `land register information system (zemljišnoknjižni
  informacijski sustav)` (automatic steps, FBiH čl. 41c–41d), `interested person (zainteresovano lice / zainteresirana
  stranka)`; cadastre: `cadastre authority (…)` with the unit the text names (`područna jedinica Uprave`, `nadležna
  organizaciona jedinica Uprave`, `organizaciona jedinica Uprave nadležna za poslove tržišta nepokretnosti`, `katastarski
  ured`, `općinski / opštinski organ koji vodi katastar`), `president of the commission (predsjednik Komisije)`, `commission
  members (članovi Komisije)`, `holder of the right in the utility line (nosilac prava na vodu)` (the bylaw's word; the law
  says imalac), `investor (investitor)`, `land user (korisnik zemljišta)`, `enumerator (popisivač)` (mass valuation),
  `right holder (nosilac prava)`; public tender for state property: `commission (Komisija za sprovođenje javnog
  nadmetanja)` with `chair of the commission` and `commission member`, `bidder (učesnik u licitaciji)`, `legal person (pravno
  lice that acquired ownership under Zakon o stvarnim pravima čl. 324)`, `governing body of the legal person (organ
  upravljanja)`, `Republika Srpska; local self-government unit`; `this Pravilnik` / `this Instruction` / `this Decision`
  for definitions, scope, repeal and entry into force. Passive provisions name the body that acts, with a condition "the
  text names no actor" and the article that makes it the actor. The RS land register rulebook's norms that name the court,
  its president, seal or rules (Poslovnik o radu suda) carry the MH-137 condition citing the Zakon o premjeru i katastru
  Republike Srpske čl. 190–191. The Brčko Uputstvo's points are cited as articles (`čl. 22`). Fee tariffs are one norm per
  row (`amount_km`, the band in `estate_value_km_min_exclusive` / `estate_value_km_max`); the land classification
  rulebook's classes and corrections are one norm per row or item (`class_min` / `class_max`, `class_shift`: +1 one class
  weaker, `mark`, `bonitet_class`, `subclass_count_max`, `area_m2_min` / `area_m2_max` / `area_m2_above`). Further value
  keys: `count_sheets` (a number, or a string "50 or 100"), `count_pages`, `deadline_minutes`, `count_digits`,
  `first_digit`, `count_serial_digits` (the enumerator card number), `coefficient`, `scale` (a string), `line_width_mm`,
  `decimal_places`, `standard_deviation_cm_below` (a strict bound), `standard_deviation_multiplier_max`,
  `detail_points_per_control_point`, `certificate_age_years_max`, `segment_length_m_max`, `width_m_below`. Forms and annexes
  (Prilog, Obrazac) are not ingested: norms pointing to them say so in a condition. Provisions an amending rulebook inserted
  or replaced carry "inserted by" / "as replaced by" / "as amended by" with the gazette number (and the day it entered
  into force where it was reckoned). Entry into force has `applies_from` reckoned from the `published` day in `meta.json`
  (+ 8 days for 'осмог дана од дана објављивања'); the three Brčko acts, whose gazette day is not known, have none. Leads
  noticed while reading: `documentation/leads/mh-138-property-bylaws.md`.
- Asylum law (MH-415, state Zakon o azilu) uses these addressees: `Ministry (Ministarstvo sigurnosti BiH)` (the law's
  "Ministarstvo"), `Ministry for Human Rights and Refugees (Ministarstvo za ljudska prava i izbjeglice BiH)`, `Ministry of
  Civil Affairs (Ministarstvo civilnih poslova BiH)`, `Service for Foreigners' Affairs (Služba za poslove sa strancima; its
  organisational unit)`, `Border Police of BiH (Granična policija BiH)`, `Council of Ministers (Vijeće ministara BiH)`,
  `Court of BiH (Sud BiH)`, `centre for social work (centar za socijalni rad)`, `foreigner (stranac)`, `foreigner who
  expressed the intention to apply for asylum (stranac koji je iskazao namjeru)`, `asylum seeker (tražitelj azila)`,
  `refugee (izbjeglica)`, `foreigner under subsidiary protection (stranac pod supsidijarnom zaštitom)`, `refugee or
  foreigner under subsidiary protection` where the text names both, `foreigner under temporary protection (stranac pod
  privremenom zaštitom)`, `guardian (staratelj)`, `competent authority` (the text names no body: non-refoulement, sanctions),
  `this Law`. Grants of status phrased passively ("bit će odobren") name the Ministry, with the condition that the text
  names none. The law cites its own provisions in a short form ("člana 41. (1) a)", "čl. 21. (1)"): `refs` give them as
  `čl. 41 st. 1 tač. a`; a short form naming a paragraph or item that does not exist ('53. (1) a)', '2. (1) n)': čl. 2 and
  čl. 53 number no paragraph; '41. (6)') is quoted and cited as printed with a condition "reference as printed: …".
  Value keys besides deadlines: `period_days_max`, `period_months_max`, `period_years`, `period_years_max`, `period_years_min`,
  `extension_years`, `extension_months`, `extension_count_max`, `extension_days_max`, `total_period_days_max`, `period_months`,
  `period_months_min`, `age_years`, `age_years_min`, `age_years_max`. An action brought to the Court of BiH and the Court's own
  deadline are two norms on the paragraph.
- The RS Zakon o sportu Republike Srpske (MH-433, extracted in part for the health care of athletes) uses these addressees
  where they fit: `athlete (sportista)`, `amateur athlete (sportista-amater)`, `competing athlete (sportista takmičar)`,
  `sports organisation (sportska organizacija)` (`… or other legal person` where a penal provision says so), `republic sports
  federation (republički sportski savez)`, `sports professional (sportski stručnjak)`, `professional in sport (stručnjak u sportu)`,
  `ministry (Ministarstvo porodice, omladine i sporta)`, `minister (…)` with the ministry, and the health insurance words of MH-125
  for the health side (`health care institution (Zavod za medicinu rada i sporta Republike Srpske)`, `health worker (doctor; …)`,
  `health inspector`). A list of contract terms the parties "utvrđuju" is an obligation of both parties, one norm per item;
  the definitions of čl. 21 and the general interest of čl. 108 are one `definition` per item. Value keys as MH-125, plus
  `count_per_year` (examinations a year paid by the Ministry) and `amount_km_min_<case>` (a minimum sum insured per case).
  Its Правилник о здравственој заштити спортиста (47/21, MH-439) uses the same words, with `health worker (doctor; doktor
  medicine – specijalista medicine sporta)` for the specialist who assesses and decides; the content of each kind of
  examination is one `definition` per item ("(item 3) …"), a 'може да садржи' a `permission` of the Zavod, and passive
  duties ('уписују се', 'доставља се') name the doctor and the Zavod with the condition that the text is passive.
- The state Zakon o ministarstvima i drugim organima uprave BiH (MH-479, extracted in part: čl. 12, the Ministry for Human
  Rights and Refugees, for BIH-0164) gives each item of a ministry's list of competences ('nadležno je za: - …', dashes,
  no `tač.` form) one `competence` norm on the paragraph (`čl. 12 st. 1`, ids `#cl-12-1`, `#cl-12-1.2` … in the list's
  order), the action 'is competent for (item N) …', the quote the lead-in and the item joined by ' … '; the addressee is
  `ministry (Ministarstvo za ljudska prava i izbjeglice BiH)` as in the Zakon o azilu. Its paragraphs are not numbered
  but cited by position ('u članu 12. stav 1.'), so `st. P` is the P-th paragraph.
- Cantonal internal affairs laws (MH-152, the USK Zakon o unutrašnjim poslovima and Zakon o policijskim službenicima) use these addressees where they fit: `ministry (Ministarstvo unutrašnjih poslova USK)`, `minister`, `Police Administration (Uprava policije)` (in the Zakon o unutrašnjim poslovima) and `police body (policijski organ: Uprava policije)` (in the police officials law, which defines that term), `director of the Police Administration (direktor Uprave policije)`, `police officer (policijski službenik)` with a group the article singles out (`police officer (suspended)`, `(on probation)`, `(declared surplus)`), `cadet (kadet)`, `candidate`, `candidate for director of the Police Administration`, `civil servant (državni službenik)`, `employee (namještenik)`, `Independent Board (Nezavisni odbor)`, `Public Complaints Board (Odbor za žalbe javnosti)`, `government (Vlada USK)`, `Assembly (Skupština USK)`, `Assembly working body for security (radno tijelo Skupštine nadležno za sigurnost)`, `disciplinary commission`, `second-instance disciplinary commission`, `selection commission (Komisija za izbor)`, `promotion commission (Komisija za unapređenje)`, `Police Board (Policijski odbor)`, `Professional Standards Unit (Jedinica za profesionalne standarde)`, `immediate superior`. Where the Zakon o unutrašnjim poslovima still says 'policijski komesar' because 8/24 čl. 17 did not list the provision, the addressee is `director of the Police Administration (the provision still says policijski komesar; not renamed by 8/24 čl. 17)`. Lists with two-letter, digraph or diacritic labels ('aa)', 'lj)', 'š)') have no `tač.` form: one norm per item on the paragraph, the item named in `action` ('(tač. lj) …'). The table of fines (čl. 112 st. (3) of the police officials law) is one norm per row with `points_min` / `points_max`, `fine_min_percent` / `fine_min_months`, `fine_max_percent` / `fine_max_months`. Further value keys: `term_years`, `ects_credits_min`, `education_level_min`, `members_total`, `period_days_min` / `_max`, `period_years`, `start_hour` / `end_hour`, `duration_hours_max`, `salary_multiplier`, `width_mm` / `length_mm` / `spacing_mm` / `distance_mm` / `angle_degrees` (rank insignia). Provisions an amending law changed carry 'as amended by' / 'inserted by' with its gazette number and day of entry into force (16/17: 7. 10. 2017; 8/24: 16. 3. 2024); the police officials law is an official consolidated text (27/24) and carries none.
- Županija Posavska internal affairs laws (MH-161, the Zakon o unutarnjim poslovima 14/21 and the Zakon o policijskim službenicima
  17/25, in Croatian) use the MH-152 addressees with the acts' terms: `ministry (Ministarstvo unutarnjih poslova Županije Posavske)`,
  `police director (ravnatelj policije)`, `Public Complaints Office (Ured za pritužbe javnosti)`, `Independent Board (Neovisni
  odbor)`, `disciplinary commission (Stegovno povjerenstvo)`, `selection commission (Povjerenstvo za upošljavanje policijskih
  službenika)`, `Professional Standards Unit (Jedinica za profesionalne standarde, JPS)`, `Assembly Commission for Election and
  Appointments (Komisija za izbor i imenovanja Skupštine Županije …)`. Items labelled after 'z)' as 'a1)', 'b1)', … (14/21 čl. 10,
  17/25 čl. 41 st. 1 and čl. 114 st. 1) have no `tač.` form: one norm per item on the paragraph, the item named in `action`
  ('(tač. a1) …'). The table of fines (17/25 čl. 119 st. 3) is one norm per row with the MH-152 value keys. Passive provisions name
  the body that acts with the condition "the text names no actor". Further value keys: `points`, `points_multiplier`,
  `deadline_month` (a calendar month as a deadline: 'do kraja veljače' is 2), `trim_width_mm`, `fraction_max`,
  `insurance_years_min` / `_max`, `imprisonment_months_min`.
- FBiH internal affairs and appointments laws (MH-499, the Zakon o unutrašnjim poslovima FBiH 81/14 and the Zakon o ministarskim,
  vladinim i drugim imenovanjima FBiH) use the MH-152 addressees at the federal level: `ministry (Federalno ministarstvo unutrašnjih
  poslova)`, `minister (federalni ministar unutrašnjih poslova)`, `Police Administration (Federalna uprava policije)`, `director of the
  Police Administration (direktor policije)`, `deputy director of the Police Administration (zamjenik direktora policije)`, `cantonal
  ministry (kantonalno ministarstvo unutrašnjih poslova)`, `Independent Board (Nezavisni odbor)`, `Public Complaints Board (Odbor za
  žalbe građana)`, `government (Vlada Federacije)`, `Parliament working bodies for security (radna tijela Parlamenta Federacije
  nadležna za sigurnost)`, `Constitutional Court of the FBiH`, `Police Academy (Policijska akademija)`, `Academy attendee (polaznik
  Akademije)`; a duty the article lays on two bodies is one norm per body (`.2`) or one norm naming both, separated by ';'. The
  appointments law: `responsible public official (odgovorni javni službenik)`, `selection committee (komisija za izbor)`,
  `candidate`, `interested party (zainteresirana stranka)`, `ombudsman (Ombudsmen za ljudska prava Bosne i Hercegovine)`; its
  paragraphs are printed '1.', items '1.1.' and '(A)' have no `tač.` form (one norm per item on the paragraph, the item named in
  `action`), items 'a)' and '(a)' do. Provisions 65/13 changed carry a condition saying how. Further value keys:
  `times_per_year_min`, `reports_per_month_min`, `consecutive_renewals_max`, `period_months_max`, `count_law_graduates_min`.
- The FBiH Zakon o organizaciji organa uprave (MH-513, 35/05) uses these addressees where they fit: `administrative body (organ
  uprave)`, `federal administrative body (federalni organ uprave)`, `cantonal administrative body (kantonalni organ uprave)`,
  `municipal administrative body (općinski organ uprave / općinska služba za upravu)`, `city administrative body (gradski organ
  uprave / gradska služba za upravu)`, `administrative organisation (upravna organizacija)` with its level, `federal ministry`,
  `federal minister`, `cantonal ministry`, `cantonal minister`, `head of administrative body (rukovodilac organa uprave)`,
  `director (direktor)` of an administration or administrative organisation, `government (Vlada Federacije)`, `cantonal
  government (vlada kantona)`, `municipal mayor (općinski načelnik)`, `city mayor (gradonačelnik)`, `municipal council (općinsko
  vijeće)`, `city council (gradsko vijeće)`, `Parliament of the Federation`, `cantonal legislature (zakonodavno tijelo kantona)`,
  `legal person with public powers (pravno lice sa javnim ovlaštenjima)`, `civil servant (državni službenik)`, `managing civil
  servant (rukovodeći državni službenik)`, `employee (namještenik)`, `inspector (inspektor)`, `federal inspection`, `cantonal
  inspection`, `federal administrative inspector (federalni upravni inspektor)`, `cantonal administrative inspector`, `ministry
  (Federalno ministarstvo pravde)`, `ministry (Federalno ministarstvo finansija)`, `ombudsman (ombudsmen)`, `citizen (građanin)`,
  `canton`, `municipality`, `city`. A passive provision that names no actor ('osnivaju se … zakonom') names the body that acts
  under it. Paragraphs are not numbered but cited by position, so `st. P` is the P-th paragraph. Words only a body can judge
  ('ne izvršavaju … ili ih pogrešno, ili nepravilno izvršavaju', 'ako bi odlaganje … moglo izazvati teže štetne posljedice',
  čl. 85) are quoted in `conditions` with the body that decides them. Further value keys: `inhabitants_min`,
  `reports_per_year_min`.
- The FBiH Zakon o inspekcijama (MH-530, 73/14 with the judgment U-1/15, 19/17) uses these addressees where they fit: `inspector
  (inspektor)`, `federal inspector (federalni inspektor)`, `cantonal inspector (kantonalni inspektor)`, `chief federal inspector
  (glavni federalni inspektor)`, `chief inspector (glavni inspektor)`, `Federal Administration (Federalna uprava za inspekcijske
  poslove)`, `director of the Federal Administration (direktor Federalne uprave)`, `head of inspection body (rukovodilac organa
  nadležnog za obavljanje inspekcijskih poslova)`, `inspection body (inspekcijski organ)`, `federal inspection (federalna
  inspekcija)`, `cantonal inspection body (kantonalni inspekcijski organ)`, `supervised person (subjekt nadzora)`, `government (Vlada
  Federacije)`, `cantonal government (vlada kantona)`, `expert institution (stručna institucija)`, `prosecutor (tužilaštvo)`,
  `court`, `police (policija)`, `legal person`, `responsible person (odgovorno lice u pravnom licu)`, `natural person (fizičko
  lice)`, `registered natural person (fizičko lice registrirano kod nadležnog organa)`. Its paragraphs are printed '1)', '2)'
  (čl. 92 and 99: '(1)'), so `st. P` is the P-th paragraph; a single paragraph is cited on the article (čl. 13, printed '1)'; čl.
  44, printed '2)' after U-1/15 removed st. 1 and 3). Items printed '1)', '(1)' or 'a)' have the `tač.` form, also an item whose
  label equals its paragraph's ('3)' in paragraph '3)', čl. 90 st. 3 tač. 3; also čl. 22 st. 1, 144 st. 2, 147 st. 1, 157 st. 1,
  165 st. 1; MH-540: `check_norms` reads an item on a later line before the paragraph's own label). The linter reads the act's
  'stava 1)' citations (MH-540); čl. 44's 'iz stava 1) ovog člana' names the paragraph U-1/15 annulled, but with that paragraph
  removed the article has one, so the reference reads as that one and no entry is recorded (the linter knows deleted
  articles, not deleted paragraphs). Lettered items under a numbered item (čl. 2 tač. 4 and 5, čl. 97 tač. 1 and 2) are further
  norms on the numbered item. Items printed '1.' (čl. 23) or '-' (čl. 121 st. 2, čl. 133) have no `tač.` form. Penal provisions
  (čl. 165–167): one norm per listed conduct with the paragraph's fine range. Further value keys: `days_per_year_max`,
  `duration_days`, `experience_years_min`, `count_max`.
- The FBiH Zakon o prostornom planiranju i korištenju zemljišta na nivou FBiH (MH-501) uses these addressees: `Parliament of
  the FBiH`, `Government of the FBiH`, `ministry (Federal Ministry of Spatial Planning; Ministarstvo)`, `federal minister`,
  `cantonal ministry of spatial planning`, `canton`, `cantonal legislature (zakonodavno tijelo kantona)`, `cantonal assembly`,
  `municipal council (općinsko vijeće)`, `municipal service for spatial planning`, `holder of preparation (nosilac pripreme)`,
  `plan maker (nosilac izrade)`, `investor (investitor)`, `new investor`, `owner of the building`, `technical inspection
  commission`, `Commission to Preserve National Monuments (Komisija)`, `federal urban planning inspector`, `federal building
  inspector`, `legal person`, `responsible person`, `natural person`, `official`, `authorised person (ovlašteno lice)`. Its
  paragraphs are unnumbered (`st. P` by position) except in the articles 72/24 wrote; lists printed "1." (čl. 32, 48, 49, 84,
  85) and the unlabelled lists of čl. 22b and 55a have one norm per item on the paragraph (`.2`, `.3`, …). Prison terms are
  `prison_months_min` / `prison_months_max`.
- The FBiH Zakon o računovodstvu i reviziji u FBiH (MH-615, 15/21) uses these addressees where they fit: `this Law`,
  `legal person (pravno lice)` (a group the article singles out follows: `legal person (micro; mikro pravno lice)`, `legal person
  (subject of public interest; subjekt od javnog interesa)`, `legal person (parent; matično pravno lice)`, `legal person (in
  bankruptcy or liquidation)`, `legal person (audited; pravno lice kod kojeg se obavlja revizija)`), `entrepreneur (poduzetnik)`,
  `responsible person (odgovorno lice u pravnom licu)`, `qualified person (kvalificirano lice)`, `authorised valuer (ovlašteni
  procjenitelj)`, `inventory commission (komisija za popis)`, `audit firm (društvo za reviziju)` (`… or any member of its network
  (član mreže)` in čl. 71), `founder of an audit firm (osnivač)`, `certified auditor (ovlašteni revizor)`, `licensed auditor
  (licencirani ovlašteni revizor)`, `audit committee (odbor za reviziju)`, `internal auditor (interni revizor)`, `Ministry
  (Federalno ministarstvo finansija)`, `minister (federalni ministar finansija)`, `Audit Chamber (Revizorska komora)` (its organ
  after a semicolon: `Audit Chamber (Assembly; Skupština Komore)`, `(Management Council; Upravno vijeće)`, `(Supervision
  Commission; Komisija za nadzor)`), `Public Oversight Board (Odbor za javni nadzor)`, `member of the Public Oversight Board`,
  `Accounting Council (Savjet za računovodstvo)`, `Commission for Accounting and Auditing of BiH (Komisija za računovodstvo i
  reviziju BiH)` ('Komisija', čl. 2 tač. i), `FIA (Finansijsko-informatička agencija)`, `tax authority (Porezna uprava FBiH)`,
  `professional body (profesionalno tijelo)`, `Government of the FBiH`, `natural person (fizičko lice)`, `any person`. Passive
  provisions name the body that acts, with a condition saying the text names none. Lettered items printed '(a)' (čl. 71 st. 1)
  have the `tač.` form; sub-items printed '1)' under a lettered item (čl. 24 st. 1 tač. c, čl. 71 st. 1 tač. a, g, k, čl. 74 tač.
  c) are further norms on that item, named in `action`. Čl. 127 prints its third paragraph '(2)' again (`coverage.py` key `čl. 127
  ¶3`): its norm sits on `čl. 127` with a quote from that paragraph and the condition "the third paragraph, printed '(2)' again".
  Penal provisions (čl. 127–132): one norm per listed conduct with the paragraph's fine range; the responsible person's range is
  a further norm. References the text misprints (čl. 8 st. 4 'stava (2)', čl. 41 st. 5 'stava (1)', čl. 101 st. 2 'čl. 90. i
  98.', čl. 125 and 134 'člana 2. stav (1) tačka …' in an article of one paragraph, čl. 131 tač. a 'ovog člana') are quoted as
  printed with a "reference as printed" condition. Further value keys: `count_per_year`, `count_per_year_min`,
  `audited_entities_count_min` / `audited_entities_count_max` (čl. 58 st. 5), `terms_count_max`, `period_months_min`,
  `deadline_months_max`.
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

Dates that stay unknown (MH-358):

- RS Одлука о израчунавању капитала банака (6/24) `applies_from`: čl. 149 names no day of application, though st. 3 and
  st. 5 speak of its start and st. 2 and st. 4 point to 30.06.2024 (the FBiH decision 98/23 says 30.06.2024 expressly).
- RS Одлука о великим изложеностима (106/25) `applies_from`: čl. 22 st. 1 ties application to 'примјена члана 292а.
  Закона о банкама Републике Српске', which sets a nine-month alignment period from the amending law 45/25's entry into
  force, not a day; the publication day of 45/25 is not on record from the act list.
- The replaced decisions named in the final articles (e.g. FBiH 44/19, 37/20, 35/25 on credit risk) are not in `corpus/`;
  their dates are unknown and are not recorded here.

