# Norm conventions: criminal law

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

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
- Offences of the special part (MH-1302, čl. 149–224): one norm per paragraph, one per item where the items are offences (čl. 166 st. 2), one per
  punishment where a paragraph lays down several (čl. 172 st. 4: `.2`, `.3`). An aggravated or official's form names the basic offence in brackets and
  has it in `refs`. 'Kaznom iz stava (1) … kaznit će se' takes the values of that paragraph.
- Further value keys: `prison_min_months`, `prison_max_months`; `prison_years` (a punishment printed as a fixed term); `long_term_prison`:
  "alternative" ('ili kaznom dugotrajnog zatvora'); `fine`: "alternative" ('novčanom kaznom ili …') or "cumulative" ('i'); `age_difference_max_years`,
  `duration_over_days`. A missing minimum or maximum is the general one of čl. 43 st. 1 (30 days, 20 years); it is not written into the values.
- Release from punishment ('može se osloboditi kazne') and orders with a suspended sentence are a `permission`, confiscation ('oduzet će se') an
  `obligation`, 'neće se kazniti' a `prohibition` for the court; 'nema krivičnog djela' and terms are a `definition`.
- Property and economic offences (MH-1303, čl. 225–302): `threshold_km` is the amount the benefit, damage, value or evaded tax must exceed ('koja prelazi 10.000 KM').
  Where the paragraph names other alternatives beside it (čl. 246 st. 3, 252 st. 2, 267 st. 1 and 2, 301 st. 2) the condition or action says so: below the amount
  the paragraph can still apply. A paragraph whose items are offences (čl. 244 st. 1, 247 st. 1, 287 st. 1 and 2) has a norm of its own and one per item, all with
  its penalty. A punishable attempt ('pokušaj će se kazniti', čl. 291 st. 2) is a `prohibition` without values.
- Offences against safety, justice, public order, office and data (MH-1304, čl. 303–398): further value keys `offence_prison_from_years` (the punishment the other offence must
  carry: agreeing on, preparing, not reporting it, helping its perpetrator; never the penalty of the norm itself), `threshold_m3` (felled wood), `persons_min`, `ban_years` (a legal
  consequence of a fixed length). A milder punishment for revealing or revoking (čl. 340 st. 4, 348 st. 5) is an `obligation` for the court with its values, the release beside it a
  `permission` (`.2`). A legal consequence of a conviction laid down with an offence (čl. 382b st. 10) is a `definition`, one per item: it comes by force of law.
- RS Krivični zakonik (MH-2314) follows the bullets above, with the ijekavian or Serbian terms in the addressees (`perpetrator (učinilac)`, `prosecutor (tužilac)`, `injured party (oštećeni)`, the
  table WHO of `scripts/corpus/rs_criminal_code_norms.py`). Items that are offences have a norm each, without one for the whole paragraph. `life_prison`: "alternative" ('ili kaznom doživotnog zatvora');
  `fine`: also "only"; `driving_licence_withdrawal`: "cumulative". Limits for offences committed for gain are separate norms (the FBiH code has one norm with `…_gain` keys: compare with care).
  - Value keys: `daily_amount_min_km`, `daily_amount_max_km`, `served_min_months`, `served_min_years` (part served before parole or pardon), `amount_max_km` (a value up to the amount), `offence_prison_over_years`
    (strictly more than), `speed_over_limit_kmh`, `alcohol_over_g_kg`, `multiplier`, `amount_km` (the amount equal to a day of prison).
  - The lowest prison sentence is three months and the highest thirty years (čl. 46 st. 1): a bound missing in a norm's values is that one.
- RS law on protection from domestic violence (MH-2900, 102/12 to 84/19) uses `victim (žrtva nasilja u porodici)`, `perpetrator of domestic violence (učinilac nasilja)`, `protection entities (subjekti zaštite)` for all the bodies of čl. 9 together, `centre for social work or social
  protection service (…)`, `competent police officer (…)`, `police (policija)`, `legal person running a safe house (…)` and the ministers and ministries of the table WHO of `scripts/corpus/rs_violence_weapons_norms.py`.
  - An act of violence and a kind of family member is a `definition`, one per item; the items are lettered in Cyrillic, so their norms sit on the paragraph and the action opens with `(tač. b)` in Latin letters.
  - 'Mjera se izriče' is an `obligation` of the court with its grounds in `conditions` and "the text is passive"; 'mogu se izreći' a `permission`. The bounds of a measure's length are one `prohibition` (`period_days_min`, `period_months_max`, `period_years_max`).
  - Further value keys: `distance_m_min`, `share_percent`, `extension_months`, `kinship_degree_max`, `mandate_years`, `count_members`.
- Execution of criminal sanctions (MH-1315, the FBiH Zakon o izvršenju krivičnih sankcija) uses, besides `court (sud)`, `convicted person (osuđeni)` and `convicted minor (osuđeni
  maloljetnik)`: `prison administration (ustanova za izdržavanje kazne)` for 'ustanova', also where a duty in the passive ('osigurat će se') names nobody; `prison director (rukovodilac /
  direktor ustanove)`; `prison official (službena osoba ustanove)`; `prison doctor (ljekar ustanove)`; `disciplinary commission (disciplinska komisija ustanove)`; `Conditional Release Commission
  (Komisija za uvjetni otpust)`; `Federal Minister of Justice (federalni ministar pravde)`; `Federal Ministry of Justice (Federalno ministarstvo pravde)`. 'Zatvorenik' and 'osuđenik' are the convicted person.
  - 'Treba' is an `obligation` with "(treba)" in the action: weaker than 'mora' or 'dužna je'; read the article before comparing. An upper limit ('najduže', 'do 15 dana') is a `prohibition` to go beyond it.
  - A postponement ground (čl. 27) is a `permission` for the court, one per item, with the longest period of st. 2 in its values; st. 2 has its own `prohibition` per period. A privilege is a `permission` for the prison;
    a grave disciplinary breach a `prohibition` for the convicted person, one per item.
  - Value keys: `share_min`, `share_max`, `share_served` (part of the sentence or wage, "1/3"), `period_days_max`, `period_months_max`, `duration_hours_max`, `duration_hours_over`, `leave_days_max`, `count_per_month_max`,
    `prison_over_months`, `energy_dzula_per_day_min`. `prison_…` here is the sentence being served or the penalty of another offence, always a condition.
  - Part 2 (MH-1316, čl. 119–239) adds the addressees `prison guard (stražar)`, `trainee guard (pripravnik stražar)`, `commander of the guard (rukovodilac straže)`, `prison inspector (inspektor)`, `economic unit of the prison (privredna jedinica)`,
    `health institution (zdravstvena ustanova)`, `Federal Ministry of Health (Federalno ministarstvo zdravstva)`, `court police (sudska policija)`, `alien sentenced to expulsion (osuđeni stranac)`, `minor (maloljetnik)`, `correctional institution for
    minors (odgojno-popravni zavod)`, `educational institution (odgojna ustanova)`, `institution carrying out the educational measure (ustanova koja izvršava odgojnu mjeru)` where the provision covers every such institution or names none, `guardianship body
    (tijelo starateljstva)`, `Federation (Federacija BiH)` for costs borne by its budget, `federal legislator (federalni zakon)` for what only a federal law may do.
  - A right of staff or minors ('pripada', 'ima pravo') is a `permission` for them; a grave breach of official duty (čl. 132 st. 3) a `prohibition` for the prison official, one per item. A misdemeanour is a `prohibition` with `fine_min_km` and `fine_max_km`. A ground
    for using a firearm (čl. 145 st. 1) is a `permission`, one per item, with the restrictions of the article in its conditions.
  - Value keys: `term_years`, `salary_months`, `salaries_min`, `reference_months` (the months an average salary is taken from), `experience_years_min`, `duration_days_max`, `duration_days_over`, `absence_days_over`, `persons_per_educator_max`,
    `minors_per_educator`, `interval_months`, `leave_working_days_min`, `leave_working_days_max`, `rest_hours_per_day_min`, `share_percent`.
  - The RS law (MH-2619, `rs/zakon-o-izvrsenju-krivicnih-i-prekrsajnih-sankcija-republike-srpske`) keeps the English addressees with the RS term in brackets (table WHO of `scripts/corpus/rs_execution_of_sanctions_norms.py`):
    `prison administration (ustanova za izvršenje sankcija)`, also where the passive names nobody, `prison director (direktor ustanove)`, `prison employee (zaposleni u ustanovi)`, `Minister of Justice (ministar pravde)`. Its čl. 11 defines `prisoner (zatvorenik)`
    apart from `convicted person (osuđeni)`, a misdemeanant included: the norms keep the word of the text, so compare both with the FBiH 'osuđena osoba'. Conditions for a post are an `obligation` for the `candidate for …`; a ground for the end of
    employment is a `definition`, one for dismissal by the minister or director a `competence`, one per item; a breach by staff a `prohibition`.
    Further value keys: `ects_min`, `members`, `period_months` (a fixed length), `period_days_min`, `interval_years`, `share_percent_min`, `share_percent_max`, `area_m2_min`, `volume_m3_min`, `pension_service_years`, `insurance_months_max`, `extension_months_max`, `document_age_months_max`.
  - The RS law, part 2 (MH-2622, čl. 107 to the end): further addressees `economic unit of the prison (privredna jedinica)`, `assistant director for the economic and instruction service`, `detainee (pritvorenik)`, `person punished for a misdemeanour (kažnjeni)`,
    `internal affairs body (organ unutrašnjih poslova)`, `specialised health institution: Institute for Forensic Psychiatry Sokolac`. A disciplinary measure, special measure, privilege or ground for coercion is a `permission`, one per item; 'nije dozvoljena žalba' and the ban on a
    new request before a time has passed are a `prohibition` (`interval_months`, `interval_years`), 'konačno' a `definition`; an act that does not apply to some prisoners ('ne primjenjuju se') is a `definition`, 'ne mogu se odobravati' a `prohibition` for the director.
    Further value keys: `hours_per_week_max`, `hours_per_week_over`, `review_interval_days`, `served_min_years`, `period_months_min`, `period_years_min`, `distance_km_over`, `duration_from` (the event a length runs from), `pregnancy_months_min`.
  - The Brčko law (MH-2620, 31/11) uses the same words: 'zavod' is `prison administration (…)`, 'upravnik zavoda' and 'rukovodilac ustanove' the prison director, 'zatvorenik' the convicted person. Further addressees: `detainee (pritvorenik)`, `president of the court
    (predsjednik suda)`, `president of the Court of Appeal (predsjednik Apelacionog suda)`, `Judicial Commission (Pravosudna komisija)` and its president, `entity ministries of justice (ministarstva pravde)`, `entity ministers of justice (ministri pravde)`,
    `mayor of the Brčko District (gradonačelnik)`, `social protection body (organ socijalne zaštite)`, `internal affairs body (organ unutrašnjih poslova)`, `Brčko District (Brčko distrikt BiH)`. Value keys: `child_age_max`, `mandate_years`, `terms_max`, `remaining_term_under_years`.
- The state criminal code (MH-2313, `state/krivicni-zakon-bosne-i-hercegovine`, čl. 1–252) follows the same rules: `official or responsible person in the institutions of BiH`, `military person (vojno lice)`,
  `military commander (vojni starješina)`, `prosecutor (tužitelj) or juvenile judge (sudija za maloljetnike)` for the educational recommendations, `social welfare body (nadležni organ socijalne zaštite)`. An act listed as an item of one
  offence (genocide, crimes against humanity, war crimes, čl. 171–175; čl. 164 st. 3, 246m st. 2) has a norm of its own with the penalty of the paragraph. Penalties and `threshold_km` are read from the text by the script, not typed.
  Further value keys: `offence_prison_over_years`, `offence_prison_max_years` (the punishment the offence must carry, as `offence_prison_from_years`), `duration_min_months`, `duration_max_months`, `duration_min_years`, `duration_max_years`.
- The state law on the execution of criminal sanctions (MH-2618, čl. 1–129; MH-2621, čl. 130–260) follows the MH-1315 bullets and words the action as the FBiH law's norm where the text is the same. It covers detention too: 'pritvorenici i zatvorenici' are two addressees,
  `detainee (pritvorenik)` and `convicted person (zatvorenik)`, and a duty towards both names both. The other addressees are the table WHO of `scripts/corpus/state_criminal_sanctions_norms.py`: `prison administration (zavod / uprava zavoda)`,
  `prison director (upravnik zavoda)`, `authorised prison officer (ovlašteni zavodski službenik)`, `trainee prison officer (zavodski službenik - pripravnik)`, `Minister of Justice of BiH`, `Independent Commission (Nezavisna komisija)`.
  - 'Ne može se voditi upravni spor' is a `prohibition` for the detainee or prisoner, beside a `definition` that the decision is final. A breach of official duty or of discipline is a `prohibition`, one norm per item, as is a ground for using a firearm (`permission`).
  - Further value keys: `interval_hours_max` (a check at least every N hours), `hours_per_day_max`, `period_weeks_min`, `count_per_day_min`, `count_members`, `count_doctors`, `terms_max`.
  - Part 2 (čl. 130–260): the person is `convicted person (osuđeni)` until admitted to the prison, `convicted person (zatvorenik)` after it, `conditionally released person (uslovno otpušteno lice)` and `person under a security measure (lice sa izrečenom mjerom
    sigurnosti)`. A decision the text gives in the passive is written for the body another article names, with that article in `refs`; where none does, the action says that the provision names no body. A postponement ground (čl. 145 st. 1) and a privilege (čl. 169
    st. 1) have one norm per item on the paragraph, because the lists are printed "1.". A measure that can go with a privilege (čl. 172 st. 3 and 4) is a `permission` for the prison director, one per item.
  - Value keys of part 2: `deadline_days` 0 ('u toku istog dana'), `deadline_days_before` (days before the sentence expires), `share_min` (part of the sentence that must be served first, "3/5"), `leave_days_per_month`, `leave_days_per_interval_max` with
    `interval_months`, `work_months_min`, `distance_over_km`, `count_judges`, `count_independent`, `age_years_max`.
- Confiscation of property derived from crime and special departments for corruption (MH-2888, the RS laws 65/18 and 39/16) use the persons of the criminal procedure law (`corpus/conventions/criminal-procedure.md`; `prosecutor (tužitelj)` for 'javni tužilac') and, from the
  table WHO of `scripts/corpus/rs_confiscation_corruption_norms.py`, `owner (vlasnik)`, `legal successor (pravni sljedbenik)`, `third person (treće lice)`, `Unit of the Ministry of the Interior for detecting property (Jedinica)`, `Agency for the Management of Confiscated Property (Agencija)`,
  `persons entitled to appeal` where the text names nobody, `Special Department of the court (…)`, `Special Department of the prosecutor's office (…)`, `special prosecutor (specijalni tužilac)`, `prosecution investigator (tužilački istražilac)`.
  - `temporary confiscation` (privremeno oduzimanje), `permanent confiscation` (trajno oduzimanje), `security measure` (mjera obezbjeđenja) are kept apart: a time limit or appeal of one is not that of another. 'Žalba ne odgađa izvršenje' is a `definition` with the appeal as addressee.
  - An offence for which the law applies or a court has jurisdiction is one norm per item, its article of the Criminal Code in the `action`, never in `refs`. A condition of a decision that must be met with others is one norm per item, whose `conditions` say so.
  - Value keys: `threshold_km` (gain, object or evaded obligation above it), `period_years` with `period_from` (the time after which a confiscation ends), `interval_months` (review), `extension_months_max`, `duration_days_max`, `deadline_working_days`, `share_percent` (salary supplement).
- Witness protection, confiscation of unlawful property, register of sexual offenders against children, pardon and amnesty (MH-2880, the five Brčko laws; the table WHO of `scripts/corpus/brcko_criminal_special_norms.py`)
  use the persons of `criminal-procedure.md` and: `person submitting the proposal (podnosilac prijedloga)`, `petitioner for pardon (podnosilac molbe)`, `opponent of securing (protivnik osiguranja)`, `third person (treće lice)`, `owner (vlasnik)`,
  `Office for Management of Public Property (…)`, `Expert Service of the Judicial Commission (Stručna služba)`, `Police of the Brčko District (Policija)`.
  - A duty in the passive is written for the body another article names, and the conditions then say "the text names no actor (passive)"; an appeal open to nobody by name says "the text names no appellant". Check the article before comparing the actor.
  - What a pardon does (its forms) and whom an amnesty covers or leaves out is a `definition`; an offence that cannot be pardoned a `prohibition`. 'Molba se može ponoviti nakon' is a `permission` with `interval_months` or `interval_years`. 'Treba da sadrži' is an `obligation` with "(treba)".
  - A type of temporary measure (securing) is a `permission` for the court, one per item. A special law's court fine or prison for not carrying out its order is a `permission` with the fine or `prison_max_months`. Who bears a time limit for securing decisions by stage: one `competence` per judge, each with `deadline_working_days`.
  - Value keys: `period_years_max` with `period_from` (confidentiality), `deadline_hours_before`, `offence_committed_until` (a date), `applies_from_date`.
  - The FBiH acts (MH-2896; table WHO of `scripts/corpus/fbih_clemency_witnesses_norms.py`) use the same words, and: `President of the Federation (predsjednik Federacije BiH)`, `Pardon Commission (Komisija za pomilovanja)`, `panel outside the main trial (vanraspravno
    vijeće)`, `body keeping the Register (organ nadležan za vođenje Registra)` where a passive can bind the cantonal or the federal register, `natural or legal person (fizičko ili pravno lice)`. An amnesty tied to an act within a period that is over (handing over weapons)
    says so in the conditions. Value keys: `offence_committed_from`, `calibre_mm_min`, `duration_min_years` and `duration_max_years` (how long a court may let special measures last), `mandate_years`, `count_members`, `form_number`.
  - The RS laws (MH-2912; table WHO of `scripts/corpus/rs_clemency_witnesses_norms.py`) use the same words, and: `President of the Republic (predsjednik Republike Srpske)`, `member of the Pardon Commission (član Komisije)`, `Supreme Court of the Republic (Vrhovni sud Republike)`,
    `body keeping the Register (nadležna organizaciona jedinica Ministarstva unutrašnjih poslova)`. An amnesty that shortens sentences is a `definition` with `reduction_percent` (and `age_min`), each ground of exclusion one norm. Further value keys: `share_max`, `count_independent`, `prison_max_days`.
- FBiH confiscation of proceeds of crime, corruption and organised crime (MH-2898, two laws and five bylaws of the Agency for confiscated property; the table WHO of `scripts/corpus/fbih_confiscation_norms.py`) follow the MH-2880 bullets and word the
  action as the Brčko law's norm where the text is the same. The FBiH law says 'imovinska korist' (material gain) where the Brčko law says 'nezakonito stečena imovina'. 'Neposredno viši sud' is `directly higher court (…)`: which court that is depends on the first instance.
  - Further addressees: `Federal Agency for the Management of Confiscated Property (Agencija)`, its `director` and its `official (službeno lice)`, `Special Department of the Federal Prosecutor's Office (…)`, `Special Department of the Supreme Court (…)`, `special deputy chief
    federal prosecutor (…)`, `collaborator of justice (saradnik pravosuđa)`. A duty in the passive of a bylaw on the Agency's work is written for the Agency (or its official) with "the text names no actor (passive)".
  - A lowest price is a `prohibition` to sell below it: `share_percent_min`, of the assessed value or of the starting price, as the action says. A conditional amount of an agreed price or gain is `threshold_km`; `share_percent` is a deposit or a pay supplement.
