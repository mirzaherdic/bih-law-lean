# Sources: Brčko District

Records of the sources of particular acts of Brčko District (`brcko`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts, moved unchanged from `corpus/SOURCES.md` by MH-642. A section that covered several legal orders is split by legal order under the same heading, with its table header repeated; its blocks that concern several legal orders (a sweep's lead paragraph) are in `corpus/sources/several.md`. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it. Words such as 'above', 'below', 'next section' or 'the RS table' refer to the order of the old single file: look the section up in that index.

## Administrative procedure bylaws (MH-58)

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| Brčko ZUP čl. 210a st. 5 | Poslovnik o radu Apelacione komisije (Mayor, on the Commission president's proposal) | Not found | **Not available**: the Assembly register (skupstinabd.ba) holds laws and Assembly decisions only, the Government's site (bdcentral.net, which publishes Službeni glasnik Brčko distrikta) is unreachable, and its archived pages (Wayback, 2011–2012 'Apelaciona komisija' page) link no Poslovnik |
| Brčko ZUP čl. 278 st. 1–2 | Reporting decision (Mayor) and forms (head of the Department for professional and administrative affairs) | Not found | **Not available**, as above |

## Law on obligations (MH-2320)

Read on 2026-12-26; built by `scripts/corpus/rs_brcko_obligations.py --only brcko`. The Assembly's register has no law on obligations (MH-2299).

| Text | Source | SHA-256 | Use |
|---|---|---|---|
| SFRJ law to 57/89 with SRJ 31/93, ekavian | Anti-Corruption Council of the Government of Serbia: `http://www.antikorupcija-savet.gov.rs/Storage/Global/Documents/zakoni_pdf/Zakon%20o%20obligacionim%20odnosima.pdf` | `6bb8b53ddf74b3c6e8cb865c7297ca8c8dc43c022276e2f5c33f45c44b1ee635` | **the base text**, without the articles 31/93 reworded |
| Supervisory Order of 4. 8. 2006 and its two addenda | `https://www.ohr.int/supervisory-order-abolishing-entity-legislation-within-brcko-district-and-declaring-the-inter-entity-boundary-line-to-be-of-no-further-legal-significance-within-the-district/` | page | which law applies: par. 1, 2, 5(a) and the Annex |
| Decisions of the District's courts, a lawyer's collection | `https://advokat-prnjavorac.com/Brcko-distrikt-sudska-praksa.html`, `https://advokat-prnjavorac.com/sudska-praksa-Brcko-distrikt-BiH.html` | page | they cite the law by its SFRJ gazettes alone |

- **Which text applies is an inference**: entity laws ended (par. 1), this law is not in the Annex, SFRJ laws are left open (par. 5(a)), and the courts cite Službeni list SFRJ 29/78, 39/85, 45/89, 57/89. No act that says it in terms was found.
- **Not found**: a copy of the law to 57/89 without later amendments, so the articles SRJ 31/93 reworded are missing (`meta.json`, `excerpt`).

## Labour bylaws (MH-68, MH-257)

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| Brčko Zakon o radu čl. 81 st. 4 (and čl. 83 st. 6) | Podzakonski akt on half-time work with a child who needs extra care (Government of Brčko District, on a proposal of the Department of Health) | Not found | **Not available** (MH-257): the Assembly register (skupstinabd.ba) holds laws and Assembly session decisions, not this government bylaw; bdcentral.net, which publishes Službeni glasnik Brčko distrikta, does not answer from the runner. No official text found |
| Brčko Zakon o radu čl. 165 st. 3 | Propis o radnoj knjižici (head of the Department for the public register) | A non-official index cites Službeni glasnik Brčko distrikta 7/11 (13 May 2011) and 38/13 for a Pravilnik o radnoj knjižici adopted by the Mayor under an earlier labour law. euprava.bdcentral.net names that pravilnik as the basis for issuing work booklets and does not publish it | **Not available**: the index was not used as a text. The gazette site does not answer, and the Assembly's decision register does not hold this departmental pravilnik |

## Tax laws (MH-73)

| Legal order | Act | Source | Status |
|---|---|---|---|
| Brčko | Zakon o Poreznoj upravi (11/20) | Assembly register | **Ingested** |
| Brčko | Zakon o porezu na dobit (17/22 prečišćeni tekst, 38/22) | Assembly register | **Ingested**, 38/22 applied |
| Brčko | Zakon o porezu na dohodak (60/10 … 5/25) | Assembly register: unofficial consolidated version to 24/20, amending acts 21/22, 45/22, 5/25 | **Ingested**, three acts applied |

## Tax bylaws (MH-74)

| Legal order | Bylaw (law it implements) | Source | Status |
|---|---|---|---|
| Brčko | Pravilnik o primjeni Zakona o porezu na dobit and its amendments; an amendment of the income tax rulebook (Department of Finance, 2014) | bdcentral.net (does not answer); Wayback captures of 2015 (`direkcija-za-finansije-pravilnici/doc_download/558-…`, `1280-…`, `4725-…`, `3899-…`) | **Not yet**: the captures predate the 2020–2025 amendments of both laws, so whether they are still in force is not known; the Assembly register holds laws only (follow-up); MH-298, 2026-12-15: bdcentral.net still does not answer (no DNS answer from the runner), a web search found no official copy (only paid databases, which hold the laws), so nothing was ingested |

## Company laws (MH-79)

| Legal order | Act | Source | Status |
|---|---|---|---|
| brcko | Zakon o preduzećima Brčko distrikta BiH (49/11 consolidated, 11/20) | Assembly register, folder 'Zakon o preduzec-ima Brc--ko Distrikta BiH': the official consolidated text 49/11 and every amending act since 11/01 | **Ingested**, 11/20 applied |
| brcko | Zakon o registraciji poslovnih subjekata u Brčko distriktu BiH (11/20) | Assembly register, folder 'Zakon o registraciji poslovnih subjekata' | **Ingested** |

## Public procurement laws (MH-110)

| Legal order | Act | Source | Status |
|---|---|---|---|
| brcko | Zakon o koncesijama u Brčko distriktu Bosne i Hercegovine (39/25) | Assembly register, folder 'Zakon o koncesijama' (`brcko_page('Zakon o koncesijama')`): it holds only the new law adopted on 29. 10. 2025 (file '01B39-25 …', PDF with a text layer), which repeals the Zakon o koncesijama Brčko distrikta BiH 41/06, 19/07, 02/08 (čl. 66 st. 2); the old law is not in the register (an unofficial integral text exists on a law firm's site, not used) | **Ingested** (MH-306): 39/25 as adopted; no amending act |

## Concession bylaws (MH-307)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| brcko | Pravilnik under čl. 5 st. 4 (Government) and Pravilnik o registru ugovora o koncesijama (Direkcija za finansije, čl. 59 st. 8) | Službeni glasnik Brčko distrikta (if adopted; due by spring 2026) | The Assembly register holds laws only; bdcentral.net, which publishes the gazette, did not answer from the runner (2026-12-15) | Not ingested: no source reachable (MH-307, MH-308) |

## Concession bylaws (MH-308)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| brcko | Pravilnik (Government, čl. 5 st. 4, 65 st. 2) and Pravilnik o registru ugovora o koncesijama (Direkcija za finansije, čl. 59 st. 8) of the Zakon o koncesijama 39/25 | Službeni glasnik Brčko distrikta (if adopted) | bdcentral.net, which publishes the gazette, does not answer from the runner (2026-12-15); the Assembly's register holds laws only; no copy found by web search | Not ingested: no source reachable |

## Banking and AML laws (MH-117)

| Legal order | Act | Source | Status |
|---|---|---|---|
| brcko | Zakon o bankama u Brčko distriktu Bosne i Hercegovine (5/03, 19/07, 3/22) | Assembly register, folder 'Zakon o bankama Brc--ko Distrikta BiH': PDFs of 5/03, 19/07 and 3/22 (text layer); 5/03 repealed the Zakon o bankama Brčko distrikta of 2000 (also in Službeni glasnik BiH 28/00) | **Ingested**, 19/07 and 3/22 applied (11 edits) |
| brcko | Zakon o sprečavanju pranja novca u Brčko distriktu Bosne i Hercegovine (14/03) | Assembly register, folder 'Zakon o sprec--avanju pranja novca': one PDF, '000 14-03 Zakon o sprec--avanju pranja novca.pdf' (adopted 10 July 2003, broj 0-02-022-212/03), printed with **Win2PDF**: its č, ć, đ, š, ž, Č are drawn as outlines, so the text layer drops them. `scripts/corpus/win2pdf.py` reads it since MH-320 (bold š, ž, Ć, the bold č drawn like a regular Č, and the en dash added); all 31 articles read with no unread glyph outside the Assembly's stamp. **Repealed**: the state Zakon o sprečavanju pranja novca (Službeni glasnik BiH 29/04, published 28. 6. 2004 per its act list; in force six months after publication, čl. 42) čl. 43: 'Danom stupanja na snagu ovog zakona prestaje važiti Zakon o sprečavanju pranja novca u Federaciji Bosne i Hercegovine ("Službene novine Federacije BiH", broj 8/00), Zakon o sprečavanju pranja novca u Republici Srpskoj ("Službeni glasnik Republike Srpske", broj 52/01) i Zakon o sprečavanju pranja novca ("Službeni glasnik Distrikta Brčko Bosne i Hercegovine", broj 14/03).' Read in the Bosnian edition posted by the Prosecutor's Office of BiH (tuzilastvobih.gov.ba, `/files/docs/zakoni/zakon_o_sprecavanju_pranja_novca_29_04_-_bos.pdf`; the English edition `…_29_04_-_eng.pdf` cites the Brčko law as 'No. 13/03'); Službeni glasnik BiH of 2004 has no free act text. The later state laws (47/14, now 13/24) bind the whole country. Nothing else read ends it: the Assembly's 'Odluke' register 2006–2024 (2025 and 2026 list no file) holds no decision on it, no Brčko law in `corpus/` names it, and the register still lists the folder | **Not ingested** (MH-320): no longer in force since the end of 2004 (repealed acts are not ingested); the text can be read with `win2pdf.py` if it is ever needed |

## Banking and AML bylaws (MH-118)

- **Brčko**: none. The Brčko Zakon o bankama leaves licensing and supervision to the entity banking agencies (čl. 2, 9) and the
  Central Bank (čl. 7, 11); no Brčko banking or AML bylaw was found.

## Health insurance laws (MH-123)

| Legal order | Act | Source | Status |
|---|---|---|---|
| brcko | Zakon o zdravstvenom osiguranju Brčko distrikta Bosne i Hercegovine (19/20 prečišćeni tekst, 14/24) | Assembly register, folder 'Zakon o zdravstvenom osiguranju Brc--ko Distrikta BiH': the official consolidated text 19/20 ('precisceni tekst 07B19-20 …', of the 2002 law, cited there as '01/03', and 7/02, 19/07, 2/08, 34/08, 34/19) and 14/24 ('08B14 -24 …'), text layer with proper Unicode | **Ingested**, 14/24 applied (4 edits) |
| brcko | Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine (5/23 prečišćeni tekst, 7/23, 31/24, 38/26) | Assembly register, folder 'Zakon o zdravstvenoj zas--titi Brc--ko Distrikta BiH': the official consolidated text 5/23 (of 38/11 … 16/20) and 7/23, 31/24, 38/26 (adopted 2 December 2026); also the earlier consolidated text 52/18 and 50/18, 34/19, 16/20, which 5/23 includes. Some article titles are on the line of the first paragraph in the text layer ('(Izjava) Direktor …') | **Ingested**, 7/23, 31/24, 38/26 applied (16 edits) |

## Health insurance bylaws (MH-124)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| brcko | Bylaws of the Zakon o zdravstvenom osiguranju Brčko distrikta (Government and Fund) | Službeni glasnik Brčko distrikta | bdcentral.net, which publishes the gazette, does not answer from the runner (2026-12-16, as in MH-257, MH-308); the Assembly register holds laws; no site of the Brčko Health Insurance Fund resolves (`fzobd.ba`, `fzo-bd.ba`) | Not available |

## Health insurance bylaws, part 2 (MH-395)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| brcko | Bylaws of the Zakon o zdravstvenom osiguranju Brčko distrikta | Službeni glasnik Brčko distrikta | bdcentral.net timed out again (https) and gave 'no route to host' (http), 2026-12-16 | Not available |

## Property and inheritance laws (MH-135)

| Legal order | Act | Source | Status |
|---|---|---|---|
| brcko | Zakon o vlasništvu i drugim stvarnim pravima (8/24 prečišćeni tekst) | Assembly register, folder 'Zakon o vlasnis--tvu i dr.stvarnim pravima': the official consolidated text 8/24 ('003 8-24 …', of 11/01, 8/03, 40/04, 19/07, 26/21, 44/22; established 7 February 2024), and the base law and five amending acts; clean text layer | **Ingested** (official consolidated text, nothing later in the folder) |
| brcko | Zakon o nasljeđivanju Brčko distrikta BiH (36/17) | Assembly register, folder 'Zakon o nasljedjivanju Brc--ko distrikta BiH' ('001 36-17 …'); clean text layer, the Assembly's letterhead repeated on page 2, four article titles on the line of the text | **Ingested** (no amending act in the folder) |
| brcko | Zakon o registru zemljišta i prava na zemljištu (11/01, 1/03, 14/03, 19/07, 2/08) | Assembly register, folder 'Zakon o registru zemljis--ta i prava na zemljis--tu' ('000 11-01 …', '000 1-03 …', '000 14-03 …', '000 19-07 …', '000 2-08 …'; the folder's Croatian and Serbian pages hold the same five acts). No consolidated text. 11/01 and 14/03 are **Win2PDF** files: 14/03 in the font `win2pdf.py` already read, 11/01 in **Courier**, whose caron and acute accent have the same point counts (told apart by the accent's shape; second table in `win2pdf.py`, MH-392). 1/03 (Distiller), 19/07 and 2/08 (wPDF, 'clicktoconvert' watermark) have text layers; 19/07 and 2/08 print no number, date or signature, and 14/03 has no article on entry into force | **Ingested** (MH-392): 11/01 with the four acts applied (29 edits); čl. 161–224 emptied as repealed by 2/12 čl. 90 (`meta.json` `repealed`) |
| brcko | Zakon o premjeru i katastru nekretnina u Brčko distriktu BiH (2/12, 31/13, 37/15, 48/18, 19/23; Appellate Court judgment 7/24 on 19/23 čl. 1) | Assembly register, folder 'Zakon o premjeru i katastru nekretnina u Brc--ko distriktu BiH'; text layers | **Not ingested** (MH-392): it governs geodetic work, the cadastre and licensed surveyors (čl. 1), not the registration of rights; its čl. 90 repeals čl. 161–224 of the land register law from 1. 7. 2012 (čl. 91), which is applied there. Belongs to a cadastre or spatial-planning sweep if one is planned |
| brcko | Zakon o upisu stvarnih prava na nekretninama u vlasništvu Brčko distrikta BiH (26/04) | Assembly register, folder 'Zakon o upisu stvarnih prava' ('000 26-04 …'); text layer | **Ingested** (MH-392); no amending act in the folder |

## Property and inheritance bylaws (MH-136)

- **Brčko District**: the Judicial Commission of Brčko District (Pravosudna komisija) lists its bylaws on the judicial portal
  (`https://pkbd.pravosudje.ba/vstvfo/B/683/kategorije-vijesti/117642/117827/117828`; the page is a Next.js app whose data is in
  the `__NEXT_DATA__` script: 30 entries in December 2026). The three acts under the Inheritance Act (čl. 128 st. 2, čl. 272
  st. 1, čl. 275) are not on that list but are downloads of the same portal (`https://portalfo1.pravosudje.ba/vstvfo-api/
  vijest/download/78974`–`78976` Latin, `78980`–`78982` Cyrillic), the texts as adopted and signed, not gazette pages. The
  Zakon o vlasništvu i drugim stvarnim pravima calls for no bylaw; the zemljišnoknjižni poslovnik of the Zakon o registru
  zemljišta i prava na zemljištu (čl. 262 st. 1) was not found (filed as MH-419). Službeni glasnik Brčko distrikta BiH has
  no free act lists, and bdcentral.net does not answer from the runner.

| Legal order | Act | Source | Status |
|---|---|---|---|
| brcko | Pravilnik o načinu vođenja Registra testamenata i drugih nasljednopravnih poslova u Brčko distriktu BiH (13/18) | judicial portal, download 78974 | **Ingested** (38 articles) |
| brcko | Pravilnik o visini nagrade i naknade troškova notara kao povjerenika suda u ostavinskom postupku (2018; gazette number not found) | judicial portal, download 78975 | **Ingested** (13 articles) |
| brcko | Uputstvo o primjeni Pravilnika o načinu vođenja Registra testamenata … (2018; gazette number not found) | judicial portal, download 78976 | **Ingested** (55 points as articles); forms not in the PDF |

## Family law (MH-2319)

`corpus/brcko/porodicni-zakon-brcko-distrikta-bosne-i-hercegovine`, built by `scripts/corpus/brcko_family.py` from the Assembly's register
(`skupstinabd.ba/3-zakon/ba/`, address in `meta.json`). Read on 2026-12-26.

- The law's folder holds only 23/07 as adopted: a Bosnian and a Serbian PDF; the Croatian page lists none. No amendment, no consolidated text.
- **Not read**: the gazette page, so the day of publication is not known.

## Property and inheritance bylaws, part 2 (MH-419)

- **Brčko District**: the zemljišnoknjižni poslovnik (Zakon o registru zemljišta i prava na zemljištu čl. 262 st. 1) is not
  on the Judicial Commission's lists (all categories of `pkbd.pravosudje.ba`), nor on the Basic Court's land register pages
  (forms and information only); the portal's download ids are shared by all judicial portals, so neighbouring ids
  (78950–79010) hold unrelated documents; the gazette site `sg.skupstinabd.ba` needs a login. Not found.

| Legal order | Act | Source | Status |
|---|---|---|---|
| brcko | zemljišnoknjižni poslovnik (Zakon o registru zemljišta čl. 262 st. 1) | — | **Not found** |

## Pension and disability insurance laws (MH-129)

**Brčko District has no pension and disability insurance law**: the Assembly's register lists none (folders matching
'penz', 'invalid', 'mirov', 'osigur': health insurance, insurance business, disabled persons' employment, veterans' rights
only). The entity laws name Brčko District in some provisions (FBiH čl. 82 st. 2–3 and čl. 147 st. 1 as amended by 6/26; RS
čl. 19 as replaced by 103/15 čl. 2, voluntary insurance of residents of the Republic or of Brčko District).

| Legal order | Act | Source | Status |
|---|---|---|---|
| brcko | — | — | No pension and disability insurance law (see above) |

## Education bylaws (MH-143)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| brcko | Bylaws of the Zakon o obrazovanju u osnovnim i srednjim školama and of the Zakon o visokom obrazovanju (Government, Odjeljenje za obrazovanje) | Službeni glasnik Brčko distrikta | bdcentral.net, which publishes the gazette, does not answer from the runner (2026-12-16); the Assembly's register holds laws only; web searches found no copy on an official site | **Not available** |

## Preschool and adult education laws (MH-418)

| Legal order | Act | Source | Status |
|---|---|---|---|
| brcko | Zakon o obrazovanju odraslih u Brčko distriktu Bosne i Hercegovine (50/18) | Assembly register, folder 'Zakon o obrazovanju odraslih' (`001 50-18 Zakon o obrazovanju odraslih B.pdf`), the only file | **Ingested** (MH-418) |
| brcko | Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine (13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25) | Assembly register, folder 'Zakon o preds--kolskom odgoju i obrazovanju': the original 13/07, each amending act, and an unofficial consolidated version of 2022 ('Neslužbena prečišćena verzija', to 13/21; footnote numbers and quotation marks of amended text run into the text, some paragraph numbers skip: čl. 18, 24, 31) | **Ingested** (MH-424) as a hand consolidation: 13/07 with all ten amending acts applied (`scripts/corpus/education.py`, every inserted text checked against its amending act; 13/22 čl. 1 as one edit per occurrence). The unofficial version is a re-edited Serbian-variant text and was read only for comparison. No gazette page checked: bdcentral.net does not answer from the runner |

## Education bylaws, part 2 (MH-420)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| brcko | Education bylaws | — | bdcentral.net retried 2026-12-16: connection timed out (https and http) | **Not available** |

## Statute, Amendment I (MH-1153)

| Legal order | Act | Source | Status |
|---|---|---|---|
| brcko | Amandman I na Statut Brčko distrikta Bosne i Hercegovine (No. 01-02-1735-K/26, 16 December 2026; Službeni glasnik Brčko distrikta BiH 40/26) | Assembly, Važni dokumenti: `/images/dokumenti/ba/1735._Amandman_I_na_Statut_Brcko_distrikta_Bosne_i_Hercegovine_BOS.pdf` (Bosnian, one page, text layer, file of 18 December 2026); Croatian `/images/dokumenti/hr/…_H.pdf`, read to compare. `amandman1.pdf` on the same page is listed under the Constitution of BiH (its Amendment I; not opened) | **Applied** to čl. 41 st. 2 (`scripts/corpus/constitutions.py`). The gazette number is the page's label ('40-26'); the issue itself and its day were not read (bdcentral.net: connection timed out, 2026-12-24) |

The Assembly's server refused some connections on 2026-12-24: fetch one file at a time and retry after a few seconds.

## Decrees on state aid (MH-2207)

The Government of Brčko District is one of the bodies that carry out the state Zakon o sistemu državne pomoći u BiH (čl. 4). **No act of the District under that law was found** (2026-12-26):

| Where | What was read | Result |
|---|---|---|
| Assembly, register of decisions (`skupstinabd.ba/ba/ing-registar.html?id=/Odluke`, a folder per year, `…&id=/Odluke/2014`) | the file names of all folders, 2006 to 2026 (3,890 files), for 'držav… pomoć', 'potpora', 'de minimis', 'male vrijednosti', 'subvencije', 'podsticaj' | None on state aid. Yearly programmes subsidising interest on loans (2010 to 2014) are aid schemes, not rules on it; not ingested |
| Assembly, register of laws (`zakon.html`) | the names of its folders | None on state aid; the Zakon o podsticaju u privredi Brčko distrikta is the nearest |
| State Aid Council, page of decrees (`szdp.gov.ba/Content/Read/1056`, Wayback) | all links | Decrees of the Federation and Republika Srpska only |
| Government (bdcentral.net), which publishes Službeni glasnik Brčko distrikta | not reachable from the runner | **Not searched**: a decree would be the Government's act, so the gap stays open |

The search went by file names; some name no subject ('Zaključak'). Files are not opened.

## Misdemeanour law (MH-98)

`corpus/brcko/zakon-o-prekrsajima-brcko-distrikta-bih`, built by `scripts/corpus/brcko_misdemeanours.py`. Read on 2026-12-26.

| Act | Gazette | Text used |
|---|---|---|
| Zakon o prekršajima Brčko distrikta BiH | 24/07 | Assembly register, folder `Zakon o prekrs--ajima Brc--ko Distrikta BiH`, Bosnian PDF |
| ispravke tehničke greške | 6/12, 11/12 | same folder; Croatian and Serbian editions only, no edit |
| izmjene i dopune; izmjena | 29/16, 6/22 | same folder |

The folder holds no later act and no consolidated text. The District's gazette has no free act lists to check it against.

## Criminal procedure and execution of sanctions (MH-92)

- **Zakon o krivičnom postupku Brčko distrikta BiH**, 33/13 (official consolidated text), 27/14, 3/19, 16/20. **Ingested** from the Assembly's
  register of laws (its file name says 34/13), compared with the Prosecutor's Office of BiH's copies (`tuzilastvobih.gov.ba/files/docs/Zakon_o_krivicnom_postupku_BDBiH_precisceni_tekst_33_13_bos.pdf` and others).
- **Zakon o izvršenju krivičnih sankcija, pritvora i drugih mjera u Brčko distriktu BiH**, 31/11. **Ingested** from the Assembly's register; no second copy found.
- **Amendments**: the register lists no others (read 2026-12-25). The gazette itself (bdcentral.net) was not reachable.
- Recipe: `scripts/corpus/criminal_procedure_laws.py`. The bylaws under both laws were not looked for.

## Civil procedure and enforcement laws (MH-85)

Built by `scripts/corpus/civil_procedure.py` from the Assembly's register (`skupstinabd.ba/3-zakon/ba/`, addresses in `meta.json`). Read on 2026-12-26.

| Act, gazette | File in the register | SHA-256 |
|---|---|---|
| Zakon o parničnom postupku, 28/18 | folder 'Zakon o parnic--nom postupku Brc--ko Distrikta BiH', '000 28-18 …' | `d0abb60cce2a397394b7c80b10d7f0df1b2c48de2c26115f3a68ac4253703be6` |
| 6/21 | the same folder, '04B6-21 …' | `3a8e6f6769076ee98888973e80d3c94028f39c4a9790ff7e4446ca790040fe43` |
| Zakon o izvršnom postupku, consolidated text 29/26 | folder 'Zakon o izvrs--nom postupku Brc--ko Distrikta BiH', '004B29-26 …' | `a508b70f47bee946c421f3d538b53f0f59b27fcb091b4a6d9dd3a7c1c64defe6` |
| Constitutional Court of BiH U-24/25 (Službeni glasnik BiH 39/26), čl. 75 | the same folder, '003B Odluka Ustavnog suda …' | `56686089727fadeb534132bb57a4b8b97f52727224a14bbea55f0ddcdf2bc63e` |

- **Also in the register**: the enforcement law as adopted (39/13) with 47/17, 2/21 and 19/26, and the earlier civil procedure law (8/09, 52/10, 27/14), which still governs cases begun
  before 28/18 (its čl. 458, 462). Not ingested.
- **Čl. 155 and 157 of the enforcement law** read word for word as in 39/13; 47/17 and 2/21 do not touch them (read for BIH-3892, MH-2615, 27. 12. 2026). The register's page then listed no file for 19/26, so that act was not read.
- **Not read**: the gazette pages, so the dates of publication of 28/18 and 6/21 are not known.

## Bankruptcy and liquidation laws (MH-2321)

Built by `scripts/corpus/insolvency.py` from the Assembly's register (`skupstinabd.ba/3-zakon/ba/`, addresses in `meta.json`). Read on 2026-12-26.

| Act, gazette | File in the register | SHA-256 |
|---|---|---|
| Zakon o stečaju, consolidated text 18/25 | folder 'Zakon o stec--aju', '05B18-25 …' | `1eb7e8b7ba1010a83cc859bf262d882a4f396b479ae74e940d885aba45c6c60f` |
| the law as adopted, 16/19 (comparison only) | the same folder, '001 16-19 …' | `80f97adf93bb8b6c0ee9ad328afb6375091538ad571b7a761ba258ec127b0fc5` |
| Zakon o likvidacionom postupku, 16/19 | folder 'Zakon o likvidacionom postupku', '001 16-19 …' | `37b93b17985dab79703270eca009d7c984d53696d4fa33b8e44ca3f85c770350` |

- **Also in the register**: the changes 29/20, 16/22 and 13/25 of the bankruptcy law. The consolidated text differs from 16/19 only by them and the final article.
- **Not read**: the gazette pages. Not ingested: the repealed Zakon o stečaju, prinudnom poravnanju i likvidaciji (1/02), which governs procedures begun under it.

## Criminal code and juvenile justice law (MH-2315)

Built by `scripts/corpus/brcko_criminal.py` from the Assembly's register (`skupstinabd.ba/3-zakon/ba/`, addresses in `meta.json`). Read on 2026-12-26.

| Act, gazette | File in the register | Use |
|---|---|---|
| Krivični zakon, consolidated text 19/20 (10/03, 6/05, 21/10, 9/13, 26/16, 13/17, 50/18) | folder `Krivic--ni zakon Brc--ko Distrikta BiH`, '05B19-20 …' | the text; PDF with a text layer |
| Zakon o dopuni 3/24; Zakon o izmjenama i dopunama 14/24 | the same folder, '06B3-24 …', '07B14-24 …' | applied: 83 edits, `scripts/corpus/amendments/brcko-krivicni-zakon-brcko-distrikta-bosne-i-hercegovine.json` |
| Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku, 44/11 | folder `Zakon o zas--titi i postupanju sa djecom …`, '000 44-11 …' | the text; the only file in the folder |

- **Comparison**: 44/11 has the same words as the copy on the courts' portal (`portalfo1.pravosudje.ba/vijest/download/22227`). The criminal code was not compared with a second copy.
- **Not read**: the gazette pages; the District's gazette has no free act lists, so days of publication are not known and an act the register lacks cannot be excluded.
- **Also in the register**: 10/03 and its amendments to 50/18, all in the consolidated text. Not ingested.

## Administrative disputes (MH-2316)

`corpus/brcko/zakon-o-upravnim-sporovima-brcko-distrikta-bosne-i-hercegovine` (MH-254, `scripts/corpus/brcko_zus.py`): on 2026-12-26 the register's folder still held only 4/00 and 1/01. The District's gazette has no free act lists to check it against.

## Non-contentious procedure (MH-2324)

`corpus/brcko/zakon-o-vanparnicnom-postupku-brcko-distrikta-bosne-i-hercegovine`, built by `scripts/corpus/noncontentious.py`. Read on 2026-12-26.

| Gazette | File in the Assembly's register | SHA-256 |
|---|---|---|
| 5/01 | folder 'Zakon o vanparnic--nom postupku Brc--ko Distrikta BiH', '01B05-01 …' | `71eb634f8cffe6797a95a91106b77ebd06fd25735e7ebda01847f5b92076585c` |
| 36/17 | the same folder, '02B36-17 …' | `c459c2a997dcf377719fc52f27bf9f58fb03082cb94e98922575547f9414b31f` |

- The folder holds these two files only. The end of čl. 88–141 is in čl. 279 of the District's inheritance law, a different act of the same gazette 36/17.
- **Not read**: the gazette pages, so the dates of publication are not known; decisions of the Constitutional Court of BiH on this law.

## Courts and review of legal acts (MH-2318)

Built by `scripts/corpus/courts_rs_brcko.py` from the Assembly's register (`skupstinabd.ba/3-zakon/ba/`, addresses in `meta.json`). Read on 2026-12-26.

| Act | Gazette | File |
|---|---|---|
| Zakon o sudovima Brčko distrikta BiH | 18/20, official consolidated text | '05B18-20 …' |
| Zakon o postupku ocjene usklađenosti pravnih akata Brčko Distrikta BiH | 20/10 | '000 20-10 … - Nalog Supervizora' |

The register's folder 'Osnovni tekst zakona sa izmjenama' also holds 19/07, its correction 20/07, 39/09 and 31/11, which the consolidated text covers. Read in MH-2439 (2026-12-27): 39/09 (Supervisor's order)
replaced čl. 6 and 23 and struck 'ustavnosti,' in čl. 21 st. 3; 31/11 replaced čl. 38 st. 1 and čl. 42; 20/07 corrects numbers in the Serbian and Croatian editions of čl. 43. All else is of 19/07. The register lists nothing later for either act. The gazette has no free act lists to
check it against, and its pages were not read.

## Strike and safety at work (MH-2325)

Built by `scripts/corpus/labour_rs_brcko.py` from the Assembly's register (`skupstinabd.ba/3-zakon/ba/`, addresses in `meta.json`). Read on 2026-12-26.

| Act, gazette | File in the register | SHA-256 |
|---|---|---|
| Zakon o štrajku, 3/06 | folder 'Zakon o s--trajku', '000 03-06 …' | `8f5e3f2495a71ab0bbe36451d560c62ea2d2ef5d7b4a26729207abe6197a1a9c` |
| Zakon o sigurnosti i zaštiti zdravlja radnika na radu, 20/13 | folder 'Zakon o sigurnosti i zas--titi zdravlja radnika na radu', '000 20-13 …' | `f12b172630cb8ca6ee014a71aafcac17292e284d16db0551c44a2d7073949db1` |
| 7/21 | the same folder, '001B07-21 …' | `7436ab7b8ef3eee78daadbf16a1cbe75d82c586c5de028f6c89061d54a5010bb` |

- **Amendment check**: the folders hold nothing else. The gazette pages were not read, so the dates of publication are not known.

## Law on free access to information (MH-2331)

`corpus/brcko/zakon-o-slobodi-pristupa-informacijama-u-brcko-distriktu-bosne-i-hercegovine` (38/25), built by `scripts/corpus/access_to_information.py --only brcko`. Read on 2026-12-26.

- **Text**: Assembly's register, folder 'Zakon o slobodi pristupa informacijama u Brc--ko distriktu BiH', '01B38-25 …', the only file in the folder; SHA-256 `f13d7bbfe7c08db78609aa9e0aa5e987c8de1ea2f09ac238da111eb8eeaa5b36`.
- **Not read**: the gazette page, so the day of publication is not known; the register's title in the Tier 1 list ('… Brčko distrikta …') differs from the law's own.

## Law on persons with mental disorders (MH-2456)

Read on 2026-12-26; built by `scripts/corpus/mental_disorders.py --only brcko`.

| Text | Source | SHA-256 | Use |
|---|---|---|---|
| 12/06, Bosnian | Assembly's register: `https://skupstinabd.ba/3-zakon/ba/Zakon%20o%20zas--titi%20lica%20s%20mentalnim%20poremec-ajem/000%2012-06%20Zakon%20o%20zas--titi%20lica%20s%20mentalnim%20poremec-ajem.pdf` | `8485c1b937a0…` | whole text |

- **Amendments**: the register's folder holds this one file. The District's gazette has no free act lists, so nothing else could be checked.
- **Not found**: the gazette pages and the day of publication.

## Witness protection, confiscation, pardon, amnesty, register of convicted persons (MH-2827)

Built by `scripts/corpus/brcko_criminal_special.py` from the Assembly's register (`skupstinabd.ba/3-zakon/ba/`, addresses in `meta.json`). Read on 2026-12-29.

| Act, gazette | File in the register | SHA-256 | Use |
|---|---|---|---|
| Zakon o zaštiti svjedoka pod prijetnjom i ugroženih svjedoka, 10/03 | folder 'Zakon o zas--titi svjedoka', '000 10-03 …' | `009d8ed8752632b0ff234b1d77ca513ba28683a78c34fa1033ad213ee4f34c3c` | the text |
| 8/07 | the same folder, '000 08-07 …' | `1a4f2892379691964f53409b2f642e6d1fd6956b65bcf9686cb3eb6ab323c014` | applied |
| 19/07 | the same folder, '000 19-07 …' | `5e0e3fbe74ca6f4744ac6b75d06306cdede3d5f84f48e76bc0da889e814ce7e0` | applied |
| Zakon o oduzimanju nezakonito stečene imovine, 29/16 | folder 'Zakon o oduzimanju nezakonito stec--ene imovine', '001 29-16 …' | `263492028f825038fde115e70c87e89629745726c10ba1f70512be1d1665513d` | the text |
| 13/19 | the same folder, '002 13-19 …' | `fe730cf7027a0011760c4df54c653f47d7b89ced3be653f6c9ecc01531608b99` | applied |
| Zakon o posebnom registru lica pravosnažno osuđenih …, 39/25 | folder 'Zakon o posebnom registru lica …', '01B39-25 …' | `bdd4f5598ad21f4462a9eddba4df3c3e8f733ed691b65e3a4aa7368b07c4a976` | the text |
| Zakon o pomilovanju, 13/07 | folder 'Zakon o pomilovanju Brc--ko Distrikta BiH', '000 13-07 …' | `78a7ee0fc877c1b27c562afef90392d1b2f188909e58a44bc683ee7420952b9f` | the text |
| Zakon o amnestiji, 10/01 | folder 'Zakon o amnestiji Brc--ko Distrikta BiH', '000 10-01 …' | `fcde951e2d2690821303785fee60d2a77230544c4cf4a6d9caa003e44e379948` | the text |
| ispravka 16/01 | the same folder, '000 16-01 …' | `c7ec3f04b01144a871be3da088e624efef37d893aa8010ff93d08a49a08d1f5c` | read; the text of 10/01 already has the corrected word |
| 19/07 | the same folder, '000 19-07 …' | `afaa1a13ead2e1bead93fa2e6fac17beed4b9e21c12337236dfb15ffb613a0ef` | applied |

- **Amendment check**: the Bosnian folders hold nothing else. The Croatian folders ('Zakon o oprostu …' for the amnesty law) list the same gazette numbers and no further correction; the Croatian 8/07 agrees with the Bosnian one in čl. 15 and 16. The Serbian folders list the same numbers too.
- **Not read**: the gazette pages, so the days of publication are not known; `gazette_toc.py` does not cover the District's gazette. The numbers above are those of the file names; those of the
  amended acts are also cited in the amending acts, and the pardon law's file name is the only source for 13/07, as 39/25 for the register law.
- **Pardon law**: a Ghostscript PDF whose Type 1 fonts name no encoding for č, ć, đ, š, ž; `pdf_text.py` leaves these letters out. The recipe reads them from the fonts' `/CharSet`.
- **Access**: the server refuses connections for some minutes after about fifteen quick requests (2026-12-29); leave several seconds between them.
- **Not ingested**: the earlier pardon law 8/00, 1/01, repealed by 13/07 čl. 21; the bylaws under the confiscation law.

## Implementing acts of the misdemeanour law (MH-2841)

Searched on 2026-12-29. **No text and no title was found; nothing was ingested, and the branch ends here**: no extraction or candidate search is filed. Whether the acts were ever adopted is not known.

| Provision (24/07 and later) | Act | Result |
|---|---|---|
| čl. 83 st. 3 | rulebook on the content and keeping of the misdemeanour record (Judicial Commission, with the consent of the Chief of Police) | **Not found** |
| čl. 92 st. 7 | rulebook on work for the common good or the local community (Judicial Commission, within 90 days) | **Not found**. The Commission's Pravilnik o vrsti i uslovima rada za opće dobro na slobodi is of the criminal sanction (MH-99) |
| čl. 35 st. 7, 42 st. 1, 59 st. 4 | forms of the misdemeanour order, the request and the decision (Judicial Commission) | **Not found**; forms, whose contents the law lists |

What was searched:

- **Judicial Commission**: its list of rulebooks (category 117828, 30 entries in Bosnian and 30 in Serbian): none on misdemeanours. The portal's downloads 79400 to 79760, where its older acts lie (261 files; the other 100 ids do not exist): none with a text layer is an implementing act of this law or speaks of the misdemeanour record or order. 78 are scans or give no usable text and were not read.
- **Government** (bdcentral.net): no answer again, http and https. In the Internet Archive no file with prekršaj, pravosudn- or dobro in its name is an implementing act; the hits are the law of 2000 with its amendments, the law on the tax administration's page, procurement and news.
  No issue of the gazette is archived there either (names with 'službeni glasnik': tenders for printing and binding it, and copies of single laws of 2000 to 2005).
- **Gazette** (sg.skupstinabd.ba): login page. The Assembly's register holds laws (MH-98). Web searches, also limited to the sites of the Police, the Assembly, the Government and the courts: no copy.
