# Sources: records that cover several legal orders

Blocks of the per-issue source records that concern several legal orders at once (the lead paragraph of a sweep over every level: what was searched, where, with which recipe), moved unchanged from `corpus/SOURCES.md` by MH-642. Each sits under its issue's heading; the same heading in the legal orders' files (`corpus/sources/<jurisdiction>.md`) holds the rows and notes on that legal order's acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it. Words such as 'above', 'below', 'next section' or 'the RS table' refer to the order of the old single file: look the section up in that index.

## Administrative procedure bylaws (MH-58)

The bylaws the four administrative procedure laws in `corpus/` call for, found by reading every "propisuje", "propisat će /
propisaće", "donijet će" and "bliže se reguliše" clause; searched on 2026-12-14 in the act lists of Službeni glasnik BiH 2002–2026 (act texts free from 2009)
and Službene novine FBiH 2008–2026 (`gazette_toc.py`, issues listing no act unchecked as it reports), on the issuing bodies' sites
and with web searches. Recipe for what is ingested: `scripts/corpus/admin_bylaws.py`.

Office operations (kancelarijsko / uredsko poslovanje), named in the issue: at state level the Odluka o uredskom poslovanju u institucijama BiH
(Council of Ministers, Službeni glasnik BiH 74/14) rests on the Zakon o Vijeću ministara čl. 17 and the Zakon o upravi čl. 107, and the
Uputstvo o načinu vršenja uredskog poslovanja (Minister of Justice, 30/15, amended 7/16 and 52/16) on that Odluka: they do not implement the
administrative procedure law and are left out (a public administration sweep can take them; both are free on sluzbenilist.ba). FBiH has a
Pravilnik o kancelarijskom poslovanju u FBiH (Federal Ministry of Justice, Službene novine FBiH 73/19, listed again in 96/19, amended 91/23);
its legal basis could not be read (subscription). No state, FBiH, RS or Brčko bylaw on electronic delivery under these laws was found.

## Labour bylaws (MH-68, MH-257)

The bylaws the four labour laws in `corpus/` call for, found by reading every "propisuje ministar", "pravilnikom će propisati",
"donijeti propis" and "podzakonski akt" clause (employer `pravilnik o radu` left out). Searched on 2026-12-14 in the act lists of
Službeni glasnik BiH 2004–2026 and Službene novine FBiH 2016–2026 (`gazette_toc.py`), on fmrsp.gov.ba (Federal Ministry of Labour,
"Zakon o radu / Podzakonski akti"), on the RS Ministry of Labour's archived page of labour regulations (vladars.rs, Wayback
Machine snapshot of 25 April 2024), on fbihvlada.gov.ba and skupstinabd.ba. MH-257 re-read Službeni glasnik BiH 2010–2026 for the
maternity and trainees titles and Službene novine FBiH 2016–2026 for the remaining FBiH titles. Where a row says the act lists
show no such act, that is the lists that could be read. Issues with no act list and a PDF that was not conclusive are not covered:
Službeni glasnik BiH 2013/016, 2014/091, 2015/015, 2015/047, 2015/049, 2015/064, 2015/066, 2016/027, 2016/050, 2016/073, 2017/031,
2017/061, 2017/063, 2017/065, 2018/073, 2019/018, 2019/031, 2019/047, 2019/049, 2019/051, 2019/057, 2019/058, 2019/067, 2019/071,
2020/003, 2020/005, 2020/009, 2020/011, 2020/019, 2020/037, 2020/042, 2020/050, 2021/037, 2021/055, 2021/072, 2022/002, 2022/007,
2022/009, 2022/020, 2022/032, 2022/034, 2022/036, 2022/048, 2022/052, 2022/058, 2022/061, 2022/063, 2022/088, 2023/033, 2023/067,
2023/069, 2023/073, 2023/089, 2024/001, 2024/030, 2024/045, 2024/076, 2025/019, 2025/027, 2025/055, 2025/061, 2025/080, 2026/001,
2026/005; Službene novine FBiH 2018/090, 2019/059, 2019/061, 2022/004, 2022/005. Recipe for what is ingested:
`scripts/corpus/labour_bylaws.py`.

The RS Ministry's list also posts occupational-safety rulebooks and shortened-hours orders; those rest on the Zakon o zaštiti na radu, not on the Zakon o radu, and are left to a workplace-safety sweep. Cantonal hiring decrees under FBiH čl. 20a st. 4 belong to the cantonal sweeps.

## Tax laws (MH-73)

Roadmap phase 4, tax sweep, stage 1. Recipes: `scripts/corpus/tax.py` (state, Brčko, FBiH) and `scripts/corpus/rs_tax.py` (RS, MH-289). Searched on 2026-12-14. FBiH (MH-288): the act lists of Službene novine FBiH 2002–2026 (`gazette_toc.py --match "POREZU NA DOHODAK" --match "POREZU NA DOBIT" --match "POREZNOJ UPRAVI"`) list 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22 (Tax Administration), 10/08, 9/10, 44/11, 7/13, 65/13 (income tax), 97/07, 14/08, 39/09 (the earlier profit tax law, repealed) and 15/16, 15/20 (profit tax), and nothing later; issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004–005 list no act (unchecked).

## Tax bylaws (MH-74)

Roadmap phase 4, tax sweep, stage 1b: the main rulebooks of the tax laws in `corpus/` (section above) that an official site
offers as text. Recipe: `scripts/corpus/tax_bylaws.py` (it reuses `labour_bylaws.py`'s cutting, joining and amendment
steps). Searched on 2026-12-15: the Indirect Taxation Authority's WordPress media API (`search=pravilnik`, `uputstvo`,
`precisceni`), the Tax Administration of FBiH's API (`pravilnici`, `uredbe`, `odluke` of entries Z1–Z3), the Wayback CDX
of the RS Ministry of Finance's folders (`vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mf/`, PDFs), the Tax Administration
of RS's media API (`search=pravilnik`, `amortizac`, `transfern`, `odbitku`, `stranih`), and the Wayback CDX of
bdcentral.net. Eleven acts ingested; the rest is filed as a follow-up (see the queue line in `docs/progress.md`). MH-300 ingested the last five RS rulebooks of the profit and income tax laws posted by the Ministry of Finance.

## Company laws (MH-79)

Roadmap phase 4, company sweep, stage 1: the laws on business companies and on the registration of business entities.
Recipe: `scripts/corpus/company.py`. Searched on 2026-12-15: the act lists of Službene novine FBiH 2005–2026 and Službeni
glasnik BiH 2004–2026 (`gazette_toc.py --match "ZAKONA? O PRIVREDNIM DRU[SŠ]TVIMA" --match "REGISTRACIJI POSLOVNIH"`: FBiH
company law since 2015 81/15, 75/21; FBiH registration 27/05, 68/05, 43/09, 63/14, 85/21; state 42/04 only; the issues that list
no act and whose PDF is not conclusive stay unchecked, as the tool prints), the Government
of FBiH's registers of laws (old register 2005–2018, `fbih_register.py list`; new register 2019–2026), the National Assembly of
RS's list of adopted laws (`combine=privrednim društvima`, `combine=registraciji poslovnih`), the Brčko Assembly's register.

## Public procurement laws (MH-110)

Roadmap phase 4, public procurement sweep, stage 1: the laws (the bylaws are MH-111). Recipe: `scripts/corpus/procurement.py`.
BiH has one public procurement law for every level, the state Zakon o javnim nabavkama (čl. 4, 5; čl. 125 st. 2 has it
published in the entity and Brčko gazettes too); the entities and Brčko District have no procurement law of their own, but
each legal order has a concession law, which the sweep covers. Searched on 2026-12-15: the act lists of Službeni glasnik BiH
2014–2026 (`gazette_toc.py --match "JAVNIM NABAVKAMA" --match "KONCESIJ"`), the Parliamentary Assembly's list of unofficial
consolidated texts, the Government of FBiH's old register (2002, 2006), the Brčko Assembly's register. MH-305 read the act lists of Službeni glasnik BiH and of Službene novine FBiH 2002–2026 (`--match KONCESIJ`).

Runner note: `gazette_toc.py` caches whole-issue PDFs of issues whose page lists no act (about 0.5 GB for 2014–2026);
/tmp has a per-user quota on the runner, so give `--cache` a directory on the home disk.

## Concession bylaws (MH-307)

Roadmap phase 4, public procurement sweep, stage 1b, part 2. Recipe: `scripts/corpus/procurement_bylaws.py`. The
delegations were read in the four concession laws in `corpus/`: state (32/02, 56/04) čl. 10 (the Commission's internal
organisation and pay rulebooks), čl. 15 (written instructions for a public hearing, case by case), and the register
the Commission keeps (čl. 19); FBiH (40/02, 61/06) čl. 12 (internal organisation and pay); RS (59/13 …) čl. 25 st. 8,
čl. 31, čl. 35 st. 5, čl. 42, čl. 59 st. 1 and čl. 68 (Uputstvo o procjeni javnog interesa, the ministries' rulebooks
on the concession fee and guarantees, the register rulebook, the assignment rulebook; earlier bylaws apply until then,
čl. 68 st. 4); Brčko (39/25) čl. 5 st. 4 and čl. 65 st. 2 (the Government's rulebook on concession areas, fees and the
notice form, within six months), čl. 59 st. 8 and čl. 65 st. 3 (the register rulebook of the Direkcija za finansije,
within three months). Internal organisation, pay and statute acts of the commissions are left out (they govern the
body, not the concessions). Act lists read 2026-12-15: Službeni glasnik BiH 2012–2026 (`gazette_toc.py --match
KONCESIJ`; 2013/016 unchecked) and 2006 (issues 75 and 82); Službene novine FBiH 2002–2026 (same pattern).

## Banking and AML laws (MH-117)

Roadmap phase 4, banking and AML sweep, stage 1: the laws on banks and banking agencies, the state AML law and the Central Bank
law (the bylaws are MH-118). Recipe: `scripts/corpus/banking.py`. Searched on 2026-12-15: the act lists of Službeni glasnik BiH,
Službene novine FBiH and Službeni glasnik Republike Srpske 2000–2026 (`gazette_toc.py --match PRANJ --match "CENTRALNOJ BANCI"
--match "O BANKAMA" --match "AGENCIJI ZA BANKARSTVO"`), the Government of FBiH's registers (old 2017–2018, new 2019–2026), the
National Assembly of RS's list of adopted laws (`combine=bankama`, `Agenciji za bankarstvo`, `pranja novca`, `Centralnoj banci`),
the Brčko Assembly's register and the Central Bank's site. AML is a state matter since the Zakon o sprečavanju pranja novca 29/04:
the FBiH law 8/00 was repealed by 70/04 and the RS law by 41/05 (act lists); the Brčko law 14/03, still in the Assembly's register, ceased to apply when the state law 29/04 came into force (its čl. 43, read in MH-320; row below).

## Banking and AML bylaws (MH-118)

Roadmap phase 4, banking and AML sweep, stage 1b. Recipe: `scripts/corpus/banking_bylaws.py`. Listed on 2026-12-15 from the act
lists of Službeni glasnik BiH 2014–2026 (`gazette_toc.py --match PRANJ --match TERORIST --match BANKAMA --match BANKARSTV`), Službene
novine FBiH 2017–2026 (`--match BANK --match KREDITN --match KAPITAL --match PRANJ`, issuing body Agencija za bankarstvo FBiH) and
Službeni glasnik Republike Srpske 2013–2026 (the same words, issuing body Агенција за банкарство Републике Српске), and from the two
agencies' pages of bylaws. Texts:

Part 2 (MH-321, 2026-12-15): the same recipe; act lists re-read with `gazette_toc.py` (FBiH 2017–2026, RS 2019–2026, the decisions'
titles). New hooks in `banking_bylaws.py`: `transcription` (a hand transcription of a scan in `scripts/corpus/transcribed/`, with page
markers and [[uncertain]] readings listed in `meta.json`), `replace_lines` and `tables` (tables and formulas the text layer gives cell
by cell, written a row per line with cells joined by " | ", formulas linearised; every replacement named in `meta.json`),
`join_lower` (only lines starting with a lower-case letter continue the line above; capitalised lines are the acts' own unnumbered
sentences), `join_preamble`, `split_titles`, `append_lines`, `title_below_in`, `cyrillic_headings` ("Члaн 24." typed with a Latin
"a"). The FBiH AML decision 79/24 is a 25-page scan with no text layer and no text-layer copy on another official site was found
(fba.ba posts only the scan; the gazette has no free act text): it was rendered with pdf.js and transcribed by hand, page by page.

The agencies' many other decisions (reporting forms, fees, temporary COVID-19 and flood measures, microcredit, leasing and factoring
companies, restructuring) are not main implementing bylaws of the bank laws in the sense of the roadmap and are not listed.

## Health insurance laws (MH-123)

Roadmap phase 4, health insurance sweep, stage 1: the laws on health insurance and the health care laws (which set the
rights to health care that insurance pays for) at every level that has them; the bylaws are MH-124. Recipe:
`scripts/corpus/health_insurance.py` (the FBiH Zakon o zdravstvenom osiguranju: `scripts/corpus/fbih_health_insurance.py`, MH-340; the RS Zakon o obaveznom zdravstvenom osiguranju: `scripts/corpus/rs_health_insurance.py`, MH-341; the RS Zakon o zdravstvenoj zaštiti: `scripts/corpus/rs_health_care.py`, MH-342). Searched on 2026-12-16: the Federal Ministry of Health's law pages
(`fmoh.gov.ba/zakoni/<n>/<slug>`, n = 3 … 24; 1, 2 and 25–30 answer 404), the RS Health Insurance Fund's list of laws
(`zdravstvo-srpske.org/propisi-i-dokumenti/propisi/zakoni/`), the National Assembly of RS's adopted laws (`combine=zdravstvenom
osiguranju`), the Brčko Assembly's register and the act lists of Službeni glasnik BiH 2009–2026, Službene novine FBiH 2010–2026
and Službeni glasnik Republike Srpske 2022–2026 (`gazette_toc.py --match "ZDRAVSTVEN…"`). The FBiH Health Insurance and
Reinsurance Institute (zzofbih.ba) posts no law texts; the Brčko Health Insurance Fund's site was not found. Health is a matter of the
entities and Brčko District: **the state has no health insurance or health care law** (the act lists of Službeni glasnik BiH 2009–2026, `--match ZDRAVSTVEN`, list no such law; issues whose page lists no act and whose PDF was not conclusive, 0–5 a year, are not covered). They list state bylaws for MH-124: the Pravilnik o načinu ostvarivanja zdravstvenog osiguranja osoba kojima je priznata međunarodna zaštita u Bosni i Hercegovini (Ministry for Human Rights and Refugees, 16/17, Pravilnik o dopuni 17/26; an earlier Pravilnik of 54/10).

## Health insurance bylaws (MH-124)

Roadmap phase 4, health insurance sweep, stage 1b: the main implementing bylaws of the health insurance laws, at most
about twelve acts. Recipe: `scripts/corpus/health_insurance_bylaws.py` (the build of `labour_bylaws.py`). Searched on
2026-12-16: the RS Health Insurance Fund's page 'Propisi → Pravilnici' (`zdravstvo-srpske.org/propisi-i-dokumenti/propisi/pravilnici/`;
the page answers scripts with an empty body, its HTML is read through the WordPress API, `/wp-json/wp/v2/pages/25979`; the
site's PDFs and API answers are cut at 4 096 bytes when fetched with curl from the runner, but not with Python's urllib),
the Federal Ministry of Health's pages (`fmoh.gov.ba`, 'Lista zakonskih i podzakonskih akata' and the law page
`/zakoni/4/zakon-o-zdravstvenom-osiguranju`), the FBiH Health Insurance and Reinsurance Institute's documents
(`zzofbih.ba/dokumenti-zavoda/`, `/ostali-dokumenti/`), and the act lists (`gazette_toc.py`) of Službeni glasnik BiH
2009–2026 (`--match ZDRAVSTVEN`), Službene novine FBiH 2008–2026 (health insurance, basic package, co-payment, sick-leave
pay) and Službeni glasnik Republike Srpske 2023–2026 (health insurance, participacija, spriječenost, zdravstvenu zaštitu,
medical devices and rehabilitation, treatment outside RS).

## Health insurance bylaws, part 2 (MH-395)

The rest of MH-124 (above). Recipe: `scripts/corpus/health_insurance_bylaws.py`, extended. Searched on 2026-12-16: the RS
Fund's page 'Propisi → Pravilnici' (WordPress API, as in MH-124; PDFs fetched with Python's urllib), the Wayback Machine
(CDX of the Fund's old folders `zdravstvo-srpske.org/files/` and `/images/`, 3 274 and 134 PDF captures, and of the RS
Ministry of Health and Social Protection's folders `vladars.net|vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mzsz/`, 334 and 203),
web searches for the FBiH acts, which found the gazette pages that the **Uprava za inspekcijske poslove Županije
Zapadnohercegovačke** (the inspection authority of West Herzegovina Canton) posts on `uip-zzh.com/zakoni-detaljno?id=5`
('Legislativa → Inspektorat zdravstva i veterinarstva'; files `/Datoteke/Legislativa/5_<date>_<name>.pdf`, PDFium copies of
the gazette pages with a text layer) and the Sarajevo Canton Ministry of Health's files (`mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/`),
and the act lists of Službeni glasnik Republike Srpske 2023–2026 (`gazette_toc.py --gazette rs`, patterns for standards and
norms, refund, insured status, treatment outside RS and the medicines list; complete except issues 2024/074 and 104, which
list no act) and of Službene novine FBiH 2002–2007 (`--match "OSTVARIVANJA PRAVA IZ OBAVEZNOG" --match "OSNOVNOG PAKETA"`;
2008–2026 were read in MH-124).

## Property and inheritance laws (MH-135)

Roadmap phase 4, inheritance and property sweep, stage 1: the laws on real rights (stvarna prava), inheritance and land
registers at every level that has them; the bylaws are MH-136. Recipe: `scripts/corpus/property.py`. Searched on
2026-12-16: the Brčko Assembly's register, the Government of FBiH's old register (`fbih_register.py list`, 2002–2018) and its
newer yearly registers (2022), the National Assembly of RS's adopted laws (`combine=stvarnim pravima`, `nasljeđivanju`,
`premjeru i katastru`, `zemljišnim knjigama`) and the act lists of Službene novine FBiH 2002–2026 and Službeni glasnik
Republike Srpske 2008–2026 (`gazette_toc.py --match "STVARNIM PRAVIMA" --match NASLJE --match "ZEMLJISNIM KNJIGAMA"`, for RS also
`NASLE`, `PREMJERU I KATASTRU`). Real rights, inheritance and land registers are matters of the entities and Brčko District: **the state has no such law** (the act lists of Službeni glasnik BiH 2009–2026, `--match "STVARNIM PRAVIMA" --match NASLJE --match "ZEMLJISNIM KNJIGAMA" --match VLASNI`, list none; the hits are laws on intellectual property, 40/26, and decisions on the property of the former SFRY; issues whose page lists no act and whose PDF was not conclusive, 0–13 a year, are not covered).

## Property and inheritance bylaws (MH-136)

Roadmap phase 4, inheritance and property sweep, stage 1b: the main implementing bylaws of the laws on real rights,
inheritance, land registers and the cadastre in `corpus/` (MH-135, MH-389–MH-392, MH-402, MH-403). Recipe:
`scripts/corpus/property_bylaws.py` (the build of `labour_bylaws.py`). The laws' own delegations were read first (grep for
'pravilnik', 'propis', 'uputstvo', 'uredb', 'donijet' in each `articles.jsonl`). Searched on 2026-12-16. Amendment checks:
the act lists of Službeni glasnik Republike Srpske 2011–2026 (`gazette_toc.py --gazette rs --match "JAVNOG KONKURSA ZA RASPOLAGANJE" --match "KATASTRA NEPOKRETNOSTI" --match "REGISTRA CIJENA" --match "MASOVNE PROCJENE" --match "FINANSIRANJU KOMISIJA" --match "KATASTRA VODOVA" --match TESTAMENAT`;
1 925 issues, 14 listing no act with an inconclusive PDF, named in each act's notes) and of Službene novine FBiH 2002–2026
(`--match TESTAMENAT --match "JAVNOG KONKURSA" --match OSTAVINSK --match ZEMLJISNOKNJIZN --match "ZEMLJISNE KNJIG" --match "ZEMLJISNIH KNJIGA" --match ETAZN --match "STVARNIM PRAVIMA"`;
2 365 issues; 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 list no act and were not conclusive). Brčko: the Judicial
Commission's list (below); Službeni glasnik Brčko distrikta BiH has no free act lists.

## Property and inheritance bylaws, part 2 (MH-419)

The remainder of MH-136 (above), same recipe (`scripts/corpus/property_bylaws.py`). Searched on 2026-12-16. Amendment checks: the
act lists of Službeni glasnik Republike Srpske 2002–2026 (`gazette_toc.py --gazette rs --from 2002 --to 2026 --match ZEMLJISNO
--match "ULOZENIH UGOVORA" --match KLASIRANJ --match BONITIRANJ --match "KATASTRA VODOVA" --match TESTAMENAT`; 2 988 issues, the
inconclusive ones named in the acts' notes) and, for FBiH, MH-136's scan of Službene novine FBiH 2002–2026 (`ZEMLJISNOKNJIZN`).

## Pension and disability insurance laws (MH-129)

Roadmap phase 4, pensions sweep, stage 1: the laws on pension and disability insurance at every level that has them; the
bylaws are MH-130 (below). Recipe: `scripts/corpus/pension.py`. Searched on 2026-12-16: the Government of FBiH's registers (old
register 2018, `fbih_register.py list 2018 --match PENZIJ`; new register, the yearly 'Hronološki registar zakona' pages
2019–2026), the Parliament of FBiH's 'Usvojeni materijali_2021' folder, the National Assembly of RS's adopted laws
(`combine=penzijskom`, Latin and Cyrillic lists), the Brčko Assembly's register (201 laws) and the act lists of Službeni
glasnik BiH 2009–2026, Službene novine FBiH 2017–2026 and Službeni glasnik Republike Srpske 2011–2026 (`gazette_toc.py
--match PENZIJ --match MIROVIN`). The pension institutes' own sites (FBiH: mio.ba does not resolve; RS: fondpiors.org) did
not answer from the runner; the Wayback Machine holds the RS Fund's uploads of 2025-08, among them a copy of the RS law
and the gazette pages of 103/15, 111/21 and 15/22 (CDX `fondpiors.org/`, `filter=mimetype:application/pdf`; read in MH-393, recipe
`scripts/corpus/rs_pension.py`); the gazette pages of 134/11 and 82/13 are in the RS Ministry of Labour's vladars.net folder (MH-405, see the RS table). Constitutional Court of RS decisions on the RS law (MH-393): the act lists name them by number only
('Одлука број: У-38/12'), so they were searched on ustavnisud.org: the decision list (`Odluke.aspx?tip=1&id=35&cat=13&subcat=39&lang=bos&str=1`)
answers a POST with the hidden fields of a first GET and `DDLKategorija` 70 ('Penzijsko invalidsko osiguranje'), 69 ('Penzije') or
`TBKeyword`; further pages are GETs of `…&str=N` in the same session; decision texts at `OdlukeTxt.aspx?id=<odldet>`. The site
dropped connections after some dozens of requests ('No route to host'); pausing between requests and retrying worked.

## Pension and disability insurance bylaws (MH-130)

Roadmap phase 4, pensions sweep, stage 1b: the main implementing bylaws of the FBiH (13/18 …) and the RS (134/11 …) Zakon o
penzijskom i invalidskom osiguranju; the state and Brčko District have no such law (MH-129, above). Recipe:
`scripts/corpus/pension_bylaws.py` (the build of `labour_bylaws.py`). Searched on 2026-12-16:

- the provisions of the two laws that call for bylaws (FBiH čl. 33, 51, 78, 79, 102, 131; RS čl. 32 st. 5, 34 st. 8, 53
  st. 2, 85 st. 4, 124 st. 2);
- the act lists of Službene novine FBiH 2018–2026 (`gazette_toc.py --gazette fbih --match VJESTACENJ --match "UVECANIM
  TRAJANJEM" --match "PROFESIONALNIH BOLESTI" --match PENZIJ --match INVALIDSK --match "OPCEG BODA"`; 917 issues; not
  conclusive: 2018/090, 2019/059, 061, 2022/004, 005) and of Službeni glasnik Republike Srpske 2012–2026 (the same
  patterns and `--match "TJELESNIH OSTECENJA"`; 1 791 issues; not conclusive: 2012/050, 080, 108; 2014/039, 105; 2016/075,
  099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104);
- the Wayback Machine: the RS Ministry of Labour and Veterans' and Disabled Persons' Protection's folders
  (`vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpb/`, 336 PDFs, and `vladars.rs/…/mpb/`), the RS Pension and Disability
  Insurance Fund (`fondpiors.org`, 372 PDFs), the Federal Ministry of Labour and Social Policy (`fmrsp.gov.ba`, 915 PDFs;
  the site does not answer from the runner) and the Federal Pension Institute (`mio.ba`: no captures, the domain does not
  resolve);
- the West Herzegovina Canton inspection authority's legislation pages (`uip-zzh.com/zakoni-detaljno?id=1…12`; id=1 posts the FBiH law's amending laws and the FBiH Constitutional Court's Presuda U-36/18 on čl. 116,
  Službene novine FBiH 93/19, but no pension bylaw) and web searches for the exact titles.

What was not ingested is filed as MH-414. MH-414 (2026-12-16) searched again: the Pension Fund's live site (`http://www.fondpiors.org`, page of regulations `?page_id=91`, which lists the complete 71/23), the Wayback captures since November 2025 of the Fund's uploads and of the RS Ministry's folders on `vladars.rs` (the drafts of the 103/25 rulebooks), the act lists of Službeni glasnik Republike Srpske 2023–2026 and of Službene novine FBiH 2018–2026, the Sarajevo Canton Ministry of Interior's files and web searches for the exact titles. The Internet Archive was offline for part of the day (CDX and snapshots answered 'Temporarily Offline'), so some queries may deserve a second run.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state, brcko | — | — | No pension and disability insurance law (MH-129) | Not applicable |

## Education bylaws (MH-143)

Roadmap phase 4, education sweep, stage 1b: the main implementing bylaws of the education laws in `corpus/` (MH-142,
MH-240–MH-249), at most about twelve acts. Recipe: `scripts/corpus/education_bylaws.py` (the build of
`labour_bylaws.py`). Searched on 2026-12-16: the RS Ministry of Education and Culture's pages (vladars.rs/vladars.net, not
reachable from the runner, read from the Wayback Machine: the CDX of `…/Ministarstva/mpk/` PDFs, 454 + 116 captures, and
from 2023 on another 382, and its page of secondary-education regulations, `mpk/PAO/Pages/Srednje_obrazovanje.aspx`,
capture of 13 January 2026); JU Gimnazija Prnjavor's 'Propisi' (school copies of gazette pages and of the Ministry's
rulebooks; their text layer lacks most Cyrillic letters); the state agencies APOSO (`aposo.gov.ba`, 'Zakoni i propisi':
only laws, strategies and its internal rulebook) and HEA (`hea.gov.ba/Content/Read/dokumenti-akreditacije`: the Agency's
decisions, rulebooks, instructions and recommendations); sluzbenilist.ba act pages; web searches for Brčko education
bylaws; and the act lists of Službeni glasnik Republike Srpske 2018–2026 (`gazette_toc.py --gazette rs`, patterns for each
title and 'OBRAZOVANJ'; complete except issues 2018/055 and 110, 2020/113, 2021/003, 2022/116, 2024/074 and 104, which
list no act) and of Službeni glasnik BiH 2024–2026 (`--gazette bih`, 'OBRAZOV', 'AKREDIT', 'VISOKOSKOL'; issues listing no act and with
no conclusive PDF unchecked, 2–5 a year), which found the amendment 36/26 of the register rulebook.

## Preschool and adult education laws (MH-418)

Roadmap phase 4, education sweep, a gap found in MH-144: the laws on preschool and on adult education at every level that
has them (FBiH none: education is cantonal, see the FBiH table). Recipe: `scripts/corpus/education.py`. Searched on
2026-12-16: APOSO's media list (`/bs/wp-json/wp/v2/media?search=zakon`, `search=predskol`), the National Assembly of RS's
adopted laws (`combine=predškolskom`, `combine=obrazovanju odraslih`, `combine=odraslih`; law pages give the gazette
numbers), the Brčko Assembly's register (directory listing `https://skupstinabd.ba/3-zakon/ba/`, folders matching 'pred',
'odrasl', 'obrazov', 'vaspit', 'odgoj') and the act lists of Službeni glasnik BiH 2007–2026 and Službeni glasnik Republike
Srpske 2021–2026 (`gazette_toc.py --match PREDSKOLSK --match ODRASLIH`).

## Education bylaws, part 2 (MH-420)

The rest of MH-143 (above), at most about twelve acts; recipe `scripts/corpus/education_bylaws.py`. Searched on
2026-12-16: the act lists of Službeni glasnik Republike Srpske 2018–2026 (`gazette_toc.py --gazette rs`, patterns
'OBRAZOVANJ', 'SKOL', 'UCENIK', 'STRUCNOG ISPITA', 'MATURSK', 'ZAVRSN'; complete except the issues listing no act listed under
MH-143) and of Službeni glasnik BiH 2011–2026 (`--gazette bih`, 'AKREDIT', 'VISOKOSKOL'; 1–13 issues a year listing no act
and with no conclusive PDF unchecked); the Wayback Machine's CDX of the RS Ministry of Education and Culture's folders
(`…/Ministarstva/mpk/*`, `…/mpk/PublishingImages/*`, `…/mpk/Pages/*`, `…/PAO/PublishingImages/Pages/Osnovno_obrazovanje/*`,
on vladars.rs and www.vladars.net) and its captures of the pages 'Средње образовање' (13 January 2026), 'Основно
образовање' (12 August 2025), 'Закони и правилници у образовању' (4 February 2026) and 'Полагање стручног испита' (1
October 2026); the Republic Pedagogical Institute (rpz-rs.org: 'Документациони центар', 'Корисни материјали', no
bylaws); web searches for each title; the HEA's page of accreditation documents. vladars.rs refuses connections from the
runner and from the fetch tool (2026-12-16), so only archived copies could be read.

## FBiH cantons: laws on local self-government (MH-1360)

The cantonal laws under the FBiH Zakon o principima lokalne samouprave 49/06 (framework law; čl. 58 st. 2 gave the cantons six
months to adapt their laws, st. 4 ended the contrary provisions of cantonal laws). Searched on 2026-12-24, on official
sites only; each canton's section in its own file gives files and checks. As a cross-check, the FBiH association of municipalities'
analysis of the status of the local communities of 12. 10. 2022
(https://www.sogfbih.ba/sites/default/files/javni_dokument/2022-12/Analiza%20regulatornog%20statusa%20MZ%2012102022.pdf) lists the ten cantons' laws with
the same first numbers and says that only Unsko-sanski, Posavski and Zapadnohercegovački were adapted to 49/06.

| Canton | Law and gazette numbers | Status |
|---|---|---|
| Unsko-sanski | 8/11 (ended 5/97, 1/98, 2/00, 13/04) | **Ingested** |
| Posavski | 15/19 (ended 7/00) | **Ingested** |
| Tuzlanski | none in force: 6/98, 13/99, 7/02 ended by the law 13/07 | Settled: 49/06 applies directly |
| Zeničko-dobojski | 13/98, 8/00, 2/05 | **Ingested** (MH-1379), amendments applied; scans transcribed |
| Bosansko-podrinjski | 8/97, 17/00 | **Gap** (MH-1379): the archive holds neither issue |
| Srednjobosanski | 1/98 | **Gap**: no official text online |
| Hercegovačko-neretvanski | 4/00 | **Gap**: the gazette's text is not free |
| Zapadnohercegovački | 3/09, 18/11, 11/17 (ended 2/99, 9/00, 5/03, 10/04) | **Ingested**, amendments applied |
| Sarajevo | 22/00 – prečišćeni tekst (19/97, 14/00) | **Ingested**: the official consolidated text |
| Kanton 10 | 4/98, 13/00, 10/05 | **Ingested** (MH-1685), amendments applied; 13/00 is posted by the Cantonal Court in Livno |

## FBiH cantons: laws on weapons and on public order (MH-1625)

Lead of MH-1313: KZ FBiH čl. 371 against cantonal rules on handing weapons in. Searched on 2026-12-24.

| Canton | Weapons | Public order | Status |
|---|---|---|---|
| Unsko-sanski | 15/21, 16/22 | 15/10 | **Ingested** (`canton-unsko-sanski.md`) |
| Zeničko-dobojski | 9/13 – prečišćeni tekst, 1/14, 13/18 | 12/16 – prečišćeni tekst, 6/17, 10/21 | **Ingested** (`canton-zenicko-dobojski.md`) |
| Tuzlanski | 3/25, 10/26 | 9/01, 11/01, 11/07, 14/11, 5/21 | **Ingested** (`canton-tuzlanski.md`) |
| Posavski | 4/18, 11/22, 8/25 (earlier 7/09, 7/10, 9/14) | 2/16, 18/21 (earlier 5/00) | **Ingested** (`canton-posavski.md`, MH-1648) |
| Bosansko-podrinjski | 10/17, 13/19, 11/21, 16/23 (a new law was drafted in June 2026) | 11/14 (ended 10/00, 8/08, 9/08) | **Ingested** in MH-1647 (`canton-bosansko-podrinjski.md`) |
| Srednjobosanski | 12/14, 9/15, 10/22 | 3/10 | **Ingested** in MH-1649 (`canton-srednjobosanski.md`) |
| Hercegovačko-neretvanski | 5/17, 5/20 | 9/09 | **Ingested** (`canton-hercegovacko-neretvanski.md`): public order MH-1649, weapons MH-1675 |
| Zapadnohercegovački | 5/17, 16/18, 9/19, 2/21 (a new law was drafted in April 2026) | 4/09 | **Ingested** (`canton-zapadnohercegovacki--police.md`, MH-1648) |
| Sarajevo | 18/26 (ended 1/18, 13/18, 30/19) | 18/07, 7/08, 34/20 | **Ingested** in MH-1647 (`canton-sarajevo.md`) |
| Kanton 10 | 7/26 (ended 6/13, 8/13, 7/18, 6/21) | 6/23, 7/23 | **Ingested** (`canton-10.md`; public order in MH-1649, weapons in MH-1677) |

The gazette numbers of the rows not ingested come from the ministries' pages and from citations: each is to be checked in the issue itself.

## FBiH cantons: laws on public gatherings (MH-1977)

Gap found in MH-1651: ZDK public order law čl. 1 announces the conditions for public gatherings, and no article lays them down. Searched on 2026-12-25.

| Legal order | Law | Status |
|---|---|---|
| Unsko-sanski | 4/24: mirno okupljanje, javne priredbe | **Ingested** (`canton-unsko-sanski.md`) |
| Zeničko-dobojski | 18/23: mirno okupljanje, javne priredbe | **Ingested** (`canton-zenicko-dobojski.md`) |
| Tuzlanski | 1/12, 11/15: javno okupljanje | **Ingested** (`canton-tuzlanski.md`) |
| Federation | No law of its own found: the act lists of Službene novine FBiH 1996 to 2026 (issues to 100/26; `gazette_toc.py`, 'okuplj', 'skupov', 'skupu') name only a rulebook on the registrars' yearly meeting (55/15) and the appointment of a group to prepare a preliminary draft of a law on public gatherings (11/17). Not conclusive for 72/12, 90/18, 59/19, 61/19, 4/22 and 5/22, whose lists show no act | Nothing to ingest |
| Republic law taken over | Zakon o javnim skupovima, Službene novine SR BiH 41/90, Službeni list RBiH 13/93, 13/94 | Not ingested, no free official text found. ZDK 10/16 čl. 46 ended its application in that canton. **No canton is left without a law of its own** (MH-2000: a law was found and read for each of the ten), so whether it still applies in such a canton does not arise. Only HNK čl. 20 (čl. 21 before 13/08) ends earlier law on the subject without naming it. Whether anything of it remains beside the cantonal laws was not examined, since its text was not found |
| Srednjobosanski | 10/24: mirno okupljanje, javne priredbe | **Ingested** in MH-2000 (`canton-srednjobosanski.md`) |
| Zapadnohercegovački | 17/24: mirno okupljanje, javne priredbe | **Ingested** in MH-2000 (`canton-zapadnohercegovacki--police.md`) |
| Posavski | 13/24: mirno okupljanje, javne priredbe | **Ingested** in MH-2000 (`canton-posavski.md`) |
| Kanton 10 | 5/24: mirno okupljanje, javne priredbe | **Ingested** in MH-2000 (`canton-10--police-and-weapons.md`) |
| Sarajevo | 32/09, 11/11: javno okupljanje | **Ingested** in MH-2000 (`canton-sarajevo--police-and-pay.md`) |
| Bosansko-podrinjski | 11/15: javno okupljanje | **Ingested** in MH-2000 (`canton-bosansko-podrinjski--police-and-pay.md`) |
| Hercegovačko-neretvanski | 4/00, 13/08: javno okupljanje | **Ingested** in MH-2000 (`canton-hercegovacko-neretvanski.md`) |

## Archives: the Federation's decrees and the cantons' laws (MH-2107)

Acts next to the FBiH Zakon o arhivskoj građi 45/02 (MH-2105). Searched on 2026-12-25: the act lists (FBiH, Sarajevo), the Archive of the
Federation's site, the cantons' pages on the Federal Ministry of Culture and Sports' old site and web search. Files named `x/N.pdf` are at
`https://fmks.gov.ba/kultura/legislativa/kantoni/x/N.pdf`: gazette pages or whole issues, live although the site no longer links the folder.

| Legal order | Act | Source | Status |
|---|---|---|---|
| Federation | Decree on archival work in legal persons, 12/03 | arhivfbih.gov.ba, Internet Archive's copy of 19. 6. 2021 (live: 404), SHA-256 `4b15c11f…` | **Ingested**, forms missing |
| Federation | Decree on archival work in administration bodies, 22/03 | The same site, copy of 19. 4. 2022, `82312017…`; compared with the Croatian text with forms, `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/97054`, `055199a6…` | **Ingested**, forms missing |
| Federation | Decree on the archivist's exam, 37/20 | The same site, copy of 19. 6. 2021, `5fe06046…` | **Ingested**, forms missing |
| Sarajevo | Zakon o arhivskoj djelatnosti 50/16 | propisi.ks.gov.ba, Internet Archive's copy of 24. 7. 2022 (live: 404), `fda6a6ec…` | **Ingested**; ended 2/00, 3/05 |
| Srednjobosanski | Zakon o arhivskoj građi 10/01 | `sbk/4.pdf`, scan, `ec01f080…` | **Ingested**, transcribed; amendments not searched. Exam decrees 1/06, 8/06: `sbk/1.pdf`, `sbk/2.pdf` |
| Bosansko-podrinjski | Zakon o arhivskoj građi 11/03 | `bpk/4.pdf`, scan | **Ingested** (MH-2111), transcribed. Exam decree 3/04: `bpk/1.pdf` |
| Unsko-sanski | Zakon o arhivskoj djelatnosti 6/99, 10/03 | `us/3.pdf` (scan), `us/4.pdf` (10/03) | **Ingested** (MH-2111), transcribed, 10/03 applied |
| Zeničko-dobojski | Zakon o arhivskoj građi 4/06 | `zdk/1.pdf`, scan | **Ingested** (MH-2111), transcribed; amendment checks in each canton's own file |
| Tuzlanski | Zakon o arhivskoj djelatnosti 15/00, 2/02, 13/11, 11/21 | The Assembly's issues (skupstinatk.gov.ba) | **Ingested** in MH-2112 (`canton-tuzlanski.md`) |
| Hercegovačko-neretvanski | Zakon o arhivskoj građi 7/04 (not 6/04) | `hnk/2.pdf`, scan | **Ingested** in MH-2112, transcribed (`canton-hercegovacko-neretvanski.md`) |
| Zapadnohercegovački | Zakon o arhivskoj djelatnosti 14/26 (10. 6. 2026) | `https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/zakon-arh-dj.-14-26.pdf` (list: `/Zakoni.aspx`), gazette pp. 852–861 as vector outlines, `56d90a30…`. The copy on uip-zzh.com: HTTP 503, 'Radovi na serveru', also on 2026-12-26 | **Ingested**, transcribed (MH-2113). Ended Zakon o arhivskoj građi 18/99, 9/06 |
| Posavski | Zakon o arhivskoj građi 9/22 (21. 6. 2022) | '2022/Narodne novine ŽP br. 9_ .pdf' in the Government's Proton Drive share, `6f9bbf4d…`. The Ministry's old folder has none (`pk/1` to `10.pdf`); `pk/5.pdf`, Zakon o organizaciji i djelokrugu tijela uprave 4/08, čl. 20: a Županijski arhiv as an independent administrative organisation, its work done by a service of the Government until it is formed | **Ingested** (MH-2113) |
| Kanton 10 | Zakon o arhivskoj građi 10/26 (18. 8. 2026) | `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/166706` (Cantonal Court in Livno), page images, `e408fce8…`; read beside the Government's draft of May 2026, `https://www.vladahbz.com/sadrzaj/slike/objave/2026/05/N-A-C-R-T-Zakona-o-arhivskoj-gradi-Hercegbosanske-zupanije.docx`, `207b6640…`. The Ministry's old folder has none; `k10/10.pdf` (2/96): a Županijski arhiv among the administrative bodies, čl. 21 | **Ingested**, transcribed (MH-2113) |

Where a canton has no archive of its own, decree 22/03 čl. 2 st. 3 makes the Archive of the Federation competent for its administration until one is founded.

**The last three cantons (MH-2113, 2026-12-26).** Recipe: `scripts/corpus/archival_acts_cantons.py`. What pointed to the two unknown laws was the free lists of issues at paragraf.ba, used for the
number only; the texts come from the official files above.

- **The date in the search snippet of 14/26** ('a primjenjivati će se od 1. lipnja 2026') is not the archive law's: it is čl. 37 of the police pay law, which ends on the same page 852. The archive law names no day of application.
- **The law of 1999** is Zakon o arhivskoj građi, Narodne novine ŽZH 18/99, amended 9/06. Not ingested: ended, but čl. 52 of 14/26 keeps it for proceedings begun before. Both issues are open to guests in the gazette's archive (`corpus/SOURCES.md`). Acts under it
  that čl. 48 keeps for now: 15/00, 8/01 (three decrees), 2/07, 2/09, 17/25.
- **Not found**: an earlier archive law of Posavski kanton or Kanton 10. Neither law names one; the older issues of the two gazettes were not searched for it.
- **Not checked**: the gazettes of ŽZH and Kanton 10 after these issues (for subscribers), and ŽP after 15/26.
