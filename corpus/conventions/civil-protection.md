# Norm conventions: fire protection and civil protection

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Fire protection laws (MH-1716, the FBiH Zakon o zaštiti od požara i vatrogastvu 64/09, 77/25) use these addressees, with the act's own term in
  parentheses: `Federal Administration for Civil Protection (Federalna uprava civilne zaštite)`, `cantonal administration for civil protection (kantonalna
  uprava civilne zaštite)`, `municipal or city civil protection service (služba civilne zaštite)`, `Federal Ministry of the Interior (Federalno ministarstvo
  unutrašnjih poslova)`, `cantonal ministries of the interior (kantonalna ministarstva unutrašnjih poslova)`, `owner or user of a building or space (vlasnik
  ili korisnik građevine i prostora)`, `professional fire unit (profesionalna vatrogasna jedinica)`, `commander of the professional fire unit (starješina
  vatrogasne jedinice)`, `commander of a voluntary unit or of the unit of a legal person (komandir jedinice)`, `leader of the firefighting action
  (rukovodilac akcije gašenja požara)`, `professional firefighter (profesionalni vatrogasac)`, `voluntary firefighter (dobrovoljni vatrogasac)`, `voluntary
  fire association (dobrovoljno vatrogasno društvo)`, `fire union (vatrogasni savez)`, `insurance company (društvo za osiguranje)`, `citizen (građanin)`;
  `legal person or other institution` for 'pravno lice i druga institucija' and `legal person, state authority or other institution` where the text adds
  'državni organ'. In the penal provisions: `legal person`, `responsible person in the legal person or other institution`, `head of an administrative body,
  administrative organisation or other state institution`, `individual (pojedinac)`.
- Inspectors (MH-1716): the law has two inspections, so the addressee names the body. `cantonal inspector for fire protection or for firefighting (cantonal
  administration for civil protection)` and `federal inspector for fire protection or for firefighting (Federal Administration for Civil Protection)` for čl.
  146–149; `fire protection inspector of the federal or cantonal ministry of the interior (inspektor za zaštitu od požara)` for čl. 150–157.
- Several addressees of one duty stand in one norm, joined by '; ' ('općinski načelnik, odnosno gradonačelnik, a u kantonu vlada kantona'). Where the text
  names nobody ('potrebno je osigurati'), a condition says "the text names no actor (passive)".
- Lists (MH-1716): duties, tasks, objects under inspection and offences one norm per item; contents of a plan, contract, register or programme one norm
  naming every item, with a `covered` record.
- Value keys besides deadlines and fines (MH-1716): `power_mw_min_exclusive`, `power_mw_max`, `volume_m3_min_exclusive`, `volume_m3_max`,
  `weight_kg_min_exclusive`, `weight_kg_max`, `storeys_min`, `branches_min`, `education_degree_min` (the degree of schooling, 'III stepen'),
  `interval_months_max`, `interval_years`, `interval_years_max`, `deadline_month`, `supplement_percent_max` (on pay), `premium_percent` and
  `vehicle_premium_percent` (share of insurance premiums), `federation_percent`, `canton_percent`, `municipality_percent` and their `_voluntary_percent`
  (division of those funds), `insurance_months` for `worked_months` (insurance period counted with an increase), `waiting_years`, `shift_hours_max`.
- Cantonal fire protection laws (MH-1726, Srednjobosanski kanton 15/12) use the same addressees for the canton's bodies, in the singular: `cantonal
  administration for civil protection (Kantonalna uprava za civilnu zaštitu)`, `cantonal ministry of the interior (Ministarstvo unutrašnjih poslova)`,
  `municipal civil protection service (služba civilne zaštite)`, `cantonal government (Vlada Kantona)`, `cantonal assembly (Skupština Kantona)`; `fire
  protection inspector of the cantonal ministry of the interior (inspektor za zaštitu od požara)`. The inspectors of the cantonal administration keep the
  name above. Further value keys: `explosives_kg_max`, `liquid_litres_max` (fire watch), `passive_duty_percent` (payment for each hour of passive duty) and
  `supplement_percent` (a fixed increase of pay, where `supplement_percent_max` is a ceiling). A norm that sends to the federal law names it in `refs` by
  title and gazette number.
