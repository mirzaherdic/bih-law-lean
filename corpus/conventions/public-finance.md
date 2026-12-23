# Norm conventions: public finance

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index at the end of `corpus/README.md`).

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
