# Sources: Federation of BiH: property, land, spatial planning, crafts

Part of `corpus/sources/fbih.md`, which names the other parts; moved here word for word.

## Property and inheritance laws (MH-135)

| Legal order | Act | Source | Status |
|---|---|---|---|
| fbih | Zakon o stvarnim pravima (66/13, 100/13) | Government register, `/bosanski/zakoni/2013/zakoni/26bos.html` (Bosnian) and `40bos.html` (100/13). The Bosnian page prints 31 sub-titles as HTML lists (`<ol start="2" type="1">`) whose numbers and letters are not text, some lists with no number at all; the Croatian page (`26hrv.html`) prints them as text, and its labels are used (`property.py`, `FBIH_PROPERTY_LABELS`). The page breaks lines inside sentences (`<br>`). The act lists show no other amending act; a 2016 Government working body to analyse the law (48/16) | **Ingested**, 100/13 applied (3 edits) |
| fbih | Zakon o nasljeđivanju u Federaciji Bosne i Hercegovine (80/14) | Government register, `/bosanski/zakoni/2014/zakoni/43.htm` (Croatian: `43h.htm`). Titles above 'Član N.'; the nesting DIO › 'II.' › 'A.' › '1. CAPITALS' › 'a)' is repaired in `property.py` (`fbih_inheritance`). Bylaws for MH-136 in the act lists: Pravilnik o načinu vođenja registra testamenata i drugih nasljednopravnih poslova u FBiH (Federal Ministry of Justice, 23/15) and an instruction on it (18/16) | **Ingested** (no amending act) |
| fbih | Zakon o zemljišnim knjigama Federacije Bosne i Hercegovine (19/03, 54/04, 61/22) | Government register, `/bosanski/zakoni/2003/zakoni/11bos.htm` and `2004/zakoni/37bos.htm` (54/04); 61/22 from the newer register, item 33 of 2022 (`/bs/33-zakon-o-dopuni-zakona-o-zemljisnim-knjigama-federacije-bosne-i-hercegovine`; the yearly page lists it as item 34 with no link). The High Representative's decision imposing the law (58/02) is in the act lists; the Parliament's law 19/03 replaced it. The page keeps the gazette's line-end hyphens with a space ('zemljišno- knjižni'), kept | **Ingested**, 54/04 and 61/22 applied (3 edits) |

## Property and inheritance bylaws (MH-136)

- **FBiH**: the laws call for the Pravilnik on the register of wills (Zakon o nasljeđivanju čl. 124 st. 2, čl. 271 st. 1;
  Federal Minister of Justice) and the one on notaries' fees in probate (čl. 267 st. 2, čl. 268 st. 1), the rulebook on the
  public tender for disposing of real property owned by the Federation, cantons and municipalities (Zakon o stvarnim pravima
  čl. 363 st. 2) and a Government regulation on the costs of registering condominium ownership (čl. 349 st. 7), and the
  land register bylaws (Zakon o zemljišnim knjigama čl. 14 st. 2 and čl. 91–92: education and examination of land register
  clerks; čl. 34: instruction on receiving requests; čl. 81 st. 2: electronic land books). **No free official text found**:
  the Federal Ministry of Justice (fmp.gov.ba, WordPress; `/wp-json/wp/v2/media?search=…` lists only the bar exam and civil
  service exam rulebooks; its page 'zk-referenti' cites the Pravilnik o obrazovanju i stručnom ispitu za zemljišnoknjižnog
  referenta, Službene novine FBiH 5/03, 53/06, 72/07, 22/13, without its text); the Government's registers hold laws only;
  Službene novine FBiH texts need a subscription; no site of the Notarska komora FBiH was found. Gazette numbers, from the act lists: Pravilnik o načinu vođenja registra testamenata … 23/15 and the Uputstvo o primjeni … 18/16; Pravilnik o visini nagrade i
  naknade troškova notara kao povjerenika suda u ostavinskom postupku 57/17 (it replaced 23/15, 59/15, 59/16); Pravilnik o
  postupku javnog konkursa … 17/14; Pravilnik o postupanju u zemljišnoknjižnim stvarima 5/03, 10/07, 80/11, 6/22, 101/23;
  Pravilnik o elektronskom načinu vođenja zemljišnih knjiga 5/03, 103/18, 101/23; Pravilnik o obrazovanju i stručnom ispitu za
  zemljišnoknjižnog referenta 5/03, 53/06, 22/13 (the Ministry's page also names 72/07, which the act lists do not show under
  that title); no regulation under ZSP čl. 349 st. 7 found in them. Filed as MH-419.

| Legal order | Act | Source | Status |
|---|---|---|---|
| fbih | register of wills 23/15 + uputstvo 18/16; notaries' fees in probate 57/17; public tender 17/14; land register procedure 5/03 …; electronic land books 5/03 …; land register clerks 5/03 … | — | **Not found** on a free official source; MH-419 |

## Property and inheritance bylaws, part 2 (MH-419)

- **FBiH**: the Cantonal Court in Livno (Kantonalni sud u Livnu) posts the gazette pages of the Pravilnik o postupanju u
  zemljišnoknjižnim stvarima and of its four amending acts under 'Dokumenti → Zakonska regulativa → Ostali propisi'
  (`https://ksud-livno.pravosudje.ba/vstvfo/B/10/article/156349`, item of 29. 12. 2023; downloads
  `https://portalfo2.pravosudje.ba/vstvfo-api/vijest/download/153991`–`154000`, the five files posted twice). The file of 5/03
  holds only the Croatian version, so the act is built in Croatian (80/11 only in Bosnian); pages of 2003–2022 are set in a
  Latin YU font (`CC-TimesRoman`), decoded glyph by glyph (`property_bylaws.yu_latin_lines`). The judicial portal also holds a
  typed copy of the Bosnian 5/03 text (`portalfo1.pravosudje.ba/vstvfo-api/vijest/download/1990`, 2006; not a gazette page,
  not used). The Federal Administration for Geodetic and Property Affairs (fgu.com.ba, 'Nacrti izmjena pravilnika') posts only
  the 2023 drafts of the amendments to this rulebook and to the Pravilnik o elektronskom načinu vođenja zemljišnih knjiga.
  **Not found on a free official source**: the Pravilnik on the register of wills (23/15) and its Uputstvo (18/16); the
  Pravilnik on notaries' fees in probate (57/17); the Pravilnik o postupku javnog konkursa … (17/14; many municipal tender
  notices cite it — Stari Grad Sarajevo, Breza, Doboj Jug, Živinice, Mostar — none posts the text); the Pravilnik o
  elektronskom načinu vođenja zemljišnih knjiga (5/03, 103/18, 101/23); the Pravilnik o obrazovanju i stručnom ispitu za
  zemljišnoknjižnog referenta (fmp.gov.ba/zk-referenti cites it without text). Checked: fmp.gov.ba (WordPress media search for
  testament, notar, pravilnik: exam rulebooks only) and its Wayback Machine captures (CDX of `www.fmp.gov.ba` PDFs, 2 093 rows,
  none of these; `fmpravde.gov.ba` has no captures); no site of the Notarska komora FBiH (guessed domains do not resolve,
  notari.ba answers 404); the land register pages of the municipal courts of Sarajevo, Zenica and Tešanj (forms only);
  zk.pravosudje.ba did not answer.

| Legal order | Act | Source | Status |
|---|---|---|---|
| fbih | Pravilnik o postupanju u zemljišnoknjižnim stvarima (5/03, 10/07, 80/11, 6/22, 101/23) | Cantonal Court in Livno, gazette pages (downloads 153991–154000) | **Ingested** (Croatian version; 47 articles; 10 edits) |
| fbih | register of wills 23/15 + uputstvo 18/16; notaries' fees 57/17; public tender 17/14; electronic land books; land register clerks | — | **Not found** |

## Unsko-sanski kanton: spatial planning and construction (MH-154)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije BiH (2/06 … 72/24), which the cantonal law cites (čl. 32 st. (5)) | Službene novine FBiH | See 'FBiH spatial planning framework law (MH-501)' | **Ingested** (MH-501) |

## FBiH spatial planning framework law (MH-501)

The FBiH Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine, the framework the
cantonal spatial planning laws work within (USK Zakon o prostornom uređenju i građenju čl. 32 st. (5); needed by MH-155 and
MH-227). Recipe: `scripts/corpus/fbih_spatial.py` (procurement.build_act; `--compare` diffs the rebuild against the Ministry's
consolidation). Searched on 2026-12-17: the Government of FBiH's old register of laws 2006–2018 (`fbih_register.py list`) and
its new registers 2019–2026 (the 2021 register names 85/21 and 92/21 without a page; 2024 links 72/24); the Federal Ministry
of Spatial Planning's page of laws (`fmpu.gov.ba/legislativa/zakoni/`); act lists of Službene novine FBiH 2006–2026
(`gazette_toc.py --gazette fbih --from 2006 --to 2026 --match "PROSTORNOM PLANIRANJU" --match "KORI.TENJU ZEMLJI" --match
"PROSTORNI PLAN"`).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine (Parliament) | 2/06 (18. 1. 2006) | Government's old register `bosanski/zakoni/2006/zakoni/5bos.htm` (Bosnian; `5hrv.htm` Croatian), not a gazette page; its title line misprints 'PLANIRANU'. **No free gazette page of 2/06** (sluzbenilist.ba needs a subscription). The Ministry's link to a PDF of '2/06 … 45/10' (`wp-content/uploads/2020/07/Zakon-o-prostornom-planiranju-…-45-10.pdf`) answers 404 | **Ingested** (MH-501) |
| fbih | Amending laws 72/07, 32/08, 4/10, 13/10, 45/10 (Parliament) | 72/07, 32/08, 4/10, 13/10, 45/10 | Government's old register: `2007/zakoni/17bos.htm`, `2008/zakoni/13bos.htm`, `2010/zakoni/3bos.htm`, `2010/zakoni/20bos.htm`, `2010/zakoni/38bos.html`. 4/10's lists in čl. 22b, 46b, 46c, 55a are printed without labels (Bosnian and Croatian pages alike) | **Applied** (MH-501) |
| fbih | Zakon o dopunama 85/21, Zakon o dopuni 92/21, Zakon o izmjenama i dopunama 72/24 (Parliament) | 85/21, 92/21, 72/24 | Gazette pages on the Ministry's site (`wp-content/uploads/2021/12/…-85-21.pdf`, `…-92-21.pdf`, `2024/09/Zakon_prostorno_izmjene_i_dopune_72-24.pdf`; text layers). 92/21's page is set in three columns whose text layer interleaves the three versions; its Bosnian text was read from pypdf's layout extraction (transcription in the recipe). 72/24 breaks words with an en dash and a space ('dokume– nata') and three compounds after their hyphen | **Applied** (MH-501) |
| fbih | Unofficial consolidated text (the Ministry, 13 September 2024, through 72/24) | — | `wp-content/uploads/2024/09/Zakon_prostorno_precisceni_nesluzbeno_sept2024.doc` (legacy Word, `doc_text.py`) | Compared, not used: it rewords the text in places (ekavian 'opštine', 'urediće'; 'regulacionih') and numbers lists the amending law prints without labels |
| fbih | Constitutional Court of FBiH decisions on the law | — | Not searched | — |

## FBiH planning decrees (MH-751, MH-848)

The decree the cantonal spatial planning laws leave the content and making of plans to (ZDK 17/23 čl. 27, 35–37, 41, 45, 47; TK, BPK,
SBK, Posavina and Kanton 10 laws too). Recipe: `scripts/corpus/fbih_planning_methodology.py` (edits
`scripts/corpus/amendments/fbih-uredba-o-jedinstvenoj-metodologiji-za-izradu-planskih-dokumenata.json`; `--compare` prints the differences
from the Ministry's consolidation). Searched on 2026-12-22: the Federal Ministry of Spatial Planning's page of decrees
(`https://fmpu.gov.ba/legislativa/uredbe/`; the server answers 406 to a bare `Mozilla/5.0` User-Agent and serves the corpus User-Agent) and
the act lists of Službene novine FBiH 2004–2026 (`gazette_toc.py --gazette fbih --match METODOLOGIJ --match "PROSTORNIM STANDARD" --match
"INFORMACIONOG SISTEMA" --match PREPREKA --match BARIJER --match "PLANSKIH DOKUMEN"`).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Uredba o jedinstvenoj metodologiji za izradu dokumenata prostornog uređenja (Government) | 63/04 (12. 11. 2004) | `wp-content/uploads/2023/07/Uredba-o-jedinstvenoj-metodologiji-za-izradu-dokumenata-prostornog-uređenja-SNFBiH-br-63-04-50-07-84-10.pdf`: gazette pages of the three acts, 32 pages, three language versions, Latin YU font (`yu_fonts.py`: CC-TimesRoman latin-yu) | **Ingested** (MH-751) as the base text |
| fbih | Uredbe o izmjenama i dopunama (50/07 gives the decree its present title) | 50/07 (25. 7. 2007), 84/10 (15. 12. 2010) | The same PDF | **Applied** (MH-751) |
| fbih | Unofficial consolidated text (the Ministry) | — | `wp-content/uploads/precisceni/Uredba_o_jedinstvenoj_metodologiji_za_izradu_planskih_dokumenata-PT.docx` | Compared, not used |
| fbih | Uredba o sadržaju i nosiocima jedinstvenog informacionog sistema, metodologiji prikupljanja i obradi podataka, te jedinstvenim obrascima na kojima se vode evidencije | 33/07 (21. 5. 2007), 84/10 (15. 12. 2010) | Free on the same page: 33/07 as gazette pages (52 pages, most of them forms), `2023/11/Uredba-jedinstveni-informacioni-sistem-84-10.pdf`, unofficial consolidation `precisceni/Uredba-informacioni-sistem-PT.doc` | **Ingested** in MH-848 (its own section) |
| fbih | Uredba o prostornim standardima, urbanističko-tehničkim uvjetima i normativima za sprečavanje stvaranja arhitektonsko-urbanističkih prepreka … (replaced 10/04) | 48/09, 99/14 (5. 12. 2014) | See "FBiH accessibility decree (MH-847)" below | **Ingested** (MH-847) |

### FBiH accessibility decree (MH-847)

The decree on architectural barriers the cantonal spatial planning and building laws cite. Recipe: `scripts/corpus/fbih_accessibility.py` (edits
`scripts/corpus/amendments/fbih-uredba-o-prostornim-standardima.json`, annex
`scripts/corpus/transcribed/fbih-uredba-o-prostornim-standardima-48-09-prilog.txt`; `--compare` prints the differences from the Ministry's
consolidation). Searched on 2026-12-22: the Ministry's page of decrees (`https://fmpu.gov.ba/legislativa/uredbe/`) and the act lists of
Službene novine FBiH 2009–2026 (`gazette_toc.py --gazette fbih --match PREPREK --match BARIJER --match "PROSTORNIM STANDARD"`): only 99/14.
**The site's list of 48/09 names six acts and not this decree**, so a missing hit in an act list does not prove an act was not published.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Uredba o prostornim standardima, urbanističko-tehničkim uvjetima i normativima za sprječavanje stvaranja arhitektonsko-urbanističkih prepreka za osobe sa umanjenim tjelesnim mogućnostima (Government) | 48/09 (27. 7. 2009) | `wp-content/uploads/2020/08/Uredba-o-prostornim-standardima-…-SNFBiH-br-48-09-compressed.pdf` (the link spells č and ć with combining marks): gazette pages, 130 PDF pages, three language versions (Croatian 1–45, Serbian 46–88, Bosnian 89–130). The fonts have no usable ToUnicode: the text layer is glyph numbers, 29 below the ASCII code, in a Latin YU font; the annexes are page images | **Ingested** (MH-847), Bosnian version |
| fbih | Uredba o izmjenama (fines of čl. 60–63) | 99/14 (5. 12. 2014) | `wp-content/uploads/2021/07/Uredba-o-prostornim-standardima-sprečavanje-…-SNFBiH-99-14.pdf`, plain Unicode | **Applied** (MH-847) |
| fbih | Unofficial consolidated text (the Ministry) | — | `wp-content/uploads/precisceni/Uredba-o-prostornim-standardima-PT.docx`, after the Croatian version | Compared, not used |
| fbih | The decree it replaced | 10/04 | Not looked for | Not in force since 4. 8. 2009 |

### FBiH information system decree (MH-848)

The decree ZDK 17/23 čl. 52 st. (3), BPK čl. 50 st. (3) and SBK čl. 95 st. (3) tell the cantonal and municipal bodies to follow. Recipe:
`scripts/corpus/fbih_information_system.py` (edits `scripts/corpus/amendments/fbih-uredba-o-sadrzaju-i-nosiocima-….json`; `--compare` prints
the differences from the Ministry's consolidation), read on 2026-12-22 from `https://fmpu.gov.ba/legislativa/uredbe/`.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Uredba o sadržaju i nosiocima jedinstvenog informacionog sistema, metodologiji prikupljanja i obradi podataka, te jedinstvenim obrascima na kojima se vode evidencije (Government) | 33/07 (21. 5. 2007) | `wp-content/uploads/2020/07/Uredba-o-sadržaju-i-nosiocima-…-SNFBiH-br-33-07.pdf` (the 'ž' of the file name is z + U+030C): gazette pp. 3193–3244, 52 pages. The text is on six pages: Serbian in the Cyrillic YU font (Times-C) first, then Bosnian and Croatian in the Latin one (CC-TimesRoman). The annexes are page images without a text layer | **Ingested** (MH-848), the Bosnian text; Prilog 1 (pp. 3199–3201) transcribed by hand; Prilog 2 (pp. 3202–3244, the forms) left out |
| fbih | Uredba o izmjenama i dopunama | 84/10 (15. 12. 2010) | `wp-content/uploads/2023/11/Uredba-jedinstveni-informacioni-sistem-84-10.pdf`: gazette pages, same fonts | **Applied** (MH-848) |
| fbih | Unofficial consolidated text (the Ministry) | — | `wp-content/uploads/precisceni/Uredba-informacioni-sistem-PT.doc` | Compared, not used |

Amendment check (MH-848, 2026-12-22): the act lists of Službene novine FBiH 2007–2026 (`gazette_toc.py --gazette fbih --match INFORMACION --match
"OBRASCIMA NA KOJIMA"`) list 33/07 and 84/10 and no later act amending or repealing the decree; issues 2012/072, 2018/090, 2019/059, 2019/061,
2022/004 and 2022/005 list no act and stay unchecked. A decree on the environmental information system (47/22) is a different act.

### FBiH building site and technical properties decrees (MH-912)

The two decrees of the Government of the Federation that the building permit, site documentation and maintenance rules rest on. Recipe:
`scripts/corpus/fbih_building_decrees.py` (edits `scripts/corpus/amendments/fbih-uredba-o-uredjenju-gradilista-….json` and
`fbih-uredba-o-tehnickim-svojstvima-….json`; `--compare` prints the differences from the Ministry's consolidations), read on 2026-12-22 from
`https://fmpu.gov.ba/legislativa/uredbe/`. Paths below are under `wp-content/uploads/`.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Uredba o uređenju gradilišta, obaveznoj dokumentaciji na gradilištu i sudionicima u građenju (Government) | 25a/22 (31. 3. 2022) | `2022/04/Uredba_o_uredjenju_gradilista-25-22.pdf`: gazette pp. 19–71, 53 PDF pages, Bosnian text on pp. 1–14, then Croatian and Serbian; the forms are JPEG2000 images (PDF pp. 15–18) | **Ingested** (MH-912), Bosnian version; Obrazac 1–4 not read and left out |
| fbih | Uredbe o izmjenama (i dopunama) | 42/22 (1. 6. 2022), 93/22 (23. 11. 2022), 33/24 (8. 5. 2024), 59/25 (6. 8. 2025) | `2022/06/Uredba_uredjenje_gradilista-42-22.pdf`, `2022/11/Uredba_o_uredjenju_gradilista_izmjena_93-22.pdf`, `2024/05/Uredba_o_uredjenju_gradilista_izmjena-33-24.pdf`, `2025/08/Uredba-uredjenje-gradilista-59-25.pdf` | **Applied** (MH-912) |
| fbih | The decree it replaced | 48/09 … 101/15 | Not looked for | Not in force since 8. 4. 2022; čl. 80 and 81 keep it for pending cases and earlier authorisations |
| fbih | Uredba o tehničkim svojstvima koje građevine moraju zadovoljavati u pogledu sigurnosti te načinu korištenja i održavanja građevina (Government) | 29/07 (27. 4. 2007) | `2020/07/Uredba-o-tehničkim-svojstvima-…-SNFBiH-br-29-07-51-08-i-99-14.pdf` (the link spells č, š and ž with combining marks): the gazette pages of all three acts, YU fonts | **Ingested** (MH-912), Bosnian version |
| fbih | Uredbe o izmjenama (i dopunama) | 51/08 (20. 8. 2008), 99/14 (5. 12. 2014) | The same PDF | **Applied** (MH-912) |
| fbih | Unofficial consolidated texts (the Ministry) | — | `2025/08/Uredba_uredjenje_gradilista_25a-22_42-22_93-22_33-24_59_25_precisceni_tekst.docx`, `precisceni/Uredba-o-tehnickim-svojstvima-gradjevine-PT.docx` | Compared, not used |

Amendment check (MH-912, 2026-12-22): the act lists of Službene novine FBiH 2007–2026 (`gazette_toc.py --gazette fbih --match GRADILI --match
"TEHNI.KIM SVOJSTVIMA"`) list the acts above and no later act amending or repealing either decree; issues 2012/072, 2018/090, 2019/059, 2019/061,
2022/004 and 2022/005 list no act and stay unchecked. The rulebooks on the technical properties of single building products (e.g. 38/08, 6/09, 49/09) are other acts.

## FBiH Zakon o obrtu i srodnim djelatnostima (MH-754)

Službene novine FBiH 75/21 (22. 9. 2021), `corpus/fbih/zakon-o-obrtu-i-srodnim-djelatnostima-u-federaciji-bosne-i-hercegovine`, built by `scripts/corpus/fbih_crafts.py`. Probed on 2026-12-22.

- **Text used**: the Tax Administration's PDF, `https://www.pufbih.ba/v1/public/upload/zakoni/7f411-zakon-o-obrtu-i-srodnim-djelatnostima-u-fbih-75-21-novi.pdf`
  (from `https://pufbih.ba/api/regulations/public/all`, which lists no amending act; text layer in Unicode, signatures 's. r.').
- **Checked against** the Parliament's adopted text, `https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2021/Zakon-obrt-bos.pdf`
  (the folder answers with a file list): the articles differ in one full stop (čl. 40 st. 1). The Federal Ministry of Development,
  Entrepreneurship and Crafts posts a retyped copy (`https://fmrpo.gov.ba/wp-content/uploads/2025/04/1-Zakon-o-obrtu-i-srodnim-djelatnostima-u-Federaciji-Bosne-i-Hercegovine-1.pdf`)
  with a few slips; `fbih_crafts.py --compare` prints them all.
- **Not available**: the Government's 2021 register links `http://80.65.161.138/bosanski/zakoni/2021/Zakoni/ZAKON%2020.%20o%20obrtu-bos..htm`
  (and `-hrv..htm`), which does not answer; the same path on fbihvlada.gov.ba, which serves other laws of that year, answers 404.
- **Earlier law**: 35/09, 42/11, repealed by čl. 87. The Tax Administration lists it with a consolidated text, naming the amendment
  '14/11', where the 2021 law cites 42/11. Not ingested.
- **Bylaws**: the act lists 2021–2026 (`gazette_toc.py --match OBRT`) show 42/22 (list of crafts), 53/22 (application form; minimal
  conditions), 52/23 (membership fee), 104/24 (elections in the chambers). Not ingested; no act there amends the law.

## Judgment U-22/16 of the Constitutional Court of FBiH: real rights, inheritance, land registers, registration (MH-238)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Presuda Ustavnog suda FBiH U-22/16 (6. 3. 2019): notarial-form provisions of the Zakon o stvarnim pravima, Zakon o nasljeđivanju, Zakon o zemljišnim knjigama and Zakon o registraciji poslovnih subjekata (and čl. 258 st. 2 of the Porodični / Obiteljski zakon, ingested in MH-1251) not in conformity with the FBiH Constitution; applicable for at most six months more | 32/19 (15. 5. 2019) | ustavnisudfbih.ba, `hr/open_page_nw.php?l=hr&pid=592`; the site often does not answer, read in the Internet Archive's copy | **Applied**: the provisions are removed; operative part in each act's `amending_acts.jsonl` |
| fbih | Government bills to carry out U-22/16 (2019; January 2026) | — | parlamentfbih.gov.ba, `Materijali u proceduri_2019/`; fbihvlada.gov.ba, `uploads/documents/` (addresses in the acts' `meta.json`) | Not a source of text: bills, not adopted; they quote the judgment's provisions |

The older rows of these four laws, above, list the gazette numbers before the judgment. The act lists print a judgment of
this court as 'PRESUDU' without the law's name; all archived judgments were matched in MH-1152 (`corpus/MAINTENANCE.md`).

## FBiH building land law (MH-1195)

`corpus/fbih/zakon-o-gradjevinskom-zemljistu-federacije-bosne-i-hercegovine`, built by `scripts/corpus/fbih_building_land.py`. Probed on 2026-12-23.

| Text | Where | Use |
|---|---|---|
| 67/05 (30. 11. 2005), the Parliament's law, 97 articles | the Government's old register, `https://fbihvlada.gov.ba/bosanski/zakoni/2005/zakoni/34bos.htm` (Croatian `34hrv.htm`, not compared) | **the text** |
| 67/05, a copy headed 'Službene novine Federacije BiH, broj 67/05' | Kanton Sarajevo, `https://pb.ks.gov.ba/sites/pb.ks.gov.ba/files/2025-03/zakon-o-gradevinskom-zemljistu-fbih-67-05.pdf` | compared (`--compare`): only 'daljem'/'daljnjem' differs, 6 places |
| Consolidated text '25/2003, 16/2004 - ispravka, 67/2005 i 94/2018 - odluka Ustavnog Suda' | Općina Centar Sarajevo, `https://centar.ba/upload/modules/documents/2024/8916f360fea85d52a3bfdb66fbd76b61.pdf` | compared with the text after the judgment: the same provisions removed, the same words |
| Judgment U-64/17 of 23. 10. 2018, 94/18 (23. 11. 2018) | a legal forum's full copy, `https://www.bih-pravo.org/presuda-ustavnog-suda-fbih-broj-u-64-17-od-23-10-2018-t2394.html` | **applied**; not an official page; operative part in `amending_acts.jsonl` |
| 25/03 (12. 6. 2003), the High Representative's Decision 147/03 | `https://www.ohr.int/decisions/plipdec/doc/fed-construction-land-law-15-may-03-bos.doc` | compared, not ingested: 67/05 replaces it whole and changes words ('regulacioni plan' to 'prostorni plan', čl. 96 st. 1) |

- **Wording before the judgment** (MH-1495): `corpus/fbih/zakon-o-gradjevinskom-zemljistu-federacije-bosne-i-hercegovine-67-05` keeps čl. 63 and 73–75 of
  67/05, taken from Kanton Sarajevo's copy (row 2). On 2026-12-25 the register's pages (row 1) answered an automated request with a browser check; they were not read again.
- **Not read**: the judgment on an official page (ustavnisudfbih.ba does not answer; the Internet Archive has many of the Court's pages,
  `bs/open_page_nw.php?l=bs&pid=N`, U-48/17 is pid 545, but not U-64/17: MH-1152 read them all); the gazette pages of 67/05 and 94/18; the correction 16/04
  (27. 3. 2004, of the translation of Decision 147/03; its text is not on ohr.int's search, and 67/05 came after it).
- **Amendment check**: act lists of Službene novine FBiH 2003–2026 (`gazette_toc.py --gazette fbih`, matches GRAĐEVINSK… ZEMLJ, ZEMLJIŠT, PRESUD): 25/03, 16/04 and 67/05
  only, no amending law and no new law. Judgments are listed without the law's name. Issues
  2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 were not conclusive (no act listed).
- **Bills, not adopted**: a draft of 2019 (`https://parlamentfbih.gov.ba/v2/userfiles/file/Materijali%20u%20proceduri_2019/zakon%20o%20gradjevinskom%20zemljistu%20-%20nacrt%20-%20bos.pdf`; its
  explanation says U-64/17 found the fee for use, the 'trajna renta', contrary to the Constitution) and a proposal of 2021
  (`…/Materijali%20u%20proceduri_2021/Prijedlog-zakona-grad-zemljiste-Federacije-BiH-bos.pdf`).

## FBiH law on the survey and cadastre of real property (MH-1464, MH-1471)

`corpus/fbih/zakon-o-premjeru-i-katastru-nekretnina`, built by `scripts/corpus/fbih_cadastre.py`. Probed on 2026-12-24.
The gazettes of 1984–1990 are whole issues, scanned, on `https://www.sistory.si/media/legacy/publikacije/55001-56000/`
(`corpus/sources/fbih.md`, section on sistory.si). The Federal Administration's page is
`https://www.fgu.com.ba/zakoni-i-pravilnici/` (PDFs under `/fgu-wp/wp-content/uploads/2026/11/`; `jbig2.py` renders the scans).

| Text | File or place | Use |
|---|---|---|
| "Službeni list SRBiH" 22/84 (11. 7. 1984), act 175, pp. 649–667 | sistory.si `55302/SL_SR_BIH_1984-07-11_022.pdf` | **the text**, transcribed |
| 12/87 (20. 5. 1987), act 122, p. 368, Cyrillic | sistory.si `55439/SL_SR_BIH_1987-05-20_012.pdf` | **applied**: fines, čl. 194–197 |
| 26/90 (25. 9. 1990), act 705, p. 764, Cyrillic | sistory.si `55593/SV_SR_BIH_1990-09-25_026.pdf` | **applied**: the same fines |
| 36/90 (22. 11. 1990), act 825, pp. 992–994, Cyrillic | sistory.si `55603/SV_SR_BIH_1990-11-22_036.pdf` | **applied**: everything else |
| 61/22 (3. 8. 2022) | fgu.com.ba, gazette page, text layer; also the Government's register, item 37 of 2022 | **applied** |
| "Službeni list RBiH" 4/93, 13/94 | **not found** (below) | **not applied**: the fines of čl. 194–197 at least |
| 22/84, a reprint | fgu.com.ba `Zakon-o-premjeru-i-katastru-nekretnina-SRBiH.pdf`, scan | first transcription; has typing errors, corrected from the gazette |
| Commentary of 1991 with the law's text | fgu.com.ba `Komentari-zakona.pdf`, scan | used in MH-1464, replaced by the gazettes |
| An advocate's compilation listing 22/84 to 61/22, without 13/94 | advokat-prnjavorac.com | compared only, not a source |

- **What the gazettes changed in the text**: about 47 places of 22/84 (čl. 163 st. 2 'nije podnijet', not 'bude podnesen');
  čl. 62 st. 3 and 65 st. 1 keep the Administration's old name (36/90 čl. 31 does not list them); čl. 87 keeps the number
  7; čl. 97 item 5 'privremeno pravo korišćenja'; čl. 118 'br. 38/78 i 4/89'. In čl. 29, 207 and 211, where the commentary
  was not followed, no law of 1987 or 1990 changes the words of 22/84.
- **Search for 4/93 and 13/94 (MH-1471)**. No copy found in:
  - fgu.com.ba: all PDFs linked on the laws page (its Wayback listing gave a service error);
  - sistory.si: the issues seen end in 1990; its own search page is closed to automated requests, so only a web search of the site;
  - Internet Archive: 12 issues of the SRBiH gazette, none of RBiH;
  - sluzbenilist.ba (publisher): home page, registers of published gazettes (seen back to 2012), first 600 files of its Wayback listing;
  - Archive of FBiH (arhivfbih.gov.ba, 'Službena glasila'): lists "Službeni list SR BiH" 1994–1997 and the Službene novine
    FBiH, on paper only: **may hold 13/94**;
  - Archive of BiH: home page only (Wayback listing: service error); National and University Library: the collection menu of
    kolekcije.nub.ba shows no gazettes (its search was not used), digital.nub.ba does not answer;
  - fmeri.gov.ba and zavidovici.ba post single pages of the RBiH gazette (39/93; 6/92, 8/93), not these;
  - FAOLEX (bih145408) is a commercial database's copy, not used; Google Books has 1993–1996 without a readable text;
    Scribd has 44 and 49/1990; the catalogues of the University of Chicago and Stanford list the SRBiH gazette in print.
  - Lead, not verified: other sources cite 13/94 as the law confirming decrees with the force of law (9. 6. 1994), so
    it may only confirm 4/93. The pages are for a library or the Archive of FBiH.
- **Also in these issues**: 12/87 (act 121) and 26/90 (act 706) amend the Zakon o premjeru i katastru zemljišta (MH-1470).
- **Amendment check**: act lists of Službene novine FBiH 1994–2026 (matches KATAST, PREMJER, GEODETSK): 61/22 only; the
  Government still publishes yearly plans for establishing the cadastre (20/26). A new law is a draft (14. 1. 2026).
- The Zakon o premjeru i katastru zemljišta, which governs the land cadastre where no real property cadastre is
  established, is the next section.

## FBiH law on the survey and cadastre of land (MH-1470, MH-1477)

`corpus/fbih/zakon-o-premjeru-i-katastru-zemljista`, built by `scripts/corpus/fbih_land_cadastre.py`. Probed on
2026-12-24; same site and folder as the section above.

| Text | File or place | Use |
|---|---|---|
| "Službeni list SRBiH" 14/78, as adopted | `Zakon-o-premjeru-i-katastru-zemljista.pdf`, scan with a poor OCR layer | **the text**, transcribed |
| 61/22 (3. 8. 2022, item 1430) | `Zakon-o-dopunama-zakona-o-premjeru-i-katastru-zemljista.pdf`, gazette page, text layer; also the Government's register, item 36 of 2022 | **applied** |
| "Službeni list SRBiH" 12/87 (20. 5. 1987), act 121, p. 368; 26/90 (25. 9. 1990), act 706, p. 764; Cyrillic | the sistory.si files of the section above, PDF pages 12 and 4 | **applied** (MH-1477): fines, čl. 92–93 |
| "Službeni list RBiH" 4/93, 13/94 | not found (search: section above): not among the PDFs of the Administration's page, nor in the first 60 matching addresses of its archived site (Wayback Machine), nor by web search; act texts on sluzbenilist.ba need a subscription | **not applied**: the fines of čl. 92–93 at least |
| An advocate's compilation listing 14/78 to 61/22 | advokat-prnjavorac.com | compared only, not a source |

- **The gazette of 14/78 was not found (MH-1477)**, so the reprint is not compared with it. On sistory.si a file's address needs
  its id and the issue's date, and neither is known: web searches of the site gave issues of 1965–1971, 1984 and 1987–1990, none
  of 1978, and the site's publication pages answer automated requests with a challenge (not worked around). Lead: 1970 no. N is
  54654+N (nos. 9 and 32) and 1984 no. N is 55280+N, so 1978 should lie near 55000–55050. A person can open the
  site's list of issues in a browser and take the file's address from there. A bibliography (Geodetski glasnik 23) cites the
  law as 14/78, p. 516 (seen in a search result only).
