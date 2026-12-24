# Sources: Bosnia and Herzegovina (state)

Records of the sources of particular acts of the state, Bosnia and Herzegovina (`state`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts, moved unchanged from `corpus/SOURCES.md` by MH-642. A section that covered several legal orders is split by legal order under the same heading, with its table header repeated; its blocks that concern several legal orders (a sweep's lead paragraph) are in `corpus/sources/several.md`. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it. Words such as 'above', 'below', 'next section' or 'the RS table' refer to the order of the old single file: look the section up in that index.

## Administrative procedure bylaws (MH-58)

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| state ZUP čl. 285 st. 3 (and čl. 286) | Uputstvo o načinu iskazivanja podataka u godišnjim izvještajima u organima uprave BiH o rješavanju upravnih stvari u upravnom postupku (Minister of Justice) | Službeni glasnik BiH 96/13 (replaced 34/05), amended 71/18 | **Ingested** from the free act pages of sluzbenilist.ba; its forms 1–5 are not on the act pages (čl. 2 st. 7: on the Ministry's site, mpr.gov.ba, unreachable) |
| state ZUP čl. 286 | Uputstvo o obrascima u upravnom postupku (Ministry of Justice, "within 60 days" of the 2002 law) | None in the act lists 2002–2026 (searched 'OBRAZAC', 'OBRASC', 'UPRAVN… POSTUP'; 2007 issues 17 and 25 unchecked); the only Ministry of Justice acts on administrative procedure are the reporting instructions 34/05 and 96/13 (both cite čl. 286 with čl. 285) | Not adopted as a separate act, as far as the act lists show |
| state ZUP čl. 88 st. 8 | Decision of the Council of Ministers on the form and manner of electronic delivery | None in the act lists 2009–2026 (searched 'ELEKTRONSK', 'DOSTAV') | Not adopted, as far as the act lists show |

## Labour bylaws (MH-68, MH-257)

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| state Zakon o radu u institucijama BiH čl. 9 st. 2 | Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama BiH (Council of Ministers) | Službeni glasnik BiH 19/12 | **Ingested** from the free act page of sluzbenilist.ba |
| state Zakon o radu u institucijama BiH čl. 54 st. 1 | Odluka o uslovima i načinu prijema pripravnika VII stepena stručne spreme u radni odnos u institucije BiH (Council of Ministers) | Službeni glasnik BiH 52/05, 102/09, 9/15 | **Not freely available as a full text** (MH-257). 9/15 is free HTML (sluzbenilist.ba `akt/aP2mJe2XriE=`) and only amends 52/05 and 102/09. The 102/09 issue page lists the title and has no act link. 52/05 predates the free act pages. No other amendment of this title in the act lists that could be read, 2010–2026 (9/15 only). The amendment was not ingested on its own |
| state Zakon o radu u institucijama BiH čl. 104 st. 2 | Odluka o načinu i postupku ostvarivanja prava na naknadu za porodiljsko odsustvo u institucijama BiH (Council of Ministers) | Službeni glasnik BiH 95/10, 10/13, 44/15, 61/18 (an earlier decision of the same title is 58/09) | **Ingested** from the free act pages (not an official consolidation): 95/10 with 10/13, 44/15 and 61/18 applied by `labour_bylaws.py` (8 edits). 95/10 is the decision that cites čl. 104 st. 2; the later amendments name it. 58/09 (17 June 2009) cites the salary law and čl. 50 st. 1 and not čl. 104; its issue page has no act link. The text was read from the Ministry of Finance and Treasury's copy (mft.gov.ba attachment, Wayback snapshot of 24 July 2022, old YU font) and is not the text taken. 95/10 does not say it repeals 58/09. No later amendment in the act lists that could be read, 2010–2026 (61/18 is the last) |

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
| state | Okvirni zakon o registraciji poslovnih subjekata u Bosni i Hercegovini (42/04) | Službeni glasnik BiH 42/04 has no free act text (before 2009). The Foreign Investment Promotion Agency of BiH (FIPA, fipa.gov.ba, read from the Wayback Machine: `/publikacije_materijali/zakoni/04.08.2016.Okvirni Zakon o registraciji privrednih subjekata BiH.pdf`) posts a retyped copy whose text layer prints 'ć' as 'd' ('OPDE', 'domadih') and mixes 'Član' and 'Članak'; the Ministry of Justice (mpr.gov.ba) and the Ministry of Foreign Trade (mvteo.gov.ba) archives hold no copy | **Not ingested**: filed as MH-304 |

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

## Health insurance bylaws (MH-124)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Pravilnik o načinu ostvarivanja zdravstvenog osiguranja osoba kojima je priznata međunarodna zaštita u BiH (Ministry for Human Rights and Refugees; Zakon o azilu čl. 78, 81) | Službeni glasnik BiH 16/17, Pravilnik o dopuni 17/26 (it repealed 54/10) | sluzbenilist.ba act pages | **Ingested** (14 articles), 17/26 applied (1 edit) |

## Property and inheritance bylaws (MH-136)

- **State**: no property or inheritance law (MH-135), so no bylaws.

## Pension and disability insurance laws (MH-129)

**The state has no pension and disability insurance law**: the act lists of Službeni glasnik BiH 2009–2026 (`--match PENZIJ --match MIROVIN`) list none; the hits are customs and licence 'suspenzije', the Council of Ministers' Odluka o načinu i postupku ostvarivanja prava na otpremninu prilikom odlaska u penziju u institucijama Bosne i Hercegovine (58/09, a severance payment, not insurance) and an appointment in the Ministry of Civil Affairs' sector for pensions (40/24). Issues whose page lists no act and whose PDF was not conclusive (0–13 a year; 2022: 13) are not covered.

| Legal order | Act | Source | Status |
|---|---|---|---|
| state | — | — | No pension and disability insurance law (see above) |

## Education bylaws (MH-143)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Pravilnik o vođenju Državnog registra akreditiranih visokoškolskih ustanova u Bosni i Hercegovini (HEA director; Okvirni zakon o visokom obrazovanju čl. 49 al. 8) | 87/24 (it repealed 91/11), amended 36/26 | sluzbenilist.ba act pages (also HEA's PDF of 87/24) | **Ingested** (15), 36/26 applied (1 edit); annexes and forms not ingested |
| state | Odluka o kriterijima za akreditaciju visokoškolskih ustanova u Bosni i Hercegovini (96/16); Odluka o kriterijima za akreditaciju studijskih programa prvog i drugog ciklusa studija (47/17) | 96/16, 47/17 | sluzbenilist.ba act pages: three articles and an annex of criteria, which the page prints **out of order** (the points of one criterion under the heading of another, the criteria in reverse); HEA posts PDFs | Not ingested; the annex needs the HEA PDF or a gazette page |
| state | Odluka o normama kojima se određuju minimalni standardi u području visokog obrazovanja u Bosni i Hercegovini (100/11, with an amending decision) | 100/11 | sluzbenilist.ba: points I–III and the 'Pravila' annex in prose (recommendations, 'treba') | Not ingested (no articles; an annex of guidance) |
| state | The Agency's other acts (criteria and procedure for selecting experts, instructions, recommendations) and APOSO's | — | HEA's page | Not ingested: internal procedure and recommendations |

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

## Preschool and adult education laws (MH-418)

**The state has no law on adult education**: the act lists of Službeni glasnik BiH 2007–2026 (`--match ODRASLIH`) list
none, and APOSO, which posts the state framework laws, lists none. The hits are two decisions of the Council of Ministers,
not laws: Odluka o usvajanju Principa i standarda u oblasti obrazovanja odraslih u BiH (39/14) and Odluka o usvajanju
Strateške platforme razvoja obrazovanja odraslih u kontekstu cjeloživotnog učenja u BiH (96/14); not ingested. For preschool
the act lists show only the framework law and the Zakon o Agenciji za predškolsko, osnovno i srednje obrazovanje (both 88/07),
no amending act (issues listing no act: 2007/017, 025 and a few a year from 2013 unchecked, as `gazette_toc.py` prints).

| Legal order | Act | Source | Status |
|---|---|---|---|
| state | Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (88/07) | APOSO, `/sadrzaj/uploads/Okvirni-zakon-o-predškolskom-odgoju-i-obrazovanju-u-Bosni-i-Hercegovini.pdf`: a page of Službeni glasnik BiH 88/07 (20. 11. 2007), text layer with two YU-font letters in titles | **Ingested** (MH-418); no amending law in the act lists |

## Education bylaws, part 2 (MH-420)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Odluka o kriterijima za akreditaciju visokoškolskih ustanova u Bosni i Hercegovini | 96/16 | sluzbenilist.ba act page; HEA's PDF compared | **Ingested** (3 + Kriteriji) |
| state | Odluka o kriterijima za akreditaciju studijskih programa prvog i drugog ciklusa studija u Bosni i Hercegovini | 47/17 | sluzbenilist.ba act page; HEA's PDF compared | **Ingested** (3 + Kriteriji) |

MH-143 noted that sluzbenilist.ba prints the annexes of 96/16 and 47/17 out of order. On 2026-12-16 both pages print the
criteria in order, in their HTML and in their text, and agree word for word with the HEA's PDFs except for punctuation,
the signature block and two spellings (listed in each act's notes); the page text is the one ingested.

## Treaty dates (MH-445)

The entry into force of the Sporazum između BiH i SR Jugoslavije o socijalnom osiguranju (Međunarodni ugovori 16/03,
čl. 44 st. 2: the first day after the month in which the instruments of ratification were exchanged). BiH publishes no
notice of it in Međunarodni ugovori (act lists 2001–2026, MH-438, MH-441). Searched on 2026-12-17; the date, 1 January
2004, and the quotes are in the agreement's `meta.json` notes. The day of the exchange itself was found nowhere.

| Body | Site | Access from the runner | Result |
|---|---|---|---|
| Ministry of Foreign Affairs of the Republic of Serbia | https://mfa.gov.rs (`/gradjani/usluge/sporazumi-o-socijalnom-osiguranju`, `/lat/…`, `/en/citizens/services/social-insurance-agreements`) | Yes | **The date**: per state, the agreement, its entry into force and the Serbian gazette (BiH: 1 January 2004; Službeni list SCG – Međunarodni ugovori 7/2003). A good first stop for any treaty Serbia is party to. |
| Federalni zavod za penzijsko i invalidsko osiguranje (FBiH liaison body, čl. 30) | https://www.fzmiopio.ba (`/rad-u-inostranstvu/`) | Yes, with a full browser user agent (406 to a bare `Mozilla/5.0`); WordPress search API `/wp-json/wp/v2/search?search=…` | **The date** ('stupio na snagu 01.01.2004.godine'), with the entry into force of BiH's other social security agreements and their gazette numbers. |
| Republički fond za penzijsko i invalidsko osiguranje (Serbia) | https://www.pio.rs (`/sr/medunarodni-ugovori`, `/medunarodni-ugovori/sporazumi/bih`, `/en/international-agreements`) | Yes | The agreement's text in Serbian, Cyrillic (`/sites/default/files/old/images/dokumenta/Sporazumi/bih.pdf`) and Latin (`/sites/default/files/Medjunarodni%20ugovori/ENG%202020/BiH-srp.pdf`, headed '"Službeni list SCG" - Međunarodni ugovori, broj 7/03'); no date. |
| Zavod za socijalno osiguranje (Serbia; liaison body) | https://www.zso.gov.rs (`/doc/sporazumi/BiH/…`) | **No**: the TLS chain does not verify, and with verification off every page returns the eUprava error page | Not read; search engines list the administrative agreement and the 2010 amendment there. |
| Republički fond za zdravstveno osiguranje (Serbia) | https://www.rfzo.rs | **No**: connection fails (http redirects to https, which fails) | Not read. |
| Fond zdravstvenog osiguranja Republike Srpske | https://zdravstvo-srpske.org (`/propisi-i-dokumenti/dokumenti/medjunarodni-sporazumi/`) | Yes | The agreement's text in Serbian, Latin (`/wp-content/uploads/2025/12/YU-Sporazum.pdf`); no date. |
| Fond za penzijsko i invalidsko osiguranje Republike Srpske | http://www.fondpiors.org (`/?page_id=91`, 'propisi'; https fails) | Yes, over http | The agreement's text as a Word file (`/wp-content/uploads/2025/08/sporazum-o-socijalnom-osiguranju-izmedju-bih-i-srj1.doc`, a CEKOS IN copy); no date. |
| Ministry of Civil Affairs of BiH; Ministry of Foreign Affairs of BiH | https://www.mcp.gov.ba, https://www.mvp.gov.ba | **No**: connection fails (http and https) | Not read. |

Not official, not used: a Radio Slobodna Evropa report on the 2010 amendment that web search results show giving the same date (not opened), paragraf.rs/.ba.

## Agricultural land law (MH-471)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Constitutional Court of BiH, U-8/19 (6 February 2020): čl. 53 of the law not in conformity with the BiH Constitution, annulled | Službeni glasnik BiH (issue not identified) | ustavnisud.ba `uploads/odluke/_bs/U-8-19-1212620.pdf` (text layer); found by a web search | Applied (čl. 53 kept without text, meta.json `repealed`) |

## Medical devices rulebooks of the Agency (MH-653)

Recipe: `scripts/corpus/state_medical_devices_rulebooks.py` (`--offline` re-splits `raw/`). Act pages found from the
issue pages of the act lists (`gazette_toc.py --gazette bih --from 2012 --to 2026 --match 'NEZELJENIH POJAVA' --match
'MEDICINSKIH SREDSTAVA' --match 'MEDICINSKIM SREDSTVIMA' --match 'DISTRIBUTIVNOJ PRAKSI'`, 1,389 issues read on
2026-12-19; the unchecked issues are those MH-636 listed for the Pravilnik o medicinskim sredstvima). Each act page says
'Ovaj akt nije unešen na bosanskom jeziku' and still carries the Bosnian edition; each was compared, whitespace removed,
with the Bosnian edition of the free whole-issue PDF (`/page/PdfDownload?BrojIzdanja=N&NivoIzdavanja_FK=1&GodinaIzdanja=Y`,
text layer, `pdf_text.py`); the words corrected from the print are in each act's `meta.json` notes. The 58/12 act page
is about 27 MB (the forms of the annexes embedded as images).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa medicinskih sredstava) (Expert Council of the Agency; Zakon o lijekovima i medicinskim sredstvima čl. 121) | 58/12 | act page `/page/akt/s1DybcHMdvw=`; issue PDF 58/2012 (Croatian, Serbian, Bosnian editions in that order) | **Ingested** (37 articles, 227 norms); Prilozi 1–5 (forms) not transcribed |
| state | Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava (Minister of Civil Affairs; čl. 106 st. 5, čl. 112 st. 3 of the law) | 71/12, ispravka 64/13 | act pages `/page/akt/ZsE9t4VT7us=` (71/12) and `/page/akt/cKwKJEAyn3Y=` (64/13); issue PDFs 71/2012 and 64/2013 | **Ingested** (18 articles, 123 norms), the Ispravka applied by amend.py (4 edits); its čl. 18 repeals čl. 29–33 and 75–84 of the Pravilnik o medicinskim sredstvima 4/10 (not yet applied there: MH-668) |
| state | Pravilnik o dobroj distributivnoj praksi (GDP) medicinskih sredstava (Expert Council of the Agency; čl. 16 st. 1 tač. e, f of the law) | 75/18 | act page `/page/akt/VgKdE3QOlbk=`; issue PDF 75/2018 | **Ingested** (38 articles, 239 norms) |
| state | Uputstvo o postupanju u procedurama za uvoz lijekova i medicinskih sredstava humanitarnog karaktera … (Council of Ministers) | 54/14 | act list only | Not read (humanitarian imports; not needed for BIH-0579, whose import consent cases exclude humanitarian aid, 71/12 čl. 14 st. 2) |

## Lexifina lead: data exclusivity in the Zakon o lijekovima i medicinskim sredstvima (MH-664)

A lead of the Lexifina comparison (MH-659, `documentation/lexifina/mh-659.md`), read on 2026-12-19. Nothing is
ingested; the dates are in the act's `meta.json` notes. The decisions' titles in the act lists are a bare "ODLUKU", so
`gazette_toc.py` got `--body` (issuing body) for this search: `--gazette bih --from 2008 --to 2026 --match '^ODLUK'
--body 'AGENCIJ\w* ZA LIJEKOVE'`, and `--match . --body LIJEKOV --body 'STRUCN\w* (VIJEC|SAVJET)'` for every act of the
Agency (1,812 issues read; unchecked issues as for MH-636).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Odluka of the Agency's Expert Council under čl. 140 st. 8 (session of 8. 4. 2013, Broj 10-07.56-3981/13): data exclusivity of čl. 34 st. 1 tač. c postponed 5 more years from 29. 7. 2013 | 57/13 (22. 7. 2013) | sluzbenilist.ba act page `/page/akt/CBjsDQ7rqgY=` and the free whole-issue PDF (`/page/PdfDownload?BrojIzdanja=57&NivoIzdavanja_FK=1&GodinaIzdanja=2013`, Bosnian edition); also on almbih.gov.ba (`/wp-content/uploads/2023/09/odluka057-13.pdf`, not read) | Read; recorded in `meta.json` notes, not ingested |
| state | Odluka of the Agency's Expert Council under čl. 140 st. 8 (14. 5. 2018, Broj 10-02.3-2498/18): postponed 3 more years, 29. 7. 2018 to 29. 7. 2021 | 75/18 (26. 10. 2018) | sluzbenilist.ba act page `/page/akt/uuxmCjEkGsQ=` and the whole-issue PDF (`BrojIzdanja=75`, `GodinaIzdanja=2018`, Bosnian edition); also on almbih.gov.ba (`/wp-content/uploads/2023/09/Odluka-SG_75_18.pdf`, not read) | Read; recorded in `meta.json` notes, not ingested |
| state | The Agency's notice of 30. 7. 2021: the period ended on 29. 7. 2021, čl. 34 st. 1 tač. c applied from 30. 7. 2021 | — (not a gazette act) | almbih.gov.ba, `/obavjestenje-za-podnosioce-zahtjeva-za-davanje-dozvole-za-stavljanje-lijeka-u-promet/` (text in the post's excerpt, WordPress API `/wp-json/wp/v2/posts?slug=…`) | Read; the issuing body's own statement of when it began applying the provision |

## Repeal of 4/10 čl. 29–33 and 75–84 by 71/12 (MH-668)

- Pravilnik o medicinskim sredstvima (4/10, 21/22): re-fetched from the same act pages
  (https://www.sluzbenilist.ba/page/akt/G6iS6vOUz88=, https://www.sluzbenilist.ba/page/akt/SsZTAWNu42U=) by
  `scripts/corpus/state_medical_devices.py`; the text came back identical. Its čl. 29–33 and 75–84 are now kept without
  text, repealed by the Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava 71/12, čl. 18 (already in
  `corpus/`, MH-653), whose words the recipe checks against that act and records in `meta.json` `repealed`. No new
  source was read.

## State framework law on scientific research (MH-730)

Recipe: `scripts/corpus/state_research.py` (`--offline` re-splits `raw/`). The title and gazette number come from the act
list of Službeni glasnik BiH 43/09 (2. 6. 2009, item 'OKVIRNI ZAKON O OSNOVAMA NAUČNOISTRAŽIVAČKE DJELATNOSTI I
KOORDINACIJI UNUTRAŠNJE I MEĐUNARODNE NAUČNOISTRAŽIVAČKE SARADNJE BOSNE I HERCEGOVINE'). The Parliamentary Assembly's
page of the law (`parlament.ba/law/LawDetails?lawId=890`, found with `/law/SearchLaws?SearchTerm=Okvirni&MandateId=6`)
gives the proposer (Vijeće ministara BiH), adoption by the House of Representatives (29. 4. 2009) and the House of Peoples
(20. 5. 2009) and '43/09', and links no document. The issue page of 43/09 on sluzbenilist.ba lists titles only (no act
page, as for every issue before about 2009/2010), and the whole-issue PDF answers 'Nemate prava na pdf fajl'. The
Ministry of Civil Affairs (mcp.gov.ba) does not answer from the runner (connection fails, 2026-12-21), and the Wayback
Machine was offline that day.

Amendments: `gazette_toc.py --gazette bih --from 2008 --to 2026 --match 'NAU.NOISTRA' --match 'ISTRA.IVA.K' --match
'NAUCN'`, then on the same cache `--match 'ZA NAUKU' --match 'ZA ZNANOST' --match 'OKVIRN.*NAU' --match 'STRATEGIJ.*NAU'`
(1,902 issues read on 2026-12-21; the unchecked issues are those MH-636 listed: no act listed and the free PDF not
conclusive). These searches find no act amending 43/09; Constitutional Court decisions are listed by case number, not by the act's title, so these searches cannot rule one out. The acts under the law:
- the Ministry of Civil Affairs' instructions under čl. 12 st. 1: 47/12 (two, on the classification of scientific fields
  and on the minimum conditions for election to scientific titles) and 17/15 (on the minimum conditions for research
  activity);
- its instruction under čl. 13 st. 3 (the information system): 10/18;
- the Strategy: 16/10 (Strategija razvoja nauke 2010–2015) and 22/18;
- the Council for Science of BiH appointed under čl. 10 and čl. 23: 43/10, later 2/16, 12/21 and 53/25, amended 79/10,
  34/16, 8/17, 69/18 and 74/23;
- the members' fee under čl. 10 st. 5: 94/10 (the High Representative), 95/11, 34/16, 63/21 and 28/26.

The four instructions are ingested (MH-886, the section below). The other acts are not read. Whether an FBiH framework law on research binds the cantons: none exists (`corpus/sources/fbih.md`, the section of the same title).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Okvirni zakon o osnovama znanstvenoistraživačke djelatnosti i koordinaciji unutarnje i međunarodne znanstvenoistraživačke suradnje Bosne i Hercegovine (Croatian edition; Bosnian: Okvirni zakon o osnovama naučnoistraživačke djelatnosti i koordinaciji unutrašnje i međunarodne naučnoistraživačke saradnje Bosne i Hercegovine) | 43/09 | gazette pages 31–34 of 43/09, posted by the University of Sarajevo: `https://www.unsa.ba/sites/default/files/dodatak/2022-02/Okvirni%20zakon%20NIR%20BiH.pdf`, linked from `/index.php/o-univerzitetu/propisi/okvirni-zakon-o-osnovama-naucno-istrazivacke-djelatnosti-i-koordinaciji` (SHA-256 3c662344…0fd9). The copy runs from the end of item 216 through the Croatian edition of item 217 (Latin YU font CC-TimesRoman) to the start of its Serbian edition (Cyrillic YU font Times-C, čl. 1 to čl. 3 st. 2 tač. f). The Bosnian edition is on later pages, not in the copy | **Ingested** (24 articles, 100 norms), Croatian edition |
| state | the same law, retyped Bosnian text | 43/09 | Ministry of Education of the Bosansko-podrinjski kanton Goražde, `http://www.mo.bpkg.gov.ba/media/uploads_mo/2013/02/Okvirni-zakon-o-osnovama-naučno-istraživačke-djelatnosti-i-koordinaciji.pdf` (page `mo.bpkg.gov.ba/nauka/1482/nauka-page`) | Read, not used: same 24 articles and signature, but its wording differs from the gazette editions (čl. 3 st. 1), and it hyphenates 'naučno-istraživačke' |

Sites (2026-12-21): the University of Sarajevo's 'O Univerzitetu → Propisi' (`unsa.ba/index.php/o-univerzitetu/propisi`) links one page per act with its file under `/sites/default/files/dodatak/<YYYY-MM>/`; some files are gazette pages, as this one is (Službeni glasnik BiH 43/09, pages 31–34, old YU fonts with a text layer). The HEA site (hea.gov.ba, its law list `/Content/Read/zakoni`) now redirects to `/bs/s/zakoni`, an empty JavaScript shell. The Ministry of Civil Affairs (mcp.gov.ba) does not answer from the runner.

### Instructions under the state framework law on scientific research (MH-886)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Uputstvo … o klasifikaciji naučnih oblasti, polja i grana | 47/12 | `https://www.sluzbenilist.ba/page/akt/zLkRrro8820=` | **Ingested** (5 articles and the annex, 8 norms) |
| state | Uputstvo … o minimalnim uvjetima za izbor u naučna zvanja | 47/12 | `https://www.sluzbenilist.ba/page/akt/jibHK9Cf85c=` | **Ingested** (12 articles, 97 norms) |
| state | Uputstvo … o minimalnim uvjetima za obavljanje naučnoistraživačke djelatnosti i bavljenje naučnoistraživačkim radom | 17/15 | `https://www.sluzbenilist.ba/page/akt/LGyWRo3X1tw=` | **Ingested** (7 articles, 18 norms) |
| state | Uputstvo … naučnoistraživačkog informacionog sistema u Bosni i Hercegovini | 10/18 | `https://www.sluzbenilist.ba/page/akt/PaDxdHATDBI=` | **Ingested** (8 articles, 40 norms) |

Recipe: `scripts/corpus/state_research_instructions.py` (`--offline` re-splits `raw/`). The act pages are free and carry the
Bosnian edition although they say it is not entered. The whole-issue PDFs of the three issues are free too, unlike 43/09:
`/page/PdfDownload?BrojIzdanja=<no>&NivoIzdavanja_FK=1&GodinaIzdanja=<year>`. The texts were compared with them; `meta.json` of
each act lists every correction. The tables of the instruction on titles (čl. 7, 9) and 'ANEX 2' of the classification are images
on the page; `scripts/corpus/transcribed/state-research-*-47-12.txt` hold the hand transcriptions, reread against the rendered
print pages 23–26. Amendments: the act lists MH-730 read (2008–2026) name the four instructions and no act amending them;
a second scan of 2012–2026 on 2026-12-22 (MH-730's patterns and `--match ZNANSTVEN`) gives the same; 64 of the
1,389 issues could not be checked (no act listed, PDF not conclusive).

## Road traffic, identity cards, names (MH-870)

| Jurisdiction | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini | 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23 (two laws), 88/23, 35/26 | the Parliamentary Assembly's 'Neslužbeni prečišćeni tekst (juli 2026.)', `https://www.parlament.ba/law/LawDetails?lawId=1235`; the single acts are PDFs of IDDEEA (`iddeea.gov.ba`, 'Zakoni vezani za rad Agencije') and act pages of sluzbenilist.ba (URLs in `meta.json`) | **Ingested** (271 articles, 1282 norms) |
| state | Zakon o ličnoj karti državljana Bosne i Hercegovine | 32/01, 16/02, 32/07, 53/07, 56/08, 18/12 | IDDEEA's PDFs of the base law and of 16/02, 32/07, 56/08, 18/12; 53/07 from the High Representative's site (ohr.int), because IDDEEA's link for it opens a decision on travel documents. No consolidated text found | **Ingested** (44 articles, 163 norms), amendments applied by hand |

- **Struck-through text.** The Assembly's PDF prints deleted words with a line drawn over them. A plain text extraction (`pdftotext`)
  reads them as law. `python3 scripts/corpus/state_road_traffic.py --offline --struck` lists the 133 stretches. Expect the same in
  other 'neslužbeni prečišćeni tekst' files of parlament.ba, and check any act taken from one.
- **Bylaws**, not ingested: identity cards 39/02, 2/09, 102/12, 8/13, 13/13, 14/13, 41/14, 46/21, 10/26; the rulebooks under the road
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
- **Not ingested**: the Zakon o Službi za poslove sa strancima 54/05, 36/08; bylaws under the aliens law (e.g. 57/24), under the
  border control law (21/26 temporary crossing points, 35/26 standards of crossing points) and on residence (39/02, 2/09, 10/26).

## Classified information (MH-899)

| Jurisdiction | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Zakon o zaštiti tajnih podataka | 54/05 (9. 8. 2005), 12/09 (10. 2. 2009) | the Parliamentary Assembly's 'Neslužbeni prečišćeni tekst (novembar 2016.)', `https://www.parlament.ba/law/LawDetails?lawId=1127`; the two acts as PDFs of the Prosecutor's Office of BiH (`tuzilastvobih.gov.ba/files/docs/zakon_o_zastiti_tajnih_podataka_-_54_05_-_bos.pdf`, `…_-_izmjena_12_09_-_bos.pdf`) | **Ingested** (102 articles, 460 norms) |

- **Checked.** The consolidated text was compared word by word with 54/05 and read against each article of 12/09. `struck_text.py` finds
  no struck-through words in it. Kanton Sarajevo's Ministry of Justice posts the law too (`ms.ks.gov.ba`, 2024-12): its '54-05' is the
  Serbian edition, its '12-09' an unofficial consolidation with other wording ('osobe' for 'lica'), not the amending law.
- **Amendments.** The act lists of Službeni glasnik BiH 2003–2026 (`gazette_toc.py --match TAJN --match POVJERLJIV`) show none after 12/09.
  The House of Representatives' work plan for 2026 (`parlament.ba/data/dokumenti/pdf/Orijentacioni radni plan PD za 2026 - B.pdf`) still
  lists the Council of Ministers' bill amending the law, no. 01,02-02-1-48/13 of 28. 10. 2013; not read. Check it at maintenance rounds.
- **Not ingested**, seen in the act lists only: the Council of Ministers' decisions on the Central Registry and on the State Security
  Authority (38/06) and on the information security bodies (31/10); its rulebooks 97/06 (internal supervision; officials with access
  without vetting; clearances for foreign data, amended 18/11; markings and protection measures); the Ministry of Security's rulebook on
  the form of clearances and questionnaires 61/14, amended 96/15; the Zakon o Obavještajno-sigurnosnoj agenciji BiH 12/04, 20/04.

## Struck-through text in the parlament.ba consolidations (MH-952)

The Parliamentary Assembly's 'Neslužbeni prečišćeni tekst' PDFs can print words an amending law deleted with a line drawn over them. The
seven acts taken from such PDFs before that was known (MH-870) were downloaded again on 2026-12-24 (the `DownloadDocument` URL in each
`meta.json`, each file as long as its `Content-Length`) and read with `python3 scripts/corpus/struck_text.py FILE.pdf`. A second count of
every thin horizontal rectangle, line and strike-out annotation gave no stroke the tool misses.

| Act | Struck through | Done |
|---|---|---|
| Izborni zakon BiH (May 2024) | nothing | nothing to correct |
| Zakon o porezu na dodatu vrijednost (April 2025) | nothing | nothing to correct |
| Zakon o ministarstvima i drugim organima uprave BiH (January 2019) | čl. 17 st. 1, the second item '9.' (83/17 čl. 2) | already deleted in MH-479 |
| Zakon o akcizama u BiH (August 2022) | čl. 23, old st. 5 on tobacco (50/22 čl. 2) | taken out; the act has no norms |
| Zakon o postupku prinudne naplate indirektnih poreza (October 2016) | čl. 20 st. 2 (62/11 čl. 6) | taken out; the act has no norms |
| Zakon o radu u institucijama BiH (June 2025) | čl. 72 to 78 (60/10 čl. 25), čl. 101 (60/10 čl. 38) | '(brisano)'; 18 norms removed |
| Zakon o upravnom postupku (August 2016) | čl. 19, 251, čl. 15 st. 2, čl. 132 st. 2, words in čl. 9, 14, 38, 43, 72 (93/09 čl. 3, 4, 6, 8, 15, 17, 28, 36) and in čl. 214 (41/13 čl. 11, 13) | taken out; 12 norms removed, 6 corrected |

- **Each deletion was read in the amending law**: 50/22, 62/11, 60/10 and 41/13 on their act pages of sluzbenilist.ba (URLs in `meta.json`),
  93/09 in the copy of the Prosecutor's Office of BiH (`tuzilastvobih.gov.ba/files/docs/Zakon_o_upravnom_postupku_izmjene_i_dopune_93_09_bos.pdf`,
  through the Wayback Machine, capture 20110823134738). The edits are in `scripts/corpus/amendments/state-<act>.json`.
- **Strokes over spaces only** (ministries law čl. 2, enforced collection law čl. 3, administrative procedure law čl. 3) hide no words.
- **Findings.** None quotes deleted text. BIH-0538 quotes čl. 20 st. 1 of the enforced collection law and BIH-0016 čl. 214 st. 4 and 6 of the
  administrative procedure law; those paragraphs stand.
