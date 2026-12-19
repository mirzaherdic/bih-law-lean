# Norm conventions: internal affairs and appointments

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"), moved here unchanged by
MH-638. Read it, after the README, to extract norms from acts of this kind; notes on single acts are in
`corpus/notes/` (index at the end of `corpus/README.md`).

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
