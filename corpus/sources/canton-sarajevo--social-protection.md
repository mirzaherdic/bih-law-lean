# Sources: Kanton Sarajevo: veterans, the unemployed, and the bylaws under the social protection law (that law itself is in the main file).

Part of `corpus/sources/canton-sarajevo.md`, which names the other parts.

## Kanton Sarajevo: veterans' law and bylaws under the social protection law (MH-3054)

Recipe: `scripts/corpus/ks_veterans.py`; edit lists `scripts/corpus/amendments/canton-sarajevo-zakon-o-dopunskim-pravima-….json` and `…-uredba-o-realizaciji-….json`. Read on 2026-12-29. Addresses and SHA-256: each act's `meta.json`.

| Act | Gazette (Službene novine KS) | Status |
|---|---|---|
| Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine | 31/22 (4. 8. 2022), 8/24 (29. 2. 2024), 13/25 (3. 4. 2025) | **Ingested**, both amending laws applied (44 edits); 83 articles. Ended the consolidated law 18/21 |
| Uredba o realizaciji dnevne/radno-okupacione radionice i pružanja podrške osobama sa invaliditetom | 39/24 (3. 10. 2024), 41/25 (16. 10. 2025) | **Ingested**, 41/25 applied (4 edits); 5 articles. 41/25, which the inventory named, only amends 39/24. Its basis is the Government law and the law on the institution Mjedenica, not the social protection law |
| Instrukcija o iznosima novčanih davanja po Zakonu o socijalnoj zaštiti … | 20/26 (21. 5. 2026) | **Ingested**, as published; 6 articles: rules beside the yearly amounts. Ended 14/25, 18/25, 35/25, 6/26, which were not ingested |

- **Where**: the Ministry for Veterans (`https://mbp.ks.gov.ba/propisi`), the Ministry of Education (`https://mo.ks.gov.ba/propisi-ministarstva`), the labour and social policy ministry (`https://mrsri.ks.gov.ba/propisi`), all gazette pages.
- **31/22 is a scan with an OCR layer** (JBIG2 with refinement, which `scripts/corpus/jbig2.py` does not read; rendered with pdf.js). The layer was compared with the reprint in the Government's proposal of the 2024 law (`https://skupstina.ks.gov.ba/sites/default/files/2024-08/zakon_borci_skraceni_postupak.pdf`, an independent OCR; 75 differences, all of them recognition errors, headers or capitals) and every page was read on renderings.
- 8/24, 39/24 and 41/25: fonts give č, Č, ž, Ž, đ as ĉ, Ĉ, ţ, Ţ, Ċ.
- **Later amendments**: act lists of every issue 2022 to the end of 2026 (`gazette_toc.py --gazette ks`; 'BRANIL', 'BORAC', 'BORACA', 'BRANITELJ', 'RADIONIC', 'INVALIDITET', 'IZNOSIMA NOVČANIH DAVANJA', 'ISPRAVK'): none.
- Linter: one entry, a false one (the residence day of čl. 40 read as a deadline), recorded in `scripts/lint/text.py` `PERIOD_ENDS`.

**Instructions on documents.** None in force was found in the ministry's list or in the act lists. Instrukcija 12/22 (what a report on a placement must contain, social protection law čl. 58 st. 5; `…/mrsri.ks.gov.ba/files/`, text drawn as images) and 27/26 (supervision fee for 2026) were seen and left to the follow-up.

**Found and left to follow-up issues** (MH-3297, MH-3298, MH-3299, in this order)

- *Under the veterans' law*: see the section on MH-3297 below.
- *Under the social protection law* (`https://mrsri.ks.gov.ba/propisi?page=2`, `5`, `6`, `7`): decrees on funeral costs (31/17, 1/22, 21/23, 28/23, 13/24, 16/26), heating (4/05 to 50/20; amounts 44/26), hot meals (10/17, 22/19, 19/22, 5/26), pocket money (29/14, 31/21), rent (9/20); rulebooks on supervision (31/24), founding institutions (24/10, 46/15, 9/16, 9/22), their directors (49/18, 22/19), relatives' contributions (22/13, 34/14, 8/15), personal documents (4/17), classification of children (26/08, 5/12, 4/15, 4/18, 36/22), medical assessment (1/03, 26/03); instructions 12/22, 34/05, 27/26. Also the law on pay in social protection institutions (17/15, 18/22).
- *The unemployed*: the canton has a **law on employment mediation and the social security of the unemployed** (4/04, 29/09, 18/13, 23/24; files on `szks.ba/zakoni/`), which the inventory of MH-2790 missed.

## Kanton Sarajevo: bylaws under the veterans' law (MH-3297)

Recipe: `scripts/corpus/ks_veterans_bylaws.py`, with each act's issues, files, SHA-256 and notes in `ks_veterans_bylaws.json`; edit lists `scripts/corpus/amendments/canton-sarajevo-<act>.json`. Read on 2027-01-02. All from the gazette pages on the Ministry for Veterans' list (`https://mbp.ks.gov.ba/propisi?page=0` to `2`).

| Act | Gazette (Službene novine KS) | Ingested |
|---|---|---|
| Uredba o načinu i uvjetima ostvarivanja prava na dodjelu stipendija borcima - braniteljima Bosne i Hercegovine i njihovoj djeci | 41/22 (13. 10. 2022), 37/24, 38/25, 27/26 | 14 edits, 20 articles |
| Uredba o načinu i uvjetima rješavanja stambenih potreba branilaca Bosne i Hercegovine | 43/22 (27. 10. 2022), 13/26 | 10 edits, 31 articles |
| Uredba o dodjeli sredstava za održivi povratak | 26/23 (15. 6. 2023), 3/25 | 2 edits, 16 articles |
| Pravilnik za utvrđivanje prava na dodjelu jednokratne novčane pomoći | 11/26 (19. 3. 2026), 13/26 (correction) | 1 edit, 33 articles |
| Pravilnik za utvrđivanje prava na banjsko i klimatsko liječenje (medicinska rehabilitacija) | 11/26 (19. 3. 2026) | As published, 20 articles |
| Pravilnik za dodjelu stana u vlasništvo | 38/22 (22. 9. 2022) | As published, 34 articles |
| Pravilnik za dodjelu stana pod zakup | 47/22 (24. 11. 2022) | As published, 15 articles |
| Pravilnik za utvrđivanje prava na ukopno mjesto u "Aleji veterana" u groblju Vlakovo | 48/22 (1. 12. 2022) | As published, 30 articles |
| Pravilnik o načinu ostvarivanja prava po osnovu preostale radne sposobnosti | 13/23 (23. 3. 2023) | As published, 18 articles |
| Instrukcija o načinu izvršenja upravnih i stručnih poslova u postupku odlučivanja o pravu na novčanu egzistencijalnu naknadu demobiliziranih branilaca | 33/22 (18. 8. 2022), 12/24 | 17 edits, 13 articles |
| Instrukcija o načinu izvršenja upravnih poslova u postupku odlučivanja o pravu na mjesečna novčana primanja za personalnu asistenciju ratnih vojnih invalida paraplegičara i ratnih vojnih invalida kojima je priznato pravo na dodatak za njegu i pomoć od drugog lica | 33/22 (18. 8. 2022), 12/24 | 3 edits, 12 articles |
| Instrukcija o načinu izvršenja upravnih i stručnih poslova u postupku odlučivanja o pravu na naknadu troškova dženaze-sahrane | 39/22 (29. 9. 2022), 12/24, 15/25 | 7 edits, 12 articles |

- **Later amendments**: act lists of every issue 2020 to 17. 12. 2026 (`gazette_toc.py --gazette ks`; 'BRANIL', 'BORAC', 'BORACA', 'BRANITELJ', 'STIPENDIJ', 'ODRŽIVI POVRATAK', 'ALEJ', 'STANA (U|POD)', 'BANJSK', 'PREOSTALE RADNE', 'JEDNOKRATNE NOVČANE', 'DŽENAZ', 'PERSONALNU ASIST', 'EGZISTENCIJALN', 'ISPRAVK'), 3/21 unread (no act listed): none but those applied. They agree with the Ministry's list of its acts of 23. 11. 2026. A correction is printed under 'Ispravke' and does not name its act in the list: 13/26 corrects the one-off aid rulebook.
- 18/24, 23/24 and 48/25 amend the decree 'o načinu ostvarivanja pomoći za održivi povratak', a different act from 26/23.
- **Left out**: the application forms of the subsistence allowance instruction.

**Left to the follow-up (MH-3608)**, files on the same list, with what stands in the way:

- building land 51/22: a scanned image, three pages;
- employment: decree 37/20 (text layer lacks letters) with 27/21 (clean); instruction 38/20 (poor OCR) with 28/21 (clean);
- rent for land: instruction 45/22 (garbled glyphs; try `render_outlines.py --text`) with 49/24 (clean);
- free transport: instruction 50/22 (OCR, readable with errors);
- the Government's decisions on amounts of 12/26 (OCR copies), as far as they contain rules;
- older items of the list, whose force is unchecked: decrees 31/06, 20/09, 20/11, 16/14 on jobs, instructions 4/04, 16/07, the instruction on non-governmental organisations 12/23, 3/24, 9/24, and three unidentified scans.

## Kanton Sarajevo: law on employment mediation and the unemployed (MH-3299)

Recipe: `scripts/corpus/ks_unemployed.py`; edit list `scripts/corpus/amendments/canton-sarajevo-zakon-o-posredovanju-u-zaposljavanju-….json`. Read on 2027-01-02. Addresses, SHA-256 and
what was done to the text: the act's `meta.json`.

- **Ingested**: Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba u Kantonu Sarajevo, 4/04 (5. 2. 2004) with 29/09, 18/13 and 23/24 applied (30 edits); 47 articles, three of them deleted.
- **Where**: the labour ministry's list, first page (`https://mrsri.ks.gov.ba/propisi`). The employment service (`https://szks.ba/zakoni/`) has the same files of 4/04, 29/09 and 18/13, byte for byte, and another cut of the gazette
  page of 23/24 with the same text. 4/04 and 29/09 are retyped copies; their gazette pages were not found free.
- **Later amendments**: none in the act lists 2001 to the end of 2026 (`gazette_toc.py --gazette ks`; patterns and unchecked issues in `meta.json`). The Government changed a working group for a draft new law on 24. 4. 2025 (16/25).
- **FBiH law 41/01**: the same list links its amending laws 22/05 and 9/08 (`…/mrsri.ks.gov.ba/files/z22-05.pdf`, `Z09-08.pdf`), which `corpus/SOURCES.md` records as not found on a free official site (MH-280). Not read here.

**Bylaws, left to MH-3771** (none ingested: the files are scans, most with a poor or no text layer)

| Act | Gazette (Službene novine KS) or date | Copy |
|---|---|---|
| Pravilnik o načinu ostvarivanja prava na novčanu naknadu i drugih prava za vrijeme privremene nezaposlenosti | consolidated text 19/21 (10. 5. 2021); earlier amendments 2/21, 8/21 | `szks.ba/pravilnici/`: scan without a text layer |
| Pravilnik o uslovima, načinu i obimu vraćanja primanja koja je nezaposlena osoba ostvarila a na koja nije imala pravo | 20. 3. 2009, not in the act lists | `szks.ba/pravilnici/`: scan, usable OCR |
| Pravilnik o realizaciji podsticajnih mjera zapošljavanja u Kantonu Sarajevo | October 2018 as the OCR reads, not in the act lists | `szks.ba/pravilnici/`: scan, poor OCR |
| Pravilnik o proceduri izbora i imenovanja direktora JU "Služba za zapošljavanje Kantona Sarajevo" (čl. 40a) | 25/13, 47/18, 29/20 | not found on the ministry's or the service's list |
| Uredba o cijeni mjesečne karte za prijevoz nezaposlenih osoba u javnom linijskom prijevozu putnika | 32/20, 35/22, 32/25 (earlier decree: 43/15) | not searched beyond these two lists |
| Odluka o osnivanju JU "Služba za zapošljavanje Kantona Sarajevo" | consolidated text 11/12; 29/12, 5/13 | `szks.ba/osnivacki-akti/`: scan, unusable OCR |
| Statut of the service | 2008, changed 2012 and 2016 | both lists: scan, unusable OCR |
| Program mjera za podsticaj zapošljavanja … (čl. 4, yearly) | 2026: 7. 5. 2026, changed 24. 12. 2026 | `szks.ba/programi-mjera-aktivnih-politika-zaposljavanja/`: scans, poor OCR |

No decision of the Assembly under čl. 32 or 33 (benefit for persons with disabilities and decorated veterans; health insurance) was seen in the act lists searched.
