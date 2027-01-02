# Sources: Unsko-sanski kanton

Records of the sources of particular acts of Unsko-sanski kanton (`canton-unsko-sanski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts, moved unchanged from `corpus/SOURCES.md` by MH-642. A section that covered several legal orders is split by legal order under the same heading, with its table header repeated; its blocks that concern several legal orders (a sweep's lead paragraph) are in `corpus/sources/several.md`. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it. Words such as 'above', 'below', 'next section' or 'the RS table' refer to the order of the old single file: look the section up in that index.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/sources/canton-unsko-sanski--education.md`: education laws and bylaws found by survey, to ingest.
`corpus/sources/canton-unsko-sanski--health.md`: health insurance bylaws found by survey, to ingest.

## Unsko-sanski kanton: health care laws (MH-150)

Roadmap phase 5. Health care in the canton is governed by the FBiH laws (Zakon o zdravstvenoj zaštiti 46/10 and the
others); the canton acts on it mostly by Government and Assembly decisions (founding and keeping the health institutions,
lists of medicines, the insurance of uninsured persons), which are not laws. Searched on 2026-12-17: the archive's issue
lists now need a subscriber's login (`/kategorija/N` redirects to `/kategorija/login`; the yearly 'Hronološki registar'
PDFs it links on vladausk.ba answer with the 'Nova web stranica je u izradi' page), but every issue still downloads without
one through `do.php?form=download&id=N`, which redirects to the file. Ids 1–780 were requested (698 issues, 1995 to 28/26,
the last id 738; some issues were uploaded twice under other ids, e.g. 2000 nos. 1–9 and Službeni list nos. 1–4) and the text layer of
each issue searched for law titles in capitals and in the tables of contents ('Zakon o …' with 'zdravstv', 'bolnic',
'apotek', 'ljekarn', 'lijek', 'pacijent', 'zarazn', 'medicin', 'lječilišt') and for citations of cantonal laws ('Zakona o …
(„Službeni glasnik Unsko-sanskog kantona" / „Sl. glasnik USK" …)'). Not searchable: the issues of 1995–1999, 2000 nos.
1–9, 2001 no. 1 and 2005 no. 16 are scans without a text layer (no OCR on the runner); 8/10 answers 404; 5/98 is a damaged
file. No later issue cites a cantonal health law from those years; the Government's work programmes of 2014–2017 list the
hospital law as still to be drafted and a 'Zakon o bolničkoj djelatnosti' as planned (no such law found to 28/26).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| canton-unsko-sanski | Zakon o uvjetima za rad Kantonalne bolnice (Assembly, 19. 6. 2017; 'u vezi sa članom 100. Zakona o zdravstvenoj zaštiti' of the FBiH) | 12/17 (item 460) | Whole issue, id 391 (`files/599ab34ca13f8_12.pdf`, text layer; the first page's title block is read after its left column and dropped: `usk_education.cut`, `drop`) | **Ingested** (MH-150), `scripts/corpus/usk_health.py`; no amending law to 28/26 |
| canton-unsko-sanski | Pravilnik o uvjetima za rad Kantonalne bolnice (cantonal Minister of Health, Labour and Social Policy; the law's čl. 5 st. (1) and čl. 9) | 21/17 (item 935, pp. 1285–1307, 96 articles), Pravilnik o dopunama **24/20** (25. 9. 2020, item 875; first listed here as 20/20, which is id 515 of 21. 8. 2020 and does not contain it) | Whole issues, ids 404 (`files/5a2500c1e42c7_21.pdf`) and 519 (`files/5f6dab7252751_24.pdf`), text layer; bullets are the Symbol font's private-use U+F0B7 (read as '•'); paragraphs are not numbered and not indented, so one per printed line (`usk_education` options `line_paragraphs`, `breaks`, `continues`, `list_item`, read on the pages); 24/20 draws č, ž, đ as 'ĉ', 'ţ', 'Ċ' | **Ingested** (MH-477), `scripts/corpus/usk_health.py`, 24/20 applied by `amend.py`; the issues 22/17–28/26 (ids 405–738, all with a text layer) searched for further amending acts: none |
| canton-unsko-sanski | Odluka o zadržavanju prava i obaveza osnivača prema zdravstvenoj ustanovi Kantonalna bolnica "Dr. Irfan Ljubijankić" Bihać (Assembly) | 9/98, 18/12 | 9/98 is a scan without a text layer | Not ingested (a founding decision, not a law) |

## Unsko-sanski kanton: internal affairs laws (MH-152)

Roadmap phase 5. Searched on 2026-12-17 in the text of every issue of the gazette archive that MH-150 mapped (ids 1–738 of
`do.php?form=download&id=N`, 1995 to 28/26; ids 739 and later are still empty), for law titles in capitals that name
'unutrašnjim poslovima', 'policijskim službenicima' or 'plaćama i naknadama policijskih' (also spaced, 'Z A K O N'), and for
citations of cantonal laws ('Zakona o unutrašnjim poslovima / policijskim službenicima … („Službeni glasnik …", broj: …)'),
whose gazette lists give the amendments: the latest issues cite '13/16, 16/17 i 8/24' and '27/24' (or '27/24 – prečišćeni
tekst'). The scans of 1995–2000 were not searched (no text layer); the acts in force replaced those of that time (the 13/16
law repealed the Zakon o unutrašnjim poslovima 1/97, 1/02, 6/02, 8/02, 11/03; the police officials law of 14/06 is the
base of the 27/24 consolidated text). A 'Zakon o plaćama i naknadama policijskih službenika' is listed in the Government's
2013 work programme only; no such law was found to 28/26.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| canton-unsko-sanski | Zakon o unutrašnjim poslovima Unsko-sanskog kantona (Assembly, 25. 8. 2016) | 13/16 (item 643), Zakon o izmjeni 16/17 (item 660), Zakon o izmjenama i dopunama 8/24 (item 313) | Whole issues, ids 20 (`files/sl_glasnik_2016/Sl.gl.13-16.pdf`), 398 (`files/59db1e3d1bb48_16.pdf`), 646 (`files/65eb246986bf0_08.pdf`), text layer | **Ingested** (MH-152), `scripts/corpus/usk_internal_affairs.py`; amendments applied by hand (no consolidated text found) |
| canton-unsko-sanski | Zakon o policijskim službenicima Unsko-sanskog kantona – prečišćeni tekst (Assembly commission, 30. 5. 2024; of 14/06, 5/08, 3/14, 31/18, 8/24) | 27/24 (item 1253) | Whole issue, id 665 (`files/66f2b262cba9d_27.pdf`, text layer; the act ends at the commission chair's signature line, which starts 'Predsjedavajuća Komisije za ustavna, Broj:': `usk_education.cut`, `end`) | **Ingested** (MH-152); 8/24 (item 314) read to check the consolidation |
| canton-unsko-sanski | Zakon o oružju i municiji Unsko-sanskog kantona (15/21, id 542), Zakon o izmjenama i dopuni 16/22 (id 580); earlier Zakon o oružju i municiji 11/07 (id 209) | 15/21, 16/22 | Whole issues, text layer | Not ingested: weapons law of the Ministry's field, outside 'internal affairs and police officials' (the issue's scope) |
| canton-unsko-sanski | Zakon o javnom redu i miru (8/02, id 301) | 8/02 | Whole issue, text layer (old font) | Not ingested (public order; amendments not checked) |
| canton-unsko-sanski | Zakon o slobodi mirnog okupljanja (4/24, id 642) | 4/24 | Whole issue, text layer | Not ingested (public assembly) |
| canton-unsko-sanski | Uredba o stavljanju van snage Uredbe o uspostavljanju Policijskog odbora za policijske službenike USK (Government, 27/24, item 1254; repeals the Uredba 17/06), and the minister's rulebooks under both laws | various | Whole issues | Not ingested (bylaws) |

## Unsko-sanski kanton: spatial planning and construction (MH-154)

Roadmap phase 5. Searched on 2026-12-17 in the text of every issue of the gazette archive that MH-150 mapped (ids 1–738 of
`do.php?form=download&id=N`, 1995 to 28/26; ids 739–750 still redirect to an empty `files/`), for law titles in capitals
that name 'prostornom uređenju', 'građenju', 'gradnji', 'građevinsk…', 'urbanis…', 'zemljišt…', 'legalizacij…' (also
spaced, 'Z A K O N'), and for citations of the law ('Zakon(a) o prostornom uređenju i građenju … („Službeni glasnik …",
broj: …)'), whose gazette lists give its history: 10/11, 13/11, 19/11; prečišćeni tekst 12/13; 3/16, 15/20, 10/22, 23/23,
7/24, 13/24, 1/25; Novi prečišćeni tekst 8/25; 8/26. One law covers both fields; it repealed the Zakon o prostornom
uređenju 9/02, 4/04 and the Zakon o građenju 6/05, 22/07 (8/25 čl. 194). The scans of 1995–2000 were not searched.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| canton-unsko-sanski | Zakon o prostornom uređenju i građenju – Novi prečišćeni tekst (Assembly's legislative commission, 6. 3. 2025; of 12/13 – prečišćeni tekst, 3/16, 15/20, 10/22, 23/23, 7/24, 13/24, 1/25) | 8/25 (item 435, pp. 1–57) | Whole issue, id 687 (`files/67ef839783d9a_08.pdf`, text layer; the act ends at the commission chair's line, `end`; čl. 187's two-line title and čl. 195's two-line indent rejoined, `continues`, `relines`) | **Ingested** (MH-154), `scripts/corpus/usk_spatial.py` |
| canton-unsko-sanski | Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju (Assembly, 24. 3. 2026; čl. 71, 91, 107; in force 22. 4. 2026) | 8/26 (item 346) | Whole issue, id 718 (`files/69df34104e815_08.pdf`, text layer; the first page's title block is drawn inside the new čl. 71 st. (4) and dropped, `amending_act_text` option `drop`) | **Applied** (MH-154) by `amend.py`; no later amending law, correction or court decision in the issues to 28/26 |
| canton-unsko-sanski | Zakon o prostornom uređenju i građenju 10/11 (Assembly, 15. 6. 2011; in force 5. 7. 2011) and the laws amending it before 8/25: 13/11, 19/11, 8/13 (named only by the consolidated text 12/13, not by 8/25 čl. 195), 3/16, 15/20, 10/22, 23/23, 7/24, 13/24, 1/25; the consolidated text 12/13 | 10/11 … 1/25 | Whole issues, ids 124, 127, 133, 64, 68, 10, 509, 574, 631, 645, 651, 680 (text layer; 2011–2016 files under `files/sl_glasnik_<year>/`) | **Read** (MH-598): mastheads and final articles checked and written to the act's amending_acts.jsonl by `scripts/corpus/usk_spatial_history.py`, the dates in meta.json `validity` (`enacted_by` 10/11), the edits law by law in documentation/leads/mh-598-usk-spatial-history.md; not ingested as acts (their text is in 8/25) |
| canton-unsko-sanski | Zakon o legalizaciji bespravno izgrađenih građevina i zahvata | 19/18 (id 442) | Whole issue, text layer | Not ingested: repealed by the Zakon o stavljanju van snage … 28/19 (id 488; procedures begun under it are finished under it unless the party asks for the Zakon o prostornom uređenju i građenju) |
| canton-unsko-sanski | Zakon o socijalnom stanovanju USK (15/23, id 623), Zakon o korištenju, upravljanju i održavanju zajedničkih dijelova i uređaja zgrada (id 664), Zakon o komunalnim djelatnostima (and its amendments, e.g. id 698) | various | Whole issues, text layer | Not ingested: housing and communal services, outside spatial planning and construction |

## Unsko-sanski kanton: Pravilnik o radu školskih odbora, for BIH-0275 (MH-676)

Follow-up of MH-667 (BIH-0275). The Zakon o osnovnom odgoju i obrazovanju (19/23, 20/24, 5/26) says in čl. 136 st. 8
'Ministar donosi Pravilnik o radu školskih odbora.' and adds to the Government's grounds for dismissing board members
in čl. 137 st. 4 tač. d 'u slučajevima utvrđenim Pravilnikom iz stava (8) člana 136. ovog Zakona'; the Zakon o
srednjem obrazovanju (29/25) has the same rulebook (čl. 143 st. 8; its list of bylaws to adopt names it as 'oo)
Pravilnik o radu školskih odbora iz člana 143. stav (8) ovog propisa'). **No such rulebook was found.** Searched on
2026-12-19:

- Službeni glasnik USK: the text of every issue with a text layer in the archive www.sluzbeniglasnikusk.com, ids 1–738
  of `do.php?form=download&id=N` (1995 to 28/26 of 27. 11. 2026; as downloaded and turned to text for MH-150, whose
  copies were reused; ids 739–830, 900 and 1000 still redirect to an empty `files/` on 2026-12-19, so 28/26 is the last
  issue), whitespace joined across lines, for 'pravilnik… o (načinu) radu školsk…', any 'pravilnik… o/za … školsk… odbor'
  (also in capitals and with any letter for 'š', for the older fonts), 'P R A V I L N I K' followed by 'o radu',
  'o izboru', 'o načinu', 'o imenovanju' and 'odbor', and for every rulebook adopted 'Na osnovu člana … Zakona o
  osnovnom odgoju i obrazovanju'. Hits: only the law's own čl. 136 (19/23, id 627), the secondary law's čl. 143 and its
  list of bylaws (29/25, id 708), and, in 23/12 (id 105), a 2012 decision forming a commission to draft for the
  secondary schools, among others, a 'Pravilnik o radu Školskog odbora i Nadzornog odbora', which no later issue
  publishes. The minister's rulebooks under the 19/23 law that the gazette does publish (e.g. Pravilnik o ocjenjivanju,
  napredovanju i sticanju stručnih zvanja …, id 697; Pravilnik o izboru učenika generacije u osnovnoj školi, id 698)
  show that such rulebooks are published there. Not searchable, as for MH-150: the scans of 1995–2000, 1/01, 16/05,
  the 1995 Službeni list nos. 1–4 uploaded again as ids 669–672 (no text layer), and 8/10 (404); all of them years before the
  2023 law.
- The Ministry of Education's register `monksusk.ba/propisi.php?sviPropisi&stranica=1…3` (pages 4–6 list no
  act): 29 rulebook entries and the laws, none on school boards.
- The Pedagoški zavod's 'Zakoni i pravilnici' (`pzusk.ba/index.php/zakoni-i-pravilnici`): none on school boards.
- A web search for the title found rulebooks on school boards of Kanton Sarajevo and Srednjobosanski kanton only.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| canton-unsko-sanski | Pravilnik o radu školskih odbora (minister; Zakon o osnovnom odgoju i obrazovanju čl. 136 st. 8, Zakon o srednjem obrazovanju čl. 143 st. 8) | none found to 28/26 | — | **Not found** (MH-676): a gap, recorded here and in BIH-0275's `explanation`; look again in later issues before relying on its absence |

## Zakon o ustanovama: whether the canton has a law of its own (MH-1190)

None found, and none cited. Searched on 2026-12-23.

- The canton's preschool law (čl. 13, 19 and on the end of an institution) and secondary education law (čl. 23, 40) name the 'Uredba sa zakonskom snagom o ustanovama („Službeni list RBiH“, broj: 6/92, 8/93 i 13/94)' as the
  law under which institutions are founded: the RBiH decree applies here.
- The adult education law čl. 5 says 'Zakonom o ustanovama BiH', with no gazette. The gazette's own lists need a login; its issues were not searched for this.

## Unsko-sanski kanton: civil service law (MH-933)

Found by the web search of MH-863; the USK Zakon o unutrašnjim poslovima čl. 73 st. 3 refers to the canton's civil service law. The
commercial copy that search named (paragraf.ba) was not used; the texts are the gazette's. Amendment check on 2026-12-22: the text of
the issues 14/17 (id 393) to 28/26 (id 738; ids 739–741 answer 404) was searched, in the copies MH-150 downloaded, for 'državnoj
službi' (also in the fonts that draw 'ž' as 'ţ') near 'izmjen-', 'dopun-', 'ispravk-', 'presud-', 'van snage', 'prečišćen-',
'autenti-', and for 'U-58/17'. No text for the ids 394–396, 402,
406, 409, 411, 412, 415, 474, 500, 514, 567, 568 and 591–597: 394 and 395 answer 404, 396 is an archive of 2016 issues, and
402, 406, 474, 567, 591 and 597, requested again, redirect to an empty `files/`; the issue numbers read from the running headers
follow each other without a gap from 30/18 (id 453) to 28/26, so none of the later ids hides an issue.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| canton-unsko-sanski | Zakon o državnoj službi u Unsko-sanskom kantonu (Assembly, 21. 7. 2017) | 14/17 (item 543, 8. 8. 2017), Zakon o dopuni 15/20 (item 512, 9. 6. 2020), Zakon o izmjeni 27/25 (item 1583, 8. 12. 2025) | Whole issues, ids 393 (`files/599ab380a97e5_14.pdf`), 509 (`files/5edf65e5efda4_15.pdf`; draws č, ž, đ as 'ĉ', 'ţ', 'Ċ'), 706 (`files/69373eed24ab3_27.pdf`), text layer | **Ingested** (MH-933), `scripts/corpus/usk_civil_service.py`; amendments applied by hand (no consolidated text found) |
| canton-unsko-sanski | Zakon o dopunama Zakona o državnoj službi USK (Assembly, 18. 9. 2017; čl. 14a, čl. 60 st. 2, end of terms) | 16/17 (item 661, 6. 10. 2017) | Whole issue, id 398 (`files/59db1e3d1bb48_16.pdf`) | **Read, not applied**: unconstitutional as a whole |
| canton-unsko-sanski | Presuda Ustavnog suda FBiH U-58/17 (23. 10. 2018) on 16/17 | 33/18 (item 933, 6. 12. 2018); Službene novine FBiH 96/18 (cited by 18/19, not read) | Whole issue, id 456 (`files/5c08f8f0ac927_33.pdf`) | **Read**: the law was adopted by the shortened procedure in breach of the Assembly's rules |
| canton-unsko-sanski | Zakon o prestanku važenja Zakona o dopunama Zakona o državnoj službi USK (Assembly, 12. 7. 2019) | 18/19 (item 547, 19. 7. 2019) | Whole issue, id 478 (`files/5d31acf6e4f52_18.pdf`) | **Read**: 16/17 'prestao je važiti danom objavljivanja Presude' |
| canton-unsko-sanski | The Government's and the Ministry's bylaws under the law (e.g. decrees on kinds of posts, disciplinary liability, the Code of Ethics, exams; mostly 22/17 to 3/18) | ids 405, 407, 408, 410, 414, 417 and others | Whole issues | Not ingested (bylaws) |

## Unsko-sanski kanton: local self-government law (MH-1360)

Recipe: `scripts/corpus/cantonal_local_self_government.py`. All ten cantons: `several.md`, "FBiH cantons: laws on local self-government (MH-1360)".

| Act | Gazette | Source | Status |
|---|---|---|---|
| Zakon o lokalnoj samoupravi Unsko-sanskog kantona (Assembly, 29. 4. 2011, Broj 01-02-1-89/11) | Službeni glasnik USK 8/11 (20. 5. 2011), item 174, from p. 317 | gazette archive, id 122: files/sl_glasnik_2011/sl_gl_br_8.pdf (text layer) | **Ingested**, as published; 101 articles |
| Zakon o lokalnoj samoupravi (the law before) | 5/97, 1/98, 2/00, 13/04 | the archive | Not ingested: ended by 8/11 čl. 100 |

Amendment check (2026-12-24): the text of the archive's 697 readable files (to 28/26) was searched for the law; nothing after 8/11 amends, corrects or ends it, and it is
cited as '8/11' alone (to 28/23). The Assembly's work programmes of 2013 to 2022 plan an amendment 'po donošenju federalnog zakona': not found published. Not searched: about 60
files without a text layer (mostly ids 311 to 374). **Norms**: extracted in MH-1375 (`corpus/notes/canton-unsko-sanski.md`).

## Unsko-sanski kanton: weapons and public order laws (MH-1625)

Recipe: `scripts/corpus/cantonal_weapons_order.py`. Files: gazette archive, `https://www.sluzbeniglasnikusk.com/do.php?form=download&id=<id>` (text layer).

| Act | Gazette | Id | Status |
|---|---|---|---|
| Zakon o oružju i municiji Unsko-sanskog kantona | 15/21 (7. 6. 2021, item 463), 16/22 (30. 5. 2022, item 742) | 542, 580 | **Ingested**, 16/22 applied; ended 11/07, 11/08 |
| Zakon o javnom redu i miru | 15/10 (30. 9. 2010, item 399) | 153 | **Ingested**, as published; ended 8/02 (id 301). The issue id 523 cites it as '12/10', wrongly |

This section replaces the two 'Not ingested' rows of the internal affairs record above; the 8/02 law named there is no longer in force.

Amendment check (2026-12-24): the readable issues to 28/26; nothing later. The other cantons: `several.md`, "FBiH cantons: laws on weapons and on public order (MH-1625)". Leads: `documentation/leads/mh-1625-weapons-public-order.md`. **No norms yet.**

## Unsko-sanski kanton: police pay decision and police collective agreement (MH-1817)

Recipe: `scripts/corpus/usk_police_pay.py`. Files: gazette archive, `https://www.sluzbeniglasnikusk.com/do.php?form=download&id=<id>` (text layer). **Access, 2026-12-25**: the site answers
every request with a bot check ('One moment, please…', HTTP 200, 12 KB of HTML). It was not circumvented; the copies MH-150 downloaded in December 2026 (issues to 28/26) were read.

| Act | Gazette | Id | Status |
|---|---|---|---|
| Odluka o utvrđivanju platnih razreda i koeficijenata činova za policijske službenike (Government, 22. 3. 2024) | 13/24 (26. 4. 2024, item 489) | 651 (`files/662f479882721_13.pdf`) | **Ingested**; ended 4/14, 14/14, 15/15 |
| Kolektivni ugovor, Government and the two police unions (2. 4. 2024, three years) | 13/24 (item 502; the Government's consent: item 496) | 651 | **Ingested**; the agreement before it: 28/20, not ingested |
| Agreements on the base for the salary | 15/24 (385 KM, 1. 4. to 31. 12. 2024), 2025 (385 KM), 31/25 (423,50 KM for 2026), 21/26 (450 KM, 1. 8. to 31. 12. 2026) | 653, 689, 710, 731 | **Ingested** in MH-1827 (section below) |
| Pravilnik o radnim mjestima za koja se dodjeljuje trajni dodatak na plaću za posebne uslove rada (minister, police law čl. 87) | 14/14 (item 666), 11/24 (item 381) | 49, 649 | **Ingested** in MH-1827 (section below) |
| The minister's bylaw on compensation for work in special conditions (police law čl. 99 st. 5) | none | | **Not found** in the readable issues |
| Annex to the agreement | none; a negotiating team was appointed in 30/25 (item 1756) | 709 | **Not found** to 28/26 |

Amendment check (2026-12-25): the text of ids 1 to 738 (to 28/26, 29. 11. 2026) was searched for 'policijsk-' near 'koeficijen-', 'platnih razreda', 'kolektivn-', 'aneks', 'ispravk-', and for amendments naming either act: none. Not
covered: files without a text layer (mostly ids 311 to 374) and issues after 28/26.

## Police pay decrees and collective agreements (MH-1485)

Found on 25 December 2026 by a search of the extracted text of the gazette (the issues MH-150 mapped, to 28/26) for pay, base, coefficient or collective agreement next to
'policijskih službenika'. The canton has no police pay law there. Not ingested then; MH-1817 ingested the first two acts (section above). Leads: `documentation/leads/mh-1485-usk-zp-bpk-police-pay-fbih.md`.

- Odluka o utvrđivanju platnih razreda i koeficijenata činova za policijske službenike (Government), Službeni glasnik USK 13/24 (id 651), applied from 1. 4. 2024; it ended the decision 4/14, 14/14, 15/15.
- Kolektivni ugovor između Vlade, Sindikata policije USK i Sindikata policijskih službenika MUP-a USK, 13/24 (id 651); an earlier one in 28/20 (id 523).

## Unsko-sanski kanton: rulebook on the permanent police supplement and agreements on the police pay base (MH-1827)

Recipe: `scripts/corpus/usk_police_pay_base.py`. Files: gazette archive (`do.php?form=download&id=<id>`), read from the copies MH-150 downloaded in December 2026 (`$TMPDIR/mh150/issues/<id>.pdf` on the runner host).
The site still answered with a bot check on 2026-12-25 (one request); it was not circumvented.

| Act | Gazette | Id | Status |
|---|---|---|---|
| Pravilnik o radnim mjestima za koja se dodijeljuje trajni dodatak na plaću (minister, 5. 8. 2014) | 14/14 (10. 9. 2014, item 666) | 49 (`files/sl_glasnik_2014/br_14-2014.pdf`) | **Ingested**, with 11/24 applied |
| Pravilnik o izmjeni (15. 3. 2024) | 11/24 (5. 4. 2024, item 381) | 649 (`files/660fbffd38799_11.pdf`) | **Applied**: čl. 6 points 8 to 10 deleted |
| The rulebook before it, 05-3-02-26/07 (10. 5. 2007) and its amendment | 8/07, 14/07 | 206, 212 | Found, not ingested: ended by 14/14 čl. 7 |
| Agreement on the base, 385 KM (2. 4. 2024) | 15/24 (3. 6. 2024, item 672) | 653 (`files/665e37a7780d9_15.pdf`) | **Ingested** |
| Agreement on the base, 385 KM (26. 3. 2025) | 10/25 (25. 4. 2025, item 579) | 689 (`files/680b57515ba2f_10.pdf`) | **Ingested** |
| Agreement on the base, 423,50 KM (15. 12. 2025) | 31/25 (31. 12. 2025, item 1849) | 710 (`files/6954f66917a1b_31.pdf`) | **Ingested** |
| Agreement on the base, 450 KM (3. 8. 2026) | 21/26 (31. 8. 2026, item 1018) | 731 (`files/6a958c85eb327_21.pdf`) | **Ingested**, the current one |
| Government's Zaključak 03-017-1473/2009 on the factor from net to gross pay (1,52555) | 6/09 (6. 5. 2009, item 153) | 165 | **Read**, not ingested |
| Agreements on the base before 2024 | 1/23 and others | 610 | Seen, not ingested |
| Annex to the collective agreement 13/24 | none | | **Not found** to 28/26 |
| Federal agreements on the police base (FBiH police pay law čl. 8) | Službene novine FBiH | | MH-1836: `corpus/sources/fbih--labour-and-civil-service.md` |

## Unsko-sanski kanton: laws on public gatherings (MH-1977)

Recipe: `scripts/corpus/cantonal_gatherings.py` (the readers of `cantonal_weapons_order.py`). File: gazette archive, `https://www.sluzbeniglasnikusk.com/do.php?form=download&id=642` (whole issue, text layer).

| Act | Gazette | Status |
|---|---|---|
| Zakon o slobodi mirnog okupljanja | 4/24 (12. 2. 2024, item 123) | **Ingested**, as published |
| Zakon o javnim priredbama Unsko-sanskog kantona | 4/24 (item 122) | **Ingested**, as published |
| Zakon o javnom okupljanju | 8/10 | Not ingested: ended by the two laws of 4/24 (čl. 34 and čl. 26) |

This section replaces the 'Not ingested' row of the internal affairs record above on 4/24. Amendment check (2026-12-25): the text of the archive's issues 5/24 to 29/26 (ids 643 to 739; ids 669 to 672 are older scans without a text layer); nothing amends them. The other cantons and the Federation: `several.md`, "FBiH cantons: laws on public gatherings (MH-1977)". Norms: 155 (assembly) and 108 (events), MH-1998; conventions: `corpus/conventions/misdemeanours.md`.

## Unsko-sanski kanton: law on archival activity (MH-2111)

`zakon-o-arhivskoj-djelatnosti`, 6/99 of 10. 8. 1999, item 158, pp. 245–251, amended by 10/03 of 15. 9. 2003, item 829. Files: `https://fmks.gov.ba/kultura/legislativa/kantoni/us/3.pdf`
(scan, SHA-256 `869c6b9d0250caf3e7ccc3b691de68b665062627d43d15b80ee13b167075e49c`, transcribed by hand) and `https://fmks.gov.ba/kultura/legislativa/kantoni/us/4.pdf`
(whole issue 10/03 with a text layer in an old font that loses 'š' and 'ž', `400037d4f61f827470ea912d5f64deb3231ec2cad806894329f30f05a03e77c2`).

10/03 čl. 1 and 2 change čl. 44 and 46; its čl. 3 (the exam programme is the minister's) stands alone and is recorded in the act's notes.

Amendments: the texts of the gazette's issues to 28/26 name no other amendment and no new law; 60 of the 697 files are scans without text and were not read.
Acts of November 2026 still cite '6/99 i 10/03' (12/16 and 17/17 cite '6/01' by mistake). The Government's programmes in 7/21, 2/25 and 7/26 plan a new law
on archival activity: **check again**.

## Unsko-sanski kanton: Constitution (MH-2311)

Source: the gazette's site, `https://www.sluzbeniglasnikusk.com/files/sl_glasnik_<year>/sl_gl_<n>.pdf`. Recipe: `scripts/corpus/usk_tk_constitutions.py usk`.

| Issue | Content | Result |
|---|---|---|
| 1/04 (15. 1. 2004, item 1) | Official consolidated text of 1/95, 2/97, 9/99, 5/00, 3/03, 11/03 (the Assembly's Komisija za Ustavna pitanja, 10. 12. 2003) | **Ingested**, base |
| 11/04 (20. 8. 2004, items 1307, 1308) | Amendments I to VIII, adopted 29. 7. 2004 | applied |
| 3/03, 11/03 | Amendments XIV to LI, LII and LIII | read to compare with 1/04 |
| 1/95 | The Constitution as adopted | **not on the site**: its date was not read |

The PDFs of 2004 have fonts without an encoding: the text comes out with the wrong letters until cp1250 is written into the fonts (the recipe does it).
Amendment check: acts of 2026 (to 29/26) cite '1/04 - prečišćeni tekst i 11/04'. Some cite '5/04 i 11/04' by mistake: 5/04 is the Assembly's rules of procedure.

## Unsko-sanski kanton: law and decree on the register of officials' property (MH-2922)

Recipe: `scripts/corpus/usk_officials_property.py` (the readers of `cantonal_weapons_order.py`). Files: the gazette archive, whole issues with a text layer,
`https://www.sluzbeniglasnikusk.com/do.php?form=download&id=N`; the full checksums are in each act's `meta.json` (`source_files`).

| Issue | id | SHA-256 | Content | Result |
|---|---|---|---|---|
| 7/21 (25. 2. 2021, item 239) | 534 | `e7e7e8a86ba5cad6` | The law, 28 articles | **Ingested** as the version `…-7-21` |
| 1/22 (18. 1. 2022, item 1) | 563 | `a4863793c5c35b2a` | Amending law, 12 articles | read word for word against 17/22, which holds it |
| 17/22 (2. 6. 2022, item 759) | 581 | `60724f15927f6b7f` | Official consolidated text, 31 articles (čl. 1 to 29, 11a, 22a) | **Ingested** as the version `…-17-22`; base of the text in force |
| 10/23 (5. 6. 2023, item 430) | 618 | `a0c641c08c2213c2` | Amending law (čl. 5 st. 3) | applied |
| 20/24 (26. 7. 2024, item 885) | 658 | `a7f617f68d00b668` | Amending law, 16 articles | applied |
| 31/25 (items 1856, 1857) | 710 | `d615b7453c065ff6` | FBiH Constitutional Court U-23/24 of 21. 10. 2025: 20/24 is in accordance with the FBiH Constitution | recorded in the law's notes |
| 20/22 (22. 6. 2022, item 918) | 584 | `cb953e4ccdb1363f` | Decree on the Register, 33 articles | **Ingested** as the version `…-20-22`; base of the text in force |
| 15/24 (3. 6. 2024, item 588) | 653 | `cb16cb61f2aebf14` | Amending decree, 12 articles | applied |

The days each version applied: the notes in `meta.json`. No folder holds 10/23 alone: it changed one paragraph, which the text in force still has.

Not ingested: the decree founding the Office for the fight against corruption (20/22, item 917). The form of the declaration, by čl. 17 st. (1) a part of the law, is not printed in 7/21 or 17/22.

Amendment check (2026-12-29): every issue from 21/24 to 29/26 (ids 659 to 668 and 673 to 739, numbers without a gap) was searched for the titles; nothing amends either act. ids 669 to 672 are older scans.
A new law was planned for 2025 (the Assembly's programme, 2/25): **check again**. The archive had no issue after id 739 (29/26).

## Social protection law and the veterans' supplementary-rights law (MH-3045)

Whole issues of the gazette, `https://www.sluzbeniglasnikusk.com/do.php?form=download&id=N` (no login for the downloads), text layer. Recipe
`scripts/corpus/usk_social_protection.py`; full SHA-256 there and in each `meta.json`. Fetched 2026-12-29.

| Issue | id | SHA-256 | Holds | Status |
|---|---|---|---|---|
| 9/26 (15. 4. 2026, item 395) | 719 | `165ecbdb4b2ce3da` | Social protection law, official consolidated text of 5/00, 7/01, 11/14, 23/18, 15/20, 10/23, 15/25 | **Ingested**, base of the text |
| 13/26 (22. 5. 2026, items 588, 589) | 723 | `d98f092832f9ee95` | Amending laws: veterans; social protection (applies from 1. 9. 2026) | applied |
| 31/20 (23. 12. 2020, item 1099) | 526 | `0b549602d2217038` | Veterans' law, which ended the law of 2005 | **Ingested**, base of the text |
| 9/23 (item 385) | 617 | `6f220f651241a1d3` | Amending law, veterans (čl. 40) | applied |
| 27/23 (item 1454) | 635 | `d1f51a1d4c899cd3` | Amending law, veterans | applied |
| 15/25 (12. 6. 2025, items 765, 766) | 694 | `58b1573255670267` | Amending laws: veterans; social protection (in 9/26) | 765 applied |
| 10/23 (5. 6. 2023, item 429) | 618 | — | Amending law, social protection (in 9/26) | compared with 9/26 |
| 5/00 (7. 8. 2000) | 327 | `3e93550d148eaa5b` | Social protection law as first published; letters drawn as outlines | date read from the image; text not compared |

The MH-2790 inventory did not find the veterans' law by web search, and a new search here did not either; it was found by its title in the text of the gazette's
issues. The registers on `vladausk.ba` answer with the site's own HTML page instead of a PDF.

Amendment check (2026-12-29): the text of ids 520 to 739 (to 29/26, 23. 12. 2026) was searched for both titles; the acts above are all. No text: 567, 568, 591 to 597 (no file),
669 to 672 (scans of 1995). 1/24 (639) and 14/26 (724) are plans printed as scans; their contents pages list nothing else. 11/14, 23/18, 15/20 and 7/01 (id 317) were not compared with 9/26.

Not ingested: the bylaws under both laws (rulebooks and decisions of the Government and the ministers, e.g. in ids 697, 713 and 728).

## Unsko-sanski kanton: general inspection law (MH-3211)

`scripts/corpus/cantonal_inspections.py --only usk` (`zakon-o-inspekcijama-unsko-sanskog-kantona`). 3/21 of 18. 1. 2021, item 18: the archive's id 530
(`do.php?form=download&id=530`), PDF pp. 1–46, text layer; every letter of the articles was compared with the pages. Checked on 2027-01-02:
the archive gives no issue after id 739 (29/26), and the contents searched by MH-3011 hold no later act on the law. The law it ended
(Zakon o kantonalnim inspekcijama, 12/11 and 3/13) was not read.
