# Norm conventions: environment

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Environmental protection laws (MH-1629, the FBiH Zakon o zaštiti okoliša 15/21) use these addressees, with the act's own term in parentheses:
  `operator`, `operator of a plant, installation or warehouse that may cause major accidents`, `operator performing an activity dangerous to the
  environment`, `user of the environment` (korisnik okoliša, also for a passive duty of whoever uses it), `polluter`, `investor`, `applicant`
  (podnosilac zahtjeva, for an impact assessment or a permit), `applicant for environmental information`, `maker of the Study` (nosilac izrade Studije),
  `body preparing the strategy, plan or programme`, `public` (javnost), `interested party` (zainteresovana strana), `interested body`, `expert commission`,
  `Federal Ministry`, `cantonal ministry`, `Federal or cantonal ministry` (each for its own procedures), `competent ministry` (whichever is competent
  for the permit), `Federal Minister` (bylaws), `inspector`, `inspection body`; in the penal provisions `legal person`, `responsible person`,
  `natural person`, `natural person running a craft`. The general words of the README stay (`any person`, `party`, `authority`, `competent authority`).
- Value keys besides deadlines and fines (MH-1629): `permit_years` (how long a permit runs, or how often it is renewed), `threshold_percent_min_exclusive`
  (a change of more than that share of the original values), `inactivity_years_min_exclusive`, `interval_years`, `interval_years_max`,
  `interval_months_max` (between two inspections or revisions), `notice_days_min`, `deadline_days_before` and `deadline_months_before` (counted backwards,
  `deadline_from` begins with "before"), `deadline_months_min` (no earlier than), `period_years_min`, `free_pages`, `limitation_years`.
- Lists (MH-1629): duties, powers and offences one norm per item; the content of an act, request, permit, report or plan, the aims and scope of the law,
  and grounds that only together make one rule, one norm on the paragraph whose `action` or `conditions` names every item, with a `covered` record. A
  list of definitions printed with dashes gives one norm per term.
- Penal provisions (MH-1629): one `prohibition` per item with the fine of the lead-in; the provision in brackets after the offence goes into `refs` as
  printed, also where it seems to name the wrong one (say so in the leads, not in the norm).
- Water laws (MH-1631, the FBiH Zakon o vodama 70/06) use the addressees above and: `water agency` (agencija za vode, also printed "agencija za vodno
  područje"), `body competent for issuing water acts` (the agency, the cantonal ministry or the municipal body of čl. 139), `Federal Ministry` and `Federal
  Minister` (here of agriculture, water management and forestry), `federal minister competent for the environment`, `cantonal ministry competent for waters`,
  `owner or user of a water facility`, `owner or user of land`, `federal water inspector`, `advisory council of the water area`, `body preparing the water
  management plan`. The three water acts are `preliminary water consent` (prethodna vodna saglasnost), `water consent` (vodna saglasnost) and `water permit`
  (vodna dozvola). "Allowed only if" is a `prohibition` with the condition in `action`.
- Water laws, value keys (MH-1631): distances an activity must keep `distance_m_min` (with the reference point in `action`; several distances in one item get
  names of their own, `well_distance_outer_toe_m_min`), limits of competence `abstraction_l_per_s_min_exclusive` / `abstraction_l_per_s_max`,
  `inhabitants_min_exclusive` / `inhabitants_max`, `power_mw_min_exclusive` / `power_mw_max`, shares of a charge `…_share_percent`, `rate_percent`,
  `inactivity_years` (non-use that ends a right), `deadline_year` (a calendar year), `deadline_years_before`, `meetings_per_year_min`, `member_count`, `term_years`.
- Lists printed "1." have no `tač.` form: one norm per item on the paragraph, in the printed order (`.2` is item 2 only where the lead-in has no norm of its own).
- Air protection laws (MH-1630, the FBiH Zakon o zaštiti zraka 72/24) use these addressees besides `operator`, `inspector`, `legal person`, `responsible
  person` and the ministries: `Federal Hydrometeorological Institute (Federalni hidrometeorološki zavod)`, `canton`, `competent cantonal authority`,
  `municipality or city (jedinica lokalne samouprave)`, `authorised legal person`, `legal person measuring emission from stationary sources`, `reference
  laboratory`, `natural person running a craft (obrtnik)`, `court` (protective measures). A term the act defines is the addressee of its
  `definition`, the act's word in parentheses. A passive sentence that names no body is addressed to `competent authority`.
- Value keys of air laws (MH-1630): `sulphur_percent_max` and `sulphur_percent_max_exclusive` (share of mass), `moisture_percent_max_exclusive`,
  `heating_value_kj_kg_min_exclusive`, `power_kw_max`, `inhabitants_min_exclusive`, `interval_years`, `interval_years_max`, `count_per_year`,
  `count_per_month`, `plan_years_min`, `period_years` (how long a permit runs), `deadline_day_of_month`, `deadline_date_annual` (`07-31`),
  `ban_min_days`, `ban_max_months`, `applies_from`.
- Noise laws (MH-1630, the FBiH Zakon o zaštiti od buke 110/12): the main addressee is `owner of the noise source (vlasnik izvora buke)`, as the act defines
  it (whoever is responsible for the noise). Limits are `leq_day_dba_max`, `leq_night_dba_max`, `l1_dba_max` (exceeded 1% of the time) or, where day and
  night are not told apart, `leq_dba_max`; corrections of a measured level `leq_correction_dba`, `lamax_correction_dba`. Day and night are
  `day_from_hour`, `day_to_hour`, `night_from_hour`, `night_to_hour`; measuring rules `measurement_minutes_min`, `height_m_min`, `height_m_max`,
  `distance_m`, `distance_m_min`; an excess that starts a duty `excess_dba_min_exclusive`.
- Limits printed in tables that are not entries of `articles.jsonl` (MH-1630): one `prohibition` per row on the provision that makes the table binding,
  "(Tabela 1, A1) …" at the start of `action`, the numbers from the transcription in `meta.json`, and as `quote` the words that refer to the
  tables. The quote does not show the numbers: whoever cites one checks it against the source picture.
- Waste laws (MH-1632, the FBiH Zakon o upravljanju otpadom 33/03 to 72/24) add the addressees `waste producer` (proizvođač otpada), `producer` (proizvođač, where the
  provision speaks of the maker of a product), `producer and importer of products`, `waste holder` (vlasnik otpada), `seller`, `carrier` (prijevoznik), `depositor`
  (odlagač), `system operator` (operater sistema), `operator for waste collection`, `owner of the landfill`, `Environmental Protection Fund of the Federation`,
  `cantonal legislature` ("kantonalnim propisom"), and `body adopting implementing regulations` where "provedbenim propisom" names nobody (čl. 58 says who).
  Value keys: `storage_years_max`, `storage_before_treatment_years_max_exclusive`, `storage_before_disposal_years_max_exclusive`, `use_years_min_exclusive`,
  `quantity_kg_max`, `plan_years`, `permit_months_max`, `cantons_min`, `times_per_year`, `times_per_year_min`, `deadline_date_annual`.
- Secondary raw materials (MH-1657, the FBiH law 35/98 to 15/16): the general addressees, with `legal and natural persons`, `cantonal government`, `Federal Ministry (of Energy,
  Mining and Industry)` and, as the act names it, `federal association competent for the economy`; `interval_years` for the yearly balance.
- Fines for a repeated misdemeanour (MH-1632): a second norm on the same item with the higher range and the condition `repeated misdemeanour (ponovljeni prekršaj)`; read the
  conditions before comparing amounts. A criminal offence in such a law is a `prohibition` with the `prison_…` keys of `corpus/conventions/criminal-law.md`; a fine
  without an amount stands in `action`.
- Protection of national monuments (MH-1632, 2/02 to 51/07): the general addressees, with `Ministry (Federal Ministry of Physical Planning)`.
- Cultural goods (MH-2901, the RS Zakon o kulturnim dobrima 38/22) use `Institute (Republički zavod …)`, `Archive (…) or competent protection institution (…)`, the three together as `Institute, Archive or competent protection institution (…)`,
  `director of the Institute`, `minister`, `Ministry`, `owner (sopstvenik dobra)` (čl. 4 st. 1: anyone who possesses or uses the good; `owner (vlasnik) of the cultural good` where the text says vlasnik, čl. 82), `investor`, `contractor (izvođač radova)`,
  `holder of the approval (nosilac odobrenja)`, `leader of the research`, `legal person managing the cultural good`, `concessionaire`, `custodian (staralac)`, `body adopting the act of proclamation` (čl. 37 st. 3 to 6: by category). Where the text leaves out the Archive or the
  Institute, the addressee does too. Works that 'mogu se preduzimati ako se …' (čl. 43 st. 4, 51 st. 2) are a `prohibition` without each condition. The fine is only on the penal article's norm, whose `refs` name the duty, one norm per omission and kind of
  offender (as MH-1998, `corpus/conventions/misdemeanours.md`). Values: `age_years_min_exclusive` (older than 100 years), `interval_years_max`, `count_per_year_min`, `period_years_max`, `deadline_months_max` with `deadline_max_from` (the outer limit runs from another event).
- Hunting and freshwater fishing laws (MH-1633, the FBiH Zakon o lovstvu and Zakon o slatkovodnom ribarstvu) use these addressees: hunting:
  `hunting ground user (korisnik lovišta)`, `gamekeeper (lovočuvar)`, `hunting association union (Lovački savez)`, `bodies establishing hunting grounds`,
  `user of a special hunting ground`; fishing: `user of the fishing area (korisnik)`, `holder of the fishing right`, `fishing guard (ribočuvar)`, `anglers
  (ribiči)`, `Sport Fishing Union of the Federation (Savez)`, `legal persons registered for professional and scientific research …` (čl. 48); in both
  `Federal Minister`, `Federal Ministry`, `cantonal ministry`, `cantonal minister`, `government of the canton`, `federal inspector`, `cantonal inspector`.
  'Samo', 'ne može biti manje od' and a permit without which an act may not be done are a `prohibition` of the rest. Where the text names no actor, a
  condition says so.
- Value keys of these laws (MH-1633): `area_ha_min`, `area_ha_max` (also `_exclusive`, `_small_game`, `_large_game`), `altitude_m_min` / `altitude_m_max`,
  `share_percent_min_exclusive`, `share_min_exclusive` (a fraction as a string, "1/3"), `rounds_max` (of a weapon), `distance_m` and its forms, `percent_user`,
  `percent_canton`, `percent_federation`, `percent_municipality` (shares of a cost, a fee or damages), `times_per_year_min`, `period_from` / `period_to`
  (days of a year in words), `education_degree_min` (a string), `rank_min`.
- RS hunting law (MH-2903, `rs/zakon-o-lovstvu`): the addressees and value keys of MH-1633, with these differences. The items are `tač.`. `Minister` and `Ministry of Agriculture, Forestry and Water Management` decide what the
  cantonal or federal bodies decide in the FBiH law; new are `hunting association (lovačko udruženje)`, `hunter (lovac)`, `home hunter (matični lovac)`, `legal person or hunting ground user (pravno lice, odnosno korisnik lovišta)` (čl. 83
  and 84), `manager of public roads (upravljač javnih puteva)`. A bylaw or ruling the Minister issues is a `competence`; the bylaws with a time limit (čl. 87) are an `obligation` too. A penal item that only cites articles has one norm, the subject of
  the articles in brackets; the responsible person (st. 2) has one norm for all items. Shares of damages: `percent_republic`, `percent_municipality`, `percent_user`, `percent_road_manager`. Other new keys: `members_min`, `wire_rows_min`,
  `distance_m_max`, `distance_m_min_exclusive`. `rounds_max` 5 is the magazine still allowed (čl. 17 st. 1 tač. 6 bans more than five).
- Nature protection laws (MH-1652, the FBiH Zakon o zaštiti prirode 66/13) use these addressees besides the ministries and the Federal Minister: `Federal Institute for Nature
  Protection (Federalni zavod za zaštitu prirode)`, `owner or user of rights (vlasnik ili korisnik prava)`, `developer or user of natural goods (nosilac zahvata, korisnik
  prirodnih dobara)`, `management body of the protected natural value (organ upravljanja; …)`, `manager of the protected area (upravitelj zaštićenog područja)`, `owner of real
  property (vlasnik nekretnine)` (right of pre-emption), `finder (nalazilac)`, `holder of the permit or certificate`, `customs service (carinska služba)`, `customs declarant or
  consignee, or consignor`, `concessionaire (koncesionar)`, `injured party (oštećenik)` (damage by protected animals), `chief ranger or ranger`, `supervised person (nadzirano lice)`,
  `competent nature protection inspector` (federal or cantonal) and `federal nature protection inspector`.
- A lead-in that fines a natural and a legal person with different amounts (MH-1652): two norms per offence, one for each addressee, with `fine_min_km` and `fine_max_km`; the
  quote joins the words on the fine of that person and the offence.
- Value keys of nature protection laws (MH-1652): `trees_percent` (dead and old trees left standing), `pool_ha_min_exclusive`, `marsh_ha_min_exclusive`, `riparian_belt_m`,
  `length_m_min_exclusive`, `depth_m_max`, `rounds_max`, `period_months_max`, `period_days_min`, `plan_years`, `ects_min`, `experience_years_min`,
  `document_age_days_max`, `inspection_deadline_days` (the commission's own time limit, a condition of the claim), `deadline_date`.
- Nature protection law of RS (MH-2902, 49/24) uses the general addressees and those of MH-1652 where they fit, and: `Ministry (Ministarstvo za prostorno uređenje, građevinarstvo i ekologiju)`, `Institute
  (Republički zavod za zaštitu kulturno-istorijskog i prirodnog nasljeđa)`, `manager of the protected area (Upravljač)`, `body competent to declare the protected area (nadležni organ, čl. 60)`, `project developer
  (nosilac projekta)`, `legal person, entrepreneur or natural person`, `guard of the protected area (čuvar)`, `expert or scientific institution`. A passive sentence that names nobody has the condition "the text names no actor".
  "Allowed only", "on the basis of a permit" are a `prohibition` of the rest. A decision that is final but open to an administrative dispute gives two norms: no appeal (`prohibition`), the dispute (`permission`).
- Its fines (MH-2902): one norm per offence for the legal person; the paragraphs that fine the responsible person, the entrepreneur and the natural person for the same offences are one norm each, with the offences in `action` and `refs`.
  Value keys: `ban_min_days`, `ban_max_months` (protective measure), `period_days` (public inspection), `period_years_max`, `date_annual`, `speed_kmh_min_exclusive`, `copies`, `rounds_max`.
