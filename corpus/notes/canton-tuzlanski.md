# Notes on single acts: Tuzlanski kanton

Notes on single acts (or a few acts) of this legal order. The general rules are in `corpus/README.md`; the conventions
for kinds of act in `corpus/conventions/` (the canton's education laws: `corpus/conventions/education.md`, MH-166).
Each section names its acts' directories under `corpus/`.
The Constitution of the canton: `corpus/notes/canton-tuzlanski--constitution.md`.
Declarations of property by officials and the protection of schools: `corpus/notes/canton-tuzlanski--officials-property-and-school-protection.md`.
The social protection law and the law on supplementary rights of veterans: `corpus/notes/canton-tuzlanski--social-protection.md`.
School staff: `corpus/notes/canton-tuzlanski--education.md`.

## Zakon o zdravstvenoj zaštiti Tuzlanskog kantona (MH-168)

Acts: `canton-tuzlanski/zakon-o-zdravstvenoj-zastiti-tuzlanskog-kantona`

- The TK Zakon o zdravstvenoj zaštiti Tuzlanskog kantona (MH-168; 12/25, Serbian edition in Cyrillic, with 2/26 applied:
  čl. 80 st. (4) in its Croatian wording, 'članak 140. stavak (2),' inserted into čl. 220) uses the MH-125 addressees of
  `corpus/conventions/health.md`, the canton's bodies named in English and, in parentheses, in Latin letters
  (transliterated): `canton (Kanton)`, `Assembly (Skupština Kantona)`, `government (Vlada Kantona)`, `ministry
  (Ministarstvo zdravstva Kantona)`, `minister (ministar zdravstva Kantona)`, `Federal Ministry of Health (Federalno
  ministarstvo zdravstva)`, `federal minister (federalni ministar zdravstva)`, `Federation (Federacija)`, `local
  self-government unit (JLS)` with `(council; vijeće JLS)` and `(mayor or municipal head; gradonačelnik/načelnik)`,
  `health care institution` with its kind where the text names one (`health care institution (health centre; dom
  zdravlja)`, `(hospital; bolnica)`, `(cantonal hospital; kantonalna bolnica)`, `(university clinical hospital;
  univerzitetska klinička bolnica)`, `(pharmacy; apoteka)`, `(public)`, `(private)`) and its organs (`health care
  institution (governing board; upravni odbor)`, `(supervisory board; nadzorni odbor)`, `(director; direktor)`, `(expert
  council; stručni savjet)`, `(ethics committee; etički komitet)`, `(professional board; stručni kolegij)`), `founder
  (osnivač)`, `private practice (privatna praksa)`, `health worker (zdravstveni radnik)` (`health worker (doctor)` and the
  like where the text names a profession), `health associate (zdravstveni saradnik)`, `patient (pacijent)`, `employer
  (poslodavac)`, the cantonal institutes by name (`institute of public health (Zavod za javno zdravstvo Kantona)`,
  `institute of occupational medicine (Zavod za medicinu rada Kantona)`, `institute for addiction diseases (Zavod za
  bolesti ovisnosti Kantona)`, `institute of sports medicine (Zavod za sportsku medicinu Kantona)`), `health insurance
  institute (Zavod zdravstvenog osiguranja Kantona)`, `referral centre (referalni centar)`, `accreditation agency
  (AKAZ)`, `chamber (komora)` with its name where the text gives one, `health inspector (kantonalni zdravstveni
  inspektor)`, `Crisis Staff (Krizni štab)`, `faculty (fakultet)` and `faculty (ethics commission; etička komisija
  fakulteta)`, `court`, `responsible person`, `any person`; a group the article singles out follows the word (`patient
  (minor)`). `addressee`, `action` and `conditions` are in English; `quote` is copied verbatim from `articles.jsonl`,
  Latin look-alike letters inside Cyrillic words included ('лицa').
- Lists lettered in Cyrillic ('а)', 'б)', 'ц)' …), printed with dashes or '1.' have no `tač.` form: each item is a
  further norm on the paragraph, the item named at the start of `action` ("(item б) …"), its quote copied from the item;
  the contents of a statute, founding act, contract or plan are one norm and a `covered` record. Lists numbered '1)'
  (the penal provisions čl. 210–218) are cited `tač. N`: one norm per conduct (modality `prohibition`) with the legal
  person's range in `fine_min_km` / `fine_max_km`; the responsible person's, private practitioner's or natural person's
  range is a further norm on the paragraph that names it. A paragraph printed with a number already used (čl. 201, the
  third entry '(2)'; čl. 207, the seventh entry '(6)') is cited on the article (`čl. 201`; coverage unit `čl. 201 ¶3`);
  the unnumbered sentence after čl. 62 st. (4) is a line of st. 4 and is cited there. A provision that states what a
  federal rulebook prescribes ('Правилником федералног министра здравства је прописан …', čl. 136) is a `definition`
  norm naming the rulebook, the federal minister as addressee.
- The law was published on 13. 8. 2025 and entered into force on 21. 8. 2025 (čl. 223, the eighth day); 2/26 was
  published on 12. 2. 2026 and entered into force on 20. 2. 2026 (its čl. 3). Provisions 2/26 wrote carry the condition
  "as replaced by 2/26 (in force 20. 2. 2026)" or "as amended by 2/26 (in force 20. 2. 2026)"; deadlines counted from
  the law's entry into force (čl. 219, 221) carry `deadline_from` "entry into force of the law (21. 8. 2025)". Value keys
  besides those of `corpus/conventions/health.md`: the board and committee shares `count_min_health_workers`,
  `count_min_ministry`, `count_min_nurses`, `count_min_non_medical`, `count_min_non_employees`; `count_per_year` (a
  yearly report or plan); `fraction_max` ("1/3" of full working hours, supplementary work, čl. 169); `period_hours_min` /
  `period_hours_max` (burial, autopsy, čl. 193, 195); `working_days_above` (čl. 159); `prison_months_above` (čl. 161);
  `period_from` (a validity counted from an event, čl. 119); `deadline_date_annual` (a yearly date in words, "31 December
  of the year before", čl. 179).

## Zakon o prostornom uređenju i građenju (MH-172)

Acts: `canton-tuzlanski/zakon-o-prostornom-uredjenju-i-gradjenju`

- The TK Zakon o prostornom uređenju i građenju (MH-172; 6/11, Croatian edition, with 4/13, 15/13, 3/15, 2/16, 4/17, 22/22,
  20/23 and 7/26 applied) mixes Croatian ('članak', 'stavak', 'točka', 'alineja'), Bosnian text of 15/13, 22/22 and 20/23
  ('član', 'stav', 'tačka', 'saglasnost', 'uslov') and Serbian Cyrillic text of 7/26 (čl. 62 st. (2), čl. 65 st. (1),
  čl. 123 st. (3), (4)); `quote` copies each provision in the script it is in. It numbers paragraphs '(1)' and lists items
  'a)' (čl. 1, 8, 26, 27: `tač. a` …), with dashes (most lists), with '1.' (čl. 2, whose 43 definitions are lines '1.' to
  '43.' of its one paragraph, and čl. 150 st. (5)) or 'A)', 'B)', 'C)' (group titles in čl. 25 st. (1)). Lists with dashes
  or '1.' have no `tač.` form: one norm per item on the paragraph (`#cl-2-1`, `#cl-2-1.2`, … for čl. 2, cited `čl. 2`
  since it numbers no paragraph), the item named at the start of `action` ("(indent 3) …", "(definition 12) …"); a
  list of what a document contains, a request must enclose or a body may decide, read whole, can instead be one norm
  whose `action` names every item, with a `covered` record in `coverage.jsonl`. An unnumbered line after a numbered
  paragraph (čl. 46 st. (6), čl. 61 st. (5), čl. 106 st. (3), čl. 105 st. (4), čl. 46 st. (11)) is a line of that paragraph
  and is cited there. čl. 114's first paragraph is unnumbered, its others (2)–(5): the first is cited `čl. 114` (id `#cl-114`; coverage unit `čl. 114 ¶1`), as check_norms reads 'st. 1' only where the act prints '(1)'. čl. 180
  is deleted (15/13; no norm).
- Addressees: `Assembly (Skupština Kantona)`, `government (Vlada Kantona)`, `Ministry (Ministarstvo)` (the cantonal ministry
  for spatial planning, čl. 22), `Federal Ministry (Federalno ministarstvo)`, `Institute for Spatial Planning and Urbanism
  (Zavod za prostorno planiranje i urbanizam)`, `municipality/city (općina/grad)`, `municipal/city council (općinsko/gradsko
  vijeće)`, `mayor or municipal head (općinski/gradski načelnik)`, `competent municipal/city service (nadležna
  općinska/gradska služba)` (the plain 'općina' forms where 20/23 did not add '/grad', e.g. `municipality (općina)`),
  `Ministry or competent municipal/city service` where the text names both ('Ministarstvo, odnosno nadležna općinska
  služba'), `competent authority (nadležni organ)`, `holder of preparation (nosilac pripreme)`, `maker of the plan
  (nosilac izrade)`, `plan council (savjet plana)`, `investor (investitor)`, `designer (projektant)`, `lead designer
  (projektant voditelj)`, `auditor of the design (revident)`, `contractor (izvođač)`, `site manager (voditelj
  građenja)`, `supervising engineer (nadzorni inženjer)`, `supervisor (legal person) (pravna osoba koja obavlja nadzor)`,
  `technical inspection commission (komisija za tehnički pregled)`, `inspector (urbanističko-građevinski inspektor)`,
  `inspection (inspekcija)`, `owner of the building (vlasnik građevine)`, `user of the building (korisnik građevine)`,
  `party (stranka u postupku)`, `interested person (zainteresirana osoba)`, `public enterprises and other competent
  institutions (javna poduzeća i druge nadležne institucije)`, `cadastre authority (organ nadležan za katastar)`,
  `Cantonal Administration for Inspection Affairs (Kantonalna uprava za inspekcijske poslove)`, the fined persons of
  the penal provisions (`investor, legal person`, `investor, natural person`, `responsible person in the legal person
  (odgovorna osoba u pravnoj osobi)`, `contractor, legal person` …, `site manager (voditelj građenja)`), `any person`
  for passive duties that name no actor, and the document or term itself for what a plan, permit or definition is or
  contains (`spatial plan of the Canton (prostorni plan Kantona)`, `zoning plan`, `location information (lokacijska
  informacija)`, `urban planning consent (urbanistička suglasnost)`, `building permit (odobrenje za građenje)`, `use
  permit (odobrenje za upotrebu)`, `main design (glavni projekt)`, `conceptual solution (idejno rješenje)`, …).
  `addressee`, `action` and `conditions` are in English.
- Penal provisions (čl. 163–178): one `prohibition` norm per conduct (each dash item) on the paragraph that lists it, the
  item named in `action`, the legal person's range in `fine_min_km` / `fine_max_km`, `refs` the article the item cites;
  the natural person's and the responsible person's ranges are further norms on the paragraph that sets them (the
  conduct named by reference: "the offences of st. (1)"). Value keys besides the usual ones (`deadline_days`,
  `deadline_years`, `count_min`, …): `area_max_m2`, `height_max_m`, `volume_max_m3`, `power_min_mw` / `power_max_mw`,
  `experience_min_years`, `period_years_min` / `_max`, `term_years`, `deadline_date` (a date in digits, "2017-12-31"),
  `percent_min`; and, each where one provision needs it, `area_min_ha`, `area_min_m2_production` (čl. 62 st. (2), 'преко
  4000 m2'), `area_max_m2_agricultural`, `area_max_m2_auxiliary`, `knee_wall_max_m`, `height_m`, `distance_min_m`,
  `percent_max`, `period_years`, `period_days_min` / `_max` (with `period_days_max_detailed`, the public debate on detailed
  plans, čl. 46 st. (5)), `period_months_above`, `period_months_max`, `extension_months_max`, `deadline_months`,
  `deadline_days_max`, `deadline_days_alt` (čl. 130 st. (4): 30 days from the complete request, or 20 from the commission's
  appointment), `deadline_date_annual` (a yearly date in words), `count_per_year`, `count_per_year_min`,
  `count_parking_per_flat`, `count_min_engineers`, `count_min_workers`, `experience_min_years_engineer`, `ects_min`
  (240, 20/23), `scale_min` (a string, "1:100").
- Validity conditions (MH-172): a provision an amending law wrote, replaced or changed in substance carries the
  condition naming it (above); a provision whose only change is the '/grad' or '/gradski' of 20/23 čl. 2 carries none.
- Read in MH-172 and kept as printed (cross-references that do not point where the context leads, not corrected): čl. 71
  st. (4) 'roku iz stavka (2)' (the 8 days are in st. (3) since 15/13); čl. 107 st. (10) cites 'stavka (1)' for the
  certification, where st. (1) defines nostrification; čl. 110 st. (7) 'odobrenjem za građenje' for the repair permit of
  st. (6); čl. 143 st. (3) 'odobrenje za građenje' in the article on removal permits; čl. 161 st. (2) 'inspektora iz
  stavka (1)', where st. (1) only applies the administrative procedure law; čl. 32 st. (5) gives the Kanton the duty
  that čl. 29 st. (5) gives the Ministry. Misprints: čl. 110 st. (2) 'pribavati'; čl. 120 st. (11) 'o izvršenoj o
  nostrifikaciji'; čl. 32 st. (4) 'Prostorni plan posebnih obilježja'; čl. 46 st. (5) 'Javna rasprava … mogu trajati'.
  The penal provisions cite čl. 94 'stavak 5' and 'stavci 6, 7, 8' (čl. 171, 172), which fits the numbering 15/13 gave
  čl. 94; in 6/11 as published they pointed one paragraph past the contractor's duties (then st. (4)).
- Validity: 6/11 entered into force on 8. 5. 2011 (čl. 185, the eighth day after 30. 4. 2011); provisions an amending
  law wrote carry the condition "as amended by 15/13 (in force 26. 11. 2013)" (or "as inserted by", "as replaced by"):
  4/13 in force 7. 5. 2013, 15/13 26. 11. 2013, 3/15 8. 4. 2015, 2/16 20. 2. 2016, 4/17 14. 3. 2017, 22/22 7. 1. 2023,
  20/23 29. 12. 2023, 7/26 15. 5. 2026 (each the eighth day after publication, the day of publication not counted).

## Health institutions and the health insurance institute (MH-731)

Acts: `canton-tuzlanski/zakon-o-preuzimanju-prava-osnivaca-nad-javnom-zdravstvenom-ustanovom-klinicki-centar-tuzla`,
`canton-tuzlanski/zakon-o-preuzimanju-dijela-osnivackih-prava-i-obaveza-nad-centrom-za-rehabilitaciju-ovisnika-o-psihoaktivnim-supstancama-smoluca`,
`canton-tuzlanski/zakon-o-zavodu-zdravstvenog-osiguranja-tuzlanskog-kantona`

- The UKC founder law (9/97 with 1/98 and 6/02, Bosnian text) and the Zakon o Zavodu zdravstvenog osiguranja (14/99 with
  15/13, 7/15 and 14/16) number no paragraph and cite them by position ('stava 1. ovog člana'): `st. P` is the P-th entry
  of `paragraphs` (`paragraphs_by_position`), an article of one paragraph is cited `čl. N`. Their dash lists have no
  `tač.` form: the competences of the boards, the director and the expert council (UKC čl. 16, 18, 20; Zavod čl. 6, 17,
  19), the board's composition and the uses of budget funds (Zavod čl. 9 st. 2, 16 st. 2) and the grounds of dismissal
  (Zavod čl. 18a) are one norm per item on the paragraph, the item named at the start of `action` ("(indent 3) …"); the
  UKC's list of activities (čl. 6, class titles with their items), its sources of funds (čl. 10a) and the contents of
  each statute (UKC čl. 22 st. 4, Zavod čl. 22 st. 2) are one norm and a `covered` record. The Smoluća law (9/12,
  Cyrillic) numbers its paragraphs '(1)' and its 40 activities '1)' (čl. 5: one norm and a `covered` record).
- Addressees, with the TK health words of MH-168 above: `health care institution (university clinical centre;
  Univerzitetski klinički centar Tuzla)` and its organs `(governing board; upravni odbor)`, `(director; direktor)`,
  `(expert council; stručno vijeće)`, `(organisational unit; organizaciona jedinica)`; `cantonal health insurance
  institute (Zavod zdravstvenog osiguranja Tuzlanskog kantona)` and its `(governing board …)`, `(director …)`, `(expert
  service; stručna služba)`, `(branch office; poslovnica)`; `public institution (JU Centar za rehabilitaciju ovisnika o
  psihoaktivnim supstancama; JU CROPS)`; `Islamic Community in Bosnia and Herzegovina (Islamska zajednica u Bosni i
  Hercegovini)` (the co-founder of the Smoluća centre); `founder (osnivač)`, `Assembly (Skupština Kantona)`, `government
  (Vlada Kantona)`, `ministry (Ministarstvo zdravstva Kantona)`, `minister (ministar zdravstva)`, `canton (Kanton)` (what
  the cantonal budget bears). A passive provision that names no body (Zavod čl. 18 st. 2, 18a, as 7/15 wrote them) gets
  the government, which appoints the director (čl. 18 st. 3), with a condition saying the text names none.
- Validity conditions: a provision an amending law wrote carries "as replaced by 1/98 (in force 6. 2. 1998)", "as
  amended / inserted / replaced by 6/02 (in force 21. 5. 2002)", "… 15/13 (in force 19. 11. 2013)", "… 7/15 (in force
  7. 7. 2015)", "… 14/16 (in force 27. 12. 2016)". The UKC law entered into force on 29. 7. 1997, the Zavod law on
  16. 11. 1999 (each the eighth day after publication); the Smoluća law on 11. 8. 2012 and applies from 1. 1. 2013.
  Transitional duties counted from entry into force carry `deadline_from` "entry into force of the law (…)"; UKC čl.
  25a, which 1/98 inserted, counts its 30 days from 1/98's entry into force (a reading, in its conditions). Value keys
  besides the usual: `diameter_mm` (seals), `count_min_ministry`, `count_insured`, `count_per_year_min`, `ects_min`,
  `ects_min_medicine`, `experience_min_years`, `deadline_days_other_acts` (Zavod čl. 26).
- Status of the UKC law (for the candidate stage): no law repeals it, but the Assembly's decision of 2013 (12/13, item
  398) took over the founder's rights with the Federation under the FBiH Zakon o zdravstvenoj zaštiti 46/10, renamed the
  institution 'JZU Univerzitetsko-klinička bolnica Tuzla' and referred its organs to the federal law; that decision was
  repealed in 2023 (9/23, item 597); 12/25 čl. 221 st. (2), (3) keeps the name 'JZU Univerzitetski klinički centar Tuzla'
  and the management 'as established on the day of entry into force' of 12/25 until the founder's rights are taken
  over. Its norms carry no condition of their own for this (only čl. 1 st. 1 names it); a candidate that sets a norm of
  the 1997 law against 12/25 or the federal law should first settle whether the 1997 law still governs the point
  (for instance the director's appointment, čl. 16 indent 7 and čl. 17 st. 2, against 12/25's rules on directors).
- Kept as printed (meta.json notes): Zavod čl. 18 st. 2 'именује са' (7/15, for 'se'); the paragraphs and indents 6/02
  and 7/15 print without a closing mark; UKC čl. 25 'Pravila Kliničkog centra' (6/02 replaced the word only in čl. 16
  and 22).

## Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona (MH-737)

Acts: `canton-tuzlanski/zakon-o-placama-i-naknadama-policijskih-sluzbenika-tuzlanskog-kantona`

- The law (16/22, Bosnian edition, with 8/26 applied) numbers its paragraphs '(1)' and its lists 'a)'; čl. 22 lists the members of
  the immediate family with dashes; čl. 10 prints a table (pay grade, rank, coefficient), here one line per grade. Norm
  conventions: `corpus/conventions/internal-affairs.md` (MH-737 block).
- Validity: published 8. 9. 2022, in force 16. 9. 2022 (čl. 38, the eighth day); 8/26 published 1. 6. 2026, in force 9. 6. 2026
  (its čl. 3). 8/26 inserted čl. 11 st. (4) (35% special supplement for the criminal police, Cyrillic), renumbered the former
  st. (4) as st. (5), and raised the civilian-clothes allowance of čl. 13 st. (1) from 30% to 50% of the average net salary.
  Deadlines counted from entry into force (čl. 30, 34) carry `deadline_from` "entry into force of the law (16. 9. 2022)".
- The Assembly's authentic interpretation of čl. 6 and 7 (7/24, item 446) applies from the day the law applies (its point IV):
  the signed agreement between the Government and the Union is the sole ground for each year's base (I); the base of čl. 7 st.
  (1) is the one agreed and signed by 31 December of the current year (II); the base of čl. 7 st. (2) is the previous year's
  for at most 90 days, after which, without an agreement, the base of čl. 6 applies (III). The norms of čl. 6 and 7 carry it.
  Point III reads 'the base of čl. 6' as a fallback, although čl. 6 itself only says the Government sets the base (90% of the
  federal calculation) by agreement with the Union; what that fallback amount is, without an agreement, is not settled here.
- For the candidate stage: čl. 36 tač. a) ends the provisions of the Zakon o policijskim službenicima on pay only 'where this
  Law regulates them differently'; the police officials law (`zakon-o-policijskim-sluzbenicima-tuzlanskog-kantona`) still
  prints pay provisions. čl. 11 st. (4) (criminal police, 35%, 8/26) and čl. 11 st. (1)–(3) are separate grounds; the text
  does not say whether they add up. čl. 16 and 21 st. (4) define their family member by čl. 22.


## Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina (MH-740)

Acts: `canton-tuzlanski/zakon-o-uvjetima-i-postupku-legalizacije-bespravno-izgradjenih-gradjevina`

- The official consolidated text 3/26 (Croatian text, with Bosnian words of the amending laws kept: 'rekonstruisana',
  'izdato', 'dejstvo') numbers its paragraphs '(1)' and its lists 'a)' (čl. 7 st. (3), čl. 8, čl. 17: `tač. a` …); čl. 7
  st. (1) lists two documents with dashes (one norm per indent on the paragraph, "(indent 1)", "(indent 2)"); čl. 28 lists
  the eleven consolidated laws '1.' to '11.' (one norm and a `covered` record). čl. 2 prints its four definitions as
  unnumbered lines of one paragraph: four norms on `čl. 2` (`#cl-2`, `#cl-2.2` …), "(definition N)" at the start of
  `action`. čl. 8 (the conditions of legalisation) is a `definition` norm on the article and one per item.
- Addressees, with the MH-172 words above: `Ministry or competent municipal/city authority (Ministarstvo odnosno nadležni
  općinski/gradski organ uprave)` (the cantonal Ministarstvo prostornog uređenja i zaštite okolice, čl. 4, or the
  municipal/city authority, as the text names both nearly everywhere); `competent authority (Ministry or competent
  municipal/city authority)` where a passive provision names no body ('Neće se legalizirati …', čl. 3; čl. 9 st. (1),
  10, 17); `owner of the illegally built building (vlasnik bespravno izgrađene građevine)`; `party` (appeals, čl. 13;
  the applicant, čl. 15 st. (1), 21 st. (4)); `competent inspection (nadležna inspekcija)`; `service providers (pravni
  subjekti ovlašteni za pružanje usluga)` (connections to electricity, water, sewerage, čl. 6); `minister of spatial
  planning and environmental protection`, `mayor or municipal head (općinski načelnik/gradonačelnik)`, `government (Vlada
  Kantona)`, `municipal/city council (općinsko/gradsko vijeće)`; the fined `legal person (pravna osoba)`, `responsible
  person in the legal person (odgovorna osoba kod pravne osobe)` and `natural person (fizička osoba)` (čl. 22, 23: one
  `prohibition` per paragraph, `fine_min_km` / `fine_max_km`).
- Value keys besides the usual: `deadline_date` ("2026-12-31", the request for legalisation, čl. 5 st. (1)); `cutoff_date`
  ("1974-06-01", the buildings built before 1 June 1974, čl. 7 st. (5), 8 tač. d), 14 st. (5)); `cutoff_orthophoto_year`
  (2022: buildings begun or built before the orthophoto images of FBiH of 2022 were made, čl. 3 st. (1), 6 st. (3), 24
  st. (2)); `applies_from_date` ("2026-02-26", čl. 29).
- No validity conditions: the amending laws the text consolidates were not read, so no norm says which law wrote its
  provision. čl. 25 and 26 count from the entry into force of the amending law 5/08 (`deadline_from`), not read.
  MH-902 read the eleven laws afterwards and records in `meta.json` (last note) which one wrote the cut-off dates and
  images of čl. 3 st. (1), 5 st. (1) and (5), 6 st. (3) and 24 st. (2); no norm was changed.
- For the candidate stage: čl. 5 st. (1) sets the deadline for requests at 31. 12. 2026 (with fines for a legal person
  that misses it, čl. 22, and a dismissal as untimely, čl. 5 st. (4)); čl. 3 st. (1) and 24 st. (2) use the 2022
  orthophoto images as the cut-off, while čl. 6 st. (3) still allows, 'until the orthophoto images are finally published',
  a confirmation that the building was begun 'before the day this law entered into force' (words of an earlier amending
  law, its day not stated in the text). čl. 9 st. (1) cites 'članka 8. stavak (1) točke a), c) i d)' though čl. 8 has no
  numbered paragraph (scripts/lint reads '(1)' of an article with one unnumbered paragraph as that paragraph and reports
  nothing). čl. 6 st. (3) cites the FBiH Zakon o upravnom postupku as '2/98 i 48/99', and čl. 13 st. (3) the Zakon o
  upravnom postupku without a gazette. čl. 27 refers questions the law does not regulate to the Zakon o prostornom
  uređenju i građenju (`canton-tuzlanski/zakon-o-prostornom-uredjenju-i-gradjenju`), whose own provisions on illegal
  building and removal apply to buildings not legalised (čl. 5 st. (5)).

## Zakon o državnoj službi u Tuzlanskom kantonu (MH-932)

Acts: `canton-tuzlanski/zakon-o-drzavnoj-sluzbi-u-tuzlanskom-kantonu`

- The official consolidated text 11/24 (Serbian edition, Cyrillic) numbers its paragraphs '(1)' and its lists 'а)', 'б)', 'ц)', 'д)'
  … in Cyrillic. čl. 60 st. (1) nests '1)' … under 'а)' and 'б)'. čl. 28 st. (6) and čl. 30 st. (5) close with an unnumbered line, a
  norm of its own on the paragraph. Norm conventions: `corpus/conventions/internal-affairs.md` (MH-932 block).
- Numbering: the consolidation renumbered the articles after 53 (14/18's čl. 53a is čl. 54; old čl. 54–100 are čl. 55–101; 8/21's
  čl. 100a is čl. 102). A bylaw or law that cites an article after 53 from before 8. 8. 2024 means the number one lower.
- Entry into force: 7/17 on 18. 5. 2017, 10/17 on 7. 7. 2017, 10/18 on 21. 6. 2018, 14/18 on 28. 9. 2018 (applied from 1. 1. 2019),
  8/21 on 11. 5. 2021, 10/22 on 21. 5. 2022, 14/22 on 2. 8. 2022, 17/23 on 11. 11. 2023, 7/24 on 17. 5. 2024. čl. 96–101 are
  transitional provisions of 7/17, čl. 103 and 104 of 8/21, čl. 105–108 of 7/24.
- Scope: civil servants and employees (namještenici) of the Canton, city and municipalities (čl. 2); not the cantonal police (čl. 9
  st. (4)); the heads of administrations and the advisers are not civil servants but the law governs their status (čl. 9 st. (2),
  (3)). čl. 109 st. (2) says the FBiH Zakon o namještenicima (49/05) stops applying in the Canton.
- For the candidate stage (leads read at extraction; searched in MH-979, `documentation/leads/mh-979-tk-civil-service.md`):
  - References the amendments left behind (`meta.json` notes): čl. 31 st. (10) grants the objection against the decision 'из става
    (8)', the Appeals Board's final one, where st. (9) is meant; čl. 95 st. (10) item б) fines the breach of čl. 31 st. (7) (now the
    rule that an appeal does not suspend, 7/24) instead of st. (8); čl. 95 st. (10) item д) cites čl. 42 st. (8) (the acts the civil
    servant receives) instead of st. (11); čl. 43 st. (5) cites čl. 42 st. (3) (the justified reasons) instead of st. (5), (6). The
    linter does not report them, since the paragraphs exist.
  - čl. 109 st. (2) against the FBiH Zakon o namještenicima čl. 1 and 79 (`fbih/`, MH-792), and the employees' eight-day appeals
    (čl. 74 st. (5), 79) against its čl. 16 (MH-936).
  - čl. 85 st. (1) applies the rules on dismissal and redundancy to employees 'accordingly'; čl. 90 st. (3), (4) moves their appeals
    from the Appeals Board to an Appeals Council once appointed, while čl. 74 st. (5) and 79 name the Appeals Board.
  - čl. 3 st. (2) keeps the 1991 census until Annex 7 is declared implemented; čl. 44 st. (8) ('незадовољава') and čl. 56 st. (1)
    item х) ('негативне') name the same ground in different words; čl. 38 st. (1) item г) bars a candidate against whom any
    criminal proceedings are conducted, a condition čl. 77 does not set for employees.

## Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona (MH-980)

Acts: `canton-tuzlanski/zakon-o-placama-i-naknadama-u-organima-vlasti-tuzlanskog-kantona`

- The law (2/25, Croatian edition, as published) numbers its paragraphs '(1)' and its lists 'a)' (čl. 2 items b) and d) nest '1)', '2)':
  in the norm of their letter). čl. 9, 22 and 23 print tables (pay grade, posts, coefficient), here one line per grade. čl. 23's
  first paragraph has no number while the next is '(2)' and cites it as 'stavka (1)': cited `čl. 23` (ids `#cl-23`, `#cl-23.2` …; the
  second paragraph is `#cl-23-2`). Norm conventions: `corpus/conventions/internal-affairs.md` (MH-980 block).
- Validity: published 29. 1. 2025, in force 30. 1. 2025 (čl. 46, the next day), applied from 1. 1. 2025, before its publication.
  Deadlines counted from entry into force (čl. 43, 44) carry `deadline_from` "entry into force of the law (30. 1. 2025)".
- Readings: čl. 8 st. (6), (7) and (9) set the compensations at 0,7 or one 'utvrđeni obračun' of čl. 5 st. (1), a term the law does not
  define (čl. 5 sets the base and the point): recorded as `salary_bases`. čl. 25 st. (1) tač. a) prints 'od 30% od osnovne plaće',
  read as 30%. čl. 36 counts net salaries 'isplaćene prije oporezivanja' (paid before taxation), as printed.
- For the candidate stage (leads read at extraction; searched in MH-1022, `documentation/leads/mh-1022-tk-pay.md`):
  - Against the FBiH Zakon o plaćama i naknadama u organima vlasti (`fbih/`, 45/10, 111/12, 20/17), whose čl. 63 the enacting clause
    names: seniority 0,5% a year (čl. 6 st. (2)), the 70% floor (čl. 6 st. (3)), severance (čl. 16, 35), funeral costs (čl. 34).
  - čl. 8 st. (2) lets the Administrative Commission set the lump sum with no upper limit; čl. 8 st. (8) lets it set the amount of the
    compensations whose amount st. (6) and (7) already fix, and leaves out st. (9).
  - čl. 8 st. (5) names exceptions for the absence of a 'poslanik' only, not of a working body's outside member.
  - čl. 12 st. (3) sends the persons of Chapter II to čl. 26 (paid leave by the collective agreement for civil servants and employees).
  - čl. 27 st. (3) replaces sick pay by the pay during suspension (čl. 67 of the Zakon o državnoj službi, 11/24); čl. 11 has no such rule.
  - čl. 34 st. (3) counts grandchildren, brothers and sisters only with a common household or a duty of support.
  - čl. 42 fines the head of authority only; tač. c) covers čl. 27 to 39, not čl. 26 (paid leave), nor the compensations of Chapter II.
  - The base may not exceed the federal one (čl. 5 st. (2)) only where the government sets it without an agreement.
- Bylaw under čl. 43: the Government's Uredba o utvrđivanju najvišeg iznosa neto plaće (6/25, 1/26, 6/26), not ingested; adopted on
  9. 4. 2025, after the 30 days of čl. 43 had ended.

## Zakon o visokom obrazovanju: final articles of 16/22 and the earlier čl. 62 and 28 (MH-735)

Act: `canton-tuzlanski/zakon-o-visokom-obrazovanju`

Read in MH-735 in the gazette issues the act's `meta.json` names; none of it is in `articles.jsonl` (16/22 čl. 22–27 are
the amending law's own provisions; the 21/21 wording was replaced by 16/22). Files: 2022/SluzenenovineTKbr162022.pdf (SHA-256
`15669ce57896106b124e776c2a77d021bbeee8dc0a2c084627d33495f1fdd345`, as recorded for MH-737) and
2021/SluzbenenovineTKBR21-2021.pdf (`1c90ad0e0b7ddd41a46dfeab711733b28993dd0a6df5409ce4ec1373954fafeb`; the Assembly's file and
the Wayback Machine's capture 20240808043527 are identical).

- **16/22 čl. 22** ('Usklađivanje općih akata i druge obaveze visokoškolskih ustanova'): '(2) U roku iz stava (1) ovog člana,
  senat javne visokoškolske ustanove je obavezan upravnom odboru visokoškolske ustanove dostaviti na mišljenje prijedlog
  statuta kojim se bliže određuje broj članova, sastav i način rada senata. (3) Nakon stupanja na snagu ovog zakona,
  konstituisanje novog saziva senata visokoškolske ustanove moguće je vršiti isključivo u skladu sa ovim zakonom i statutom
  visokoškolske ustanove usklađenim sa ovim zakonom.' St. (1): general acts to be harmonised within six months.
- **16/22 čl. 25** ('Mandat zatečenih članova senata'): '(1) Članovi senata visokoškolske ustanove iz reda akademskog osoblja
  i studenata zatečeni u mandatu u momentu stupanja na snagu ovog zakona ostaju u mandatu, ako visokoškolska ustanova
  drugačije ne odredi svojim statutom. (2) Članu senata javnog univerziteta predstavniku tržišta rada danom stupanja na
  snagu ovog zakona prestaje mandat, …'.
- **16/22 čl. 27**: in force the day after publication (the issue is of 8. 9. 2022). čl. 23, 24 and 26 (lists of study
  programmes, pending procedures, bylaws) do not touch čl. 26, 28 or 62.
- **čl. 62 before 16/22** (21/21): '(1) Senat visokoškolske ustanove je najviši akademski organ. (2) Senat javne
  viskoškolske ustanove čine predstavnici akademskog osoblja, studenata i tržišta rada. (3) Senat javnog univerziteta broji 33
  člana, s tim da iz akademskog osoblja ne može biti više od 27 članova.' So the composition was limited before 16/22 too.
  Whether 7/16 already said so was not read (its PDF gave no text with `pdf_text.py`).
- **čl. 28 before 16/22** (21/21): '(1) Ako se na osnovu inspekcijskog nadzora utvrdi …'; '(2) Ako se uočeni nedostaci mogu
  otkloniti, Ministarstvo će ostaviti rok ne duži od šest mjeseci …'. čl. 26 is the same in 21/21 as now.

## Zakon o oružju i municiji (MH-1645)

Acts: `canton-tuzlanski/zakon-o-oruzju-i-municiji`

- 703 norms on all 90 articles in force (3/25 with 10/26; čl. 27 is repealed). Nine lists (čl. 55 st. 3, 62, 64 st. 3, 70 st. 1, 71 st. 1, 2, 5, 6, 72 st. 2) are one norm that names every item, with a `covered` record.
  Conventions: `corpus/conventions/weapons.md`.
- **Dates.** 3/25: published 17. 2. 2025, in force 19. 3. 2025 (čl. 91, the thirtieth day, the day of publication not counted). 10/26: published 10. 7. 2026, in force 18. 7. 2026 (the eighth day). Both are reckoned.
  So the periods of čl. 81 st. 3 (12 months, legalisation), 82 and 84 (one year) ended on 19. 3. 2026.
- **Citing.** Čl. 7 numbers its sub-items under a letter: one norm each on `tač. a`, `b` or `c`, the item named in `action` ("category B item 9)"). Čl. 10 st. 2 item 'а)' and čl. 76 st. 1 item 'п)' are printed in
  Cyrillic (10/26) and čl. 3 st. 1 'aa)' has two letters: no `tač.` form for the check, so they are norms on the paragraph; `refs` still writes `čl. 10 st. 2 tač. a`.
- **Wrong references kept as printed**, said in `conditions`: čl. 77 st. 1 tač. d and e cite čl. 31 st. 4 and 5 (meant 32); čl. 82 st. 1 tač. f cites čl. 15 st. 3 (meant st. 4); čl. 73 st. 1 tač. c cites čl. 24 (registration),
  not čl. 8 st. 5; čl. 73 st. 1 tač. h cites čl. 57 and 58 for deactivation, not čl. 61 and 62; čl. 30 st. 4 'članka 9. … ovog članka'; čl. 39 st. 5 'stavaka (1) i (2) ovog zakona'. `refs` names the provision meant too.
- **Readings.** Čl. 10 st. 4 lets the approval be given from 18 but says that it 'ne uključuje kupnju i posjedovanje': kept in the condition, not resolved. Čl. 55 st. 4 joins its two grounds of refusal by 'i'. Čl. 6 st. 3 and 48 st. 7
  ('neće se posebno obrazlagati') are a `prohibition` with those words in `conditions`: they could also be read as freeing the police from the duty.
- **Leads**: `documentation/leads/mh-1645-weapons-tk.md` (for MH-1650).

## Zakon o arhivskoj djelatnosti (MH-2134)

Act: `canton-tuzlanski/zakon-o-arhivskoj-djelatnosti` (15/00 with 2/02, 13/11 and 11/21 applied; 388 norms)

- **In force**: the Assembly's gazette list was read again on 2026-12-26 and still ends at 14/26 (15/26 to 21/26 answer 404), which MH-2112 had searched. No adoption of the new law planned for 2026 was found, also not by a web search.
- **Addressees** follow the FBiH law 45/02 (`corpus/notes/fbih.md`, MH-2105) and the Kanton Sarajevo law (MH-2115), with `Archive of Tuzlanski kanton (Arhiv Tuzlanskog kantona; Arhiv)`. The text uses 'imalac', 'stvaralac' and 'vlasnik' and the terms
  'registraturna građa' and 'registraturski materijal' side by side (čl. 3 st. 3 makes the second a part of the first, čl. 4 uses the first for the whole); each norm keeps the word of its provision.
- Paragraphs are cited by position; dashes, '1.' and the Cyrillic letters of čl. 24a are further norms on their paragraph, the Latin letters of čl. 22b and 33a are `tač.`. The task after the dash inside the thirteenth indent of čl. 37 is in that norm.
- **Value keys**: `period_years_min` in čl. 24 and 25 (the material opens after that time) with `period_years_from_birth_min`; `deadline_years` for the handover (čl. 18); `period_years` for terms of office.
- **References that do not fit**, each in the norm's `conditions`: čl. 15 st. 3 (the ruling is in čl. 16), čl. 57 st. 2 (the exam rule is čl. 58 st. 3).
- Leads for the candidate search: `documentation/leads/mh-1715-archive-law.md`.

## Zakon o pružanju besplatne pravne pomoći (MH-2945)

Act: `canton-tuzlanski/zakon-o-pruzanju-besplatne-pravne-pomoci` (17/23; 197 norms). Conventions: `corpus/conventions/legal-profession.md`; the three cantons' laws side by side: `corpus/notes/canton-sarajevo.md`.

- **Readings.** Čl. 14 st. 2: every status needs 'bez imovine u smislu … člana 16. stav (1)', a condition of each item. Čl. 43 st. 2 has a double negation, kept as printed. Čl. 50 st. 2: 'eventualno obavještava' is a `permission`.
- **Leads, not findings**: čl. 13 st. 1 asks every beneficiary for a lack of funds, čl. 14 st. 2 the persons by status only for a lack of property; čl. 16 st. 1 and 4 give two tests of property; čl. 6 st. 1 does not
  list the constitutional appeal and the application to the European Court, which čl. 7 st. 3 covers and čl. 21 st. 2 allows only after the Institute's own representation.
