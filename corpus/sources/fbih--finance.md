# Sources: Federation of BiH: taxes, contributions, revenue, budget, debt

Part of `corpus/sources/fbih.md`, which names the other parts; moved here word for word.

## Tax laws (MH-73)

| Legal order | Act | Source | Status |
|---|---|---|---|
| FBiH | Zakon o porezu na dohodak (10/08, 9/10, 44/11, 7/13, 65/13) | Tax Administration of FBiH (pufbih.ba) unofficial consolidated text, from its API (below); Bosnian texts of all five acts on the Government's old register (fbihvlada.gov.ba/bosanski/zakoni/YYYY/) | **Ingested** (MH-288); compared with all five acts and corrected (MH-291); čl. 51b deleted by 44/11 čl. 3 |
| FBiH | Zakon o porezu na dobit (15/16, 15/20) | pufbih.ba consolidated text (PDF on its media store ik.imagekit.io) | **Ingested** (MH-288); compared with the Bosnian texts of 15/16 and 15/20 on the Government's registers (old register 2016, `2h.html` is the Bosnian page; 2020 register, `/bosanski/zakoni/2020/Zakoni/2.htm`) and corrected in 13 places (MH-293); the Parliament's adopted text of 15/20 (`Usvojeni materijali_2020`) and Croatian adopted text of 15/16 (`usvojeni_p_14_18`) used to settle slips of the register page |
| FBiH | Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (33/02 … 44/22) | Government's old register (33/02, 28/04, 57/09, 40/10, 27/12, 7/13, Bosnian); Tax Administration's copies of 71/14, 91/15, 44/22 | **Ingested** (MH-288 from the pufbih.ba consolidation; rebuilt in MH-291 from 33/02 with the eight amending acts applied, as the consolidation rewords 33/02 and 40/10) |

The **Tax Administration of FBiH** (Porezna uprava FBiH, https://pufbih.ba; MH-288) runs a JavaScript app whose HTML has no
links; its script calls a JSON API on the same host. `https://pufbih.ba/api/regulations/public/all` lists the regulations
it applies, one entry per law ("Z1 - Zakon o Poreznoj upravi Federacije BiH", "Z2 - Porez na dobit", "Z3 - Porez na
dohodak", "Z4 - Doprinosi", "Z5 - Jedinstveni sistem registracije, kontrole i naplate doprinosa", "Z6 - Fiskalni sistemi",
"Z7 - Igre na sreću", cantonal tax laws, …), each with `zakoni[].main` (its unofficial consolidated text, 'prečišćena
neslužbena verzija'), `zakoni[].prociscena` (despite the name, the original law) and `zakoni[].dopune` (the amending acts),
each with `name`, `sn` (gazette numbers) and `bosnianDocument` (a PDF under `https://www.pufbih.ba/v1/public/upload/zakoni/`
or on its media store `https://ik.imagekit.io/9qcwbg8wl/`). The PDFs have text layers except some older amending acts
(44/11 income tax: a scan); some are the Croatian (7/13 income tax) or Serbian (40/10 Tax Administration) edition. The
consolidations are not reliable word for word: the income tax text misapplies a dozen words of the amending acts and of
10/08, the profit tax text one word of 15/20, and the Tax Administration law's consolidation rewords 33/02, 40/10, 27/12 and
71/14 in over a hundred places (MH-291: the income tax law corrected, the Tax Administration law rebuilt from 33/02; the
Bosnian texts of all the FBiH acts are on the Government's old register, see 'Government of FBiH, laws register'). The
endpoint `/api/regulations/{id}` and others (`/api/obrasci`, `/api/public/vodici-uputstva`) are in the same script.

## Tax bylaws (MH-74)

| Legal order | Bylaw (law it implements) | Source | Status |
|---|---|---|---|
| FBiH | Pravilnik o primjeni Zakona o porezu na dohodak, 48/21 … 62/26 (18 acts) | Tax Administration's copies of 48/21 and of each amending rulebook (pufbih.ba API, field `prociscena` = the original, `dopune` = amending acts; all with a text layer). The Federal Ministry of Finance (fmf.gov.ba, `Content/Read/propisi`, `…/zakoni`) posts no tax rulebook; the Government's register holds only laws | **Ingested**, rebuilt from 48/21 with the 17 amending rulebooks (MH-295); the Tax Administration's consolidation (4 Dec 2026) was wrong in many places |
| FBiH | Pravilnik o primjeni Zakona o porezu na dobit, 88/16 … 39/26 (12 acts) | Tax Administration's consolidation (3 Jun 2026) and its copies of 88/16 and the amending rulebooks (API `prociscena`, `dopune`). Its 88/16 is the **Croatian edition** under both the 'Bosnian' and 'Croatian' links (no Bosnian copy found); 11/17 is a scan without a text layer (read as page images); the API links 96/17 to the file of 11/17, but the Tax Administration still serves its own 96/17 as `71c74-izmjena-dobit-96-17.pdf` (also `7c6c8-…`, `b395f-…`; found through the Wayback CDX of `pufbih.ba/v1/public/upload/zakoni/`) | **Ingested**; compared provision by provision (MH-297), the consolidation corrected in eight places |
| FBiH | Pravilnik o transfernim cijenama, 67/16, 92/24 | Tax Administration's consolidation, checked against its copies of 67/16 and 92/24 | **Ingested**; two chapter sub-titles corrected from the 67/16 copy; compared provision by provision (MH-295), three words corrected to 67/16; formulas not compared |
| FBiH | Pravilnik o poreznoj rezidentnosti, 33/22, 89/22, 21/24 | Tax Administration's copies of 33/22, 89/22 and 21/24 | **Ingested**, rebuilt from 33/22 with 89/22 and 21/24 (MH-295; the consolidation was wrong in čl. 1, 20, 22); the heading 'Član 7.', missing from every copy, inserted |
| FBiH | Pravilnik o poreznim prijavama, 36/24 | Tax Administration's copy of 36/24 | **Ingested**; a page-break duplicate of čl. 22 dropped |
| FBiH | Pravilnik o dodjeljivanju identifikacionih brojeva, registraciji i identifikaciji i evidencijama poreznih obveznika (69/17 … 35/26; the Tax Administration lists the last act as 36/26); Government: Uredba o naknadama koje nemaju karakter plaće (29/25, 48/25) | Tax Administration's API: its consolidation of the ID rulebook (15 May 2026); its copies of the Uredba 29/25 and 48/25. The Government's 2025 register of uredbe (fbihvlada.gov.ba) lists the Uredba's title with no text | **Ingested** (MH-296): the ID rulebook as consolidated (not compared with the amending rulebooks); the Uredba rebuilt from 29/25 with 48/25 |
| FBiH | Pravilnik o procedurama prinudne naplate poreznih obaveza (50/02, 54/03, 31/11, 38/16, 69/17, 18/21, 30/24, 27/25) | Tax Administration's consolidation (`5c793-…-preciscen-27.pdf`) and its copies of 50/02 and the seven amending rulebooks (API entry Z1, `prociscena`, `dopune`; all with a text layer). Its 50/02 and 54/03 are the **Croatian edition** | **Ingested** (MH-298): the consolidation, not a rebuild (Croatian base); čl. 3–4 moved back after čl. 2, the last sentence of čl. 89 moved to čl. 90 (as 50/02 prints it), broken paragraphs joined, 7 edits checked against the original and amending acts |
| FBiH | Pravilnik o mišljenjima Porezne uprave (32/24, 67/24); Pravilnik o postupku povrata preplaćenih javnih prihoda i obračunu zatezne kamate u postupcima povrata (68/26); Pravilnik o izdavanju uvjerenja o činjenicama iz službenih evidencija Porezne uprave FBiH (68/26, 79/26); Government: Uredba o naknadama troškova za službena putovanja (44/16, 50/16, 31/23, 100/25) | Tax Administration's API (entry Z1 `pravilnici`; Z3 `uredbe`): copies of each original and amending act, text layers. The Uredba's 'Bosnian' and 'Croatian' links open one file, worded partly in Croatian | **Ingested** (MH-298): 32/24 (67/24 only replaces a form); 68/26; 68/26 + 79/26 and 44/16 + three amending decrees by `amend.py` (the Uredba's consolidation changes words no amending act changed) |

## Lexifina leads: FBiH Constitution 18/03 and Zakon o porezu na dohodak čl. 27 (MH-664)

Two leads of the Lexifina comparison (MH-659, `documentation/lexifina/mh-659.md`), read on official texts on 2026-12-19.
Nothing is ingested and no text changes; the results are in the acts' `meta.json` notes and, for the tax law, in
`corpus/notes/fbih.md`.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | High Representative's Decision No. 134/03 amending the FBiH Constitution (2. 4. 2003): Amendment LXXXVIII, čl. IV.B.3.7 (a)(ii) | 18/03 (9. 5. 2003; act 3 of the issue's list on sluzbenilist.ba) | ohr.int, Legal Department, `/ohr-dept/legal/laws-of-bih/pdf/001%20-%20Constitutions/FBH/HR%20DECISION%20AMENDING%20THE%20CONSTITUTION%20OF%20THE%20FBH%20134-03.pdf` (English original; linked from `/laws-of-bih/constitutions-2/`) | Read: not applied, because Amendment XC deleted the item it wrote; not ingested as its own act (it no longer governs) |
| fbih | Amendments LXXXIX–XCIV (Parliament of the Federation, in force 3. 12. 2003): XC deletes čl. IV.B.3.7.a) (II) "amended by Amendments XIII, LVI, LXXII, and LXXXVIII" | 63/03 | ohr.int, `…/FBH/FBH%20AMENDMENTS%20LXXXIX-XCIV%20TO%20THE%20CONSTITUTION%20OF%20THE%20FBH%2063-03.pdf` (English) | Already in the text (House of Representatives' consolidation) |
| fbih | HR Decisions No. 149/02 (Amendments XXVII–LIV) and 161/02 (LVI–LXIII) | 16/02, 22/02 | ohr.int, `…/FBH/HR%20DECISION%20AMENDING%20THE%20CONSTITUTION%20OF%20THE%20FBH%20149-02.pdf`, `…161-02.pdf` | Read for the missing numeral LV: 149/02 ends with LIV, 161/02 begins with LVI; act lists 2002–2003 (`gazette_toc.py --gazette fbih --from 2002 --to 2003 --match USTAV`, 68 and 67 issues) show no other amending act |
| fbih | Amendments CVI–CVIII (71/05) and HR Decision No. 387/05 (72/05) | 71/05, 72/05 | ohr.int, `…/FBH/FBH%20Amendments%20CVI-CVIII%20to%20the%20FBH%20Constitution%2071-05.pdf`, `…387-05.pdf` | Read to trace čl. IV.B.7 a): CVII strikes "officers of the military" from item (I); nothing re-enacts item (II) |
| fbih | Zakon o porezu na dohodak, čl. 27 in the original and in the amending law | 10/08, 7/13 | Government register, `/bosanski/zakoni/2008/zakoni/4bos.htm`, `/bosanski/zakoni/2013/zakoni/2.html` (Bosnian); pufbih.ba, `788f3-10_08-bs.pdf` (Croatian text), `528e6-zakon_7_13-hr_.pdf` | Read: 7/13 čl. 9 renumbers čl. 27 st. 5–9 without changing references; text kept as printed (`corpus/notes/fbih.md`) |

## FBiH Zakon o doprinosima (MH-665)

Gap found by the Lexifina comparison (MH-659, `documentation/lexifina/mh-659.md`): contributions sit next to the FBiH income
tax laws, and Lexifina's tax-code-search reported a dangling reference in čl. 10. Recipe: `scripts/corpus/tax.py --only
fbih-contributions`. Searched on 2026-12-19 in the Tax Administration's API (`https://pufbih.ba/api/regulations/public/all`, entry
'Z4 - Doprinosi': its consolidation, the original and the thirteen amending acts, each in Bosnian and mostly in Croatian), the
Government's old register (`fbih_register.py list YEAR --match '(?i)doprinos'`, 1998–2018) and its yearly registers 2019–2026, and
the act lists of Službene novine FBiH 1998–2026 (`gazette_toc.py --gazette fbih --match DOPRINOS`: the law, 35/98 of 3. 9. 1998, and
exactly the thirteen amending acts below, 14/08 in the issue of 24. 3. 2008; 71/11 and 5/14, which Lexifina's index lists with
'doprinos' in the title, are decisions appointing a commission to draft a new law and a working group on amendments for the
textile, footwear and leather wages, not amendments; issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 unchecked). No official consolidated
text was found; the Parliament's 'Usvojeni materijali' folders hold the adopted texts of 99/19, 6/23 and 33/25 and bills (not
needed).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o doprinosima (consolidated, unofficial) | 35/98 … 33/25 | Tax Administration, `2dcc6-zakon-o-doprinosima-precisceni-tekst-25.pdf` (text layer; footnote: 33/25 published 7. 5. 2025, in force 8. 5. 2025, applies from 1. 7. 2025) | **Ingested** (MH-665) as the text, corrected in 21 places (`scripts/corpus/amendments/fbih-zakon-o-doprinosima.json`; `meta.json` notes) |
| fbih | Zakon o doprinosima | 35/98 | Government register `1998/zakoni/45%20b%20zakon.htm` (Bosnian; `45%20h%20zakon.htm` Croatian); Tax Administration `57298-zakon_o_doprinosima-35_98-bs.pdf` | Compared, diacritics ignored: both copies are the same retyped text without č, ć, ž, š, đ, dashes or paragraph breaks |
| fbih | Odluka Visokog predstavnika o Zakonu o izmjenama i dopunama Zakona o doprinosima | 54/00 | Tax Administration `14105-zakon-54-00-bs.pdf` (the register of 2000 has no page) | Compared; its čl. 1–8 were replaced again by 37/01 |
| fbih | Zakon o izmjenama i dopunama Zakona o doprinosima | 16/01, 37/01, 1/02, 17/06 | Tax Administration's Bosnian copies (`b9abd-…16_01-bs.pdf`, `4cf81-37-01-bs.pdf`, `66852-1-02-bs.pdf`, `113b8-17-06-bs.pdf`); register `2001/zakoni/2%20bih.htm`, `2001/zakoni/16%20bos.htm` (no diacritics), `2002/zakoni/o%20izmjenama%20i%20dopunama%20zakona%20o%20doprinosima_bos.htm`, `2006/zakoni/12bos.htm` | Compared |
| fbih | Zakon o izmjenama i dopunama Zakona o doprinosima | 14/08, 91/15 | Register `2008/zakoni/5bos.htm`, `2015/zakoni/20.html`; the Tax Administration's copy of 14/08 is headed 'broj 19/08' | Compared |
| fbih | Zakon o izmjeni Zakona o doprinosima | 104/16, 34/18, 4/21, 6/23 | Register `2016/zakoni/30.html`, `2018/zakoni/8.htm`, `2021/Zakoni/4-4.htm` (on fbihvlada.gov.ba; the 2021 register links it on 80.65.161.138), new register `/bs/4-zakon-o-izmjeni-zakona-o-doprinosima-15658` (6/23). The Tax Administration's 4/21 (`ik.imagekit.io/…/4-21-izmjena-zak-o-doprinosima_….pdf`) is the Croatian edition | Compared |
| fbih | Zakon o izmjenama Zakona o doprinosima | 99/19 | Tax Administration `a85e0-…-99-19.pdf`; the register's 2019 link (`/zakoni20192019/ZAKON%2022. …-bos..htm`) leads to the home page | Compared |
| fbih | Zakon o izmjenama i dopunama Zakona o doprinosima | 33/25 | New register `/bs/19-zakon-o-izmjenama-i-dopunama-zakona-o-doprinosima`; Tax Administration `50ea7-…-33-25.pdf` | Compared; its čl. 1 leaves čl. 10 tač. 4 and čl. 20 st. 3 citing čl. 7 st. 4 (`findings/lint.json`) |

## FBiH Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda (MH-688)

Needed to read the FBiH Zakon o porezu na dohodak čl. 37 st. 1 and 7 ('prema mjestu prebivališta') for taxpayers domiciled
outside the Federation (MH-685, `documentation/screening/mh-685.json`). The issue named the Pravilnik o načinu uplate javnih
prihoda budžeta i vanbudžetskih fondova na teritoriji Federacije Bosne i Hercegovine (33/16, 89/16, 9/17, 33/17, 67/17, 9/18,
27/18, 55/18, 105/18, 18/19, 41/19 i 98/19); it ceased to apply when this rulebook (54/20) entered into force (54/20 tač. 13.2),
so it was not ingested (the Tax Administration still lists it with its consolidation and copies, entry 'JP - Javni prihodi',
`pravilnici[1]`). Recipe: `scripts/corpus/fbih_public_revenues.py` (`--compare` lists the points that differ from 54/20).
Searched on 2026-12-19: the Tax Administration's API (`https://pufbih.ba/api/regulations/public/all`, entry 'JP - Javni prihodi',
`pravilnici[0]`: its consolidation to 84/26, the original 54/20 in Bosnian and Croatian, and the 25 amending rulebooks, 55/20 -
ispravka listed in `sn` but not linked); the act lists of Službene novine FBiH 2020–2026 (`gazette_toc.py --gazette fbih
--match "NACINU UPLATE" --match "UPLATE, PRIPADNOSTI" --match "JAVNIH PRIHODA"`: 54/20 of 7. 8. 2020 and 23 amending rulebooks to
84/26 of 23. 10. 2026; not 46/25, whose copy is the gazette page of 20. 6. 2025, nor a correction in 55/20; issues 2022/004,
005 list no act). The Federal Ministry of Finance (fmf.gov.ba) was not needed. Also in the same API entry, not ingested: the
Zakon o pripadnosti javnih prihoda u Federaciji BiH (22/06 … 17/22) and the Pravilnik o vrstama vlastitih javnih prihoda (104/22).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (consolidated, unofficial) | 54/20 … 84/26 | Tax Administration, `https://pufbih.ba/v1/public/upload/zakoni/26102026PRECISCENI%20Pravilnik%20o%20na%C4%8Dinu%20uplate%20pripadnosti%20i%20raspodjele%20javnih%20prihoda%20u%20FBiH%20NOVI%20PRECICENI%2084-26.pdf` (66 pages, text layer; headed '- neslužbena prečišćena verzija-'; footnotes 1–11 give the publication and entry into force of 23/24 to 84/26) | **Ingested** (MH-688) as the text; one slip corrected (the consolidation prints the point 8.5.3 a second time where 57/24 tač. 2 adds 8.3.3); two section titles the text layer draws inside the table above them moved (12.1.2, 12.1.3) |
| fbih | Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine | 54/20 | Tax Administration `a111e-pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-prihoda-u-federaciji-bosne-i-hercegovine-.pdf` (Bosnian; `897b8-…` Croatian), retyped, 61 pages | Compared point by point (`--compare`): tač. 1, 3.3.1–3.3.11, 10.1, 10.3, 12.2, 13 word for word |
| fbih | Pravilnik o izmjenama (i dopunama) Pravilnika o načinu uplate, pripadnosti i raspodjele javnih prihoda u FBiH | 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26 | Tax Administration's copies (API `dopune`, Bosnian where given; e.g. `c9502-izmjena-80.pdf` 80/24, `22c28-izmjena-57.pdf` 57/24, `a737d-izmena-36-24.pdf` 36/24); most retyped with a heading '(„Službene novine Federacije BiH“, broj: …)', 46/25 a gazette page | Read for the points they name: only 80/24 tač. 1 (adds 3.3.12, applied from 1. 11. 2024), 57/24 tač. 4 (10.2 field 10, '11.10.2.' → '11.11.') and 36/24 (adds 10.4–10.4.5) touch the points extracted; most change account numbers in 12.1 |

## FBiH Zakon o pripadnosti javnih prihoda (MH-695)

The law the payment rulebook implements (čl. 19 st. 2; rulebook tač. 2.1.3, 3.1.5, 3.3.11), needed to screen the rulebook's
shares and kinds of revenue (MH-692 deferred them, `documentation/screening/mh-692.json`). Recipe: `scripts/corpus/tax.py --only
fbih-revenues` (edits `scripts/corpus/amendments/fbih-zakon-o-pripadnosti-javnih-prihoda-u-federaciji-bosne-i-hercegovine.json`).
Searched on 2026-12-19: the Government's old register (`fbih_register.py list YEAR --match '(?i)pripadnost'`, 2006, 2008, 2009,
2014, 2015) and its 2022 register (`/bs/hronoloski-registar-zakona-objavljenih-u-sluzbenim-novinama-federacije-bih-u-2022-godini`);
the Tax Administration's API (`https://pufbih.ba/api/regulations/public/all`, entry 'JP - Javni prihodi', `zakoni[0]`: its
consolidation '22/06, 43/08, 22/09, 35/14, 94/15 i 17/22', the original 22/06 and the five amending acts, Bosnian and Croatian);
the act lists of Službene novine FBiH 2006–2026 (`gazette_toc.py --gazette fbih --match "PRIPADNOSTI JAVNIH PRIHODA" --match
"PRIPADNOSTI PRIHODA"`: the law and the five amending acts below; a Government decision on the distribution of the 3,05% of 43/08
in 16/09 and two decisions on a working group for a new law, 83/11 and 55/12, not read; issues 2012/072, 2018/090, 2019/059, 061,
2022/004, 005 list no act). The old FBiH Zakon o šumama (20/02, 29/03, 37/04), which the rulebook's tač. 5.8.1 and 5.8.8 name,
is on the same register (`2002/zakoni/13%20boszakon%20o%20sumama.htm`, `2003/zakoni/30bos.htm`, `2004/zakoni/23bos.htm`); it was
not ingested (filed as a follow-up issue, see the MH-695 record).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine | 22/06 (8. 5. 2006) | Government register `https://fbihvlada.gov.ba/bosanski/zakoni/2006/zakoni/19bos.htm` (Bosnian; `19hrv.htm` Croatian, not used); Tax Administration `7c3fd-zakon-o-pripadnosti-javnih-prihoda-22-06.pdf` (retyped) | **Ingested** (MH-695) as the base text; the Tax Administration's copy read and agrees in substance |
| fbih | Zakon o izmjenama i dopunama Zakona o pripadnosti javnih prihoda u FBiH | 43/08 (14. 7. 2008) | Register `2008/zakoni/18bos.htm` (prints the items of čl. 6 without letters); Tax Administration `a886b-…-43-08.pdf` (adds a) to e)) | Read, **not applied**: its čl. 3 limits it to 31. 12. 2008, and 35/14 and 94/15 amend the 22/06 wording of čl. 6 (`meta.json` notes) |
| fbih | Zakon o izmjenama Zakona o pripadnosti javnih prihoda u FBiH | 22/09 (6. 4. 2009) | Register `2009/zakoni/13bos.htm`; Tax Administration `60a2e-…-22-09.pdf` (titled 'o izmjenama i dopunama') | Applied (čl. 5, 10 tač. b, 13 st. 1 tač. a, 24 st. 2) |
| fbih | Zakon o izmjenama i dopunama Zakona o pripadnosti javnih prihoda u FBiH | 35/14 (9. 5. 2014) | Register `2014/zakoni/11.html`; Tax Administration `b80ef-…-35-14.pdf` | Applied (čl. 2, 3, 6, 9, 12, 12a, 13, 19, 21–24) |
| fbih | Zakon o izmjenama i dopuni Zakona o pripadnosti javnih prihoda u FBiH | 94/15 (9. 12. 2015) | Register `2015/zakoni/25.html`; Tax Administration `9902a-…-94-15.pdf` | Applied (čl. 6 tač. b and e, čl. 9 st. 2) |
| fbih | Zakon o izmjeni Zakona o pripadnosti javnih prihoda u FBiH | 17/22 (4. 3. 2022) | New register `https://fbihvlada.gov.ba/bs/3-zakon-o-izmjeni-zakona-o-pripadnosti-javnih-prihoda-u-federaciji-bosne-i-hercegovine`; Tax Administration `2d699-…-17-22.pdf` | Applied (čl. 9 st. 2) |
| fbih | Zakon o pripadnosti javnih prihoda u FBiH (consolidated, unofficial) | 22/06 … 17/22 | Tax Administration `https://pufbih.ba/v1/public/upload/zakoni/8afcc-zakon-o-pripadnosti-jp-u-bih-precisceni.pdf` | Read, **not followed**: keeps 43/08's čl. 6 with 94/15 applied to it (two items e), 101,78% in all) |

## FBiH Zakon o igrama na sreću (MH-703)

Needed to settle a doubt of BIH-0617 (whether the law restricts organisers of games of chance to that activity, which would
leave no company in class 92.0 with another activity) and cited by the payment rulebook in tač. 5.1.2 to 5.1.9 (the fees for
organising games of chance). Recipe: `scripts/corpus/tax.py --only fbih-gambling` (edits
`scripts/corpus/amendments/fbih-zakon-o-igrama-na-srecu.json`). Searched on 2026-12-20: the Government's old register
(`fbih_register.py list 2015 --match '(?i)igr'`: 48/15, Bosnian `2015/zakoni/5.html` and Croatian `5h.html`; no page for the
correction 60/15); the Tax Administration's API (`https://pufbih.ba/api/regulations/public/all`, entry 'Z7 - Igre na sreću',
`zakoni[0]`: its consolidation '48/15 i 60/15-ispravka' in Bosnian and Croatian, the original 48/15 and the correction 60/15;
the same entry lists the rulebooks and the Uredba under the law, not ingested); the act lists of Službene novine FBiH 2015–2026
(`gazette_toc.py --gazette fbih --match 'IGRAMA NA SRE' --match 'IGARA NA SRE' --match 'IGRAMA' --match 'KOCK'`: the law, 48/15
of 24. 6. 2015, and the correction, 60/15 of 5. 8. 2015, and no amending or repealing act; the Ministry's rulebooks 58/15,
91/15, 13/16, 14/16, 23/16, 40/16, 59/16, 72/16, 63/19, 49/22, 23/24, the Government's Uredba 89/15, 11/17, 87/22 and its decisions
on the beneficiaries of the fees; issues 2018/090, 2019/059, 061, 2022/004, 005 list no act). The Government's register page
is UTF-8, not windows-1250 as the older pages; `fbih_register.text_lines` reads it unchanged.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o igrama na sreću | 48/15 (24. 6. 2015) | Government register `https://fbihvlada.gov.ba/bosanski/zakoni/2015/zakoni/5.html` (Bosnian) | **Ingested** (MH-703) as the base text; joins and two title splits in `meta.json` notes; čl. 52 st. 3 drops 'mjesecu za prethodni mjesec.' at a line break, supplied from the copy below |
| fbih | Zakon o igrama na sreću | 48/15 | Tax Administration `https://www.pufbih.ba/v1/public/upload/zakoni/09644-zakon-o-igrama-na-srecu-2015.pdf` (retyped, headed 'Službene novine Federacije BiH, broj 48/15', text layer) | Compared word by word: about sixty differences of case, spacing, hyphens and slips of one copy (`meta.json` notes); splits some paragraphs after a sentence where the register (and the correction's paragraph numbers) do not |
| fbih | Ispravka Zakona o igrama na sreću (objavljenog na bosanskom jeziku) | 60/15 (5. 8. 2015) | Tax Administration `https://www.pufbih.ba/v1/public/upload/zakoni/61d96-zakon-o-igrama-nasrecu-60_15.pdf` (text layer) | Applied (52 edits: čl. 3 tač. 10 'trente', 'holdem' and the cross-references of čl. 7 … 132, numbers only where its quotes differ in punctuation) |
| fbih | Zakon o igrama na sreću (consolidated, unofficial) | 48/15, 60/15 | Tax Administration `https://www.pufbih.ba/v1/public/upload/zakoni/026e6-zakon-o-igrama-na-srecu-preciscen-ispravan-tekst.pdf` | Read, **not followed**: agrees with every corrected reference, but omits čl. 7 st. 2 tač. 6 'promoviranje kulture' |

## FBiH debt law (MH-1081)

`corpus/fbih/zakon-o-dugu-zaduzivanju-i-garancijama-u-federaciji-bosne-i-hercegovine`, built by `scripts/corpus/fbih_debt.py`. Probed on 2026-12-23.

| Act | Gazette | Text used | Compared with (`--compare`) |
|---|---|---|---|
| Zakon o dugu, zaduživanju i garancijama u Federaciji BiH | 45/25 (18. 6. 2025) | the Government's register, `https://fbihvlada.gov.ba/bs/20-zakon-o-dugu-zaduzivanju-i-garancijama-u-federaciji-bih` | the Federal Ministry of Finance's PDF, `https://fmf.gov.ba/Content/Open/102672` (page `/Content/Read/zakoni`): gazette pages with a text layer, the whole Bosnian text; no word differs but two broken at a line end |

- **Page layout**: a chapter and its first section stand on one line ('POGLAVLJE II. … Odjeljak A. …'). The same path under `/hr/` answers with a page
  without the law's text.
- **Ministry of Finance** (`/Content/Read/zakoni`) also posts the explanation of the bill, the report on the public debate and the deputies' amendments
  of this law (`/Content/Open/102674`–`102679`); not read.
- **Amendment check**: act lists of Službene novine FBiH 2025 and 2026 (`gazette_toc.py --gazette fbih`, 100 and 99 issues): no amendment, no correction.
- **Earlier law**: 86/07, 24/09, 44/10, 30/16, ended by čl. 93 from the entry into force of 45/25; not ingested.
- **Bylaws**: ingested in MH-1091, next section.

## FBiH bylaws of the debt law (MH-1091)

Built by `scripts/corpus/fbih_debt_bylaws.py`; files of the Federal Ministry of Finance, `https://fmf.gov.ba/Content/Open/<number>`, listed on
`/Content/Read/zakoni`. Probed on 2026-12-23.

| `corpus/fbih/…` | Issue | Under (45/25) | File | Text |
|---|---|---|---|---|
| `pravilnik-o-postupku-davanja-prethodne-saglasnosti-za-zaduzivanje-i-izdavanje-garancija` | 74/25 (26. 9. 2025) | čl. 15 st. 5 | 102665 | gazette pages, text layer |
| `pravilnik-o-evidencijama-i-izvjestavanju-o-dugu-i-garancijama` | 92/25 (3. 12. 2025) | čl. 70 | 102717 | gazette pages drawn as outlines, transcribed |
| `pravilnik-o-izvjestavanju-i-objavljivanju-informacija-o-dugu-i-garancijama` | 97/25 (19. 12. 2025) | čl. 72 | 102734 | gazette pages drawn as outlines, transcribed |
| `pravilnik-o-godisnjem-pregledu-garancija` | 97/25 | čl. 56 st. 3 | 102753 | gazette pages, Croatian text only |
| `pravilnik-o-sadrzaju-zahtjeva-i-postupku-stvaranja-vanjskog-duga` | 98/25 (24. 12. 2025) | čl. 25 st. 12 | 102736 | the Ministry's Word file, no gazette page |
| `pravilnik-o-postupku-izdavanja-garancija` | 98/25 | čl. 44 | 102882 | gazette pages, text layer |
| `pravilnik-o-postupku-naplate-potrazivanja-po-osnovu-izdatih-garancija` | 98/25 | čl. 59 st. 5 | 102754 | gazette pages, text layer |
| `odluka-o-uspostavljanju-i-upravljanju-garancijskim-fondom` | 3/26 (16. 1. 2026) | čl. 51 st. 1 | 102755 | gazette pages, text layer |

- **Not ingested**: the forms (S-1, S-2; E1–E3, I1–I6; NI, JDF, UDF, POF, UDK, POK, UDGO, POGO; POG; Prilozi 1–4 of the external debt rulebook;
  Prilog 1 of the guarantee rulebook; RNPR, GIRN).
- **Amendment check**: act lists of Službene novine FBiH 2025 and 2026 (`gazette_toc.py --gazette fbih`, 100 and 99 issues): no amendment, no correction.
- **Ended by them**, not ingested: the rulebooks of 14/08 on consents, records and guarantees (the last amended in 45/18), the Guarantee Fund decision 96/18.

## FBiH budget law (MH-1068)

`corpus/fbih/zakon-o-budzetima-u-federaciji-bosne-i-hercegovine`, built by `scripts/corpus/fbih_budgets.py`; edits in
`scripts/corpus/amendments/fbih-zakon-o-budzetima-u-federaciji-bosne-i-hercegovine.json`. Probed on 2026-12-23.

| Issue | Published | In force | Text used (`https://fbihvlada.gov.ba/…`) |
|---|---|---|---|
| 102/13 | 25. 12. 2013 | eighth day; applied from 1. 1. 2014 | `bosanski/zakoni/2013/zakoni/42bos.html` (Croatian `42hrv.html`) |
| 9/14 (correction of the Bosnian text) | 5. 2. 2014 | – | not in the register, not read; as marked in the Ministry of Finance's consolidation |
| 13/14 | 19. 2. 2014 | 20. 2. 2014 | `bosanski/zakoni/2014/zakoni/5.html` |
| 8/15 | 2. 2. 2015 | 3. 2. 2015 | `bosanski/zakoni/2015/zakoni/1.html` |
| 91/15 | 27. 11. 2015 | 28. 11. 2015 | `bosanski/zakoni/2015/zakoni/19.html` |
| 102/15 | 31. 12. 2015 | 1. 1. 2016 | `bosanski/zakoni/2015/zakoni/29.html` |
| 104/16 | 30. 12. 2016 | 31. 12. 2016 | `bosanski/zakoni/2016/zakoni/28.html` |
| 5/18 | 24. 1. 2018 | 25. 1. 2018 | `bosanski/zakoni/2018/zakoni/3.html` |
| 11/19 | 20. 2. 2019 | 21. 2. 2019 | `bosanski/zakoni/2019/Zakoni/3.htm` |
| 99/19 | 31. 12. 2019 | 1. 1. 2020 | the register's link is dead (404); wording from the Ministry's consolidation, confirmed by the OHR's English translation (`ohr.int/ohr-dept/legal/laws-of-bih/pdf/New2021/FBH_99-19.pdf`) |
| 25a/22 (25/22 in the act list) | 31. 3. 2022 | 1. 4. 2022 | `bs/17-zakon-o-izmjenama-i-dopunama-zakona-o-budzetima-u-federaciji-bosne-i-hercegovine` |
| 7/25 | 31. 1. 2025 | 8. 2. 2025 | `bs/4-zakon-o-izmjenama-i-dopuni-zakona-o-budzetima-u-federaciji-bosne-i-hercegovine` |
| 6/26 | 24. 1. 2026 | 25. 1. 2026 | `bs/3-zakon-o-izmjenama-i-dopunama-zakona-o-budzetima-u-federaciji-bosne-i-hercegovine` |

- **Compared**: with the Federal Ministry of Finance's unofficial consolidation to 6/26, `https://fmf.gov.ba/Content/Open/102739` (`--compare`): only
  misprints and spellings differ. No official consolidated text found; no gazette page read (subscription).
- **Federal Ministry of Finance** (fmf.gov.ba, read without an account): posts its own unofficial consolidations of finance laws as PDFs with a text
  layer, this one also in Croatian (`/Content/Open/102740`) and Serbian (102738), page `/Content/Read/zakon-o-buzetima`. The final articles of
  the amending laws follow the last article. Useful for issues the Government's register lacks.
- **To settle**: the Bosnian text of 99/19 and 9/14 as published. `parlamentfbih.gov.ba` broke the TLS connection on 2026-12-23 and the Internet
  Archive was offline.
- **Amendment check**: act lists of Službene novine FBiH 2013–2026 (`gazette_toc.py --gazette fbih`) and the Government's yearly registers: no other
  amending law, none replacing it. Issues 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Seen**: the new Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine, 45/25 (18. 6. 2025; ingested in MH-1081),
  `https://fbihvlada.gov.ba/bs/20-zakon-o-dugu-zaduzivanju-i-garancijama-u-federaciji-bih`; the earlier budget law 19/06 … 25/12, repealed.

## FBiH rulebook on applications for entry in the unified system of contributions (MH-1554)

- **Act**: `fbih/pravilnik-o-podnosenju-prijava-za-upis-i-promjene-upisa-u-jedinstveni-sistem-registracije-kontrole-i-naplate-doprinosa`, 73/09 (23. 11. 2009) with the fourteen amending rulebooks to 86/26 (4. 11. 2026). Recipe: `scripts/corpus/tax_bylaws.py --only <slug>`
  (`UNIFIED_SYSTEM_ACT`); edits in `scripts/corpus/amendments/fbih-<slug>.json`.
- **Text**: the Tax Administration's copies, listed by its API (`https://pufbih.ba/api/regulations/public/all`, entry 'Z5', `pravilnici[0]`:
  `prociscena` is the original, `dopune` the amending acts, `main` the consolidation), all with a text layer; URLs in `meta.json`. For 48/16, 25/17,
  83/14, 93/19, 105/21 and 20/22 the 'Croatian' link opens the same text. No gazette page read (subscription).
- **Not used**: the consolidation `09112026_…_86-26_FINAL.pdf`. Compared word by word with the rebuilt text: it misses 77/10 čl. 1 (čl. 7 st. 3)
  and 38/10 čl. 1 (čl. 12 st. 2, 3), and errs in čl. 9 st. 5 and 7, 20, 28, 36 and 36a (`meta.json` notes).
- **Amendment check**: act lists of Službene novine FBiH 2009–2026 (`gazette_toc.py --match "PODNO\w+ PRIJAVA" --match "NAPLATE DOPRINOSA"`): thirteen of
  the fourteen amending rulebooks, none other, none replacing it. The lists of 73/09 and 77/10 do not name the act; both numbers are cited by
  the later amending acts. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Seen, not ingested**: two more bylaws of the same law, by title in the act lists only: Pravilnik o čuvanju i sigurnosti podataka Jedinstvenog
  sistema (8/10) and Pravilnik o uspostavi baze podataka Jedinstvenog sistema, razmjeni podataka sa korisnicima, izvještavanju i planu kontrole
  (22/10). The API lists neither.

## FBiH law on the unified system of registration, control and collection of contributions (MH-1542)

- **Act**: `fbih/zakon-o-jedinstvenom-sistemu-registracije-kontrole-i-naplate-doprinosa`, 42/09 (6. 7. 2009) with 109/12, 86/15, 30/16 and 96/21. Recipe: `scripts/corpus/tax.py --only
  fbih-registration`; edits in `scripts/corpus/amendments/fbih-zakon-o-jedinstvenom-sistemu-registracije-kontrole-i-naplate-doprinosa.json`.
- **Text**: the Tax Administration's Bosnian copies, listed by its API (`https://pufbih.ba/api/regulations/public/all`, entry 'Z5 - Jedinstveni
  sistem registracije, kontrole i naplate doprinosa'): `a6d4e-…_bosanski_jezik.pdf` (42/09), `7140f-…__bs.pdf` (109/12), `0293a-zakon-js-bs.pdf`
  (86/15), `b353b-16-30-…` (30/16), `c1518-zakon-o-izmjeni-js-96-21.pdf` (96/21), all with a text layer. No gazette page read (subscription).
- **Compared**: 42/09, 109/12, 86/15 and 30/16 word for word with the Government's old register (`2009/zakoni/28bos.htm`, `2012/zakoni/32.html`,
  `2015/zakoni/18.html`, `2016/zakoni/9.html`): they agree. 96/21 has no second copy read.
- **Government's register**: on 2026-12-24 `fbihvlada.gov.ba` answered requests with a browser-check page ('One moment, please...', status 200), so
  `fbih_register.py list` printed no law and no error. The pages were read in the Internet Archive's copies
  (`web.archive.org/web/2020id_/http://www.fbihvlada.gov.ba/bosanski/zakoni/…`).
- **Not used**: the Tax Administration's consolidation `490ad-…-preciscen-96-21.pdf`, which misplaces an item of čl. 13 and misprints a fine of
  čl. 30 (`meta.json` notes).
- **Rulebook** under čl. 16 on filing applications for entry in the system (73/09 … 86/26, same API entry): ingested in MH-1554.
- **Amendment check**: act lists of Službene novine FBiH 2009–2026 (`gazette_toc.py --gazette fbih --match 'SISTEMU REGISTRACIJE' --match
  'NAPLATE DOPRINOSA'`): the law and exactly the four amending acts (19. 12. 2012, 6. 11. 2015, 20. 4. 2016, 1. 12. 2021); otherwise only the
  rulebook above, appointments of the board supervising the law's implementation, and decisions on the agreement with the Brčko District on
  controlling pension contributions (36/14). Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.

## FBiH decrees on state aid (MH-2206)

Built by `scripts/corpus/state_aid_bylaws.py`. Read on 2026-12-26. The parent law is the state's: `corpus/sources/state--finance.md`, "Law on the system of state aid (MH-2196)".

| Decree | Text taken | Second text |
|---|---|---|
| 104/13 (30. 12. 2013), notification | State Aid Council, `szdp.gov.ba/data/dokumenti/pdf/…` (Wayback Machine), gazette page, text layer | Ministry's scan `Content/Open/100488` (Serbian version) |
| 41/15 (29. 5. 2015), yearly report | the same | Ministry's `Content/Open/100501`: the same file |
| 27/18 (11. 4. 2018), purpose and criteria | the same | Croatian and Serbian versions, numbers and list labels compared article by article (`--compare`); Ministry's scan `100489`, not read through |
| 27/18, services of general economic interest | the same | Croatian version, compared likewise; Ministry's scan `100504`, not read through |
| 22/25 (26. 3. 2025), de minimis | Federal Ministry of Finance, `https://fmf.gov.ba/Content/Open/102515`, gazette pages, text layer | Croatian version in the same file, compared likewise |

- **Where**: the Ministry lists the decrees and their forms on `https://fmf.gov.ba/Content/Read/drzavna-pomoc`.
- **Repealed, not ingested**: 48/12 with 24/14 (by 41/15 čl. 12), 99/13 (by 27/18 čl. 139), the de minimis decree 27/18 (by 22/25 čl. 21).
- **Not ingested**: the forms of 104/13, 41/15 and 22/25, printed as images (`meta.json` says what each is).
- **Amendment check**: act lists of Službene novine FBiH 2012 to 2026, none for these decrees; 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
