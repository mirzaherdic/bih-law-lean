# Norm conventions: indirect and direct taxes

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"), moved here unchanged by
MH-638. Read it, after the README, to extract norms from acts of this kind; notes on single acts are in
`corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Tax acts (MH-76, the tax bylaws; the same words as MH-75 drafted for the tax laws) use these addressees where they
  fit: `taxpayer` (the act's own term follows: porezni obveznik, poreski obveznik, obveznik PDV-a, obveznik akcize,
  obveznik indirektnih poreza), `registered taxpayer` (registered in the VAT or indirect taxes register), `tax
  authority` (with its name: Uprava za indirektno oporezivanje, Porezna uprava FBiH, Poreska uprava RS, Porezna uprava
  Brčko distrikta; its regional centre or branch office (regionalni centar, kantonalni porezni ured, ispostava) follows
  where the bylaw names it), `tax inspector` (inspektor), `official` (ovlašteno službeno lice), `director` (direktor of
  the tax authority), `Governing Board` (Upravni odbor UIO), `withholding agent` (isplatilac / platilac prihoda who
  withholds tax), `employer`, `tax debtor` (porezni dužnik), `guarantor` (jamac / garant), `bank`, `importer`,
  `exporter`, `producer`, `recipient of supply`, `minister`, `ministry`, `government`, `court`, `responsible person`,
  `any person`, `other authority` (other public bodies that must supply data). Bylaws add `excise warehouse keeper`
  (ovlašteni držalac akciznog skladišta), `related persons` (povezana lica / povezane osobe), `requester of an
  opinion` (podnosilac zahtjeva za mišljenje) and `applicant` (podnosilac zahtjeva for a certificate, a refund or
  registration). Value keys besides deadlines and fines: `rate_percent` (a tax rate), `percent` / `percent_max` /
  `percent_min` (other shares), `threshold_km` (a registration, turnover or exemption threshold), `amount_km` /
  `amount_km_max` / `amount_km_min` (other fixed sums, per unit where the action says so), `amount_eur`,
  `interest_percent`, `count`, `count_max`, `age_years`, `period_days` (e.g. 183 days of stay), `period_months`,
  `period_years`, `period_years_min` / `period_years_max`, `hours_per_month_max`, `retention_years_min`,
  `applies_from` (an ISO date). A tariff (an excise table, a rate schedule, an amortisation group) is one norm per rate.
  The bylaw conventions of MH-70 apply: Cyrillic quotes stay Cyrillic with Latin terms in parentheses, passive
  provisions name the body that acts, the content of a form or register is one norm on the paragraph, alternative
  cases one norm each; a provision that restates the law it implements is extracted like any other, the law cited in
  `refs` ("Zakon o porezu na dobit čl. 12") where the bylaw names it.
- State law on free zones (MH-2242, 99/09): addressees `founder of the free zone (osnivač slobodne zone)`, `user of the free zone (korisnik slobodne zone)`, `free zone (slobodna zona)` where the text says what the
  zone must be or when it starts or ends and names no actor, `ministry (Ministarstvo vanjske trgovine i ekonomskih odnosa BiH)`, `Commission for establishing the conditions for starting work (…)`, `Council of Ministers
  (…)`. The export share is `percent_min` with `period_months`; a yearly date `deadline_month_day`. The lead-in of a list has its own norm.
- Law on the Indirect Taxation Authority (MH-1514, state 89/05; Bosnian) uses the tax addressees `tax authority (Uprava za indirektno oporezivanje)`
  (with `head office (Glavni ured)` or `regional centre (regionalni centar)` where the text gives the work to one), `Governing Board (Upravni odbor
  UIO)`, `director (direktor UIO)`, `official (ovlašteno službeno lice)`, `tax inspector (inspektor)`, and for the staff the labour ones: `worker
  (zaposleni)` for all staff (čl. 2 st. 1 tač. a), `civil servant (državni službenik)` or `employee (zaposlenik)` where the text names one group,
  `trainee (pripravnik)`, `trainee civil servant (stažista)`, `direct superior (neposredni rukovodilac)`, `first-instance disciplinary commission (…)`,
  `second-instance disciplinary commission (…)`. A list has a norm for its lead-in and one per item; items 'aa)' and 'bb)' have no `tač.` form and sit
  on the paragraph, '(item aa)' in `action`. Serious breaches of duty (čl. 58 st. 2) are `prohibition` norms. The powers of čl. 29 ('pravo i obavezu')
  are `competence`. 'Failure results in disciplinary liability' is a `definition`. Passive provisions carry 'the text names no actor (passive)'. Value
  keys: `validity_months`, `interval_months_max`, `interval_months_below`, `months`, `months_below`, `extension_months`, `period_months`,
  `period_months_max`, `period_years_max`, `absence_days_above`, `percent_min` / `percent_max` (of a monthly salary), `deadline_months_max`.
- State indirect tax laws (MH-1808: VAT, excise, indirect tax procedure, enforced collection, the indirect taxation system) follow the words above. A
  passive provision whose actor the law names elsewhere has that addressee; otherwise `other authority`; the condition says 'the text names no actor (passive)'.
  Misdemeanours are `prohibition` norms, one per point: `fine_km`, `fine_min_km`, `fine_max_km`, and for a fine set as a share of the tax `fine_percent`,
  `fine_min_percent`, `fine_max_percent`; an increase or reduction of a fine is `percent`. Limitation is `limitation_years`, working days
  `deadline_working_days`, the longest deferral `period_years_max`, a further period `extension_months`, a small brewery's output `production_hl_below`.
  'Nije nadležna za' is a `definition`. VAT law lists are printed '1.' and have no `tač.` form: norms sit on the paragraph.
- Entity laws on free zones (MH-2256, FBiH 25/22, RS 15/21) follow the state law (MH-2242): addressees `founder of the free zone (osnivač slobodne zone)`, `user of the free zone (korisnik slobodne zone)`, `free zone (slobodna zona)`. Further ones:
  `company managing the free zone (privredno društvo za upravljanje slobodnom zonom)`, `government (Vlada …)`, `ministry (Federalno ministarstvo trgovine)`, `ministry (Ministarstvo privrede i preduzetništva Republike Srpske)`. Conditions of the consent and
  documents are one `obligation` per item; contents of the founding act and of the report one `definition` with a `covered` record. Values: `percent_min` with `period_months`, `deadline_month_day`, `fine_min_km` / `fine_max_km`.
- Decision implementing the state customs policy law (MH-2246, state 13/19; čl. 23 to 42, 103 to 129, 558 to 566; the other parts follow the same words) uses the addressees of the law. Further ones: `this Decision`, `carrier (prijevoznik)`,
  `economic operator (…)`, `person lodging the entry summary declaration (…)`, `airline or shipping company not established in BiH (…)`, `carrier of the active means of transport or its representative (…)`. A criterion for the AEO status is a
  `definition` of the criterion (the lead-in) and an `obligation` of the `applicant` per item, 'to meet the criterion of st. 1' and 'cumulative with the other items' in its conditions. Goods exempt from the entry summary declaration are a
  `definition` of the duty, one per item. `temporarily suspend` is 'privremeno ukinuti', `revoke` the suspension 'opozvati', `withdraw` the authorisation 'ukinuti'. A provision of the law is cited in `refs` as 'Zakon o carinskoj politici u BiH čl. N',
  an annex as 'Prilog N'. Provisions suspended by čl. 566 st. 2 say so in `conditions`: whole articles 'applies only from the day …', others 'so far as it relates to the entry or exit summary declaration, applies …' (script, '@').
  Value keys: `deadline_hours` with `deadline_from` 'before …' (a latest moment before an event), `extension_days`, `period_years_below` (a firm founded less than three years ago), `hours_below`, `in_force_days`.
- Disciplinary rulebook of the Indirect Taxation Authority (MH-1848, state 6/20) follows the law on the Authority above. Further addressees: `president of the disciplinary commission
  (predsjednik komisije)`, `president or member of the disciplinary commission (…)`, `initiator of the procedure (pokretač postupka)`, `person competent to conduct the procedure for a light
  breach (…)`, `head of the worker (rukovodilac)`, `human resources section (…)`, `damages commission (Komisija za štete)`, `second-instance damages commission (…)`. A light or serious breach
  is a `prohibition` norm per point, on `worker (zaposleni)`; the class is in `action`. Value keys: `absence_working_days_max` / `absence_working_days_above` (in a month), `damage_km_max` /
  `damage_km_above`, `members`, `count_min`, `period_months_min` / `period_months_max`, `deadline_working_days`, `deadline_days_min` / `deadline_days_max`, `deadline_from`.
- State customs policy law (MH-2232, state 58/15; čl. 1 to 70, the other parts follow the same words) uses `customs authority (carinski organ)`, which is the Indirect Taxation Authority (čl. 4 tač. f), as in the
  customs misdemeanours law (28/22), and `customs office (…)` with its kind (`of entry`, `of import`) where the text gives the act to one. Further addressees: `declarant (deklarant)`, `representative (zastupnik)`,
  `authorised economic operator (…)`, `holder of the goods (imalac robe)`, `holder of binding information (…)`, `person who brought the goods in or took over responsibility for their transport (…)`, `person entitled
  to assign a customs-approved treatment to the goods (…)`. 'Provedbenim propisom propisuje se' is a `competence` of the `Council of Ministers (…)` with `čl. 276 st. 1` in `refs`, the article that names it. A
  definition of čl. 4 has the addressee `this Law` and the term with its Bosnian words in `action`; items 'aa)' to 'ar)' have no `tač.` form and sit on the article, '(item aa)' in `action`. What enters the
  customs value (čl. 40) is an `obligation` to add, what does not (čl. 39 st. 2, 40 st. 5, 41 st. 1) a `prohibition`, one per item. Where a passive provision names no one and no other article does, the addressee is
  read from the context and the condition says 'the text names no actor (passive)'. Value keys: `distance_km` (border zone), `validity_years`, `retention_years_min`, `deadline_working_days_max`.
- The same decision, čl. 184 to 226, 447 to 468 and 491 to 496 (MH-2247) adds the addressees `holder of the authorisation (imalac odobrenja)`, `authorised exporter (odobreni izvoznik)`, `exporter (izvoznik)`, `person who lodges the exit
  summary declaration (…)`, `person who takes the goods out or takes over responsibility for their transport (…)` and `customs office` `of export`, `of exit`, `of departure`, `where the declaration is lodged (prijavni carinski ured)`. What an
  authorisation must contain is one `obligation` of the `customs authority` naming every item. 'Primjenjuje se na odgovarajući način' is a `definition` with the addressee `this Decision`. Goods exempt from čl. 448 to 452 are a `definition` with
  the addressee `čl. 448 to 452 of this Decision`, one per item. Value keys: `deadline_minutes`, `deadline_hours_min`, `deadline_months_max`, `amount_km_below`.
- State customs policy law, čl. 182 to 279 (MH-2234), adds to the words of MH-2232: `debtor (dužnik)`, `guarantor (jemac)`, `person who must give security …`, `person carrying on an activity in a free zone …`, `person who takes the
  goods out or takes over responsibility for their transport …`, `customs office of export (…)`. That a customs debt arises, when, where, and how it is extinguished is a `definition` of the `customs debt on importation (…)`,
  `customs debt on exportation (…)` or `customs debt (…)`; who is the debtor a `definition` of that person. An exemption (čl. 207) is a `definition` of the goods, one per point. Entry in the accounts (knjiženje) and repayment are
  acts of the customs authority. Value keys: `period_days_max` (a collective period), `extension_days_max`, `day_of_month_max`, `interest_margin_percentage_points`, `limitation_years`, `validity_months_max`, `in_force_days`.
- The same decision, čl. 244 to 287 (MH-2248) adds the addressees `holder of the transit procedure (korisnik postupka provoza)`, `person who intends to be the holder of the transit procedure (…)`, `guarantor (jemac)`, `person operating the fixed
  transport installation (…)` and `customs office` `of destination`, `of transit`, `of guarantee`. Where goods or the MRN are to be presented and no one is named, the addressee is `holder of the transit procedure (…); carrier (prijevoznik)` (čl. 110 of the
  law). `end` is 'završiti' the transit procedure, `discharge` 'zaključiti'; `revoke` is the office's 'ukinuti' of a guarantor's undertaking, `cancel` the guarantor's 'opozvati'. Wording of 28/26 that does not apply yet carries the condition 'the
  wording of 28/26, which on the new annexes does not apply yet …: until the day the Authority announces, …' with the wording in use. A time limit 'on the day of' an event is `deadline_days` 0.
- The same decision, čl. 288 to 341 (MH-2249, simplified transit procedures) adds the addressees `authorised consignor (ovlašteni pošiljalac)`, `authorised consignee (ovlašteni
  primalac)`, `authorised railway carrier (…)`, `airline (avio-prijevoznik)`, `shipping company (brodarska kompanija)`, `customs authority competent to issue the authorisation (…)` and the customs offices at the
  airports and in the ports `of departure` and `of destination`. `comprehensive security` is 'sveobuhvatno osiguranje', `relief from giving security` 'oslobađanje od polaganja osiguranja'. 'Odobrenje se izdaje podnosiocu koji ispunjava uvjete' is an `obligation` of the
  `customs authority` to issue it (the lead-in) and an `obligation` or `prohibition` of the `applicant` per item, 'to get the authorisation of …' in its conditions; 'samo ako' is a `prohibition`. Items printed '1)' inside an item (čl. 304 st. 2) are
  further norms on that item, '(alineja N)' in `action`. What a manifest or list must contain is an `obligation` per item. Value keys: `percent` (share of the reference amount), `extension_years_max`, `validity_years_max`, `interval_months`.
- The same decision, čl. 354 to 446 (MH-2250) adds the addressees `supervising customs office (nadzorni carinski ured)`, `operator (operater)`, `second holder (drugi imalac)`, `person established in the customs territory of BiH (…)` and `natural
  person resident in the customs territory of BiH (…)`. 'Imalac' is the `holder of the authorisation`, 'korisnik postupka' the `holder of the procedure`. 'Potpuno oslobađanje odobrava se za' is an `obligation` of the `customs authority` to grant
  it, one per alternative item, one naming every item where they are cumulative; 'ne odobrava se' a `prohibition`, 'može se odobriti' a `permission`. A time limit that 'ne smije se prekoračiti' is a `prohibition`, one that 'je' a `definition`
  with the addressee `time limit for discharge of temporary import`. `discharge` is 'završiti' a procedure with economic effect, `bill of discharge` 'razdužni list', `suspension procedure` 'postupak s odgođenim plaćanjem'. Numbered points inside
  a lettered item have no `tač.` form: one norm each on the item, '(item 1)' in `action`. Value keys: `interval_months`, `period_months_below`, `period_days_max`, `count_max`.
- State customs policy law, customs procedures (MH-2233, čl. 71 to 181) adds the addressees `holder of the authorisation (imalac odobrenja)`, `holder of the procedure (korisnik postupka)`, `principal (glavni obveznik)`, `carrier
  (prijevoznik)`, `customs office of destination (…)`, `customs warehouse keeper (držalac carinskog skladišta)` and `user of the customs warehouse (korisnik carinskog skladišta)`. 'Odobrenje se može izdati samo' with a list of
  conditions is a `prohibition` per item (to issue it where the condition is missing); its conditions say 'cumulative with' the other items. What the authority may approve ('može odobriti') is a `permission` of the `customs authority`. A
  rule on goods or a procedure ('roba se smatra', 'postupak se primjenjuje na') is a `definition` with them as addressee. Value keys: `tariff_code_digits`, `period_months_max` (temporary import), `percent` (of the import duties, per month).
- State decision on exemption from import and export duties (MH-2243, 24/18, 79/26; čl. 1–48). Most sections repeat one pattern, with the same words in each. Addressees: `beneficiary of the exemption
  (korisnik oslobađanja)`, `customs authority (carinski organ)` for who decides, collects or extends, `customs office of entry (ulazni carinski ured)`, `customs office to which the goods are presented (…)`,
  `institution or organisation (ustanova ili organizacija)`, `civil protection or fire-fighting body (…)`, `traveller (putnik)`; `this Decision` for definitions and limits of scope.
  - 'Od plaćanja … oslobađa se' is a `permission` ('be exempt from import duties on …'), with the point of čl. 207 tač. a of the customs policy law in `refs`; 'ne odobrava se za' a `prohibition` on the customs
    authority, one per item; a condition the beneficiary must meet an `obligation`; what a term or a limit covers a `definition`.
  - The ban on disposal is a `prohibition` with `disposal_ban_months` and `disposal_ban_from`; where the text sets no period (čl. 37 st. 1), neither key. The duty owed on breach is an `obligation` with `duty_rate_date`
    (the day whose rate and value count; also for duty collected for another reason).
  - The request is one `obligation` (to which office, by what place), then one per document. Who decides is a `competence` with `decision_form`: `administrative procedure`, `note in the customs declaration`,
    `note on the request`, `note on the list of goods`, `note on the statement` or `oral`. Points '1)' inside an item have no form of their own: further norms on the item, or all in its `action`, with '(point N)'.
  - Other value keys: `consignment_value_km_max`, `traveller_value_km_max`, `gift_value_km_max`; `cigarettes_max`, `cigarillos_max`, `cigars_max`, `smoking_tobacco_grams_max`, `spirits_above_22_litres_max`,
    `drinks_up_to_22_litres_max`, `wine_litres_max`, `beer_litres_max`, `perfume_ml_max`, `toilet_water_ml_max`; `residence_abroad_months_min`, `residence_days_min`, `stay_years_min`, `prior_use_months_min`,
    `no_prior_exemption_years`, `document_age_months_max` (how old a certificate may be), `equipment_age_years_max`, `tariff_heading`.
  - Čl. 49–104 (MH-2244) follow the same words. Further addressees: `humanitarian organisation (humanitarna organizacija)`, `administrative authority (organ uprave)`, `blind person (slijepo lice)`, `disabled person
    (hendikepirano lice)`, `institution, organisation or association of blind persons (…)` and `… for disabled persons (…)`, `disabled person importing a passenger car (invalidno lice)`, `war military invalid (…)`. An
    exemption that stays when goods are lent, hired out or ceded to another entitled person is a `competence` ('continue the exemption when …'). The end of customs supervision is a `definition` on
    `customs supervision of the use of the goods (carinski nadzor)`. Where the ban on disposal does not name payment of the duties (čl. 50, 53 st. 1, 58), the condition names only the notice. Value keys:
    `impairment_percent_min`, `disability_percent_min`, `period_until`, `interval_years`, `litres_max`, `persons_above`, `weight_kg_max`, `percent_max` (of advertising).
- RS rulebooks on free zones (MH-2257, 54/21 and 87/21) use `this Pravilnik`, `ministry (Ministarstvo privrede i preduzetništva Republike Srpske)`, `founder of the free zone (osnivač slobodne zone)`, `company managing the free zone (…)`. A criterion of justification is a `definition` whose addressee
  is the criterion. Values: `amount_over_km`, `amount_min_km`, `count_min` with `period_years`, `percent_min` with `period_months`, `deadline_month_day`.
- Entity and Brčko direct tax and tax procedure laws (MH-75: RS Zakon o poreskom postupku, RS and FBiH Zakon o porezu na dobit, RS Zakon o porezu na dohodak, Brčko Zakon o Poreznoj upravi, Zakon o porezu na dobit and Zakon o porezu na dohodak)
  follow the words above and those of MH-680. Expenses that are recognised or not (`ne priznaju se`), exempt income and what is not income are `definition` norms, one per item. Limitation is `limitation_years`. A yearly date is `deadline_month_day`
  ('03-31'; the end of February is '02-28'), a monthly one ('do 10. u mjesecu') `deadline_day_of_month`, working days `deadline_working_days`. A share printed as a fraction is `fraction` / `fraction_min` ('1/3'); a bracket of a schedule is
  `threshold_km_min` and `threshold_km_max` with the tax in `amount_km`; a fine set as a share of the tax `fine_percent`; days of stay `period_days` with `period_months`; the least length of a ban on activity `period_years_min`; how long books are
  kept `retention_years_min`. An item the source prints inside another line has no `tač.` form: its norm sits on the paragraph, the item named in `action`.
