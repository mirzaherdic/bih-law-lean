# Sources: Bosnia and Herzegovina (state): election bodies, polling places, voter lists, observers

Part of `corpus/sources/state.md`, which names the other parts.

## By-laws of the Central Election Commission on election bodies, polling places, voter lists and observers (MH-2865)

`scripts/corpus/state_election_bodies.py` (`--offline` uses `raw/`; `--compare` looks every line up in the free PDFs of the issues). Read on 2026-12-29. Source: the free act pages of sluzbenilist.ba, `https://www.sluzbenilist.ba/page/akt/<id>`, Bosnian text.

| Act | Published | Page id | Status |
|---|---|---|---|
| Pravilnik o postupku imenovanja i razrješenja predsjednika i članova biračkih odbora | clean text 32/26 (7. 5. 2026) | `0tRvi0v69e8=` | **Ingested** (53 articles), with the next row applied |
| – amendments | 41/26; 54/26; 62/26 | `nBFdzFEWwf4=`; `Xzgztz5k76kjn45hPr8BCgYc=`; `vr1eGC8nXPw=` | Applied |
| – original; correction; first amendments, all in the clean text | 6/26; 16/26; 32/26 | `1gztz5k76kjn45hY5OpVrXHI=`; `AdDB6Q10yOE=`; `TYZUlEUiaDU=` | 6/26 compared with the clean text, 16/26 read |
| Uputstvo o utvrđivanju kvalifikacija, broju, imenovanju, obuci i razrješenju članova izborne komisije osnovne izborne jedinice | clean text 32/26 | `5AaMmngztz5k76kjn45hzd2s=` | **Ingested** (19) |
| Odluka o nazivu i broju članova izborne komisije osnovne izborne jedinice | 32/26; 76/26 | `gztz5k76kjn45hxmEWCBp1SE=`; `5OuUqYeGyf0=` | **Ingested** (3). Not in the inventory of MH-2786; it sets the numbers čl. 5 of the instruction above leaves to a decision |
| Uputstvo o vrstama, načinu i rokovima za određivanje biračkih mjesta | 32/26; 56/26 | `h7P3EC28Cco=`; `ohz4nh78h77rohz4nh78h77VJbBmOpI=` | **Ingested** (18) |
| Pravilnik o formi, sadržaju, upotrebi i izradi izvoda iz Centralnog biračkog spiska | 32/26; 56/26 | `MxfuVy2gcQE=`; `ZE7mWhTTXTs=` | **Ingested** (39) |
| Uputstvo o uvjetima i procedurama za akreditiranje izbornih posmatrača | 32/26; 41/26; 54/26; 60/26 | `noSGAx7a74g=`; `BuhxxYfZAzM=`; `Qlg0JEj2vJA=`; `Ss6BalhOcx4=` | **Ingested** (26) |
| Poslovnik Centralne izborne komisije BiH | clean text 32/23 (9. 5. 2023) | `eOnyVu5CjkU=` | **Ingested** (32) |
| Pravilnik o vođenju i upotrebi Centralnog biračkog spiska | 32/16 | `p8Yohz4nh78h77MGYBl6g=` | **Not ingested: ended in 2018.** Čl. 33 of the rulebook on extracts 29/18 (`cFWFiDKohz4nh78h77jW0=`): "Stupanjem na snagu ovog pravilnika prestaje primjena Pravilnika o vođenju Centralnog biračkog spiska". That line runs through 31/24 and 35/25 to the rulebook of 32/26 |

- **Print against page**: the page is the base; where the two depart the Bosnian edition in the PDF was followed (`meta.json` of each act names the places), except Tabela 1 in čl. 13 of the polling-board rulebook, which the Bosnian PDF text prints with the rows of Tabela 2. The page's table is that of the Croatian and Serbian editions and of 6/26.
- **In force before publication**: the acts of 2026 say they are in force on the day they were made ("danom donošenja"), one to nine days before the gazette published them. The clean texts have no such clause.
- **Gap in an amendment**: 54/26 čl. 4 deletes words in čl. 30 st. 2 tač. a of the polling-board rulebook that stand there with other words between them; how this was applied is in its `meta.json`.
- **Not ingested**: the forms and samples the acts call their parts (pictures), and acts for one election only (calendars, fees, decisions on single bodies).
- **Later changes**: act lists of Službeni glasnik BiH 2011 to 2026 (`gazette_toc.py --gazette bih`, acts of the IZBORNA KOMISIJA, to 89/26). Nothing beyond the acts above.
  Lists that could not be read: 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72;
  2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5. For the acts of 32/26 only later issues matter, and none of those is unread; for the Poslovnik they are the ones from 33/23 on.
