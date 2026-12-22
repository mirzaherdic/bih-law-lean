# Norm conventions: road traffic, identity documents and personal names

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index at the end of `corpus/README.md`).

- Road traffic law (MH-870, the state Zakon o osnovama sigurnosti saobraćaja na putevima) uses these addressees: `driver`,
  `road user (učesnik u saobraćaju)`, `pedestrian`, `vehicle owner`, `road manager (institucija koja upravlja putevima)`,
  `authorized official (ovlašteno lice)`, `competent authority (nadležni organ)`, `authority issuing driving licences`,
  `authority for internal affairs (organ nadležan za unutrašnje poslove)`, `minister (ministar komunikacija i prometa BiH)`,
  `undertaking or other legal person`, `candidate for driver (kandidat za vozača)`, `driving instructor (instruktor vožnje)`,
  `driving school (autoškola)`, `health institution`, `organizer (organizator)`, `this Law` for definitions. A misdemeanour is a
  `prohibition` on the person fined with `fine_min_km` and `fine_max_km`, or `fine_km` for a fixed fine. Other value keys:
  `penalty_points`, `ban_min_months`, `ban_max_months`, `alcohol_over_g_kg`, `max_speed_kmh`, `min_age_years`, `min_distance_m`,
  `max_power_kw`, `min_engine_cm3`, `max_engine_cm3`.

- Identity cards and personal names (MH-870, the state Zakon o ličnoj karti and the FBiH Zakon o ličnom imenu) use:
  `citizen (državljanin)`, `competent authority for identity cards (nadležni organ)`, `Agency (Agencija za identifikacione
  dokumente)`, `Ministry of Civil Affairs (MCP)`, `displaced person (raseljeno lice)`, `returnee (povratnik)`, `registrar (matičar)`,
  `guardianship authority (organ starateljstva)`, `parents`, `applicant`, `cantonal ministry (kantonalno ministarstvo unutrašnjih
  poslova)`, `ministry (Federalno ministarstvo unutrašnjih poslova)`. Value keys: `age_over` and `age_under` (years), `validity_years`,
  `deadline_days`, `deadline_months`, `fine_min_km`, `fine_max_km`. A penal provision that fines two kinds of person names both, joined
  by 'or'.
