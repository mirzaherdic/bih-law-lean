# Norm conventions: property and inheritance

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"), moved here unchanged by
MH-638. Read it, after the README, to extract norms from acts of this kind; notes on single acts are in
`corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Property and inheritance laws (MH-137) use these addressees where they fit (the act's own term in parentheses):
  inheritance: `testator` (ostavitelj / ostavilac / zavještalac), `heir` (`heir (statutory)`, `heir (testamentary)`,
  `heir (forced; nužni nasljednik)`), `legatee` (isporukoprimac / legatar), `spouse`, `descendant`, `child`, `parent`,
  `adoptee`, `adoptive parent`, `sibling`, `donee` (poklonoprimac), `executor of the will` (izvršitelj / izvršilac
  testamenta), `testamentary witness`, `authorised person` (for the international will), `estate administrator`
  (staratelj zaostavštine / upravitelj nasljedstva), `maintenance provider` / `maintenance recipient` (davalac /
  primalac izdržavanja), `ancestor (predak; ustupilac)` (assignment of property in life), `creditor of the heir`,
  `guardianship authority` (organ starateljstva), `court` (ostavinski sud; `court (judge; sudija)`), `notary` (as the
  court's commissioner), `record-keeper (zapisničar)`, `Notary Chamber`, `Judicial Commission of Brčko District`
  (keeper of the register of wills), `municipality` / `Brčko District` / `Republika Srpska` as heir of last resort;
  property: `owner`, `co-owner` (suvlasnik), `joint owner` (zajednički vlasnik / zajedničar), `unit owner` (etažni
  vlasnik), `community of unit owners`, `building manager` (upravitelj / upravnik), `possessor` (`possessor (in good
  faith)`, `indirect possessor`, `co-possessor`, `possession helper`), `acquirer`, `finder`, `neighbour`, `builder`,
  `servitude holder` (`servitude holder (usufructuary; plodouživalac)`, `(holder of the right of use)`, `(holder of the
  right of residence)`), `owner of the servient property` / `owner of the dominant property`, `holder of a real
  burden`, `holder of the building right` (nosilac prava građenja), `pledgee` / `mortgagee`, `pledgor`, `holder of the
  land debt`, `creditor`, `debtor`; land registers and cadastre: `land register office` (with the court that keeps it:
  zemljišnoknjižni ured, Osnovni sud Brčko distrikta), `land register clerk` (zemljišnoknjižni referent), `land register
  judge`, `applicant` (predlagač / podnosilac zahtjeva), `registered right holder` / `right holder (imalac prava na
  nepokretnosti)`, `cadastre authority` with its name (Republička uprava za geodetske i imovinsko-pravne poslove and
  its `područna jedinica`; općinski organ uprave nadležan za poslove katastra; Odjeljenje za javni registar Brčko
  distrikta), `director of the cadastre authority` (direktor Uprave), `geodetic organisation`, `licensed surveyor`,
  `commission` (komisija za izlaganje / Vijeće za izlaganje podataka), `investor`, `contractor`, `minister`, `ministry`,
  `government`, `court`, `notary`, `responsible person`, `any person`. A legal effect the act states ("nasljednik stiče
  …", "služnost prestaje …", "upis ima dejstvo …") is a `definition` unless the text imposes a duty or a prohibition,
  grants a right or power ("može", "ima pravo") or confers competence on a body. Value keys besides deadlines and fines:
  `period_years` / `period_years_min` / `period_years_max` (prescription, dosjelost, outer limits), `period_months`,
  `period_months_min` / `period_months_max`, `period_weeks_max`, `period_days_max`, `deadline_years_max`,
  `deadline_months_max`, `deadline_days_min` / `deadline_days_max`, `deadline_date` (in words: "31 January of each
  year"), `share` / `share_min` / `share_max` (a fraction as a string, "1/2"), `kinship_degree_max` ("do četvrtog
  stepena": 4), `count` / `count_min` / `count_max` (witnesses, commission members), `notice_months`,
  `extension_days_min`, `age_years_min`, `amount_km`, `percent` / `percent_min`, `applies_from` (an ISO date: from the
  text, or reckoned from the `published` date in `meta.json` by "osmog dana od dana objavljivanja", the day of
  publication not counted), the cadastre law's licence requirements `work_experience_years_min`,
  `work_experience_months_min`, `ects_credits_min`, `study_years_min`, `count_min_first_order_licence`,
  `count_min_second_order_licence`. The RS Zakon o zemljišnim knjigama numbers paragraphs "1.", "2." (`st. 1`,
  `st. 2`); it and the RS Zakon o održavanju premjera i katastra zemljišta apply only in part (`meta.json`): norms are
  extracted from the whole text and do not mark which provisions still apply; norms of the land register law naming
  the court as keeper of the register carry a condition citing the cadastre law čl. 190–191. RS Zakon o nasljeđivanju
  čl. 12 st. 3 is quoted in the 1/09 wording, its norms carrying the doubt of the Ispravka 55/09 (MH-399).
  Articles kept with no text whose repeal `meta.json` records under `repealed` (Brčko Zakon o registru zemljišta
  čl. 161–224, RS Zakon o održavanju premjera čl. 6, 7) need no norm (`check_norms.py`, MH-131). Leads noticed while reading:
  `documentation/leads/mh-137-property.md`. The RS Zakon o stvarnim pravima and Zakon o premjeru i katastru
  nepokretnosti were extracted after their re-recording in Cyrillic (MH-412, MH-413) in MH-417, with the same
  conventions: lists lettered "а)", "б)" in Cyrillic have no `tač.` form, so each item is a norm on its paragraph
  ("(item а) …"); the ZSP paragraphs left numbered (1), (4) by Constitutional Court decisions (čl. 324, 326, 356) are
  cited by the printed number; the Zakon o premjeru i katastru nepokretnosti, which applies only in part, is extracted
  whole like the other two RS laws above. Norms of provisions an amending law worded "од дана ступања на снагу овог
  закона" carry the doubt whether the 2009 law or the amending law is meant.

- Property and inheritance bylaws (MH-138: the 16 bylaws in `corpus/`, Brčko 3, FBiH 1, RS 12) use the MH-137 addressees
  and the bylaw conventions of MH-70 and MH-76. Further addressees: wills registers: `Judicial Commission of Brčko District
  (Pravosudna komisija Brčko distrikta BiH)` (`… keeper of the Register`; its `(authorised person of the Register; ovlaštena
  osoba Registra)`, `(responsible person of the Register; odgovorna osoba Registra)`, `(Expert Service; Stručna služba)`),
  `President of the Judicial Commission of Brčko District (predsjednik Pravosudne komisije)`, `authorised user of the
  Register (ovlašteni korisnik)`, `diplomatic-consular mission of BiH (diplomatsko-konzularno predstavništvo)`, `Ministry of
  Foreign Affairs of BiH`, `party to an inheritance contract or renunciation agreement (ugovorna strana)`, `Notary Chamber
  (Notarska komora Republike Srpske)` (`… keeper of the Register of wills`, `(authorised employee; …)`), `lawyer (advokat)`,
  `notary (payer of the fee; obveznik plaćanja)`, `payer of the fee (obveznik plaćanja naknade)`; land registers: `head of
  the land register office (rukovoditelj zemljišnoknjižnog ureda / rukovodilac zemljišnoknjižne kancelarije)`, `president
  of the court (predsjednik suda)`, `court (land register court; zemljišnoknjižni sud)`, `land register clerk (competent;
  nadležni referent)`, `official (the employee receiving requests)`, `land register information system (zemljišnoknjižni
  informacijski sustav)` (automatic steps, FBiH čl. 41c–41d), `interested person (zainteresovano lice / zainteresirana
  stranka)`; cadastre: `cadastre authority (…)` with the unit the text names (`područna jedinica Uprave`, `nadležna
  organizaciona jedinica Uprave`, `organizaciona jedinica Uprave nadležna za poslove tržišta nepokretnosti`, `katastarski
  ured`, `općinski / opštinski organ koji vodi katastar`), `president of the commission (predsjednik Komisije)`, `commission
  members (članovi Komisije)`, `holder of the right in the utility line (nosilac prava na vodu)` (the bylaw's word; the law
  says imalac), `investor (investitor)`, `land user (korisnik zemljišta)`, `enumerator (popisivač)` (mass valuation),
  `right holder (nosilac prava)`; public tender for state property: `commission (Komisija za sprovođenje javnog
  nadmetanja)` with `chair of the commission` and `commission member`, `bidder (učesnik u licitaciji)`, `legal person (pravno
  lice that acquired ownership under Zakon o stvarnim pravima čl. 324)`, `governing body of the legal person (organ
  upravljanja)`, `Republika Srpska; local self-government unit`; `this Pravilnik` / `this Instruction` / `this Decision`
  for definitions, scope, repeal and entry into force. Passive provisions name the body that acts, with a condition "the
  text names no actor" and the article that makes it the actor. The RS land register rulebook's norms that name the court,
  its president, seal or rules (Poslovnik o radu suda) carry the MH-137 condition citing the Zakon o premjeru i katastru
  Republike Srpske čl. 190–191. The Brčko Uputstvo's points are cited as articles (`čl. 22`). Fee tariffs are one norm per
  row (`amount_km`, the band in `estate_value_km_min_exclusive` / `estate_value_km_max`); the land classification
  rulebook's classes and corrections are one norm per row or item (`class_min` / `class_max`, `class_shift`: +1 one class
  weaker, `mark`, `bonitet_class`, `subclass_count_max`, `area_m2_min` / `area_m2_max` / `area_m2_above`). Further value
  keys: `count_sheets` (a number, or a string "50 or 100"), `count_pages`, `deadline_minutes`, `count_digits`,
  `first_digit`, `count_serial_digits` (the enumerator card number), `coefficient`, `scale` (a string), `line_width_mm`,
  `decimal_places`, `standard_deviation_cm_below` (a strict bound), `standard_deviation_multiplier_max`,
  `detail_points_per_control_point`, `certificate_age_years_max`, `segment_length_m_max`, `width_m_below`. Forms and annexes
  (Prilog, Obrazac) are not ingested: norms pointing to them say so in a condition. Provisions an amending rulebook inserted
  or replaced carry "inserted by" / "as replaced by" / "as amended by" with the gazette number (and the day it entered
  into force where it was reckoned). Entry into force has `applies_from` reckoned from the `published` day in `meta.json`
  (+ 8 days for 'осмог дана од дана објављивања'); the three Brčko acts, whose gazette day is not known, have none. Leads
  noticed while reading: `documentation/leads/mh-138-property-bylaws.md`.

- Building land law (MH-1195, the FBiH Zakon o građevinskom zemljištu 67/05, 94/18; Bosnian) uses `municipal council (općinsko vijeće)`, `municipality (općina)`,
  `municipal property-law authority (općinski organ uprave nadležan za imovinsko-pravne poslove)`, `former owner (raniji vlasnik)`, `former co-owner (raniji
  suvlasnik)`, `holder of the temporary right of use (nosilac privremenog prava korištenja zemljišta)`, `holder of the right of use for building (nosilac prava
  korištenja zemljišta radi građenja)`, `companies and other legal persons (…)`, `natural or legal person allotted the land (…)`, `user of the allotted land (…)`,
  `applicant for revision (…)`, `public attorney (javni pravobranilac)`, `tender body (…)`, `authority issuing the urban planning consent`, `authority issuing the
  building permit`. The three fees are kept apart: `fee for the allotted land` (naknada za dodijeljeno zemljište, with the `rent`, renta), `fee for the
  development` (naknada za uređenje), `fee for the use` (naknada za korištenje). 'Samo na …', 'samo pod uslovima …' is a `prohibition` of the rest. Value keys
  besides those above: `reference_date` (an ISO date a right or state is measured on), `zone`, `interval_months`, `period_days_min`.

- FBiH cadastre law (MH-1469, the Zakon o premjeru i katastru nekretnina) uses the MH-137 addressees and `cadastre authority (Republička uprava …)` / `cadastre authority (opštinska uprava …)`,
  `municipal assembly (skupština opštine)`, `owner or user (vlasnik odnosno korisnik)`, `commission (komisija za izlaganje podataka)` / `(komisija za katastarsko klasiranje zemljišta)`,
  `organ, enterprise or organisation carrying out the survey`, `body or organisation surveying for its own needs (premjeravanje)`, `independent entrepreneur (samostalni privrednik)`,
  `builder (…)`. A time limit that runs backwards from an event ('najkasnije 15 dana prije') is `deadline_days_min` with `deadline_from` "before …". Lists are one norm naming every item, with a `coverage.jsonl` record.
- FBiH land cadastre law (MH-1473, the Zakon o premjeru i katastru zemljišta) follows MH-1469, with `cadastre authority (Republička geodetska uprava)` / `cadastre authority (nadležni opštinski organ uprave)`,
  `land user (korisnik zemljišta: user, owner, possessor or usufructuary)` (the act's own definition, čl. 24 st. 1), `geodetic organisation (geodetska organizacija)`, `commission (komisija za razgraničenje)`. Value keys: `interval_years`, `interval_years_max`.
