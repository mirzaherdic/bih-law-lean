# Notes on single acts: Srednjobosanski kanton / Kanton Središnja Bosna

Notes on single acts (or a few acts) of this legal order. The general rules are in `corpus/README.md`; the conventions
for kinds of act in `corpus/conventions/` (the canton's police officials law: `corpus/conventions/internal-affairs.md`,
MH-197). Each section names its acts' directories under `corpus/`.

## Police officials law (MH-197)

The SBK Zakon o policijskim službenicima Kantona Središnja Bosna (MH-197; Croatian edition, 12/06, 1/08, 12/09 with 9/18 and 7/24, `canton-srednjobosanski/zakon-o-policijskim-sluzbenicima-kantona-sredisnja-bosna`) is built from the Ministry of Internal Affairs' text (mupsbk-ksb.gov.ba, not gazette pages), which works in 1/08 and 12/09; the issues 12/06, 1/08 and 12/09 are on no free official site, so the base wording is unchecked against the gazette. 9/18 (čl. 104a, 104b, POGLAVLJE Xa) and 7/24 (37 amending articles; in force 15. 6. 2024) are applied from the Croatian edition of their issues by `scripts/corpus/sbk_internal_affairs.py`. Five edits of 7/24 quote words the Ministry's text prints differently (čl. 64 st. (4), 70 st. (2), 72 st. (1), 101 st. (1), 112 st. (6)); each is applied as the change it names (`meta.json` notes). Since 7/24 rewrote čl. 68 with five paragraphs, čl. 132 tač. d) cites a st. (6) that no longer exists (LINT-00114). Since 7/24 deleted čl. 46 tač. g) (the ICTY condition) and wrote it into čl. 135 st. (4), the exemption there from 'točke b) članka 46.' (the age limit) reads as printed, the ICTY condition now a condition of the exemption. The unofficial chapter and section titles ('Odjeljak 1 - …') are kept in `part`. The interior law (Zakon o unutarnjim poslovima, 3/97 … 4/05) was transcribed from the Ministry's scan in MH-773 (its own section below).

## Zakon o prostornom uređenju and Zakon o građenju (MH-199)

Acts: `canton-srednjobosanski/zakon-o-prostornom-uredjenju`, `canton-srednjobosanski/zakon-o-gradjenju`

- The canton has two laws where most cantons have one: the Zakon o prostornom uređenju (11/14, with the Zakon o
  izmjeni i dopuni 1/25 applied: čl. 60 st. (4), čl. 116 replaced) and the Zakon o građenju (10/14, with the Zakon o
  dopunama 1/25 applied: čl. 31 st. (1) tač. n), st. (3), (4); čl. 50 st. (2); čl. 51 st. (1), st. (2) tač. a); čl. 54
  st. (3); čl. 81 st. (2)). Both number paragraphs '(1)' and list items 'a)' (`tač. a` …); some items hold sub-items
  '1)' (spatial planning law čl. 16, 59, 65 st. (1) tač. d)), which have no `tač.` form: one norm per lettered item
  whose `action` names every sub-item.
- Spatial planning law čl. 2 is one paragraph whose 24 definitions run a) … l), lj), m), n), nj), o), p), r), s), š),
  t), u), v): the letters are irregular for the coverage report (no č, ć, dž, đ), so the article is one unit and each
  definition is a norm on `čl. 2` (ids `#cl-2` … `#cl-2.24`), its letter named in `action` ("(definition lj) …"). The
  construction law's čl. 2 prints its lead-in unnumbered (unit `čl. 2 ¶1`, a `no_norm` record) and its 27 definitions
  as paragraphs '(1)' … '(27)'.
- Construction law čl. 81 had one unnumbered paragraph; 1/25 adds 'stav (2)' after 'stav (1)', so its first paragraph
  is unnumbered (unit `čl. 81 ¶1`, cited `čl. 81` with a quote from it). An unnumbered line after a numbered paragraph
  is a line of that paragraph and is cited there (spatial planning law čl. 41 st. (5) and (6), čl. 44 st. (2);
  construction law čl. 65 st. (4), čl. 70 st. (2)).
- Addressees (the ZDK words of MH-181 in the forms of these laws): `Assembly (Skupština Kantona)`, `government (Vlada
  Kantona)`, `Ministry (Ministarstvo)` (the Ministarstvo prostornog uređenja, građenja, zaštite okoliša, povratka i
  stambenih poslova), `Federal Ministry (Federalno ministarstvo)`, `Cantonal Institute (Kantonalni zavod)` (the
  Kantonalni zavod za urbanizam, prostorno planiranje i zaštitu kulturno-historijskog naslijeđa), `municipality
  (općina)`, `municipal council (općinsko vijeće)`, `municipal head (općinski načelnik)`, `municipal service (općinska
  služba)`, `Ministry or municipal service` where the text names both, `competent authority (nadležni organ)` or
  `competent authority (organ uprave nadležan za poslove građevinarstva)`, `holder of preparation (nosilac pripreme)`,
  `maker of the plan (nosilac izrade)`, `investor (investitor)`, `designer (projektant)`, `auditor of the design
  (revident)`, `authorised legal person (ovlašteno pravno lice)` (nostrification), `contractor (izvođač radova)`, `site
  manager (voditelj građenja)`, `supervising engineer (nadzorni inžinjer)`, `supervisor (nadzorni organ)`, `technical
  inspection commission (komisija za tehnički pregled)`, the cantonal and municipal urban-planning and building
  inspectors (`inspector (inspektor)` where the text names no kind), `owner of the building (vlasnik građevine)`,
  `party (stranka)`, `applicant (podnosilac zahtjeva)`, the fined or punished persons of the penal provisions, `any
  person` for passive duties that name no actor, and the document or term itself for what a plan, permit or definition
  is or contains.
- Penal provisions (spatial planning law čl. 107–111, construction law čl. 74–80): one `prohibition` norm per conduct,
  the range of the person the paragraph fines in `fine_min_km` / `fine_max_km`, `refs` the provision the conduct cites;
  the further persons fined for the same offences are norms on the paragraph that names them. Spatial planning law čl.
  108 (a criminal offence of an official) has `prison_months_min` 3, `prison_months_max` 36.
- Value keys besides the usual ones: `deadline_date`, `deadline_annual`, `duration_min_days` / `duration_max_days`,
  `duration_max_years`, `duration_days_detailed`, `period_years_min` / `_max`, `period_min_months`, `period_max_years`,
  `extension_years`, `extension_max_months`, `duration_max_months`, `population_min`, `urban_core_population_min`,
  `capacity_min_mw`, `voltage_min_kv`, `power_max_kw` (spatial planning law čl. 60 st. (4) tač. a), 'do i uključivo
  23 kW'), `power_more_than_kw` (the construction law's 'preko 23 kW'), `land_class`, `land_class_max`, `area_min_ha`,
  `fishpond_area_min_ha`, `volume_min_m3`, `volume_max_m3`, `area_max_m2`, `retaining_wall_height_max_m`,
  `billboard_area_more_than_m2`, `panel_area_more_than_m2`, `width_min_m`, `count_per_year_min`, `count_copies`,
  `experience_min_years_alt`, `age_max_months`, `damage_percent_more_than`, `built_after_date`, `built_before_date`,
  `tape_width_cm`, `letter_height_cm`, `in_force_day_after_publication`.
- Validity: neither base issue gives a day (11/14's masthead prints 'septembra 2014.', the file of 10/14 has no
  masthead); both laws enter into force on the eighth day after publication (spatial planning law čl. 120, construction
  law čl. 84), and deadlines counted from it carry `deadline_from` "entry into force of the law (the eighth day after its
  publication in Službene novine SBK 11/14)" (or "… 10/14"). The amending laws 1/25 were published on 6. 1. 2025 and
  entered into force on 14. 1. 2025; the provisions they wrote carry "as inserted by 1/25 (in force 14. 1. 2025)", "as
  amended by …" or "as replaced by …". The replaced čl. 116 of the spatial planning law speaks of the entry into force
  of 'ovog Zakona', which may mean 1/25 or 11/14; the norm says so.
- Read in MH-199 and kept as printed (the norm states the evident sense and says the doubt):
  - spatial planning law: čl. 26 st. (2) cites čl. 22 for the adoption procedure of čl. 23; čl. 27 st. (1) cites
    'alinejama 5. i 6. tačke a) člana 16.' for the sub-items 5) and 6); čl. 53 and čl. 56 st. (1) cite čl. 48 (protective
    zones) for 'zaštićena područja'; čl. 65 st. (3) 'stava (1) člana 64. ovoga člana'; čl. 76 st. (3) 'Urbanistička
    saglasnost iz stava (1)', where st. (1) defines the temporary building; čl. 80 st. (1) sends the request to the
    Ministry 'i' the municipal service; čl. 92 st. (2) gives the municipal service the programme that čl. 89 st. (2)
    gives the municipal council; čl. 104 st. (1) 'stava (1) člana 100.' (čl. 100 has one paragraph); čl. 106 st. (4)
    an 'ovjereni izvještaj' that st. (1) and (3) do not name; čl. 109 st. (2) 'prijestup' and 'kaznit će i'; slips
    'uređenjima' (čl. 5), 'obilježjja' (čl. 19 st. (4)), 'pet godine' (čl. 99 st. (3)), 'o dana prijema' (čl. 103
    st. (4)), '110 KV' (čl. 59 tač. b));
  - construction law: čl. 2 st. (20) tač. a), čl. 54 st. (4), čl. 68 st. (1) tač. e) and čl. 79 st. (1) tač. d) cite
    'poglavlje II' for the technical properties (POGLAVLJE I), čl. 79 st. (1) tač. e) 'poglavlje III' for building
    products (POGLAVLJE II), čl. 80 st. (1) tač. a) 'poglavljem 1. dijela poglavlja I.'; čl. 24 st. (8) 'Mišljenje iz
    stava (1)' for the opinion of st. (7); čl. 31 st. (1) tač. m) excludes the works of čl. 2 st. (13)–(17), which define
    other terms; čl. 39 st. (2) 'Izuzetno od … stava (2) člana 30.'; čl. 53 'građevine iz stava (2) člana 35.' (a list of
    attachments); čl. 54 st. (5) (st. (4) before 1/25) 'iz stava (2)', not updated by 1/25's renumbering; čl. 67 st. (3)
    cites čl. 58 for the trial operation of čl. 56; čl. 68 st. (1) tač. d) 'stava (1) člana 66.' (one paragraph); čl. 71
    st. (7) 'člana 64. do člana 80.'; čl. 72 st. (3) 'iz stava (2)'; čl. 74 st. (1) tač. m) cites čl. 54 st. (2); čl.
    76 st. (1) tač. c), d) cite čl. 20 st. (3), tač. e) čl. 21 st. (6) tač. b), tač. l) the point f) of čl. 21 st. (6),
    which lists a) to e) (lint entry LINT-00115); čl. 45 st. (2) permits connecting unpermitted buildings to the
    networks (a negation may have been meant); čl. 63 st. (5) 'Odredba o uklanjanju građevine i stava (1)'; čl. 73
    st. (1) prints its third item '(c)' (no unit; its norm is on the paragraph); čl. 78 st. (1) tač. e) prints the cited
    provision blank, '(član __stav __ ovoga zakona)'; čl. 79 st. (3) prints the labels 'c.)' and 'n )'; slips
    'projektili' (čl. 19 st. (5)), 'a staklenik' (čl. 31 st. (1) tač. f)), 'urbanistička saglasnost s ili' (čl. 35
    st. (2) tač. a)), 'sruke' (čl. 52 st. (6)), 'maja1974' (čl. 59 st. (4)), 'Zakona prostornom uređenju' (čl. 65
    st. (6)), 'Zakon o građenu' (čl. 83).

## Preschool, adult education and recognition laws (MH-767)

Acts: `canton-srednjobosanski/zakon-o-predskolskom-odgoju-i-obrazovanju`, `canton-srednjobosanski/zakon-o-obrazovanju-odraslih-osoba`,
`canton-srednjobosanski/zakon-o-priznavanju-inostranih-obrazovnih-isprava`

- The SBK preschool, adult education and recognition laws (MH-767; 10/17 with 11/21, 5/17 with 10/21, 8/26; the Bosnian
  edition) number paragraphs '(1)' and items 'a)'. Conventions: `corpus/conventions/education.md`.
- Dates: 5/17 was published on 14. 4. 2017 (in force 22. 4. 2017), 10/17 on 8. 8. 2017 (16. 8. 2017), 10/21 on 12. 10. 2021
  (20. 10. 2021), 11/21 on 23. 11. 2021 (1. 12. 2021), 8/26 on 27. 7. 2026 (4. 8. 2026); each law on the eighth day.
- Adult education law, references 10/21 left behind when it renumbered: čl. 14 st. (8) 'iz stava (3)' (the non-formal
  programmes, now st. (5)); čl. 9 st. (7) and čl. 39 st. (2) 'iz stavova (1) i (2) člana 8.' (the former formal and
  non-formal providers). Čl. 45 st. (2) cites čl. 25 st. (3) for the andragogical training of st. (4). In čl. 47a 'ovoga
  zakona' is read as 10/21 for the one-year period (the norm says so). Čl. 16 st. (4) names a rulebook of čl. 14 that čl. 14
  does not mention. The definitions of čl. 3 items 28 and 29 hold rules on educational leave and penal institutions.
- Preschool law: references one or two articles too low in čl. 58 st. (1), 73, 75 and 77 (LINT-00134 to LINT-00137 are the
  ones whose target does not exist; the others point to an existing, wrong article); čl. 72 cites correctly. 11/21 deleted
  the expert commission of čl. 25; the commission of čl. 27 remains.
- Recognition law: čl. 19 st. (2) 'Potvrda iz stava (2)' means st. (1); čl. 8 st. (2) cites čl. 2 st. (6) for academic
  recognition (st. (10)). The form printed after the law is headed 'Obrazac-POI', while čl. 6 st. (2) calls it 'O-ZOP'; it is
  not in `articles.jsonl`. The repealed nostrification law (10/02) is not in the corpus.

## Zakon o osnovnoj školi (MH-765)

Act: `canton-srednjobosanski/zakon-o-osnovnoj-skoli`

- The SBK Zakon o osnovnoj školi (MH-765; 11/01 with 17/04 applied, the Bosnian edition transcribed from the Ministry's
  scans) is **incomplete**: čl. 6–12 and 92–99 stand on gazette pages the scan lacks (`meta.json` `excerpt.left_out`).
  Never read a missing rule as an omission of the law: the conditions for founding a school (čl. 7–12, with the Register
  of čl. 9), the rest of the penal provisions and the transitional provisions are among them. čl. 10a (17/04) is kept.
- The law numbers no paragraph: `čl. N st. P` is the P-th entry of `paragraphs`, an article of one entry `čl. N`. List items (dashes,
  '1.', 'a.') have no `tač.` form: one norm per item, the item named in `action` ("(item 3) …"), except the contents of the rules
  (čl. 32), the measures (čl. 55), supervision (čl. 69) and society's needs (čl. 86), one norm and a `covered` record.
- Addressees and keys follow MH-144, MH-148 and MH-175. The school's governing organ is `school (governing board; upravni odbor)`: the
  Bosnian edition says 'upravni odbor', the Croatian one 'školski odbor'. `minister` and `ministry` are kept apart as the text
  names them. Further value keys: `lesson_minutes_special_school`, `working_weeks`, `period_working_days`, `month`.
- Provisions 17/04 wrote carry "as replaced by 17/04 (in force 2004-12-31)" or "inserted by …"; paragraphs only renumbered (čl. 72)
  carry none. Provisions on adults (čl. 1, 17 st. 1, 33 st. 6, 36 st. 2, 41, 42, 90 st. 1 item 9) carry the condition that they ceased
  to apply on 2017-04-22 (Zakon o obrazovanju odraslih osoba 5/17 čl. 48, which names no article: which provisions it
  means is this project's reading).
- 17/04 is not worked through the whole law: čl. 19, 22, 46 and 52 still speak of grades to VIII and an eight-year school beside the
  nine-year school of čl. 3 st. 3.

## Zakon o srednjoj školi (MH-766)

Act: `canton-srednjobosanski/zakon-o-srednjoj-skoli`

- The SBK Zakon o srednjoj školi (MH-766; 11/01 with 17/04 and, since MH-1737, 15/12 applied; the Bosnian edition, 11/01 and 17/04 transcribed from
  the Ministry's scans) has all its articles. 15/12 (in force 15. 12. 2012) rewrites čl. 64 (assessment of pupils) and nothing else.
- **15/12 čl. 1 st. (2) is not in čl. 64**: the Ministry adopts the closer rules on the assessment of pupils within 60 days. It stands after the closing quotation mark,
  as a provision of the amending law; the Ministry cites it as 'stavak 2. članka 64.'. Reasons and words: `meta.json`. Never say that nobody has that power.
- The law numbers no paragraph: `čl. N st. P` is the P-th entry of `paragraphs`, an article of one entry `čl. N`. List items (dashes,
  '1.', 'a.') have no `tač.` form: one norm per item, the item named in `action` ("(item 3) …"), except the contents of the rules (čl. 39),
  the measures (čl. 76) and supervision (čl. 97), one norm and a `covered` record. In čl. 111 the item 17/04 added stands fourth, with
  a dash, so "(item 5)" to "(item 7)" are printed '4.' to '6.'.
- Addressees and keys follow the primary school law (MH-765): `school (secondary; srednja škola)` or the kind the text names, `school
  (governing board; upravni odbor)` ('školski odbor' in the Croatian edition). Further value keys: `lesson_minutes_practical`,
  `fraction_above`, `half_years_max`, `period_working_days_min`, `period_weeks`.
- Provisions 17/04 wrote carry "as replaced by" / "inserted by" / "as amended by 17/04 (in force 2004-12-31)"; paragraphs only
  renumbered (čl. 26 st. 4, čl. 55 st. 4 and 5) carry none. Čl. 18 st. 2–4 were written for the st. 1 that 17/04 replaced; the norms say so.
- Adult education: 5/17 čl. 48 ended the provisions 'koje se odnose na obrazovanje odraslih osoba' on 2017-04-22 without naming them; only
  čl. 22 item 2 carries that condition, as a reading. The rules on part-time pupils (vanredni učenici) carry none.

## Rulebook on assessing and advancing teachers (MH-1222)

Act: `canton-srednjobosanski/pravilnik-o-ocjenjivanju-napredovanju-i-stjecanju-statusa-ucitelja-nastavnika-profesora-i-strucnih-saradnika-u-osnovnim-i-srednjim-skolama-u-srednjobosanskom-kantonu`

- Bosnian edition, 7/21 with 4/22, 6/23 and 2/25 applied. Each rulebook entered into force on the day of its adoption (10. 6. 2021, 23. 3. 2022,
  17. 4. 2023, 7. 1. 2025), before it was published; norms of amended provisions carry that day.
- **Two things are acquired**: a title (*zvanje*: mentor, savjetnik, viši savjetnik; čl. 5, 29–34, by grades and points, for four years) and a status
  (*status*: mentor, savjetnik; čl. 6, by years of work and a grade). Do not compare a rule on one with a rule on the other.
- **Read the Croatian edition before resting a finding on čl. 15 st. 2, 31, 36 st. 2 or 40**: the editions differ there (`meta.json` notes).
- Sub-items '1)' of čl. 11, 12 and 17 have no `tač.` form of their own: one norm per lettered item, its `action` naming them all.
- The first paragraph of čl. 26 is unnumbered: its items are cited `čl. 26 tač. a`, the paragraphs of 6/23 `čl. 26 st. 2` and `st. 3`.
- The forms are not in `articles.jsonl`; `meta.json` says where they depart from the articles (Obrazac 1 – SS still offers 0 to 6 points).
- The repealed rulebook 9/13 covered preschool staff too and was adopted by the minister (`corpus/sources/canton-srednjobosanski.md`); 7/21 does not cover them.
  No newer act on assessing them is in the gazette to 14/26 (searched in MH-1227; `documentation/leads/mh-1225-sbk-teacher-assessment.md`, section 5).

## Zakon o unutarnjim poslovima (MH-773)

Act: `canton-srednjobosanski/zakon-o-unutarnjim-poslovima`

- The SBK Zakon o unutarnjim poslovima (MH-773; Croatian edition, 3/97 with 8/02, 10/02, 17/02, 2/03, 4/05) is transcribed by hand
  from the Ministry's scan. The five amending issues are three laws: 8/02 and 17/02 are laws the High Representative enacted, 10/02 and
  2/03 the Assembly's adoption of the same articles; each pair is applied once, in the Assembly's wording.
- **Weigh čl. 137 of the police officials law 12/06 before any conflict between the two laws**: it ended the validity of all
  provisions on matters it regulates, naming none. The norms of provisions with a direct counterpart there carry a condition naming it.
- 4/05 renamed 'Županija' to 'Kanton' in the Croatian text only; the adjective 'županijski' stays in čl. 12, 17, 24, 63 and 75. Norms do not
  mark the renaming.
- The law numbers no paragraph: `čl. N st. P` is the P-th entry of `paragraphs`, an article of one entry `čl. N`. In čl. 26 the oath's
  text is part of st. 8, as 17/02 counts it. Repealed: čl. 18, 19, 37, 38.
- čl. 17 st. 4 (3/97: daily operational decisions with heads and unit commanders) and st. 5 (8/02: all operational decisions with
  the police commissioner) both stand; 8/02 did not delete the first.
- čl. 32 st. 2 says 24 hours since 17/02 (72 before); čl. 35 lost its sentence on extension by the investigating judge.
- Provisions tied to the UN Mission and the IPTF (čl. 19c st. 2 and 4, 19d st. 2, 19e st. 1, 19h st. 2, 19k) mostly apply only during its
  mandate, as they say themselves; the corpus holds no text on when it ended.

## Civil service: the law taking over the FBiH law (MH-935, MH-985)

Act: `canton-srednjobosanski/zakon-o-preuzimanju-zakona-o-drzavnoj-sluzbi-u-federaciji-bosne-i-hercegovine` (7/11, in force 2. 7. 2011; ingested in MH-985).

- It makes the FBiH Zakon o državnoj službi cantonal law (čl. 1), in the cantonal and the municipal bodies (čl. 2), until the canton has its own civil
  service law: name both acts in a finding.
- **Which wording.** It names 29/03, 23/04, 39/04, 54/04, 67/05, 8/06 and 77/06 (a Constitutional Court judgment), not 4/12, and is silent on later
  amendments. The corpus text of the federal law has 4/12 applied. Before comparing, undo the edits named '4/12 čl. …' in
  `scripts/corpus/amendments/fbih-zakon-o-drzavnoj-sluzbi-u-federaciji-bosne-i-hercegovine.json` (čl. 1, 2, 6, 7, 9, 11, 25, 31, 38–46, 52, 66a, 72, 74, 74a):
  a finding on one of these must state the doubt; the other articles read the same either way.
- It does not mention employees (namještenici).
- **Against the interior law** (MH-1007): same rank; the later general law against the earlier special one, with crossing clauses (interior law čl. 55, federal
  law čl. 47), so nothing settles a pair (settled in MH-1047). Read `documentation/leads/mh-1007-sbk-interior-civil-service.md` first.

## Zakon o plaćama i naknadama policijskih službenika (MH-977)

Acts: `canton-srednjobosanski/zakon-o-placama-i-naknadama-policijskih-sluzbenika-srednjobosanskog-kantona`

- **čl. 20 since 8/26** numbers its paragraphs (1), (2), (1), (2), (3), in both editions, while its text cites 'stav (3)' for the third. Norms of the
  first two are cited 'čl. 20 st. 1 / 2'; those of the last three on 'čl. 20', with the place named in a condition.
- **čl. 24 st. (3)**: 8/26 deletes a bracket it quotes in other words than the law had; applied as the change named.
- **Pay provisions of the Zakon o policijskim službenicima** ended where this law regulates them differently (čl. 35 a)): weigh it before comparing.
- The base and the point (čl. 8) are in the yearly law on the execution of the budget, the amounts of čl. 16, 20, 23, 27 and 28 in Government decrees;
  none is in `corpus/`.
- **Leads read at extraction, not searched** (MH-1020): the floor of 70% (čl. 6 st. (3)) against the federal cap (45/10 čl. 33 st. 1); čl. 4 c)
  (payment only up to the budget's funds) against that floor; čl. 13 and 33 d) cite a range with the deleted čl. 21; čl. 17 st. (3)–(5); čl. 26.

## Law on the organisation of the cantonal administration (MH-1365)

Act: `canton-srednjobosanski/zakon-o-organizovanju-i-djelokrugu-kantonalnih-ministarstava-i-drugih-tijela-kantonalne-uprave-srednjobosanskog-kantona`

- 15/12 of 7. 12. 2012 (the whole issue since MH-1737; `meta.json` lists where the earlier extract differed) with 11/19 applied; **the correction 17/12 is missing** (`corpus/sources/canton-srednjobosanski.md`): say so in a finding that quotes 15/12.
- **The Police Administration.** The law does not name it. čl. 5 gives the internal affairs, the organisation of the police among them, to the Ministarstvo
  unutrašnjih poslova. The cantonal administrations it founds are the four independent ones of čl. 13 and the forest administration within a ministry (čl. 9 st. (2)).
  So the Uprava policije is no cantonal administration founded by the law that 35/05 čl. 46 asks for; it stays a unit of the Ministry (interior law čl. 3 st. 1), and
  35/05 čl. 60 st. 4 (the independent powers of a director within a ministry) does not reach the police commissioner. Unlike Zapadnohercegovački kanton (BIH-1262).
- **Who decides on civil servants**: not said. čl. 22 leaves the management of ministries, administrations and organisations to the federal law on the
  organisation of the administration (35/05), čl. 23 the internal organisation to rulebooks. The rulebook of the Ministry of Internal Affairs was not read.
- The statement 'Uprava policije je kantonalna uprava u sastavu Ministarstva' in 8/26 is a court's account of Kanton Sarajevo's law, not of this canton's.
- **Norms** (MH-1371, 234): one per area of a body's scope. The missing 17/12 may touch any provision taken from 15/12, all but čl. 4 and 12, which 11/19 wrote anew:
  read a norm on them with that doubt. čl. 5 prints 'stavljanje u promet opojnih droga i druga krivična djela' as an item of its own; the norm says how it is read.
- **Tasks 'utvrđene zakonom'** (MH-1387): čl. 5, 12 and 16 list what other laws give the body, not a competence of their own; read so in BIH-1886, 1887 and 1888.
- **Leads read at extraction** (MH-1371); searched in MH-1381 (`documentation/leads/mh-1381-sbk-organisation-of-administration.md`): BIH-1886 to 1889, the other leads dropped there with reasons:
  - *Appeals against a cantonal urban planning inspector.* Zakon o prostornom uređenju čl. 103 st. (3) sends them to the 'resorni ministar', while čl. 13, 14 st. (2) d) and 25 c)
    put the inspection in an independent administration outside every ministry; 35/05 čl. 126 st. 2 tač. 2 sends them to the 'kantonalni ministar čiji je inspektor' (cantonal law) or the federal inspector (federal law).
  - *Fire inspection given twice inside the law*: čl. 5 (Ministry of Internal Affairs, 'zaštita od požara i eksplozija') and čl. 16 (civil protection, 'zaštita od požara te vatrogastvo');
    the interior law čl. 2 tač. 6 has the Ministry supervise the fire protection rules too.
  - *Driving exam*: čl. 12 gives holding it to the Ministry of Education, čl. 5 only the licences to the Ministry of Internal Affairs; the interior law čl. 2 tač. 6 names
    'vozački ispiti' among tasks 'u vezi sa'. The canton's own later law sides with the state law here: for BIH-1806.
  - *Inspections*: čl. 25 lists no nature protection or hunting inspection and only a 'građevinska', not an urban planning, inspection, where čl. 14 st. (2) has d) and g); its
    'Inspekcija postrojenja pod tlakom' has no namesake there. The education inspection stays in the ministry (čl. 12), as the higher education law čl. 148 has it.
  - *Names of ministries*: the primary and secondary school, preschool and higher education laws write 'Ministarstvo obrazovanja, nauke, kulture i sporta', without 'mladih'
    (čl. 4 h) since 11/19); the adult education law prints both names (čl. 8). The other ministries named in the canton's laws agree with čl. 4.
  - *Bodies the law does not found*: the Pedagoški zavod of the school laws is in neither čl. 13 nor čl. 18; the secondary school law čl. 98 st. 4 still speaks of its future founding.
  - *Against 35/05*: čl. 47 st. 2 knows cantonal institutes, directorates and agencies, and čl. 48 does not extend to the cantons the leave of čl. 40 st. 2 to use other names: the
    Kantonalni arhiv (čl. 18 st. (1) a)). The rulebook of čl. 24 st. (3) needs the government's consent under čl. 52 st. 1 tač. 2, which the 60 days do not mention. No conflict seen
    in čl. 18 st. (2) (čl. 34 st. 4), čl. 22 and čl. 23.

## Zakon o komunalnim djelatnostima (MH-1453)

Act: `canton-srednjobosanski/zakon-o-komunalnim-djelatnostima` (13/13, as published)

- **Buildings without a building permit.** No provision forbids connecting them. čl. 32 st. (1) obliges the owner to connect the building under the conditions of the regulations on
  spatial planning and building, other regulations and the municipal decisions; st. (2) names the building permit as one example of the enclosures ('kao što su … i slično').
  So the Zakon o građenju čl. 45 st. (2) can be met for the water supply (BIH-0770). A municipal decision (čl. 14, 59) may ask for more; none was read.
- **Numbering**: every article numbers its paragraphs or has one; čl. 8 st. (2) has sub-items '1)' under 'a)' and 'b)'.

## Zakon o komunalnim djelatnostima: reading of the norms (MH-1455)

Act: `canton-srednjobosanski/zakon-o-komunalnim-djelatnostima` (13/13). Conventions: `corpus/conventions/energy-and-communal-services.md`.

- **Addressee not named.** The act names nobody in čl. 37 st. (2) (building in a cemetery), 39 st. (2) (mowing) and 40 st. (2) (the fence); the norms name the
  cemetery manager of čl. 36 st. (1), read from čl. 39 st. (1) and 40 st. (1). In čl. 30 (emergency funds in the municipal budget) they name the municipality.
- **References kept as printed.** čl. 19 st. (2) cites čl. 34 st. (2) and (3) for loans for strategic projects, but čl. 34 is on meters.
- **Leads for MH-1457, not searched here.** čl. 18 st. (1) names the activities of čl. 3 st. (1) without items l) and m). čl. 5 st. (4) binds the municipality too, but čl. 54 fines only the
  provider. čl. 53 st. (1) item e) fines the provider for čl. 39 and 40, whose duties lie on the cemetery manager. čl. 55 st. (1) item b) fines the provider for čl. 32, whose duties lie on
  the owner or user of the building.

## Zakon o nabavci, držanju i nošenju oružja i municije (MH-1676)

Act: `canton-srednjobosanski/zakon-o-nabavci-drzanju-i-nosenju-oruzja-i-municije` (12/14 with 9/15 and 10/22). 562 norms for all 86 articles with text (čl. 4 is deleted), every paragraph and list item linked. Conventions:
`corpus/conventions/weapons.md`.

- **Form.** Points '1)' under the letters of čl. 3 and 7 are norms on the letter (`tač. a`, `.2`, …). Items 'aa)' to 'dd)' of čl. 75 st. (1) have no `tač.` form: norms on the paragraph, the item named in `action`. The first
  paragraph of čl. 65 has no number: `čl. 65`. The last sentence of čl. 7 stands after the list of item c): its norm is on `čl. 7 tač. c`.
- **References that miss, said in the norms.** Čl. 27 st. (9) and (10) cite čl. 7 st. (2) and čl. 69 st. (1) cites čl. 7 st. (3), as before 10/22; `refs` names the present category. Čl. 74 st. (1) d) cites čl. 26 st. (5), gone since
  10/22. Čl. 34 st. (6) cites čl. 12 for the conditions of čl. 11. Čl. 50 st. (5) cites st. (2) for the handing over of st. (4). Čl. 71 st. (1) d) cites čl. 58 st. (1), the sale of ammunition is in st. (3).
- **Passive wording.** Čl. 69 to 75 do not name who imposes the measures: `court (sud)`. Where the text is passive on issue or seizure, the norm names the competent police station (the Ministry in čl. 53, 57 and 59) and says so.
- **Leads** for MH-1680: `documentation/leads/mh-1649-weapons-public-order.md`, "Noticed while extracting the SBK weapons norms".

## Zakon o zaštiti od požara i vatrogastvu (MH-1726)

Act: `canton-srednjobosanski/zakon-o-zastiti-od-pozara-i-vatrogastvu`

- **The published text since MH-1731**: the whole issue 15/12 (7. 12. 2012) was found. Before that the act was the text sent to the vote; the differences of
  substance (čl. 37, 49, 50, 73, 78, 104, 112) are in the `meta.json` notes. A finding on any article can be certified. Čl. 112 and 114: read judgment
  U-54/23 (6/24) with them.
- **Citations** are printed with the paragraph first: 'stava (1) člana 31.', 'tačke a) stava (1) člana 64.', 'stavova (2) i (3) člana 99.'.
- The law follows the FBiH law 64/09 almost article by article (čl. 19 to 33 are mostly one number behind the federal ones, čl. 37 to 67 one ahead, čl. 68 to
  132 have the same numbers). The norms are written by hand in `scripts/corpus/sbk_fire_protection_norms.txt`, in the format of the federal law's file (MH-1716) and in
  its words where the two laws say the same; change that file, not `norms.jsonl`.
- 'Federalni zakon' is the FBiH law 64/09 (čl. 5). An article number followed by 'Federalnog zakona' is the federal law's and is not in `refs` as an
  article of this act.
- Čl. 2 tač. aa) to ee) have no `tač.` form: the norm for ee) is on `čl. 2`.
- Two inspections, divided question by question: the Kantonalna uprava za civilnu zaštitu has the questions of čl. 144 st. (2) and (3); the ministry
  of the interior the rest, 'osim u vezi s pitanjima koja su, prema članu 144. ovoga zakona, stavljena u nadležnost inspekcije Kantonalne uprave' (čl. 147
  st. (1)), in the objects of čl. 148 st. (1) (BIH-1886).
- The deadlines of čl. 159 and 160 run from the entry into force of the federal law (2009), so they had passed when this law was published.
- Doubtful references, printed so in 15/12: čl. 23 st. (2) and čl. 46 st. (1) cite čl. 21 st. (4), which only refers on to the federal law's čl. 22 st. (4); čl. 39
  cites čl. 48 of the Zakon o građenju 11/05, since replaced by 10/14. Čl. 88 st. (2) cites 'člana 29. ovoga zakona', the categories of buildings.

## Laws on the execution of the budget, 2024 to 2026 (MH-1842)

Acts: `canton-srednjobosanski/zakon-o-izvrsavanju-budzeta-srednjobosanskog-kantona-za-2024-godinu`, `canton-srednjobosanski/zakon-o-izvrsavanju-budzeta-srednjobosanskog-kantona-za-2025-godinu`, `canton-srednjobosanski/zakon-o-izvrsavanju-budzeta-srednjobosanskog-kantona-za-2026-godinu`

- **All three are read whole** (2026: MH-1854; 2024 and 2025: MH-1863). 2024 states the budget positions in long paragraphs, one norm each; 2025 and 2026 in lists. The letters of the lists in čl. 30, 31 and 34 differ between 2025 and 2026.
- **Slips printed in 2025, said in the norms**: čl. 28 st. 5, čl. 30 st. 6, čl. 31 st. 6 (7/25). Leads: `documentation/leads/mh-1863-budget-execution-laws-2024-2025.md`.
- **Slips printed in 2026, said in the norms**: čl. 25 st. 3 and 4 cite their own number, čl. 26 st. 2 has no verb, čl. 32 st. 5 says 'na osnovu Vlade', čl. 41 st. 1 cites čl. 7 st. 5 of the debt law (45/25 has three paragraphs there).
  Leads: `documentation/leads/mh-1854-cantonal-budget-execution-laws.md`.
- **The base of the first half-year is not in the text**: each amendment of July replaces the amount in čl. 21 st. 2. From 1 January to 30 June it was 385 KM (2024), 425 KM (2025), 480 KM (2026): `meta.json`.
- **Conflict clause**: čl. 57 puts the law before other laws and rules on the rights of budget users; it is a cantonal law, so this does not reach federal law.
- **Leads**: `documentation/leads/mh-1842-cantonal-police-pay-bases.md`.

## Odluka o osnivanju Komisije za drugostepeno upravno rješavanje (MH-2058)

Act: `canton-srednjobosanski/odluka-o-osnivanju-komisije-za-drugostepeno-upravno-rjesavanje`

- **Who decides appeals in the canton**: čl. 1 gives the Government's Commission the appeals against first-instance decisions of all cantonal administrative bodies and institutions made under cantonal law. Read it whenever a cantonal law lets a ministry
  decide and names nobody for the appeal (public order law čl. 5). A law that names a body or excludes the appeal goes before it (building law čl. 37 st. 6, laws of 10/24 on gatherings čl. 16 and on events čl. 10).
- **Not for decisions under federal law**: those go to the federal body (FBiH law on administrative procedure čl. 224 st. 4).
- **Before 21 May 2026** the decision of 2003 set up the same Commission (čl. 10).
- **It is a Government decision.** The FBiH law (čl. 224 st. 1) wants the body 'određen zakonom kantona'; the cantonal law it rests on, Zakon o Vladi čl. 17 st. 1 tač. g), was not read.
- **Norms (MH-2065)**: 22, every paragraph linked. Fees per completed case are `fee_km_per_case`. Unnumbered paragraphs are further norms on the article (`#cl-7`, `#cl-7.2`).
- **Inspectors of the Kantonalna uprava za inspekcijske poslove** have no minister, so ZOOU čl. 126 st. 2 tač. 2 names nobody for them; where no special law does, the Commission hears the appeal.
- **What was compared**: `documentation/leads/mh-2065-sbk-appeals-commission.md`; its entry into force against the canton's Constitution: BIH-2994; the fees against the decree 4/26: next section.

## Uredba on working bodies and the fees for work in them (MH-2073)

Act: `canton-srednjobosanski/uredba-o-nacinu-osnivanja-i-utvrdjivanju-visine-naknade-za-rad-radnih-tijela` (4/26, in force 19. 3. 2026; 55 norms)

- **Which fee rule applies** goes by the kind of body: permanent or occasional, of the Government or of a cantonal body (čl. 3, 10). A permanent body of the Government set up under a special regulation is paid per case, without a ceiling (čl. 10 st. 2).
- **It replaces the decision of 2005** (3/05, 12/05), ended by 4/26 item 366; the budget execution law for 2026 čl. 21 st. 10 still names that one.
- **Pay law 12/25 čl. 38** is its basis: see the next section.
- **Norms**: ceilings are `amount_max_km` with `interval_months`; the secretary's half is `percent_of_member_fee`. The second paragraph of čl. 11 st. (2) has no number: its norm is on st. 2.
- **Compared** with the commission for appeals: BIH-2991 to 2993, `documentation/leads/mh-2073-sbk-working-bodies-fees.md`.

## Zakon o platama i naknadama u organima vlasti (MH-2078)

Act: `canton-srednjobosanski/zakon-o-platama-i-naknadama-u-organima-vlasti-srednjobosanskog-kantona` (12/25, in force 4. 12. 2025; 181 norms)

- **Commission fees, čl. 38**: at most 1.5 × the base a month (st. 1); how commissions are set up and the fee is realised goes to a regulation of the Government (the decree 4/26), the exact amount for each commission to an act of the Government or the head (st. 2). St. 2 divides powers; it does not say which text prevails.
- **The base is not in the law** (čl. 5): the budget execution law sets it each year. For 2026: 500 KM from 1 July, 480 KM before.
- **Fees paid by persons** (st. 3) are outside the maximum, except the two groups of st. 4, for which it applies again.
- **Officials' sick pay** (čl. 10) is 70 % after 42 days, to 12 months: BIH-3011, 3012. Civil servants' and employees' rules are elsewhere in the act.
- **It is not bound by the FBiH pay law 45/10** in coefficients, percentages and amounts: `fbih--labour-and-civil-service.md`, "What binds cantons".
- **Norms**: tables of čl. 9, 20 and 21 have one norm for each grade or post. The earlier law (2/12 to 5/24) is not in the corpus.
- **Compared** with the decree, the decision on the commission for appeals and the FBiH laws: `documentation/leads/mh-2078-sbk-pay-law.md`.

## Ustav Srednjobosanskog kantona (MH-2074)

Act: `canton-srednjobosanski/ustav-srednjobosanskog-kantona`

- **Čl. 34 st. 1**: no cantonal regulation is in force before it is published in the canton's gazette. Compare the final article of every bylaw with it. The canton's decisions and rulebooks often say 'danom donošenja' (BIH-2994, BIH-2995). Čl. 78 says the same for municipal regulations.
- **'Propis' is not defined.** Čl. 38 and 39 name 'zakon, drugi propis ili akt' side by side; čl. 56 tač. d) uses 'propisi' for what ministers adopt.
- **Paragraphs are cited by position**; čl. 89a prints its own numbers, which are not the positions.
- **The text is the Assembly's own edition of 2014**, not shown to be an official consolidated text. Before a finding rests on čl. 12, 56 or 69, read the amendments in the same file: the wording there changed without an amendment (`meta.json` notes).
- **Deleted**: čl. 40, 42 to 48 (president of the canton), 55 and 61. Čl. 57, 94 and 95 still name the president.
- **Norms** (MH-2082): 284, every paragraph and item. A provision an amendment wrote names it in its conditions, read from the amendments in the Assembly's file; the transitional provisions (čl. 92 to 95) carry 'transitional'. Čl. 89a: 'st. N' is the printed number; the two unnumbered paragraphs (the city's responsibilities, the 15 to 30 councillors) are cited `čl. 89a`, the place named in `action`.
- **Letters of čl. 19 and 41** moved after deletions in 2003: an act older than 8/03 that cites čl. 41 by letter means the old letters (laws: f, now c; budget: g, now d).
- **Searched whole in MH-2083**: BIH-3019 to BIH-3026; the pairs dropped are in `documentation/leads/mh-2083-sbk-constitution.md`. Before reporting a pair, know that:
  - čl. 38 st. 1 keeps the open clause ('i druga pitanja') that Amendment CXVI (79/22) took out of the federal list of vital interests.
  - čl. 57 bars the prosecution of ministers with no approval that could lift it; čl. 36 (deputies) follows FBiH čl. V.7 st. 8.
  - čl. 51 st. 1 (two thirds to confirm the Government) agrees with FBiH čl. V.8 st. 4 or departs from st. 3 by the last census, whose figures are not in the corpus; čl. 52 st. 6 meets silence in FBiH čl. V.8a.
  - čl. 67 and 88 repeat FBiH čl. V.11 and VI.7: their pairs with the state law are recorded on the federal text (BIH-2364, 2366, 2370).
