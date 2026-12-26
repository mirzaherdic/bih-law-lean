# Norm conventions: bankruptcy and liquidation

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Bankruptcy and liquidation laws (MH-2321, FBiH and Brčko; `scripts/corpus/insolvency_norms.py` holds the codes) use these addressees: `court (sud)`,
  `bankruptcy judge (stečajni sudija)`, `bankruptcy trustee (stečajni upravnik)`, `temporary bankruptcy trustee (privremeni stečajni upravnik)`,
  `commissioner (povjerenik)` (pre-bankruptcy procedure), `bankruptcy debtor (stečajni dužnik)`, `debtor (dužnik)` (pre-bankruptcy procedure),
  `bankruptcy creditor (stečajni povjerilac)`, `creditor with a right of separate satisfaction (razlučni povjerilac)`, `creditor with a right of exclusion (izlučni povjerilac)`,
  `creditor of the bankruptcy estate (povjerilac stečajne mase)`, `creditors' assembly (skupština povjerilaca)`, `creditors' committee (odbor povjerilaca)`,
  `body authorised to represent the debtor (…)`, `liquidator (likvidator)` / `liquidation trustee (likvidacioni upravnik)`, `liquidation judge (likvidacioni sudija)`.
- **Judge or court**: the addressee is the one the paragraph names. Where it names none (passive), the bankruptcy judge or the court that does the act elsewhere in
  the law, with the condition `the text names no actor (passive)`. Do not call two norms contradictory only because one says court and the other judge.
- **Effects of the opening** (rights that end, contracts that end, what is taken to be so: 'smatra se') are a `definition` of `this Law`. A payment rank is one too.
- **Contesting of legal acts**: each ground is a `permission` of `persons entitled to contest (čl. 144)`, its period before the proposal in `period_days`, `period_months` or `period_years`.
- **What a plan, list or claim contains** is an `obligation` of who draws it up, one per item; what a plan may provide is a `permission` of `bankruptcy plan (stečajni plan)`.
- **Time limits**: `deadline_days` with `deadline_from`; `deadline_days_before` when counted back from a hearing; `document_age_days_max` for certificates; `estate_share_percent`,
  `reduction_percent`, `deposit_percent_max` for shares of a price.
- More English words: `stečajna masa` bankruptcy estate, `unovčenje` realisation, `dioba` distribution, `ispitno ročište` examination hearing, `izvještajno ročište` reporting hearing,
  `isplatni red` payment rank, `obustava` discontinuance, `zaključenje` closing, `prebijanje` set-off, `pobijanje` contesting, `predujam` advance.
