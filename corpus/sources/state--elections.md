# Sources: Bosnia and Herzegovina (state): elections and the financing of political parties

Part of `corpus/sources/state.md`, which names the other parts.

## Financing of political parties and its by-laws (MH-2867)

`scripts/corpus/state_party_financing.py` (`--offline` uses `raw/`). Full URLs in each `meta.json`.

| Act | Službeni glasnik BiH | Text |
|---|---|---|
| Zakon o finansiranju političkih stranaka | 95/12, 41/16 | act pages on sluzbenilist.ba; 41/16 applied by hand |
| Pravilnik o finansijskim izvještajima političkih stranaka | 19/26 | act page |
| Pravilnik on the financial reports of independent candidates | 32/26 | act page |
| Uputstvo on the special campaign account | 31/24, 32/26 | act page of the Commission's 'Prečišćeni tekst' 32/26 |
| Uputstvo o donošenju programa utroška sredstava političke stranke | 32/26 | act page |
| Pravilnik on the review, control and audit of parties' reports | 103/08, 5/22, 39/25 | 103/08 from izbori.ba (the gazette lists its title only), 5/22 and 39/25 act pages, applied by hand |

- **The Commission's list of by-laws**: `https://www.izbori.ba/Default.aspx?CategoryID=59&Lang=3&Mod=4` links PDFs of the by-laws since 2006, also replaced ones. The copies of 2022 and
  2026 that were opened are office scans without a text layer (`g4.py --place` renders them); that of 103/08 has one. The scan of 19/26 supplies the line 'Član 14.', which the act page leaves out.
- **Unofficial consolidated text** of the audit rulebook (103/08 with 5/22, `…/p_o_a_p_p_k_i_r_fips_03_02_2_68_22-bos.pdf`): 'za internu upotrebu'; used only to check how 5/22 is read.
- **The act pages are not always complete**: every text but 103/08 was compared word for word with the free PDFs of the issues (95/12, 41/16, 5/22, 39/25, 19/26, 32/26; the PDF of 103/08 needs a login).
  Corrected from them: five lines missing in čl. 13 of the candidates' rulebook, two forms one row too high in čl. 5 and 9 of 19/26. The issues print three language editions; compare the right one.
- **Tables**: 19/26 prints its lists of forms as Word tables; the plain HTML reader splits their cells into lines, so the script joins each row.
- **Not ingested**: the forms themselves (images); the replaced by-laws 61/06, 96/13, 10/18, 89/16, 5/22, 27/22, 31/24; the rulebook on the auditors' identity card (31/24), an internal act.
  No act of the Joint Committee for Administrative Affairs under čl. 7 st. 6 of the law is named in the lists.
- **Amendments**: act lists 2008–2026 (`gazette_toc.py --gazette bih`, 2026-12-29); issues not checked are in each `meta.json`.

## By-laws of the Central Election Commission on candidacy, mandates, indirect elections and media (MH-2866)

`scripts/corpus/state_election_mandates.py` (`--offline` uses `raw/`; `--compare` looks every line up in the free PDFs of the issues). Read on 2026-12-29. Source: the free act pages of sluzbenilist.ba, `https://www.sluzbenilist.ba/page/akt/<id>`, Bosnian text.

| Act | Published | Page id | Status |
|---|---|---|---|
| Pravilnik o prijavi i uvjetima za ovjeru političkog subjekta (2026) | 32/26 (7. 5. 2026) | `9PD8QuLfluE=` | **Ingested** (15 articles) |
| Uputstvo o postupku dostavljanja … prijave političkog subjekta elektronskim putem | 31/24 (8. 5. 2024) | `dAaEozGICgU=` | **Ingested** (20). Not in the inventory of MH-2786; the 2026 rulebook applies it by name |
| Uputstvo o postupku provođenja posrednih izbora | clean text 78/26 (3. 11. 2026) | `QMohz4nh78h771UCjfGaM=` | **Ingested** (108) |
| – original; amendments | 32/26; 78/26 | `fNPQeDF9l04=`; `1Xgztz5k76kjn45hAuwkxrQE=` | Compared with the clean text: nothing but the amendments differs |
| Uputstvo o dodjeli i prestanku mandata | 32/26 | `pMqIl0O5xGc=` | **Ingested** (21) |
| Uputstvo o stavljanju mandata u mirovanje i aktiviranju mandata u mirovanju | clean text 81/26 (10. 11. 2026) | `WoXoUCZK1m0=` | **Ingested** (10), with the two acts of the next row applied |
| – second amendments; correction of the clean text's numbering | 83/26 (17. 11. 2026); 84/26 (20. 11. 2026) | `ullDBxxUxTw=`; `zWrkJHngztz5k76kjn45hLkQ=` | Applied. The inventory knew only 32/26 and 78/26 |
| – original; first amendments | 32/26; 78/26 | `CUhSTsFxtOg=`; `Yohz4nh78h77zUWmzu10Y=` | Compared with the clean text; the differences are in `meta.json` |
| Uputstvo o izgledu i načinu ispunjavanja obrasca Izjave o imovinskom stanju | 32/26 | `9JyVDAtcUug=` | **Ingested** (10) |
| Uputstvo o postupku žrijebanja političkih subjekata | 32/26 | `UYRohz4nh78h77hAiaogztz5k76kjn45hc=` | **Ingested** (12) |
| Pravilnik o medijskom predstavljanju i javnom oglašavanju | 32/26 | `kmBOW9Fs04o=` | **Ingested** (21) |

- **The act pages are not always complete.** The page of the asset declaration leaves out 32 lines of čl. 7 (st. 2 tač. b to st. 4 tač. b) without a sign; they come from the PDF of 32/26
  (`scripts/corpus/state_election_asset_declaration.txt`). The page of the candidacy rulebook cuts the title of čl. 2, and two pages print 'FBiH' where the PDF has 'Federacije BiH'. A comparison that only looks page lines up in the PDF does not show
  missing text: item letters and paragraph numbers have to be read for gaps too.
- **Checked**: after these repairs every line of the eight texts is in the PDFs of issues 31/24, 32/26, 78/26 and 81/26, except the number 'Član 10.' that 84/26 gives.
- **Tied votes (BIH-0533, BIH-2298)**: the mandates instruction orders a lot for equal quotients and for the seats kept for constituent peoples and Others (čl. 3). Its title does not name čl. 8.1 or 12.3 of the election law, and none of the
  eight acts has a rule for equal votes in a majority election.
- **Later changes**: act lists of Službeni glasnik BiH 2026 to 89/26 (`gazette_toc.py`; 1/26 and 5/26 list no act), for 31/24 also 2024 and 2025. Nothing beyond the acts above.
- **Not ingested**: the forms these acts name (OB-1, PPU-1, PPU-2, MM-1, MM-2, the forms of čl. 103a of the indirect-election instruction, the candidacy forms, the asset declaration).

## By-laws of the Central Election Commission on voting, counting and complaints, 2026 (MH-2864)

`scripts/corpus/state_election_bylaws.py` (`--offline` uses `raw/`; `--compare` looks every line up in the free PDFs of the issues). Read on 2026-12-29. Source: the free act pages of sluzbenilist.ba, `https://www.sluzbenilist.ba/page/akt/<id>`, Bosnian text.

| Act | Published | Page id | Status |
|---|---|---|---|
| Pravilnik o provođenju Općih izbora 2026 | clean text 60/26 (19. 8. 2026) | `3Mi8PG6rGZs=` | **Ingested** (144 articles) |
| – original; amendments; correction of čl. 120 st. 2 | 32/26; 60/26; 66/26 | `RkLnSCH8wPk=`; `6egztz5k76kjn45hfmyK0xKM=`; `Gi4Mxtxy0ZQ=` | The first two compared with the clean text; 66/26 applied |
| Uputstvo o procedurama za rješavanje po prigovorima i žalbama | 32/26 (7. 5. 2026) | `vS81FD90djA=` | **Ingested** (19) |
| Odluka o izgledu … glasačkog listića | 56/26 (7. 8. 2026) | `coDGs9dYxXw=` | **Ingested** (9) |
| – correction of the language on two candidate lists (K05, K15) | 70/26 | `CFNYG74b7h4=` | Changes no article |
| Pravilnik o organizaciji rada … u Glavnom centru za brojanje | 74/26 (6. 10. 2026) | `1Vgztz5k76kjn45hEnB6L07g=` | **Ingested** (38). Not in the inventory of MH-2786; in force 7. 10. 2026, after polling day |
| Decision that the technical conditions are met (which part of the rulebook applies) | 74/26 | `fr3zQqBaPWA=` | Read, not ingested: a single finding of fact |
| Decision on the election results | 78/26 | `iohz4nh78h77nm7gztz5k76kjn45hVjjh8=` | Read for ties, not ingested |

- **Tied votes (BIH-0533, BIH-2298): none of the four acts settles a tie.** The conduct rulebook only defines the majority system (čl. 2 tač. 32: most votes win); its articles on results, recounts and
  confirmation (čl. 60 to 64, 125 to 127), the complaints instruction, the ballot decision and the counting rulebook have no rule for equal votes. The results decision 78/26 has none either.
  The one rule on lots seen is in the Uputstvo o dodjeli i prestanku mandata, 32/26 (`pMqIl0O5xGc=`), for equal quotients (and the seats kept for constituent peoples and Others); MH-2866 ingested it (section above).
- **Checked**: no line of the four pages is missing from the PDFs of issues 32, 56, 60 and 74, and no line of the acts in the PDFs from the pages, with one exception: the page of 60/26 leaves out the line 'Član 119.' (put back). Look-alike characters (Cyrillic letters, U+037E for a semicolon) are normalised.
- **Later changes**: act lists of Službeni glasnik BiH 2026 to 89/26 (`gazette_toc.py`); the pages of 1/26 and 5/26 list no act. Nothing beyond the acts above.
- **Not ingested**: the forms (conduct čl. 140, complaints čl. 17, counting čl. 37), the counting centre's organisation chart and the ballot samples; they are forms and pictures.
- **Seen for MH-2865**: the correction in 16/26 of the polling-board rulebook (`AdDB6Q10yOE=`).
