# Sources: Kanton Sarajevo: internal affairs, police, civil service and pay

Part of `corpus/sources/canton-sarajevo.md`, which names the other parts; moved here word for word.

## KS: education, health, interior (MH-220, MH-222, MH-224, MH-808, MH-822, MH-874, MH-881, MH-1028, MH-1053, MH-1211, MH-1288, MH-1580)

### Kanton Sarajevo: internal affairs laws (MH-224)

Roadmap phase 5, Kanton Sarajevo, internal affairs. Recipe: `scripts/corpus/ks_internal_affairs.py`; edit lists
`scripts/corpus/amendments/canton-sarajevo-<slug>.json`. Searched on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o unutrašnjim poslovima Kantona Sarajevo (Assembly, 29. 12. 2015, Broj 01-02-33323/15) | Službene novine Kantona Sarajevo 1/16 of 7. 1. 2016; Zakon o izmjenama i dopunama 26/19 (27. 6. 2019), 31/19 (1. 8. 2019), 39/20 (1. 10. 2020), 18/26 (7. 5. 2026); Autentično tumačenje člana 47. 6/19 (7. 2. 2019) | **Ingested**, the four amending laws applied (105 edits; 18/26 čl. 8–18 from the Government's proposal, below); 100 articles, 491 norms |
| Zakon o policijskim službenicima Kantona Sarajevo (Assembly, 6. 9. 2018, Broj 01-02-31665/18) | 38/18 of 13. 9. 2018; Zakon o izmjenama i dopunama 26/19, 39/20, 18/26 | **Ingested**, the three amending laws applied (116 edits); 138 entries (čl. 130a empty, deleted by 39/20), 811 norms |
| Zakon o unutrašnjim poslovima Kantona Sarajevo (9/96, 13/99, 14/00; 22/00 – Prečišćeni tekst, 15/02 and 28/02 decisions of the High Representative, 18/02) | act lists | Repealed by 1/16 čl. 98; not ingested |
| Zakon o policijskim službenicima Kantona Sarajevo (25/06, 4/08) | act lists | Repealed by 38/18 čl. 133, except its pay provisions (čl. 84–96), kept until a law on the pay of police officers; no such law in the act lists 2018–50/26 (`--match 'PLA[ĆCT]AMA.*POLICIJSK'`); čl. 84–96 **ingested as an excerpt in MH-881** (below), the rest not |
| Zakon o nabavljanju, držanju i nošenju oružja i municije (18/26, replacing 1/18, 13/18, 30/19), Zakon o javnom redu i miru (18/07, 34/20), Zakon o izvršenju sanksija u Kantonu Sarajevo (27/07, 36/15) | Ministry's list | Not ingested: weapons, public order and sanctions, outside 'internal affairs and police officials' (as for the other cantons) |
| The Government's and the Ministry's bylaws under both laws (uredbe on ranks 18/21, badge and card 52/23 and 30/25, rulebooks on discipline 45/20 and 43/26, promotion 45/20, testing 38/26, …) | Ministry's list | Not ingested (bylaws) |

**Where the texts are.** The Ministry of Internal Affairs (`https://mup.ks.gov.ba/propisi_svi?page=0` … `14`, list
'Propisi MUP', Drupal; rows of a title or a gazette number linking `/sites/default/files/<YYYY-MM>/<file>.pdf`) posts the
gazette pages of both laws and their amending laws, one file per row, some files holding the pages of both acts'
amending laws: 1/16 `2023-05/zakon_o_unutr._poslovima.pdf`; 26/19 `2023-05/zakon_o_unutrasnjim_poslovima_ks_26-19.pdf`
and `2023-05/zakon_o_izmjena_i_dopunama_zakona_o_polic.sluzb__0.pdf`; 31/19 `2023-05/31-19_0.pdf`; 39/20
`2023-05/zakon_o_izmjenama_i_dopunama_zakona_o_unutrasnjim_poslovima_ks_39-20_0.pdf` and
`2023-05/zakon_o_izmjenama_i_dopunama_zakona_o_policijskim_sluzbenicima_ks_0.pdf`; 6/19
`2023-05/autenticno_tumacenje_clana_47._zakona_o_unutrasnjim_poslovima_kantona_sarajevo.pdf`; 38/18
`2023-05/zakon_o_policijskim_sluzbenicima.pdf` (the whole issue). SHA-256 of each copy read: in the recipe.

- **18/26.** The list's two rows of September 2026 (`2026-09/Zakon i izmjenama i dopunama zakona o unutrašnjim poslovima
  Kantona Sarajevo.pdf`, `2026-09/Zakon o izmjenama i dopunama Zakona o policijskim službenicima Kantona Sarajevo.pdf`)
  answer 404 (as does every file of that month, also under `/sites/mup.ks.gov.ba/files/`), though files of other months
  answer. The Wayback Machine holds the second (`web.archive.org/web/20261028153427id_/…`, 5 pages: the end of the weapons
  law, the police officials law's amending law complete, and the interior law's amending law from its title to the
  middle of čl. 8 tačka b)); not the first. sluzbenilist.ba's PDF of issue 18/26 needs a subscription ('PdfDownload'
  answers with the login page).
- **The rest of the interior law's 18/26** (čl. 8 to 18) is read in the Government's proposal (Prijedlog Zakona o
  izmjenama i dopunama Zakona o unutrašnjim poslovima Kantona Sarajevo, with its statement of reasons; the Assembly's page
  'Prijedlog Zakona o izmjenama i dopunama Zakona o unutrašnjim poslovima Kantona Sarajevo',
  `https://skupstina.ks.gov.ba/sites/default/files/2026-04/zakon-unutrasnji-poslovi.pdf`, SHA-256 in the recipe). The
  Assembly set the draft on 6. 3. 2026 (29th working session) and adopted the law on 5. 5. 2026 (30th). In the 673 words
  both give, the gazette differs from the proposal once: 'koja djeluje' for 'koje djeluju' (čl. 3, the new čl. 18 st.
  (2)), so the Assembly's text may differ in wording elsewhere too. The minutes of the 30th session were not on the
  Assembly's site (its archive of minutes reaches 2025). The edits taken from the proposal carry `"source": "prijedlog"`,
  and their norms say so.
- **Second search for the gazette pages of the interior law's 18/26 (MH-819, 2026-12-22): not found.** The edits stay
  as taken from the proposal. Looked at:
  - the Ministry: the interior law's file and the police law's still answer 404 under `/sites/default/files/2026-09/` and
    `/sites/mup.ks.gov.ba/files/2026-09/`; so do three spellings of the title (also with `_0`) in the folders 2026-05 and
    2026-09 to 2026-12. In a reading of `propisi_svi?page=0` … `15` no row linked an 18/26 file of the interior law (the
    pages repeat rows, so one can be missed); the police law's row still links its 18/26 file;
  - the Wayback Machine: of the Ministry's files of 2026-05 on with 'zakon' or 'novine' in the name, it holds from
    2026-09 only the police law's file (read in MH-224) and the weapons law's; its copies of the first page of
    'Propisi MUP' of 11. 9., 8. 10. and 27. 11. 2026 link no 18/26 file of the interior law; nothing for the law on
    `propisi.ks.gov.ba` or `mpu.ks.gov.ba`;
  - the Assembly: the page of the proposal (adopted at the 30th working session, 27 for, none against) attaches only the
    proposal; the page of minutes and transcripts ends with the 29th session (6. 3. 2026), so whether amendments were
    adopted cannot be read there; `node/1085971` is an entry of the work programme;
  - the Government: `node/127725` reports the adoption on 5. 5. 2026, with no text attached;
  - `esv.ks.gov.ba` has a page with the amending law's title; the host did not answer (time-out), and the web search's
    extract shows an entry of a 2025 work programme (deadline December 2025), without a gazette number;
  - web searches for words of čl. 9 to 18 and for the issue: only Paragraf's paid consolidation and the pages above.
  To look again: the Ministry's file, once its folder 2026-09 answers, and the minutes of the 30th session.

**How the current versions were found.** The act lists of every issue of Službene novine Kantona Sarajevo 1996–50/26
(`python3 scripts/corpus/gazette_toc.py --gazette ks --from 1996 --to 2026 --match 'UNUTRA[SŠ]NJIM POSLOVIMA' --match
'UNUTARNJIM POSLOVIMA' --match 'POLICIJSKIM SLU'`; 1 308 issues; unchecked, no act listed and no conclusive PDF: 6/00,
25/01, 9 and 21/03, 12/05, 15/06, 9/07, 18/08, 14, 15 and 17/09, 31/10, 14/13, 26–53/14, 5, 27, 36–43, 45, 46, 49/15,
28 and 29/16, 20, 28 and 40/17, 28 and 43/18, 8/19, 3/21) show the interior law 9/96 with its amending acts to 2002, the
new law 1/16, the interpretation 6/19 and the amending laws 26/19, 31/19, 39/20 and 18/26; the police officials law 25/06,
4/08, the new law 38/18 and its amending laws 26/19, 39/20 and 18/26; nothing after 18/26 (7. 5. 2026). The Ministry's
list posts the same acts; a web search found Paragraf's (paid) consolidations citing the same gazette numbers. The
Assembly's site also has a 2024 draft of a new Zakon o unutrašnjim poslovima (`2024-08/nacrt_mup.pdf`), never adopted.

Quirks:

- **Old YU font (1/16, 6/19, 38/18, 26/19, 31/19).** 'CC-TimesRoman', a Latin face (`yu_fonts.py`: latin-yu): '~' č,
  '`' ž, '{' š, '}' ć, '|' đ, '^' Č, '@' Ž, '[' Š, ']' Ć, '\' Đ; nj, lj, dž in two letters. Justified columns need word gaps
  from 0.08 em; one sentence of 38/18 (čl. 89 st. (2)) has none at all and is written with its spaces.
- **Wrong code points (39/20).** č, Č, ž, Ž, đ drawn as 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ'; corrected.
- **Layout.** Running headers sit low on the 2016 pages and are dropped by pattern; 38/18 draws its masthead inside čl. 5;
  1/16's chapter title 'POGLAVLJE IX - …' (five lines) and items labelled 'š)', 'ž)' were read onto the line before;
  citations broken at a line end ('iz st.' / '(1) i (2) ovog člana') were read as paragraphs; all put right by the recipe
  and listed in `meta.json`.
- **Signatures run on.** In 26/19, 31/19 and 39/20 the interior law's signature ('Broj 01-02-24857/19' …) is printed on
  the line of the entry-into-force sentence; the recipe cuts there.

### Kanton Sarajevo: police pay law (not adopted) and civil service law (MH-822)

Searched on 2026-12-22. Recipe: `scripts/corpus/ks_civil_service.py`; edit list
`scripts/corpus/amendments/canton-sarajevo-zakon-o-drzavnoj-sluzbi-u-kantonu-sarajevo.json`.

| Act | Gazette | Status |
|---|---|---|
| Zakon o plaćama i naknadama policijskih službenika Kantona Sarajevo | none | **Not in any act list 1996–50/26: not adopted; nothing ingested.** |
| Zakon o državnoj službi u Kantonu Sarajevo (Assembly, 27. 7. 2016, Broj 01-02-24457/16) | 31/16 of 4. 8. 2016; Zakon o izmjenama i dopunama 45/19 (14. 11. 2019), 6/25 (13. 2. 2025) | **Ingested**, both amending laws applied (34 edits); 83 articles, 440 norms |
| Zakon o primjeni Zakona o državnoj službi u Federaciji BiH u Kantonu Sarajevo (8/11 of 31. 3. 2011) | act lists | Repealed by 31/16 čl. 79; not ingested |
| Zakon o plaćama i naknadama u organima vlasti Kantona Sarajevo (5/19, 40/22, 6/25; earlier 33/11, 5/13, 9/15) | mf.ks.gov.ba, mup.ks.gov.ba, mpu.ks.gov.ba | **Ingested in MH-881** (below). Its čl. 1 covers elected and appointed officials, civil servants and employees; the text of 5/19 does not mention the police |

**The police pay law.** The Zakon o policijskim službenicima 38/18 čl. 92 and 95 st. (2) refer to it and čl. 133 st. (2) keeps
čl. 84–96 of the law 25/06, 4/08 until it is adopted, except čl. 94 st. (1) tač. a) and i). The act lists of every issue of Službene novine Kantona Sarajevo
1996–50/26 (`python3 scripts/corpus/gazette_toc.py --gazette ks --from 1996 --to 2026 --match 'PLA[CT]' --match 'DRZAVN' --match 'POLICIJSK' --match
'NAMJESTENI'`) show no such law. The lists of the Ministries of Internal Affairs, Finance and Justice (all pages) do not have it
either. A web search shows only a preliminary draft of the Ministry of Internal Affairs
(`mup.ks.gov.ba/sites/mup.ks.gov.ba/files/2023-05/prednacrt_zakona_o_platama_i_naknadama_pol_sluzb_ks.pdf`, now 404, not read).
So, by čl. 133 st. (2), čl. 84–96 of 25/06 with 4/08 (without čl. 94 st. (1) tač. a) and i)) still govern the officers' pay; that text was not on the three lists; MH-881 found it in the Wayback Machine and ingested it (below).
Issues whose act list is empty and whose PDF was not conclusive, so unchecked: 6/00, 25/01, 9 and 21/03, 12/05, 15/06, 9/07,
18/08, 14, 15 and 17/09, 31/10, 14/13, 26–53/14, 5, 27, 36–43, 45, 46, 49/15, 28 and 29/16, 20, 28 and 40/17, 28 and 43/18,
8/19, 3/21. A pay law published in one of those after 13. 9. 2018 (43/18, 8/19, 3/21) is unlikely: the Ministry's list
would post it and no later act list shows an amendment of one.

**The civil service law.** `https://mpu.ks.gov.ba/propisi` posts the gazette pages of 31/16, 45/19 and 6/25 in one PDF
(`/sites/mpu.ks.gov.ba/files/2025-02/Zakon o državnoj službi u Kantonu Sarajevo_0.pdf`, SHA-256 in the recipe). Other official
copies agree word for word: 31/16 (`ms.ks.gov.ba/sites/ms.ks.gov.ba/files/2024-12/31-16.pdf`), 45/19 (same folder,
`zakon_o_drzavnoj_sluzbi_45-19.pdf`), 6/25 (`mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/6_25-Zakon-o-drzavnoj-sluzbi.pdf`; the
Assembly's text `skupstina.ks.gov.ba/sites/default/files/2025-02/zakon-o-drzavnoj-sluzbi.doc`). The Constitutional Court of BiH
rejected as inadmissible a request to review čl. 9 st. (2), 20–23, 27 and 75 (U 20/22, 22. 9. 2022, ustavnisud.ba). The act lists
name the judgments of the Constitutional Court of the FBiH only as 'PRESUDU', so one on this law cannot be excluded from the
titles; a web search found none.

### Kanton Sarajevo: pay laws (MH-881)

Searched on 2026-12-22. Recipe: `scripts/corpus/ks_pay.py`; edit lists `scripts/corpus/amendments/canton-sarajevo-<slug>.json`.

| Act | Gazette | Status |
|---|---|---|
| Zakon o plaćama i naknadama u organima vlasti Kantona Sarajevo (Assembly, 23. 1. 2019, Broj 01-02-1655/19) | 5/19 of 31. 1. 2019; Zakon o izmjeni 40/22 (6. 10. 2022), Zakon o izmjenama i dopunama 6/25 (13. 2. 2025) | **Ingested**, both amending laws applied (11 edits); 50 articles, 177 norms |
| Zakon o policijskim službenicima Kantona Sarajevo (Assembly, 31. 8. 2006, Broj 01-02-25645/06), čl. 84–96 | 25/06 of 31. 8. 2006; Zakon o izmjenama i dopunama 4/08 (30. 1. 2008 in the act list) | **Ingested as an excerpt**: the pay provisions 38/18 čl. 133 st. (2) keeps, without čl. 94 st. (1) tač. a) and i) (3 edits); 13 articles, 49 norms |
| Zakon o plaćama i naknadama u organima vlasti Kantona Sarajevo (33/11, 5/13, 9/15) | act lists | Repealed by 5/19 čl. 49; not ingested |
| The Government's bylaws under both laws (rank coefficients, compensations, base) | - | Not searched, not ingested (bylaws) |

**The pay law.** `https://mf.ks.gov.ba/sites/mf.ks.gov.ba/files/2023-11/` holds the gazette pages of 5/19 (`5-19.pdf`, old YU
font; the Ministry of Internal Affairs' copy has the same text) and 40/22 (`40-22_0.pdf`, a scan: transcribed in
`scripts/corpus/transcribed/` and read against the Ministry of Internal Affairs' print of the act from sluzbenilist.ba, which
has 'organzacija' for the page's 'organizacija'). 6/25 is the Ministry of Internal Affairs' file of 2025-02 with a text layer;
its page with the tables was read against the Ministry of Finance's scan. SHA-256 of each file: in the recipe.

**The old police law.** The Ministry of Internal Affairs' page 'Zakon o policijskim službenicima Kantona Sarajevo' of 2017
(Wayback Machine, 27. 3. 2017) linked two files under `mup.ks.gov.ba/sites/mup.ks.gov.ba/files/`: `Zakon o policijskim
sluzb. K Sa 4-08 i 25-06.pdf` (25/06) and `408.pdf` (4/08). The Ministry's addresses no longer answer with the files; the
Wayback Machine has both (snapshots of 19. 2. 2018). They are Word copies of the gazette text, not images of its pages, which
were not found: read the gazette before relying on the exact wording in a finding.

**No pay law for the police.** The Assembly's work programme for 2014 (Wayback Machine, page
'Zakon o plaćama i naknadama policijskih službenika Kantona Sarajevo' of `skupstina.ks.gov.ba`) lists the bill as 'Nije bio na
dnevnom redu'. The Wayback Machine also holds the Ministry's preliminary draft
(`prednacrt_zakona_o_platama_i_naknadama_pol_sluzb_ks.pdf`, 16. 6. 2015), which was not read.

**Amendments.** Taken from the act lists 1996–50/26 as MH-822 read them the same day (patterns `PLA[CT]`, `POLICIJSK`; unchecked
issues above); not run again in MH-881, as sluzbenilist.ba answered too slowly.

### Kanton Sarajevo: the decree on police pay (MH-1028)

Searched on 2026-12-23. **Not found, not ingested**: the Uredba o plaćama i naknadama plaća policijskih službenika Ministarstva unutrašnjih
poslova Kantona Sarajevo (10/09 of 30. 3. 2009; before it 23/07, 35/07, 39/08), the bylaw of 25/06 čl. 85 st. 4 and 95. Only its title was read.

| Tried | Result |
|---|---|
| The Ministry of Internal Affairs' list `mup.ks.gov.ba/propisi_svi?page=0` … `14` | No entry with 10/09 and none of this title; 'Uredba o dodatku na placu 18.09.pdf' (18/09) is another decree, on the special supplement of the director of the inspection authority. Six guessed file names in `/sites/default/files/2023-05/`: 404 |
| The same list in the Wayback Machine (`/preuzimanja/legislativa`, pages 0–5 of 2015–2018; `/preuzimanje/legislativa`, pages 0 and 2 of 2011) | Not listed. Pages 1 (2011) and 3 (2013) did not load |
| Wayback Machine file lists (CDX) of mup, vlada, mf, propisi and skupstina.ks.gov.ba, PDF files of ks.gov.ba, sindikat-ks.org, and the Ministry's site to 2011, mupks.ba | No file of this name. mupks.ba has almost no documents, and its page 'Zakoni' (2007, 2008) names no pay decree |
| sllist.ba (the gazette's former site) in the Wayback Machine | The canton's issues of 2009 are behind a login (401) and 10/09 is not among them; the texts on sluzbenilist.ba need a subscription |
| Web searches by title, number and court decisions | No text and no decision quoting it |

A file saved under a name that says nothing of its content could have been missed; the file lists were searched by name.

**What was read about it** (none of it the decree, so nothing of it is a basis for a finding):

- The Ministry's preliminary draft of a police pay law (`prednacrt_zakona_o_platama_i_naknadama_pol_sluzb_ks.pdf`, Wayback Machine, 16. 6. 2015,
  čl. 35 tač. b) would have ended 'odredbe Uredbe o platama i naknadama plata policijskih službenika … broj: 10/09', so the Ministry still counted it in force then.
- The Ministry's comparison table with the bill of 2012 (`mup.ks.gov.ba/sites/default/files/2023-05/Uporedne%2520tabele.pdf`; the bill was not
  adopted) gives coefficients 'po važećim propisima': policajac 1,68, stariji policajac 1,75, narednik 1,82, stariji narednik 1,89, mlađi inspektor
  2,22, inspektor 2,34, viši inspektor 2,58, samostalni inspektor 2,96, glavni inspektor 3,37, generalni policijski inspektor 4,22. The table does not
  name the regulation; its net salaries give a base of about 463 KM.

**Collective agreements regulate the same matters.** The act lists 2022–50/26 (`--match 'SINDIKAT.*POLICIJ'`) name agreements between the Government and the
Sindikat policije: 6/22 with 20/22, then 4/24 (1. 2. 2024), then 13/26 (2. 4. 2026). The lists of 2018–2021 were read in MH-1580 (below).

| Agreement | Where | Read |
|---|---|---|
| 4/24, ended by 13/26 čl. 82 | `mup.ks.gov.ba/sites/default/files/2024-02/kolektivni%20ugovor%20%20Vlada%20i%20sindikat%20policije.pdf`, gazette pages with a text layer | čl. 3, 22–49, 76–81 read; ingested in MH-1580 (below) |
| 13/26, applied 1. 1. 2026 to 31. 12. 2027 (čl. 81) | Its last page only (čl. 76–82), in `mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/13_26-Pravilnik-o-internim-kontrolama.pdf` | čl. 76–82; the rest was found in MH-1053 (next section) |

Agreement 4/24 čl. 29 has the federal law's coefficients (2,70 to 6,95) and čl. 26 st. 3–4 a floor of 70% of the average net salary. 13/26 was found, ingested
and compared with the laws in MH-1053 (next section). What it means for the findings: `documentation/leads/mh-983-ks-police-pay-fbih.md`, 'MH-1028'.

### Kanton Sarajevo: collective agreement for the police (MH-1053)

Searched on 2026-12-23. Recipe: `scripts/corpus/ks_police_agreement.py` (SHA-256 of both files checked).

| Act | Gazette | Status |
|---|---|---|
| Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (signed 25. 3. 2026) | 13/26 of 2. 4. 2026, pp. 27–38 | **Ingested**; 83 articles (čl. 1–82 with 37a), 276 norms |
| The agreement it replaced, 4/24, and 6/22 with 20/22 | act lists | Ended (13/26 čl. 82); 4/24 and 6/22 ingested in MH-1580 (next section), 20/22 not found |
| Uredba o plaćama i naknadama plaća policijskih službenika, 10/09 | act list | Searched again by title and number on the web and in the union's and the Ministry's lists: **not found** |

**The copy.** The union, a party to the agreement, posts the gazette's own pages with their text layer:
`https://sindikatpolicijeks.co.ba/v3/wp-content/uploads/2026/05/Kolektivni-ugovor-policija-2026.pdf`, linked from its page
`https://sindikatpolicijeks.co.ba/?p=2796`. It is not an official site. Page 38 (čl. 76–82) is also on the site of the canton's Ministry for labour,
in the file of another act of the issue (`mrsri.ks.gov.ba`, MH-1028): compared word for word, no difference. Pages 27–37 have no second copy.

**Amendments.** The act lists of 2026 to 50/26 (`gazette_toc.py --gazette ks --match POLICIJ`) name the agreement and the Government's decision consenting
to it, both in 13/26, and nothing later.

**A police pay law** is still only planned: the Assembly's site has a draft (nacrt) in its programme for June 2025 (`skupstina.ks.gov.ba/node/1084739`), and the act
lists to 50/26 name no such law, so 38/18 čl. 133 st. 2 still keeps 25/06 čl. 84–96.

### Kanton Sarajevo: the earlier collective agreements for the police (MH-1580)

Searched on 2026-12-24. Recipe: `scripts/corpus/ks_police_agreements_earlier.py` (SHA-256 of all files checked). All have ended.

| Agreement | Gazette | Applied | Status |
|---|---|---|---|
| Before 14/20 | 4/18 of 25. 1. 2018, 46/19 of 21. 11. 2019 | to 31. 3. 2020 (14/20 čl. 77 st. (3)) | **Not found** |
| Signed 31. 3. 2020 | 14/20 of 16. 4. 2020 | from 1. 4. 2020, three months (čl. 77) and at most three more (čl. 74) | **Ingested**, 77 articles |
| Signed 16. 10. 2020 | 42/20 of 22. 10. 2020 | 1. 10. 2020 to 31. 12. 2021 (čl. 78) | **Ingested**, 78 articles |
| Signed 4. 2. 2022 | 6/22 of 10. 2. 2022 | 1. 1. 2022 to 31. 12. 2023 (first čl. 81) | **Ingested**, 82 articles |
| Its amendment, signed 4. 4. 2022 | 20/22 of 19. 5. 2022 | | **Not found**, except its last page |
| Signed 19. 1. 2024 | 4/24 of 1. 2. 2024 | 1. 1. 2024 to 31. 12. 2025 (first čl. 81) | **Ingested**, 83 articles (with 37a) |

**The copies** are the gazette's own pages. 14/20, 42/20 and 6/22: `mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/14_20.pdf`,
`42_20_kol_ugovor_sindikat_policije.pdf` and `6_22.pdf`, linked from `mrsri.ks.gov.ba/propisi?page=9`. 4/24: the Ministry of Internal Affairs (address in
the table of MH-1028). The police union's copies of 6/22 (`sindikatpolicijeks.co.ba/v3/wp-content/uploads/2022/02/Kolektivni_ugovor_policija_2022.pdf`)
and 4/24 (`…/2024/02/KU_policija_2024.pdf`) have the same words. 14/20 and 42/20 have no second copy. 42/20 is set in Type 3 fonts; six drawings were
added to `scripts/corpus/outline_glyphs/ks-sluzbene-novine-type3.json`.

**20/22.** The Government consented to the amending agreement in 14/22 (7. 4. 2022). Only page 19 of issue 20/22 was found, in a file of health agreements
posted by the Faculty of Pharmacy (`sf.unsa.ba/wp-content/uploads/2023/01/Kolektivni-ugovori-zdravstvo-2022.pdf`): the end of the publication clause and the
signatures (SPKS 132/22 and 02/01-30-1365/22, 4. 4. 2022). Page 18, with the changes, is missing. Looked for in the lists and guessed file names of
`mrsri.ks.gov.ba` (its 20/22 files are the health agreements, pp. 28–49), the list 'Propisi MUP', `propisi.ks.gov.ba`, the union's posts, search and uploads,
the Wayback Machine's file lists of these sites, and web searches. `sluzbenilist.ba` gives the text to subscribers only. The same places were tried for
4/18 and 46/19; `4_18.pdf` of `mrsri.ks.gov.ba` is another act.

**Act lists.** Those of 2018–2025 were read for POLICIJ (`gazette_toc.py --gazette ks`): no other agreement and no amendment of 14/20, 42/20 or 4/24. The lists
gave nothing for issues 28/18, 43/18, 8/19 and 3/21.

## Kanton Sarajevo: base for police salaries, 2024 to 2026 (MH-1842)

- **Not found.** The laws on the execution of the budget (Službene novine KS 13/25 čl. 18: 400 KM; 52/25 čl. 18: 420 KM; scans, read as images, not ingested) set the base only for users under the authorities' pay law; st. 3
  leaves the others, the police among them, to agreements with their unions. The contents lists of Službene novine KS for 2023 to 2026 name no agreement on the police base. Follow-up: MH-1853, then MH-1862.
- **Tried on 2026-12-25**: `mf.ks.gov.ba`, `mup.ks.gov.ba`, `mpu.ks.gov.ba`, `skupstina.ks.gov.ba` (all answer); the Internet Archive (offline, 503).

## Kanton Sarajevo: base for police salaries, not in the gazette's act lists (MH-1862)

**The act lists of the gazette name no such agreement**, so there is probably no page to find. Searched on 2026-12-25.

- The act lists of Službene novine KS (`gazette_toc.py --gazette ks --match OSNOVIC --match POLICIJ`, 1/24 to 50/26) name agreements on the base for schools only: 4/24 and 7/24 (consent in 3/24, 6/24), 17/25 (16/25), 19/26 (18/26). None is with the police
  union. 13/25 has a decision of the Government on the base for 2025, known here by its title only. The police collective agreement (4/24 čl. 24, 28) leaves the base to an agreement and does not say that it is published.
- **A trap**: the pages of 4/24 the interior ministry posts with the police collective agreement print '385,00 KM' too. That is čl. 1 of the agreement for **preschool and primary education**, the next act on the page, not the police base.
- That the police base was 385 KM in 2024 rests on the ministry's news page (`mup.ks.gov.ba/node/311458`), which is no legal text: no finding was recorded.
- **Tried without a text**: `mup.ks.gov.ba`, the police union's site (`sindikatpolicijeks.co.ba`), web searches.
- **To obtain**: the agreements themselves (2024, 2025, 2026), from the Government of the Canton, the interior ministry or the police union.

## Kanton Sarajevo: law on public gatherings (MH-2000)

Recipe: `scripts/corpus/cantonal_gatherings_2.py`. Files: `https://mup.ks.gov.ba/sites/default/files/2023-05/`, "Zakon o javnom okupljanju ks 32.09.pdf" (a typed copy, not gazette pages) and "Zakon o izmj. zakona o jav. okup. ks 11.11.pdf" (a scan, transcribed in `scripts/corpus/transcribed/`).

| Act | Gazette | Status |
|---|---|---|
| Zakon o javnom okupljanju | 32/09 (23. 11. 2009), 11/11 | **Ingested**, amendment applied |
| Zakon o javnom okupljanju | 17/01 | Not ingested: ended by 32/09 čl. 40 |

It covers peaceful assembly, public events and other gatherings in one law. Amendment check (2026-12-25): the act lists of Službene novine KS for 1996 to 2026 on sluzbenilist.ba name only these three acts; the lists that show no act, and so prove nothing, are named in the act's `meta.json`. The other cantons and the Federation: `several.md`, "FBiH cantons: laws on public gatherings (MH-1977)". Norms: 220, MH-2032; conventions: `corpus/conventions/misdemeanours.md`.
