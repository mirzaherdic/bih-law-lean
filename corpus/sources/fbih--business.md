# Sources: Federation of BiH: banking, companies, procurement and concessions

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
