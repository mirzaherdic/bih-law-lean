# Notes on single acts: Kanton 10 / Hercegbosanska županija

Notes on single acts (or a few acts) of this legal order. The general rules are in `corpus/README.md`; the conventions
for kinds of act in `corpus/conventions/` (education laws: `corpus/conventions/education.md`, MH-229). Each section
names its acts' directories under `corpus/`.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/notes/canton-10--social-protection.md`: social protection, employment mediation, child and maternity allowances, and their bylaws.

## Education laws (MH-229)

Acts: `canton-10/zakon-o-osnovnom-skolstvu`, `canton-10/zakon-o-srednjem-skolstvu`, `canton-10/zakon-o-visokom-obrazovanju`

- The Kanton 10 school laws (MH-229; Zakon o osnovnom školstvu and Zakon o srednjem školstvu, 12/04 with 12/08 applied)
  were first enacted by the High Representative (Odluke 292/04 and 293/04, Narodne novine HBŽ 7/04) 'na privremenom
  temelju, sve dok ga Skupština Kantona 10 ne usvoji u istom obliku'; the Assembly adopted them on 30. 11. 2004 with
  changes (12/04). The corpus text is the 12/04 text, built from 7/04 with every difference read on the 12/04 scan
  (`scripts/corpus/hbz_education.py`, `scripts/corpus/hbz_readings/`); 7/04 is not an act of its own here. Both laws
  number no paragraph and cite them by position. The secondary law's 12/08 deleted čl. 15 and renumbered čl. 16–119 as
  15–118 without changing the numbers its text cites (čl. 47, repealed since, cited 'članka 46. stavka 3.', čl. 115 cites 'članku 61.' and
  'članku 64.' in the 12/04 sense: read with the provision they seem to mean, as the norms' conditions say). The higher
  education law 9/09 comes from the gazette's own file, a text layer with no page image: its conversion slips are kept,
  and the heading 'Članak 8.', missing from the layer, is restored. Its text follows the same template as the ŽZH Zakon o
  visokom obrazovanju 10/09 (`canton-zapadnohercegovacki/zakon-o-visokom-obrazovanju`), with different article numbers
  (our čl. N+3 is often ŽZH čl. N) and wording in many places.

## Preschool, adult education, recognition, education inspection and research laws (MH-827)

Acts: `canton-10/zakon-o-predskolskom-odgoju-i-obrazovanju`, `canton-10/zakon-o-obrazovanju-odraslih`,
`canton-10/zakon-o-nostrifikaciji-i-ekvivalenciji-obrazovnih-isprava`, `canton-10/zakon-o-prosvjetnoj-inspekciji`,
`canton-10/zakon-o-znanstvenoistrazivackoj-djelatnosti`

- The Kanton 10 preschool, adult education, recognition, education inspection and research laws (MH-827; 8/09, 1/17, 11/06
  with 5/09, 9/14 with 10/26, 5/99) come from the gazette pages the Ministry posts (`scripts/corpus/hbz_education_other.py`).
  The preschool, recognition and research laws number no or few paragraphs and are cited by position.
- **1/17 čl. 41 repeals adult education articles of the two school laws** from 8. 2. 2017 (applied in MH-882; `meta.json`
  `repealed`, the articles kept without text): čl. 75 and 76 of `canton-10/zakon-o-osnovnom-skolstvu` and čl. 46–49 of
  `canton-10/zakon-o-srednjem-skolstvu`. **The numbers for the secondary law are wrong for their purpose**: 12/08 had
  renumbered the part on adult education from čl. 46–49 to čl. 45–48, and čl. 49 is the school's statute. The corpus applies the
  words as printed and does not correct them: čl. 45 stays (its norms carry a condition saying so) and čl. 49 is empty (its text is
  in the `meta.json` notes). By its purpose the repeal would end čl. 45–48 and leave čl. 49. A finding that needs čl. 45 in force
  or čl. 49 repealed must name that reading as its doubt. 1/17 čl. 42 st. 4 lets participants who had started before finish under the
  earlier rules.
- 10/26 changed the inspection law from 26. 8. 2026: its norms carry a condition naming it. The former čl. 10 st. (11) ran on
  without a full stop into sentences on starting proceedings; the replacement is read as covering the whole paragraph.
- The research law dates from 1999; its 'Ministarstvo' is the Ministarstvo društvenih djelatnosti.

## School standards, teachers' workload and class size (MH-3194)

Acts: `canton-10/odluka-o-pedagoskim-standardima-osnovnog-skolstva`,
`canton-10/pravilnik-o-normi-neposrednog-odgojno-obrazovnog-rada-u-osnovnoj-skoli` (7/06) and the same slug with `-12-03`,
`canton-10/pravilnik-o-normi-rada-nastavnika-i-drugih-djelatnika-u-srednjoskolskoj-ustanovi`,
`canton-10/pravilnik-o-broju-ucenika-u-razrednom-odjelu-u-osnovnoj-skoli` and `…-u-srednjim-skolama`

- **Two primary workload rulebooks of the same title**: 7/06 repeals only 13/99, not 12/03. Most of 12/03 returns in 7/06, but its staffing
  by number of pupils (čl. 13–15) does not. Whether 12/03 still applies is open; a finding that needs it must name that as its doubt.
- **1/24 cites the rulebook it amends as '12/04'** (the number of the school law). It is applied to 7/06.
- Class size is regulated by the decision 9/02 (čl. 4: as a rule 25, at most 30; older than the nine-year school) and by the rulebook 5/21
  (14 to 28), which does not mention the decision. The primary school law čl. 8 leaves the standard to the Government.
- Tables are given row by row, cells divided by ' | '. Three tables of the primary rulebook 7/06 print
  40 hours where their rows give 39 (čl. 10, pedagogue), 45 (čl. 11, speech therapist) and 37 (čl. 13, secretary); read on the page.
- **Norms (MH-3509).** Čl. 10, 12 and 13 of the primary rulebook 7/06 and čl. 15 to 17 of the secondary one title their tables "1.", "2.", …, which
  `check_norms.py` reads as paragraph numbers: a paragraph that its position does not reach is cited on the article, with "paragraph N of the article,
  counted by position" as a condition. Every norm of 12/03 has the condition that its force is open. What came of the leads: `documentation/leads/mh-3509-k10-school-standards.md`.

## Qualifications of school staff (MH-3510)

Acts: `canton-10/pravilnik-o-strucnoj-i-pedagoskoj-spremi-ucitelja-i-strucnih-suradnika-u-osnovnom-skolstvu` and
`canton-10/pravilnik-o-strucnoj-spremi-i-pedagosko-psiholoskom-obrazovanju-nastavnika-u-srednjem-skolstvu` (both 1/12 with amendments)

- **Dates.** 1/14, 6/19, 2/20 and 5/20 are in force from their adoption (29. 11. 2013, 21. 6. 2019, 31. 1. 2020, 17. 6. 2020), before their publication.
- **Primary čl. 3** has no opening sentence since 1/14: who must have the listed degrees follows from the points alone.
- **Primary čl. 4**: three versions, 1/12, 3/12 (from June 2012) and 1/14 (from 29. 11. 2013); the text is the last.
- **Wrong references**: primary čl. 7 st. 3 names point 18 for religious teachers (they are point 19); secondary čl. 2 st. 2 names 'stavka 1. i 2.' where one
  paragraph precedes it. Secondary čl. 5 has points 26 and 27 twice.
- **Secondary čl. 3**: the degree added by 5/20 stands before point 1 by our reading; the amendment names no point.
- The twin rulebooks of Posavina (MH-3198) have much of the same text.

## Internal affairs laws (MH-233)

Acts: `canton-10/zakon-o-unutarnjim-poslovima-kantona-10`, `canton-10/zakon-o-policijskim-sluzbenicima-kantona-10`

- The Kanton 10 internal affairs laws (MH-233; Zakon o unutarnjim poslovima Kantona 10 and Zakon o policijskim
  službenicima Kantona 10, both 11/23, with 10/26 applied in MH-1686) print the slips of the OCR-like source they were typeset from ('Bili'
  for 'BiH', 'I Icrcegovini', 'stavka (I)', 'ureduju', 'jrolicijski', 'Hercegbosanske upanije'); `articles.jsonl` keeps
  them, quotes copy them, and norms give the intended word in `action` or `conditions` where it matters. Paragraph
  numbers misprinted '(l)', '1)' or '(1 )' (police law čl. 43, 59, 80, 88, 109, 111, 115, 116: the first paragraph) and
  '(.2)', '(3 ', '(5 )' (interior law čl. 22; police law čl. 69, 80) are not read as numbers: those paragraphs are `¶` units,
  cited on the article. The police law's čl. 133 prints its paragraphs '1)' to '6)' and is one entry. Internal references
  that do not resolve as printed (interior law čl. 11 st. (1) 'članka 23. stavak (1)', čl. 25 st. (4)–(5) 'stavka (3)
  točka 1)' for tač. l, čl. 85 tač. c 'članak 53.' for čl. 54; police law čl. 58 st. (2) 'točke 1)', čl. 89 st. (1)
  'stavaka (3), (4) i (5) ovog članka', čl. 133 item 4 'članka 58. stavak (I) točka b)') are encoded as printed with the
  reading in the norm's conditions. The police officials law sets its article titles without parentheses (in `heading`).
- 10/26 (MH-1686): police law čl. 89 st. (3) is deleted and st. (4)–(7) are now (3)–(6), but st. (1) still cites the old numbers; čl. 107 st. (3)
  is printed '(4)' in 10/26; the new article is cited `čl. 119a`. The readings are in `meta.json` notes.

## Spatial planning and construction laws (MH-235)

Acts: `canton-10/zakon-o-prostornom-uredjenju`, `canton-10/zakon-o-gradjenju`

- The Kanton 10 spatial planning and construction laws (MH-235; Zakon o prostornom uređenju 12/14 and Zakon o građenju
  3/16, both as published; Croatian text: 'članak', 'stavak', 'točka') use the norm conventions of the ŽZH laws (MH-217,
  `corpus/notes/canton-zapadnohercegovacki.md`): lettered items are `tač. a`; lists printed '1.', with dashes or with
  sub-items '27.1.' (Zakon o građenju čl. 2, the definitions; čl. 5; the penal provisions čl. 87–93) have no `tač.` form
  and are further norms on the paragraph, one per item, the item named in `action`; numbered sub-items '1)' under a
  lettered item of the spatial law (čl. 16) are further norms on the item. The Zakon o građenju čl. 41 st. (1) prints its
  item l) as '1)', so that list has no `tač.` form either. Paragraphs printed with a wrong or repeated number (spatial
  law čl. 60 second '(2)', čl. 69 and 74 '2)') are cited on the article (coverage '¶'). Addressees as MH-217, with the
  Kanton 10 bodies: `Ministry (Ministarstvo)` (Ministarstvo graditeljstva, obnove, prostornog uređenja i zaštite
  okoliša), `government (Vlada Hercegbosanske županije)`, `Assembly (Skupština Županije)`, `Cantonal Institute (Županijski
  zavod)` (not yet formed: spatial law čl. 114), `competent municipal service (mjerodavna općinska služba)`, `municipal
  council (općinsko vijeće)`, `urban-planning inspector (urbanistički inspektor)`, `building inspector (građevinski
  inspektor)`, `Chamber (Inženjerska komora)`. Value keys besides MH-217's: `area_below_ha`, `scale_denominator_min` /
  `_max`, `duration_max_years`, `width_min_m`, `reports_min_per_year` (spatial law); `extension_max_percent`,
  `dwelling_units_more_than`, `business_share_max_percent`, `flats_min`, `flats_max`, `storeys_above_ground_max`,
  `storeys_max`, `buried_max_percent`, `knee_wall_max_m`, `adaptable_one_per_flats`, `tolerance_percent`,
  `tolerance_max_m`, `span_max_m` (construction law). Deadlines counted from entry into force carry `deadline_from`
  "entry into force of the law (2. 8. 2014)" (12/14 of 25. 7. 2014) or "(17. 5. 2016)" (3/16 of 9. 5. 2016).
- Read in MH-235 and kept as printed (meta.json notes list the slips and the references that do not resolve; the norms
  quote them and give the presumable reading in `conditions`). The Zakon o građenju's units: the text layer prints 'm'
  and a space where m² or m³ is meant (čl. 2 items 25–26, čl. 41 st. (1), čl. 63 st. (8)) and draws no glyph there; the
  norms read m² (m³ for volumes) and say so; not checked on a rendering. Readings of unclear provisions, each stated in
  the norm: spatial law čl. 18 st. (3) 'godišnjih izvješća' (the yearly report is čl. 99 st. (1)); čl. 42 st. (2), (7),
  (9), (10), (13) name no actor (read as the holder of preparation, as st. (5), (6), (11)); čl. 61 st. (1) lists
  conservation of a building as an intervention and excludes it in the same sentence; čl. 111 st. (1) counts its two
  years from the entry into force of the canton's spatial plan; construction law čl. 37 st. (7) ('izdaje Ministarstvo i
  mjerodavni organ': each for the permits it issues; the limits '750 m2 … raspona do 6 m' read as applying to all three
  kinds of building); čl. 95 st. (1) counts six months from the law's adoption ('od dana donošenja'), not its entry into
  force.

## Police pay law and civil servants law (MH-828)

Acts: `canton-10/zakon-o-placama-i-naknadama-policijskih-sluzbenika-kantona-10`, `canton-10/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-hercegbosanskoj-zupaniji`

- The Kanton 10 police pay law and civil servants law (MH-828; 8/22 with 1/24, and 1/14 with 5/16, 1/22 and 10/22 applied) have
  no official consolidated text; the slips kept as printed and how the amending laws were read are in each `meta.json`. The pay
  law's norm conventions are in `corpus/conventions/internal-affairs.md`. The civil servants law uses the MH-792 words
  (`corpus/notes/fbih.md`) with its Croatian terms: `civil servant (državni službenik)`, `employee (namještenik)`, `head of
  civil service body (rukovoditelj tijela državne službe)`, `civil service body (tijelo državne službe)`, `Agency (Agencija za
  državnu službu)`, `Appeals Board (Odbor državne službe za žalbe)` (the Federation's), `Appeals Council (Žalbeno vijeće)` (the
  cantonal Government's), `disciplinary council (Stegovno vijeće)`, `Ministry (Ministarstvo pravosuđa i uprave)`, `government
  (Vlada Hercegbosanske županije)`, `selection committee (povjerenstvo za natječaj)`, `trainee (vježbenik)`, `candidate
  (kandidat)`, `mediator (medijator državne službe)`. Its paragraphs are printed '1.' and cited `st. 1`; the second '1.' of
  čl. 40 and the unnumbered paragraph of čl. 56 are cited on the article; the dash lists of čl. 80 are one norm per item. The
  norms of čl. 53, 54 and čl. 58 st. 2 and 3 carry the condition that their application ended on 1. 8. 2022
  (`canton-10/zakon-o-placama-i-naknadama-korisnika-proracuna-hercegbosanske-zupanije` čl. 64, MH-885).
- Leads read at ingest, not judged: `documentation/leads/mh-828-kanton-10-pay-civil-service.md` (for MH-832).

## Budget users' pay law (MH-885)

Acts: `canton-10/zakon-o-placama-i-naknadama-korisnika-proracuna-hercegbosanske-zupanije`

- The Kanton 10 budget users' pay law (MH-885; 8/22 with the correction 9/22 and 1/24 applied) has no official consolidated text;
  its slips and the references that do not fit are in `meta.json`. It governs officials (čl. 8–19), civil servants, employees and
  workers (čl. 20–44), school staff (čl. 45–50) and, in part, the municipalities (čl. 51–57). Its norm conventions are in
  `corpus/conventions/internal-affairs.md`. Čl. 23 grade VI is 1,85 since the correction in 9/22; copies of the law as published
  say 2,60. Its čl. 64 st. (1) a) ended the application of čl. 53, 54 and čl. 58 st. 2 and 3 of the civil servants law (MH-828).
- Leads read at ingest, not judged: `documentation/leads/mh-885-kanton-10-budget-pay.md` (for MH-900).

## Labour law (MH-898)

Acts: `canton-10/zakon-o-radu`

- The Kanton 10 labour law (MH-898; 10/22, as published) follows the FBiH Zakon o radu 26/16 closely, often with the same article numbers, but
  not everywhere: compare the text, not the number. It uses the labour addressees (`corpus/conventions/labour.md`) with its Croatian
  terms. Its lists are printed 'a.' and '1.', so they have no `tač.` form: items are further norms on the paragraph, or are listed in
  one norm with a review record. The 70 items of čl. 168 st. (1) are one norm each ('(item N.)'), items 36 and 65 two.
- Norms of čl. 122–136 and 150–155 carry the condition of čl. 171 (they end when a special regulation is adopted). The FBiH laws 103/21
  and 49/21 are older than this law, so read as written they do not end the articles (MH-1003, with the doubt:
  `documentation/leads/mh-1003-kanton-10-labour-part-2.md`).
- Value keys besides the labour ones: `break_minutes_min`, `rest_hours_min`, `insured_years`, `insured_years_min`, `workers_min`,
  `workers_more_than`, `leave_days_more_than`, `notice_months_max_worker`, `notice_months_max_employer`, `duration_years`, `duration_max_years`,
  `duration_months_min`.
- Leads read at ingest: `documentation/leads/mh-898-kanton-10-labour.md`; judged, with the comparison to the FBiH law, in `documentation/leads/mh-973-kanton-10-labour.md`.

## Decree on admission to public-sector employment (MH-974)

Acts: `canton-10/uredba-o-postupku-prijema-u-radni-odnos-u-javnom-sektoru-u-hercegbosanskoj-zupaniji`

- The Kanton 10 decree on admission to public-sector employment (MH-974; 4/23, as published) copies most of the FBiH decree 13/19, 9/21, 53/21
  (`fbih/uredba-o-postupku-prijema-u-radni-odnos-u-javnom-sektoru-u-federaciji-bosne-i-hercegovine`), and its norms use the same words, so the two compare
  norm by norm. The numbers shift: FBiH čl. 4 st. 2–4 are our čl. 4 st. 4–6, FBiH čl. 7 st. 1–4 our st. 3–6, FBiH čl. 12 st. 5–8 our st. 6–9, FBiH čl.
  15–20 our čl. 17–22. New here: čl. 4 st. 2 and 3, čl. 7 st. 1, 2 and 7, čl. 8 st. 3 second sentence, čl. 10 st. 2 and 4, čl. 12 st. 5, čl. 15, čl. 16.
  Not taken over: the FBiH exception for surplus workers (čl. 5 e)).
- Terms: `selection committee (povjerenstvo)`, `public employment service (Zavod za upošljavanje HBŽ)`. The second paragraph of čl. 6 is printed '(2 Rok'
  and is cited on the article (`čl. 6`); čl. 19 st. (1) d) cites it as 'članak 6. stavak (2)'. Value keys besides the labour ones: `duration_months_max`,
  `degree_max_kinship`, `degree_max_affinity`.
- Leads read at ingest: `documentation/leads/mh-974-kanton-10-public-employment.md`; judged in `documentation/leads/mh-1004-kanton-10-public-employment.md`.

## Zakon o ustanovama (MH-1190)

Acts: `canton-10/zakon-o-ustanovama`

- The Kanton 10 Zakon o ustanovama (MH-1190; 10/98, as published) is what the canton's school, preschool and higher education laws call the 'Zakon o ustanovama'; they
  name no gazette. Conventions and the comparison with the Posavina law: `notes/canton-posavski.md`, MH-1190. This law separates the `public institution (javna
  ustanova)` from other institutions (čl. 6–8, 10, 37 st. 2, 40 st. 2, 51), and has transitional rules of its own (čl. 69–72): `institution (temporary governing
  board; upravni odbor)`, `socially owned legal person (društvena pravna osoba)`.
- Its copy runs some paragraphs together: `meta.json` lists them. Cite čl. 34 st. 3 for what the Posavina law has in st. 3 and 4.

## Decree on accessibility (MH-1211)

Acts: `canton-10/uredba-o-osiguranju-uvjeta-i-nacina-nesmetanog-pristupa-kretanja-boravka-i-rada-osoba-smanjenih-tjelesnih-mogucnosti`

- The Kanton 10 decree on accessibility (MH-1211; 2/17, as published) follows the FBiH decree 48/09
  (`fbih/uredba-o-prostornim-standardima-urbanisticko-tehnickim-uvjetima-i-normativima-za-sprjecavanje-stvaranja-prepreka`) **article by
  article with the same article numbers**, and its norms use the same words and value keys, so the two compare norm by norm. Paragraphs and
  items shift in places, and measures differ: compare the text. čl. 67 ends the application of the federal decree to the buildings of čl. 1 st. (2).
- čl. 5: the paragraph 'Građevine stambene i stambeno-poslovne namjene jesu:' has no number and is cited on the article (`čl. 5`). čl. 10: the
  first of two paragraphs printed '(2)' is `st. 1`. čl. 44 st. 1 has one norm per kind of building; the items of čl. 56 and 57 are `(item a)`.
- Leads and the comparison with the FBiH decree: `documentation/leads/mh-1211-accessibility-cantons.md`.

## Zakon o oružju i streljivu (MH-1684)

Acts: `canton-10/zakon-o-oruzju-i-streljivu`

881 norms for all 93 articles (7/26, as published), every paragraph and list item linked, no review record. Conventions: `corpus/conventions/weapons.md`.

- **Citing.** Items with two or three letters have no `tač.` form in norms: they are further norms on the article or paragraph (čl. 3 aa) to nnn), čl. 72, 75 and 78 st. 1 aa) and on), and `action` opens with `item aa):`; `refs`
  still write `čl. 75 st. 1 tač. aa`. The items printed 'II)', 'nj' and 'III)' in čl. 3 are cited the same way, under the label as printed.
- **Čl. 6** repeats the labels a) and b) inside category A item 7), so `čl. 6 tač. a` reaches only to that item and `tač. b` is not category B. Category A items 1) to 7) (a) are on `čl. 6 tač. a`, the rest of A and all of B on
  `čl. 6`, C on `čl. 6 tač. c`; `action` opens with `category B item 4):`.
- **Čl. 46** has no st. 2. `refs` name the paragraph meant (the heir's ways are st. 6, deregistration st. 9); the number printed is said in `conditions` (čl. 46 st. 7 and 8, čl. 47 st. 2, čl. 77 st. 1 m).
- **Who decides.** The police station decides on approvals to acquire, documents and seizure; Uprava policije on training, making ammunition, explosives, trade, repair, brokering, deactivation and civilian ranges (čl. 8 st. 1 and 2).
  Where the text is silent, the norm names the body of čl. 8 with 'the text names no actor'.
- All offences are misdemeanours; category A has none of its own (čl. 81 speaks of criminal proceedings).
- **Leads** for MH-1680: `documentation/leads/mh-1677-kanton-10-weapons.md`, "Noticed while extracting the norms".

## Zakon o lokalnoj samoupravi (MH-1685)

Acts: `canton-10/zakon-o-lokalnoj-samoupravi`

- The Kanton 10 law on local self-government (4/98 with 13/00 and 10/05 applied) has no official consolidated text; its misprints and how the amendments were read are in `meta.json`. It numbers no paragraph and is cited by position.
- **Older than the FBiH law 49/06**, whose čl. 58 st. 4 ended the contrary provisions of cantonal laws on local self-government; the text still prints them. Model for the norms: the Zeničko-dobojski law (`notes/canton-zenicko-dobojski.md`, MH-1388).
- **The Župan** in čl. 44: 10/05 put the 'Predsjedatelj Skupštine' in his place in st. 2, 3 and 4 only. St. 1 (to whom the mayor sends the acts) and st. 5 (whose inaction ends the suspension) still name the Župan.
- Čl. 45 st. 1, first item, cites 'stavka 2. i 3. prethodnog članka' for a suspension that čl. 44 st. 4 provides.
- **Norms (MH-1689).** 194, with the addressees and value keys of the ZDK law. `st. P` is the P-th paragraph. The lists '1.' (čl. 9, 22, 23, 33) and the bullets and dashes (čl. 35 st. 3, 45, 47) have one norm per item, `(item N)` or `(indent N)` in `action`;
  the first indent of čl. 45 st. 1 has three grounds and three norms. `term_years` as in the USK law, `signatures_min_percent` and `budget_period_years` as in the Sarajevo law.
- **Doubts said in `conditions`**, not settled: the election, replacement and dismissal of the mayor (čl. 4 st. 4, 21 st. 2, 4, 5, 22 item 2, 45 indent 2) and the two-year term (čl. 14 st. 2) beside 19/08 and the FBiH Constitution čl. VI.3; the 2/3 majority for the budget (čl. 18 st. 2),
  the 20% of signatures (čl. 28 st. 4), the structure of the services by statute (čl. 24a st. 1) and temporary financing (čl. 36 st. 4) beside 49/06 čl. 18, 45 st. 3 and 15 st. 1 indent 7; the Župan and the Predsjedatelj Skupštine in čl. 44; the citation in čl. 45 st. 1.
- **Leads, not findings**: `documentation/leads/mh-1689-canton-10-local-self-government.md`. Searched in MH-1690: BIH-2272 to 2277, the rest in `documentation/leads/mh-1690-canton-10-local-self-government.md`.

## Law on the execution of the budget for 2024 (MH-1842)

Acts: `canton-10/zakon-o-izvrsavanju-proracuna-hercegbosanske-zupanije-za-2024-godinu`

- **Read whole** (MH-1863). Čl. 12 numbers its priorities inside unnumbered paragraphs: the lead-in is cited as čl. 12, the priorities as st. 2 and 3. The articles from čl. 33 on are cited by the numbering after 8/24.
- **In force on adoption, before publication** (čl. 45; both amending laws too). Leads: `documentation/leads/mh-1863-budget-execution-laws-2024-2025.md`.
- **One base for all**: čl. 21 st. 2 (380 KM net) does not name the police; st. 1 pays the salaries under the police pay law too, whose čl. 8 has the Government and the union agree the base.
- **Čl. 44** puts the law before contrary cantonal rules. **Leads**: `documentation/leads/mh-1842-cantonal-police-pay-bases.md`.

## Zakon o arhivskoj građi (MH-2140)

Act: `canton-10/zakon-o-arhivskoj-gradji` (10/26, as published; 166 norms)

- Sister of the Županija Posavska law 9/22: the norms have the same words wherever the texts agree (`corpus/notes/canton-posavski.md`, MH-2140). Its own: čl. 4, 10 st. 1, 17 st. 3, 32 st. 2, 33 to 35, 44 st. 2 (the Government decides on departments),
  48 m) and n), the second half of čl. 50, čl. 51.
- **Items without a `tač.` form**: the dashes of čl. 34 st. 2 and item 'đ)' of čl. 36 st. 1 are further norms on their paragraph, the item named in `action`.
- **Not said in the text**: who establishes that the conditions of čl. 35 are met, and who founds the Arhiv. Čl. 48 j) prints 'predaje' for 'prodaje' (`conditions`).

## Ustav Hercegbosanske županije (MH-2253)

Act: `canton-10/ustav-hercegbosanske-zupanije` (3/96 with Amendments I to X and the judgment U-11/97 applied; 197 norms)

- **Norms** use the words of the ŽZH constitution (`corpus/notes/canton-zapadnohercegovacki.md`, MH-1066) and, wherever the texts agree, of the Posavina one, so the three compare norm by norm.
  Paragraphs are cited by position. Čl. 4, 8, 9 and 78 are empty and have no norm. A provision an amendment wrote names it in `conditions`; čl. 77 and 79 to 82 carry 'transitional'.
- **Printed words that change the sense**, kept and named in `conditions`: čl. 75 st. 2 has no negation ('može se konačno razmatrati … prije isteka roka'), so its norm is a permission, where ŽZH čl. 76 and Posavina čl. 75
  prohibit; čl. 50 makes all decisions of municipal courts final ('i odluke' for 'na odluke'); čl. 21 st. 4 's vrha te stranke' for its list. A finding must not rest on them without the gazette page and this doubt.
- **Čl. 19** (25 members) rests on the English translation of Amendment I.
- **Leads**, settled in MH-2254 (`documentation/leads/mh-2254-k10-posavina-constitutions.md`): the župan of čl. 26 b), 30 to 39, 51, 75 beside chapter V of the FBiH Constitution; two-year term of the župan (čl. 33); čl. 62 c) (the council elects the mayor) against čl. 67 (the voters do);
  čl. 26 i) (a deputy president) against čl. 22 (two vice-presidents); the election and dismissal of judges (čl. 26 c), 51 to 53, 73, 74) beside the law on the High Judicial and Prosecutorial Council; čl. 43 (no prosecution of ministers) beside the
  FBiH law on immunity 19/03; čl. 29 (no regulation in force before publication) against bylaws in force 'danom donošenja'; čl. 59 (15 to 50 councillors) and 21, 61 (closed lists) beside the Izborni zakon; no club of a people or vital interest anywhere.

## Free legal aid (MH-2950)

Acts: `canton-10/zakon-o-pruzanju-besplatne-pravne-pomoci` (9/16; 189 norms), `canton-10/pravilnik-o-obrascima-nacinu-vodjenja-i-sadrzaju-evidencija-o-pruzenoj-besplatnoj-pravnoj-pomoci` (4/17; 100 norms, 20 of them on forms 1 to 4).

- **Norms**: every paragraph and item is linked. Written by hand in `scripts/corpus/legal_aid_zp_k10_norms/k10-law.txt` and `k10-rulebook.txt`; change them there and run `legal_aid_zp_k10_norms.py`. Conventions: `corpus/conventions/legal-profession.md`.
- **Citing.** The second paragraph of čl. 28 (printed '(1)') and the first of čl. 22 (printed '(l)', a letter) have no `st.` form: their norms sit on the article. Rulebook čl. 26 has no st. (2).
- **Readings.** Čl. 16 st. (5), with no verb, is a further ground of st. (1). Čl. 14 st. (2) says 25% of the 'najniže prosječne' pay; the norm and forms 3 and 4 keep the words, and what the lowest average is stays open. The register forms 1, 1a and 1b of rulebook čl. 26 st. (4) are the parts of each register form, not form 1. Forms 5 to 18 are not in the text.
- **Forms against the Law** (forms 1 to 4). Form 1 repeats čl. 12 st. (1) a) to f), forms 3 and 4 the 25% of čl. 14. Differences:
  - form 2, form 4 and rulebook čl. 4 ask the adult members for a certified statement also on inspection; čl. 17 st. (2) asks for certification only of their statement on property;
  - form 4 has no property 'to meet the costs of the proceedings', čl. 14 st. (2) and form 3 'the costs of the legal aid asked for'; forms 3 and 4 say 'redovna primanja i mjesečni prihodi', the Law 'ukupna imovna primanja i prihodi';
  - form 2 asks for a household list, certificates of the employment service and confirmation of receipts, which the Law does not name; only form 1 has a case for the lowest pension with form 3a.
- **Posavina and Kanton 10 side by side**, leads for MH-2951, not findings:

| Question | Županija Posavska (6/20) | Kanton 10 (9/16) |
|---|---|---|
| Status | eight groups, also the unemployed and defenders, čl. 11 | six groups, čl. 12 |
| Child | every child 'in line with the Convention' | without parental care |
| Income limit | 30% of the FBiH average net pay per member, čl. 13 | 25% of the lowest average, čl. 14 |
| Living with an adult who can pay | no rule | not of poor means, čl. 14 st. (3) |
| Partial aid | none | čl. 2 st. (1), 15 |
| Fees (pristojbe) | not included, čl. 2 st. (3) | included, čl. 2 st. (3) |
| Criminal proceedings | without limit, čl. 6 g) | only counsel appointed for poor means, čl. 6 g) |
| Decision; appeal; decision on it | 8, 8, 8 days, čl. 17 | 15, 8, 15 days, čl. 19 |
| Return of awarded costs | awarded, čl. 19 | awarded and paid, čl. 21 |
| Representative's experience after the bar exam | 3 years, čl. 24 | 3 years, čl. 34, 35, 38 |

- **Further leads** for MH-2951, seen while reading, not searched or decided:
  - čl. 16 st. (1) a) refuses aid when 'the conditions of čl. 12' are not met; poor means are also tested by čl. 14;
  - čl. 20 st. (3) applies čl. 19 to the decision of st. (1), the separate decision being that of st. (2) (Posavina čl. 18 st. (3) cites st. (2));
  - čl. 19 st. (2) gives the appeal to the 'korisnik', by čl. 3 c) a person already granted aid; the eight days against the FBiH administrative procedure law, which st. (1) applies; st. (3) does not say from when its 15 days run;
  - čl. 9 a) asks a citizen for residence (prebivalište) only, čl. 2 st. (4) speaks of residence or temporary residence, and čl. 12 st. (3) opens criminal defence to persons without residence in the canton;
  - čl. 16 st. (2) and čl. 40 (refusal, cancelling) where defence is mandatory, beside čl. 42 st. (2), which ends the duty only by the court; čl. 39 st. (2) against the secrecy rules for defence counsel;
  - čl. 32 st. (1) and 52 st. (1) set the same duty twice; čl. 38 st. (4) (30% pay increase) against the cantonal pay law.

## School rulebooks: assessment, special needs, matura, enrolment (MH-3195)

- **Numbers.** The assessment, supervision (7/18), advancement (4/18) and discrimination (7/24) acts print paragraph numbers; the others are cited by position, and the
  acts of 5/05 and 7/05 cite some of their own paragraphs one off, because sentences run into one paragraph (each `meta.json`).
- **Difficulties 8/17.** 3/22 rewrote čl. 16 and 17 with printed numbers; they agree with the positions.
- **Difficulties 8/17 and support 7/21: norms (MH-3522).** In čl. 18 only st. 3 prints its number: the norms of its first two paragraphs are cited `čl. 18`, the position in a condition. Items (h) and (i) of čl. 17 st. 2 are cited on the paragraph. 'Centar' is the
  municipal body for social care (čl. 2 st. 1). The list of kinds and degrees is cited whole (`Privitak 1`, `#privitak-1.2`), the number or degree at the start of `action`; the diary form (Privitak 2) has no norms. Leads: `documentation/leads/mh-3522-kanton-10-difficulties-support.md`.
- **Matura 7/05.** 10/17 put a new čl. 29 in and moved the former čl. 29–32 to 30–33; 12/17 names a 'stavak 5.' of čl. 6 that does not exist (the fifth sentence is meant).
- **Enrolment in secondary schools 7/25.** Čl. 7 weighs the subjects underlined in čl. 6; the underlining is only in `meta.json`.
- **Enrolment in primary school.** The rulebook of 5/05 and the age limit decision of 5/25 are read together; 5/25 čl. 3 cites 5/05 as in force.
- **Norms of enrolment, gifted pupils and art schools (MH-3524).** A reference printed one paragraph off is kept in the quote; a condition names the provision meant, and `refs` has that one. The secondary rulebook on
  gifted pupils cites the law by its 12/04 numbers (čl. 92 and čl. 76 st. 3, now čl. 91 and čl. 75 st. 3). The forms and the list of diseases (Prilozi 1 to 6 of the enrolment rulebook) are not in the corpus.
- **Supervision 7/18.** An act of a public institution of two cantons; the date it entered into force was not found.
- **Norms of assessment, matura, make-up (MH-3521).** Two references to the secondary law keep the numbers of 12/04: čl. 83 in the assessment rulebook čl. 13 (4) (now čl. 82) and čl. 86 in the matura rulebook čl. 13 (now čl. 85); the
  norms quote them as printed with a condition. Čl. 54 of the primary law is right. Čl. 13 (4) and 14 (8) put the subject teacher on the committee and exclude the one whose grade is contested.
- **Norms of supervision, advancement and discrimination (MH-3523).** Supervision 7/18 is, apart from printing slips, the same text as `canton-zapadnohercegovacki/pravilnik-o-strucno-pedagoskom-nadzoru` (15/18). Cited on the article: its čl. 14 item l), printed '1)'; of the
  guidelines 7/24 the first paragraphs of čl. 5 and 12, printed '(l)'. Čl. 2 j) there is a further norm on item i); čl. 11 has no st. 10. In the advancement rulebook čl. 12 st. 4 prints nine points where its four activities give twelve.

## Adult education rulebooks (MH-3526)

`pravilnik-o-standardima-i-normativima-za-organizatore-obrazovanja-odraslih`, `pravilnik-o-evidencijama-u-obrazovanju-odraslih`, `pravilnik-o-trajanju-izvodjenja-programa-za-obrazovanje-odraslih`,
`pravilnik-o-nazivu-sadrzaju-i-obliku-javnih-isprava-iz-podrucja-obrazovanja-odraslih` (3/22), `pravilnik-o-sadrzaju-i-postupku-izdavanja-javnih-isprava-u-obrazovanju-odraslih` (4/22). Norms: run
`scripts/corpus/hbz_adult_education_norms.py` again after a rebuild of the text.

- **Two rulebooks on public documents.** Both are kept as in force; the conditions of their norms say where they differ.
- **Citation.** The standards and the duration are cited by position, the others by the printed number: public documents 3/22 čl. 11 has st. 3 to 5, records čl. 17 st. 1, 2 and 4; records čl. 11, printed '2)', is cited whole.
- **Transitional limits.** Standards čl. 31 st. 2 counts from the adoption, 30. 12. 2021: equipment until 30. 12. 2024, space until 30. 12. 2026.
- **Leads**: `documentation/leads/mh-3526-k10-adult-education.md`.

## Health insurance law and pharmacy rulebooks (MH-3388)

`zakon-o-zdravstvenom-osiguranju` (12/05) and the rulebooks on founding pharmacies (11/17, 2/19), on their working time (8/17) and on the register of verified
pharmacies (6/14). Norms: `scripts/corpus/hbz_health_insurance_norms.py` writes them from its `.txt` file; run it again after a rebuild.
Value keys and addressees: `corpus/conventions/health.md`, MH-3388.

- **References as printed.** Čl. 50 st. 1 cites čl. 16 items 1 and 2 for the pay compensation (čl. 36 st. 1 presumably meant); čl. 76 st. 1 item 9 prints 'članka 16. točka 15. i
  članka 16.' without the second item; čl. 48 st. 4 speaks of a decision on appeal that no paragraph before it provides for (čl. 56 has two instances).
- **Two managers.** Čl. 86 st. 1 and čl. 88 st. 1 both say 'Zavodom upravlja': the governing board and the director.
- **Offence of the insured person.** Čl. 101 item 1 fines 'svjesno prekoračila' (exceeded) where čl. 39 st. 1 has 'svjesno prouzroči' (caused); the items are printed 1, 2, 4.
- **Čl. 19 st. 4 and 5.** 'Potpuno ili trajno' in st. 4, 'potpuno i trajno' in st. 5.
- **Pharmacies.** 2/19 wrote čl. 5 st. 3 (from 12. 3. 2019). In the rulebook the minister issues the decision of čl. 4 st. 2, while čl. 12 names the Ministry. The working time
  rulebook allows more than two shifts in čl. 2 and one or two in čl. 5 st. 3; čl. 4 asks for availability on all days of the week, čl. 5 st. 1 for work from Monday to Saturday.
- **Federal rulebook.** The 'federalni Pravilnik' of čl. 9 and 10 st. 3 of the pharmacy rulebook is in the corpus under its Bosnian title ('apotekarske djelatnosti').
- **Form of the register (Prilog 1).** It has no norms of its own: it repeats the data of čl. 2 st. 1 as fields, and the norm on čl. 2 st. 2 names it.

## Accreditation, diplomas, recognition fee and professional exams (MH-3527)

Acts: `canton-10/pravilnik-o-postupku-akreditacije-visokoskolskih-ustanova-i-studijskih-programa` (2/13),
`canton-10/pravilnik-o-formi-i-sadrzaju-diplome-i-dodatka-diplomi` (1/10),
`canton-10/pravilnik-o-visini-naknade-za-troskove-postupka-nostrifikacije-i-ekvivalencije-stranih-obrazovnih-isprava` (5/09, 4/21),
`canton-10/pravilnik-o-nacinu-i-uvjetima-polaganja-strucnog-ispita-odgojitelja-i-strucnih-suradnika-u-djecjem-vrticu` (5/10),
`canton-10/pravilnik-o-polaganju-ispita-za-stjecanje-dopunskog-pedagosko-psiholoskog-obrazovanja` (5/10),
`canton-10/pravilnik-o-polaganju-strucnog-ispita-nastavnika-i-strucnih-suradnika-u-skolama` (2/09)

- **Norms**: 78, 30, 11, 68, 7 and 100, every paragraph and item read; change them in `scripts/corpus/hbz_education_bylaws_norms.txt`.
- **Citing accreditation čl. 4.** Its paragraphs are printed (1), (1), (2), (1): the second and third '(1)' have no `st.` form, their norms sit on `čl. 4` with a condition. Čl. 19 starts at st. (2).
- **Preschool exam.** Čl. 8, 13 and 15 speak of a school and čl. 22 of teachers, words of the school rulebook 2/09; conditions say so. Čl. 15 does not say which school's director presides.
- **School exam čl. 16** cites itself; čl. 15 is read.
- **In force on adoption**, before publication: 5/10 (21. 5. 2010, published 18. 6.) and 2/09 (5. 2. 2009, published 20. 2.); 5/09 was adopted and published on the same day, 4/21 on 2. 3. and 20. 5. 2021.
- **Forms SI-1 to SI-5** of both exam rulebooks are not in the text.
