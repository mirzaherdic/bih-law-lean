# Norm conventions: border control, Border Police and residence

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Border control and Border Police (MH-878, the state Zakon o graničnoj kontroli and Zakon o Graničnoj policiji BiH) use these
  addressees: `Border Police (Granična policija BiH)` (`…, GPBiH)` in its own law), `police officer of the Border Police
  (policijski službenik Granične policije)` where the text names the officer, `Ministry (Ministarstvo sigurnosti BiH)`, `Council of
  Ministers (Vijeće ministara BiH)`, `Indirect Taxation Authority (Uprava za indirektno oporezivanje, UIO)`, `Ministry of Civil
  Affairs …`, `Ministry of Foreign Affairs …`, `Ministry of Communications and Transport …`, `operator (operater)`, `person
  crossing the state border (lice)`, `master or skipper of a vessel (kapetan ili vođa plovila)`, `air carrier in international
  traffic`, `natural person (fizičko lice)` and `legal person (pravno lice)` for misdemeanours, `anyone` for bans that name nobody,
  `director of the Border Police (direktor)`, `this Law`. A passive duty is put on the body competent for the matter, with the
  condition 'the text names no body'. Powers ('ovlašten je da') are `permission`, tasks of a body `competence`. The duty to issue
  a bylaw is an `obligation` with `deadline_months` and `deadline_from`; čl. 82 of the border control law repeats those duties.
  Value keys: `fine_min_km`, `fine_max_km`, `deadline_hours`, `max_distance_km`, `max_distance_m`, `min_distance_m`,
  `period_days_max`, `period_months_max`, `period_hours_max`, `extension_hours_max`, `extension_count_max`, `period_years`.
  Reference mistakes of the text stand in `conditions`; `refs` give the printed target and, where it is clear, the one meant.
- Aliens (MH-966, the state Zakon o strancima) uses the asylum law's addressees (`conventions/asylum.md`) and: `foreigner in the misdemeanour
  (stranac)`, `diplomatic or consular mission of BiH (…, DKP BiH)`, `visa applicant`, `authority that annulled or revoked the visa`,
  `authority competent for employment of foreigners`, `employer (poslodavac)`, `carrier (prijevoznik)`, `holder of a blue card`,
  `legal and natural persons providing accommodation`, `persons bound to pay the costs in the foreigner's place`. `privremeni boravak` is 'temporary
  residence', `boravište` 'temporary place of residence', `nadzor` 'supervision', `protjerivanje` 'expulsion'. Conditions a foreigner must meet for a
  status are `definition` ('condition of …'), documents to submit `obligation`, grounds on which a body refuses or cancels
  `obligation` of that body (`permission` where the text says 'može'), fined conduct `prohibition`. Value keys besides those above:
  `reference_period_days`, `reference_period_months`, `reference_period_years` (90 days *in any 180*), `total_period_…_max`,
  `extension_…_max`, `document_age_months_max`, `earliest_days_before`, `deadline_days_before`, `deadline_date_yearly` ('12-31'),
  `imprisonment_years_min`, `fine_per_day_km`, `fine_total_max_km`, `fingerprints`.
- Residence (MH-878, the state Zakon o prebivalištu i boravištu) uses: `citizen of BiH (državljanin)`, `competent authority for
  residence (nadležni organ: …)`, `Agency (Agencija za identifikaciona dokumenta, evidenciju i razmjenu podataka BiH)`, `Ministry of
  Civil Affairs (…, MCP)`, `social welfare authority`, `diplomatic or consular mission of BiH`, `returnee (povratnik)`, `displaced
  person (raseljeno lice)`, `authority in the pre-war residence`, `authority in the earlier temporary residence`, `responsible person in
  the competent authority`. `prebivalište` is 'permanent residence', `boravište` 'temporary residence', `prebivalište prije sukoba`
  'pre-war residence'.
- Residence of foreigners bylaw (MH-1722, the state Pravilnik o ulasku i boravku stranaca) adds to the names of the aliens law:
  `applicant for the certificate of registration of work (podnosilac zahtjeva)`, `person issuing the invitation letter (izdavalac pozivnog
  pisma)`, `organisational unit of the Service for Foreigners' Affairs (organizaciona jedinica Službe)`, `authority that annulled or
  revoked the visa`, `authority issuing the identity card for foreigners (nadležni organ)`, `legal and natural persons providing
  accommodation`, `inspector for foreigners (inspektor za strance)`. A document an application must carry is an obligation of the applicant.
  Value keys: `document_age_days_max`, `document_age_months_max`, `absence_months_total_max`, `absence_months_once_max`,
  `presence_days_min`, `reference_period_days`, `reference_period_years`, `bih_employees_per_foreigner_min`, `average_salary_multiple_min`,
  `amount_month_km`, `age_years_min`, `age_years_max`, `residence_years_min`, `retention_years`.
- Official records on foreigners (MH-2973, state 46/25, 64 articles that repeat one pattern; `scripts/corpus/state_foreigners_records_norms.py`) use the names of the aliens and asylum laws and:
  `Immigration Sector of the Ministry (…)`, `Asylum Sector of the Ministry (…)`, `organisational unit of the Service for Foreigners' Affairs (…)`, `diplomatic or consular mission of BiH (…, DKP BiH)` where the
  article says who keeps the record. Each lettered item of a list of data is one `obligation` of that body, 'enter in the record of …', whose action names every item inside it and writes out the data of čl. 9 it cites;
  items with two letters ('jj)') are further norms on the paragraph, the letters in `action`. The form of a record and the way data are collected are an `obligation`; controller, legal basis, purpose, data subject and
  source are a `definition` of `this Rulebook`.
- Biometric data, passenger data and border video bylaws (MH-2918, state 37/25, 46/25, 6/26, 17/26) use the names of the aliens, asylum and border
  control laws. A passive duty in 46/25, whose čl. 4 divides the bodies by procedure, is put on `competent authority` with the condition 'the text
  names no body'; in 6/26 and 17/26 on the Border Police. A rule that data may be used 'isključivo' for a purpose is a `prohibition` of any other use.
  A provision that waits for technical conditions carries that as a condition, and the postponing paragraph is a `definition`. Value keys:
  `retention_years`, `retention_years_max`, `retention_hours`, `retention_hours_max`, `retention_from`, `retention` ('permanent'),
  `available_hours`, `reuse_months_under`, `age_under`, `fingerprints`, `threshold_hours`.
- Central database on foreigners (MH-2972, state 46/25) uses the same names and: `IT and Telecommunications Sector of the Ministry (…)`, `Immigration Sector of the Ministry (…)`, `Asylum Sector of the Ministry (…)`, `organisational unit of the
  Service for Foreigners' Affairs (…)`, `first-instance authority`, `second-instance authority`, `OSA and police (…)`, `requesting authority (…)`, `person given a user account (…)`. Each lettered item of a list of data is one `obligation` of the
  body that does the technical processing, naming the record and every numbered sub-item; items with two or three letters ('aa)', 'hhh)') are further norms on the paragraph, the letters in `action`. Technical processing is a
  `competence`, access a `permission` whose `action` names every recipient, the controller a `definition`. Value keys: `fine_km_from` (a fine of that amount or more as a ground for entry in a record), `frequency_per_year_min`, `members`.
