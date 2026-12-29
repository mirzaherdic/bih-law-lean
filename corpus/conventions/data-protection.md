# Norm conventions: protection of personal data

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Data protection laws (MH-1424, MH-106; the state Zakon o zaštiti ličnih podataka 12/25). Addressees: `controller (kontrolor podataka)`, `processor (obrađivač)`, `controller (kontrolor podataka) or processor (obrađivač)`,
  `data subject (nosilac podataka)`, `competent authority (nadležni organ)` for Part Three (police, prosecution, enforcement of sanctions; not the README's authority conducting a procedure), `Agency for the protection of personal data`,
  `data protection officer (…)`, `certification body (…)`, `legislators` where a law or special regulation must or may prescribe something.
- A ground of processing or of a transfer abroad is a `permission` per item; the rule that there must be one is a `prohibition` whose condition starts with 'unless'. A right of the data subject is a `permission`, the matching duty an
  `obligation` of the controller. A case in which a duty falls away is a `definition` of `this Law`. A task or power of the Agency is a `competence` per item, an `obligation` where the law sets it a deadline or a fixed duty.
- A list of contents (what a notice, record, contract or assessment must hold) is one norm whose `action` names every item, with a `covered` record; conditions, grounds, powers and fines are one norm per item.
- Values: `deadline_days`, `deadline_hours` (72 for a breach), `extension_days`, `silence_days` (after which the data subject may sue), `fine_max_turnover_percent` (the share of worldwide turnover that replaces `fine_max_km` when higher),
  `fine_employee_min_km` / `fine_employee_max_km` beside the responsible person's `fine_min_km` / `fine_max_km`.
- Laws and decrees on the property of officials (MH-2977; Tuzlanski kanton 22/21, 7/22). Addressees: `holder of a public function (nosilac javne funkcije)`, `Anti-corruption Office of Tuzlanski kanton (… Ured)`, `institution in which the public function is
  held (institucija)`, `declaration form (obrazac prijave)`, `Register (…)`, and inside the Office `secretary`, `data-entry operator` and `authorised official`.
  - Here each item of the lists of what is declared, what the form holds and what the Register holds is a norm of its own (the exception to the rule on lists of contents above): the thresholds and the personal number differ
    from item to item and between law, form and decree. The duty to declare is the holder's, the contents of the form and the Register are an `obligation` of the form or the Register. A field that is not published is a second norm, a `prohibition` of the Office.
  - Values: `threshold_km` (above that value), `amount_km_max` (up to it), `retention_years` / `deletion_years` with `retention_from`, `period_from` / `period_to` as month and day, `extension_days` (the additional time the Office sets).
- Decrees on video surveillance and guards in schools (MH-2977; Tuzlanski kanton 15/23): `school (…)` is the addressee of the duties of protection the text states without one, which `conditions` says; `agency for the protection of people and property`, `guard-entrance
  controller (čuvar-kontrolor ulaza)`. Values: `retention_days`, `count_per_year_min` (servicing), `resolution_tvl_min`, `pixels_per_metre_min`, `duration_minutes_min`.
