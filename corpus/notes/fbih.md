# Notes on single acts: Federation of BiH

Notes on single acts (or a few acts) of this legal order, moved here unchanged from `corpus/README.md` by
MH-638. The general rules are in `corpus/README.md`; the conventions for kinds of act in `corpus/conventions/`.
Each section names its acts' directories under `corpus/`.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/notes/fbih--finance.md`: taxes, contributions, revenue, budget, debt, accounting, banking.
`corpus/notes/fbih--obligations.md`: the law on obligations (contracts, damage, securities), defamation, the securities market.
`corpus/notes/fbih--criminal-procedure.md`: criminal procedure, children and juveniles in it.
`corpus/notes/fbih--criminal-law.md`: criminal code, execution of sanctions, misdemeanours.
`corpus/notes/fbih--environment.md`: environmental protection, waste, water, air, noise, hunting, freshwater fishing.
`corpus/notes/fbih--property-and-planning.md`: land, spatial planning, building, forests, veterinary charges, crafts.
`corpus/notes/fbih--labour-and-civil-service.md`: labour, safety at work, civil service and pay.
`corpus/notes/fbih--health.md`: health institutions, pharmacies, specialisations of health workers..
`corpus/notes/fbih--legal-profession.md`: advocates, their chambers and discipline; civil procedure; notaries.
`corpus/notes/fbih--social-protection.md`: support of persons with disabilities, foster care (the law on the basics of social protection is below).
`corpus/notes/fbih--courts.md`: the courts, the Constitutional Court's procedure, the Federal Attorney's Office.
`corpus/notes/fbih--civil-protection.md`: fire protection and firefighting.
`corpus/notes/fbih--foreign-exchange.md`: implementing acts of the law on foreign exchange (the law itself: finance).

## Zakon o organizaciji organa uprave u FBiH (MH-513)

Acts: `fbih/zakon-o-organizaciji-organa-uprave-u-federaciji-bosne-i-hercegovine`

- The FBiH Zakon o organizaciji organa uprave (MH-513, 35/05) uses these addressees where they fit: `administrative body (organ
  uprave)`, `federal administrative body (federalni organ uprave)`, `cantonal administrative body (kantonalni organ uprave)`,
  `municipal administrative body (općinski organ uprave / općinska služba za upravu)`, `city administrative body (gradski organ
  uprave / gradska služba za upravu)`, `administrative organisation (upravna organizacija)` with its level, `federal ministry`,
  `federal minister`, `cantonal ministry`, `cantonal minister`, `head of administrative body (rukovodilac organa uprave)`,
  `director (direktor)` of an administration or administrative organisation, `government (Vlada Federacije)`, `cantonal
  government (vlada kantona)`, `municipal mayor (općinski načelnik)`, `city mayor (gradonačelnik)`, `municipal council (općinsko
  vijeće)`, `city council (gradsko vijeće)`, `Parliament of the Federation`, `cantonal legislature (zakonodavno tijelo kantona)`,
  `legal person with public powers (pravno lice sa javnim ovlaštenjima)`, `civil servant (državni službenik)`, `managing civil
  servant (rukovodeći državni službenik)`, `employee (namještenik)`, `inspector (inspektor)`, `federal inspection`, `cantonal
  inspection`, `federal administrative inspector (federalni upravni inspektor)`, `cantonal administrative inspector`, `ministry
  (Federalno ministarstvo pravde)`, `ministry (Federalno ministarstvo finansija)`, `ombudsman (ombudsmen)`, `citizen (građanin)`,
  `canton`, `municipality`, `city`. A passive provision that names no actor ('osnivaju se … zakonom') names the body that acts
  under it. Paragraphs are not numbered but cited by position, so `st. P` is the P-th paragraph. Words only a body can judge
  ('ne izvršavaju … ili ih pogrešno, ili nepravilno izvršavaju', 'ako bi odlaganje … moglo izazvati teže štetne posljedice',
  čl. 85) are quoted in `conditions` with the body that decides them. Further value keys: `inhabitants_min`,
  `reports_per_year_min`.

## Zakon o inspekcijama FBiH (MH-530)

Acts: `fbih/zakon-o-inspekcijama-federacije-bosne-i-hercegovine`

- The FBiH Zakon o inspekcijama (MH-530, 73/14 with the judgment U-1/15, 19/17) uses these addressees where they fit: `inspector
  (inspektor)`, `federal inspector (federalni inspektor)`, `cantonal inspector (kantonalni inspektor)`, `chief federal inspector
  (glavni federalni inspektor)`, `chief inspector (glavni inspektor)`, `Federal Administration (Federalna uprava za inspekcijske
  poslove)`, `director of the Federal Administration (direktor Federalne uprave)`, `head of inspection body (rukovodilac organa
  nadležnog za obavljanje inspekcijskih poslova)`, `inspection body (inspekcijski organ)`, `federal inspection (federalna
  inspekcija)`, `cantonal inspection body (kantonalni inspekcijski organ)`, `supervised person (subjekt nadzora)`, `government (Vlada
  Federacije)`, `cantonal government (vlada kantona)`, `expert institution (stručna institucija)`, `prosecutor (tužilaštvo)`,
  `court`, `police (policija)`, `legal person`, `responsible person (odgovorno lice u pravnom licu)`, `natural person (fizičko
  lice)`, `registered natural person (fizičko lice registrirano kod nadležnog organa)`. Its paragraphs are printed '1)', '2)'
  (čl. 92 and 99: '(1)'), so `st. P` is the P-th paragraph; a single paragraph is cited on the article (čl. 13, printed '1)'; čl.
  44, printed '2)' after U-1/15 removed st. 1 and 3). Items printed '1)', '(1)' or 'a)' have the `tač.` form, also an item whose
  label equals its paragraph's ('3)' in paragraph '3)', čl. 90 st. 3 tač. 3; also čl. 22 st. 1, 144 st. 2, 147 st. 1, 157 st. 1,
  165 st. 1; MH-540: `check_norms` reads an item on a later line before the paragraph's own label). The linter reads the act's
  'stava 1)' citations (MH-540); čl. 44's 'iz stava 1) ovog člana' names the paragraph U-1/15 annulled, but with that paragraph
  removed the article has one, so the reference reads as that one and no entry is recorded (the linter knows deleted
  articles, not deleted paragraphs). Lettered items under a numbered item (čl. 2 tač. 4 and 5, čl. 97 tač. 1 and 2) are further
  norms on the numbered item. Items printed '1.' (čl. 23) or '-' (čl. 121 st. 2, čl. 133) have no `tač.` form. Penal provisions
  (čl. 165–167): one norm per listed conduct with the paragraph's fine range. Further value keys: `days_per_year_max`,
  `duration_days`, `experience_years_min`, `count_max`.

## Porodični zakon FBiH (MH-1251)

Acts: `fbih/porodicni-zakon-federacije-bosne-i-hercegovine`

- **Text.** 35/05 with 31/14 and the judgment U-22/16 (32/19) applied here; the correction 41/05 was not found (MH-1256), and what it changed is not known. A finding that rests on čl. 387 must
  say so. čl. 43 is deleted; čl. 258 has only st. 1, so no form is prescribed for the marriage contract since the judgment.
- čl. 383 st. 1 lists fifteen offences a) to n) with `lj)`, which `tač.` cannot cite: they are norms of `čl. 383 st. 1`, the item named in `action`.
- **Several rules can look like one.** The procedural part repeats the substantive one (čl. 153 and 350, 154 and 351, 192 and 325, 15 and 342):
  read both before calling a time limit or a condition missing.
- **Searched whole in MH-1254**: candidates BIH-2093 to 2102, dropped pairs and further leads in `documentation/leads/mh-1254-fbih-family-law.md`.
- **Decided in MH-1518.** čl. 65 st. 2 cites čl. 74 for the woman's time limit where čl. 73 is meant (BIH-2094, rejected). čl. 192 st. 1 is read with čl. 333: on the grounds for
  removal the court may also only limit capacity (BIH-2097, rejected).
- **Leads, not findings.** čl. 74 is on maternity, asked for by the man who considers himself the father (čl. 296 st. 1 lists him), čl. 76 st. 2 on
  paternity: no conflict (MH-1254). čl. 90 st. 3 cites
  st. 3 of itself. čl. 293 cites čl. 47 for the conditions of a consensual divorce, which čl. 44 sets.
  čl. 383 st. 1 i) and j) cite čl. 154 for duties of čl. 150 and 153, and l) cites čl. 184 for čl. 183. čl. 350 st. 1 has the court 'take' a
  right for up to one year (st. 4); compare čl. 153. čl. 342 st. 2 still says 'roditeljsko pravo'.
- Names: compared with the Zakon o ličnom imenu in `documentation/leads/mh-1251-fbih-family-law-names.md`.

## Zakon o ličnom imenu (MH-870)

Acts: `fbih/zakon-o-licnom-imenu`

- Unnumbered paragraphs cited by position. čl. 14 st. 3 has its own list, so its items are `čl. 14 st. 3 tač. 1` and `2`.
- čl. 20 tač. 2 fines missing the 15-day limit of 'član 6. stav 4.', but st. 4 gives the guardianship authority the choice of the name
  and st. 6 sets the limit. The reference exists, so the linter does not report it.

## Zakon o matičnim knjigama (MH-890)

Acts: `fbih/zakon-o-maticnim-knjigama`

- **Text.** 37/12 with 80/14 applied here. Births have been entered by the mother's residence since 2. 10. 2014 (čl. 13), deaths by the last
  residence (čl. 27 st. 2); older books stay where they were (čl. 77a).
- Unnumbered paragraphs cited by position. čl. 42 st. 5 is one paragraph of three sentences (80/14 čl. 14 counts it so).
- **Leads, not findings.** čl. 27 st. 5 still has a death 'reported to the registrar of the place of death' and st. 3 the place where the body
  was found, beside the new st. 2. čl. 50 and 50a regulate the same procedure twice, with different conditions for a deceased person
  (čl. 50 st. 4; čl. 50a st. 3). čl. 42 st. 3 and 4 say the same. čl. 74 st. 1 item 1 fines any breach of čl. 2 st. 3 and item 10 a correction
  without a decision, though čl. 47 st. 2 item 2 allows one without a decision. čl. 74 no longer fines čl. 6 st. 2 (80/14 dropped the item).

## Uputstvo o načinu vođenja matičnih knjiga (MH-972)

Acts: `fbih/uputstvo-o-nacinu-vodjenja-maticnih-knjiga`

- **Text.** 51/13 with 55/13, 82/13 and 6/15 applied here (189 edits). Points are cited as `čl. N`, unnumbered paragraphs by position; tač. 15 is
  one paragraph with items a) and b), and its own 'stav 2.' and 'stav 3.' count inside item a). `meta.json` lists the readings of the amendments.
- Much of the act restates the law ('utvrđeno je u članu … Zakona'); a norm is extracted where the point itself says who does what.
- 80/14 changed the law before 6/15 adapted the instruction; the text here is the one after both.
- **Leads, not findings.** tač. 26 st. 3 and 169 cite 'tačka 10. alineja 6' for the rulebook on the electronic base, which is alineja 5 since 6/15,
  and that rulebook (33/14) is repealed by 31/22. tač. 69 st. 3 cites tač. 68 st. 2 for the cancellation, which is in st. 3. tač. 25 st. 6
  cites 'člana 85. ovog uputstva'. tač. 9 (and tač. 10, 'Pravilnik o inspekciji') should be read with the inspection rulebook's later amendments
  (101/13, 1/21).
- **Cases ex officio** (MH-1344, BIH-1838 rejected). Law čl. 2 st. 3 lets a regulation issued under the law name cases in which a decision on register data is made
  ex officio, and čl. 69 applies that to corrections: tač. 27 st. 3 is within it, although law čl. 47 st. 5 asks for the party's request.

## Rulebooks on inspection of registers, the electronic base and entry of citizenship (MH-1025)

Acts: `fbih/pravilnik-o-inspekcijskom-nadzoru-u-oblasti-maticnih-knjiga`, `fbih/pravilnik-o-elektronskoj-bazi-podataka-maticnog-registra`,
`fbih/pravilnik-o-upisu-drzavljanstva-federacije-bih-u-maticne-knjige`

- **Text.** Inspection: 63/12 with 101/13 and 1/21; unnumbered paragraphs, cited by position; the printed numbers of the paragraphs 1/21 inserts
  in čl. 3, 5, 6, 7 and 14 equal the positions. Citizenship: 85/16 with 38/22 and 26/25.
- **The electronic base is the text of 31/22 only.** 103/24 adds to it and was not found: say so in any finding that rests on this act, and do not
  report something as missing from it.
- **Leads, not findings.** Citizenship: čl. 54 st. 5 and 8 cite 'stav (3)' and 'stav (4)', the numbers before 26/25 renumbered the paragraphs
  (the list is now st. 4, the decision st. 5); čl. 3 st. 2 cites 'člana (2)'; čl. 27, 34 and 35 skip letters in their lists; Law čl. 36 st. 1 sets
  21 days for sending the decision to the Ministry of Civil Affairs, čl. 59 st. 5 names no time limit. Electronic base: čl. 96 obliges
  municipalities to adapt to the data structure 'od 44. do 73.', which is čl. 55–84 in this act; čl. 49 st. 1 cites 'člana 48. stav (2) ovog
  člana'; čl. 54 cites the data protection law as 80/11, čl. 52 as 89/11; čl. 85 h) describes the entity table as 'kantona'. Inspection: čl. 22
  st. 2 cites 'stava 2. ovog člana' for the training in st. 1; čl. 6 st. 2 cites čl. 5 st. 2, which since 1/21 is another paragraph (the old one
  is st. 4); čl. 9 and 17 cite laws replaced or amended since.
- **Two registers** (MH-1403, BIH-1949 rejected). 'Registar' in the law is the municipal register (čl. 33 st. 1); the central one is the 'Jedinstveni
  centralni registar' (JCR). A right to use data 'iz Registra' (čl. 68) is no right of access to the JCR; other bodies get the data from the municipality (čl. 6 st. 3).

## Zakon o državljanstvu Federacije BiH (MH-1404)

Acts: `fbih/zakon-o-drzavljanstvu-federacije-bosne-i-hercegovine`

- **Text.** 34/16, no amending act found. čl. 47 st. 1 reads 'osim ako nemaju prebivalište u Republici Srpskoj' and čl. 8 st. 1 tač. d 'i da je ova
  odluka još na snazi': the norms keep both as printed (BIH-1950, BIH-1951); the state law has both slips too, čl. 42 st. 1 and čl. 9 st. 1 tač. d).
- **Read with it.** The rulebook 85/16 (issued under čl. 48), the registers law (čl. 20 to 22, 54, 63) and the state instruction 30/16, whose čl. 3 st. 4
  settles čl. 30 st. 6 tač. a against tač. c (čl. 30 st. 7). The state citizenship law it cites
  throughout is 22/16 (MH-1405), renumbered: its čl. 37 and 38 are now čl. 41 and 42. It fills three gaps of this law (BIH-1955 to 1957).
- **Leads, not findings.** čl. 39 st. 4 cites 'člana 16. stav (1)', which has no numbered paragraphs; čl. 33 tač. c 'ovog stava' likewise; čl. 30 st. 5 cites
  the instruction 27/00 and 57/09, replaced by 30/16.

## Rulebooks on the registrars' exam and training, technical protection, forms and birth and death reports; prices (MH-1055)

Acts: `fbih/pravilnik-o-posebnom-strucnom-ispitu-za-maticara`, `fbih/pravilnik-o-strucnoj-obuci-maticara`,
`fbih/pravilnik-o-tehnickoj-zastiti-maticnih-knjiga`, `fbih/pravilnik-o-obrascima-maticnih-knjiga`,
`fbih/pravilnik-o-obrascima-prijave-rodjenja-djeteta-i-potvrde-o-smrti`, `fbih/odluka-o-cijeni-maticnih-knjiga-i-izvoda`

- **Text.** Unnumbered paragraphs, cited by position; the price decision's points are cited as čl. I to VI. Forms rulebook: the words of 25/13
  stand in Croatian (čl. 9, 11, 17, 21, 24a); read the `meta.json` notes on čl. 4 and 6 before a finding rests on them. The forms
  themselves are not in the corpus: do not report something as missing that a form may hold.
- **Leads, not findings.** Technical protection against Zakon o matičnim knjigama: čl. 10 st. 4 lets the daily copy of the data stay in another
  part of the same building, Law čl. 58 st. 3 forbids keeping data on a medium in the building where they are processed; čl. 10 st. 1 puts
  the second copy of registers on the municipal server and čl. 11 st. 1 only its copy in the cantonal ministry, Law čl. 58 st. 1 has the
  ministry keep the second copy. Reports: čl. 6 st. 1 sets 15 days to report a birth outside a health institution, Law čl. 14 st. 1 sets 30;
  čl. 7 st. 1 sends the report only by the mother's residence, Law čl. 13 st. 1 also covers a mother without one; čl. 9 st. 1 cites čl. 7
  st. 3 for the parents' data, which since 83/14 are in st. 4; čl. 12 st. 2 takes the form of the death certificate from 79/13, Law čl. 29 st. 1 from the
  regulation under čl. 79 st. 2. Exam: čl. 2 st. 2 asks for one year of experience, which Law čl. 10 st. 1 does not; čl. 2 st. 3 lets the exam be passed within
  six months of appointment and čl. 16 keeps the earlier authorisation until then, Law čl. 9 st. 2 grants the authorisation only after the exam. Forms: čl. 4 st. 3
  (45/13) and st. 4 set two contents for the title page; čl. 6 st. 2 makes an exception from one-sided printing that is one-sided printing
  too, while st. 3 uses both pages of a sheet. Training: čl. 3 has no item 11. Prices: point II cites 'tačke l.'.
- **Decided** (MH-1423). Telling the institution of a home birth (Reports čl. 6 st. 1) is a step before the law's report (BIH-1977 rejected); sending the death
  certificate (Reports čl. 12 st. 3) is not reporting the death (BIH-1982 rejected); the first 'jednostrano' of Forms čl. 6 st. 2 is printed so in 36/13, a slip for
  'dvostrano' (BIH-1984 rejected).

## Bylaws on civilian victims of war (MH-1561)

Acts: `fbih/uputstvo-o-postupku-za-priznavanje-statusa-civilne-zrtve-rata`, `fbih/pravilnik-o-radu-komisije-za-davanje-strucnog-misljenja-radi-utvrdjivanja-statusa-posebne-kategorije-civilnih-zrtava-rata`,
`fbih/pravilnik-o-ocjenjivanju-ostecenja-organizma-civilnih-zrtava-rata-i-nesposobnosti-za-privredjivanje-clanova-porodice-civilnih-zrtava-rata`

- **7/25 is missing** from the rulebook 27/24 (text of 27/24 and 53/24). Every norm of it carries the condition; do not certify a finding on it before 7/25 is read. Searched again in MH-1918, not found.
- **Points.** The instruction 6/24 has points, stored as `čl. N`: 'tačka 7. a) ovog uputstva' is `čl. 7 tač. a`. The sub-items 1) to 3) of point 7 are further norms on their letter.
- **Terms.** 'Nadležni općinski organ' is `first-instance authority`, as in the norms of the law 60/23. 'Zakon' is 60/23. 'Pravilnik' inside 27/24 čl. 5–7 is the rulebook 63/21 (`notes/fbih--social-protection.md`, with the 41/04 rulebooks). Two words for one thing in 6/24: 'akreditovano' and 'akreditirano' udruženje.
- **Dates.** In force 25. 1. 2024 (6/24), 27. 1. 2024 (5/24), 13. 4. 2024 (27/24), 12. 7. 2024 (53/24). No `validity`: `validity.py` has no rule for 'narednog dana od dana objavljivanja'.
- **Forms** Z1, SM and Z-U are parts of the acts but not in `articles.jsonl` (`meta.json` notes).
- **Leads, not findings**: `documentation/leads/mh-1561-civilian-victims-bylaws.md`; searched in MH-1572 (BIH-2625 to BIH-2631, `documentation/leads/mh-1572-civilian-victims-bylaws.md`).

## Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (MH-1536)

Acts: `fbih/zakon-o-osnovama-socijalne-zastite-zastite-civilnih-zrtava-rata-i-zastite-porodice-sa-djecom`

- **Which chapters are in force** (2026-12-24). In force: I (čl. 1–10), II without čl. 18a–18p, 19 st. 1 item 3 and 31–40 (so čl. 11–30 and 41–53), V (97), VI (98–100), VII (101–109).
  Ended: placement in another family, čl. 31–40 (19/17 čl. 59); IV, families with children, čl. 87–96 (52/22 čl. 49); III, civilian victims of war, čl. 54–86 (60/23 čl. 57); persons with
  disabilities, čl. 18a–18p (13/25 čl. 53). The ended articles are empty; `repealed` in `meta.json` quotes each ending clause.
- **Never cite an ended article as current law.** Cantonal laws and KS čl. 27, 29 still refer to rights that now rest on 13/25 or 60/23. Čl. 6 st. 2, 26 st. 2, 97 st. 2–5, 98, 99 and 100 refer to ended articles.
- **Text.** The register's 1999 page has no diacritics; they are restored by hand, so a doubtful diacritic is ours, a doubtful word is the source's (list in `meta.json`). 14/09 čl. 24 (15 days to report a
  change) and 25 (repayment) are in force but not in the text: they are in an act of their own (MH-1569, `corpus/notes/fbih--social-protection.md`); the fine of čl. 98a belongs to čl. 24 of 14/09.
- **Norms** (MH-1545): 142, conventions in `corpus/conventions/social-protection.md`. Norms on čl. 6 st. 2, 26 st. 2, 97 st. 2–5, 98 st. 1 (third item), 98a, 99, 100 and 106 carry
  a condition naming the ended or misprinted reference.
- **Leads, not findings**: `documentation/leads/mh-1536-fbih-social-protection.md`; searched against the Kanton Sarajevo law in MH-1551 (`documentation/leads/mh-1551-ks-against-federal-social-protection.md`).

## Zakon o zaštiti civilnih žrtava rata (MH-1546)

Acts: `fbih/zakon-o-zastiti-civilnih-zrtava-rata`

- **Dates.** In force 17. 8. 2023, applied from 1. 1. 2024 (`validity`). Time limits 'od dana stupanja na snagu' (čl. 20, 40, 41, 54, 56) run from the first date; čl. 57 ends the old provisions on it too.
- **Terms.** 'Nadležni općinski organ' is the centre for social work or the municipal service (čl. 12 st. 6): `first-instance authority` in the norms. 'Korisnik' is the victim (čl. 43). 'Revizija' is the check of a first-instance decision
  by the cantonal body, not a revision in court.
- **Two circles of family**: 'uža porodica' (čl. 11 st. 5, for the special category's rights of st. 4) and the family members of čl. 33 (family disability allowance), which adds parents, adoptive parents, stepfather and stepmother.
- **Groups.** Čl. 19 and 23 list the groups in Roman numerals ('I grupa - …'): each is a further norm on the paragraph.
- **Leads, not findings**: `documentation/leads/mh-1546-civilian-victims.md`; what became of each (candidates or dropped with the reason): `documentation/leads/mh-1560-civilian-victims.md`.

## Zakon o udruženjima i fondacijama (MH-996)

Acts: `fbih/zakon-o-udruzenjima-i-fondacijama`

- **Text.** 45/02 as published, never amended. Paragraphs are unnumbered and cited by position (`paragraphs_by_position`). The authentic
  interpretation 85/07 says the six months of čl. 52 are not preclusive; the norm's conditions say so.
- **Addressees.** `association or foundation (udruženje ili fondacija)`, `association (udruženje)`, `foundation (fondacija)`, `registering body
  (Federal Ministry of Justice or cantonal body)`, `Federal Ministry of Justice (…)` or `cantonal body competent for administration (…)` where only
  one is meant, `assembly of the association (skupština)`, `management board of the foundation (upravni odbor)`, `foreign and international
  non-governmental organisation (…)`. The contents of founding acts, statutes and decisions (čl. 13, 14, 21, 22, 28, 29) are one norm listing every item.
- **Value keys**: `amount_min_km`, `amount_over_km`, `cantons`, `cantons_min`, `count_items`, `kinship_degree_max`, `residence_years_over`, `times_period`.
- **Leads, not findings.** čl. 32 sends disputes against the Federal Ministry's decisions to the Supreme Court of the Federation; the later Zakon o
  upravnim sporovima 9/05 čl. 5 gives administrative disputes to the cantonal courts. čl. 44 st. 1 tač. 2 and 3 cite čl. 50 for the
  penalties of čl. 51, and čl. 48 cites čl. 46 for the supervision of čl. 47. čl. 32 does not list the termination decision of čl. 43 st. 4. čl. 50 st. 2
  applies the Zakon o upravi 28/97. Compare the fines of čl. 51 with the limits of the Zakon o prekršajima 63/14 čl. 22.

## Zakon o upravnim sporovima (MH-996)

Acts: `fbih/zakon-o-upravnim-sporovima`

- **Text.** 9/05 as published, never amended. The source prints the lists of čl. 11, 12, 25, 47, 50 and 73 with bullets though the law cites their
  points by number. The bullets are kept: one norm per bullet on the paragraph, in order. The three citations of those numbers are in `meta.json`
  `draft_refs` (here: numbers the copy lost, the gazette not read), so `scripts/lint` counts them as unresolved and not as the law's mistakes; remove
  them once a numbered text is read.
- **Addressees.** `court (sud)`, `competent court (nadležni sud)`, `cantonal court (kantonalni sud)`, `Supreme Court of the Federation (…)`, `panel of
  the court (vijeće)`, `single judge (sudija pojedinac)`, `claimant (tužilac)`, `defendant authority (tužena strana)`, `competent authority (nadležni
  organ)`, `authority competent for enforcement`, `institution with public powers (…)`, `ombudsman (ombudsmen)`.
- **Value keys**: `count_judges`; the time limits are `deadline_*` with `deadline_from`.
- **Candidate search (MH-1045).** The leads noted here (čl. 10/20, 33/36, 40/76, 42/70) are compatible; reasons in
  `documentation/leads/mh-1045-administrative-disputes.md`.
- **Wrong references with one evident reading, not findings.** čl. 46 st. 3 names the panel of čl. 42 st. 3 (meant: čl. 6); čl. 74 cites čl. 73 st. 2
  for the bodies that stand in st. 3; čl. 62 st. 2 cites čl. 63–71 and leaves out čl. 72.

## Uredba sa zakonskom snagom o ustanovama (MH-1185)

Act: `fbih/uredba-sa-zakonskom-snagom-o-ustanovama`

- **Name.** Cited as 'Zakon o ustanovama ("Službeni list RBiH", br. 6/92, 8/93 i 13/94)'. 13/94, the law confirming the decrees, was not read.
- **Before citing it for a canton**, check that the canton has no Zakon o ustanovama of its own: the answer for each canton is in
  'Zakon o ustanovama: which canton has a law of its own (MH-1190)' below.
- **Text.** An unofficial consolidation; `meta.json` lists where the second copy differs. Čl. 56 is unresolved (the copies say the
  opposite): rest no finding on it. Čl. 25 st. 2 stands in one copy only.
- **Conventions.** `institution` with its organs: `institution (governing board; upravni odbor)`, `(director)`, `(supervisory board; nadzorni
  odbor)`, `(acting director)`; `public institution`, with its board, where the text says 'javna ustanova'; `founder`; `executive body
  (Government of RBiH, of the municipality or of the city community)`; `supervisory authority (administration body supervising the
  legality of the institution's work)`; `legislator (law)` for 'zakonom se može'. Indents and items '1.' are further norms on the paragraph,
  '(item N)' first in `action`. Čl. 64 cites čl. 1 of 8/93, now čl. 47 st. 2 and 3.
- **What it settles for the leads** (`documentation/leads/mh-1185-institutions.md`): the board adopts the basic act (čl. 27 st. 1 item 1); an acting
  director has at most six months (čl. 31 st. 3); board and supervisory board members have four years (čl. 25 st. 5, 34 st. 5). It
  sets no length for the director's own term, though čl. 26 and 33 speak of the time 'za koje je imenovan'.

## Zakon o ustanovama: which canton has a law of its own (MH-1190)

- The RBiH Uredba sa zakonskom snagom o ustanovama (6/92, 8/93; MH-1185) is the subsidiary law only where the canton has none. State on 2026-12-23, evidence in `sources/<canton>.md`, MH-1190:
  - **A law of its own:** Posavina (5/98) and Kanton 10 (10/98), both in `corpus/` (conventions: `corpus/notes/canton-posavski.md` and `corpus/notes/canton-10.md`, MH-1190); and Zapadnohercegovački kanton (7/98, 21/12, 2/21), in `corpus/` since MH-1199 (`corpus/notes/canton-zapadnohercegovacki.md`).
  - **The decree, cited by gazette in the canton's own laws:** Bosansko-podrinjski, Unsko-sanski, Zeničko-dobojski, Sarajevo.
  - **None found, not settled:** Tuzlanski, Srednjobosanski, Hercegovačko-neretvanski. Their laws name no gazette; a finding that needs the decree there says that it assumes this.
- The cantonal laws and the decree differ on the acting director, the director's term and the board's name: `documentation/leads/mh-1190-cantonal-institutions.md`, `documentation/leads/mh-1199-zzh-institutions.md`.

## Zakon o principima lokalne samouprave (MH-1354)

Acts: `fbih/zakon-o-principima-lokalne-samouprave-u-federaciji-bosne-i-hercegovine`

- **Citing.** 49/06 with 51/09 numbers no paragraph: `st. P` is the P-th. Lists with dashes (čl. 8 st. 3, 13 st. 2, 15 st. 1, 25, 37) and the list '1.' of
  čl. 51 st. 2 have one norm per item, `(indent N)` or `(item N)` in `action`; for a finding, name the indent as 'alineja N'.
- **Addressees.** `unit of local self-government (jedinica lokalne samouprave)`, `organs of the unit of local self-government (council; mayor)`, `local community
  (mjesna zajednica)`; the council and the mayor are written as in MH-513, `municipal council (općinsko vijeće); city council (gradsko vijeće)` and
  `municipal mayor (općinski načelnik); city mayor (gradonačelnik)`, as čl. 13 and 14 define them. In čl. 20 and 21 the organ that asks for the review and the
  organ that reviews are the two different organs. Where the act names no addressee (čl. 31 st. 1 tač. 2, 34 st. 3) or legislature (čl. 5 st. 4, 38) the norm says so.
- **Value keys**: `inhabitants_min`, `centre_inhabitants_min`, `majority_min`, `councillors_share_min`, `members_share_over`, `signatures_max_percent`,
  `review_after_days` (čl. 21 st. 2: review after 15 days, not within them), `reports_per_year_min`.
- **Gaps in the text.** čl. 19 st. 1 (seven days) and 20 st. 3 (15 days) do not say when the period starts, and čl. 18 st. 3 does not say what happens to a budget the mayor
  proclaims when the council later adopts one.
- **Spent**: čl. 60a (1. 4. to 30. 9. 2009) and the periods of čl. 58 and 60 st. 2.
- **Leads**, searched in MH-1361 (`documentation/leads/mh-1361-principles-of-local-self-government.md`; BIH-2278 to 2283): čl. 15 st. 1 alineje 7 and 8 against 35/05 čl. 49 st. 4,
  50 and 52 st. 1 tač. 3 and 4 is no open pair; the Zakon o budžetima čl. 35 reaches municipalities through its čl. 38 and prevails over čl. 18 where they differ (its čl. 105).

## Pravilnik o kancelarijskom poslovanju (MH-1373)

Acts: `fbih/pravilnik-o-kancelarijskom-poslovanju-u-federaciji-bosne-i-hercegovine`

- 96/19 with 91/23 applied; conventions with the ŽZH rulebook in `corpus/conventions/internal-affairs--civil-service.md` (MH-1373). Provisions 91/23 wrote
  carry 'as amended / inserted / replaced by 91/23 čl. N (in force 2. 12. 2023)', not where it only renumbered (čl. 11 st. 6, 7; 29 st. 4 to 6; 76 st. 3).
- **References that miss as printed** (the norms say so): čl. 54 st. 2 sends the recording of the facsimile to čl. 55, but čl. 56 regulates it; čl. 81 st. 3 speaks
  of the folders 'iz stava (1)', which st. 2 names; čl. 20 st. 4 speaks of a note 'propisan u stavu (1)', which st. 3 describes.
- **Leads**, searched in MH-1385 (`documentation/leads/mh-1385-office-work-rulebooks.md`; BIH-1910 to 1935): čl. 7 st. 6 ('vode se i u elektronskom obliku', 91/23) against čl. 39 st. 1 ('mogu se voditi elektronski'); čl. 54 st. 2 (the head who uses
  the facsimile records it at once) against čl. 56 st. 7 (that use is not separately recorded); čl. 9 st. 7 gives '03-1 Državljanstvo' as an example, while
  čl. 9 st. 3 lists citizenship under 10. The pairs with the ŽZH rulebook are in that canton's notes.
- **Forms** (MH-1739): `Obrazac broj 1` to `18`, 104 norms; marks against čl. 92: `documentation/leads/mh-1739-forms-of-the-office-work-rulebooks.md`.

## Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina (MH-1386)

Acts: `fbih/zakon-o-izboru-prestanku-mandata-opozivu-i-zamjeni-nacelnika-opcina-u-federaciji-bosne-i-hercegovine`

- **Citing.** 19/08 numbers no paragraph: `st. P` is the P-th. The lists of čl. 3 st. 2 and čl. 12 are printed without labels: one norm per line, `(item N)`
  in `action`; for a finding, quote the line.
- **Addressees**: as in MH-1354; `voter (birač)`, `citizen (građanin)` in the recall vote. Where the act names no one who must act (čl. 2 st. 2 and 3, 3 st. 2, 8) the norm
  says `body conducting the elections (not named)`.
- **Value keys**: `councillors_share_min`, `signatures_min_percent`, `majority_over`, `term_years`, `votes_max`, `bar_days` (čl. 11: no recall in this time, not a deadline),
  `pay_after_office_months_full` and `pay_after_office_months_half` (čl. 12: months at full pay, then at 50%).
- **Scope.** The act speaks of municipal mayors only, never of a city mayor (gradonačelnik).
- **Gaps in the text.** čl. 6 st. 3 does not say from when the 30 days run, nor how the decision accepting the initiative differs from the one starting the recall; čl. 6 st. 4 states no
  minimum turnout; čl. 10 st. 1 refers to a day of application the act does not set.
- **Leads, not findings** (not searched here; follow-up issue filed by MH-1386):
  - čl. 8 (early elections within 60 days of the end of the term or the recall) against the state Izborni zakon čl. 14.3 st. 2 (within 90 days) and st. 3 (30 to 90 days from the call);
    čl. 9 and Izborni zakon čl. 13.7 st. 3 send early elections to both laws.
  - Kanton Sarajevo 22/00 čl. 28 st. 1 and 29 item 5 (the council elects the mayor) against čl. 4 st. 1 and the FBiH Constitution čl. VI.3 st. 3; čl. 28 st. 2 (dismissal by two thirds
    of the council) against čl. 6 st. 4 (the citizens decide); čl. 33 st. 1 (the council elects a new mayor within 30 days) against čl. 7 st. 2 and 8; čl. 33 st. 2 (the statute names the
    replacement) against čl. 7 st. 1 (whom the mayor authorises).
  - čl. 12 (pay after office by length of service, partly at 50%) against the Zakon o plaćama i naknadama u organima vlasti FBiH čl. 11 (12 months at full pay); weak as far as read: its
    čl. 2 defines both offices as federal ones, but čl. 1 also speaks of its application in municipalities; read that part first.
  - Unsko-sanski 8/11 čl. 24 and 26 use 'načelnik' for the city mayor too and so apply 19/08 to them; Posavina 15/19 čl. 22 and Zapadnohercegovački čl. 23 refer to 19/08 only for the
    municipal mayor and name no rule for a city mayor.
  - Against 49/06: its čl. 12 to 15 name the mayor as executive organ and say nothing on election or recall; no lead.
  - The Kanton 10 law (4/98) čl. 21 against čl. 4, 6 and 7: recorded by MH-1690 (BIH-2272, 2273, 2274); do not record it again.

## Administrative fees law (MH-1395)

Acts: `fbih/zakon-o-federalnim-upravnim-pristojbama-i-tarifi-federalnih-upravnih-pristojbi`

- **A submission handed in without the fee**: no provision has it refused. The fee falls due when the submission is handed in (čl. 3 st. 1, čl. 4 st. 1 and 3); if the act was
  performed without the fee, it is collected by force as a tax (čl. 11); not paying is a tax misdemeanour (čl. 17a). Čl. 15 st. 2 only has the receiving body cancel the stamps.
  So the refusal in the office work rulebook 96/19 čl. 11 st. 7 has no basis here, nor does its čl. 20 st. 2 ("po važećim propisima o taksama") lead to one (BIH-1915).
- **Reach**: federal bodies and legal persons with public powers (čl. 1). The cantons have fee laws of their own; the ŽZH law does refuse (that canton's notes), the others were not read.
- Items 1 to 11 of čl. 7 and 1 to 25 of čl. 8 are one norm each, all items in its action. Penalties: čl. 17a refers to čl. 80–94 of the Zakon o Poreznoj upravi and sets no fine.
- **Searched in MH-1413** (`documentation/leads/mh-1413-administrative-fees.md`): čl. 17a is BIH-2316 (since 44/22 the articles it cites prescribe nothing on not paying). The leads below were dropped there; the range in čl. 7 stays open.
- **Leads, not findings**: čl. 12 st. 1 (since 43/13: five years after the end of the year) against st. 4 (in any case five years from the day the obligation arose), so that st. 4 as a rule ends first;
  čl. 13 st. 1 and čl. 14 st. 2 say the same; čl. 7 "tar. br. 1-6" or "16" is a question of the source (`meta.json`).

## Zakon o materijalnoj podršci porodicama s djecom (MH-1537)

Acts: `fbih/zakon-o-materijalnoj-podrsci-porodicama-s-djecom`

- **Text.** 52/22 with 58/24. The amending law changed the unit that counts: 'porodica' (children and their parents or adoptive parents, or relatives bound to
  maintain them) in place of 'zajedničko domaćinstvo', which the Law no longer defines. 58/24 čl. 9 (pending requests, earlier decisions) is only in `meta.json`.
- **Addressees.** `first-instance authority`, `centre for social work or municipal social protection service` where the Law names it, `Federal Ministry of Labour and
  Social Policy (Ministarstvo)`, `cantonal ministry competent for social and child protection`, `legal representative of the child (zakonski zastupnik djeteta)`,
  `beneficiary of the aid for an unemployed new mother (…)`, `federal and cantonal inspectors of social and child protection`, `Coordination body (…)`.
- **Conditions of the child allowance** (čl. 13 st. 1): one `permission` listing them all and a `definition` per item. Grounds on which a right ends (čl. 16, 21) are one
  `definition` per item. Fined acts (čl. 43, 44) are `prohibition` with the fine.
- **Value keys**: `percent` / `percent_max` (of the lowest pay in the Federation, 'najniža plata'), `divisor`, `count_items`, `applies_after_months`.
- **Searched in MH-1539** (`documentation/leads/mh-1539-family-support.md`): BIH-2506 to BIH-2509; the other leads of `mh-1537-family-support.md` were dismissed there.

## Zakon o ugostiteljskoj djelatnosti (MH-2075)

Acts: `fbih/zakon-o-ugostiteljskoj-djelatnosti`

267 norms for all 76 articles (32/09), every paragraph linked. Conventions: `corpus/conventions/catering.md`.

- **Citing.** No paragraph is numbered: `st. P` is the P-th. Points printed '1.' and dashes have no `tač.` form: their norms are on the paragraph (`#cl-11-1.3` …); `refs` name such a point as `tač. N`. The norms of
  čl. 4 st. 3, 11 st. 1 and 66 st. 1 that MH-2060 wrote keep their ids, so `#cl-11-1` is point 2, `#cl-11-1.2` point 7 and `#cl-66-1` point 4.
- **Read as printed**: čl. 17 (points 2 to 8 of čl. 16 st. 1, which has 7); čl. 50 st. 1 (holiday houses placed in point 2 of čl. 41 st. 1; they are in point 1). Leads: `documentation/leads/mh-2075-catering.md`.

## Zakon o arhivskoj građi (MH-2105)

Acts: `fbih/zakon-o-arhivskoj-gradji-federacije-bosne-i-hercegovine`

- As published (45/02), no amendment found. Paragraphs are cited by position; items are printed '1.', so each is a further norm on its paragraph.
- **Addressees**: `creator or holder of registry material (stvaralac i imalac registraturne građe)`, `… of archival material (… arhivske građe)`, `… of registry and archival material (…)`, `private
  creator or holder of archival material (čl. 26)`, `Archive of the Federation (Arhiv Federacije)`, its `director`, `Government of the Federation (Vlada Federacije)`, `canton (kanton)`. Value key: `period_years_max`.
- **Reach**: federal bodies, institutions and associations (čl. 2). Material of cantonal, city and municipal bodies is left to a law of the canton (čl. 10 st. 2), which keeps the principles of
  the articles čl. 10 st. 3 lists; čl. 37 st. 3 and 41 reach cantonal bodies directly. No provision founds a cantonal archive or names its form (`documentation/leads/mh-1715-archive-law.md`, BIH-1889).
- **Leads**, not searched: the responsible person's fine for the same acts is 800 to 2.000 KM in čl. 43 and 100 to 1.000 KM in čl. 44 st. 2 (whether 'odgovorna osoba stvaraoca i imaoca' and 'odgovorna osoba u pravnoj osobi' are
  the same person when the creator is a legal person); čl. 37 st. 4 gives federal validity only to examinations before 'komisijama iz stava 2.', while the commission of a canton is named in st. 3; čl. 46 st. 1 sets 30 days for
  the regulations, čl. 41 none; čl. 19 st. 1 (hand over after 30 years at the latest) and čl. 21 st. 1 (50 years for two ministries).
