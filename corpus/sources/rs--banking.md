# Sources: Republika Srpska: decisions of the Banking Agency on bank restructuring, customers, reports, ICT, the ombudsman, risks and supervision; laws on microcredit, leasing, factoring, savings organisations and the development bank; foreign exchange

Part of `corpus/sources/rs.md`, which names the other parts. The law on banks, the Agency's law and the other decisions
of the Banking Agency are in `corpus/sources/rs--finance.md`.

## Banking Agency: decisions on bank restructuring (MH-3133)

The Agency lists its restructuring acts at <https://abrs.ba/restrukturiranje-banaka/> (WordPress category 176, 29 files,
read 2027-01-01). Recipe: `scripts/corpus/rs_bank_restructuring.py` (`--offline` rebuilds from `raw/`, `--only KEY` one act).
abrs.ba refuses connections now and then; a retry works. The texts are the Agency's PDFs; they were not compared with
the gazette pages.

| Act (`corpus/rs/…`) | Gazette | Basis in Zakon o bankama RS | Status |
|---|---|---|---|
| `odluka-o-mjerama-zastite-drugih-ugovornih-strana` (УО-368/18) | 20/18 | čl. 258 st. 7 | **Ingested** |
| `odluka-o-prodaji-akcija-imovine-prava-i-obaveza-banke-u-restrukturiranju` (УО-370/18) | 20/18 | čl. 241 | **Ingested** |
| `odluka-o-banci-za-posebne-namjene` (УО-371/18) | 20/18, 96/25 | čl. 243, 245 | **Ingested**, 96/25 applied |
| `odluka-o-davanju-saglasnosti-i-odobrenja-drustvu-za-upravljanje-imovinom` (УО-372/18) | 20/18 | čl. 247 | **Ingested** |
| `odluka-o-procjeni-mogucnosti-restrukturiranja-banke-i-bankarske-grupe` (УО-374/18) | 20/18, 106/25 | čl. 227 st. 5 | **Ingested**, 106/25 applied |
| `odluka-o-planovima-reorganizacije-poslovanja-banke` (УО-375/18) | 20/18 | čl. 254 | **Ingested** |
| `odluka-o-uslovima-i-nacinu-vrsenja-nezavisne-procjene-vrijednosti-…` (УО-376/18) | 20/18, 96/25 | čl. 232, 257 | **Ingested**, 96/25 applied |
| `odluka-o-uslovima-kada-se-banka-smatra-nesolventnom` (УО-378/18) | 20/18 | čl. 272 | **Ingested** |
| `odluka-o-minimalnim-zahtjevima-za-kapital-i-prihvatljive-obaveze` (MREL, УО-410/23) | 19/23, 106/25 | čl. 250 st. 5 | **Ingested**; 19/23 is a scan, transcribed by hand; 106/25 applied |
| `odluka-o-podacima-i-informacijama-koje-se-dostavljaju-…` (УО-442/23) | 68/23 | čl. 225 st. 3 | **Ingested**; a scan, transcribed by hand; forms not ingested |
| `odluka-o-postupku-i-nacinu-vrsenja-otpisa-i-konverzije-…` (УО-220/25) | 106/25 | čl. 230, 249 | **Ingested** |
| `odluka-o-nacinu-sprovodjenja-kontrole-i-nalaganja-mjera-…` (УО-221/25) | 106/25 | Agency's law | **Ingested** |

**Replaced, not ingested**: the write-down decision УО-369/18 (20/18); the earlier MREL decision (20/18); the data decisions
51/19 and 120/21; the control decisions 62/21, 15/22 and 84/24.

**In force but not ingested**: `Упутство за електронско достављање података из области реструктурирања банака` (Д-11/19,
60/19), a director's instruction on file formats and XML, without articles. Two more files only repeal instructions: the
one of 19/23 (repeals the MREL instruction 33/22) and the director's decision Д-3/26 (15/26, 23. 2. 2026; repeals the reporting
instruction Д-19/23, 76/23).

**Guidelines and working papers, not ingested**: guidance under the Agency's general powers, binding nobody by itself and not in the gazette's
tables of contents. Operational guidelines on contingency plans for financial market infrastructure and on continuity of
business in restructuring (both 2 July 2026), on management information systems (17 June 2025, with a workbook), on the
bail-in manual (20 June 2024, with a workbook of minimum data); `Очекивања од банака у планирању реструктурирања –
Смјернице` (9 April 2024); the form БРС-РЕС-АБРС (5 September 2023).

**`Инструкција за попуњавање извјештаја`** (posted 3 March 2026, 45 pages on 21 forms, with a zip of annexes) is a separate
case: it cites čl. 5 st. 2 of decision 68/23 as its basis and prescribes how banks report, after Д-3/26 ended the
instruction published in 76/23. No gazette number is on it and none was found. Not ingested (form-filling rules); whether
it binds without publication is a question for the candidate search.

**Amendments**: the tables of contents of Službeni glasnik RS 2018–2026 (`gazette_toc.py --gazette rs`) show 96/25 and 106/25 as
the only acts amending the decisions of 20/18 and 19/23. Not conclusive, because the contents could not be read: 55/18, 110/18,
113/20, 3/21, 116/22, 74/24, 104/24. The index files the decisions of 19/23 and 120/21 under "Влада РС" and those of 20/18 under
"АГЕНЦИЈЕ", so a search by `--body "AGENCIJA ZA BANKARSTVO"` misses them: search by title. The gazette also lists a
decision opening the restructuring of Sberbank a.d. Banja Luka (19/22), an individual act that is not on the page.

**Leads seen while reading** (for the candidate search; none examined):

- MREL čl. 3 st. 9 still cites "члан 2. став 3", the paragraph 106/25 deleted; the present st. 3 is about something else.
- 96/25 cites the amendment of the law on banks as 65/24; the corpus has it as 63/24.
- Decision 68/23 čl. 2 st. 8 relies on an instruction that no longer applies (see the Инструкција above).

- Two references that cannot be right are linter entries: the decision on the asset management company čl. 3 st. 4 cites st. 1
  tač. 1 where the conditions are in st. 2, and the counterparties decision čl. 5 st. 5 cites čl. 3 st. 6, which does not exist.

Follow-ups: norm extraction MH-3414, candidate search MH-3415. The deposit insurance law these acts touch is not in the corpus yet (ingest: MH-3129).

**Technique**: `g4.py` cannot decode page 3 of the MREL scan ("bad Huffman code"); a pdf.js rendering reads it. The text
layer of 106/25 scatters the MREL formulas; they are written on one line each in the edit list.

## Decisions on customers, reports, ICT, the ombudsman and the Investment-Development Bank (MH-3130)

Found on 2026-12-31 through `https://abrs.ba/wp-json/wp/v2/posts?categories=<id>`: 66 customers, 65 reports of banks, 67 licence and
register, 72 information technology, 64 other (Investment-Development Bank, IRB); the ombudsman's acts are on `https://abrs.ba/akti/`.
Files under `https://abrs.ba/wp-content/uploads/`, recipe `scripts/corpus/rs_banking_customers.py`. Scans were read from pdf.js
renderings; the transcriptions are `scripts/corpus/transcribed/rs-abrs-*.txt`. None was compared with the gazette, whose texts are not free.

| Act | Gazette (date of the first issue) | File | Status |
|---|---|---|---|
| Одлука о условима и начину остваривања заштите права клијента и поступања банке по приговору клијента | 4/18, 1/23 (2018-01-17) | `2023/10/OdlPrigKlijenata.pdf` + `2023/10/Izm1OdlPostupanjuBankePrigovor.pdf` | **Ingested** (10 (+ preamble)): Zakon o bankama RS čl. 125, 162; 1/23 (a one-page scan, transcribed) applied by `amend.py` (2 edits): **not an official consolidated text** |
| Одлука о јединственом начину обрачуна и исказивања ефективне каматне стопе на кредите и депозите | 75/17 (2017-08-10) | `2023/10/OdlJedNacObrIskEKSKredDep.pdf` | **Ingested** (13 (+ preamble)): Zakon o bankama RS čl. 144; replaced 15/12; the Agency's instruction not ingested |
| Одлука о условима пријевремене отплате кредита физичких лица који нису намијењени њиховој пословној или другој комерцијалној дјелатности | 74/17 (2017-08-07) | `2023/10/OdlUslPrijevrOtplKredFizLicaZaNekomercAkt.pdf` | **Ingested** (9 (+ preamble)): Zakon o bankama RS čl. 151; replaced 15/12 |
| Одлука о евиденцији банака | 74/17 (2017-08-07) | `2023/10/OdlEvidBanaka.pdf` | **Ingested** (8 (+ preamble)): Zakon o bankama RS čl. 27; text layer |
| Одлука о изјави о имовинском стању чланова управе и надзорног одбора банке | 116/17, 62/21 (2017-12-25) | `2023/10/OdlImovStanjuClanUpraveNO.pdf` + `2023/10/IzmOdlIzjavaImovinStanju.pdf` | **Ingested** (6 (+ preamble)): Zakon o bankama RS čl. 75; 62/21 (a scan, transcribed) applied (2 edits): **not an official consolidated text**; the form not ingested |
| Одлука о облику и садржају извјештаја које банке достављају Агенцији за банкарство Републике Српске | 120/21, 74/22 (2021-12-30) | `2023/10/OdlOblSadrIzvjestajaBanaka.pdf` + `2023/10/Izm1OdlOblSadrIzvjestajaBanakaN.pdf` | **Ingested** (4 (+ preamble)): Zakon o bankama RS čl. 179; a 4-page scan, transcribed; 74/22 (a scan, transcribed) applied (3 edits): **not an official consolidated text**; replaced 116/17, 109/19, 73/21; forms not ingested |
| Одлука о садржају, роковима и начину достављања података о међубанкарским накнадама | 74/22 (2022-08-05) | `2023/10/OdlDostPodOMedjubankNaknadama.pdf` | **Ingested** (3 (+ preamble)): law on interbank fees 38/22 čl. 5; a scan, transcribed; form НАК-1 not ingested |
| Одлука о утврђивању листе најрепрезентативнијих услуга повезаних са платним рачуном | 74/22 (2022-08-05) | `2023/10/OdlUtvrdjListeNajreprezUslugaPovSaPlatniRacunom.pdf` | **Ingested** (7 (+ preamble, Prilog 1)): Zakon o unutrašnjem platnom prometu čl. 7a; a scan, transcribed; Прилог 1, the list of ten services, is the entry 'Prilog 1' |
| Одлука о утврђивању садржаја информативног прегледа услуга и накнада повезаних са платним рачуном | 74/22 (2022-08-05) | `2023/10/OdlUtvrdjInformPreglUslNaknPovSaPlatRacunom.pdf` | **Ingested** (7 (+ preamble)): Zakon o unutrašnjem platnom prometu čl. 7b, 7g; a scan, transcribed; Прилог 1 (form) not ingested |
| Одлука о утврђивању форме и садржаја извјештаја о накнадама за услуге повезане са платним рачуном | 74/22 (2022-08-05) | `2023/10/OdlSadrzajFormaIzvjNaknPovSaPlatnimRacunom.pdf` | **Ingested** (5 (+ preamble)): Zakon o unutrašnjem platnom prometu čl. 7v; a scan, transcribed; Прилог 1 (form) not ingested |
| Правила поступања Омбудсмана за банкарски систем Републике Српске по обавјештењу или приговору корисника финансијских услуга | 76/17 (2017-08-14) | `2023/11/PravilaZaPostOmb.pdf` | **Ingested** (27 (+ preamble, Obrazac)): Zakon o Agenciji za bankarstvo RS čl. 16; replaced 111/11; the form for mediation is the entry 'Obrazac' |
| Правилник о Омбудсману за банкарски систем Републике Српске | 52/26 (2026-06-10) | `2026/06/PravilnikOmbBankSistRS08062026n.pdf` | **Ingested** (12 (+ preamble)): Zakon o Agenciji za bankarstvo RS čl. 15, 20; a 3-page scan, transcribed; replaced the rulebook УО 209/16 |
| Одлука о управљању информационим системом и ризицима информационе и комуникационе технологије у банци | 42/25 (2025-05-20) | `2025/05/OdlUprInfSistBanke13052025.pdf` | **Ingested** (54 (+ preamble)): Zakon o Agenciji za bankarstvo RS; applied from 1. 4. 2026, replacing 116/17; the Agency's instructions not ingested |
| Одлука о начину провођења надзора над обављањем дјелатности примања новчаних депозита и обављања платног промета Инвестиционо-развојне банке Републике Српске | 43/25 (2025-05-23) | `2025/05/OdlNacinProvodjenjaNadzoraIRB23052025.pdf` | **Ingested** (16 (+ preamble)): Zakon o Investiciono-razvojnoj banci RS čl. 20; text layer |
| Одлука о издавању сагласности/дозволе Инвестиционо-развојној банци Републике Српске за обављање платног промета и примање новчаних депозита | 43/25 (2025-05-23) | `2025/05/OdlZaIzdavanjeSaglIRB23052025.pdf` | **Ingested** (2 (+ preamble)): Zakon o Investiciono-razvojnoj banci RS čl. 11a, 20; a 2-page scan, transcribed |

Amendments: every table of contents of the gazette from 2002 to 2026 was read for acts of the Agency (`gazette_toc.py --gazette rs`; 2017 to 2026 also by title, whatever body the
list names).
Issues that list no act and could not be settled, from 2017: 2018: 55, 110; 2020: 113; 2021: 3; 2022: 116; 2024: 74, 104. No amending
act besides 1/23, 62/21 and 74/22 was found, to the last issue of 2026 (126/26, 30. 12. 2026).

Left out, with the reason:

- **Instructions**, which are not decisions: for the effective interest rate (`2023/10/UputEKSBanke.pdf`), for reports on information
  systems (20/21) and the five of 30. 10. 2025 under čl. 53 of the ICT decision (`2025/10/D19_…` to `D23_….pdf`).
- **Forms**: the Excel workbooks of the reports, НАК-1, НПС 1, the layouts of the fee overview and the fee report (Прилог 1 of each), the
  statement of assets (`2026/12/Izjava_o_imovinskom_stanju_organa_banke.pdf`).
- **Repealed**: complaints 58/10; the ombudsman's rulebook УО 209/16 (51/16, 22. 6. 2016; `2023/11/PravilnikOmbBankSistRS.pdf`); reports of organisational parts of FBiH and Brčko banks 75/17, repealed by УО-284/21.
- **Appointments** of the ombudsman (2021; 21. 7. 2026): acts on a person.
- Complaints against microcredit organisations (58/10, 1/23) belong to the acts on microcredit, not read here.

For the search: the ombudsman's rules 76/17 čl. 3 let a user turn to the ombudsman when the provider has not answered within 30 days;
since 1/23 a bank has 15 days (4/18 čl. 6 st. 7). The ombudsman's rules were not changed.

## Microcredit, leasing, factoring, savings and credit organisations, Investment-Development Bank (MH-3151)

Five laws built by `scripts/corpus/rs_nonbank_finance.py` (`--offline` rebuilds from `raw/`, `--only SLUG` one act). Read on 2027-01-01. All addresses are in `scripts/corpus/rs_nonbank_finance.json`.

| Law | Gazette | Text read | Second copy |
|---|---|---|---|
| Zakon o mikrokreditnim organizacijama | 64/06 (7. 7. 2006) | National Assembly, RTF in Latin letters (both pages link it) | Banking Agency's PDF: the same words |
| izmjene i dopune | 116/11 (23. 11. 2011) | **only** in the Agency's PDF, after the base law | none |
| izmjena i dopune | 67/26 (21. 7. 2026) | National Assembly, Cyrillic | its Latin file: the same words |
| Zakon o lizingu | 70/07 (8. 8. 2007) | National Assembly, Cyrillic (the Latin page answers 404) | Agency's PDF: the same words |
| izmjene i dopune | 116/11 | **only** in the Agency's PDF, after the base law | none |
| Zakon o faktoringu | 123/20 (14. 12. 2020) | National Assembly, Cyrillic; the file is named 'Prijedlog zakona' | its Latin file: the same words |
| ispravka | 26/21 (26. 3. 2021) | gazette page posted by the Securities Commission, transcribed | none |
| Zakon o štedno-kreditnim organizacijama | 93/06 (26. 9. 2006) | National Assembly, Cyrillic | its Latin file and the Agency's `Zakon_o_SKO.pdf`: the same words |
| Zakon o Investiciono-razvojnoj banci | 56/06 (14. 6. 2006) | National Assembly, Cyrillic Word file without article headings | its Latin file: the same words |
| izmjene i dopune | 28/13 | National Assembly: printed on the page itself, no file | the Latin page |
| izmjene i dopune | 63/24 (16. 7. 2024), 67/26 | National Assembly, Cyrillic | its Latin files: the same words |

- **Not compared with the gazette**: no gazette page was found, except of the factoring law (below). The second copies above come from the same adopted texts, so they show slips of a file, not changes the gazette made.
- **National Assembly's search** (`?combine=`): some titles mix Cyrillic 'е' into Latin words ('mikrokrеditnim', 'Invеsticiono'), so a Latin word finds nothing. Search by a part without 'e' (`mikrokr`, `razvojn`) and on the
  Cyrillic list (`/ci/`, `лизинг`). Neither amending law of 116/11 is there: the searches and the pages of the list for 2011 and early 2012 (42 to 45) do not show them.
- **Banking Agency**: the page <https://abrs.ba/zakoni/> loads its list by script. Its files `wp-content/uploads/2023/10/Zakon_o_lizingu.pdf` and `Zakon_o_SKO.pdf` answer; `Zakon_o_MKO.pdf` answers 404 there and was read at the
  same path on the Agency's second host, `develop.abrs.ba`, which search engines list. Look there again if the recipe's download fails; the original is in no other place we know.
- **Wayback Machine** (the Ministry of Finance's gazette pages on vladars.net): it refused the list of files with 429 ('suspected abusive bot traffic') on every try, so whether it holds gazette pages of these laws is **not known**. Worth one
  query when it answers again: `mf/Documents/`, names with 116-11, 64-06, 70-07, 123-20. vladars.rs timed out. irbrs.org links no laws on its home page.
- **Securities Commission** (<https://secrs.gov.ba/Regulativa/Regulativa.aspx?id=1>, its laws with gazette numbers and files): the gazette pages of 123/20 and of the correction 26/21, found through the act lists; the inventory did
  not have the correction. Both draw Cyrillic letters as outlines (`outline_text.py` stops on this file's way of writing the page), so 26/21 was transcribed by hand and of 123/20 only the numbers were compared: no difference.
- **Amendment check**: act lists of Službeni glasnik Republike Srpske 2006 to 2026 (to 126/26; `gazette_toc.py`, patterns MIKROKREDIT, LIZING, FAKTORING, STEDNO, RAZVOJN…BAN, INVESTICIONO). They show the laws of the table and 26/21, listed under the
  Union of Municipalities and Towns, and nothing else. Not conclusive: 2006/048, 055, 080, 089, 096, 114; 2007/021, 025, 033; 2008/050, 058, 082, 109, 119; 2010/045, 048, 051, 130; 2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110;
  2020/113; 2021/003; 2022/116; 2024/074, 104. Constitutional Court decisions are listed without the act's name.

Follow-ups: norm extraction MH-3449, candidate search MH-3450. The Agency's bylaws under these laws: MH-3488 (microcredit), MH-3489 (leasing, savings organisations).

## Foreign exchange: the law and its by-laws (MH-3147)

Read on 2027-01-01. Recipe: `scripts/corpus/rs_foreign_exchange.py` (`--offline`, `--only KEY`), notes of the acts in
`rs_foreign_exchange_notes.py`.

| Act (`corpus/rs/…`) | Gazette | Source | Status |
|---|---|---|---|
| `zakon-o-deviznom-poslovanju` | 96/03, 123/06, 92/09, 20/14, 20/18, 107/24 | National Assembly | **Ingested in part** (48 of the law's articles, 5 of them deleted) |
| `uredba-o-fizickom-prenosu-gotovine` | 20/26 (10. 3. 2026) | Tax Administration, `…/2026/03/Uredba-o-fizickom-prenosu-gotovine.pdf` (text layer) | **Ingested**, without the forms |
| `uredba-o-uslovima-za-otvaranje-deviznog-racuna-u-inostranstvu` | 92/15, 66/16, 29/21, 25/22 | the same, `…/2025/07/`: `1-.pdf`, `2-1.pdf`, `3-1.pdf`, `4.pdf` (scans) | **Ingested**, amendments applied |
| `odluka-o-placanju-i-naplati-u-efektivnom-stranom-novcu-…` | 46/15 (12. 6. 2015) | the same, `…/2025/07/Scan23072025.pdf` (scan) | **Ingested** |
| `pravilnik-o-izvjestavanju-o-kreditnim-poslovima-sa-inostranstvom` | 5/26 (22. 1. 2026) | the same, `…/2026/01/Scan29012026.pdf` (scan) | **Ingested**, without the forms |

**A source for gazette pages**: the RS Tax Administration, which controls foreign exchange dealings since 107/24, posts the gazette pages of the
by-laws at <https://poreskaupravars.org/propisi-o-deviznom-poslovanju-2/> (files under `/wp-content/uploads/`). It posts the law nowhere.

**The law: what was found.** <https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=deviznom> has the five amending laws
(123/06 and 92/09 as web pages, the others as zips), not the law of 2003. The Government's bill that became 107/24 (`/la/akti/zakoni-u-proceduri/`,
`pr_zak_o_izmj_i_dop_zak_o_deviznom_posl.zip`) has an annex with every article the bill changed, printed whole with the changes in it. The
annex and the articles the amending laws write whole give 43 articles in force.

**The law: unavailable.** Čl. 1, 5, 6, 8, 12, 17, 20–23, 25–32, 34–39, 42, 43, 47, 49, 52, 55, 56 and 61–66. Searched for 96/03 or an official
consolidated text:

- the National Assembly's lists of adopted laws and of bills, and the draft of 2024 (`nc_zakon_o_izmj_i_dop_zakona_o_deviznom_poslovanju_0.zip`, the same annex);
- the Ministry of Finance on `vladars.rs` and `vladars.net` (search engines show an unofficial consolidated text and the gazette page `…/DeviznoPoslovanje/PublishingImages/Pages/Obavljanje_mjenjackih_poslova/96-03.pdf`): no answer from this host nor from the web fetch tool, six addresses;
- the Wayback Machine (429 on four tries) and Common Crawl (no answer): not repeated;
- the Tax Administration's and the Banking Agency's pages of laws and by-laws, the gazette's own site, and ten web searches by title, number and words of
  the law: only copies of law offices and commercial databases, which are not sources here.

To try again: the two Ministry addresses, when `vladars.rs` answers.

**Repealed, not ingested** (gazette pages on the same site, `…/2025/07/`): the decree on carrying foreign cash, KM, cheques and securities 16/05
(`2005-1.pdf`), 15/07 (`2.pdf`), 46/17 (`3.pdf`), replaced by 20/26 čl. 14, which the issue did not know; the rulebook on credit reports 84/14
(`1-1.pdf`), 42/18 (`2-3.pdf`), replaced by 5/26 čl. 12; the decision on exchange offices 7/04 (`1.pdf`), 112/09 (`2-2.pdf`), 33/14 (`3-2.pdf`), whose
place the Agency's decision 113/25 took when čl. 33a changed (12. 12. 2025). No text repealing 7/04 was seen.

**Not found as text**: the decision on set-off, assignment and pledge of claims in concession projects 32/12 and the decision 33/14 that
repealed the general one on set-off; the rulebook on supervision of foreign exchange dealings 28/04, 95/07. Only their titles are known, from
the gazette's tables of contents. No act under čl. 7 st. 9, 19 st. 10 or 19g st. 3 is listed there.

**Other bodies' acts**: the Banking Agency's decisions on exchange offices (113/25 with 92/26, 18/26, tariff 9/26) are in `corpus/sources/rs--electronic-money-and-exchange-offices.md`. The Council of
Ministers' decision on permits for taking funds out of BiH 22/98 and its amendment 48/25, which the Tax Administration also posts
(`…/2025/07/BiH-1.pdf`, `BiH-2.pdf`, `…/2025/11/SLUZBENI-GLASNIK-BIH-izmjena-odluke-o-iznosenju-sredstava.pdf`), are state acts: parked.

**Amendments**: the tables of contents of Službeni glasnik RS 2003–2026 (`gazette_toc.py --gazette rs`) list no act amending 20/26, 46/15 or 5/26 and
none on 92/15 after 25/22. Issues whose contents could not be read are not covered.

**Leads seen while reading** (for the candidate search; none examined):

- Decision 46/15 tač. XVI fines cash payments against it 5,000 to 10,000 KM; the law's čl. 60a tač. 2 fines cash used against the
  Government's rules 5,000 to 20,000 KM. The same for the responsible person (1,500 to 3,000 against 2,500 to 10,000) and the entrepreneur.
- Decree 92/15 čl. 7 st. 2 and decision 46/15 tač. XV name the Republički devizni inspektorat; the law gives control to the Tax Administration.
- Decree 20/26 čl. 3 makes 10,000 EUR or more declarable, čl. 10 lets a non-resident take out up to 10,000 EUR; the forms threaten
  sanctions for an incomplete declaration, as čl. 60 tač. 42 of the law does.
- The law's čl. 60 has no tač. 38, tač. 22 fines only čl. 19g st. 2, and čl. 60a tač. 2 speaks of foreign cash, while čl. 3 st. 2 now also covers KM.
- Rulebook 5/26 čl. 4 cites 'član 2. stav 1. tačka 14)' of the law, which has no paragraphs there.
- The law's čl. 2 tač. 1 counts residents of all of BiH, the decree 20/26 čl. 5 gives the permit to residents living in RS.

Follow-ups: norm extraction MH-3451, candidate search MH-3452.

**Technique**: the scans have no text layer; pdf.js decodes their JBIG2 and JPEG images, which were then written out as PNG strips and read.

## Decisions on risks, capital assessment, supervision and groups (MH-3158)

Found on 2027-01-01 through `https://abrs.ba/wp-json/wp/v2/posts?categories=<id>`: 60 capital, 61 risks, 64 supervision. Files under
`https://abrs.ba/wp-content/uploads/`; recipe `scripts/corpus/rs_banking_risks.py` (`--only KEY` one act, keys in the table). Scans and
formulas were read from pdf.js renderings. The gazette's texts are not free, so none was compared with it.

| Act | Gazette (date of the first issue) | File | Status |
|---|---|---|---|
| `fx` Одлука о минималним стандардима за управљање девизним ризиком банака | 96/25 (2025-11-07) | `2025/11/UO203OdlMinStandUprDevRiz04112025.pdf` | **Ingested** (5 (+ preamble)): Zakon o bankama RS čl. 89, 90; replaced 12/03 … 56/20 |
| `irrbb` Одлука о управљању каматним ризиком у банкарској књизи | 6/24, 96/25 (2024-01-23) | `2024/01/OdlUprKamRizN.pdf` + `2025/11/UO205Izm1OdlUprKamRizN04112025.pdf` | **Ingested** (21 (+ preamble)): Zakon o bankama RS čl. 89, 90; 96/25 applied by `amend.py` (1 edit): **not an official consolidated text**; applied from 30. 6. 2025, replacing 75/17; the instruction and forms not ingested |
| `ilaap` Одлука о поступку интерне процјене адекватности ликвидности у банци | 48/19, 117/22, 106/25 (2019-06-12) | `2023/10/OdlInternaProcjenaAdekvLikvidnosti.pdf` + `2023/10/OdlukaDopunaOdlukeILAAP.pdf` + `2025/12/UO228Izm2OdlInternaProcjenaAdekvLikvidnosti03122025.pdf` | **Ingested** (17 (+ preamble, Prilog 1)): Zakon o bankama RS čl. 100; 117/22 (a scan, transcribed), 106/25 applied by `amend.py` (4 edits): **not an official consolidated text**; one page of the PDF a scan, transcribed; the report's content is the entry 'Prilog 1' |
| `icaap` Одлука о поступку интерне процјене адекватности капитала у банкама | 127/20, 106/25 (2020-12-24) | `2023/10/OdlIntProcjAdekvKap-1.pdf` + `2025/12/UO226Izm1OdlIntProcjAdekvKap03122025.pdf` | **Ingested** (19 (+ preamble)): Zakon o bankama RS čl. 100; 106/25 applied by `amend.py` (3 edits): **not an official consolidated text**; forms not ingested |
| `outsourcing` Одлука о управљању екстернализацијом | 114/20, 26/22 (2020-11-16) | `2023/10/OdlukaUprEksternalizacijom.pdf` + `2023/10/Izm1OdlukaUprEksternalizacijom.pdf` | **Ingested** (18 (+ preamble)): Zakon o bankama RS čl. 114; 26/22 (a scan, transcribed) applied by `amend.py` (2 edits): **not an official consolidated text**; one page of the PDF a scan, transcribed; replaced 75/17 |
| `long-term-loans` Одлука о укључивању посебних услова за уговарање дугорочних ненамјенских и замјенских кредита физичким лицима у систем управљања ризицима у банци | 101/17, 120/21, 6/24 (2017-11-06) | `2023/10/OdlUslovUgovarNenamjZamjDugKredFLRiz.pdf` + `2023/10/Izm1OdlUslovUgovarNenamjZamjDugKredFLRiz.pdf` + `2024/01/Izm2OdlUslovUgovarNenamjZamjDugKredFLRiz.pdf` | **Ingested** (5 (+ preamble)): Zakon o bankama RS čl. 89 st. 3; 120/21 (a scan, transcribed), 6/24 applied by `amend.py` (4 edits): **not an official consolidated text**; 120/21 deletes čl. 4 and renumbers; form НЗК fell away with it |
| `osii` Одлука о заштитном слоју капитала за системски значајне банке | 109/24 (2024-12-17) | `2024/12/OdlZastSlojKapitalaZaSistemskiZnacajneBanke.pdf` | **Ingested** (5 (+ preamble)): Zakon o bankama RS čl. 37, 187; applied from 30. 6. 2025; the formula written on one line |
| `osii-method` Одлука о методологији за утврђивање системски значајних банака и заштитног слоја капитала за системски значајне банке | 109/24 (2024-12-17) | `2024/12/MetodologijaZastSlojKapitalaZaSistemskiZnacajneBanke.pdf` | **Ingested** (5 (+ preamble)): Zakon o bankama RS čl. 37, 187; applied from 30. 6. 2025; two tables a row per line, the formula on one line |
| `systemic-risk` Одлука о заштитном слоју капитала за системски ризик | 6/24 (2024-01-23) | `2024/01/OdlZastSlojKapitalaZaSistemskiRizik.pdf` | **Ingested** (7 (+ preamble)): Zakon o bankama RS čl. 37; applied from 30. 6. 2024; the formula written on one line |
| `systemic-rate` Одлука о стопи и начину одржавања заштитног слоја капитала за структурни системски ризик | 45/24 (2024-05-28) | `2024/05/OdlStopaNacinOdrzavanjaZastSlojaKapZaSistRizik21052024.pdf` | **Ingested** (5 (+ preamble)): Zakon o bankama RS čl. 37; applied from 30. 6. 2024; its table a row per line |
| `capital-reports` Одлука о извјештавању о адекватности капитала банке | 116/17, 48/19, 45/24 (2017-12-25) | `2023/10/OdlIzvAdekvKap.pdf` + `2023/10/Izm1OdlIzvAdekvKap.pdf` + `2024/05/Izm2OdlIzvAdekvKap21052024.pdf` | **Ingested** (10 (+ preamble)): Zakon o bankama RS čl. 179; 48/19 (a scan, transcribed), 45/24 applied by `amend.py` (9 edits): **not an official consolidated text**; forms and filling-in instruction not ingested |
| `reserves` Одлука о условима за укључење формираних резерви за кредитне губитке у редовни основни капитал банке | 117/18 (2018-12-19) | `2024/02/Odluk%D0%B0UslUkljFormRKGuRedOsnKap.pdf` | **Ingested** (3 (+ preamble)): Zakon o Agenciji za bankarstvo RS; cites decisions replaced since, never repealed by name |
| `group` Одлука о захтјевима на консолидованој основи за банкарску групу | 106/25 (2025-12-05) | `2025/12/UO229OdlZahtjKonsolidOsnZaBankGrupu03122025.pdf` | **Ingested** (23 (+ preamble)): Zakon o bankama RS čl. 219; Прилог 1 (forms) not ingested |
| `placements` Одлука о купопродаји пласмана банака | 89/17, 96/25 (2017-09-27) | `2023/10/OdlKupoprodPlasmana.pdf` + `2025/11/UO214Izm1OdlKupoprodPlasmana04112025.pdf` | **Ingested** (15 (+ preamble)): Zakon o bankama RS čl. 116, 118; 96/25 (a scan, transcribed) applied by `amend.py` (7 edits): **not an official consolidated text** |
| `audit` Одлука о обављању спољне ревизије у банкама | 116/17, 117/18, 109/24 (2017-12-25) | `2023/10/OdlObavljSpoljneRevizijeBanka.pdf` + `2023/12/Izm1OdlObavljSpoljneRevizijeBanka.pdf` + `2024/12/Izm2OdlObavljSpoljneRevizijeBanka.pdf` | **Ingested** (15 (+ preamble)): Zakon o bankama RS čl. 170, 172, 175, 178; 117/18, 109/24 applied by `amend.py` (8 edits): **not an official consolidated text**; the instruction on information systems (100/19) not ingested |
| `disclosure` Одлука о објављивању података и информација банке | 89/17 (2017-09-27) | `2023/10/OdlObjPodInfBan.pdf` | **Ingested** (16 (+ preamble)): Zakon o bankama RS čl. 180; the instruction on forms not ingested |
| `recovery` Одлука о плановима опоравка банке и банкарске групе | 116/17, 26/22, 35/23 (2017-12-25) | `2023/10/OdlPlanOporavkaBankeBankGrupe.pdf` + `2023/10/Izm1OdlPlanOporavkaBankeBankGrupe.pdf` + `2023/10/Izm2OdlPlanOporavkaBankeBankGrupe.pdf` | **Ingested** (21 (+ preamble, Prilog 1)): Zakon o bankama RS čl. 101–105; 26/22 (a scan, transcribed), 35/23 (a scan, transcribed) applied by `amend.py` (21 edits): **not an official consolidated text**; Прилог 1 in the table of 26/22 is the entry 'Prilog 1'; Прилози 2–5 (empty forms) not ingested |
| `advisers` Одлука о условима именовања и обављања послова савјетника у банци | 117/17, 96/25 (2017-12-27) | `2023/10/OdlUslImenSavjBanke.pdf` + `2025/11/UO202Izm1OdlUslImenSavjBanke04112025.pdf` | **Ingested** (10 (+ preamble)): Zakon o bankama RS čl. 205; 96/25 applied by `amend.py` (2 edits): **not an official consolidated text** |
| `temporary-administration` Одлука о условима увођења и обављања привремене управе у банци | 117/17 (2017-12-27) | `2023/10/OdlUslUvodjPU.pdf` | **Ingested** (17 (+ preamble)): Zakon o bankama RS čl. 210 |
| `liquidation` Одлука о поступку утврђивања потраживања и расподјеле имовине и утврђивања и извршавања обавеза банке у поступку ликвидације | 116/17 (2017-12-25) | `2023/10/OdlPostRaspImovObavBanLikv.pdf` | **Ingested** (9 (+ preamble)): Zakon o bankama RS čl. 267 |
| `tariff` Одлука о јединственој тарифи по којој се наплаћују накнаде од банака за обављање послова Агенције за банкарство Републике Српске | 9/26 (2026-02-06) | `2026/02/UO241OdlJedTarifeBan25122025.pdf` | **Ingested** (5 (+ preamble)): Zakon o Agenciji za bankarstvo RS; a scan, transcribed; replaced 73/21, 104/23 |

**Not read yet, filed as a further ingest (MH-3457)**, because of their size: liquidity risk 62/21 (about 160,000 characters, formulas; a
correction, 117/22 and 103/26), supervisory review and evaluation (SREP) 103/21 (6/24, 115/24, 106/25, 18/26), documentation of
credit activities 101/23 (a scan; 96/25, 18/26). The Agency's temporary measures on exposures (five files) and on the risk of
rising interest rates are in category 62, customers; they are in that issue too.

**Already in the corpus** and on the same pages: capital 6/24, large exposures 106/25, governance, credit risk 50/26, connected persons 109/24,
money laundering 22/24, supervision 96/25, licences (all `rs--finance.md`); the two decisions on the Investment-Development Bank (above).

Left out, with the reason:

- **Repealed**: interest rate risk 75/17 (`2023/10/OdlUprKamRiz.pdf`), capital 74/17 with its five amendments. The decision of 103/21 that only
  repeals the criteria for the internal ranking of banks (12/03).
- **Instructions, filling-in rules and forms**: on interest rate risk (57/24 and 5. 2. 2026), capital, software valuation and profit (37/24), NSFR, LCR,
  ICAAP, disclosure, the audit of information systems (100/19); the Excel workbooks; Прилози 2–5 of the recovery decision.
- **Guidelines and explanations**: climate risk (12. 12. 2023), the explanation of the systemic risk buffer (24. 1. 2024).

Amendments: the tables of contents of 2017 to 2026 (`gazette_toc.py --gazette rs`, titles on banks, risk, capital and outsourcing) list only the
amending acts in the table. Issues that could not be settled are the same as above (MH-3130).

Leads seen while ingesting (for the candidate search; none examined):

- Buffer rate for the structural systemic risk (45/24 čl. 3 st. 6): the table covers "below" and "above" 5% and 65%, not exactly 5% or 65%.
- `reserves` (117/18) still cites the capital decision 74/17 and the credit risk decision 49/13, both replaced.
- `capital-reports`: 48/19 gives the form for ownership securities the code of the form for debt securities (ТР-СП-РПДХОВ); the act had РПВХОВ.
- `recovery` čl. 1 st. 5 (26/22) lets a bank without critical functions revise its plan every two years; the law on banks čl. 101 st. 4 says at
  least once a year, and st. 2 lets the Agency prescribe less frequent updating for some banks.
- `tariff` čl. 3: "0,18 промила (један од хиљаду)", a rate and words that do not agree.
- `audit` and `disclosure`: deadlines for the audit report and its publication, next to those of the law on banks and of the accounting law.

Follow-ups: norm extraction MH-3455 (risks and capital) and MH-3456 (supervision and groups), candidate search MH-3458, further ingest MH-3457.
