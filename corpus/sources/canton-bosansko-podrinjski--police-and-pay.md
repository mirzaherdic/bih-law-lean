# Sources: Bosansko-podrinjski kanton Goražde: BPK Goražde: internal affairs laws, police and authorities' pay, civil service, weapons and public order

Part of `corpus/sources/canton-bosansko-podrinjski.md`, which names the other parts; moved here word for word.

## BPK Goražde: education, health, internal affairs, spatial planning (MH-184, MH-186, MH-188, MH-190, MH-758, MH-759)

### BPK Goražde: internal affairs laws (MH-188)

Roadmap phase 5, Bosansko-podrinjski kanton Goražde, internal affairs. Recipe: `scripts/corpus/bpk_internal_affairs.py` (the
layout functions of `zdk_education.py` and `usk_education.py`); edit list
`scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-policijskim-sluzbenicima-bosansko-podrinjskog-kantona-gorazde.json`.
Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde (Assembly, 5th regular session, 24. 6. 2015) | 6/15 (item 327, Bosnian, pp. 1019–1046) | **Ingested**; no amending act; 413 norms |
| Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Assembly, 7th regular session, 31. 10. 2019) | 13/19 (item 607, Bosnian, pp. 1785–1841), Ispravka štamparske greške 7/20 (Bosnian, Secretary of the Assembly, 15. 6. 2020), Ispravka štamparske greške 2/21 (Cyrillic, 26. 2. 2021), Zakon o izmjenama i dopunama 11/21 (item 869, Cyrillic, 21st regular session, 15. 11. 2021) | **Ingested**, 7/20 and 11/21 applied (85 edits); 900 norms |
| Zakon o unutrašnjim poslovima BPK 9/10 and the law of 2002 (2/02, 8/02, 10/02, 3/03) | various | Not ingested: repealed by 6/15 čl. 85 (9/10) and by 9/10 |
| Zakon o policijskim službenicima Kantona 12/06, 13/07, 8/08, 17/08, 7/09, 10/18 | various | Not ingested: repealed by 13/19 čl. 146 (the Ministry's page still links 12/06 … 7/09 as the law) |
| Zakon o nabavljanju, držanju i nošenju oružja i municije (10/17, 13/19, 16/23; a draft of a new law, June 2026), Zakon o javnom okupljanju (5/03, 11/15) | various | Not ingested: weapons and public assembly, outside 'internal affairs and police officials' (as for Unsko-sanski, Posavski, Tuzlanski and Zeničko-dobojski) |
| The Government's and the minister's bylaws under both laws (the Government's plan of bylaws, 2/20; Uredba o dodjeljivanju i oduzimanju činova 4/23, amended 15/23; Pravilnik o disciplinskom postupku 12/20; Poslovnik o radu Policijskog odbora, corrected 7/20) | various | Not ingested (bylaws) |

Files: the issues as the Government's archive links them (`https://bpkg.gov.ba/sluzbene-novine/7102/sluzbene-novine-bpk-gorazde/`):
`https://www.bpkg.gov.ba/media/images/2011/07/novine-06-151.pdf` (6/15), `…/novine-13-19.pdf` (13/19), `…/novine-07-20.pdf`
(7/20, the correction on page 222 of the file), `…/novine-02-21-1.pdf` (2/21, page 302) and `…/novine-11-21.pdf` (11/21). The
Assembly's list of laws (`https://bpkg.gov.ba/skupstina/3145/zakoni/`) links the interior law as
`/media/images/2011/05/Zakon-o-unutrašnjim-poslovima-BPK-Službene-novine-06-15.pdf` and no police officials law; the Ministry
of Internal Affairs' 'Zakoni i propisi' (`https://mup.bpkg.gov.ba/ministarstvo/819/zakoni-i-propisi`) links 6/15
(`/media/images/2011/07/novine-06-151.pdf`) and, as the police officials law, only the issues of the repealed law of 2006
(12/06, 13/07, 8/08, 7/09).

How the current versions were found: the text of every issue in the archive (downloaded for MH-186; the issues of 2005–2026 to
15/26) searched for every citation of the two laws with their gazette numbers (Latin and Cyrillic) and for law headings and
corrections ('ISPRAVK', 'ИСПРАВК'). The interior law is cited as '6/15' alone in every later act (the last in Cyrillic in
3/26); the police officials law as '13/19, 7/20, 2/21 i 11/21' from 2022 (the last in 4/26). The chronological law headings of
2019–2026 show no other act on either law; 7/20 and 2/21 are corrections printed under 'ISPRAVKE' with no item number, found by
the citations and then read in the issue.

Quirks:
- The issues of 2015–2021 print each act once, in one language: 6/15, 13/19 and 7/20 in Bosnian, 2/21 and 11/21 in Cyrillic
  (2/21 sets Latin look-alike letters inside Cyrillic words, 'Зaкoну'). The words 11/21 inserts or substitutes are kept in
  Cyrillic as printed; item labels are written in the list's Latin letters (`meta.json` notes).
- Two columns per page; the running header ('Broj 13 – strana 1786' and the date) is printed on one or two lines, and the
  first page's masthead block (issue number, date, 'GORAŽDE', the subscription price) is read after the first column's text:
  both dropped by the recipe.
- The gazette divides words at a line end irregularly ('Up-rave', 'kant-ona', 'policijsk-im'): 638 hyphens dropped in the
  interior law and 1 295 in the police law (most because the act prints the joined word inside a line, the others read and
  listed), compounds kept ('Bosansko-podrinjskog', 'Bonn-Petersburgu'). One hyphen is printed inside a line (the title of
  POGLAVLJE IX, 'UP-RAVE'); 'EU-' / 'ROPOL' (13/19 čl. 36) is joined after the word check.
- Items labelled with a letter with a diacritic or a digraph ('ž)', 'š)', 'nj)': 6/15 čl. 8, 22, 49) and the rows of the
  table of fines (13/19 čl. 124 st. (2)) are joined to the line before by the layout step and are put back on lines of their
  own; three line breaks inside citations are rejoined (13/19 čl. 59, 75, 112).
- 6/15 prints the heading of čl. 81 as '81.' (no 'Član'); 13/19 prints the titles of čl. 40 and 42 without a closing
  parenthesis, and cuts čl. 46 st. (1) tač. d) and čl. 57 st. (1) tač. b) off mid-word (what 2/21 and 7/20 correct).

## BPK Goražde: civil service law (MH-934)

Found by the web search of MH-863, which named 3/18 only. Recipe: `scripts/corpus/bpk_civil_service.py` (with the issue-reading functions of
`bpk_education.py`); edit list `scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-drzavnoj-sluzbi-u-bosansko-podrinjskom-kantonu-gorazde.json`
(31 edits). Whole issues from the Government's archive (`bpkg.gov.ba`), text layer; SHA-256 in the recipes.

| Act | Gazette | Source | Status |
|---|---|---|---|
| Закон о државној служби у Босанско-подрињском кантону Горажде (Assembly, 31. 1. 2018, Broj 01-02-64/18) | 3/18 (6. 2. 2018, item 114; promulgation item 113) | `media/images/2011/07/novine-3-18.pdf`, pp. 1–31; Serbian edition only | **Ingested** (MH-934) |
| Zakon o izmjenama i dopuni (Assembly, 28. 5. 2020, Broj 01-02-323/20) | 6/20 (3. 6. 2020, item 407) | `media/images/2020/06/novine-6-20.pdf`, pp. 34–35 of the file; Serbian | **Applied** |
| Zakon o izmjenama i dopunama (Assembly, 17. 5. 2024, Broj 01-02-294/24; applied from 1. 1. 2025) | 5/24 (21. 5. 2024, item 534) | `media/images/2024/05/novine-05-24.pdf`, pp. 1–3; Bosnian, Latin | **Applied** |
| Presuda Ustavnog suda FBiH U-14/20 (1. 7. 2021) | 7/21 (12. 7. 2021) | `media/images/2011/07/novine-7-21.pdf`, pp. 1 ff. | **Read**: the disputed provisions are constitutional |
| The Assembly's Latin copy of the text adopted on 31. 1. 2018 | — | `media/images/2011/05/ZAKON-O-DRŽAVNOJ-SLUŽBI-31.-REDOVNA-SJEDNICA.pdf` | Witness for divided words; compared word by word |
| Zakon o preuzimanju Zakona o državnoj službi u FBiH (12/11, 13/12) | 12/11, 13/12 | — | Not ingested: repealed by 3/18 čl. 79 |

Amendment check (2026-12-22): the text of every issue of Službene novine BPK Goražde in the Government's archive from
1/17 to 15/26 (133 issues, all with a text layer) was searched, transliterated to Latin, for every amending law,
correction, authentic interpretation, consolidated text or judgment on the law and for the gazette numbers later acts
cite it with. Found: 6/20 and 5/24, applied here, and the judgment U-14/20 (7/21). Later acts cite it as '3/18' to
9/20, '3/18 i 6/20' from 10/20 on and '3/18, 6/20 i 5/24' from 6/24 to 13/26; one citation '15/24' (12/26) is a
misprint (the archive's 2024 volume ends with 12/24). The work programmes for 2019, 2021 and 2025 (9/19, 2/21, 1/25)
plan amending laws; none was published after 5/24. Not checked: issues after 15/26. Quirk: 6/20 mixes Latin look-alike
letters into its Cyrillic; a plain search for 'ДРЖАВНОЈ' misses its text (the table of contents has it).

## BPK Goražde: pay law of the authorities (MH-986)

The special law the civil service law refers to (MH-934). Recipe: `scripts/corpus/canton_pay.py` (with the issue-reading functions of
`bpk_education.py`); edit list `scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-placama-i-naknadama-u-organima-vlasti-bosansko-podrinjskog-kantona-gorazde.json`
(7 edits). Whole issues from the Government's archive (`bpkg.gov.ba`), text layer, Latin; SHA-256 in the act's `meta.json`.

| Act | Gazette | Source | Status |
|---|---|---|---|
| Zakon o plaćama i naknadama u organima vlasti BPK Goražde (Assembly, 28. 12. 2021, Broj 01-02-932/21) | 12/21 (31. 12. 2021, item 960; promulgation item 959), pp. 2293–2309 | `media/images/2011/07/novine-12-21_compressed.pdf` | **Ingested** (MH-986) |
| Zakon o izmjenama i dopunama (18. 10. 2023, Broj 01-02-693/23) | 13/23 (28. 10. 2023, item 1067) | `media/images/2023/11/Broj-13.pdf` | **Applied** (čl. 9, 13, 25, 27, 49) |
| Zakon o izmjenama i dopunama (17. 5. 2024, Broj 01-02-295/24; applied from 1. 1. 2025) | 5/24 (21. 5. 2024, item 536) | `media/images/2024/05/novine-05-24.pdf` | **Applied** (čl. 11, 20) |
| Zakon o naknadama plaća poslanika i plaćama funkcionera (9/07 … 5/20) and the pay decrees 11/07 … 5/19 | 9/07 … 5/20 | the archive | Not ingested: their pay provisions ended by čl. 51 |
| Odluka o uvjetima i načinu ostvarivanja prava (2/22, 1/24, 6/24 …) | various | the archive | Not ingested (bylaw) |

Amendment check (2026-12-23): the archive's list of issues is unchanged since 2026-12-22 (to 15/26). The text of the 72 files from 12/21 to
15/26, transliterated, was searched for amending laws, corrections, consolidated texts, interpretations, repeals and judgments: 13/23 and
5/24 only. Not checked: issues after 15/26.

## BPK Goražde: weapons and public order laws (MH-1647)

Recipe: `scripts/corpus/cantonal_weapons_order.py` (sources and readers: `cantonal_weapons_order_ks_bpk.py`, with the SHA-256 of each file). Files: the canton's gazette archive on bpkg.gov.ba, whole issues with a text layer.

| Act | Gazette | Status |
|---|---|---|
| Zakon o nabavljanju, držanju i nošenju oružja i municije | 10/17 (18. 10. 2017, item 769, Cyrillic), 13/19 (item 609), 11/21 (item 871, Cyrillic), 16/23 (item 1312, Croatian) | **Ingested**, the three amending laws applied; 645 norms (MH-1671); ended 9/13, 8/15, 8/16. A draft of a new law (June 2026) is not published to 15/26 |
| Zakon o prekršajima protiv javnog reda i mira | 11/14 (1. 8. 2014, item 471, Cyrillic) | **Ingested**; ended the Zakon o javnom redu i miru 10/00, 8/08, 9/08 (ispravka), so those are not the law in force |

This section replaces what the 'Not ingested' row of the internal affairs record above says of weapons.

Amendment check (2026-12-25): the text of the issues to 15/26. The work programmes of 2020 to 2023 plan an amendment of 11/14: not found published. Not searched: 4/16, 7/16 (mostly scans). The other cantons: `several.md`, "FBiH cantons: laws on weapons and on public order (MH-1625)". Leads: `documentation/leads/mh-1647-weapons-public-order-ks-bpk.md`. Norms: the weapons law (MH-1671); the public order law is MH-1672.

## Police pay decrees and collective agreements (MH-1485)

Found on 25 December 2026 by a search of the extracted text of the gazette (the issues MH-186 read, to 15/26) for pay, base, coefficient or collective agreement next to
'policijskih službenika'. The canton has no police pay law there. The decree is ingested and the agreement found (MH-1816, next section). Leads: `documentation/leads/mh-1485-usk-zp-bpk-police-pay-fbih.md`.

- Uredba o plaćama, naknadama i platnoj listi policijskih službenika (Government, 9. 6. 2022), Službene novine BPK 6/22 (item 522), amended by 16/23 (item 1376).
- A collective agreement for the Ministry and its Police Administration is named in 6/25 and 13/25; its text is in 2/26 (next section).
- 9/12 prints the judgment U-36/11 of the Constitutional Court of FBiH on the FBiH police pay law.

## BPK Goražde: decree on police pay (MH-1816)

Recipe: `scripts/corpus/bpk_police_pay.py` (with the issue-reading functions of `bpk_education.py`, `bpk_civil_service.py` and `canton_pay.py`); edit list
`scripts/corpus/amendments/canton-bosansko-podrinjski-uredba-o-placama-naknadama-i-platnoj-listi-policijskih-sluzbenika.json` (1 edit). Whole issues from the
Government's archive (`bpkg.gov.ba`), text layer, Bosnian, Latin; SHA-256 in the act's `meta.json`.

| Act | Gazette | Source | Status |
|---|---|---|---|
| Uredba o plaćama, naknadama i platnoj listi policijskih službenika (Government, 135th session, 9. 6. 2022, Broj 03-11-1000/22; under čl. 141 f of the police officials law) | 6/22 (15. 7. 2022, item 522), pp. 1508–1518; in force 16. 7. 2022, applied from 1. 6. 2022 | `media/images/2011/07/novine-06-22.pdf` | **Ingested**; 113 norms |
| Uredba o izmjeni (Broj 03-11-2646-1/23) | 16/23 (29. 12. 2023, item 1376), pp. 3368–3369; in force 30. 12. 2023 | `media/images/2024/01/Broj-16.pdf` | **Applied** (čl. 18 st. 2) |
| Uredba o plaćama i naknadama policijskih službenika 11/07, 15/10, 13/12, 5/14, 17/16, 12/17, 5/19 | various | the archive | Not ingested: ended by 6/22 čl. 31 |
| Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove BPK (Government, Sindikat policije BPK, Udruženje Sindikat Uprave policije; signed 30. 1. 2026, applied from 1. 2. 2026) | **2/26** (3. 2. 2026, item 154), pp. 450–468; before it 4/22 (item 349, pp. 1010–1026) and 6/25 (item 615, pp. 1442–1457); protocols on negotiations 2/24 (item 297), 6/25 (item 614), 13/25 (item 1328) | `media/images/2011/07/novine-2-26-1.pdf`, PDF pages 234–252 | 2/26 **ingested** (MH-1825, next section); the earlier agreements and the protocols not |
| Laws on the execution of the budget (each sets the pay base and the point of the year; 2026: 13/25, 1/26) | yearly | the archive | Not ingested (yearly budget acts) |
| Pravilnik on work at night, on weekends and holidays (under čl. 110 st. 5 of the police officials law) | 2/22 | the archive | Not ingested (bylaw) |

Amendment check (2026-12-25): the archive's list was read again, newest issue 15/26. The text of the issues from 6/22 on, transliterated, was searched for the decree's title and number:
2/24 cites it as 6/22, 8/25 as '6/22, 16/23'. No other amendment, correction or repeal. Not covered: pages printed as images only.

## BPK Goražde: police collective agreement (MH-1825)

Recipe: `scripts/corpus/bpk_police_agreement.py`, from the transcription `scripts/corpus/transcribed/bpk-kolektivni-ugovor-mup-2-26.txt`; it checks the SHA-256 of the issue and the running heads of pp. 450–468. The pages of the act
are images (only the running heads have a text layer), typed by eye from page thirds; no OCR.

| Act | Gazette | Status |
|---|---|---|
| Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove (signed 30. 1. 2026, Broj 03-30-180-1/26, 14/26, 22/26) | 2/26 (3. 2. 2026, item 154), pp. 450–468; `media/images/2011/07/novine-2-26-1.pdf`, PDF pages 234–252 | **Ingested**, 73 articles and the annex; 261 norms |
| The agreements before it | 4/22 (item 349), 6/25 (item 615), images too | Not ingested: replaced. Not compared with 2/26 |
| Pravilnik on work at night, weekends and holidays | 2/22 | Not ingested: the rates of the agreement's čl. 37 were not compared with it |

Amendment check (2026-12-25): the text of 3/26 to 15/26, in both scripts, was searched for 'kolektivn': no amendment, correction or repeal; 3/26 prints contract forms for cadets that refer to a collective agreement. Not covered: pages
printed as images only; issues after 15/26.

Successor check (2027-01-02, MH-2275): the archive's list has one new issue, 16/26 (28. 12. 2026, `media/images/2011/07/novine-16-26.pdf`, SHA-256 `477db5535c12b008f64fe56df09d277285514718767a4635b0603aaeda70fb37`, 60 pages, all with text). Its text was
searched for 'kolektiv', 'sindika' and 'policij' in both scripts: no new agreement, extension, amendment or repeal. A web search found none either. By čl. 71 st. (3) the agreement is applied to 31. 3. 2027 at most.

### BPK Goražde: yearly pay bases, 2024 to 2026 (MH-1853)

| Act | Gazette | File on bpkg.gov.ba | Base |
|---|---|---|---|
| Law on the execution of the budget for 2024 | 16/23, item 1308, Croatian | `media/images/2024/01/Broj-16.pdf` (file pages 31–50) | 371 KM, point 1,0 |
| Decision on temporary financing, 1. 1. to 31. 3. 2025 | 12/24, item 1344, Croatian | `media/images/2025/01/Broj-12-2.pdf` (1–3) | 400 KM, point 1,00; names the police |
| Law for 2025 | 1/25, Cyrillic | `media/images/2025/02/novine-1-25.pdf` (78–98) | 400 KM, point 1,0 |
| Law for 2026 | 13/25, Cyrillic; correction 1/26, pp. 205–206, Latin | `media/images/2026/01/novine-13-25.pdf` (41–61), `media/images/2011/07/novine-1-26-6.pdf` (205–206) | 450 KM, point 1,0 (coefficient over 2,90) or 1,03 (2,60 to 2,90) |

- All files have a text layer. Latin letters that look like Cyrillic ones stand inside Cyrillic words (3 and 5 lines); `bpk_education.look_alikes` reads them.
- **Amendments** (2026-12-25): the text of every issue from 1/23 to 15/26, in both scripts, was searched for laws on the execution of the budget ('budžeta' and 'proračuna') and for the numbers later acts cite them with: 16/23, 1/25, 13/25 and
  '13/25 i 1/26' only. No amending law. Pages that are images were not searched.
- **Collective acts for the police**: decree 6/22 (MH-1816) and agreement 2/26 (MH-1825). No agreement on the base with the police union was found in the issues.
- The site answers 406 to the bare User-Agent 'Mozilla/5.0'; the project's fetcher is served.

## Bosansko-podrinjski kanton: law on public gatherings (MH-2000)

Recipe: `scripts/corpus/cantonal_gatherings_2.py`. File: `https://www.bpkg.gov.ba/media/images/2011/05/novine-11-151.pdf` (whole issue, text layer).

| Act | Gazette | Status |
|---|---|---|
| Закон о јавном окупљању | 11/15 (10. 12. 2015, item 857) | **Ingested**, as published (Serbian, Cyrillic script: the only edition) |
| Zakon o javnom okupljanju | 5/03, 9/14 | Not ingested: ended by 11/15 čl. 35 |

This section replaces what the 'Not ingested' row of the internal affairs record above says of assembly: 11/15 is a new law, not an amendment of 5/03. Amendment check (2026-12-25): the text of 12/15 to 15/26; nothing amends it. 4/16 and 7/16 are mostly scans and were not read. The work programmes of 2019 to 2026 plan a new law; none was published to 15/26. The other cantons and the Federation: `several.md`, "FBiH cantons: laws on public gatherings (MH-1977)". Norms: 193, MH-2032; conventions: `corpus/conventions/misdemeanours.md`.
