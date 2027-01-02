# Norm conventions: pension and disability insurance

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"), moved here unchanged by
MH-638. Read it, after the README, to extract norms from acts of this kind; notes on single acts are in
`corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Pension and disability insurance laws (MH-131) use these addressees where they fit: `insured person` (osiguranik;
  the category the act names follows: `insured person (employee; osiguranik zaposlenik / osiguranik radnik)`, `insured
  person (self-employed)`, `insured person (farmer)`, `insured person (religious official)`, `insured person (voluntary
  insurance)`), `beneficiary` (korisnik prava; `beneficiary (pensioner; korisnik penzije)` where the text names a
  pension), `family member` (član porodice; `family member (surviving spouse)`, `family member (child)` where the text
  singles one out), `contribution payer` (obveznik doprinosa / obveznik obračunavanja i uplate doprinosa), `employer`
  (poslodavac), `pension insurer` with its name (Federalni zavod za penzijsko i invalidsko osiguranje, "nosilac
  osiguranja"; Fond za penzijsko i invalidsko osiguranje Republike Srpske, "Fond"), `pension insurer (its organ)` where
  the text names one: `pension insurer (director)`, `pension insurer (governing board; upravni odbor)`, `pension insurer
  (supervisory board)`; `medical assessment body` (Institut za medicinsko vještačenje zdravstvenog stanja, FBiH; organ
  vještačenja Fonda, RS), `tax authority` with its name (Porezna uprava FBiH, Poreska uprava RS), `ministry` with its name
  (Federalno ministarstvo rada i socijalne politike, Ministarstvo rada i boračko-invalidske zaštite RS, the ministries of
  finance), `minister`, `government` (Vlada FBiH / RS), `Parliament` (Parlament FBiH, Narodna skupština RS), `court`,
  `inspector`, `responsible person`, `any person`. Value keys besides deadlines and fines: `age_years` / `age_years_min` /
  `age_years_max`, `insurance_period_years_min` (staž osiguranja), `pension_service_years_min` (penzijski staž),
  `insurance_period_months_min`, `period_years` / `period_months` / `period_days`, `percent` / `percent_min` /
  `percent_max` (a share of a base, a degree of disability, an increase of service), `rate_percent` (a contribution
  rate), `points` (bodovi) and `coefficient` (a personal or general coefficient, a value of a point), `amount_km` /
  `amount_km_min` / `amount_km_max`, `count`, `count_max`, `applies_from` / `applies_until` (ISO dates), `deadline_date`;
  a schedule (age and service by year, the reduction of the pensionable age, the share of the base per degree of
  disability) is one norm per row, the row's year or class last in the key (`age_years_min_2026`, `age_months_min_2014`: the
  age in whole months, so rows with extra months compare; `percent_degree_3`). Further keys: `pension_service_years_below`
  (an exclusive upper bound, "manje od"), `period_from` / `period_until` (ISO dates of a period counted, e.g. the war
  service of 18. 9. 1991 to 23. 12. 1995), `cutoff_date`, `retroactive_period_months` ("za tri mjeseca unazad"),
  `multiplier` (service counted double), `coefficient_min` / `coefficient_max`, `points_per_year` and the like. Penal provisions follow
  MH-119; a provision applying only during a transitional period carries the period as a condition; a provision a
  Constitutional Court decision annulled (RS čl. 95, 166, and parts of čl. 141 and 164) is extracted from the text that
  stands, with a condition naming the decision where a part was annulled.

- Pension and disability insurance bylaws (MH-132: the four RS bylaws in `corpus/`; no FBiH one is ingested) use the
  MH-131 addressees and the bylaw conventions of MH-70, MH-76, MH-113 and MH-126. The Uredba o medicinskom vještačenju
  names the Fund's organs: `medical assessment body (first instance; organ vještačenja u prvom stepenu)`, `(second
  instance; …)`, `(expert at first instance; vještak u prvostepenom postupku)`, `(expert at second instance; …)`, `(review
  body; organ za reviziju)`, `(review experts; …)`, `(head; rukovodilac organa vještačenja)`, `(expert who gave the finding;
  …)`; `pension insurer (deciding body at first instance; organ rješavanja u prvom stepenu)`, `(… second instance …)`,
  `pension insurer (director; direktor Fonda)`, `pension insurer (extraordinary control commission; …)`; and `family doctor
  (doktor porodične medicine)`, `health institution (zdravstvena ustanova)`, `applicant (podnosilac zahtjeva)`. The
  rulebook on increased-duration jobs adds `commission (Komisija za utvrđivanje radnih mjesta …)`, `authorised organisation
  (ovlašćena organizacija)` and `labour inspector`, `trade union`, `worker` as in MH-69; the two lists' 'иновира се' names
  the minister with a condition that the text names no actor. The forms (Прилог 1) and lists (Прилог 2, the lists of
  diseases and impairments, the Methodology) are not ingested: norms pointing to them carry "the annex (…) is not
  ingested", and the lists' norms carry the doubt of the 103/25 amendments whose text was not found. The contents of a
  form or record are one norm on the paragraph (`covered` records where the items are Cyrillic letters); a
  'Подносилац захтјева из члана 3. став 2.' that fits only the employer is kept with a condition saying so. Further
  value keys: `work_experience_years_min`, `age_years_below` (an exclusive bound, 'испод 50 година'),
  `months_effective` / `months_credited_min` / `months_credited_max` (12 months counted as 13 to 18),
  `document_age_months_max`, `count_min`.

- Laws on the pensions of members of the armed forces (MH-3243, FBiH 81/23 and 25/22): the beneficiary is `beneficiary (military insured person; vojni osiguranik)` in 81/23 and `beneficiary (professional military person; profesionalno vojno lice)` in 25/22.
  An increase of the pension is a `permission` of the beneficiary with `increase_percent` (29) where the law prints a percentage and `payment_coefficient` (1.29) where it prints a coefficient. A law found unconstitutional as a whole keeps its norms for earlier
  facts, and the first condition of every norm says that it is earlier law only and names the judgment.

- Voluntary pension fund laws (MH-3244, FBiH 104/16) use the securities market addressees of MH-2067 (`corpus/conventions/contracts.md`) and `management company (društvo za upravljanje)`, `voluntary pension fund (dobrovoljni penzijski fond)`,
  `open voluntary pension fund (otvoreni fond)`, `closed voluntary pension fund (zatvoreni fond)`, `fund member (član fonda)`, `contribution payer (obveznik uplate)`, `organiser of the pension programme (organizator penzijskog programa)`,
  `founder of the management company (osnivač)`, `intended acquirer (namjeravani stjecalac)`, `Insurance Supervision Agency of FBiH (Agencija za nadzor osiguranja)`, `external auditor (eksterni revizor)`, `insurance company`, `pension beneficiary`.
  An investment limit ('najviše N% … može biti uloženo') is a `prohibition` of the fund with `percent_max`, its exceptions in `conditions`; an asset the fund may hold is a `permission` with the item's requirements numbered in `conditions`.
  Rules on the contents of a contract, prospectus or rules of operation are one `obligation` per item. Further keys: `percent_above`, `percent_per_year_max`, `assets_km_above`, `circulation_min`, `retention_years_min`, `reports_per_year_min`.
