# Norm conventions: environment

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Environmental protection laws (MH-1629, the FBiH Zakon o zaštiti okoliša 15/21) use these addressees, with the act's own term in parentheses:
  `operator`, `operator of a plant, installation or warehouse that may cause major accidents`, `operator performing an activity dangerous to the
  environment`, `user of the environment` (korisnik okoliša, also for a passive duty of whoever uses it), `polluter`, `investor`, `applicant`
  (podnosilac zahtjeva, for an impact assessment or a permit), `applicant for environmental information`, `maker of the Study` (nosilac izrade Studije),
  `body preparing the strategy, plan or programme`, `public` (javnost), `interested party` (zainteresovana strana), `interested body`, `expert commission`,
  `Federal Ministry`, `cantonal ministry`, `Federal or cantonal ministry` (each for its own procedures), `competent ministry` (whichever is competent
  for the permit), `Federal Minister` (bylaws), `inspector`, `inspection body`; in the penal provisions `legal person`, `responsible person`,
  `natural person`, `natural person running a craft`. The general words of the README stay (`any person`, `party`, `authority`, `competent authority`).
- Value keys besides deadlines and fines (MH-1629): `permit_years` (how long a permit runs, or how often it is renewed), `threshold_percent_min_exclusive`
  (a change of more than that share of the original values), `inactivity_years_min_exclusive`, `interval_years`, `interval_years_max`,
  `interval_months_max` (between two inspections or revisions), `notice_days_min`, `deadline_days_before` and `deadline_months_before` (counted backwards,
  `deadline_from` begins with "before"), `deadline_months_min` (no earlier than), `period_years_min`, `free_pages`, `limitation_years`.
- Lists (MH-1629): duties, powers and offences one norm per item; the content of an act, request, permit, report or plan, the aims and scope of the law,
  and grounds that only together make one rule, one norm on the paragraph whose `action` or `conditions` names every item, with a `covered` record. A
  list of definitions printed with dashes gives one norm per term.
- Penal provisions (MH-1629): one `prohibition` per item with the fine of the lead-in; the provision in brackets after the offence goes into `refs` as
  printed, also where it seems to name the wrong one (say so in the leads, not in the norm).
