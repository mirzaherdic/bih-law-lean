# Sources: Tuzlanski kanton: health care, health institutions and insurance

Part of `corpus/sources/canton-tuzlanski.md`, which names the other parts; moved here word for word.

## Tuzlanski kanton: health care laws (MH-168)

Roadmap phase 5, Tuzlanski kanton, health. Recipe: `scripts/corpus/tk_health.py` (reads the issues with
`tk_education.py`); edit list `scripts/corpus/amendments/canton-tuzlanski-zakon-o-zdravstvenoj-zastiti-tuzlanskog-kantona.json`
(3 edits). Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o zdravstvenoj zaštiti Tuzlanskog kantona | Službene novine TK 12/25 (item 689, pp. 1433–, Serbian edition, Cyrillic; Assembly, 29. 7. 2025, Broj: 01-02-174-17/25), 2/26 (item 135, Croatian; Zakon o izmjenama i dopuni, 29. 1. 2026, Broj: 01-02-56-4/26) | **Ingested**, 2/26 applied (čl. 80 st. (4) replaced, st. (5) deleted; 'članak 140. stavak (2),' inserted into čl. 220); 223 articles, 1 111 norms |
| Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla (later 'Univerzitetski klinički centar Tuzla') | register 1997 (entry 15; the register's page column reads 7/161), amending laws in the registers of 1998 (entry 5) and 2002 (item 89) | **Ingested in MH-731** (section below). MH-168 had filed it as a follow-up; whether it still applied was open: 12/25 čl. 221 st. (2), (3) keeps the UKC's status 'until the founding rights are taken over' and names no law it repeals; the Assembly repealed its *decision* on taking over the founding rights in 9/23 (item 597). 1997–2002 issues are old scans or YU-font pages, not read |
| Zakon o preuzimanju prava osnivača prema RO Zavod za zdravstvenu zaštitu | register 1997 (entry 6) | Not ingested: repealed by the Zakon o prestanku važenja … 2/14 (item 116) |
| Zakon o preuzimanju dijela osnivačkih prava i obaveza nad Centrom za rehabilitaciju ovisnika o psihoaktivnim supstancama Smoluća | register 2012 (item 571) | **Ingested in MH-731** (section below; a founder's law on a public institution for the residential rehabilitation of addicts, with some health care among its activities) |
| Zakon o Zavodu zdravstvenog osiguranja (Tuzlanskog kantona) | register 1999 (item 304), amended 7/15 (item 384), 14/16 (item 979) | **Ingested in MH-731** (section below), with 15/13 (item 521), which the MH-168 search had not listed |

Files (`https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/<file>`): 2025/Sluzbene_novine_TK_BR_12-2025.pdf (12/25),
2026/Sluzbene_novine_TK_BR_2-2026.pdf (2/26); both with a text layer and ToUnicode maps (`pdf_text.py` reads them as
printed).

How the current version was found: the Assembly's chronological registers 1994–2025 (all linked on the page now,
2014 included) searched for law titles with 'zdravstv', 'bolnic', 'apotek', 'ljekarn', 'lijek', 'pacijent', 'zarazn',
'medicin', 'klini', 'lječilišt' and their Cyrillic forms, and for 'preuzimanj', 'prestanku važenja', 'osnivačkih prava'
(founder laws of health institutions); the text of the issues 12/25–18/25 and 1/26–14/26 (15/26 and later return 404 on
2026-12-20) searched for 'zdravstvenoj zaštiti' / 'здравственој заштити'. The register of 2025 lists the law ('Zakon o
zdravstvenoj zaštiti Tuzlanskog kantona 12/1433'); 2/26 is the only act that amends it; the bylaws of 2026 cite it as
'12/25' (1/26, 3/26, 8/26). Health care in the canton is otherwise governed by the FBiH laws (12/25 cites the Zakon o
zdravstvenoj zaštiti Federacije BiH, čl. 57, 58) and by Government and Assembly decisions and ministerial rulebooks, not
laws (e.g. the Pravilnik o zdravstvenom savjetu Ministarstva zdravstva TK, amended in 12/23; decisions on co-payments, on networks,
on the founding rights of the Opšta bolnica Gračanica 7/15, 8/21).

Quirks: 12/25 does not divide words at a line end; every line-end hyphen joins a compound ('здравствено-' /
'статистичке'), so all are kept (22). The layout step leaves the first division title 'I ОСНОВНЕ ОДРЕДБЕ' under the act's
title (Cyrillic capitals with no full stop, which `fetch_act.split_articles` does not take for a title there) and the
three sentence-case section titles of division VIII at the end of the article before; `tk_health.py` corrects both. Three
penal items whose reference the layout broke before an article number are rejoined (`rejoin`). Kept as printed: the
repeated paragraph numbers of čl. 201 and 207, the lists that skip a letter (čl. 158, 161), Latin look-alike letters
inside Cyrillic words ('лицa', 'oвисности') and the slips listed in `meta.json`.

## Tuzlanski kanton: health institutions and the health insurance institute (MH-731)

Follow-up of MH-168. Recipe: `scripts/corpus/tk_health.py` (`NEW_ACTS`; `--only SLUG`), reading the issues with
`tk_education.py`; edit lists `scripts/corpus/amendments/canton-tuzlanski-<slug>.json`; the transcription of 14/16 in
`scripts/corpus/transcribed/`. Searched on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla | Službene novine Tuzlansko-podrinjskog kantona 9/97 (item 410, pp. 213–, Bosnian and Croatian; Assembly, 10. 7. 1997), 1/98 (item 584; Zakon o izmjenama i dopunama …, 28. 1. 1998), Službene novine Tuzlanskog kantona 6/02 (item 89; 16. 4. 2002) | **Ingested** (Bosnian text), the two amending laws applied (21 edits); 28 articles (čl. 10a, 25a inserted); 79 norms. Not repealed: see "Status" below |
| Zakon o preuzimanju dijela osnivačkih prava i obaveza nad Centrom za rehabilitaciju ovisnika o psihoaktivnim supstancama Smoluća | 9/12 (item 571, p. 1083, Serbian edition, Cyrillic; Assembly, 18. 7. 2012) | **Ingested** as published (no amending act); 12 articles, 21 norms |
| Zakon o Zavodu zdravstvenog osiguranja (Tuzlanskog kantona) | 14/99 (item 304, pp. 521–, Bosnian and Croatian; Assembly, 29. 10. 1999), 15/13 (item 521, p. 1626, Bosnian), 7/15 (item 384, p. 1021, Serbian, Cyrillic), 14/16 (item 979, p. 1137, Bosnian) | **Ingested** (Bosnian text), the three amending laws applied (12 edits); 29 articles (čl. 18a inserted by 15/13, replaced by 7/15); 111 norms |
| Odluka o preuzimanju osnivačkih prava nad JZU Univerzitetski klinički centar Tuzla; Odluka o stavljanju van snage … | 12/13 (item 398), 9/23 (item 597) | Read for the UKC law's status; decisions of the Assembly, not ingested |

Files (each the Wayback Machine's capture of `https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/<file>`, fetched as
`https://web.archive.org/web/<time>id_/<url>`): 1997/sl_novine_9-1997.pdf (20240808012219), 1998/sl_novine_1-1998.pdf
(20240808010323), 1999/sl_novine_14-1999.pdf (20240808050009), 2002/sl_novine_6-2002.pdf (20240808020046),
2012/Sluzbene_novine_TK_broj_9.pdf (20240808011430), 2013/Sluzbene novine TK br. 15 - 2013.pdf (20240809054959, as
MH-172), 2015/Sluzbene novine TK br 7 2015.pdf (20240808021338); read for the status only: 2013/sluzbene novine tk br.
12 - 2013.pdf (20240808092841), 2023/SluzbenenovineTKBR9-2023.pdf (20240808012421). The issues 1997–2002 are named
`sl_novine_<n>-<year>.pdf`, those of 2012 `Sluzbene_novine_TK_broj_<n>.pdf` (some `SluzbeneNovineTK_<n>-2012.pdf`).
14/16 (2016/Sluzbene_novine_TK_br_14_2016.pdf, 79 MB) has two captures: the one of 2024-08-09 is listed in the CDX index
but every request for it is redirected to the one of 2026-05-13, which is cut at 5 MiB and does not open (as 2/26 in
MH-172). Its amending law is transcribed from the scan the Zavod zdravstvenog osiguranja Tuzlanskog kantona posts
(zzotk.ba → 'Pravni propisi' → 'Zakoni', `wp-content/uploads/2021/12/Izmjene-i-dopune-Zakona-o-zavodu-zdravstvenog-osiguranja.pdf`:
pages 1–2 are the text pages of 15/13, page 3 a scan of 7/15's page with item 384 (the same text as the Assembly's issue),
page 4 a scan of p. 1137 of 14/16); the Zavod also posts the law of 14/99 as a typed text
(`…/Zakon-o-Zavodu-zdravstvenog-osiguranja.pdf`, not a gazette page; not used).

How the versions were found: the Assembly's chronological registers 1994–2025 (the copies downloaded in MH-168 and
MH-172 on 2026-12-20; the site itself still answers with its 'Security Check Required' page on 2026-12-21, not bypassed)
searched for 'Klini', 'preuzimanju prava osniva', 'osnivačkih prava', 'Smoluć', 'ovisnik', 'Zavodu zdravstvenog
osiguranja', 'prestanku važenja', 'stavljanju van snage' and their Cyrillic forms. The 1997 register's text layer
reads its page column out of order (it puts '7/161' next to the UKC law); the law is in 9/97, pp. 213– (1/98 and 6/02
cite it as '9/97'); the registers of 1998 (entry 5)
and 2002 (item 89) give its two amending laws, which 6/02 confirms ('9/97 i 1/98'). The register of 2013 lists 15/13 (item
521) besides 7/15 and 14/16 (MH-168 had listed only the latter two); 15/13 cites the law as '14/99' alone. The registers
of 2000, 2002, 2003 and 2004 are scans with an OCR text layer of poor quality, searched with loose patterns; for the
insurance law, 15/13's citation rules out an earlier amendment.

Status of the UKC law: no law repeals it. The Assembly's Odluka o preuzimanju osnivačkih prava nad JZU Univerzitetski
klinički centar Tuzla (12/13, item 398, 26. 7. 2013; under čl. 234 st. 2 and čl. 54 of the FBiH Zakon o zdravstvenoj
zaštiti 46/10) took over the founder's rights together with the Federation, renamed the institution 'JZU
Univerzitetsko-klinička bolnica Tuzla' and referred its activity, financing and organs to the federal health care law,
the Zakon o ustanovama and other acts; the Assembly consented to the statute of the 'JZU Univerzitetsko-klinička
bolnica Tuzla' the same day (item 399). The Odluka o stavljanju van snage of 31. 5. 2023 (9/23, item 597) repealed the
decision of 2013 and names no other act. The Zakon o zdravstvenoj zaštiti Tuzlanskog kantona (12/25) čl. 221 st. (2)
keeps the institution's status and name 'JZU Univerzitetski klinički centar Tuzla' and st. (3) keeps its management as
established on 21. 8. 2025 until the founder's rights are taken over. The law of 1997 is the only cantonal law on the
UKC's founder found, so it is ingested; how far it governs beside 12/25 and the federal law is noted for the
candidate stage (`corpus/notes/canton-tuzlanski.md`).

Quirks:
- 9/97, 1/98, 6/02 and 14/99 draw their text in Latin YU fonts ('SSTimesNewRomanPS', 'SSHelveticaNeue'; yu_fonts.py:
  latin-yu), with ToUnicode maps that give ASCII for the letters with diacritics, read with `tk_education.LATIN_YU`;
  'q', 'w', 'x' are Latin letters there ('software', 'hardware', 'fax'). Each prints an act in Bosnian and then in
  Croatian under the same item number, so the recipe cuts the Bosnian text at the President's signature ('Predsjednik
  Skupštine …', 'Bosna i Hercegovina Predsjednik').
- These issues divide words at a line end: 'cen-tra', 'pe-riod' (9/97), 'dokumenta-ciju', 'istra-živanja',
  'izvrše-nih', 'zdravs-tvenim', 'zdravs-tvenog' (14/99), 'specijalisti-čke', 'zdrav-stvene' (1/98, 6/02) are joined;
  'Tuzlansko-podrinjskog' and 'zdravstveno-informacionog' keep their hyphens.
- The laws of 1997 and 1999 number no paragraph: each line that is not a dash item starts one (`line_paragraphs`), except
  the seals' texts (čl. 4 of both laws), which are lines of the sentence that introduces them; 14/99's layout joins
  'Bliže odredbe …' (čl. 4) to the seal's line, split again (`item_breaks`).
- 7/15 draws every glyph twice at the same place (an overprint; the text layer interleaves two copies of each line): the
  recipe drops a glyph that repeats one within 1.5 pt on the same line (`overprint_pages`). Its signature line holds
  'Број:' after the President's name, so the amending text is cut after 'с.р.'.
- 9/12 sets its laws in TimesNewRomanPSMT with a ToUnicode map (Cyrillic as printed); its masthead and running heads are
  in Cyrillic YU fonts ('IZDAWE' for 'ИЗДАЊЕ').

## Tuzlanski kanton: health insurance bylaws not yet in the corpus (MH-3105)

Searched on 2026-12-30. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses and from the institute's site; the acts below, except those marked 'In the corpus', are **not in the corpus** and may not be cited until ingested. 'Site only' means that no gazette number was found: the ingest looks for one first.

**Basis.** The institute posts the gazette pages of its acts at `https://zzotk.ba/odluke-i-uredbe/`, `/pravilnici/` and `/zakoni/`; the gazette is at `https://skupstinatk.gov.ba/Dokumenti/sl_novine/YYYY/` (read to 14/26; later issues answered 404). Both sites refuse the bare agent `Mozilla/5.0` with 406 and serve plain `curl`. Ingest: MH-3400 (co-payment, devices, sick pay), MH-3401 (the rest).

| Subject | Act | Gazette (Službene novine TK) | State |
|---|---|---|---|
| Co-payment | Decision | 10/23 (item 629, p. 1466); earlier 17/17 (item 677, p. 1423) | In the corpus (MH-3400) |
| Refund of the premium | Instruction 11/23; 15/23 is a Government decision paying the institute, not an instruction (MH-3400) | 11/23 (item 731, p. 1668), 15/23 (item 846, p. 2140); earlier 5/18, 18/18, 2/19, 7/21, 20/22 | In the corpus (MH-3400) |
| Medical devices | Decree | 11/22 (item 487, p. 1220), changes 17/22 (item 897), 2/24 (item 108, p. 166), 3/26 (item 262, p. 265); earlier 13/18, 18/13 | In the corpus (MH-3400) |
| Medical devices, list | List for 2026 | 1/26 (item 27, p. 19); earlier 18/13, 14/14, 15/15, 5/17, 14/18, 11/19, 1/22, 2/23, 16/23, 2/24 (corrected 3/24), 1/25 | In the corpus (MH-3400) |
| Sick pay | Rulebook | 7/22 (item 390, p. 713), changes 19/23 (item 1123, p. 2758; not 17/23, MH-3400), 8/25 (item 503, p. 1036), 18/25 (item 1053, p. 2574); control 17/17 (item 747) | In the corpus (MH-3400), with the lowest-pay decision of 28. 4. 2022: 10/22 (item 478, p. 1207), not site only |
| Rehabilitation | Rulebook | 7/21 (item 431, p. 969), changes 18/21 (p. 2234), 4/24 (p. 755, corrected 5/24) | In the corpus (MH-3401) |
| Co-financing of services | Rulebook | 2/24 (item 233, p. 271) | In the corpus (MH-3401) |
| Transport costs | Rulebook | 18/18 (item 1098, p. 1926), change 2/24 (item 232) | In the corpus (MH-3401) |
| Treatment abroad | Instruction 1/17 (item 69, p. 33), change 3/25 (item 254, p. 238); pupils and students 7/22 (item 389, p. 712); foreign insurance 11/22 (item 540) | as named | In the corpus (MH-3401) |
| CT, MR, eye tests, screening | Instructions | 4/23 (items 411, 412), 18/23 (item 1074), 16/26 (items 1320, 1321, pp. 1788–1791) | In the corpus (MH-3401); 16/26 from the institute's site |
| Control of contracted institutions | Rulebook | 7/21 (item 432), 2/23 (item 317, p. 217) | In the corpus (MH-3401) |
| Medical commission of second instance | Rulebook | 4/16 (item 337) | In the corpus (MH-3401) |
| Pharmacies | Locations, each year | 5/26 (item 397) | Readable |
| Medicines | Decree on lists of medicines | 10/22 (item 439, p. 1137) | In the corpus (MH-3401) |
| Veterans | Wider rights 11/20 with 17/23, 9/24; rehabilitation and devices 9/24, 1/25 | as named | Readable |
| Other | Contributions 14/22 (item 679, p. 1535); health council 17/22, 12/23 | as named | Readable |
| Other | Own insurance 17/22 (item 982, p. 1802); electronic card 12/22 (item 575), 1/24, 9/24, 16/26 (item 1319); statute 4/16 (item 338, p. 381) | as named | In the corpus (MH-3401) |

- **Assisted reproduction**: 2/22 and an earlier decision, repealed by 11/23.
- **Site only**: procedure for services in short supply (20. 6. 2025).
- **Treatment outside the canton**: no separate act found besides the co-payment, transport and co-financing decisions.
- **Waiting lists**: no act of the canton found. The federal rules apply where they exist; nothing further to search.

## Tuzlanski kanton: co-payment, medical devices and sick pay (MH-3400)

Read on 2027-01-02. Eight acts ingested by `scripts/corpus/tk_health_insurance.py` (issues, pages and notes in `tk_health_insurance_acts.json`) from the whole issues at `https://skupstinatk.gov.ba/Dokumenti/sl_novine/YYYY/`: 17/17, 7/22, 10/22, 11/22, 17/22, 10/23, 11/23, 15/23, 19/23, 2/24, 8/25, 18/25, 1/26, 3/26. SHA-256 of each file in the acts' `meta.json`.

- **Every act is in the gazette.** None had to be taken from the institute's site.
- **Later changes.** The yearly registers 2017 to 2025, the text of the issues 1/22 to 14/26 and the institute's pages name no other act on these subjects. 15/26 and later are not on the gazette's site. The text of 1/23 was not searched (`pdf_text.py` stops on that file with `StopIteration`); the register of 2023 lists nothing in it on these subjects.
- **Annexes.** The co-payment price list and the list of devices are ruled tables, read by their lines. The text layer of 1/26 calls the table's letters white and holds rows cut off at a page's foot a second time; the recipe drops them by height (`BOTTOM`).
- **Not ingested.** Lists of devices before 1/26 and the decree of 13/18, ended and not needed by a later act; the forms after the signatures (11/22, 11/23); the yearly agreement between the Government and the institute on the premium (co-payment decision čl. 4), which is not in the gazette under its own title.
- **Called for, not found.** The managing board's decision on permanent medical conditions (devices decree čl. 15a st. (2), added by 3/26) is not in the issues to 14/26 or on the institute's pages.

## Tuzlanski kanton: health insurance bylaws, the rest (MH-3401)

Read on 2027-01-02. The acts marked 'In the corpus (MH-3401)' above, 16 in all, are in the corpus in the version in force. `meta.json` of each gives its
issues, files and what was not applied.

- **Later changes**: the chronological registers of 2016 to 2025 and the titles in the issues 1/26 to 14/26 were searched. The Assembly's
  site answers 404 for 15/26 to 18/26; the institute posts pages 1788 to 1791 of 16/26 and no page of the others.
- **Numbers found**: the survey did not have the issue of the instruction on care abroad (1/17, item 69, from the register of 2017) and
  was not sure of the decree on medicines (10/22, item 439). Every act of the issue has a gazette number.
- **Treatment abroad**: who is sent abroad is settled by the federal rulebook that the co-financing rulebook names; the canton's
  own acts are those on care during a stay abroad (1/17, 3/25, 7/22) and on co-financing (2/24).
- **Lists of indications** for rehabilitation: only the list in force (4/24) is ingested, as `Prilog`; those of 7/21 and 18/21 are not.
- **Recipe**: `scripts/corpus/tk_health_insurance_bylaws.py`. 1/17 and 4/16 are read from glyph numbers; in 2/23 and 12/22 the layout runs
  another act into an article, which the recipe cuts out ("cut").
- **Seen on the institute's site, not ingested**: the rulebook on the free choice of a doctor, the contributions decision 14/22, the
  decisions on prenatal tests.
- **Next**: norms in MH-3636 and MH-3637, then the search for contradictions in MH-3638.
