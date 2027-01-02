# Norm conventions: banking and AML

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"), moved here unchanged by
MH-638. Read it, after the README, to extract norms from acts of this kind; notes on single acts are in
`corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Banking and AML laws (MH-119) use these addressees where they fit: `bank` (banka), `bank (with its organ)` where the
  text names the organ that acts: `supervisory board` (nadzorni odbor), `management board` (uprava), `audit committee`
  (odbor za reviziju), `internal audit` (interna revizija), `compliance function` (funkcija kontrole usklađenosti),
  `risk management function`; `member of a bank's organ` (član nadzornog odbora / uprave), `founder` (osnivač),
  `shareholder`, `qualifying holder` (lice sa kvalifikovanim učešćem / vlasnik kvalifikovanog učešća), `acquirer` (sticalac),
  `branch of a foreign bank` (filijala strane banke), `foreign bank`, `representative office` (predstavništvo), `banking group`,
  `parent entity`, `client` (klijent / korisnik bankarskih usluga, the act's own term follows), `depositor` (deponent),
  `guarantor`, `external auditor` (društvo za reviziju / eksterni revizor), `banking agency` with its name (Agencija za
  bankarstvo FBiH, Agencija za bankarstvo RS; also `banking agency (FBiH or RS)` where a Brčko or state text names either),
  `Agency's management board` (Upravni odbor Agencije), `Agency's director` (direktor), `Agency employee`, `temporary
  administrator` (privremeni upravnik / privremeni upravnik banke), `special administrator`, `liquidator` (likvidacioni
  upravnik), `bankruptcy administrator` (stečajni upravnik), `Deposit Insurance Agency` (Agencija za osiguranje depozita BiH),
  `Central Bank of BiH` (Centralna banka BiH), `Governing Board` (Upravno vijeće Centralne banke), `Governor` (guverner),
  `Council of Ministers`, `Presidency of BiH`, `Parliamentary Assembly of BiH`, `Parliament of the FBiH`, `National Assembly
  of RS`, `government` (Vlada FBiH / RS / Brčko distrikta), `ministry (…)`, `court`, `ombudsman for banking` (ombudsmen za
  bankarski sistem); AML: `obliged entity` (obveznik), `obliged entity (bank)` and the like where the text names a category,
  `AML officer` (ovlašteno lice) and `deputy AML officer`, `FIU` (Finansijsko-obavještajno odjeljenje, FOO, of SIPA),
  `supervisory body` (nadzorni organ: the banking agencies, securities commissions, insurance agencies, tax authorities and
  the others the act lists; the body's name follows where the text names one), `customer` (stranka), `beneficial owner`
  (stvarni vlasnik), `politically exposed person`, `lawyer`, `notary`, `auditor`, `prosecutor`, `competent authority`,
  `responsible person`, `any person`. Value keys besides deadlines and fines: `capital_km_min` (a minimum capital),
  `amount_km` / `amount_km_min` / `amount_km_max`, `amount_eur` / `amount_eur_min`, `threshold_km` / `threshold_eur` (e.g. a
  cash transaction reported or a customer identified from that sum), `percent` / `percent_min` / `percent_max` (capital
  ratios, holding shares, exposure limits), `ratio_min`, `count` / `count_min` / `count_max` (e.g. board members),
  `period_years` / `period_years_min` / `period_years_max` (a term of office), `period_months`, `period_days`,
  `retention_years_min` / `retention_years` (records kept), `deadline_date`, `applies_from` (an ISO date), `age_years_min`,
  `work_experience_years_min` and `ects_credits_min` (a board member's or ombudsman's qualifications), `count_per_year_min` /
  `reports_per_year_min`, `notice_days_min` / `notice_months_max` and the like, `extension_months_max`, `fine_multiplier` (a
  repeated offence). List items labelled with two letters ("aa)", "fff)") or with đ, ž, lj have no `tač.` form: they are
  further norms on the paragraph (or article), the item named at the start of `action` ("(tač. aa) …").
  Penal provisions: one norm per listed conduct (modality `prohibition`), with the fine range of the legal person in
  `fine_min_km` / `fine_max_km`; the responsible person's (or natural person's) range is a further norm on the paragraph
  that names it. A provision that applies only during a transitional period carries that period as a condition.

- The Central Bank's decisions on payment systems and cash (MH-3412; written in `scripts/corpus/state_payment_systems_norms.txt`) add the addressees `payment system operator (operater platnog sistema)`, `payment system (platni sistem)` and `operating rules of a payment system (pravila rada)` for what a system or its rules must have,
  `payment system participant (učesnik)`, `payment service provider (pružalac platnih usluga)`, `payment institution or electronic money institution (…)`, and one participant per system: `IPS BiH participant (…)`, with its side or role in the brackets, `BPRV participant (učesnik)`, `giro clearing participant (učesnik u žirokliringu)`. The bank in the cash decisions is `bank`.
  The principles of oversight ('treba') are an `obligation` of `payment system` whose condition says that the text is a 'should'. A rule that the Central Bank is not liable is a `definition`. Keys: `deadline_hour_of_day` (a clock time, `HH:MM`), `value_date_working_days` (`_min`, `_max`; T+0 is 0), `deadline_seconds` and `period_seconds`
  (the time limits of Prilog 3), `notice_working_days` (`_min`), `notice_months_min`, `transactions_min` / `transactions_over`, `amount_km_max`. A deadline whose text names no event it runs from has a condition that says so.

- Banking and AML bylaws (MH-120) use the banking and AML addressees of MH-119 and the bylaw conventions of MH-70, MH-76
  and MH-113. A bank's organ, committee or function follows the word: `bank (risk committee)`, `bank (head of internal
  audit)`, `bank (general meeting; skupština)`, `bank employee (compliance function)`; likewise `obliged entity (senior
  management; najviše rukovodstvo)`, `member of a bank's organ (nomination committee)`. They add `Agency's director`,
  `Agency employee (ovlašteno lice)`, `applicant (podnosilac zahtjeva)`, `founder (applicant)`, `procurator (prokurista)`,
  `independent valuer` (procjenitelj), `issuer of covered bonds`, and for the NPO Uputstvo `non-profit organisation
  (neprofitna organizacija)`, `Standing Coordination Body (Stalni koordinacioni organ)`, `registration authority`, `ministry
  (Ministarstvo pravde BiH)`; scope and entry-into-force articles may name `this Decision` / `this Pravilnik`. A table that
  maps classes to numbers (risk weights by credit quality step, haircuts, conversion factors, minimum loss rates by days
  past due, the large-exposure charge factors) is one norm on the paragraph that carries it (or one per row group), the
  mapping written out in `action` and each number in `values` with the class last; formulas are one norm saying in words
  what is computed. Value keys besides MH-119's: `risk_weight_percent` (`_min`, `_cqs_1` … `_cqs_6`, and other classes),
  `conversion_factor_percent_<low|medium_low|medium|high>_risk`, `haircut_percent_…` (`haircut_percent_min_<collateral>` for
  the credit-risk floors), `ecl_percent` (`_min`, `_max`, `_min_stage_1`, `_min_dpd_<from>_<to>`), `factor_percent_excess_<from>_<to>`,
  `capital_charge_percent_days_<from>_<to>`, `pfe_factor_percent_…`, `specific_risk_percent_…`, `weight_percent_…` and
  `assumed_rate_change_percent_…` (market risk bands and zones), `ratio_percent_min`, `multiplier`, `days_past_due_min` /
  `days_past_due_max`, `count_per_year`, `count_per_month_min`, `count_per_year_max`, `period_days_max`, `period_months_max`,
  `recovery_period_months`. A provision an amending decision inserts or changes from a later date (RS 70/26 and 103/26 from
  31. 12. 2026) carries `applies_from` and a condition saying what applies until then; a changed number is the new one, the
  old one under `<key>_until_2026_12_30`. A reference that names no existing provision is quoted and cited as printed, with a condition
  "reference as printed: … (no such provision)". Paragraphs printed twice with one number (FBiH Odluka o superviziji čl. 24,
  Uputstvo čl. 19) are cited on the article, with a condition naming the printed paragraph. Two articles printed with one number (FBiH
  Odluka o … saglasnosti za izbor … članova nadzornog odbora i uprave banke 90/17: "Član 10." twice, MH-324) are two entries with that
  id, as the RS Zakon o srednjem obrazovanju does with čl. 173a; norms of the one without numbered paragraphs sit on `čl. N` with a
  condition naming it.

- The RS Banking Agency's acts on bank customers and the ombudsman (MH-3423) keep the client under the act's own term: `client (klijent)`, `client (korisnik)`. They add `financial service provider (davalac usluge)`, `party to the mediation
  (stranka u postupku posredovanja)` and `person heading the ombudsman (ombudsman)`, the person, beside `ombudsman for banking (Ombudsman za bankarski sistem)`, the unit. `provider_answer_days` is the time the provider had to answer
  before the user may turn to the ombudsman. The services of a list annexed as a table (`Prilog 1 tač. 1` to `tač. 10`) are definitions; a day of every year is `deadline_date` `MM-DD`.

- The RS Banking Agency's decisions on bank restructuring (MH-3414) add the addressees `bridge bank (banka za posebne namjene)`, `founder (osnivač) of a bridge bank`, `asset management company (društvo za upravljanje imovinom)`,
  `bidder (ponuđač)`, `counterparty (druga ugovorna strana)`, `bank or parent bank of a banking group (nadređena banka)` and, for what a plan, valuation or amount must contain or equals, the thing itself (`business reorganisation plan (…)`,
  `MREL (MREL zahtjev)`). A list of contents, criteria or excluded liabilities is one norm whose `action` names every item and whose `quote` holds the whole list; items that are conditions of eligibility, prohibitions or reporting dates have a norm each. `deadline_working_days`
  counts working days (radni dani), never converted to `deadline_days`; `document_age_months_max` is how old a submitted document may be. Words of a provision that name the wrong paragraph are a condition "reference as printed: …".

- The FBiH Banking Agency's acts on bank restructuring, part 1 (MH-3432: plans, resolvability, supervision, MREL) follow the RS decisions of MH-3414, so that norms compare: the same addressees (`business reorganisation plan (…)`, `MREL (MREL zahtjev)`, `management organs of the bank or
  appointed person(s) (…)`), one norm for a list of contents or criteria. They add `loss absorption amount (iznos za pokriće gubitka)`, `recapitalisation amount (iznos za dokapitalizaciju)`, `bank or parent bank of a banking group (nadređena banka)`, `Agency employee (ovlaštenik po zaposlenju)` for off-site and
  `Agency employee (authorised person; ovlašteno lice)` for on-site supervision, and `Agency's second-instance commission (Drugostepena komisija Agencije)`. `threshold_percent_over` is a share that must be exceeded; `reference_date` the day (`MM-DD`) the reported data show. A ceiling the Agency must keep ('ne može biti duži od 4 godine') is a prohibition with `period_years_max`.

- The Banking Agency's decision on exchange offices (MH-1877) adds the addressees `exchange dealer (mjenjač: bank or authorised exchange office)`, the decision's own term for both, and `authorised exchange office
  (ovlašteni mjenjač)` where the text names it alone. `notice_hours_min` is the notice a buyer gives. Items printed "1." or with dashes are further norms on the paragraph, or one norm listing them with a `coverage.jsonl` record.

- The Banking Agency's decisions on liquidity, interest rate and currency risk (FBiH, MH-3427) use MH-120's addressees: `bank`, `bank (supervisory board)`, `bank (management board)`, `bank (supervisory board and management board)`, `any person` for definitions; they add `parent bank of a banking group (nadređena banka)`. A composition or exposure limit is an
  `obligation` of the bank with `percent_min` / `percent_max` (`percent_min_level_1`, `percent_max_level_2b`, … where one point has two); a liquidity ratio is `ratio_percent_min`, the fall that triggers a notice `ratio_percent_max_exclusive`. What counts as level 1, 2a or 2b is a `definition`, its tests in `credit_quality_step_max`, `amount_eur_min`,
  `risk_weight_percent`, `asset_coverage_excess_percent_min`, `maturity_years_max`. 'Odmah' and 'bez odlaganja' are `deadline_days` 0. A provision that ceased while the act goes on has `applies_until`, its last day, and a condition naming what ended it.

- The Brčko laws on foreign exchange and payment transactions (MH-3430) use the foreign exchange addressees of MH-1869 (`corpus/notes/fbih--finance.md`) and, for payments, `bank (initial; inicijalna banka)`, `bank (destination; odredišna banka)`,
  `bank (receiving the payment order; banka primalac)`, `bank (sending; banka pošiljalac)`, `originator (nalogodavac)`, `sender (pošiljalac)`, `beneficiary (primalac)`, `third-party processor (procesor treća strana)`, `enterprise or entrepreneur (preduzeće, preduzetnik)`.
  `deadline_bank_days` counts bank days ('bankovni / bankarski dan'; 0 is the same day), `deadline_working_days` working days. A fine printed as one amount ('od 1.500 KM') is `fine_km`.

- Payment laws (MH-3440, the RS law on payment services; for the other RS and the FBiH payment laws too; the FBiH ones had no norms yet) use `payment service provider (pružalac platnih usluga)`, with its role in the brackets where the text names one: `(of the payer; platioca)`, `(of the payee; primaoca plaćanja)`,
  `(issuing the payment instrument)`, `(issuing card-based payment instruments)`, `(new, in account switching; novi)`, `(previous, in account switching; prethodni)`; and `account servicing payment service provider (…)`, `payment initiation service provider (…)`, `account information service provider (…)`, `payment institution (platna institucija)`,
  `hybrid payment institution (…)`, `electronic money company (…)`, `public postal operator (…)`, `agent of a payment institution (zastupnik)`, `manager of a payment institution (rukovodilac)`, `supervised entity (subjekt nadzora)`. Users: `payment service user (korisnik platnih usluga)`, `payer (platilac)`, `payee (primalac plaćanja)`, `consumer (potrošač)`.
  Payment systems: `payment system operator (…)`, `payment system participant (…)`, `settlement agent (agent za poravnanje)`, `clearing organisation (obračunska organizacija)`. The full forms are in `WHO` of `scripts/corpus/rs_banking_customers_norms.py`. Each defined term is a `definition` of `this Law`, the term first in `action`.
  A duty the law lets the parties replace by contract has its own `permission` with the condition 'with a user who is not a consumer'. Keys: `transaction_km_max`, `spending_limit_km_max`, `stored_value_km_max`, `monthly_total_km_max`, `deadline_working_days_max` (the extended deadline in total), `deadline_weeks`, `notice_weeks_min`,
  `notice_working_days_min`, `deadline_business_days` ('poslovni dan', a word the law does not define beside its 'radni dan'), `count_per_bank_max`. `deadline_working_days` 0 is the same working day.

- The Banking Agency's decision on bank reports (FBiH 89/24, MH-1882): a list of report forms is one norm on its paragraph whose `action` names every form (item, code, subject), with a `covered` record; the forms on exchange operations,
  payments and tariffs (čl. 6) have a norm each. Each reporting rhythm is its own norm, with `reports_per_year_min` and the deadline; `deadline_hour_of_day` is a clock time, `deadline_date` without a year a day of every year. It adds the
  addressee `bank branch in the FBiH (organisational unit of a bank seated in RS)`. An `applies_from` taken from a 'finansijski datum' is the date of the first report, not the day it is due.

- Treaties on money laundering and the financing of terrorism (MH-3409: UN 1999, Council of Europe 141 and 198; written in `scripts/corpus/aml_treaties_norms.txt`). As in the other treaties a duty to make an act criminal is an `obligation` of `state party (država članica)`, never a
  prohibition for the offender; the acts of UN čl. 2 are a `definition` of the offence. **The first condition of every obligation and prohibition says whom it binds**, in one of four fixed sentences: 'binds the legislator: …' (the law must have the rule), 'binds the competent authorities …' (in a case or a request),
  'binds the party towards the other parties …' (no rule of domestic law), 'only to be considered: …' ('razmatra': a law without the measure breaches nothing). A provision a party may limit has the condition 'a party may limit this by a declaration under čl. …'; the power to declare is a `permission` of its own.
  Where the print departs from the English text, `action` or a condition names both wordings. Addressees: `requested state party (…)`, `requesting state party (…)`, `central authority (centralno tijelo)`, `FIU (finansijsko-obavještajni odjel)` with its `requested`, `requesting`, `transmitting` and `receiving` forms,
  `Conference of the Parties (Konferencija strana)`. Points with no `tač.` form (all of 198, printed 'a imovinu') are further norms on the paragraph, the label at the end of `action`. More keys: `offence_max_prison_over_years`, `offence_min_prison_over_months` (a threshold for the offences covered), `objection_fraction`, `member_states_min`; `waiting_…` runs to an entry into force.

- The Banking Agency's acts on customers (FBiH, MH-3416) keep each act's own word for the same bodies: `provider of financial services (pružalac usluge: banking system entity)`, `… (davalac usluge: …)` in the ombudsman's rules, `… (davalac finansijskih usluga: bank,
  microcredit organisation, leasing company)`, `bank or microcredit organisation (banka i MKO)`, `creditor (povjerilac: …)`; `client (klijent)` is any client, `client (korisnik: natural person using financial services)` only a natural person. They add `user or guarantor (korisnik, žirant)`,
  `parties to mediation (strane u postupku posredovanja)`, `ombudsman's office (Ured ombudsmena)`, `candidate for ombudsman`. Keys: `deadline_working_days`; `notice_days_min` for a notice given so many days before a change applies; `deadline_days_max` for an extended deadline in total;
  `decimal_places`. A paragraph that sets a deadline for the body to ask and another for the person to answer has two norms.

- The Banking Agency's decisions on recovery plans, external audit, disclosure and temporary limits (FBiH, MH-3420): what a plan must contain is an obligation of `recovery plan (plan oporavka)`, what the bank must do with it one of `bank`. They add `bank (risk management function; funkcija rizika)`,
  `external auditor (društvo za reviziju, applicant for consent)` for the conditions of consent, one norm per condition, `external auditor (ovlašteni revizor)` for the person, and `reporting entity on a consolidated basis (obveznik izvještavanja na konsolidovanoj osnovi)`. A list of contents to draw up or publish is one norm naming every item, its `quote` the whole list.
  'Treba', 'trebaju', 'trebala' is an obligation with the condition "the text says 'treba': should". Every norm of a decision that applies only until a day carries that day as its last condition. A threshold that only decides who is listed has the suffix `_listed` (`shareholding_percent_min_listed`, `remuneration_km_min_listed`).
  Further keys: `scenarios_min`, `income_share_percent_max`, `employees_min`, `certified_auditors_min`, `capital_percent_max`, `rate_rise_basis_points_min`, `reference_date`, `deadline_day_of_month`, `applies_until`.

- The Banking Agency's decisions on credit, the sale of placements, support measures, financial inclusion and banks' organs (FBiH, MH-3417; written in `scripts/corpus/fbih_credit_inclusion_norms.txt`) add the addressees `bank (seller; banka prodavac)`, `buyer of placements (kupac plasmana)`, `bank (buyer of placements; banka kupac)`,
  `independent valuer (nezavisni procjenitelj)`, `client of the bank (klijent banke)` and, for a ratio or an amount that is defined, the thing itself (`LTV-O ratio (…)`, `total debt (ukupan dug)`). What a calculation must leave out is a `prohibition` ('ne uključuje se', 'isključuje se'), what it must take in an `obligation`.
  'može … samo / isključivo' is a `prohibition` of the rest, with a condition giving the words; 'nije u obavezi' is a `permission`. 'Od banke se očekuje' is an `obligation` with the condition "only expected: 'od banke se očekuje'", 'treba' one with "phrased as 'treba'". A bank's duty to put a ban into the client's contract has its own norm,
  and each ban is a norm of the client with the condition 'binds through the contract with the bank'. The rows of a table of indicators (`Prilog 1 tač. 1` …) are definitions. Keys: `in_force_days_after_publication`, `reference_date`, `percent_min_capital_of_price` (a buyer's capital against the price), `count_per_month_min_intrabank`.

- The RS Banking Agency's acts on reports, the register, the statement of assets and the Investment-Development Bank (MH-3424) follow the report conventions of MH-1882: one norm names all forms of a list, and each reporting rhythm has its own norm. `reports_per_year_min` is the rhythm, `deadline_days` runs from the end
  of the period, `deadline_day_of_month` is a day of the next month, `deadline_date` is `MM-DD` for a day of every year. They add `organisational unit in RS of a bank seated in the FBiH or Brčko District (organizacioni dio)`, `Investment-Development Bank of RS (Investiciono-razvojna banka)`, which the act calls 'Banka', and `unit_km` (amounts stated in thousands).

- The state law on deposit insurance, the Agency's statute and decisions (MH-3453; written in `scripts/corpus/state_deposit_insurance_norms.txt`) write MH-119's `Deposit Insurance Agency` with its organs in full: `management board of the Deposit Insurance Agency (Upravni odbor)`, its `chair of …` and `member of …`, `director of …`,
  `branch director of …`; `bank (banka)` where the text does not say `member bank (banka članica)`. The amount of coverage is `amount_km_max` (per depositor per member bank), the amount before it `amount_km_max_until_<last day>`. Keys: `coverage_after_suspension_days` / `_months` (how long a deposit stays insured after a suspension),
  `unpaid_quarters`, `limitation_years`, `renewals_max` and `consecutive_terms_max` (terms of office), `kinship_degree_max`, `percent_over` (a duty that starts above a share). A time counted back from an event is `notice_days_min`, or `deadline_days` with `deadline_from` saying so where the text has 'u roku od … prije'.

- The RS Banking Agency's decision on information systems and ICT risks (MH-3425) adds the addressees `bank employee (person responsible for information security; lice odgovorno za informacionu bezbjednost)` and `bank and ICT service provider (banka i pružalac IKT usluga)`.
  A duty to put something in a contract with an ICT service provider is the bank's, never the provider's. 'Kritične funkcije' and 'ključne poslovne aktivnosti' are `critical functions or key business activities`, in a condition where the duty depends on them. `period_years_max` is also the
  longest interval between two tests ('najmanje jednom u tri godine'), `count_per_year_min` 1 is 'najmanje jednom godišnje', `every_nth_test` the test for which external testers are needed. 'Odmah', 'blagovremeno' and 'pravovremeno' carry no number: the event is in `deadline_from` or in the action.

- The Banking Agency's decisions on capital assessment, supervisory review, capital buffers and banking groups (FBiH, MH-3428; written in `scripts/corpus/fbih_bank_capital_norms.txt`) add `parent or dependent company of a banking group (matično ili zavisno društvo)`, the same with `(supervisory board; …)`, `ultimate parent company of a banking group (najviše matično društvo)`,
  `banking group (bankarska grupa)`, `member of a banking group (članica bankarske grupe)`, `bank (systemically important; sistemski značajna banka)`. How the Agency must assess a bank is an `obligation` of the Agency. A rating table has one `definition` per rating naming every criterion, `rating` 1 to 4, and a `covered` record over all of them. Ranges by class:
  `increase_percent_min_rating_3`, `p2g_percent_max_group_2`, `buffer_percent_kszb_800_1399`; weights `weight_percent_<risk>`. An amount that 'nikada ne može biti manji' is a `prohibition` beside the duty to keep the higher one. A capital ratio is `ratio_percent_min`. 'Treba' and 'očekuje se' are obligations with a condition saying so.

- The Banking Agency's decisions on outsourcing and on ICT systems and ICT risk (FBiH, MH-3421; written in `scripts/corpus/fbih_outsourcing_ict_norms.txt`): what a contract with a provider must contain is an obligation of `bank`, one norm per item, never of the provider; a register, policy, notification file or strategy with listed contents is one norm naming every item.
  'Može … samo pod sljedećim uslovima' and 'samo u sljedećim slučajevima' are a `prohibition` with the conditions after 'unless'. They add `service provider (pružalac usluga)`, `third-party ICT service provider (treća strana pružalac IKT usluga)`, `bank (ICT risk management function; funkcija upravljanja IKT rizicima)`, `bank employee (ICT risk management function)`,
  `bank employee (internal auditor of the ICT system)` and `bank, banking agency (…) or third party appointed by either`. 'Materijalno značajne aktivnosti' are `material activities`, 'prioritetne funkcije' `priority functions`. 'Treba' and 'potrebno je' are obligations with a condition giving the words; for a list item the word stands in the lead-in.
  `count_per_year_min` 1 is 'najmanje jednom godišnje', `period_years_max` the longest interval between two audits or tests, `notice_days_min` a notice so many days before an event. 'Odmah', 'bez odlaganja' and 'pravovremeno' carry no number. The ICT decision applies from 31. 12. 2025 (`validity`); its norms do not repeat this.
