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
