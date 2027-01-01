# Sources: Bosnia and Herzegovina (state): taxes, banking, companies, procurement and concessions

Part of `corpus/sources/state.md`, which names the other parts; moved here word for word. The Central Bank decisions 64/18, 22/21,
which MH-118 below left out, were ingested by MH-3134: `corpus/sources/state--banking.md`.

## Tax laws (MH-73)

| Legal order | Act | Source | Status |
|---|---|---|---|
| state | Zakon o porezu na dodatu vrijednost (9/05 … 20/25) | parlament.ba unofficial consolidated text, april 2025 (`lawId=1228`; earlier versions 1213, 1162) | **Ingested**; compared with 46/23, 80/23, 20/25 and corrected in čl. 5, 57, 67 (`meta.json` notes) |
| state | Zakon o akcizama u Bosni i Hercegovini (49/09 … 50/22) | parlament.ba, august 2022 (`lawId=1186`; earlier 1163) | **Ingested** |
| state | Zakon o postupku prinudne naplate indirektnih poreza (89/05, 62/11) | parlament.ba, oktobar 2016 (`lawId=1120`) | **Ingested** |
| state | Zakon o postupku indirektnog oporezivanja (89/05, 100/13) | Indirect Taxation Authority (UIO) | **Ingested**, 100/13 applied |
| state | Zakon o sistemu indirektnog oporezivanja u Bosni i Hercegovini (44/03, 52/04, 34/07, 4/08, 49/09, 32/13, 91/17) | UIO folder `1_UIO/1_Zakon_o_sistemu_indirektnog_oporezivanja_u_BiH`, Bosnian edition; 32/13 and 91/17 also on their sluzbenilist.ba act pages. No parlament.ba consolidation | **Ingested** (MH-290): 44/03 with the six amending acts applied by `amend.py` (12 edits). 91/17 taken from the act page (the UIO PDF text layer is corrupt). Act lists 2009–2026: no later amending law (issues with no act list not opened). The Upravni odbor poslovnik (14/09, 65/10, 24/12, 52/16) is a bylaw, left to MH-74 |

The **Indirect Taxation Authority of BiH** (UIO, https://www.uino.gov.ba/portal/bs/propisi/porezi/ and the other pages under
`/portal/bs/propisi/`) posts its laws and bylaws as PDFs under `/portal/wp-content/uploads/PROPISI/`, one folder per law
(`1_UIO/…` for the laws on the system and procedure of indirect taxation, `2_Porezi/1_PDV`, `2_Porezi/2_Akciza`,
`5_Prinudna_naplata`, …) and edition (`B` Bosnian, `H` Croatian, `S` Serbian). Some are Službeni glasnik BiH pages (the
VAT amending acts 46/23, 80/23, 20/25, with all three language editions), some typeset copies (89/05), some in the old
YU font (49/09, `~` č, `` ` `` ž, `{` š, `}` ć, `|` đ) and some scans with no text layer (49/14, 60/14). The pages under
`/portal/bs/propisi/` do not list the laws in `1_UIO`; the WordPress media search (`/portal/wp-json/wp/v2/media?search=…`)
finds them. Other tax laws other acts cite and not ingested: Zakon o uplatama na jedinstveni račun i raspodjeli prihoda
(55/04 … 91/17, on the UIO page 'Uplata indirektnih poreza'), Zakon o carinskoj politici.

## The law on the Indirect Taxation Authority (MH-1512)

| Legal order | Act | Source | Status |
|---|---|---|---|
| state | Zakon o Upravi za indirektno oporezivanje (89/05) | UIO (uino.gov.ba), `PROPISI/1_UIO/2_Zakon_o_Upravi_za_indirektno_oporezivanje/1_Zakon_o_UINO/B/B-1-Zakon-o-Upravi-za-indirektno-oporezivanje-Sluzbeni-glasnik-BiH-broj-8905.pdf`, a typeset copy, not the gazette page; no free gazette text before about 2009 | **Ingested** (70 articles), `tax.py --only state-authority`. Act lists 2005–2026: no amending or repealing act (issues with an empty act list not opened) |

- The text layer is in the Latin YU font, and bold titles are drawn four times a quarter of a point apart (a printer driver's
  false bold), which the ordinary reader gives as repeated and split lines: `yu_font.overprinted_lines` keeps each glyph once.
- The Croatian edition (folder `H/`, plain Unicode) was compared article by article: the same articles, paragraphs and points.
- The folder's `2_Pravilnici` and `3_Odluke` hold the Authority's bylaws on this law (discipline, internal organisation, appraisal,
  transfer, authorised officials 98/06 and 19/24, professional exam); only the disciplinary rulebook (6/20) is ingested (MH-1848, below).
- **Identity card copies.** The law names no identity card. Registration (čl. 18) is done 'na način i u roku koji je utvrđen zakonom i
  podzakonskim aktom'; čl. 11 st. 3, čl. 12 st. 1 and čl. 29 st. 1 tač. b and d ask for data, evidence and copies of documentation on
  indirect taxes in general terms. None prescribes a copy of an identity card (read for BIH-1698).

## The Authority's disciplinary rulebook (MH-1848)

| Legal order | Bylaw (law it implements) | Source | Status |
|---|---|---|---|
| state | Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje, 6/20 (Zakon o Upravi za indirektno oporezivanje čl. 57 st. 4) | sluzbenilist.ba act page `akt/TRymaNEtbjs=` | **Ingested** (110 articles), `tax_bylaws.py`. Compared word by word with the Authority's PDF (`PROPISI/1_UIO/2_Zakon_o_Upravi_za_indirektno_oporezivanje/2_Pravilnici/B/B-3-…-6-20-28-01-20.pdf`), an OCR'd scan: only misread letters and dots after chapter numbers differ |

- **Not ingested**: the forms Prilog 1 and Prilog 2 (disciplinary reports), which only the PDF carries; the earlier rulebook (77/08, 80/11), which čl. 107 repealed and čl. 108 keeps for
  procedures begun before.
- **Amendments**: act lists 2020–2026, no amending or repealing act. About 40 issues with an empty act list were not opened: 2020 nos. 3, 5, 9, 11, 19, 37, 42, 50; 2021 nos. 37, 55, 72;
  2022 no. 13; 2023 no. 5; 2024 no. 4; 2025 no. 5; 2026 nos. 1, 5, and others the command lists (`gazette_toc.py --match DISCIPLINSK --match 'UPRAV. ZA INDIREKTNO'`).
- The act page types two Latin 'a' as Cyrillic (čl. 19 tač. h and k); corrected, see `meta.json`.

## Customs laws (MH-2203)

| Legal order | Act | Source | Status |
|---|---|---|---|
| state | Zakon o carinskim prekršajima Bosne i Hercegovine (28/22) | sluzbenilist.ba act page `akt/aaSOa8R2btI=` | **Ingested** (46 articles), `state_customs_misdemeanours.py`. Compared word by word with the UIO's PDF of the gazette pages (`PROPISI/3_Carina/1_Zakoni/B/B-8-…-28-22-06-05-22.pdf`), an OCR'd scan: only misread letters and digits differ |
| state | Zakon o carinskim prekršajima Bosne i Hercegovine (88/05) | UIO, B-7 in the same folder | **Not ingested**: repealed by 28/22 čl. 45; it matters only for proceedings begun before 1. 8. 2022 and as the more favourable law (28/22 čl. 44) |
| state | Zakon o carinskoj politici u Bosni i Hercegovini (58/15) | sluzbenilist.ba act page `akt/tXsn4zVFCEA=` (free, whole text, 279 articles) | Not ingested yet, to be ingested: 28/22 fines breaches of its articles, and the VAT, excise and indirect tax procedure laws refer to customs regulations. No amending law in the act lists 2015–2026 |
| state | Odluka o provođenju Zakona o carinskoj politici u BiH (13/19; amended 54/19, 21/20, 47/21 (twice), 49/21, 4/22, 23/22, 6/23, 28/26) | act page `akt/WUZrKpU9vmY=` | **Ingested as an excerpt** (MH-2236, below): 566 articles and technical annexes. Čl. 566 st. 1 with 23/22 gives the day from which 58/15 and 28/22 apply, 1. 8. 2022 |

- **Amendments**: act lists 2005–2026, no act amending 28/22 (issues with an empty act list not covered are named in `meta.json`).

## Decision on exemption from import and export duties (MH-2235)

`corpus/state/odluka-o-uvjetima-i-postupku-ostvarivanja-prava-na-oslobadjanje-od-placanja-uvoznih-i-izvoznih-dazbina`, built by `scripts/corpus/state_customs_exemptions.py`. Read on 2026-12-26.

| Text | Where | Use |
|---|---|---|
| Odluka 24/18 (17. 4. 2018) | act page of sluzbenilist.ba, `PQMVaPuNJM0=`, free | The text, 104 articles; its five annexes are ten images on the page |
| Annexes 1 to 5 | the same images | Transcribed by hand: `scripts/corpus/transcribed/state-customs-exemptions-annexes-24-18.txt` |
| Gazette pages of 24/18 | UIO, `uino.gov.ba/portal/wp-content/uploads/PROPISI/3_Carina/4_Odluke/B/B-11-Odluka-…-B.pdf`; annexes `B-11-1-P1-…` to `B-11-5-P5-…` (scans with an OCR layer) | Compared word by word: only misread letters and page headers differ. The OCR layer of annex 2 holds one line, so annex 2 was not compared |
| Odluka 79/26 (4. 11. 2026) | act page `N7GJhgqwpNs=`; gazette pages in the UIO folder, `B-H-S-11-6-…-79-26-04-11-2026.pdf` (three languages, text layer) | Applied by `amend.py` (3 edits); both texts agree |

- **UIO notices** on the decision (`B-11-5-2-…-19-04-18.pdf`, `B-11-5-3-…-26-12-18.pdf`): applied from 25. 4. 2018; how UIO reads čl. 24, 26 and 34. Not law, not ingested.
- **Related, not ingested**: the instruction of the Ministry of Civil Affairs on certificates that an international agreement gives a ground for exemption (8/19), used under čl. 92 st. 1 tač. a.
- **Repealed by it** (čl. 103), not in `corpus/`: decisions 19/05 (four), 77/10 and their amendments.

## Tax bylaws (MH-74)

| Legal order | Bylaw (law it implements) | Source | Status |
|---|---|---|---|
| state | Pravilnik o provođenju postupka prinudne naplate indirektnih poreza, 35/20 (Zakon o postupku prinudne naplate indirektnih poreza čl. 23 st. 3) | sluzbenilist.ba act page `akt/9BsmhtZT82Y=` | **Ingested**. The UIO PDF (`PROPISI/5_Prinudna_naplata/2_Pravilnik/B/…`) is an OCR'd scan ('Članl.', 'dužnrka') and is not used |
| state | Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza, 68/16 (Zakon o sistemu indirektnog oporezivanja čl. 14; Zakon o postupku indirektnog oporezivanja čl. 88–91) | sluzbenilist.ba act page `akt/05gg8I2EKnc=` | **Ingested** (UIO PDF OCR'd, not used) |
| state | Pravilnik o primjeni Zakona o porezu na dodatu vrijednost, 93/05 and thirteen amending rulebooks: 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26 (Zakon o PDV čl. 70) | 93/05 and 2006–2010: UIO folder `2_Porezi/1_PDV/2_Pravilnici/B/` (Bosnian edition, text layer; 100/07 only in `H/` and `S/`). From 2017: the free PDF of the whole gazette issue, `sluzbenilist.ba/page/PdfDownload?BrojIzdanja=<n>&NivoIzdavanja_FK=1&GodinaIzdanja=<yyyy>` (Bosnian text cut out by `gazette_issue()`; 2010 issues print in the YU font, issues before 2009 are not free) | **Ingested** (MH-294): hand consolidation, 176 `amend.py` edits. The UIO's file names are shifted (its '6006' file repeats 21/06, '0607' is 60/06, '10007' is 6/07); the Normativ, the Uputstvo za popunjavanje PDV prijave, Aneks 1 (leasing) and the forms are not ingested |
| state | Pravilnik o primjeni Zakona o akcizama u BiH, 50/09 and eight amending rulebooks: 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22 (Zakon o akcizama čl. 43) | 50/09: UIO folder `2_Porezi/2_Akciza/2_Pravilnici/B/` (Bosnian edition, text layer). Amending acts: act pages on sluzbenilist.ba (free HTML from 2011; issue pages link them as `/page/akt/…`), 48/12 from the free issue PDF | **Ingested** (MH-296): hand consolidation, 72 `amend.py` edits. The UIO's copy of 74/14 is a scan without text; its 62/21 file is the trilingual gazette page. The 2012 and 2014 issue PDFs have a clean text layer and agree with the act pages |
| state | Pravilnik o akciznim markicama za duhanske prerađevine, alkoholna pića, voćnu prirodnu rakiju, kahvu i vino, 50/09, 74/14, 85/22 (Zakon o akcizama čl. 25 st. 3) | 50/09: UIO folder `2_Porezi/2_Akciza/2_Pravilnici/B/`; 74/14 and 85/22: act pages on sluzbenilist.ba | **Ingested** (MH-296), 11 edits |
| state | Pravilnik o registraciji i upisu u Jedinstveni registar obveznika indirektnih poreza, 51/12, 68/16 | act pages on sluzbenilist.ba (51/12, 68/16); the 2016 issue PDF read where the act page has a slip ('iješenje') | **Ingested** (MH-296), 77 edits; the act lists 2012–2026 show no other amending act (54/10 amended the earlier rulebook of 28/07) |

## Company laws (MH-79)

| Legal order | Act | Source | Status |
|---|---|---|---|
| state | Okvirni zakon o registraciji poslovnih subjekata u Bosni i Hercegovini (42/04) | Službeni glasnik BiH 42/04 has no free act text (before 2009) and its issue PDF needs a login (2026-12-26). **Text used**: the courts' register of business entities, `https://bizreg.pravosudje.ba/i/htmldb/dokumenti/bosanski/zakoni/1.Okvirni zakon o registraciji poslovnih subjekata u BiH, 42_04, BOS.pdf` (found by web search; the Croatian and Serbian editions at the same path under `hrvatski/`, `srpski/`, names ending `HRV.pdf`, `SRP.pdf`): a retyped copy with the enacting formula and signatures, whose font maps č, Č, đ to 'ĉ', 'Ĉ', 'Ċ' and one 'Š' to '['. Not used: the Foreign Investment Promotion Agency's copy (FIPA, fipa.gov.ba, Wayback Machine: `/publikacije_materijali/zakoni/04.08.2016.Okvirni Zakon o registraciji privrednih subjekata BiH.pdf`), which prints 'ć' as the letter 'd' (the same glyph, so it cannot be mapped back), merges two definitions of čl. 3 and repeats a paragraph of čl. 7. The Ministry of Justice (mpr.gov.ba) and the Ministry of Foreign Trade (mvteo.gov.ba) archives hold no copy | **Ingested** (MH-304) |

## Public procurement laws (MH-110)

| Legal order | Act | Source | Status |
|---|---|---|---|
| state | Zakon o javnim nabavkama (39/14, 59/22, 50/24) | sluzbenilist.ba act pages of 39/14 (`/page/akt/J6bozIhqbMs=`), 59/22 (`WSYn8ifsOUI=`) and 50/24 (`AdO1PKmvmUk=`). The Parliamentary Assembly's 'Neslužbeni prečišćeni tekst (juli 2024.)' (lawId=1216; an older one of novembar 2022., lawId=1189) marks each amending act by its type face; its PDF text layer still holds text 59/22 deleted (presumably struck through), so it serves only as a cross-check | **Ingested**, rebuilt by amend.py (168 edits); annexes (tables) not ingested |
| state | Zakon o koncesijama Bosne i Hercegovine (32/02, 56/04) | Službeni glasnik BiH 2002/2004 has no free act text, and the issue PDFs of 32/02 and 56/04 are not free (`PdfDownload` returns an HTML page). The **Komisija za koncesije BiH** (koncesijebih.ba; not a gov.ba domain, the state body the law establishes) posts retyped PDFs of 32/02 and 56/04 on its 'Pravni okvir' page (`/pravni-okvir-bs/`, `/wp-content/uploads/2024/12/ZAKON-o-koncesijama-BIH.pdf`, `…/ZAKON-o-izmjeni-zakona-o-koncesijama-BIH.pdf`; the Wayback captures of these PDFs are bot-challenge pages); its 2007 Joomla site (`www.koncesijebih.ba/home/index.php?option=com_content&task=view&id=17` and `id=19`, Wayback 2007-09-04) has the same texts as HTML, 32/02 with the gazette's page header. The Commission's 2024 report and its legal page list only 32/02 and 56/04; parlament.ba lists a 2006 amending bill as rejected (lawId=1060) and its 'zakoni na snazi' search was down (2026-12-15); mvteo.gov.ba (Wayback) holds no copy. Law-firm and FAOLEX copies exist but were not used | **Ingested** (MH-305): the 2007 HTML (word for word as the 2024 PDF but for two typing slips of the PDF) with 56/04 applied (1 edit) |

## Public procurement bylaws (MH-111)

Roadmap phase 4, public procurement sweep, stage 1b. Recipe: `scripts/corpus/procurement_bylaws.py`. The state Zakon o
javnim nabavkama is the one procurement law for every level, so its bylaws (of the Council of Ministers and of the
Agencija za javne nabavke BiH) are state acts that bind FBiH, RS and Brčko too; the entities and Brčko District have no
procurement bylaws of their own. Listed from the act lists of Službeni glasnik BiH 2014–2026 (`gazette_toc.py --match
NABAV --match AUKCIJ --match DIREKTN --match TENDERSK --match PONUDJAC --match UGOVORN`, read 2026-12-15, cache of
MH-110), and from the cached issue pages by issuing body (Agencija za javne nabavke, Ured za razmatranje žalbi) and by
the words PREFERENCIJAL, GARANCIJ, ZAPISNIK, ANEKS. Texts: the free act pages on sluzbenilist.ba; the Uputstvo za
pripremu modela tenderske dokumentacije i ponuda (90/14) from the free PDF of issue 90/14, as its act page holds no text.
The Agency's own site (javnenabavke.gov.ba, 'Legislativa') is an Angular app whose document list loads from an API
(`api.javnenabavke.gov.ba/Api/Documents/GetList`) that returned 404 to a direct request and nothing to a headless
browser; Wayback captures of its old folders (`/legislativa/podzakonskaakta/pravilnici/`, `…/upustva/`, `…/odluke/`,
2015–2024) hold PDFs of the older bylaws only. Not used.

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o postupku direktnog sporazuma (Agency) | 90/14 | **Ingested** (9 articles); not adapted to 59/22 (čl. 2, 4, 7 against the law's čl. 87 st. 3, 18 st. 3, 90 st. 5; see meta.json) |
| Pravilnik o formi garancije za ozbiljnost ponude i izvršenje ugovora (Agency) | 90/14 | **Ingested** (8); forms not ingested |
| Uputstvo o načinu vođenja zapisnika o otvaranju ponuda (Agency) | 90/14 | **Ingested** (3); form not ingested |
| Uputstvo za pripremu modela tenderske dokumentacije i ponuda (Agency) | 90/14, 20/15 | **Ingested** (22) from the issue PDF; 20/15 changes only annexes; annexes not ingested |
| Uputstvo o uslovima i načinu objavljivanja obavještenja i dostavljanja izvještaja o postupcima javnih nabavki na Portalu javnih nabavki (Agency) | 80/22 | **Ingested** (15); replaced the e-Nabavke instruction 90/14, 53/15 |
| Uputstvo o uslovima i načinu na koji sektorski ugovorni organ dodjeljuje ugovore povezanom preduzeću, … (Council of Ministers) | 97/14 | **Ingested** (9) |
| Pravilnik o uspostavljanju i radu komisije za nabavke (CoM) | 103/14, 49/23 | **Ingested** (10), 49/23 applied |
| Pravilnik o postupku dodjele ugovora o uslugama iz Aneksa II. Zakona o javnim nabavkama (CoM) | 2/23 | **Ingested** (10); replaced 66/16 (which replaced 104/14) |
| Pravilnik o uslovima i načinu korištenja e-aukcije (CoM) | 80/23 | **Ingested** (14); replaced 66/16 |
| Pravilnik o praćenju postupaka javnih nabavki (CoM) | 72/16 | **Ingested** (19) |
| Pravilnik o obuci službenika za javne nabavke (CoM) | 8/18, 31/23 | **Ingested** (14), 31/23 applied; programme and annexes not ingested |
| Pravilnik o provođenju zajedničke nabavke, centralizovane nabavke i uspostavljanju centralnog nabavnog organa (CoM) | 29/24 | **Ingested** (11); replaced 55/15 |
| Pravilnik sa popisom ugovornih organa po kategorijama koji su obavezni primjenjivati Zakon o javnim nabavkama (Agency) | 21/15 | **Ingested** (7; MH-307): act page `/page/akt/tXePZOSOei4=` |
| Odluka o korištenju Jedinstvenog rječnika javnih nabavki (CoM) | 54/15 | **Ingested** (4; MH-307): act page `/page/akt/MwIfqiKVohz4nh78h77A4=`; the vocabulary (CPV table, about 9 500 lines after the signature) not ingested |
| Pravila o postupku registracije korisnika na Portalu javnih nabavki (Agency) | 30/23 | **Ingested** (5; MH-307): `/page/akt/PDBHxMohz4nh78h77ed1Q=` |
| Pravilnik o finansiranju istraživanja, razvoja i unapređenja sistema javnih nabavki u BiH (CoM) | 65/23 | **Ingested** (6; MH-307): `/page/akt/AXXK0ohz4nh78h77CGvdA=` |
| Odluka o obliku izjave o ispunjenosti uslova iz člana 50. stav (1) …; … iz člana 51. stav (1) … (CoM, two decisions) | 3/23 | **Ingested** (8 articles each; MH-307): `/page/akt/XLoJKSFIpqE=`, `/page/akt/ZJkLqohz4nh78h77m53so=`; the forms (images) not ingested |
| Odluka o obaveznoj primjeni preferencijalnog tretmana domaćeg (CoM) | 103/14, 83/16, 54/19, 34/20 | Not ingested: the last decision (34/20) ceased to apply on 1. 6. 2021 (its čl. 2; adopted for the COVID-19 period); no later one in the act lists |
| Uputstvo … u informacionom sistemu 'E-nabavke'; Pravilnik … Aneksa II. Dio B; Pravilnik o uslovima i načinu korištenja e-Aukcije; Pravilnik o provođenju postupka zajedničke nabavke i osnivanje CNO | 90/14, 53/15; 104/14, 66/16; 66/16; 55/15 | Repealed by the acts above; not ingested |
| Pravilnik o uslovima nabavke i načinu korištenja službenih vozila u institucijama BiH (CoM) | 26/14 … 34/23, 84/23 | Not a bylaw of the procurement law (vehicles of state institutions); not ingested |
| Odluke o izuzeću od primjene odredbi Zakona o javnim nabavkama; Strategija javnih nabavki 2024–2028 | 90/17, 91/17, 48/19; 29/24 | Individual decisions and a policy document; not ingested |

No act of the Ured za razmatranje žalbi appears in the act lists 2014–2026. MH-307 re-read the act lists 2014–2026 for
the six bylaws it ingested (`--match "POPISOM UGOVORNIH" --match RJECNIKA --match "REGISTRACIJE KORISNIKA" --match
"FINANSIRANJU ISTRAZIVANJA" --match "OBLIKU IZJAVE"`): none is amended or repealed. Implementing acts of the concession
laws: next section.

## Concession bylaws (MH-307)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Pravilnik o registru ugovora o koncesijama (Komisija za koncesije BiH, with the consent of the Council of Ministers) | Službeni glasnik BiH 55/12 | sluzbenilist.ba act page `/page/akt/ZbiFHETNSgM=` (found from the issue page of 55/12) | **Ingested** (10); forms not ingested; no amending act in the act lists 2012–2026 |
| state | Poslovnik o radu Komisije za koncesije Bosne i Hercegovine | 75/06 | The act list of 75/06 names it, but sluzbenilist.ba has no free act text before 2009 (the issue page links no act) and the issue PDF is not free | Not ingested: no free official text (the Commission's own act; a rule of procedure of the body) |
| state | Dokument o politici dodjele koncesija u Bosni i Hercegovini (Parliamentary Assembly) | 82/06 | As above: listed, no free text | Not ingested: no free official text; a policy document, cited by the 55/12 rulebook |
| state | Odluke o kriterijima za imenovanje članova Komisije za koncesije BiH (CoM) | 53/13, 33/21, 16/24, 8/26 (18/16 amended one) | act lists | Not ingested: appointment criteria for the Commission's members, not concession rules |

## Banking and AML laws (MH-117)

| Legal order | Act | Source | Status |
|---|---|---|---|
| state | Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (13/24) | sluzbenilist.ba act page `/page/akt/2ekHY3XoeXY=` (free HTML); repealed 47/14, 46/16 (čl. 104) | **Ingested** |
| state | Zakon o Centralnoj banci Bosne i Hercegovine (1/97, 29/02, 8/03, 13/03, ispravka 14/03, 9/05, 76/06, 32/07) | Službeni glasnik BiH before 2009 has no free act text (its PDF editions, `/page/PdfDownload?…`, need a subscription). The Central Bank (cbbh.ba, 'Zakonska regulativa', `/Content/Read/14?lang=bs`; files `/content/DownloadAttachment/?id=<guid>&langTag=bs`, guids in `banking.py`; a request with no browser-like User-Agent was refused in MH-117, the project's User-Agent works) posts the law in ten chapter PDFs plus an index ('OBJAVLJEN: Službeni glasnik BiH 1/97'): **the original 1/97 text**, no amendment worked in (checked against each amending act, MH-319); and the amending acts 29/02, 8/03, 13/03, 14/03, 9/05 and 76/06 as PDFs (text layer; 76/06 is the proposal's wording with its 'Obrazloženje'). 32/07 (the Parliamentary Assembly's 'Zakon o usvajanju' of the HR's 8/03 law, act list of 30. 4. 2007) is in the act lists only; no free official copy found (a web search finds other 32/07 adoption laws on tuzilastvobih.gov.ba, not this one) | **Ingested** (MH-319): 1/97 with the six amending acts applied (43 edits), `banking.py --only state-cbbh`; 32/07 not read |

## Banking and AML bylaws (MH-118)

- **State**: the free act pages of Službeni glasnik BiH on sluzbenilist.ba. AML is a state matter (Zakon o sprečavanju pranja novca
  13/24 čl. 5); the entities and Brčko have no AML bylaws of their own, but the AML law names the banking agencies as supervisors
  (čl. 93), and they adopt AML decisions for the entities they supervise (below).

| Legal order | Act | Gazette | Status |
|---|---|---|---|
| state | Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (CoM) | 8/26 (`/page/akt/dqohz4nh78h771NRZTYCg=`) | **Ingested** (48); replaced 41/15, 24/23 |
| state | Uputstvo o primjeni ciljanih i proporcionalnih mjera prema rizičnim neprofitnim organizacijama … (CoM) | 35/26 (`/page/akt/d3LQnldnmaU=`) | **Ingested** (27) |
| state | Decisions of the Central Bank on buying and selling KM and foreign cash with banks | 64/18, 22/21 | Not ingested: operational decisions of the Central Bank, not bylaws of the banking or AML laws listed in the roadmap |

## Law on the system of state aid (MH-2196)

`corpus/state/zakon-o-sistemu-drzavne-pomoci-u-bosni-i-hercegovini`, built by `scripts/corpus/state_state_aid.py` (edits: `scripts/corpus/amendments/state-zakon-o-sistemu-drzavne-pomoci-u-bosni-i-hercegovini.json`). Read on 2026-12-26.

| Text | Where | Use |
|---|---|---|
| 10/12 (7. 2. 2012), 39/20 (3. 7. 2020) | act pages of sluzbenilist.ba, `rHkD0Nb8YIU=` and `HfW4hMiSLGg=`, free | The text; 39/20 applied (35 edits) |
| Gazette pages of both | the State Aid Council (Vijeće za državnu pomoć BiH), `szdp.gov.ba/data/dokumenti/pdf/Zakon o sustavu DP BOS.pdf`, `Izmjene Zakona BOS.pdf` | Every line of the act pages found in them; they give the heading of čl. 18, which the act page of 10/12 leaves out |
| 'Integralni tekst' | the same folder, `Bos Integralni tekst Zakona … - BOS-converted.pdf`, for internal use | Comparison only: typing slips, no difference in content |

- **szdp.gov.ba** does not answer from the runner (connection timeout); the Wayback Machine has its pages and files of 2015 to 2025 (now and then 503: try again). `Content/Read/13` lists the law, `Content/Read/1056` the decrees, `Content/Read/1062` the rules of procedure.
- **Constitutional Court of BiH**, 72/15 (`eLIIhOOFAE4=`): čl. 7 st. 2, 9 st. 3 and 11 st. 4 are constitutional.
- **Amendments**: act lists 2011–2026, 39/20 only; issues not conclusive are in `meta.json`.

**Bylaws under the law** (act lists of the three gazettes 2012–2026, `gazette_toc.py --match 'DRZAVN\w* (POMO|POTPOR)'`, for FBiH also 'DE MINIMIS'; appointments and competitions left out). The state's and FBiH's are ingested (MH-2206, below and `fbih--finance.md`); "file" is the Council's copy in the Wayback Machine.
The act lists show the titles only: which decree replaced which has to be read in the texts.

| Legal order | Bylaw | Gazette | Text |
|---|---|---|---|
| state | Odluka o postupcima i obrascima za podnošenje obavijesti o državnoj pomoći i praćenje državne pomoći (Council of Ministers, čl. 24 st. 2) | 64/13 | act page `R0DwXjmmVEE=` |
| state | Poslovnik o radu Vijeća za državnu pomoć BiH; replaced 26/13, 19/14 | 4/17 | act page `7lvyL98PFNg=` |
| FBiH | Uredba o načinu vođenja i metodologiji popisa programa državne pomoći | 48/12, 24/14 | not found; repealed by 41/15 (čl. 12), so not needed |
| FBiH | Uredba o načinu i procedurama prijavljivanja državne pomoći | 104/13 | file `Uredba o nacinu i procedurama prijavljivanja DP u FBiH - BOS.pdf` |
| FBiH | Uredba o metodologiji izrade godišnjeg izvještaja o dodijeljenoj državnoj pomoći | 41/15 | file `Uredba o metodologiji izrade godisnjeg izvjestaja …` |
| FBiH | Uredba o namjeni, kriterijima i uslovima za dodjelu državne pomoći; an earlier one of the same title 99/13 (also in Službeni glasnik BiH 99/13, `6b3EIdAWEl4=`) | 27/18 | file `Uredba o namjeni i kriterijima - bos.pdf` |
| FBiH | Uredba o uslovima za dodjelu državne pomoći u obliku naknade … usluga od općeg ekonomskog interesa | 27/18 | file `Uredba o uslugama od opceg ekonomskog interesa - bos .pdf` |
| FBiH | Uredba o uslovima i postupku dodjele pomoći male vrijednosti – de minimis pomoći; an earlier one of nearly the same title 27/18 (file `Uredba o deminimis pomoci - bos.pdf`) | 22/25 | the Federal Ministry of Finance, `https://fmf.gov.ba/Content/Open/102515` |
| RS | Уредба о начину вођења и методологији пописа програма државне помоћи | 45/12 | not found |
| RS | Уредба о начину и поступку пријављивања државне помоћи | 105/13 | file `Uredba o nacinu i postupku prijavljivanja u RS - Bos.pdf` (Bosnian) |
| RS | Уредба о методологији израде Годишњег извјештаја и Пописа додијељене државне помоћи | 54/14 | file `Uredba o metodologiji izrade izvjestaja B.pdf` (Bosnian) |
| RS | Уредба о намјени, критеријумима и условима за додјелу државне помоћи; an earlier one of the same title 105/13 | 111/20 | file `Uredba o namjeni i kriterijima u RS.pdf`, not opened |
| RS | Уредба о додјели државне помоћи … јавних услуга од општег економског интереса; Уредба о условима и поступку за додјелу … de minimis | 111/20 | files `Uredba o dodjeli DP.pdf`, `Uredba o de minimis DP.pdf`, not opened |
| Brčko | not searched | | |

## State bylaws on state aid (MH-2206)

`state/odluka-o-postupcima-i-obrascima-za-podnosenje-obavijesti-o-drzavnoj-pomoci-i-pracenje-drzavne-pomoci` (64/13) and `state/poslovnik-o-radu-vijeca-za-drzavnu-pomoc-bosne-i-hercegovine` (4/17), built by `scripts/corpus/state_aid_bylaws.py`. Read on 2026-12-26.

- **64/13**: act page `R0DwXjmmVEE=` of sluzbenilist.ba. The gazette page was not read. Its two forms are images on the act page; the text is the Council's Word file `doc/BOS_obrasci za podnosenje obavještenja i pracenje …-2.docx` (Wayback Machine), read against the four images: the same words.
- **4/17**: act page `7lvyL98PFNg=`; every line found in the gazette page the Council posted (`pdf/Poslovnik o radu BOS - izmjene.pdf`). The gazette page gives 20. 1. 2017 as its date, the act list 17. 1. 2017; the page is taken.
- **Amendments**: act lists of Službeni glasnik BiH 2013 to 2026, none; the same issues are not conclusive as for the law.

## State decisions on de minimis aid (MH-2223)

`corpus/state/odluka-o-pravilima-dodjele-pomoci-male-vrijednosti-de-minimis-pomoc` (70/26), built by `scripts/corpus/state_de_minimis.py`. Read on 2026-12-26.

- **70/26** (22. 9. 2026): act page `BbWe491cx5k=` of sluzbenilist.ba, Bosnian edition. The page prints 'Ovaj akt nije unešen na bosanskom jeziku' above the full text, and the same for the other two editions; it means nothing.
  The PDF of the whole issue is free too (`/page/PdfDownload?BrojIzdanja=70&NivoIzdavanja_FK=1&GodinaIzdanja=2026`): every line was found in it. The Croatian and Serbian editions have the same numbers in every article. The three annexes are images; transcribed.
- **Services of general economic interest: not published, so not ingested.** The press reports a second decision of the Council of Ministers, on de minimis aid to undertakings that provide such services (adopted on 12 November, 750.000 EUR in any three years; web search, no official text seen).
  Act lists of Službeni glasnik BiH 2026 up to 90/26 (22. 12. 2026), `gazette_toc.py --gazette bih --match 'MINIMIS|POMOĆI|EKONOMSKOG INTERES|EKONOMSKOG ZNA|DRŽAVN\w+ POMO|USLUG\w* OD OP'`: only 70/26. All lists from 70/26 to 90/26 were readable;
  1/26 and 5/26 were not conclusive and 44/26 is not in the gazette's list of issues (all before July). Looked for again on 2026-12-26 (MH-2228, `--from 2026 --to 2027`, 'MINIMIS', 'EKONOMSKOG INTERES', 'MALE VRIJEDNOSTI'): still only 70/26, no list of 2027 yet, 1/26 and 5/26 not conclusive. Look again in the next maintenance round.
- The searches of MH-2196 and MH-2206 missed 70/26 because its title says 'pomoći male vrijednosti', not 'državna pomoć': search with 'MINIMIS' and 'MALE VRIJEDNOSTI' too.

## Customs policy law (MH-2227)

`corpus/state/zakon-o-carinskoj-politici-u-bosni-i-hercegovini`, built by `scripts/corpus/state_customs_policy.py`. Read on 2026-12-26.

| Text | Where | Use |
|---|---|---|
| Zakon o carinskoj politici u BiH, 58/15 (21. 7. 2015) | act page of sluzbenilist.ba, `tXsn4zVFCEA=`, free | The text, 279 articles |
| Its gazette pages | Indirect Taxation Authority (UIO), `uino.gov.ba/portal/wp-content/uploads/PROPISI/3_Carina/1_Zakoni/B/B-1-Zakon-o-car-pol-58-15-b.pdf`, a scan with an OCR text layer | Compared word by word: only misread letters and page headers differ |
| Table of the articles of 58/15 and of the earlier law 57/04 | the same folder, `B-1-3-ZCP-novi-Korelacijska-tabela-clanova-za-RC1.pdf` | Not used; helps with acts that still cite 57/04 |

- **Amendments**: act lists 2015–2026, none; issues not conclusive are in `meta.json`.
- **UIO's list** `uino.gov.ba/portal/bs/propisi/carina/` links all customs acts; the folders themselves answer 403.

**Bylaws under the law** (act pages of sluzbenilist.ba, free):

| Bylaw | Gazette | Act page | Needed? |
|---|---|---|---|
| Odluka o provođenju Zakona o carinskoj politici u BiH (čl. 276 st. 1) | 13/19; 54/19, 21/20, 47/21 (twice), 49/21, 4/22, 23/22, 6/23, 28/26 | `WUZrKpU9vmY=` | **Ingested in part** (MH-2236, below): the chapters of the articles whose breach the customs misdemeanours law 28/22 čl. 30–32 fines (28–32, 41, 106, 107, 112, 184, 203, 210, 222, 225, 272, 277, 279, 280, 288, 316, 374, 410, 411, 413, 414, 417–431, 448, 449, 452, 462, 492–494) and čl. 566 (application). The technical annexes are not |
| Odluka o uvjetima i postupku ostvarivanja prava na oslobađanje od plaćanja uvoznih i izvoznih dažbina (čl. 208) | 24/18; 79/26 | `PQMVaPuNJM0=`; `N7GJhgqwpNs=` | **Ingested** (MH-2235, below): it sets the conditions of the exemptions of čl. 207 and began their application |
| Odluka o nepreferencijalnom porijeklu robe (čl. 32 st. 2) | 37/19 | `8M2Y9PAXFHQ=` | Not now: mostly technical rules per tariff heading |

## Decision implementing the customs policy law (MH-2236)

`corpus/state/odluka-o-provodjenju-zakona-o-carinskoj-politici-u-bosni-i-hercegovini`, an excerpt (320 articles), built by `scripts/corpus/state_customs_decision.py` (edits: `scripts/corpus/amendments/state-odluka-o-provodjenju-zakona-o-carinskoj-politici-u-bosni-i-hercegovini.json`). Read on 2026-12-26.

| Text | Where | Use |
|---|---|---|
| 13/19 (21. 2. 2019) | act page of sluzbenilist.ba, `WUZrKpU9vmY=`, free, about 110 MB (the annexes are pictures in it) | The text |
| Its gazette pages | UIO, `PROPISI/3_Carina/4_Odluke/B/B-H-S-1-Odluka-o-sprovodenju-carinske-politike-13-19.pdf`, 196 MB, 1608 pages with a text layer; the Bosnian articles are pages 1–101, the Bosnian annexes and the other editions follow | All 566 articles compared word by word: the act page only breaks off the title 2.5. before čl. 424 |
| 54/19, 21/20, 47/21 (VM broj 142/21 and 138/21), 49/21, 4/22, 23/22, 6/23, 28/26 | act pages `lEMqM2LDW5E=`, `AaxEgztz5k76kjn45hhm5Q3w=`, `XD3cREcZOs8=` and `LrKkohz4nh78h7745ApM4=`, `maayoqfwnJs=`, `2ytkwGqz3qU=`, `MkyE1gagztz5k76kjn45hAhk=`, `gztz5k76kjn45hgSr0Qpg22E=`, `L0cRasgGSVQ=` | Applied (75 edits) |
| Gazette pages of 47/21, 6/23, 28/26 | the free PDF of issue 47/21 (`PdfDownload`); UIO, `4_Odluke/B/B-H-S-1-6-…-6-23-27-01-23.pdf` and `B-H-S-1-7-…-28-26-21-04-2026.pdf` | The inserted words found in them. UIO's file for 47/21 (folder `S/`) holds only VM broj 138/21 |
| Table of the articles of 13/19 and of the law | `4_Odluke/B/B-1-1-1-Korelacijska-tabela-ZCP-Odluka-13-19-latinica-24-10-19.pdf` | Not used |

- **Left out**: the chapters with no article fined by 28/22 čl. 30–32 (`meta.json` `excerpt`), and annexes 1 to 72. To add a chapter, name one of its articles in `FINED`; 47/21 (142/21) čl. 1 then has to be applied to čl. 133.
- **Amendments**: act lists 2019–2026; issues not conclusive are in `meta.json`. No decision of the Authority starting the new version of the transit system (28/26 čl. 20 st. 2) was found in them.

## Law on free zones (MH-2242)

`corpus/state/zakon-o-slobodnim-zonama-u-bosni-i-hercegovini`, built by `scripts/corpus/state_free_zones.py`. Read on 2026-12-26.

| Text | Where | Use |
|---|---|---|
| Zakon o slobodnim zonama u BiH, 99/09 (22. 12. 2009), Latin script | FIPA (Foreign Investment Promotion Agency), `fipa.gov.ba/publikacije_materijali/zakoni/04.08.2016.Zakon o slobodnim zonama BiH.pdf`, Wayback Machine 2022-05-22 | The text; its text layer gives 'd' for 'ć' |
| The same, Cyrillic, with number (PSBiH 453/09), date and signatures | same folder, `03.08.2016.Zakon o slobodnima zonama BiH.pdf`, Wayback Machine 2022-03-03 | Compared word by word on every build |
| Bill of the Council of Ministers, 2009, a scan | `parlament.ba/download/zdocs/Prijedlog+zakona+o+slobodnim+zona+u+BiH-B.pdf/…`, Wayback Machine 2009-10-04 (`g4.py --place`) | Read beside it; differs in substance in čl. 10, 12, 15, 18, 19, 20 (`meta.json`) |

- **Not free or not answering**: the gazette's page (act list only; issue PDF needs a subscription), `parlament.ba/law/LawDetails?lawId=842` (data, no file), `fipa.gov.ba` and `fipa.vijeceministara.gov.ba` (time out from
  the runner). FIPA's folder has other state and entity laws: list it with the Wayback Machine's CDX API.
- **Amendments**: act lists 2002–2026, none after 99/09. The earlier law, 3/02 and 13/03 with an authentic interpretation (7/05), was repealed by čl. 19.

**Acts on free zones**, none ingested:

| Act | Gazette | Where | Needed? |
|---|---|---|---|
| Uputstvo o obliku, sadržaju i drugim uslovima izvještaja o radu slobodnih zona (čl. 20) | 44/10 | Federal Ministry of Trade, fmt.gov.ba, 'upustva-1' | Small: details of the report of čl. 14 |
| Uputstvo o carinskom postupku u slobodnim zonama | 91/09 | UIO, `3_Carina/3_Uputstva/4_Carinski_postupci/B/B-10-…-9109.pdf` | Made under the earlier laws (3/02, 13/03); whether it still applies beside the decision 13/19 was not checked |
| Decisions designating zones (Trebinje 38/22, Gradiška 37/25, Brod 57/26 with 81/26, Visoko 96/09) | as named | act lists | No: single zones |
| FBiH and RS laws on free zones (čl. 7 st. 2 tač. e, čl. 19 st. 2) | numbers to be taken from the act lists | FBiH: parlamentfbih.gov.ba, 'Usvojeni materijali_2022/Zakon-slobodne-zone-bos.pdf' | Yes: they set when the entity government gives its consent |
