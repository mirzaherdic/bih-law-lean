# Norm conventions: criminal law

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index at the end of `corpus/README.md`).

- Criminal codes (MH-1292, the FBiH Krivični zakon) use these addressees: `court (sud)`, `perpetrator (učinitelj)`, `convicted person
  (osuđeni)`, `convicted minor (osuđeni maloljetnik)`, `injured party (oštećeni)`, `prosecutor (tužitelj)`, `legislator (organ ovlašten za
  propisivanje krivičnih djela)`, `prison administration (ustanova za izdržavanje kazne)`, `body keeping the criminal record (kaznena
  evidencija)`, `any authority applying a conviction` (whoever would draw a legal consequence from it: the text names no actor),
  `any person`, `this Law` for definitions, grounds, periods and effects.
- What the court may impose is a `permission`, what bounds the choice an `obligation` or `prohibition` for the court, never a duty of the
  offender. An offence of the special part is a `prohibition` for `any person` (or the kind of person it names) with its penalties as values.
- Limitation of prosecution is a `prohibition` for the prosecutor, of execution one for the court, one norm per band with `limitation_years`;
  the condition names the punishment. Deletion of a conviction (čl. 125) is a `definition` per band with `deletion_years`: it comes by force of law.
- Value keys: `prison_min_days`, `prison_min_years`, `prison_max_years` (a bound of the punishment), `prison_over_years`, `prison_under_years`,
  `daily_amounts_min`, `daily_amounts_max`, `fine_min_km`, `fine_max_km`, `probation_min_years`, `probation_max_years`, `ban_min_months`,
  `ban_min_years`, `ban_max_years`, `mitigated_min_years`, `mitigated_min_months`, `mitigated_min_days`, `age_min`, `age_over`, `age_under`. A
  `prison_…` value can be the punishment imposed, the one laid down or a condition: read `action` and `conditions` before comparing.
