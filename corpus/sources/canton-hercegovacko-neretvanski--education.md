# Sources: Hercegovačko-neretvanski kanton: education

Part of `corpus/sources/canton-hercegovacko-neretvanski.md`, which names the other parts; moved here word for word.

## HNK: education, health care, internal affairs, spatial planning and construction (MH-202, MH-204, MH-206, MH-208)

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

### HNK: laws not found, implementing acts (MH-3012)

Searched on 2026-12-29. Ingest issue: MH-3193 (higher education bylaws).

**Searched.** The Assembly's lists of acts 1998–2024 (`skupstina-hnz-k.ba`; the list of 2000 lacks 5/00; none exists for the years before
1998 and for 2025–2026), its posts and session reports to 23. 12. 2026, the Ministry's register of regulations (`monkshnk.gov.ba`,
43 entries) and web searches.

| Law | Result |
|---|---|
| Research | None in the lists |
| Textbooks | None in the lists. The work programme of 2016 (item 15) planned one |
| Student work (Zakon o studentskom radu), 1/25 | **Exists, text unavailable.** Adopted on 23. 12. 2024 (item 7 of the XIV session, shortened procedure); a post of 21. 9. 2026 speaks of its application. No text on the pages of the Assembly or the Ministry, on `unmo.ba` or in web searches; only a paid database has it |
| Preschool | Only the draft was accepted, on 13. 5. 2025; no report to 23. 12. 2026 says that a law was adopted. 5/00 is taken as in force |

**Readable**: `https://www.monkshnk.gov.ba/storage/propisi/<id>.pdf`, gazette pages with a text layer.

| Act | Gazette | id |
|---|---|---|
| Uredba o kriterijima, standardima i normativima u visokom obrazovanju | 7/12, item 308 | `01K8N04WGAX93Q49YRNEFK2VA9` |
| Rad komisije matičara | 1/13, item 61 | `01K94Q7GTHN1YVMVV5MZ6VE1PK` |
| Registar visokoškolskih ustanova | 1/13, item 62 | `01K94NF6SWTHK7YYK1G32J1JKE` |
| Akreditacija; supplement | 4/14, item 193; 8/24 | `01K94PAJE5584D3KXN2AQ9SR5Q`; `01K94PV819A469MA6E3TV5SF9K` |
| Troškovi akreditacije | 9/14, item 652 | `01K8N116PTJH5THY3N65MR4GZS` |
| Stipendije | 15/24, item 660 | `01K8MZB3DTY84648WCBC95QT6R` |
| Iskaznica prosvjetnog inspektora | 6/05, item 155 | `01K94S2N806N99JDKFHRZAKMKQ` |

**Known only by title** from the lists; no text found on the pages above, so unavailable: provisional pedagogical standards of primary and secondary
schools (2004, items 461, 462); pedagogical standards and norms of primary and secondary schools (2005, items 84, 85); education of
children of national minorities (2005, item 10); children with special needs (2005, item 11); professional supervision (6/05, item 156);
register of preschool institutions (4/04, item 408); professional exam in preschools (2/04, item 356); primary education of adults
(2/04, item 357). After 2006 the lists have no ministerial rulebook on schools. No rulebook on assessment, discipline or hiring was found.

### HNK: higher education bylaws (MH-3193)

Recipe: `scripts/corpus/hnk_higher_education_bylaws.py` (`--compare`: numbers against the Croatian edition; `--only WORD`: one act). Read on 2027-01-01.
Files `https://www.monkshnk.gov.ba/storage/propisi/<id>.pdf`; SHA-256 in the recipe and in each act's `meta.json`. All seven acts of the MH-3012 list are ingested.

| Act | Gazette, pages | Bosnian edition (the text) | Croatian edition (compared) |
|---|---|---|---|
| Uredba o kriterijima, standardima i normativima | 7/12 of 17. 7. 2012, item 308, pp. 80–83 | `01K8N04WGAX93Q49YRNEFK2VA9` | `01K8N06ESXD4DJ2T6Q07XAVM0Q` |
| Rad komisije matičara | 1/13 of 22. 2. 2013, item 61, pp. 54–56 | `01K94Q7GTHN1YVMVV5MZ6VE1PK` | `01K94Q8HTWZAHSD34P43W6QNMM` |
| Registar visokoškolskih ustanova | 1/13, item 62, pp. 56–75 (forms from p. 59) | `01K94NF6SWTHK7YYK1G32J1JKE` | `01K94NGD2ZG995JEESF2J05BFB` |
| Akreditacija | 4/14 of 28. 4. 2014, item 193, pp. 215–220 | `01K94PAJE5584D3KXN2AQ9SR5Q` | `01K94PBWF8SEGETSCBQWH0M16C` |
| Its supplement | 8/24 of 15. 5. 2024, p. 166 | `01K94PV819A469MA6E3TV5SF9K` | `01K94PX0Z7W18XWEQX3HP4K602` (not compared) |
| Troškovi akreditacije | 9/14 of 26. 11. 2014, item 652, p. 50 | `01K8N116PTJH5THY3N65MR4GZS` | `01K8N12NNWDT02E8B7NS0E95G2` |
| Stipendije | 15/24 of 30. 9. 2024, item 660, pp. 111–115 | `01K8MZB3DTY84648WCBC95QT6R` | `01K8MZ5BFXA4EB680BF3SRZZFT` |
| Iskaznica prosvjetnog inspektora | 6/05 of 22. 12. 2005, item 155, pp. 91–95 | `01K94S2N806N99JDKFHRZAKMKQ` (**a scan**; its OCR layer drops the diacritics) | `01K94S0TM63KV3WB76EMZ92VAX` (a scan) |

- **Text layer.** It loses the '10' at the foot of p. 113 of 15/24 (a cell of the table in čl. 17, taken for a page number) and runs the cells of tables together: the tables are written out from the page.
- **Later amendments.** None found but 8/24. Searched: the Ministry's register (43 entries, all five pages), the Assembly's lists 2002–2024 (words 'akreditac', 'matičar', 'stipendi', 'visokoškolsk', 'visokom obraz', 'iskaznic';
  after 2006 they hold no ministerial rulebook), web searches. The Ministry's call for scholarships 2026/27 cites 15/24 alone. The gazette has no free archive, so a later amendment the Ministry does not post would not be seen.
- **Ended acts named in them**: the scholarship rulebook 10/17 (repealed by 15/24 čl. 24); not searched for.
