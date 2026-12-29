# Norm conventions: elections

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- By-laws of the Central Election Commission on voting, counting and complaints (MH-2919) use these addressees: `Central Election Commission of BiH`,
  `municipal election commission` (općinska, gradska izborna komisija and the Election Commission of the Brčko District, as in the norms of the election law),
  `polling station committee` (birački odbor), `president of the polling station committee`, `president and members of the polling station committee`,
  `member of the polling station committee in charge of …` (identification, issuing ballots, the ballot box, the scanner, order), `supplier` and `operator`
  (of the election technologies), `Main Counting Centre`, `counting team`. The minutes of the committee are 'minutes (ZARBO)'.
- By-laws of the Central Election Commission on polling places, voter lists, observers and its own procedure (MH-2930) use the same addressees, and: `Voters' Register Centre`
  (Centar za birački spisak) with `official of the Voters' Register Centre`, `competent municipal body` (the body that establishes the centre), `international observer`,
  `citizens' association`, `observer`, `election administration body` (organ za provođenje izbora), `president` / `member of the Central Election Commission of BiH`,
  `general secretary of the Secretariat of the Central Election Commission of BiH`.
- Further value keys (MH-2930): `days_before` (a state or act fixed on that day, not a last day: the Register closed 'sa stanjem' 75 days before), `period_start_days_before` and
  `period_end_days_before` (a period counted back from election day), `until_date`, `voters_min`, `voters_threshold`, `serial_min` / `serial_max` (numbers of polling stations), `max_minutes`,
  `count_per_year`, `document_age_max_days` / `document_age_max_months`. `days_before` with `deadline_hour` 24 is the end of that day.
- A rulebook that sets out the same procedure twice, for polling stations with and without election technologies: each norm carries the condition that
  says which part applies, and parallel articles have the same wording, so that a search can pair them. Without the condition the two parts look like
  duplicates or conflicts.
- Value keys: `deadline_hour` (a clock hour by which something is done: 17, 19, 22, 24), `closing_hour` (end of voting), `deadline_hours_before` and
  `deadline_days_before` (counted back), `share_over_percent` (more than), `share_max_percent` (at most), `count_per_group`, `count_per_pack`,
  `remainder_threshold`, `rounding_unit`. A clock hour is never a `deadline_hours` value.
- Passive rules on packing and delivering election material go to the body that the same act makes provide it.
- A list of grounds for an invalid ballot, or of definitions, has one norm per point, as further norms on the article (`.2`, `.3`, …).
- Brčko laws on elections, political organisations, party financing, immunity and deputies (MH-2931): the election law follows the norms of the state election law (MH-2330), the immunity law those of the FBiH one, in the same wording, so that they pair.
  Addressees: `municipal election commission (Election Commission of the Brčko District)`, `Assembly of the Brčko District`, `deputy of the Assembly of the Brčko District`, `political organisation (politička organizacija)`,
  `Basic Court of the Brčko District (registration court, registarski sud)`, `Appellate Court of the Brčko District`, `Finance Directorate of the Brčko District (…)`. Passive rules on allocating mandates go to `body allocating the mandates`, with the condition
  'the text names no actor (passive)'. An exclusive 'samo' ('mogu biti samo državljani', 'može biti nosilac samo jedne') is a `prohibition` of the rest.
  Values: `threshold_percent`, `deadline_days_before`, `deadline_hours` with `deadline_from`, `count_min` (signatures, as in the state law), `term_years`, `founders_min`, `members_min`; `share_of_revenue_percent` with `amount_max_km` ('whichever is lower').
- Acts on the financing of political parties and of election campaigns (MH-2932) use the addressees of chapter 15 of the election law: `political party`, `independent candidate`,
  `political party and independent candidate`, `authorised person for financial reports`, `Central Election Commission of BiH`; further `Audit Service of the Central
  Election Commission of BiH` (Služba za reviziju), `auditor`, `natural person`, `legal person`, `member of a political party`.
- A rule on what a form contains ('U Obrazac 3.2. … unose se') is one obligation of the party or candidate on the paragraph; its action lists every item. The list of prohibited or
  permitted sources of financing and the list of offences have one norm per item.
- Value keys: `deadline_month_day` for a day of each year ('do 31.3.' is "03-31"), `amount_max_km` (highest contribution), `share_max_percent`, `fine_multiplier_max` (a fine of up to N
  times the amount received), `earliest_months_before`, `period_months`, `retention_years_min`. 'Three days before election day' is `deadline_days_before` with
  `deadline_from`; the election law's own norms (čl. 15.1d st. 3) have it as `days_before`, so a search compares both keys.
- By-laws of the Central Election Commission on candidacy, the order on the ballot and media (MH-2927) add these addressees: `political subject` (politički subjekt: party, independent
  candidate, coalition or list of independent candidates; the narrower `political party or independent candidate`, `coalition or list of independent candidates` where the provision names only
  them), `person responsible for collecting signatures`, `user of the electronic services` and `applicant for certification` (the by-law's own words for the same subject), `media`, `electronic media`,
  `public electronic media`, `private electronic media`, `online media`, `print media`, `Communications Regulatory Agency`, `Press and Online Media Council in BiH`. They are those of chapters 4, 7 and 16 of the election law.
- A rule that frees a party from collecting signatures, or says that it does not, is a `definition` with the mandate or the signatures already held as a condition, as in čl. 4.5 of the election law.
  A fee has one norm per kind of applicant and body, with `amount_km`.
- Further value keys: `document_age_max_days`, `period_months`, `period_days`, `period_minutes`, `silence_hours`, `minutes_min` (as in the election law), `period_start_days_before`, `length_min_characters`.
- By-laws of the Central Election Commission on polling station committees and election commissions (MH-2929) add these addressees:
  `president and deputy president of the polling station committee` (appointed by the Central Election Commission), `candidate for president or deputy president of …`,
  `member of the polling station committee` (appointed by the municipal election commission; the deputy member is included unless the norm names him or her separately),
  `candidate for member or deputy member of …`, `instructors`, `operator`, `member of a mobile team`, `member of a municipal election commission` and `candidate for …`,
  `appointing authority` (nadležni organ: the municipal or city council or assembly, in Brčko the Assembly of the District), `municipal council or assembly` where the
  act names that body, and `selection committee` (konkursna komisija). Conditions a person must fulfil to be appointed are obligations of that person; a bar on appointing
  somebody is a prohibition of the body that appoints.
- Value keys of these acts: `count` is the number of members without deputies; `voters_max` (up to), `voters_over` and `voters_under` (exclusive);
  `education_degree_min` (III, IV … as a number), `ects_min`, `points`, `points_min`, `points_max`, `count_per_year`, `term_years`. Limits before the elections are
  `deadline_days_before` with `deadline_from` "election day"; a second limit on the same act (within 7 days of the list, and 60 days before the elections) is in the same norm.
- Rules on who may propose members carry the condition `general elections` or `local elections`, and rules on missions abroad `diplomatic or consular mission of BiH`:
  without it they look like contradictions of the parallel rule.
- A table of names and numbers (the decision on the number of members) has one norm per number, its `conditions` naming every unit by code and name.
- By-laws of the Central Election Commission on mandates, indirect elections, dormant mandates and declarations of assets (MH-2928) use, besides the addressees above and those of the
  election law (`person elected to a legislative body`, `elected member of a body of government`, `candidate replacing a person with a dormant mandate`): `nominator of the list`,
  `bodies competent for conducting the election` (organi nadležni za provođenje izbora), `president or chair of the competent body of government`,
  `Elections Section of the Central Election Commission of BiH` (Odsjek za izbore), `elected official` (izabrani zvaničnik, declaration of assets).
- An instruction that repeats one procedure for each body: every norm has the condition `election of … to …` naming the body, unless its action already names it, and parallel articles have
  the same wording, so that a search can pair them.
- More value keys: `effect_day` (takes effect on the N-th day), `canton` (its number), `count_bosniak`, `count_croat`, `count_serb`, `count_others` (seats per group; `count` is the sum).
- References to the election law are kept as the by-law prints them, also where the number does not fit the consolidated text in `corpus/` (`corpus/notes/state--elections.md`).
- Entity laws on elections, referendum, immunity and party financing (MH-2937, RS) use the words of the state election law for the same person or act, so that the parallel provisions pair, and add: `Republic
  Election Commission (Republička izborna komisija)`, `city election commission (gradska izborna komisija)` only where the law sets it apart from the municipal one, `polling station committee` also for the 'glasački odbor' of the
  referendum law, `recall commission (Komisija za sprovođenje postupka opoziva)`, `head of municipality (načelnik opštine)`, `mayor of a city (gradonačelnik)`, `citizen with the right to vote in a referendum`, `initiative committee
  (inicijativni odbor)`, `body that called the referendum`, `competent commission (Republic Election Commission or municipal election commission)`. 'Voters' register' is the birački spisak, 'voters' list' the glasački spisak of the referendum law.
- A ground that ends a mandate or allows a recall, the number of councillors for a size of municipality, and an electoral unit with its deputies are one `definition` each. Items printed "1." or "а)" are further norms on the article or paragraph.
- Value keys of these laws: `count_max_above_mandates` and `share_max_above_mandates_percent` (candidates beyond the mandates), `councillors_min` / `councillors_max` (size of the electing assembly), `voters_threshold` (more than),
  `count_min_voters`, `count_min_deputies`, `share_fraction` (a fixed part, "1/3"), `share_equal_percent`, `deadline_months_max`, `deadline_day_of_month`, `notice_days`.
