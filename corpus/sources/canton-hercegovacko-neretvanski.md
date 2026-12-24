# Sources: Hercegovačko-neretvanski kanton

Records of the sources of particular acts of Hercegovačko-neretvanski kanton / Hercegovačko-neretvanska županija (`canton-hercegovacko-neretvanski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it.

## HNK: education, health care, internal affairs, spatial planning and construction (MH-202, MH-204, MH-206, MH-208)

One section for the canton's sweeps, as `corpus/SOURCES.md`, which held the index until MH-768, had room for one index row only (MH-206, MH-768); each issue's
record is a subsection.

### HNK: education laws (MH-202)

Roadmap phase 5, Hercegovačko-neretvanski kanton, education. Recipe: `scripts/corpus/hnk_education.py`. Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu | Službene novine HNK 4/12 of 13. 4. 2012 (item 91, pp. 1–24; Assembly, 19. 3. 2012, Broj: 02-01-XII-091/12) | **Ingested**, as published (the Bosnian edition), no amending act in the Assembly's lists 1998–2024; 628 norms |
| Zakon o osnovnom odgoju i obrazovanju | 5/00, 4/04, 5/04, 1/14, 7/16 and a 2022 Zakon o izmjenama (7/22) | Not ingested in MH-202; **ingested in MH-778** ('HNK: primary school law' below) |
| Zakon o srednjoškolskom odgoju i obrazovanju | 8/00, 4/04, 5/04, 8/06 (the Assembly's 2006 list prints the Zakon o dopunama in 7/06) | Not ingested in MH-202: two unofficial consolidations that disagree in substance, no amending act found; ingested in MH-779 from the Ministry's consolidation (section below) |
| Zakon o obrazovanju odraslih HNK (4/18), Zakon o predškolskom odgoju (5/00, a scan), Zakon o nostrifikaciji i ekvivalenciji inozemnih obrazovnih isprava (5/05), Zakon o prosvjetnoj inspekciji (4/04, 9/22) | on the Ministry's register | Outside "primary, secondary and higher education"; ingested by MH-780 (below) |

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

### HNK: primary school law (MH-778)

Recipe: `scripts/corpus/hnk_primary_school.py` (its notes: `hnk_primary_school_notes.py`); edit list
`scripts/corpus/amendments/canton-hercegovacko-neretvanski-zakon-o-osnovnom-odgoju-i-obrazovanju.json` (2 edits). Searched on 2026-12-22.

| What | Where | Used as |
|---|---|---|
| 'PROČIŠĆENI NESLUŽBENI TEKST' to 7/16, Zavod za školstvo Mostar | the Wayback Machine copy named under MH-202 above | the base |
| Minutes of the Assembly's XIX regular session, 2. 8. 2022 ('Izvod iz zapisnika', Broj: 02-02-218/22) | `https://skupstina-hnz-k.ba/wp-content/uploads/bsk-pdf-manager/2024/03/19.-Redovna-sjednica-hrvatska-verzija.pdf` (SHA-256 `f9361923…061b145c`); Bosnian version `…/19.-Redovna-sjednica-bosanska-verzija.pdf` (`1147cf1b…483077e3`) | **the text of 7/22**: under AD 6 the Government's amendment, which 'je postao sastavni dio Zakona', is written down in full (new čl. 97 st. 4; entry into force on the eighth day after publication) and the law adopted with it |
| Zakon o obrazovanju odraslih HNK, 4/18, čl. 60 | the Ministry's register, `…/storage/propisi/01K99KS8022QBE32SA63F7HWTW.pdf` | the repeal of chapter VI |
| A Bosnian consolidation without gazette numbers (Word-made, 5. 3. 2021, 25 pages) | `https://oscitluk.com/wp-content/uploads/Zakon-o-osnovnom-odgoju-i-obrazovanju.pdf` and `https://os-stolac.ba/download/42/zakoni/251894/zakon-o-osnovnom-odgoju-i-obrazovanju.pdf` (the same file, SHA-256 `da64eaa4…7f19acac`) | comparison only; it differs in substance in thirteen articles (the act's meta.json notes) |

**The Assembly's minutes** are a source for other amending laws of the canton: 'Izvod iz zapisnika' files of the sessions since the end of 2014,
under `/wp-content/uploads/bsk-pdf-manager/` of `skupstina-hnz-k.ba` (Croatian) and `skupstina-hnk.ba` (Bosnian), all with a text
layer. They write down the amendments moved from the floor, rarely a whole bill: those of the XIX session of 28. 7. 2016, which adopted
7/16, report only the debate and the vote (17 for, 3 against, 5 abstaining), with a conclusion on financing pupils' transport.

**No gazette page of any of the six issues was found.** Searched: the Ministry's register (five pages, no entry for the law), the
Assembly's sites (search, media library, the archived file lists of both domains), the Zavod's new site (`zavod-skolstvo.hnzk.ba`: its
page 'Dokumenti' lists no law), the Government's site, the Pedagoški zavod (`pzm.ba`, lists of regulations only), the sites of
eighteen primary schools the Zavod links and of three Bosnian-language ones, and web searches. The old Government site
(`arhiv.vlada-hnz-k.ba`) answers HTTP 500; the Wayback Machine's index was offline for the domains of the Ministry, the
Government, the Zavod and the Pedagoški zavod on that day (MH-202 had searched them). Schools' notices of 2024 and 2026 cite the law as '5/00, 4/04, 5/04, 1/14,
7/16 i 7/22' and an 'Uputstvo o izboru i imenovanju direktora osnovnih i srednjih škola' (2/05), not found. A press article of 7. 11. 2026
(istina.media) paraphrases 7/22 in the minutes' sense; it was a lead only. Not opened: Scribd copies.

### HNK: secondary school law (MH-779)

Recipe: `scripts/corpus/hnk_secondary_school.py` (`--compare` lists where the texts differ). Searched on 2026-12-22.

**The amending acts 4/04, 5/04 and 8/06 (7/06) were not found, nor a gazette page of 8/00.** Searched, besides what MH-202
lists:

- the Ministry's register 'Propisi' (all five pages, 43 files) and its old CMS in the Wayback Machine
  (`cms.monkshnk.gov.ba/Upload/Dokumenti/`, 2016–2025: other laws and bylaws of the sector, not this one). Its file
  of 4/04 (Zakon o prosvjetnoj inspekciji, item 385, which follows item 384 in the issue) is a typed copy, not gazette pages,
  and the Ministry of Construction's scan of 4/04 starts at page 19 (item 386);
- the Wayback Machine's lists of files for `zavod-skolstvo.ba`, `pzm.ba`, `vlada-hnz-k.ba`, `skupstina-hnk.ba` and
  `medicinskamostar.com`, and for the names tried for the schools of Konjic and Jablanica and the Gimnazija Mostar (nothing
  archived but one page). The archive's index answered some queries with a 504 page; those for the first three sites and the
  medical school were repeated until they gave a list;
- the WordPress media search of the Assembly, Government, Ministry, Zavod and Pedagoški zavod sites (no hit);
- the High Representative's decisions (ohr.int): the directive of 4. 6. 2004 (5/04 item 416) cut party funding if the canton did
  not align its school laws with the state framework law by 18. 6. 2004, but no decision enacting an amendment for this
  canton was found (those found enact laws for the Central Bosnia and West Herzegovina cantons), and the Assembly lists 4/04
  and 5/04 as its own laws;
- web searches in Bosnian and Croatian. They found one more copy, on the site of the Srednja medicinska škola Mostar
  (`https://medicinskamostar.com/download/dokumenti/zakon%20o%20srednjoskolskom%20obrazovanju%20hnk.pdf`, SHA-256
  `fd73be7910cc9f4cad349fb6f120199065f45b8c646007fee14001ffb9a86be2`, archived in 2016): the text layer of the Ministry's file,
  character for character, so not an independent witness. A Scribd upload quotes the Zavod's heading (not opened).

**What was ingested.** The Ministry's 'Prečišćen tekst' (file 1 of the list in MH-202 above), with the Word counter of čl.
34–67a taken out and the lists' labels, the title 'VI. UČENICI' and the section numbers written from the 8/00 text and the
Zavod's copy. The 8/00 text as adopted (file 3) is the third witness: where one consolidation is garbled and the other agrees
with 8/00, it is a slip of the copy (listed in the act's `meta.json` notes); where the two differ in substance, neither was
preferred and the provision has no norm on that point (`norms_partial`). In čl. 101, 111, 112 and 126 the Zavod's copy agrees
with 8/00 against the Ministry's; in čl. 118, 122 and 124 the Ministry's agrees with 8/00 and the Zavod's copy has other
provisions, which read like the final provisions of an amending act; čl. 13 and 21 have paragraphs in one copy only.

**Adult education.** Chapter III (čl. 29–33) was repealed by the Zakon o obrazovanju odraslih HNK (Službene novine HNK 4/18,
`…/storage/propisi/01K99KS8022QBE32SA63F7HWTW.pdf`, gazette pages, SHA-256
`90b21541a3e9e8b782b64c0dd3c73b685d589fa273e43a8e9e2f7e4f372ea06f`), čl. 60; the recipe checks the repealing words in that file.

### HNK: adult education, preschool, recognition and education inspection laws (MH-780)

Roadmap phase 5, the canton's education laws outside MH-202. Recipe: `scripts/corpus/hnk_education_other.py`; edit list
`scripts/corpus/amendments/canton-hercegovacko-neretvanski-zakon-o-prosvjetnoj-inspekciji.json`; transcription
`scripts/corpus/transcribed/canton-hercegovacko-neretvanski-zakon-o-predskolskom-odgoju-5-00.txt`. Read on 2026-12-22 from the Ministry's
register 'Propisi' (above; files `https://www.monkshnk.gov.ba/storage/propisi/<id>.pdf`, SHA-256 in the recipe).

| Act | Gazette | File and status |
|---|---|---|
| Zakon o obrazovanju odraslih HNK | Službene novine HNK 4/18 of 3. 5. 2018 (item 145, pp. 1–14) | `01K99KS8022QBE32SA63F7HWTW` (Bosnian), `01K99KR9EG7XSYNVF79MRNC2VW` (Croatian): gazette pages, two columns, text layer. **Ingested** (Bosnian), 358 norms |
| Zakon o predškolskom odgoju | Narodne novine HNŽ 5/00 of 7. 8. 2000 (item 57, pp. 1–11; Ukaz 25. 7. 2000) | `01M48BDRSCP6MTDF7M4AZR6WHG`: scan, one JPEG 2000 image a page (about 2120 × 3000), no text layer, clear print. **Ingested** from a hand transcription, 265 norms |
| Zakon o prosvjetnoj inspekciji | Službene novine HNK 4/04 of 8. 6. 2004 (item 385, from p. 14), Zakon o izmjenama 9/22 of 6. 10. 2022 (item 525, p. 7) | `01K94RXXCHW703PN7SN72NHGZ0`: a typed copy, Bosnian, not the gazette pages; 9/22 `01K94SBVH7J1WTV81Z6CEQJSCX` (Bosnian), `01K94SAFNMCER7M3M861HDGH2Q` (Croatian): the gazette page. **Ingested**, 128 norms |
| Zakon o nostrifikaciji i ekvivalenciji inozemnih obrazovnih isprava | Narodne novine HNŽ 5/05 (item 106, p. 1; Assembly, 21. 6. 2005) | `01M48BK7QDA93REW5GYZMCM3PS`: a typed copy, Croatian text, not the gazette pages. **Ingested**, 44 norms; the issue's date was not found |

- The runner has no JPEG 2000 decoder; the scan was rendered with the npm package `mupdf` (WebAssembly) in a temporary folder.
- Amendment check: the Assembly's yearly lists 1998–2024 (searched for 'predško', 'odrasl', 'nostrif', 'ekvival', 'inspekcij') show
  only 9/22. They list bylaws: Pravilnik o polaganju stručnog ispita … u predškolskim ustanovama (2/04 item 356), Pravilnik o osnovnom
  obrazovanju odraslih osoba (2/04 item 357), Pravilnik o sadržaju i načinu vođenja Registra predškolskih ustanova (4/04 item 408),
  Pravilnik o obavljanju stručnog nadzora u predškolskoj ustanovi, osnovnoj i srednjoj školi (6/05 item 156); not ingested. The 2000
  list lacks issue 5/00. A draft Zakon o prosvjetnoj inspekciji was before the Assembly in 2017 (item 197); no such law followed.
- New preschool law: the Assembly accepted the Nacrt zakona o predškolskom odgoju i obrazovanju on 13. 5. 2025 (post of that day,
  public debate of 60 days); none of its 67 posts of 2025–2026 reports the law's adoption, so 5/00 is taken as in force. Check again
  in each maintenance round.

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
