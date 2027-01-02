# Norm conventions: health insurance and health care

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"), moved here unchanged by
MH-638. Read it, after the README, to extract norms from acts of this kind; notes on single acts are in
`corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Health insurance and health care laws (MH-125) use these addressees where they fit: `insured person` (osiguranik /
  osigurano lice, the act's own term follows), `family member of the insured person` (član porodice osiguranika),
  `contribution payer` (obveznik uplate / plaćanja doprinosa; the act's term follows), `employer` (poslodavac),
  `health insurance fund` with its name (Zavod zdravstvenog osiguranja i reosiguranja Federacije BiH, `cantonal health
  insurance institute` (kantonalni zavod zdravstvenog osiguranja), Fond zdravstvenog osiguranja Republike Srpske, Fond
  zdravstvenog osiguranja Brčko distrikta), `health care institution` (zdravstvena ustanova; its kind follows where the
  text names one: dom zdravlja, bolnica, klinički centar, apoteka, zavod za javno zdravstvo), `private practice`
  (privatna praksa), `health care provider` (davalac zdravstvenih usluga / zdravstvena ustanova i privatna praksa,
  where the text names both), `health worker` (zdravstveni radnik; `health worker (doctor)` and the like where the
  text names a profession), `health associate` (zdravstveni saradnik), `chosen doctor` (izabrani doktor / izabrani
  ljekar / porodični doktor), `patient` (pacijent), `head of health care institution` (direktor), `governing board`
  (upravni odbor), `supervisory board` (nadzorni odbor), `expert council` (stručni savjet / stručni kolegij), `ethics
  committee` (etički komitet), `chamber` (komora, with its name), `medical commission` (ljekarska komisija / komisija
  for assessing incapacity), `institute of public health` (Zavod za javno zdravstvo FBiH, Institut za javno zdravstvo
  RS, the cantonal institutes), `accreditation agency` (AKAZ, Agencija za sertifikaciju, akreditaciju i unapređenje
  kvaliteta zdravstvene zaštite RS), `health inspector` (zdravstveni / sanitarni inspektor), `ministry` with its name
  (Federalno ministarstvo zdravstva, `cantonal ministry of health`, Ministarstvo zdravlja i socijalne zaštite RS),
  `Department of Health` (Odjeljenje za zdravstvo i ostale usluge Brčko distrikta), `minister`, `government`
  (Vlada FBiH / RS / Brčko distrikta), `canton`, `Assembly` (Parlament FBiH, Narodna skupština RS, Skupština Brčko
  distrikta), `Mayor` (gradonačelnik), `municipality` / `local self-government unit` (jedinica lokalne samouprave),
  `founder` (osnivač of an institution), `court`, `responsible person`, `any person`; a group the article singles out
  follows the word: `insured person (pensioner)`, `insured person (unemployed)`, `patient (minor)`.
  Value keys besides deadlines and fines: `rate_percent` (a contribution rate), `percent` / `percent_min` /
  `percent_max` (a share of a base, a sick-pay compensation, a co-payment), `copayment_km` / `copayment_km_max`,
  `amount_km` / `amount_km_min` / `amount_km_max`, `age_years` / `age_years_min` / `age_years_max`, `period_days` /
  `period_days_max` (e.g. days of sick leave paid by the employer), `period_months`, `period_years` /
  `period_years_max` (a term of office), `count` / `count_min` / `count_max` (e.g. board members, population per team),
  `work_experience_years_min`, `retention_years_min`, `hours_per_week`, `applies_from` (an ISO date), `deadline_date`.
  A provision an amending act inserted or changed from a later date carries `applies_from`; a provision that applies
  only during a transitional period carries the period as a condition. Penal provisions: one norm per listed conduct
  (modality `prohibition`) with the legal person's range in `fine_min_km` / `fine_max_km`; the responsible person's,
  private practitioner's or natural person's range is a further norm on the paragraph that names it.
  Lists printed with bullets ('•'), dashes or '1.' (no `tač.` form) get one norm per item on the paragraph, the item named in
  `action` ("(item 3) …"); the contents of a statute, plan or study are one norm and a `covered` record. A reference an
  amending act left pointing at a renumbered or missing provision is quoted as printed, cited in `refs` as printed, with a
  condition "reference as printed: … (the provision meant is …)"; "ovog zakona" in an article an amending act inserted is
  read as the amending act where it dates a deadline, and the condition says so. Articles printed "Član 24 brisan Zakonom o
  izmjenama …" (Brčko Zakon o zdravstvenom osiguranju 19/20) are deleted articles like "Član brisan …" (`check_norms.REPEALED`).

- Brčko laws on infectious diseases and on the smoking ban (MH-3386, 41/20 and 53/17) add `Sub-department of Public Health (Pododjeljenje za javno
  zdravstvo)`, `health care institution (JZU Zdravstveni centar Brčko)`, `authorised DDD contractor (…)` (the two together), `person under sanitary
  supervision (…)`, `veterinary organisation (…)` and, for smoking, `owner or user of the premises (…)`. An obligatory vaccination is an `obligation` of
  the person to be vaccinated, its refusal a `prohibition`. Items 'aa)' to 'uu)' are norms on the paragraph ("(item aa) …"). A fine whose bracket cites the wrong
  paragraph has the condition "reference as printed: …". Value keys: `interval_months`, `interval_years`, `interval_days`, `notice_hours_min`,
  `area_m2_max`, `days_after_publication`; `deadline_date` holds a yearly day in words ("31 March of the current year").

- The RS law on infectious diseases (MH-3365, čl. 1 to 38; MH-3369, čl. 39 to 67) follows the Brčko one (MH-3386), so that the two parallel laws compare article by article: same actions and value keys, with `institute of public health (Institut za javno
  zdravstvo RS)`, `health care institution (dom zdravlja)` and `minister (…)` in the places of the Sub-department, JZU and the head of the Department. 'Hemioprofilaksa' is `chemoprophylaxis` (the Brčko norms have 'hemoprophylaxis', as that text prints it).
  A recommended vaccination is a `permission` of the person. A right that is also a duty (čl. 29 st. 1) has one norm of each modality.
  Part 2 adds `mayor or head of municipality (…)`, `communal police (…)`, `health inspectorate`, `food inspectorate` and `veterinary inspectorate`, and `competent inspector (nadležni inspektor)` where the text leaves the inspectorate open.
  A provision whose words are known only from another language edition of the gazette has a condition that says so.

- Health insurance bylaws (MH-126) use the MH-125 addressees and the bylaw conventions of MH-70, MH-76 and MH-113. The
  fund's or ministry's organ follows the word: `health insurance fund (director; direktor Fonda)`, `health insurance fund
  (head of branch office)`, `health insurance fund (Commission …)`, `medical commission (first-instance; …)` / `(second-
  instance; …)`; they add `supplier of medical devices (isporučilac)`, `producer of the medical device`, `controller
  (kontrolor Fonda)` and `Expert Commission (Stručno povjerenstvo)`. A staffing standard (a team's composition) is one
  norm per paragraph or item, each post a value `<profession>_count` (a fraction is the share of one full-time post:
  `nurse_higher_education_count: 0.5`), with the population or caseload it serves in `count` / `count_min` /
  `count_max`, `visits_per_insured_person_per_year`, `visit_duration_minutes`, `cases_per_1000_insured_persons`,
  `per_mille`, `beds_count_min` / `beds_count_max`, `population_min` / `population_max`; a co-payment schedule is one norm
  per rate (`copayment_km`, `percent`). Further keys: `document_age_months_max` (findings no older than),
  `quantity_multiplier`, `weight_kg_min`, `code` (a string: the code of a device in the List), `count_per_year` /
  `count_per_year_min`, `period_hours`, `day_of_month`, `start_date` and `period_from` (a date in words: "1 January of the
  following year"). Points of a decision, order or instruction stored as `čl. N` / `čl. I` (FBiH Odluka o osnovnom paketu,
  Naredba, RS Uputstvo) are cited so. A provision an amending bylaw inserted or changed carries a condition naming it and
  `applies_from` where the date differs from the act's (counted as the act says: 'osmog dana od dana objavljivanja' is the
  eighth day after publication). A provision that only points to an annex not in `corpus/` carries the condition "the
  annex is not ingested"; a passive provision that names no body gets the body that acts under the bylaw with a condition
  saying the text names none. The repealed RS rulebook on medical rehabilitation 49/23 (MH-447; its slug ends in `-49-23`, as
  its successor 69/24 has the same title) is extracted like the others; every norm of its čl. 1–17 carries a condition
  naming its repeal by 69/24 from 14. 8. 2024 and the cases 69/24 čl. 16 and 17 keep under it.
  The List of medical devices (Prilog 1 of the RS Pravilnik o uslovima i postupku za obezbjeđivanje medicinskih sredstava,
  MH-462) is written by `scripts/corpus/rs_medical_devices_norms.py` from `rs_medical_devices_norms.json` (English keyed by
  the cell text as printed): one `competence` norm per device row, the addressee the proposer ('Медицинско средство
  предлаже'); `action` names the device, the prescribing columns, the duration or quantity and the contracted supplier;
  `values` carry `code`, `chosen_doctor`, `doctor_specialist`, `fund_decision`, `return_required`,
  `functionality_assessment`, `repair_possible` ("yes" / "no" for 'ДА' / 'НЕ' or an empty cell; `chosen_doctor` "yes
  (doctor of dentistry)" as row 5.1.1 prints it) and the numbers of the duration or quantity (`duration_months`,
  `duration_months_age_under_18`, `duration_months_age_18_to_65`, `duration_months_age_over_65`, `duration_months_age_over_18`,
  `duration_months_age_from_18` and other age bands named so, `duration_years`, `count_per_day` / `_month` / `_year`,
  `count_per_year_group_N` for the numbered patient groups of the diabetes rows, `order_period_months` /
  `order_period_months_max` (the period one order covers), `prescription_period_days_max`); `conditions` are the medical
  indications, one per bullet; `refs` the articles of the column 'Члан из Правилника'; the quote is the whole row. The
  column 'Израда – стандард материјала' (make and material standard) is in the quote only. The notes' norms are written by
  hand in the data file; a passive note that names no body gets the Fund with a condition saying so.

- Cantonal decrees on medical devices (MH-3391, Kanton Sarajevo 22/20) use the MH-125 and MH-126 addressees and name the institute's organ after the
  word: `cantonal health insurance institute (Zavod …; director, direktor)`, `(…; governing board, Upravni odbor)`, `(…; Commission,
  Komisija)`; they add `council of specialist doctors (konzilij / konzilijum; its members)` and `Heart Team (multidisciplinarni Heart Team)`. A right
  'odobrava se' / 'obezbjeđuje se' is a `permission` of the insured person; 'može se odobriti' a `permission` of the institute. A list of the contents of a
  contract, record or proposal is one norm naming every item, with a `covered` record. A norm that leaves something to the List has a
  condition that names its entries (`Lista A` to `Lista F`). Value keys: `age_years_above` / `age_months_above` ('stariji od', 'iznad', 'preko': the age itself is outside),
  `hearing_loss_db` / `hearing_loss_db_above`, `frequencies_count_min`, `doses_per_day` / `doses_per_day_above`, `count_per_day`,
  `count_per_month_max`, `supply_months`, `insurance_months_min_continuous` / `insurance_months_min_interrupted` with `reference_period_years`,
  `wait_months_min` / `wait_months_max`, `percent_above`, `extension_percent`, `remaining_use_percent_min`, `window_days_before` / `window_days_after`.

- Treaties on medicines and tobacco (MH-3316, the MEDICRIME Convention and the WHO Framework Convention on Tobacco Control). 'Ugovorna strana', 'članica' and 'potpisnica' are `state party (država članica)`; a duty to make an act criminal or to ban it is an
  `obligation` of the state, never a prohibition for the offender or the trader. The strength of the duty stays visible: 'nastoji' and 'radi na' are 'endeavours to' in `action`, 'bi trebala' (should), 'po potrebi' and 'u skladu s nacionalnim pravom' conditions; a measure
  the list only offers as an example ('mogu uključivati') is a `permission`. Where the print departs from the English text, the norm follows the print and `action` or a condition names the difference. A time limit that runs from the entry into force
  for the party has `deadline_years`, `deadline_from` and, reckoned for BiH, `deadline_date`. Inner points '(i)', 'i' are further norms on the outer point, the label at the end of `action`. More keys: `percent_recommended_min`. Other addressee: `Conference of the Parties (Konferencija potpisnica)`.
- Protocols on illicit tobacco trade and on water and health (MH-3318, written in `scripts/corpus/tobacco_trade_water_norms.txt`) follow the treaties of MH-3316. A treaty that starts to bind BiH only later has `applies_from` (an ISO date) on every
  norm besides its `validity`. 'Podstiču se' (are encouraged) is a `permission` with that said in the conditions; 'treba' inside a principle stays an `obligation` to respect it, with a condition that quotes 'treba'. A duty to make conduct unlawful is an `obligation` of the state.
  A ground on which a treaty asks for no disclosure is a `definition` ('is not obliged by the protocol'), not a permission to withhold. Keys: `offence_prison_max_years_min` (the maximum penalty is at least this), `offence_prison_max_years_below` (less than this),
  `deadline_date`. Addressees: `requested state party (Strana kojoj je zahtjev podnesen)`, `requesting state party (Strana koja je podnijela zahtjev)`, `central authority (centralno tijelo)`, `Meeting of the Parties (Sastanak strana)`, `public authority (organ vlasti)`.

- State rulebooks on the authorisation and classification of medicines (MH-3321, 75/11 and 50/25) use the addressees of the medicines law 58/08: `Agency (…)`, `applicant for a marketing authorisation (predlagač)` ('podnositelj zahtjeva'), `marketing authorisation holder
  (nosilac dozvole …)` (also as applicant for a variation, renewal or withdrawal), `Commission for Medicinal Products (…)`, `director of the Agency`; they add `applicant for the transfer of a marketing authorisation (…)` and `applicant for the categorisation of a product (…)`. Definitions have `any person`.
  A list of contents of a document is one norm with a `covered` record; requirements with an age, time limit or condition of their own, kinds of variation and criteria for dispensing have one norm per item. The criteria for dispensing without prescription are duties on the product (`any person`). 'The Agency may ask' is a `permission`;
  a time limit that stops or a silence that counts as approval is a `definition`. Value keys: `document_age_days_max`, `document_age_months_max`, `document_age_years_max`, `use_years_min`, `market_years_min`, `interval_years_max`, `days_after_publication`.

- The cantonal health care law of Kanton 10 / Hercegbosanska županija (MH-231; `canton-10/zakon-o-zdravstvenoj-zastiti`,
  Narodne novine HBŽ 11/05 with 10/22 applied; Croatian text, 'članak', 'stavak', 'točka'; paragraphs not numbered and
  cited by position, `paragraphs_by_position`) uses the MH-125 addressees and names the canton's bodies with the Croatian
  in parentheses: `canton (Županija; Hercegbosanska županija)`, `cantonal ministry of health (ministarstvo zdravstva /
  županijsko ministarstvo zdravstva)`, `cantonal minister of health (ministar zdravstva / županijski ministar)`,
  `government (Vlada Županije)`, `municipality (općina)`, `municipal council (općinsko vijeće)`, `governing board
  (Upravno vijeće / upravno vijeće)`, `head of health care institution (ravnatelj)`, `acting head of health care
  institution (vršitelj dužnosti ravnatelja)`, `health worker (zdravstveni djelatnik)`, `health associate (zdravstveni
  suradnik)`, `private health worker (privatni zdravstveni djelatnik)`, `citizen (građanin)`, `cantonal health
  insurance institute (županijski Zavod zdravstvenog osiguranja)`, `cantonal institute of public health (županijski
  Zavod za javno zdravstvo)`, `chamber (komora; …)`; 'federalni Zakon' is cited as "Zakon o zdravstvenoj zaštiti
  (Službene novine FBiH)". Its dash lists, including a statute's contents (čl. 50, 126 st. 2), have one norm per item
  ("(item k) …", counted within the paragraph). The provisions 10/22 wrote (čl. 43, 43a, 45, 46) carry "as replaced by
  10/22 (in force 21. 9. 2022)" (čl. 43a "as inserted …") and `applies_from` "2022-09-21". The references that do not
  resolve as printed (meta.json notes; points cited by number in dash lists, wrong article or paragraph numbers) are
  quoted and cited as printed with a condition "reference as printed: … (… presumably meant …)". Value keys besides
  those above: `hours`, `hours_per_day`, `period_working_days`, `period_months_max`, `private_practice_years_min`,
  `age_years_min` / `age_years_max`, `count_max` (a further term of office).

- The FBiH rulebook on leasing the capacities of health care institutions (MH-1508, 28/12) adds `lessee (zakupac)`, `health care institution
  (lessor; zakupodavac)` and `Commission for selecting the most favourable bidder (Komisija)`; a contract both sides must conclude has both as
  addressee. Dash items are norms on their paragraph ("(item k) …"). An amount printed 'do najmanje 50.000 KM' is `amount_km_max` with a condition quoting it.

- The cantonal health insurance law of Kanton 10 and its pharmacy rulebooks (MH-3388, 12/05, 11/17, 8/17, 6/14) and the HNK rulebook on the free choice of
  doctor (10/18) use the MH-125 addressees with the Croatian term in parentheses. 'Pravna odnosno fizička osoba' is `employer` where it pays compensation for
  its own employee and `legal or natural person` elsewhere. They add `voluntary health insurance institute`, `insurance company`, `health care institution
  (pharmacy; …)`, `expert commission` and, in the HNK, `cantonal health insurance institute (Commission appointed by the director; Povjerenstvo)`. Insured groups and the forms of care
  have one norm per item. Further keys: `age_years_min_woman` / `_man` (and `_max_`), `age_years_max_in_education`, `period_days_disabled_worker`, `period_months_interrupted`,
  `population`, `population_per_further_pharmacy`, `distance_m_min`, `opening_hour` / `closing_hour`, `days_per_week`. Words the HNK scan cuts off are
  named in a condition and never guessed.

- The RS laws on pharmacy and on health chambers (MH-3362) add `health worker (pharmacist; magistar farmacije)`, `health worker (pharmacy technician; farmaceutski tehničar)`, `health worker (pharmacy
  worker; apotekarski radnik)` where both are meant, `pharmaceutical inspector (farmaceutski inspektor)`, `specialised shop`, `galenic laboratory`, and for the Chambers' bodies `chamber (assembly; …)`, `chamber
  (executive board; …)`, `chamber (court of honour; …)`, `chamber member (član Komore)`. Items in Cyrillic letters and dash items are norms on their paragraph ("(item а) …", "(item 3) …"). Further keys: `hours_per_day_min`,
  `hours_per_week_max`, `period_months_min`. Inspectors' measures 'ovlašćen je i dužan' are obligations.

- The RS laws on transplantation (MH-3367) add `donor (davalac)`, `donor (living; živi davalac)`, `recipient (primalac)`, `Coordination Centre for Transplantation (Koordinacioni centar …)`,
  `bank of biological material or stem cells (Banka)`, `responsible person of the bank (…)`, `employee of the bank (…)`, `medical commission (Komisija for establishing brain death)` and `health care institution
  (that transplants or takes organs, tissues or cells)`. 'Može se izvršiti samo uz …' (only with a consent or permission) is a `prohibition` of doing it without; 'može se vršiti u ustanovi koja ispunjava uslove' a `permission`
  with the conditions. An inspector's measure that is only 'ovlašćen' is a `competence`. Passive provisions get the body that acts, with the condition "the text names no body". Further keys: `collateral_degree_max`, `retention_years`, `hours_per_day`.

- Cantonal rulebooks on sick pay, rehabilitation, waiting lists and control of devices (MH-3392, Kanton Sarajevo; `scripts/corpus/ks_health_rulebooks_norms.txt`) use the MH-3391 addressees. The refund of sick pay goes to the `employer (poslodavac /
  obveznik uplate doprinosa)`; the ministry's control body is `cantonal ministry of health (Commission for control; Komisija)`, a contracted shop `supplier of medical devices (ugovorni isporučilac)`, a veteran with device rights `disabled war veteran (RVI /
  RVI paraplegičar)`. An annex of clinical criteria has one `obligation` of the health care institution per examination and time limit; its conditions are the indications, alternatives that end in ", or". 'Odmah' is `deadline_from`
  "immediately (odmah)", with no number; 'do 30 dana, a najduže do 45 dana' is `deadline_days` with `deadline_days_max`. Further keys: `percent_above`, `period_months_above`, `period_days_above`, `reference_period_months`, `notice_days`,
  `document_age_days_max`, `delivery_days_max`, `repair_days_max`, `days_after_adoption`, `days_after_publication`.

- The RS law on infertility treatment (MH-3366, 68/20; written by `scripts/corpus/rs_infertility_norms.py`) adds `health care institution (Centre for assisted reproduction; Centar za BMPO)`, `health care institution (Bank of reproductive tissues and/or
  cells and embryos; Banka)`, `person with special powers and responsibilities (…)`, `Expert Advisory Commission for assisted reproduction (…)`, `spouses or extramarital partners (…)`, `donor of reproductive tissues and/or cells (davalac)`, `donor of embryos (…)` and the two
  `recipient of …`. A principle ('начело … остварује се') is an `obligation` of the `authority` with a condition that the text names no body; a ban on donors or doctors ('забрањено је') binds `any person`. Keys: `deadline_days_before`, `period_weeks_max`,
  `degree_of_kinship_max`, `deadline_days_min` with `deadline_months_max`.
