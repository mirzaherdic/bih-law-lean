# Sources: Hercegovačko-neretvanski kanton

Records of the sources of particular acts of Hercegovačko-neretvanski kanton / Hercegovačko-neretvanska županija (`canton-hercegovacko-neretvanski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/sources/canton-hercegovacko-neretvanski--education.md`: education.

## HNK: education, health care, internal affairs, spatial planning and construction (MH-202, MH-204, MH-206, MH-208)

One section for the canton's sweeps, as `corpus/SOURCES.md`, which held the index until MH-768, had room for one index row only (MH-206, MH-768); each issue's
record is a subsection.

### HNK: health care laws (MH-204)

Roadmap phase 5, Hercegovačko-neretvanski kanton, health. **No act ingested: the canton has no law on health care or
health institutions.** Health care there is governed by the FBiH laws, the cantonal Ministry's rulebooks and the
decisions of the Assembly, the Government, the Ministry and the insurance institute. The issue was closed as Canceled.
Searched on 2026-12-20.

How it was searched:

- The **Ministry of Health, Labour and Social Welfare** (Ministarstvo zdravstva, rada i socijalne skrbi HNŽ/K,
  `https://mzrss.hnzk.ba`, on the Government's Next.js CMS). Its page 'Sektor zdravstva → Zakoni i podzakonski akti' has
  four tables: 'Zakoni Federacije BiH - Sektor zdravstva' (19 entries, all FBiH, RBiH or state laws, from the Zakon o
  zdravstvenoj zaštiti 46/10, 75/13 to the Zakon o sprječavanju i suzbijanju zlouporabe opojnih droga 8/06), 'Pravilnici
  Federacije BiH', 'Odluke' (one: the Odluka o slobodnim lokacijama za osnivanje ljekarni za 2024. godinu) and 'Pravilnici
  HNZ' (two: the Pravilnik o načinu ostvarivanja prava na slobodan izbor doktora medicine i doktora stomatologije
  primarne zdravstvene zaštite u HNŽ, Narodne novine HNŽ 10/18, and the Pravilnik o radnom vremenu u zdravstvenim
  ustanovama koje imaju status ugovorne zdravstvene ustanove, 1/19); 'Ostalo - Sektor zdravstva' holds lists of medicines,
  programmes, examiners and appointments. There is no table of cantonal health laws, while the social welfare sector has
  one ('Zakoni HNZ-K - Sektor socijalne skrbi': the Zakon o socijalnoj skrbi / zaštiti 1/25 and the Zakon o materijalnoj
  potpori obiteljima s djecom 9/22 with 11/23 and 1/25). The pages render the tables client-side; their rows come from
  the site's JSON endpoint `/api/table/<slug>?domain=https%3A%2F%2Fmzrss.hnzk.ba&searchTerm=&page=N&pageSize=20` (slugs
  `zakoni-federacije-bih-sektor-zdravstva-20-org_cmnft1jg300fs012sgxapc0pd`, `pravilnici-federacije-bih-sektor-zdravstva-21-…`,
  `pravilnici-hnz-sektor-zdravstva-22-…`, `odluke-sektor-zdravstva-23-…`, `ostalo-sektor-zdravstva-36-…`,
  `zakoni-hnz-k-sektor-socijalne-skrbi-39-…`, each ending in the organisation id), and attachments are on
  `https://static.vijeceministara.gov.ba/public.storage.gov.cms/organizations/org_cmnft1jg300fs012sgxapc0pd/acts-documents/`.
- The **rulebook 10/18** (Narodne novine HNŽ 10/18 of 28. 12. 2018, from p. 92; a scan of the gazette pages
  posted by the insurance institute, `https://www.zzo.ba/assets/media/pravilnik-o-izboru-lijecnika.pdf`, read on the
  rendered page): its preamble rests on čl. 68 of the Zakon o organizaciji organa uprave u HNŽ (9/09), čl. 64 st. 4 of
  the FBiH Zakon o zdravstvenom osiguranju (30/97 … 36/18), čl. 7 of the FBiH Pravilnik o načinu ostvarivanja prava iz
  obveznog zdravstvenog osiguranja (31/02) and čl. 16 st. 1 of the FBiH Zakon o pravima, obvezama i odgovornostima
  pacijenata (40/10); its čl. 2 has insured persons exercise health care 'sukladno odredbama Zakona o zdravstvenom
  osiguranju, Zakona o zdravstvenoj zaštiti, Zakona o pravima, obvezama i odgovornostima pacijenata'. No cantonal health
  law is cited.
- The **Assembly's yearly lists of adopted acts** 1998–2024 (`skupstina-hnz-k.ba`, page 'Popis usvojenih akata'; see
  MH-202 above): none of the 244 items (the 2022 list is posted twice) whose title begins 'Zakon' is a law on health care, health institutions,
  hospitals, pharmacies, public health or infectious diseases. Health appears only in the Zaključak na Nacrt Zakona o
  liječenju neplodnosti biomedicinski potpomognutom oplodnjom (2017, item 593, a federal draft) and two Rješenja on the
  commission for private practice in health (5/98, items 89 and 90). The lists are not complete (the 2000 list lacks
  issue 5/00, which holds the primary education law) and none covers 1996–1997.
- The **Assembly's news** (`/wp-json/wp/v2/posts`, searched for 'zdravstvenoj zaštiti', 'zdravstven', 'bolnic',
  'ljekarn', and every law named in the posts since 1. 1. 2025, to 18. 12. 2026): no cantonal health law adopted or
  proposed. The post of 3. 10. 2023 reports the Assembly's positive opinion on the Statute of the Zavod za javno
  zdravstvo HNŽ/K, which 'usklađuje … sa Zakonom o zdravstvenoj zaštiti' (no cantonal law of that title is on any list).
- The **insurance institute** (Zavod zdravstvenog osiguranja HNŽ/K, `https://www.zzo.ba/hr/dokumenti/zakoni`): lists
  only the FBiH Zakon o zdravstvenom osiguranju (with 61/22), Zakon o zdravstvenoj zaštiti, Zakon o pravima, obvezama i
  odgovornostima pacijenata and Zakon o lijekovima i medicinskim sredstvima. Its Statute
  (`/assets/media/STATUT_ZAVODA.PDF`, adopted under the FBiH law 30/97, 7/02) names in čl. 3 a 'Zakon o zdravstvenom
  osiguranju Hercegovačko-neretvanske Županije/kantona' without a gazette number; that would be health insurance, which
  the canton issues leave out (as MH-168, MH-177 and MH-186 did), and no such law is in the Assembly's lists 1998–2024.
- The Zavod za javno zdravstvo HNK (`https://zzjzhnk.ba/`) answers HTTP 403 to the runner. A web search found no
  cantonal health care law of the canton (the hits are the FBiH laws and other cantons' laws on a commercial database,
  not opened).

Not searchable: the gazette itself (no free archive) and the acts of 1996–1997. A law of those years still in force
would be on the Ministry's list and among the legal bases of its rulebooks; it is in neither.

### HNK: internal affairs laws (MH-206)

Roadmap phase 5, Hercegovačko-neretvanski kanton, internal affairs. Recipe: `scripts/corpus/hnk_internal_affairs.py`; edit
list `scripts/corpus/amendments/canton-hercegovacko-neretvanski-zakon-o-unutrasnjim-poslovima-hercegovacko-neretvanskog-kantona.json`;
transcriptions `scripts/corpus/transcribed/canton-hercegovacko-neretvanski-zakon-o-izmjenama-i-dopunama-zakona-o-unutarnjim-poslovima-5-22.txt`
and `…-12-25.txt`. Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona / Zakon o unutarnjim poslovima Hercegovačko-neretvanske županije-kantona | 2/98 (item 19), 4/01 (item 131), 2/02 (HR decision, item 176), 3/02 (correction, item 198), 4/02 (HR decision, item 226), 1/03 (items 246, 247), 2/06 (item 26), 5/08 (item 88), 6/08 (correction), 5/22 (item 288, 24. 6. 2022), 12/25 (item 545, 6. 8. 2025) | **Ingested**: the Ministry's unofficial consolidated text to 6/08 (Bosnian, Word) with 5/22 and 12/25 applied (21 edits, Croatian edition, transcribed from scans); 345 norms |
| Zakon o policijskim službenicima HNK | 9/07, 9/12, 7/19, 5/22, 12/22, 5/23, 12/25 | Ingested later (MH-784, below); 863 norms (MH-785) |
| Zakon o oružju i municiji u HNK (5/17, 5/20), Zakon o javnom redu i miru (9/09), Zakon o javnom okupljanju (4/00, 13/08), Zakon o zaštiti od požara i vatrogastvu (3/23), Zakon o zapaljivim tečnostima i gasovima (3/05), Zakon o eksplozivnim materijama za privrednu upotrebu (3/05, 5/09), Zakon o sprječavanju nereda na sportskim takmičenjima (3/05, 5/09) | on the Ministry's 'Zakoni' table | Not ingested: weapons, public order, assembly, fire, explosives and sports events, outside 'internal affairs and police officials' (as for the other cantons) |

**Where the texts are.** The Ministry of Internal Affairs (`https://mup.hnzk.ba`, on the Government's Next.js CMS; the old
domain `muphnk.ba` redirects there) has a page 'Legislativa' (`/bs/legislative`) with tables 'Zakoni', 'Uredbe', 'Pravilnici'
and others. The tables are rendered client-side; their rows come from the CMS's JSON endpoint
`https://mup.hnzk.ba/api/table/<slug>?domain=https%3A%2F%2Fmup.hnzk.ba&searchTerm=&page=1&pageSize=50`, the slug printed in the
page's HTML (`org_cmnfsvlee00ec012soqo06q84_639113348808261824` for 'Zakoni', 12 rows on 2026-12-20; 'Uredbe'
`…_639113349734582657`, 'Pravilnici' `…_639114015873720736`). Each row names the law with its gazette numbers in four languages
and links its files on `https://minio-t0cs4woco0wwgocowo0s8ggo.hnzk.ba/public-dev.storage.gov.cms/organizations/org_cmnfsvlee00ec012soqo06q84/assets/`.

**Files of the interior law** (SHA-256 checked in the recipe):

- `…/20260409_11_24-asset-639113306992108698.docx`, 'Zakon-o-unutrasnjim-poslovima-nesluzbeni-precisceni-tekst-Bos.docx' (56 586
  bytes, SHA-256 `1983066c88ab62afca1651102f84254d126477442a82ed361e812d5214f122c0`): the consolidated text, typed, headed
  'Narodne novine HNK” br. 2/98, 4/01, 3/02, 1/03, 2/06, 5/08 i 6/08'; 90 article headings, some irregular ('Članak 19. a',
  'Član 19. ee', 'Član. 33 .', 'Člana41.'); the indents of čl. 19f and the numbers of the old čl. 19i are Word list numbering; the
  'Etički kodeks za profesionalne policajce' follows čl. 80.
- `…/20260409_11_24-asset-639113306992107073.pdf`, 'Zakon-o-izmjenama-i-dopunama-Zakona-o-unutarnjim-poslovima-HNZ.pdf' (SHA-256
  `868139a80d5e51a2f3b662665b6aa2e6456f0654ffd4947be61daf38393b012c`): Narodne novine HNŽ 5/22 of 24. 6. 2022, pp. 1–2, item 288,
  two JPEG pages (1700 × 2200), no text layer.
- `…/20260409_11_24-asset-639113306992103854.pdf`, 'Zakon-o-izmjenama-i-dopunama-zakona-o-unutrasnjim-poslovima-HNK-SN-12-25.pdf'
  (SHA-256 `95ca0156700bbc85ba15fc3557b5ec3841307b9585e367988999f6e0b16ec176`): Narodne novine HNŽ 12/25 of 6. 8. 2025, pp. 1–2,
  two JPEG pages (1654 × 2338), no text layer; item 545 between item 544 (Zakon o izmjeni Zakona o materijalnoj potpori
  obiteljima s djecom) and item 546 (the police officials law's amending law).

Both scans are the Croatian edition; the Bosnian edition of 5/22 and 12/25 was not found. They were transcribed from the JPEG
pages, decoded with `scripts/corpus/jpeg_gray.py` and read column by column at full resolution.

**Amendment check.** The Assembly's yearly lists of adopted acts 1998–2024 (`skupstina-hnz-k.ba`, page 'Popis usvojenih akata';
MH-202 above) give the items in the table; the 2002 entries are the High Representative's decisions of 23. 5. 2002 ('Odluka …
o Zakonu o izmjenama i dopunama Zakona o unutrašnjim poslovima HNK broj: 193/02') and 6. 12. 2002 ('kojom se donosi Zakon o
izmjenama i dopunama Zakona o unutrašnjim poslovima HNK-a broj 86/02') and a correction. The Assembly's posts
(`/wp-json/wp/v2/posts?search=…`, 2022–2026) report the adoption of 5/22 (session of 15. 6. 2022, post of 16. 6. 2022) and 12/25
(31. 7. 2025), and its call of 5. 6. 2026 for members of the Neovisno povjerenstvo za odabir i reviziju cites the law as
'(„Narodne novine HNŽ/K“, broj: 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22 i 12/25)'. The consolidation and
5/22, 12/25 themselves omit 2/02 and 4/02 from the list; which provisions the HR's decisions wrote, and whether the Word file
has them as published, was not verified (the OHR posts the decisions; not read).

### HNK: police officials law (MH-784)

Recipe: `scripts/corpus/hnk_police_officials.py`; edit list
`scripts/corpus/amendments/canton-hercegovacko-neretvanski-zakon-o-policijskim-sluzbenicima-hercegovacko-neretvanskog-kantona.json`;
transcriptions `scripts/corpus/transcribed/canton-hercegovacko-neretvanski-zakon-o-…policijskim-sluzbenicima-<issue>.txt`;
readings `scripts/corpus/hnk_readings/zakon-o-policijskim-sluzbenicima.json`. Searched on 2026-12-22.

**Ingested**: Zakon o policijskim službenicima Hercegovačko-neretvanske županije (145 article entries), the Croatian edition
throughout, because the Ministry posts the amending laws from 7/19 on only in it. The table 'Zakoni' (second row; endpoint
above) links eight scans under `…/organizations/org_cmnfsvlee00ec012soqo06q84/assets/`:

| File | Holds | SHA-256 |
|---|---|---|
| `20260409_11_28-asset-639113308870528646.pdf` ('…-HNZ.pdf') | 9/07 of 14. 11. 2007, item 247, pp. 1–29, then 9/12 of 31. 10. 2012, item 395, pp. 1–2; Croatian; OCR text layer | `94f4c65a…46d5da` |
| `20260409_11_51-asset-639113322951583755.pdf` ('…-HNK.pdf') | the same in Bosnian; OCR text layer; not used | `eaa842a1…ba7ab2f1` |
| `20260409_11_28-asset-639113308870527266.pdf` ('…-9-12.pdf') | 9/12 again, no text layer; not used | `cfbb28ea…96adc0` |
| `20260409_11_28-asset-639113308870525804.pdf` ('…-7-19.pdf') | 7/19 of 28. 10. 2019, item 463, pp. 1–2 | `dde30bb7…a10286` |
| `20260409_11_28-asset-639113308870524187.pdf` ('…-5-22.pdf') | 5/22 of 24. 6. 2022, item 289, pp. 3–4 | `711ebc08…c0b839` |
| `20260409_11_28-asset-639113308870522786.pdf` ('…-HNZ_0.pdf') | 12/22 of 22. 12. 2022, item 745, p. 85 | `0161063b…e13682` |
| `20260409_11_28-asset-639113308870521251.pdf` ('Zakon-o-izmjeni-…-HNZ-K.pdf') | 5/23 of 10. 5. 2023, item 206, p. 1 | `c4f20f33…18c2f5` |
| `20260409_11_28-asset-639113308870518399.pdf` ('…-HNK-SN-12-25.pdf') | 12/25 of 6. 8. 2025, item 546, pp. 2–4 | `8294e7ac…968f07` |

The scans are one JPEG a page (9/07: about 2300 × 3450), legible as they are. The OCR layer of the Croatian file is much
better than MH-206 judged from the Bosnian one ('cl)' for '(1)', 'poli "js.ki_ komesar' are the Bosnian file's): against the
hand transcription it differs, spaces, punctuation and diacritics aside, in 50 places, each looked up on the scan and listed in
the readings file (more than half are the tables of čl. 101 and 112). 7/19 to 12/25 have no second text to check against. The
page heads settle the dating the Assembly's 2023 list leaves open: item 206 is in Broj 5 of 10. 5. 2023, not in '5/24'.

**Amendment check.** The Ministry's list ends with 12/25. The Assembly's posts (`/wp-json/wp/v2/posts?search=policijskim`) report
the laws of 15. 10. 2019, 15. 6. 2022, 22. 12. 2022, 27. 4. 2023 and 31. 7. 2025; the titles of its posts from August 2025
to 21. 12. 2026 name no later one. The gazette's issues are not free.

### HNK: spatial planning and construction (MH-208)

Roadmap phase 5, Hercegovačko-neretvanski kanton, spatial planning and construction. Recipe: `scripts/corpus/hnk_spatial.py`.
Searched on 2026-12-20. **The canton has two laws** where most cantons have one:

| Act | Gazette | Status |
|---|---|---|
| Zakon o gradnji | Narodne novine HNŽ 4/13 of 7. 5. 2013 (item 157, pp. 1–21; Assembly, 13. 3. 2013, Broj: 02-01-XXII-078/13), Zakon o dopuni Zakona o gradnji 16/25 of 5. 11. 2025 (item 730; Assembly, 28. 10. 2025, Broj: 01-02-892/25) | **Ingested**, the Croatian edition, 16/25 applied by `amend.py` (2 edits); 554 norms |
| Zakon o prostornom uređenju | Narodne novine HNŽ 4/04 of 8. 6. 2004 (item 386, pp. 19–38), Zakon o izmjeni 4/14 of 28. 4. 2014 (item 132, p. 24: 'u članku 45. stavak 3. briše se'), Zakon o dopuni 16/25 (p. 1, after item 730; the text layer gives it no item number: a new čl. 50 st. (3), roof solar panels, charging points, low-voltage and utility connections) | **Ingested** in MH-786 from a transcription of the scan (see below), 4/14 and 16/25 applied (2 edits); norms: MH-787 |

**Where the texts are.** The **Ministry of Construction and Spatial Planning** (Ministarstvo graditeljstva i prostornog uređenja
HNŽ/K; `mgpu.hnzk.ba` redirects to `https://www.mgpu-hnk.gov.ba/hr/`, WordPress) has a page 'Propisi' (`/hr/propisi-hr/`,
server-rendered HTML, 12 entries on 2026-12-20) that lists the laws and bylaws of its sector with links to the gazette pages
under `/wp-content/uploads/2026/04/` (and `/2026/02/`, `/2026/03/`): 'ZAKON O PROSTORNOM UREĐENJU (Narodne novine HNŽ/K,
broj: 4/04, 4/14 i 16/25)', 'ZAKON O GRADNJI (… 4/13 i 16/25)', 'ZAKON O ODOBRAVANJU GRADNJE IZVAN GRANICA NACIONALNIH
SPOMENIKA ODNOSNO IZVAN PRIVREMENIH GRANICA I PROVOĐENJU MJERA ZAŠTITE (… 5/08)', the Zakon o komunalnoj djelatnosti (4/16),
the Zakon o upravljanju i održavanju zajedničkih dijelova i uređaja zgrada (1/06), the Uredba o građevinama, odnosno
zahvatima u prostoru od značaja za Županiju/Kanton (4/05, a scan), the Odluka o … statusa građevina … izgrađenih bez
pravomoćnog odobrenja za gradnju (9/15), two rulebooks (8/14, 8/15) and FBiH laws (the Zakon o stvarnim pravima 66/13,
100/13; the Zakon o preuzimanju Zakona o stambenim odnosima 11/98, 38/98, 19/99). All files are the Croatian edition
(Narodne novine HNŽ); no Bosnian copy (Službene novine HNK) was found. The Assembly's yearly lists of adopted acts
(`skupstina-hnz-k.ba`, see MH-202 above) give the gazette numbers.

**Zakon o gradnji.** Files (both checked by SHA-256 in the recipe):
`https://www.mgpu-hnk.gov.ba/wp-content/uploads/2026/04/2013-broj-4-Narodne-novine-3-23.pdf` (4/13, the issue's pages 1–21,
280 511 bytes, SHA-256 `075da0ac208717e5712468b5f4e46e6cc15a5811cfb0666d1f5f392dee38d70d`; despite the file name, the pages
print 'Broj 4 strana 1' … '21') and `…/2026/04/2025-broj-16-Narodne-novine-3.pdf` (16/25 page 1, holding both amending laws
of 28. 10. 2025, 248 243 bytes, SHA-256 `f937ed03321e6d9273ac3d4d411a0999f988b8de125ab4b4fdd890c7f53972eb`). Word-made, two
columns, a text layer with ToUnicode (Times New Roman; the running header's 'Hercegovačko-neretvanske županije' in CGTimes;
16/25 draws its bullets in Calibri). The issue prints each article's title as a plain centred line (no parentheses, no
other font) under 'Članak N.'; it misprints one heading ('Čanak 71.') and two paragraph numbers ('( 2)', '( 3)'), prints one
item with no space ('a)mehanička', čl. 4), numbers the only paragraphs of čl. 89 and 90 '(2)' and '(3)', and divides no word
at a line end (its one line-end hyphen joins 'građevno-instalaterske'). The recipe lists these; the act's `meta.json` notes
give each. Čl. 30 numbers none of its paragraphs, and 16/25 adds a '(3)' after 'stavka (2)' and makes the former third
paragraph '(4)'. Amendment check: the Ministry lists the law as '4/13 i 16/25'; the Assembly's lists 1998–2024 show no
amending act (they lack issue 4/13 itself, going from 5/13 to 3/13 in the 2013 list); 16/25 cites the base law as '4/13'
alone. Čl. 90 ends the application of the earlier law, which it cites as 'Zakona o gradnji (“Narodne novine HNŽ”, br.
5/04)' (the Assembly's 2004 list: 'Zakon o građenju', item 417, p. 4 of 5/04).

**Zakon o prostornom uređenju.** Recipe: `scripts/corpus/hnk_spatial_planning.py` (MH-786). The Ministry's file of the base text,
`…/2026/04/2004-broj-4-Narodne-novine-19-38.pdf` (4 858 596 bytes, SHA-256
`0b4a482717ed7f5d61088471bddee3578742ba67bf7310f0353ffd5bc6dba8ad`), is a scan of the gazette pages 19–38 of 4/04 (masthead
'utorak, 8. lipnja 2004. … Broj 4 - Strana 19'): 20 pages, each one JPEG 1240 × 1752 pixels (/FlateDecode over /DCTDecode,
quality 60, about 150 dpi), **scanned upside down**, no text layer. The text (two columns, small type) is legible on the
rendered pages and was transcribed by hand in MH-786
(`scripts/corpus/transcribed/canton-hercegovacko-neretvanski-zakon-o-prostornom-uredjenju-4-04.txt`), each page read twice, with no other
copy to check the transcription against: searched the Ministry's site, the Assembly's site and media library
(`/wp-json/wp/v2/media?search=prostorn`: only the 2021 Prostorni plan HNK and its parts), the Government's site, the
Wayback Machine for `mgpu-hnk.gov.ba`, `vlada-hnz-k.ba`, `skupstina-hnz-k.ba` and `mgpu.hnzk.ba`, and a web search. The
amending laws have a text layer: 4/14 (`…/2026/04/2014-broj-4-Narodne-novine-26.pdf`, SHA-256
`75f30731548a1bec32414c0fa5a12d5a2f10ae9dfb03ac13fcad22365b342842`; čl. 1 'U Zakonu o prostornom uređenju („Narodne novine
HNŽ“, broj: 4/04), u članku 45. stavak 3. briše se.') and 16/25 (the file above; čl. 1 adds to čl. 50 after 'stavka (2)'
a new stavak (3), 'Odredbe ovog Zakona ne primjenjuju se na:' roof solar panels for own needs, dismountable AC/DC charging
points for at most two vehicles, and cable and overhead connections to the low-voltage and PTT network and connections of an
existing building to the utilities). The Assembly's lists show no other amending act 1998–2024; the Ministry's
register still listed '4/04, 4/14 i 16/25' on 2026-12-22. To see the pages: the vendored pypdf gives each page's JPEG
(`/Resources` `/XObject`, `get_data()`), `scripts/corpus/jpeg_gray.py` decodes it, and rows and columns reversed turn it upright. The site
answers 406 to a bare 'Mozilla/5.0' user agent. The last page also holds the start of item 387, the Zakon o komunalnoj djelatnosti 4/04.

Not ingested (outside the issue's two laws, or bylaws): the Zakon o odobravanju gradnje izvan granica nacionalnih
spomenika … (5/08, text layer, `…/2026/04/2008-broj-5-Narodne-novine-4.pdf`), the Government's Uredba 4/05 (a scan) and the
Odluka 9/15 on the status of buildings built without a permit.

## ZDK, SBK, HNK: the acts applying the FBiH civil service law (MH-935)

Lead of MH-863. Recipe: `scripts/corpus/canton_civil_service_adoption.py`; transcriptions
`scripts/corpus/transcribed/canton-hercegovacko-neretvanski-uredba-o-primjeni-zakona-o-drzavnoj-sluzbi-1-12.txt` and
`…-uredba-o-dopuni-uredbe-o-primjeni-zakona-o-drzavnoj-sluzbi-1-14.txt`; edit list under `scripts/corpus/amendments/` (1 edit). Searched on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Uredba o primjeni Zakona o državnoj službi u FBiH u HNK | Službene novine HNK 1/12 (item 27, p. 18; 22. 2. 2012; Government, 15. 2. 2012, Broj: 01-1-02-243/12), Uredba o dopuni 1/14 (item 4, p. 2; 12. 2. 2014; Government, 31. 12. 2013, Broj: 01-1-02-2198/13) | **Ingested**, 1/14 applied; 4 articles, 9 norms |
| Uredba o produženju primjene Zakona o državnoj službi u Federaciji BiH | 6/11 | Not found; repealed by 1/12 čl. 3 |

- **Where:** scans of the two gazette pages on the civil servants' union's site (`https://www.sufbih.ba/zakoni-i-podzakonski-akti/`, files under
  `/wp-content/uploads/2024/02/Uredba-o-primjeni-…pdf` and `…/Uredba-o-dopuni-…pdf`, SHA-256 in the recipe): not an official site, but copies of
  the gazette's own pages. The canton's gazette has no free archive (MH-202 above), and the Assembly's lists do not cover the
  Government's decrees.
- The union's page also links civil service and pay laws of other cantons (mostly retyped); not used.
- **No later cantonal law found:** the Assembly's lists 2012–2024 and its 68 posts of 2025–2026 name none.

## Zakon o ustanovama: whether the canton has a law of its own (MH-1190)

None found; **not settled for 1996 and 1997**. Searched on 2026-12-23.

- The canton's laws say 'Zakon o ustanovama' with no gazette.
- The Assembly's yearly lists of adopted acts, 1998 to 2024 (`https://skupstina-hnz-k.ba/popis-usvojenih-akata/`, text layers), name no law on institutions and no amendment of one. The lists were not
  checked for gaps, and none covers 1996 and 1997.

## HNK: the decree on police pay (MH-1175, MH-1179)

Searched on 2026-12-23. The bylaw of čl. 95 of the police officials law is on the Ministry's page `https://mup.hnzk.ba/bs/legislative`, table 'Uredbe'
(`https://mup.hnzk.ba/api/table/org_cmnfsvlee00ec012soqo06q84_639113349734582657?domain=https%3A%2F%2Fmup.hnzk.ba&searchTerm=&page=1&pageSize=100`), listed as 'Uredba o utvrđivanju
osnovice plaća, platnih razreda i koeficijenata za policijske službenike MUP-a HNK … 13/08, 1/09, 6/23, 7/23, 5/25'. **Found in MH-1175, ingested in MH-1179** (6 articles, 21 norms; recipe `scripts/corpus/hnk_police_pay.py`, transcriptions
`scripts/corpus/transcribed/canton-hercegovacko-neretvanski-uredba-o-*plac*`). Files under
`https://minio-t0cs4woco0wwgocowo0s8ggo.hnzk.ba/public-dev.storage.gov.cms/organizations/org_cmnfsvlee00ec012soqo06q84/assets/`, one page image per gazette page:

| File | Holds | SHA-256 |
|---|---|---|
| `20260409_12_19-asset-639113339543728016.pdf` (the same bytes as `…543725944.pdf`) | 13/08 of 31. 12. 2008, item 465, p. 10 (whole, čl. 1–6; Broj: 01-1-02-2620/08, 18. 12. 2008) and 1/09 of 16. 2. 2009, item 3, p. 67 (new čl. 3 and 5); Croatian | `8d28fd2b…b83bac6b` |
| `20260409_12_19-asset-639113339543723461.pdf` | 6/23 of 6. 6. 2023, item 274, p. 161 (new čl. 3 with eleven pay grades, čl. 5); Croatian | `be6f3874…cd004c07d42` |
| `20260409_12_19-asset-639113339543720658.pdf` | 7/23 of 7. 7. 2023, item 373, p. 11 (new čl. 5); Croatian | `8b8131cd…fe3599e65` |
| `20260409_12_19-asset-639113339543717067.pdf` | 5/25 of 13. 3. 2025, item 164, p. 1 (new čl. 3 and 5); Croatian | `640b748d…a70b02df3` |
| `20260409_12_24-asset-639113342572914159.pdf` ('…-HNK.pdf') | 13/08 p. 10 and 1/09 p. 67 in the Bosnian edition; read beside the Croatian one: the same rules and numbers | `6e9bcb86…7a238a0f8` |

Čl. 4 st. 2 of 13/08 announces a separate bylaw on allowances. It is in none of the Ministry's tables ('Uredbe', 'Pravilnici', both read whole), nor is the minister's bylaw of čl. 99 st. 5
of the police law. Looked for again in MH-1179 (the tables 'Zakoni', 'Uredbe', 'Pravilnici' and a web search): not found.

**Collective agreements of the canton's police** (MH-1179, searched on 2026-12-23; not ingested: MH-1183). The police union's site, not official, `https://www.sindikatpolicijehnzk.ba/category/dokumenti/`:

| Agreement | Where | State |
|---|---|---|
| signed 20. 2. 2025, two years | `/kolektivni-ugovor-2025-hr/`, `/kolektivni-ugovor-2025-bos/` | the PDF links are dead (404); no copy in the site's media list or the Wayback Machine |
| 1. 4. 2023, two years | `/wp-content/uploads/2023/04/KU2023.pdf`, 23 pages, text layer, SHA-256 `cf2145e0…f0341b6` | read for the comparison, not ingested; its period has ended |
| 2021 | `/wp-content/uploads/2021/04/KU21.pdf`; also the Wayback Machine, 9. 7. 2022 | opened, not compared |
| 2018 | `/wp-content/uploads/2018/12/KU_SP_Final.pdf` | not opened |

The civil servants' union reports the Government's agreement with both unions on the coefficients of 5/25, and a rise of the base by 5% from 1 October (`https://nsdsnhnzk.com/postignu-dogovor-o-novim-koeficijentima`, 17. 3. 2025); no act on the base was found.

## HNK: accessibility regulation, not found (MH-1211)

Searched on 2026-12-23. The Zakon o gradnji 4/13 čl. 8 st. 2 requires a cantonal regulation on access for persons with reduced mobility. **No such act
was found, so none is ingested.** This does not prove that there is none.

- The Ministry's page 'Propisi' (`https://www.mgpu-hnk.gov.ba/hr/propisi-hr/`) lists one decree (4/05, buildings of cantonal significance) and
  rulebooks, no regulation on accessibility; the site's search and media library have nothing for 'barijer'.
- Web searches for the regulation by subject and by the law's wording: nothing.
- Not read: the gazette's issues (not free).

## HNK: Constitution and Government law (MH-1326)

For BIH-1392. Recipe: `scripts/corpus/hnk_government_constitution.py` (notes in `hnk_government_constitution_notes.py`); transcriptions
`scripts/corpus/transcribed/canton-hercegovacko-neretvanski-zakon-o-vladi-3-07.txt` and `…-zakon-o-dopuni-zakona-o-vladi-5-09.txt`; edit
lists under `scripts/corpus/amendments/`. Searched on 2026-12-24.

| Act | Gazette | Status |
|---|---|---|
| Zakon o Vladi HNK | Službene novine HNK 3/07 (item 52, pp. 119–121; 7. 5. 2007), Zakon o dopuni 5/09 (item 184, p. 1; 13. 7. 2009) | **Ingested**, 5/09 applied; 22 articles, 62 norms |
| Ustav HNK | 2/98 (item 15), Amendments I 3/98 (item 42), II 4/00 (item 51), III–XII 7/04 (item 466), XIII–XVIII of 2. 8. 2021 | **Ingested**, amendments applied; 90 articles and čl. V.A, 251 norms |
| Zakon o Vladi HNK (2/98) with 3/01 | 2/98 (item 16), 3/01 (item 119) | Not found; repealed by 3/07 čl. 21 |
| Judgment of the Constitutional Court of FBiH on Amendment I | 5/98 (item 88) | Not found |

- **Government law:** scans of the gazette pages (Bosnian edition, CCITT images, no text layer) on the Federal Ministry of Culture and Sport's
  site, `https://fmks.gov.ba/kultura/legislativa/kantoni/hnk/17.pdf` (3/07) and `18.pdf` (5/09). The site no longer links the folder; files `1` to
  `21` answer, `22` and later do not. Use the bare domain: `www.` fails certificate verification. The folder also has 7/04 (archives, `2`), 3/05
  (libraries, `3`), 6/05 (theatres, `9`), 1/02 (ministries, `13`) and 4/07 (taxes, `15`, `16`): not ingested.
- **Constitution:** the Assembly's site, `https://skupstina-hnz-k.ba/wp-content/uploads/2022/05/` + `ustav-bs.pdf` (Bosnian, used),
  `Ustav-i-amandmani-na-Ustav-HNZ.pdf` (Croatian, with the dates and numbers of the amendments), `ustav-sr.pdf` (Serbian). Text layers, retyped, not
  gazette pages. `1.pdf` of the folder above is an older copy to Amendment XII whose wording differs in many places.
- **The issue of Amendments XIII–XVIII is not confirmed:** in the Assembly's list of 2021 the heading with the number is missing before items 338–342.
- **Decision 180/04** of the High Representative (1/04, item 333), which first enacted Amendments III–VIII, is on ohr.int; read, not ingested.
- The Government's pages `vlada.hnzk.ba/hr/ustav` and `/hr/zakoni-i-strategije` show no document.

## Hercegovačko-neretvanski kanton: local self-government law (MH-1360)

Zakon o lokalnoj samoupravi, Službene novine HNK 4/00 (item 52, from p. 1; adopted 27. 6. 2000). **Gap** (2026-12-24): the gazette's text is not free, and no official copy was found. The Assembly's lists of adopted acts 1998 to 2024 show no
amendment; its programme of 2015 planned one 'po presudi Ustavnog suda F BiH'. All ten cantons: `several.md`, "FBiH cantons: laws on local self-government (MH-1360)".

## Hercegovačko-neretvanski kanton: weapons and public order laws (MH-1649)

Recipe: `scripts/corpus/cantonal_weapons_order_2.py` (`no`). Replaces what the 'Not ingested' row of the internal affairs record above says of these two laws.

| Act | Gazette | Status |
|---|---|---|
| Zakon o javnom redu i miru | 9/09 (31. 12. 2009, item 460, pp. 27–33) | **Ingested**, transcribed by hand from the scan; ended 2/05 |
| Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu | 5/17 (7. 6. 2017, item 193), 5/20 | **Ingested** in MH-1675 (section below) |

- Files: the Ministry's list of laws (mup.hnzk.ba), scans without a text layer, one per edition of the site, under
  `https://minio-t0cs4woco0wwgocowo0s8ggo.hnzk.ba/public-dev.storage.gov.cms/organizations/org_cmnfsvlee00ec012soqo06q84/assets/`:
  - 9/09: `20260409_11_31-asset-639113311140395051.pdf`
  - 5/17: `20260409_11_31-asset-639113310680257610.pdf` (Croatian), `20260409_11_51-asset-639113322951581065.pdf` (Bosnian)
  - 5/20: `20260409_11_31-asset-639113310680254513.pdf` (Croatian), `20260409_11_51-asset-639113322951579275.pdf` (Bosnian)
- Amendment check (2026-12-25): the Ministry's list alone; the gazette is not free online.

The other cantons: `several.md`, "FBiH cantons: laws on weapons and on public order (MH-1625)". Leads: `documentation/leads/mh-1649-weapons-public-order.md`. **No norms yet.**

## Hercegovačko-neretvanski kanton: weapons law (MH-1675)

Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu, Službene novine HNK 5/17 (7. 6. 2017, item 193, pp. 1–21), amended by 5/20 (14. 9. 2020, item 313, pp. 3–4). **Ingested**, transcribed by hand from the scans.
Recipe: `scripts/corpus/hnk_weapons.py`, edits in `scripts/corpus/amendments/`. It ended the law of 3/2000 and 11/2008 (not ingested).

- Files: the Ministry's list of laws (mup.hnzk.ba), scans without a text layer (one JPEG per page), one per edition, under
  `https://minio-t0cs4woco0wwgocowo0s8ggo.hnzk.ba/public-dev.storage.gov.cms/organizations/org_cmnfsvlee00ec012soqo06q84/assets/`:
  - 5/17: `20260409_11_51-asset-639113322951581065.pdf` (Bosnian, transcribed; SHA-256 a80362307a5b…), `20260409_11_31-asset-639113310680257610.pdf` (Croatian; 30eb16fb291a…)
  - 5/20: `20260409_11_51-asset-639113322951579275.pdf` (Bosnian, transcribed; 07ab174a27c4…), `20260409_11_31-asset-639113310680254513.pdf` (Croatian; 5758c3681589…)
- Page 4 of 5/17 (čl. 6 st. (3) h) to čl. 10 st. (2) a)) is out of focus in the Bosnian scan; it was read with the Croatian page 4, which is sharp. The penal provisions of pages 17 to 19 (čl. 66 i) to 71) were compared with the Croatian edition: the same references and amounts. The other pages were read in the Bosnian scan alone.
- Amendment check (2026-12-25): the Ministry's list alone; the gazette is not free online.

The other cantons: `several.md`, "FBiH cantons: laws on weapons and on public order (MH-1625)". Leads: `documentation/leads/mh-1675-hnk-weapons.md`. Norms: MH-1679 (`corpus/notes/canton-hercegovacko-neretvanski.md`).

## Hercegovačko-neretvanski kanton: law on public gatherings (MH-2000)

Recipe: `scripts/corpus/cantonal_gatherings_2.py`. Files: scans that the Ministry of Interior's list of laws links; addresses in `meta.json`. Transcribed in `scripts/corpus/transcribed/` from the Bosnian edition.

| Act | Gazette | Status |
|---|---|---|
| Zakon o javnom okupljanju | 4/00 (24. 7. 2000, item 54), 13/08 (item 462) | **Ingested**, amendment applied |

This section replaces what the 'Not ingested' row of the internal affairs record above says of assembly. Amendment check (2026-12-25): the Ministry's list names these two acts only; the gazette is not free online and was not searched. The other cantons and the Federation: `several.md`, "FBiH cantons: laws on public gatherings (MH-1977)". Norms: 95, MH-2032; conventions: `corpus/conventions/misdemeanours.md`.

## Hercegovačko-neretvanski kanton: law on catering (MH-2060)

Recipe: `scripts/corpus/catering.py`; transcription in `scripts/corpus/transcribed/`.

- **Text used**: the gazette pages of 12/17 as a scan (17 JPEG pages of 619 × 825 pixels, no text layer), `https://mtto.gov.ba/wp-content/uploads/2025/07/Zakon-o-ugostiteljskoj-djelatnosti-HNK-BOS.pdf`
  (`a6d589c061915e39f94de5d14db8ec9618bd673bf4fd060bbe4b9a1442f46d42`), of the Ministry of Trade, Tourism and Environmental Protection, listed on `https://mtto.gov.ba/zakoni/`.
- **Croatian edition** (Narodne novine HNŽ 12/17): `https://mtto.gov.ba/wp-content/uploads/2024/03/Zakon-_o-ugostiteljskoj-djelatnost.pdf` (`fe1329c637ccd22f1bf79563985e22460b28643a2b90c60856035a03f52a465e`), letters drawn as outlines
  (`render_outlines.py` shows them sharply). Pages 3, 14 and 15 (čl. 9, 62 to 65) were compared: the same hours and amounts.
- **Amendment check** (2026-12-25): no amendment on the Ministry's list, nor in the Assembly's lists of adopted acts 2018–2024. Later lists are not posted; the gazette is not free online.
- **Access**: `mtto.hnzk.ba` has no documents; the Ministry's own site is `mtto.gov.ba`.

## Hercegovačko-neretvanski kanton: law on archival material (MH-2112)

Recipe: `scripts/corpus/archival_acts_2.py`; transcription in `scripts/corpus/transcribed/`, read twice against the scan (`fmks.gov.ba`, `hnk/2.pdf`, SHA-256 `95f2e617…`).

| Act | Gazette | Status |
|---|---|---|
| Zakon o arhivskoj građi | 7/04 (4. 11. 2004, item 468), not 6/04 as other lists say | **Ingested** |
| Odluka o početku rada Arhiva | 7/04 (item 476), supplement 8/04 (item 508) | Not found; may name the Archive's form |
| Rulebooks, instruction, exam programme, price list | 2005 (items 100–102), 2006 (items 63, 64) | Named, not found |

Amendment check (2026-12-25): the Assembly's yearly lists of adopted acts to 2024 (`skupstina-hnz-k.ba/popis-usvojenih-akata`): none. Not checked: 2025 and 2026. Norms: MH-2134. Lint: LINT-00310 (čl. 47 st. 2).
