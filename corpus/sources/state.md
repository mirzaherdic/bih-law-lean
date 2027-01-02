# Sources: Bosnia and Herzegovina (state)

Records of the sources of particular acts of the state, Bosnia and Herzegovina (`state`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts, moved unchanged from `corpus/SOURCES.md` by MH-642. A section that covered several legal orders is split by legal order under the same heading, with its table header repeated; its blocks that concern several legal orders (a sweep's lead paragraph) are in `corpus/sources/several.md`. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it. Words such as 'above', 'below', 'next section' or 'the RS table' refer to the order of the old single file: look the section up in that index.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/sources/state--agriculture.md`: animal welfare, veterinary matters, plant health and plant protection products.
`corpus/sources/state--election-bodies.md`: by-laws of the Central Election Commission on polling boards, election commissions, polling places, voter lists, observers and its procedure (MH-2865).
`corpus/sources/state--finance.md`: taxes, banking, companies, procurement and concessions.
`corpus/sources/state--banking.md`: deposit insurance (MH-3129); decisions of the Central Bank on payment systems, settlement finality, instant payments and cash (MH-3134); the Central Bank law and the law on money laundering are in `state--finance.md`.
`corpus/sources/state--asset-freezing.md`: freezing of assets against terrorism, international restrictive measures (MH-3127).
`corpus/sources/state--registers-and-travel.md`: personal documents, registers, travel documents, aliens and asylum.
`corpus/sources/state--education.md`: education, preschool and adult education, scientific research.
`corpus/sources/state--courts-and-officials.md`: courts, the High Judicial and Prosecutorial Council, administrative procedure and disputes, misdemeanours, civil service, conflict of interest.
`corpus/sources/state--criminal-law.md`: the criminal code of BiH, international legal assistance, the Rome Statute.
`corpus/sources/state--medicines-practice.md`: bylaws on medicines (clinical trials, adverse reactions, manufacture, wholesale, quality, waste, inspection; MH-3090).
`corpus/sources/state--social-security.md`: social security conventions taken over from Yugoslavia (MH-3035); social aid for persons under international protection (MH-3313).
`corpus/sources/state--medicines.md`: bylaws on medicines (authorisation, classification, labelling, advertising, prices, import, costs).
`corpus/sources/state--labour.md`: treaties on work and social rights (European Social Charter, ILO Convention 183, CEDAW).
`corpus/sources/state--health.md`: health treaties (biomedicine, MEDICRIME, tobacco, water and health; MH-3088; International Health Regulations; MH-3320); narcotic drugs (MH-3087).
`corpus/sources/state--money-laundering.md`: conventions on money laundering and the financing of terrorism (UN 1999, Council of Europe 141 and 198; MH-3138).
`corpus/sources/state--constitutional-law.md`: immunity, the law on a vacancy in the Presidency.
`corpus/sources/state--human-rights.md`: general human rights treaties (Covenant on Civil and Political Rights, European Convention with its protocols).
`corpus/sources/state--elections.md`: by-laws of the Central Election Commission (MH-2864, MH-2866), the financing of political parties (MH-2867); the election law's earlier acts are in `state--courts-and-officials.md` (MH-2438).

## Labour bylaws (MH-68, MH-257)

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| state Zakon o radu u institucijama BiH čl. 9 st. 2 | Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama BiH (Council of Ministers) | Službeni glasnik BiH 19/12 | **Ingested** from the free act page of sluzbenilist.ba |
| state Zakon o radu u institucijama BiH čl. 54 st. 1 | Odluka o uslovima i načinu prijema pripravnika VII stepena stručne spreme u radni odnos u institucije BiH (Council of Ministers) | Službeni glasnik BiH 52/05, 102/09, 9/15 | **Not freely available as a full text** (MH-257). 9/15 is free HTML (sluzbenilist.ba `akt/aP2mJe2XriE=`) and only amends 52/05 and 102/09. The 102/09 issue page lists the title and has no act link. 52/05 predates the free act pages. No other amendment of this title in the act lists that could be read, 2010–2026 (9/15 only). The amendment was not ingested on its own |
| state Zakon o radu u institucijama BiH čl. 104 st. 2 | Odluka o načinu i postupku ostvarivanja prava na naknadu za porodiljsko odsustvo u institucijama BiH (Council of Ministers) | Službeni glasnik BiH 95/10, 10/13, 44/15, 61/18 (an earlier decision of the same title is 58/09) | **Ingested** from the free act pages (not an official consolidation): 95/10 with 10/13, 44/15 and 61/18 applied by `labour_bylaws.py` (8 edits). 95/10 is the decision that cites čl. 104 st. 2; the later amendments name it. 58/09 (17 June 2009) cites the salary law and čl. 50 st. 1 and not čl. 104; its issue page has no act link. The text was read from the Ministry of Finance and Treasury's copy (mft.gov.ba attachment, Wayback snapshot of 24 July 2022, old YU font) and is not the text taken. 95/10 does not say it repeals 58/09. No later amendment in the act lists that could be read, 2010–2026 (61/18 is the last) |

## Law on the prohibition of discrimination (MH-1788)

`corpus/state/zakon-o-zabrani-diskriminacije`, built by `scripts/corpus/state_discrimination.py` (edits: `scripts/corpus/amendments/state-zakon-o-zabrani-diskriminacije.json`). Read on 2026-12-25.

| Text | Where | Use |
|---|---|---|
| Consolidated text of September 2016 (59/09, 66/16) | parlament.ba, `lawId=1100` (`DownloadDocument` URL in `meta.json`), unofficial | The text |
| 66/16 (6. 9. 2016) | `https://www.sluzbenilist.ba/page/akt/GZufCWKyq0Y=`, free | Its wording replaces the consolidation's in the provisions it wrote |
| 59/09 (28. 7. 2009) | act list only; `lawId=866` of parlament.ba gives the dates of adoption without a text; the issue's PDF needs a subscription | Not read |
| A copy of 59/09 as published | a law office, `advokatvukajlovic.ba/wp-content/uploads/2019/07/ZAKON-O-ZABRANI-DISKRIMINACIJE-BIH.pdf`; č, ć and đ are lost | Comparison only: the provisions 66/16 did not touch agree letter by letter |

- **The consolidation is not the gazette's wording** where 66/16 wrote a provision: it prints those in other words ('osoba', 'načelo', 'tužitelj' for 'lice', 'princip', 'tužilac').
- **Not used**: the High Judicial and Prosecutorial Council's copy (`csd.pravosudje.ba`, article 145568), whose wording follows neither text; the OSCE's Croatian edition; the Ministry of Human
  Rights and Refugees' site and fuzip.gov.ba, which did not give the file to the runner.
- **Amendment check**: act lists 2009–2026 (`gazette_toc.py --gazette bih --match DISKRIMINACIJ`): 66/16 only; 24/25 (25. 4. 2025) still cites 59/09 and 66/16. Issues not conclusive are in `meta.json`.
- **Bylaws found**: on collecting data on cases of discrimination and on bringing regulations into line, next section (MH-1791); internal rulebooks of the Indirect Taxation Authority 33/20 and of the Ministry
  24/25, not ingested.
- **Not searched**: decisions of the Constitutional Court of BiH on this law.

## Data on cases of discrimination, guidelines (MH-1791)

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o načinu prikupljanja podataka o predmetima diskriminacije | 51/23 (`tXBohz4nh78h77fNwWnJU=`) | **Ingested** (17 articles, forms 1 and 2), `state_discrimination_data.py`; every line found in the free PDF of the issue |
| The rulebook of the same title | 27/13 (`D5ModUxXAFs=`) | Not ingested: repealed by 51/23 čl. 16 |
| Odluka o usvajanju Smjernica za usklađivanje propisa sa Zakonom o zabrani diskriminacije | 69/24 (`bo6GeE3UJWs=`) | Not ingested, read whole: its three articles adopt the guidelines, charge the Ministry with monitoring and set the entry into force; the guidelines advise drafters ('trebao bi', questions, examples) and set no duty beyond the law's |

- **Amendments**: act lists to 2026 (section above) show none to 51/23.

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
| state | Uputstvo o postupanju u procedurama za uvoz lijekova i medicinskih sredstava humanitarnog karaktera … (Council of Ministers) | 54/14 | act list only | Ingested by MH-3089 (`state--medicines.md`); at MH-653 not read (humanitarian imports; not needed for BIH-0579, whose import consent cases exclude humanitarian aid, 71/12 čl. 14 st. 2) |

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

## Communications law (MH-1638)

`corpus/state/zakon-o-komunikacijama`, built by `scripts/corpus/state_communications.py` (edits: `scripts/corpus/amendments/state-zakon-o-komunikacijama.json`).
FBiH Krivični zakon čl. 363 st. 1 is the provision that led to it. Read on 2026-12-25; W = `https://web.archive.org/web/2020id_/http://www.mkt.gov.ba/Content/OpenAttachment?id=`.

| Text | Where | Use |
|---|---|---|
| 31/03 (21. 10. 2003) | Federal Ministry of Culture and Sports, `https://fmks.gov.ba/wp-content/uploads/2013/06/41.pdf`, text layer, not a gazette page | The base text |
| 31/03 | Ministry of Communications and Transport, W`04a112dc-2a46-42d7-9085-78ab2b2b94bd&lang=bs` | Compared word by word: one list label differs (čl. 2 st. 2) |
| 75/06 (19. 9. 2006) | The same Ministry, W`ab956751-48b0-40a8-9537-3f69d452db5b&lang=bs`; its letters with diacritics come out as other signs | Applied |
| 32/10 (22. 4. 2010), 98/12 (10. 12. 2012) | sluzbenilist.ba, `/page/akt/0LsYLohz4nh78h779L7ic=`, `/page/akt/vclwItzubYc=` (the page ids need their last `=`, else error 500) | Applied |

- **No official consolidated text**: not on the Parliamentary Assembly's list of consolidated laws (all pages read). A private site has one; not used.
- **Amendment check**: act lists 2003–2026 (`gazette_toc.py --gazette bih --match KOMUNIKACIJ`) show only 75/06, 32/10 and 98/12. The issues without a conclusive list are in
  `meta.json`; all are older than the Agency's rule of 23. 9. 2026 (75/26, `/page/akt/JcS2pZmZe9Y=`), which cites the law with these three amendments only.
- **Announced**: the Ministry opened a consultation on a draft of further amendments on 8. 3. 2024; none was published by the check above.
- **mkt.gov.ba** (list `Content/Read/zakoni-i-podzaknosti-akti`), rak.ba and docs.rak.ba do not answer from the runner; the Internet Archive has the first.
- **Not ingested**: the bylaws under the law (rules of the Agency; the Council of Ministers' decision on lawful interception, 104/06).
- **Case law on čl. 46** (MH-2681, 2026-12-28): Constitutional Court of BiH, AP 4275/11 (26 February 2015), `https://www.ustavnisud.ba/uploads/odluke/_bs/AP-4275-11-726370.pdf`, read whole; found by a web search. Used for BIH-2811 to 2813, not ingested.
  It quotes parts of the Agency's rulebook on breaches of licences (18/05).
- **Not found** (one web search, MH-2681): the overview of breaches and fines adopted by the Council of Ministers (čl. 46 st. 3 tač. d).

## Personal data protection law (MH-1424)

| Act | Gazette | Status |
|---|---|---|
| Zakon o zaštiti ličnih podataka | 12/25 (`https://www.sluzbenilist.ba/page/akt/aCRNh0ohz4nh78h77P7BE=`) | **Ingested** (122 articles), `fetch_act.py --title-below`; every line but one (a full stop for a semicolon, čl. 4 tač. i) found in the free PDF of the issue |
| The earlier law 49/06, 76/11, 89/11 | — | Not ingested; ended by 12/25 čl. 119 st. 1 |
| Odluka on processing that needs an impact assessment (the Agency); Odluka on states with an adequate level of protection (Council of Ministers) | 70/25; 84/26 | Ingested by MH-105 (below) |

- **Amendments**: act lists 2025–2026 (`gazette_toc.py --gazette bih --match 'LICNIH PODATAKA'`, 2026-12-25) show none. Not checked: 2025: 19, 27, 55, 61, 80; 2026: 1, 5.

## Council of Europe treaties on personal data (MH-2853)

`scripts/corpus/data_protection_treaties.py` (`--offline` uses `raw/`; its corrections of the text layer are in `data_protection_treaties_fixes.json`). Full URLs in each `meta.json`.

| Treaty | Međunarodni ugovori | Status |
|---|---|---|
| Convention 108 (ETS 108), 1981 | consent 3/04 (62/04), ratification 7/04, item 52 | **Ingested** (27 articles); in force for BiH since 2006 |
| Its amendments of 15 June 1999 (accession of the European Communities) | the same decision | **Ingested** as an act of its own (6 articles); not shown to be in force |
| Additional Protocol (ETS 181), 2001 | consent 3/04 (61/04), ratification 7/04, item 51 | **Ingested** (3 articles); in force for BiH since 2006 |
| Amending Protocol (CETS 223), 2018 | consent 5/22, ratification 7/22, item 52 | **Ingested** (40 articles and the Dodatak); **not in force** on 2026-12-29 |

- **Source**: the act pages have only the decisions; the texts are in the free PDFs of the whole issues (`PdfDownload?BrojIzdanja=7&NivoIzdavanja_FK=7&GodinaIzdanja=2004`, `…2022`), three language editions one after
  another, the Bosnian first. 7/04 is in the old Latin YU font; 7/22 gives č, ž, đ as 'ĉ', 'ţ', 'Ċ'. The English originals (`rm.coe.int/1680078b37`, `1680080626`, `16808ac918`) were read next to them.
- **CETS 223 in force?** No. Čl. 37 asks for all Parties or, from 11 October 2023, for 38; the Convention's Committee counted 34 in June 2026 (`rm.coe.int/t-pd-2026-50rapabr-en/48802c2217`; the last was Moldova, 15 May 2026),
  and web searches of 2026-12-29 found no later one.
- **Early application by BiH**: a notice on coe.int says that BiH handed over its instrument on 7 July 2023 and is 'among the five State Parties already applying the provisions of the amending Protocol' (čl. 37 st. 3: only
  towards Parties with the same declaration). Read only as a search engine quotes it. The declaration was not found.
- **Dates for BiH**: coe.int gives 1 July 2006 for the Convention (as a search engine quotes it), eucrim.eu gives 1 June 2006 for ETS 181. The two do not fit together well, and the Treaty Office's list was not readable.
- **Not readable**: coe.int (treaty lists, reservations and declarations, country pages) answers automated requests with 403; web.archive.org was offline on the day; treatydatabase.overheid.nl gave 404 for the two treaty numbers tried.
- **Amendments and denunciation**: act lists of Međunarodni ugovori 2001–2026 (`gazette_toc.py --gazette mu --match PODATAKA`, 2026-12-29) name no other act on these treaties; issues not checked are in `meta.json`.

## Data protection laws (MH-104)

Searched on 2026-12-26 for a law on personal data below the state level: **none found**, so nothing was ingested. The state Zakon o zaštiti ličnih podataka 12/25 ("Personal data protection law (MH-1424)" above)
binds the bodies of every legal order (čl. 4 tač. i, čl. 6 st. 1).

| Legal order | Read by title | Result |
|---|---|---|
| State | Act lists of Službeni glasnik BiH 2025–2026; not readable: 2025: 19, 27, 55, 61, 80; 2026: 1, 5 | no amendment of 12/25 |
| FBiH | Act lists of Službene novine FBiH 1996–2026 (2,651 issues); not readable: 72/12, 90/18, 59/19, 61/19, 4/22, 5/22 | no law; rulebooks of single bodies only |
| RS | Act lists of Službeni glasnik RS 1992–2026 (3,357 issues), also the raw text of each page; the National Assembly's list of adopted laws ('ličnih podataka', 'podataka o ličnosti', 'podataka') | no law; rulebooks of single bodies only |
| Brčko | The Assembly's register of laws (`skupstinabd.ba`) | no law |

- **Patterns** (folded titles): ličnih / osobnih podataka, podaci o ličnosti, podataka o osobama / licima, zaštita … podataka, privatnost. A rule on personal data inside a law with another title is not found this way.
- **Rulebooks met on the way** (titles only, texts not read; leads for MH-105): RS: Ministry of the Interior 78/09; Insurance Agency 66/10, 61/16 and a new one, 116/25; Ministry of Education and Culture 40/17, 89/21;
  Agency for the management of seized property 66/17; Republic Public Prosecutor's Office 73/26. FBiH: Civil Service Agency 33/13, 101/17; Ministry of Health 3/14 (donors and recipients of organs).
- **RS act lists without a body heading**: `gazette_toc.py --gazette rs` reports 145 issues of 1992–2003 and 33 of 2004–2026 as unchecked because their pages list the titles without the line in capitals that names the issuing body.
  The titles are there: search the page text itself before calling such an issue unread.

## Criminal procedure and execution of sanctions (MH-92)

- **Zakon o krivičnom postupku BiH**, Službeni glasnik BiH 3/03 to 65/18. **Ingested** from the Parliamentary Assembly's unofficial
  consolidated text of March 2023 (`parlament.ba`, lawId 1198; deleted words struck through, `struck_text.py`). The Prosecutor's Office of
  BiH keeps 3/03, most amending laws and its own unofficial consolidated text to 65/18 as PDFs with a text layer
  (`tuzilastvobih.gov.ba/files/docs/Zakon_o_krivicnom_postupku_BiH_preciscena_nezvanicna_verzija_65_18_S.pdf`; lists: `tuzilastvobih.gov.ba/?opcija=sadrzaj&kat=4&id=37` to `45`).
- **Zakon BiH o izvršenju krivičnih sankcija, pritvora i drugih mjera**, 22/16, official consolidated text. **Ingested** from the gazette's
  free act page (`sluzbenilist.ba/page/akt/nxzL3ohz4nh78h77xsoaU=`), compared with the same office's copy of the gazette pages.
- **Amendments**: none after 65/18 and 22/16 in the act lists 2003–2026 (inconclusive issues in `meta.json`). 90/24, sometimes named as an
  amendment of the procedure law, amends the Council of Ministers' decision on the costs of criminal procedure (44/05); not ingested.
- Recipe: `scripts/corpus/criminal_procedure_laws.py`. The bylaws under both laws were not looked for.

## Data protection bylaws: the dependency check (MH-105)

Tier 1 check of what the state Zakon o zaštiti ličnih podataka 12/25 leaves to a bylaw, 2026-12-26. Taken in only where a provision of the law cannot be decided without the bylaw. Act lists of Službeni glasnik BiH 2025–2026, by title and by
the Agency as issuing body (`gazette_toc.py --body 'AGENCIJA ZA ZASTITU'`: 70/25 is its only act); not readable: 2025: 19, 27, 55, 61, 80; 2026: 1, 5.

| Provision of 12/25 | Bylaw | Decision |
|---|---|---|
| čl. 47 st. 1, 3; čl. 92 st. 1, 3 | Odluka o listi država … u kojima je osiguran adekvatan nivo zaštite ličnih podataka, 84/26 (`https://www.sluzbenilist.ba/page/akt/kLKAjqYAh4E=`) | **Ingested**, 3 articles. It decides whether a transfer to a given state is free or needs the safeguards of čl. 48–51 |
| čl. 37 st. 1, 3, 4 | Odluka o utvrđivanju i javnoj objavi spiska obrada za koje je potrebno provesti procjenu uticaja …, 70/25 (`https://www.sluzbenilist.ba/page/akt/5Pj6Q6z7NKA=`) | **Ingested**, points I–III. It makes the assessment compulsory in cases čl. 37 st. 3 does not name |
| čl. 37 st. 5 (processing that needs no assessment); čl. 30 st. 8, 48 st. 3 (standard clauses) | none in the act lists | Optional powers; the law can be applied without them |
| čl. 43, 44 st. 6, 45 st. 4 (criteria for accreditation and certification) | none in the act lists | Not needed: technical |
| čl. 97 st. 6 (the Agency's internal organisation); čl. 102 st. 2 (complaint form) | none in the act lists | Not needed: a narrow institutional rule, a form |
| The five bylaws of the earlier law (51/09, 52/09, 67/09) | — | Ended by čl. 119 st. 2; 67/09 was already in the corpus (MH-1733) |

- **FBiH, RS, Brčko**: no law of their own on personal data (MH-104), so no core provision there waits for a bylaw. The rulebooks of single bodies listed under MH-104 are narrow institutional rules: not ingested, texts not read.
- **Findings**: none of the findings that cite 12/25 turns on a bylaw under it; they set another act against the law itself.
- **Text**: act pages of sluzbenilist.ba, `fetch_act.py`, each line compared with the free PDFs of the issues (`/page/PdfDownload?BrojIzdanja=70&NivoIzdavanja_FK=1&GodinaIzdanja=2025`, `84`, `2026`). The act page of 84/26 mistypes two item labels; the PDF is followed.
- **azlp.ba** (the Agency's site) did not answer from the runner, so lists it published only there were not seen.
## Law on gender equality (MH-2331)

`corpus/state/zakon-o-ravnopravnosti-spolova-u-bosni-i-hercegovini`, built by `scripts/corpus/access_to_information.py --only state`. Read on 2026-12-26.

| Text | Where | Use |
|---|---|---|
| Official consolidated text 32/10 (of 16/03 and 102/09) | `https://www.sluzbenilist.ba/page/akt/Ogl6BLfO0gztz5k76kjn45hI=`, free | The text |
| 72/12, 'Jedinstvena pravila …' of the Ministry for Human Rights and Refugees | act list of 72/12 | A bylaw, not an amendment; not ingested |

- **Amendment check**: act lists of Službeni glasnik BiH 2009–2026 (`gazette_toc.py --match "RAVNOPRAVNOSTI S?POLOVA"`): nothing after 32/10; inconclusive issues in `meta.json`.
- **Dates of single articles** (MH-2482, 2026-12-27): the original law 16/03 (published 16. 6. 2003, in force on the eighth day) and 102/09 were read in the English translations of the OHR,
  `https://www.ohr.int/ohr-dept/legal/laws-of-bih/pdf/008 - HUMAN RIGHTS OMBUDSMAN OF BOSNIA AND HERZEGOVINA/`, files `BH LAW ON GENDER EQUALITY IN BOSNIA AND HERZEGOVINA 16-03.pdf` and
  `BH Law on Amendments to the Law on Gender Equality 102-09.pdf`. Used for dates only, not ingested. 102/09 replaced čl. 1, 3, 4, 15, 19, 21, 23, 25, 27 and parts of čl. 2 (old numbers), added čl. 3a to 3e and deleted čl. 17, 20, 24.
  So today's čl. 20 (old 15: the 40 %) and čl. 29 (old 27: the criminal offence) have the text of 102/09, and čl. 30 (old 28: the fines, tač. f and the amounts among them) that of 16/03.
- **Not read**: the PDF of the gazette (subscription); decisions of the Constitutional Court of BiH on this law; 16/03 and 102/09 in an official language.
