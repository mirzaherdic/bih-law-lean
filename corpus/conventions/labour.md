# Norm conventions: labour

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"), moved here unchanged by
MH-638. Read it, after the README, to extract norms from acts of this kind; notes on single acts are in
`corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Labour laws (MH-69): addressees `employer` (poslodavac), `worker` (the act's own term follows: radnik,
  zaposlenik, uposlenik), `job applicant` (kandidat), `trade union` (sindikat), `representative trade union`,
  `works council` (vijeće zaposlenika / savjet radnika), `employers' association`, `labour inspector` (inspektor
  rada), `minister`, `ministry`, `government`, `court`, `head of institution` (rukovodilac institucije, state law);
  a worker group the article singles out follows the word: `worker (under 18)`, `worker (pregnant)`. Value keys
  besides deadlines and fines: `hours_per_week`, `hours_per_week_max`, `hours_per_day`, `hours_per_year_max`,
  `leave_days`, `leave_days_min`, `leave_weeks`, `notice_days`, `notice_days_min`, `notice_days_max`,
  `age_years`, `age_years_min`, `age_years_max`, `percent`, `percent_min`, `percent_max`, `months_min` /
  `months_max` (a period of service or probation), `hours_per_day_max`, `hours_per_week_min`,
  `hours_per_month_min`, `leave_days_max`, `fine_multiplier` (the text doubles the fine), `fine_min_km` /
  `fine_max_km` per addressee (a second norm for the responsible person). FBiH čl. 122–136 and čl. 150–155 are
  extracted from the text that stands, and every norm from them carries a condition that the article ceased to
  apply (Zakon o reprezentativnosti sindikata i udruženja poslodavaca, 103/21, čl. 34, and Zakon o mirnom
  rješavanju radnih sporova, 49/21, čl. 32).

- Labour bylaws (MH-70) use the labour addressees and add `selection committee (komisija)`, `selection committee
  member`, `public employment service`, `competent authority (organ uprave)` for the local self-government body that
  issues work booklets or keeps a register, and `ministry (…)` with the ministry's name. In acts printed in Cyrillic the
  quote stays Cyrillic and the terms in parentheses are transliterated to Latin ("worker (under 18; mlađi radnik)"), so
  they compare with the laws. Passive provisions with no named actor ("радна књижица штампа се …") name the body that
  performs the act under the bylaw. Lists of the content of a form, register sheet or notice are one norm on the
  paragraph, the items summarised in `action`; a list of alternative cases (exceptions, grounds, fines) gets one norm per
  item. Further value keys: `period_months` (a reference period, e.g. the twelve months an allowance is averaged over),
  `retention_years_min`, `applies_from` (an ISO date), `count_max`.

- Representativeness and peaceful settlement of labour disputes (MH-1000, the FBiH laws 103/21 and 49/21) use the labour addressees and
  add `ministry (federal, responsible for labour)`, `ministry (cantonal, responsible for labour)` (`federal or cantonal` for both), `parties
  to an individual or collective labour dispute` (`parties to a collective labour dispute` where the text names only those), `conciliator
  (miritelj)`, `arbitrator (arbitar)`, `conciliation council (mirovno vijeće)` and `arbitration council (arbitražno vijeće)`, with `for the area
  of a canton` or `for the territory of the Federation` where the text separates them, and `canton` for a matter left to a cantonal
  regulation. A condition of representativeness is a `definition`, one norm per list item, the other items as conditions. Value keys:
  `percent_min` (share of employees), `count_min` (activities or cantons), `months_min` (registration before the request), `cantons_min`,
  `deadline_days_max`, `service_years_min`, `ects_min`, `period_years`, `kinship_degree_max`, `affinity_degree_max`. A sentence that excludes
  an appeal and opens an administrative dispute gives a prohibition and a permission.

- Safety and health at work (MH-1078, the FBiH law 79/20) uses the labour addressees and adds `worker for safety at work (radnik za
  zaštitu na radu)`, `workers' safety representative (povjerenik za zaštitu na radu)`, `authorised organisation (ovlaštena organizacija za
  zaštitu na radu)`, `authorised health institution (ovlaštena zdravstvena ustanova)`, `minister (federal, responsible for labour)`,
  `Council for Safety at Work (Vijeće za zaštitu na radu)`, `cantonal administration for inspection affairs` and `Federal Administration
  for Inspection Affairs`; a duty of a special employer follows the word: `employer (using dangerous substances)`. A fined conduct is a
  `prohibition` whose `action` starts with 'not' where the text fines an omission; the fines of the natural person and of the
  responsible person are norms of their own. Points printed '1.' sit on the paragraph (`.2`, `.3`, …). Value keys: `workers_min`,
  `workers_max` (the employer's workers), `times_per_year_min`, `hours_per_week_max`, `period_days_min`, `incapacity_days_min`,
  `validity_years`, `deadline_date`, `span_m_min`.

- Rulebooks on safety at work (MH-1087, the FBiH rulebooks 23/21, 34/21, 83/21 and 42/25 under the law 79/20) use the labour addressees
  and `authorised organisation (ovlaštena organizacija za zaštitu na radu)`, `worker for safety at work (radnik za zaštitu na radu)`,
  `minister (federal, responsible for labour)`, `ministry (federal, responsible for labour)`; they add `employer (with jobs with increased
  risk)`, `applicant for the permit`, `applicant for the inspection and testing (podnosilac zahtjeva)`, `candidate (kandidat)` and
  `examination commission (komisija)`. A passive time limit for inspections ('vrše se najmanje jednom u tri godine') is the employer's
  obligation, a passive rule on how they are done the authorised organisation's. A list of a record's or permit's content, of kinds of
  dangers and of measures is one norm whose `action` names every item. Value keys: `workers_min`, `workers_max`,
  `workers_per_safety_worker_max`, `service_years_min`, `ects_min`, `interval_years_max`, `validity_years`, `experts_min`, `area_m2_min`,
  `rooms_min`, `waiting_months`, `amount_km`, `deadline_date` ('01-15' for 15 January of each year).
  Annexes and examination programmes (MH-1093): a table of types of equipment, or of equipment by risk, and a programme are
  `definition`, one norm for each row or part, whose `action` names every item in it; the risk-assessment form is the `obligation` of the
  employer who fills it in. A list the text closes with 'i dr.' is called not exhaustive in `action`.

- Rulebooks on jobs with increased risk and on injury reports (MH-1092, the FBiH rulebooks 24/21 and 9/23) use the labour addressees and
  `authorised organisation (ovlaštena organizacija)`, `minister (federal, responsible for labour)`, `ministry (federal, responsible for
  labour)`, `applicant for the permit`, `employer (with jobs with increased risk)`, `worker (on jobs with increased risk)`, `authorised health
  institution (ovlaštena zdravstvena ustanova)` and `occupational medicine specialist (specijalista medicine rada, odnosno medicine rada i
  sporta)`. A passive rule that an examination is done ('vrši se', 'obavljaju se u rokovima') is the employer's obligation. The time limits of
  Prilog III are norms on the annex entry, one per risk (two where the limit depends on age, exposure or asbestos), the risk's number in
  `conditions` and in `refs`. Value keys: `interval_months_max`, `interval_years_max`, `validity_years`, `waiting_months`, `break_months_min`,
  `age_years_max` of a finding, `workers_min`, `area_m2_min`, `rooms_min`, `accuracy_mg`, `deadline_date` ('01-15' for 15 January of each year).
- Treaties on maternity protection (MH-1970): the addressee is the one the treaty commands: `contracting state (zemlja potpisnica)`, `member state of the ILO (članica)`, `state party (država članica)`, and
  `employer (poslodavac)` or `woman worker (žena)` where the text speaks of them directly. The appendix of the Charter is cited `Dodatak`, id `#dodatak`. Value key: `leave_weeks`.

- Strike, safety at work and labour disputes in RS and Brčko (MH-2325) use the addressees of MH-69, MH-1000 and MH-1078, in `labour_rs_brcko_norms.py` (`WHO`), and add
  `strike committee (štrajkački odbor)`, `Agency for Peaceful Settlement of Labour Disputes (Agencija)`, `director of the Agency`, `arbitration commission
  (arbitražna komisija)`, `occupational medicine service (služba medicine rada)`, `workers' safety representative (povjerenik, predstavnik radnika)` and `committee for safety at
  work at the employer (Odbor)`. A list of 'prava i dužnosti' is an `obligation` or a `permission` by the nature of each item, and `conditions` says the text calls it both.
  The cases in which an inspector must forbid work and the conditions of a licence are `definition`, one per item. Where an amending law renumbered the articles
  without the references, `quote` keeps the printed number and `refs` gives the number in force. Value keys: `deadline_days_min` (at least so many days before),
  `deadline_hours`, `deadline_hours_min`, `deadline_working_days`, `duration_days_min`, `duration_days_max`, `hours_max`, `workplaces_min`, `waiting_years`, `profession_years_min`,
  `prison_months_max`, `share_max`.

- Employment mediation and unemployment benefits (MH-3055, the FBiH law 41/01): `unemployed person (nezaposlena osoba)`, `employment service (cantonal; služba za zapošljavanje)`, `Federal Employment Institute
  (Federalni zavod za zapošljavanje)` with its organs in brackets (`governing board; Upravni odbor`, `advisory commission; savjetodavna komisija`), `Federal Employment Institute and employment services (…)` where both are
  bound, `private agency (privatna agencija)`, `federal ministry responsible for labour (federalno ministarstvo)`. A row of the table of the benefit's duration is an `obligation` of the service with `period_months` and
  `work_years_min` / `work_years_max` (`work_months_min`, `work_years_over`), a bound printed in two rows named in `conditions`. A ground for removal from the records is an `obligation` of the service, one per item; a ground on which rights
  end a `definition`. Other value keys: `reference_period_months`, `percent_of_average_net_pay`, `percent_of_average_pay_max`, `missing_service_years_max`, `sentence_months_over`, `limitation_months`, `waiting_months`, `interval_months`, `mandate_years`.

- Employment mediation and unemployment benefits in RS (MH-3250, the law 30/10 to 114/25 and the rulebook 6/26) keep the words of MH-3055 (`unemployed person (nezaposleno lice)`, `private agency (Agencija)`) and use `Employment Institute (Zavod za zapošljavanje Republike Srpske)` with its
  organs in brackets (`governing board; Upravni odbor`, `director; direktor`, `its Statute; Statut Zavoda`, `competent bureau; biro`), `Complaints Commission (Komisija za predstavke)`, `minister (ministar rada i boračko-invalidske zaštite)`. A list lettered in Cyrillic or with dashes is one norm per item on the
  paragraph, `action` ending with '(item đ)' or '(indent 2)'. 'Passive: the text names no body' is a condition wherever the Institute is our reading. Value keys: `insurance_months_over`, `insurance_years_min` / `_max` / `_over` (time in unemployment insurance, not the pension service), `insured_years_max`
  (pension insurance paid), `percent_of_own_average_pay` (the person's own pay; never compare it with MH-3055's `percent_of_average_net_pay`, a share of the average of all), `percent_of_lowest_net_pay_min`, `percent_of_average_net_pay_max`, `interval_days_max`, `interval_days_max_beneficiary`, `waiting_months`,
  `ownership_percent_over`, `distance_km_max`, `instalments_max`, `employment_months_min`.

- Cantonal employment mediation law (MH-3302, Kanton 10 1/13) keeps the words and value keys of MH-3055 (`unemployed person (neuposlena osoba)`, `private agency (privatna agencija)`) and uses `Cantonal Employment Institute (Županijski zavod za upošljavanje)` with its organs in brackets
  (`governing board; Upravno vijeće`, `director; ravnatelj`) and `branch offices of the Cantonal Employment Institute (ispostave za upošljavanje)`. Further value keys: `percent_of_average_pay_over`, `consecutive_terms`.

- Brčko employment law (MH-3264, 1/23 to 38/26) keeps the words and value keys of MH-3055 and MH-3250 (`unemployed person (nezaposleno lice)`, `private agency (Agencija za zapošljavanje)`, `percent_of_own_average_pay`) and uses `Employment Institute (Zavod za zapošljavanje Brčko distrikta)` with its organs
  in brackets (`governing board; Upravni odbor`, `member of the governing board; član Upravnog odbora`, `director; direktor`), `Employment Institute and private agency (Zavod i Agencija)` and `competent department for labour (nadležno odjeljenje za rad i radne odnose)`. A ground on which a mandate ends is a
  `definition`, one per item. Service 'od N godina i jedan dan' is `work_years_over` N. Further value keys: `percent_of_average_net_pay_min`, `duration_days_over`, `duration_months_over`, `amount_km_over`, `unpaid_months_over`, `break_days_under`, `waiting_years`, `consecutive_terms`.
