# Sources: Federation of BiH: health insurance, health institutions and workers, pharmacies, pensions

Part of `corpus/sources/fbih.md`, which names the other parts; moved here word for word.

## Health insurance laws (MH-123)

| Legal order | Act | Source | Status |
|---|---|---|---|
| fbih | Zakon o zdravstvenom osiguranju (30/97, 7/02, 70/08, 48/11, 36/18, 61/22) | Federal Ministry of Health, `/zakoni/4/zakon-o-zdravstvenom-osiguranju`: PDFs of the law and each amending act under `/uploads/files/`. 30/97 (`Zakon_o_zdravstvenom_osiguranju-30_97_1.pdf`) is the gazette pages 653–667 in the old YU font (`^lan`, `[`, `~`, and `‘` for ž, which `yu_font.py` does not map; Bosnian text, then Croatian from 'Članak 1.'); 7/02 and 70/08 are retyped (70/08 in its Croatian version, 'Ď' for đ); 48/11 and 61/22 are whole gazette pages with other acts (48/11 in the YU font); the text layer of 36/18 is broken (Cyrillic in fragments). **Amending acts taken from the Government's registers** (Bosnian): old register `2002/zakoni/zakon%20o%20izmjenama%20i%20dopunama%20zakona%20o%20zdravstvenom%20osiguranju_bos.htm` (7/02), `2008/zakoni/27bos.htm` (70/08), `2011/zakoni/15bos.html` (48/11), `2018/zakoni/10.htm` (36/18); new register `/bs/34-zakon-o-izmjeni-i-dopunama-zakona-o-zdravstvenom-osiguranju` (61/22, register 2022). The Ministry's 7/02 agrees with the register on the clauses compared. No official consolidated text found; act lists 1997–2026 show these five amending acts only (issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 unchecked) | **Ingested** (MH-340), consolidated by hand with `scripts/corpus/fbih_health_insurance.py` (61 edits) |
| fbih | Zakon o zdravstvenoj zaštiti (46/10, 75/13) | Federal Ministry of Health, `/zakoni/3/zakon-o-zdravstvenoj-zastiti`: `zakon_o_zdravstvenoj_zastiti_46-10 (1).pdf` (retyped, text layer; fonts map č, Č, ž, Ž, đ to 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ' and the bullet to U+F0B7, as the Ministry's copy of the infectious diseases law, MH-283; the footnote 'Zakon objavljen 02.08.2010.godine' is drawn inside čl. 3), `ZZZ_75_13.pdf` (gazette pages 3–4 of 75/13: Serbian, Bosnian and Croatian versions one after another). The act lists 2010–2026 show 46/10 and 75/13 only (hits for the Zakon o zdravstvenom osiguranju: 48/11, 36/18, 61/22, as on the Ministry's page; issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 unchecked) | **Ingested**, 75/13 applied (1 edit) |

## Health insurance bylaws (MH-124)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Odluka o utvrđivanju osnovnog paketa zdravstvenih prava (Parliament, 21/09); Pravilnik o načinu ostvarivanja prava iz obaveznog zdravstvenog osiguranja (Federal Ministry; dopuna 20/19; the base act is not in the act lists 2008–2026, so older); Naredba o standardima i normativima zdravstvene zaštite iz obaveznog zdravstvenog osiguranja (82/14, 107/14, 58/18, 1/26); Pravilnik o obimu prava na biomedicinski potpomognutu oplodnju na teret sredstava obaveznog zdravstvenog osiguranja (50/20, 21/22, 78/22); Sporazum o načinu i postupku korištenja zdravstvene zaštite van područja kantonalnog zavoda (Institute; amendments 14/17, 88/18, 27/22, 94/24, 2/26); Odluka o listi lijekova obaveznog zdravstvenog osiguranja (Government, 91/26 the latest) | Službene novine FBiH (act lists) | **No free official text found**: the gazette texts need a subscription; the Federal Ministry's list of acts names only the law, and its infertility page posts the rulebook financed from the Federation budget (a different act); zzofbih.ba posts the Institute's own decisions (co-financing, reimbursement of medicines, tariff) and the contribution-registration rulebook, not these | MH-395 below: 31/02 with 20/19 ingested; 21/09 and the Naredba found (MH-400, MH-401); 21/09 ingested (MH-400); the Naredba ingested with 107/14 and 58/18 (MH-401), moved to its Bosnian text and 1/26 applied (MH-411) |

## Health insurance bylaws, part 2 (MH-395)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Pravilnik o načinu ostvarivanja prava iz obaveznog zdravstvenog osiguranja (Federal Minister; čl. 35 st. 4, čl. 122) | 31/02, 20/19 | uip-zzh.com: 31/02 gazette pages (Bosnian only; old YU font, decoded by `yu_font.decode`; the text layer splits words, e.g. 'med i cine', corrected and listed in `meta.json`) and the 20/19 page (Serbian, Bosnian, Croatian; Unicode) | **Ingested** (42 + čl. 38a), 20/19 applied (1 edit) |
| fbih | Odluka o utvrđivanju osnovnog paketa zdravstvenih prava (Parliament; čl. 35 st. 2 of the law) | 21/09 | uip-zzh.com: the gazette pages, **Croatian version only** (13 pages, YU font; the text layer splits many words: 'provo - đenje', 'aktiv nosti', 'pro gram', 'rehab ilitacija'); mz.ks.gov.ba: a retyped Bosnian copy (Word, 20 pages, the Ministry's file `Odluka o utvrdjivanju Osnovnog paketa slnFBiH21-09.pdf`) that is not a gazette page. The decision is divided into points I.–XX. with annexes (the list of orthopaedic aids, the cost estimate) | **Ingested** (MH-400): the Croatian gazette text, 20 points stored as `čl. I`–`čl. XX`, 87 corrections of words the text layer splits or joins (each listed in `meta.json`) and checked against the Bosnian copy, which differs in language only; pp. 6–13 of the PDF are the annexes as scanned images (Prilog 1, the list of orthopaedic and other aids; Prilog 2, the cost estimate), not ingested; the act lists 2009–2026 show no amending act (six issues not conclusive, listed in `meta.json`) |
| fbih | Naredba o standardima i normativima zdravstvene zaštite iz obaveznog zdravstvenog osiguranja u Federaciji BiH (Federal Minister; čl. 35 st. 4) | 82/14, 107/14, 58/18, 1/26 | uip-zzh.com: 82/14 (pp. 36–52: the end of the Bosnian annex, the whole **Croatian** text with Prilog 1, the Serbian text to point IX) and 107/14 (p. 73, Croatian and Serbian, Unicode); its '58/18' file is one page of another act (a decision of the Federal Ministry of Agriculture on the veterinary medicines commission). **mz.ks.gov.ba** (Sarajevo Canton Ministry of Health, 'Propisi ministarstva'): 82/14 gazette pp. 20–36 with the whole **Bosnian** text (`files/2023-08/naredba_plava_knjiga.pdf`, text layer), 107/14 (`nomenklatura.pdf`) and 58/18 (`microsoft_word_-_broj058_stand_i_normat.pdf`), no 1/26. zzjzfbih.ba (FBiH Institute of Public Health): all of 107/14 (pp. 73–74 in three languages and Prilog 2). fmoh.gov.ba: 58/18 (`images/federalno_ministarstvo_zdravstva/novosti/dokumenti/Naredba_standardi_58_18.pdf`, pp. 21–37, three languages and the new Prilog 1). **1/26** (9. 1. 2026): found by MH-411 on **dztuzla.ba** (JZU Dom zdravlja Tuzla, a public health centre; news page 'Novi standardi i normativi u Federaciji Bosne i Hercegovine', `wp-content/uploads/2026/02/Standardi-i-normativi-iz-obaveznog-zdravstvenog-osiguranja-FBIH.pdf`): gazette pp. 106–133 as a **scan with no text layer** (Canon compact PDF: CCITT text masks over a JPEG background), holding the end of the Serbian text, the whole Bosnian text (pp. 106–107) and the new Prilog 1 and 2, not the Croatian text. Searched without result for 1/26 (MH-401 and MH-411): uip-zzh.com; fmoh.gov.ba (the news posts of December 2025 to May 2026, the list of acts, the law's page; in MH-401 also the Wayback Machine's captures of its `uploads/` and `images/` folders; the Wayback Machine was offline on 2026-12-16 during MH-411); mz.ks.gov.ba; zzjzfbih.ba; the cantonal health insurance institutes zzotk.ba (Tuzla: 'Pravni propisi', contracting and planning 2026, WordPress media search), zzofbih.ba (FBiH Institute for Health Insurance and Reinsurance: 'Dokumenti zavoda', 'Ostali dokumenti', media search), zzousk.ba (Una-Sana), zzobpk.ba (Bosnian-Podrinje), zzo.ba (Herzegovina-Neretva) and zzohbz.ba (Canton 10); the institutes of Zenica-Doboj, Central Bosnia, Posavina, West Herzegovina and Sarajevo Canton have no site found by web search or DNS (zzoks.ba does not resolve); web searches | **Ingested** (MH-401, Croatian; moved to the **Bosnian** text by MH-411): points I.–XVII. as `čl. 1`–`čl. 17`, with 107/14, 58/18 and 1/26 applied (16 edits; 1/26 transcribed from the scan, applies from 1. 1. 2027); Prilog 1 and 2 not ingested |
| fbih | Sporazum o načinu i postupku korištenja zdravstvene zaštite van područja kantonalnog zavoda (amendments 14/17, 88/18, 27/22, 94/24, 2/26) | Službene novine FBiH | Not on uip-zzh.com, mz.ks.gov.ba or the cantonal institutes' sites found by web search; 31/02 čl. 5 cites the agreement of the cantonal institutes as 41/01 | **No free official text found** |

## Pension and disability insurance laws (MH-129)

| Legal order | Act | Source | Status |
|---|---|---|---|
| fbih | Zakon o penzijskom i invalidskom osiguranju (13/18, 90/21, 19/22, 47/24, 19/25, 6/26) | Government of FBiH, old register `2018/zakoni/7.htm` (Bosnian; Croatian `7h.htm`), the text as published; 90/21 from the Parliament's PDF of the law as adopted (`/v2/userfiles/file/Usvojeni materijali_2021/Zakon-izm- PIO_bos.pdf`; the Government's 2021 register lists it without a page); 19/22, 47/24, 19/25, 6/26 from the new register (`/bs/10-zakon-o-izmjenama-i-dopunama-zakona-o-penzijskom-i-invalidskom-osiguranju`, `/bs/zakon-o-izmjeni-i-dopuni-zakona-o-penzijskom-i-invalidskom-osiguranju`, `/bs/12-zakon-o-izmjenama-zakona-o-penzijskom-i-invalidskom-osiguranju`, `/bs/4-zakon-o-izmjenama-i-dopuni-zakona-o-penzijsko-invalidskom-osiguranju`). The 6/26 page writes one 'č' decomposed (c + combining caron); `labour_bylaws.squeeze` now compares NFC. No official consolidated text found; act lists 2017–2026 show these five amending laws only, besides two special laws on pensions under the state Zakon o službi u Oružanim snagama BiH (25/22, 81/23), which do not amend it (issues 2018/090, 2019/059, 061, 2022/004, 005 unchecked) | **Ingested**, consolidated by hand with `scripts/corpus/pension.py` (41 edits) |

## Pension and disability insurance bylaws (MH-130)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Pravilnik o radnim mjestima na kojima se staž osiguranja računa sa uvećanim trajanjem, postupku utvrđivanja i postupku revizije radnih mjesta na kojima se staž osiguranja računa sa uvećanim trajanjem (Federal Ministry; čl. 33 st. 1, čl. 149) | 26/19 (it repealed 64/12), amended 13/20 ('o izmjenama i dopunama') and 63/25 ('o dopuni') | 26/19: the Ministry's download `fmrsp.gov.ba/?wpdmpro=pravilnik-o-radnim-mjestima-…&wpdmdl=5132` (Wayback 2021-05-17, 2022-07-05, 2024-08-29): the gazette pages 14–17 of issue 26/19 (19. 4. 2019), **a scan** (JPEG background with the text in CCITT layers; read in MH-130, legible). 63/25: the copy on the Sarajevo Canton Ministry of Interior's site (`mup.ks.gov.ba/sites/mup.ks.gov.ba/files/2025-08/Pravilnik o dopuni pravilnika o radnim mjestima …pdf`) answers 404 (2026-12-16, again in MH-414), and the Wayback Machine has no capture of it (CDX of `mup.ks.gov.ba/sites/mup.ks.gov.ba/files/`, MH-414). 13/20: not found (web searches for the title, MH-130 and MH-414) | **Not ingested**: a transcription of 26/19 without 13/20 and 63/25 would not be the text in force |
| fbih | Pravilnik o listi profesionalnih bolesti (Federal Ministry; čl. 51) | 45/19, dopuna 92/20; a new rulebook of the same title 91/26 (18. 11. 2026) | Not on the Ministry's captured downloads; web searches (MH-130, MH-414) found only the RS rulebook, a Croatian law and a 2020 news item on the dopuna (COVID-19) | **No free official text found** |
| fbih | Pravilnik o jedinstvenim kriterijima i pravilima postupka medicinskog vještačenja zdravstvenog stanja (Institut za medicinsko vještačenje zdravstvenog stanja; čl. 102 st. 2) and Uputstvo o provođenju postupka za ostvarivanje prava po osnovu invalidnosti i fizičke onesposobljenosti i provođenju postupka medicinskog vještačenja zdravstvenog stanja | 63/21; 46/18 | The Institute's site was not identified; web searches (MH-130, MH-414) found only a court decision that cites the Institute's 2010 rulebook | **No free official text found** |
| fbih | The Federal Pension Institute's rulebooks: Pravilnik o naknadi troškova sahrane (pogrebnih troškova) u slučaju smrti korisnika penzije (Government consent 47/18; amendments 48/22, 2/25, 21/26), Pravilnik o postupku i potrebnoj dokumentaciji za ostvarivanje prava na isplatu razlike penzije … do iznosa najniže penzije iz člana 81. (52/22, 31/25, 25/26); Pravilnik o postupku utvrđivanja i postupku revizije radnih mjesta … (96/18, 98/18, before the Ministry's 26/19) | Službene novine FBiH (act lists) | `mio.ba` does not resolve and has no captures | **No free official text found** |
| fbih | Odluke o usklađivanju penzija and o usklađivanju vrijednosti općeg boda (Institute, with the Government's consent; čl. 78, 79) | yearly | — | Not ingested: yearly amounts |

## FBiH rulebook on space, equipment and staff of health institutions (MH-495)

The Federal Minister of Health's Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene
djelatnosti u zdravstvenim ustanovama (Zakon o zdravstvenoj zaštiti čl. 55 st. (4)), which the USK Zakon o uvjetima za rad
Kantonalne bolnice (12/17) čl. 6 and 7 apply to the Cantonal Hospital, citing it as 26/12, 23/13, 90/13, 15/14, 82/14 and
83/15. Recipe: `scripts/corpus/fbih_health_facilities.py`. Searched on 2026-12-17: the act lists of Službene novine FBiH
2012–2026 (`gazette_toc.py --gazette fbih --from 2012 --to 2026 --match "PROSTORA, OPREME I KADRA" --match "BLIZIM UVJETIMA
PROSTORA" --match "BLIZIM USLOVIMA PROSTORA"`; issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive): the
rulebook in 26/12 (23. 3. 2012), its amendments 23/13 (Pravilnik o izmjeni), 90/13 (o dopuni), 15/14 and 82/14 (o izmjenama i
dopunama), 83/15 (o izmjeni), **58/18** (o izmjenama i dopunama) and **89/18** (o izmjenama), which the USK law does not
cite, and **a new rulebook of the same title in 5/20** (22. 1. 2020), whose čl. 221 repeals 26/12 with all eight acts, and
**a Pravilnik o izmjenama i dopunama of 5/20 in 1/26** (9. 1. 2026; after the Naredba o izmjenama i dopunama Naredbe o
standardima i normativima in the same issue), the only act amending it to 97/26. The Federal Ministry of Health's page of the Zakon o zdravstvenoj zaštiti (`fmoh.gov.ba/zakoni/3/…`)
posts only the repealed 26/12 (`uploads/files/Pravilnik_uvjetima_za_zdravstvene_ustanove.pdf`: gazette pp. 37–104, the
Croatian, Serbian and Bosnian texts, text layer); its list of regulations ('LISTA PROPISA - za WEB -azurirana 20072023.pdf')
cites the rulebook as 5/20. Web searches found 5/20 on uip-zzh.com only (the Uprava za inspekcijske poslove of Županija
Zapadnohercegovačka, an official cantonal body, already a source for MH-395), not on mz.ks.gov.ba, zzjzfbih.ba or the
Ministry's site.

**1/26 searched again on 2026-12-17 (MH-516).** Found on the site of the **Komora doktora stomatologije Federacije BiH**
(stomatoloskakomora.ba; the dental chamber, a professional body under the Zakon o stomatološkoj djelatnosti; WordPress, it
answers 406 to a bare `Mozilla/5.0` User-Agent and serves the PDF to the corpus User-Agent): its notice 'Novine u važećim
pravilnicima u oblasti stomatologije' of 12. 1. 2026 attaches `wp-content/uploads/2026/01/PRAVILNIK-ustanove-izmjena-2026.pdf`
(the Bosnian text, 11 pages, smallpdf export of a typed copy with a text layer, headed 'Službene novine Federacije BiH, broj
1/26', with the Ministry's number 02-02-7225-2/25 of 6. 1. 2026 and the minister's signature, not the gazette pages; SHA-256
`1ad52d0d…cc7d`) and the Pravilnik o dopuni Pravilnika o uvjetima za obavljanje privatne prakse of the same issue
(`…/Pravilnik-privatna-praksa-izmjena-2026-3.pdf`, not read). The notice says both were published on 6. 1. 2026 and enter
into force on publication; the act lists date 1/26 9. 1. 2026 and the copy's čl. 21 says the eighth day. Searched without
another copy: fmoh.gov.ba (the Wayback Machine's CDX of `fmoh.gov.ba/uploads/*` from 2025: every PDF and document
captured from 2025 on: the 46 hashed `file_manager` PDFs and documents by their text layer, the two scans captured in
2026 by their first page (a decision on funds of 31. 12. 2025 and a job notice), the other scans and two truncated files
by capture or creation date before 2026; the named `files/` uploads by title, the newest rulebook among them the
amendment of the immunisation rulebook, 53/25); uip-zzh.com (its four legislation pages
`zakoni-detaljno?id=1…6`: health uploads stop at November 2025; the CDX of `Datoteke/Legislativa/` holds only 5/20);
mzrss-zzh.com (the West Herzegovina Canton Ministry of Health: cantonal pharmacy rulebooks only); mz.ks.gov.ba (its page of
5/20, node 7664: **a 30-page scan of 5/20 with no text layer**, by its file name the gazette pages of 5/20,
`sites/mz.ks.gov.ba/files/2023-08/pravilnik_prostor_kadar_i_oprema_za_zdr._ustanove_sl._nov._fbih_5-20.pdf`, CCITT strips
too narrow for `g4.py`; no 1/26); vladahbz.com (Canton 10 Ministry of Health's regulations page: 26/12 and 15/14 only);
web searches for the title, the gazette number and phrases of the new čl. 118a. The act lists of 2026 were read again
(`gazette_toc.py --gazette fbih --from 2026 --to 2026`, 98 issues): 1/26 is the only act amending 5/20.

**The Bosnian text of 5/20 (MH-524).** Searched on 2026-12-17 for a Bosnian copy with a text layer: web searches for the
title with '5/20' and 'Član 1.' found only the uip-zzh.com copy (above) and the repealed 26/12; the Sarajevo Canton
legislation portal propisi.ks.gov.ba lists the rulebook (a search result, page
`content/pravilnik-o-bližim-uvjetima-prostora-opreme-i-kadra-za-osnivanje-i-obavljanje-zdravstvene`), but the site did not
answer the runner (timeout), the page answers 404 to a fetch from elsewhere, and the Wayback Machine has no readable capture
of it (its one capture answers 404, the Archive was 'Temporarily Offline' for the CDX of the site's files). So the act was
moved to the **scan on mz.ks.gov.ba** (node 7664; SHA-256 `985b7cb8…d239`, 30 pages = gazette pp. 44–73: the end of the
Serbian text, the whole Bosnian text from p. 44 to the signature on p. 73, 'MFP Locker @ Kanton Sarajevo', scanned
5. 2. 2020). Its pages are Konica Minolta mixed raster content: a JPEG background (baseline, quality 30) under a
2000 × 2700 CCITT mask with most of the text and small CCITT masks for pieces in another shade; part of the list dashes
are only in the JPEG background. `scripts/corpus/g4.py --place` draws all of it (`scripts/corpus/jpeg_gray.py` decodes the
background's luminance), and the text was transcribed by hand into
`scripts/corpus/transcribed/fbih-pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-5-20.txt`, checked by
`fbih_health_facilities.py` against the Croatian text (structure and numbers) and against the Bosnian text layer of p. 73
of the uip-zzh copy.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama (Federal Minister of Health) | 5/20 (22. 1. 2020; in force 30. 1. 2020) | mz.ks.gov.ba `sites/mz.ks.gov.ba/files/2023-08/pravilnik_prostor_kadar_i_oprema_za_zdr._ustanove_sl._nov._fbih_5-20.pdf`: gazette pp. 44–73, the **whole Bosnian text**, a scan with no text layer (above). uip-zzh.com `Datoteke/Legislativa/5_20251117_1012_pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-za-5-20.pdf`: gazette pp. 73–102, the end of the Bosnian text (čl. 219–222), the **whole Croatian text** and the start of a judgment of the Constitutional Court of the Federation; text layer with proper Unicode. The Serbian text (ending on p. 44, where the scan begins) is not ingested | **Ingested**, the **Bosnian** text transcribed from the scan (MH-524), 222 articles; until MH-524 the Croatian text (MH-495), now a check of the transcription |
| fbih | Pravilnik o izmjenama i dopunama Pravilnika o bližim uvjetima prostora, opreme i kadra … (Federal Minister of Health) | 1/26 (9. 1. 2026; in force 17. 1. 2026, applied from 1. 1. 2027 with the exceptions of its čl. 20) | The **Bosnian** text only: the dental chamber's typed copy (above; not the gazette pages). Not found on sluzbenilist.ba (subscription), fmoh.gov.ba, uip-zzh.com, mzrss-zzh.com, mz.ks.gov.ba, vladahbz.com, dztuzla.ba (MH-411) or in web searches (MH-495, MH-516) | **Applied** to 5/20 (MH-516; 25 edits); with the Bosnian text of 5/20 (MH-524) the act is in one language |
| fbih | The same title, 26/12 with 23/13, 90/13, 15/14, 82/14, 83/15, 58/18, 89/18 (repealed by 5/20 čl. 221 from 30. 1. 2020) | 26/12 … 89/18 | 26/12: the Federal Ministry of Health (above); the seven amending acts were not looked for | Not ingested (repealed) |

## FBiH pharmacy law (MH-802)

Službene novine FBiH 40/10 (14. 7. 2010), `corpus/fbih/zakon-o-apotekarskoj-djelatnosti`, built by `scripts/corpus/fbih_pharmacy.py`. Probed on 2026-12-22.

- **Text used**: the whole gazette issue 40/10, `https://uip-zzh.com/files/zakoni/2305/40-10.pdf` (Uprava za inspekcijske poslove of
  Županija Zapadnohercegovačka; text layer in the YU font, the law in Croatian, Serbian in Cyrillic and Bosnian; the text layer loses
  many word spaces), with the word spaces of the Ministry of Health of Kanton Sarajevo's retyped Bosnian copy (`https://mz.ks.gov.ba/node/7699`,
  `sites/mz.ks.gov.ba/files/2023-08/Zakon%2520o%2520apotekarskoj%2520djelatnosti%2520Sln%2520FBiH%252040-10.pdf`; the `%25` is part of the
  file name). The two agree letter for letter except for list dashes and hyphens at line ends.
- **Compared, not used**: the Government's old register, `https://fbihvlada.gov.ba/bosanski/zakoni/2010/zakoni/29bos.html` (Croatian
  `29hrv.html`), which prints every list with dashes, so 'tačka 4) stava 1.' has no target there, and has typing slips; the Federal Ministry of
  Health, `https://fmoh.gov.ba/zakoni/6/zakon-o-apotekarskoj-djelatnosti`, whose `Zakon_o_apotekarskoj_djelatnosti_40-10.pdf` is the Serbian
  version in Latin letters.
- **Amendments**: none in the act lists 2010–2026 (`gazette_toc.py --gazette fbih --match APOTEKAR --match LJEKARNI`; issues 2012/072,
  2018/090, 2019/059, 061, 2022/004, 005 not conclusive); neither Ministry's page names one.
- **Bylaws**: the Federal Minister's rulebooks 44/12 (with 23/13, 27/14, 36/19) and 41/12, see "FBiH pharmacy rulebooks (MH-873)".

## FBiH pharmacy rulebooks (MH-873)

`corpus/fbih/pravilnik-o-blizim-uvjetima-u-pogledu-prostora-opreme-i-kadra-kriterijima-za-osnivanje-i-obavljanje-apotekarske-djelatnosti` (44/12, 23/13, 27/14, 36/19) and
`corpus/fbih/pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-za-specijalizirane-trgovine-za-promet-medicinskim-sredstvima-na-malo` (41/12), built by
`scripts/corpus/fbih_pharmacy_rulebooks.py`. Probed on 2026-12-22.

- **44/12 and 41/12**: the Federal Ministry of Health's page of the law (`https://fmoh.gov.ba/zakoni/6/zakon-o-apotekarskoj-djelatnosti`),
  `uploads/files/Pravilnik_o_uvjetima_za_apotekarsku_djelatnost_44_12.pdf` and `Pravilnik_spec_trgovine_med_sredstvima_na_malo_41_12.pdf`:
  gazette pages with a Unicode text layer, Croatian, Serbian (Cyrillic) and Bosnian. The Bosnian text is used; the script compares it with the
  other two on every run (articles, paragraphs, items, numbers).
- **23/13, 27/14, 36/19**: the Ministry of Health of Kanton Sarajevo, `https://mz.ks.gov.ba/node/7661`, files under
  `sites/mz.ks.gov.ba/files/2023-08/`: `Izmjena%2520apotekarske%252023-2013.pdf`, `internacionalna_apoteka.pdf` (27/14),
  `microsoft_word_-_fbih_broj036_apoteke.pdf` (36/19). The `%25` is part of the file name. The PDF of 36/19 has a Type 3 vector font with no
  Unicode map: a text extractor returns nothing usable; the script injects a map of its 170 glyphs, read from a rendering.
- **Compared, not used**: `upfbihpravnapomoc.ba` (the employers' association, not official) has 27/14 and 36/19 with a text layer; both agree.
- **Amendments**: none other in the act lists 2010–2026 (`gazette_toc.py --gazette fbih --match APOTEKAR --match LJEKARN --match 'MEDICINSKIM
  SREDSTVIMA' --match SPECIJALIZIRAN`; issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive). Over all the years the
  tool takes more than ten minutes; run ranges of years in parallel with a shared `--cache`.

## FBiH rulebook on specialisations of health workers (MH-1159)

`corpus/fbih/pravilnik-o-specijalizacijama-i-subspecijalizacijama-zdravstvenih-radnika-i-zdravstvenih-saradnika`, built by
`scripts/corpus/fbih_specialisations.py`. The special regulation of the Zakon o zdravstvenoj zaštiti čl. 153 st. 2 and 155 st. 2. Probed on 2026-12-23.

| Issue | Published | Text used | SHA-256 |
|---|---|---|---|
| 75/20 | 19. 10. 2020 (in force 27. 10. 2020) | `https://fmoh.gov.ba/uploads/files/Pravilnik o spec. i subspec. zdravstvenih radnika i saradnika 75_20.pdf`, gazette pages with a text layer (Bosnian, Croatian, Serbian) | `2ed8816041dadfa6c985778d33a88739fd8da52b5502696a14d486d49bfed545` |
| 99/21 | 8. 12. 2021 (in force 16. 12. 2021) | **in part**: `https://fmoh.gov.ba/uploads/files/Pravilnik o pripravnickom stazu i strucnom ispitu zdravstvenih radnika 99_21.pdf`, gazette p. 45, where the end of the Serbian text (čl. 45b, 45c, čl. 3) stands above the next act | `805ef2e088ae85924b130f0cbca5116255ee5e0beb8d803d70215f161c1b6da7` |
| 53/26 | 15. 7. 2026 (in force 23. 7. 2026) | `https://fmoh.gov.ba/uploads/files/53-26.pdf`, gazette pages: only Prilog 2 (six subspecialisations of clinical radiology) | `68e440fd5b26155961f77fe53582f85580ff5e14445a96b107cfa9ee7d947b0a` |
| 84/26 | 23. 10. 2026 (in force 31. 10. 2026) | `https://fmoh.gov.ba/uploads/files/84-26.pdf`, gazette pages: only Prilog 2 (thoracic and breast radiology) | `49f7f6ec8f8235ad224b075041eb97c549550e67a2029b9f81a2ac2c3b4cfc75` |

- **99/21 čl. 1 and čl. 45a not read.** The whole act is at `https://uip-zzh.com/Datoteke/Legislativa/5_20251105_0941_pravilik-o-specijalizacijama-99-21.pdf`
  (Uprava za inspekcijske poslove of Zapadnohercegovački kanton; `…/5_20251105_0940_pravilnik-o-specijslizacijama-75-20.pdf` is its copy of 75/20), but on
  2026-12-23 from 16:46 to 17:44 UTC the site answered 503, 'Održavanje u tijeku', and the Internet Archive was offline. Not found on the
  Ministry's site, mz.ks.gov.ba, propisi.ks.gov.ba, ljkzedo.ba, ssdmis-zdk.ba, stomatoloskakomora.ba, dpfbih.ba or by web searches. Look again there first.
- **Looked again on 2026-12-23 (MH-1176), from 17:55 to 18:31 UTC:** the site still answered 503 (`retry-after: 3600`). The Internet Archive was up part of the time:
  no capture of the file (404), and its index lists one other file under `uip-zzh.com/Datoteke/Legislativa/` (the rulebook 5/20). Not on the Ministry's
  pages `/stranica/13`, `/14` and `/15`; four likely file names there (404); not on mz.ks.gov.ba/node/7690 (only the rulebook 7/03).
  The act list of the issue (`https://sluzbenilist.ba/page/i/L5qQ4Qohz4nh78h772jTk=`) gives the title 'Pravilnik o **dopunama** Pravilnika o
  specijalizacijama …': additions, no changes, by its title. A search engine shows excerpts of the file (a čl. 45a on the subspecialisation in
  psychotherapy); they are not the text and nothing here rests on them. Next search: MH-1184.
- **Where listed**: the Ministry's page `https://fmoh.gov.ba/stranica/13/specijalizacija`; its list of regulations of 20. 7. 2023 cites 75/20 and 99/21.
- **First page of 75/20**: drawn in overlapping tiles that cut letters at their edges; the recipe reads it letter by letter.
- **Prilog 1–3 (MH-1177)**: branches and duration only, read by `fbih_specialisations_annexes.py` from the text layer of the gazette pages on the same
  page (fetched 2026-12-23): `Prilog 1.1. - Specijalizacije za doktore medicine.pdf` (`a1a6a8d9dd6a5c74cb7fede0909d7583439f236a3d98163a0055cfa2b4e0345b`),
  `Prilog 1.2. - Specijalizacije za doktore stomatologije.pdf` (`73e6af3aab51246a9e2efe3463d88ca7fc1b45b0faf9f9f195e99ced8cafce00`),
  `Prilog 1.3. - Specijalizacije za magistre farmacije.pdf` (`dfe8ab5d75d4a4edc178fd2759df91f6c8a82d90b2e5cd2eaedd444c5c983228`),
  `Prilog 1.4. - Specijalizacije za ing. med. biohemije.pdf` (`0ae11300e863b0076de36052058a30e6896270a1d16ee6a8150a271cb5039a13`),
  `Prilog 2. - Subspecijalizacije za dr. medicine.pdf` (`9cd916cd7e8a0855f49098c3e2cef0cd6972f4d605ed35bf0a75b4f7e2dfba0f`),
  `Prilog 3. - Specijalizacije za zdravstvene saradnike.pdf` (`185a27535322081c190f97338e24ec248d015527e3fbba805bb82a9ee96ceeb1`); 53/26 and 84/26 as above.
  Each file begins and ends on a page it shares with the next annex.
- **Not ingested**: the teaching programmes of Prilog 1–3 and Prilozi 4–9 (the training booklets and forms), on the same page.
- **99/21, third search (MH-1184), on 2026-12-23 from 18:38 to 18:46 UTC:** uip-zzh.com answered 503 once more, then 429 (too many requests; again 429 after
  seven minutes, when the requests stopped). The Internet Archive's availability service knows no capture of the file; its index was offline. The Ministry's
  page `/stranica/13/specijalizacija` links 75/20, 53/26 and 84/26, not 99/21. Two web searches found no other copy. Next search: MH-1186.
- **99/21, fourth search (MH-1186), on 2026-12-24 at 16:56 UTC:** one request to uip-zzh.com, answered 503 ('Radovi u tijeku', `retry-after: 86400`); the
  Internet Archive was offline (503); the Ministry's page `/stranica/13/specijalizacija` still does not link 99/21. Čl. 1 and čl. 45a stay unread. No further
  search is filed: the gap is left to the maintenance rounds (`corpus/MAINTENANCE.md`, "Not checked, for the next round").
- **Amendment check**: act lists of Službene novine FBiH 2009–2026 (`gazette_toc.py --gazette fbih`, matches SPECIJALIZ, SPECIJALIST): no other
  amendment. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Earlier regulations since the law of 2010, not ingested**: 6/11 with 11/11, 17/11 (plan and programme), 22/11, 26/11, 82/11, 41/12, 79/12, 55/13, 52/14, 54/14 (Prilog 1), 84/14;
  then 62/15 with 26/19, which 75/20 čl. 48 ended. The 62/15 text is on `ssdmis-zdk.ba` and `zdk.ba`, the 6/11 text on `ljkzedo.ba` (search results, not read).
- **Seen on the same pages, not ingested**: 68/10, 81/10, 6/24 (specialisation at the applicant's own request), 69/12 (foreign nationals), 70/12, 106/21
  (recognition of training abroad), 102/13, 55/14, 99/19 (criteria for admitting trainees).

## FBiH rulebook on leasing the capacities of health care institutions (MH-1505)

`corpus/fbih/pravilnik-o-blizim-uvjetima-i-postupku-davanja-u-zakup-kapaciteta-zdravstvenih-ustanova`, Službene novine FBiH 28/12 (30. 3. 2012; in force
7. 4. 2012), built by `scripts/corpus/fbih_health_lease.py`. The rulebook of the Zakon o zdravstvenoj zaštiti čl. 134 st. 4. Probed on 2026-12-24.

- **Text used**: gazette pp. 22–23 posted by the Ministry of Health of Kanton Sarajevo, `https://mz.ks.gov.ba/node/7663`, file under
  `sites/mz.ks.gov.ba/files/2023-08/`: `Pravilnik%2520o%2520uvjetima%2520i%2520postupku%2520davanja%2520u%2520zakup%2520slnfbih%252028-12.pdf`
  (the `%25` is part of the file name; SHA-256 `322709bc81a8c5ceb1148bb272b096507c199e1fc2a467400edac0b8f143cf7e`). Unicode text layer: the whole
  Bosnian text and the Croatian one up to čl. 8 st. 2, where the file ends; the Serbian text is not in it.
- **Not found elsewhere**: the Federal Ministry of Health's page of the law (`https://fmoh.gov.ba/zakoni/3/zakon-o-zdravstvenoj-zastiti`) does not
  post it; its list of regulations of 20. 7. 2023 cites it as 28/12 with no amendment. uip-zzh.com answered 503 (its lists were not read).
- **Amendments**: none in the act lists 2010–2026 (`gazette_toc.py --gazette fbih --match ZAKUP --match KAPACITET`; issues 2012/072, 2018/090,
  2019/059, 061, 2022/004, 005 not conclusive).
- The Ministry's regulations are the pages `https://mz.ks.gov.ba/node/<n>`, n about 7640–7720, one act each (the title is in `<title>`): a quick
  way to look for a federal health bylaw.

## FBiH rulebook on the conditions for private practice (MH-1844)

`corpus/fbih/pravilnik-o-uvjetima-za-obavljanje-privatne-prakse-grupne-privatne-prakse`, built by `scripts/corpus/fbih_private_practice.py`. Probed on 2026-12-25.

| Issue | Text used | SHA-256 |
|---|---|---|
| 104/13 (30. 12. 2013) | `https://mz.ks.gov.ba/node/7554`, `…/files/2023-08/grupna%2520praksa.pdf`: gazette pages, text layer, the whole Bosnian text | `bcc578914463…` |
| 104/13, Croatian (compared) | vladahbz.com `Pravilnik o privatnoj praksi 104-13.pdf`, Wayback capture 20210927163747 | `2ca45150affb…` |
| 16/14 (28. 2. 2014) | vladahbz.com `broj 16-14.pdf`, Wayback capture 20210927153135, text layer; node 7554 has the page as vector outlines | `2ad6be479681…` |
| 66/15 (28. 8. 2015) | node 7554, `broj-izmjene_66.pdf.pdf`: gazette pp. 14–15 as vector outlines, rendered and transcribed | `201e5125c7b3…` |
| 1/26 (9. 1. 2026) | the dental chamber's typed copy, `stomatoloskakomora.ba/wp-content/uploads/2026/01/Pravilnik-privatna-praksa-izmjena-2026-3.pdf` | `f8b6f3556465…` |

- **Not used**: uip-zzh.com has 66/15 but answered 503 (`retry-after: 86400`). vladahbz.com, ljkzedo.ba and kdzifbih.ba answered with a bot check, which was
  not passed; the Wayback captures of the first were used. The Ministry's list page `mz.ks.gov.ba/propisi/propisi-ministarstva?page=3` shows each act's files.
- **Amendments**: none other in the act lists 2010–2026 (`--match 'PRIVATNE PRAKSE' --match 'PRIVATNU PRAKSU'`; the six usual issues not conclusive).

## FBiH law on records in health care (MH-2168)

`corpus/fbih/zakon-o-evidencijama-u-oblasti-zdravstva`, Službene novine FBiH 37/12, built by `scripts/corpus/fbih_health_records.py`. Probed on 2026-12-26.

- **Text used**: gazette pages of the Federal Ministry of Health, `https://fmoh.gov.ba/uploads/files/Zakon_o_evidencijama_oblasti_zdravstva_37_12.pdf`
  (SHA-256 `c440039ca8e7…`): Unicode text layer, all three language versions. The page of the law (`/zakoni/16/…`) links nothing else.
  The scan on lkhnzk.org was not needed.
- **Amendments**: none in the act lists 2012–2026 (the six usual issues not conclusive). Rulebooks seen there (sources: MH-2176, `fbih--health-records.md`): 61/18 (3. 8. 2018),
  two (basic medical documentation; individual report forms), each amended in 72/22 (9. 9. 2022).
  A search engine lists the second under `mup.ks.gov.ba/sites/mup.ks.gov.ba/files/2023-05/fmz-pravilnik-o-obliku-i-nacinu-vodenja-obrazaca-sl-n-61-18-.pdf`;
  the address answered with an HTML page.

## FBiH law on dentistry (MH-2281)

`corpus/fbih/zakon-o-stomatoloskoj-djelatnosti`, Službene novine FBiH 37/12, built by `scripts/corpus/fbih_dentistry.py`. Probed on 2026-12-26.

- **Text used**: gazette pages of the Federal Ministry of Health, `https://fmoh.gov.ba/uploads/files/Zakon_o_stomatoloskoj_djelatnosti_37_12.pdf`
  (SHA-256 `9b258977a912…`): Unicode text layer, the whole text in Bosnian, Croatian and Serbian. The page of the law (`/zakoni/17/…`) links nothing else;
  the dental chamber (`stomatoloskakomora.ba/zakoni-o-zdravstvu/`) posts the same file.
- **Amendments**: none in the act lists 2012–2026 (`gazette_toc.py --gazette fbih --match STOMATOLO --match DENTALN`; the six usual issues not conclusive).

## The law on the basics of social protection, civilian victims of war and families with children (MH-1536)

`corpus/fbih/zakon-o-osnovama-socijalne-zastite-zastite-civilnih-zrtava-rata-i-zastite-porodice-sa-djecom`, built by `scripts/corpus/fbih_social_protection.py`. Probed on 2026-12-24.

| Text | Where | Use |
|---|---|---|
| 36/99 (6. 9. 1999), Bosnian | Government's old register, `…/bosanski/zakoni/1999/zakoni/zakoni%20x/zak%20o%20osnovama%20soc%20zastite.htm`, Wayback snapshot 20090501073421 | base text; it has no diacritics |
| 36/99 retyped in Croatian; gazette pages of 54/04 (16. 10. 2004), 39/06 (26. 7. 2006), 14/09 (11. 3. 2009), 45/16 (10. 6. 2016, Croatian only), 40/18 (25. 5. 2018) | one PDF, `https://centar.ba/upload/modules/documents/2023/921353dd00a761bbca5aa293e5054ae3.pdf`; the same file (SHA-256 `001c510326e1e90ee80822b8a8eb463dd3cbd013d3ed3bbbda227a3a58584786`) on `https://api.fmrsp.gov.ba/files/159fa462-2bc1-4b88-bc3b-963e8732b7c0` | 54/04, 39/06, 14/09, 40/18 applied |
| 45/16, Bosnian | old register, `…/2016/zakoni/13.html`, Wayback snapshot 20191025113647 | applied |
| 16/23 (8. 3. 2023), not named in the issue | `https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2023/socijalna%20za%C5%A1tita-irfan-bos.pdf` | applied; as adopted, gazette page not read |

**Laws that ended parts of it**: ending clauses read, **not ingested** except 52/22 (MH-1537) and 13/25 (MH-1547). The files are `https://api.fmrsp.gov.ba/files/<id>` (Federal Ministry of Labour and Social Policy; it answers
intermittently and sends no intermediate certificate: add the Sectigo one, do not switch verification off).

| Law | File |
|---|---|
| Zakon o hraniteljstvu u FBiH 19/17 (15. 3. 2017), čl. 59, 61 | `ddef10da-49e2-4b5a-ba1a-2abae77f4e53` (scan, no text layer); ingested from other copies (MH-1548, `fbih--social-protection.md`) |
| Zakon o zaštiti civilnih žrtava rata u FBiH 60/23 (9. 8. 2023), čl. 57, 58 | `79b85d55-7aca-4617-8278-d57aac8a6ebc` |
| Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u FBiH 13/25 (21. 2. 2025), čl. 53; amended by 36/26 (15. 5. 2026) | `15cd5886-d1e0-4075-a283-74f6f0d93d00`; the amendments as adopted: `https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2026/Prijedlog%20zakona%20jedinstvena%20nacela_invalidi-%20bos.pdf` |
| Zakon o ustanovama socijalne zaštite FBiH 64/22 (12. 8. 2022): federal institutions, this law applied subsidiarily | `98090831-b9be-4e14-80d3-872682bea259` |

- **Act lists** 1999–2026 (`gazette_toc.py --gazette fbih`): no other amendment; not conclusive 2012/072, 2018/090, 2019/059, 061, 2022/004, 005.
- **Bylaws seen, not ingested**: 46/05, 39/09, 73/10 (Pravilnik o ocjenjivanju oštećenja organizma, for čl. 18a ff.), 55/06. Constitutional Court of BiH U 9/12 on the old čl. 18d st. 4: not read.
- `propisi.ks.gov.ba` answered 404; `fbihvlada.gov.ba` asks for a browser: Wayback copies used.

## The law on the protection of civilian victims of war (MH-1546)

`corpus/fbih/zakon-o-zastiti-civilnih-zrtava-rata`, built by `scripts/corpus/fbih_civilian_victims.py`. Probed on 2026-12-24.

- **Text**: `https://api.fmrsp.gov.ba/files/79b85d55-7aca-4617-8278-d57aac8a6ebc` (SHA-256 `78da55b4c8c9b160f415ad44eff7d55433884976fce68a322598a05fe0c3dce0`), eight gazette pages of 60/23 with a text layer in Unicode: the end of the
  Cyrillic print (čl. 51 st. 4 to 58), the whole Bosnian one, then other acts. The two prints differ in čl. 52–58 only in 'opštinski' / 'općinski' and the spelling of the future tense. No Croatian print in the file.
- **Certificate**: the server sends none of its intermediate; the recipe adds the Sectigo one (`banking_bylaws.FBA_INTERMEDIATE`) and verification stays on.
- **Act lists** 2023–2026 (`gazette_toc.py --gazette fbih --match CIVILN --match 'ŽRTAVA RATA'`): no amendment. Titles seen, **texts not read or ingested**: 62/23 (16. 8. 2023), Pravilnik o uspostavi, sadržaju i vođenju registra
  organizacija i reprezentativnih organizacija osoba sa invaliditetom i civilnih žrtava rata; 5/24 (19. 1. 2024), Pravilnik o radu Komisije (čl. 41); 6/24 (24. 1. 2024), Uputstvo o postupku za priznavanje statusa (čl. 40); 27/24
  (12. 4. 2024) with 53/24 and 7/25, Pravilnik o ocjenjivanju oštećenja organizma (čl. 21).
