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
- Una-Sana law and decree on the register of officials' property (MH-2975, the texts in force; written with the wording and value keys MH-2974 uses for the same acts of Kanton Sarajevo). Addressees: `holder of public office (nosilac javne funkcije)` and,
  where the text names both, `holder of public office (…) or managing civil servant (rukovodeći državni službenik)`; `person of čl. 1 (…)` where it says 'lica iz člana 1.'; `Office for the Fight against Corruption (Ured)`, `secretary of the Office`,
  `authorised person of the Office`, `data entry operator of the Office`, `body or institution where the office is held (…)`, `public bodies and legal persons holding relevant data (…)`, `close relative (bliski srodnik)`.
  - Each kind of property to declare and each entry of a form is an `obligation` of the declarant per item; an entry 'koji se ne objavljuje javno' is also a `prohibition` for the Office. An exemption from the declaration is a `definition` of `this Law`.
  - A fine is a `prohibition` per conduct with '(misdemeanour)' in `action`, the duty in `refs` and `fine_min_km` / `fine_max_km`; delay and failure to declare are separate norms.
  - Values: `retention_years` with `period_from`, `start_day` / `start_month` / `end_day` / `end_month` (yearly window), `amount_over_km` (worth more than), `amount_max_km` (up to), `share_min_percent`, `capital_share_over_percent`,
    `delay_months_max` / `delay_months_over` (what counts as delay or failure), `extension_days`, `average_wages_min`, `experience_years_min`, `count_min_per_year`, `deadline_working_days`; in the earlier versions (MH-2976) also `days_after_publication`, `deadline_month` / `deadline_year` (a task due by a named month), `width_mm` / `height_mm`.
  - The Tuzla norms (MH-2977, below) use other names for the same things; when comparing, read `amount_over_km` as their `threshold_km`, `amount_max_km` as `amount_km_max`, `period_from` beside `retention_years` as
    `retention_from`, `start_day` / `start_month` … as `period_from` / `period_to`, and `holder of public office` as `holder of a public function`.
- Zenica-Doboj and Posavina laws on officials' property and the Posavina decree on the register (MH-2979; written by `scripts/corpus/zdk_zp_officials_property_norms.py` with the wording, addressees and value keys of the Kanton Sarajevo norms, MH-2974, so that the cantons compare).
  Addressees: `holder of public office (nosilac javne funkcije)`, `Office for the Fight against Corruption (Ured)` with `head of the Office (ravnatelj Ureda)`, `authorised person of the Office (…)` and `data entry operator of the Office (…)`,
  `body or institution where the office is held (…)`, `authorised person of the institution (…)`, `public bodies and legal persons holding relevant data (…)`, `Register of data on property (Registar)`.
  Each item to declare, to state in the form or to keep in the Register is one `obligation`; a fined omission is a `prohibition` on the penal article, the duty in `refs`. A fine printed 'od 3.000,00 KM' with no upper amount (Zenica-Doboj čl. 24) is fixed: `fine_km`.
  Further values: `average_net_wage_percent_max` / `average_net_wage_percent_over` (gifts up to or above a share of the average net pay), `applies_from`, `count_per_year`.
- Laws and decrees on the property of officials (MH-2977; Tuzlanski kanton 22/21, 7/22). Addressees: `holder of a public function (nosilac javne funkcije)`, `Anti-corruption Office of Tuzlanski kanton (… Ured)`, `institution in which the public function is
  held (institucija)`, `declaration form (obrazac prijave)`, `Register (…)`, and inside the Office `secretary`, `data-entry operator` and `authorised official`.
  - Here each item of the lists of what is declared, what the form holds and what the Register holds is a norm of its own (the exception to the rule on lists of contents above): the thresholds and the personal number differ
    from item to item and between law, form and decree. The duty to declare is the holder's, the contents of the form and the Register are an `obligation` of the form or the Register. A field that is not published is a second norm, a `prohibition` of the Office.
  - Values: `threshold_km` (above that value), `amount_km_max` (up to it), `retention_years` / `deletion_years` with `retention_from`, `period_from` / `period_to` as month and day, `extension_days` (the additional time the Office sets).
- Decrees on video surveillance and guards in schools (MH-2977; Tuzlanski kanton 15/23): `school (…)` is the addressee of the duties of protection the text states without one, which `conditions` says; `agency for the protection of people and property`, `guard-entrance
  controller (čuvar-kontrolor ulaza)`. Values: `retention_days`, `count_per_year_min` (servicing), `resolution_tvl_min`, `pixels_per_metre_min`, `duration_minutes_min`.
