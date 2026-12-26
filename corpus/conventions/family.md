# Norm conventions: family law

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Family law (MH-1251, the FBiH Porodični zakon) uses these addressees: `guardianship authority (organ starateljstva)`, `court`,
  `registrar (matičar)`, `parents`, `child`, `spouses (bračni partneri)`, `future spouses (budući bračni partneri)`, `extramarital partners`,
  `adoptive parents`, `adoptee (usvojenik)`, `guardian (staratelj)`, `person authorised to mediate (osoba ovlašćena za posredovanje)`,
  `maintenance debtor (obveznik izdržavanja)`, `Federal Minister of Labour and Social Policy (…)`, and `this Law` for definitions, grounds,
  parties to a procedure and legal effects. Several addressees of one norm are joined by "; ".
- An action (tužba) a person may bring is a `permission` of that person; its time limit is a separate `obligation` or `permission` with
  `deadline_years` / `deadline_months` and `deadline_from` (the event it runs from), and `child_age_max` where the child's age ends it.
- An impediment ('ne može sklopiti brak', 'ne može se usvojiti') is a `prohibition`; the court's power to lift it is a `permission` of the court.
- The surname options of future spouses are one `permission` per item of the list (čl. 31).
- Other value keys: `age_years_min`, `age_under`, `age_over`, `age_max`, `age_difference_min`, `age_difference_max`, `kinship_degree_max`,
  `period_days`, `period_months`, `period_months_min`, `period_months_max`, `period_years`, `period_years_max`, `waiting_months`, `waiting_days`,
  `fine_min_km`, `fine_max_km`.
- The family codes of RS and Brčko (MH-2319) use the same addressees with both words for spouses, `spouses (bračni partneri / supružnici)`, and `Minister of Health and Social Welfare (…)`,
  `Ministry of Health and Social Welfare (…)`, `mayor (…) or delegated councillor (…)`, `notary (notar)`, `Police of the Brčko District (…)`. They are written in
  `scripts/corpus/family_norms_<rs|brcko>.txt` and built by `family_norms.py`. An authority's competence to decide is a `competence`; a revision that is
  always allowed is a `permission` of the parties. Other value keys: `deadline_years_max` (the outer limit), `child_age_months_min`, `document_age_days_max`,
  `share_of_average_net_salary_min`, `share_of_debtor_income_max`.
- Foster care law (MH-1548, the FBiH Zakon o hraniteljstvu) uses `centre for social work (centar)`, `foster carer (hranitelj)`, `potential foster carer (…)`,
  `person who wants to be a foster carer`, `applicant for foster care`, `foster family (…)`, `kinship foster carer (…)`, `single foster carer (hranitelj samac)`, `person in foster care (hranjenik)`,
  `individual plan manager (…)`, `cantonal ministry competent for social protection (…)`. A limit on the number of persons placed is a `prohibition` with `count_max`, its exception a
  `permission`; a right is one `permission` per item; a list that only names contents (a contract, training fields) is one norm with a `covered` record. Fined acts are `prohibition` with the fine.
  Other value keys: `percent_min` (of the average net pay of the previous year), `percent_increase` (per further person), `child_age_max`, `child_age_under`, `visits_per_week_min_first_month`, `interval_months_max`,
  `trainings_per_year_min`, `reports_per_year_min`, `notice_days_min`, `applies_after_months`.
- Foster care bylaws (MH-1568, 31/18 and 35/18) use the addressees of MH-1548. A condition of the dwelling is an `obligation` of the foster carer ('have a dwelling …'), a limit per room a `prohibition`. A record's content is one `obligation` of the
  Ministry with a `covered` record. Other value keys: `lease_years_min`, `fence_height_cm_min`, `bed_height_cm_min`, `meals_per_day_min`, `count_max_preschool`, `count_max_school_age`, `area_m2_per_child_min`, `cot_child_age_max`.
- Training programme of foster carers (MH-1573) uses the addressees of MH-1548 with `educator (edukator)`, `trainee (polaznik edukacije)`, `person supervising the training (lice za nadzor)`. Aims, modules and annexes are one norm per point with a `covered` record. Other value keys:
  `count_modules`, `unit_minutes`, `pause_days_min`, `period_days_max`, `attendance_percent_min`, `grade_under`, `trainings_per_year_min`, `applies_until` (a date).
