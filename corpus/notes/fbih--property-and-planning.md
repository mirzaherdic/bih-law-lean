# Notes on single acts: Federation of BiH: land, spatial planning, building, forests, veterinary charges, crafts

Part of `corpus/notes/fbih.md`, which names the other parts; moved here word for word.

## Zakon o prostornom planiranju i korištenju zemljišta na nivou FBiH (MH-501)

Acts: `fbih/zakon-o-prostornom-planiranju-i-koristenju-zemljista-na-nivou-federacije-bosne-i-hercegovine`

- The FBiH Zakon o prostornom planiranju i korištenju zemljišta na nivou FBiH (MH-501) uses these addressees: `Parliament of
  the FBiH`, `Government of the FBiH`, `ministry (Federal Ministry of Spatial Planning; Ministarstvo)`, `federal minister`,
  `cantonal ministry of spatial planning`, `canton`, `cantonal legislature (zakonodavno tijelo kantona)`, `cantonal assembly`,
  `municipal council (općinsko vijeće)`, `municipal service for spatial planning`, `holder of preparation (nosilac pripreme)`,
  `plan maker (nosilac izrade)`, `investor (investitor)`, `new investor`, `owner of the building`, `technical inspection
  commission`, `Commission to Preserve National Monuments (Komisija)`, `federal urban planning inspector`, `federal building
  inspector`, `legal person`, `responsible person`, `natural person`, `official`, `authorised person (ovlašteno lice)`. Its
  paragraphs are unnumbered (`st. P` by position) except in the articles 72/24 wrote; lists printed "1." (čl. 32, 48, 49, 84,
  85) and the unlabelled lists of čl. 22b and 55a have one norm per item on the paragraph (`.2`, `.3`, …). Prison terms are
  `prison_months_min` / `prison_months_max`.

## Zakon o šumama and Uredba o šumama (MH-699)

Acts: `fbih/zakon-o-sumama`, `fbih/uredba-o-sumama`

- Zakon o šumama: 20/02 with 29/03 and 37/04 applied (`meta.json` notes). Paragraphs are unnumbered and cited by position, as 29/03
  counts them; the definitions of čl. 3 ('1.' to '20.', with sub-items 'a)') are list items of its one paragraph; the titles in three
  levels are `part` (the chapter) and `section` ('2.2. … / 2.2.1. …'). 29/03 čl. 1 replaced 'namjenski fond Federacije / kantona' by the
  budgets in fourteen listed paragraphs, case form by case form; the unlisted paragraphs (čl. 17 st. 3, 19 st. 8, 57 st. 1, 59 st. 1,
  61, 71 st. 1 tač. 25) keep the funds, and čl. 4 st. 9, which defined them, no longer does (lead for MH-706).
- Uredba o šumama: 83/09 with 26/10, 38/10 and 60/11 applied; 33/10, an untitled correction in the act list, is not read. Paragraphs
  '(1)', '(2)'; new paragraphs the amending decrees quote without a number get the number they state (`meta.json` notes). 26/10 čl. 2
  renumbered čl. 6 st. 3-7 and left st. 7 citing 'stava 4.' (lead for MH-706).
- End of application: the law six months after the Constitutional Court's judgment U-26/08 (36/09 of 27. 5. 2009), the Uredba six months
  after U-28/10 (34/11 of 6. 6. 2011); both days are reckoned, not printed, so no `validity` block was written.
- Norms (MH-699 the charges and their distribution; MH-706 the rest, `norms_partial` removed): shares are `percent_federation`,
  `percent_canton`, the base rates `rate_percent`, and the Uredba's čl. 47 st. 1 tač. a-c `percent_of_revenue` (points of the base, not
  shares of the charge: 1,0 + 1,0 + 5,0 = the 7% of čl. 33); `conditions` say where 29/03, 26/10, 38/10 or 60/11 wrote the words.
  Penalties are `prohibition` norms with `fine_min_km`/`fine_max_km`; the items of the penalty articles printed '1.', '2.' (Uredba
  čl. 53-56) are further norms on the article. The law's čl. 69 is split by the source's line breaks: the tail
  of item 11 and item 12 are its second paragraph, items 13-19 its third, the responsible person's fine its fourth; the norms cite
  them as printed. The law's čl. 71 st. 1 prints item 26 as '26.' (a further norm on the paragraph).
- MH-706 screened both whole acts (`documentation/screening/mh-706.json`): BIH-0621 ('privatne šume', law čl. 44 st. 1 and 3),
  BIH-0622 (law čl. 67 st. 4), BIH-0623 (law čl. 19 st. 8 and 60 st. 1 tač. c, the funds 29/03 replaced), BIH-0624 to BIH-0626 (Uredba
  čl. 6 st. 7, 53 tač. 6, 56 tač. 3: references 26/10's renumbering of čl. 6 left behind), BIH-0627 (Uredba čl. 4 st. 2 as replaced by
  60/11 and čl. 55 tač. 1, which still names the cantonal administration). The 83/09 text of čl. 4 st. 2 and čl. 6 was read in the
  Ministry's PDF of the gazette pages (the amend.py edits of 60/11 do not record the replaced text). Finite-case schedule:
  `scripts/discovery/schedules/fbih-uredba-sume-4.json`.
- Screened against the payment rulebook's tač. 5.8 (`documentation/screening/mh-699.json`): BIH-0619 (tač. 5.8.6 pays 1% + 1% + 5% of
  the amount of the state forest charge), BIH-0620 (tač. 5.8.3 pays the 80% of the generally beneficial functions charge to the canton of
  the payer's seat, the Uredba to the canton where the revenue was earned). The Ministry's Naputak 44/10 (ingested in MH-705, next section) pays the
  state forest charge '1,0 % od osnovice', etc.

## Naputak o načinu obračunavanja … naknada za zaštitu i unaprjeđenje šuma (MH-705)

Acts: `fbih/naputak-o-nacinu-obracunavanja-rokovima-i-postupku-placanja-naknada-za-zastitu-i-unaprjedjenje-suma`

- 44/10, the federal minister's instruction under the Uredba o šumama čl. 46 st. 5, Croatian text (the Ministry's retyped copy; the act list
  titles it in Bosnian 'Uputstvo … unapređenje šuma'). No articles: points 1.-54., numbered once through chapters I.-VI. and the sections
  A.-I. of chapter III, cited by number ('članka 4. ovog Naputka', point 52). Each point is an entry `čl. N` with its number taken out of the
  text (`part` the chapter, `section` the section of III), not the payment rulebook's layout (its points are numbered per section, 3.3.10)
  nor an entry per chapter (paragraph positions there would not match the point numbers). Items 'a)' are `tač.`; the unnumbered second
  paragraphs of points 14 and 24 are `st. 2`. The form Obrazac ONŠ (point 53) is an image in the source and is not in corpus/.
- Norms (MH-705, 77, every point): the payer of each charge is an `obligation` on the payer the point names (`payer of the charge
  (obveznik uplate naknade)` where the point says only 'obveznik'); the place where the obligation arises, the base and the amount are
  `definition` norms; who sets an amount is `competence`. Shares: `percent_federation`, `percent_canton` (100 where all goes to one budget),
  rates `rate_percent` / `rate_percent_max`, and point 14 st. 1 tač. a-c `percent_of_base` (1,0 + 1,0 + 5,0 of the base of point 13, the
  revenue: the 7% of st. 1, as the Uredba's čl. 47 st. 1); point 47 `day_of_month`.
- BIH-0619 and BIH-0620 (MH-699) were rejected on temporal scope in MH-704 before this ingest, so their `explanation`s are not changed. What
  the Naputak says on them, read here: point 14 st. 1 pays the state forest charge 'ukupno 7 % od osnovice' as '1,0 % od osnovice' to the
  Federation, '1,0 % od osnovice' to the canton and '5,0 % od osnovice' to the municipalities where the revenue was earned, the base being
  the revenue from wood and non-wood products (point 13): so in the Ministry's own instruction the 1 + 1 + 5 are points of the revenue, not
  shares of the charge (for MH-709, which asks whether the payment rulebook's tač. 5.8.6 '1% iznosa' can be read as the base); point 44 pays
  the generally beneficial functions charge 20% Federation and 80% 'proračuna kantona', the canton unnamed, the place of the obligation being
  the municipality where the revenue was earned (point 41) and the payment following that place (point 46), as the Uredba's čl. 48 st. 2.
- Leads, not searched (MH-711): point 40 makes 'sve osobe koje obavljaju samostalnu gospodarsku, profesionalnu i
  drugu djelatnost' pay the generally beneficial functions charge, where the Uredba's čl. 48 st. 1 names legal persons and their parts only
  and čl. 46 st. 5 empowers the Ministry to set the calculation, time limits and procedure; point 47 has such natural persons pay monthly
  by the tenth, the Uredba's čl. 48 st. 2 quarterly; point 14 st. 2 splits the municipalities' 5% by the revenue 'na području općina na
  kojima je izvršena sječa', the Uredba's čl. 47 st. 1 tač. c pays the municipality 'na čijoj teritoriji se ostvaruje prihod'; point 15 pays
  'sukladno točki 13. ove Uredbe' (the Uredba has no points; point 13 of the Naputak is the base, 14 the payment; the linter counts it
  unresolved, 'Uredbe' not being the act's own kind); point 9 cites 'članku 30. stavak 4.' without an act. The Naputak was issued under
  the Uredba and no act ending it was found; whether it ended with the Uredba (six months after 34/11) is not settled here.
- MH-711 searched the leads and the whole Naputak against the Uredba (`documentation/screening/mh-711.json`): BIH-0631 (point 40's second
  sentence and point 47, `competence`: an instruction under čl. 46 st. 5 adding payers to čl. 48 st. 1), BIH-0632 (point 22, a year from the decision,
  against čl. 38 st. 6 'prije započinjanja radova'), BIH-0633 (point 14 st. 2, the felling municipalities' key, against čl. 47 st. 1 tač. c). Point 47
  against point 42 is the special rule (schedule `fbih-naputak-sume-47`). Points 9 and 15's references stay mechanical; point 37's 'godinu zakupa'
  (easements) is read as the contract year.

## Veterinary charge rulebooks (MH-707)

Acts: `fbih/pravilnik-o-visini-naknade-i-nacinu-raspodjele-sredstava-za-obavljene-veterinarsko-zdravstvene-preglede-i-kontrolu-na-teritoriji-federacije-bosne-i-hercegovine`
(51/11 with 55/12, 5/16 and 62/21 applied), `fbih/pravilnik-o-visini-i-nacinu-raspodjele-naknada-za-svjedodzbu-o-zdravstvenom-stanju-zivotinja` (55/12)

- Paragraphs are unnumbered and cited by position, as both acts count them; tables of amounts are rows of their paragraph ('1. - goveda …
  4,00 KM', '1 Medvjed 50,00 KM'), and only lettered top-level lists (51/11 čl. 19, 55/12 čl. 4, 5, 6) have a `tač.` form. 51/11 čl. 23 was
  deleted by 55/12 without renumbering (empty entry, `repealed`). The annexed forms are not ingested; the amendments to them (55/12 čl. 7-8,
  62/21 čl. 3-4) are not applied (`meta.json` notes).
- Norms (MH-707, full): each rate of a tariff is one norm (`amount_km`, the row quoted), payer the owner or user of the registered
  establishment (51/11) or the owner of the animals (55/12, čl. 13) where the article names none; shares `percent_canton`,
  `percent_federation`; `deadline_day_of_month` for 'najkasnije do 10. u mjesecu za protekli mjesec'.
- Who examines: 51/11 čl. 26, the cantonal veterinary inspectors and the veterinarians of veterinary organisations; 55/12 čl. 5 and 10, the
  cantonal inspectors for imported animals in slaughterhouses and quarantine, the veterinary organisations in all other cases. No federal
  inspector examines under either; the charges are public revenue (20% Federation, 80% canton) only for the cantonal inspectors'
  examinations (51/11 čl. 20, 55/12 čl. 8 st. 2-3), otherwise the veterinary organisation's own (51/11 čl. 22 as 55/12 worded it, 55/12
  čl. 8 st. 1). This settles the raw gaps of `fbih-uplata-512` (`documentation/screening/mh-707.json`). Leads for MH-714: 51/11 čl. 22
  reaches čl. 5-18, not čl. 19 (imported consignments); weight bands with a hole (čl. 10 eggs 3.000-5.000 kg) or a shared end point.

## Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata (MH-751)

Acts: `fbih/uredba-o-jedinstvenoj-metodologiji-za-izradu-planskih-dokumenata`

- 63/04 with 50/07 and 84/10 applied (`meta.json` notes). Paragraphs are unnumbered and cited by position; most lists have dashes and no
  `tač.` form. An article of one paragraph is cited `čl. N`. 84/10 inserted čl. 56a to 56d (the zoning plan).
- Norms (MH-751, full): a list is one norm on its paragraph whose `action` names every item, with a `covered` record; the long lists with
  group titles (čl. 21 st. 2 and čl. 51 st. 1, the contents of the projection) have one norm per group, čl. 70 and čl. 79 st. 2 one per part.
- Addressees: `holder of preparation (nosilac pripreme)`, `maker of the plan (nosilac izrade)`, `plan council (savjet plana)`, and the
  document or part a content rule describes (`spatial plan (Prostorni plan)`, `spatial basis (Prostorna osnova)`, `urban basis
  (Urbanistička osnova)`, `zoning plan`, `regulation plan (Regulacioni plan)`, `urban project (Urbanistički projekat)`, `decision on
  implementation of … (odluka o provođenju …)`, `planning document (planski dokument)`). Values: `stage_years`, `programme_years`,
  `report_interval_years`, `count_parts`, `count_phases`, `scale_…` (strings, čl. 73 st. 3).
- Leads for the candidate search (read, not screened): the first stage and its programme of measures, four years in čl. 16 st. 8 and two in
  čl. 23 st. 4, after 84/10 returned only the latter to two; the report on the state in space after four years (čl. 23 st. 5) and the duty
  to make it and new programmes every two years (čl. 23 st. 3); 'tri dijela' before four items (čl. 19); stale references (čl. 27 to the
  Zakon o prostornom uređenju, čl. 24 and others to the Uredba on barriers 10/04, čl. 73 st. 1 to čl. 69–74, čl. 7 st. 3 to st. 1);
  čl. 53 'regulacionog plana' (17th indent) beside 'detaljnog planskog dokumenta' (20th).

## Uredba o prostornim standardima … za sprječavanje arhitektonsko-urbanističkih prepreka (MH-847)

Acts: `fbih/uredba-o-prostornim-standardima-urbanisticko-tehnickim-uvjetima-i-normativima-za-sprjecavanje-stvaranja-prepreka`

- 48/09 (Bosnian version) with 99/14 applied (`meta.json` notes). Paragraphs are unnumbered and cited by position; list items are `tač. N`,
  which the decree also calls 'al.'. The entry `Prilog` holds the annex's text and captions; its drawings and their dimensions are not in the
  text, and no norm is made on it.
- Norms (MH-847, full): one per list item, with measures in `values` (`width_cm_min`, `clear_width_cm_min` for the clear opening of a door,
  `height_cm`, `height_cm_min` / `height_cm_max`, `tactile_width_cm_min`, `turning_diameter_cm_min`, `slope_percent_max`, `lux`; quotas
  '10 % + 1' as `percent` or `percent_min` with `count_plus`). A figure without a bound ('od tačno 90 cm', 'na visini od 120 cm') has no
  `_min`/`_max`. čl. 44 st. 1 has one norm per kind of building (`#cl-44-1`, `.2`, …; the numbers 1) to 17) start again in each group), with the
  accessibility articles it needs in `refs`. In čl. 56 and 57 a norm covers one part of the design.
- Addressees: `those who design and build a building under čl. 5 (…)` for the building conditions, `those who design and build public traffic
  areas (…)` for čl. 37–43, `designer (projekti građevina iz čl. 5)`, `person that controls the design (kontrolor/revident projekta)`, `owner
  of the building (vlasnik građevine)`. The fines of čl. 60–63 are prohibitions with `fine_min_km` / `fine_max_km`.
- Leads for the candidate search (screened in MH-911, `documentation/leads/mh-911-accessibility-decree.md`; drawings are cited from
  the page images):
  - Text against its own figure: slope of a ramp at most 6% (čl. 10 st. 2 tač. 1) and '5-8,3 %' in figures 15 and 27; parking place 375 x 500 and
    625 x 500 cm with 125 cm between (čl. 38) and 370, 150 + 220 and 590 cm with 150 between in figures 33 and 34; corridor of a flat at least 150 cm
    (čl. 22 st. 4 tač. 5) and ≥120 in figures 22 and 23; washbasin at least 60 cm wide (čl. 18 st. 1 tač. 9) and ≥50 in figure 16.
  - Lists: čl. 44 st. 1 needs the public garage only from 300 vehicles, čl. 5 st. 2 tač. 9 names every public garage; bank branches with fewer than
    three counters are sent to čl. 28 (telephones, cash machines), post halls of that size are not; group 16 'sve ostale građevine' names no article.
  - References: čl. 12 st. 4 and 5 cite st. 2 for conditions printed in st. 3; čl. 22 st. 7 counts st. 2 and 3; čl. 26 st. 4 'čl. 1. i 3.' for
    paragraphs; čl. 49 st. 1 'člana 5. stav 1. tačke 1.' for st. 2 (LINT-00155); čl. 58 st. 1 'čl. 55. do 58.', itself included; čl. 64 and 67
    give 10/04 two different titles.
  - Fines: 99/14 čl. 4 replaces '1.000,00 KM' in čl. 63 st. 2, where 48/09 prints 1.500,00 KM. The Croatian version of čl. 60 st. 1 cites
    čl. 64, the Bosnian and Serbian čl. 65. The range for a natural person (1.000 to 3.000 KM, čl. 60 st. 3, čl. 63 st. 3), for a legal person (up to
    10.000 KM) and for a responsible person (up to 5.000 KM) is to be read against the Zakon o prekršajima.
  - Time limits: public and business buildings two years from 4. 8. 2009 (čl. 65 st. 1), outdoor public stairs one year (st. 2), beside čl. 51,
    which asks the conditions of existing buildings only on reconstruction. The cantonal laws give their own limits (TK čl. 83 st. 3: five years).

## Uredba o sadržaju i nosiocima jedinstvenog informacionog sistema … (MH-848)

Acts: `fbih/uredba-o-sadrzaju-i-nosiocima-jedinstvenog-informacionog-sistema-metodologiji-prikupljanja-i-obradi-podataka-te-jedinstvenim-obrascima-na-kojima-se-vode-evidencije`

- 33/07 with 84/10 applied (`meta.json` notes). Paragraphs are unnumbered and cited by position, items are printed "1)". `Prilog 1` (the
  thematic areas and their holders) is a table cited by row (`Prilog 1 tač. 9`); `Prilog 2` (the blank record forms) is not ingested, so
  norms that name it (čl. 11 st. 2, 18, 20) cannot be checked against its content.
- Addressees: `holder of the information system (nosilac informacionog sistema)` (čl. 6: the Federal Ministry, the cantonal ministries, the
  city and municipal bodies), `holder of the thematic area (nosilac tematskog područja)` (Prilog 1), `Federal Ministry of Spatial Planning
  (Federalno ministarstvo prostornog uređenja)`, `cantonal ministry of spatial planning (…)`, `municipal service for spatial planning
  (općinska služba)`. Passive duties whose bearer the decree does not name (čl. 12 st. 1 and 3, 13, 14) are given to both kinds of holder; the
  studies of čl. 19 st. 2 to the executive bodies of st. 3. Values: `deadline_date`, `count_backup_copies`.
- Leads read at ingest, screened in MH-913 (`documentation/leads/mh-913-information-system-decree.md`, BIH-1644): čl. 7 repeats čl. 33 st. 1 and 4 of the Zakon o prostornom planiranju and binds
  municipal services and cantonal ministries (compare the reporting dates and periods of the cantonal laws, and what 'sadržaj' ZDK čl. 53,
  BPK čl. 51 and SBK čl. 96 give the system); the holders of čl. 6 against čl. 31 st. 1 of the Zakon; the deadline of čl. 20 (31. 12. 2013)
  has passed; čl. 1 st. 3 cites 'član 3. stav 8.' of the Zakon, whose čl. 3 has one paragraph with items, the information system being
  item 9; čl. 8 st. 2 is circular after 84/10; Prilog 1 row 8 names a 'ministarstvo okoliša i turizma'; row 14 makes
  cantonal public communal enterprises holders.

## Zakon o obrtu i srodnim djelatnostima (MH-754)

Acts: `fbih/zakon-o-obrtu-i-srodnim-djelatnostima-u-federaciji-bosne-i-hercegovine`

- The FBiH Zakon o obrtu i srodnim djelatnostima (MH-754, 75/21) uses these addressees where they fit: `this Law`, `natural person
  (fizičko lice)` (who wants to perform a craft), `craftsman (obrtnik)`, `craftsman or person performing a related activity (obrtnik
  ili lice koje obavlja srodnu djelatnost)`, `craft manager (voditelj obrta)`, `temporary worker (privremeni radnik)`, `heir of the
  craftsman (nasljednik)`, `competent authority (nadležni organ)` (the municipal or city organ for crafts, čl. 2 tač. h), `minister
  (federalni ministar razvoja, poduzetništva i obrta)`, `Ministry (…)`, `cantonal chamber (kantonalna komora)`, `Chamber
  (Obrtnička komora Federacije BiH)` (its organ after a semicolon), `association of craftsmen (udruženje obrtnika)`, `competent
  inspectorate (nadležna inspekcija)`. Penal items are prohibitions with `fine_min_km` / `fine_max_km`; the fine's lead-in is a
  definition. The grounds for ending a craft (čl. 37) are definitions under the authority's duty to establish the end by decision.
- Where craftsmen are registered: in the Obrtni registar (čl. 2 tač. c, 9, 12, 38, 39), an information system of the federal Ministry in
  which the municipal or city organ acts. The court is named only for the chambers (čl. 55 st. 2, 62 st. 3). The FBiH Zakon o registraciji
  poslovnih subjekata (čl. 3 tač. 9, 5, 6) enters legal persons and subjects a special federal law names, so a craftsman cannot have a
  'rješenje o upisu u sudski registar': BIH-0903 to BIH-0907 (ZDK, KS, ŽZH, TK, HNK building laws).
- The cantonal building laws without a finding (MH-754): Unsko-sanski čl. 124 adds 'odnosno rješenje o obavljanju djelatnosti';
  Bosansko-podrinjski čl. 128 says 'po pravilu'; the Srednjobosanski and Kanton 10 acts do not ask for the document.
- Županija Posavska (MH-1168): BIH-2046. čl. 139 st. 2 frees 'objekte manjeg značaja i mala gradilišta' from some documents, to be fixed
  by a decree of its Ministry that is not in `corpus/`: an open term, which may cover the dwellings of up to 300 m2 of čl. 99 st. 2, but
  not evidently the large buildings on which craftsmen do craft works under čl. 99 st. 4.
- Searched for candidates in MH-845 (`documentation/screening/mh-845.json`, with the leads dropped and why). Whose work a craftsman may use
  depends on the occupation (čl. 7, 8, 23, 39 st. 2: 'samostalno' is set beside 'uz pomoć članova zajedničkog domaćinstva'). The Zakon o
  prekršajima claims priority over other laws (čl. 113 st. 2) although the crafts law is later: BIH-1600.

## Uredba o uređenju gradilišta … and Uredba o tehničkim svojstvima … građevina (MH-912)

Acts: `fbih/uredba-o-uredjenju-gradilista-obaveznoj-dokumentaciji-na-gradilistu-i-sudionicima-u-gradjenju`,
`fbih/uredba-o-tehnickim-svojstvima-koje-gradjevine-moraju-zadovoljavati-u-pogledu-sigurnosti-te-nacinu-koristenja-i-odrzavanja-gradjevina`

- 25a/22 with 42/22, 93/22, 33/24 and 59/25; 29/07 with 51/08 and 99/14 (`meta.json` notes: readings of the amendments, differences from the
  Ministry's consolidations). The four forms of 25a/22 (Obrazac 1–4) are page images nobody has read here; norms that name them carry a condition.
- Paragraphs of the site decree are cited by the printed "(1)", those of the technical decree by position. Items "1)" inside a lettered item
  (čl. 49, 63, 65) have no citation of their own; the norm on the letter names them.
- Norms (MH-912, full): 356 and 45. A list that says one thing is one norm (`covered` in `coverage.jsonl`), a list of duties, enclosures, grounds or
  offences one norm per item. Values: `ects_min`, `experience_min_years`, `count_…_min`, `document_age_days_max`, `period_years`,
  `deadline_days` with `deadline_from`, `fine_min_km` / `fine_max_km`. A rule changed since 25a/22 names the amending act in a condition.
- Addressees: the participants of čl. 39 (investor, designer, auditor, supervisory body, contractor) are kept apart from the `legal person applying
  for designer / contractor`. The technical decree names no actor for the building requirements: `those who design and build a building`.
- Leads for the candidate search: `documentation/leads/mh-912-building-decrees.md`.

## Zakon o građevinskom zemljištu FBiH (MH-1195)

Acts: `fbih/zakon-o-gradjevinskom-zemljistu-federacije-bosne-i-hercegovine`, `fbih/zakon-o-gradjevinskom-zemljistu-federacije-bosne-i-hercegovine-67-05`

- **Text.** 67/05 is the Parliament's law, the whole text again after the High Representative's 25/03; its čl. 97 keeps the old day of entry into force, 16. 5. 2003.
  Paragraphs are unnumbered (`st. P` by position, `paragraphs_by_position`). Items '1.', 'i.)' and dashes have no `tač.` form: one norm per item on the
  paragraph (`.2`, `.3`, …), the item named in `action`.
- **Judgment U-64/17 (94/18).** Čl. 73, 74 and 75 have no text and no norm; the words on the fee for use are taken out of čl. 63 st. 1–3, and the
  norms say so in a condition. What the judgment did not name stands: čl. 1, čl. 83 and čl. 92 still speak of a fee for use. The rent of čl. 64–68 is
  another thing: part of the fee for allotted land, not challenged. A finding on facts before the judgment cites the wording of 67/05 from the
  excerpt `fbih/zakon-o-gradjevinskom-zemljistu-federacije-bosne-i-hercegovine-67-05` (čl. 63, 73–75; title with '(67/05)'; MH-1495); the other
  articles are cited from the act itself. Compared with the cantonal laws: `documentation/leads/mh-1495-fee-for-use.md`.
- **The Law has no rule on whose revenue the fees are**: čl. 63 st. 3 fixes their use only. Leads: `documentation/leads/mh-1195-building-land.md`.
- **Searched in MH-1197** (`documentation/leads/mh-1197-building-land.md`). The Zakon o stvarnim pravima ended its older, different rules on disposal of state-owned land (čl. 370
  st. 1) and prevails in every collision (čl. 371 st. 3), so such pairs are settled; a finding on allotment or rights of use needs a witness from before that law applied. Čl. 81 is printed
  without a 'ne' it very likely lost (BIH-2069, rejected in MH-1492: an error of the text, not a clash of rules).

## Zakon o električnoj energiji: buildings without a building permit (MH-1453)

Act: `fbih/zakon-o-elektricnoj-energiji-federacije-bosne-i-hercegovine` (60/23)

- čl. 78 st. (1) forbids connecting them to the distribution network; st. (2) allows a temporary connection, on a certificate of the body competent for building permits, where no
  planning documents were adopted or the building is being legalised. st. (4) ends it with the conditions for a permanent connection or the removal of the building.
- The planning law's čl. 100 st. 2 punishes approving such a connection and has no such exception. 60/23 is the later law of the same legal order: whether it takes these two cases out of
  the offence is open (BIH-0770, BIH-0946; the candidate search of 60/23).

## Opšti uslovi za isporuku i snabdijevanje električnom energijom: buildings without a building permit (MH-1456)

Act: `fbih/opsti-uslovi-za-isporuku-i-snabdijevanje-elektricnom-energijom` (59/24, 43/25)

- čl. 44 repeats čl. 78 of the Zakon o električnoj energiji, all five paragraphs, with 'ODS' for 'operator distributivnog sistema': the ban, its two exceptions, and the end of a
  temporary connection. čl. 17 st. (1) and čl. 21 st. (2) give such a building an approval (elektroenergetska saglasnost) of limited duration.
- After 43/25, čl. 71 st. (1) has points a) to k), and čl. 74 st. (1) still cites 'od tačke e) do tačke j)', the old labels. FERK's decision of 22. 12. 2026 corrects it to f) to k).
- The Prilog's čl. 1 st. (2) cites čl. 62 st. (4), which does not exist (the record of the inspection is in čl. 63 st. (4)). The linter does not read annexes.

## Zakon o električnoj energiji: norms (MH-1454)

Act: `fbih/zakon-o-elektricnoj-energiji-federacije-bosne-i-hercegovine` (60/23)

- Norms of the whole act; conventions: `corpus/conventions/energy-and-communal-services.md`; leads for the candidate search: `documentation/leads/mh-1454-electricity.md`.
- The penal provisions cite articles without numbered paragraphs as "stav (1)" (čl. 35, 52, 96); `refs` cite them without a paragraph (`čl. 35 tač. d`).
- čl. 171 st. (4) names no event its year runs from, unlike st. (1), (2), (3) and (5): its norms have no `deadline_from`.
- čl. 100 applies also to the public supplier and the supplier of last resort (st. (2)); the norms of st. (1) name only the supplier.

## Opšti uslovi za isporuku i snabdijevanje električnom energijom: norms (MH-1458)

Act: `fbih/opsti-uslovi-za-isporuku-i-snabdijevanje-elektricnom-energijom` (59/24, 43/25)

- Norms of the whole act and the Prilog; conventions: `corpus/conventions/energy-and-communal-services.md`; leads for the candidate search: `documentation/leads/mh-1458-electricity-supply.md`.
- Extracted from the text before FERK's decision of 22. 12. 2026 (not in the act lists up to 100/26, read on 25. 12. 2026). When it is applied (MH-1799), the norms and records of čl. 7, 8, 14, 15, 32, 51,
  56, 59, 62, 63, 66, 74, 81 and 82 must be read again.
- Read as printed: čl. 74 st. (1) with points e) to j) of čl. 71 st. (1); Prilog čl. 1 st. (2) with čl. 62 st. (4), which does not exist. čl. 14 st. (3) and (4) each have a norm, though (4) repeats (3).
- čl. 54 st. (4) and čl. 73 st. (1) name no event their time runs from: no `deadline_from`.

## Zakon o premjeru i katastru nekretnina (MH-1469)

Acts: `fbih/zakon-o-premjeru-i-katastru-nekretnina`

- **Where it applies.** Only where a real property cadastre is established (čl. 198 st. 2, 199, 211). No norm repeats this; a finding must.
- **What the land registers law displaces.** Its čl. 93 leaves this law in force except for recording and registering rights, with a time limit whose reading is open
  (`meta.json`). The norms say so in a condition: 'rule on recording and registering rights: displaced …' on čl. 7, 12, 77, 78, 80 st. 3, 81, 82, chapter IV
  (čl. 97–163), 22, 173 st. 2, 177 st. 4, 199, 203–205, 207; 'in so far as it concerns the recording and registering of rights …' on provisions that also
  govern the cadastre of land and buildings (čl. 1, 3, 5, 8, 13–15, 27 st. 3, 45, 46, 48, most of 68–75, 79, 83, 88–91, 93, 164, 171, 172, 202). The sorting is
  the extraction's reading, not the law's.
- **Fines** (čl. 194–197): one prohibition per item; the amounts are neither in `values` nor in the quotes, since 4/93 and 13/94 are missing.
- **Paragraphs** by position; in čl. 47 and 172 the paragraphs of 61/22 are numbered, so the older ones are cited by the article alone.
- **Bodies** are named as in the text (1984–1990); no act read says who took over which task. Leads: `documentation/leads/mh-1469-cadastre.md`.

## Zakon o premjeru i katastru zemljišta (MH-1473)

Acts: `fbih/zakon-o-premjeru-i-katastru-zemljista`

- **Where it applies.** Only where no real property cadastre is established (`meta.json`). No norm repeats this; a finding must.
- **Text.** 12/87 and 26/90 are applied (MH-1477; they change only the fines of čl. 92–93); 4/93 and 13/94 were not found. After an amendment is applied, reread the norms of the articles it changes.
- **Fines** (čl. 92–94): one prohibition per item; the amounts, those of 26/90, are neither in `values` nor in the quotes of čl. 92 and 93.
- **Paragraphs** by position; in čl. 26 and 60 the paragraphs of 61/22 are numbered, so the older ones are cited by the article alone.
- **Bodies** are named as in the text (1978); no act read says who took over which task. Leads: `documentation/leads/mh-1473-land-cadastre.md`.

## Zakon o veterinarstvu (MH-1634)

`corpus/fbih/zakon-o-veterinarstvu` (46/00): 712 norms on all 154 articles; every paragraph linked. Norm conventions: `corpus/conventions/veterinary.md`.

- The act numbers no paragraph; `st. P` is the P-th entry of `paragraphs`. Three articles are split otherwise than the act counts them. Čl. 2: the law
  has one paragraph with items 1 to 22, but the sentence under item 11 and items 12 to 22 are `st. 2`. Čl. 8: the entries are the OIE list with the
  lead-in of the list of special diseases (`st. 1`), that list in two halves (`st. 2`, `st. 3`) and the Government's power (`st. 4`). Čl. 80: `st. 2`
  joins two sentences, on the Federation and on the canton, that the law probably prints as two paragraphs, so čl. 82 st. 3, which cites st. 2 to 7 of
  čl. 80, counts further than the text does.
- Items are printed "1.", so they have no `tač.` form: norms sit on the paragraph, one per item or one naming all of them.
- Printed references that cannot be meant are kept in the quote and named in `conditions` ("reference as printed: …"): čl. 44 st. 4 and 107 st. 3
  ("stava 2. ovog zakona"), čl. 68 st. 1 (cites itself, čl. 67 st. 1 is meant), čl. 73 st. 2 (cites čl. 73, čl. 72 is meant), čl. 82 st. 3.
- The provision in brackets after an offence is in `refs` as printed; where it seems to be the wrong one, see `documentation/leads/mh-1634-veterinary.md`.
- "5.Veterinarske ustanove", the title over čl. 95, is printed on the last line of čl. 94 st. 2. Item 21 of čl. 95 stands on the line of item 20.
- MH-1634 joined further words the gazette's setting breaks ("med i cine", "Mon i toring", "min i mum"); nothing but spaces and hyphens changed.
- "Privredni prijestup" (čl. 142, 146) is an offence of the time of the act; the Zakon o prekršajima and the Krivični zakon do not name it.
- The state Zakon o veterinarstvu u Bosni i Hercegovini (34/02) is not in the corpus (MH-1637); the FBiH law on veterinary medicines is below (MH-1657).

## Zakon o lijekovima koji se upotrebljavaju u veterinarstvu (MH-1657)

`corpus/fbih/zakon-o-lijekovima-koji-se-upotrebljavaju-u-veterinarstvu` (15/98, 70/08): 186 norms on the 64 articles in force (čl. 30 and 60 are deleted); every paragraph linked, 12 lists with a `covered` record.

- No paragraph is numbered; `st. P` is the P-th entry of `paragraphs`. Lists are printed "1." or with dashes and have no `tač.` form; only čl. 8 st. 1 prints "1)".
- "Ministarstvo" is the Federal Ministry of Agriculture, Water Management and Forestry (čl. 2 st. 2 item 9), "ministar" its Minister (čl. 3 st. 3).
- Čl. 32 st. 2 and 3 are passive; the addressee is taken from čl. 33 st. 2. Where a passive duty names nobody, a condition says so (čl. 5, 11, 27, 28, 39, 55, 64).
- Čl. 40a st. 1 lists two documents with dashes, without "i" or "ili": the text does not say whether both are needed.
- What 70/08 left unaligned (čl. 58 t. 8 against čl. 44) is quoted as printed, with a condition. Leads: `documentation/leads/mh-1657-veterinary-medicines-and-raw-materials.md`.
