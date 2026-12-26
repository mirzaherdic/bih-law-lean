# Norm conventions: bankruptcy and liquidation in Republika Srpska

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- RS Zakon o stečaju and Zakon o likvidacionom postupku (MH-2322; the codes are in `WHO` of `scripts/corpus/rs_insolvency_norms.py`) use these **addressees**: `court (sud)`,
  `bankruptcy judge (stečajni sudija)`, `bankruptcy trustee (stečajni upravnik)`, `temporary bankruptcy trustee (privremeni stečajni upravnik)`, `commissioner (povjerenik)` and `debtor (dužnik)` (restructuring),
  `bankruptcy debtor (stečajni dužnik)`, `creditor (povjerilac)` / `creditors (povjerioci)`, `bankruptcy creditor (stečajni povjerilac)`, `creditor with a right of separate satisfaction (razlučni povjerilac)`,
  `creditor with a right of exclusion (izlučni povjerilac)`, `creditor of the bankruptcy estate (povjerilac stečajne mase)`, `creditors' assembly (skupština povjerilaca)`, `creditors' committee (odbor povjerilaca)`,
  `body authorised to represent the debtor (…)`, `foreign bankruptcy trustee (strani stečajni upravnik)`; liquidation: `liquidation judge`, `liquidation trustee`, `liquidation debtor`, `owners of capital of the business entity`.
- **Judge or court**: the one the paragraph names. A passive sentence has whoever does the act elsewhere in the law, with the condition `the text names no actor (passive)`. One norm saying court and another judge
  is no contradiction by itself.
- **Effects** (rights that end, 'smatra se', payment ranks) are a `definition` with the thing affected as addressee. **Contesting legal acts**: each ground is a `permission` of `persons entitled to contest (čl. 139)`, the time
  before the proposal in `period_days`, `period_months` or `period_years`.
- **Contents** of a proposal, report, decision or plan: an `obligation` of who draws it up, one per item. What a plan may provide: a `permission` of `bankruptcy plan (stečajni plan)`.
- **Misdemeanours**: the fine is on the penal article only, a `prohibition` with the omission, `fine_min_km`, `fine_max_km` and the first condition "misdemeanour".
- **Restructuring** (čl. 27 to 52) stands before bankruptcy: its time limits and the bankruptcy ones are not compared unless a provision joins them.
- Value keys: `deadline_days` with `deadline_from`; `deadline_days_before` (before a hearing); `document_age_days_max`, `document_age_months_max`; `claims_share_min` ("1/5"), `creditors_min`; `reduction_percent`, `deposit_percent_max`,
  `first_sale_min_share`; `days_min` (blocked account).
- English words: `stečajna masa` bankruptcy estate, `unovčavanje` realisation, `dioba` distribution, `ispitno ročište` examination hearing, `izvještajno ročište` reporting hearing, `isplatni red` payment rank, `obustava`
  discontinuance, `zaključenje` conclusion, `prebijanje` set-off, `pobijanje` contesting, `predujam` advance, `odbaciti` reject, `odbiti` refuse.
