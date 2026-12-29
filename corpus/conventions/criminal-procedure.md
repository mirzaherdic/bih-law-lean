# Norm conventions: criminal procedure law

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Criminal procedure (MH-1293, the FBiH Zakon o krivičnom postupku) names the **persons of the proceedings** so, whichever word the article
  uses ('tužilac', 'branilac' of the amending laws included): `court (sud)`, `judge for preliminary proceedings (sudija za prethodni
  postupak)`, `judge for the preliminary hearing (sudija za prethodno saslušanje)`, `single judge (sudija pojedinac)`, `judge (sudija)`,
  `president of the panel (predsjednik vijeća)`, `panel (vijeće)`, `panel of the appellate department (vijeće apelacionog odjeljenja)`,
  `Supreme Court of the Federation (Vrhovni sud Federacije)`, `prosecutor (tužitelj)`, `Chief Federal Prosecutor (glavni federalni
  tužitelj)`, `authorised official (ovlaštena službena osoba)`, `prosecutor or authorised official (…)`, `suspect (osumnjičeni)`,
  `accused (optuženi)`, `suspect or accused (osumnjičeni, odnosno optuženi)`, `counsel (branitelj)`, `injured party`, `party or counsel`,
  `parties`.
- For actions, records and delivery: `person undertaking the action (osoba koja preduzima radnju)`, `record keeper (zapisničar)`,
  `person heard (saslušana osoba)`, `process server (dostavljač)`, `recipient (primatelj)`.
- `body conducting the proceedings (sud, tužitelj ili drugi organ koji učestvuje u postupku)` is the addressee where the article is in the
  passive and more than one body may be bound ('mora se obavijestiti', 'odluke se saopćavaju'). It includes the court and the prosecutor:
  compare its norms with theirs. Where only the court can act, a passive sentence has `court (sud)`.
- Where an article names several judges by stage ('sudija za prethodni postupak, sudija za prethodno saslušanje, sudija, odnosno
  predsjednik vijeća'), the addressee lists them all; each acts in his or her stage (čl. 21 d) and e)), so two such norms do not overlap
  merely because both name the court.
- **Modality.** 'Nije dužan' is a `permission` not to act. 'Protiv rješenja nije dopuštena žalba' is a `prohibition` for `parties` ("appeal
  against …"), a further norm of the paragraph (as in the misdemeanour law). 'Ima pravo i dužan je' (prosecutor, čl. 45) is an `obligation`,
  with "(right and duty)" in the action where the right matters. Which court or judge decides, and which court has jurisdiction, is a
  `competence`. A judge's exclusion is a `prohibition` with one norm per ground.
- English words kept apart: `rješenje` procedural decision, `naredba` order, `presuda` judgment; `odbaciti` reject (inadmissible), `odbiti`
  refuse; `obustaviti` discontinue, `prekinuti` interrupt; `osnovi sumnje` grounds for suspicion, `osnovana sumnja` reasonable suspicion.
- Value keys: `penalty_years_max` / `penalty_years_min` (the penalty prescribed for the offence, a condition on the norm, not a penalty the
  norm imposes), `count` (judges, witnesses), `collateral_degree_max`, `in_law_degree_max`, `experience_years_min`, `hours_per_day`,
  `fine_max_km`, and the `deadline_…` keys with `deadline_from`.
- **Evidence and detention (MH-1294, čl. 65–161).** Further persons: `prosecutor or authorised official (tužitelj ili ovlaštena službena osoba)` questions the suspect and
  requests a search; `prosecutor or court (tužitelj, odnosno sud)` hears witnesses and orders expert examinations (each in its stage); `competent chief prosecutor (nadležni
  glavni tužilac)`, `witness`, `expert witness`, `forensic medicine expert witness (vještak sudske medicine)`, `police body (policijski organ)`, `court police (sudska policija)`,
  `detainee (pritvorenik)`, `administration of the institution (uprava ustanove)`, `president of the court (predsjednik suda)`, `Federal Minister of Justice (federalni ministar pravde)`.
- `pritvor` detention, `kućni pritvor` house detention, `lišenje slobode` deprivation of liberty, `dovođenje` bringing, `jamstvo` bail, `mjere zabrane` prohibitive measures,
  `posebne istražne radnje` special investigative actions, `naredba za pretresanje` search warrant.
- 'Na iskazu (dokazu) se ne može zasnivati sudska odluka' is a `prohibition` for the court ("base a court decision on …"), a norm beside the duty whose breach it follows. A
  measure allowed 'samo ako' is a `prohibition` with "unless …" ("except …") in the conditions; 'može … ako' is a `permission`.
- **Longest times.** 'Može trajati najduže' is a `definition` with `duration_months_max` or `duration_days_max` (years in months: 'dvije godine' 24) and `period_from`; a power to
  extend is a `permission` with `extension_months_max` (`count_max` where it may be used more than once). They are not `deadline_…` keys: compare them only with each other, on the same
  measure, stage and penalty. `penalty_years_above` is 'preko pet godina', `penalty_years_min` 'pet godina ili teža kazna'; `interval_months` a periodic review.
- **Investigation to reopening (MH-1295, čl. 228–349).** Further persons: `second-instance court (drugostepeni sud)`, the addressee of čl. 319–332, is the `panel of the appellate department`
  of čl. 25 st. 3 (compare the norms of both); `first-instance court (prvostepeni sud)` only where the article sets it against the second instance (čl. 331a, 340a), otherwise `court (sud)`;
  `appellant (žalitelj)`, `reporting judge (sudija izvjestitelj)`, `president of the appellate panel (predsjednik apelacionog vijeća)`, `opposing party (protivna stranka)`,
  `judge or president of the panel (sudija, odnosno predsjednik vijeća)` directs the trial, `judge or panel (sudija, odnosno vijeće)` decides where the article says 'vijeće'.
- `glavni pretres` / `glavna rasprava` main trial, `pretres` (second instance) hearing, `sjednica vijeća` session of the panel, `ukinuti` quash, `preinačiti` alter, `sporazum o priznanju krivnje` plea
  agreement, `prethodni prigovori` preliminary objections. 'Presuda kojom se optužba odbija' is a judgment rejecting the charge, though the verb is 'odbiti' (as in čl. 152 st. 2).
- What an indictment or an appeal contains, and what the court pronounces in a judgment or checks before accepting a plea, is an `obligation` per list item; grounds of appeal (čl. 311–315), the
  objections (čl. 248 st. 1) and the order of evidence (čl. 276 st. 2, with `order`) are `definition`s; each ground of reopening (čl. 343) is a `permission` of the court.
- Value keys: a time limit another person sets within a bound is `deadline_months_max`, `deadline_days_max` or `deadline_days_min` (čl. 240, 241, 263 st. 3); `adjournment_days_max` and
  `interruption_days_max` are the pauses after which a trial starts anew (čl. 266, 267); `duration_hours_max` is keeping persons at the scene.
- **Special proceedings and final provisions (MH-1296, čl. 350–459).** Further persons: `panel of Article 25 paragraph 6 (vijeće iz člana 25. stav 6.)`, the panel outside the main trial, where the article names it;
  `juvenile judge (sudija za maloljetnike)`, `panel for juveniles (vijeće za maloljetnike)`, `juvenile (maloljetnik)`, `guardianship authority (organ starateljstva)`, as for 7/14 (compare both laws' norms);
  `legal person (pravna osoba)`, `representative of the legal person (zastupnik pravne osobe)`; `person to whom the material gain was transferred and representative of the legal person` (čl. 414, 418);
  `convicted person (osuđeni)`, `judge designated for the matter (sudija koji za to bude određen)`, `person entitled to compensation (oštećeni)` (čl. 435–444: the person wrongly convicted or detained, not the injured party of
  the offence), `Federal Ministry of Justice`, `head of the institution (upravnik ustanove)`.
- `kazneni nalog` penal order, `sudska opomena` judicial admonition, `odgojna mjera` educational measure, `odgojna preporuka` educational recommendation, `brisanje osude` deletion of a conviction, `potjernica` wanted notice,
  `objava` announcement, `ustupanje gonjenja` ceding the prosecution. 'Ročište' in juvenile cases is a hearing, not the main trial.
- Transitional provisions (čl. 451–456) saying which law governs are `definition`s; only what a court or prosecutor must do is an `obligation`. Value keys: `limitation_years` with `period_from`, `period_years` with `period_from`
  (time after which a conviction is deleted or a petition may be repeated), `interval_days` / `interval_months` (periodic review or report), `age_years_below`, `amount_max_km` (a fine the prosecutor may request), `in_force_date`.
- **State and Brčko laws (MH-94).** The same persons, modalities and value keys, so the norms of the four laws can be compared by their wording. Further persons, state law: `third-instance panel (trećestepeno vijeće)`
  (čl. 317a). The state 'Tužitelj' is the Prosecutor's Office and its head: `prosecutor (tužitelj)`. Brčko law: `Basic Court (Osnovni sud)` and `Appellate Court (Apelacioni sud)` where the article names the court,
  `court (sud)` where it does not; `president of the Basic Court` / `… of the Appellate Court`; `chief prosecutor (glavni tužilac)`; `Judicial Commission of the Brčko District (Pravosudna komisija)`, which has the tasks of the
  FBiH ministry of justice. The Brčko text says 'vijeće apelacionog odjeljenja' in čl. 157 st. 4 and 186 st. 3 and the addressee keeps it; read it as the Appellate Court's panel. The third instance there is the Appellate Court (čl. 317b).
- **RS law (MH-2581).** The Zakon o krivičnom postupku Republike Srpske keeps the names above for the persons it shares with the FBiH law. Its own: `Supreme Court of the Republic (Vrhovni sud Republike)`,
  `panel of Article 24 paragraph 5 (vijeće iz člana 24. stav 5.)` (outside the main trial), `Chief District Prosecutor (glavni okružni tužilac)`, `Chief Republic Prosecutor (glavni republički tužilac)`,
  `injured party as prosecutor (oštećeni kao tužilac)`, `Minister of Justice of the Republic (ministar pravde)`, `Ministry of Justice of the Republic (Ministarstvo pravde)`, `person authorised to file the request (Article 351: …)`.
  - Second instance is `second-instance court (drugostepeni sud)`: the law has no appellate department. `zahtjev za zaštitu zakonitosti` is a request for the protection of legality.
  - Lists are lettered in Cyrillic (a, b, v, g, d, đ, e, ž, z, i, j, k), so an item's norm sits on its paragraph and `action` begins `(tač. v) `; `refs` writes `čl. 37 tač. đ`. A cited range (`t. a) do g)`) is written out item by item.
  - A right the law lists for the injured party (čl. 46a, 46ž) is a `permission` ending in "(right)". The order of evidence (čl. 276 st. 2) keeps the `order` key.
- **Legal assistance and the International Criminal Court (MH-2894, the two state laws).** The table WHO of `scripts/corpus/state_legal_assistance_norms.py`: `domestic judicial authority (domaći pravosudni organ)` (courts and
  prosecutor's offices of every level, čl. 2 tač. e) and `foreign judicial authority (…)`, `requesting state (država moliteljica)`, `sentencing state (…)`, `enforcing state (…)`, `Ministry of Justice of BiH` apart from `Minister of Justice of BiH`,
  `competent prosecutor's office in BiH (nadležno tužilaštvo)` apart from `Prosecutor's Office of BiH`, `person whose extradition is sought (…)`, `person whose surrender is sought (…)`, `BiH (Bosna i Hercegovina)` where only the state is named.
  - A ground on which assistance must be refused ('odbit će') is an `obligation`, on which it may be a `permission`; 'dozvoljava se samo', 'samo ako' is a `prohibition` with "unless …"; a precondition (čl. 34, 63 st. 1) is a `definition`, one per item.
  - Where the passive names nobody and another paragraph gives the decision to a body, the norm has that body with the paragraph in `refs`; else the likely body, and the conditions say "the text names no actor (passive)".
  - Value keys: `remaining_term_months_min` (the part of a sentence still to be served), `offence_prison_from_years`, `offence_committed_after` (a date), `duration_days_max` and `duration_months_max` for detention.
  - Articles of the Rome Statute are cited in `refs` as `Rimski statut čl. 17`: the Statute is not in the corpus.
- **Witness protection laws and the transfer of ICTY cases (MH-2882, the state laws).** The persons of the proceedings keep the names above. Further persons: `witness under threat or vulnerable witness`, `protected witness (zaštićeni svjedok)`,
  `applicant for the hearing of a protected witness (podnosilac prijedloga)`, `ICTY (MKSJ)`. Programme law: `Commission for the application of the programme (Komisija)`, `Witness Protection Department of SIPA (Odjeljenje)`,
  `head of the Department (načelnik Odjeljenja)`, `director of SIPA (direktor SIPA-e)`, `Chief Prosecutor or president of the Court of BiH (…)`, `witness or close person (svjedok, odnosno blisko lice)`, `person included in the programme (lice uključeno u program)`.
  - A passive sentence whose actor the act names elsewhere has that body as addressee. A longest confidentiality ('najviše 30 godina') is `duration_years_max` with `period_from`. 'Samo uz saglasnost' is a `prohibition` with "unless …"; grounds on which the programme ends or is interrupted are `definition`s, one per item.
- **Bylaws on juveniles, detention and electronic monitoring (MH-2967, five FBiH acts).** The persons keep the names of the parent law's norms: 'tužilac (za maloljetnike)' is `prosecutor (tužitelj)`, 'sudija' `juvenile judge (sudija za maloljetnike)`, both `prosecutor or juvenile judge (…)`,
  as in 7/14; the monitoring rulebook has those of the law on execution (`prison administration (…)`, `prison director (…)`, `convicted person (osuđeni)`). Further persons: `mediator (posrednik)`, in 7/14 čl. 26 st. 3 `authorised person of the social care authority`; `juvenile's legal representatives (…)`; `authorised expert of the prison (…)`.
  - House rules in detention: 'zavod' is `administration of the institution (uprava ustanove)` of the criminal procedure law, 'direktor zavoda' `head of the institution (direktor zavoda)`, its 'upravnik ustanove'; `guard of the institution (straža zavoda)`, `doctor of the institution (…)`, `chief duty officer (…)`.
    'Sud koji vodi krivični postupak' is `court (sud)`: by čl. 12 st. 2 the judge for preliminary proceedings, for the preliminary hearing, the judge or the president of the panel, whom ZKP čl. 158 and 159 list by name. Compare the two.
  - 'Mogu se posjećivati po odobrenju suda' is a `permission` with the approval as a condition; a sentence that wants an approval for each act is an `obligation` of the person who must have it. An appeal whose appellant is not named is a `permission` of the detainee, with that said in the conditions.
  - Value keys: `duration_minutes` (`_max`), `hours_per_day_min`, `days_per_week_min`, `count_per_week`, `interval_days`, `interval_months_max` (a report at least once a month), `hours_max` with `period_months` (work of a juvenile), `energy_dzula_per_day_min` as in the law on execution, `amount_km_per_day`.
- **State bylaws on costs, DNA samples and prisoners' submissions (MH-2961: 44/05, 35/07, 42/05; table WHO of `scripts/corpus/state_costs_dna_complaints_norms.py`).** Persons keep the names above, those of 42/05 the names of the state law on execution of sanctions (`criminal-law.md`, MH-2618).
  - Costs: what a person is due ('pripada', 'ima pravo') is a `permission` ("receive …", "is due …"); how an amount is fixed an `obligation` of the body conducting the proceedings, or a `competence` where the text names the body that decides; what a cost covers a `definition`.
    Counsel's fees are worded as those of the legal aid tariff 25/19 (`legal-profession.md`, MH-2941), so the two compare; that tariff has no Section I (war crimes). `points` are not KM: multiply by `amount_km` of čl. 37 (3 KM for čl. 18, 4 KM for čl. 28 to 36).
    Value keys: `points`, `points_per_hour`, `lines_max`, `lines_per_step` (the lines that earn the points again), `share_percent` (also of the price of petrol per km), `share_percent_max`, `distance_over_km`, `duration_hours_over`, `amount_max_km`.
  - DNA: who takes a sample is a `competence`, the presence of the official or the legal representative an `obligation`. Where the passive names nobody, the addressee is a role (`person collecting and taking the samples`, `body or institution holding the samples or results`): compare it with every body that can have that role.
  - Submissions: `body or official considering the submission (primalac predstavke)` answers them, inside or outside the prison. 'Po mogućnosti' and 'po pravilu' stay in the action or the conditions: such a norm is weaker than one without them.
