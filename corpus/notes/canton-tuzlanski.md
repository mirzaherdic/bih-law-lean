# Notes on single acts: Tuzlanski kanton

Notes on single acts (or a few acts) of this legal order. The general rules are in `corpus/README.md`; the conventions
for kinds of act in `corpus/conventions/` (the canton's education laws: `corpus/conventions/education.md`, MH-166).
Each section names its acts' directories under `corpus/`.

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
