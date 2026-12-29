# Norm conventions: internal affairs and appointments

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"), moved here unchanged by
MH-638. Read it, after the README, to extract norms from acts of this kind; notes on single acts are in
`corpus/notes/` (index: `corpus/conventions-and-notes.md`).

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/conventions/internal-affairs--civil-service.md`: civil service, administration, elected officials and pay outside the police.
`corpus/conventions/internal-affairs--cantons-hnk-zzh-sbk-k10.md`: internal affairs and police laws of Hercegovačko-neretvanski, Zapadnohercegovački and Srednjobosanski kanton and Kanton 10.

- Cantonal internal affairs laws (MH-152, the USK Zakon o unutrašnjim poslovima and Zakon o policijskim službenicima) use these addressees where they fit: `ministry (Ministarstvo unutrašnjih poslova USK)`, `minister`, `Police Administration (Uprava policije)` (in the Zakon o unutrašnjim poslovima) and `police body (policijski organ: Uprava policije)` (in the police officials law, which defines that term), `director of the Police Administration (direktor Uprave policije)`, `police officer (policijski službenik)` with a group the article singles out (`police officer (suspended)`, `(on probation)`, `(declared surplus)`), `cadet (kadet)`, `candidate`, `candidate for director of the Police Administration`, `civil servant (državni službenik)`, `employee (namještenik)`, `Independent Board (Nezavisni odbor)`, `Public Complaints Board (Odbor za žalbe javnosti)`, `government (Vlada USK)`, `Assembly (Skupština USK)`, `Assembly working body for security (radno tijelo Skupštine nadležno za sigurnost)`, `disciplinary commission`, `second-instance disciplinary commission`, `selection commission (Komisija za izbor)`, `promotion commission (Komisija za unapređenje)`, `Police Board (Policijski odbor)`, `Professional Standards Unit (Jedinica za profesionalne standarde)`, `immediate superior`. Where the Zakon o unutrašnjim poslovima still says 'policijski komesar' because 8/24 čl. 17 did not list the provision, the addressee is `director of the Police Administration (the provision still says policijski komesar; not renamed by 8/24 čl. 17)`. Lists with two-letter, digraph or diacritic labels ('aa)', 'lj)', 'š)') have no `tač.` form: one norm per item on the paragraph, the item named in `action` ('(tač. lj) …'). The table of fines (čl. 112 st. (3) of the police officials law) is one norm per row with `points_min` / `points_max`, `fine_min_percent` / `fine_min_months`, `fine_max_percent` / `fine_max_months`. Further value keys: `term_years`, `ects_credits_min`, `education_level_min`, `members_total`, `period_days_min` / `_max`, `period_years`, `start_hour` / `end_hour`, `duration_hours_max`, `salary_multiplier`, `width_mm` / `length_mm` / `spacing_mm` / `distance_mm` / `angle_degrees` (rank insignia). Provisions an amending law changed carry 'as amended by' / 'inserted by' with its gazette number and day of entry into force (16/17: 7. 10. 2017; 8/24: 16. 3. 2024); the police officials law is an official consolidated text (27/24) and carries none.

- State police officers' law (MH-1906, 27/04 to 7/12; Bosnian) uses the MH-152 addressees with the act's terms: `head of the police body (rukovodilac policijskog
  organa)`, `minister (ministar sigurnosti BiH)`, `Council of Ministers (Vijeće ministara BiH)`, `internal control department (odjel za unutrašnju kontrolu)`, `Police Officers' Appeals
  Board (Odbor za žalbe policijskih službenika)`. A list printed '1.' is one norm whose `action` names every item, with a `covered` record; the tables of čl. 99 and čl. 110 and the points of čl. 105
  are one norm per row (`service_years_min` / `_max`, `leave_days`; `points_min` / `_max`, `fine_percent_min` / `_max`, `fine_months_min` / `_max`; `points`). Further value keys: `salaries`, `salaries_min`,
  `overtime_hours_per_day_max`, `overtime_hours_per_week_max`, `distance_km_min`, `months_served`, `months_counted`, `deadline_suspension_days`. The strike law of the institutions (41/16) has
  `employee (zaposleni)`, `employer (poslodavac: …)`, `organiser of the strike (organizator štrajka: sindikat)`, `strike committee`, `council for peaceful settlement of the dispute (…)`; value key `waiting_days`.

- Županija Posavska internal affairs laws (MH-161, the Zakon o unutarnjim poslovima 14/21 and the Zakon o policijskim službenicima
  17/25, in Croatian) use the MH-152 addressees with the acts' terms: `ministry (Ministarstvo unutarnjih poslova Županije Posavske)`,
  `police director (ravnatelj policije)`, `Public Complaints Office (Ured za pritužbe javnosti)`, `Independent Board (Neovisni
  odbor)`, `disciplinary commission (Stegovno povjerenstvo)`, `selection commission (Povjerenstvo za upošljavanje policijskih
  službenika)`, `Professional Standards Unit (Jedinica za profesionalne standarde, JPS)`, `Assembly Commission for Election and
  Appointments (Komisija za izbor i imenovanja Skupštine Županije …)`. Items labelled after 'z)' as 'a1)', 'b1)', … (14/21 čl. 10,
  17/25 čl. 41 st. 1 and čl. 114 st. 1) have no `tač.` form: one norm per item on the paragraph, the item named in `action`
  ('(tač. a1) …'). The table of fines (17/25 čl. 119 st. 3) is one norm per row with the MH-152 value keys. Passive provisions name
  the body that acts with the condition "the text names no actor". Further value keys: `points`, `points_multiplier`,
  `deadline_month` (a calendar month as a deadline: 'do kraja veljače' is 2), `trim_width_mm`, `fraction_max`,
  `insurance_years_min` / `_max`, `imprisonment_months_min`.

- FBiH internal affairs and appointments laws (MH-499, the Zakon o unutrašnjim poslovima FBiH 81/14 and the Zakon o ministarskim,
  vladinim i drugim imenovanjima FBiH) use the MH-152 addressees at the federal level: `ministry (Federalno ministarstvo unutrašnjih
  poslova)`, `minister (federalni ministar unutrašnjih poslova)`, `Police Administration (Federalna uprava policije)`, `director of the
  Police Administration (direktor policije)`, `deputy director of the Police Administration (zamjenik direktora policije)`, `cantonal
  ministry (kantonalno ministarstvo unutrašnjih poslova)`, `Independent Board (Nezavisni odbor)`, `Public Complaints Board (Odbor za
  žalbe građana)`, `government (Vlada Federacije)`, `Parliament working bodies for security (radna tijela Parlamenta Federacije
  nadležna za sigurnost)`, `Constitutional Court of the FBiH`, `Police Academy (Policijska akademija)`, `Academy attendee (polaznik
  Akademije)`; a duty the article lays on two bodies is one norm per body (`.2`) or one norm naming both, separated by ';'. The
  appointments law: `responsible public official (odgovorni javni službenik)`, `selection committee (komisija za izbor)`,
  `candidate`, `interested party (zainteresirana stranka)`, `ombudsman (Ombudsmen za ljudska prava Bosne i Hercegovine)`; its
  paragraphs are printed '1.', items '1.1.' and '(A)' have no `tač.` form (one norm per item on the paragraph, the item named in
  `action`), items 'a)' and '(a)' do. Provisions 65/13 changed carry a condition saying how. Further value keys:
  `times_per_year_min`, `reports_per_month_min`, `consecutive_renewals_max`, `period_months_max`, `count_law_graduates_min`.

- Tuzlanski kanton internal affairs laws (MH-170, the Zakon o unutarnjim poslovima Tuzlanskog kantona 4/10 … 14/18 and the Zakon o
  policijskim službenicima Tuzlanskog kantona 7/22 – prečišćeni tekst, 17/23, 10/26; Croatian base texts with Bosnian and Serbian
  Cyrillic amendments) use the MH-152 addressees with the acts' terms: `ministry (Ministarstvo unutarnjih poslova Tuzlanskog
  kantona)`, `minister`, `secretary of the Ministry (sekretar Ministarstva)`, `Police Administration (Uprava policije)` and, in the
  police officials law, `police body (policijski organ)`, `director of the Police Administration (директор Управе полиције)` in the
  interior law (11/18 čl. 1 renamed the 'policijski komesar' in Cyrillic; the title of čl. 21, which it does not list, still says
  'policijski komesar') and `director of the Police Administration (ravnatelj Uprave policije)` in the police officials law,
  `head of the Uniformed Police Sector (načelnik Sektora uniformisane policije)`, `government (Vlada Kantona)`, `Assembly (Skupština
  Kantona)`, `Independent Board (Nezavisni odbor)`, `Public Complaints Board (Odbor za žalbe građana)`, `Professional Standards Unit
  (Jedinica za profesionalne standarde, JPS)`, `Police Board (policijski odbor)`, `selection commission (Komisija za izbor)`,
  `promotion commission (Komisija za unapređenje)`, `commission for the assessment of worthiness (Komisija za ocjenu dostojnosti)`,
  `disciplinary commission`, `disciplinary prosecutor (disciplinski tužitelj)`, `police officer (policijski službenik)`, `cadet
  (kadet)`, `candidate`, `civil servant (državni službenik)`, `employee (namještenik)`. Lists lettered in Cyrillic ('а)', 'б)', 'ц)')
  or mixing Cyrillic and Latin labels (7/22 čl. 34 st. (2) after 10/26) have no `tač.` form: one norm per item on the paragraph, the
  item named in `action` ('(item б) …'). The tables of 7/22 čl. 107 st. (2) (days of annual leave by years of service) and čl. 120
  st. (3) (fines by points) are one norm per row (`service_years_min` / `service_years_max`, `leave_days`; the MH-152 keys for
  fines). Further value keys: `service_months_min`, `term_years`, `years_in_rank_min`.

- Tuzlanski kanton police salaries law (MH-737, the Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona 16/22
  with 8/26; Bosnian, the paragraph 8/26 inserted in Serbian Cyrillic) uses the MH-170 addressees with the act's terms: `police
  officer (policijski službenik)` with the group the provision singles out (`(assigned to the Special Support Police Unit)`,
  `(member of the criminal police; …)`, `(declared surplus)`, `(temporarily unable to work)`, `(on maternity leave)`, `(moved to
  a post 60 km or more away)`, `(working in shifts; turnusi-smjene)`, `(holding the rank of general inspector of police)`),
  `director of the Police Administration (direktor Uprave policije)`, `Police Administration (Uprava policije)` (the payer),
  `minister (ministar unutrašnjih poslova Tuzlanskog kantona)`, `ministry (Ministarstvo unutrašnjih poslova Tuzlanskog
  kantona)`, `Ministry of Finance (Ministarstvo finansija Tuzlanskog kantona)`, `government (Vlada Kantona)`, `Police Union
  (Sindikat policije Ministarstva unutrašnjih poslova Tuzlanskog kantona; Sindikat)`, `canton (Kanton)` (the budget), `family
  supported by the deceased police officer`, `member of the immediate family (član uže porodice)`, `this Law`, and the term
  itself for a definition (`basic salary (osnovna plaća)`, `coefficient (koeficijent)`, `pay grade (platni razred)`, …). Lists
  lettered 'a)' are cited `tač.` (čl. 2, 4, 18 st. (1), 19 st. (1), 21 st. (1), 33, 36); a lead-in that says more than 'the
  following' (čl. 4, 18 st. (1), 19 st. (1), 21 st. (1), 33, 36) has a norm of its own on the paragraph; the dash list of čl. 22
  is one norm per indent on the article, the indent named in `action`. The table of čl. 10 is one norm per row (`pay_grade`, a
  string, and `coefficient`). The penal items (čl. 33) are `prohibition` norms with `fine_min_km` / `fine_max_km`. Value keys:
  `base_percent` (the base as a share of the federal calculation, čl. 6), `percent_min_of_average_net_salary`,
  `percent_of_average_net_salary` (an allowance as a share of the average net salary in the Federation), `average_net_salaries`
  (a payment counted in average net salaries), `allowance_percent` / `allowance_percent_max` (of the basic salary),
  `increase_percent`, `increase_percent_night_overtime` / `increase_percent_day_overtime`, `increase_percent_per_year` /
  `increase_percent_max` (seniority), `salary_multiplier`, `severance_months`, `service_years_max` / `service_years_above`,
  `sick_leave_days_max` / `sick_leave_days_above`, `times_per_year` / `times_per_year_max`, `hours_per_week`, `start_hour` /
  `end_hour`, `distance_km_min`, `period_days_max`, `deadline_days_max`, `count`, `count_max`, `age_years_max` /
  `age_years_max_schooling`, and the strings `applies_from`, `period`, `date`. Conditions: 'inserted by 8/26 (in force 9. 6.
  2026)', 'renumbered from st. (4) to st. (5) by 8/26 …', 'as amended by 8/26 …'; the norms of čl. 6 and 7 carry the Assembly's
  authentic interpretation 7/24 (its point named); passive provisions name the body that acts with 'the text names no actor'.

- Zeničko-dobojski kanton internal affairs laws (MH-179, the Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona 13/18 …
  8/23 and the Zakon o policijskim službenicima Zeničko-dobojskog kantona – Prečišćeni tekst 4/14 with 2/18, 1/25, 16/25; Bosnian)
  use the MH-152 addressees with the acts' terms: `ministry (Ministarstvo unutrašnjih poslova Zeničko-dobojskog kantona)`,
  `minister`, `secretary of the Ministry (sekretar Ministarstva)`, `Police Administration (Uprava policije)` and, in the police
  officials law, `police body (policijski organ)`, `police commissioner (policijski komesar)` (the canton never renamed the head of
  the Police Administration director), `head of the Uniformed Police Sector (načelnik Sektora uniformisane policije)`,
  `government (Vlada Kantona)`, `Assembly (Skupština Kantona)`, `Independent Board (Nezavisni odbor)` and `member of the Independent
  Board (član Nezavisnog odbora)`, `Public Complaints Office (Ured za pritužbe javnosti)`, `Police Board (policijski odbor)`,
  `disciplinary commission (disciplinska komisija)` (in the interior law also `first-instance` / `second-instance disciplinary
  commission`), `disciplinary prosecutor (disciplinski tužilac)`, `selection commission (Komisija za provođenje procedure javnog
  oglašavanja za zapošljavanje)`, `promotion commission (komisija za unapređenje)`, `commission for the assignment of ranks
  (Komisija za dodjelu činova)`, `internal control unit (organizaciona jedinica nadležna za unutrašnju kontrolu)`, `candidate for
  police commissioner (kandidat za policijskog komesara)`, `police officer (policijski službenik)` with the MH-152 groups, `cadet
  (kadet)`, `candidate`, `civil servant (državni službenik)`, `employee (namještenik)`. Unnumbered paragraphs after numbered ones
  (police law čl. 24, 38, 63, 68, 105, 114, 135) are cited on the article with a quote from the paragraph, so coverage links
  their `¶` unit. Lists with digraph or diacritic labels ('nj)', 'lj)', 'ž)': police law čl. 107 st. (1)), two-letter labels
  ('aa)': interior law čl. 9, 19, 22), bullets '•' (čl. 123a st. (1)) or a gap in the letters (čl. 101 st. (2), 'k)', 'm)')
  have no `tač.` form: one norm per item on the paragraph, the item named in `action`. The table of fines (police law čl. 112
  st. (3)) is one norm per row with the MH-152 value keys. Provisions the amending laws changed carry 'as amended by' /
  'inserted by' / 'replaced by' with the gazette number and the day of entry into force (6/19: 21. 5. 2019; 22/19: 17. 12. 2019;
  21/20: 25. 12. 2020; 10/21: 13. 7. 2021; 8/23: 31. 5. 2023; 2/18: 1. 3. 2018; 1/25: 28. 1. 2025; 16/25: 21. 10. 2025); the
  provisions čl. 90 of the interior law holds back to 1. 1. 2022 carry that day as a condition. Further value keys:
  `period_from` / `period_to`, `meetings_per_month_min`, `quorum_min`, `votes_min`, `experience_years_min`, `leave_days_base`,
  `war_service_months_min` / `_max`, `severance_months`, `absolute_deadline_years`.

- Zeničko-dobojski kanton police salaries law (MH-750, the Zakon o plaćama i naknadama policijskih službenika
  Zeničko-dobojskog kantona 13/17 with 4/22, 4/24, 16/25; Bosnian) uses the MH-179 addressees and the MH-737 (Tuzlanski
  kanton) words and value keys for the same rules: `police commissioner (policijski komesar)` (who decides on pay since 4/22),
  `minister (ministar unutrašnjih poslova Zeničko-dobojskog kantona)` (still in čl. 10 st. (3), (4)), `Police Administration
  (Uprava policije)` (the payer), `prime minister of the Canton (premijer Kantona)` (čl. 22), `Police Union (sindikat)`,
  `government (Vlada Kantona)`, `family supported by the deceased police officer`, `member of the immediate family (član uže
  porodice)` (čl. 21), and the term itself for a definition. Items printed 'a)' or '(a)' are cited `tač. a`; the two dashes
  of čl. 17 st. (1) (a) are in that item's norm; the two items of čl. 18 st. (1), printed with no label, are one norm each
  on the paragraph; the table of čl. 9 is one norm per row (`pay_grade`, `coefficient`). Provisions the amending laws
  wrote carry 'as amended by' with the gazette number, the day of entry into force (4/22: 5. 2. 2022; 4/24: 24. 2. 2024,
  applying from 1. 1. 2024; 16/25: 21. 10. 2025) and the words replaced. Further value key: `distance_km_above` ('više od 70
  km', čl. 28, beside `distance_km_min` for '70 km ili više', čl. 18).

- Bosansko-podrinjski kanton Goražde internal affairs laws (MH-188, the Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona
  Goražde 6/15 and the Zakon o policijskim službenicima 13/19 with 7/20, 11/21; Bosnian, with the words 11/21 wrote in Cyrillic)
  use the MH-152 addressees with the acts' terms: `ministry (Ministarstvo za unutrašnje poslove Kantona)`, `minister`, `Police
  Administration (Uprava policije)`, `police commissioner (policijski komesar)` (never renamed director), `government (Vlada
  Kantona)`, `Assembly (Skupština Kantona)`, `Commission for Election and Appointments (Komisija za izbor i imenovanja)`,
  `Independent Board (Nezavisni odbor)` and `member of the Independent Board`, `Public Complaints Board (Odbor za žalbe javnosti)`,
  `Professional Standards and Education Unit (Jedinica za profesionalne standarde i edukaciju)`, `selection commission (komisija za
  izbor)`, `promotion commission (komisija za unapređenje)`, `disciplinary commission (disciplinska komisija)`, `disciplinary
  prosecutor (disciplinski tužilac)`, `Police Board (policijski odbor)`, `police officer (policijski službenik)` with the MH-152
  groups, `cadet (kadet)`, `candidate (kandidat)`, `candidate for police commissioner`, `civil servant (državni službenik)`,
  `employee (namještenik)`. Quotes of the provisions 11/21 changed copy its Cyrillic words as `articles.jsonl` prints them, mixed
  with the Latin text. Lists whose labels run into two letters (13/19 čl. 119 st. (1), a) … z), aa) … hh)) give the single
  letters `tač.` norms and the two-letter items one norm each on the paragraph, the item named in `action`; lists with a label
  'ž)', 'š)' or 'nj)' (6/15 čl. 8, 22, 49) or a gap in the letters (6/15 čl. 22 st. (3), no 'd)') have no `tač.` form there.
  The table of fines (13/19 čl. 124 st. (2)) is one norm per row on the paragraph with the MH-152 value keys. Unnumbered
  paragraphs (13/19 čl. 66 and 146, the first paragraph) are cited on the article with a quote from the paragraph. Provisions
  11/21 changed carry 'as amended by' / 'inserted by' / 'replaced by' / 'relettered by' / 'renumbered by' 11/21 with its day
  of entry into force (27. 11. 2021). Further value keys: `times_per_year`, `consecutive_terms_max`, `period_months_min`,
  `period_years_max`, `reports_per_month_min`.

- Kanton Sarajevo internal affairs laws (MH-224, the Zakon o unutrašnjim poslovima Kantona Sarajevo 1/16 with 26/19, 31/19,
  39/20, 18/26 and the Zakon o policijskim službenicima Kantona Sarajevo 38/18 with 26/19, 39/20, 18/26; Bosnian) use the
  MH-152 addressees with the acts' terms: `ministry (Ministarstvo unutrašnjih poslova Kantona Sarajevo)`, `minister`,
  `Police Administration (Uprava policije)` in the interior law and `police body (policijski organ: Uprava policije)` in the
  police law, `police commissioner (policijski komesar)` (never renamed director), `government (Vlada Kantona)`, `Assembly
  (Skupština Kantona)`, `Commission for Election and Appointments (Komisija za izbor i imenovanja)`, `Assembly working body for
  security (radno tijelo Skupštine Kantona nadležno za sigurnost)`, `ad hoc body (ad hoc tijelo)`, `Independent Board
  (Nezavisni odbor)` and `member of the Independent Board`, `candidate for police commissioner`, `Public Complaints Board (Odbor
  za žalbe javnosti)` and its members, `Police Board (Policijski odbor)` and its members, `selection commission (komisija za
  izbor)`, `promotion commission (komisija za unapređenje)`, `disciplinary commission (disciplinska komisija)` (first- and
  second-instance where the text says so), `disciplinary prosecutor (disciplinski tužilac)`, `internal control unit
  (organizaciona jedinica nadležna za unutrašnju kontrolu)`, `auxiliary police (pomoćna policija)` and `auxiliary police member
  (pripadnik pomoćne policije)` (18/26), `Helicopter Unit of the Ministry (Helikopterska jedinica Ministarstva)` (18/26),
  `police officer (policijski službenik)` with the MH-152 groups, `cadet (kadet)`, `candidate`, `civil servant (državni
  službenik)`, `employee (namještenik)`. Lists with a diacritic label ('š)', 'ž)': interior law čl. 8, čl. 23 st. (3)), two-letter
  labels ('aa)': interior law čl. 8; police law čl. 39 st. (1), čl. 103 st. (1)) or a gap left by an item deleted without
  relettering (interior law čl. 35 after 18/26; police law čl. 126, čl. 127 after 18/26) have no `tač.` form there: one norm per
  item on the paragraph or article, the item named in `action`. Unnumbered paragraphs (interior law čl. 18, whose first
  paragraph 18/26 left unnumbered before its new st. (2) and (3)) and unnumbered second sentences printed on a line of their own
  are cited with a quote from them. Provisions the amending laws wrote carry 'as amended by' / 'inserted by' / 'replaced by' with
  the gazette number and the day of entry into force (26/19: 5. 7. 2019; 31/19: 2. 8. 2019; 39/20: 9. 10. 2020; 18/26: 15. 5.
  2026); those of the interior law's 18/26 taken from the Government's proposal add 'text of the Government's proposal; the
  gazette page was not read'. The norms of čl. 47 of the interior law carry the authentic interpretation 6/19 as a condition.
  Passive provisions name the body that acts with the condition "the text names no actor". Further value keys: `census_year`,
  `chair_experience_years_min`, `increase_percent_max`, `deadline_month` / `deadline_day`, `extension_months_max`,
  `age_years_min` / `_max`, `rank_order`, `mark_order`, `fraction_min`, `fine_percent` / `fine_months`, `salary_percent`,
  `pension_service_years_min`, `insurance_years_alone`, `leave_days_min` / `_max`, `parts_max`, `paid_leave_days`.

- Kanton Sarajevo collective agreement for the police (MH-1053, 13/26, applied 1. 1. 2026 to 31. 12. 2027; Bosnian): a collective
  agreement has rank `bylaw`, as the schema has none for it. The value keys of the police pay laws (MH-737, MH-750) and of the labour
  laws. Addressees: `employer (poslodavac; Vlada Kantona)` where the text says 'poslodavac' or names nobody and the duty is the
  employer's, `Ministry or Police Administration (Ministarstvo, odnosno Uprava policije)`, `worker (uposlenik)` and `police officer
  (policijski službenik)` as each article says (čl. 8 b and d make the second a part of the first), `Police Union (Sindikat
  policije)`, `parties to the agreement (ugovorne strane)`, `union activist (sindikalni aktivista)`. A right is a `permission` of its
  holder. The table of čl. 29 is one `definition` per row (`pay_grade`, `coefficient`) after a norm for the lead-in. Further value keys:
  `counted_months` (čl. 11 st. (3): 12 months counted as 16), `percent_max_of_average_net_salary`, `hours_per_shift`,
  `break_minutes`, `members_above`, `members_max`, `applies_until`, `months_max`.
- Bosansko-podrinjski kanton police collective agreement (MH-1825, 2/26): as the Sarajevo agreement, with `Unions (sindikati: …)`, `minister and police commissioner`, `civil servants and employees (državni službenici i
  namještenici)` and `union representative (sindikalni povjerenik …)`. The leave table (čl. 22) and the paid leave cases (čl. 24) are one `permission` per item; the annex is one `definition` per row, cited `Kriteriji`
  (`#kriteriji`, `#kriteriji.2`, …), value key `points`.
- Županija Posavska decree on police pay and police collective agreement (MH-1818, 11/14 to 8/23 and 7/25; Croatian) use the MH-161 bodies, the value
  keys of the police pay laws (MH-737, MH-750) and the agreement's addressees of MH-1053, with `minister and police director (ministar i ravnatelj
  policije)`, `police commissioner (policijski komesar)` (the decree's word before 17/25) and `strike committee (Štrajkački odbor)`. Further value keys:
  `amount_km_per_kilometre`, `amount_km_per_day` / `_max`, `amount_km_per_month_max`, `coefficient_increase`, `percent_of_food_allowance`,
  `free_minutes_per_overtime_hour`, `experience_years_min` / `_max` / `_above`, `salary_months`, `protection_months`, `document_age_months_max`.
- Unsko-sanski kanton police pay decision and police collective agreement (MH-1817, both 13/24): as the Sarajevo agreement, with `Union (Sindikat: the two police unions)`, `director of the Police
  Administration (direktor Uprave policije)` and `Ministry or Police Administration (Ministarstvo, odnosno Uprava)`. The rows of the leave table (čl. 16) are one `permission` per row. Further value keys:
  `increase_percent_per_year_min` ('najmanje 0,5%'), `service_months_min`, `amount_km_per_hour`, `amount_max_km`, `term_years`.
- Rulebooks on the police supplement and agreements on the police pay base (MH-1827, Unsko-sanski kanton): the base is an `obligation` of `government (Vlada USK)` with `base_km`, a planned one `base_km_min` with
  `year`; the period is a `definition` with `applies_from` / `applies_to`. A supplement is `supplement_percent`; each post of a list is a `police officer (<post>)`.
- The FBiH police officers law (MH-977, the Zakon o policijskim službenicima Federacije BiH 27/05 with 70/08, 44/11, 13/18) uses the
  addressees and value keys of the cantonal police laws for the same rules (MH-179, MH-197). Items '1.' have no `tač.` form: the norm is on the
  paragraph with '(item n)' in `action`; items 'a)' have `tač.` norms; the tables (čl. 101 st. 2, 112 st. 3) are one norm per row. Provisions the
  amending laws wrote carry 'as amended / inserted / replaced by 70/08 (…)' and 'renumbered from … by 70/08'.

- Classified information (MH-899, the state Zakon o zaštiti tajnih podataka) uses these addressees: `authorised person (ovlaštena osoba
  za određivanje tajnosti)` (who sets a secrecy level), `State Security Authority (Državni sigurnosni organ)`, `Intelligence-Security
  Agency (…, OSABiH)`, `State Investigation and Protection Agency (…, SIPA)`, `Minister of Security`, `Minister of Defence`, `Ministry of
  Security`, `Council of Ministers`, `head of authority (rukovodilac organa)`, `vetted person (osoba koja je predmet sigurnosne
  provjere)`, `persons competent to issue clearances (osobe nadležne za izdavanje dozvola)`, `appeals commission (Komisija koju imenuje
  Vijeće ministara BiH)`, `parliamentary commission (…)`, `Central Registry (Centralni registar)`, `lawful user of classified data
  (zakonski korisnik)`. The levels stay in Bosnian (INTERNO, POVJERLJIVO, TAJNO, VRLO TAJNO); 'sigurnosna provjera' is 'security
  vetting', 'dozvola' and 'sigurnosna dozvola' 'clearance', 'sigurnosne smetnje' 'security obstacles'. Lists of persons, offences and
  questionnaire data give one norm per lettered item; the numbered sub-items are listed in its `action`. Value keys: `deadline_days`,
  `extension_days_max`, `interval_years`, `interval_years_max`, `report_interval_months`, `report_interval_years`, `validity_years`,
  `period_years`, `period_months_max`, `imprisonment_months_min`, `fine_min_km`, `fine_max_km`.

- Collective agreements of an interior ministry (MH-1871, ŽZH 20/24): the addressee 'djelatnik' is `worker (djelatnik)`, police officers included. Value keys beside the pay keys above: `percent_min_of_average_salary`,
  `increase_percent_per_year`, `per_service_years`, `overtime_hours_max` and `overtime_hours_above` (hours in a month), `free_minutes_per_overtime_hour`, `amount_km_per_hour`, `amount_max_km_per_week`, `hours_divisor` (meal
  allowance of turns), `distance_km_above`, `protection_years` (union officers after the mandate).

- Private security laws (MH-2978, the FBiH Zakon o agencijama i unutrašnjim službama za zaštitu ljudi i imovine 78/08, 67/13, Bosnian, and the Uredba o poslovima tehničke zaštite 72/15, Croatian). Addressees: the table COMMON of
  `scripts/corpus/fbih_security_agencies_norms.py`, among them `agency (agencija …)`, `internal guard service (unutrašnja zaštitarska služba)`, `agency or internal guard service (…)`, `guard (čuvar)`, `founder of the agency (osnivač)`,
  `legal person (pravno lice)` for the client or the founder of a service, `cantonal internal affairs authority (kantonalni organ unutrašnjih poslova)`, `Federal Ministry of the Interior (…)`, `federal minister of the interior (…)`.
  - 'Mogu obavljati samo' and 'može … samo' are a `prohibition` with the exception in the action. A condition for the approval or the certificate is an `obligation`, one per item, with "condition for …" in `conditions`. A power of a guard is a `permission`.
    A technical requirement of a device ('mora imati', 'ugrađuje se') is an `obligation` of the agency or guard service with "the text names no actor".
  - A penal paragraph has a `definition` with the range of the fine; each item is a `prohibition` with the same range, two where it joins duties of different paragraphs. A wrong reference is said in `conditions`, `refs` names the provision meant.
  - Value keys: `retention_days`, `retention_months`, `retention_years_min`, `retention_from`, `recording_capacity_days_min`, `backup_minutes_min`, `backup_hours_min`, `deadline_minutes`, `deadline_days_before`, `count_certified_physical` /
    `_technical`, `capacity_m3_over` / `_max`, `shift_hours_max`, `rest_hours_min`, `hours_per_week_max`, `extension_days_max`, `deadline_days_max_longer` / `period_days_max_longer` (the second of two limits printed '30, odnosno 60').
