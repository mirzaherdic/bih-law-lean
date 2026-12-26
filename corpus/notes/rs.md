# Notes on single acts: Republika Srpska

Notes on single acts (or a few acts) of this legal order, moved here unchanged from `corpus/README.md` by
MH-638. The general rules are in `corpus/README.md`; the conventions for kinds of act in `corpus/conventions/`.
Each section names its acts' directories under `corpus/`.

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
- **Leads for the candidate search**, not checked further: čl. 371 (ten years) equals or exceeds the special periods of čl. 376 to 379, so what čl. 379 adds; čl. 399 st. 1 caps agreed interest between natural persons at the rate on sight deposits;
  čl. 170 st. 2 still says 'radnik' where st. 1 has 'zaposleni'; čl. 104 st. 2 hands the performance to the 'opština'. And the FBiH leads in `corpus/notes/fbih--obligations.md`.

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

## Закон о привредним друштвима Републике Српске (MH-303)

Act: `rs/zakon-o-privrednim-drustvima` (127/08 with 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25)

- **Text**: consolidated here (`scripts/corpus/company.py`, entry `rs-companies`; 291 edits in `scripts/corpus/amendments/rs-zakon-o-privrednim-drustvima.json`), in Cyrillic as the gazette prints it; article ids are Latin (`čl. 416đ`). Sources and their gaps: `corpus/sources/rs--finance.md`, "Company law (MH-303)".
- **Structure**: general čl. 1–47; ortačko društvo čl. 48–84; komanditno čl. 85–98; d.o.o. čl. 99–178; a.d. čl. 179–337; liquidation čl. 338–356; connected companies čl. 357–367; reorganisation čl. 368–432; large property čl. 433, 434; dissenting shareholders čl. 435–437; squeeze-out čl. 438–440; fines čl. 441; final čl. 442–446.
- **As printed**: no item г) in čl. 165 st. 2 and čl. 323 st. 2; no title on čl. 231, 329, 421.
- **Leads, not searched** (seen at ingestion):
  - squeeze-out: default interest runs from the delivery of the court's decision to the company (čl. 438a st. 3) or from the entry in the register (čl. 438v st. 7);
  - čl. 210 st. 6: 'Дивиденда из става 3. тачка г)', but since 67/13 the dividend is item д) and г) are the statutory reserves;
  - fine: čl. 441 st. 1 е) punishes not paying 'најмање половину новчаног дијела' and cites čl. 107 st. 1, but the half and its due dates are in čl. 107 st. 2, which applies only from 5.000 KM; st. 1 (at least 1 KM) knows no half. The other references of čl. 441 were not all checked against the amended articles.

## Zakon o stečaju and Zakon o likvidacionom postupku (MH-2322)

Acts: `rs/zakon-o-stecaju`, `rs/zakon-o-likvidacionom-postupku`

- **Norms**: every paragraph and list item, written by hand in `scripts/corpus/rs_insolvency_norms/`; change them there and run `rs_insolvency_norms.py`. Conventions: `corpus/conventions/insolvency--rs.md`.
- **References that do not fit, as printed** (bankruptcy law; in brackets what the subject suggests): čl. 52 st. 5 (čl. 34 'stav 5'; the article has only items); čl. 87 st. 1 (čl. 21 st. 3, on hearing the debtor);
  čl. 92 st. 1 (čl. 186 to 195; realisation is in čl. 157 to 165); čl. 112 st. 7 (st. 3; the request is in st. 5); čl. 130 st. 2 (čl. 127 st. 2; čl. 129); čl. 151 st. 8 (audit of st. 6; st. 5); čl. 172 st. 6 (st. 2 and 4;
  st. 5); čl. 183 st. 4 (čl. 128, employment contracts; čl. 182) and st. 18 (čl. 190, 191); čl. 241 st. 1 (čl. 186; čl. 240); čl. 256 st. 2 tač. 3 (čl. 239); čl. 273 st. 2 (čl. 267 st. 1 tač. 4; čl. 269 st. 4).
  The quote and `refs` keep the printed number.
- **čl. 99 st. 2 tač. 4** has 30 days where čl. 53 st. 6, 56, 58, 102 and 290 have 60, and ends with words of a penal provision. A search lead, not yet a finding.

## Decrees on state aid (MH-2207)

Acts: `rs/uredba-o-namjeni-kriterijumima-i-uslovima-za-dodjelu-drzavne-pomoci-u-republici-srpskoj` (P), `rs/uredba-o-dodjeli-drzavne-pomoci-privrednim-subjektima-za-obavljanje-javnih-usluga-od-opsteg-ekonomskog-interesa` (S), `rs/uredba-o-uslovima-i-postupku-za-dodjelu-drzavne-pomoci-male-vrijednosti-de-minimis-pomoc` (M), `rs/uredba-o-nacinu-i-postupku-prijavljivanja-drzavne-pomoci-u-republici-srpskoj` (N), `rs/uredba-o-metodologiji-izrade-godisnjeg-izvjestaja-i-popisa-dodijeljene-drzavne-pomoci-u-republici-srpskoj` (R)

- Language: P, S, M (111/20) and N (105/13) are the Cyrillic edition of the gazette, R (54/14) the Bosnian one in Latin.
- Structure of P, S and M: paragraphs '(1)', items '1)', sub-items '1.' ('подтачка') and, in P čl. 15 st. 1, dashes. N čl. 9 st. 1 has items 'а)', 'б)', 'в)'. Forms are the entries `Prilog 1` (N) and `Prilog 1` to `Prilog 3` (M).
- N and R were written under 10/12 before 39/20 amended the state law; P, S and M cite both.
- **Leads** (seen at ingest, not searched): S čl. 9 (approval of compensation goes through the Ministry within 30 days) next to N čl. 9 st. 1; P čl. 2 (sizes of undertakings) next to the RS law on small and medium enterprises, which is not in `corpus/rs`; R čl. 3 st. 3 (data by 15 May) next to S čl. 9 st. 7 and čl. 18 st. 1 (by 30 April); M čl. 7 st. 1 (200.000 euro) next to S čl. 13 st. 1 (500.000 euro) and the later FBiH and state de minimis rules (22/25, 70/26).
- **Norms (MH-2221)**: S 108, M 93, N 30, R 70, every paragraph and item linked; P is MH-2222. Read as printed: M čl. 9 st. 3 says 'из става 2. ове уредбе' for the paragraph of the same article; S čl. 8 st. 2 says 'износ накнаде' where the 10% can only
  mean the excess; the columns of M Prilog 3 are numbered 1 to 9, 11, 12.
- **More leads from the extraction (MH-2221), not searched**:
  - S čl. 10 st. 1 wants items 1) to 5) met cumulatively, but item 4) (chosen by procurement) and item 5) (not chosen by procurement) exclude each other;
  - S čl. 18 st. 1 (de minimis data by 30 April) next to M čl. 14 st. 2 (15 days from the grant); S čl. 18 st. 3 (20 days to answer the Council) next to M čl. 15 (30 days);
  - S čl. 14 st. 1 tač. 4 (no de minimis aid to road carriers of goods) next to M čl. 7 st. 2 (100.000 euro), each for its own aid; S čl. 16 st. 3 next to M čl. 16 st. 2 on cumulation;
  - N čl. 2 st. 1 and R čl. 2 st. 1 (grantors are bodies and public enterprises) next to S čl. 3 st. 3, M čl. 4 st. 1 and the state law čl. 3 st. 2 (every legal person that grants aid);
  - N čl. 9 st. 1 lists no decision refusing aid; its 30 days have no starting point, S čl. 9 st. 2 counts them from receipt; N čl. 4 st. 1 sends the applicant to the form of the Council of Ministers' decision 64/13;
  - M čl. 13 st. 1 asks for a statement on de minimis aid, its form (Prilog 1) also for other state aid; M čl. 11 tač. 7 prints 'или' only between sub-items 3. and 4.

## Decree on the purpose and criteria of state aid: norms (MH-2222)

Act: `rs/uredba-o-namjeni-kriterijumima-i-uslovima-za-dodjelu-drzavne-pomoci-u-republici-srpskoj` (111/20)

- The norms are written in `scripts/corpus/rs_state_aid_norms.txt` and expanded by `rs_state_aid_norms.py`; change them there, never in `norms.jsonl`.
- Read as printed, said in `conditions` or `action`: '3 mW' of wind capacity (čl. 90 st. 3, 92 st. 1) as 3 MW; 'налог за санацију' after a negative decision (čl. 30 st. 5), where recovery would be expected; 'LPG' for liquefied natural gas (čl. 93 st. 2 tač. 2).
- **Leads** (seen at extraction, not searched; for MH-2224):
  - čl. 28 st. 5 bars rescue and restructuring aid to steel undertakings; čl. 103 allows restructuring aid to a steel undertaking in difficulty;
  - čl. 12 st. 4: the 10% increase needs a development index of 50% to 75%, the 20% one an index below 75%, so the ranges overlap;
  - čl. 36 st. 2: the Council must approve the simplified restructuring plan within six months of the first instalment, while čl. 36 st. 1 lets the beneficiary submit a plan until the aid ends (up to 18 months, čl. 34 st. 1);
  - čl. 22 st. 4 asks for one of four conditions for intangible assets, čl. 10 st. 9 for all four;
  - references: čl. 91 st. 2 to the competition 'из члана 90' (it is in čl. 89; čl. 90 is aid without one), čl. 114 st. 2 to st. 1 tač. 1 for the catchment area (it is in tač. 3);
  - čl. 89 st. 8 explains negative prices as a production price above the market price;
  - čl. 28, 34, 36, 38 to 41 and 43 to 45 give the State Aid Council, a state body, powers and duties in an entity decree (compare the state law's list of its powers).

## Закон о слободним зонама Републике Српске (MH-2256)

Act: `rs/zakon-o-slobodnim-zonama-republike-srpske` (15/21)

- **Norms**: all 34 articles, every paragraph and list item (96), written by hand in `scripts/corpus/entity_free_zones_norms.txt` (with the FBiH law's); change them there. Conventions: `corpus/conventions/tax.md`.
- **Structure**: scope, aim, terms čl. 1–8; founding and the Government's consent čl. 9–16; state decisions, rulebook, managing company, start čl. 17–20; business in the zone čl. 21–27; reports and end čl. 28, 29; supervision, fines, final provisions čl. 30–34.
- **Leads, not searched** (seen at extraction; state law = 99/09, `state/zakon-o-slobodnim-zonama-u-bosni-i-hercegovini`):
  - the leads on management, contract, rulebook, fines, report and refusal of the FBiH law (`corpus/notes/fbih--trade-and-tourism.md`) arise here too: čl. 9 st. 2, 18 st. 1, 19 st. 1 and 3, 31, 28 st. 2, 16 st. 3;
  - indirect taxes: čl. 26 (no quantitative limits; VAT, duty on goods released to the market; free trade between users) and čl. 27 st. 3 (VAT reliefs apply to imports and to trade within the zone) next to the state VAT law and customs law 58/15,
    and to the state's competence for indirect taxation;
  - places: motorway, main road, river port, airport, main railway line 'and similar places' (čl. 5 st. 1); separate parts only if they form one functional whole (čl. 5 st. 3), which the state law čl. 3 st. 2 does not ask;
  - activities must not endanger 'безбједност Републике Српске' (čl. 8); state law čl. 4: the security of the country;
  - users: legal persons and entrepreneurs (čl. 7); state law čl. 2 st. 3: also natural persons;
  - čl. 16 st. 4 bars an appeal against the 'рјешења' of st. 2, which speaks of a proposal; no provision gives the Government a time limit (FBiH čl. 13 st. 3: 30 days);
  - čl. 13 st. 4: the ministry checks ex officio the local consent (čl. 12 st. 2 tač. 7) that the founder must attach (čl. 13 st. 3 tač. 7); čl. 32 names the report rulebook otherwise than čl. 28 st. 4.

## Rulebooks on free zones (MH-2257)

Acts: `rs/pravilnik-o-kriterijumima-za-ocjenu-ekonomske-opravdanosti-osnivanja-slobodne-zone` (54/21),
`rs/pravilnik-o-sadrzaju-izvjestaja-o-poslovanju-slobodne-zone` (87/21)

- **Norms**: 15 and 12, every paragraph and list item linked or covered, written by hand in `scripts/corpus/rs_free_zone_rulebooks_norms.py`; change them there. The form of 87/21 is `Prilog`, cited whole (one norm per table, one for the declaration, one for the footnote).
- **54/21**: a zone is justified only if all five criteria are positive (čl. 8): over 3 million KM of investment, 1 million of it in the first year (čl. 3); development of the area or of firms outside the zone (čl. 4); 100 workers in two years (čl. 5); technology (čl. 6); 50 % exported (čl. 7).
- **Leads, not searched** (law = RS law on free zones 15/21; state law = 99/09):
  - report: by the end of March (87/21 čl. 3 st. 1), as the state law čl. 14 st. 1; the law čl. 28 st. 2 gives 90 days after the year, which is 31 March, but 30 March in a leap year; the law čl. 31 tač. 3 fines by the 90 days;
  - the fixed thresholds of 54/21 čl. 3 and 5 are not in the law čl. 14 st. 1, which asks for 'positive effects', nor in the state law čl. 7 st. 2: whether 'детаљније уређује' covers them;
  - 54/21 čl. 9 applies the same criteria (investment in the zone's first year, 100 workers in its first two years) to a change of the boundaries of a zone already at work;
  - 54/21 čl. 5: items 1) and 2) are joined by a comma only, čl. 4 by 'или'; čl. 7 'најмање 50%', the law čl. 14 st. 1 'прелазити најмање 50%';
  - 87/21 čl. 2 tač. 6 asks for the founder's stamp without exception, the form's footnote not from natural persons; the law čl. 19 st. 5 lets the founder manage the zone itself, 87/21 čl. 3 st. 1 knows only a report through the managing company.

## Zakon o prekršajima Republike Srpske (MH-98)

Acts: `rs/zakon-o-prekrsajima-republike-srpske`

- **Which text applied when.** čl. 232 (deprivation of liberty for an unpaid fine) was held unconstitutional in 2015 (36/15) and deleted by 110/16;
  čl. 191 st. 5 (appeal only against the sanction) in 2021 (19/21), the article replaced by 90/23.
- **Leads, not findings.** čl. 156 st. 1 has had a third ground for rejecting a request for a court decision since 100/17, but st. 4 (the order
  becomes final) still names only t. 1) and 2). čl. 42 st. 4 forbids replacing a fine by prison for a pregnant woman or a mother, čl. 235
  says nothing of it. čl. 116 st. 1 cites čl. 104 (limitation) for the grounds of exclusion, which stand in čl. 114.

## Zakon o poreskom postupku, Zakon o porezu na dobit and Zakon o porezu na dohodak: norms (MH-75)

Acts: `rs/zakon-o-poreskom-postupku-republike-srpske`, `rs/zakon-o-porezu-na-dobit`, `rs/zakon-o-porezu-na-dohodak`

- Conventions: `corpus/conventions/tax.md`, the MH-75 entry. In the procedure law čl. 34, paragraph (6) is printed inside the line of paragraph (5), so
  its norm sits on `čl. 34 st. 5`. Čl. 48 st. 3 prints 'od dana otpočinjanja' where 'do dana' is meant; the norm reads it as the latest day and says so.
- Leads for the candidate search (MH-77), read in the text but not searched or decided:
  - Procedure law: a change of the main place of business is reported by the end of the year (čl. 34 st. 5) or within eight days (čl. 35 st. 3, 4). A
    return may be amended within one year (čl. 48 st. 2) or, 'izuzetno', until limitation (st. 6). A certificate is due in eight days, silence counts as
    refusal after 15 (čl. 17 st. 2, 4). Collection ends when the taxpayer is deleted from the register (čl. 64 st. 3), a ground čl. 65 does not list.
    Čl. 112 st. 2 tač. 3 fines conduct in a field control but names documents for an office control. Čl. 117 st. 1 tač. 1 fines the debtor's debtor and
    speaks of 'svom dužniku' and 'njegovog dužnika', the reverse of čl. 69 st. 1 tač. 3.
  - Income tax: **čl. 44 sets no tax for an income over 30,000,000 and up to 40,000,000 KM** (tač. 4 ends at 30, tač. 5 starts at 40 million). A net
    capital loss is deducted from income (čl. 41), while čl. 40 st. 4, 5 let a loss on investment property cover only gains of the same kind.
    References that miss: čl. 39 st. 8 (to st. 5; the price of securities is in st. 7), čl. 71 tač. 1 (to čl. 10 st. 10; the rulebook is in st. 12).
  - Profit tax: čl. 61 tač. 2 refers to čl. 12a st. 8; the depreciation rulebook is in st. 9.

## Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku: norms (MH-2315)

Acts: `rs/zakon-o-zastiti-i-postupanju-sa-djecom-i-maloljetnicima-u-krivicnom-postupku`

- **Norms**: 887, every paragraph read. The wording started from the parallel FBiH and Brčko acts; every provision whose text differs was read against the RS text and rewritten.
  List labels are Cyrillic, so an item's norm sits on its paragraph and its action begins '(tač. …)' in Latin letters.
- **Leads, not searched**: čl. 77 st. 2 and 87 st. 2 cite čl. 23 for the police warning, which is in čl. 22 (61/13 and 68/20 changed both). čl. 162 st. 4 cites čl. 163
  st. 4 for an age limit that stands in st. 6.

## Zakon o upravnim sporovima (MH-2316)

Acts: `rs/zakon-o-upravnim-sporovima`

- **Norms**: all 70 articles, in `scripts/corpus/entity_administrative_disputes_norms.txt` (with the Brčko law). Paragraphs have no numbers and are cited by position. Addressees as in the
  FBiH law (`corpus/notes/fbih.md`), with `district court (okružni sud)` and `Supreme Court of Republika Srpska (…)`. A second time limit after a repeated request is `further_deadline_days`. The items '1.' of čl. 65 st. 1 are further norms on the paragraph.
- **References that do not fit**, kept as printed: čl. 56, 60, 61, 62 and 65 st. 1 (list in `meta.json`); from čl. 55 on most point one or more articles too low.
- **Leads for the candidate search, read but not searched or decided**:
  - fines: čl. 65 st. 1 item 1 fines a missing decision under čl. 14 st. 2; item 4 speaks of files the *court* does not send;
  - postponement: before 63/11 a claimant who had asked the authority could not ask the court (čl. 14 st. 4); now both roads are open, and the court's postponement lasts at most 60 days while the
    authority's lasts until the final decision (st. 2);
  - čl. 42 st. 2: no reopening after five years, with exceptions; čl. 41 st. 1 tač. 6 (a party left out) is not among them;
  - čl. 45 st. 1 (single judge, no hearing) and čl. 46 st. 4 (the same judgment decides the main matter) against čl. 29 st. 3 (facts established at a hearing);
  - čl. 6 (panel of three only in complex cases) against čl. 26, 28 and 29 st. 3, which speak only of the panel;
  - čl. 17 gives the second-instance body 60 days; compare the time limits of the Zakon o opštem upravnom postupku.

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

## Zakon o doprinosima (MH-2323)

Acts: `rs/zakon-o-doprinosima`

- **Conventions**: `corpus/conventions/tax.md`, and the FBiH Zakon o doprinosima: who is liable is a `definition` of the `taxpayer (obveznik doprinosa)`, one per item. New addressees:
  `payer of contributions (uplatilac doprinosa)`, `contribution base (osnovica doprinosa)` with `percent` or `percent_min` of the average gross wage,
  `contribution rate (stopa doprinosa)` with `rate_percent`. `day_of_month` is a monthly due day. Provisions an amending law wrote say so in `conditions`.
- **Leads, not searched** (seen at extraction):
  - Čl. 19 tač. 7 cites 'člana 6. stav 1.'; čl. 6 has one paragraph with nine items, and item 1 (youth cooperatives) is meant. Čl. 14 and 18 cite items of čl. 8 and 3 without the paragraph.
  - Čl. 16b (132/22) sets a base; čl. 24 st. 1 names it, st. 2 (income not paid) names only čl. 16a.
  - Čl. 16a: the base is the 'najniža plata'; čl. 10a st. 1 says 'najniža bruto plata', st. 2 both. A person sent to work abroad fits both čl. 3 st. 1 tač. 1 and tač. 13.
  - Čl. 5 tač. 5 (renting rooms) and čl. 3 st. 1 tač. 6 with čl. 6 tač. 8 since 110/24: one activity may fall under both. Čl. 18 lets a person under čl. 5 pay personally but names neither čl. 3 st. 1 tač. 6 nor čl. 6 tač. 7, 8.
  - Čl. 13 st. 1 sets a base of 50% for čl. 6 tač. 6, whose payer is the Employment Bureau (čl. 19 tač. 9).
  - Čl. 3 st. 2, 3 cite čl. 14 st. 2, 3 of the income tax law, as 110/24 rewrote it the same day. Compare the rates and persons with the RS laws on pension insurance, health insurance and labour.

## Zakon o zaštiti od klevete and Zakon o javnom okupljanju (MH-2332)

Acts: `rs/zakon-o-zastiti-od-klevete` (37/01), `rs/zakon-o-javnom-okupljanju` (118/08)

- **Norms**: 44 and 153, in `scripts/corpus/assembly_defamation_norms.txt`. The defamation law's items are Cyrillic: on the paragraph, `(item a)`, `(item b)`, `(item v)`, `(item g)`. The assembly law's items đ) and ž) likewise.
- **Assembly law čl. 12 breaks off** after item đ) in the adopted text, and its 'na udaljenosti najmanje 50 metara' is read as nearer than 50 m. Čl. 29 applies čl. 13 to 22 to public events: read them with every norm on those articles.
- **Leads, read but not searched or decided**: assembly law čl. 13 st. 2 (ban at the latest 24 hours before) next to čl. 14 st. 4 (24 hours for the appeal); čl. 30 st. 1 (no report) next to st. 6, which applies the rules on public events to
  gatherings for gain although st. 1 excludes those; čl. 31 st. 1 and 32 against the limits of fines in the misdemeanour law; čl. 21 (may stop an unreported assembly) next to čl. 13 (must ban it).
  Defamation law čl. 5 (civil liability) next to the offences against honour in the criminal code of RS (MH-2314).

## Zakon o sudovima and Zakon o Ustavnom sudu Republike Srpske (MH-2318)

Acts: `rs/zakon-o-sudovima-republike-srpske`, `rs/zakon-o-ustavnom-sudu-republike-srpske`

- **Conventions**: addressees and value keys of the FBiH law on courts (`corpus/notes/fbih--courts.md`), with `district court (okružni sud)`, `district commercial court
  (okružni privredni sud)`, `Constitutional Court (Ustavni sud)` and `Council for the Protection of Vital Interest (Vijeće …)`. A list with a label such as đ, ž or lj has no
  tač. form: its norms sit on the paragraph and the quote starts with the label. Items 1), 2) under a letter (čl. 30) are further norms on the letter.
- **Which courts work.** Čl. 26 to 29 name courts that begin work only when the Government finds that the conditions exist (čl. 99); čl. 100 and 100a then change the areas of the others.
  The norms' conditions say so. Whether any has begun was not read.
- **Čl. 10, 65, 66 (lay judges)** apply only to proceedings under the earlier procedure laws (čl. 95).
- **Leads for the candidate search, not searched or decided.** Courts law: čl. 28 tač. b still lists Zvornik and Srebrenica beside tač. e (čl. 100a st. 1 explains it); čl. 29 tač. d
  prints 'Okružni sud' among the commercial courts; čl. 28 tač. đ puts the Basic Court in Kozarska Dubica under 'uslovi iz
  člana 99', but čl. 99 st. 1 does not list it (čl. 26 st. 1 tač. u); čl. 100 st. 1, 5 and 8 cite čl. 27 by labels that no longer fit since 100/17 (tač. b, ž, e for a, e, đ; LINT-00338); what the binding view of čl. 54a leaves of
  čl. 3. Constitutional Court law: the Council's time for admissibility is 'jedna sedmica' in čl. 20 st. 2 and seven days in čl. 61 st. 2 (the same length); čl. 15 st. 3 (70 years) and čl. 5, 68
  and 69 against the Constitution; čl. 20 st. 5 ('usvojen – biće usvojen').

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
