# Norm conventions: weapons and ammunition

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Cantonal weapons laws (MH-1644, the ZDK Zakon o nabavljanju, držanju i nošenju oružja i municije 9/13, 1/14, 13/18) use these addressees: `competent police station
  (nadležna policijska stanica)`, `police commissioner (policijski komesar)`, `minister (ministar unutrašnjih poslova)`, `head of the police station (rukovodilac policijske stanice)`,
  `police officer (policijski službenik)`, `applicant (podnosilac zahtjeva)`, `natural person (fizičko lice)`, `legal person (pravno lice)`, `natural or legal person`, `craftsman (obrtnik)`,
  `legal person or craftsman (pravno lice i obrtnik)`, `weapon owner (vlasnik oružja)`, `holder of a weapon (imalac oružja)`, `authorised arms dealer (…)`, `shooting organisation (streljačka
  organizacija)`, `organisation managing a hunting ground (organizacija koja gazduje lovištem)`, `founder of a civilian shooting range (…)`, `court (sud)`, `any person`, `this Law`.
  - Terms: `approval to acquire a weapon` (odobrenje za nabavljanje), `approval to hold a weapon` (odobrenje za držanje, legal persons), `weapon licence` (oružni list, natural persons),
    `certificate of reporting` (potvrda o prijavi). 'Snajper' is `sniper` and means the optical sight where the law defines it so (čl. 6 st. 1 tač. j).
  - A condition for an approval is an `obligation` of the applicant, one per item, with "condition for …" in `conditions`; the police station's duty to issue the approval is a norm of its own.
    'Može samo' and 'samo ako' are a `prohibition` with the exception in the action. 'Ne može se voditi upravni spor' is a `prohibition`, 'može se voditi' a `permission`, for the person concerned.
  - A category list is one `definition` per item (`category B item 5): …`), as the categories decide which penal provision applies.
  - A criminal offence or misdemeanour is a `prohibition` with the penalty in `values`, one norm per item and one per conduct where an item joins several; the paragraph has a norm of its own with the
    same penalty. `conditions` says "criminal offence of the cantonal law" or "misdemeanour". `refs` names the provision breached; a wrong reference is said in `conditions` and `refs` names the provision meant.
    A security or protective measure that is obligatory is an `obligation` of the court.
  - An amnesty ('neće se pokretati … postupak') is a `prohibition` to start proceedings, with its limits of time in `conditions`.
  - Value keys: `prison_max_years`, `fine` ("alternative"), `fine_min_km`, `fine_max_km`, `ban_max_months`, `age_min`, `age_over`, `period_years`, `validity_years`, `validity_months`, `validity_from`, `deadline_date`,
    `persons_max`, `absence_years_over`, `period_days_max`, `period_years_max`, `period_months`, `rounds_max`, `barrel_length_cm_max` / `_over`, `total_length_cm_max` / `_over`, `calibre_mm` / `_max` / `_over`,
    `energy_j_min` / `_under`, `speed_m_s_min` / `_under`, `draw_force_n_over` / `_under`, `draw_weight_lb_over` / `_under`.
