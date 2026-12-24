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
