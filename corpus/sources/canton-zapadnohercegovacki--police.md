# Sources: Zapadnohercegovački kanton: internal affairs and police pay

Part of `corpus/sources/canton-zapadnohercegovacki.md`, which names the other parts; moved here word for word.

## ŽZH: education, health (MH-211, MH-213)

### ŽZH: internal affairs laws (MH-215)

Roadmap phase 5, Zapadnohercegovački kanton, internal affairs. Recipe: `scripts/corpus/zzh_internal_affairs.py` (page reader
`scripts/corpus/zzh_gazette.py`, notes `scripts/corpus/zzh_internal_affairs_notes.py`); edit lists
`scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-unutarnjim-poslovima.json` and
`…-zakon-o-policijskim-sluzbenicima-zupanije-zapadnohercegovacke.json`; transcriptions
`scripts/corpus/transcribed/canton-zapadnohercegovacki-ispravka-zakona-o-unutarnjim-poslovima-1-04.txt` and
`…-prijedlog-zakona-o-izmjenama-i-dopunama-zakona-o-policijskim-sluzbenicima-27-23.txt`. Searched on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o unutarnjim poslovima | Narodne novine ŽZH 12/03 (item 190), 1/04 (Ispravka, item 12), 16/08, 14/16, 15/21 | **Ingested**: 12/03 as published (gazette pages with a text layer, the Ministry's 2015 copy from the Wayback Machine) with 1/04 and the three amending laws applied (114 edits; 16/08 deleted 56 articles and renumbered the rest); 45 articles, 193 norms |
| Zakon o policijskim službenicima Županije Zapadnohercegovačke | 8/07 (item 205), 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25 | **Ingested**: 8/07 as published with the nine amending laws applied (40 edits); 27/23 from the Government's bill as adopted (the gazette text not found); 144 articles, 823 norms |
| Zakon o plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke | 14/26 (item 520) | **Ingested from the Government's bill**, first and last page from the gazette (MH-797, MH-867, below) |
| Zakon o oružju i streljivu (5/17, 16/18, 9/19, 2/21), Zakon o javnom redu i miru (4/09), Zakon o javnim priredbama (17/24), Zakon o mirnom okupljanju (17/24), Zakon o sprječavanju nereda na sportskim natjecanjima, Zakon o sigurnosti prometa na cestama (with 17/15, 10/17) | on the Ministry's page | Not ingested: weapons, public order, events, assembly, sports events and road traffic, outside 'internal affairs and police officials' (as for the other cantons) |

**Where the texts are.** The gazette (Narodne novine Županije Zapadnohercegovačke, Croatian only) is published by the
Assembly; its online archive (`https://www.skupstina-zzh.ba/NarodneNovineApp/nn.aspx`) redirects to a login page
(`Login.aspx?ReturnUrl=…`), so no issue was read there. The **Ministry of Internal Affairs** (`https://mupzzh.gov.ba`; `mupzzh.ba`
and `www.mupzzh.ba` redirect there; WordPress) has a page 'Zakoni i propisi' (`/zakoni-i-propisi/`) linking the laws it applies as
PDFs under `/wp-content/uploads/` ('Preuzmi PDF'): the gazette pages of each act and amending act, most with a text layer
(Times New Roman with ToUnicode), the 2003–2004 ones as scans (Canon iR-ADV 4225, 2022, a JPEG background with CCITT masks,
read with `scripts/corpus/g4.py --place`). The Ministry's former site (`mupzzh.ba`, 2015, `wp-content/uploads/2015/05/…`) is in
the Wayback Machine (`web.archive.org/cdx/search/cdx?url=mupzzh.ba/*`). The **Assembly** (`skupstina-zzh.ba`, ASP.NET) posts the
calls to its sessions with the bills as scans (`Opsirnije.aspx?id=N`, files under `/Documents/<year>/<id>/`), press releases of
its sessions, minutes (a PDF whose fonts carry no Unicode map: unread) and yearly reports on its work listing the laws adopted
('Izvješća o radu Skupštine', 2020–2023; `Default.aspx?id=35`). The Government's site (`vladazzh.gov.ba`) posts only its own
Zakon o Vladi.

**Files of the interior law** (SHA-256 checked in the recipe):

- `http://mupzzh.ba/wp-content/uploads/2015/05/Zakon-o-unutarnjim-poslovima1.pdf`, read as
  `https://web.archive.org/web/2020id_/http://mupzzh.ba:80/wp-content/uploads/2015/05/Zakon-o-unutarnjim-poslovima1.pdf` (64 797
  bytes, SHA-256 `6e018ad03860177cae0d7b2101bc7d6e1493b9482bc13d30636de7debf6956b7`): pages 252–264 of 12/03 of 31. 12. 2003 with a
  text layer whose fonts carry č, ć, đ on Windows-1250 code points read as WinAnsi and draw ž and Ž with one code (0x95);
  see the act's `meta.json` notes.
- `https://mupzzh.gov.ba/wp-content/uploads/Zakon-o-unutarnjim-poslovima.pdf` (SHA-256 `1e929bea…be3ad0ec`): the same 13 pages
  as a scan; used to read the case of ž/Ž, the paragraph breaks of čl. 29 and the printed slips.
- `…/Izmjena-Zakona-o-unutarnjim-poslovima-01-04.pdf` (SHA-256 `33885267…5cc8`): 1/04 of 9. 2. 2004, p. 7, a scan: the
  Assembly secretary's 'Ispravka Zakona o unutarnjim poslovima' (item 12), transcribed.
- `…/Izmjena-Zakona-o-unutarnjim-poslovima-16-08.pdf` (16/08 of 10. 11. 2008), `…-14-16.pdf` (14/16 of 14. 7. 2016),
  `…-15-21.pdf` (15/21 of 30. 6. 2021): gazette pages with a text layer (the file names say 'Izmjena'; the acts are 'Zakon o
  izmjenama i dopunama').

**Files of the police officials law:** `…/Zakon-o-policijskim-sluzbenicima-8-07.pdf` (8/07 of 29. 6. 2007, from p. 188),
`…/Izmjene-Zakona-o-policijskim-sluzbenicima-16-07.pdf`, `-13-08.pdf`, `-17-08.pdf`, `-12-15.pdf`, `-4-18-1.pdf`, `-21-21.pdf`,
`-29-21.pdf` and `…/Zakon-o-izmjeni-i-dopuni-Zakona-o-policijskim-sluzbenicima-2-25.pdf`, all gazette pages with a text layer
(SHA-256 in the recipe). The page also lists `Izmjene-Zakona-o-policijskim-sluzbenicima` files for no other issue: **27/23
is not posted**. Its text: the bill in the materials of the Assembly's 10th session (call `Opsirnije.aspx?id=3871`, file
`Documents/2023/3871/Prijedlog Zakona o izmjenama i dopunama Zakona o policijskim sluzbenicima ZZH.pdf`, 16 scanned pages:
covering letter of 19. 7. 2023, the Government's conclusion, the bill on pp. 3–4, then the explanation); the press release of
the session (`Opsirnije.aspx?id=3872`, 8. 8. 2023) reports it adopted unanimously after a short debate; the minutes of that
session (`Documents/2023/5880/Zapisnik10.pdf`) have no Unicode map in their fonts (read on a rendering in MH-867, below). Searched for the gazette text:
the Ministry's page, the Wayback Machine for mupzzh.ba / mupzzh.gov.ba, the Assembly's and Government's sites, web search.

**Layout quirks** (both acts; `zzh_gazette.py`): two columns; the paragraph and list labels hang in the margin and the content
stream draws them after their first line, so they are put back by position; dashes drawn as two hyphens; article headings
bold from 2007 on (in 12/03 in the body font); tables printed in columns (police law čl. 101, 112) written as rows. The
gazette divides no word at a line end in these issues.

**Amendment check.** See the acts' `meta.json` notes: the citations in the latest amending acts and in the Assembly's acts of
2025–2026, the Assembly's yearly reports 2020–2023 and its session agendas of 2024 – December 2026. Not checked: the gazette's
own archive (login), issues after mid-December 2026.

### ŽZH: police salaries law (MH-797)

Recipe: `scripts/corpus/zzh_police_salaries.py` (act `zakon-o-placama-i-naknadama-policijskih-sluzbenika-zupanije-zapadnohercegovacke`). Searched on 2026-12-22.

**What the text is.** The Zakon o plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke was adopted at the
Assembly's 26th session on 10. 6. 2026 and published the same day in Narodne novine ŽZH 14/26 (item 520, from p. 846). The gazette
text was found only for the law's first page (čl. 1, čl. 2 st. (1) to the middle of item i)). The corpus has the
**Government's bill**; the Assembly adopted it with three amendments of the HDZ BiH club, whose words are not posted.

| Source | SHA-256 | Used for |
|---|---|---|
| `https://mfzzh.gov.ba/wp-content/uploads/2026/10/prijedlog-zakona-place-policijski-sluzbenici-2026.pdf` (Ministry of Finance; 11 pages, text layer) | `ccf55e5b5b60aa0f01e980c7a51246a264e467812bf1bbfa90d6969f3979b86e` | the text (bill of 20. 5. 2026) |
| `https://www.skupstina-zzh.ba/Documents/2026/7070/Prijedlog%20Zakona%20o%20placama%20i%20naknadama%20policijskih%20sluzbenika%20ZZH.pdf` (22-page scan) | `3a7052d035c6d26b7b9bc986317732fdb231a02b36dd3942507578d5c341fc3f` | the same bill as sent to the Assembly, pp. 3–13, read beside the text: no difference |
| `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1411_nas-zakon-o-placama-14-26.pdf` (canton's Uprava za inspekcijske poslove, 'Legislativa'; 14/26 pp. 831–846) | `ea7c7f4e197df220736ee31aee8d504ec381866f83a7704366fd7c94c40baee1` | the gazette's date and item number, čl. 1–2 word for word; item 519, the companion law |
| `https://www.skupstina-zzh.ba/Opsirnije.aspx?id=7077` (press release of the 26th session, 12. 6. 2026) | | the vote and the amendments |

**Day of application: 1. 6. 2026, found in MH-867 (below).** What MH-797 knew: the bill's čl. 35 says 12. 12. 2026, or earlier 'sukladno pisanom sporazumu ugovornih
strana'. The companion law's bill (`…/2026/05/prijedlog-zakona-place-korisnici-proracuna-zzh-2026.pdf`, čl. 57) had the same exception
for schools; the law as published (item 519) has no such article, 60 articles for the bill's 61, and applies from 1. 6. 2026.

**27/23 (amendment of the police officials law): the gazette pages were not found again.** Its text stays the Government's bill
(MH-215, above). A commercial database's free contents list (paragraf.ba; a lead, not a text source) names the act in 27/2023 of
8. 8. 2023, the day of the Assembly's session.

**Searched without result** for the rest of 14/26 and for 27/23: the Ministry of Internal Affairs ('Zakoni i propisi' and the media
library), the Ministry of Finance (media library), the inspection administration's four legislation lists, the Assembly's pages (ids 7060 to
7130 and 8050 to 8125: no minutes of the 26th session, no amendments), the Wayback Machine for the gazette application (redirects only), web
search. The gazette's archive needs a login; none was tried. A budget execution bill of December 2026 (`Documents/2026/8089/`) says nothing on police pay.

**Amendment check.** No amending law in the Assembly's posts after 10. 6. 2026 (the last is the call to the 3rd session, 16. 12. 2026).

### ŽZH: police salaries law, the last gazette page; 27/23 searched again (MH-867)

Recipe: `scripts/corpus/zzh_police_salaries.py` (`adopt`). Searched on 2026-12-22.

**Found: p. 852 of 14/26, the law's last page.** It is the first page of the file in which the inspection administration posts the
law printed after it, the Zakon o arhivskoj djelatnosti (item 521): `https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1031_zakon-o-arhivskoj-djelatnosti-14-26.pdf`
(10 pages, 852–861, text layer, SHA-256 `db6f2b8d8c3d904c18038a23f21b97025e804304cbf7ca5ccf7bb5a860df10f4`). It prints the last line of čl. 36, čl.
37 ('Ovaj Zakon stupa na snagu osmoga dana od dana objave …, a primjenjivati će se od 1. lipnja 2026.godine.') and the signature (Broj:
01-02-1-XXVI-670/26). So the law applies from 1. 6. 2026 and has 37 articles for the bill's 38; the bill's čl. 35 (application from 12. 12.
2026) is not in it. The administration posts single acts cut by page, so the pages before and after an act carry the end or start of its
neighbours: look at the neighbours when an act itself is not posted.

**Not found: pp. 847–851 of 14/26** (čl. 2 st. (1) item i) to čl. 36), all of them inside this law, so no neighbour's file has them; and **27/23**.

**27/23: what the minutes say.** `https://www.skupstina-zzh.ba/Documents/2023/5880/Zapisnik10.pdf` (extract from the minutes of the 10th session, 8. 8. 2023;
13 pages, Type 3 fonts without a Unicode map) was rendered and pp. 1–7 read. Item 3 (p. 7): the bill adopted with 20 votes for, none
against; no amendment put or voted on; the changes described as in the bill (appeals to the police board, 30 days, a term of four years);
the Office for Legislation's technical remarks 'su usvojene' and the members had the corrected version before them, not said whether the
posted scan is that version. The text in `corpus/` stays the bill's.

**Searched without result:**

- Assembly: the minutes list (`Default.aspx?id=4`; the latest is the 21st session, posted 23. 7. 2025: none of the 26th), the recordings list
  (`?id=5`; the latest is the 20th session; the one of the 10th session, `Opsirnije.aspx?id=3873`, not listened to), the reports list (`?id=35`; none for 2026),
  the press release of the 26th session again (three amendments, no words). The gazette application redirects to a login; none tried.
- Ministry of Internal Affairs: the page 'Zakoni i propisi' (the police law's issues to 2/25 without 27/23; no pay law) and the media library
  (search 'zakon'; other searches got no answer from the server).
- Ministry of Finance (`mfzzh.gov.ba`; the former `ministarstvo-financija-zzh.gov.ba` redirects): the media library has the drafts and
  the bills of both pay laws, no gazette text.
- Inspection administration: the sector lists (`/zakoni-detaljno?id=1` to `10`; 1, 3, 5 and 6 have content): no file of 27/23, none of the pay law.
  Of 14/26 also the budget execution amendments (pp. 830–831); the decrees of 16/26 and 17/26 posted there rest on the companion law
  and leave police officers out or say nothing on this law's articles.
- Wayback Machine (CDX lists): `uip-zzh.com`, `mupzzh.gov.ba`; of `skupstina-zzh.ba` and `ministarstvo-financija-zzh.gov.ba` only the first
  2 000 captures since August 2023; `vladazzh.gov.ba` gave no answer (503). No gazette page.
- Web search (six searches): press reports only. Two of 18. 6. 2026 (hercegovina.info, vrisak.info) retell the law as in the bill (coefficients, 35% and 45%, severance of
  5 and 10 salaries); leads, not a source, and they name no change. A union's or school's copy was not found.
- paragraf.ba's free contents list (a lead) names the acts of 27/2023: apart from this law only decisions, conclusions and appointments of the Assembly,
  local councils and a judgment (U-17/22), none found posted with its gazette pages.

### ŽZH: police salaries law and 27/23, third search (MH-946)

Searched on 2026-12-24. **Not found: pp. 847–851 of 14/26, the words of the three amendments, and 27/23.** The texts in `corpus/` stay as they were, and
so does the bar on certifying BIH-0909, 0910 and 0911. Read or listed:

- Assembly: the minutes list (`Default.aspx?id=4`; the latest is still the 21st session: none of the 26th), the recordings list (`?id=5`; the latest is the 20th
  session), the reports list (`?id=35`; the latest is for 2025, posted 28. 3. 2026), the posts with ids 7060–7140 and 8050–8180. The papers of the 3rd session of the new term
  (`Documents/2026/8089/`) have the minutes of its 1st and 2nd sessions (`Zapisnik1.pdf`, `Zapisnik2.pdf`), which do not mention the 26th session's minutes or
  the police laws; the press release of 23. 12. 2026 (`Opsirnije.aspx?id=8092`) says only those two sets of minutes were adopted. So the
  26th session's minutes may never be posted: it was the last regular session of the old term.
- Press release of the 26th session (`Opsirnije.aspx?id=7077`) again: it calls the four amendments of the same club to the companion law (item 519) 'tehničke prirode'; of the
  three to the police pay law it says only that the Government accepted them and the Assembly adopted them unanimously.
- Ministry of Internal Affairs: 'Zakoni i propisi' (the police law's issues to 2/25 without 27/23; no pay law); the media library through its
  WordPress API, the 400 newest files and the searches 'policij', 'zakon', 'narodne', 'novine', 'sluzben', 'place', '14-26', '27-23' (this time all answered). `IMG_20260611_0004.pdf`,
  scanned the day after the session, is a procurement decision.
- Ministry of Finance: the 100 newest files and the same searches: the drafts and bills only.
- Inspection administration: **every list page answered 503 (server maintenance)**, so 'Legislativa' could not be compared with MH-867's reading; files
  open by their direct address. This is the one place to look at again.
- Government (`vladazzh.gov.ba/Zakon.aspx`): the law on the Government only.
- Wayback Machine (CDX, captures since June 2026): the Assembly, the Ministry of Internal Affairs and the Government, no gazette page; `uip-zzh.com` gave no answer (503).
- Web search (three searches): press reports only (jabuka.tv and radioljubuski.ba of 10. 6. 2026 name no amendment). paragraf.ba's free contents list names both acts; no text.

The gazette's archive needs a login; none was tried. **What is left**: a copy requested from the Assembly's expert service (it edits the gazette) or bought by
subscription, the owner's decision; or the inspection administration's list when it is back. A further search of the same places is
not worth an issue of its own: maintenance rounds take it up (`corpus/MAINTENANCE.md`).

**Met on the way**: on 23. 12. 2026 the Assembly adopted an amendment of the 2026 budget execution law; its bill (`Documents/2026/8089/`) deletes
čl. 50, on borrowing. Not in `corpus/`: MH-1243, which also looks at the inspection administration's list again.

## ŽZH: weapons and public order (MH-1648)

The row on these laws in the internal affairs section above ("Not ingested") is superseded.

Recipe: `scripts/corpus/zzh_zp_weapons_order.py` (page reader `zzh_gazette.py`, notes `zzh_zp_weapons_order_notes.py`); edit list
`scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-oruzju-i-streljivu.json`; transcription
`scripts/corpus/transcribed/canton-zapadnohercegovacki-zakon-o-javnom-redu-i-miru-4-09.txt`. File names and SHA-256 are in the
recipe (`https://mupzzh.gov.ba/wp-content/uploads/`).

| Act | Gazette | Status |
|---|---|---|
| Zakon o oružju i streljivu | 5/17, 16/18 (item 323), 9/19, 2/21 (earlier 4/01, 5/08, ended by čl. 93) | **Ingested**, 38 edits; gazette pages with a text layer |
| Zakon o javnom redu i miru | 4/09 (item 73; earlier 11/05, ended by čl. 27) | **Ingested**; a scan without a text layer, transcribed |

**A new weapons law is being prepared.** The Assembly approved its draft for public debate at the 25th session, 9. 4. 2026
(`https://www.skupstina-zzh.ba/Opsirnije.aspx?id=7068`). It is not on the agenda of the 26th session (`id=7070`) nor in the
communiqués of the 2nd and 3rd sessions of the new term (`id=8087`, `id=8092`, the last of 23. 12. 2026). When it is adopted,
5/17 is to be replaced. MH-1666 (25. 12. 2026): the Assembly added to its 26th session (10. 6. 2026) and adopted a
conclusion accepting the report on the public debate on the draft (communiqué `id=7077`); no adopted law was found there, in the later communiqués or on the Ministry's site. MH-2037 (28. 12. 2026): the same, with
  every item linked on the Assembly's front page up to `id=8092`. MH-2039 (2. 1. 2027): the same; the front page still ends at `id=8092`, and the Ministry's page lists only 5/17 to 2/21. The laws on public events and peaceful assembly (17/24) do not touch 4/09.

## ŽZH: base for police salaries, 2024 to 2026 (MH-1842)

- **2026**: in `corpus/` already: budget execution law for 2026 (28/25, 14/26) čl. 29 st. 2: 680 KM **gross**, point 1,00, from 1. 6. 2026, the police named.
- **2024 and 2025: not found.** A decision is cited to Narodne novine Županije Zapadnohercegovačke 11/25; the text was not found. Tried on 2026-12-25: `uip-zzh.com` (503), `vladazzh.gov.ba` and `mfzzh.gov.ba` (answer; the
  budget PDFs carry no base), the gazette (needs a login), the Internet Archive (offline, 503). Follow-up: MH-1853, then MH-1862.

## ŽZH: base for police salaries 2023 to May 2026 and the police pay decree (MH-1862)

Recipe: `scripts/corpus/zzh_pay_base.py`. Searched on 2026-12-25.

- **Source: the gazette's own archive** (`https://www.skupstina-zzh.ba/NarodneNovineApp/nn.aspx`). The login page offers a button 'Gost' for everybody who is not a subscriber ('ne trebaju unositi nikakve podatke'): all issues but those of the
  last 365 days, 1/96 to 27/25 on that day. No name or password is used. Earlier records that say 'needs a login' are out of date for these issues; what they left open is MH-1872.

| Act | Gazette | Base for the police, gross |
|---|---|---|
| Odluka o utvrđivanju osnovice za izračun bruto plaće … | 9/23 (item 121), 23/23, 15/24 | 349,06 KM from 1. 2. 2023 |
| The same title | 20/24 (item 565), 24/24, 6/25 | 373,50 KM from 1. 8. 2024 |
| The same title | 11/25 (item 426) | 399,65 KM from 1. 5. 2025 to 31. 5. 2026 (police pay law 14/26 čl. 35 item e)) |
| Uredba o plaćama i drugim oblicima naknada policijskih službenika | 7/08 (item 197) | coefficients 3,8 to 10,0 |

- All four are **ingested**. The amendments of 23/23, 15/24, 24/24 and 6/25 change the bases of schools only.
- **Read, not ingested**: the decisions 6/10, 10/14, 11/14 and 15/15 (police 256,75 KM from 1. 8. 2010; 248,02 KM from 1. 1. 2014), older than the years compared; the collective agreement of the ministry's employees in 20/24 (item 586) is ingested by MH-1871 (below).
- **Not reached**: 28/25 and the issues of 2026 (subscribers only). The base from 1. 6. 2026 is in the budget execution law for 2026.

### Collective agreement of the ministry's employees (MH-1871, 2026-12-25)

- **Ingested**: Narodne novine ŽZH 20/24, item 586, pp. 14–25 of the issue's PDF, from the gazette's guest archive with `scripts/corpus/zzh_police_agreement.py` (SHA-256 in `meta.json`).
- **Amendments**: 21/24 to 27/24 and 1/25 to 27/25 were searched for the agreement's title. None amends it. 4/25 (item 277) names the Government's members of its interpretation commission.
- **Not reached**: 28/25 and the issues of 2026. A change of May 2026 is known from the press only; look for it when the issues are 365 days old.
- **Not in `corpus/`**: the canton's Zakon o radu (11/17, 23/25), which ZPS čl. 97 names: MH-1884.

## Zapadnohercegovački kanton: laws on public gatherings (MH-2000)

Recipe: `scripts/corpus/cantonal_gatherings_2.py`. File: issue 17/24 in the Assembly's gazette archive, `https://www.skupstina-zzh.ba/NarodneNovineApp/nn.aspx` (guest access, text layer).

| Act | Gazette | Status |
|---|---|---|
| Zakon o mirnom okupljanju | 17/24 (31. 7. 2024, item 525) | **Ingested**, as published |
| Zakon o javnim priredbama | 17/24 (item 524) | **Ingested**, as published |
| Zakon o javnom okupljanju | 5/15 | Not ingested: ended by Zakon o mirnom okupljanju čl. 34 |

This section replaces what the 'Not ingested' row of the internal affairs record above says of events and assembly. Amendment check (2026-12-25): the text of 18/24 to 27/25; nothing amends them. 28/25 and the issues of 2026 are for subscribers and were not searched. The other cantons and the Federation: `several.md`, "FBiH cantons: laws on public gatherings (MH-1977)". Norms: 146 (assembly) and 107 (events), MH-2031; conventions: `corpus/conventions/misdemeanours.md`.
