# Norm conventions: communications (telecommunications and broadcasting)

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Communications laws (MH-1659, the state Zakon o komunikacijama 31/03 to 98/12) use these addressees, each with the act's own term in parentheses:
  `Agency` (the regulator), `Council of the Agency`, `member of the Council of the Agency`, `director general`, `Council of Ministers`,
  `Parliamentary Assembly`, `telecommunications operator`, `telecommunications operator with significant market power`, `public telecommunications
  network operator`, `broadcaster`, `licence holder`, `user`, `subscriber`, `applicant`, `radio and telecommunications terminal equipment` (for its
  technical requirements). A need for a licence or approval ("potrebna je dozvola", "podliježe odobrenju") is an `obligation` of `any person`.
- Enforcement measures of the regulator (MH-1659): one `competence` per measure, the limit in `values` (`fine_max_km`, `period_months_max`); where the
  item also says which breach is fined, one more `prohibition` on `any person` with the same limit. No minimum is recorded where the text gives none.
- Value keys of communications laws (MH-1659), besides deadlines and fines: `deadline_weeks`, `deadline_weeks_min`, `deadline_weeks_max` (weeks as
  printed; compare with days only after converting them), `negotiation_weeks` (time to agree before a party may go to the regulator), `term_years`,
  `reappointments_max`, `quorum_min` (members present), `missed_meetings_min`, `notice_months_min`, `times_per_year`, `times_per_year_min`.
