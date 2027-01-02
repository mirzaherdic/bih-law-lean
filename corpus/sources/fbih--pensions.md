# Sources: Federation of BiH: parent carers, pensions of members of the armed forces, voluntary pension funds and their rulebooks

Part of `corpus/sources/fbih.md`, which names the other parts. The law on pension and disability insurance (MH-129) and its bylaws are in `corpus/sources/fbih--health-and-pensions.md`.

## Parent carers, military pensions, voluntary pension funds (MH-3036)

Built by `scripts/corpus/fbih_carers_military_pension_funds.py`. Read on 2026-12-29.

| Act | Text used | Compared with |
|---|---|---|
| Zakon o roditeljima njegovateljima u FBiH, 75/21 | `parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2021/Zakon%20o%20roditeljima%20njegovateljima%20(B).pdf`, text as adopted, text layer | nothing: no gazette page found |
| Zakon o vanrednom usklađivanju penzija (armed forces), 25/22 | `fbihvlada.gov.ba/bs/16-zakon-o-vanrednom-uskladivanju-penzija-…` | the Parliament's `Usvojeni%20materijali_2022/Zakon%20o%20vanrednom%20uskladj_penzija.pdf`: one abbreviation differs |
| Zakon o ujednačavanju penzija (armed forces), 81/23 | the Parliament's `Usvojeni%20materijali_2023/Zakon_ujednacavanje_penzija%20bos.pdf` (linked from `v2/bs/propis.php?id=1090`) | nothing: the Government's page in Bosnian, Croatian and Serbian holds only the decree |
| Zakon o dobrovoljnim penzijskim fondovima, 104/16 | `fbihvlada.gov.ba/bosanski/zakoni/2016/zakoni/31.html` | the gazette pages in three languages, `komvp.gov.ba/dokument/146` (labelled 104/17 there): the numbers of two paragraphs of čl. 85 differ, the gazette's are used |

**Amendments.** The act lists 2016 to 101/26 (`gazette_toc.py`) name no act that amends or repeals any of the four. Issues whose lists show no act, so not conclusive: 90/18, 59/19, 61/19, 4/22, 5/22. A bill amending 75/21 (no. 02-02-1718/25 of 22. 7. 2026, `v2/bs/propis.php?id=1528`) is a scan without a text layer and was not read; the Parliament shows no adopted text.

**Judgment U-19/22.** The Constitutional Court of the Federation found the whole law 25/22 unconstitutional on 5. 4. 2023, for the procedure of its adoption, not its content. Read in the copy the Parliament posts (`Materijali%20u%20proceduri_2023/Presuda_-US_FBiH-19-22-vanredno-uskladjivanje-penzija(1).pdf`, poor text layer); the start of the operative part in Bosnian is in `documentation/maintenance/mh-1152-judgments.tsv`. The gazette issue that published it was not found: the act lists print only "PRESUDU". The law 81/23 followed; it does not name 25/22.

**Not found.** The gazette page of 75/21: the Government's register of 2021 names the law without a link, and guessed addresses on its old server do not exist.

**Seen, not ingested.** Bylaws under 75/21: instruction on documents, 6/22 (28. 1. 2022), and rulebook on the register, 8/22 (4. 2. 2022). Bylaws under 104/16: 17 rulebooks of the Securities Commission in 97/17 (15. 12. 2017), PDFs `komvp.gov.ba/dokument/147` to `163`, linked from `komvp.gov.ba/legislativa/zakoni-i-propisi/zakon-o-dobrovoljnim-penzijskim-fondovima`. The state law on service in the armed forces (Službeni glasnik BiH 88/05, 53/07, 59/09, 74/10, 42/12, 41/16, 38/18), under which the pensions of 25/22 and 81/23 are earned, is not in the corpus.

**Follow-ups.** Norms: MH-3243, MH-3244; rulebooks 97/17: MH-3245 (done, below); 6/22 and 8/22: MH-3246; the state law: MH-3247.

**Access.** The sites of the Parliament and the Government refused connections for some minutes on the day and answered later: retry before recording a page as missing.

## Rulebooks on voluntary pension funds, 97/17 (MH-3245)

Ingested on 2027-01-02 by `scripts/corpus/fbih_pension_fund_rulebooks.py`: all 17 rulebooks of the Securities Commission of the Federation under the law 104/16, adopted on 23. 11. 2017 and published in Službene novine Federacije BiH 97/17 (15. 12. 2017). Each is the PDF `https://www.komvp.gov.ba/dokument/<number>`, linked from `/legislativa/zakoni-i-propisi/zakon-o-dobrovoljnim-penzijskim-fondovima`. The script refuses a PDF with another SHA-256.

| PDF | Act | Commission's number | Articles | SHA-256 |
|---|---|---|---|---|
| 147 | `corpus/fbih/pravilnik-o-uslovima-za-clanstvo-u-upravi-i-nadzornom-odboru-drustva-za-upravljanje-dobrovoljnim-penzijskim-fondovima` | 01-02-2483/17 | 10 | `67c9f1eff119652ac01ba7990055a6ce7d4ba581f867f64bcafabe885da26efc` |
| 148 | `corpus/fbih/pravilnik-o-bankama-depozitarima-dobrovoljnih-penzijskih-fondova` | 01-02-2743/17 | 35 | `3931b26a1ea6d116a5bb3116c64f5931216edfa12b37afbd62d49d9690f4c8d5` |
| 149 | `corpus/fbih/pravilnik-o-dozvoljenim-ulaganjima-i-dodatnim-ogranicenjima-ulaganja-dobrovoljnog-penzijskog-fonda` | 01-02-2481/17 | 22 | `84f033b6d63b433e71a0ac50d72907d71e576c8dfd17b60ff119656c2f8c6638` |
| 150 | `corpus/fbih/pravilnik-o-izdavanju-dozvole-za-rad-i-sticanju-kvalificiranog-udjela-drustva-za-upravljanje-dobrovoljnim-penzijskim-fondovima` | 01-02-2486/17 | 8 | `fc2216d45da765fb856e7c4e5a6e95bbc9fdb2d2a3072483a820425014e65cbb` |
| 151 | `corpus/fbih/pravilnik-o-izdavanju-dozvole-za-upravljanje-i-davanju-saglasnosti-na-prospekt-dobrovoljnog-penzijskog-fonda` | 01-02-2485/17 | 9 | `5c2d68b09a4e0409682d93264793021157cd8ef6d0298df9e931f70343da7b17` |
| 152 | `corpus/fbih/pravilnik-o-sadrzaju-rokovima-i-obliku-izvjestaja-dobrovoljnih-penzijskih-fondova-i-drustava-za-upravljanje-dobrovoljnim-penzijskim-fondovima` | 01-02-2487/17 | 12 | `9f420f4f1ab9cb4ae2da4876acbebeb36c3b4255212216332839dc7073e6a40d` |
| 153 | `corpus/fbih/pravilnik-o-nacinu-vrsenja-nadzora-nad-drustvom-za-upravljanje-dobrovoljnim-penzijskim-fondom` | 01-02-2475/17 | 18 | `1d1dffe2a7a981ea5a6f642484dda97f90f0db07eacf88e8512be42938bcfe01` |
| 154 | `corpus/fbih/pravilnik-o-obracunu-neto-vrijednosti-imovine-dobrovoljnog-penzijskog-fonda` | 01-02-2479/17 | 22 | `8efb10a35cfaf63f24c6d32d348790d5c7990da22597c259172cc2832dabc823` |
| 155 | `corpus/fbih/pravilnik-o-obracunu-naknade-drustvu-za-upravljanje-i-o-obracunu-prinosa-dobrovoljnog-penzijskog-fonda` | 01-02-2482/17 | 9 | `77d5f9af379f57de238b96378c28cf531f9b1c10442ea02acd27037934076731` |
| 156 | `corpus/fbih/pravilnik-o-postupku-naknade-stete-clanovima-dobrovoljnog-penzijskog-fonda-i-ili-dobrovoljnom-penzijskom-fondu` | 01-02-2480/17 | 18 | `a4c5b5f3e0209b1f415ff4588c8ae495359d7b5a9a07603da14bee876da79ddf` |
| 157 | `corpus/fbih/pravilnik-o-prestanku-drustva-za-upravljanje-dobrovoljnim-penzijskim-fondom-i-prenosu-prava-upravljanja` | 01-02-2474/17 | 17 | `f69e601060762a85599dced4f5eb65ac7d644cf04cd5d77d3ff428966441ea22` |
| 158 | `corpus/fbih/pravilnik-o-promociji-dobrovoljnih-penzijskih-fondova` | 01-02-2488/17 | 10 | `a6e0fee191331d2992c6b7b5416d4428ec45a358810b404ed255b2367df9fec4` |
| 159 | `corpus/fbih/pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-dobrovoljnih-penzijskih-fondova` | 01-02-2484/17 | 7 | `a851667790c834c10ab61761677a7492154d8e2460525b606271a890e525a7f3` |
| 160 | `corpus/fbih/pravilnik-o-statusnim-promjenama-dobrovoljnih-penzijskih-fondova` | 01-02-2476/17 | 14 | `a0207d864bdd1a885a962e14cde958475680788fa73eb22c5d60d466b3eec234` |
| 161 | `corpus/fbih/pravilnik-o-ugovoru-o-clanstvu-prospektu-i-zastiti-korisnika-usluga-drustva-za-upravljanje-dobrovoljnim-penzijskim-fondovima` | 01-02-2742/17 | 35 | `5c2a8daefa0c846a585fa30b2b5c34de726b391adc83ffc489d2bef547e7d367` |
| 162 | `corpus/fbih/pravilnik-o-uslovima-i-poslovanju-drustva-za-upravljanje-dobrovoljnim-penzijskim-fondom` | 01-02-2477/17 | 50 | `aa3efd5fce85be27eb78d36681d4826e6be4e7d4fc755990a1d7084a9b5320d7` |
| 163 | `corpus/fbih/pravilnik-o-registru-clanova-dobrovoljnog-penzijskog-fonda` | 01-02-2478/17 | 8 | `18f06ec6123c1e57ee03634e24aedd241a2a35b2a42cdeba651d38baf39abb4b` |

- **Text**: the Commission's own Bosnian text with a text layer, under its letterhead and number. It is not the gazette page; no free copy of 97/17 was found, so nothing was compared word for word. Two numbers are typed with a 7 for the stroke ('2483717' in PDF 147, '2482717' in PDF 155).
- **Left out**: the forms and tables printed after the signature in PDFs 147, 148, 152 (also the chart of accounts for funds), 154, 159, 161 (the form of the membership contract, mostly blanks) and 162. Each act's `meta.json` names them. They are in the PDFs.
- **Amendments**: none found on 2. 1. 2027. The Commission's list of rulebooks (`komvp.gov.ba/legislativa/propisi`) shows none. The free act lists of Službene novine FBiH, 97/17 to 101/26 (`gazette_toc.py`, titles on pensions, and all rulebooks of the Commission), name exactly these 17 in 97/17 and none of them later. Five issues list no act and stay unchecked: 90/18, 59/19, 61/19, 4/22, 5/22. The amendments 25/23, 63/23, 28/24 and 18/26 to the 'Pravilnik o uslovima poslovanja društva za upravljanje' belong to another act, 18/09, on managers of investment funds.
- **Cited, not in the corpus**: the Commission's rulebook on supervision of the securities market, 23/05 (PDF 153 čl. 2; the gazette lists a rulebook on the same subject in 43/22, not read), and its rulebook on auditors of investment funds (PDF 152 čl. 5).
- **Follow-ups**: norms MH-3729 (management companies), MH-3730 (investments, valuation, fees, reports), MH-3731 (depositaries, supervision, compensation, transfers), MH-3732 (membership, licences, advertising, registers); search MH-3733.
