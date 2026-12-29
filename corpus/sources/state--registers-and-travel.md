# Sources: Bosnia and Herzegovina (state): personal documents, registers, travel documents, aliens and asylum

Part of `corpus/sources/state.md`, which names the other parts; moved here word for word.

## Asylum law (MH-415)

The state Zakon o azilu, parent law of the health insurance Pravilnik for persons under international protection (MH-124,
MH-126). Recipe: `scripts/corpus/state_asylum.py`. Searched on 2026-12-16: the act lists of Službeni glasnik BiH 2016–2026
(`gazette_toc.py --gazette bih --match AZIL --match 'MEĐUNARODN.*ZAŠTIT'`, 972 issues; 57 issues list no act and their PDFs
were not conclusive, listed in the act's notes).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Zakon o azilu (Parliamentary Assembly) | Službeni glasnik BiH 11/16, Ispravka 16/16 (no amending act found) | sluzbenilist.ba act pages `/page/akt/inCqYohz4nh78h77PG4gI=` (11/16) and `/page/akt/c2pUXEz6Nok=` (16/16), free HTML | **Ingested** (83 articles), the Ispravka applied (3 edits); 440 norms |
| state | Pravilnik o azilu (Ministry of Security; čl. 81 st. 1), Pravilnik o dopunama Pravilnika o azilu | 69/16, 75/21 | act lists only (not opened) | Not ingested: outside this issue (procedure, forms, documents) |
| state | Pravilnik o standardima funkcioniranja i drugim pitanjima značajnim za rad centra za prihvat i smještaj tražilaca azila (Council of Ministers; čl. 81 st. 4) | 85/22 | act list only (not opened) | Not ingested: outside this issue |
| state | Zakon o kretanju i boravku stranaca i azilu, Chapter VII (36/08, 87/12) | — | — | Not ingested: ended by čl. 82 st. 1; applies only to cases pending on 27. 2. 2016 (čl. 82 st. 3) |

## Road traffic, identity cards, names (MH-870)

| Jurisdiction | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini | 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23 (two laws), 88/23, 35/26 | the Parliamentary Assembly's 'Neslužbeni prečišćeni tekst (juli 2026.)', `https://www.parlament.ba/law/LawDetails?lawId=1235`; the single acts are PDFs of IDDEEA (`iddeea.gov.ba`, 'Zakoni vezani za rad Agencije') and act pages of sluzbenilist.ba (URLs in `meta.json`) | **Ingested** (271 articles, 1282 norms) |
| state | Zakon o ličnoj karti državljana Bosne i Hercegovine | 32/01, 16/02, 32/07, 53/07, 56/08, 18/12 | IDDEEA's PDFs of the base law and of 16/02, 32/07, 56/08, 18/12; 53/07 from the High Representative's site (ohr.int), because IDDEEA's link for it opens a decision on travel documents. No consolidated text found | **Ingested** (44 articles, 163 norms), amendments applied by hand |

- **Struck-through text.** The Assembly's PDF prints deleted words with a line drawn over them. A plain text extraction (`pdftotext`)
  reads them as law. `python3 scripts/corpus/state_road_traffic.py --offline --struck` lists the 133 stretches. Expect the same in
  other 'neslužbeni prečišćeni tekst' files of parlament.ba, and check any act taken from one.
- **Bylaws**, not ingested: identity cards 39/02, 2/09, 102/12 (the amending acts), 8/13 (but for one), 13/13, 14/13, 41/14, 46/21, 10/26 (102/12 on biometric data with 96/14, and 8/13 on data exchange: MH-2855 below); the rulebooks under the road
  traffic law were not looked for.

## Travel documents, JMB, registers (MH-890)

| Jurisdiction | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Zakon o putnim ispravama Bosne i Hercegovine | 4/97, 1/99, 9/99, 27/00, 32/00, 19/01 (two laws), 47/04, 53/07, 15/08, 33/08, 39/08, 60/13 | IDDEEA's PDFs of each act ('Zakoni vezani za rad Agencije'; URLs in `meta.json`). No consolidated text found | **Ingested** (48 articles, 177 norms), amendments applied by hand |
| state | Zakon o jedinstvenom matičnom broju | 32/01, 63/08, 103/11, 87/13, 84/15 | the Parliamentary Assembly's 'Neslužbeni prečišćeni tekst' (parlament.ba, `lawDocumentId=2c35d62c-7a60-407a-9dc5-9dd364e05978`), without 84/15; 84/15 is `https://www.sluzbenilist.ba/page/akt/qCm85jT0tqI=` | **Ingested** (59 articles, 167 norms), 84/15 applied |

- **Two laws in 19/01.** IDDEEA's page links only the shorter one. The other (no. 122) is under `wp-content/uploads/IDDEEA/PROPISI/ZAKONI/…`,
  found by a web search; the act list of the issue shows both. Check the act list when an issue is cited once for two acts.
- **Files under a wrong name.** IDDEEA's `…32_01_bos.pdf` of the personal number law is the Croatian edition. IDDEEA does not list 84/15.
- **Later amendments**: none in the act lists 1997–2026 (`gazette_toc.py --gazette bih`). Not conclusive:
  2000/025; 2007/017, 025; 2013/016; 2014/091; 2015/015, 047, 049, 064, 066; 2016/027, 050, 073; 2017/031, 061, 063, 065;
  2018/073; 2019/018, 031, 047, 049, 051, 057, 058, 067, 071; 2020/003, 005, 009, 011, 019, 037, 042, 050; 2021/037, 055,
  072; 2022/002, 007, 009, 020, 032, 034, 036, 048, 052, 058, 061, 063, 088; 2023/033, 067, 069, 073, 089; 2024/001, 030,
  045, 076; 2025/019, 027, 055, 061, 080; 2026/001, 005.
- **Bylaws not ingested**, by the act lists: travel documents 45/09 (four), 55/09 (nine), 73/13 with 59/14 and 2/17, 83/13, 86/14 (price),
  95/14, 79/21; personal number 39/02 (three) with 2/09, 86/13, 91/13.

## Bylaws on travel documents and the unique personal number (MH-972)

Sources: act pages of the gazette, `https://www.sluzbenilist.ba/page/akt/<id>` (free HTML for these issues, id in brackets), and IDDEEA's list
(`https://www.iddeea.gov.ba/bs/podzakonski-akti/`; it leaves out 28/18, 36/20 and 79/21, and the text layer of its PDFs is garbled for some tools; `pdf_text.py` reads it, MH-1023, and the Croatian PDFs on the personal number, MH-1024). The free PDF of
a whole issue, `https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja=86&NivoIzdavanja_FK=1&GodinaIzdanja=2014`, has a good text layer: use it
to compare. An act page may say 'Ovaj akt nije unešen na bosanskom jeziku' and still carry the Bosnian text. mcp.gov.ba and msb.gov.ba
did not answer (2026-12-23). Status by the act lists of Službeni glasnik BiH 2009–2026.

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o cijeni putnih isprava | 86/14 (`PY6Tj32FaEk=`) | **Ingested** (6 articles, 19 norms); it replaced 56/14 (earlier 80/09) |
| Uputstvo o postupku, cijeni i nadležnosti organa za izdavanje putnih isprava u roku kraćem od propisanog | 86/14 | **Ingested** (6 articles, 14 norms); earlier 55/09, 103/13 |
| Data exchange; data protection in the central records; seized and lost documents; technical conditions; electronic check (amended 55/13, 22/15) | 45/09 (five acts) | **Ingested** (MH-1023). A sixth act of the issue (biometric data, amended 27/10), repealed by 83/13, was **not found** |
| Joint passport; collection of documents; supervision; passport where the entity did not issue; putni list (amended 9/15); notice to the control authorities; seizure and cancellation (amended 103/13); čl. 18 st. 3 (amended 12/14) | 55/09 | **Ingested** (MH-1023). The act on procuring forms was repealed by 101/11 |
| Competence and procedure for procuring the forms | 101/11 (`1G1blaBM2ik=`) | **Ingested** (MH-1023); earlier 55/09 |
| Form, content and protection elements of the passport, diplomatic and official passport | 73/13 (`Q9gztz5k76kjn45hlvWW6uEY=`) with 59/14 (`mE60GDhIxSg=`), 2/17 (`6S718Clo5QU=`) | **Ingested** (MH-1023); earlier 51/09 |
| Taking biometric data; application away from the office for officially recorded reasons; when fingerprints cannot be taken; technical conditions for the mobile station (four instructions; the second is on certificates from the records applied for electronically, not on applications away from the office) | 83/13 (`MIReijigztz5k76kjn45hyF0=`, `oUReveBweac=`, `8Azx1mv3c4s=`, `Ldlg672JjZU=`) | **Ingested** (MH-1023) |
| Collection by proxy or post | 79/13 (`hUdmTEY1BM8=`) | **Ingested** (MH-1023) |
| Application form | 59/14 (`ohz4nh78h776J068WQohz4nh78h77F4=`) | **Ingested** (MH-1023); earlier 58/09 |
| Diplomatic passports | 95/14 (`NQO4b25tmLc=`), 28/18 (`Agztz5k76kjn45h4ISGohz4nh78h77Tgztz5k76kjn45h9k=`), 36/20 (`M7JiebeihRA=`) | in force; **ingested** (MH-1024, below) |
| Official passports | 79/21 (`ohz4nh78h77B4y6YSzgztz5k76kjn45hYQ=`) | in force; earlier 42/16, 16/19; **ingested** (MH-1024, below) |
| Travel documents of refugees and stateless persons | 65/16; application forms 41/16, 64/16 | in force; earlier 80/09; **ingested** (MH-1024, below) |
| Exemption from the fee, Milan | 81/18 | single measure; not ingested |
| Amendments of 2013–2014 to the acts of 55/09 | 103/13 (`D7sG1AbmKG0=`, `JHTExIuUeIo=`), 12/14 (`tSohz4nh78h77BJ5Eq3oI=`) | applied (MH-1023), except the 103/13 amendment of the shorter-time-limit instruction, replaced by 86/14 |
| Three rulebooks on the unique personal number | 39/02 (Croatian PDFs, IDDEEA), amended 2/09 (two acts), 86/13 (`wBtIEfECgztz5k76kjn45hsA=`), 91/13 (`TWFgPF7pngztz5k76kjn45hg=`) | in force; **ingested** (MH-1024, below) |
| Instruction on subsequent entry of data in the registers | 30/16 | in force; earlier 27/00, 57/09; **ingested** (MH-1024, below) |

"In force" means: no repealing act seen in the act lists.

## Travel document bylaws of 45/09 to 59/14 (MH-1023)

`scripts/corpus/state_travel_document_rules.py`; the acts, addresses and notes are in `state_travel_document_rules_acts.py`.

- **45/09 (five acts), 55/09 (eight acts).** The gazette's issue pages list the acts without act pages, and the PDFs of both issues need a subscription. The
  texts are IDDEEA's PDF copies ('Podzakonski akti', files `…45-09_bos.pdf`, `…55-09_bos.pdf`, made in June and September 2009), Bosnian text, read
  by `pdf_text.py` without loss of letters. They are not gazette pages and could not be compared with one.
- **101/11, 73/13, 79/13, 83/13 (four), 59/14**, and the amending acts 55/13 (`rrttPogztz5k76kjn45hxG6w=`), 103/13, 12/14, 59/14, 9/15
  (`cupbQHg2rX0=`), 22/15 (`2qWQJyFHg2M=`), 2/17: act pages, each line found in the free PDF of the issue. The act page of the biometric data instruction has a
  stray line 'm: 24.10.2013. godine' that the PDF does not print.
- The act page `zJ8HiAeahlk=` (9/15) amends the Pravilnik o putnom listu za stranca (80/09), replaced by 65/16: not used here.
- **Not found:** the forms' text (GPI-1, GPI-2, Obrazac broj 1, the joint passport, putni list and application forms are drawings or left out) and the Agency's
  standards and rulebooks the acts of 45/09 and 83/13 refer to.

## Bylaws on the personal number, subsequent entry and special travel documents (MH-1024)

Act pages as in the section above (id in brackets); IDDEEA's files are under
`https://www.iddeea.gov.ba/wp-content/uploads/WEB/ZAKONODAVSTVO/PODZAKONSKI%20AKTI/Jedinstveni%20mati%C4%8Dni%20broj/` (folders 1, 2, 3;
full URLs in each `meta.json`). Every act the issue asked for was found.

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o obrascima, načinu određivanja, izdavanja, poništavanja i zamjene jedinstvenog matičnog broja, evidencijama i načinu upisivanja jedinstvenog matičnog broja u matične knjige | 39/02, 2/09 (IDDEEA's PDF) | **Ingested** (26 articles, 80 norms) |
| Pravilnik o načinu određivanja jedinstvenog matičnog broja stranim državljanima | 39/02, 2/09 (IDDEEA's PDF) | **Ingested** (8 articles, 23 norms) |
| Pravilnik o vršenju nadzora nad provedbom Zakona o jedinstvenom matičnom broju | 39/02 (IDDEEA's PDF) | **Ingested** (7 articles, 12 norms) |
| Uputstvo o načinu podnošenja zahtjeva za izdavanje uvjerenja o činjenicama iz službene evidencije o jedinstvenom matičnom broju elektronskim putem | 86/13 (`wBtIEfECgztz5k76kjn45hsA=`) | **Ingested** (7 articles, 12 norms) |
| Uputstvo o rasporedu i načinu definiranja raspona cifara V grupe jedinstvenog matičnog broja | 91/13 (`TWFgPF7pngztz5k76kjn45hg=`) | **Ingested** (5 articles, 5 norms) |
| Uputstvo o naknadnom upisu činjenice rođenja i činjenice državljanstva u matične knjige lica koja su državljanstvo Bosne i Hercegovine stekla po propisima Republike Bosne i Hercegovine | 30/16 (`0JcAJwxgDbc=`) | **Ingested** (9 articles, 25 norms) |
| Pravilnik o izdavanju diplomatskih pasoša | 95/14, 28/18, 36/20 (`NQO4b25tmLc=`, `Agztz5k76kjn45h4ISGohz4nh78h77Tgztz5k76kjn45h9k=`, `M7JiebeihRA=`) | **Ingested** (11 articles, 47 norms) |
| Pravilnik o izdavanju službenih pasoša i viza | 79/21 (`ohz4nh78h77B4y6YSzgztz5k76kjn45hYQ=`) | **Ingested** (17 articles, 48 norms) |
| Pravilnik o putnoj ispravi za izbjeglice | 65/16 (`06wz2NCzIAU=`) | **Ingested** (17 articles, 75 norms) |
| Pravilnik o putnoj ispravi za lice bez državljanstva | 65/16 (`uKTCF78Gh5o=`) | **Ingested** (17 articles, 74 norms) |
| Pravilnik o putnom listu za stranca | 65/16 (`Mx0TSPJXCa4=`) | **Ingested** (12 articles, 49 norms) |
| Pravilnik o izgledu i sadržaju zahtjeva za izdavanje putne isprave za lica bez državljanstva i putnog lista za strance | 41/16 (`YAUxhvNX9Ug=`) | **Ingested** (9 articles, 22 norms) |
| Pravilnik o izgledu i sadržaju zahtjeva za izdavanje putne isprave za izbjeglice | 64/16 (`gztz5k76kjn45hgztz5k76kjn45hYGi0ceazA=`) | **Ingested** (8 articles, 17 norms) |

- **39/02 and 2/09**: the PDF of the whole issue is not free (the address returns a web page). Only IDDEEA's
  Croatian text was read; a Bosnian edition was not found.
- **Amendments**: act lists 2009–2026 for all thirteen, 2002–2008 too for the acts of 39/02. No later amending or repealing act. Issues that
  could not be checked (no act listed, PDF not conclusive): 2007: 17, 25; 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61,
  63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52,
  58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.
- **Replaced, not ingested**: 80/09 (travel documents of refugees and stateless persons; putni list, amended 9/15), 78/09 (application forms), 42/16 and
  16/19 (official passports), 27/00 and 57/09 (subsequent entry), 10/02, 1/03, 37/04,
  22/05, 90/08 and 41/13 (diplomatic passports and visas).

## Aliens, border, residence laws (MH-878)

| Jurisdiction | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Zakon o strancima | 88/15, 34/21, 63/23 | the Parliamentary Assembly's 'Neslužbeni prečišćeni tekst (novembar 2023.)', `https://www.parlament.ba/law/LawDetails?lawId=1210`; the three acts are act pages of sluzbenilist.ba (URLs in `meta.json`) | **Ingested** (148 articles, 1100 norms: MH-966) |
| state | Zakon o graničnoj kontroli | 7/25 | act page of sluzbenilist.ba, `/page/akt/Xj3WJohz4nh78h77Vs38U=` | **Ingested** (85 articles, 398 norms). It replaced 53/09, 54/10, 47/14, which are not ingested |
| state | Zakon o Graničnoj policiji Bosne i Hercegovine | 50/04, 27/07, 59/09 | the Parliamentary Assembly's 'Neslužbeni prečišćeni tekst (april 2021.)', `https://www.parlament.ba/law/LawDetails?lawId=1181`; the three acts as PDFs of the Prosecutor's Office of BiH (`tuzilastvobih.gov.ba/files/docs/`) | **Ingested** (25 articles and 2 deleted, 116 norms) |
| state | Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine | 32/01, 56/08, 58/15 | IDDEEA's PDFs of 32/01 and 56/08 (`iddeea.gov.ba`, 'Zakoni vezani za rad Agencije'), act page of 58/15. No consolidated text found | **Ingested** (46 articles, 141 norms), amendments applied by hand |

- **Struck-through text.** The Assembly's PDF of the aliens law prints deleted words with a line drawn over them; a plain extraction
  reads them as law. `python3 scripts/corpus/struck_text.py FILE.pdf` lists them for any parlament.ba consolidation. The PDF of the
  Border Police law has none.
- **parlament.ba** sends large files slowly and cuts them off: compare the size with `Content-Length` and repeat (the aliens law is
  936,037 bytes). granpol.gov.ba (Border Police) did not answer from the runner on 2026-12-22.
- **Not ingested**: the Zakon o Službi za poslove sa strancima 54/05, 36/08; bylaws under the aliens law other than the one of MH-1722 below, under the
  border control law (21/26 temporary crossing points, 35/26 standards of crossing points) and on residence (39/02, 2/09, 10/26).

## Citizenship of BiH and the guarantee (MH-1405)

`scripts/corpus/state_citizenship.py`. Act pages of sluzbenilist.ba (`https://www.sluzbenilist.ba/page/akt/<id>`, id in brackets), Bosnian edition;
every line was found in the free PDF of the whole issue.

| Act | Gazette | Status |
|---|---|---|
| Zakon o državljanstvu Bosne i Hercegovine (službeni prečišćeni tekst) | 22/16 (`OqRXmg3Johz4nh78h77M8=`) | **Ingested** (50 articles, 160 norms): the Parliamentary Assembly's official consolidated text of 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13 |
| Zakon o izmjenama i dopunama Zakona o državljanstvu BiH | 87/13 (`Eff8kNOnD6g=`) | Read to match the old and the new article numbers; not ingested, in the consolidated text |
| Pravilnik o izdavanju garancije u postupku sticanja državljanstva BiH | 7/14 (`OWxnIBCX1CU=`) | **Ingested** (7 articles, 27 norms); the form in the annex is not on the act page; added as `Prilog` with 6 norms from the pictures in the PDF of the issue (MH-2175) |
| Pravilnik o preciziranju dokaza o ispunjavanju uvjeta za sticanje državljanstva BiH naturalizacijom i olakšanom naturalizacijom | 7/14 (`KZPVK4yUqBE=`) | Ingested in MH-1415 (below) |
| Pravilnik o vođenju evidencija o sticanju i prestanku državljanstva BiH | 7/14 (`6EqXm2zVpMA=`) | Ingested in MH-1415 (below) |
| Pravilnik o postupku prijema u državljanstvo BiH lica koja se smatraju od naročite koristi za BiH | 67/09 (earlier 38/06) | Ingested in MH-1415 (below); 2009 act lists carry no text |

- **Not usable**: the Parliamentary Assembly's list of consolidated texts (`/law/Read?categoryId=3`, 14 pages) has no citizenship law. The copies of both acts on
  mup.ks.gov.ba and of the law on sps.gov.ba, which search engines list, answer with a web page, not a PDF (2026-12-24).
- **Amendments**: act lists 1997–2026 (`gazette_toc.py --gazette bih --match DRZAVLJANST`, 2026-12-24). After 87/13 they list only the consolidated text 22/16
  for the law, and no act on the guarantee after 7/14. Issues that could not be checked (no act listed, PDF not conclusive): 2000: 25; 2007: 17, 25; 2013: 16;
  2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61,
  63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.

## Evidence for naturalisation, citizenship records and persons of special benefit (MH-1415)

`scripts/corpus/state_citizenship.py` (`--only SLUG` builds one act).

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o preciziranju dokaza o ispunjavanju uvjeta za sticanje državljanstva BiH naturalizacijom i olakšanom naturalizacijom | 7/14 (`KZPVK4yUqBE=`) | **Ingested** (8 articles, 13 norms); every line found in the free PDF of the issue |
| Pravilnik o vođenju evidencija o sticanju i prestanku državljanstva BiH | 7/14 (`6EqXm2zVpMA=`) | **Ingested** (11 articles, 14 norms); every line found in the free PDF of the issue |
| Pravilnik o postupku prijema u državljanstvo BiH lica koja se smatraju od naročite koristi za BiH | 67/09 | **Ingested** (8 articles, 31 norms) from the copy of the Ministry of Internal Affairs of Kanton Sarajevo (`mup.ks.gov.ba/propisi_svi?page=8`, full URL in `meta.json`); not compared with the gazette |
| Uputstvo o vođenju centralne evidencije lica koja su stekla državljanstvo BiH putem naturalizacije | 27/00 | Ingested in MH-1428 (below); 67/09 čl. 6 cites it |
| Pravilnik of the same title on persons of special benefit | 38/06 | Not ingested: repealed by 67/09 čl. 7 |

- **Tried for 67/09**: sluzbenilist.ba (2009 act list: title only; the PDFs of 67/09 and 38/06 answer with a web page); the Wayback Machine for the Ministry of Civil Affairs, the
  Ministry of Justice and the Council of Ministers (offline on 2026-12-24, not read); propisi.ks.gov.ba (404). A Croatian text with the explanatory
  memorandum on advokat.attorney (a law firm) was read only to check the copy; the two agree but for the remark after čl. 4 (`corpus/notes/state.md`).
- **PDF**: the copy prints '…Hercegovinu.(2) Od …' and '…lica:a) u oblasti …' with no line break; `unjoin` restores the breaks and changes no word.
- **Amendments**: act lists 2009–2026 (`gazette_toc.py --gazette bih --match DRZAVLJANST --match "NAROCITE KORIST"`, 2026-12-24) show no act that amends or repeals the three,
  only the Council of Ministers' single decisions on acquiring citizenship. Issues not checked: those the section above lists from 2013 on.
- **mup.ks.gov.ba** (Ministry of Internal Affairs of Kanton Sarajevo): `/propisi_svi?page=N` lists the acts it applies, state and FBiH bylaws on citizenship, registers and documents
  among them. Take the file address from the list (`/sites/default/files/…`): the `/sites/mup.ks.gov.ba/files/…` addresses that search engines give answer 404.

## Central record of naturalised citizens (MH-1428)

`scripts/corpus/state_citizenship.py --only uputstvo-o-vodjenju-centralne-evidencije-lica-koja-su-stekla-drzavljanstvo-bih-putem-naturalizacije`.

| Act | Gazette | Status |
|---|---|---|
| Uputstvo o vođenju centralne evidencije lica koja su stekla državljanstvo BiH putem naturalizacije | 27/00 | **Ingested** (8 articles, 18 norms) from the copy of the Ministry of Internal Affairs of Kanton Sarajevo (full URL in `meta.json`); not compared with the gazette, whose 2000 act list has the title only |

- **PDF**: text layer, items with dashes on their own lines, so `unjoin` is not used (it would break 'evidencija)' and '13/99)'); `unwrap` joins the line
  end 'aprila / 1992. godine'. The articles were compared with the PDF's text, whitespace removed: identical.
- **Amendments**: act lists 2000–2026 (`gazette_toc.py --gazette bih --match DRZAVLJA --match NATURALIZ --match "CENTRALN.*EVIDENC"`, 2026-12-24) show no act that
  amends or repeals it. The instructions on the central record of travel documents (6/01, 21/03) and the decision on fees for data 'iz centralne evidencije podataka
  državljana' (82/05) have other subjects by their titles; their texts were not read. Issues not checked: those the section on citizenship (MH-1405) lists.

## Bylaw on the entry and residence of foreigners (MH-1722)

`scripts/corpus/state_aliens_residence.py`; amendments in `scripts/corpus/amendments/state-pravilnik-o-ulasku-i-boravku-stranaca.json` (65 edits).

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o ulasku i boravku stranaca | 25/16 (`CzpjWXFhAes=`), 83/22 (`gtFZgztz5k76kjn45hjWtguQ=`), 57/24 (`qDfTYFSXSjE=`) | **Ingested** (102 articles, 677 norms) from the act pages `https://www.sluzbenilist.ba/page/akt/<id>` |
| Earlier versions | 81/08, 28/10, 27/13 | Not ingested: replaced by 25/16 |

- **Text**: every line of the three act pages was compared with the free PDF of the whole issue. The page of 57/24 writes some letters with combining marks (the recipe normalises
  to NFC); a broken word, the title of čl. 71b and three division titles of 25/16 were corrected from the PDFs. The forms (Obrazac 1–25) are left out and were not read.
- **Amendments**: act lists 2008–2026 (`gazette_toc.py`, 2026-12-25) show no other act that amends or repeals it. Issues not checked: 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66;
  2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72;
  2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.
- **Other bylaws on foreigners seen in the lists, not ingested** (titles only read): supervision and removal of foreigners (28/16, 57/24); protection of foreign victims of trafficking
  (79/16); duties of carriers (23/18); biometric data of foreigners, central database on foreigners, official records on foreigners (three acts in 46/25; earlier 51/16, 55/16, 19/17).

## Agency for identification documents (MH-1383)

| Jurisdiction | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine | 56/08 | IDDEEA's PDF, linked from `https://www.iddeea.gov.ba/bs/zakonodavsvo/` (not from its page of laws): `wp-content/uploads/WEB/O%20NAMA/Zakon%20o%20agenciji/zakon_o_agenciji_bos.pdf` | **Ingested** (26 articles, 161 norms) |
| state | Its two rulebooks on the registers (čl. 23 st. 1 tač. b and st. 2 tač. b) | 35/09, 55/15 | see MH-1720 below | **Ingested** (MH-1720) |

- **Amendments**: the act lists 2008–2026 (`gazette_toc.py --gazette bih --match "AGENCIJI ZA IDENTIFIKACION"`) show none; the issues that were not
  conclusive are in the act's `meta.json`. One year per process, eight at a time with one `--cache`, reads the lists in a few minutes.

## Rulebooks on the registers of the Agency for identification documents (MH-1720)

`scripts/corpus/state_identification_agency_bylaws.py`. IDDEEA's files are linked from `https://www.iddeea.gov.ba/bs/podzakonski-akti/`, under
`…/WEB/ZAKONODAVSTVO/PODZAKONSKI%20AKTI/Evidencija%20sigurnost%20i%20razmjena%20podataka/` (folders 1 to 4; full URLs in each `meta.json`).

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o načinu pristupa evidencijama i razmjeni podataka | 35/09 (IDDEEA's PDF), 55/15 (`6lNgztz5k76kjn45hcd5SOY0=`) | **Ingested** (18 articles, 91 norms), 55/15 applied |
| Pravilnik o sadržaju i načinu vođenja evidencija | 55/15 (`jvBF745032c=`) | **Ingested** (62 articles, 88 norms). A new act, not an amendment: čl. 61 repealed the one of 35/09 |
| Pravilnik o sadržaju i načinu vođenja evidencija | 35/09 | Not ingested: repealed; title only in the act list |
| Uputstvo o tehničkim i operativnim pravilima pristupa sistemima Agencije | 31/25 (`OSccoiNJpfE=`) | Ingested in MH-1733 (below); it does not amend the rulebook on access, its preamble cites it as '35/09 i 55/15' |
| Odluka o visini naknade za pristup podacima iz evidencija Agencije | 43/10 (IDDEEA's PDF, folder 1) | Ingested in MH-1733 (below); the rulebook on access, čl. 16, relies on it |
| Pravilnik o načinu čuvanja i posebnim mjerama tehničke zaštite ličnih podataka | 67/09 (IDDEEA's PDF, folder 4) | Ingested in MH-1733 (below) |

- **35/09**: the PDF of the issue is not free (the address returns a web page) and the 2009 act list has no act pages; the text rests on IDDEEA's copy alone.
- **55/15**: IDDEEA's PDFs are cuts of the gazette pages whose text layer lacks č, ć, ž, š, đ for `pdf_text.py`; the free PDF of the whole issue has them.
- **Amendments**: the act lists 2008–2026 (`gazette_toc.py --gazette bih`, patterns in `meta.json`, 2026-12-25) show none after 55/15. Issues that could
  not be checked: 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71;
  2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76;
  2025: 19, 27, 55, 61, 80; 2026: 1, 5.

## Access to the Agency's systems, its fee, technical protection of personal data (MH-1733)

`scripts/corpus/state_identification_agency_bylaws.py` (`--only SLUG` builds one act). IDDEEA's files: the folders of the section above (MH-1720), full URLs in each `meta.json`.

| Act | Gazette | Status |
|---|---|---|
| Uputstvo o tehničkim i operativnim pravilima pristupa sistemima Agencije | 31/25 (`OSccoiNJpfE=`) | **Ingested** (8 articles, 45 norms); every line found in the free PDF of the issue |
| Odluka o visini naknade za pristup podacima iz evidencija Agencije | 43/10 (`PW57zSQDe5Q=`) | **Ingested** (6 articles, 14 norms); every line found in the free PDF of the issue (YU font) and in IDDEEA's copy. It repealed 82/05 |
| Pravilnik o načinu čuvanja i posebnim mjerama tehničke zaštite ličnih podataka | 67/09 (IDDEEA's PDF, folder 4) | **Ingested** (21 articles, 66 norms), not compared with the gazette. **Repealed** by the Zakon o zaštiti ličnih podataka 12/25, čl. 119 st. 2 |
| Zakon o zaštiti ličnih podataka | 12/25 (`aCRNh0ohz4nh78h77P7BE=`) | **Ingested** in MH-1424: `state.md`, "Personal data protection law" |
| Uputstvo o načinu razmjene podataka između Agencije i nadležnih organa | 8/13 (`LAr6nYpeBSU=`) | Ingested in MH-2855 (below) |

- **67/09**: the PDF of the issue is not free (the address returns a web page) and the 2009 act list has no act pages.
- **Amendments**: act lists 2005–2026 (`gazette_toc.py --gazette bih`, patterns in `meta.json`, 2026-12-25) show no act that amends or repeals 31/25 or 43/10.
  Issues that could not be checked: 2007: 17, 25, and from 2013 on those listed in the section above.
- **PDF downloads** of whole issues can take minutes when several run at once; `--offline` uses the originals already in `raw/`.

## Dual citizenship treaties (MH-1761)

`scripts/corpus/dual_citizenship_treaties.py` (`--offline` uses `raw/`). The treaties the FBiH rulebook 85/16 čl. 30 names. Full URLs in each `meta.json`.

| Treaty | Međunarodni ugovori | Status |
|---|---|---|
| SR Yugoslavia (now Serbia), signed 29 October 2002 | 4/03 | **Ingested** (14 articles, 36 norms) |
| Sweden, signed 20 December 2004 | 2/06 | **Ingested** (5 articles, 13 norms); in force 1 July 2006 (SÖ 2006:5) |
| Croatia, signed 29 March 2007 | 10/11 | **Ingested** (12 articles, 24 norms) |

- **Source**: the act pages have only the ratification decision; the treaty is in the free PDF of the whole issue (`PdfDownload?…NivoIzdavanja_FK=7`), whose text layer
  is in the old Latin YU font. The act page of 10/11 leaves out the enacting sentence, so that decision is from the PDF.
- **Entry into force** of the treaties with Yugoslavia and Croatia was not found.
- **Amendments**: act lists 2001–2026 (`gazette_toc.py --gazette mu --match DRZAVLJANST`, 2026-12-25) show none; issues not checked are in `meta.json`.
  The European Convention on Nationality (Međunarodni ugovori 2/08) is not in the corpus.

## Data of foreigners and passengers, video surveillance at the border (MH-2854)

`scripts/corpus/state_foreigners_data_bylaws.py` (`--offline` uses `raw/`). Act pages `https://www.sluzbenilist.ba/page/akt/<id>`; the free PDFs of the five issues have a good text layer.

| Act | Gazette | Status |
|---|---|---|
| Odluka o obavezi davanja biometrijskih podataka stranaca (Council of Ministers) | 37/25 (`4UwWrj3wQf0=`), 20. 6. 2025 | **Ingested** (4 articles) |
| Pravilnik o registrovanju biometrijskih podataka stranaca (Ministry of Security) | 46/25 (`cvyJgCppUB8=`), 1. 8. 2025 | **Ingested** (21 articles); its form is a picture, looked at and left out |
| Its predecessors, Pravilnik o registrovanju biometrijskih karakteristika stranaca | 62/14 (`u68JKQQEx9A=`), 55/16 (`CLIGFhBIwy8=`) | Not ingested: 55/16 čl. 19 repealed 62/14, 46/25 čl. 20 repealed 55/16 |
| Pravilnik o pravilima vođenja, korištenja i pristupa podacima o putnicima … (Border Police) | 6/26 (`HsIfM4KHnBM=`), 27. 1. 2026; correction 27/26 (`hpGnY4jLXMg=`), 17. 4. 2026 | **Ingested** (22 articles), correction applied: numbers of the last two chapters |
| Pravilnik o postavljanju i upotrebi tehničke opreme i videonadzora (Border Police) | 17/26 (`HdYxs0D9KBw=`), 3. 3. 2026 | **Ingested** (15 articles) |
| Its predecessor | 5/10 (`PZSRSkCUVCI=`) | Not ingested: repealed by 17/26 čl. 15 st. 2 |
| Pravilnik o Centralnoj bazi podataka o strancima; Pravilnik o sadržaju, načinu vođenja i korištenja službenih evidencija o strancima (Ministry of Security) | 46/25 (`Ok1N7FjcdIU=`, 57 articles, readable; `3YgUl3RJw6U=`) | Ingested in MH-2917 (next section) |

- **Amendments**: act lists 2009–2026 (`gazette_toc.py --gazette bih`, titles with 'BIOMETRI', 'PUTNICIMA', 'VIDEO NADZOR', 'TEHNICKIH POMAGALA', 'TEHNICKE OPREME', 'PODATAKA O
  STRANCIMA', 2026-12-29) show no act that amends or repeals any of the four. Issues not checked: 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73;
  2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89;
  2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.
- **Not found**: the 'Instrukcija o korištenju sistema videonadzora' that 17/26 čl. 12 st. 4 applies (act lists 2009–2026, titles with 'INSTRUKCIJ').

## Central database and official records on foreigners (MH-2917)

Same script as MH-2854 (`--only SLUG` builds one act), same issue PDF of 46/25.

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o Centralnoj bazi podataka o strancima (Ministry of Security) | 46/25 (`Ok1N7FjcdIU=`), 1. 8. 2025 | **Ingested** (57 articles) |
| Its predecessors | 25/09, 78/13 (`MFnHhJlVFFM=`), 19/17 (`iYVrgje5lxs=`) | Not ingested: 19/17 čl. 61 repealed 25/09 and 78/13, 46/25 čl. 56 repealed 19/17 |
| Pravilnik o sadržaju, načinu vođenja i korištenja službenih evidencija o strancima (Ministry of Security) | 46/25 (`3YgUl3RJw6U=`), 1. 8. 2025 | **Ingested** (64 articles) |
| Its predecessors | 73/10 (`0ptK3Zd0uhM=`), 50/13 (`5TKyohz4nh78h77Mx8S4k=`), 51/16 (`lLb0vek7Lxg=`) | Not ingested: 50/13 čl. 44 repealed 73/10, 51/16 čl. 61 repealed 50/13, 46/25 čl. 63 repealed 51/16 |

- **Page and PDF**: every line is in the PDF but one, which differs by a stroke (čl. 17 st. 2 of the second act, `meta.json`). The page breaks four sentences and a citation over two
  lines (joined), and prints some list items '(1)' like paragraphs (kept in their list).
- **Amendments**: act lists 2009–2026 (`gazette_toc.py --gazette bih`, titles with 'STRANCIMA', 'STRANACA', 'CENTRALN… BAZ', 2026-12-29) show none. Issues not checked: those listed
  under MH-2854.
- **Not found**: the minister's instructions that the first act (čl. 6, 38, 48, 53, 55) and the second (čl. 5 st. 3) call for within three months (act lists 2025–2026, titles with 'INSTRUKCIJ').

## Biometric data for identity cards, exchange with the Agency, records of the Court Police (MH-2855)

`scripts/corpus/state_identity_data_bylaws.py` (`--only SLUG` builds one act). Act pages `https://www.sluzbenilist.ba/page/akt/<id>`, id in brackets; every line was found in
the free PDF of the issue.

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o načinu uzimanja biometrijskih podataka u postupku izdavanja ličnih karata | 102/12 (`Tdc5juKce38=`), 96/14 (`vhe8yUgAa8A=`) | **Ingested** (7 articles, Prilog 1), 96/14 applied. In force |
| Uputstvo o načinu razmjene podataka između Agencije i nadležnih organa | 8/13 (`LAr6nYpeBSU=`) | **Ingested** (4 articles). In force |
| Pravilnik o vođenju evidencija i korištenju ličnih podataka … u Sudskoj policiji BiH | 63/11 (`m9gFcGsSPY0=`), 85/12 (`ohz4nh78h77gGIqvrRBiA=`) | **Ingested** (12 articles), 85/12 applied. In force: not among the bylaws that 12/25 čl. 119 st. 2 ended |
| Odluka o početku izdavanja elektronske lične karte | 13/13 (`s3cWemqWvRo=`) | Opened, not ingested: a single measure; made on 6. 2. 2013, issuing from 1. 3. 2013. It fixes the day from which 102/12 and 8/13 apply |
| Uputstvo o sadržaju elektronskog memorijskog elementa lične karte | 46/21 (`rJeCYFYBVok=`) | Opened, not ingested: replaced the instruction of the same title of 8/13, nothing else |
| Uputstvo o izmjenama i dopunama Uputstva o … uvjerenja … o ličnim kartama elektronskim putem | 10/26 (`rlnC4tvq97g=`) | Opened, not ingested: amends that instruction of 8/13 only |
| Zakon o sudskoj policiji BiH (parent law of 63/11) | 3/03, 21/03, 18/13 | Act lists only: not in the corpus |

- **PDFs**: 63/11 is in a Latin YU font. Page 13 of 102/12 is drawn in vertical strips with the letters at their edges drawn twice; `strips()` in the recipe reads it.
- **Pictures**: the drawing of Prilog 1 (102/12) and the forms of the Court Police (63/11, 85/12) are pictures on the act pages. The drawing's words are transcribed; the forms are left out.
- **Amendments**: act lists 2001–2026 (`gazette_toc.py --gazette bih`, patterns in `meta.json`, 2026-12-29) show no later act. Issues that could not be checked: 2007: 17, 25; 2013: 16;
  2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50;
  2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.
- **Speed**: `gazette_toc.py` reads a year in a few minutes from the network and in seconds from a filled `--cache`; pages of past issues can be copied from an earlier run's
  cache, but fetch the list of issues of the current year anew.
