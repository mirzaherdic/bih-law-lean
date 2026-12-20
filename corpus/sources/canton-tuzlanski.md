# Sources: Tuzlanski kanton

Records of the sources of particular acts of Tuzlanski kanton (`canton-tuzlanski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; its last section lists every heading and the files that hold it.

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

## Tuzlanski kanton: health care laws (MH-168)

Roadmap phase 5, Tuzlanski kanton, health. Recipe: `scripts/corpus/tk_health.py` (reads the issues with
`tk_education.py`); edit list `scripts/corpus/amendments/canton-tuzlanski-zakon-o-zdravstvenoj-zastiti-tuzlanskog-kantona.json`
(3 edits). Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o zdravstvenoj zaštiti Tuzlanskog kantona | Službene novine TK 12/25 (item 689, pp. 1433–, Serbian edition, Cyrillic; Assembly, 29. 7. 2025, Broj: 01-02-174-17/25), 2/26 (item 135, Croatian; Zakon o izmjenama i dopuni, 29. 1. 2026, Broj: 01-02-56-4/26) | **Ingested**, 2/26 applied (čl. 80 st. (4) replaced, st. (5) deleted; 'članak 140. stavak (2),' inserted into čl. 220); 223 articles, 1 111 norms |
| Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla (later 'Univerzitetski klinički centar Tuzla') | register 1997 (entry 15; the register's page column reads 7/161), amending laws in the registers of 1998 (entry 5) and 2002 (item 89) | Not ingested: filed as a follow-up. Whether it still applies is open: 12/25 čl. 221 st. (2), (3) keeps the UKC's status 'until the founding rights are taken over' and names no law it repeals; the Assembly repealed its *decision* on taking over the founding rights in 9/23 (item 597). 1997–2002 issues are old scans or YU-font pages, not read |
| Zakon o preuzimanju prava osnivača prema RO Zavod za zdravstvenu zaštitu | register 1997 (entry 6) | Not ingested: repealed by the Zakon o prestanku važenja … 2/14 (item 116) |
| Zakon o preuzimanju dijela osnivačkih prava i obaveza nad Centrom za rehabilitaciju ovisnika o psihoaktivnim supstancama Smoluća | register 2012 (item 571) | Not ingested: filed as a follow-up with the UKC law (a founder's law on an institution; whether the centre is a health institution was not read) |
| Zakon o Zavodu zdravstvenog osiguranja (Tuzlanskog kantona) | register 1999 (item 304), amended 7/15 (item 384), 14/16 (item 979) | Not ingested: health insurance, not health care; filed as a follow-up |

Files (`https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/<file>`): 2025/Sluzbene_novine_TK_BR_12-2025.pdf (12/25),
2026/Sluzbene_novine_TK_BR_2-2026.pdf (2/26); both with a text layer and ToUnicode maps (`pdf_text.py` reads them as
printed).

How the current version was found: the Assembly's chronological registers 1994–2025 (all linked on the page now,
2014 included) searched for law titles with 'zdravstv', 'bolnic', 'apotek', 'ljekarn', 'lijek', 'pacijent', 'zarazn',
'medicin', 'klini', 'lječilišt' and their Cyrillic forms, and for 'preuzimanj', 'prestanku važenja', 'osnivačkih prava'
(founder laws of health institutions); the text of the issues 12/25–18/25 and 1/26–14/26 (15/26 and later return 404 on
2026-12-20) searched for 'zdravstvenoj zaštiti' / 'здравственој заштити'. The register of 2025 lists the law ('Zakon o
zdravstvenoj zaštiti Tuzlanskog kantona 12/1433'); 2/26 is the only act that amends it; the bylaws of 2026 cite it as
'12/25' (1/26, 3/26, 8/26). Health care in the canton is otherwise governed by the FBiH laws (12/25 cites the Zakon o
zdravstvenoj zaštiti Federacije BiH, čl. 57, 58) and by Government and Assembly decisions and ministerial rulebooks, not
laws (e.g. the Pravilnik o zdravstvenom savjetu Ministarstva zdravstva TK, amended in 12/23; decisions on co-payments, on networks,
on the founding rights of the Opšta bolnica Gračanica 7/15, 8/21).

Quirks: 12/25 does not divide words at a line end; every line-end hyphen joins a compound ('здравствено-' /
'статистичке'), so all are kept (22). The layout step leaves the first division title 'I ОСНОВНЕ ОДРЕДБЕ' under the act's
title (Cyrillic capitals with no full stop, which `fetch_act.split_articles` does not take for a title there) and the
three sentence-case section titles of division VIII at the end of the article before; `tk_health.py` corrects both. Three
penal items whose reference the layout broke before an article number are rejoined (`rejoin`). Kept as printed: the
repeated paragraph numbers of čl. 201 and 207, the lists that skip a letter (čl. 158, 161), Latin look-alike letters
inside Cyrillic words ('лицa', 'oвисности') and the slips listed in `meta.json`.

## Tuzlanski kanton: spatial planning and construction (MH-172)

Roadmap phase 5, Tuzlanski kanton, spatial planning and construction. Recipe: `scripts/corpus/tk_spatial.py` (reads the
issues with `tk_education.py`); edit list `scripts/corpus/amendments/canton-tuzlanski-zakon-o-prostornom-uredjenju-i-gradjenju.json`
(319 edits). Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o prostornom uređenju i građenju | Službene novine TK 6/11 (item 126, Croatian; Assembly, 28. 4. 2011, Broj: 01-02-249-30/10), 4/13 (item 271, Croatian), 15/13 (item 517, Bosnian), 3/15 (item 225, Croatian), 2/16 (item 205, Croatian), 4/17 (item 169, Croatian), 22/22 (item 1167, Bosnian), 20/23 (item 1127, Bosnian), 7/26 (item 511, Serbian, Cyrillic) | **Ingested**, the eight amending laws applied; 186 articles (čl. 50a inserted by 20/23; čl. 180 deleted by 15/13), 908 norms. One law for both fields: 6/11 čl. 184 repealed the Zakon o prostornom uređenju 3/05 and the Zakon o građenju 3/05 |
| Zakon o prostornom uređenju, Zakon o gradnji | 3/05 (register 2005, items 90, 89) | Not ingested: repealed by 6/11 čl. 184. An earlier Zakon o prostornom uređenju (register 2000, item 581, 16/00) and a law amending it are in the older registers; not read |
| Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina | register 2006 (item 59), amended in 2008 (item 200), 2011 (item 242), 2017 (7/589), 2018 (11/923), 2020 (8/822), 2021 (10/1163), 2022 (16/1699), 2023 (17/2618), 2025 (5/321); prečišćeni tekst in 3/26 (Legislative Commission, 13. 2. 2026) | Not ingested: legalisation of buildings built without a permit, a law of its own; filed as a follow-up (3/26 čl. 26 refers to the spatial law for what it does not regulate) |
| Zakon o nadziđivanju zgrada, izgradnji potkrovnih stanova, … (2000, items 119; 2001, item 232) | registers 2000, 2001 | Not ingested: repealed (register 2005, item 309, Zakon o prestanku važenja) |
| Zakon o promjeni namjene poljoprivrednog zemljišta | vladatk.gov.ba 'zakoni-tk' (file '10_Zakon o promjeni namjene poljoprivrednog zemljista.pdf') | Not ingested: agricultural land, outside spatial planning and construction (as for Unsko-sanski, MH-154, and Posavski, MH-163) |

Files (each the Wayback Machine's capture of `https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/<file>`, fetched as
`https://web.archive.org/web/<time>id_/<url>`): 2011/Sluzbene_TK_broj_6.pdf (20240808005054), 2013/SluzbeneNovineTK BR.4-2013.pdf
(20240808053103), 2013/Sluzbene novine TK br. 15 - 2013.pdf (20240809054959), 2015/SluzbeneNovineTK BR.3-2015.pdf
(20240808010746), 2016/SluzbeneNovineTK BR.2-2016.pdf (20240808033553), 2017/Sluzbene novine TK br. 4 - 2017.pdf
(20240808060728), 2022/SlubenenovineTKBR222022.pdf (20240809040607), 2023/SlužbenenovineTKBR.20-20223.pdf (20240808015227),
2026/Sluzbene_novine_TK_BR_7-2026.pdf (20260818141733). SHA-256 of the files read: 6/11 `bad3e287e0484a5a3d8c746fb2dd4a753e8381a80d1b9c8c1dac2f58e52e4f59`, 4/13 `30df2c82b6be1df7d0ba7475387ef762b7f5ef23fc956958d766b5ece943690b`, 15/13 `a5abe63a6f94102df1a71294c096b3c5197aa23edaf78cbd40aa1ec749722a1c`, 3/15 `080cf149075db8c1301a2e8b2e7a7eea9d2756bbcb80688add39f76294ef56c8`, 2/16 `e10d31d7a8c4ef3f2aecf0535aa40349cb990008f792b5f4ab8bcd53f65c1d35`, 4/17 `a8b07df95c9e149a8a20332ee6c6960914e02e27bc368117c909e00fcdbd28de`, 22/22 `989da917ba5b3ad0d2079236eacd91ddee1c8bb5d7217f798e8480d26db3ea93`, 20/23 `d4b7e8a2868686fdcc0156ae3656f18bc40a21e009b40bfb4a06a54be6f8edd5`, 7/26 `c2938abe6f0d6599fbb076fa61559346e884102adb339fed1f8aadbdef0840bd`. The Wayback Machine also holds 2026/Sluzbene_novine_TK_BR_1-2026.pdf to 8-2026.pdf,
read for the amendment check; its capture of 2/26 is cut at 5 MiB and does not open.

Why not the Assembly's site: on 2026-12-20 (after MH-168 read it the same day) skupstinatk.gov.ba answers every page with
'Security Check Required', an ALTCHA proof-of-work challenge (`/altcha.php`), and resets requests for the gazette files
(TLS 'unexpected eof'); mpuzotk.gov.ba (the cantonal Ministry of Spatial Planning and Environmental Protection) answers
with the same page. The check was not bypassed. vladatk.gov.ba ('Zakoni i uredbe', `/zakoni-tk`) answers, but its list
holds laws of 2009–2011 only and its link to the law ('/media/dokumenti/zakoni/6_Zakon o prostornom uredjenju i
gradjenju.pdf') returns 404.

How the current version was found: the Assembly's chronological registers 1994–2025 (copies MH-168 downloaded from the
site on 2026-12-20, read in `$TMPDIR`) searched for law titles with 'prostorn', 'građen', 'gradnj', 'građevin', 'urbanis',
'legalizac', 'izgrađen' and their Cyrillic forms (the 2006–2008 registers set č, ž, đ … in a Latin YU font: 'ure|enju',
'izgra|enih'); 'prečišćen' in the registers of 2023–2025 (no consolidated text of the law); the text of the issues 1/26 to
8/26 searched for 'prostornom uređenju i građenju' / 'просторном уређењу и грађењу': 7/26 amends the law, and 3/26 (čl. 26
of the legalisation law's consolidated text) and 7/26 cite it as '6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22 i 20/23'.
Not read: 2/26 as a whole (cut capture; 3/26 and 7/26 cite no amending law of 2026 before 7/26) and the issues after
8/26 (9/26–14/26 were on the Assembly's site for MH-168 but are not captured).

Quirks: 2/16 draws its text by glyph id without a usable ToUnicode map, as 9/15 does: glyph id + 29 is the ASCII
character and the amending law's Croatian letters and quotation marks are read from their words (`GLYPHS_216`); its other
fonts (the issue's long strategy document) are not read. 15/13 prints the new čl. 109 with each indent's dash drawn after
the indent's first line and the '2' of 'm2' raised on the dash's line (`amending_fixes`, read from the dashes' positions on
the page). 4/17 holds its text layer twice (each line read in two breaks), which does not change the words checked. 6/11
justifies one line of čl. 54 st. (3) by letter spacing (`respaced`), divides no word at a line end (every line-end hyphen
is a compound's: 'urbanističko-' / 'tehnički'), and prints the division labels '1. dio' … '7. dio' on lines of their own
above the part titles (`PARTS`). 3/15 and 2/16 print 'Broj:' inside the signature line, so the amending text is cut after
the Assembly president's signature.
