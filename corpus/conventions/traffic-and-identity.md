# Norm conventions: road traffic, identity documents and personal names

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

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

- Travel documents, the unique personal number and registers (MH-890, the state Zakon o putnim ispravama and Zakon o jedinstvenom
  matičnom broju and the FBiH Zakon o matičnim knjigama) add: `authority issuing travel documents (organ nadležan za izdavanje
  putnih isprava)`, `travel document holder (nosilac putne isprave)`, `competent authority for the personal number (nadležni
  organ)`, `diplomatic and consular offices of BiH (DKP)`, `Ministry of Foreign Affairs of BiH (MVP)`, `Ministry of Security of BiH`,
  `authority keeping the central records (organ nadležan za vođenje centralne evidencije)`, `parent, guardian or legal
  representative of the child`, `municipal or city registry service (organ uprave općine i grada nadležan za matične knjige)`,
  `municipality or city (općina, odnosno grad)`. Value keys: `validity_days`, `deadline_hours`, `deadline_years`, `max_years` (a
  protective measure), `min_stay_months`, `max_stay_months`, `register_number` (the two digits of a registration area in the JMB).
  The list of data entered in a register is one `definition` per item, its action naming each datum.

- Bylaws on travel documents and registers (MH-972, the FBiH Uputstvo o načinu vođenja matičnih knjiga and the state Pravilnik o cijeni
  putnih isprava and Uputstvo on the shorter time limit) add: `registrar (matičar)`, `head of the registry service (rukovodilac službe za
  matične knjige)`, `guardianship authority (organ starateljstva)`, `cantonal ministry (kantonalno ministarstvo unutrašnjih poslova)`,
  `inspector (inspektor za matične knjige)`, `spouses (bračni partneri)`, `municipal mayor or city mayor (općinski načelnik,
  gradonačelnik)`, and `this Uputstvo` / `this Pravilnik` for definitions. The FBiH Uputstvo is divided into points: `tač. N` is cited as `čl. N`.
- The FBiH rulebooks on inspection of registers, the electronic register base and entry of citizenship (MH-1025) add: `federal inspector
  (federalni inspektor)`, `cantonal inspector (kantonalni inspektor)`; `system administrator (administrator sistema)`, `administrator of the JCR
  system (administrator sistema JCR-a)`, `federal administrative bodies (federalni organi uprave)`, `bodies that keep a register system` where a
  passive clause names no one; `party (stranka)`, `Ministry of Civil Affairs (MCP)`, `Department for the Public Register of the Brčko Distrikt
  Government (…)`. "register system" is the matični registar (the electronic one), "register" a matična knjiga. A list of evidence is one norm
  with the letters of its items; the field tables of the electronic base (čl. 55–84) are one definition per article that lists the fields in
  Bosnian. `Law` in a condition is the act's own short name (Zakon).
- The FBiH rulebooks on the registrars' exam, training, technical protection and forms and the price decision (MH-1055) add: `candidate
  (kandidat)`, `exam commission (Komisija za polaganje stručnog ispita za matičara)`, `chair of the exam commission (predsjednik Komisije)`,
  `secretary of the exam commission (sekretar Komisije)`, `members of the exam commission`, `health institution (zdravstvena ustanova)`,
  `authorised doctor (ovlašteni ljekar)`, `death examiner (mrtvozornik)`, `expert body (stručno tijelo)`, `Government of the Federation (Vlada
  Federacije BiH)` and `printer (JP NIO Službeni list BiH)`, also where a passive clause only says how a form is made. Value keys: `paper_grams`,
  `sheet_count`, `copy_count`, `waiting_days`/`waiting_months` (not before), `min_experience_years`, `term_years`. Points of the decision: `čl. II st. 1
  tač. 3`, id `#cl-II-1-t3`.

- Citizenship (MH-1404, the FBiH Zakon o državljanstvu 34/16) adds: `child (dijete)`, `foreigner (stranac)`, `citizen of the Federation (državljanin
  Federacije)`, `stateless person or refugee (lice bez državljanstva i lice koje ima status izbjeglice)`, `applicant (podnosilac zahtjeva)`, `inspector
  (inspektor)`, `responsible person in the registry service or cantonal ministry (odgovorno lice)`. Acquisition or loss by force of law is a `definition` on `this
  Law`, a citizenship that 'može' be acquired a `permission`, each condition of naturalisation or release a `definition` ('condition of …'). `prebivalište` is
  'residence', `boravište` / `boravak` 'stay', `stalni boravak` 'permanent residence', `otpust` 'release', `odricanje` 'renunciation', `oduzimanje`
  'revocation'. Value keys: `age_from`, `age_over`, `age_under`, `age_max`, `min_stay_years`, `min_marriage_years`, `imprisonment_years_max`, `reference_period_years`,
  `residence_date`, `settled_from`, `settled_to`, `residence_years`, `waiting_days`.

- State bylaws on travel documents of 2009–2014 (MH-1023) add: `director of the Agency`, `minister (ministar civilnih poslova BiH)`, `official`,
  `proxy (punomoćnik)`, `police authority (policijski organ)`, `municipal registry authority (općinski organ)`, `authority issuing the travel
  certificate`, `court or prosecutor that imposed the ban (organ koji je izrekao mjeru)`, `person authorized for supervision (lice ovlašteno za
  vršenje nadzora)`. Value keys: `width_mm`, `height_mm`, `letter_height_mm`, `page_count`, `period_days`, `period_hours`, `period_months`,
  `score_min`, `score_max`. The fields of a form are one `definition` whose action lists them, with a `covered` record.

- Bylaws on the personal number, subsequent entry and special travel documents (MH-1024, thirteen state acts) add: `Service for
  Foreigners' Affairs (Služba za poslove sa strancima)` (as the aliens law), `Ministry of Security of BiH`, `applicant`, `refugee`,
  `stateless person`, `foreigner (stranac)`, `authority or institution applying for the passport (podnosilac zahtjeva)`, `competent authority of the local
  self-government unit (nadležni organ)` (subsequent entry), `authority that temporarily seized the document`, `authority requesting the
  seizure`, `proxy (punomoćnik)`; for definitions also the document itself (`travel document (putna isprava)`, `travel certificate for a
  foreigner (putni list)`, `confirmation of receipt and collection (potvrda)`). Value keys: `months_before_expiry`, `retention_years`,
  `deadline_days_min` (at least N days before), `return_hours`, `age_from`, `age_under`, `max_validity_days`, `in_force_days`. The data a
  form holds are one `definition` per part of the form, its action naming each datum and its quote the whole paragraph. An annex the act calls a list is the
  entry `Lista A` after the articles, cited as a whole (`#lista-A`; diplomatic passports).

- State citizenship law and guarantee rulebook (MH-1405) add: `competent authority of the entity (kompetentna vlast entiteta)`, `authority deciding on
  citizenship (nadležni organ)` where a passive clause names no one, `foreigner (stranac)`, `child (dijete)`, `former citizen of BiH`, `stateless person or
  refugee`, `Council of Ministers (Vijeće ministara BiH)`, and `Bosnia and Herzegovina citizenship` for how it is acquired or ends. Each condition of naturalisation is an
  `obligation` on the applicant, the kind of acquisition in `conditions`. Value keys: `age_from`, `age_until`, `age_under`, `age_over`, `min_residence_years`,
  `min_marriage_years`, `deadline_weeks`, `effect_after_months`, `validity_years`.

- State rulebooks on evidence, records and persons of special benefit (MH-1415) add: `person of special benefit to BiH (lice od naročite koristi)`,
  `Presidency of BiH (Predsjedništvo BiH)`, `person admitted on the initiative of the Presidency of BiH`, and a record itself (`record of acquiring
  citizenship (evidencija sticanja državljanstva BiH)`, …). Each accepted proof of a condition is a `definition`, a duty to produce or obtain one an
  `obligation`, a waiver a `permission`. The data a record holds are one `definition` that lists each datum. `refs` name the Law's articles by the numbers of
  22/16. Value keys: `min_language_level`, `period_from`, `period_to`, `in_force_days`.
  The Uputstvo on the central record (MH-1428) uses the same words, `citizen (državljanin)` for the rights to one's data, and `in_force_days` 0 for the day of publication.

- Agency for identification documents (MH-1714, the state law 56/08) adds: `source authority (izvorni organ)`, `receiving authority (prijemni organ)`, `authority submitting
  the request (organ koji podnosi zahtjev)`, `director of the Agency`, `deputy director of the Agency`. `evidencija` is 'register', `centralna evidencija` 'central register'.
  A task, document or register of the Agency is one `competence` per list item; each ground on which data are transferred is a `permission` of the authority that asks.
  Value keys: `retention_years`, `min_experience_years`, `term_years`, `imprisonment_months_exceeding`, `in_force_days`.

- State rulebooks on the registers of the Agency for identification documents (MH-1720) add: `source authority (izvorni organ)`, `receiving authority
  (prijemni organ)`, `director of the Agency`, `legal person with permanent access (pravno lice)`, `administrator (nadležni administrator)`, `employee with
  access to the registers (zaposlenik)`, `Central Election Commission of BiH`, and each register itself for its purpose, links and content (`register of driving
  licences (evidencija o vozačkim dozvolama)`, …). `stalni pristup` is 'permanent access', `povremeni pristup` 'occasional access', `the Law` in an action the
  Agency's law (56/08). The data a register holds, and those that may be transferred (a `permission` of the Agency), are one norm per article whose action names each
  datum, with a `covered` record. Value key: `change_interval_months`.

- State bylaws on access to the Agency's systems, its fee and the protection of personal data (MH-1733) add: `user (korisnik)`, `payer of the fee`, `legal person with permanent access
  (pravno lice)`; `controller (kontrolor)`, `processor (obrađivač)`, `person carrying out processing (izvršilac)`, `administrator of the data collection (administrator zbirke
  ličnih podataka)`, `Agency for Personal Data Protection (…)`. Value keys: `fee_km`, `deadline_day_of_month`, `interval_months`, `min_retention_years`, `password_min_characters`,
  `password_change_max_months`, `inactivity_max_minutes`, `failed_attempts`.

- RS citizenship law and the dual citizenship treaties (MH-1761) add: `citizen of Republika Srpska`, `foreigner married to a citizen of Republika Srpska`, `contracting states`, `dual citizen`,
  `this Agreement`, `Commission`. Value keys: `emancipation_age_from`, `reference_date`, `stay_days_over`, `min_stay_years_spouse`, `expulsion_years`, `removal_years`, `notice_months`,
  `interval_months`, `count_max`.
  The two RS rulebooks 86/14 (MH-1767) use the same words and those of MH-1405 and MH-1415, with `ministry (Ministarstvo uprave i lokalne samouprave)`, `record of issued guarantees` and, for the
  form's clause on revocation and remedy, norms on `Prilog 1`.

- State bylaws on biometric data for identity cards, exchange with the Agency and records of the Court Police (MH-2916) use the words of MH-870 and MH-1023, with `official (službeno lice)` also for the
  'referent na lokaciji', and add: `Court Police of BiH (Sudska policija BiH)`, `authorised officer of the Court Police (ovlašteni službenik Sudske policije)`, `commander of the Court Police (zapovjednik, komandir
  Sudske policije)` and, for its contents, each book itself (`book of orders (Upisnik naredbi)`, `book of detained persons (Upisnik zadržanih lica)`, `record of detained persons (Evidencija zadržanih lica)`). A drawing the
  act makes binding is one `obligation` on `Prilog 1`. Value keys: `period_months`, `score_min`, `score_max`, `distance_min_m`, `distance_max_m`, `angle_under_degrees`, `rows_min`, `copy_count`, `retention_years`.
