# Sources: Federation of BiH: forests, forest charges, veterinary charges

Part of `corpus/sources/fbih.md`, which names the other parts; moved here word for word.

## FBiH Zakon o šumama and Uredba o šumama (MH-699)

The acts the payment rulebook's tač. 5.8.1 and 5.8.8 name for the arrears of forest charges (MH-692 and MH-695 deferred tač. 5.8,
`documentation/screening/mh-692.json`, `mh-695.json`). Recipe: `scripts/corpus/fbih_forests.py` (edits
`scripts/corpus/amendments/fbih-zakon-o-sumama.json`, `fbih-uredba-o-sumama.json`). Searched on 2026-12-20: the Government's old register
(`fbih_register.py list YEAR --match '(?i)šum|sum'`, 2002-2014: the law 20/02 and its two amending acts; no other forest law); the act lists of
Službene novine FBiH 2002-2013 (`gazette_toc.py --gazette fbih --match SUMAMA --match SUMSK --match "^ISPRAVK"`; 2012/072 unchecked; the lists
from 2014 were not read, the Uredba having ended in 2011); the Federal Ministry of Agriculture, Water Management and Forestry
(fmpvs.gov.ba: WordPress media search `/wp-json/wp/v2/media?search=uredb`, which lists its forestry decrees under
`/wp-content/uploads/2017/Sumarstvo-lovstvo/sumarstvo-uredbe/`; the page 'Šumarstvo uredbe' itself, `/sumarstvo-uredbe/`, shows no links
through the API); the Constitutional Court of FBiH (ustavnisudfbih.ba, judgments U-26/08 and U-28/10 with its decisions on their execution,
read as published on its pages). The Government's `/bs/propisi` lists were not needed. The Ministry's server sends no intermediate
certificate (curl: 'unable to get local issuer certificate'); its files are read without checking the chain (`fbih_forests.py` `fetch`).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o šumama | 20/02 (29. 5. 2002) | Government register `https://fbihvlada.gov.ba/bosanski/zakoni/2002/zakoni/13%20boszakon%20o%20sumama.htm` (Bosnian; `13%20hrv_zakon%20o%20sumama.htm` Croatian, not used) | **Ingested** (MH-699) as the base text; repeated word 'da u u roku' (čl. 77) as on the page (LINT-00104) |
| fbih | Zakon o izmjenama i dopunama Zakona o šumama | 29/03 (30. 6. 2003) | Register `2003/zakoni/30bos.htm` | Applied (čl. 4 st. 9, 26 st. 3-4, 28 st. 3, 30 st. 4, 36 st. 2, 42 st. 2, 43 st. 5, 45 st. 3, 47 st. 1, 59 st. 2, 60 st. 1 and 4, 62 st. 1, 71 st. 1: the earmarked funds become the budgets; čl. 60 st. 6 inserted) |
| fbih | Zakon o izmjeni Zakona o šumama | 37/04 (10. 7. 2004) | Register `2004/zakoni/23bos.htm` | Applied (čl. 49 st. 9) |
| fbih | Presuda Ustavnog suda FBiH U-26/08 (14. 4. 2009) | 36/09 (27. 5. 2009) | `https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=97` (with the decision of 22. 2. 2011 that it was not executed) | Read: the law may apply six months from publication (point 2); recorded in `meta.json` notes |
| fbih | Uredba o šumama | 83/09 (30. 12. 2009) | Ministry `https://fmpvs.gov.ba/wp-content/uploads/2017/Sumarstvo-lovstvo/sumarstvo-uredbe/Uredba-o-sumama.pdf` (gazette pages, Latin YU font, `yu_fonts.py`: CCTimesRoman latin-yu) | **Ingested** (MH-699) as the base text |
| fbih | Uredba o izmjenama i dopunama Uredbe o šumama | 26/10 (5. 5. 2010) | Ministry `…/sumarstvo-uredbe/Uredba-o-izmjenama-i-dopunama-Uredbe.pdf` (retyped, headed with the gazette number) | Applied (čl. 3 st. 6, 6 st. 3 with renumbering, 30 st. 4, 39 st. 4, 40 st. 5, 45 st. 7, 46 st. 5, 52 st. 6-8, 59 st. 2, 61) |
| fbih | (correction, untitled 'ISPRAVKU') | 33/10 (7. 6. 2010) | Act list only (text needs a subscription); the Constitutional Court cites the Uredba as '83/09, 26/10, 33/10 i 38/10' | **Not read, not applied** |
| fbih | Uredba o izmjenama Uredbe o šumama | 38/10 (30. 6. 2010) | Ministry `…/sumarstvo-uredbe/Uredba-sum-38-10.pdf` (gazette page, Latin YU font) | Applied (čl. 61) |
| fbih | Uputstvo (Naputak) o načinu obračunavanja, rokovima i postupku plaćanja naknada za zaštitu i unapređenje šuma | 44/10 (28. 7. 2010) | Ministry `https://fmpvs.gov.ba/wp-content/uploads/2017/Sumarstvo-lovstvo/Sumarstvo-pravilnici/naputak4410.pdf` (Croatian text) | Read as a lead; **ingested** in MH-705 (section below); point 14 pays the state forest charge '1,0 % od osnovice' etc. |
| fbih | Presuda Ustavnog suda FBiH U-28/10 (23. 3. 2011) | 34/11 (6. 6. 2011) | `https://www.ustavnisudfbih.ba/hr/open_page_nw.php?l=hr&pid=190` (with the decision of 6. 3. 2012 that it was not executed) | Read: the Uredba may apply six months from publication (point 2); recorded in `meta.json` notes |
| fbih | Uredba o izmjenama i dopunama Uredbe o šumama | 60/11 (adopted 5. 9. 2011) | Ministry `…/sumarstvo-uredbe/uredba-sum-60-11.pdf` (retyped, headed '60/11'); the act list of 60/11 (14. 9. 2011) does not list it | Applied (čl. 4 st. 2-3, 31 st. 1) |

## FBiH Naputak 44/10 on the forest charges (MH-705)

The instruction the Uredba o šumama's čl. 46 st. 5 (26/10) calls for: payer, place, time limit, base, amount and accounts of each of the
Uredba's charges (MH-699 read it as a lead for BIH-0619 and BIH-0620; MH-704 rejected both on temporal scope before this ingest). Recipe:
`scripts/corpus/fbih_forests.py --only instruction`; act `corpus/fbih/naputak-o-nacinu-obracunavanja-rokovima-i-postupku-placanja-naknada-za-zastitu-i-unaprjedjenje-suma`. Searched on 2026-12-20: the Ministry's WordPress media API
(`https://fmpvs.gov.ba/wp-json/wp/v2/media?search=…`: 'naputak', 'uputstvo', 'naknad', 'obracun', '4410', '44-10', 'sumarstvo-pravilnici';
only the Croatian copy below, no Bosnian one); the act lists of Službene novine FBiH 2010-2026 (`gazette_toc.py --gazette fbih --match
"NAKNADA ZA ZASTITU" --match NAPUTAK --match "UPUTSTV.*SUM" --match "NACINU OBRACUNAVANJA, ROKOVIMA"`: 44/10 of 28. 7. 2010 under the
Bosnian title 'UPUTSTVO O NAČINU OBRAČUNAVANJA, ROKOVIMA I POSTUPKU PLAĆANJA NAKNADA ZA ZAŠTITU I UNAPREĐENJE ŠUMA', no amending or
repealing act; the other matches are unrelated veterinary, plant health, railway and medical instructions; issues 2012/072, 2018/090,
2019/059, 061, 2022/004, 005 list no act and stay unchecked). The gazette's own text on sluzbenilist.ba needs a subscription.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Naputak o načinu obračunavanja, rokovima i postupku plaćanja naknada za zaštitu i unaprjeđenje šuma | 44/10 (28. 7. 2010) | Ministry `https://fmpvs.gov.ba/wp-content/uploads/2017/Sumarstvo-lovstvo/Sumarstvo-pravilnici/naputak4410.pdf` (6 pages, Croatian, text layer in Segoe UI, PDF dated 25. 9. 2015; headed 'Službene novine Federacije BiH, broj 44/10'; a retyped copy, not the gazette page) | **Ingested** (MH-705) as the text, points 1-54 as entries `čl. 1` … `čl. 54`; the form Obrazac ONŠ (page 5, a JPEG image, no text layer) read and not ingested |

## FBiH veterinary charge rulebooks (MH-707)

The two rulebooks the payment rulebook cites for the kinds of tač. 5.12.1 rbr. 1 and 4 (tač. 5.12.2, 5.12.5), which MH-700's schedule
`fbih-uplata-512` left with raw gaps (examinations not by the cantonal inspection). Recipe: `scripts/corpus/fbih_veterinary_charges.py`
(edits `scripts/corpus/amendments/fbih-pravilnik-o-visini-naknade-i-nacinu-raspodjele-sredstava-za-obavljene-veterinarsko-zdravstvene-preglede-i-kontrolu-na-teritoriji-federacije-bosne-i-hercegovine.json`;
norms `scripts/corpus/fbih_veterinary_charges_norms.py`). Searched on 2026-12-20: the Federal Ministry of Agriculture, Water Management
and Forestry (fmpvs.gov.ba): the WordPress media search (`/wp-json/wp/v2/media?search=naknad`, `…=pregled`, `…=svjedod`) finds only a draft
new rulebook on the charges ('Propisi u pripremi', `/wp-content/uploads/2017/Veterinarstvo/Propisi-priprema/4-NOVI-PRAVILNIK-O-VISINI-NAKNADE-11-02-2019-bos-za-web-site.pdf`,
not read) and a draft amendment of 2018 (`IZMJENA-PRAVILNIKA-O-NADOKNADI-2018-.pdf`, not read); the page 'Veterinarstvo pravilnici'
(`https://fmpvs.gov.ba/veterinarstvo-pravilnici/`, whose body the pages API returns empty, read as HTML) lists each rulebook with its
gazette number and a PDF of the gazette pages. The same page lists state rulebooks with the same gazette numbers in Službeni glasnik BiH
(51/11 and 6/12 on classical swine fever, 55/12 on BSE status): their files (`7-1vet-prav5111.pdf`, `10-1vet-prav5512.pdf`) are not these
acts. The act lists of Službene novine Federacije BiH 2009-2026 (`gazette_toc.py --gazette fbih --match 'ZDRAVSTVENE PREGLEDE' --match
SVJEDO --match 'STANJU ZIVOTINJA' --match 'VISINI NAKNAD' --match VETERINARSTV`; the act list prints 51/11's title 'VETERINARSKO-
ZDRAVSTVENE' with a space, so match on 'ZDRAVSTVENE PREGLEDE'; issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 list no act):
the four acts below, the rulebooks they replaced (18/09 both; 57/09, 66/09, 5/10, 28/10 the examinations one) and no later amending or
repealing act. The Government's registers (fbihvlada.gov.ba) were not searched: the Ministry's copies are gazette pages. The Ministry's server sends no
intermediate certificate; its files are read without checking the chain (as `fbih_forests.py`).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine | 51/11 (10. 8. 2011) | Ministry `https://fmpvs.gov.ba/wp-content/uploads/2017/Veterinarstvo/Veterinarstvo-pravilnici/vet-prav5111.pdf` (gazette pages 22-, Bosnian, Croatian and Serbian texts; Latin YU font CC-TimesRoman, the Serbian in Times-C; also a decision of the Ministry of Finance on the same pages) | **Ingested** (MH-707) as the base text, Bosnian; read with a word gap of 0.08 em (the Bosnian columns are justified tightly); 'od5do10t' and like spots set apart, checked against the Croatian text |
| fbih | Pravilnik o izmjenama i dopunama Pravilnika o visini naknade … | 55/12 (27. 6. 2012), no. 1212 | Ministry `…/Veterinarstvo-pravilnici/vet-prav5512a.pdf` (gazette pages, Unicode; also holds no. 1213 below) | Applied (čl. 21 st. 1, 22, 23 deleted, 24, 25, 28); čl. 7-8 change the forms, not applied |
| fbih | Pravilnik o izmjenama i dopunama Pravilnika o visini naknade … | 5/16 (22. 1. 2016), no. 107 | Ministry `…/Veterinarstvo-pravilnici/vet-prav516a.pdf` (gazette page 121) | Applied (čl. 3 alineja 2, 24 st. 2, new st. 3) |
| fbih | Pravilnik o izmjenama Pravilnika o visini i načinu raspodjele sredstava … (title without 'naknade') | 62/21 (6. 8. 2021) | Ministry `https://fmpvs.gov.ba/wp-content/uploads/2021/08/vet-prav6221.pdf` (two gazette pages; the first cut by the crop box, the second holds the act in three languages) | Applied (čl. 27 alineja 2 deleted, čl. 28 replaced); čl. 3-4 change the forms, not applied. Not cited by the payment rulebook |
| fbih | Pravilnik o visini i načinu raspodjele naknada za svjedodžbu o zdravstvenom stanju životinja | 55/12 (27. 6. 2012), no. 1213 | Ministry `…/Veterinarstvo-pravilnici/vet-prav5512.pdf` (gazette pages 76-, three languages; the Bosnian text agrees line for line with the copy in `vet-prav5512a.pdf`) | **Ingested** (MH-707) as published; the table of čl. 3 set back to its rows by the baselines of the page |
