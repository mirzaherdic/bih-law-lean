# Sources: Bosnia and Herzegovina (state): elections

Part of `corpus/sources/state.md`, which names the other parts.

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
