# Sources: Tuzlanski kanton: education and research

Part of `corpus/sources/canton-tuzlanski.md`, which names the other parts; moved here word for word.

## Tuzlanski kanton: education laws (MH-166)

Roadmap phase 5, Tuzlanski kanton, education. Recipe: `scripts/corpus/tk_education.py`; edit lists
`scripts/corpus/amendments/canton-tuzlanski-<slug>.json`. Searched on 2026-12-19.

| Act | Gazette | Status |
|---|---|---|
| Zakon o osnovnom odgoju i obrazovanju | Službene novine TK 10/20 – prečišćeni tekst (item 660, Serbian edition), 8/21, 11/21, 22/21, 5/22, 6/22 – presuda US FBiH U-31/21, 10/22, 11/22, 9/23 – presuda US FBiH U-25/22, 12/23, 5/25 | **Ingested**, the eight amending laws applied; čl. 104a and 114a (10/22 čl. 7, 11) emptied after U-25/22 |
| Zakon o srednjem obrazovanju i odgoju | 10/20 – prečišćeni tekst (item 661, Serbian edition), 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25 | **Ingested**, the eleven amending laws applied; U-30/21 (6/22) concerns 8/21 čl. 16, a transitional article not part of the text |
| Zakon o visokom obrazovanju | 21/21 – prečišćeni tekst (item 1103, Bosnian edition), 22/21 – autentično tumačenje (item 1140), 5/22, 11/22, 16/22, 5/25, 14/25 | **Ingested**, the five amending laws applied |
| Zakon o predškolskom odgoju i obrazovanju, Zakon o obrazovanju odraslih, Zakon o naučnoistraživačkom radu | see MH-697 below | **Ingested in MH-697** |
| Zakon o Univerzitetu u Tuzli | 9/08, 8/10, 7/11, 13/24 | **Ingested in MH-701** (below) |

Files (all `https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/<file>`, whole issues with a text layer and ToUnicode
maps): 2020/SluzbenenoviniTKr10juni2020.pdf (10/20), 2020/SluzbenenovinetKBR11020.pdf (11/20), 2021/Sluzbene novine TK BR.
8-2021.pdf, 2021/Sluzbene novine TK BR. 11-2021.pdf, 2021/SluzbenenovineTKBR21-2021.pdf, 2021/SluzbenenovineTKbroj22-2021.pdf,
2022/SluzbennovineTKBR5-2022.pdf, 2022/Sluzbene novine TK BR. 6-2022.pdf, 2022/Službene novineTK BR. 10-2022.pdf,
2022/Sluzbenenovine11-22јuni2022WEB.pdf (a Cyrillic 'ј' in the file name), 2022/SluzenenovineTKbr162022.pdf,
2023/SluzbenenovineTKBR9-2023.pdf, 2023/SlužbenenovineTKBR12-20223.pdf, 2025/Sluzbene_novine_TK_BR_{5,14,18}-2025.pdf. The
file names follow no pattern before 2024; take them from the page's links. The issues are large (18/25: 8 MB, 700 000
lines of text layer with tables), so the recipe caches the amending texts it reads in `raw/amending_texts.json`.

How the current versions were found: the Assembly's chronological registers ('Hronološki registar', one PDF a year,
linked on the same page; 2014 has none on the page, 2021 is 'Hronoloskiegistar2021.pdf') for 2020–2025, searched for
the three laws, and the text of every 2026 issue on the site (1/26–14/26; 15/26 and later return 404 on 2026-12-19). The
2026 bylaws cite the laws with the same gazette numbers (meta.json notes). The registers list each act in the language
of its issue ('Zakon o dopunama Zakona o visokoj naobrazbi' for 5/22), so a search must use the Croatian and Serbian
titles too ('naobrazb', 'образовањ').

Quirks: each issue is printed in one language ('Izdanje na bosanskom / hrvatskom / srpskom jeziku'): 10/20, 11/20,
8/21, 11/21, 10/22, 11/22, 9/23 and 12/23 in Serbian (Cyrillic), 21/21, 22/21, 16/22, 14/25, 18/25 in Bosnian, 5/22, 6/22
and 5/25 in Croatian. Judgments of the Constitutional Court of FBiH are printed in all three languages in one issue.
The Cyrillic text layer holds a few Latin look-alike letters ('поштoвања'), kept as published. Every line ending in a
hyphen in 10/20 and 21/21 ends in the first part of a compound ('одгојно-' / 'образовни'), so hyphens at line ends are
kept (`pdf_text.py` on its own drops them: 'едукацијскорехабилитацијским'). Two items in a masthead read in an old YU
font ('IZDAWE NA SRPSKOM', 11/21), not in the acts. The Ministry of Education and Science (montk.gov.ba, 'Obrazovanje i
nauka → … → propisi') posts each law as a PDF of the gazette pages of the consolidated text and its amending laws
(several editions in one file, e.g. `wp-content/uploads/2025/03/Zakon-o-osnovnom-odgoju-i-obrazovanju-25.pdf`), not as a
text of its own; it also lists the canton's education bylaws (pedagogical standards, rulebooks), not ingested.

## Tuzlanski kanton: preschool, adult education and research laws (MH-697)

Follow-up of MH-166. Recipe: `scripts/corpus/tk_education.py` (ACTS entries of the three laws); edit lists
`scripts/corpus/amendments/canton-tuzlanski-<slug>.json`. Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o predškolskom odgoju i obrazovanju | Službene novine TK 10/20 – prečišćeni tekst (item 659, Serbian edition), 5/22 (item 293, Croatian), 5/25 (item 326, Croatian), 18/25 (item 1047, Bosnian) | **Ingested**, the three amending laws applied (60 edits); 451 norms |
| Zakon o obrazovanju odraslih | 9/15 (item 484, Serbian edition), 5/22 (item 292, Croatian) | **Ingested**, the amending law applied (51 edits; čl. 38 deleted without renumbering); 309 norms |
| Zakon o naučnoistraživačkom radu | 14/17 (item 549, Bosnian), 8/21 (item 434, Serbian), 16/22 (item 855, Bosnian), 9/23 (item 593, Serbian), 3/24 (item 238, Croatian), 2/25 (item 167, Croatian), 18/25 (item 1049, Bosnian) | **Ingested**, the six amending laws applied (38 edits; čl. 21, 23, 24 deleted by 8/21 without renumbering); 410 norms |
| Zakon o Univerzitetu u Tuzli | 9/08, 8/10, 7/11 (the Ministry's list and 13/24 čl. 1), 13/24 (item 812, Bosnian) | **Ingested in MH-701** (section below); MH-697 filed it as a follow-up (the Ministry's copy, montk.gov.ba `wp-content/uploads/2020/01/zakon-o-univerzitetu.pdf`, is a scan with no text layer; the gazette issues are on the Assembly's site, `2008/kanton9-08.pdf`, `2010/Sluzbene 8 - 2110_cirilica.pdf`, `2011/Sluzbene_TK_broj_7.pdf`, `2024/SluzbenenovineTKBR.13-2024.pdf`; only 13/24 was read) |

New files (all `https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/<file>`): 2015/SluzbeneNovineTK BR 9 2015.pdf (9/15,
57 MB), 2017/Sluzbene novine TK br. 14 - 2017.pdf (14/17), 2024/SluzbenenovineTKBR.3-2024.pdf (3/24; the law is near the
end of a 1.8-million-character budget issue), 2025/Sluzbene_novine_TK_BR_2-2025.pdf (2/25); the others as listed under
MH-166. The Ministry (montk.gov.ba, 'Obrazovanje i nauka') lists the laws on its pages 'Predškolski propisi'
(`wp-content/uploads/2026/01/zakon-o-predskolskom-odgoju-i-obrazovanju.pdf`, link text '10/20, 5/22, 5/25 i 18/25'),
'Obrazovanje odraslih – propisi' (`wp-content/uploads/2022/04/zakon-o-obrazovanju-odraslih-sa-izmjenama.pdf`, the
gazette pages of 9/15 and 5/22, with the same font problem) and 'Nauka – propisi' (`wp-content/uploads/2026/01/zakon-NIR.pdf`,
the gazette pages of the amending laws; its link text names '1/25' where the register and the 2026 bylaws give 2/25).
vladatk.gov.ba/zakoni-tk lists only older amending laws (preschool 8/11, University 8/10 and 7/11).

How the current versions were found: the chronological registers on the Assembly's page (1994–2025; none for 2014,
whose issues cannot hold an amendment of 9/15 or later) searched for 'predškol', 'odrasl', 'naobrazb', 'Univerzitet',
'istraživačk', 'znanstven' and their Cyrillic forms; the text of the issues 1/26–14/26 searched for the laws' titles
(15/26–18/26 return 404 on 2026-12-20). Bylaws of 2026 cite the preschool law as '10/20, 5/22, 5/25 i 18/25' (3/26) and
the research law as '14/17, 8/21, 16/22, 9/23, 3/24, 2/25 i 18/25' (3/26, 6/26, 14/26; 6/26 also prints '14/18' for 14/17
and 4/26 lists the law without 18/25). No bylaw of 2026 cites the adult education law by its gazette numbers; the
Government's work programmes (5/25, 2/26) plan an amending law to it, not adopted in the issues read.

Quirks:
- 9/15 draws its text in Type0 fonts (Identity-H) without a ToUnicode map (subsets of TimesNewRomanPSMT,
  TimesNewRomanPS-BoldMT, Arial-BoldMT with no cmap or post table). Read as printed, the text layer shifts every Cyrillic
  letter ('ɁȺɄɈɇ') and drops the digits, parentheses and full stops (glyph ids below 32). The recipe reads glyph ids:
  + 29 for ASCII (the widths confirm '(' ')' at 11–12 and the digits at 19–28), + 0x1D6 for А–я, and `GLYPHS` for
  the ten letters Ј Љ Њ Ћ ђ ј љ њ ћ џ, the quotation marks, an en dash and a minus sign (width 564), each read from its
  words and width. Its text is filled in a Separation colour at tint 1, which pdf_text's white test would drop
  (`skip_white` off). One line of čl. 6 is justified by letter spacing ('respaced').
- 9/15 and 14/17 do divide words at a line end ('обра-' / 'зовања', 'orga-' / 'nizacija'), unlike 10/20 and 21/21: the
  divisions are listed per act (`syllable_breaks`) and every other line-end hyphen is kept as a compound's.
- 10/20 prints the Legislative Commission's signature in the column beside the preschool law's čl. 5 (`drop`); 14/17
  splits a sentence of čl. 39 st. (2) at "d) i e)", which the layout reads as an item (`rejoin`); 8/21 reads the masthead
  of the next page inside its new čl. 22 and divides 'научноистра-живачког' (`amending_fixes`, applied to the copy
  checked, not to the cache).
- The issues 3/24 and 2/25 are Croatian editions: the research law there is 'Zakon o znanstvenoistraživačkom radu', and
  the text it inserts keeps 'znanstveno-' words inside the Bosnian law.

## Tuzlanski kanton: Zakon o Univerzitetu u Tuzli (MH-701)

Follow-up of MH-697. Recipe: `scripts/corpus/tk_education.py` (ACTS entry `zakon-o-univerzitetu-u-tuzli`, YU font decoding
`YU_ISSUES`); edit list `scripts/corpus/amendments/canton-tuzlanski-zakon-o-univerzitetu-u-tuzli.json` (42 edits). Searched on
2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o Univerzitetu u Tuzli | Službene novine TK 9/08 (item 271, Bosnian), 8/10 (item 148, Serbian, Cyrillic), 7/11 (item 180, Serbian, Cyrillic), 13/24 (item 812, Bosnian) | **Ingested**, the three amending laws applied; 49 articles (čl. 35a, 35b inserted by 8/10); 247 norms |

Files (all `https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/<file>`): 2008/kanton9-08.pdf (9/08), 2010/Sluzbene 8 -
2110_cirilica.pdf (8/10), 2011/Sluzbene_TK_broj_7.pdf (7/11), 2024/SluzbenenovineTKBR.13-2024.pdf (13/24). The Ministry's copy
(montk.gov.ba `wp-content/uploads/2020/01/zakon-o-univerzitetu.pdf`) is a scan with no text layer and was not used.

How the current version was found: the chronological registers on the Assembly's page for 2008–2025 (the page now also
links one for 2014, `2014/hronoloski-2014.pdf`) searched for 'Univerzitetu', 'Универзитету' and 'Sveučilištu' (the
Croatian name): they list items 271 (9/08), 148 (8/10), 180 (7/11) and 812 (13/24) and no other act on the law (no
authentic interpretation, no judgment); the text of the issues 1/26–14/26 searched for the title and '9/08' (15/26–18/26
return 404 on 2026-12-20). 13/24 cites the law as '9/08, 8/10 i 7/11'. The Zakon o visokom obrazovanju (21/21 – prečišćeni
tekst) does not repeal it: its čl. 173 st. (2) says that from the entry into force of the law 7/16 the University law's
provisions contrary to it cease to apply, and čl. 16 st. (2) refers the University's matters to a special law.

Quirks:
- 9/08, 8/10 and 7/11 draw their text in old YU fonts (`scripts/corpus/yu_fonts.py`). 9/08 (Bosnian) uses Latin YU faces
  'SSTimesNewRomanPS' (regular, bold, italic), whose ToUnicode maps give ASCII for č ć đ š ž Č Š Ž ('~' '}' '|' '{' '`'
  '^' '[' '@'; ž also as '‘', U+2018, 109 times in the law, never a quotation mark there). Its 'q', 'w', 'x' are the Latin
  letters, not lj, nj, dž as `yu_font.decode` assumes: their widths (500, 722, 500) are Times' q, w, x, and the law's list
  of activities runs 'p), q), r), …, v), w), x), y), z), aa)' ('izrada softwera', 'hardwer'); so the recipe maps only the
  single letters (`tk_education.LATIN_YU`). 8/10 and 7/11 (Serbian editions) use Cyrillic YU faces 'YUCTimes',
  'YUCTimesBold', 'YUCSwissBold', 'YUCFrizQuadrata' (И 722–834 wide where I is 278–333; љ, њ 778 on 'q', 'w'), read with
  `yu_font.decode_cyrillic`; their 'SSTimes-Roman' text (page numbers, the Latin item labels 'x)', 'y)' of 8/10 čl. 1, the
  numbers '17)', '18', '24'–'27' of 7/11 čl. 1) is kept as drawn.
- 9/08 divides words at a line end ('tehno-' / 'loškim', 'Unive-' / 'rziteta'): the ten divisions are listed in ACTS
  `syllable_breaks`; 'Tuzli-Universitas' (the seal's text, čl. 6) and the 'naučno-nastavno' compounds keep their hyphens.
  It prints 'bb)poslovi' and 'dd)djelatnost' (čl. 8 st. (1)) with no space, which the layout step joined to the item before
  (`item_breaks`).
- The masthead of 9/08 says 'IZDANJE NA BOSANSKOM JEZIKU', those of 8/10 and 7/11 'ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ' (7/11 prints
  'БРОЈ - 7'). 8/10 relabels the Latin items b)–k) of čl. 18 st. (1) as Cyrillic ц)–л); 13/24 quotes in Latin the words
  'od 2) do 27)' that 7/11 prints in Cyrillic.
- vladatk.gov.ba/zakoni-tk links 8/10 and 7/11 only; montk.gov.ba ('Visokoškolsko obrazovanje – propisi', read 2026-12-20) lists the law
  as '9/08, 8/10 i 7/11', without 13/24.

## Tuzlanski kanton: research bylaws (MH-1265)

Lead of MH-969. Recipe: `scripts/corpus/tk_research_bylaws.py` (data: `tk_research_bylaws_acts.json`; edit lists
`scripts/corpus/amendments/canton-tuzlanski-<slug>.json`). Searched on 2026-12-24.

| Act | Gazette (Službene novine TK) | Status |
|---|---|---|
| Pravilnik o uslovima i postupku upisa naučnoistraživačkih organizacija u Registar … (research law čl. 59 st. 4) | 15/18 (item 801, 19. 10. 2018), 18/22 (item 1111, 2. 11. 2022) | **Ingested**, 9 edits; 22 articles, 68 norms |
| Pravilnik o načinu provjere rada naučnoistraživačkih organizacija (čl. 62 st. 3) | 16/18 (item 901, 29. 11. 2018) | **Ingested** as published; 11 articles, 43 norms |
| Pravilnik o uslovima i postupku upisa lica u Registar istraživača … (čl. 87 st. 3) | 17/18 (item 1023, 25. 12. 2018), 20/22 (item 1144, 21. 11. 2022), 4/26 (item 352, 23. 3. 2026) | **Ingested**, 21 edits; 12 articles, 61 norms |
| Pravilnik o postupku upisa u Registar pravnih i fizičkih lica koja se bave razvojem tehnologija … (čl. 98 st. 2) | 18/18 (item 1087, 28. 12. 2018), 3/26 (item 284, 26. 2. 2026) | **Ingested**, 1 edit; 25 articles, 104 norms |
| Decision on the fees of the entry commission | 1/23 (item 147) | Read, not ingested |

Files: the whole issues on the Assembly's site (`https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/…`; URLs and SHA-256 in the recipe and each
`meta.json`). The Ministry's copies (https://montk.gov.ba/obrazovanje-i-nauka/nauka/nauka-propisi/) were compared with them line by line:
15/18, 18/22, 16/18, 17/18 and 18/18 agree; 20/22 differs in one word of čl. 2 ('alineja' / 'alineji', the gazette's taken).
**The Ministry does not list the amendments 3/26 and 4/26**: they were found in the gazette.

How the versions were found: the chronological registers 2018–2025 (the 2020 one from its raw text layer) and the text of 1/26 to 14/26 were
searched for acts naming the rulebooks or their registers. Not read: issues after 14/26 (15/26 to 18/26 return 404).

Quirks: running headers and the mastheads inside the text column are dropped by position and pattern; 4/26 has 'Č' as two characters (joined,
NFC); 3/26 and 4/26 are Croatian editions, so the consolidated texts mix 'članka' and 'člana'.

## Education laws and bylaws not yet in the corpus (MH-3011)

Searched on 2026-12-29. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses; the acts below are **not in the corpus** and may not be cited until ingested.

**Basis.** The Assembly's chronological registers 1994 to 2025 and the text of 1/26 to 14/26, searched for law titles; the registers from 2011 also for bylaws. Some registers of 2000 to 2004 are poor scans or fonts, so a law of those years can be missed. The Ministry's lists of 'propisi' (montk.gov.ba) name no further law.

| Subject | Act | Gazette | State |
|---|---|---|---|
| Recognition | Zakon o priznavanju inostranih obrazovnih isprava | 11/11 (item 331, p. 1196), 8/18 (item 389, p. 547), 16/24 (item 1049, p. 2274) | **Ingested** (MH-3200). The law before it: 12/97 |
| Inspection, education | Zakon o inspekciji za obrazovanje (1996) | ended by the Zakon o prestanku važenja …, 15/11 (item 541, p. 1478) | not in force |
| Inspection, general | Zakon o inspekcijama Tuzlanskog kantona | 12/20 (p. 1183), 1/22 (p. 1), 11/22 (item 483, p. 1218); correction 5/22 (p. 508) | in force; ingested (MH-3211) |
| Pupils' and students' cooperatives | Zakon o učeničkim i studentskim zadrugama | 3/02 (item 54, p. 169) | **Ingested** (MH-3200) |
| Textbooks | Zakon o izdavačkoj djelatnosti (publishing; a law on textbooks only was not found) | 3/02 (item 53) | found in MH-3200, not read |
| Student organising, student and pupil standard | none | – | no title in the registers |

Main bylaws (issue/page from the registers; the Ministry posts most at `https://montk.gov.ba/wp-content/uploads/…`, some with amendments merged; four of the five PDFs opened, all of 2020, are scans without a text layer, so take the text from the gazette):

- **Standards**: preschool, primary, secondary, adult and higher education: **ingested in MH-3201** (section below).
- **Staff** (all ingested, see the MH-3200 section): employment in schools 17/17 (p. 1453), amended 2022, 2023, 5/24 (p. 834), 2024, 1/25 (p. 119), 17/25 (p. 2170), 11/26; professional exam 15/18 (p. 1463), amended 2020, 2021, 2024; non-teaching staff 16/18 (p. 1595), 2023; breaches of duty in secondary schools 9/14 (p. 375); criteria for directors 2014, amended 15/21 (pp. 2096, 2097), 2022, 9/26; dismissal of directors 2/21 (pp. 483, 485), 9/26; school boards 6/21 (pp. 787, 800), 2021, 2022; assessment of teachers' work, on the Ministry's site.
- **Pupils**: assessment, discipline, matura, enrolment, special needs, exams and practical teaching: **ingested in MH-3202** (section below). Not ingested: supervision 2012; house rules 16/23 (pp. 2230, 2244); documentation in primary schools, amended to 7/26; others listed in that section.
- **Higher education** and **adult education**: **ingested in MH-3203** (section below). The survey's 7/14 for the licensing of institutions was replaced in 2017.

A year alone means that the register's line was read but its issue number was not legible there.

## Tuzlanski kanton: pedagogical standards and norms (MH-3201)

Searched on 2027-01-01. Recipe: `scripts/corpus/tk_standards.py` (issues, pages, checksums and notes in `tk_standards_acts.json`);
edit lists `scripts/corpus/amendments/canton-tuzlanski-<slug>.json`.

| Act | Službene novine TK | Status |
|---|---|---|
| Preschools | 8/19 (item 439), 4/23 (401), 6/25 (451), 11/25 (679) | **Ingested**, 12 edits |
| Primary schools | 12/22 (572), 15/22 (841), 11/23 (715), 11/24 (690), 5/25 (352), 15/25 (947), 3/26 (282), 10/26 (722) | **Ingested**, 107 edits, with the annex of equipment norms; one unpublished decision not applied |
| Secondary schools | 12/22 (573), 15/22 (842), 11/23 (716), 9/24 (570), 3/26, 10/26 (723) | **Ingested**, 33 edits |
| Adult education | 15/15 (749), 1/23 (143) | **Ingested**, 1 edit |
| Higher education | 8/15 (474), 4/16 (274), 12/16 (877), 9/17 (347), 6/19 (356, authentic interpretation), 12/22 (546), 14/26 (981) | **Ingested**, 50 edits (14/26, missed here, was applied in MH-3203); the interpretation is in the act's notes |

How the versions were found: the registers of 2015 to 2025 and the text of 1/26 to 14/26 searched for 'standard' and
'normativ' in both scripts (15/26 to 24/26 return 404), and the lists of corrections in the registers.

**Unavailable in the gazette.** Odluka o dopunama Pedagoških standarda i općih normativa za osnovni odgoj i obrazovanje, broj
10/1-34-023542-4/24 of 18.09.2024, cited by its number in 5/25, 15/25, 3/26 and 10/26. Not in the register of 2024 or 2025, nor in
the issues read. The Ministry's file of July 2026 (montk.gov.ba,
`wp-content/uploads/2026/07/Pedagoski-standardi-i-opci-normativi-za-osnovni-odgoj-i-obrazovanje.pdf`, p. 64, the gazette pages of the
act and its amendments bound together) prints it, unnumbered by any gazette. It changes čl. 27 st. (7) and adds st. (8); the wording is
in the act's notes. Not applied, since texts are taken from the gazette only. 11/24 cites '12/23' as an amendment: the register of 2023
has none there.

Quirks: 8/19 draws Cyrillic on Latin code points, and its p. 778 (čl. 35, 36) draws its tables several times over each other
(transcribed from the image); 8/15 has fonts without a character map; the rest have a text layer. A dashed line across the page divides
two acts, and both columns above it are read before those below.

Seen, not ingested: Standardi i normativi JU Centar za autizam „Meho Sadiković“, 15/22 (item 775, p. 1622). Filed as MH-3589. Extraction of the norms: MH-3583, MH-3585, MH-3587.

## Recognition law, cooperatives law and the acts on school staff, directors and school boards (MH-3200)

Recipe: `scripts/corpus/tk_school_staff.py` (data: `tk_school_staff_acts.json`; edit lists `scripts/corpus/amendments/canton-tuzlanski-<slug>.json`). Read on 2027-01-01
from the whole issues on the Assembly's site; URL, date and SHA-256 of each are in the data file and in each `meta.json`.

| Act | Gazette (Službene novine TK; item) | Status |
|---|---|---|
| Zakon o priznavanju inostranih obrazovnih isprava | 11/11 (331), 8/18 (389), 16/24 (1049) | **Ingested**, 8 edits; 28 articles |
| Zakon o učeničkim i studentskim zadrugama | 3/02 (54) | **Ingested** as published; 45 articles |
| Employment in public schools | 17/17 (737), 1/18 (134), 15/22 (847), 12/23 (763), 5/24 (363), 12/24 (794), 1/25 (154), 17/25 (1033), 11/26 (843) | **Ingested**, 89 edits; 57 articles |
| Professional exam | 15/18 (730), 10/20 (p. 1047), 10/21 (571), 1/24 (4), 12/24 (703) | **Ingested**, 44 edits; 45 articles |
| Assessment of non-teaching staff | 16/18 (812), 1/23 (2) | **Ingested**, 1 edit; 18 articles |
| Assessment of teachers' work and higher titles | 3/10 (58) | **Ingested** as published; 30 articles |
| Breaches of duty in secondary schools | 9/14 (393) | **Ingested** as published; 20 articles |
| Criteria for directors, primary / secondary | 11/14 (445 / 446), 15/21 (867 / 868), 20/22 (1146 / 1147), 9/26 (688 / 689) | **Ingested**, 6 edits each; 10 points each |
| Early dismissal of directors, primary / secondary | 2/21 (267 / 268), 9/26 (683 / 684) | **Ingested**, 6 edits each; 21 articles each |
| School boards, primary / secondary | 6/21 (310 / 311), 16/21 (881 / 882), 12/22 (541 / 542) | **Ingested**, 34 and 39 edits; 30 articles each |

**How the versions were found.** The chronological registers 1994 to 2025 and the text of 1/26 to 14/26 were searched for acts naming each act. 15/26 to 20/26 return 404.
Nothing ends the cooperatives law, the assessment rulebook of 2010 or the breaches rulebook of 2014; the school laws the two rulebooks cite have been replaced since. The
Ministry's list names a breaches rulebook in '2/11'; the registers show only 9/14.

**Quirks.**

- 2/21 and 6/21: the text layer marks most of the text as white; the ordinary reading drops it (`read: drawn`). 11/11 and 3/02 use YU fonts; 3/10 has wrong code points for č, ć, đ.
- 17/25 and 11/26 omit 1/25 from the amendments they name, 20/22 cites 15/21 as '5/21', 5/24 names the wrong paragraph of čl. 22: each `meta.json` or edit says so.
- Words quoted in another language than the issue that printed the act replace the corresponding words (a `note` in the edit list where this is not plain).

**Found, not ingested** (parked): publishing law 3/02 (item 53); decree on hiring in the cantonal public sector 4/19. The school bylaws found with them (cooperatives, foreign qualifications, redundancy, directors,
tutoring) are ingested: section MH-3562 below.

## Rulebooks on pupils: assessment, discipline, matura, enrolment, special needs, exams, practical teaching (MH-3202)

Recipe: `scripts/corpus/tk_pupils.py` (data: `tk_pupils_acts.json`; edit lists `scripts/corpus/amendments/canton-tuzlanski-<slug>.json`), on `tk_school_staff.build`.
Read on 2027-01-02 from the whole issues on the Assembly's site; URL, date and SHA-256 of each are in the data file and in each `meta.json`.

| Act | Gazette (Službene novine TK; item) | Status |
|---|---|---|
| Assessment, primary schools | 16/15 (807), 5/20 (437), 15/24 (1034) | **Ingested**, 2 edits; 20 articles |
| Assessment, secondary schools | 10/96 (267), 5/20 (439), 15/24 (1035) | **Ingested**, 2 edits; 18 articles |
| Assessment, modular curricula | 15/13 (559), 5/20 (440), 15/24 (1036) | **Ingested**, 2 edits; 15 articles |
| Discipline, primary / secondary | 18/23 (1068) / 4/24 (320) | **Ingested** as published; 23 and 22 articles |
| External matura, primary schools | 2/24 (225), 7/24 (493) | **Ingested**, 1 edit; 33 articles |
| Matura in gimnazije, technical and art schools | 2/24 (226), 4/24 (322), 9/24 (572), 8/25 (494) | **Ingested**, 2 edits; 48 articles; 9/24 replaces the diploma forms only |
| Matura and final exam, modular curricula | 6/14 (244) | **Ingested** as published; 52 articles; not in the issue's list, nothing ends it |
| Enrolment in secondary schools | 6/24 (437), 9/24 (571) | **Ingested**, 4 edits; 14 articles |
| Special needs, primary / secondary | 7/19 (411) / 17/24 (1103) | **Ingested** as published; 23 and 15 articles |
| Extra, class and repeat exams | 2/11 (78), 5/20 (438), 11/22 (533), 12/22 (571), 15/24 (1033), 8/26 (613) | **Ingested**, 6 edits; 37 articles |
| Practical teaching | 4/24 (321), 13/24 (833), 17/24 (1100) | **Ingested**, 91 edits; 34 articles |

**How the versions were found.** The chronological registers 2011 to 2025 and the text of 1/26 to 14/26 were searched for acts naming each act, in both scripts (the issues print
Bosnian, Croatian and Serbian in turn, so a Latin search alone misses 11/22, 12/22 and 8/26). 15/26 to 20/26 return 404. The amendments that later acts cite agree with the table.

**What each ended**, by its closing article: 16/15 the rulebooks of 10/96, 11/00, 7/06 and 3/10; 15/13 that of 7/05; 18/23 that of 2/17; 4/24 (discipline) that of 6/14 (item 243); 2/24 (external matura) 3/16 and
7/16; 2/24 (matura) 2/19 and 4/23; 6/24 that of 7/23; 7/19 those of 8/17 and 17/17; 2/11 the exam rulebooks of 10/96 (item 268) and 11/00. The primary standards 12/22 čl. 56 end 7/19 in the part contrary to them.

**Quirks.**

- 10/96 is in a Latin YU font, 16/15 has glyphs without letters, 7/19 draws nj, lj and dž on w, q and x; 9/24 types a Latin 'y' in a Cyrillic word.
- 16/15 prints a table of schools inside čl. 2 and 2/11 the notices section between čl. 3 and 4; both are cut.
- 13/24 čl. 23 names no article; its words fit only čl. 25. 15/24 quotes a comma that 5/20 does not print. 8/26 cites 15/24 as '15/25'.

**Found, not ingested** (filed as MH-3712): house rules of primary and secondary schools 16/23 (the discipline rulebooks send violence cases to them); instruction on practical teaching with business entities 13/24 (834) and mentor training programmes
11/24, 17/24 (1111), 3/25; pupils' competitions 1/23 and 17/24 (1101, 1102); faster progress 17/17 (735, 736); pupil of the generation 2013, 6/25; extended stay 6/25; parents' cooperation 11/25; instruction on inclusive-practice
centres 17/22 (978); entrance exam in art schools 2012. Numbers from the registers and contents; not read.

Norms: MH-3709 (assessment, exams), MH-3710 (matura, enrolment), MH-3711 (discipline, special needs, practical teaching).

## Tuzlanski kanton: bylaws on higher and adult education (MH-3203)

Recipe: `scripts/corpus/tk_adult_higher_education.py` (data: `tk_adult_higher_education_acts.json`; edit lists `scripts/corpus/amendments/canton-tuzlanski-<slug>.json`).
Read on 2027-01-02 from the whole issues on the Assembly's site; URL, date and SHA-256 of each are in the data file and in each `meta.json`.

| Act | Gazette (Službene novine TK; item) | Status |
|---|---|---|
| Accreditation of institutions and programmes | 2/26 (251) | **Ingested**, 47 articles; replaces 2/22 |
| Costs of accreditation (decision) | 9/26 (680) | **Ingested**, 10 articles; replaces 11/22 |
| Licensing of institutions | 8/17 (329) | **Ingested**, 8 articles; replaces 7/14 |
| Licensing of study programmes | 9/22 (431) | **Ingested**, 27 articles; replaces 7/17 |
| Commission that examines the conditions for starting work | 6/17 (245) | **Ingested**, 8 articles; replaces 7/14 |
| Commission of matičari | 9/17 (378) | **Ingested**, 12 articles; replaces 1/10 |
| Use of academic titles | 10/24 (624) | **Ingested**, 13 articles; replaces 14/17 and its amendments |
| Public documents of higher education | 2/18 (208), 7/23 (519, form 1 only), 4/26 (351) | **Ingested**, 4 edits; 14 articles |
| Declaring public documents void | 2/18 (209) | **Ingested**, 9 articles |
| Registers of students and of diplomas | 13/17 (542) | **Ingested**, 17 articles; replaces 17/00 and 9/13 |
| Register of higher education institutions | 11/16 (867), 9/26 (686) | **Ingested**, 16 edits; 14 articles |
| Register of organisers of adult education | 14/15 (718) | **Ingested**, 16 articles |
| Conditions for the work of an organiser | 14/15 (719) | **Ingested**, 11 articles |
| Approval of adult education programmes | 2/17 (133) | **Ingested**, 15 articles |
| Records on adult education | 7/17 (270) | **Ingested**, 8 articles |
| Training of adults for urgent labour market needs | 8/17 (328) | **Ingested**, 11 articles |
| Public documents of adult education | 12/24 (795), 1/25 (155), 15/25 (949) | **Ingested**, 13 edits; 21 articles; replaces 13/17 and 1/23 |

**How the versions were found.** The chronological registers 2007 to 2025 and the text of 1/26 to 14/26 were searched in both scripts for 'visok', 'akadem', 'matičar', 'odrasl' and each act's
title. 15/26 to 26/26 return 404. The Ministry's site was not used: texts are taken from the gazette only.

**Quirks.** 11/16 and 2/17 have fonts without a character map and are read by glyph. Forms and annexes after a signature (registers' pages, diploma forms, the list of academic titles of 10/24) are
not transcribed. Transitional duties of an amending act (4/26 čl. 3, 9/26 čl. 9) are named in the notes, not applied.

**Seen, not ingested**: groups of jobs and pay coefficients in public higher education institutions 9/15 (item 517), 12/16, 18/18, 2/19, 6/20, 2/22, 4/23 (filed as MH-3708); the curriculum of basic adult education
amended 2/18; the students' scholarship and stipend acts.

Extraction of the norms: MH-3705, MH-3706, MH-3707.

## School bylaws on redundancy, tutoring, assessment of directors, cooperatives and foreign qualifications (MH-3562)

Recipe: `scripts/corpus/tk_school_bylaws.py` (data: `tk_school_bylaws_acts.json`; edit lists `scripts/corpus/amendments/canton-tuzlanski-<slug>.json`), on `tk_school_staff.build`.
Read on 2027-01-02 from the whole issues on the Assembly's site; URL, date and SHA-256 of each are in the data file and in each `meta.json`.

| Act | Gazette (Službene novine TK; item) | Status |
|---|---|---|
| Assessment of foreign qualifications (criteria) | 14/11 (534) | **Ingested** as published; 18 points |
| Conditions for the work of pupils' and students' cooperatives | 15/02 (247) | **Ingested** as published (the Bosnian text); 11 articles |
| Redundancy of staff, primary / secondary (criteria agreed with the unions) | 5/19 (315 / 316) | **Ingested** as published; 10 articles each; they end the criteria of 2009 and their amendments |
| Assessment of directors of primary schools (criteria) | 11/16 (869) | **Ingested** as published; 8 articles |
| Hiring for tutoring, primary schools (instruction) | 18/21 (1012), 16/23 (968), 3/25 (244), 3/26 (285) | **Ingested**, 9 edits; 9 articles |
| Hiring for tutoring, secondary schools (instruction) | 18/21 (1013), 2/22 (268), 4/24 (323), 12/24 (796), 3/25 (245), 14/25 (882), 3/26 (286) | **Ingested**, 13 edits; 9 articles |

**The instructions on tutoring are not yearly acts**: each later one amends those of 18/21, which ended the instructions of 14/20 (amended 3/21).

**No counterpart for directors of secondary schools** was found, though čl. 133 st. (3) of the secondary law tells the minister to make one.

**How the versions were found.** The chronological registers 1994 to 2025 and the text of 1/26 to 14/26 were searched, in both scripts, for 'instruktivn', 'iskazivanj', 'višk', 'zbrinjavanj', 'zadrug', 'kvalifikacij', 'vrednovanj' and for
'ocjenjivanj' with 'direktor' or 'ravnatelj'. 15/26 to 27/26 return 404. Some registers of 2000 to 2004 are poor scans. The gazette does not print every agreement with the unions (the criteria of 5/19 name two of 2013 that the registers lack), so a later
unpublished change of the redundancy criteria cannot be excluded.

**Quirks.** 5/19 draws nj, lj and dž on w, q and x; 15/02 is in a Latin YU font; 11/16 has fonts without letters. 14/25 and 3/26 cite the amendment of 3/25 by a number (10/1-30-002616/25) that the gazette prints otherwise
(10/1-34-002616-1/25); 12/24 omits 4/24. 3/26 deletes the word 'redovan', which the primary instruction prints as 'redovitog'.

Norms: MH-3869.
