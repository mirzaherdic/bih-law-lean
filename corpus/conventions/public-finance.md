# Norm conventions: public finance

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Budget law (MH-1068, the FBiH Zakon o budžetima u Federaciji Bosne i Hercegovine 102/13 … 6/26; Bosnian) uses `budget users (budžetski korisnici)`,
  `head of a budget user (rukovodilac budžetskog korisnika)`, `Ministry of Finance (Federalno ministarstvo finansija)`, `minister of finance
  (federalni ministar finansija)`, `Government (Vlada Federacije)`, `Parliament (Parlament Federacije)`, `prime minister (premijer)`, `cantons,
  cities, municipalities`, `extra-budgetary funds (vanbudžetski fondovi)`, `extra-budgetary users (vanbudžetski korisnici)`, `fiscal
  coordination body of the Federation (…)`, `cantonal ministry of finance (…)`, `municipal and city finance services (…)`, `budget inspectors
  (budžetski inspektori)`. Funds and users outside the budget are different things (čl. 2 items 54 and 55): never one for the other.
  Where the text only says that something 'se vrši', the addressee is the role that does it (`authority preparing the budget`, `bodies that
  adopt the budget`, `bodies that execute the budget`, `bodies that keep budget accounts`), with the condition 'the text names no actor
  (passive)' where the role is not plain. A calendar (čl. 15, 30) is one norm per date. Lists have a norm for the lead-in and one per
  item; penal items are `prohibition` norms with `fine_min_km` / `fine_max_km`. Value keys besides these: `deadline_date` ('31 October', of the
  current year), `deadline_days_before`, `duration_days_max`, `duration_months_max`, `years_ahead`, `interval_months`, `fiscal_year`,
  `budget_year`, `percent_max`, `damage_percent_min`, `amount_min_km_federation`, `amount_min_km_canton`.
- Budget execution laws (MH-1843, the yearly FBiH Zakon o izvršavanju Budžeta Federacije BiH, 7/25 and 6/26; Bosnian) use the budget law's addressees and besides them
  `users of the budget funds (korisnici sredstava)` (the lists of divisions and codes that need a spending programme or a consent), `line ministries (resorna ministarstva)`,
  `implementers of projects (implementatori)`, `payers of public revenues`, `Guarantee Fund (Garancijski fond)`. A list of divisions has one norm per item, with `budget_division` as a
  string ('17/1701') and `economic_code` as a number (614400). Other value keys: `priority` (the order of payment), `financing_source_code`, `amount_km`, `amount_max_km`,
  `deadline_day_of_month`, `deadline_from`, `due_until`, `base_km`, `point`, `premium_km`, `commission_km`, `interest_km`. A ceiling 'ne može biti veći od' is a `prohibition` with `percent_max`.
- Debt law (MH-1081, the FBiH Zakon o dugu, zaduživanju i garancijama u Federaciji BiH 45/25; Bosnian) uses the budget law's addressees (`Ministry of Finance (Federalno
  ministarstvo finansija)`, `minister of finance (…)`, `Government (…)`, `Parliament (…)`, `cantonal ministry of finance (…)`, `municipal and city finance services (…)`,
  `extra-budgetary users (…)`, `extra-budgetary funds (…)`, `cantons, cities, municipalities`) and besides them `Federation, canton, city and municipality`,
  `city and municipality (grad i općina)`, `mayor of a city or municipality (gradonačelnik, načelnik)`, `city or municipal council (…)`, `public enterprises (javna
  preduzeća)`, `public health institution (…)`, `applicant for a guarantee (tražilac garancije)`, `issuer of a guarantee (izdavalac garancije)`, `creditor (povjerilac)`,
  `Guarantee Fund (Garancijski fond)`, `Ministry of Finance and Treasury of Bosnia and Herzegovina (…)`. A ban 'bez saglasnosti ne mogu' is a `prohibition` with
  the consent in `action`. Limits are `prohibition` norms with `percent_max`, the base (BDP, average regular revenues) in `action` and `years_averaged` for an average over
  years; the threshold from which a duty runs is `percent_gdp_from` (`percent_from` for average revenues), `percent_gdp_over` where it must be passed.
  Other value keys: `delay_days_over`, `duration_years_over`, `duration_years_under`, `duration_years_max`, `grace_years_max`, `years_consecutive`, `times_per_year`.
  'Na odgovarajući način primjenjuju kantoni, gradovi i općine' is an `obligation` of theirs to apply the articles named.
  - Its bylaws (MH-1091) add `bodies obliged to report (obveznici izvještavanja)`, `competent body of the issuer (nadležni organ izdavaoca garancije)` and
    `applicant for external debt (…)`. Items that are conditions or criteria are `definition` norms of the condition; a ground of refusal is a `permission` with the ground in
    `conditions`. Dash items have no `tač.`: one norm each on the paragraph. An annex of text with tables inside its paragraphs is cited by its name alone (`Prilog 2`),
    a norm per paragraph and table row; premium matrices use `percent_term_under_5_years`, `percent_term_5_to_10_years`, … . 'Active on 15 July' is `reference_date`.
- Yearly laws on the execution of the budget (MH-1836, MH-1842; the Federation and the cantons): where only the salaries were needed, `norms_partial` names the articles read. In the cantonal laws the base is a
  `definition` norm of `base for the calculation of salary (osnovica za obračun plaće)` with `amount_km`, `point`, `applies_from`, `applies_to`; an amount an amendment replaced is named in `conditions` and `meta.json`, never a norm of its own.
  - Whole cantonal laws (MH-1854; ZDK and SBK for 2026): addressees `government (Vlada Kantona)`, `minister of finance (ministar finansija)`, `Ministry of Finance (Ministarstvo finansija)`, `budget users (budžetski korisnici)` and the
    line ministries by their full names. A budget position with its transfers is a `definition` norm of `budget division N (…)` with `budget_division`; who allocates it (government, minister, programme, public call) is a `competence` or
    `obligation` norm of its own. Items 'aa)' to 'hh)' have no `tač.` form: one norm each on the paragraph, the item named in `addressee`, and a `coverage.jsonl` line where the quote is ambiguous. What an amendment changed
    is said in `conditions` with the day it came into force. A law of another year (MH-1863) takes the norms of its neighbour where the text is the same; every paragraph that differs is written anew.
- State aid laws (MH-2205, the state Zakon o sistemu državne pomoći u BiH 10/12, 39/20; Bosnian) use `State Aid Council (Vijeće za državnu pomoć BiH)`, `implementing bodies (organi za provođenje)` (the Council of Ministers, the governments of the
  Federation, Republika Srpska and Brčko through their bodies, čl. 4 st. 3; the text also says 'provedbena tijela'), `grantor of state aid (davalac državne pomoći)`, `member of the State Aid Council (član Vijeća)`, `Secretariat of the State Aid Council (…)`,
  `dissatisfied party (nezadovoljna strana)`, `Council of Ministers`. **`Council` alone in an `action` is the State Aid Council**, never the Council of Ministers. The stand-still rule ('isključivo nakon što to odobri Vijeće') is a `prohibition` for the
  grantor, its exceptions in `conditions`; a kind of aid the Council may approve is a `competence`, one the law itself approves a `definition`. A quorum is a `prohibition` with `count_min`, the majority a `definition` of a valid decision with `count_min`.
  Value keys: `period_years` (a term of office), `times_per_month_min`, `retention_years`, `limitation_years`, `limitation_from`, `interest_from`, `interest_until`, `deadline_days_max` (the longest period the Council may set), `deadline_date` ('30 June' each year, an ISO date once).
- State aid decrees of Republika Srpska (MH-2221, services of general economic interest and de minimis aid 111/20, notification 105/13, yearly report 54/14; Serbian in Cyrillic, 54/14 Bosnian) use the names of the state law (MH-2205) where the
  body is the same: `State Aid Council (Vijeće za državnu pomoć BiH)` also for 'Савјет', `grantor of state aid (davalac državne pomoći)`; besides them `grantor of de minimis aid (davalac de minimis pomoći)`, `beneficiary of de minimis aid (…)`,
  `undertaking (privredni subjekt)`, `ministry (Ministarstvo finansija RS)`, `applicant, the grantor of state aid (podnosilac prijave)`, `act of entrustment (akt o ovlašćenju)`, `this Decree`. A ceiling 'не може бити већи од' is a `prohibition` for the
  grantor with `amount_max_eur` and `fiscal_years` (the years counted together); what makes aid transparent, or compensation no state aid, is a `definition`, one norm per condition. Sub-items '1.' ('подтачка') and items 'а)' have no `tač.` form:
  further norms on the item or paragraph, the sub-item named in `action`. Value keys: `amount_over_eur`, `amount_under_eur`, `amount_eur_5_years`, `amount_eur_10_years`, `coverage_percent_min`, `duration_years_max`, `deadline_working_days`,
  `deadline_date` ('30 April' each year), `retention_years`, `retention_years_min`, `retention_fiscal_years`, `retention_from`. A printed form is cited by its name (`Prilog 1`), with norms only for what it asks beyond a blank to fill in.
- State aid bylaws of the state and the Federation (MH-2219, state decision on notices 64/13 and rules of procedure of the Council 4/17; FBiH decrees 104/13, 41/15, 27/18 on services, 22/25; Bosnian) use the names of the state law (MH-2205) and of the
  RS decrees (MH-2221) where the body is the same (`grantor of de minimis aid (…)`, `applicant, the grantor of state aid (podnosilac prijave)`, `act of entrustment (akt o ovlaštenju)`), `Ministry of Finance (Federalno ministarstvo finansija)` also for
  'Organ za provođenje', and besides them `chair of the State Aid Council (predsjedavajući Vijeća)`, `deputy chair of the State Aid Council (…)`, `collegium of the State Aid Council (Kolegij Vijeća)`, `head of the Secretariat of the State Aid Council (…)`,
  `minutes taker (zapisničar)`, `financial intermediary (finansijski posrednik)`, `this Decision`, `these Rules of Procedure`. A ceiling over any three years on a rolling basis has `period_years`, one over three fiscal years `fiscal_years`: not the same period.
  A condition of transparent aid is a `definition` that names its indent or sub-item in `action`. Other value keys: `deadline_days_before` (before a session), `count_min_per_people` (votes or members of each constituent people), `interval_months`.
- State aid decrees of the entities (MH-2222, the RS Uredba o namjeni, kriterijumima i uslovima za dodjelu državne pomoći 111/20; Cyrillic) use the state aid law's `grantor of state aid (davalac državne pomoći)` and `State Aid Council (…)`
  (the text's 'Савјет') and besides them `beneficiary of state aid (korisnik državne pomoći)`, `financial intermediary (finansijski posrednik)`, `urban development fund (…)`, `energy efficiency fund (…)`, `Republika Srpska`, `public investor (javni ulagač)`,
  `independent expert (nezavisni stručnjak)`, and the operators by sector. An aid that 'може се додијелити' is a `permission` of the grantor, its items `definition` norms of the condition (or an `obligation` of whoever must act); eligible costs are
  `definition` norms, one per item. **A ceiling is a `prohibition` for the grantor**: `percent_max` (intensity, of the eligible costs unless `action` names another base), `amount_max_eur` (per undertaking, project or both: in `action`), `amount_max_eur_per_year`; the size of the
  undertaking is in `conditions`. A bonus is a `permission` with `percent_points` (`percent_points_small`, `percent_points_medium`). Own contribution and private participation: `percent_min`. Other value keys: `basis_points`, `basis_points_min`, `duration_years_min` with
  `duration_years_min_sme`, `employees_under`, `annual_income_under_eur`, `assets_under_eur` (and `_km`), `passengers_under`, `capacity_under_mw`, `capacity_under_kw`, `interval_years_min`, `multiplier`. Sub-items '1.' and dashes have no `tač.` form: further norms on the item.
- State aid decree of the Federation on the same subject (MH-2252, 27/18; Bosnian, items a)) keeps the names and keys of MH-2222, also where the FBiH text words the role otherwise ('direktor' and 'rukovodilac fonda', 'mrežni operator'), so that the two decrees compare article by article;
  `Federation of BiH` is the addressee where the RS decree has `Republika Srpska`. Further value keys: `employees_min`, `employees_max`, `assets_max_eur`, `duration_months_over`, `interval_years` (a periodic review).
- State decision on de minimis aid (MH-2228, 70/26; Bosnian; the FBiH decree 22/25 follows the same EU regulation) uses the names and value keys of the RS de minimis decree (MH-2221: `grantor of de minimis aid (…)`, `beneficiary of de minimis aid (…)`,
  `undertaking (…)`, 'gross cash equivalent', `amount_max_eur`, `amount_eur_5_years`, `amount_eur_10_years`, `coverage_percent_min`, `percent_max`) and besides them `single undertaking (jedan privredni subjekt)` (the group of linked undertakings) and
  `financial intermediary (finansijski posrednik)`. The three years are any three years, not fiscal ones: `period_years`, never `fiscal_years`. That aid 'se smatra transparentnom' is a `definition` norm of the kind of aid (`aid consisting of loans`),
  one norm per condition ('condition of transparency: …'), the conjunction in `conditions`; sub-items '1)' under a letter have no `tač.` form and are named 'sub-item 1)' in `conditions`. Rules on calculating or counting aid are an `obligation` of the grantor.
  Other value keys: `credit_rating_min` ('B-'), `amount_under_eur` ('manji od'), `retention_years`, `interval_months`. The forms are cited `Aneks I`, ids `#aneks-I`, with norms only for what they ask beyond a blank.
