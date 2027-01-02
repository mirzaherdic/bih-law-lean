# Sources: Federation of BiH: social protection, persons with disabilities, foster care

Part of `corpus/sources/fbih.md`, which names the other parts. The law on the basics of social protection (MH-1536), with the list of the laws that ended parts of it, is in `corpus/sources/fbih--health-and-pensions.md`.
Searched again in MH-3037 (2026-12-29): 7/25, 87/26 and the veterans' rulebooks and amendments, not found; the decree on aid for newborns 36/24 found: `corpus/sources/fbih--pension-bylaws.md`.

## Own provisions of 14/09 amending the law on the basics of social protection (MH-1569)

`corpus/fbih/zakon-o-izmjenama-i-dopunama-zakona-o-osnovama-socijalne-zastite-zastite-civilnih-zrtava-rata-i-zastite-porodice-sa-djecom-14-09`, built by `scripts/corpus/fbih_social_protection_14_09.py`. Read on 2026-12-24.

- **Text**: 14/09 (11. 3. 2009), pp. 1–3, Bosnian print, in the PDF of gazette pages of MH-1536 (`https://centar.ba/upload/modules/documents/2023/921353dd00a761bbca5aa293e5054ae3.pdf`, SHA-256 checked by the script).
  Čl. 13 and 20–28 only; čl. 1–12 and 14–19 are applied in the law of 1999.
- **39/06 čl. 31–34 and 36** are in the same PDF, read and not ingested: civilian victims of war, now under 60/23 (`documentation/leads/mh-1569-own-provisions-14-09.md`).
- **Amendments**: the later amending laws 45/16, 40/18 and 16/23 name no own provision of 14/09. Act lists: as MH-1536.

## Foster care (MH-1548)

`corpus/fbih/zakon-o-hraniteljstvu-u-federaciji-bosne-i-hercegovine`, Službene novine FBiH 19/17 (15. 3. 2017), built by `scripts/corpus/fbih_foster_care.py`. Read on 2026-12-24.

| Text | Where | Use |
|---|---|---|
| Bosnian | the Government's old register, `http://www.fbihvlada.gov.ba:80/bosanski/zakoni/2017/zakoni/4.html`, Wayback snapshot 20180626063449 | base text |
| Croatian ('udomiteljstvo') | the same, `4h.html`, snapshot 20171007151450 | compared on every run: same articles, paragraphs, items and numbers |
| Gazette pp. 23–34: end of the Serbian text, the whole Bosnian one | Kantonalna uprava za inspekcijske poslove KS, `https://kuip.ks.gov.ba/sites/kuip.ks.gov.ba/files/2024-06/19_17.pdf` (SHA-256 `3c4b7c3cb9b281e3bfbcb8b2d73bbeb5418226f81828316793cce7fdf7f65144`) | read whole from renderings (vector outlines, `render_outlines.py`, 3 s a page); three slips of the register corrected |

- **Not used**: the Federal Ministry's file `https://api.fmrsp.gov.ba/files/ddef10da-49e2-4b5a-ba1a-2abae77f4e53` (three attempts on 2026-12-24, no connection).
- **Old register, 2017**: most pages are in the Wayback Machine only as redirects (2022); `4`, `4h`, `16h` and `26` have a real capture. `fbihvlada.gov.ba` itself asks for a browser.
- **Act lists** 2017–2026 (`gazette_toc.py --gazette fbih --match HRANITELJ --match UDOMITELJ`): no amendment; not conclusive 2018/090, 2019/059, 061, 2022/004, 005.
- **Bylaws seen there** (ingested in MH-1568, below): Pravilnik o stambenim i materijalnim uslovima za obavljanje hraniteljstva 31/18 (25. 4. 2018), Pravilnik o centralnom registru u oblasti hraniteljstva 35/18 (9. 5. 2018).
- **A new law in preparation**: the Government posts a draft Zakon o hraniteljstvu, `https://fbihvlada.gov.ba/uploads/documents/nacrt-zakona-o-hraniteljstvu-b_1764846412.pdf` (a search result; the site did not serve the file). Look for a new law at each maintenance round.

## Material support of persons with disabilities (MH-1547)

`corpus/fbih/zakon-o-jedinstvenim-nacelima-i-okviru-materijalne-podrske-licima-sa-invaliditetom-u-federaciji-bosne-i-hercegovine`, built by `scripts/corpus/fbih_disability_support.py`. Read on 2026-12-24.

| Text | Where | Use |
|---|---|---|
| 13/25 (21. 2. 2025), gazette pages (Bosnian text whole, then the start of the Croatian one), text layer | `https://api.fmrsp.gov.ba/files/15cd5886-d1e0-4075-a283-74f6f0d93d00` | base text |
| 36/26 (15. 5. 2026), Bosnian, as adopted | `https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2026/Prijedlog%20zakona%20jedinstvena%20nacela_invalidi-%20bos.pdf` | applied; gazette page not read |

- **Certificate.** The Ministry's server sends no intermediate; the script fetches it from `http://crt.sectigo.com/SectigoPublicServerAuthenticationCADVR36.crt` (the address in the certificate) and verification stays on.
- **Act lists** 2025 and 2026 (`gazette_toc.py --gazette fbih`, 100 issues each; INVALIDITET, MEDICINSKO VJEŠTAČENJE, OŠTEĆENJA ORGANIZMA): no other amendment.
- **Bylaws seen there by title, not read or ingested**: Pravilnik o ocjenjivanju oštećenja organizma osoba sa invaliditetom 41/25 (4. 6. 2025); Uputstvo o načinu isplate novčanih primanja lica sa invaliditetom i o načinu vođenja evidencija o
  korisnicima prava 76/25 (3. 10. 2025). No title among the hits is a rule on the verification of čl. 40.

## Bylaws under the law on federal institutions of social protection (MH-1565)

Built by `scripts/corpus/fbih_social_institution_bylaws.py`. Read on 2026-12-24. The law is 64/22 (MH-1549).

| Bylaw | Where | Use |
|---|---|---|
| Uredba on proving the conditions for appointment, 95/22 (30. 11. 2022) | `fbihvlada.gov.ba`, Bosnian and Croatian page, as kept by the Wayback Machine (addresses in `meta.json`) | whole, without forms 01–03 (images cut off after the heading) |
| Pravilnik on minimum standards, 96/23 (13. 12. 2023) | `https://api.fmrsp.gov.ba/files/2304b50d-13b5-465a-85be-aeab30b03d1f` (SHA-256 `767dee87bdb2943e4723fdf3ecf05edac50dc804e6936bb2c74437ec7bb14dfa`), gazette pages with a text layer | whole, Bosnian |
| Uredba on the boards' pay, 50/24 (3. 7. 2024) | `fbihvlada.gov.ba`, both pages, Wayback Machine | whole, without the form of the extract from the minutes (image) |
| Pravilnik on records of users, 38/23 (24. 5. 2023) | **not found** (again in MH-1579, next section) | – |
| Pravilnik on professional supervision, 87/26 (6. 11. 2026) | **not found** (again in MH-1579, next section) | – |

- **Access.** The Government's site answers scripts with a browser check, which was not worked around. The Wayback Machine is offline for moments at a time; the script retries.
- **Searched for 38/23 and 87/26**: the Ministry's page on the bylaws under this law (`https://fmrsp.gov.ba/zakon-o-ustanovama-socijalne-zastite-u-federaciji-bih--podzakonski-akti`, which lists only 96/23), its documents, notices,
  open calls and drafts; the Wayback Machine's list of Government pages; a web search. Not conclusive: the Wayback Machine's list of the Ministry's pages (offline) and `fuzip.gov.ba` (no usable answer).
- **Act lists** 2022–2026 (`gazette_toc.py --gazette fbih`): no amendment, correction or repeal of the five by title; 2022/004 and 005 gave no usable list (before the law).
- **Seen there by title, not read**: Odluka o utvrđivanju visine novčane naknade za rad predsjedniku i članovima Nadzornog odbora u ustanovama socijalne zaštite FBiH, 90/25 (21. 11. 2025). It may change what 50/24 čl. 6 gives.

## Still not found: 38/23, 87/26 and 90/25 on the federal institutions (MH-1579)

Searched again on 2026-12-25; **no text of the three was read**, so nothing was ingested. Titles as in the gazette's act lists (`gazette_toc.py --gazette fbih`):

| Act | What is known without its text |
|---|---|
| 38/23 (24. 5. 2023), Pravilnik o sadržaju i načinu vođenja evidencija o korisnicima na smještaju u ustanovama socijalne zaštite Federacije Bosne i Hercegovine | A **lead**: the Drin institution's page `https://drin.ba/pravilnici/` (Wayback snapshot 20260310191840) links `http://drin.ba/wp-content/uploads/2026/02/PRAVILNIK-o-sadrzaju-i-nacinu-vodenja-evidencije-o-korisnicima-na-smjestaju-kopija.pdf`. Not known whether it is this rulebook or Drin's own of nearly the same name. The Wayback Machine has no copy of the file; the site answers scripts with a browser check, which was not worked around. In a browser it may simply open |
| 87/26 (6. 11. 2026), Pravilnik o vršenju stručnog nadzora nad ustanovama socijalne zaštite Federacije Bosne i Hercegovine | The Ministry's post of 3. 11. 2026 (`https://api.fmrsp.gov.ba/api/posts/delic-jasnija-pravila-strucnog-nadzora-za-bolju-brigu-o-korisnicima-federalnih-ustanova`) summarises it and attaches no file. A press text, not a source for norms |
| 90/25 (21. 11. 2025), Odluka o utvrđivanju visine novčane naknade za rad predsjedniku i članovima Nadzornog odbora u ustanovama socijalne zaštite Federacije Bosne i Hercegovine | Item 47 of the agenda of the Government's 61st session, 17. 11. 2025 (`https://fbihvlada.gov.ba/bs/dnevni-red-61-sjednice-vlade-fbih-21400`, snapshot 20260511021512). The session's communiqué (`…/bs/61-sjednica-vlade-federacije-bih`, 20260815185137) does not mention it. The amount was not seen anywhere |

Where they were looked for:

- **The Ministry**: all 1,025 posts of `https://api.fmrsp.gov.ba/api/posts?pageSize=50&pageNumber=N` and the 780 files of its 220 document, register and rulebook posts (`…/api/posts/<slug>`; the list itself shows no attachments). The server is often unreachable for seconds ('No route to host'): retry. The Wayback Machine's list of `fmrsp.gov.ba` (41,682 addresses).
- **The Government** (`fbihvlada.gov.ba`, only through the Wayback Machine): its list of addresses with 'nadzorn', 'socijaln' or 'strucn'; the register of decisions of 2025, last kept on 24. 11. 2025 (20251124164133), before 90/25 was entered. A search engine shows that the present page lists the decision: a later snapshot
  should name its page (`…/bs/<number>-odluka-o-utvrdivanju-visine-…`).
- **The inspectorate** (`fuzip.gov.ba`): asks for a browser; the Wayback Machine's list (20,150 addresses) has the law 64/22 and none of these.
- **The five institutions**: Pazarić, `https://www.ustanovapazaric.ba` (all 137 documents of its WordPress library: 96/23 and its own rulebooks) and the older `zavodpazaric.ba` (Wayback list); Drin, above (Wayback lists); Bakovići, `zavod-bakovici.ba` (no connection; Wayback list, no document after 2022); Ljubuški, `https://dom-ljubuski.ba` (only its
  admission papers were seen; the Wayback list did not answer); Sarajevo, `zavod-sarajevo.com.ba` (no connection; Wayback list, 83 addresses, none).
- **Kanton Sarajevo**: `NN_YY.pdf` and three like patterns on `mrsri.ks.gov.ba` and `kuip.ks.gov.ba` (404 for nearly all; three addresses on mrsri never answered). Web searches: press reports only.
- **Not conclusive**: Ljubuški's and Sarajevo's present sites, Bakovići's present site, and everything behind a browser check.

## Bylaws on civilian victims of war (MH-1561)

`corpus/fbih/uputstvo-o-postupku-za-priznavanje-statusa-civilne-zrtve-rata`, `pravilnik-o-radu-komisije-za-davanje-strucnog-misljenja-radi-utvrdjivanja-statusa-posebne-kategorije-civilnih-zrtava-rata` and `pravilnik-o-ocjenjivanju-ostecenja-organizma-civilnih-zrtava-rata-i-nesposobnosti-za-privredjivanje-clanova-porodice-civilnih-zrtava-rata`, built by `scripts/corpus/fbih_civilian_victims_bylaws.py`. Read on 2026-12-24. The files are
`https://api.fmrsp.gov.ba/files/<id>`; the Federal Ministry's list of bylaws under the law 60/23 is the JSON `https://api.fmrsp.gov.ba/api/posts/zakon-o-zastiti-civilnih-zrtava-rata-u-federaciji-bih` (page:
`https://fmrsp.gov.ba/zakon-o-zastiti-civilnih-zrtava-rata-u-federaciji-bih`), and `…/api/posts/categories/oblast-socijalne-zastite` lists the posts of the field: quicker than searching the web for a file id.

| Text | File | Use |
|---|---|---|
| 6/24 (24. 1. 2024), instruction, gazette pages, text layer | `9ca1768a-8aa4-4790-91ea-664cda233cb8` | ingested; the same Bosnian text word for word in `https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/6_24_uputstvo.pdf` |
| 5/24 (19. 1. 2024), rulebook on the Commission, the same | `f1b2825c-3189-44e0-9726-18ace93579f5` | ingested; the same Bosnian text word for word in `…/files/5_24_pravilnik.pdf` of that ministry |
| 27/24 (12. 4. 2024), rulebook on damage to the organism, the same | `632b2259-b29f-411d-bc55-87d0d8630559` | base text |
| 53/24 (11. 7. 2024), its amendment, the same | `3ee88482-21e8-4bd2-b41a-93bd8af8d92e` | applied (čl. 6 and 7) |
| 7/25 (31. 1. 2025), 'Pravilnik o izmjeni Pravilnika o ocjenjivanju oštećenja organizma civilnih žrtava rata …' | title only, act list | **not found**: not in the Ministry's list (its files are of October 2024) nor among its 1,025 posts, not on the list of the Kanton Sarajevo ministry (`mrsri.ks.gov.ba/propisi`), not by web search; sluzbenilist.ba needs a subscription. Searched again in MH-1571, not found |

- **7/25 searched again (MH-1918, 2026-12-25), not found.** Read: the Ministry's JSON list of the bylaws under 60/23 (still 14 files, the newest of 25. 10. 2024) and its list of posts of the field; all twelve pages of
  `mrsri.ks.gov.ba/propisi` (0–11), and guessed file names there (`7_25_pravilnik.pdf`, `7_25.pdf`: 404); the gazette's page of the issue (`https://sluzbenilist.ba/page/i/5fW8zNUJcd4=`: the title, the text behind a login); the
  Tuzla canton inspectorate's list of bylaws (Wayback Machine: older acts only); the Wayback Machine's lists for `fmrsp.gov.ba` (a filtered list, cut at 300 entries), `imvzs.ba` and the files of `mrsri.ks.gov.ba` since 2025; five web searches.
  Not conclusive: `imvzs.ba`, `fuzip.gov.ba` and `kuiptk.ba` ask for a browser (not worked around); the Wayback Machine's lists for `api.fmrsp.gov.ba` and `fbihvlada.gov.ba` did not answer. What 7/25 changes stays unknown. Searched again by web search in MH-3068 (2027-01-02): only the title in the gazette's list (sluzbenilist.ba), no text.
- **Act lists** 2023–2026 (`gazette_toc.py --gazette fbih`; CIVILN, ŽRTAVA RATA, OŠTEĆENJA ORGANIZMA, VJEŠTAČENJ): no other act on the three.
- **Seen, not ingested**: the law on the Institute (`ae5b410d-2b42-4773-b537-f387bddce114`) and its amendment (`e0fdc5a5-d405-4ef6-b9a2-4010903e1b0e`); Uputstvo o načinu povrata novčanih sredstava od
  kantona of August 2021, under the law 36/99 (`685e2e2f-226e-48a7-aca1-e7c13e01b0f1`). The rulebooks 63/21 and 41/04 that 27/24 applies: next section.
- `fbihvlada.gov.ba` was not tried again (it asks for a browser, MH-1536).
- `corpus/SOURCES.md` still says that fmrsp.gov.ba does not answer from the runner (its rows are kept word for word by a test); it answered on 2026-12-24.

## Medical assessment (63/21) and war invalids' allowances (41/04) (MH-1571)

Built by `scripts/corpus/fbih_medical_assessment.py` (the List's table by `fbih_disability_list.py`). Read on 2026-12-24. `FMBI` is `https://fmbi.gov.ba/wp-content/uploads/`, the site of the Federal Ministry for veterans.

| Text | File | Use |
|---|---|---|
| 63/21 (11. 8. 2021), Pravilnik o jedinstvenim kriterijima … U.O. 09/21 and Lista invaliditeta U.O. 10/21, gazette pages 51–65, text layer | `https://api.fmrsp.gov.ba/files/67983146-3365-4ab3-b9db-c0b9210c4f40` | ingested as two acts |
| 41/04 (31. 7. 2004), Pravilnik o dodatku za njegu i pomoć … vojnih invalida, the Ministry's copy | `FMBI/2004/05/Pravilnik-o-dodatku-za-njegu-i-pomoc.pdf`, Wayback Machine 20220106205954 | ingested; no gazette page seen |
| 41/04, Pravilnik o ortopedskom dodatku vojnih invalida, the Ministry's copy | `FMBI/2004/05/Pravilnik-o-ortopedskom-dodatku.pdf`, Wayback Machine 20220106210015 | ingested; no gazette page seen |
| 15/13 (22. 2. 2013), 'Pravilnik o izmjeni Pravilnika o ortopedskom dodatku vojnih invalida' | title only, act list | **not found**: not among the files of `fmbi.gov.ba` the Wayback Machine lists, not by web search |
| 7/25 (31. 1. 2025), amendment of the rulebook 27/24 | title only, act list | **not found** (section above); the gazette's own PDF page asks for a login |

- `corpus/sources/fbih--health-and-pensions.md` still says of 63/21 'No free official text found' (its rows are kept word for word by a test): it was found and is ingested; its 46/18 was not found.
- **Site.** `fmbi.gov.ba` answers scripts with a browser check, which was not worked around; the Wayback Machine has its files (it is offline at times: run again).
- **Act lists** 2004–2026 (`gazette_toc.py --gazette fbih`; VJEŠTAČENJ, INVALID, ORTOPEDSK, NJEGU; the issues 72/12, 90/18, 59/19, 61/19, 4/22 and 5/22 list no act and stay unchecked): no amendment of 63/21 or of the care allowance rulebook;
  17/13 (4. 3. 2013) and 34/18 (4. 5. 2018) amend the rulebook on the percentage of military disability.
- **Seen, not ingested** (Wayback Machine): `FMBI/2004/05/Pravilnik-o-utvrdjivanju-procenta-invaliditeta-i-Lista-procenta.pdf` (41/04; the list whose points čl. 2 of the care allowance rulebook names; ingested in MH-1586, next section) and `Pravilnik-o-radu-ljekarskih-komisija.pdf`,
  `FMBI/2004/06/ZAKON-O-PRAVIMA-BRANILACA-1.pdf` (33/04; ingested in MH-1589). By title only: rulebooks on assessing damage to the organism of persons with disabilities 78/21 (1. 10. 2021) and 41/25 (4. 6. 2025); the law on the Institute 70/07, 26/14, 40/18, 25/22.
- **78/21 and 41/25 looked for again** (MH-3072, 2. 1. 2027), **not found**: the Ministry's lists of files under 13/25 (only the law), 36/99 and the Institute's law (`https://api.fmrsp.gov.ba/api/posts/<slug>`), three web searches. Seen, not ingested: the rulebook 73/10, which List čl. 1 names, at
  `http://www.podaci.net/_gBiH/propis/Pravilnik_o_ocjenjivanju/P-oookli04v1073.html` (a private database; seven articles). 17/13 and 34/18: one web search, again only the titles and the notice on `gradzivinice.ba`.
- **Check of the table.** Every word of the parsed List was compared with the plain text layer of the PDF: the same words, none missing.

## The law on the Institute for medical assessment (70/07 to 25/22) (MH-1954)

Recipe `scripts/corpus/fbih_medical_institute.py`. `REG` is the Government's old register, `fbihvlada.gov.ba/bosanski/zakoni/`, through the Wayback Machine. Full addresses: `source_urls` in `meta.json`.

| Text | File | Use |
|---|---|---|
| 70/07 (1. 10. 2007) | `REG/2007/zakoni/16bos.htm`; Croatian `16hrv.htm`, the same words as the Ministry's copy `ae5b410d-…` (MH-1561 above) | ingested; no gazette page seen |
| 26/14 (4. 4. 2014) | `REG/2014/zakoni/6.html` | applied; no gazette page seen |
| 40/18 (25. 5. 2018) | `REG/2018/zakoni/12.htm`; gazette page, a scan, `api.fmrsp.gov.ba/files/e0fdc5a5-…`: the same words | applied |
| 25/22 (31. 3. 2022) | `parlamentfbih.gov.ba`, Usvojeni materijali 2022, `Zakon o izmjenama o institutu bos.pdf` | applied; no gazette page seen |

- **Title.** The gazette's title is 'Zakon o osnivanju Instituta …'. The earlier decree 17/06 was not looked for.
- **Act lists** 2007 to 100/26 (`gazette_toc.py`; 72/12, 90/18, 59/19, 61/19, 4/22 and 5/22 list no act): no other change. Seen by title: the Institute's rulebook 6/10 (before 63/21), changes of its Rules 52/22, price lists 26/12, 64/22 and 62/26.
- `fbihvlada.gov.ba` itself asks for a browser and was not worked around; the Wayback Machine refuses many requests at once: fetch one file at a time.

## The percentage of military disability and its List (41/04) (MH-1586)

`corpus/fbih/pravilnik-o-utvrdjivanju-procenta-vojnog-invaliditeta`, built by `scripts/corpus/fbih_military_disability.py`. Read on 2026-12-24. `FMBI` as in the section MH-1571; its files are read from the Wayback Machine.

| Text | File | Use |
|---|---|---|
| 41/04 (31. 7. 2004), rulebook and Lista procenta vojnog invaliditeta, the Ministry's copy | `FMBI/2004/05/Pravilnik-o-utvrdjivanju-procenta-invaliditeta-i-Lista-procenta.pdf`, snapshot 20220106210037, SHA-256 `acc1c57525ab788bf83318613251e4bd9f61c4f813980d8394636ba771e9f336` | ingested; no gazette page seen |
| the same, Word file of 2020 | `FMBI/2020/05/Pravilnik-o-utvrdjivanju-procenta-invaliditeta-i-Lista-procenta.docx`, snapshot 20210521162025 | compared: the same words but for one hyphen |
| 17/13 (4. 3. 2013), 'Pravilnik o dopunama Pravilnika o utvrđivanju procenta vojnog invaliditeta' | title only, act list | **not found** |
| 34/18 (4. 5. 2018), 'Pravilnik o izmjeni Pravilnika o utvrđivanju procenta vojnog invaliditeta' | title only, act list | **not found** |
| 15/13 (22. 2. 2013), 'Pravilnik o izmjeni Pravilnika o ortopedskom dodatku vojnih invalida' | title only, act list | **not found**, searched again; the Ministry's Word file of 2020 (`FMBI/2020/05/Pravilnik-o-ortopedskom-dodatku.docx`, 20210521161954) has the text of 2004, no. 01-02-1134/04 |

- **Where the amendments were looked for**: every PDF and Word file of `FMBI` the Wayback Machine lists; the Ministry of Veterans of Kanton Sarajevo (`mbp.ks.gov.ba/propisi`; its list of external documents names both rulebooks with 41/04 only); the Institute (`imvzs.ba`, files in the Wayback
  Machine; the site itself asks for a browser); `propisi.ks.gov.ba` (an archived page with the title only); web searches. The gazette's issue page shows titles and asks for a login for the text. A notice of the Ministry on 34/18 seems to be on `gradzivinice.ba` (a search result says it concerns
  invalids who were minors or prisoners of war, the subject of čl. 9); the site asks for a browser, which was not worked around, and the Wayback Machine has no copy.
- **Check of the table.** The letters, digits and signs of the parsed List were compared with the plain text layer: the same, but for point 234 b), whose percentage the copy prints twice.
- **The law 33/04 is ingested (MH-1589, next section).** The rulebooks rest on its čl. 3, 11, 15, 49, 55 and 69, and the amounts of the allowances are in it. `FMBI/2004/06/ZAKON-O-PRAVIMA-BRANILACA-1.pdf` (snapshot 20220104162945, 12 pages, a text layer with 'ĉ', 'Ċ', 'ţ' for č, đ, ž) reads well. The Ministry's page of laws names
  33/04, 56/05, 70/07, 9/10, 90/17, 29/22 and 60/24; the Wayback Machine lists the gazette files of 33/04, 56/05 and 29/22 under `FMBI/2024/02/` and copies of the changes of 2007, 2010 and 2017 under `2007/07`, `2010/02` and `2017/11`.

## The law on the rights of veterans (33/04 to 6/26) (MH-1589)

Recipe `scripts/corpus/fbih_veterans.py`, edits `scripts/corpus/amendments/fbih-zakon-o-pravima-branilaca-i-clanova-njihovih-porodica.json`. `FMBI` as above (fmbi.gov.ba/wp-content/uploads, read through the Wayback Machine; `fbihvlada.gov.ba` answers scripts with a browser check and was left alone).

- **Base text.** `FMBI/2004/06/ZAKON-O-PRAVIMA-BRANILACA-1.pdf` is the law of 2004 with none of the later changes. Compared with the gazette scans (33/04, pp. 1171–1179); the differences are in `meta.json`.
- **Amendments.** Gazette scans of 33/04, 56/05, 70/07, 9/10, 90/17, 29/22 (two laws: 19 articles, pp. 5–6; čl. 14 alone, act 611, p. 11) and 60/24 under `FMBI/2024/02/` and `2024/09/`. Text copies of 70/07, 9/10 and 90/17 under `2007/07`, `2010/02` and `2020/04`. The others are transcribed by hand.
- **6/26 (24. 1. 2026)** is on the act list but not on the Ministry's page of laws. Read in the text the Parliament publishes as adopted (`parlamentfbih.gov.ba`, Usvojeni materijali 2026); the gazette page was not read.
- **Act lists** 2004 to 100/26 (`gazette_toc.py`): no other amendment, no repeal, no Constitutional Court judgment by title.
- **Seen by title, not ingested**: the rulebook on the work of the medical commissions 41/04 with 29/11, 63/15, 22/16, 44/18; the law on demobilised veterans 54/19 with 29/22, 81/23, 60/24, 59/26 and the law on the control of legality 82/09 with 103/21 (both ingested in MH-1609, next section); the Government's yearly decisions on the base and the coefficient.

## Demobilised veterans (54/19 to 59/26) and the control of legality (82/09 to 103/21) (MH-1609)

Recipe `scripts/corpus/fbih_veterans_laws.py`; edits and transcriptions under the two slugs in `scripts/corpus/amendments/` and `scripts/corpus/transcribed/`. `FMBI` as above, through the Wayback Machine. `PARL` = parlamentfbih.gov.ba/v2/userfiles/file. Full addresses with snapshots: `source_urls` in each `meta.json`.

| Act | Source | Status |
|---|---|---|
| 54/19 (31. 7. 2019) | `FMBI/2024/02/…-54-19.pdf`, gazette pages with a text layer; compared with `PARL/Usvojeni materijali_2019/` | ingested |
| 29/22, 81/23, 59/26 | `PARL/Usvojeni materijali_2022/`, `_2023/`, `_2026/` (adopted texts) | applied; the Ministry's gazette scans of 29/22 and 81/23 are listed by the Wayback Machine but answer 404 |
| 60/24 (2. 8. 2024) | `FMBI/2024/09/`, gazette scan | transcribed, applied |
| 82/09 (29. 12. 2009) | `FMBI/2020/05/zakon_o_provodjenju_kontrole.pdf`, the Ministry's copy of the original text | ingested; the archived gazette scan (`2024/02/`) breaks off after 1 MiB, on its first page |
| 11/10 (10. 3. 2010, correction), 103/21 (22. 12. 2021) | `FMBI/2024/02/`, `2023/02/`, gazette scans | transcribed, applied |

- **Act lists** 2009 to 100/26 (`gazette_toc.py`; 72/12, 90/18, 59/19, 61/19, 4/22 and 5/22 list no act): no other amendment, no repeal, no Constitutional Court judgment by title. The earlier law on demobilised veterans (61/06, 27/08, 32/08) was ended by a law in 9/10.
- **Rulebooks on the medical commissions, seen by title** (MH-1654): after 41/04 a new one in 62/23 (amended 83/23) and another in 21/24 (amended 16/25); 14/11 for the Institute's commissions under 82/09. `FMBI/2020/05/` also holds the rulebook on the revision teams of 82/09. See the next section.
- **Laws cited**: early retirement (41/13) and holders of war honours (70/05), ingested in MH-1655, the section after the next.

## The work of the medical commissions (41/04; 62/23, 21/24, 14/11 not found) (MH-1654)

`corpus/fbih/pravilnik-o-radu-ljekarskih-komisija-u-postupku-za-ostvarivanje-prava-po-zakonu-o-pravima-branilaca-i-clanova-njihovih-porodica`, built by `scripts/corpus/fbih_medical_commissions.py`. Read on 2026-12-25. `FMBI` as in the section MH-1571; its files are read from the Wayback Machine.

| Text | File | Use |
|---|---|---|
| 41/04 (31. 7. 2004), the Ministry's copy | `FMBI/2004/05/Pravilnik-o-radu-ljekarskih-komisija.pdf`, snapshot 20220106205930 | ingested; no gazette page seen; the forms no. 1 to 3 are not in it |
| the same, Word file of 2020 | `FMBI/2020/05/Pravilnik-o-radu-ljekarskih-komisija.docx`, snapshot 20210521161850 (the same bytes on 20250502215853) | compared: the same words, so the text of 2004, not a consolidated one |
| 29/11 (25. 5. 2011), 63/15 (14. 8. 2015), 22/16 (23. 3. 2016), 44/18 (6. 6. 2018), amendments of 41/04 | titles only, act lists | **not found** |
| 62/23 (16. 8. 2023), 'Pravilnik o radu ljekarskih komisija', with 83/23 (27. 10. 2023) | titles only, act lists | **not found** |
| 21/24 (20. 3. 2024), 'Pravilnik o radu ljekarskih komisija', with 16/25 (5. 3. 2025, 'o dopuni') | titles only, act lists | **not found** |
| 14/11 (30. 3. 2011), rulebook on the work of the Institute's medical commissions under 82/09 | title only, act list | **not found** |

- **Which one is in force** is not known from a text. By title and date the latest is 21/24 with 16/25; whether 62/23 or 21/24 ended 41/04, and what became of 14/11, is in their final articles.
- **Where they were looked for**: the files of `FMBI` with 'pravilnik' or 'novine' in the name that the Wayback Machine lists (none of these); `mbp.ks.gov.ba/propisi` (names this rulebook with 41/04 only, no file) and the files of that site in the Wayback Machine; `imvzs.ba` (asks for a browser, not worked around; the Wayback Machine's
  list of it did not answer on 2026-12-25; it was read in MH-1586); the gazette's issue pages (titles only); web searches.
- **What judgments say of the amendments** (leads, not texts): `portalfo1.pravosudje.ba/vstvfo-api/vijest/download/92918` names an objection to the finding under čl. 4 of 63/15, and a rule against a percentage under 20 % for the wounded and captured under čl. 1 st. 1 of an amending rulebook (the rule the law has in čl. 3 st. 5 since 90/17);
  `…/92928` cites čl. 8 with 41/04, 29/11, 63/15 and 22/16.
- **Searched again on 2027-01-02 (MH-3077)**, with the amendments 15/13, 17/13 and 34/18 of the other two rulebooks: web searches and the gazette's pages of 21/24 and 16/25 (titles only): **not found**. An excerpt of **14/11** (čl. 1 to 6, then it breaks off; the rest for subscribers) is at
  `http://www.podaci.net/_gBiH/propis/Pravilnik_o_radu/P-rlkimv04v1114.html`, a private collection: by čl. 2 the Institute's commissions in the control work by 82/09, the veterans' law and the rulebooks of 41/04. Not ingested. Judgment `…/92918` recounts the amending rule (not under 20 %) after a judgment of the Supreme Court of 4. 2. 2021, without the gazette number;
  `…/92848` describes the Institute's first-instance commission for persons under the veterans' law in 2014 and 2016; `https://vsud-fbih.pravosudje.ba/vstvfo-api/vijest/download/126006` cites čl. 2 st. 1 tač. 5 and čl. 13a, which the text of 2004 does not have.
- `FMBI/2020/05/PRAVILNIK-O-SARADNJI-U-POSTUPKU-MEDICINSKOG-VJESTACENJA-ZDRAVSTVENOG-STANJA-1.pdf` is, despite its name, an agreement of the Ministry and the Institute under 82/09 čl. 16, not a rulebook; not ingested.

## Early retirement of veterans (41/13 to 6/26) and holders of war honours (70/05 to 6/26) (MH-1655)

Recipe `scripts/corpus/fbih_veterans_pensions_honours.py`; edits and the transcription under the two slugs in `scripts/corpus/amendments/` and `scripts/corpus/transcribed/`. `FMBI` and `PARL` as above; `REG` = the Government's old register, `fbihvlada.gov.ba/bosanski/zakoni/`, through the Wayback Machine. Full addresses with snapshots: `source_urls` in each `meta.json`.

| Act | Source | Status |
|---|---|---|
| 41/13 (29. 5. 2013) | `parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p/`, the adopted text; compared with `REG/2013/zakoni/11bos.html` | ingested; the Ministry's gazette file answers 404 in the Wayback Machine |
| 90/17, 6/26 of 41/13 | `PARL/Usvojeni materijali_2017/`, `_2026/` | applied |
| 29/22 of 41/13 | `FMBI/2024/02/`, gazette page | applied |
| 70/05 (15. 12. 2005) | `REG/2005/zakoni/40bos.htm`, equal letter by letter to the gazette page `FMBI/2024/02/…-70-05.pdf` after the corrections in the recipe | ingested |
| 61/06, 9/10 of 70/05 | `REG/2006/zakoni/40bos.htm`, `REG/2010/zakoni/12bos.htm` | applied; the Ministry's file named 9/10 holds the change of 33/04 |
| 90/17, 29/22, 60/24 of 70/05 | `FMBI/2024/02/`, `2024/09/`, gazette pages (60/24 a scan, transcribed) | applied |
| 6/26 of 70/05 | `PARL/Usvojeni materijali_2026/` | applied |

- **Act lists** 2005 to 100/26 (`gazette_toc.py`; 72/12, 90/18, 59/19, 61/19, 4/22 and 5/22 list no act): no other amendment, no repeal, no Constitutional Court judgment by title.
- **Seen by title, not ingested**: under 41/13 the decrees on the certificates 49/13, 56/13 and 70/13 and the payment coefficient 100/14; under 70/05 the rulebook on certificates of police honours 80/11 and the Government's yearly decisions on the base and the coefficient (latest 22/26, 78/26). The earlier pension law 42/11, 37/12 ended in 2013.

## The law on federal institutions of social protection (MH-1549)

`corpus/fbih/zakon-o-ustanovama-socijalne-zastite-federacije-bosne-i-hercegovine`, built by `scripts/corpus/fbih_social_institutions.py`. Probed on 2026-12-24.

- **Text**: 64/22 (12. 8. 2022, act 1502), gazette pages with a Unicode text layer, `https://api.fmrsp.gov.ba/files/98090831-b9be-4e14-80d3-872682bea259` (SHA-256
  `ebdbbfe32561183674bfb7b1350107079de7ff2e6ce6e5a53c5e7bf1458c7903`, 19 pages): the whole Bosnian text, the Croatian one only to čl. 3. The recipe adds the server's missing
  Sectigo intermediate certificate and verifies the chain.
- **Act lists** 2022–2026 (`gazette_toc.py --gazette fbih`): no amendment, correction or repeal; not conclusive 2022/004 and 005, before this law.
- **Implementing acts seen in the lists** (95/22, 96/23 and 50/24 ingested later, section on MH-1565; the others not): Uredba on proving the conditions for appointment 95/22 (30. 11. 2022; čl. 47, 55, 62); Pravilnik on records of users 38/23 (24. 5. 2023; čl. 35); Pravilnik on minimum standards of social
  care and support 96/23 (13. 12. 2023; čl. 6); Uredba on the boards' pay 50/24 (3. 7. 2024; čl. 50, 58); Pravilnik on professional supervision 87/26 (6. 11. 2026; čl. 76). Rules of the institutions: Sarajevo 41/23, Bakovići 45/23, Drin 56/23,
  Pazarić 57/23. None of the other bylaws of čl. 89 was recognised by title (searched: 'USTANOVAMA SOCIJALNE ZAŠTITE', 'FIZIČKOG OGRANIČ', 'INDIVIDUALN', 'STRUČNI NADZOR', 'LIJEKOVA', 'DIJAGNOSTIČ', 'ZAVODSK').
- The law it ended, 31/08 with 27/12 (čl. 93), was not looked for.

## Foster care bylaws (MH-1568)

`corpus/fbih/pravilnik-o-stambenim-i-materijalnim-uslovima-za-obavljanje-hraniteljstva-u-federaciji-bosne-i-hercegovine` and
`corpus/fbih/pravilnik-o-centralnom-registru-u-oblasti-hraniteljstva-u-federaciji-bosne-i-hercegovine`, built by `scripts/corpus/fbih_foster_care_bylaws.py`. Read on 2026-12-24.

| Text | Where | SHA-256 |
|---|---|---|
| 31/18 (25. 4. 2018), pp. 101–102, act no. 571: the whole Bosnian text, then the start of the Croatian one | Ministry of labour and social policy of Kanton Sarajevo, `https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/31_18.pdf` | `069f2c8dfb45e6c8f6d3de64166c76081b11df0a489dbe5fc4c6ada1429db9cc` |
| 35/18 (9. 5. 2018), pp. 159–160: the Bosnian text from the title on, without the preamble | the same, `35_18.pdf`; the same file at `https://kuip.ks.gov.ba/sites/kuip.ks.gov.ba/files/2024-06/35_18.pdf` | `96810fa12f37405e8c1c649b6bc183c92b94214c998c6e905718c73474daa3b5` |
| 35/18, p. 153: act no. 671, the preamble and first lines of the Croatian text (OCR) | Federal Ministry of Trade, `fmt.gov.ba/…/145-pravilnik-mtu-izmjene-i-dopune-052018/file.html`, Wayback snapshot of 2023; the live site asks for a browser | used for the legal basis only |

- **How they were found.** By guessing the file name `<number>_<year>.pdf` in the folder where the Ministry keeps `9_18.pdf`; the page `mrsri.ks.gov.ba/propisi` has no link whose text names foster care. Try the pattern for other federal acts on social protection.
- **The Federal Ministry's page** `https://fmrsp.gov.ba/zakon-o-hraniteljstvu-u-federaciji-bih--podzakonski-akti` does not list the two rulebooks. It lists (files at `https://api.fmrsp.gov.ba/files/<id>`; certificate: MH-1547 above):
  the application form A-01 of čl. 58 st. 2 (`1ea2549f-b9e9-469a-a30c-e0df8a50eccb`, Word); forms A-02 to A-05 for the interviews, the expert assessment and its revision, all also in one PDF, 'Uputstvo o popunjavanju obrazaca …' (`8cebca28-ed65-4600-94a8-c07f01201f46`); training forms B-01 and B-03 to B-07 (no B-02, MH-1573);
  the training programme of čl. 58 st. 4 for 2025 (`ded75ac1-d362-475b-abd6-18ecd85733f3`) and 2026 (`c5a6a56b-f073-4b32-879c-90398e71ac7b`), scans of 12 and 24 pages.
- **Not ingested.** The forms: blanks to fill in, with no rule in articles. The programme: a yearly act, to be transcribed by hand; ingested in MH-1573 (below).
- **Not found**: the form for the foster carer's reports (čl. 36 st. 4, čl. 58 st. 3), neither on that page nor in the act lists.

## Programme of training of foster carers for 2026 (MH-1573)

`corpus/fbih/program-osnovnih-i-dodatnih-edukacija-hranitelja-u-federaciji-bosne-i-hercegovine-za-2026-godinu`, built by `scripts/corpus/fbih_foster_training_programme.py`. Read on 2026-12-24.

| Text | File at `https://api.fmrsp.gov.ba/files/` | Use |
|---|---|---|
| Programme for 2026, broj 05-31/11-671/26 of 20. 2. 2026, scan of 24 pages (the same 12 twice), listed 25. 2. 2026 | `c5a6a56b-f073-4b32-879c-90398e71ac7b` (SHA-256 `daf300978fe7be5068ab202a7b2d112c1ed5b0b0ffc0191a87fbda379ddf1dfa`) | transcribed by hand from pages 1–12; pages 13–24 compared with them by a script, line by line |
| Programme for 2025, broj 05-31/11-1270/25 of 9. 5. 2025, scan of 12 pages, listed 23. 5. 2025 (number and date as cited in the 2026 one, point 28.2) | `ded75ac1-d362-475b-abd6-18ecd85733f3` | pages 6–8 read for comparison (points 12.2 to 20.4); not ingested |

- **The list of files as JSON**: `https://api.fmrsp.gov.ba/api/posts/zakon-o-hraniteljstvu-u-federaciji-bih--podzakonski-akti`, with the day each was posted. Look there for the programme for 2027 (due by 1. 3. 2027); on 2026-12-24 it was not posted.
- **Not in the gazette**: the programme is published on the website (point 29); the act lists 2018–2026 show none (MH-1568's search for HRANITELJ).
- **Annexes** (point 26), read, not ingested: forms B-01 and B-03 to B-07 (Word; blanks) and the list of certified educators (`fceca01c-acde-41ff-bd3e-d61df73e040c`, names of persons). Form B-02, the training plan, is not on the page.
- **Scans.** Pages of 2026 are plain JPEG images; those of 2025 need `g4.py --place --dark 0`.

## Rulebooks on documents for the child allowance (MH-1868)

`corpus/fbih/pravilnik-o-potrebnoj-dokumentaciji-za-ostvarivanje-prava-na-djeciji-dodatak` (71/24 with 4/25) and `…-na-djecji-dodatak-69-22`, built by `scripts/corpus/fbih_child_allowance_rulebook.py`. Read on 2026-12-24 and 25. Files `F/…` are at `https://api.fmrsp.gov.ba/files/`.

| Text | Where | Use |
|---|---|---|
| 71/24 (11. 9. 2024), pp. 22–25, Bosnian, text layer | Kanton Sarajevo ministry, `https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/71_24.pdf` | base text |
| 71/24, 20 pages, all three languages, OCR text layer | `F/eee242c7-568d-40b2-a35b-6752cafb1a3e` | not used: poorer text |
| Form FBIH-DD, Bosnian | `F/217f1b90-6f22-49b2-9cbf-62ebe81194a0` | read, not ingested |
| 4/25 (22. 1. 2025, act 70), pp. 5–6, JPEG scan | `F/83322b3e-6b6a-4d48-86f9-9aa6aa542903` (SHA-256 `0cf889add919f4407df7405395f02967e6c280bf475a3d7e8e2c130f121256b7`) | Bosnian text transcribed by hand; the other two prints say the same |
| 69/22 (31. 8. 2022, act 1572), text layer, all three languages | the Ministry's old site, Wayback snapshot 20230516074934 (address in the recipe) | base text of the repealed act |
| Instruction ('Uputa') to the centres for social work, 05-02/3-1981/24 of 12. 12. 2024, scan; Croatian 'Naputak' `F/b911d009-aca5-4c4d-9464-6f842c94b1dc` | `F/35ed0b53-b9d1-4898-b4a3-9e069dfec026` | points 1–23 read, **not ingested**: not in the gazette, an internal instruction |

- **The list of files as JSON**: `https://api.fmrsp.gov.ba/api/posts/zakon-o-materijalnoj-podrsci-porodicama-s-djecom-u--federaciji-bih`. The server leaves out its intermediate certificate (`fbih_civilian_victims_bylaws.fetch` adds it).
- **Act lists** 2022–2026 on sluzbenilist.ba (`gazette_toc.py --gazette fbih`): 69/22, 71/24, 4/25, no other; 2022/004 and 2022/005 list no act.
