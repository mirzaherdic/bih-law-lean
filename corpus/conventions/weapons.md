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

- KS weapons law (MH-1670, the Zakon o nabavljanju, držanju i nošenju oružja i municije of Kanton Sarajevo 18/26) follows the MH-1644 rules, with `competent police department (nadležna policijska uprava)` as in MH-1643. Further
  addressees: `minister of health of Kanton Sarajevo`, `Police Administration (Uprava policije)`, `commission of čl. 11 st. 10` (assesses conditions, supervises), `commission of čl. 57` (seized and surrendered weapons),
  `authorised persons of the commission (…)`, `expert authorised organisation (stručna ovlaštena organizacija)`, `arms dealer (trgovac oružjem)`, `arms dealer or broker (…)`, `founder of a civilian shooting range (…)`,
  `founder or user of a civilian shooting range (…)`, `hunting organisation (…)`, `legal person managing a hunting ground (…)`, `natural person, legal person or craftsman`, `heir (nasljednik)`.
  - Numbered sub-items under a letter (čl. 5, 6): one norm each on `tač. a`, `.2`, `.3`, …, in the printed order; the action opens with the term or with `category A item 1):`. Offences aa) to ee) of čl. 79 have no `tač.` form:
    they are norms on `čl. 79 st. 1` whose action opens with "(tač. aa)".
  - 'Neće odgovarati' (čl. 85, amnesty) is a `definition` of `this Law`, as it names no proceedings; an offence 'postupi suprotno odredbama člana N' is one norm, `refs` naming the article and the action its subject in brackets.
  - Value keys beside those above: `powder_g_max`, `primers_max`, `voltage_v_min` / `_under`, `draw_force_n_min`, `draw_weight_lb_min`, `draw_weight_kg_min` / `_under`, `prison_years_min` (the penalty of the offence a condition names),
    `period_months_min`, `rounds_under`, `date_from`, `collector_count_min`.

- ŽP weapons law (MH-1665, the Zakon o oružju i streljivu of Županija Posavska 4/18, 11/22, 8/25; Croatian) uses these addressees: `competent police station (nadležna policijska stanica)`, `competent authority
  (nadležni organ)` where the text says so (čl. 10 st. 1 makes it the police station), `commission for approvals (Povjerenstvo iz čl. 18 st. 4)`, `Police Administration (Uprava policije)`, `chief of the Police
  Administration (načelnik policijske Uprave)`, `Ministry`, `minister (ministar unutarnjih poslova)`, `holder of a weapon (posjednik oružja)`, `weapon owner (vlasnik oružja)`, `applicant`, `legal person or craftsman`,
  `authorised arms dealer (pravna osoba iz čl. 46)`, `shooting organisation`, `association managing a hunting ground (…)`, `court (sud)`, `any person`, `this Law`.
  - Terms and modalities as for the ZDK law. 'Mogu se baviti … koji dobiju odobrenje' (čl. 46, 47, 53a, 55) is a `prohibition` to act without the approval.
  - Numbered sub-items under a letter (čl. 5, 7, 8 st. 1 a) are norms on `tač. a`, `.2`, …; the action opens with the term defined or with `category A item 1):`.
  - A misdemeanour article has a norm on the paragraph with its range, one per item, and one per conduct where an item joins several with their own reference. Items with two letters ('da)', 'ya)', 'aa)') are further
    norms on the paragraph, the item named in `action`. A blanket item ('Tko postupi protivno odredbama članka 6.') is one norm with the article in `refs`.
  - Value keys beside those above: `document_age_months_max`, `powder_g_max`, `age_under`, `voltage_v_over` / `_under`, `draw_force_n_min` / `_under`, `draw_weight_lb_min` / `_under`, `magazine_over`, `ban_months`, `made_before_year`.

- USK weapons law (MH-1643, the Zakon o oružju i municiji Unsko-sanskog kantona 15/21, 16/22) uses these addressees: `competent police department (nadležna policijska uprava)`, which decides on
  approvals and seizure, and `competent police station (nadležna policijska stanica)`, which issues weapon documents and certificates (keep the two apart); `Police Administration (Uprava policije)`,
  `minister (ministar unutrašnjih poslova USK)`, `police commissioner (policijski komesar)`, `commission for the assessment of conditions (…)`, `Commission for Supervision (Komisija za nadzor)`,
  `weapon owner (vlasnik oružja)`, `applicant (podnosilac zahtjeva)`, `arms dealer (trgovac oružjem)`, `broker (posrednik)`, `collector (…)`, `heir (nasljednik)`, `legal person or natural person
  registered for the activity`, `responsible person in the legal person`, `court`, `any person`, `this Law`.
  - Terms: `approval to acquire and possess` (odobrenje za nabavljanje i posjedovanje, decision valid six months), `approval for holding` (odobrenje za držanje, legal persons), `weapon licence` (oružni list),
    `permit to carry` (dozvola za nošenje), `certificate of reporting` (potvrda o prijavi, category C), `deactivation` (onesposobljavanje), `essential part` (bitan dio).
  - Numbered sub-items under a letter (čl. 2, 6) have no form of their own: one norm each on `tač. a`, `.2`, `.3`, …; the action opens with the term defined or with `category A:`.
  - A condition for an approval is an `obligation` of the applicant, one per item, with "for the approval …" in `conditions`; the authority's duty to issue it is a norm of its own on the paragraph.
    'Zahtjev će se odbiti' and 'će se oduzeti' are an `obligation` of the authority, with "the text names no actor" where it is silent.
  - An offence is a `prohibition` with the penalty in `values` and "criminal offence of the cantonal law" or "misdemeanour" in `conditions`; `refs` names the provision breached. A criminal offence has one norm
    per conduct, a misdemeanour one per item. An obligatory measure is an `obligation` of the court, one that 'može se izreći' a `permission`.
  - Value keys beside the general ones: `prison_max_years`, `ban_months`, `alcohol_over_g_kg`, `deadline_days_before` (counted back from the event), `deadline_date`, `waiting_months_min`, `residence_over_years`,
    `absence_months_over`, `count_over`, `retention_years`, `access_years_max`, `total_length_cm_max` / `_min` / `_under`, `barrel_length_cm_max`, `calibre_mm_min`, `rounds_max` / `_over`, `magazine_over`.

- TK weapons law (MH-1645, the Zakon o oružju i municiji of Tuzlanski kanton 3/25, 10/26; Croatian with Cyrillic insertions) follows the MH-1644 rules, with the MH-1643 words for the bodies it shares with the USK law:
  `competent police department (nadležna policijska uprava)`, which issues documents, decides on approvals and seizes; `competent police station (nadležna policijska stanica)`, which receives reports and handed-over weapons;
  `Police Administration (Uprava policije)`, the body above them (keep the three apart); `director of the Police Administration (ravnatelj Uprave policije)`, `minister (…)`, `minister of health (…)`,
  `commission (komisija prema pravilniku iz članka 9.)`, `supervision commission (komisija za nadzor)`, `arms dealer (trgovac oružjem)`, `broker (posrednik)`, `heir (nasljednik)`, `legal person or registered
  natural person (…)`, `responsible person in the legal person (…)`.
  - Terms: `approval to acquire and possess` (odobrenje za nabavljanje i posjedovanje), `approval to hold`, `approval to acquire for sale`, `weapon licence` (oružni list), `certificate of reporting`, `certificate for carrying` /
    `for transferring` (potvrda za nošenje / prenošenje), `permit to carry` (dozvola za nošenje), `essential part` (bitan dio), `deactivation` (onesposobljavanje), `alteration` (prepravljanje), `cold weapon` (hladno oružje).
  - 'Zahtjev će se odbiti', 'odobrenje će se ukinuti' and 'oduzet će se' are an `obligation` of the body competent for the approval, with "the text names no actor". A criminal offence has one norm per conduct, a misdemeanour one per item
    (cold weapons: carrying apart).
  - Value keys beside those above: `prison_min_months`, `ban_months`, `age_under`, `age_until`, `absence_months_over`, `count_over`, `rounds_over` / `_under_centre_fire`, `magazine_over`, `voltage_v_above` / `_under`,
    `document_age_days_max` / `_months_max`, `membership_months_min`, `retention_years`, `period_days` / `_months` / `_years` with `period_from`, `deadline_hours`, `times_per_year`, `validity` ("permanent").

- SBK weapons law (MH-1676, the Zakon o nabavci, držanju i nošenju oružja i municije 12/14, 9/15, 10/22) follows the MH-1644 rules and addressees, with `Ministry (Ministarstvo unutrašnjih poslova)`, `commander of the police station
  (komandir policijske stanice)`, `authorised arms dealer (ovlašteni trgovac oružjem)`, `organisation managing a hunting ground (organizacija koja gospodari lovištem)`, `heir (nasljednik)`, `supervision commission (komisija za nadzor)`.
  - Numbered points under a letter (čl. 3, 7) have no form of their own: one norm each on `tač. a`, `.2`, `.3`, …, as in the USK law; in čl. 7 the action opens with `category A item 1):`.
  - 'Zaštitna mjera' and 'sigurnosna mjera' that is obligatory is an `obligation` of the court, one that 'može se izreći' a `permission`.
  - Value keys beside those above: `calibre_mm_min`, `smooth_bore_gauge`, `rifled_calibre_mm_max`, `short_calibre_mm_max`, `small_bore_calibre_mm`, `blade_length_cm_max`, `centre_fire_rounds_under`, `total_length_cm_min` / `_under`,
    `made_before_year`, `market_from_date`, `certificate_age_months_max`, `absence_months_over`, `waiting_months_min`, `deadline_days_before`, `period_months_max`, `ban_min_months`, `in_force_days`, `applies_after_months`.

- BPK weapons law (MH-1671, the Zakon o nabavljanju, držanju i nošenju oružja i municije of Bosansko-podrinjski kanton 10/17 to 16/23, Cyrillic) follows the MH-1644 rules, with `competent police department (nadležna policijska uprava)` (čl. 9),
  the unit of the Police Administration that decides on approvals, documents and seizure. Further addressees: `natural person, legal person or entrepreneur (…)`, `legal person or entrepreneur (pravno lice i poduzetnik)`,
  `authorised weapons repairer (ovlašteni serviser oružja)`, `broker (posrednik)`, `founder of a civilian shooting range (…)`, `commission of čl. 19 (…)`, `commission of čl. 17 st. 1 item a) (…)`, `authorised persons of the supervising commission (…)`,
  `heir (nasljednik)`, `person concerned` (appeals and administrative disputes), `responsible person in the legal person, and entrepreneur (…)`.
  - Cyrillic items have no `tač.` form: one norm per item on the paragraph, `action` opening with `(item a)`, the letter in Latin (ц is c, х is h, ј is j); `refs` still writes `čl. 10 st. 4 tač. a`. Čl. 5 and 6 number their items
    under a letter: `item b) 20): …`, `category A item 3): …`. A penal paragraph opens with a `definition` that holds the range of the fine; each item repeats it in `values`.
  - Value keys beside those above: `rounds_over`, `voltage_v_max`, `document_age_months_max`, `count_min` / `_max`, `prison_min_months`, `ban_months`, `retention` and `validity` (words: "permanent", "unlimited", "indefinite"), `storage_years_over`, `days_after_publication`.

- ŽZH weapons law (MH-1666, the Zakon o oružju i streljivu 5/17, 16/18, 9/19, 2/21; Croatian) uses these addressees: `competent police department (nadležna policijska uprava)`, the local unit that decides,
  and `Police Administration (Uprava policije)`, which hears the appeals (keep the two apart), `Ministry (Ministarstvo unutarnjih poslova)`, `minister (ministar unutarnjih poslova)`,
  `police commissioner (policijski komesar)`, `commission for the assessment of conditions (povjerenstvo iz čl. 12 st. 5)`, `examination commission (Povjerenstvo iz čl. 13 tač. b)`, `weapons inspector (…)`,
  `applicant (podnositelj zahtjeva)`, `weapon owner (vlasnik oružja)`, `authorised arms dealer (ovlašteni trgovac oružjem)`, `legal person or craftsman (pravna osoba i obrtnik)`, `heir (nasljednik)`,
  `person concerned by the decision`, `court (sud)`, `any person`, `this Law`.
  - Terms, offences and conditions for an approval as in the ZDK and USK laws above. All offences are misdemeanours; the paragraph that fines the responsible person, the craftsman and the natural person is one norm naming all three.
  - 'Mogu se baviti pravne osobe i obrtnici koji … dobiju odobrenje' is a `prohibition` of the activity without the approval. 'Žalba nije dopuštena' and 'ne može se voditi upravni spor' are a `prohibition`, 'može
    se pokrenuti upravni spor' a `permission`, 'žalba ne odgađa izvršenje' a `definition` of this Law.
  - Further value keys: `deadline_day_of_month` (a monthly report), `deadline_days_before`, `powder_g_max`, `rounds_over`, `made_before_year`, `period_months_max`, `period_from`, `in_force_days_after_publication`.

- HNK weapons law (MH-1679, the Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu 5/17, 5/20) uses these addressees: `competent authority (nadležni organ)`, the local unit of the Police Administration (čl. 9 st. 1),
  `head of the competent authority (rukovodilac nadležnog organa)`, who signs the decisions, `Ministry (ministarstvo unutrašnjih poslova)`, `minister (…)`, `minister of health, labour and social welfare (…)`, `police officer (…)`,
  `applicant`, `weapon owner`, `legal person or entrepreneur (pravno lice i poduzetnik)`, `legal person (pravno lice)`, `shooting organisation or hunting association (…)`, `authorised arms dealer (…)`, `heir`, `court (sud)`, `any person`, `this Law`.
  - Terms, modalities and offences as for the ZDK and USK laws: 'može … samo' and 'može se baviti … koji' are a `prohibition`. A penal paragraph has a norm with the range, each item one more, and two where it joins duties of different
    kinds; verbs joined in one item ('nabavi, drži i nosi') stay one norm, except in the criminal offence of čl. 65 st. (1) a).
  - Items with two letters ('aa)', 'ab)') are further norms on the paragraph, the item named in `action` ('(tač. aa) …').
  - Value keys beside those above: `pistols_max`, `hunting_weapons_max`, `deadline_days_before`, `age_until`, `retention` and `validity` (words), `in_force_days_after_publication`.

- Kanton 10 weapons law (MH-1684, the Zakon o oružju i streljivu Hercegbosanske županije 7/26; Croatian) follows the TK law (MH-1645) closely and uses its words, with other bodies: `competent police station (nadležna policijska postaja)`
  does what the TK police department does, `Police Administration (Uprava policije)` decides on approvals for activities, and appeals go to the `Ministry (…)`. Further addressees: `police commissioner (policijski komesar)`,
  `commission (povjerenstvo prema pravilniku iz čl. 8 st. 6)`, `supervision commission (Povjerenstvo za nadzor)`, `weapons inspector (Inspektor za oružje)`, `organisation managing a hunting ground (…)`, `foreigner (stranac)`,
  `authorised repairer (person of čl. 57)`, `authorised deactivator (person of čl. 61)`, `holder of the approval for old weapons or of a collector's permit`.
  - 'Mogu se baviti … koje dobiju odobrenje' (čl. 54, 57, 59, 61, 65) is a `prohibition` of the activity without the approval. A misdemeanour item that joins conducts breaching different provisions has one norm per conduct; the
    paragraph has a `definition` with the range of the fine.
  - Further value keys: `alcohol_over_g_kg`, `validity_hours`, `magazine_over_long`, `count_max`, `access_years_max`, `retention` ("permanent"), `validity` ("indefinite").

- RS weapons law (MH-2900, the Zakon o oružju i municiji 26/16 to 67/26, Cyrillic) follows the MH-1644 rules, with `competent authority (nadležni organ)` for the Ministry's unit of čl. 10 and `competent police department (nadležna policijska uprava)` only in čl. 54 to 56. Further
  addressees: the table WHO of `scripts/corpus/rs_violence_weapons_norms.py`, among them `legal person or entrepreneur (pravno lice i preduzetnik)`, `authorised weapons repairer (ovlašćeni serviser oružja)`, `authorised training organisation (…)`, `person entrusted with a weapon (…)`,
  `holder of a permit to carry (…)`, `responsible person in the legal person, and entrepreneur (…)`, `person concerned` (appeals and disputes whose text names nobody).
  - Terms: `approval to acquire a weapon`, `weapon licence` (oružni list), `approval to hold a weapon` (legal persons), `permit to carry a weapon` (dozvola za nošenje), `certificate of reporting` (category C), `essential part` (bitni dio).
  - The points of the categories under `čl. 7 tač. 1` to `4` are norms `.2`, `.3`, … on that point; the action opens with `category A item 3:`. All offences are misdemeanours: the paragraph has a norm with the range, each point one more.
    'Mogu se baviti … koji dobiju odobrenje' is a `prohibition` without the approval; a weapon that 'postaje vlasništvo' of RS is a `definition`. An obligatory protective measure is an `obligation` of the court, the points left out of it a `prohibition`.
  - Further value keys: `rounds_min`, `count_over`, `count_min`, `count_max`, `count_members`, `count_ministry_min`, `count_experts_min`, `document_age_months_max`, `absence_days_over`, `weapons_max`, `deadline_hours_before`, `retention`, `in_force_days_after_publication`.
