# Norm conventions: elections

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- By-laws of the Central Election Commission on voting, counting and complaints (MH-2919) use these addressees: `Central Election Commission of BiH`,
  `municipal election commission` (općinska, gradska izborna komisija and the Election Commission of the Brčko District, as in the norms of the election law),
  `polling station committee` (birački odbor), `president of the polling station committee`, `president and members of the polling station committee`,
  `member of the polling station committee in charge of …` (identification, issuing ballots, the ballot box, the scanner, order), `supplier` and `operator`
  (of the election technologies), `Main Counting Centre`, `counting team`. The minutes of the committee are 'minutes (ZARBO)'.
- A rulebook that sets out the same procedure twice, for polling stations with and without election technologies: each norm carries the condition that
  says which part applies, and parallel articles have the same wording, so that a search can pair them. Without the condition the two parts look like
  duplicates or conflicts.
- Value keys: `deadline_hour` (a clock hour by which something is done: 17, 19, 22, 24), `closing_hour` (end of voting), `deadline_hours_before` and
  `deadline_days_before` (counted back), `share_over_percent` (more than), `share_max_percent` (at most), `count_per_group`, `count_per_pack`,
  `remainder_threshold`, `rounding_unit`. A clock hour is never a `deadline_hours` value.
- Passive rules on packing and delivering election material go to the body that the same act makes provide it.
- A list of grounds for an invalid ballot, or of definitions, has one norm per point, as further norms on the article (`.2`, `.3`, …).
