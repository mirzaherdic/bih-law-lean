# Norm conventions: legal profession

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Laws on advocates (MH-1635, the FBiH Zakon o advokaturi 1/25) use these addressees, with the act's own term in parentheses: `lawyer (advokat)`,
  `foreign lawyer (strani advokat)`, `candidate (kandidat)` (whoever applies for entry in the Register of Lawyers), `client (stranka)`, `legal
  associate (advokatski stručni saradnik)`, `trainee lawyer (advokatski pripravnik)`, `joint law office (zajednička advokatska kancelarija)`, `law firm
  (advokatsko društvo)`, `Bar Association (Advokatska komora)`, `regional bar association (regionalna komora)`, their bodies by name (`Assembly of the
  Bar Association (Skupština)`, `Management Board of the Bar Association (Upravni odbor)`, `President of the Bar Association (…)`), `disciplinary body
  (disciplinski organi)`, `Federal Ministry of Justice` (consents, supervision) and `Federal Minister of Justice` (bylaws). `Statute of the Bar
  Association` or `Statute and Code …` is the addressee where the law leaves a matter to that act. `this Law` stands for definitions, grounds and consequences.
- Two exams are kept apart: `bar exam (pravosudni ispit)` is the state exam, `lawyers' exam (advokatski ispit)` the exam of the Bar Association.
- **Conditions for entry are obligations of the candidate**, one per list item, with "for entry in the Register of Lawyers" as condition. Grounds on
  which the right to practise ends or a name is deleted are `definition` norms of `this Law`, the ground in `conditions`.
- **Three ways of stopping are different actions**: the right to practise `ends`, it is `suspended` or `ceases temporarily` (privremeni prestanak, for
  the lawyer's own reasons), or the regional bar association `temporarily bans` the lawyer (privremena zabrana). Compare grounds only within one.
- **Disciplinary fines** are `competence` norms of the disciplinary body with `fine_min_km` and `fine_max_km`; they are not misdemeanour fines. Each
  conduct listed as a serious breach is a `prohibition` for the lawyer.
- Value keys besides deadlines and fines: `insured_sum_min_km`, `experience_years_min`, `practice_years_min_exclusive`, `cooling_off_years`,
  `lookback_years`, `waiting_years`, `retention_years`, `inactivity_months_min_exclusive`, `inactivity_days_min_exclusive`,
  `prison_months_min_exclusive`, `arrears_months`, `arrears_months_min_exclusive`, `traineeship_years_max`, `extension_years_max`, `exam_years_max`,
  `limitation_years`, `limitation_years_max`, `limitation_multiplier`, `deletion_years`, `deletion_multiplier`, `ban_min_months`, `ban_max_years`,
  `term_years`, `notice_days_min`, `notice_months_min`.
- Laws on free legal aid of Županija Posavska and Kanton 10 with their rulebooks on records (MH-2950: 6/20, 1/22; 9/16, 4/17; the table WHO of `scripts/corpus/legal_aid_zp_k10_norms.py`) follow the block of MH-2945, action and value key alike:
  `Cantonal Legal Aid Institute (Županijski zavod za pružanje pravne pomoći)`, also for 'nadležno tijelo' and 'nadležni organ', `director of the Institute (…)` with the act's own word, `applicant for legal aid (podnositelj zahtjeva)`,
  `person of poor means (osoba lošeg imovinskog stanja)`, `right to free legal aid (…)`. A paragraph that grants and refers in one sentence is two norms (the duty to return costs, the separate decision on it).
  - **Forms**: one norm for what the request states, one per attachment, one for each declaration; the applicant's and the household members' forms have their own addressee. Where a form asks for more than the Law, or words a condition otherwise,
    `conditions` says so and `refs` names the article of the Law. The declared income limit has the Law's keys (`income_limit_percent`, `income_base`), months of receipts `reference_months` with `period_from`, printed choices `count_options`.
- Cantonal laws on free legal aid (MH-2945: Kanton Sarajevo 1/12, Zeničko-dobojski 1/14 with its two rulebooks of 2/14, Tuzlanski 17/23) use the canton's institute by its own name
  (`Cantonal Institute for the Provision of Free Legal Aid (…)`, `Cantonal Legal Aid Institute (Kantonalni zavod za pravnu pomoć; …)`), also where the text says 'nadležni organ', which the
  definitions make the institute; `director of the Institute (…)`, `legal aid representative (pravni zastupnik)`, `legal aid beneficiary (korisnik besplatne pravne pomoći)`, `applicant for legal aid
  (podnosilac zahtjeva)`, `cantonal minister of justice and administration (…)`. `free legal aid (besplatna pravna pomoć)` and `right to free legal aid (…)` stand for forms, proceedings covered and
  not covered, and exemption from fees; `this Law` for definitions and references.
- **Who has the right by status** is a `permission` norm of that person ("has the right to free legal aid on the ground of status"), one per list item, with every further test (no other household members, no property,
  placed in an institution, only in matters of that status) in `conditions`. `person of poor means (…)` is the addressee of the income test, a `definition`. Refusal and cancelling are `obligation` norms of the institute, one per ground.
- Remedies keep their names: `appeal (žalba)`, `complaint (pritužba)`, `administrative dispute`. A power of attorney the representative cancels and one the beneficiary cancels are kept apart.
- Value keys: `income_limit_percent`, `income_limit_percent_per_further_member`, `income_base` (a string: whose pay, which period), `period_days`, `increase_percent`, `experience_years_min`, `ects_min`, `reports_per_year`,
  `office_days_per_month`, `kinship_degree_collateral_max`, `affinity_degree_max`, `days_after_publication`; on forms `form_number`, `width_cm`, `height_cm`, `count_columns`.
- **Against the state law** (MH-2941, below): its income limit is `share_percent_max`, here `income_limit_percent`; its ground of refusal is a `prohibition` to approve, here an `obligation` to refuse. Compare them as the same rule.
- Laws on notaries (MH-2020, the FBiH Zakon o notarima 45/02) use `notary (notar)`, `deputy notary (zamjenik notara)`, `acting notary (vršilac dužnosti notara)`,
  `notarial assistant (notarski pomoćnik)`, `professional associate (stručni saradnik)`, `Notary Chamber (Notarska komora)`, `cantonal administrative authority
  (kantonalni organ za upravu)` and, where the text names its head, `head of the cantonal administrative authority (rukovodilac …)`, `Federal Ministry of Justice`,
  `Federal Minister of Justice`, `examination commission (ispitna komisija)` with its president and secretary, `exam candidate (kandidat)`, `candidate for notary`,
  `candidate for notarial assistant`, `first-instance` / `second-instance disciplinary panel of the Notary Chamber (…)`, and `party`, `witness`, `interpreter`,
  `enforcement creditor`, `enforcement debtor`. A passive provision names the body that acts, with the condition "the text names no actor".
- **Kinds of notarial document are kept apart**: `notarial deed` (notarska obrada), `authentication` (ovjera) and `certificate` (potvrda); the `original` (izvornik), its
  `engrossment` (otpravak) and a `copy` (prepis). Compare form requirements only within one kind.
- **Ways of stopping of a notary**: the service `ends` (prestanak), the notary is `removed` (razrješenje), or is `suspended temporarily` (privremeno udaljenje).
  Conditions for appointment are obligations of the candidate; breaches of official duty are prohibitions for the notary; "samo ako / samo" is a prohibition of the rest.
- Further value keys: `transitional_period_years`, `count_tasks`, `task_hours`, `count_subjects`, `count_members`, `count_witnesses`, `grade_min`, `grade_max`, `grade_pass_min`,
  `decimal_places_max`, `duration_hours_max`, `duration_years_min`, `break_hours`, `waiting_months`, `absence_weeks_min_exclusive`, `absence_weeks_max_exclusive`,
  `absence_months_min_exclusive`, `term_months_max`, `extension_months_max`, `prison_months_max`, `interval_years`, `in_force` (an ISO date reckoned from the `published`
  day), `delay_months` (application that many months after entry into force).
- Free legal aid laws of the Unsko-sanski, Bosansko-podrinjski and Hercegovačko-neretvanski kanton (MH-2947; the model text of the Kanton Sarajevo law, whose norms MH-2945 extracts) use these addressees: `Cantonal
  Institute for the Provision of Free Legal Aid (Kantonalni zavod …; nadležni organ)`, also where the text says 'nadležni organ', `director of the Institute (…)`, `legal aid representative (pravni zastupnik)`, `legal aid
  beneficiary (…)`, `applicant for legal aid (…)`, `person of poor means (…)` (also for 'građanin slabog imovinskog stanja'). A separate decision whose maker the text does not name is the director's. Value keys:
  `income_limit_percent`, `income_base`, `period_days`, `increase_percent`, `experience_years_min`, `reports_per_year`, `kinship_degree_collateral_max`, `affinity_degree_max`, `term_months_max`, `days_after_publication`.
- State law on free legal aid and its bylaws (MH-2941, 83/16; table WHO of `scripts/corpus/state_pardon_legal_aid_norms.py`): `Free Legal Aid Office (Ured)`, its `head` and `civil servant`, `applicant for legal aid (podnosilac zahtjeva)` until the aid is
  approved, `legal aid beneficiary (korisnik)` after it, `legal aid provider (pružalac)` for all three kinds of čl. 31 and `legal aid provider that is a lawyer` where only lawyers are meant, `candidate for the list of providers (kandidat)`.
  - A ground of the right by status is a `permission` of the person it names ("has the right to free legal aid by status"), one per item; a form of aid and a kind of proceedings a `definition`; a ground on which aid is refused a `prohibition` to approve it, with an `obligation` to cancel aid already approved.
  - An entry a record must have is an `obligation` of the Office, one per item. 'Može se odabrati samo jedan' is a `prohibition` to choose more (`count_max`); what a form offers is a `definition` with `count_options`; what a signed statement says is an `obligation` to declare it.
  - The lawyers' tariff ('advokatu pripada') is a `permission` ("is due …"): `points` (bodovi), `points_per_hour`, `share_percent` of the fee the action names; the value of a point is `amount_km`. Compare shares only on the same base.
  - Value keys: `share_percent_max` (income per household member, of the average net salary), `reference_months` with `period_from` (months counted back in which income counts), `reports_per_year`, `count_warnings`, `interval_years`, `interval_years_max`, `days_after_publication` (0: on publication).
- **Free legal aid (MH-2943, the RS law 67/20 and the Brčko law 19/07; the table WHO of `scripts/corpus/legal_aid_norms.py`).** `applicant for legal aid (podnosilac zahtjeva)` before the decision, `legal aid beneficiary (korisnik)` after it;
  RS: `Centre for the Provision of Free Legal Aid (Centar)`, `director of the Centre (direktor Centra)`; Brčko: `Office for Legal Aid (Kancelarija za pravnu pomoć)`, `director of the Office`, `lawyer of the Office (advokat Kancelarije)`, `president of the Basic Court (predsjednik Osnovnog suda)`, `Judicial Commission (Pravosudna komisija)`.
  - Who has the right to aid is a `permission` ("have the right to …"), the proceedings and forms it covers are `definition`s, one per item; proceedings in which it 'neće se odobriti' are a `prohibition` for whoever decides. A list has a norm for its lead-in and one per item; items with dashes sit on the paragraph with "(item N)".
  - 'Može se izjaviti žalba' that names nobody has `parties` and "the text names no appellant"; a missing time limit or start of one is said in the conditions.
  - Value keys: `income_max_average_net_pays` (income limit, in average net pays), `count_members_min`, `deduction_percent`, `period_months` (income reckoned, bar on a new request), `amount_max_km`, `response_days`, `limitation_months`, `term_years`.
