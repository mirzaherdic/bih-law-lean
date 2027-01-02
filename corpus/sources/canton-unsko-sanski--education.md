# Sources: Unsko-sanski kanton: education laws and bylaws to ingest

Part of `corpus/sources/canton-unsko-sanski.md`, which names the other parts and holds the records of the education laws already ingested.

## Education laws and bylaws not yet in the corpus (MH-3011)

Searched on 2026-12-29. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses; the acts below are **not in the corpus** and may not be cited until ingested.

**Basis.** All 698 PDFs of the gazette archive (`https://www.sluzbeniglasnikusk.com/do.php?form=download&id=N`, ids 1 to 739, up to 29/26):
the first and the last three pages of each, where the contents are printed, searched for law titles ('obrazov', 'škol', 'udžben', 'nauč', 'znanst', 'učenič', 'student', 'nostrif', 'inspek', 'prosvjet', 'naobraz', 'standard').
634 have a text layer. 64 have none (all of 1995 to 2000, 1/01, 16/05 and parts of one 1997 issue); for most of them the OCR of their first and last pages made by an earlier session was searched, not for ids 418 to 427: the issues 1/00 to 9/00 with 3a/00, drawn in outlines. MH-3209 drew and read their contents pages: no education law; pedagogical standards for schools in 7/00 (425, items 503 to 505).
Older issues (to about 2006) have a broken font ('uèenik'). The Ministry's register (`https://monksusk.ba`, 'propisi', 49 acts) was read whole.

| Subject | Act | Gazette (archive id) | State |
|---|---|---|---|
| Student standard | Zakon o studentskom standardu | 8/18 (431), 19/25 (698, item 927) | in the corpus (MH-3209); missing from the Ministry's register |
| Pupil standard | no law found; Pravilnik o radu doma učenika … | 3/18 (417) | bylaw, in the corpus (MH-3209) |
| Inspection | Zakon o odgojno-obrazovnoj i nastavno-naučnoj inspekciji | 11/98 (355), item 393 | vector outlines, readable on the page; not ingested, effect open: see MH-3209 below |
| Inspection, general | Zakon o inspekcijama Unsko-sanskog kantona | 3/21 (530) | in force; čl. 175 repeals Zakon o kantonalnim inspekcijama 12/11, 3/13; ingested (MH-3211) |
| Textbooks | no law | – | none in any contents list. Pedagoški standardi i normativi za osnovno obrazovanje (20/24) name a 'Zakon o udžb…' without a gazette; the school laws themselves leave textbooks to the Ministry's decision |
| Recognition | Zakon o priznavanju inostranih obrazovnih kvalifikacija 4/21 | in the corpus | replaced 23/11 |
| Recognition, one school | Zakon o verifikaciji školskih svjedodžbi/diploma … Katolički školski centar 'Ivan Pavao II' Bihać | 12/17 (391) | certificates of 2013/14 to 2016/17 only; spent, not to be ingested |

Main bylaws, all with a text layer in the archive (id), most also as PDFs on the Ministry's site:

- **Staff** (all in the corpus since MH-3209, except the replaced ones): admission in primary and secondary schools 29/21 (556), replacing in subject the criteria of 7/17 (386) and 2/20 (495); admission in preschools 22/20 (517); surplus staff 13/19 (472), 16/20 (510), 15/24 (653); assessment and promotion, preschool and primary 18/25 (697), secondary 6/26 (716; older 20/18 (443), 9/20 (503)); professional exam 30/12 (112).
- **Pupils** (ingested by MH-3210, below, where not marked): assessment and promotion of pupils 7/05 (247, broken font), modular programmes 6/09 (165; replaced 18/06); matura, two rulebooks 16/20 (510); records of unacceptable behaviour 13/21 (540); support and treatment 20/21 (547); pupil of the generation 19/25 (698; not ingested); practical teaching 18/21 (545); holiday practice 21/21 (548); not ingested: excursions 21/13 (77), 7/17, 13/18 (436), 7/19 (466), 13/22 (577), 10/24 (648), 6/25 (685); fast advancement, school names, opening a school without enough pupils 7/05.
- **Children with difficulties**: Pravilnik o praćenju i upućivanju djece s teškoćama ili invaliditetom, 13/25 (692, item 706); on the Ministry's site without a gazette number. Ingested by MH-3210.
- **Textbooks**: approval of workbooks and the standards for their review, both 15/09 (174). **Financing**: criteria for primary and for secondary schools 31/21 (558). Ingested by MH-3210.
- **Higher education**: standards 21/22 (585), 33/22 (604), 12/23 (620), 21/24 (659), also 4/22 (566, amends the older standards); accreditation 7/25 (686; older 6/20); founding and register of institutions 19/26 (729); titles 7/19 (466), 16/21 (543), 29/26 (739). Ingested by MH-3210.
- **Adult education**: nine rulebooks 25/22 (589, items 1084 to 1092). Ingested by MH-3210.
- No rulebook on discipline of workers, enrolment or school boards was found in the contents lists (they catch a title only where the line names a school or pupils).

## Rulebooks on pupils, financing, higher and adult education (MH-3210)

Ingested on 2027-01-02 with `scripts/corpus/usk_education_bylaws.py` from the gazette's own PDFs (address, archive id, file name and SHA-256 of each issue in `usk_education_bylaws_acts.py`): 26 acts, listed in `corpus/index/canton-unsko-sanski.md`.

**Amendment check.** The first page and the last four pages (title page and contents) of every archive file, ids 1 to 742, were downloaded and searched for titles on these subjects, in both spellings of the issues with broken fonts.

- No file: ids 1 to 8, 79, 145, 146, 159, 306 to 310, 340, 378, 379, 394 to 396, 402, 406, 409, 411, 412, 415, 474, 500, 514, 567, 568, 591 to 597, 740 to 742.
- No text layer in those pages: ids 256, 311, 322 to 331, 333 to 339, 341, 342, 344 to 374 (1995 to 2001), 418 to 427 (4/18), 669 to 672 (1995 again).
- The body of an issue was read only where an act of this list stands in it. An amendment hidden in the closing articles of another act would not be seen.

**Found in the check, beyond the survey**

- Modular assessment: 6/09 (165, item 159) replaced 18/06 (its čl. 23). 6/09 was ingested, 18/06 was not.
- Children with difficulties: the text on the Ministry's site is 13/25, item 706.
- Accreditation: 6/20 (499) and the older rulebooks are ended by 7/25 čl. 42. Costs of accreditation: decision of the Government 16/25 (695, item 782); not ingested.
- Registers: Pravilnik o vođenju registra visokoškolskih ustanova i registra nastavnika i saradnika 30/12 (112, item 993); its subject is partly in 19/26, whose closing articles do not name it. Not ingested.
- Public documents of higher education: Pravilnik o sadržaju javnih isprava koje izdaju visokoškolske ustanove 15/10 (153, item 409), amended by 9/12 (123, item 246). Not ingested; state unchecked.
- Pravilnik o odgoju i obrazovanju, praćenju i ocjenjivanju djece sa teškoćama u razvoju 15/15 (35), 19/17 (as 31/21 cites it): named by the Zakon o osnovnom odgoju i obrazovanju čl. 23 st. (4) and (6), čl. 94 and čl. 118, and by the criteria of 31/21. Not ingested; filed as MH-3592.
- Adult education: the rulebooks of 2013 (73) are older than the law of 15/21. The tenth rulebook its čl. 70 orders was not found.
- 16/21, item 486, and 29/26 čl. 2 change the list of titles of 7/19. That list is ten page images (7/19, pages 23 to 32) and is not in the corpus.

**Validity.** The secondary school law of 29/25 and the primary school law of 19/23 end the laws under which the rulebooks of 2005 to 2021 were issued. Both order new ones (29/25 čl. 194: twelve months; 19/23 čl. 165: six months) and keep the older rules only for procedures already begun. None of the successors was found. The notes of each act say so; a search that uses them must weigh it. The higher education law of 26/24 (čl. 144 st. (2)) keeps the older bylaws until new ones are issued.

**Not available.** The forms that are part of several rulebooks are left out (see each `meta.json`).

**Lint.** Twelve entries, each read against the text. Two (LINT-00653, LINT-00654) come from the change of law: the matura rulebooks of 2020 cite čl. 44 st. (6) of the secondary education law of 17/12, and čl. 44 of the law in force, 29/25, has four paragraphs.

**Next.** Norms: MH-3582, MH-3584, MH-3586, MH-3588, MH-3590, MH-3591.

## Student standard, pupils' homes and school staff (MH-3209)

Ingested on 2027-01-01 from the gazette's own files by `scripts/corpus/usk_school_staff.py`; notes in each `meta.json`.

| Act | Gazette (archive id, item) | Folder in `corpus/canton-unsko-sanski/` |
|---|---|---|
| Zakon o studentskom standardu | 8/18 (431, 210), 19/25 (698, 927) | `zakon-o-studentskom-standardu` |
| Pravilnik o radu doma učenika … | 3/18 (417, 82) | `pravilnik-o-radu-doma-ucenika` |
| Pravilnik za prijem u radni odnos, primary and secondary schools | 29/21 (556, 1106) | `pravilnik-za-prijem-u-radni-odnos-u-osnovnim-i-srednjim-skolama` |
| Pravilnik za prijem u radni odnos, preschools | 22/20 (517, 837) | `pravilnik-za-prijem-u-radni-odnos-u-predskolskim-ustanovama` |
| Pravilnik o definiranju kriterija … (surplus staff) | 13/19 (472, 435), 16/20 (510, 568), 15/24 (653, 676) | `pravilnik-o-kriterijima-za-prestanak-potrebe-za-radom-uposlenika` |
| Pravilnik o ocjenjivanju, napredovanju …, preschools and primary schools | 18/25 (697, 910) | `pravilnik-o-ocjenjivanju-i-napredovanju-u-predskolskim-ustanovama-i-osnovnim-skolama` |
| Pravilnik o ocjenjivanju, napredovanju …, secondary schools | 6/26 (716, 272) | `pravilnik-o-ocjenjivanju-i-napredovanju-u-srednjim-skolama` |
| Pravilnik o polaganju stručnog ispita … | 30/12 (112, 992) | `pravilnik-o-polaganju-strucnog-ispita-nastavnika-i-strucnih-saradnika` |

**Later amendments.** The full text of every issue from 1/17 to 29/26 (ids 384 to 739) was searched for the titles (pages printed as images, mostly plans, tables and forms, have no text and were not read); for 30/12 also the contents
of 31/12 to 24/17 (MH-3011). Nothing beyond the amendments above was found.

**Repealed by these acts, not to be ingested:** the homes rulebook 21/13; the criteria for admission 7/17, 19/17, 2/20; the surplus rulebook
9/14, 12/14; the secondary promotion rulebook 20/18, 9/20; the exam rulebook 7/05.

**Bylaws of the repealed secondary school law.** 3/18, 29/21, 13/19 and 30/12 were adopted under the Zakon o srednjem obrazovanju 17/12. The law
29/25 (čl. 197) repealed it from 1. 1. 2026, keeps expressly only the pedagogical standards, and orders new rulebooks on the same subjects within
twelve months (čl. 194 st. 1 ii, jj, mm, rr). None was found to 29/26. Likewise 22/20 (preschools) and the law 5/26 čl. 91 st. 2 k. Look for
the new rulebooks before a finding relies on the old ones.

**Zakon o odgojno-obrazovnoj i nastavno-naučnoj inspekciji (11/98, 6. 10. 1998, item 393, pages 293 to 296, 24 articles): recorded, not ingested.**
The survey's item number (404 or 405) was wrong, and the issue is not a scan: its letters are vector outlines without a text layer.
Drawn with `scripts/corpus/render_outlines.py --scale 2`, the pages read without doubt. A text would need the glyph reader
`outline_text.py` or a transcription.
*Effect:* no act that repeals or amends it was found (for 2000 in the contents pages of ids 418 to 427). The Zakon o inspekcijama Unsko-sanskog kantona 3/21 (530) regulates the cantonal education
inspection itself, orders cantonal rules contrary to it to be aligned within a year (čl. 171), and repeals only 12/11 and 3/13 (čl. 175). So the act
of 1998 is formally not repealed, and the later general law covers its subject. Whether anything of it still applies is open.
