# Norm conventions: equality and non-discrimination

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Anti-discrimination law (MH-1788, the state Zakon o zabrani diskriminacije) uses these addressees: `person or group of persons exposed to discrimination`,
  `claimant (tužilac)`, `opposing party (suprotna strana)`, `intervener (umješač)`, `association or other organisation protecting human rights`,
  `person who deliberately exposed themselves to discriminatory treatment (situation tester)`, `Ombudsman of BiH (Ombudsmen za ljudska prava BiH)`,
  `competent institutions in BiH (nadležne institucije)`, `ministry (Ministarstvo za ljudska prava i izbjeglice BiH)`, `court (sud)`, and `this Law` for definitions, scope and exceptions.
- The ban itself is a `prohibition` on the provision that names who is bound (čl. 2 st. 2); each form of discrimination is a `definition`. An exception is a `definition` whose `action` opens
  'not discriminatory: …', with the conditions of the list's opening words (legitimate aim, proportionality) repeated on every item. Each area of the scope is one `definition` per item.
- A claim a person may bring is a `permission` per item; its time limit is an `obligation` with `deadline_years` or `deadline_months` and `deadline_from`. A shifted burden of proof is an `obligation` of the opposing party.
- Penal articles: one `prohibition` per kind of offender, with `fine_min_km` and `fine_max_km`, the breached provision in `refs`.
- Other value keys: `reports_per_year`, `reports_per_year_min`.
- Rulebook on data on discrimination (MH-1791, 51/23): the institutions that keep records are `competent institutions in BiH (nadležne institucije)`, those čl. 4 st. 2 names are `competence` norms. Each numbered
  content of the record (čl. 7) is one `obligation` whose `action` lists every sub-item. Forms are cited `Obrazac 1` (`#obrazac-1`). Value keys: `age_group_3_from`, `age_group_3_to`, `age_group_4_from`,
  `deadline_day` with `deadline_month` (a yearly date), `publications_per_year`.
- State law on gender equality (MH-2331, 32/10): `competent authorities (nadležni organi vlasti)`, `employer (poslodavac)`, `educational institution (obrazovna institucija)`, `Agency for equality of the sexes (…)`, `Gender Centre of FBiH; Gender Centre of RS`,
  `any person` for the bans; bodies named together stay one addressee. Forms of discrimination, harassment and violence are `definition`, each forbidden act of the employer (čl. 13) a `prohibition` per item, each task of the Agency (čl. 26) and of the
  Gender Centres (čl. 27) a `competence` per item. The crime of čl. 29 is a `prohibition` with `prison_min_months` and `prison_max_years`. The 40% rule of čl. 20 has `percent_min`.
