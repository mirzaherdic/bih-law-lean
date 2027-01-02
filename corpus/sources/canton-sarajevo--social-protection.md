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

**Instructions on documents.** None in force was found in the ministry's list or in the act lists. Instrukcija 12/22 (what a report on a placement must contain, social protection law čl. 58 st. 5; `…/mrsri.ks.gov.ba/files/`, text drawn as images) and 27/26 (supervision fee for 2026) were ingested by MH-3298.

**Found and left to follow-up issues** (MH-3297, MH-3298, MH-3299, in this order)

- *Under the veterans' law*: see the section on MH-3297 below.
- *Under the social protection law*, and the law on pay in its institutions: see the section on MH-3298 below.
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

## Kanton Sarajevo: bylaws under the social protection law, and pay in its institutions (MH-3298)

Recipe: `scripts/corpus/ks_social_protection_bylaws.py`, with each act's issues, files, SHA-256 and notes in `ks_social_protection_bylaws.json`; the text of every issue in `scripts/corpus/transcribed/ks-social-protection/<act>-<issue>.txt`; edit lists `scripts/corpus/amendments/canton-sarajevo-<act>.json`. Read on 2027-01-02. All from the gazette pages on the ministry's list (`https://mrsri.ks.gov.ba/propisi`, `?page=0` onwards).

| Act | Gazette (Službene novine KS) | Ingested |
|---|---|---|
| Zakon o plaćama i naknadama u javnim ustanovama iz oblasti socijalne zaštite u Kantonu Sarajevo | 17/15 (7. 5. 2015), 18/22 | 8 edits, 32 articles |
| Uredba o plaćanju troškova dženaze/sahrane/ukopa za socijalne kategorije | 31/17 (10. 8. 2017), 1/22, 21/23, 28/23, 13/24, 16/26 | 11 edits, 15 articles |
| Uredba o subvencioniranju troškova grijanja | 4/05 (10. 2. 2005), 7/08, 37/13, 51/14, 8/18, 9/19, 50/20 | 25 edits, 18 articles |
| Uredba o priznavanju prava na topli obrok u javnim kuhinjama Kantona Sarajevo | 10/17 (9. 3. 2017), 22/19, 19/22, 5/26 | 9 edits, 21 articles |
| Uredba o dodjeli novčanog iznosa namijenjenog za lične potrebe lica koja su smještena u ustanove socijalne zaštite | 29/14 (24. 7. 2014), 31/21 | 1 edits, 7 articles |
| Uredba o sufinansiranju troškova podstanarstva | 9/20 (12. 3. 2020) | As published, 11 articles |
| Pravilnik o provođenju supervizije u ustanovama socijalne zaštite u Kantonu Sarajevo | 31/24 (8. 8. 2024) | As published, 17 articles |
| Pravilnik o općim i posebnim uslovima za osnivanje ustanova socijalne zaštite | 24/10 (16. 9. 2010), 46/15, 9/16, 9/22 | 5 edits, 24 articles |
| Pravilnik o vrsti stručne spreme i proceduri izbora i imenovanja direktora javnih ustanova iz oblasti socijalne zaštite | 49/18 (29. 11. 2018), 22/19 | 1 edits, 21 articles |
| Pravilnik o učešću u troškovima smještaja korisnika smještenih u ustanove socijalne zaštite i srodnika obaveznih na izdržavanje | 22/13 (6. 6. 2013), 34/14, 8/15 | 3 edits, 16 articles |
| Pravilnik o plaćanju troškova izdavanja ličnih dokumenata | 4/17 (26. 1. 2017) | As published, 5 articles |
| Pravilnik o utvrđivanju preostale sposobnosti i razvrstavanju djece i omladine ometene u psiho-fizičkom razvoju | 26/08 (24. 7. 2008), 5/12, 4/15, 4/18, 36/22 | 6 edits, 42 articles |
| Pravilnik o postupku i načinu rada organa medicinskog vještačenja u vezi sa ostvarivanjem prava iz oblasti socijalne zaštite i zaštite civilnih žrtava rata | 1/03 (21. 1. 2003), 25/03 | 1 edits, 21 articles |
| Instrukcija o načinu dostavljanja i sadržaju Izvještaja o smještaju korisnika u ustanove socijalne zaštite i institucije koje nisu ustanove socijalne zaštite | 12/22 (24. 3. 2022) | As published, 5 articles |
| Uputstvo o vođenju evidencije o korisnicima i pruženim uslugama u javnim ustanovama | 34/05 (29. 11. 2005) | As published, 23 articles |
| Instrukcija o visini naknade za obavljanje supervizije za 2026. godinu | 27/26 (9. 7. 2026) | As published, 3 articles |

- **The ministry's list is unstable**: its pages repeat rows and drop others from one request to the next. Repeated requests in several sort orders gave 311 rows together; one pass misses some.
- **Dates and numbers on the list can be wrong**: what it calls 26/03 (medical assessment) is 25/03 of 13. 11. 2003.
- **Text layers**: where a file has a whole one, the recipe compares the transcription with it letter by letter. These issues have none, or only part, and were typed from the page image with one reading: pay 18/22; funeral 1/22, 21/23; heating 4/05, 7/08, 51/14, 9/19, 50/20; hot meals 22/19, 19/22; pocket money 31/21; rent 9/20; founding 24/10, 9/22; directors 49/18, 22/19; relatives' contributions 34/14; personal documents 4/17; classification 5/12, 4/15, 36/22; report 12/22; records 34/05. In 9/20 and 50/20 part of each page is text and part outlines: neither alone is complete.
- **Left out**: the forms of the rulebooks on directors (1), classification (1 to 4) and medical assessment (1), and of the instructions on the report (1 to 4) and on records (3).
- **Later amendments**: act lists of every issue 2003 to 17. 12. 2026 (`gazette_toc.py --gazette ks`; 'SOCIJALN', 'DŽENAZ', 'SAHRAN', 'GRIJANJ', 'TOPLI OBROK', 'TOPLOG OBROKA', 'JAVN.. KUHINJ', 'LIČNE POTREBE', 'PODSTANAR', 'SUPERVIZ', 'LIČNIH DOKUMENATA', 'RAZVRSTAVANJ', 'VJEŠTAČENJ', 'IZVJEŠTAJA O SMJEŠTAJU', 'PRUŽENIM USLUGAMA', 'SRODNIKA', 'ISPRAVK'): none but those applied. They agree with the ministry's list.
- **Issues without an act list**: 9/03, 21/03, 12/05, 15/06, 9/07, 18/08, 14/09, 15/09, 17/09, 31/10, 14/13, part of 26/14 to 53/14, 5/15, 27/15, 36/15 to 43/15, 45/15, 46/15, 49/15, 28/16, 29/16, 20/17, 28/17, 40/17, 28/18, 43/18, 8/19, 3/21. An entry that says only 'Ispravka' does not name its act (21/05, 40/08, 29/10, 30/11, 24/13, 36/13, 54/18).

**Seen on the list and not ingested** (MH-3784 takes those with rules):

- *public kitchens*: criteria for financing them 46/19, 10/20, 20/23, 27/26 (the hot meals decree, čl. 13, relies on them); food norm 21/17, 50/19, 31/22; meal card 37/17; financing 18/07;
- *heating*: instructions on the decree 15/05 and on proof of solid fuel 40/13; the yearly amounts (8/15 to 13/26, 44/26) are orders without rules;
- *applying the law*: instructions 13/03 and 26/04; supplement for utilities 23/02, 52/18, 40/19;
- *institutions*: decision on supervisory boards 22/21, decision on standards for boards; institutions for professional rehabilitation 11/11, 9/22 and their supervision 11/11; young people leaving care and housing 28/22; the founding decisions of single institutions (not general rules).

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
