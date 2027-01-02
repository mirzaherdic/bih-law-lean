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
| Inspection, general | Zakon o inspekcijama Unsko-sanskog kantona | 3/21 (530) | in force; čl. 175 repeals Zakon o kantonalnim inspekcijama 12/11, 3/13 |
| Textbooks | no law | – | none in any contents list. Pedagoški standardi i normativi za osnovno obrazovanje (20/24) name a 'Zakon o udžb…' without a gazette; the school laws themselves leave textbooks to the Ministry's decision |
| Recognition | Zakon o priznavanju inostranih obrazovnih kvalifikacija 4/21 | in the corpus | replaced 23/11 |
| Recognition, one school | Zakon o verifikaciji školskih svjedodžbi/diploma … Katolički školski centar 'Ivan Pavao II' Bihać | 12/17 (391) | certificates of 2013/14 to 2016/17 only; spent, not to be ingested |

Main bylaws, all with a text layer in the archive (id), most also as PDFs on the Ministry's site:

- **Staff** (all in the corpus since MH-3209, except the replaced ones): admission in primary and secondary schools 29/21 (556), replacing in subject the criteria of 7/17 (386) and 2/20 (495); admission in preschools 22/20 (517); surplus staff 13/19 (472), 16/20 (510), 15/24 (653); assessment and promotion, preschool and primary 18/25 (697), secondary 6/26 (716; older 20/18 (443), 9/20 (503)); professional exam 30/12 (112).
- **Pupils**: assessment and promotion of pupils 7/05 (247, broken font), modular programmes 18/06 (239, broken font); matura, two rulebooks 16/20 (510); records of unacceptable behaviour 13/21 (540); support and treatment 20/21 (547); pupil of the generation 19/25 (698); practical teaching 18/21 (545); holiday practice 21/21 (548); excursions 21/13 (77), 7/17, 13/18 (436), 7/19 (466), 13/22 (577), 10/24 (648), 6/25 (685); fast advancement, school names, opening a school without enough pupils 7/05.
- **Children with difficulties**: Pravilnik o praćenju i upućivanju djece s teškoćama ili invaliditetom, on the Ministry's site without a gazette number.
- **Textbooks**: approval of workbooks and the standards for their review, both 15/09 (174). **Financing**: criteria for secondary schools 31/21 (558).
- **Higher education**: standards 21/22 (585), 33/22 (604), 12/23 (620), 21/24 (659), also 4/22 (566, amends the older standards); accreditation 7/25 (686; older 6/20); founding and register of institutions 19/26 (729); titles 7/19 (466), 16/21 (543), 29/26 (739).
- **Adult education**: nine rulebooks 25/22 (589, items 1084 to 1092).
- No rulebook on discipline of workers, enrolment or school boards was found in the contents lists (they catch a title only where the line names a school or pupils).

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
