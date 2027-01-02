# Norm conventions: social protection

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Social protection laws (MH-1545, the FBiH law on the basics of social protection 36/99) use these addressees: `centre for social work (centar za
  socijalni rad)`, `social protection institution (ustanova socijalne zaštite)`, `founder of the institution (osnivač ustanove)`, `beneficiary
  (korisnik prava)`, `competent body of the municipality (nadležni organ općine)`, `canton (cantonal regulation; propis kantona)` for what the federal
  law leaves to a cantonal regulation, `competent cantonal bodies (nadležni organi kantona)`, `medical commissions (ljekarske komisije)`, and
  `this Law` for definitions, groups of beneficiaries and kinds of rights.
- What a canton may or must regulate is a `competence` of `canton (cantonal regulation; …)`, with the limit the federal law sets ('ukoliko to nije uređeno
  ovim zakonom') as a condition; a binding content ('utvrđuju se povoljniji uvjeti') is an `obligation`. A right is a `permission` of the person who has it,
  each cumulative ground a condition, numbered as in the act.
- The groups of beneficiaries, kinds of rights and grounds of unfitness for work are one `definition` per list item.
- A norm resting on an article that ended says so in `conditions` with the ending provision ("čl. 58 no longer applies (60/23 čl. 57) …"): a candidate search
  must not read it as current law without checking that.
- Other value keys: `age_max` ('do 18 godina'), `age_over` ('starije od', 'iznad'), `age_under` ('manje od'), `child_age_max`, `period_years_min`,
  `notice_months_max`, `days_after_publication`, `fine_min_km`, `fine_max_km`.
- Cantonal social protection laws (MH-1535, the Kanton Sarajevo law) use the words above for the centre, institutions and beneficiaries, and further `social protection
  service (Služba)`, `Ministry (Kantonalno ministarstvo)`, `Minister (ministar)`, `Government of the Canton (Vlada Kantona)`, `municipal mayor (općinski načelnik)`,
  `employed mother (žena-majka u radnom odnosu)`, `unemployed mother after childbirth (nezaposlena porodilja)`, `civilian victim of war (civilna žrtva rata)`.
  The amount, start or end of a benefit is a `definition` with the benefit as addressee; who cannot have a right ('ne može ostvariti') is a `prohibition`,
  and so is a floor that binds the body setting an amount.
- **Two child benefits, two names** (MH-1535): `child allowance (dodatak na djecu)` is the canton's, `child benefit (dječiji dodatak)` the federal one, `child benefit
  during regular studies` the canton's again. Keep the word the provision prints.
- An amount is a share of a named base, and the key says which (MH-1535): `percent_of_average_pay` (`_min`, `_max`, `_over`) for the canton's 'prosječna plaća',
  `percent_of_lowest_federal_pay` for the 'najniža federalna plaća'. Never compare them as if the base were one.
- Value keys of the cantonal laws besides those above (MH-1535): `increase_percent`, `percent_of_capacity_max`, `residence_years_min`, `stay_years_min`, `disability_percent_min`,
  `disability_percent_over`, `count_max_per_year`, `count_children_min`, `child_age_months_max`, `interval_months`, `period_days`, `period_months`, `period_years`, `mandate_years`.
- A dashed list of benefits, tasks, sources or grounds in these laws is one norm whose `action` or `conditions` hold every item, with a `covered` record (MH-1535).
- Disability support laws (MH-1558, FBiH 13/25) add the addressees `person with disability (lice sa invaliditetom)`, `Institute for medical assessment of health (Institut za medicinsko vještačenje zdravstvenog stanja)` and `Federal Ministry of Labour and Social
  Policy (Federalno ministarstvo rada i socijalne politike)`. Value keys: `organism_damage_percent` (a group), `organism_damage_percent_min` / `_max`, `benefit_percent_of_base` (the amount of a benefit as a share of the law's base), `base_percent_of_veterans_base`,
  `placement_cost_share_percent_min`, `share_of_benefit_percent`, `residence_months_min`, `absence_months_over`, `prison_sentence_months_min`. A person excluded from a benefit has a `prohibition`; each act a misdemeanour provision fines is one with the fine in `values`.
- Law on one legal order's own institutions (MH-1564, the FBiH law on federal institutions of social protection 64/22): the institution is `federal social protection institution (federalna
  ustanova socijalne zaštite)`, with its employees (`… and its employees`) where the duty binds both; its organs take the decree's names (`corpus/notes/fbih.md`, MH-1185: `institution (governing
  board; upravni odbor)`, `(supervisory board; nadzorni odbor)`, `(director)`), and further `(responsible person; odgovorno lice)`, `(employees; zaposlenici)`, `(professional employees; stručni
  radnici)`. One institution by name: `federal institution Pazarić`. Also `guardianship authority (organ starateljstva)`, `professional supervision commission (komisija za stručni nadzor)`,
  `inspector (competent federal and cantonal inspectors)`; the founder is `founder`.
- 'Će propisati' is a `competence` of the minister; the final provision that sets the time for the same regulation is an `obligation` with `deadline_months` or `deadline_years`, `refs` naming the
  article that gives the power. A list of bars to an appointment is one `prohibition` per item, on the body that appoints; the grounds of a mandatory dismissal one `obligation` per item, with the
  ground as condition; an optional dismissal a `permission`.
- A reference wrong as printed stays in `refs` as printed, with the article meant beside it, and a condition says so ("the text cites čl. 26 …; … are in čl. 27").
- Value keys: `consecutive_terms_max`, `period_years_max`, `arrears_months_over`, `absence_months_over`, `experience_years_min`, `experience_managing_years_min`, `ects_points`,
  `average_net_salaries_max`, `excess_percent_max`, `count_per_year`.
- Bylaws of these institutions (MH-1578: decrees 95/22 and 50/24, rulebook 96/23) keep the MH-1564 addressees and add `candidate (kandidat …)`, `competition commission (komisija za provođenje konkursne procedure)`, `presidents and members of the
  supervisory and governing boards`, `institution (professional team; stručni tim)`, and a post by its name (`social worker`, `head of the service for …`) where the act sets its qualification. A requirement on a building, room or lift is an
  `obligation` of the institution. 'U pravilu' is a condition, `as a rule (u pravilu)`, and the paragraph with the exception is named.
- **Staffing tables** (MH-1578, 96/23 čl. 78-97): one `obligation` per row, on the paragraph the table belongs to, its `quote` the whole row, the row's mark ('V.1.1.10') in `action`, the users and the form of care in `conditions`. Values:
  `users_per_worker_max` ('1 na grupu do N'; `_half_day`, `_full_day`), `users_per_worker_degree_1` / `_degree_2` (general care by degree of support), `workers_per_unit` and `units_per_worker` (housing units), `workers_per_institution` (0.5 for '½'),
  `workers` with `per_users` ('3 na 100'). A row that refers to the standards of other ministers has no value and `refs` čl. 4 tač. a or c.
- Other value keys of MH-1578: `percent_of_base`, `increase_percent_of_base`, `area_m2_per_user_min`, `share_of_capacity_percent_min`, `share_of_users_percent_min`, `share_of_beds_percent_min`, `share_of_workers_percent_max`, `capacity_max`,
  `hours_per_day` (`_min`, `_max`), `beds_count_max`, `users_per_bath`, `users_per_tea_kitchen`.
- Medical assessment (MH-1571, 63/21 and 41/04): addressees `Institute for Medical Assessment of Health (Institut za medicinsko vještačenje zdravstvenog stanja)`, `assessing physician (ljekar vještak)`, `second-instance panel (vijeće u
  drugostepenom postupku)`, `internal medical controller (interni medicinski kontrolor)`, `internal review commission (Komisija za internu reviziju)`, `person assessed (lice čije se medicinsko vještačenje vrši)`; a rule with no named body
  ('utvrđuje se', 'cijeni se') binds the Institute. A percentage of a list is a `definition` with the addressee `percentage of disability (procenat invaliditeta)` and `damage_percent` or `damage_percent_min` and `damage_percent_max`
  (`damage_percent_one_eye`, `_both_eyes`; `damage_percent_worse_eye_0_05` for a cell of the acuity table). A degree of an allowance is `degree`, its military disability `disability_percent` (`_min`, `_max`, `_under`).
- Military disability (MH-1586, 41/04): a percentage of the List is a `definition` with the addressee `percentage of military disability (procenat vojnog invaliditeta)`, `disability_percent` (`_min`, `_max`, `_under`) and `group` (1 or 2, where printed). A rule that raises it has `increase_percent` (`_min`, `_max`);
  a temporary percentage `temporary_years` (`_max`).
- Rights of veterans (MH-1589, 33/04): a right of a person is a `permission` of that person, with `benefit_percent_of_base`, `increase_percent_of_base` or `benefit_percent_of_invalids_benefit`; the base itself is a `definition` with `amount_km`. Items printed "1." have no `tač.` form: one norm per item on the
  paragraph and a `covered` record. Groups of disability are `group` in Roman numerals as printed (`"IV"`), `group_max` for "I do IV". Other keys: `degree`, `household_years_min`, `age_max_schooling`, `incapacity_before_age`, `limitation_years`, `waiting_years_wound`, `waiting_years_illness`.
- Demobilised veterans and the control of legality (MH-1609, 54/19 and 82/09): service in the armed forces is `service_months_min`, `_max`, `_over`; an income limit `income_percent_of_minimum_pension`; the borački dodatak `amount_km_per_month_of_service`. Other keys: `unemployed_years_min`, `extra_leave_days`, `subsidy_percent_max`, `cable_m_max`, `area_m2_max`,
  `average_net_salaries`, `fine_responsible_person_km`, `fine_institution_km`. Addressees of 82/09: `revision team for control`, `Revision team for coordination`, `groups and independent officers for records of military duty`. A norm that applies from a later date has the date as a condition.
- The RS law on social protection (MH-3056, 37/12) uses `centre for social work (centar za socijalni rad)`, `Ministry (Ministarstvo zdravlja i socijalne zaštite)`, `Minister (ministar)`, `Government (Vlada Republike Srpske)`, `local self-government unit (jedinica lokalne samouprave)`, `expert workers (stručni radnici)`,
  `placement institution (ustanova socijalne zaštite za smještaj)`, `person independently performing social protection work`, `expert supervision commission`, `inspector (inspektor za socijalnu zaštitu)`, and each kind of institution by its name. The amount of a benefit is a `definition` with
  `percent_of_average_pay` (the average net pay in the Republic of the previous year) and `organism_damage_percent` or `family_members`. 'Pravilnikom … propisuju se' is an `obligation` of the minister, beside the `competence` to issue the rulebook. Other keys: `income_percent_of_average_pay_max`,
  `income_period_months`, `rooms_per_member`, `months_of_financial_assistance_max`, `multiple_of_limit_max`, `percent_of_placement_price`, `count_children_with_disability_max`, `count_adults_max`, `prison_sentence_days_over`, `deadline_month`, `education_years_min`, `ects_points_min`.
- Child protection laws (MH-3252, the RS law 114/17) use the words of MH-3056 and `Fund (Public Child Protection Fund; Javni fond za dječju zaštitu)`, its `Fund (organisational unit; …)`, `(director; …)` and `(management board; Upravni odbor)`; `beneficiary of the refund (korisnik prava na refundaciju)`, `(self-employed person; …)`
  and `employer (poslodavac)` kept apart as the text does; `mother (majka)`, `mother who is a foreign national (…)`. The amount, form or first day of a benefit is a `definition` with the benefit as addressee. `benefit_percent_of_base` is here a share of the base the Government sets by decision (a percentage of the lowest pay), not of average pay.
  Residence is `residence_years_min` (prebivalište), `stay_years_min` (a foreigner's boravak) and `father_residence_years_min`. Loss of a right ('gubi pravo') is a `definition`; a refund the Fund pays is an `obligation` of the Fund. Other keys: `income_percent_of_base_max`, `income_period_months`, `movable_property_bases_max`, `reference_period_months`,
  `refund_percent`, `contribution_years_min`, `finding_age_months_max`, `period_days_min`, `period_months_max`, `percent_of_placement_price_over`, `benefits_count`, `period_year`.
- Early retirement of veterans and holders of war honours (MH-1655, 41/13 and 70/05): one `definition` per row of a table of coefficients, `coefficient`, the quote being the row; the payment coefficient is `payment_coefficient`. Other keys: `reduction_percent_per_year`, `reduction_percent_max`, `full_service_years`, `defence_years_min`,
  `defence_time_factor`, `service_years_min_at_age`, `share_percent_pension_fund`, `share_percent_budget`, `fine_responsible_person_min_km`, `_max_km`. The supplement for an honour is `benefit_percent_of_base`.
- Law on one institution (MH-1954, the FBiH law on the Institute for medical assessment 70/07): the Institute has the name of MH-1571's `Institute for Medical Assessment of Health (…)`, its organs `Institute (governing board; upravni odbor)`, `Institute (supervisory board; nadzorni odbor)` and
  `Institute (director)`. A dashed list of an organ's tasks is one `competence` per indent, the quote being the indent. A passive duty with no named body has the body the context gives, and a condition says that the text names none.
- Brčko laws on civilian war victims and veterans (MH-3261, 24/22, 13/26 and 26/04): addressees `civilian victim of war (civilna žrtva rata)`, `beneficiary (korisnik prava)`, `demobilised soldier (demobilisani borac)` (the text's word, not the FBiH 'veteran'), `war military invalid (ratni vojni invalid)`, `person of čl. 2 (…)` in 26/04,
  `mayor (gradonačelnik)`, `Government of the District (Vlada Brčko distrikta BiH)`, `Appellate Commission (Apelaciona komisija)`. The amount of an allowance is a `definition` with the allowance as addressee: `percent_of_average_pay` and `increase_percent_of_average_pay` are shares of the average net pay **in the District**, with `group`,
  `organism_damage_percent` or `family_members` (`_min`). Other keys: `percent_of_civil_disability_allowance_group_1`, `percent_of_orthopaedic_allowance_of_war_invalids`, `days_per_year_max`, `count_per_year_min`. A general condition of another article (13/26 čl. 4) is repeated in the `conditions` of each right, with its article.
- Parent carers (MH-3243, FBiH 75/21): `parent carer (roditelj njegovatelj)` once the status exists, `parent of a person with disability (roditelj lica s invaliditetom)` for who seeks it, `status of parent carer (status roditelja njegovatelja)` for its end (one `definition` per ground),
  `first-instance authority (centre for social work or municipal social protection service; …)`, `second-instance authority (Federal Ministry of Labour and Social Policy)`. The exclusions from the status are prohibitions of the first-instance authority. Value keys: `hours_per_day_under`, `hours_per_day_min` (daily stay elsewhere),
  `period_months_over`, `applies_after_months`, `remaining_sight_below`; the allowance is `percent_of_lowest_federal_pay` 100, the net lowest pay.
- The Goražde law (MH-3286, BPK 8/22) uses the words of MH-1535, and `cantonal centre for social work (Kantonalni centar za socijalni rad)` for the centre as an institution (čl. 69-72), `expert institution or expert commission (stručna institucija ili stručna komisija)`,
  `pay compensation of an employed mother (naknada plate porodilji u radnom odnosu)`, `exceptional material aid for children (izuzetna materijalna pomoć za djecu)` (the canton's, for a child without the federal `child benefit`). Value keys: `percent_of_own_pay` (the mother's or parent's own pay),
  `percent_of_federation_average_pay`, `percent_of_costs` (`_max`), `household_members` (`_min`), `period_from` and `period_to` (month-day, a yearly window for proofs), `ends_on`, `ends_with_month`, `employment_months_under`, `car_age_years_max`.
