# Norm conventions: energy and communal services

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Electricity laws (MH-1454, the FBiH Zakon o električnoj energiji 60/23) use these addressees, each with the act's own term in parentheses:
  `Regulatory Commission`, `distribution system operator`, `system operator` (distribution or transmission), `closed distribution system operator`,
  `owner of the closed distribution system`, `electricity undertaking` (elektroenergetski subjekt, any holder of an electricity activity),
  `vertically integrated undertaking`, `licence holder`, `producer`, `supplier`, `public supplier`, `supplier of last resort`, `electricity trader`,
  `final customer`, `household customer`, `small electricity customer`, `active customer`, `citizens' energy community`, `aggregator`, `independent
  aggregator`, `energy storage operator`, `provider of electric vehicle charging services`, `system user`, `existing system user`, `network user`,
  `electricity inspector`, and `Federal Administration for Inspection Affairs` / `cantonal inspection administration` where competence is divided. The
  general words stay: `government`, `ministry`, `investor`, `applicant`, `owner of the real property`, `owner of the structure`, `party`, `responsible
  person`, `any person`. A passive sentence that names no actor is addressed to the body or person who performs it (`competent authority` where the text
  leaves it open); a right phrased as a duty towards customers ("krajnji kupci moraju biti obaviješteni") is an `obligation` of the supplier.
- Value keys of electricity laws (MH-1454), besides deadlines and fines. A key names its unit, and `_exclusive` marks a limit the text does not include
  ("manje od", "veće od"): `power_mw_max`, `power_mw_max_exclusive`, `power_mw_min`, `power_mw_min_exclusive`, `power_kw_max`, `power_kw_min_exclusive`
  (installed or connected power: the condition says which), `voltage_kv_min`, `voltage_kv_max`, `voltage_kv_max_exclusive`, `consumption_kwh_max`,
  `consumption_kwh_max_exclusive`, `customers_max_exclusive`, `employees_max_exclusive`, `revenue_km_max`; one key per kind of plant where a provision
  sets several (`hydro_mw_min_exclusive`, `thermal_mwt_min`, `wind_mw_min`, `solar_mw_min`, `solar_kw_min`, `other_mw_min`); `period_years`,
  `period_years_max`, `period_months_max`, `period_days_max`, `plan_years`, `extension_days` (added to a time for deciding),
  `disconnection_years_min_exclusive`, `outage_hours_min_exclusive`, `work_experience_years_min`, `deadline_date`, `applies_from`. Compare MW and kW keys
  only after converting them. A time counted backwards ("najkasnije 30 dana prije") has `deadline_from` beginning with "before".
- Lists in electricity laws (MH-1454): duties, powers and cases one norm per item; the content of an act, plan, contract, report or methodology one norm on
  the paragraph whose `action` lists every item, with a `covered` record. Items labelled "aa)" to "bbb)" have no `tač.` form in `article`: each is a
  further norm on the article or paragraph with "(tač. aa) …" at the start of `action`; `refs` cite them as `čl. 52 tač. aa`.
- Penal provisions of electricity laws (MH-1454): one `prohibition` per item with the fine of the lead-in and the provision breached in `refs`; one for the
  responsible person and one for craftsmen and natural persons on their own paragraphs, citing the paragraph of the offences.
