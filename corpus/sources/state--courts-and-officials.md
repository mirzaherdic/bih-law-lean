# Sources: Bosnia and Herzegovina (state): courts, the High Judicial and Prosecutorial Council, administrative procedure and disputes, misdemeanours, civil service, conflict of interest

Part of `corpus/sources/state.md`, which names the other parts; moved here word for word.

## Administrative procedure bylaws (MH-58)

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| state ZUP čl. 285 st. 3 (and čl. 286) | Uputstvo o načinu iskazivanja podataka u godišnjim izvještajima u organima uprave BiH o rješavanju upravnih stvari u upravnom postupku (Minister of Justice) | Službeni glasnik BiH 96/13 (replaced 34/05), amended 71/18 | **Ingested** from the free act pages of sluzbenilist.ba; its forms 1–5 are not on the act pages (čl. 2 st. 7: on the Ministry's site, mpr.gov.ba, unreachable) |
| state ZUP čl. 286 | Uputstvo o obrascima u upravnom postupku (Ministry of Justice, "within 60 days" of the 2002 law) | None in the act lists 2002–2026 (searched 'OBRAZAC', 'OBRASC', 'UPRAVN… POSTUP'; 2007 issues 17 and 25 unchecked); the only Ministry of Justice acts on administrative procedure are the reporting instructions 34/05 and 96/13 (both cite čl. 286 with čl. 285) | Not adopted as a separate act, as far as the act lists show |
| state ZUP čl. 88 st. 8 | Decision of the Council of Ministers on the form and manner of electronic delivery | None in the act lists 2009–2026 (searched 'ELEKTRONSK', 'DOSTAV') | Not adopted, as far as the act lists show |

## High Judicial and Prosecutorial Council law (MH-1431)

| Act | Text taken | Checked against |
|---|---|---|
| Zakon o Visokom sudskom i tužilačkom vijeću BiH, 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24 | parlament.ba, unofficial consolidated text of January 2025 (`lawId=1224`, `DownloadDocument` URL in `meta.json`) | 25/04, 93/05, 48/07, 15/08: the Ministry of Justice's library, through the Wayback Machine; 63/23, 9/24, 50/24: their act pages on sluzbenilist.ba |

- **Recipe**: `scripts/corpus/state_judicial_council.py` compares every paragraph with the acts and stops on one that is neither found nor listed in `EDITED`.
- **Ministry of Justice library.** mpr.gov.ba does not answer the runner, but the Wayback Machine holds its files of state laws, for example
  `web.archive.org/web/2020id_/http://www.mpr.gov.ba/biblioteka/zakoni/bs/VSTV%2025%2004.pdf`. Try it for state laws from before 2009, whose act pages
  are not free.
- **Act lists 2004–2026** (`gazette_toc.py --gazette bih`, read 2026-12-24): no later amending act. 32/07 (30. 4. 2007) has a law of the Assembly adopting
  a law that amends a council law; the consolidation does not list it and its text was not found. By its title it may adopt the High
  Representative's law 10/04 on the earlier law 15/02; not verified.
- **Struck-through words** were left out with `struck_text.py` (čl. 6, 9, 14, 15).
- **Not read**: the earlier laws 15/02 (state) and 22/02 (Federation) on the councils, both ended by čl. 92; decisions of the Constitutional Court on
  this law; the Council's bylaws.
- **FBiH law on courts**, the other act of this issue, was already in the corpus (MH-1368); nothing was changed in it.

## Council rulebook on reports on property and interests (MH-1795)

| Act | Gazette (`https://www.sluzbenilist.ba/page/akt/…`) | Use |
|---|---|---|
| Pravilnik … u vezi s izvještavanjem o imovini i interesima | 20/24 (22. 3. 2024), `EuDaTJz30ohz4nh78h77g=` | **Ingested**, `scripts/corpus/state_judicial_council_reports.py` |
| Amendments | 57/24 `Ll2FE9VzSFA=`; 37/25 `RLQ1Pohz4nh78h776PFzE=`; 14/26 `gztz5k76kjn45hPpk9UjTohz4nh78h77MM=`; 33/26 `3pWuN8XKvz8=`; 86/26 `FnFROtlhNRo=` | Applied by `amend.py` |
| Correction of 14/26 | 20/26 `2fAsVvnebTA=` | Applied through the article numbers of the edits |
| Form of the report (Prilog) | 14/26, 11 pictures | Transcribed by hand, `scripts/corpus/transcribed/` |

- **No consolidated text**: the Council's site (vstv.pravosudje.ba, 'Propisi', 'Ostali propisi', 'Pravilnici o radu' (first 10 of 14 entries), 'Izvještaji o imovini i interesima') posts single acts
  only, read on 2026-12-25.
- **Also on the Council's site**, `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/<id>`: the Excel form 160073 (its field names were compared with the transcription), instructions for
  filling in the form 160071 (not in a gazette, not ingested, not read), copies of 57/24 (136835) and, in Croatian, of 37/25 (149511).
- **Amendment check**: act lists 2024–2026 (`gazette_toc.py --gazette bih`, body VISOKO); the issues not conclusive are in `meta.json`.

## Misdemeanour law (MH-1466)

`corpus/state/zakon-o-prekrsajima`, built by `scripts/corpus/state_misdemeanours.py`. Read on 2026-12-24.

| Text | Where | Use |
|---|---|---|
| Consolidated text of March 2021 (41/07, 18/12, 36/14, 81/15, 65/20) | parlament.ba, `lawId=1178` (`DownloadDocument` URL in `meta.json`), unofficial | The text |
| 41/07 (4. 6. 2007) | Ministry of the Interior of Kanton Sarajevo, `https://mup.ks.gov.ba/propisi_svi` → `/sites/default/files/2023-05/Zakon%2520o%2520prekrsajima.pdf` (`%2520` is part of the name), text layer, not a gazette page | Compared word by word |
| 18/12, 36/14 | parlament.ba, `lawId=726` and `lawId=621` | Compared |
| 81/15, 65/20 | act pages of sluzbenilist.ba (URLs in `meta.json`) | Compared |

- **Result**: the consolidation differs from 41/07 only by the four amending laws, save for two word forms and a lost bracket (`meta.json` notes).
- **The Ministry's list** also links copies of the four amending laws (not used).
- **Amendment check**: act lists 2004–2026 (`gazette_toc.py --gazette bih --match PREKRŠAJ`); issues not conclusive are in `meta.json`.
- **Seen, not ingested**: the earlier law 20/04 (ended by čl. 48); the customs misdemeanours laws 88/05 and 28/22; the rulebook on the misdemeanour
  records 43/18 (before it 25/09) and on the form of the request to open proceedings 5/10.
- **Not searched**: decisions of the Constitutional Court on this law. No misdemeanour law of RS or of Brčko is in `corpus/`.

## Civil service law (MH-1516)

`corpus/state/zakon-o-drzavnoj-sluzbi-u-institucijama-bosne-i-hercegovine`, built by `scripts/corpus/state_civil_service.py`. Read on 2026-12-24.

| Text | Where | Use |
|---|---|---|
| Consolidated text of September 2023 (to 93/17) | parlament.ba, `lawId=1207` (`DownloadDocument` URL in `meta.json`), unofficial | The text |
| 18/24 (15. 3. 2024) | act page of sluzbenilist.ba, free | Applied by the project |
| 12/02, 19/02, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 8/10, 40/12, 93/17 | gazette pages the Agency for Civil Service had posted, ads.gov.ba in the Wayback Machine (12/02 to 8/10 in the Latin YU font, `yu_font.py`) | Compared line by line |
| The Agency's integral text | the same | Compared, for 43/09 above all |
| 43/09 (Croatian edition), 32/07 | the same | Read by hand |

- **Result**: three slips of the consolidation corrected (`meta.json` notes). The copy of 19/02 lacks its last page, so čl. 63 st. 4 d) 2) to
  čl. 70 were compared with 12/02 and the integral text. The text of 8/03 (High Representative) was not read; 35/03 adopted its changes.
- **Struck-through words** of the consolidation were left out with `struck_text.py`: exactly the provisions 43/09 čl. 33 deletes.
- **Amendment check**: act lists 2002–2026 (`gazette_toc.py --gazette bih`); issues not conclusive are in `meta.json`.
- **Wayback Machine**: it refuses connections after about ten quick downloads; wait some minutes, or build with `--offline`.
- **Not searched**: decisions of the Constitutional Court on this law; the bylaws of the Agency and of the Council of Ministers.

## Pay law of the institutions (MH-1859)

`corpus/state/zakon-o-placama-i-naknadama-u-institucijama-bosne-i-hercegovine`, built by `scripts/corpus/state_pay.py` (`--offline` once the files are fetched). Read on 2026-12-25.

| Text | Where | Use |
|---|---|---|
| Consolidated text of July 2025 (to 30/25) | parlament.ba, `lawId=1230` (`DownloadDocument` URL in `meta.json`), unofficial | The text |
| 41/26 (16. 6. 2026) | act page of sluzbenilist.ba, free | Applied by the project |
| 50/08 and most amending laws to 2016 | copies of the Ministry of Finance and Treasury, mft.gov.ba in the Wayback Machine | Compared line by line |
| 80/10 (Constitutional Court) and later amending laws | act pages of sluzbenilist.ba | Compared line by line |

- **Not found**: 35/09 (no free act page); čl. 7a rests on the consolidation alone.
- **Tables** come out of the PDF as runs of cells; the recipe rebuilds the rows and checks each cell against the gazette copies.
- **Amendment check**: act lists 2008–2026 (`gazette_toc.py --gazette bih`); issues not conclusive are in `meta.json`.
- **Not ingested**: the judicial pay law of the state; of the bylaws of the Council of Ministers, those listed in the next section.

## Bylaws on pay in the institutions (MH-1879)

Eight decisions of the Council of Ministers in `corpus/state/`, built by `scripts/corpus/state_pay_bylaws.py` (`--offline` once the files are fetched). Read on 2026-12-25.

| Text | Where | Use |
|---|---|---|
| Pay base 2024 to 2027 (52/24, 89/24, 48/25, 86/26) | act pages of sluzbenilist.ba, free | The text |
| Surplus (66/09), retirement and sick pay (58/09) | mft.gov.ba, PDF copies of the adopted decisions, Wayback Machine | The text; two are in a YU font (`yu_font.py`) |
| Allowances for boards (19/09 with 10/12) | mft.gov.ba, unofficial consolidation of 17. 12. 2021, Wayback Machine | The text; čl. 7 compared with the act page of 10/12 |

- **Finding aid**: the ministry's page 'Podzakonski akti' (mft.gov.ba, snapshots of 2021 to 2026 in the Wayback Machine) lists the bylaws under the pay law with their issues and gives most texts.
- **Not free**: the texts of 19/09, 58/09 and 66/09 on sluzbenilist.ba ask for a subscriber's login; not used.
- **Not ingested here** (texts found or listed on the ministry's page): the base for embassies.

## Bylaws on allowances and rewards in the institutions (MH-1890)

Twelve decisions of the Council of Ministers in `corpus/state/`, built by `scripts/corpus/state_allowance_bylaws.py` (`--offline`, `--only TEXT`). Read on 2026-12-25.

| Text | Where | Use |
|---|---|---|
| Meals 47/25; holiday allowance 2024 to 2027 (52/24, 21/25, 48/25, 86/26); travel 6/12, 10/18, 75/18; accommodation and separate life 42/12, 78/12, 51/13, 68/18, 79/22, 24/23; protected persons 10/10; rewards 31/10, 4/23, 32/23; sick pay 6/26 | act pages of sluzbenilist.ba, free | The text; amending acts applied by the project |
| Holiday allowance 38/09, 70/09; another post 58/09 | mft.gov.ba, PDF copies of the adopted decisions, Wayback Machine | The text (38/09 and 70/09 in a YU font); 87/15 from its act page; the ministry's unofficial consolidation agrees |

- **Replaced**: 47/25 ended the meal decision of 42/12 (28/19, 60/22); 6/26 ended the sick pay decision of 58/09 from 1. 10. 2025.
- **Not ingested**: the holiday allowance of 2023 and before (24/23: 450,00 KM), spent.

## Per diem amounts for official travel in the institutions (MH-1916)

`corpus/state/odluka-o-visini-dnevnica-za-sluzbena-putovanja-zaposlenim-u-institucijama-bosne-i-hercegovine`, built by `scripts/corpus/state_allowance_bylaws.py --only visini-dnevnica`. Read on 2026-12-25.

| Text | Where | Use |
|---|---|---|
| 32/07 with 6/12 and 42/12 | mft.gov.ba, 'Neslužbeni prečišćeni tekst', PDF, Wayback Machine | The text, without čl. 2 st. 2 |
| 42/12 | act page of sluzbenilist.ba, free | čl. 2 st. 2 with the list of 149 rows; the recipe compares it with the ministry's list, row by row |
| 6/12, 52/24 | act pages of sluzbenilist.ba, free | 6/12 is in the ministry's text; 52/24 applied by the project |

- **PDF quirk**: `pdf_text.py` takes the amounts of rows 39 and 104, at the head of a page, for page numbers; the recipe protects them.
- **Amendment check**: act lists 2007 to 2026 (`gazette_toc.py --gazette bih --match DNEVNIC`): no other amending act; 2007 issues 17 and 25 not conclusive.
- **Seen, not ingested**: the travel costs and per diems of the members of the Council for General Education, 90/11.

## Allowance bylaws under the state pay law (MH-1891)

Nine decisions of the Council of Ministers in `corpus/state/`, built by `scripts/corpus/state_benefit_bylaws.py` (`--offline` once the files are fetched). Read on 2026-12-25.

| Text | Where | Use |
|---|---|---|
| Transport 72/17, 61/22, 41/26; repeal 37/17; jubilee amendment 65/10 | act pages of sluzbenilist.ba, free | The text; the amendments are in `scripts/corpus/amendments/` |
| Jubilee, leave pay (58/09), extended status (58/09, 31/10, 6/12), death (38/09), illness (67/09), training (77/09) | mft.gov.ba, PDF copies, Wayback Machine | The text |
| Overtime (4/09) | mft.gov.ba, scan, Wayback Machine | Transcribed by eye in `scripts/corpus/transcribed/`, tied to the hash of the scan |

- **Not free**: the texts of 2009 on sluzbenilist.ba ask for a subscriber's login; not used.
- **Not extracted**: the two tables of transport amounts (images on the act pages of 41/26 and 54/26).
- **Seen in the act lists, not ingested**: use of annual leave 65/19, 12/20, 16/20; pay during a work stoppage 53/12.

## Collective agreement for the institutions of BiH (MH-1892)

`corpus/state/kolektivni-ugovor-za-zaposlene-u-institucijama-bosne-i-hercegovine`, built by `scripts/corpus/state_collective_agreement.py` from the act page
`https://www.sluzbenilist.ba/page/akt/QVkSHNe4JDA=` (Službeni glasnik BiH 14/25, 11. 3. 2025; free). Read on 2026-12-25.

- **Amendment check**: act lists 2008–2026 (`gazette_toc.py --gazette bih --match KOLEKTIVN`) show no amendment and no earlier agreement for these employees; issues not conclusive are in `meta.json`.
- **Seen in the act lists, not ingested**: the decision appointing its joint commission (70/25).

## Police officers' law and strike law of the institutions (MH-1906)

`corpus/state/zakon-o-policijskim-sluzbenicima-bosne-i-hercegovine` and `corpus/state/zakon-o-strajku-zaposlenih-u-institucijama-bosne-i-hercegovine`, built by
`scripts/corpus/state_police_officers.py` (`--offline` once the files are fetched). Read on 2026-12-25.

| Text | Where | Use |
|---|---|---|
| Police officers' law, consolidated text of September 2017 (to 7/12) | parlament.ba, `lawId=1147` (`DownloadDocument` URL in `meta.json`), unofficial | The text; deleted words are struck through in the PDF (`struck_text.py`) |
| 27/04, 63/04, 5/06, 33/06, 58/06, 15/08, 63/08, 35/09 | msb.gov.ba, Word copies of the Ministry of Security, Wayback Machine | Compared line by line |
| 7/12 | act page of sluzbenilist.ba, free | Compared |
| Strike law 41/16 | act page of sluzbenilist.ba, free; it says there is no Bosnian text and shows another Latin one | The text |

- **The archive refuses quick repeats**: fetch the Word copies one after the other. granpol.gov.ba has PDF copies of the same laws, not used.
- **Amendment check**: act lists 2004–2026 (`gazette_toc.py --gazette bih`); issues not conclusive are in `meta.json`.
- **Seen, not ingested**: the rulebook on ranks (7/06); the Zakon o nezavisnim i nadzornim tijelima policijske strukture BiH, which governs the Police Officers' Appeals Board (MH-1923).

## Conflict of interest law (MH-1779)

`corpus/state/zakon-o-sprecavanju-sukoba-interesa-u-institucijama-na-nivou-bosne-i-hercegovine`, fetched with `fetch_act.py` from the act page
`https://www.sluzbenilist.ba/page/akt/3fEplgztz5k76kjn45hVDUNs=` (Službeni glasnik BiH 18/24, 15. 3. 2024). Read on 2026-12-25.

- **Which law is in force.** 18/24, applied since its six months' delay ended in September 2024. It ended the Zakon o sukobu interesa u institucijama vlasti
  BiH: 13/02 (High Representative), 16/02 (Assembly), 14/03 (correction), 12/04, 63/08, 18/12, 87/13, 41/16. That law is not in `corpus/`; the Prosecutor's
  Office of BiH posts 13/02 (`tuzilastvobih.gov.ba/files/docs/zakon_o_sukobu_interesa_13_02_-_bos.pdf`) and the Assembly a text of it
  (`parlament.ba/data/dokumenti/pdf/vazniji propisi/`); neither was read.
- **Amendment check**: act lists 2024–2026 (`gazette_toc.py --gazette bih --match SUKOB`) show no amendment; issues not conclusive are in `meta.json`.
  A scan of many years is quick when each year runs as its own process with a shared `--cache`.
- **Seen in the act lists, not ingested**: the Commission's rules of procedure 51/14 and the Central Election Commission's instruction 16/03 and rules 65/09,
  all under the earlier law; the Council's rulebook on conflicts of interest of its members 61/14 (Pravilnik o sukobu interesa članova Visokog sudskog i
  tužilačkog vijeća BiH), useful for the comparison with the Council law; the decision appointing the members of the Commission 73/24.
- **Not found**: bylaws of the new Commission. The law has them published on the Commission's website (čl. 39), and the act lists name none.
- **Not searched**: decisions of the Constitutional Court on this law.

## Rules of procedure of the High Judicial and Prosecutorial Council, conflict of interest of its members (MH-1790)

| Text | Where | Use |
|---|---|---|
| Pravilnik o sukobu interesa članova VSTV-a BiH 61/14 (5. 8. 2014) | sluzbenilist.ba `/page/akt/bz2B4QZtvrs=`; the free PDF of the issue prints the same | **Repealed, not ingested** |
| Poslovnik VSTV-a BiH, Odjeljak J and K (čl. 32i–32z): 35/21 (11. 6. 2021), 68/21 (9. 11. 2021), 27/24 (19. 4. 2024) | `/page/akt/XO21E1tq96Y=`, `Ot5uMVggztz5k76kjn45hKSw=`, `T1oquRXW7ps=` | **Ingested**, `scripts/corpus/state_judicial_council_rules.py`; the rest of the act in the section below |
| Poslovnik, 'Prečišćeni tekst', September 2026 (55/13 to 66/26) | the Council's site vstv.pravosudje.ba, 'Propisi → Poslovnik VSTV-a BiH' (article 91980), file `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/171229` | Compared line by line |

- **61/14 is not in force.** 35/21 čl. 53 ended it (and the rulebook on the election of members) when 35/21 entered into force, eight days after 11. 6. 2021 (čl. 54). No act
  title shows this: the act lists name only 'Poslovnik o izmjenama i dopunama Poslovnika …'. When a bylaw of a body seems never amended, read the final articles
  of that body's later acts too.
- **What replaced it**: čl. 32o to 32z of the Poslovnik. After the law got its own definition (čl. 10a, 63/23), 27/24 rewrote čl. 32r, 32s and 32t.
- **The Council's consolidated text** is an old Word file whose paragraph and item numbers are Word list numbers: read it with `doc_text.py --lists`. It has all articles
  (čl. 1 to 121); MH-1794 took čl. 33 to 121 from it. In čl. 32i to 32z it changes single words of the gazette; the gazette's words are kept here.
- **Act lists**: 2013–2026, body VISOKO; the issues not conclusive are in `meta.json`.
- **Issued under čl. 86i of the law**: the Council's rulebook on property and interest reports 20/24 with its amendments, ingested in MH-1795 (section above).

## Rules of procedure of the High Judicial and Prosecutorial Council, the whole act (MH-1794)

| Text | Where | Use |
|---|---|---|
| Poslovnik VSTV-a BiH 55/13 and its 25 amending acts and corrections to 66/26 | act pages of sluzbenilist.ba, ids in `PAGES` of the recipe and `source_urls` of `meta.json` | Čl. 1–32z: text of 35/21 with 68/21, 9/24, 27/24. Čl. 33–121: every line of the Council's text looked for in them |
| 'Prečišćeni tekst', September 2026 | `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/171229` | Čl. 33–121 (after čl. 121 it prints the final articles of the amending acts, cut) |

- **35/21 čl. 50 wrote Poglavlje I anew**, so no act before it is needed for čl. 3 to 32z.
- **The Council's text is not safe in Poglavlje I.** It changes many single words, and in čl. 10 st. 2 c. the meaning ('potpredsjednika' for 'predsjednika', 27/24 čl. 4).
  The differing lines are in `scripts/corpus/state_judicial_council_rules.json` (`consolidated_differs`); lines that no single act page prints whole are in `composed`.
- **96/13** moves the date of čl. 120 st. 1 and 121 st. 2 to 'do 01.05.2014. godine'; the Council's text missed it in čl. 120. The gazette is applied, though 'do' for 'od' looks like a slip.
- **9/24 čl. 2** keeps čl. 4 from being applied until a new law on the Council is adopted. The Council's text prints the article without saying so.
- **Transitional rules** on competitions announced earlier (41/18, 12/21, 26/23, 27/24, 79/25, 63/26) are only in the amending acts; `meta.json` lists them.
- **No act after 66/26** in the act lists to December 2026; the issues not conclusive are in `meta.json`.

## Administrative disputes law (MH-1778)

`corpus/state/zakon-o-upravnim-sporovima-bosne-i-hercegovine`, built by `scripts/corpus/state_administrative_disputes.py` (edits:
`scripts/corpus/amendments/state-zakon-o-upravnim-sporovima-bosne-i-hercegovine.json`). Read on 2026-12-25; T = `https://www.tuzilastvobih.gov.ba/files/docs/`.

| Text | Where | Use |
|---|---|---|
| 19/02 (25. 7. 2002) | Ministry of Justice library, Wayback Machine (URL in `meta.json`), text layer, not a gazette page | The base text |
| 19/02 | Prosecutor's Office, T`zakon_o_upravnim_sporovima_19_02_-_bos.pdf` | Compared word by word; faulty in čl. 79 and 80 |
| 19/02, Croatian, Serbian, English | T`zakoni/zakon_o_upravnim_sporovima_19_02_-_hrv.pdf`, `…_srp.pdf`, `…_eng.pdf` (the first two in YU fonts) | Paragraph breaks compared |
| Consolidated text of April 2016 | parlament.ba, `lawId=1083`, unofficial | Compared word by word; `struck_text.py`: čl. 20 (the two paragraphs), čl. 73 'stav 1.' |
| 88/07 (20. 11. 2007), 83/08 (14. 10. 2008), 74/10 (7. 9. 2010) | Prosecutor's Office (URLs in `meta.json`); the Ministry's copies have the same words | Applied |

- **Result**: the project's text and the Assembly's have the same words, but for one bracket in čl. 76; the Assembly's paragraph breaks are wrong in čl. 20, 34, 43 and 59.
- **parlament.ba**: the list of consolidated laws has 14 pages (`Read?categoryId=3&page=N`); this law is on page 12. Read all pages before saying that a law is not there.
- **Amendment check**: act lists 2002–2026 (`gazette_toc.py --gazette bih`); issues not conclusive are in `meta.json`.
- **Not searched**: decisions of the Constitutional Court on this law.

## Council of Ministers and its Appeals Council (MH-2116)

Recipe: `scripts/corpus/state_council_of_ministers.py`. L = the Ministry of Justice's library through the Wayback Machine,
`web.archive.org/web/2020id_/http://www.mpr.gov.ba/userfiles/file/Biblioteka/zakoni/bh/ZAKON%20O%20VIJECU%20MINISTARA%2030-03/` (retyped copies).

| Act | Gazette | Where | Use |
|---|---|---|---|
| Zakon o Vijeću ministara BiH | 38/02 to 24/08 | parlament.ba, `lawId=1192`, unofficial consolidated text of November 2022 | **Ingested**; three struck-through passages taken out |
| | 30/03, 42/03, 81/06 (appointments), 76/07, 24/08 | L | Compared with the consolidated text |
| | 81/07, 94/07 (High Representative: amendments, authentic interpretation) | ohr.int, URLs in `meta.json`; 94/07 is worded in Croatian there | Compared; 94/07 is ingested as its own act (MH-2128) |
| | 81/06, the second law of that issue (Direkcija za ekonomsko planiranje) | not found | Not read |
| Odluka o formiranju Žalbenog vijeća pri Vijeću ministara BiH | 75/18, 20/19, 24/24 | sluzbenilist.ba, `/page/akt/3rT20ohz4nh78h774X2R4=`, `qmuSohz4nh78h77tnJ1vw=`, `AQBB34x8KSs=` | **Ingested**, amendments applied |
| Earlier decisions on a Žalbeno vijeće | 12/01, 35/03, 73/07 | act lists only, no text | Not read; 73/07 ended by 75/18 čl. 10 st. 3 |

- **The law does not found the Appeals Council**; the decision does, on the ground of čl. 22 st. 1 of the law and čl. 215 of the Zakon o upravnom postupku.
- The Zakon o upravi (32/02, 102/09, 72/17; parlament.ba `lawId=1150`) was searched for the Appeals Council: it does not mention it. Not ingested.
- **Not ingested**: the Council of Ministers' rules of procedure (22/03 and later); the Appeals Council's own rules (decision čl. 9, 10), not looked for.

## Authentic interpretation of the amendments to the law on the Council of Ministers (MH-2128)

Recipe: `scripts/corpus/state_council_of_ministers_interpretation.py`; page: ohr.int, URL in the act's `meta.json`.

| Act | Gazette | Where | Use |
|---|---|---|---|
| Odluka o donošenju Autentičnog tumačenja Zakona o izmjenama i dopunama Zakona o Vijeću ministara BiH | 94/07 | ohr.int, the site's local-language page, worded in Croatian | **Ingested**: recitals, decision, 19 points |

- **Not read**: the gazette page of 94/07, and the Bosnian and Serbian wordings, which were not looked for.
- ohr.int refuses (406) a bare `Mozilla/5.0` user agent and answers one that names a client.
## Civil procedure and enforcement laws (MH-85)

Built by `scripts/corpus/civil_procedure.py` (notes `civil_procedure_notes.py`). Read on 2026-12-26. FBiH: `fbih--environment.md`; Brčko: `brcko.md`.

| Act, gazette | Source | SHA-256 |
|---|---|---|
| Zakon o parničnom postupku pred Sudom BiH, 36/04 (3. 8. 2004) | Ministry of Justice's library, Internet Archive (`20140514065754id_`, address in `meta.json`) | `9affd86da485a96378dff564bfb350e5c3e34e01ef1eed72ea8e0b10b723d5e7` |
| 84/07 (6. 11. 2007) | `https://www.tuzilastvobih.gov.ba/files/docs/zakon_o_parnicnom_postupku_-_izmjene_84_07_-_bos.pdf` | `837e2eff2e1aaef03aec2c419da06530bd6480ac004e5382bde578fe5aae193c` |
| 58/13 (23. 7. 2013) | `https://www.tuzilastvobih.gov.ba/files/docs/novi_zakoni/Zakon_o_parnicnom_postupku_pred_Sudom_BiH-izmjene.bos.pdf` | `8ca03dae0ded1050a8fad85c08e1c4bd4192671fe7e83b2535ce472676cffe5b` |
| 94/16 (23. 12. 2016) | `https://www.tuzilastvobih.gov.ba/files/docs/Zakon_o_parnicnom_postupku_pred_Sudom_BiH_dopune_94_16_bos.pdf` | `71fdeb64c3c1600aea940416e2e29936ae9d1059e4e27178dae1bca122f356d0` |
| 34/21 (4. 6. 2021) | `https://www.tuzilastvobih.gov.ba/files/docs/Zakon_o_parnicnom_postupku_pred_Sudom_BiH_dopune_34_21_bos.pdf` | `41df78807768250150a931bf0998df2545efec43f76363fb3741b4310a6115c6` |
| Zakon o izvršnom postupku pred Sudom BiH, 18/03 (1. 7. 2003) | `https://www.tuzilastvobih.gov.ba/files/docs/zakon_o_izrsnom_postupku_18_03_-_bos.pdf` | `8c1fa705ca231bdbd94a84dd177259a56d3535f74485c454c15de4d02b5c5092` |

- **Prosecutor's Office of BiH** (`www.tuzilastvobih.gov.ba/files/docs/…`, answers the runner): retyped copies of state laws on courts and procedure, each amending law its own file
  (`…_-_bos.pdf`), also those of 2003–2009 whose act pages are not free.
- **Compared, 18/03**: the Ministry of Justice's copy (`mpr.gov.ba/biblioteka/zakoni/bs/Zakon%20o%20izvrsnom%20postupku%2018-03.pdf`, Internet Archive, SHA-256
  `29c1450a583f4cf25bc3db349fabd1e448dc65256393af0a3123c4c42686316c`), word by word: only the masthead, the signature and four signs differ.
- **Amendment check**: act lists of Službeni glasnik BiH 2003–2026 (`gazette_toc.py --match PARNI --match IZVRSNOM --match OVRSN`): the issues above only. Not
  conclusive: 2007: 017, 025; 2013: 016; 2014: 091; 2015: 015, 047, 049, 064, 066; 2016: 027, 050, 073; 2017: 031, 061, 063, 065; 2018: 073; 2019: 018, 031, 047, 049, 051, 057, 058, 067, 071;
  2020: 003, 005, 009, 011, 019, 037, 042, 050; 2021: 037, 055, 072; 2022: 002, 007, 009, 020, 032, 034, 036, 048, 052, 058, 061, 063, 088; 2023: 033, 067, 069, 073, 089; 2024: 001, 030, 045, 076;
  2025: 019, 027, 055, 061, 080; 2026: 001, 005.
- **Not read**: the gazette pages; the rulebook of čl. 369a of the civil procedure law (searched by MH-86, not found: section below); decisions of the Constitutional Court of BiH on these two laws.

## Civil procedure bylaws: the dependency check (MH-86)

Tier 1 check, 2026-12-26, of what the ingested laws on civil procedure, enforcement and (RS) non-contentious procedure leave to a bylaw, all four legal orders. **Nothing ingested**: one core provision depends on a bylaw, and
that bylaw was not found to exist. The delegations were found by word search over `articles.jsonl` (pravilnik, uputstvo, tarifa, obrazac, propisat će, poslovnik, ministar, Pravosudna komisija …), not by a full reading.

| Core provision | Bylaw | Decision |
|---|---|---|
| State Zakon o parničnom postupku čl. 369a (čl. 20a, 20b, 20c, 34 st. 1 tač. 9) | Pravilnik o kriterijima i postupku … za mirno rješavanje sporova i zaključivanje nagodbe | **Indispensable, not found** (below): it decides whether these four provisions apply at all |
| the same, čl. 312b st. 2; FBiH čl. 375b | rules of procedure of the courts (Court of BiH: 38/20, 67/22) | Not needed: how a sound recording is made and kept. Texts not read |
| State čl. 324 st. 2, FBiH čl. 387 st. 2, Brčko čl. 121 st. 2; RS Zakon o vanparničnom postupku čl. 156 st. 1 | tariffs of advocates and notaries | Not needed: the laws say that a tariff applies where there is one; it gives the amounts |
| FBiH Zakon o izvršnom postupku čl. 37 st. 3 | form for the debtor's statement of property, Federal Minister of Justice | Not needed: a form; the law lists its content and the duty to return it. Whether it was adopted was not checked |
| Brčko Zakon o izvršnom postupku čl. 45 st. 7, 186 st. 1 | forms of statements, Judicial Commission | Not needed: forms; čl. 186 itself gives the certified statement the force of an enforcement decision. Not checked whether adopted |
| the same, čl. 35 st. 4, 36 st. 1, 53, 54 | rulebooks on contract enforcement officers, their status, training and pay, Judicial Commission | Not needed: narrow institutional rules; čl. 53 itself requires education and the professional exam. Not checked whether adopted |
| RS Zakon o vanparničnom postupku čl. 207 st. 3 | Pravilnik o vođenju Upisnika … testamentima | Already in the corpus |
| State Zakon o izvršnom postupku | none delegated | |

No live finding rests on a bylaw of this domain. **Not checked**: the RS laws on civil procedure and enforcement, which are not in the corpus yet (`documentation/leads/mh-85-rs-civil-procedure.md`): their sessions look at their own delegations by the same test.

**Norm extraction (MH-88, 2026-12-27)**: no bylaw to extract from. The word search was repeated over the civil procedure and enforcement laws with the same result, and made over the FBiH and Brčko laws on non-contentious procedure (MH-2324), which
leave nothing to a bylaw. The one bylaw of the table that is in the corpus, the RS rulebook on the register of wills, has its norms (MH-138: 55, every paragraph and item linked).

The rulebook of čl. 369a:

- **Audit Office of the Institutions of BiH**, performance audit "Izdaci za sudske sporove u institucijama Bosne i Hercegovine", October 2024 (`https://static.parlament.ba/doc/175125_b%20Izvjestaj%20za%20DN.pdf`, a scan with a rough text layer,
  SHA-256 `14fcda64763d32571975f48fc904dadecb7bedab1c003d15815cfd98db153f5a`): the rulebook was not adopted. The amendment of the law on the Attorney's Office sent to Parliament with 94/16, which was to let the Office propose it, was not adopted;
  the bill of 2022 was withdrawn; the Ministry of Justice took no step, holding that that law must be changed first. An official statement on the facts, not a legal text.
- **Act lists** of Službeni glasnik BiH 2016–2026 (`gazette_toc.py --gazette bih`; titles with 'kriterij', 'mirno', 'nagodb', 'parničn', 'pravobranila', and every rulebook, instruction or rules of procedure of the Attorney's Office, the Ministry of Justice and the Court of BiH):
  no such rulebook and no law amending the law on the Attorney's Office. The issues not conclusive are those of "Civil procedure and enforcement laws (MH-85)" above for 2016–2026.
- **Rules of procedure of the Attorney's Office** (15/24, `https://www.sluzbenilist.ba/page/akt/Q0R5Et8rO7I=`; word search): keep a register of out-of-court settlements ('Pn') and require a special power of attorney for a settlement; no word of the rulebook or of the request of čl. 20a.
- **If it is adopted later**: ingest it and change the note on čl. 369a in `corpus/notes/state--judiciary.md` and `scripts/corpus/civil_procedure_notes.py`.

## Court of BiH law and Rules of the Constitutional Court (MH-2317)

Built by `scripts/corpus/state_courts.py`, 2026-12-26; what was applied and left out: `meta.json` of each act.

- **Zakon o Sudu BiH**: the Court's page of regulations posts 49/09, 74/09 and 97/09 as PDFs (`https://www.sudbih.gov.ba/Content/Open/102`, `103`, `104`), with Croatian, Serbian and English editions. Retyped copies, not gazette pages:
  the gazette's site has no act page for the three, and its issue PDFs need a login. The Croatian edition has the same articles, paragraphs, items, numbers and references as the Bosnian one (compared by script and read); čl. 6 st. 2 alone
  writes 'stavka (1)' for 'prethodnog stava'. The Serbian edition uses an old font and was not compared.
- **97/09** is a law enacted by the High Representative (Decision 18/09), in force until the Parliamentary Assembly adopts it unchanged. No adopting law is in the act lists.
- **Date of 49/09**: 22. 6. 2009 after the correction 74/09; the act list prints 22. 7. 2009.
- **Pravila Ustavnog suda BiH**: gazette pages of 94/14, 47/23 and 41/24, addresses in `meta.json`. The Court's PDF (`https://www.ustavnisud.ba/uploads/documents/pravila-bs_1611132311.pdf`) has the same wording; its pp. 37–43 hold the appeal form as images.
- **Amendments searched**: act lists of Službeni glasnik BiH 2000–2026 (`gazette_toc.py --gazette bih`). Nothing on the law after 97/09, no other law on the courts of BiH, nothing on the Rules after 41/24.
  Issues without a readable list: 2000: 25; 2007: 17, 25; 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71;
  2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.
- **Not searched**: decisions of the Constitutional Court on the law on the Court of BiH.

## Earlier acts of the law on the Court of BiH and the election appeal (MH-2438)

Read 2026-12-27 to date the provisions of BIH-3554 to BIH-3558; not ingested. Dates found: `documentation/leads/mh-2346-courts-of-bih.md`.

- **Court of BiH**, page of regulations, retyped copies of the Bosnian edition, each headed with its gazette number: `https://www.sudbih.gov.ba/Content/Open/<n>` with `90` = 29/00, `92` = 16/02, `93` = 24/02,
  `94` = 3/03, `95` = 37/03, `96` = 42/03, `97` = 4/04, `98` = 9/04, `99` = 35/04, `100` = 61/04, `101` = 32/07. 16/02, 42/03 and 9/04 are in an old YU font. SHA-256: 29/00 `29e7dffd388449a6d80ecb96f69edac7e67bfaa7682a8aea3a153e60852faaa2`,
  16/02 `2ff9143d081d5a663acc1184c0d1aacb8ddaf4b4a529ea7d7846491ef270dc87`, 3/03 `6eb00000159757b50bfac6f0cf2d84f8542a49e235edac27020d6bb07549e82e`,
  42/03 `d38209d68d86815484e6fc13edac26eb62b60a202927bd91bbc97e63d67964b6`, 61/04 `813e72345edca369b3db5a199c31eda4cfa0f3b13f7b7c2383ed8d28d0b346bd`.
- **Central Election Commission**, `https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_<NN>_<YY>/IZ-Sl_gl_<NN>-<YY>-bos.pdf`: 23/01 (čl. 6.12, five days), 24/06 (čl. 6.9, two days; čl. 106), 33/08 (čl. 50). Of the acts
  between them only 20/04 (`IZ-Sl_gl_20-04-bos.pdf`, čl. 25: ten days from receipt) changes the appeal to the Court (word search); 31/16 to 24/24 were not read for it. 33/08 čl. 50 adds ', kojom je odlučeno o primjeni ovog Zakona' to čl. 6.9 st. 1, second sentence; the consolidated text of May 2024 has no such words there.
- **Publication days** from the act lists of Službeni glasnik BiH (`gazette_toc.py --gazette bih`): 16/02 11. 7. 2002, 3/03 10. 2. 2003, 18/03 1. 7. 2003, 42/03 27. 12. 2003, 36/04 3. 8. 2004, 61/04 29. 12. 2004; 24/06 3. 4. 2006 from the head of the Commission's copy.
