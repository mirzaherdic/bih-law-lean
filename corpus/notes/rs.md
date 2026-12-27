# Notes on single acts: Republika Srpska

Notes on single acts (or a few acts) of this legal order, moved here unchanged from `corpus/README.md` by
MH-638. The general rules are in `corpus/README.md`; the conventions for kinds of act in `corpus/conventions/`.
Each section names its acts' directories under `corpus/`.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/notes/rs--finance.md`: taxes, contributions, companies, insolvency, state aid and free zones.
`corpus/notes/rs--administration.md`: administrative disputes, courts and constitutional review, access to information.
`corpus/notes/rs--civil-procedure.md`: the law on civil procedure.

## Правилник о условима за избор у научно-наставна … звања (MH-484)

Acts: `rs/pravilnik-o-uslovima-za-izbor-u-naucno-nastavna-umjetnicko-nastavna-nastavna-i-saradnicka-zvanja`

- The RS Правилник о условима за избор у научно-наставна, умјетничко-наставна, наставна и сарадничка звања (MH-484, 69/23
  with 53/24) uses the MH-144 and MH-145 words. Each article of minimum conditions (čl. 7–26) is one `permission` of the
  `candidate for appointment (kandidat)` on the article, every item a condition '(item N) …' (sub-items printed '1.' inside
  it), quoted from the lead-in and the first line of each item, its law article in `refs` (Zakon o visokom obrazovanju čl.
  81–85). Lists of what a supplementary condition, an artistic reference or a category of journal comprises (čl. 27, 39 st. 2)
  are one `definition` per item; definitions of journals, meetings, textbooks and monographs (čl. 29–37) take the defined thing
  as addressee. Value keys besides MH-144's: `election_periods_min`, `papers_international_min`,
  `papers_prominent_international_min`, `supplementary_conditions_min`, `references_min`, `categories_min`,
  `artistic_achievements_min`, `heterocitations_min`, `reviewers_min`, `reviewers_external_min`, `pages_per_author_min`,
  `characters_per_page`, `self_citations_per_author_min`, `percent_max`. Provisions 53/24 wrote carry 'as replaced by' /
  'inserted by' with its entry into force (26. 6. 2024) and what the 69/23 wording said. Leads:
  `documentation/leads/mh-484-rs-election-rulebook.md`.

## Zakon o obligacionim odnosima (MH-2320)

`corpus/rs/zakon-o-obligacionim-odnosima`: the whole law (čl. 1-1109) without the articles in `meta.json` `excerpt`; every ingested article has its norms (2479).

- **It is not the text of a BiH body.** The base is the ekavian text of a Serbian Government body, which stands for the RS law because RS 17/93 made the changes of SRJ 31/93; 74/04 applied. Say so in a finding, and do not
  certify one that turns on a single word without the gazette.
- **A missing article is a gap of the sources, not of the law**: čl. 3-9, 180, 233, 437, 438, 864, 983, 1099-1103 and 1105; `meta.json` says for each whether it is deleted or unknown. 39/03 (evidently čl. 437, 438) was not found.
- **Norms**: where an article has the words of the FBiH ingest its norms are the FBiH ones with the RS id (MH-2010, MH-2026 to MH-2029), so `corpus/notes/fbih--obligations.md` ("Reading čl. …") holds here too. Written for RS are the norms of the articles the FBiH
  ingest leaves out: čl. 1, 2, 10-15, 17-22, 40 st. 3, 49, 51, 55, 75, 80, 84, 95, 97, 98, 103, 104, 142, 143, 155, 170, 171, 174, 184, 210, 220, 277, 289, 319, 371, 395, 399, 452, 454, 455, 540, 542, 551, 552, 557, 690, 713, 724, 728, 897, 1088, 1104, 1107.
- **Differs from the Federation**: the general limitation period is ten years (čl. 371), five in the Federation; a fax order is a written offer (čl. 40 st. 3); the 17/93 wording has no social property.
- **Federal words left over**: čl. 277 st. 1 sends the rate of default interest to 'savezni zakon', čl. 690 st. 1 speaks of the 'jedinstveno jugoslovensko tržište'. Read the RS law on default interest before a finding on the rate; it is not in the corpus.
- **Special law on defamation**: 37/01; read it with čl. 198-200.
- **Searched in MH-2350**: the articles that differ from the FBiH text, and the law against the special laws of RS. The leads kept here before (čl. 371, 399, 170, 104) are answered in `documentation/leads/mh-2350-obligations-rs-brcko.md`.

## Zakon o poljoprivrednom zemljištu (MH-483)

Acts: `rs/zakon-o-poljoprivrednom-zemljistu`

- The RS Zakon o poljoprivrednom zemljištu (MH-483, Cyrillic) uses the MH-137 conventions and these addressees: `Ministry
  (Ministarstvo poljoprivrede, šumarstva i vodoprivrede)`, `minister (…)`, `government (Vlada Republike Srpske)`, `municipal
  assembly (skupština opštine)`, `assembly of the local self-government unit (…)`, `competent authority of the local
  self-government unit (nadležni organ jedinice lokalne samouprave)`, `local self-government unit (…)`, `owner or user of
  agricultural land (vlasnik, odnosno korisnik poljoprivrednog zemljišta)`, `investor (investitor)`, `lessor (zakupodavac)`,
  `lessee (zakupoprimac)`, `maker of the Osnova (nosilac izrade osnove)`, `agricultural inspector (poljoprivredni inspektor)`;
  penal provisions name `legal person (preduzeće i drugo pravno lice)`, `entrepreneur (preduzetnik)`, `natural person`, and
  the responsible persons. Lists lettered in Cyrillic have no `tač.` form: duties, powers, exemptions, documents to
  submit, inspector's powers and offences are one norm per item on the paragraph ("(item а) …"); the content of the
  programme of use (čl. 54 st. 3) and of the lease contract (čl. 61) is one norm with a `covered` record. Passive
  provisions name the body that acts with the condition "the text is passive and names no actor". Provisions an
  amending law replaced or inserted carry "as replaced by" / "inserted by" with its gazette number and day of entry
  into force (eighth day after publication); čl. 78a and 80a carry the doubt whether "ovog zakona" means the 2006
  law or the amending law. Value keys besides the MH-137 ones: `multiplier` with `cadastral_class` (or `_min` / `_max`,
  Roman numerals as strings) for the change-of-purpose fee (čl. 33), `area_ha_min`, `area_m2_max`,
  `period_economic_years_above`, `count_min_doctors`, `percent_republic` / `percent_municipality` / `percent_local`.
  čl. 53 (annulled, U-8/19) has no norm. Leads: `documentation/leads/mh-483-agricultural-land.md`.

## Zakon o uređenju prostora i građenju (MH-502, MH-503)

Acts: `rs/zakon-o-uredjenju-prostora-i-gradjenju`

- The RS Zakon o uređenju prostora i građenju (MH-502 čl. 1–85, MH-503 čl. 86–199; Cyrillic) uses the
  MH-483 conventions and these addressees: `Ministry (Ministarstvo za prostorno uređenje, građevinarstvo i ekologiju)`,
  `minister (ministar nadležan za poslove prostornog uređenja i građenja)`, `government (Vlada Republike Srpske)`, `National
  Assembly (…)`, `competent assembly (nadležna skupština)`, `assembly of the local self-government unit (…)`, `bearer of
  preparation (nosilac pripreme)`, `maker of the document (nosilac izrade)`, `investor (investitor)`, `party (stranka)`, the
  administrative authorities as the text names them, and the document itself (`spatial planning document (dokument
  prostornog uređenja)`, `parcellation plan (plan parcelacije)`, …) for what a plan is, contains or must lay down.
  Lists lettered in Cyrillic: definitions, duties, powers, documents to attach, structures for which the Ministry
  issues location conditions (čl. 60 st. 2) and licence requirements (čl. 44) are one norm per item and sub-item ("(item
  г 1) …"); the content of a plan, decision, notice, register or contract (čl. 29–37, 40, 47 st. 4, 54, 63 st. 2,
  78 st. 4) is one norm with a `covered` record, as are cumulative conditions listed in one norm's `conditions` (čl. 8
  st. 2, 4, čl. 9 st. 3). Passive provisions name the body the context gives with "the text is passive and names no
  actor". Provisions 106/15 or 84/19 changed carry "as amended by" / "as replaced by" / "inserted by" with the amending
  article and day of entry into force (31 December 2015, 18 October 2019). Value keys besides the MH-137 ones:
  `coefficient_kr` (čl. 80), `percent_increase_max` (rent, čl. 82), `height_m_min` / `height_m_max`, `area_m2_below`,
  `count_flats_max`, `count_storeys_above_ground_max`, `distance_m_min`, `interval_km_min`, `voltage_kv_min`,
  `power_kw_max_excepted`. Part 2 (MH-503) adds the participants in building as the text names them: `contractor
  (izvođač)`, `designer (projektant)`, `reviser (revident)`, `supervisory body (nadzorni organ)`, `Fund (Fond za zaštitu
  životne sredine i energetsku efikasnost Republike Srpske)`, `Chamber of Engineers (Komora)`, `commission for the technical
  inspection (komisija za tehnički pregled)`, `competent urban-planning and construction inspector (nadležni
  urbanističko-građevinski inspektor)`. The content of a design or permit (čl. 99, 105, 123 st. 2, 132, 149 st. 4) is one
  norm with a `covered` record; the inspector's powers (čl. 171 st. 1), the contractor's and supervisor's duties (čl. 117,
  119), licence requirements and offences are one norm per item. Penal provisions (čl. 176–188а) follow MH-119: one
  `prohibition` per listed conduct with `fine_min_km` / `fine_max_km`, the responsible person's range a further norm on its
  paragraph, and the protective measure (ban on the licensed activity up to six months) a `permission` of `court
  (misdemeanour court)`. čl. 195 (SFRY technical regulations applied until the rulebooks are adopted) is one norm per
  listed regulation. Further value keys: `validity_years`, `update_interval_years`, `interval_years`, `experience_years_min`,
  `ects_credits`, `area_m2_max_excepted`, `count_storeys_max`, `count_storeys_above`, `height_m_above`, `power_kw_above`,
  `percent_energy_below`, `weight_kg_max`, `capacity_l_max`, `volume_m3_max`. Chapter V (čl. 151–168, deleted by 84/19 čl.
  21) has no norm. Leads: `documentation/leads/mh-483-agricultural-land.md` (MH-502 and MH-503 sections).

## Zakon o legalizaciji bespravno izgrađenih objekata (MH-503)

Acts: `rs/zakon-o-legalizaciji-bespravno-izgradjenih-objekata`

- The RS Zakon o legalizaciji bespravno izgrađenih objekata (MH-503, Cyrillic) uses the addressees of the Zakon o uređenju
  prostora i građenju and `investor or owner of the illegal structure (investitor, odnosno vlasnik bespravnog objekta)`,
  `authority of the local self-government unit competent for legalisation (…)`, `Republic Administration for Geodetic and
  Property Affairs (…)`. Items are printed "1)" and have the `tač.` form (`čl. 6 st. 3 tač. 4`). The content of the as-built
  design (čl. 6 st. 5) is one norm quoting every item. čl. 8 as 93/22 čl. 2 replaced it and čl. 1а, 12 st. 2, 16 st. 1–2 carry
  "as replaced by" / "inserted by" 93/22 (in force 29 September 2022); dates the act fixes are in `cutoff_date`
  (1991-12-31, 2013-12-31, 2016-12-31, 2018-07-18, its entry into force).

## Zakon o sportu Republike Srpske (MH-433)

Acts: `rs/zakon-o-sportu-republike-srpske`

- The RS Zakon o sportu Republike Srpske (MH-433, extracted in part for the health care of athletes) uses these addressees
  where they fit: `athlete (sportista)`, `amateur athlete (sportista-amater)`, `competing athlete (sportista takmičar)`,
  `sports organisation (sportska organizacija)` (`… or other legal person` where a penal provision says so), `republic sports
  federation (republički sportski savez)`, `sports professional (sportski stručnjak)`, `professional in sport (stručnjak u sportu)`,
  `ministry (Ministarstvo porodice, omladine i sporta)`, `minister (…)` with the ministry, and the health insurance words of MH-125
  for the health side (`health care institution (Zavod za medicinu rada i sporta Republike Srpske)`, `health worker (doctor; …)`,
  `health inspector`). A list of contract terms the parties "utvrđuju" is an obligation of both parties, one norm per item;
  the definitions of čl. 21 and the general interest of čl. 108 are one `definition` per item. Value keys as MH-125, plus
  `count_per_year` (examinations a year paid by the Ministry) and `amount_km_min_<case>` (a minimum sum insured per case).
  Its Правилник о здравственој заштити спортиста (47/21, MH-439) uses the same words, with `health worker (doctor; doktor
  medicine – specijalista medicine sporta)` for the specialist who assesses and decides; the content of each kind of
  examination is one `definition` per item ("(item 3) …"), a 'може да садржи' a `permission` of the Zavod, and passive
  duties ('уписују се', 'доставља се') name the doctor and the Zavod with the condition that the text is passive.

## Dates that stay unknown (MH-358): Одлука о израчунавању капитала банака, Одлука о великим изложеностима

Acts: `rs/odluka-o-izracunavanju-kapitala-banaka`, `rs/odluka-o-velikim-izlozenostima`

Dates that stay unknown (MH-358):

- RS Одлука о израчунавању капитала банака (6/24) `applies_from`: čl. 149 names no day of application, though st. 3 and
  st. 5 speak of its start and st. 2 and st. 4 point to 30.06.2024 (the FBiH decision 98/23 says 30.06.2024 expressly).

- RS Одлука о великим изложеностима (106/25) `applies_from`: čl. 22 st. 1 ties application to 'примјена члана 292а.
  Закона о банкама Републике Српске', which sets a nine-month alignment period from the amending law 45/25's entry into
  force, not a day; the publication day of 45/25 is not on record from the act list.

## Zakon o državljanstvu Republike Srpske (MH-1761)

Act: `rs/zakon-o-drzavljanstvu-republike-srpske`

- Items follow the Cyrillic alphabet (a, b, v, g, d, đ, e, ž …). The norm checker does not take `tač. đ` and `tač. ž`: their norms stand on the paragraph, the action begins "(tač. đ)".
- čl. 13 st. 1 is printed the same in the gazette (MH-1767); the few places where the gazette differs in commas or word forms are in `meta.json`. čl. 17 cites the state law by its old numbers (čl. 30 tač. 3 is now čl. 31 st. 3, čl. 13 now čl. 15).
- **Leads**: searched in MH-1765 (BIH-3111 to 3144), within the law and against the state law and the treaties: `documentation/leads/mh-1765-rs-citizenship-law.md`.

## RS rulebooks on evidence for naturalisation and on citizenship records (MH-1767)

Acts: `rs/pravilnik-o-nacinu-pribavljanja-dokaza-u-postupku-za-sticanje-drzavljanstva-republike-srpske` (RE), `rs/pravilnik-o-vodjenju-evidencija-o-sticanju-i-prestanku-drzavljanstva-republike-srpske` (RR)

- Twins of the state rulebooks on evidence, on the guarantee (7/14) and on records: RE čl. 2–7 follow the first, RE čl. 8–12 the second. Refs to the RS law use its Latin letters (т. д is tač. d, ђ is tač. đ).
- RE čl. 9 st. 3, 10 and 11 st. 1, 2 name no authority or only 'надлежни орган': the addressee is `competent authority (nadležni organ)`. The form's clauses are norms on `Prilog 1`.
- RR čl. 3 lists its items in Cyrillic letters, which have no `tač.` form: two norms on čl. 3.
- **Leads** (read at extraction; searched in MH-1774, results in `documentation/leads/mh-1774-rs-citizenship-rulebooks.md`), RL the RS law 59/14, SL the state law 22/16, SG the state guarantee rulebook 7/14, SE the state evidence rulebook:
  - RE čl. 4 (proof of no conviction from the country of origin only) vs RL čl. 11 st. 1 d (no conviction in Republika Srpska);
  - RE čl. 3 st. 2 (citizens of Srbija, Hrvatska and Crna Gora bring no proof of language) vs RL čl. 11 st. 1 v, SL čl. 9 (condition for everyone);
  - RE čl. 2 (permanent or temporary residence) vs RL čl. 11 st. 1 b, 12 st. 1 v (permanent);
  - RE čl. 11 st. 2 (the competent authority frees from the guarantee) vs st. 3 (the Ministry of Civil Affairs rules on it), as in SG čl. 5 st. 2, 3; RE čl. 10 st. 2 ('may' revoke) vs st. 3 (refused once the conditions for revoking are met);
  - RE čl. 8 st. 1 (guarantee for returned emigrants, čl. 13) and čl. 11 st. 1 (none only for čl. 16 and treaty states) vs SG čl. 5 st. 1 and SL čl. 13 st. 1; vs RL čl. 40 (emigrants stripped of the citizenship of the SFRJ keep the former citizenship); persons of special interest (RL čl. 17) are in neither list;
  - RE čl. 10 st. 1 (two years, from no named day) vs čl. 12 st. 1 tač. 5 (from the consent);
  - RE čl. 9 st. 1 (guarantee within 60 days) next to RL čl. 32 st. 1 (the application decided within 60 days), the guarantee being a preliminary question (čl. 8 st. 3);
  - RE Prilog 1 (no appeal, administrative dispute within 30 days) vs RL čl. 32 st. 2 and the law on administrative disputes;
  - RE čl. 6 (any certificate of employment) vs SE čl. 6 (for an indefinite time); RE čl. 4 (proof of no pending proceedings also in BiH) vs SE čl. 4 (country of origin);
  - RR čl. 2 (no record of persons who regained citizenship under RL čl. 28 or got it under čl. 17), RR čl. 3 b (withdrawal of citizenship of BiH, not of Republika Srpska) vs RL čl. 19, 26, 34 st. 2.

## Porodični zakon (MH-2319)

Acts: `rs/porodicni-zakon`

- **Which text applied when.** The law applies since 1. 9. 2023. čl. 141 (the child's action to establish paternity) and čl. 149 st. 2 (to contest it) were
  held unconstitutional in 2025 (U-4/24, 20/25); 61/25 put čl. 141a and a new čl. 149 st. 2 in their place, both without an age limit. čl. 346 was
  replaced by 27/24, before the Court found its first text unconstitutional (U-50/23, 59/24).
- Pending cases stay under the earlier law (čl. 343, 344), which is not in the corpus.
- **Searched in MH-2352**; every lead below is decided in `documentation/leads/mh-2352-family-codes-rs-brcko.md`:
  - 61/25 čl. 3 st. 1 lets čl. 141a enter into force on 6. 3. 2025, before the publication of 61/25.
  - čl. 45 st. 1 with čl. 44 st. 2: a marriage without the conditions of čl. 16 is annulled on an action, while čl. 17 calls it null and void.
  - čl. 47 st. 2 leaves the guardianship authority out of the action in the case of čl. 34; čl. 45 st. 2 gives it that action.
  - čl. 48 st. 2 and čl. 49: who may sue when the spouse has become capable of judgment.
  - čl. 36 st. 4 and čl. 37 st. 4: a marriage contrary to the bar stands, and the adoption or guardianship ends.
  - The start of guardianship: parents of unknown stay for one year (čl. 235 tač. 1); for a child's own work and means the age is 15
    (čl. 94 st. 2, čl. 237 st. 2, čl. 267 st. 1).
  - čl. 316 st. 3 gives notaries 60 days from the entry into force to deliver contracts, čl. 327 st. 2 sets no time.

## Zakon o prekršajima Republike Srpske (MH-98)

Acts: `rs/zakon-o-prekrsajima-republike-srpske`

- **Which text applied when.** čl. 232 (deprivation of liberty for an unpaid fine) was held unconstitutional in 2015 (36/15) and deleted by 110/16;
  čl. 191 st. 5 (appeal only against the sanction) in 2021 (19/21), the article replaced by 90/23.
- **Leads, not findings.** čl. 156 st. 1 has had a third ground for rejecting a request for a court decision since 100/17, but st. 4 (the order
  becomes final) still names only t. 1) and 2). čl. 42 st. 4 forbids replacing a fine by prison for a pregnant woman or a mother, čl. 235
  says nothing of it. čl. 116 st. 1 cites čl. 104 (limitation) for the grounds of exclusion, which stand in čl. 114.

## Zakon o prekršajima Republike Srpske: norms (MH-100)

Acts: `rs/zakon-o-prekrsajima-republike-srpske`

- **Norms**: 986, every paragraph and list item of the 245 articles with text (čl. 232 to 234 are deleted). Conventions: `corpus/conventions/misdemeanours.md` (MH-100).
- **Stale or wrong references, as printed** (the norm's `action` or `conditions` says so): čl. 116 st. 1 (čl. 104 for čl. 114), čl. 162 st. 8 (st. 6 for the time limit of st. 7), čl. 188 st. 3 (st. 1 for the decision of st. 2).
- **Leads** (seen at extraction; searched in MH-102, `documentation/leads/mh-102-misdemeanour-laws-rs-brcko.md`: the first is BIH-3867, the others were dropped):
  - A defendant absent from a hearing set on a request for a court decision: čl. 187 st. 1 has the court decide on the evidence, čl. 188 st. 1 and 2 make the misdemeanour order final.
  - A legal person that ceases to exist during the proceedings: čl. 32 st. 1 makes its successor liable, čl. 181 tač. 3 discontinues the proceedings with no exception for a successor.
  - čl. 139: the notice gives five days to collect a document (st. 2), delivery is presumed after eight (st. 5).
  - čl. 206 and 213 st. 1 reject an appeal that is late or inadmissible, čl. 212 st. 2 one that is late and inadmissible ('i').

## Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku: norms (MH-2315)

Acts: `rs/zakon-o-zastiti-i-postupanju-sa-djecom-i-maloljetnicima-u-krivicnom-postupku`

- **Norms**: 887, every paragraph read. The wording started from the parallel FBiH and Brčko acts; every provision whose text differs was read against the RS text and rewritten.
  List labels are Cyrillic, so an item's norm sits on its paragraph and its action begins '(tač. …)' in Latin letters.
- **Leads** (searched in MH-2347: wrong references only): čl. 77 st. 2 and 87 st. 2 cite čl. 23 for the police warning, which is in čl. 22 (61/13 and 68/20 changed both). čl. 162 st. 4 cites čl. 163
  st. 4 for an age limit that stands in st. 6.

## Krivični zakonik Republike Srpske (MH-2314)

Acts: `rs/krivicni-zakonik-republike-srpske`

- **Norms**: 1,605, every paragraph and list item of the 435 articles, written by hand in `scripts/corpus/rs_criminal_code_norms/`; change them there and run
  `rs_criminal_code_norms.py`. Text: `rs_criminal_code.py`. Conventions: `corpus/conventions/criminal-law.md`.
- **In doubt**: čl. 321a (entry into force) and čl. 359b (U-20/26); each norm says so in `conditions`. Rely on neither without reading the notes of meta.json.
- **Stale references, as printed**: čl. 46 st. 4 and 6 (st. 5 for st. 3); čl. 64 st. 5 (čl. 63 st. 1 for čl. 62 st. 1); čl. 147 st. 1 (čl. 144, now stalking, 145 for čl. 145, 146); čl. 297 st. 1
  (names čl. 291 twice); čl. 321a st. 10 (čl. 113, 114); čl. 414 tač. 1 (čl. 70 st. 7 for st. 8).
- **Leads, not searched** (seen at extraction): `documentation/leads/mh-2314-rs-criminal-code.md`.

## Ustav Republike Srpske (MH-63, MH-2328)

Act: `rs/ustav-republike-srpske` (465 norms: 63 of MH-63, the rest of MH-2328)

- **Citing**: paragraphs have no numbers and are cited by position. Items printed "1." (čl. 70, 90, 102, 115 st. 1) are further norms on the paragraph, with the item in `action`; items "1)" are `tač. 1`. The dashed lists of
  čl. 5, 64 and 70 st. 6 are one norm each (`coverage.jsonl`). Čl. 70 st. 3 and 4 are one sentence, its norm on st. 4; čl. 70 st. 7 to 15 are part a) of Amendment LXXXII, st. 16 to 23 part b).
- **Rights**: a right or freedom of a person is a `permission` of its holder; "je nepovrediv", "jamči se", "zajamčena je", "je slobodno" a `definition`; "zakonom se može" a `permission` of the National Assembly;
  "uređuje se zakonom" a `definition`. Čl. 49 st. 4 (applies to everyone) and st. 5 (in line with Articles 8 to 11 of the European Convention) are `conditions` of the norms they widen or limit: st. 4 where the norm speaks of citizens, st. 5 on the freedom itself.
- **Deleted**: čl. 47, 86, 95, 98, 99, 101, 105 to 107 and 138 hold only the source's marker ("(brisan Amandmanom C)") and have no norm. Čl. 80 st. 3 tač. 2 and čl. 68 tač. 16 are deleted too.
- **Entry `Amandman XCI`** (two transitional paragraphs) has no id form, so no norm: the Constitutional Commission follows the principles of the document; after the next municipal elections the National Assembly and the
  Council of Peoples regulate the final manner of electing the Council's members.
- **Leads for the candidate search, read but not searched or decided**:
  - čl. 15 st. 4 (detention by another body for up to three days) beside the time limits of the RS Zakon o krivičnom postupku;
  - čl. 18 st. 3 and 4: no trial in absentia, then trial in absentia in cases set by law; compare the same code;
  - čl. 70 st. 10 and 20: one-week and one-month limits with no starting event; čl. 70 st. 9 (one chair or deputy chair) and st. 8 (more than one) name no result where the club does not vote;
  - čl. 72 st. 5 counts 60 days from the decision on *shortening* the term, also where the Assembly was dissolved (st. 7);
  - čl. 80 st. 4 and 5 and čl. 83 st. 4 (two Vice-Presidents) beside čl. 83 st. 1 (one, at the first elections) and čl. 85, 87 to 89 (the Vice-President in the singular);
  - čl. 85 st. 2, 87 st. 2, 88 st. 2 and 89 st. 2 extend čl. 85 to 89, though čl. 86 is deleted;
  - čl. 92 st. 1 and 3 (deputy prime ministers, "potpredsjednici") beside st. 6 (two "zamjenici" from among the ministers); st. 4 and 5, the composition before and after the implementation of Annex 7;
  - čl. 94 st. 6 (dismissal by a majority of all deputies) beside st. 13 (a majority of those present in war); čl. 94 st. 12 (the President dismisses the Prime Minister alone);
  - čl. 113 st. 2 and 4 and čl. 16 st. 2: laws that exclude the appeal or the administrative dispute;
  - čl. 116 st. 1 and 3, čl. 117 and 118 beside the RS law on the Constitutional Court; čl. 121a, 126, 127, 129 and 130 beside the Zakon o VSTV (BIH-2365, 2367 and 2369 are already recorded);
  - čl. 9 (Sarajevo as the capital) and čl. 4 (Federal Republic of Yugoslavia) as provisions overtaken by later facts.

## Zakon o zaštiti od klevete and Zakon o javnom okupljanju (MH-2332)

Acts: `rs/zakon-o-zastiti-od-klevete` (37/01), `rs/zakon-o-javnom-okupljanju` (118/08)

- **Norms**: 44 and 153, in `scripts/corpus/assembly_defamation_norms.txt`. The defamation law's items are Cyrillic: on the paragraph, `(item a)`, `(item b)`, `(item v)`, `(item g)`. The assembly law's items đ) and ž) likewise.
- **Assembly law čl. 12 breaks off** after item đ) in the adopted text, and its 'na udaljenosti najmanje 50 metara' is read as nearer than 50 m. Čl. 29 applies čl. 13 to 22 to public events: read them with every norm on those articles.
- **Leads, read but not searched or decided**: assembly law čl. 13 st. 2 (ban at the latest 24 hours before) next to čl. 14 st. 4 (24 hours for the appeal); čl. 30 st. 1 (no report) next to st. 6, which applies the rules on public events to
  gatherings for gain although st. 1 excludes those; čl. 31 st. 1 and 32 against the limits of fines in the misdemeanour law; čl. 21 (may stop an unreported assembly) next to čl. 13 (must ban it).
  Defamation law čl. 5 (civil liability) next to the offences against honour in the criminal code of RS (MH-2314).

## Strike, safety at work and labour disputes (MH-2325)

Acts: `rs/zakon-o-strajku`, `rs/zakon-o-zastiti-na-radu`, `rs/zakon-o-mirnom-rjesavanju-radnih-sporova`

- **Script**: Latin, as the National Assembly adopted them; the wording is the gazette's. Norms: change `scripts/corpus/labour_rs_brcko_norms.txt` and
  `labour_rs_brcko_safety_norms.txt` and run `labour_rs_brcko_norms.py`.
- **Safety law: cite the numbers in force.** 13/10 renumbered the articles from čl. 50 and left the references in the text, so its fines still print
  the numbers of 1/08 ('član 54. stav 1.' is now čl. 53 st. 1). In the norms `quote` has the printed number and `refs` the present one.
- **Leads, not findings, strike law**: 23/20 deleted čl. 14 (compulsory settlement in activities of general interest), while the disputes law čl. 32, 33 makes
  the proposal to the Agency a duty there; strike law čl. 7 st. 2, 3 says 'mogu'. Workers for the minimum process are named five days before the
  strike (čl. 12 st. 4), the strike is announced ten days before (čl. 13). Čl. 24 st. 1 tač. d fines the term of čl. 13 by citing čl. 12. Čl. 16 st. 6
  withholds the protection of st. 1, 3 and 5, not of st. 4.
- **Leads, safety law**: the fines cite articles that no longer carry the duty (above); čl. 64 st. 1 tač. t cites čl. 37 st. 4 for the licence (it is st. 2); čl. 69
  cites čl. 49 tač. b and v, replaced by 13/10; čl. 71 orders a rulebook under čl. 50 st. 4, deleted. Appeals against the inspector go to the minister
  (čl. 62 st. 2): compare the law on inspections, not in the corpus. Čl. 45 and 47 rest on the Zakon o savjetu radnika 26/01.
- **Leads, disputes law**: the report is due within 30 days of taking over the case (čl. 12 st. 3), beside the steps of čl. 16, 18, 22, 24; refusal ends
  the procedure on a dispute of interests (čl. 28), beside the duty of čl. 32; the general administrative procedure applies to what is not regulated (čl. 13).

## Zakon o izvršnom postupku (MH-2617)

Acts: `rs/zakon-o-izvrsnom-postupku`

The text is 59/03 with nine amending laws applied by hand; sources: `corpus/sources/rs.md`. It is the RS twin of `fbih/zakon-o-izvrsnom-postupku`, mostly with the same article numbers.

- **čl. 166 st. 7 and 8** (119/26, December 2026) take money needed for work of general interest out of enforcement, also in cases already begun. The limits by budget line that 98/14 had put in st. 8 and 9 were struck down in 2016 (U-65/15).
- **čl. 50** prints two paragraphs "(6)": the first is from 67/13, the second from 59/03.
- **'Ovog zakona' in inserted text** can mean the amending law (čl. 31 st. 4, 166 st. 8, 203 st. 4, 229a st. 1); `meta.json` lists the cases.
- **Norms** (MH-2629): 607 for čl. 1 to 115, all read; conventions: `civil-procedure.md`, "RS law on enforcement". Norms on the second čl. 50 "(6)" are `#cl-50`; on "(2a)", "(3a)" (čl. 21, 60, 69) `#cl-21` etc.
- **Leads, read; searched in MH-2631** (`documentation/leads/mh-2631-rs-enforcement.md`, BIH-3951 to 3955):
  - čl. 69 st. 3a cites st. 1 for the consent of st. 3;
  - čl. 89 st. 6 gives a right of pre-emption at the price reached at the *third* hearing. 57/12 deleted the third hearing (st. 5), and 67/13 has the court discontinue after the second (čl. 95 st. 1);
  - čl. 90 st. 3 sends to the conditions of čl. 69 st. 4, rewritten by 57/12;
  - čl. 43 st. 6 cites 'st. 32. do 54. ovog člana' in an article of six paragraphs (LINT-00354, LINT-00355; the FBiH law has 3 to 5);
  - čl. 231a postpones the application of čl. 231 until special laws are passed, čl. 229a the enforcement of claims on budgets from 1992 to 1996.

## Zakon o krivičnom postupku Republike Srpske (MH-2581)

Acts: `rs/zakon-o-krivicnom-postupku-republike-srpske`

- **Norms**: 2,044, every paragraph of the 448 articles with text (čl. 377 to 381 are repealed). The wording started from the parallel FBiH, state and Brčko laws; every provision was read against the RS text and its
  numbers, bodies and references taken from it. Conventions: `corpus/conventions/criminal-procedure.md`, "RS law (MH-2581)".
- **Only in this law, or different from the parallel laws**: the rights and complaint of the injured party and the injured party as prosecutor (čl. 46a to 46k), the request for the protection of legality (čl. 350 to 357), the third instance (čl. 333), compulsory psychiatric treatment (čl. 383 to 383ž).
- **Leads for MH-96, read but not searched or decided**:
  - čl. 46b st. 1 (8 days to inform the injured party that no investigation is conducted) beside čl. 224 st. 5 (3 days);
  - čl. 25 st. 2 (the court that first confirmed the indictment) beside čl. 30 st. 1 and 3 (the court that first began the proceedings);
  - čl. 120 st. 2 and st. 3 regulate the record of an oral request for a search warrant twice; only st. 3 has the 24 hours run from the issue of the warrant;
  - čl. 203 st. 3 (detention until the judgment is final) beside st. 6 (after it is final, until the penalty begins);
  - čl. 204 st. 1 (24 hours) and čl. 15 st. 4 of the RS Constitution (three days);
  - čl. 408 st. 1 b) excludes compensation where the prosecutor did *not* prosecute before the competent court (the FBiH, state and Brčko laws: where the prosecutor did), and čl. 409 st. 3 decides the claim in that case only if the prosecutor did not;
  - čl. 413 st. 5 gives six months "iz člana 409. stav 1", which sets three years.
- **References that seem wrong, as printed**: čl. 119 st. 1 b) cites čl. 114 st. 1 for persons and traces named in čl. 115; čl. 232 st. 1 b) cites čl. 214 (offences abroad), while insanity stands in čl. 216; čl. 249a cites
  čl. 46b st. 1 for the injured party's time limit, which is in st. 2.
- **Slips in the text, as printed**: čl. 191 st. 2 'donošenje' (for 'dovođenje'), čl. 88 st. 2 'opozivanju', čl. 388 'službenoj ocjeni' (the parallel laws: 'slobodnoj ocjeni').

## Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske (MH-2619, MH-2622)

Acts: `rs/zakon-o-izvrsenju-krivicnih-i-prekrsajnih-sankcija-republike-srpske`

- **Norms**: 1353 (610 for čl. 1 to 106, MH-2619; 743 for čl. 107 to the end, MH-2622), every paragraph and list item read. Written by hand in `scripts/corpus/rs_execution_of_sanctions_norms.txt`; change them there
  and run `rs_execution_of_sanctions_norms.py`. Conventions: `corpus/conventions/criminal-law.md`, "The RS law (MH-2619)".
- **Reading**: 'Ustanova' is the prison, 'ministar' the minister of justice (čl. 7, 12). 'Osuđeni' is convicted of an offence, 'kažnjeni' punished for a misdemeanour, 'zatvorenik' anyone serving prison, for a misdemeanour too (čl. 11).
  čl. 42 st. 3 and 55 st. 5 allow 'spor pred nadležnim sudom' without saying an administrative dispute; čl. 30v st. 3 and 30đ st. 4 and 9 say so.
- **Leads for the candidate search (MH-2623), read but not searched or decided**:
  - čl. 96 st. 2 and 4: the director may have letters and calls controlled, or deny them, for reasons of security, without a court decision; čl. 22 of the RS Constitution lets a law depart from the secrecy of letters only on a court decision;
  - čl. 6 st. 3 and 81 st. 4 exclude an administrative dispute over the prisoner's rights: compare čl. 16 of the RS Constitution (equal protection, right to a remedy) and the law on administrative disputes;
  - čl. 95 st. 1 makes contact with the family depend on the proposal of the treatment service and the director's approval; čl. 96 st. 1 gives letters 'bez ograničenja' and čl. 97 st. 1 two visits a month, approval being named only for other persons;
  - čl. 81 st. 1 gives an appeal against the ruling that dismisses ('odbija') a request for postponement; for one that rejects it ('odbacuje', čl. 80 st. 3) no appeal is named;
  - čl. 30g st. 5 and 7 and čl. 30đ st. 3: the appeal goes to the body that made the decision (minister or director), while čl. 30đ st. 8 sends the appeal against the director's rulings to the minister;
  - čl. 37 st. 3: an objection against the minister's ruling, no body named;
  - čl. 26 st. 7 (added by 29/26): prison doctors may work until 68; čl. 44 st. 1 tač. 4 ends employment when the conditions for an old-age pension are met, with no exception;
  - čl. 29 st. 2 (fixed-term work up to 24 months), čl. 48 and 49 (fines of up to 20 and 30% of the salary) and čl. 55 st. 2 (half salary while suspended): compare the Zakon o radu, which applies only to what this law leaves open (čl. 46);
  - čl. 74 st. 3: the president of the court may ask for the travel document to be taken away: compare the state law on travel documents;
  - postponement of the sentence (čl. 78 to 81): for illness as long as it lasts, for an exam two months; the FBiH law sets at most one year for illness (its čl. 27 st. 2).
- **Reading, čl. 107 to the end**: most provisions are passive and name no actor; the norm then names the one another paragraph gives (čl. 140 st. 4 the director for privileges, čl. 169 for special measures, čl. 159 st. 3 the commission for punishments)
  and says "(the text names no actor)". 'Samica' is solitary confinement, a disciplinary punishment (čl. 158); 'usamljenje' is isolation, a special measure (čl. 168, 173). 'Zatvorenik' on conditional release stays the prisoner.
- **Leads from čl. 107 to the end (MH-2622), read but not searched or decided**:
  - čl. 243 st. 2 to 4: the Court of BiH, the Brčko courts, the Ministry of Justice of BiH and the Judicial Commission must have the RS minister's consent before sending a person to prison, ordering detention or transferring a prisoner: compare the state and Brčko laws
    on the execution of sanctions and on criminal procedure (competence of an entity law over state bodies);
  - čl. 184 st. 3 counts every late return from a privilege as an escape, čl. 142 st. 8 only an unjustified delay of more than 24 hours; čl. 157 st. 1 tač. 12 makes an unjustified delay a breach of its own beside escape (tač. 3), and čl. 158 st. 8 ends privileges for three to six months, for escape at least a year;
  - čl. 227 st. 2 applies čl. 226 st. 2 to the costs of treating addiction, but that paragraph is on the order of execution; the costs are in čl. 225;
  - čl. 234 tač. 2 fines the responsible person of the specialised health institution without saying for what conduct; čl. 233 tač. 2 names a measure ('obaveznog psihijatrijskog liječenja od zavisnosti') that neither this law (čl. 226) nor the Criminal Code (čl. 72) has;
  - čl. 229 st. 3 forbids leaving the dwelling without exception, while čl. 46 st. 4 of the Criminal Code excepts the cases this law provides; čl. 229 st. 2 leaves out the offender's consent, which čl. 46 st. 3 of the Criminal Code requires. čl. 230 st. 2 takes all of čl. 72 to 196 away from
    house imprisonment, postponement and conditional release with them (čl. 47 of the Criminal Code allows conditional release to every convicted person);
  - čl. 226 st. 1 executes compulsory treatment of addiction in the institution in Sokolac; čl. 76 st. 2 of the Criminal Code also allows the prison or another institution;
  - čl. 201 st. 2 postpones a misdemeanour sentence from three months of pregnancy, čl. 78 st. 1 tač. 8 a criminal one only after six;
  - čl. 201 st. 1 allows the same reasons for postponement as for criminal sentences, for up to 60 days (st. 3), while čl. 78 allows illness as long as it lasts;
  - čl. 183 st. 2 lets a member of the security service enter and search a dwelling without a court order to catch an escaped prisoner; čl. 24 of the RS Constitution allows it to catch 'učinioca krivičnog djela' (misdemeanants serve prison too) under conditions set by law;
  - čl. 198 st. 2 controls the letters and calls of prisoners for life without a reason or a decision: with čl. 96 (above), compare čl. 22 of the RS Constitution;
  - čl. 152 st. 1 and 4, 189 st. 8 and 190 st. 4: the appeal goes to the minister who decided or appointed the Commission; čl. 148 st. 2, 149 st. 2, 150 st. 4, 151 st. 4, 188 st. 1 and 191 st. 7 allow none; čl. 152 st. 5, 159 st. 6, 173 st. 3 and 209 st. 6 exclude an administrative dispute;
  - čl. 209 st. 3 and 4: the court orders the transfer of a detainee with the minister's consent, and the appeal goes to the president of that court: compare the RS law on criminal procedure (supervision of detention, čl. 214);
  - čl. 173 and 174: isolation up to 60 days, 120 in all; the FBiH law sets at most three months without interruption (its čl. 99 st. 1). čl. 191 (early release after 4/5 of the sentence by the director, no appeal);
  - čl. 126 st. 3: restraint for at most 12 hours without interruption, čl. 171 st. 5 reviews it every six hours, with no limit of its own;
  - čl. 121 st. 1 treats only with consent, čl. 133 st. 1 lets the doctor act without it on a hunger strike (or an expert team, where a special law or other regulation so provides): compare the law on health care;
  - čl. 137 st. 5 gives two hours outdoors as a minimum, čl. 164 st. 2 in solitary confinement 'najmanje do dva sata' (no clear minimum).
- **References as printed**: čl. 196 applies čl. 72 to 196, itself included (its `refs` leave itself out); čl. 190 st. 6 and 7 cite st. 3 for the ruling revoking conditional release, which st. 2 and 5 give; čl. 165 (stopping solitary confinement) stands under the title on material liability.
- **As printed**: čl. 3 st. 2 'obez6jeđuje' (a digit for 'b'; not compared again with the Assembly's file); čl. 73 st. 4 cites the Law on Criminal Procedure as '53/12 i 91/17', though it was amended later; čl. 92 st. 2 gives food in 'džula' (12.500 and 14.500), as the FBiH law does.
