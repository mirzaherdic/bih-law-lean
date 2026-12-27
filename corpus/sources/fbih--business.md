# Sources: Federation of BiH: banking, companies, procurement, concessions, catering

Part of `corpus/sources/fbih.md`, which names the other parts; moved here word for word.

## Company laws (MH-79)

| Legal order | Act | Source | Status |
|---|---|---|---|
| fbih | Zakon o registraciji poslovnih subjekata u FBiH (27/05, 68/05, 43/09, 63/14, 85/21) | Government of FBiH, old register: 27/05 as PDF (`2005/zakoni/16bos.pdf`), 68/05, 43/09, 63/14 as HTML (`2005/zakoni/37bos.htm`, `2009/zakoni/29bos.htm`, `2014/zakoni/26.htm`). 85/21 is not on the Government's 2021 register; the FBiH Parliament has it as adopted (`/v2/userfiles/file/Usvojeni materijali_2021/Zak_o izmj_ i dop_ Zak_ o reg_ poslovnih_sub_ bos.pdf`, also `.doc`) | **Ingested**, amending acts applied |
| fbih | Zakon o privrednim društvima (81/15, 75/21) | Text: Government of FBiH, old register `2015/zakoni/12.html` (Bosnian; its HTML lists (`<ol>`) carry no paragraph or point numbers, and some points are not nested under their paragraph, čl. 5 st. 2). Labels: the FBiH Securities Commission (komvp.gov.ba, Legislativa › Zakoni › Zakon o privrednim društvima) posts a Bosnian copy of 81/15 with them (`/dokument/132`, retyped PDF with a text layer), the 75/21 gazette page (`/dokument/131`, three columns, text layer not readable in order) and an unofficial consolidated text (`/dokument/130`, used only as a check). Every article's lines correspond one to one with the register's (`company.py restore_labels`). Also tried (MH-301, 2026-12-15): Bosnian or Serbian variants of the Croatian file name in the House of Peoples folder `/dom_naroda/bos/parlament/propisi/usvojeni_p_14_18/` (404; the folder lists only `Zakon_o_gospodarskim_drustvima_hr.pdf`, used to check the labels); registry courts not needed. 75/21 (five articles): Parliament `/v2/userfiles/file/Usvojeni materijali_2021/Zakon o izmj i dop Zakona o privrednim drustvima-bos.pdf`; the register links it on the old server 80.65.161.138, which does not answer | **Ingested** (MH-301), 75/21 applied |

## Public procurement laws (MH-110)

| Legal order | Act | Source | Status |
|---|---|---|---|
| fbih | Zakon o koncesijama (40/02, 61/06) | Government of FBiH, old register: `2002/zakoni/37_bos.htm`, `2006/zakoni/41bos.htm` (Bosnian; Croatian `37_hrv.htm`, `41hrv.htm`) | **Ingested** (MH-305): 40/02 with 61/06 applied (6 edits); act lists 2002–2026: no other amending law |

## Concession bylaws (MH-307)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Pravila o postupku dodjele koncesija (Komisija za koncesije FBiH; the Government's consent 17/06, 68/06), Pravila o utvrđivanju naknada za koncesije (Commission; Odluka o dopuni 34/17, consent 27/17) | Službene novine FBiH 17/06, 68/06, 34/17 (the act lists name the consents and the 2017 addition; the rules themselves are not listed apart) | The act lists 2002–2026 (`--match KONCESIJ`; 2012/072, 2018/090, 2019/059, 2019/061, 2022/004–005 unchecked) name only the consents and the 2017 addition; sluzbenilist.ba issue pages of Službene novine FBiH link no act text (subscription; checked on 34/17). Also listed: Uredba o sadržaju ugovora o koncesiji za istraživanje i eksploataciju nafte i plina (Government, 70/14; a petroleum-law act) and the agricultural-land rulebook (78/09, 31/24; agricultural land law) | Not ingested: no free official text (MH-308) |

## Concession bylaws (MH-308)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Pravila o postupku dodjele koncesija; Pravila o utvrđivanju naknada za koncesije (Komisija za koncesije FBiH) | Službene novine FBiH 17/06, 68/06 (consents; web pages found by search cite the procedure rules as '68/06' and the fee rules as '67/06', not checked), 34/17 | No free text: the Commission's domain does not resolve from the runner, the Government's register (`fbihvlada.gov.ba/bosanski/zakoni/2005/odluke/dodatak 309.pdf` holds the Commission's policy document, not the rules) and web searches (2026-12-15) give no copy | Not ingested: no free official text |

## Foreign exchange bylaws (MH-1870)

The implementing acts of the FBiH Zakon o deviznom poslovanju (47/10, 35/26; the law: "Foreign exchange law (MH-1856)"), read on 2026-12-25. This record supersedes that section's list of
implementing acts not ingested. Source: the Federal Ministry of Finance, `https://www.fmf.gov.ba/Content/Read/zakoni` ('Zakoni', section 'Zakon o deviznom poslovanju'), DOCX files under
`/Content/Open/<number>`; retyped texts, not gazette pages. Built by `scripts/corpus/fbih_foreign_exchange_bylaws.py`, which checks each file's SHA-256.

| Act | Gazette | File | Status |
|---|---|---|---|
| Uredba o provođenju pojedinih odredbi Zakona o deviznom poslovanju | 91/26 (18. 11. 2026) | 102938 | **Ingested** (41) |
| Pravilnik o postupku otvaranja i vođenja deviznih računa i deviznih štednih uloga rezidenata u banci | 56/10 (6. 9. 2010) | 101074 | **Ingested** (15) |
| Pravilnik o uslovima i načinu otvaranja, vođenja i zatvaranja računa nerezidenata u banci | 56/10 (6. 9. 2010) | 101075 | **Ingested** (18) |
| Pravilnik o izvještavanju o kreditnim poslovima s inostranstvom | 92/26 (20. 11. 2026) | 102939 | **Ingested** (16), applied from 1. 1. 2027; forms KP 1 to KP 5 not ingested |
| Odluka o fizičkom prenosu gotovine | 92/26 (20. 11. 2026) | 102946 | **Ingested** (14 points); forms (file 102947) not ingested |

- **Act lists** (`gazette_toc.py --gazette fbih --from 2010 --to 2026`, up to 100/26; patterns DEVIZN, MJENJAC, NEREZIDEN, GOTOVIN, KREDITNI POSLOV, INOSTRANSTV, INOZEMSTV, KONVERTIBILN, VIRTUELN, STRAN VALUT, PLATNI PROMET): no
  amendment of the five acts. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Ended, not ingested**: the five decisions of 58/10. Four ended by decisions in 91/26: payment and collection in foreign currency and cash; residents' cash dealings with non-residents; exchange offices (with 49/11);
  accounts abroad (with 73/22). The fifth, on taking out foreign cash and cheques (with 38/17), is still on the Ministry's page; no list shows its end by title. 100/25, whose text was not read, regulated the same subject and was ended by 92/26.
- **Ends on 1. 1. 2027, not ingested**: the Pravilnik o načinu, rokovima i obrascima izvještavanja o kreditnim poslovima sa inostranstvom 79/10, 47/20, 82/21 (file 101073, the Ministry's unofficial consolidation).
- **Ingested in MH-1877** (section below): the Banking Agency's Odluka o minimalnim standardima za obavljanje mjenjačkih poslova 95/13, 103/18 (fba.ba). The Agency's decision on the control of exchange offices 95/13 was repealed by 79/24.
- **Not found in the lists**: an act of the Securities Commission on providers of virtual currency services (law čl. 54a st. 4). The Agency's rule on reports of exchange operations (law čl. 47 st. 2) was found in MH-1877 (section below).
- **Other sites**: fbihvlada.gov.ba and finpol.gov.ba (the Financial Police, 'Pravilnici') answer the runner only with a page that asks for a browser.
- **The law itself**: the same page has the Ministry's unofficial consolidation of 47/10 with 35/26 (file 102937, SHA-256 `a0dc303299fd487818682e43f03296c58a4b808a633ed96ded4da88a189211eb`). Letters and digits, paragraph
  numbers left out, agree with the text built in MH-1856 in every article.
- **Copy of a travel document (BIH-1732)**: none of the acts is a law, so none can prescribe a copy in the sense of the state Zakon o putnim ispravama čl. 2 st. 3. The Pravilnik on residents' accounts has the document shown only
  (čl. 6, 8). The Pravilnik on non-residents' accounts asks for the passport or another identity document (čl. 8 st. 1) in a certified copy (st. 5), and the Odluka o fizičkom prenosu gotovine for a copy of an identification
  document with a picture (point V st. 1). Both leave a choice of document. BIH-1732 is unchanged; the two provisions are leads of MH-1876.

## The Banking Agency's decision on exchange offices (MH-1877)

Read on 2026-12-25 on fba.ba ('Podzakonski akti - Banke'), PDFs with a text layer under `/images/banke_podzakonski_2/`, as adopted by the Agency's Upravni odbor; not the gazette pages. Built by
`scripts/corpus/banking_bylaws.py --only fbih-exchange-offices`. (`curl` gets no answer from the site; `banking_bylaws.fetch` does.)

| Act | Gazette | File | Status |
|---|---|---|---|
| Odluka o minimalnim standardima za obavljanje mjenjačkih poslova | 95/13 (29. 11. 2013) | `Odluka_o_minimalnim_standardima_obavljanja_mjenjackih_poslova_bos.pdf` | **Ingested** (32, of them čl. 30 and 31 deleted; 77 norms) |
| Odluka o izmjenama … | 103/18 (26. 12. 2018) | `odluka_o_izmjenama_odluke_o_mjenj_posl_-26_12_18_bos.pdf` | Applied: deletes čl. 30 (daily reports to the Agency) and čl. 31 (annexes) |
| Ispravka/dopuna | 99/13 | `Ispravka_Odluke_Mjenjacki_poslovi_bos.pdf` | Read, not ingested: only adds Prilog 1 and 2, the forms of the deleted čl. 30 |

- **The Ispravka 99/13 is of this decision**, not of the Odluka o postupku kontrole obavljanja mjenjačkih poslova 95/13, as the title on the Agency's site says: its text names this decision, and 103/18 čl. 1 cites this decision as '95/13 i 99/13'.
- **Still in force** as far as the act lists show: `gazette_toc.py --gazette fbih --from 2010 --to 2026`, up to 100/26, patterns MJENJAC, MINIMALNIM STANDARDIMA, IZVJESTAJIMA KOJE, DEVIZNIM? POSLOV (2012/072, 2018/090, 2019/059, 061, 2022/004, 005
  not conclusive). 79/24 ended only the decision on the control procedure. The Government's rules 58/10, 49/11, from which čl. 2 takes its terms, ended with 91/26; the Uredba 91/26 neither names nor repeals this decision.
- **Reports on exchange operations** (law čl. 47 st. 2; Uredba 91/26 čl. 36 st. 3): the Agency's Odluka o izvještajima koje banka dostavlja Agenciji … u nadzorne i statističke svrhe 89/24 (13. 11. 2024), adopted also under the law's čl. 47. Its čl. 6
  has the **bank** report monthly, within 10 days, on its own exchange operations (M-2) and on those of the authorised exchange offices (M-1). Amended by 98/25 and 91/26 (forms renamed PP 01.00 to PP 03.00). PDFs under `/upload/docs/`:
  `1_odluka_o_izvjestajima_necorep_bos_05_11_24_vps.pdf`, `3_odl_o_izm_i_dop_za_nadz_i_stat_izvj_16_12_25_za_uo_bos_pnE.pdf`,
  `odluka_izmjenama_i_dopunama_odluke_o_izvjestajima_koje_banka_dostavlja_agenciji_u_nadzorne_i_statisticke_svrhe_STv.pdf`. **Ingested in MH-1882** (section below).
  No act was found that sets the content and deadlines of a report the authorised exchange office itself sends to the Agency (the daily one of čl. 30 st. 2 ended with 103/18).

## The Banking Agency's decision on bank reports (MH-1882)

Read on 2026-12-25 on fba.ba, PDFs with a text layer under `/upload/docs/`, as adopted by the Agency's Upravni odbor; not the gazette pages. Built by `scripts/corpus/banking_bylaws.py --only fbih-bank-reports`.

| Act | Gazette | File | Status |
|---|---|---|---|
| Odluka o izvještajima koje banka dostavlja Agenciji za bankarstvo FBiH u nadzorne i statističke svrhe | 89/24 (13. 11. 2024) | `1_odluka_o_izvjestajima_necorep_bos_05_11_24_vps.pdf` | **Ingested** (12, 59 norms) |
| Odluka o izmjenama i dopunama … | 98/25 (24. 12. 2025) | `3_odl_o_izm_i_dop_za_nadz_i_stat_izvj_16_12_25_za_uo_bos_pnE.pdf` | Applied: čl. 2 st. 1 tač. 40 to 43 inserted, the later items renumbered; čl. 7a inserted |
| Odluka o izmjenama i dopunama … | 91/26 (18. 11. 2026) | `odluka_izmjenama_i_dopunama_odluke_o_izvjestajima_koje_banka_dostavlja_agenciji_u_nadzorne_i_statisticke_svrhe_STv.pdf` | Applied: čl. 1 st. 5 and čl. 6 st. 1 replaced, čl. 2 st. 1 tač. 69 to 71 added |

- **Act lists** (`gazette_toc.py --gazette fbih --from 2020 --to 2026`, up to 100/26; patterns IZVJESTAJIMA KOJE, STATISTICKE SVRHE): no other amendment, no repeal. Issues 2022/004, 005 not conclusive.
- **Reports on exchange operations** (law 47/10 čl. 47 st. 2; Uredba 91/26 čl. 36 st. 3) are its čl. 6: the bank reports monthly, within 10 days, on its own exchange operations (PP 02.00, earlier M-2) and on those of the authorised
  exchange offices (PP 01.00, earlier M-1). It sets nothing for a report the exchange office itself sends. This answers "Not found in the lists" of "Foreign exchange bylaws (MH-1870)" for the banks only.
- **Not ingested**: the forms and the Director's instructions (čl. 8), which are not in these PDFs; the earlier decision 86/20, 43/22, 103/22, 98/23 (replaced; its čl. 2 st. 1 tač. 27 to 31 applied until 30. 6. 2025); the separate decision on
  reports under the COREP framework 41/24.

## Banking and AML laws (MH-117)

| Legal order | Act | Source | Status |
|---|---|---|---|
| fbih | Zakon o bankama (27/17, 22/25, dopuna 2026) | Government of FBiH, old register `2017/zakoni/12b.html` (Bosnian; 'lj'/'nj' often typed with the Cyrillic 'ј'; section titles 'Odjelјak' so typed, read by `fetch_act.py` since MH-117); 22/25 and the Zakon o dopuni of 2026 on the new register (`/bs/18-zakon-o-izmjenma-i-dopunama-zakona-o-bankama`, `/bs/19-zakon-o-dopuni-zakona-o-bankama`; UTF-8 pages that declare their charset late, read by `fbih_register.decode` since MH-117). 27/17 repealed the earlier law 39/98 … 66/13 (čl. 253) | **Ingested**, 22/25 and 2026 applied (46 edits) |
| fbih | Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (75/17) | Government of FBiH, old register `2017/zakoni/18.html`; repealed the law 9/96 … 77/12 (čl. 53) | **Ingested** |

## Banking and AML bylaws (MH-118)

- **FBiH**: the Agencija za bankarstvo FBiH posts its decisions on fba.ba ('Podzakonski akti - Banke', `/bs/podzakonski-akti-banke`,
  one page per act linking a PDF under `/upload/docs/` or `/images/…`): the text adopted by its Upravni odbor, mostly with a text
  layer, some as scans. Not the gazette page (Službene novine FBiH has no free act text). The site sends its certificate without the
  intermediate; `banking_bylaws.fetch` adds the intermediate named in the certificate (Sectigo DV R36, from crt.sectigo.com), so
  verification stays on; `curl` needs `--http1.1` there (HTTP/2 requests got no answer).

| Legal order | Act | Gazette | Status |
|---|---|---|---|
| fbih | Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke | 90/17 | **Ingested** (18) |
| fbih | Odluka o uslovima i ograničenjima u obavljanju poslova s licima u posebnom odnosu s bankom i obavezi banke o obavještavanju Agencije | 89/24 | **Ingested** (8); replaced 81/17 |
| fbih | Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti | 79/24 | **Ingested** (48, MH-321): the Agency's 25-page scan transcribed by hand (`scripts/corpus/transcribed/`); its čl. 47 st. 2 repeals the decision of the same title 10/24 |
| fbih | Odluka o sistemu internog upravljanja u banci | 39/21, 35/25 | **Ingested** (90, MH-321); 35/25 applied (10 edits); replaced six decisions of 2017 (81/17, 90/17) from 31. 12. 2021 |
| fbih | Odluka o upravljanju kreditnim rizikom i utvrđivanju očekivanih kreditnih gubitaka | 100/25 | **Ingested** (37, MH-321); applied from 30. 6. 2026, replacing 44/19, 37/20, 35/25; tables and formulas written a row or formula per line; Prilog 1 not ingested |
| fbih | Odluka o superviziji banaka i postupcima Agencije za bankarstvo FBiH | 90/17, 94/21, 35/25 | **Ingested** (26, MH-321); 94/21 and 35/25 applied (15 edits) |
| fbih | Odluka o izračunavanju kapitala banke | 98/23, Ispravka 13/24 | **Ingested** (150 + Prilog I–II, MH-322): the Agency's 99-page PDF (text layer); its 22 tables and the formulas set in a symbol font, which the text layer scatters or (čl. 41 st. 11, čl. 132 st. 3) leaves out as pictures, were each read on a pdf.js rendering and written a row or formula per line (`scripts/corpus/fbih_capital.py`); the Ispravka (Director of the Agency, 13. 2. 2024; text layer) applied to čl. 149 st. 6; Prilog III and IV (lists of exchanges and third countries) not ingested |
| fbih | Odluka o velikim izloženostima | 98/25 | **Ingested** (27, MH-322); replaced 81/17, 35/25 |
| fbih | Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja saglasnosti za izbor odnosno imenovanje članova nadzornog odbora i uprave banke i ukidanje izdatih saglasnosti | 90/17 | **Ingested** (12, MH-324): found missing by MH-120 (cited by 39/21 čl. 77 and 82 and by the licence decision 90/17 čl. 9); the Agency's PDF (text layer, /images/banke_podzakonski_2/Odluka_Izbor_no_i_uprava_bos.pdf); two articles printed 'Član 10.' kept as published; Prilog 1 (Upitnik) not ingested; replaced the Uputstvo za licenciranje i druge saglasnosti 37/15 |

Part 3 (MH-322, 2026-12-15): the FBiH capital decision 98/23 (with its Ispravka 13/24) and large exposures decision 98/25, same recipe; act lists re-read with `gazette_toc.py --gazette fbih --from 2023 --to 2026 --match "IZRACUNAVANJU KAPITALA" --match "VELIKIM IZLOZENOSTIMA" --match Ispravka` (no amendment of either). New hooks in `banking_bylaws.py`: `subtitles` (unnumbered sub-titles in capitals under a numbered part, into `section`), `split_before` (list items the text layer runs into the line above), `annexes` (annexes after the signature kept as entries, `Prilog I`), and `replace_lines` with `after` (the replaced lines start after an anchor line, for formulas whose first line is a stray glyph) and `at_count`; the tables and formulas of the capital decision are in `scripts/corpus/fbih_capital.py`. Renderings: pdf.js 4 in node with `@napi-rs/canvas` (no browser), `standardFontDataUrl` given as a file path, not a URL, or the PDF's non-embedded Times glyphs are dropped.

Part 5 (MH-324, 2026-12-16): the FBiH decision on consents for supervisory and management board members (90/17), same recipe (`fbih-board-consents`). Act lists re-read with `gazette_toc.py --gazette fbih --from 2017 --to 2026 --match "SAGLASNOSTI ZA IZBOR" --match "CLANOVA NADZORNOG ODBORA I UPRAVE" --match "AGENCIJ\w* ZA BANKARSTVO"` (issues 2018/090, 2019/059, 061, 2022/004, 005 not conclusive): 90/17 and no amendment; the Agency's page lists the same. Tooling: `numbered_twice` (an article number printed twice, kept as published; the rest of the sequence still checked) and `merged_titles` keys 'čl. 10#2' (the second article of that number). On the runner, /tmp is a tmpfs with a per-user quota that earlier sessions' caches had filled; the gazette cache went to ~/.cache instead.

## Foreign exchange law (MH-1856)

`corpus/fbih/zakon-o-deviznom-poslovanju`, built by `scripts/corpus/fbih_foreign_exchange.py`. Read on 2026-12-25.

| Gazette | Source | SHA-256 | Use |
|---|---|---|---|
| 47/10 (4. 8. 2010) | Tax Administration of FBiH, retyped PDF: `https://www.pufbih.ba/v1/public/upload/zakoni/07a49-zakon-o-deviznom-poslovanju-sl.nov.br.47-10.pdf` (found in `https://pufbih.ba/api/regulations/public/all`) | `9d1d9cc536c60d4457bc034f8088ee6a6330d54581acb446ff3c4b25e4dbd527` | the base text |
| 35/26 (13. 5. 2026) | Parliament of FBiH, the law as adopted: `https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2026/Devizno_poslovanje_bos.pdf` | `fcb96ed7e28c2b0d413defc12c9e43392b82b66c10cd928569fd238a073f5bb7` | applied, 102 edits; in force from 21. 5. 2026 |
| to 35/26 | a law office's unofficial consolidation: `https://advokat-prnjavorac.com:8443/zakoni/Zakon_o_deviznom_poslovanju_FBiH.pdf` | `a40bc57a269f2d784c23fd84d72ba883c5790c1a4544d8db71425745a74f902c` | compared only: the same words in every article |

- **Amendment check**: act lists of Službene novine FBiH 2010–2026 (`gazette_toc.py --match DEVIZN`, up to 100/26): 35/26 is the only amending law. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Not read**: the gazette pages of either law. The Government's register answers with a page that asks for a browser, and the Internet Archive was offline on that day.
- **Implementing acts seen in the lists, not ingested**: the Government's Uredba o provođenju pojedinih odredbi Zakona o deviznom poslovanju 91/26 (18. 11. 2026), which came with the end of the decision on accounts abroad 58/10, 73/22; the
  Ministry of Finance's Pravilnik o postupku otvaranja i vođenja deviznih računa i deviznih štednih uloga rezidenata u banci 56/10.
- **Repealed predecessors, not ingested**: 35/98; Zakon o kreditnim poslovima sa inostranstvom, Službeni list RBiH 2/92, 13/94.

## Bills of exchange, cheques, securities market, obligations (MH-1964)

Read on 2026-12-25 to find whether a bill of exchange (mjenica) and a cheque (ček) are securities (BIH-2250). Built by `scripts/corpus/fbih_bills_cheques.py` and
`scripts/corpus/fbih_securities_market.py`. The live `fbihvlada.gov.ba` answers scripts with a browser check, so its old pages were read in the Wayback Machine.

| Act | Gazette | Source | SHA-256 | Use |
|---|---|---|---|---|
| Zakon o mjenici | 32/00 (30. 8. 2000) | `http://web.archive.org/web/20040929224411id_/http://fbihvlada.gov.ba:80/bosanski/zakoni/2000/zakoni/31%20b%20o%20mjenici.htm` | `c609501630f1ba6cda962bd6d2a56078e1cad594878b05d21b8bc1c4a71edf45` | **Ingested**: the base text (113 articles with 111a) |
| | | Croatian page `http://web.archive.org/web/20021230045000id_/http://www.fbihvlada.gov.ba:80/bosanski/zakoni/2000/zakoni/31%20h%20o%20mjenici.htm` | `83ad5177dfb0dd518ab94b6292b776652aac7404fa068b203fa244c01ccc4b03` | compared |
| | 28/03 (26. 6. 2003) | `http://web.archive.org/web/20041127212431id_/http://fbihvlada.gov.ba:80/bosanski/zakoni/2003/zakoni/23bos.htm` | `6bdf6596d3d33c3b0ca953142168440d383d481b831fa056d5a7d4ea318484dc` | applied: čl. 111a |
| Zakon o čeku | 32/00 (30. 8. 2000) | `http://web.archive.org/web/20040929224442id_/http://fbihvlada.gov.ba:80/bosanski/zakoni/2000/zakoni/32%20b%20zakon%20o%20ceku.htm` | `22d53dd315dc06d90523dbde37cea7f84003e9afd8ab625a41b23b7eea6a90d3` | **Ingested**: the base text (33 articles) |
| | | Croatian page `http://web.archive.org/web/20021230050538id_/http://www.fbihvlada.gov.ba:80/bosanski/zakoni/2000/zakoni/32%20h%20zakon%20o%20ceku.htm` | `58d13792d259f21b7eaaac5426ca82561c9b3557df8ff507e1693e52dd75e4b0` | compared |
| | 77/15 (7. 10. 2015) | `https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p_14_18/Zakon%20o%20ceku%20bos%2023%2004%2015.pdf` (as adopted) | `032e85ce9c9b80a30561cb891e7c29b5945740edac65d7583769674e4349c759` | applied: čl. 28, 30; čl. 29 deleted |
| Zakon o tržištu vrijednosnih papira | 85/08, 109/12, 86/15, 25/17 | the Securities Commission's unofficial consolidated text, `https://komvp.gov.ba/dokument/133` | `fe6118714652473ae9e3812a3de5e7465adf745694cf3de10e7760674e22628e` | **Ingested** (278 articles) |
| | 109/12 (19. 12. 2012) | `https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p/Vrijednosni%20papiri.pdf` (as adopted; the Commission's `dokument/136` has no text layer) | `627992720dc76a2ce7cf4fd6393c332f23baa4d64d5a5dc2b74329a4c6b6d93d` | compared |
| | 86/15 (6. 11. 2015) | `https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p_14_18/trzistu_vrijednosni_papira.pdf` (as adopted); `dokument/135` | `b1badc1b5fe93b9ca857cc441a2bf309a57c2cb38bf847c4a867e53deb3fba9c` | compared |
| | 25/17 (5. 4. 2017) | `https://komvp.gov.ba/dokument/134`; Parliament's copy `v2/userfiles/file/Usvojeni%20materijali_2017/Zakon_izm_dop_TVP%20bos.pdf` | `e7543a510b46f792bc15a514896e7fdf7153c5048af54a4e5dde89ce9e139920` | compared |

- **Amendment check**: act lists of Službene novine FBiH 1996–2026 (`gazette_toc.py`, matches MJENIC, ČEKU, ČEKOVI, OBLIGACION, OBVEZN, VRIJEDNOSN, up to 100/26): only the acts above and below. Issues
  2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **No diacritics** on the Government's pages of 2000: restored with a fixed word table (each act's notes).
- **Not read**: the gazette pages of 32/00, 28/03 and 77/15. A free copy of the bills law elsewhere has no diacritics either.
- **Not ingested, because they say nothing of what a security is**: Zakon o Registru vrijednosnih papira 39/98, 36/99, 33/04 (`komvp.gov.ba/dokument/141` consolidated, 142–144) and Zakon o Komisiji za
  vrijednosne papire 39/98, 36/99, 33/04, 92/13 (authentic interpretation), 6/17 (`dokument/124` consolidated, 125–129): the register's and the Commission's organisation. **Repealed**: Zakon o vrijednosnim papirima 39/98, 36/99
  (by čl. 271 of the market law); Zakon o mjenici and Zakon o čeku, Službeni list RBiH 2/92.

**Zakon o obligacionim odnosima: not ingested here, its own issue (MH-1994).** Službeni list SFRJ 29/78, 39/85, 45/89, 57/89, taken over by Službeni list RBiH 2/92, 13/93, 13/94; amended in the Federation by 29/03 (30. 6. 2003) and 42/11
(13. 7. 2011). What was found:

- 29/03, čl. 437 st. 2 and 3 replaced: `http://web.archive.org/web/20041127212452id_/http://fbihvlada.gov.ba:80/bosanski/zakoni/2003/zakoni/25bos.htm` (`2b12e99f5d7e282c16a2b6dfa0077340ca29ee4b61d581e3784184e76905af92`).
- 42/11, "društvenih" deleted in čl. 374 st. 1: `https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p/Zakon%20o%20izmjeni%20Zakona%20o%20obligacionim%20odnosima.pdf` (`902a786c85a0ab1f367d5fec86ea97807c00730ad20c703b6a7f288de1ef3d8b`).
- The base text from a public body: a PDF of the Government of Montenegro, `https://wapi.gov.me/download/180fb1a1-08a9-4950-975b-bf1a8e654851?version=1.0` (193 pages, saved but not read: check which versions it holds), and one of
  the Serbian Anti-Corruption Council (ekavian, with the later SRJ 31/93, which does not apply here). The texts of RBiH 2/92, 13/93 and 13/94 were not found.
- Leads only, not official: `https://pravnapomoc.upfbih.ba/udocs/Zakon20o20obligacionim20odnosima20FBiH.pdf` (its part on securities is čl. 234 to 261); the Kanton Sarajevo government's `propisi.ks.gov.ba` file is a copyrighted author's
  consolidation, 404 now, and cut at čl. 178 in the Wayback Machine.
- 62/06 lists a decision approving the transfer of the competence for a law on obligations to BiH; no state law was found in the lists read.

## Law on obligations (MH-1994)

Read on 2026-12-25; built by `scripts/corpus/fbih_obligations.py`. No text of the law published by a body of BiH was found.

| Text | Source | SHA-256 | Use |
|---|---|---|---|
| SFRJ law with SRJ 31/93, ekavian | Anti-Corruption Council of the Government of Serbia: `http://www.antikorupcija-savet.gov.rs/Storage/Global/Documents/zakoni_pdf/Zakon%20o%20obligacionim%20odnosima.pdf` | `6bb8b53ddf74b3c6e8cb865c7297ca8c8dc43c022276e2f5c33f45c44b1ee635` | **the base text**, without the articles 31/93 or RBiH acts reworded |
| 29/03 (30. 6. 2003) | the Government of FBiH's old page: `http://web.archive.org/web/20041127212452id_/http://fbihvlada.gov.ba:80/bosanski/zakoni/2003/zakoni/25bos.htm` | `2b12e99f5d7e282c16a2b6dfa0077340ca29ee4b61d581e3784184e76905af92` | applied: čl. 437 st. 2, 3 |
| 42/11 (13. 7. 2011) | the Parliament of FBiH, as adopted: `https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p/Zakon%20o%20izmjeni%20Zakona%20o%20obligacionim%20odnosima.pdf` | `902a786c85a0ab1f367d5fec86ea97807c00730ad20c703b6a7f288de1ef3d8b` | čl. 374: nothing left to delete |
| to 42/11, ijekavian, unofficial | `https://pravnapomoc.upfbih.ba/udocs/Zakon20o20obligacionim20odnosima20FBiH.pdf` | `3237244d87dfc46ba0b5e3865355bf90b6a353e7588fd19107aa19d97aa653db` | compared only |
| to 13/94 and RS 3/96, annotated by a lawyer | `https://advokat-prnjavorac.com/zakoni/Zakon-o-obligacionim-odnosima-FBiH-RS.pdf` | `a0b87996d8d12776702305dc83462a9a61df69542ee555325e4737946d7d5c3d` | compared only: its notes name the articles RBiH 2/92 and 13/93 and RS 17/93 changed; the annexes it announces with those texts are not in the file |

- **Not this law**: the PDF of the Government of Montenegro (`https://wapi.gov.me/download/180fb1a1-08a9-4950-975b-bf1a8e654851?version=1.0`) is Montenegro's own law of 2008 (47/08); the one on `md.rks-gov.net` is Kosovo's of 2012.
- **Serbia's legal information system** (`pravno-informacioni-sistem.rs/eli/rep/slsfrj/skupstina/zakon/1978/29/1/reg`) has the law with its gazette history, but only through JavaScript, and it stopped answering after some scripted
  requests; not tried further. Its search listing names SRJ 31/93 and RS 18/2020 too. `ujn.gov.rs` has a DOCX behind a browser check.
- **Not found**: a scan of Službeni list SFRJ 29/78 (HathiTrust and Google Books: search only) and the texts of the decrees on this law in Službeni list RBiH 2/92 and 13/93.
- **Second part (MH-2009)**: čl. 454-1109 come from the same base PDF. Scans of pages of Službeni list RBiH are on the site of a private institute, `www.ipi.ba` (gazette pages, used as evidence only; `/wp-content/uploads/2018/01/`), with a rough text layer:
  `1994-Zakon-o-potvrdivanju-uredbi-sa-zakonskom-snagom-SLBiH-13_94.pdf` (`fb3738705e4cc0935659ef4003c09f2607ddc0f05414d0932ad29ca864a4e4de`; 13/94 of 9. 6. 1994: čl. 1 tač. 16 and 277 confirm the decrees 2/92 and 13/93 on this law, nothing more),
  `1992-Uredba-sa-zakonskom-snagom-o-preuzimanju-i-primjenjivanju-sa-veznih-SLBiH-2_92.pdf` (`311260a05d0a218876a34eeb31d0b522c6515c5bebcdb05e491716e3153c7cec`; the first 4 pages of 2/92: the general decree on
  the federal laws taken over, not the decree on this law) and `1993-Uredba-sa-zakonskom-snagom-o-standardizaciji-SLBiH-13_93.pdf` (`d79d19934cb77e257293c9c14106b6b38bc6309cd122e0ff289ae9dc65df520d`; no hit for the law's name in its text layer).
- **A third text for comparison**: the Croatian law on obligations of 2005, `https://narodne-novine.nn.hr/clanci/sluzbeni/2005_03_35_707.html`, keeps many provisions of the SFRJ law and settled most of the
  words in which the copies differ (`meta.json` notes). Not a law of BiH; no wording taken from it.
- **Amendment check**: the act lists of Službene novine FBiH 1996 to 100/26, read for MH-1964, show only 29/03 and 42/11; issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.

## Law on protection against defamation (MH-2030)

Recipe: `scripts/corpus/fbih_defamation.py`.

| Text | Where | Use |
|---|---|---|
| 19/03 (13. 5. 2003) | Government register, `http://www.fbihvlada.gov.ba/bosanski/zakoni/2003/zakoni/13bos.htm`, Internet Archive's copy of 8. 9. 2019 | The base text. Croatian page `13hrv.htm`: the same numbers throughout |
| 73/05 (28. 12. 2005) | the same register, `…/2005/zakoni/46bos.htm`, copy of 28. 1. 2023 | Applied: čl. 13, 16. Croatian page `46hrv.htm`: the same provisions |
| 59/02 (28. 11. 2002), Decision of the High Representative of 1. 11. 2002 | `https://www.ohr.int/odluka-kojom-se-proglasava-zakon-o-zastiti-od-klevete-federacije-bosne-i-hercegovine/` | Compared word by word with 19/03: the same words but for a capital letter and two abbreviations. Replaced by 19/03; not ingested. The Parliamentary Assembly's PDF (`web.parlament.ba/data/dokumenti/press-kutak/zakon_o_zastiti_od_klevete_federacije_bih_bs.pdf`) is this text too, without 73/05 |

- **Access.** On 2026-12-25 `fbihvlada.gov.ba` answered with a bot check ('One moment, please...'), not worked around; the Internet Archive has the register's pages.
- **Amendment check**: act lists of Službene novine FBiH 1999–2026 (`gazette_toc.py --gazette fbih --match KLEVET`): 37/99 (the High Representative's decision on freedom of information and criminal penalties for insult
  and defamation, not read), 59/02, 19/03, 73/05. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Not read**: the gazette pages (subscription).

## Law on catering (MH-2060)

Recipe: `scripts/corpus/catering.py`.

- **Text used**: `https://fmoit.gov.ba/wp-content/uploads/dokumenti/Zakon-o-ugostiteljskoj-djelatnosti-bosanski-jezik-Sl.novine-br.32-09.pdf` (text layer), of the Federal Ministry of Environment and Tourism. The same folder has the Bosnian and Croatian text as
  `.doc` files (`…-hrvatski-jezik-Sl.novine-br.32-09.doc`), not compared word by word. The gazette page (subscription) was not read.
- **Amendment check** (2026-12-25): act lists of Službene novine FBiH 2001 to 100/26 (`gazette_toc.py --gazette fbih`, UGOSTITELJ, TURIS, TURIZ): the law, a Uredba on inspection 41/11 and rulebooks of the Ministry 32/10, 35/10, 40/10, 53/10,
  68/10, 70/10, 76/11 (none ingested); no act amending or ending the law. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive. Drafts of a new law (2018, 2020) were not adopted according to these lists.
- **Constitutional Court of FBiH**: no judgment on this law in the case lists of MH-1152 and MH-1480. U-34/13 (3. 7. 2014, `fmoit.gov.ba`) concerns the Zakon o turističkim zajednicama 19/96, 28/03 only. Its site did not answer.
- **Cantonal laws**: Hercegovačko-neretvanski has its own (12/17, ingested; before it 5/00, then 3/11, 1/13, 9/15). Zapadnohercegovački too (12/09, 12/11, 10/17; U-10/26 of 6. 5. 2026 rejected the request to review it), not ingested. Kanton 10: its Ministry
  of Economy (`https://www.vladahbz.com/ministarstvo-gospodarstva/propisi-ministarstva/`) lists only the federal law; its gazette was not searched for the title. The other cantons were not checked.

## Law on free zones (MH-2256)

`corpus/fbih/zakon-o-slobodnim-zonama-u-federaciji-bosne-i-hercegovine`, 25/22 (31. 3. 2022), built by `scripts/corpus/entity_free_zones.py`. Read on 2026-12-26.

- **Text used**: the Government's register for 2022, no. 14, `https://fbihvlada.gov.ba/bs/13-zakon-o-slobodnim-zonama-u-federaciji-bosne-i-hercegovine` (Bosnian). Compared word by word with the text as adopted, `parlamentfbih.gov.ba`,
  `/v2/userfiles/file/Usvojeni materijali_2022/Zakon-slobodne-zone-bos.pdf`: no difference. The gazette page (subscription) was not read.
- **Amendment check**: The act lists of Službene novine FBiH 1996–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, free zones and customs zones in the title, 2026-12-26, MH-2256) show no act amending 25/22. Issues whose list was not conclusive: none after 25/22 (before it, in 2022: 4, 5). Later hit: the Government's consent to a smaller zone 'Visoko' (78/23).
- **Not ingested**: the earlier law 2/95, 37/04, 43/04 (repealed by čl. 29). The Foreign Investment Promotion Agency also has a copy (`fipa.gov.ba/publikacije_materijali/zakoni/Zakon o slobodnim zonama u FBiH BOS.pdf`; its site times out).
- **Brčko District** has no law on free zones: none of the 199 titles of the Assembly's register (`https://skupstinabd.ba/index.php/ba/zakon.html`) names one (2026-12-26). The act list of its gazette was not searched.

## Company bylaws: the dependency check (MH-80)

Tier 1 check of what the ingested company and registration laws leave to a bylaw, 2026-12-26. Taken in only where a core provision cannot be decided without the bylaw. Act lists: `gazette_toc.py`, Službene novine FBiH 2005 to 100/26 and
Službeni glasnik RS 2013 to 2026, titles only. FBiH issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 and RS issues 2014/039, 105, 2016/075, 099, 2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104 were not conclusive.

| Core provision | Bylaw | Decision |
|---|---|---|
| FBiH Zakon o privrednim društvima čl. 247 st. 7 | Uredba o vršenju ovlaštenja u privrednim društvima sa učešćem državnog kapitala … (20/16, 3/17, 9/17, 69/17, 96/17, 101/22, 25/25, 97/25) | **Ingested, incomplete** (below). Čl. 247 st. 1 and 5 and čl. 249 let the general meeting decide; čl. 9 st. 3 of the decree ties it to the Government's prior consent, so who decides cannot be read from the law alone |
| the same, čl. 252 st. 3 | Uredba o usavršavanju predsjednika i članova nadzornih odbora i uprava … (71/09, last 19/22) | Not needed: the law itself states the duty to be trained; the decree sets the training |
| FBiH Zakon o registraciji čl. 10 st. 10, čl. 49a st. 6 | Pravilnik o tehničkoj upotrebi glavne knjige registra (7/13); Pravilnik o sadržaju, obliku i načinu popunjavanja prijave … (34/24) | Not needed: keeping the electronic register, forms and the electronic procedure; the law fixes identity checks, decisions and their force itself. Texts not read |
| RS Zakon o registraciji čl. 5 st. 3, 7a st. 4, 12a st. 2 | Pravilnik o korišćenju, tehničkim karakteristikama i održavanju elektronskog dijela Registra (14/18, 40/24) | Not needed: technical, and the form for reserving a name. Text not read. No rulebook on the electronic procedure under čl. 7a in the act lists by title |
| Brčko Zakon o registraciji čl. 8 st. 10, 49 st. 4, 52 st. 2, 65 st. 6 | rulebooks of the Judicial Commission | Not needed: register keeping, forms, electronic procedure. Whether they were adopted was not checked (the gazette's act lists are not free) |
| Brčko Zakon o preduzećima | none delegated | The doubts of BIH-2040 and BIH-2041 concern a law on public enterprises, not a bylaw |

The RS Zakon o privrednim društvima (MH-303) and the state Okvirni zakon (42/04, MH-304) were ingested after this check. MH-82 searched their texts for delegations (words for rulebook, decree, bylaw and regulation): none to a bylaw;
the state law čl. 22 st. 2 leaves registration to the regulations of the entities and Brčko, the RS law čl. 421 st. 5 refers to the securities rules. Also no bylaw naming the registration of business entities is in the act lists of Službeni glasnik BiH 2004–2026.

The decree (`corpus/fbih/uredba-o-vrsenju-ovlastenja-u-privrednim-drustvima-sa-ucescem-drzavnog-kapitala-iz-nadleznosti-federacije-bosne-i-hercegovine`, recipe `scripts/corpus/fbih_state_capital.py`):

- **Text used**: the Government's registers of decrees, Bosnian pages: 20/16 `/bosanski/zakoni/2016/uredbe/10.html`; 3/17, 9/17, 69/17, 96/17 `/bosanski/zakoni/2017/uredbe/` `1`, `2`, `11`, `17` `.html`; 101/22 `/bs/30-uredba-o-izmjeni-uredbe-o-vrsenju-ovlastenja-…-14129`.
  Typed copies, not gazette pages; twelve reading errors corrected against the Croatian page (`10h.html`). The register page of 20/16 leaves out the list of companies; 101/22 prints it whole.
- **Missing**: 25/25 (4. 4. 2025) and 97/25 (19. 12. 2025). The 2025 register names them (nos. 13, 31) without a link; the page names its other decrees follow do not exist for them; the gazette's texts and PDFs need a subscription. The Government put them on the agendas
  of its 51st session (27. 3. 2025) and 269th urgent session (17. 12. 2025), without texts, and the communiqué of the 51st does not mention them. When found: apply them in the recipe and drop the INCOMPLETE note.
