# Sources: Hercegovačko-neretvanski kanton

Records of the sources of particular acts of Hercegovačko-neretvanski kanton / Hercegovačko-neretvanska županija (`canton-hercegovacko-neretvanski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; its last section lists every heading and the files that hold it.

## HNK: education laws (MH-202)

Roadmap phase 5, Hercegovačko-neretvanski kanton, education. Recipe: `scripts/corpus/hnk_education.py`. Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu | Službene novine HNK 4/12 of 13. 4. 2012 (item 91, pp. 1–24; Assembly, 19. 3. 2012, Broj: 02-01-XII-091/12) | **Ingested**, as published (the Bosnian edition), no amending act in the Assembly's lists 1998–2024; 628 norms |
| Zakon o osnovnom odgoju i obrazovanju | 5/00, 4/04, 5/04, 1/14, 7/16 and a 2022 Zakon o izmjenama (7/22) | Not ingested: one unofficial consolidation (to 7/16), the 2022 amendment not found; filed as MH-778 |
| Zakon o srednjoškolskom odgoju i obrazovanju | 8/00, 4/04, 5/04, 8/06 (the Assembly's 2006 list prints the Zakon o dopunama in 7/06) | Not ingested: two unofficial consolidations that disagree in substance, no amending act found; filed as MH-779 |
| Zakon o obrazovanju odraslih HNK (4/18), Zakon o predškolskom odgoju (5/00, a scan), Zakon o nostrifikaciji i ekvivalenciji inozemnih obrazovnih isprava (5/05), Zakon o prosvjetnoj inspekciji (4/04, 9/22) | on the Ministry's register | Outside "primary, secondary and higher education"; filed as MH-780 |

**Where the texts are.** The gazette (Službene novine Hercegovačko-neretvanskog kantona, Bosnian edition; Narodne novine
Hercegovačko-neretvanske županije, Croatian edition, same numbers) has no free archive. The sector's acts are posted by
the **Ministry of Education, Science, Culture and Sport** (Ministarstvo obrazovanja, nauke, kulture i sporta HNK,
`https://www.monkshnk.gov.ba`), register 'Propisi' (`/hr/propisi?page=1` … `5`, a server-rendered HTML list, 43 entries on
2026-12-20, filters by kind, sector and edition; each entry links `/storage/propisi/<id>.pdf`, most acts in both editions).
The Government's site (`vlada.hnzk.ba`, a Next.js CMS, files on `minio-t0cs4woco0wwgocowo0s8ggo.hnzk.ba`) links the
ministries and institutes but lists no laws in its HTML. The Assembly (`skupstina-hnz-k.ba`, WordPress; `skupstina.hnzk.ba`
answers HTTP 526) posts the **yearly lists of the acts it adopted, as published in the gazette** ('Popis usvojenih akata u
Skupštini HNK u YYYY. godini', 1998–2024, page 'Popis usvojenih akata', files under `/wp-content/uploads/bsk-pdf-manager/`;
text layer; each list is grouped under 'SLUŽBENE NOVINE BROJ N/YY' headings with item and page numbers, and the 2022 list
lacks the heading of the issue holding items 415–420) and news of its sessions (`/wp-json/wp/v2/posts?search=…`).

**Zakon o visokom obrazovanju u HNK.** Files (both checked by SHA-256 in the recipe):
`https://www.monkshnk.gov.ba/storage/propisi/01K94P1CS5A2KEBAWQG0D9Z0SC.pdf` (Bosnian edition, gazette pages 1–24 of 4/12,
276 053 bytes, SHA-256 `58cfa434b8d79bbefb5494a195ce9fdbecfd5ebd8edc719bfa1f358d6b27c7c0`) and
`…/01K94P2PW9VQCZ9VEA5VFPZWSN.pdf` (Croatian edition, Narodne novine HNŽ 4/12, 298 518 bytes, SHA-256
`ea2b8902869d4949ee871997a8ddc600291d5dc72545923f42ea584c8fef4e63`). One column, a text layer with ToUnicode, running header
'13. april, 2012. Broj 4 Strana N' / 'SLUŽBENE NOVINE Hercegovačko-neretvanskog kantona'. The issue divides no word at a line
end (its nine line-end hyphens join compounds, 'Hercegovačko-' / 'neretvanskog'); it misprints two article headings
('Člana 78.', 'Člana 90.'), a section title ('1.Upravni odbor') and a paragraph number (čl. 34 '3)'), and prints sub-titles
inside čl. 62 ('A) Univerzitet', 'B) Visoka škola'); the reader and the fixes are in the act's `meta.json` notes. Amendment
check: the Assembly's lists 1998–2024 show the law in 4/12 (item 13 of 2012, printed 'Skupština o visokom obrazovanju …')
and nothing amending it; the Ministry lists it as '4/12' alone beside its bylaws (7/12, 1/13, 4/14, 9/14, 8/24, 15/24);
2025–2026 issues were not available (the Assembly's posts of those years report no higher education law).

**The school laws: why they were not ingested.**

- *Primary* (Zakon o osnovnom odgoju i obrazovanju). The Ministry's register does not list it. The Pedagoški zavod Mostar
  (`pzm.ba`, 'Dokumenti', a Word list 'Popis zakona i drugih propisa iz oblasti osnovnog obrazovanja', `?wpdmdl=705`) cites it
  as '„Službene novine HNK“, broj: 5/00, 4/04 i 5/04'. The Assembly's lists give its amending laws: 4/04 item 383 (p. 1),
  5/04 item 424 (p. 56), 1/14 item 1, 7/16 item 396, and a 'Zakon o izmjenama Zakona o osnovnom odgoju i obrazovanju' in 2022
  (item 418, p. 93; the issue's heading is missing from the list; 7/22 by later citations). The Assembly's news of
  2. 8. 2022 ('Održana sjednica Skupštine …', `skupstina-hnz-k.ba/odrzana-sjednica-skupstine-hercegovacko-neretvanske-zupanije-kantona-2/`)
  says that law 'ukida ograničenje mandata ravnatelja osnovnih škola'; in the consolidation below the limit is čl. 97
  third paragraph ('… ista osoba može u istoj javnoj školskoj ustanovi biti ponovno imenovana na samo još jedan mandat').
  The only full text is the Zavod za školstvo Mostar's 'PROČIŠĆENI NESLUŽBENI TEKST („Narodne novine HNŽ/K“, broj: 5/00,
  4/04, 5/04, 1/14 i 7/16)' (Croatian, typed, 34 pages), no longer on the Zavod's site (`zavod-skolstvo.ba` now redirects
  to `zavod-skolstvo.hnzk.ba`, which answers 404 for the old path) but in the Wayback Machine:
  `https://web.archive.org/web/20230604211521id_/http://zavod-skolstvo.ba/wp-content/uploads/2022/02/ZAKON-O-OSNOVNOM-ODGOJU-I-OBRAZOVANJU.pdf`
  (SHA-256 `61cdddcb9360234d081e9ffafe4cdd1c3c6a9724e4c3e6eda864f15e0ef7043e`; 125 articles with 22a, 34a, 37a, 37b, 38a,
  39a, 57a, 85a, 104a, 104b, 122a; it prints some headings 'Članak 37.a.' and one '37.b' without 'Članak'). The text of the
  2022 law was not found (searched: the Ministry's register, the Assembly's site and posts, the Government's site, the
  Wayback Machine for the Ministry, Government, Assembly and Zavod domains, web search).
- *Secondary* (Zakon o srednjoškolskom odgoju i obrazovanju). Three copies, none a gazette page:
  1. the Ministry's 'Prečišćen tekst' (Bosnian, `…/storage/propisi/01M48AYTK5HQTBQ4S1A0JNSNMY.pdf`, SHA-256
     `46a24a9db93c95d525cea9499ac60c8dc8be66da5346c12e99e378e221acb18f`, listed as 'Službene novine HNK … 8/00, 4/04, 5/04,
     8/06'): clean wording, but its Word file numbers every paragraph from the section title over čl. 34 to the last item
     of čl. 67a with one running list number ('1.' to '244.'), which the text layer prints and which replaced the labels
     of the lists in those articles; it lacks the chapter title 'VI. UČENICI', numbers the second chapter 'I.' and every
     section '1.', prints čl. 21's third paragraph twice, ends čl. 78's third paragraph at '… ako je srednja ocjena
     najmanje' and grades 'odličan (4)' in its first;
  2. the Zavod za školstvo's 'Neslužbeni pročišćeni tekst („Narodne novine HNŽ/K, br. 8/00, 4/04, 5/04 i 8/06)' (Croatian,
     Wayback Machine `https://web.archive.org/web/20230604194915id_/http://zavod-skolstvo.ba/wp-content/uploads/2022/02/Zakon-o-srednjoskolskom-odgoju-i-obrazovanju.pdf`,
     SHA-256 `ef7bdd62ecde69bb92be9cec269dbb506e3751db519e4805f9c45af0567ea539`): an OCR copy ('irnenuje', 'sarnostalna',
     'l.' for '1.', 'đ' read as 'd'; compared word for word with the 8/00 text, 96 of 126 common articles differ, most by
     misreadings);
  3. the Ministry's copy of the Croatian text of 8/00 as adopted (`…/01M48B0H3GE4AP7P8JP85W769D.pdf`, SHA-256
     `96c7a0bcfdb3ee3a5851649f3ca9d947e40b428c4067f87e5c762b2961eeb296`; number and date left blank, signed by the Assembly's
     president Omer Macić).
  Both consolidations have the same 138 articles (with 4a, 4b, 8a, 9a, 9b, 58a, 60a, 62a, 67a, 68a, 74a, 96a), but they
  disagree in substance in čl. 13 (the Zavod's copy adds two paragraphs on the international matura), 21 (a paragraph on
  teaching in the mother tongue only in the Zavod's copy), 76, 101 (the three-year period of the medical examination),
  112 ('manjem od deset' against 'najmanje od deset' years; 'u roku ovog zakona' against 'u roku od četiri (4) godine'),
  118, 122 and 124 (transitional provisions: the Ministry's copy keeps the 8/00 wording, the Zavod's copy another), and
  126 (entry into force 'danom objavljivanja' against 'osmog dana'). Without the amending acts 4/04, 5/04 and 8/06 neither
  can be taken as the law in force. The Assembly's lists give 4/04 item 384 (p. 8), 5/04 item 425 (p. 57) and the 'Zakon
  o dopunama Zakona o srednjoškolskom odgoju i obrazovanju' in 7/06 (item 321, p. 111), which 4/18 čl. 60 and the
  Ministry cite as 8/06.
- Both school laws lost a chapter to the Zakon o obrazovanju odraslih HNK (Službene novine HNK 4/18, gazette pages posted by
  the Ministry, `…/01K99KS8022QBE32SA63F7HWTW.pdf`), čl. 60: 'Danom stupanja na snagu ovoga Zakona prestaju važiti odredbe
  Poglavlja VI. Zakona o osnovnom odgoju i obrazovanju („Službene novine HNK“, broj: 5/00, 4/04, 5/04, 1/14 i 7/16) i
  odredbe Poglavlja III. Zakona o srednjoškolskom odgoju i obrazovanju („Službene novine HNK“, broj: 8/00, 4/04, 5/04 i
  8/06).' In the consolidations these are čl. 93–94 (primary) and čl. 29–33 (secondary).

Not used: a lawyer's site that posts consolidated texts of the canton's laws (advokat-prnjavorac.com) and paragraf.ba,
neither an official source; the first was read only for the list of gazette numbers it gives (it lists the primary law
as '5/2000, 4/2004, 5/2004, 1/2014, 7/2016 i 7/2022'), which the Assembly's lists confirm.

## HNK: health care laws (MH-204)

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
