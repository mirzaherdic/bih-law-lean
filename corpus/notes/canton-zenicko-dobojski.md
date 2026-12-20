# Notes on single acts: Zeničko-dobojski kanton

Notes on single acts (or a few acts) of this legal order. The general rules are in `corpus/README.md`; the conventions
for kinds of act in `corpus/conventions/` (the canton's education laws: `corpus/conventions/education.md`, MH-175).
Each section names its acts' directories under `corpus/`.

## Zakon o prostornom uređenju i građenju (MH-181)

Acts: `canton-zenicko-dobojski/zakon-o-prostornom-uredjenju-i-gradjenju`

- The ZDK Zakon o prostornom uređenju i građenju (MH-181; 17/23, Bosnian edition, with the Zakon o dopuni 12/26
  applied: čl. 9 st. (2) tač. h)) numbers paragraphs '(1)' and lists items 'a)' (`tač. a` …; nearly every list) or
  '1)' (čl. 24: `tač. 1` …). Čl. 2 prints its lead-in 'Izrazi upotrijebljeni u ovom zakonu imaju sljedeća značenja:'
  unnumbered and its 67 definitions as paragraphs '(1)' to '(67)': each definition is `čl. 2 st. N` (id `#cl-2-N`), its
  items `čl. 2 st. N tač. a`; the lead-in is cited `čl. 2` (coverage unit `čl. 2 ¶1`). An unnumbered line after a
  numbered paragraph (čl. 2 st. (17), (18), (25), (35); čl. 16 st. (4); čl. 45 st. (4); čl. 47 st. (6), (11); čl. 99
  st. (6); čl. 112 st. (4); čl. 120 st. (6); čl. 124 st. (3); čl. 150 st. (2)) is a line of that paragraph and is
  cited there, as for the TK law (MH-172). A list of what a document contains, a request must enclose or a body
  decides, read whole, may be one norm whose `action` names every item, with a `covered` record in `coverage.jsonl`;
  otherwise one norm per item, the item named in `article` (`čl. 75 st. 1 tač. c`).
- Addressees (the TK words of MH-172 in the Bosnian forms of this law): `Assembly (Skupština Kantona)`, `government
  (Vlada Kantona)`, `Ministry (Ministarstvo)` (the Ministarstvo za prostorno uređenje, promet i komunikacije i zaštitu
  okoline, čl. 20 st. (2)), `Federal Ministry (Federalno ministarstvo)`, `Cantonal Institute for Urbanism and Spatial
  Planning (Kantonalni zavod za urbanizam i prostorno uređenje)`, `Canton (Kanton)`, `city/municipality (grad/općina)`,
  `city/municipal council (gradsko/općinsko vijeće)`, `mayor or municipal head (gradonačelnik/načelnik)`, `competent
  city/municipal service (nadležna gradska/općinska služba)`, `Ministry or competent city/municipal service` where the
  text names both ('Ministarstvo, odnosno nadležna gradska/općinska služba'), `competent authority (nadležni organ)`,
  `holder of preparation (nosilac pripreme)`, `maker of the plan (nosilac izrade)`, `plan council (savjet plana)`,
  `investor (investitor)`, `designer (projektant)`, `auditor of the design (revident)`, `contractor (izvođač)`,
  `supervising engineer (nadzorni inžinjer)`, `supervisor (nadzor)` (the legal person doing supervision),
  `nostrification body (pravno lice za poslove nostrifikacije)`, `technical inspection commission (komisija za
  tehnički pregled)` and its `chair (predsjednik komisije)`, `cantonal urban-planning inspector (kantonalni
  urbanistički inspektor)`, `cantonal building inspector (kantonalni građevinski inspektor)`, `city/municipal
  urban-planning inspector (gradski/općinski urbanistički inspektor)`, `city/municipal building inspector
  (gradski/općinski građevinski inspektor)`, `inspector (inspektor)` where the text names no kind, `Cantonal
  Administration for Inspection Affairs (Kantonalna uprava za inspekcijske poslove)`, `owner of the building (vlasnik
  građevine)`, `user of the building (korisnik građevine)`, `party (stranka u postupku)`, `interested person
  (zainteresovano lice)`, `public enterprises and other competent institutions (javna preduzeća i druge nadležne
  institucije)`, the fined or punished persons of the penal provisions (`official (službeno lice)`, `responsible person
  in the legal person (odgovorno lice u pravnom licu)`, `legal person (pravno lice)`, `investor, legal person`,
  `natural person (fizičko lice)`, `contractor, legal person` …), `any person` for passive duties that name no actor,
  and the document or term itself for what a plan, permit or definition is or contains (`spatial plan of the Canton
  (Prostorni plan Kantona)`, `zoning plan`, `location information (lokacijska informacija)`, `urban planning consent
  (urbanistička saglasnost)`, `building permit (odobrenje za građenje)`, `use permit (odobrenje za upotrebu)`, `main
  design (glavni projekat)`, `conceptual design (idejni projekat)`, …). `addressee`, `action` and `conditions` are in
  English; `quote` is copied verbatim from `articles.jsonl`.
- Penal provisions (čl. 168–186): one `prohibition` norm per conduct (each lettered item `tač. a` …, or the paragraph
  where it lists none), the range of the person the paragraph fines in `fine_min_km` / `fine_max_km`, `refs` the
  article the item cites ("(član 113. stav (1))" → `čl. 113 st. 1`); the further persons fined for the same offences
  ("Za prekršaj iz stava (1) ovog člana kaznit će se i fizičko lice …") are norms on the paragraph that names them.
  Prison terms of čl. 168 st. (1)–(5) (criminal offences, 'krivična djela') are `prison_months_min` /
  `prison_months_max` (`prison_years_*` not used).
- Value keys besides the usual ones (`deadline_days`, `deadline_months`, `deadline_years`, `count_min`, `fine_min_km`,
  `fine_max_km`, …): `area_max_m2`, `area_min_m2`, `height_max_m`, `height_m`, `distance_min_m`, `period_years`,
  `period_years_min` / `_max`, `period_months_min` / `_max`, `period_days_min` / `_max`, `experience_min_years`,
  `ects_min`, `count_per_year`, `count_max`, `percent_min` / `_max`, `deadline_date` (a date in digits,
  "2022-10-15"), `deadline_years_max`, `term_years`, `prison_months_min` / `_max`; `deadline_from` names the event a
  deadline runs from; and, each where one provision needs it, `knee_wall_max_m` (čl. 2 st. (32) tač. e),
  `deadline_annual` (a yearly date in words, čl. 54), `parking_places_per_dwelling_min` (čl. 64 tač. j),
  `ects_min_alt` / `experience_min_years_alt` (the second set of qualifications, čl. 99), `energy_class_min` ("B",
  čl. 90 st. (3), čl. 139), `scale` (a string, čl. 105, 106), `fence_height_min_m` / `fence_height_max_m`,
  `volume_max_m3`, `fireplace_area_max_m2` (čl. 114), `experience_min_years_spatial_planning` (čl. 152).
- Validity: 17/23 was published on 17. 11. 2023 and entered into force on 25. 11. 2023 (čl. 194, the eighth day);
  12/26 was published on 29. 5. 2026 and entered into force on 6. 6. 2026 (its čl. 2). The item 12/26 inserted (čl. 9
  st. (2) tač. h)) carries the condition "as inserted by 12/26 (in force 6. 6. 2026)". Deadlines counted from the law's
  entry into force (čl. 189, 191) carry `deadline_from` "entry into force of the law (25. 11. 2023)".
- Read in MH-181 and kept as printed (cross-references that do not point where the context leads, not corrected):
  čl. 6 prints its paragraphs '(2)' to '(6)', with no '(1)' (cited `čl. 6 st. 2` …); čl. 142 st. (1) cites 'članu 2.
  stav (1) tačka 24)' for the change of use defined in čl. 2 st. (24) (`findings/lint.json`); čl. 134 st. (3)
  'Izuzetno od odredbi stava (1)', the enclosures being in st. (2) (čl. 142 st. (3) cites st. (2)); čl. 157 st. (1)
  tač. g) 'tačaka a) do d) ovog člana' for the items of st. (1); čl. 147 st. (6) tač. a) names the 'investitor' in the
  removal procedure of the owner; the penal provisions čl. 168 st. (4) tač. a), čl. 172 st. (1) tač. d) and čl. 179
  st. (1) tač. i) cite čl. 113 st. (1) (what a building permit is issued for) for building without a permit, whose
  rule is in čl. 113 st. (2) and čl. 144 st. (1); čl. 175 st. (1) fines a legal person 'koje gradi za nepoznatog
  kupca' citing čl. 96 st. (4), which concerns an investor who is also the contractor; čl. 179 st. (1) tač. g) fines
  not notifying the 'nadležni organ' for the duty of čl. 99 st. (6) tač. g) to notify the heritage institution.
  Misprints: čl. 152 st. (2) 'građevinske struke struke' (one printed line); čl. 33 st. (1) tač. a) 'ekploataciju';
  čl. 34 st. (3) 'jedinistven'; čl. 105 st. (3) tač. d) 'tenički'; čl. 107 st. (4) 'Ministarsvo', 'graska'; čl. 115
  st. (2) 'pribavati'; čl. 125 st. (11) tač. d) 'paprinoj'; čl. 149 st. (1) 'izjaviti žalba'; čl. 178 st. (3) 'kaznit
  će odgovorni revident'; čl. 169 tač. e) and čl. 177 st. (1) '))'. Čl. 133, 138 and 140 name the decision on a
  completed building three ways ('rješenje o završetku građevine', 'uvjerenja o završetku građevine', 'rješenje o
  završenoj građevini'); čl. 55 st. (3) says 'tehničkog prijema' where the law otherwise speaks of the 'tehnički pregled'.
