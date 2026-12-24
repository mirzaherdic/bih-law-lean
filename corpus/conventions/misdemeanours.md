# Norm conventions: misdemeanour law

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Misdemeanour law (MH-939, the FBiH Zakon o prekršajima) uses these addressees: `body that lays down misdemeanours (organ ovlašten za
  donošenje propisa o prekršajima)`, `court (sud)` (the municipal court, čl. 3), `second-instance court (drugostepeni sud)` (the cantonal
  court), `authorized body (ovlašteni organ)` (police, inspection or another body with public powers), `court or authorized body (…)`,
  `defendant (okrivljeni)`, `punished person (kažnjenik)`, `injured party (oštećeni)`, `appellant (žalitelj)`, `applicant for
  proceedings`, `party to the proceedings (defendant or authorized body)`, `person punished without justification (neopravdano kažnjena
  osoba)`, `this Law` for definitions, grounds and consequences.
- **Limits on fines are norms for the body that lays them down, not for the offender.** One norm per kind of offender, named in `action`:
  a lowest fine is a `prohibition` with `fine_min_km`, a highest fine a `permission` with `fine_max_km`; the condition says whether a law
  or a decree or decision lays the misdemeanour down. A fine that is only a condition (reprimand, discontinuance, limitation, panel of
  the court) has the same keys (`fine_max_km`, or `fine_over_km` for 'more than') on the court's norm: read `addressee` and `action`
  before comparing amounts.
- Other value keys: `limitation_years`, `ban_min_days`, `ban_min_months`, `ban_max_months`, `ban_max_years`, `detention_days_max`,
  `discount_percent`, `hours_min`, `hours_max`, `hours_per_day_max`, `age_min`, `age_under`, `copies_min`.
