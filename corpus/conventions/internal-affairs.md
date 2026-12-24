# Norm conventions: internal affairs and appointments

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"), moved here unchanged by
MH-638. Read it, after the README, to extract norms from acts of this kind; notes on single acts are in
`corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Cantonal internal affairs laws (MH-152, the USK Zakon o unutrašnjim poslovima and Zakon o policijskim službenicima) use these addressees where they fit: `ministry (Ministarstvo unutrašnjih poslova USK)`, `minister`, `Police Administration (Uprava policije)` (in the Zakon o unutrašnjim poslovima) and `police body (policijski organ: Uprava policije)` (in the police officials law, which defines that term), `director of the Police Administration (direktor Uprave policije)`, `police officer (policijski službenik)` with a group the article singles out (`police officer (suspended)`, `(on probation)`, `(declared surplus)`), `cadet (kadet)`, `candidate`, `candidate for director of the Police Administration`, `civil servant (državni službenik)`, `employee (namještenik)`, `Independent Board (Nezavisni odbor)`, `Public Complaints Board (Odbor za žalbe javnosti)`, `government (Vlada USK)`, `Assembly (Skupština USK)`, `Assembly working body for security (radno tijelo Skupštine nadležno za sigurnost)`, `disciplinary commission`, `second-instance disciplinary commission`, `selection commission (Komisija za izbor)`, `promotion commission (Komisija za unapređenje)`, `Police Board (Policijski odbor)`, `Professional Standards Unit (Jedinica za profesionalne standarde)`, `immediate superior`. Where the Zakon o unutrašnjim poslovima still says 'policijski komesar' because 8/24 čl. 17 did not list the provision, the addressee is `director of the Police Administration (the provision still says policijski komesar; not renamed by 8/24 čl. 17)`. Lists with two-letter, digraph or diacritic labels ('aa)', 'lj)', 'š)') have no `tač.` form: one norm per item on the paragraph, the item named in `action` ('(tač. lj) …'). The table of fines (čl. 112 st. (3) of the police officials law) is one norm per row with `points_min` / `points_max`, `fine_min_percent` / `fine_min_months`, `fine_max_percent` / `fine_max_months`. Further value keys: `term_years`, `ects_credits_min`, `education_level_min`, `members_total`, `period_days_min` / `_max`, `period_years`, `start_hour` / `end_hour`, `duration_hours_max`, `salary_multiplier`, `width_mm` / `length_mm` / `spacing_mm` / `distance_mm` / `angle_degrees` (rank insignia). Provisions an amending law changed carry 'as amended by' / 'inserted by' with its gazette number and day of entry into force (16/17: 7. 10. 2017; 8/24: 16. 3. 2024); the police officials law is an official consolidated text (27/24) and carries none.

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

- Srednjobosanski kanton / Kanton Središnja Bosna police officials law (MH-197, the Zakon o policijskim službenicima Kantona
  Središnja Bosna 12/06, 1/08, 12/09 with 9/18 and 7/24; Croatian edition) uses the MH-152 addressees with the act's terms:
  `ministry (Ministarstvo unutarnjih poslova Kantona Središnja Bosna)`, `minister (ministar unutarnjih poslova)`, `police body
  (policijsko tijelo: Uprava policije)`, `police commissioner (policijski komesar)` (never renamed director), `government (Vlada
  Kantona)`, `Police Board (policijski odbor)`, `selection commission (Povjerenstvo za izbor)`, `promotion commission
  (povjerenstvo za promicanje)`, `disciplinary commission (stegovno povjerenstvo)`, `disciplinary prosecutor (stegovni
  tužitelj)`, `internal control unit (ustrojstvena jedinica mjerodavna za unutarnju kontrolu)`, `HR unit (ustrojstvena jedinica
  zadužena za kadrovska pitanja)`, `immediate superior (izravno nadređeni)`, `police officer (policijski službenik)` with the
  MH-152 groups (`(suspended)`, `(on probation)`, `(declared surplus)`, the act's word since 7/24 'prekobrojan'), `cadet
  (kadet)`, `candidate (kandidat)`, `candidate for police commissioner`, `any person`. Lists whose labels have a digraph or a
  diacritic ('č)', 'lj)', 'nj)', 'š)': čl. 107 st. (1)) or run into two letters ('aa)' … 'kk)': čl. 34 st. (1)) give the
  single-letter items their `tač.` norms where coverage reads the list so, and the other items one norm each on the paragraph,
  the item named in `action` ('(tač. lj) …'). The table of fines (čl. 112 st. (3)) is one norm per row with the MH-152 value
  keys; the table of annual leave (čl. 101 st. (2), points a) to c) with sub-items 1), 2), …) one norm per sub-item on its
  point (`leave_days_added`, `service_years_min` / `service_years_max`). Provisions 9/18 or 7/24 wrote carry a condition
  'inserted by 9/18 (in force 21. 8. 2018)', 'inserted by 7/24 (in force 15. 6. 2024)', 'replaced by 7/24 (…)' or 'as
  amended by 7/24 (…)'. Further value keys: `paid_leave_days_max`, `distance_km_min`, `ects_credits_min`, `points`.

- Srednjobosanski kanton / Kanton Središnja Bosna interior law (MH-773, the Zakon o unutarnjim poslovima 3/97 with 8/02, 10/02,
  17/02, 2/03, 4/05; Croatian edition) uses the MH-197 and MH-206 addressees with the act's terms: `ministry (Ministarstvo
  unutarnjih poslova Kantona Središnja Bosna)`, `minister (ministar unutarnjih poslova)`, `police commissioner (policijski komesar)`,
  `Police Administration (Uprava policije)`, `police administration (policijska uprava)` (the territorial unit) and `head of the
  police administration (načelnik policijske uprave)`, `police (policija)`, `police officer (policajac)`, `authorized official
  (ovlaštena službena osoba)`, `employee of the Ministry (djelatnik Ministarstva)`, `Independent Board (Neovisni odbor)`, `member of
  the Independent Board (član Neovisnog odbora)`, `candidate for police commissioner`, `government (Vlada Kantona)`, `Assembly (Sabor
  Kantona)`, `Federal Ministry (Federalno ministarstvo unutarnjih poslova)`, `Public Complaints Office (Ured za pritužbe javnosti)`.
  Lists ('1.', '(I.)', dashes) have no `tač.` form: one norm per item on the paragraph, the item named in `action` ('(item 4) …',
  '(indent 2) …'). Provisions the amending laws wrote carry 'as replaced by' / 'inserted by' / 'as amended by' 8/02 (in force 20. 6.
  2002), 17/02 (6. 12. 2002) or 4/05 (13. 5. 2005); a condition names the article of the police officials law 12/06 that regulates the
  same matter (its čl. 137). Passive provisions name the body that acts with "the text names no actor".

- Hercegovačko-neretvanski kanton internal affairs law (MH-206, the Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog
  kantona: the Ministry's unofficial consolidated text to 6/08, Bosnian, with 5/22 and 12/25 applied in their Croatian wording)
  uses the MH-152 addressees with the act's terms: `ministry (Ministarstvo unutrašnjih poslova Hercegovačko-neretvanskog
  kantona)`, `minister`, `police commissioner (policijski komesar / komesar policije)` (never renamed director), `deputy police
  commissioner (zamjenik policijskog komesara)` (5/22), `acting police commissioner (vršitelj dužnosti komesara policije)`,
  `head of the uniformed police (načelnik uniformirane policije)`, `head of the police administration (načelnik policijske
  uprave)`, `Police Administration (Uprava policije)`, `police (policija)`, `police officer (policajac)`, `authorized official
  (ovlašteno službeno lice)` (the act's word for the officers with police powers), `civil servant (službenik) and employee
  (namještenik) of the ministry`, `Independent Board (Nezavisni odbor)` (in 19g, as 5/22 words it, `Independent Board (Neovisno
  povjerenstvo, in the wording of 5/22)`), `member of the Independent Board`, `candidate for police commissioner`, `government
  (Vlada Kantona)`, `Assembly (Skupština Kantona)`, `Federal Ministry (Federalno ministarstvo unutrašnjih poslova)`, `Public
  Complaints Office (Ured za žalbe javnosti)`. The act numbers no paragraph and cites them by position
  (`paragraphs_by_position`): `čl. N st. P` is the P-th paragraph; an article of one paragraph is cited `čl. N`. In čl. 19c and
  čl. 61, where 12/25 printed one paragraph '(4)' or '(3)' among unnumbered ones, the unnumbered paragraphs are cited on the
  article with a quote (coverage links their `¶` units) and the numbered one as `st. 4` / `st. 3`. Lists printed '1.' (čl. 2, 12,
  17, 19b, 33, 40, 61, 68) and indents (čl. 15, 19f, 19gg, 78) have no `tač.` form: one norm per item on the paragraph, the item
  named in `action` ('(item 4) …', '(indent 2) …'); the lead-in has a norm of its own where it says more than 'the following'.
  Provisions 5/22 or 12/25 wrote carry 'replaced by' / 'inserted by' / 'as amended by' 5/22 (in force 2. 7. 2022) or 12/25 (in
  force 14. 8. 2025). Passive provisions name the body that acts with the condition "the text names no actor". The annexed
  Etički kodeks (entry `Dodatak`) is not a numbered article and has no norms. Further value keys: `consecutive_renewals_max`,
  `members_ministry`, `members_civil_society`, `imprisonment_months_min`, `increase_percent`, `months_worked` /
  `months_counted`, `age_years`, `service_years`, `salary_months`, `duration_months_min` / `_max`, `duration_months`.

- Zapadnohercegovački kanton / Županija Zapadnohercegovačka internal affairs laws (MH-215, the Zakon o unutarnjim poslovima 12/03
  with 1/04, 16/08, 14/16, 15/21 and the Zakon o policijskim službenicima Županije Zapadnohercegovačke 8/07 … 2/25; Croatian) use
  the MH-152 addressees with the acts' terms: `ministry (Ministarstvo unutarnjih poslova Županije Zapadnohercegovačke)`, `minister
  (ministar unutarnjih poslova)`, `secretary of the Ministry (tajnik Ministarstva)`, `Police Administration (Uprava policije)` in
  the interior law and `police body (policijsko tijelo: Uprava policije)` in the police law, `police commissioner (policijski
  komesar / komesar policije)` (never renamed director), `head of the police body (rukovoditelj policijskog tijela)` (čl. 62a,
  62b), `government (Vlada Županije)`, `Assembly (Skupština Županije)`, `Commission for Election and Appointment (Komisija za
  izbor i imenovanje)`, `Independent Board (Nezavisni odbor)`, `Police Board (policijski odbor)`, `selection commission
  (povjerenstvo za izbor)`, `promotion commission (povjerenstvo za promicanje)`, `disciplinary commission (stegovno
  povjerenstvo)`, `internal control (unutarnja kontrola)`, `immediate superior (izravno nadređeni)`, `police officer
  (policijski službenik)` with the MH-152 groups, `cadet (kadet)`, `candidate (kandidat)`, `candidate for police commissioner`,
  `civil servant (državni službenik)`, `employee (namještenik)`, `trainee (pripravnik)`. The interior law numbers no paragraph
  (`paragraphs_by_position`); the police law prints '1)', and where an amending law wrote '(N)' beside them the '1)' paragraphs
  are `¶` units, cited on the article with a quote. Lists printed '1.' or with dashes, and lists coverage gives no `tač.` form
  (police law čl. 94, 122: items of a paragraph labelled '1)'; interior law čl. 26 st. 2, which has no item 8), are one norm per
  item on the paragraph, the item named in `action`. The tables of the police law (čl. 101 st. 2, leave days by years of service;
  čl. 112 st. 3, fines by points; cells joined by ' | ') are one norm per row with the MH-152 and TK value keys. Provisions the
  amending acts wrote carry 'as amended by' / 'inserted by' / 'replaced by' with the gazette number and the day of entry into
  force (16/08: 11. 11. 2008; 14/16: 15. 7. 2016; 15/21: 8. 7. 2021; 16/07: 11. 12. 2007; 13/08: 13. 9. 2008; 17/08: 11. 12. 2008;
  12/15: 30. 5. 2015; 4/18: 27. 3. 2018; 21/21: 18. 9. 2021; 29/21: 21. 12. 2021; 2/25: 31. 1. 2025); those of 27/23 say that the
  text is the Government's bill as adopted (the gazette not read). Passive provisions name the body that acts with the condition
  "the text names no actor". Further value keys: `deputies_total`, `service_months_min`, `leave_days`.
- Zapadnohercegovački kanton / Županija Zapadnohercegovačka police salaries law (MH-797, the Zakon o plaćama i naknadama
  policijskih službenika Županije Zapadnohercegovačke, 14/26; Croatian) uses the MH-750 (ZDK) words and value keys for the
  same rules and the MH-215 addressees: `minister (ministar unutarnjih poslova)`, `police commissioner (policijski komesar)`,
  `police commissioner or minister (policijski komesar, odnosno ministar)` where the text gives the act to both, `ministry
  (Ministarstvo unutarnjih poslova)` (the payer), `government (Vlada Županije)`, `Ministry of Finance (Ministarstvo
  financija)`, `representative union (reprezentativni sindikat)`, `cantonal administrative inspection (županijska upravna
  inspekcija)`. 'bod' is `point`. **Its text is the Government's bill**: every norm but those of čl. 1 and čl. 2 st. (1) a) to
  h) and čl. 37, read in the gazette, has a condition saying so (čl. 36: its last line was read). The law applies from 1. 6. 2026
  (čl. 37); the bill's čl. 35 is left out and its čl. 36–38 are čl. 35–37 (MH-867). Remove the conditions when pp. 847–851 of
  14/26 are read. New value key: `service_years_min` (čl. 25).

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

- Zapadnohercegovački kanton / Županija Zapadnohercegovačka civil service laws and budget users' pay law (MH-869, the Zakon o
  državnim službenicima 16/08 with 7/09, 8/12, 8/13, the Zakon o namještenicima 6/21 consolidated, the Zakon o plaćama i naknadama
  korisnika Proračuna 14/26; Croatian) use the MH-822 (KS) categories with the acts' terms: `civil servant (državni službenik)`,
  `employee (namještenik)`, `head of civil service body (rukovoditelj tijela državne službe)`, `civil service body (tijelo državne
  službe)`, `government (Vlada Županije)`, `Ministry of Justice and Administration (Ministarstvo pravosuđa i uprave Županije)`,
  `Ministry of Finance (Ministarstvo financija Županije)`, `Civil Service Agency (Agencija za državnu službu)` (the canton's own),
  `Appeals Board (Odbor državne službe za prizive)`, `Provisional Civil Service Commission (…)` and `Provisional Appeals Commission
  (…)` (čl. 84), `selection commission (povjerenstvo za izbor)`, `disciplinary council (Stegovno vijeće)`, `civil service mediator
  (medijator državne službe)`, `candidate (kandidat)`, `trainee (vježbenik)`; in the pay law `elected official (izabrani
  dužnosnik)`, `holder of an executive function (nositelj izvršne funkcije)`, `adviser (savjetnik)`, `civil servant or employee
  (državni službenik i namještenik)` and the school staff. Several bodies are joined by ';'. Definitions take the defined thing as
  addressee. Passive provisions carry 'the text names no actor (passive)'. Every list item has a `tač.` norm; čl. 6 st. 1 and
  čl. 63 st. 1 of the civil servants law keep their numbered sub-items in the norm of the letter. Breaches of duty (čl. 61) are
  `prohibition` norms. The tables (civil servants law čl. 78; pay law čl. 10, 23, 24, 47, 48) are one norm per row (`pay_grade`,
  `coefficient`). Provisions the amending laws wrote carry 'inserted by' / 'replaced by' / 'as amended by' with the issue and the
  day of entry into force; the pay provisions 14/26 displaced say for whom. Further value keys: `applies_from`, `salary_bases_max`,
  `overtime_hours_per_week_max`, `disability_percent_min`, `reduction_percent`, `amount_km`, `absence_days_above`, `average_salaries`,
  `average_net_salaries`, `percent_of_average_net_salary` / `percent_min_of_average_net_salary`, `exam_months`, `days_per_week_min`,
  `service_months_min_higher_school`, `period_months_higher_school`, `deadline_working_days`, `probation_months`,
  `extension_months_max`, `first_part_days_min`, `ban_years`, `priority_years`, `fine_months_min` / `_max`, `prison_years_min`,
  `newspapers_min`, `deputies_total`.

- Zapadnohercegovački kanton law on the organisation of administration bodies (MH-948, 9/06 with 6/20; Croatian) uses the
  addressees of the FBiH model law (MH-513, `notes/fbih.md`) with the act's terms: `administrative body (tijelo uprave)`,
  `administrative organisation (upravna organizacija)`, `cantonal / city / municipal administrative body (…)`, `cantonal government (Vlada
  Županije)`, `city mayor (gradonačelnik); municipal mayor (općinski načelnik)`, `city council …; municipal council …`, `legal person with
  public powers (pravna osoba s javnim ovlastima)`, `managing civil servant (rukovodeći državni službenik)`, `cantonal inspection
  (županijska inspekcija)`, `cantonal administrative inspection (Županijska upravna inspekcija)`, `inspector (inspektor)`, `authority
  establishing the body (tijelo koje osniva)` where the text only says 'osnivaju se'. Every list has a norm for its lead-in and one
  per item; the dash lists (čl. 31, 59, 120) one per indent. Misdemeanours (čl. 135, 136) are `prohibition` norms. Provisions 6/20
  wrote carry 'as inserted / replaced / amended by 6/20 čl. N (in force 19. 3. 2020)', not where it only changed 'rukovodni' to 'rukovodeći'.

- Zapadnohercegovački kanton laws on the attorney's office and the legal aid institute (MH-994, 13/07 with 17/11, 21/17, 20/19; 5/08
  with 4/09, 20/13, 10/17, 26/24; Croatian) use `attorney's office (pravobraniteljstvo)`, `cantonal attorney's office (Županijsko
  pravobraniteljstvo)`, `city or municipal attorney's office (…)`, `attorney (pravobranitelj)`, `deputy attorney (zamjenik
  pravobranitelja)`, `body represented (tijela iz članka 12. i 13.)`; `Cantonal Legal Aid Institute (Županijski zavod za pravnu pomoć)`,
  `director of the Institute (ravnatelj Zavoda)`, `defence counsel of the Institute (branitelj Zavoda)`, `applicant for legal aid
  (podnositelj zahtjeva)`; the offices of the canton as in MH-948. Lists printed '1.' or with dashes have a norm for the lead-in and one
  per item on the paragraph's id (`.2`, `.3`), with '(item N)' in the action; lists a) to f) have `tač.` ids. Ended pay
  provisions carry 'ended from 1. 6. 2026 …' and a ref to the pay law. Value keys: `ects_min`, `experience_years_min`, `term_years`,
  `coefficient`, `compensation_percent`, `increase_percent_per_year` / `_max`, `severance_salaries`, `amount_max_km`,
  `kinship_degree_collateral_max`, `affinity_degree_max`.

- FBiH law on the Federal Attorney's Office and four ŽZH acts (MH-1066) follow the block of MH-994. The FBiH law: `Federal Attorney's
  Office (Federalno pravobranilaštvo)`, `federal attorney (federalni pravobranilac)`, `deputy federal attorney (zamjenik federalnog
  pravobranioca)`, `body, organ or legal person represented (organi, tijela i pravna lica iz člana 8.)`, `minister of justice (federalni
  ministar pravde)`, `Prime Minister (Premijer)`. The ŽZH appointments law follows the FBiH one (MH-499), with `selection committee
  (povjerenstvo za izbor)`; its items 1.1 to 1.6 (čl. 2) are norms on the paragraph with '(item 1.N)'. The ŽZH constitution: `canton
  (Županija)`, `Assembly (Skupština Županije)`, `government (Vlada Županije)`, `municipality (općina)`, `city (grad)`, `municipal council
  (općinsko vijeće)`, `city council (gradsko vijeće)`; the amendment is a condition ('as replaced by Amendment XX (17/00)'); every
  lettered item has its norm. Value keys: `amount_max_km`, `experience_years_min`, `term_years`, `period_months_max`.

- Zapadnohercegovački kanton inspections law (MH-992, 4/09 with 12/25; Croatian) uses the act's terms: `cantonal inspector
  (županijski inspektor)`, `chief cantonal inspector (glavni županijski inspektor)`, `Cantonal Administration (Županijska uprava za
  inspekcijske poslove)`, `director of the Cantonal Administration (ravnatelj Županijske uprave)`, `supervised person (subjekt
  nadzora)`, `cantonal inspection (<the inspection's name>)` in the scope lists (čl. 54–76a), `inspection supervision
  (inspekcijski nadzor)`, and the document or measure itself where the text rules on it (`order for inspection supervision (nalog
  …)`, `decision on administrative measures (rješenje …)`). Every list has a norm for its lead-in and one per item. Misdemeanours
  (čl. 177–179) are `prohibition` norms with `fine_min_km` / `fine_max_km`. Provisions 12/25 wrote carry 'as inserted / replaced /
  amended by 12/25 čl. N (in force 11. 6. 2025)'.

- Zapadnohercegovački kanton laws on the rights of elected officials (8/07 … 26/22) and on executing the 2026 budget (28/25, 14/26; MH-993;
  Croatian) use `elected official (izabrani dužnosnik)`, `holder of an executive function (nositelj izvršne funkcije)`, `adviser
  (savjetnik)`, `government (Vlada Županije)`; in the budget law `budget users (proračunski korisnici)`, `heads of budget users
  (rukovoditelji proračunskih korisnika)`, `Ministry of Finance (Ministarstvo financija)`, `minister of finance (ministar financija)`,
  `line ministries (resorna ministarstva)`. The rules on single budget items (čl. 33–41, 'Sredstva utvrđena u razdjelu …') are `competence`
  norms of the body whose act decides the use, and `obligation` norms of the `users of the budget funds` where other rules decide it;
  the division is in `budget_division`. Numbered sub-items (budget čl. 7 st. 1) and the coefficients (rights čl. 7) are further norms on their
  unit. Further value keys: `coefficient`, `net_salaries`, `point`, `point_employees`, `service_percent_per_year`, `service_percent_max`,
  `amount_km_over`, `deadline_day_of_month`, `period_days_max`, `times_per_year`.

- Zapadnohercegovački kanton budget law (30/20 … 8/26; MH-1038; Croatian) uses the addressees of the MH-993 budget law, with `cantonal
  Assembly (Skupština Županije)`, `extrabudgetary fund`, `extrabudgetary users`, `competent ministries`, `municipal and city finance
  services`, `budget inspector`, `head of a budget user`, `responsible person of a budget user or extrabudgetary fund, …` (the fines of
  čl. 100, 101) and the thing itself (`budget`, `appropriations`, `temporary financing`, `budget accounting`) for rules that name no
  actor (condition 'the text names no actor'). Each definition of čl. 2 is a norm with the term as addressee; items aa) to ooo) sit on
  `čl. 2`, '(item aa) …' in `action`. Sub-items 1), 2), … are in the norm of their letter (condition 'sub-items 1) to 8)'). Text of the
  amending laws carries 'as replaced by' / 'as amended by' / 'as inserted by' with law and article. Čl. 103a and 103b are conditions of
  the norms they delay. A date in each year is `deadline_annual`. Further value keys: `deadline_from`, `period_years`, `period_months`,
  `percent_max`, `fiscal_year_from`, `duration_days_max`, `duration_months_max`, `duration_years_min`, `years_covered`,
  `damage_percent_min`.

- Unsko-sanski kanton civil service law (MH-933, the Zakon o državnoj službi u Unsko-sanskom kantonu 14/17 with 15/20, 27/25;
  Bosnian; one law for civil servants and employees) uses the MH-822 (KS) addressees, with `civil servant (<post>)` for the post an
  article singles out, `employee (namještenik)`, `Ministry of Justice and Administration of the canton (Ministarstvo pravosuđa)`,
  `minister of justice of the canton (ministar pravosuđa)`, `selection commission (komisija za konkurs)`, `commission for the public
  announcement (komisija za provođenje javnog oglasa)` (čl. 74), `human resources unit (jedinica za upravljanje ljudskim
  potencijalima)`, `volunteer (volonter)` and `this Law (Zakon)` for scope and application rules. Every list has `tač.` norms after a
  norm for the lead-in; the numbered sub-items of čl. 11 st. (1) and čl. 59 st. (1) are in the norm of their letter; the items 'lj)'
  and 'nj)' (čl. 52, čl. 56 st. (3)) have no `tač.` form and sit on the article or paragraph, '(tač. lj)' in `action`. Breaches of
  duty (čl. 56) and misdemeanours (čl. 94) are `prohibition` norms. Provisions the amending laws wrote carry 'inserted by' /
  'replaced by' / 'renumbered from' with 15/20 (in force 17. 6. 2020) or 27/25 (in force 16. 12. 2025). Further value keys:
  `allowance_percent_max`, `ban_years` / `_min` / `_max`, `interval_months_max`, `interval_years_min`, `notice_days`,
  `years_to_retirement_max`, `negative_marks_consecutive`, `prison_months_above` / `_max`, `birth_year_after`,
  `duration_months_secondary` / `_higher_school`, `penalties_light`.

- Tuzlanski kanton civil service law (MH-932, the Zakon o državnoj službi u Tuzlanskom kantonu, consolidated text 11/24;
  Serbian edition, Cyrillic) uses the MH-822 (KS) addressees below, terms transliterated: `civil servant (državni službenik)` with
  the post or group (`(chief inspector, glavni inspektor)`, `(declared surplus)`, `(suspended)`, `(direct superior, …)`), `employee
  (namještenik)`, `head of authority (rukovodilac organa državne službe)`, `civil service authority (organ državne službe)`,
  `government (Vlada Kantona); mayor (gradonačelnik); municipal head (načelnik)`, `head of an administration or administrative
  organisation (lice iz člana 9. stav (2))`, `adviser to an office-holder (savjetnik nosioca funkcije)`, `minister of justice and
  administration (ministar pravosuđa i uprave)`, `internal advertisement commission (komisija za provođenje internog oglasa)`,
  `Appeals Council for employees (Žalbeno vijeće za namještenike)` (7/24), `trainee (pripravnik)`. Items lettered in Cyrillic ('а)',
  'б)', 'ц)' …) have no `tač.` form: each is a further norm on the paragraph, `action` opening with "(item б)", its quote the
  item's; the lead-in is a norm of its own. The measures of čl. 60 st. (1), numbered 1) to 4) under items а) and б), are one norm
  each. Breaches of duty (čl. 59) and misdemeanours (čl. 95) are `prohibition` norms. Provisions the amending laws wrote carry
  'inserted by' / 'replaced by' / 'as amended by' / 'renumbered from … by' with the gazette number and the day of entry into force.
  Further value keys: `service_years_min`, `service_months_min_higher_school`, `period_months_higher_school`, `salary_cut_percent_max`,
  `ban_years_max`, `members_union`, `priority_years`, `days_per_month_above`, `count_per_month_max` / `_above`,
  `unpaid_leave_days`, `deadline_working_days`, `first_part_days_min`.

- Acts applying the FBiH civil service law (MH-935, the Zeničko-dobojski Zakon o preuzimanju 3/12 and the Hercegovačko-neretvanski Uredba o
  primjeni 1/12, 1/14; MH-985, the Srednjobosanski Zakon o preuzimanju 7/11; Bosnian) use the MH-822 (KS) addressees below. That another act applies, or some of its articles do not, is a
  `definition` norm with that act or article as addressee; each article the decree leaves out has a norm of its own.

- Kanton Sarajevo civil service law (MH-822, the Zakon o državnoj službi u Kantonu Sarajevo 31/16 with 45/19, 6/25; Bosnian) uses:
  `civil servant (državni službenik)` with the post the article singles out (`(chief inspector, glavni inspektor)`, …) or the
  group (`(suspended)`, `(declared surplus)`, `(dismissed from duty)`), `head of authority (rukovodilac organa državne
  službe)`, `mayor of the City of Sarajevo (Gradonačelnik); municipal mayor (načelnik)`, `civil service authority (organ
  državne službe)`, `government (Vlada Kantona)`, `Ministry of Justice and Administration of the canton (Ministarstvo pravde)`,
  `Civil Service Agency of the FBiH (Agencija)`, `Civil Service Appeals Board (Odbor državne službe za žalbe, Odbor za žalbe)`,
  `head of an administration or administrative organisation (lice iz člana 22.)`, `adviser to an office-holder (savjetnik
  nosioca funkcije)` (6/25), `selection commission (Komisija za provođenje javnog konkursa)`, `disciplinary commission
  (Disciplinska komisija)`, `civil service mediator (medijator državne službe)`, `candidate`, `trainee (pripravnik)`, `employee
  (namještenik)`; several bodies are joined by ';'. Every list has `tač.` norms, the lead-in a norm of its own; the numbered
  sub-items of čl. 56 st. (1) are in the norm of their letter. Breaches of duty (čl. 55) and misdemeanours (čl. 73) are
  `prohibition` norms. Provisions the amending laws wrote carry 'inserted by' / 'replaced by' / 'as amended by' /
  'renumbered from' with 45/19 (in force 22. 11. 2019) or 6/25 (in force 21. 2. 2025). Further value keys: `census_year`,
  `consecutive_terms_max`, `unpaid_leave_days_max` / `_above`, `paid_leave_days_max`, `duration_years_max`, `salary_percent_max`,
  `competition_ban_years_max`, `insurance_years_alone`, `insurance_years_max`, `members_civil_servants`, `members_experts`,
  `age_years_above`, `absence_days_consecutive`.

- Bosansko-podrinjski kanton Goražde civil service law (MH-934, the Закон о државној служби 3/18 with 6/20, 5/24; Cyrillic, 5/24's words
  Latin) uses the MH-822 (KS) addressees, with `civil servant (<post>)` for the post an article singles out, `appointing body (organ koji
  vrši imenovanje)` for the persons of čl. 22, `Director of the Office for the Prevention and Fight against Corruption (…)` (5/24),
  `mayor of the City of Goražde (gradonačelnik); municipal mayor (načelnik)`, `City Council of Goražde (Gradsko vijeće); municipal
  council (općinsko vijeće)`, `promotion commission`, `damage commission`, `supervisor (supervizor)`. Its lists are
  lettered in Cyrillic and have no `tač.` form: each item is a further norm on the paragraph, '(item ц)' in `action`. Čl. 73's
  paragraphs, printed with dashes, are cited by position.
- Županija Posavska civil service law (MH-934, the Zakon o državnim službenicima i namještenicima 9/13 with 11/13, 2/14, 6/17; Croatian;
  one law for civil servants and employees) uses the MH-869 (ŽZH) addressees, with the canton's own bodies: `Civil Service Commission
  of the canton (Povjerenstvo za državnu službu)`, `Civil Service Appeals Commission of the canton (Povjerenstvo državne službe za
  prizive, …)` and their members, `commission for the public competition for employees (…)` (čl. 65), `managerial civil servant
  (rukovodeći državni službenik)` and `other civil servant (ostali državni službenici)` (čl. 7), `volunteer (volonter)`, `cantonal
  administrative inspector (…)`. Every list has `tač.` norms after a norm for the lead-in; numbered sub-items ('7.(1)a)1)') are further
  norms on their letter, '(item 1)' in `action`. Čl. 74's unnumbered paragraph and its two paragraphs numbered (7) are cited on the article.
- Both: breaches of duty and misdemeanours are `prohibition` norms; passive provisions carry 'the text names no actor (passive)';
  provisions the amending laws wrote carry 'inserted by' / 'replaced by' / 'as amended by' / 'renumbered from' / 'relettered from' with
  the issue and the day of entry into force (5/24 also 'applied from 1. 1. 2025'). Further value keys: `term_years`, `members_lawyers_min`,
  `members_union_proposal`, `negative_appraisals`, `times_per_year_min` / `_max`, `times_per_month_max`, `experience_years_min`,
  `ects_min`, `years_to_pension_max`, `lookback_years`, `retirement_age`, `prison_years_min`, `prison_months_above`, `first_part_days_min`,
  `second_part_until`, `request_until`, `duration_months_secondary` / `_post_secondary`, `absence_days_per_month` / `_max`,
  `ban_years`, `priority_years`, `period_months_max`, `leave_working_days_min` / `_max`.

- Bosansko-podrinjski kanton Goražde and Županija Posavska pay laws of the authorities (MH-986, 12/21 with 13/23, 5/24, Bosnian; 9/23 with
  2/25, Croatian) use the words and value keys of the KS, ŽZH and Kanton 10 pay laws (MH-881, MH-869, MH-885) for the same rules. The officials are
  one group each: BPK `elected official (…); holder of an executive function (…); adviser (…); appointed person (…); cantonal attorney and
  deputy attorney (…)`, ŽP `elected officials with rights from employment, holders of executive functions, advisers, cantonal and municipal
  attorneys and their deputies (…)`; both `civil servant or employee (državni službenik i namještenik)`. Bodies: `Assembly's Commission for Budget, Finance and
  Administrative Affairs (Komisija …)` (BPK), `Assembly's Committee for Elections and Appointments (Povjerenstvo …)` (ŽP). A table is a
  norm for the lead-in and one `definition` per row (`pay_grade`, `coefficient`); penal items are prohibitions with `fine_min_km` / `fine_max_km`;
  a sentence that gives the decision to two bodies (ŽP čl. 9 st. (6), (7), 9a) is one `competence` each. 'No payment for days of absence' is a prohibition on
  the `payer of the allowance (the text names no actor)`. Provisions the amending laws wrote carry 'inserted by / as replaced by / as amended by
  <issue> (in force …)'; 5/24 also 'applied from 1. 1. 2025'. Further value keys: `ticket_percent`, `certificate_age_months_max`,
  `service_before`, `ceases_on`.

- Kanton Sarajevo pay laws (MH-881, the Zakon o plaćama i naknadama u organima vlasti Kantona Sarajevo 5/19 with 40/22, 6/25, and
  čl. 84–96 of the old police law 25/06, 4/08; Bosnian) use the MH-822 addressees and the value keys of the police pay laws
  (MH-737, MH-750). Further addressees: `elected official (izabrani dužnosnik); executive office-holder (nosilac izvršne funkcije);
  appointed person (imenovano lice); cantonal attorney and deputy (pravobranilac i zamjenik pravobranioca)` as one group (čl. 7 to
  16), `Assembly's Commission for Elections, Appointments and Administrative Affairs (Komisija)`, `Ministry of Finance
  (Ministarstvo finansija Kantona)`. The coefficient tables (čl. 9, 18, 19) are one `definition` norm per row, `pay_grade` and
  `coefficient`, after a norm for the lead-in. Every norm of the old police law carries the condition 'kept in force by … 38/18
  čl. 133 st. (2) …'. Further value keys: `salary_bases_max` (multiples of the base of čl. 5), `reduction_percent`,
  `reference_months` (the months averaged), `salary_percent`, `period_months_max`, `allowance_percent_min`.

- Kanton Sarajevo collective agreement for the police (MH-1053, 13/26, applied 1. 1. 2026 to 31. 12. 2027; Bosnian): a collective
  agreement has rank `bylaw`, as the schema has none for it. The value keys of the police pay laws (MH-737, MH-750) and of the labour
  laws. Addressees: `employer (poslodavac; Vlada Kantona)` where the text says 'poslodavac' or names nobody and the duty is the
  employer's, `Ministry or Police Administration (Ministarstvo, odnosno Uprava policije)`, `worker (uposlenik)` and `police officer
  (policijski službenik)` as each article says (čl. 8 b and d make the second a part of the first), `Police Union (Sindikat
  policije)`, `parties to the agreement (ugovorne strane)`, `union activist (sindikalni aktivista)`. A right is a `permission` of its
  holder. The table of čl. 29 is one `definition` per row (`pay_grade`, `coefficient`) after a norm for the lead-in. Further value keys:
  `counted_months` (čl. 11 st. (3): 12 months counted as 16), `percent_max_of_average_net_salary`, `hours_per_shift`,
  `break_minutes`, `members_above`, `members_max`, `applies_until`, `months_max`.
- Tuzlanski kanton pay law of the authorities (MH-980, the Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona 2/25;
  Croatian) uses the MH-881 (KS) addressees and value keys above, terms in the act's words. The group of Chapter II (čl. 7, 11 to 19) is
  `elected official (izabrani dužnosnik, poslanik) performing the duty professionally; executive office-holder (nositelj izvršne
  funkcije); adviser to an office-holder (savjetnik); appointed person (imenovana osoba); cantonal attorney and deputy (…)`, with the
  condition "an elected official performs the duty professionally". Further addressees: `Assembly's Administrative Commission
  (Administrativna komisija …)`, `member of an Assembly working body from outside the Assembly (izvanskupštinski član radnog tijela)`,
  `member of the Independent Board (član Neovisnog odbora)`, `member of the Assembly's Collegium (član Kolegija …)`, `prime minister
  of the Canton (premijer Kantona)`, `authority paying the salaries (organ vlasti)` for duties towards both groups. The tables (čl. 9,
  22, 23) are one `definition` norm per row after a norm for the lead-in. Further value keys: `salary_bases` (an exact multiple of the
  'utvrđeni obračun' of čl. 5 st. (1), čl. 8; `corpus/notes/canton-tuzlanski.md`), `applies_from_date`. Severance on retirement carries
  both alternatives, `average_net_salaries` and `severance_months`.

- Kanton 10 / Hercegbosanska županija internal affairs laws (MH-233, the Zakon o unutarnjim poslovima Kantona 10 and the
  Zakon o policijskim službenicima Kantona 10, both Narodne novine Hercegbosanske županije 11/23 as published; Croatian) use
  the MH-152 addressees with the acts' terms: `ministry (Ministarstvo unutarnjih poslova Kantona 10)`, `minister (ministar
  unutarnjih poslova)`, `Police Administration (Uprava policije)` in the interior law and `police body (policijsko tijelo:
  Uprava policije)` in the police law, `police commissioner (policijski komesar)` (never renamed director), `government (Vlada
  Hercegbosanske županije)` (the police law's 'Vlada Županije'), `Assembly (Skupština Hercegbosanske županije)`, `Commission
  for Election and Appointments of the Assembly (Povjerenstvo za izbor i imenovanja)`, `Independent Board (Neovisni odbor za
  izbor i reviziju)` and `member of the Independent Board`, `candidate for police commissioner`, `Public Complaints Office
  (Ured za pritužbe javnosti)` and `member of the Public Complaints Office (član Ureda)`, `Police Board (policijski odbor)`,
  `selection commission (Povjerenstvo za izbor)`, `promotion commission (povjerenstvo za promicanje)`, `disciplinary
  commission (stegovno povjerenstvo)`, `disciplinary prosecutor (stegovni tužitelj)`, `internal control unit (ustrojbena
  jedinica nadležna za unutarnju kontrolu)`, `police officer (policijski službenik)` with the MH-152 groups, `cadet (kadet)`,
  `candidate (kandidat)`, `civil servant (državni službenik)`, `employee (namještenik)`, `worker (zaposlenik)`. Lists whose
  labels run into two letters (interior law čl. 12; police law čl. 40 st. (1), čl. 109), print a wrong or repeated label (interior
  law čl. 37, 59; police law čl. 60 st. (4)), print two items on one line (police law čl. 92 st. (1), čl. 126 st. (2)) or use
  dashes (police law čl. 102, 129–131) have no `tač.` form: one norm per item on the paragraph or article, the item named in
  `action`. Paragraphs whose printed number is misprinted ('(l)', '(.2)', '(5 )'; `corpus/notes/canton-10.md`) are cited on
  the article with a quote from them. The tables (police law čl. 101 st. (2), leave days by years of service; čl. 114 st.
  (3), fines by points), printed as one run of cells, are one norm per row with the MH-152 and TK value keys. Quotes copy the
  page's slips as printed. Passive provisions name the body that acts with the condition "the text names no actor".
  Further value keys: `reports_per_year`, `reports_per_quarter_min`, `absence_days_min`, `allowance_percent`,
  `paid_leave_days_max`, `unpaid_leave_days_max`, `day` / `month` (Dan policije).

- Kanton 10 / Hercegbosanska županija police salaries law (MH-828, the Zakon o plaćama i naknadama policijskih službenika
  Kantona 10, 8/22 with 1/24; Croatian) uses the MH-750 (ZDK) and MH-797 (ŽZH) words and value keys for the same rules and the
  MH-233 addressees: `minister (ministar unutarnjih poslova)` (who decides on pay), `ministry (Ministarstvo unutarnjih poslova
  Kantona 10)` (the payer), `government (Vlada Hercegbosanske županije)`, `government and union (Vlada i Sindikat)`, `head of
  internal affairs body (minister or police commissioner)` (čl. 33, the penal items: prohibitions with `fine_min_km` /
  `fine_max_km`). The table of čl. 9 is one norm per row (`pay_grade`, `coefficient`). Paragraphs printed '(l)' or '(4 )' and the
  second '(5)' of čl. 20 are cited on the article. Provisions 1/24 wrote carry 'as replaced / amended / inserted by 1/24 (in
  force 31. 1. 2024)'. Further value keys: `service_years_below`, `severance_months_per_year`, `disability_percent_min`,
  `half_per_diem_hours_min` / `_max`, `reduction_percent`.

- The FBiH police officers law (MH-977, the Zakon o policijskim službenicima Federacije BiH 27/05 with 70/08, 44/11, 13/18) uses the
  addressees and value keys of the cantonal police laws for the same rules (MH-179, MH-197). Items '1.' have no `tač.` form: the norm is on the
  paragraph with '(item n)' in `action`; items 'a)' have `tač.` norms; the tables (čl. 101 st. 2, 112 st. 3) are one norm per row. Provisions the
  amending laws wrote carry 'as amended / inserted / replaced by 70/08 (…)' and 'renumbered from … by 70/08'.

- Srednjobosanski kanton police salaries law (MH-977, the Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona,
  11/11 with 5/14, 6/19, 8/26; Bosnian) uses the MH-750 (ZDK) words and value keys for the same rules and the MH-197 bodies: `minister
  (ministar unutrašnjih poslova)` (who decides on pay), `ministry (Ministarstvo unutrašnjih poslova Srednjobosanskog kantona)` (the payer),
  `government (Vlada Kantona)`. The table of čl. 9 is one norm per row. The second (1), (2) and the (3) of čl. 20 are cited on the
  article. Further value keys: `average_salaries`, `child_age_years_max`, `working_time_fraction`, `increase_percent_min` / `_max`.

- Hercegovačko-neretvanski kanton / Hercegovačko-neretvanska županija police officials law (MH-785, the Zakon o policijskim službenicima
  9/07 with 9/12, 7/19, 5/22, 12/22, 5/23, 12/25; Croatian edition) uses the MH-152 addressees with the act's terms: `ministry
  (Ministarstvo unutarnjih poslova Hercegovačko-neretvanske županije)`, `minister (ministar unutarnjih poslova)`, `police body
  (policijski organ: Uprava policije)`, `police commissioner (policijski komesar)` (never renamed director), `deputy police
  commissioner (zamjenik policijskog komesara)` (since 12/22; a rule on both names both, separated by ';'), `competent body that
  appoints the police commissioner and the deputy (mjerodavni organ …)`, `government (Vlada Županije)`, `Police Board (policijski
  odbor)`, `selection commission (povjerenstvo za izbor)`, `promotion commission (povjerenstvo za promicanje)`, `commission for the
  extraordinary award of ranks (Povjerenstvo za izvanrednu dodjelu činova)`, `disciplinary commission (disciplinsko povjerenstvo)`,
  `disciplinary prosecutor (disciplinski tužitelj)`, `internal control unit (ustrojbena jedinica mjerodavna za unutarnju kontrolu)`
  (čl. 32 names the unit 'mjerodavna za kontrolu zakonitosti': named so in `action`), `HR unit (ustrojbena jedinica zadužena za
  kadrovska pitanja)`, `police station (nadležna policijska stanica)` (čl. 47), `Police Union (Sindikat policije)`, `police officer
  (policijski službenik)` with the MH-152 groups, `cadet (kadet)`, `candidate (kandidat)`. Lists printed '1.' (čl. 10, 11, 16, 17, 21,
  22, 29, 34, 42, 69, 73, 75, 76, 81, 82, 86, 105–108, 127) and indents (čl. 45, 48, 102, 107 st. (2), 131–133, 135) have no `tač.` form:
  one norm per item on the paragraph, the item named in `action` ('(item 4) …', '(indent 2) …'); items 'a)' have `tač.` norms. The
  unnumbered paragraphs of čl. 47 and 61 and the second paragraph '(2)' of čl. 102 are cited on the article with a quote; the second
  item 'a)' of čl. 98 st. (2) is a norm on the paragraph. The tables (čl. 101 st. (2), leave days by years of service; čl. 112 st.
  (3), fines by points) are one norm per row with the MH-152 and TK value keys. Provisions the amending laws wrote carry 'inserted by'
  / 'replaced by' / 'as amended by' / 'renumbered from … by' / 'relettered from … by' with the gazette number and the day of entry
  into force (9/12: 8. 11. 2012; 7/19: 5. 11. 2019; 5/22: 2. 7. 2022; 12/22: 30. 12. 2022; 5/23: 18. 5. 2023; 12/25: 14. 8. 2025).
  Passive provisions name the body that acts with the condition "the text names no actor". Further value keys: `deadline_days_min`
  (čl. 51 st. (1), 'najmanje 30 dana poslije': a minimum wait), `terms_max` (čl. 61a st. (3)).
- Kanton 10 / Hercegbosanska županija budget users' pay law (MH-885, the Zakon o plaćama i naknadama korisnika Proračuna
  Hercegbosanske županije 8/22 with 9/22, 1/24; Croatian) uses the MH-869 (ŽZH) words and value keys for the same rules and the
  MH-828 bodies: `civil servant, employee or worker (državni službenik, namještenik i zaposlenik)`, `elected officials, holders of
  executive functions, advisers, attorney and deputy attorney (korisnici proračuna iz članka 10.)`, `member of the Assembly
  (Zastupnik)`, `employee of a primary or secondary school (uposlenik u osnovnim i srednjim školama)`, `Administrative-Legal
  Committee of the Assembly`, `local self-government unit (jedinica lokalne samouprave)` and its `representative body`. The tables
  (čl. 10, 21, 22, 23, 46, 47) are one norm per row (`pay_grade`, `coefficient`); the dash lists (čl. 40, 59, 60) one norm per
  indent, the indent named in `action`; penal items are prohibitions with `fine_min_km` / `fine_max_km`. čl. 36's first
  paragraph, printed '(1.)', is cited on the article; item f) of čl. 64, printed 't)' in the line of e), is a further norm on e).
  Provisions 1/24 wrote carry 'as replaced / inserted by 1/24 (in force 31. 1. 2024)' or 'renumbered from … by 1/24'. Further
  value keys: `amount_km_max`, `distance_km_above`, `period_years_max`, `times_per_month_max`, `leave_days_max`,
  `leave_working_days_max`, `travel_hours_above`, `hours_per_daily_allowance`, `severance_months_min`, `service_years`,
  `allowance_percent_min`.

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

- Hercegovačko-neretvanski kanton Constitution and Zakon o Vladi (MH-1326; Bosnian) follow the ŽZH constitution (MH-1066) with the canton's
  own terms: `canton (Kanton)`, `Assembly (Skupština Kantona)`, `government (Vlada Kantona)`, `prime minister of the canton (predsjednik
  Vlade)`, `governor (guverner Kantona)`, `deputy governor (zamjenik guvernera Kantona)`, `deputy in the Assembly (poslanik)`, `municipal
  mayor (općinski načelnik)`, `secretary of the government (sekretar Vlade)`, `Grad Mostar`, `decree with the force of law` (uredba sa
  zakonskom snagom) against `decree` (uredba). The amendment is a condition ('as replaced by Amendment II (4/00)'); a lead-in and each lettered
  item have a norm; dashed items are further norms on the article. The points of Amendment VIII are `čl. V.A tač. 1` to `8`. The paragraph
  5/09 added to čl. 3 of the law is printed without a number: its norm stands on `čl. 3`. Value keys: `count`, `count_max`, `term_years`,
  `consecutive_terms_max`, `deadline_days`, `deadline_days_min`, `period_months_min`, `age_years_max`, `percent_max`.
