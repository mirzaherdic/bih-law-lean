# Notes on single acts: Republika Srpska: health

Part of `corpus/notes/rs.md`, which names the other parts; moved here word for word.

## Zakon o zaštiti mentalnog zdravlja (MH-2783)

Act: `rs/zakon-o-zastiti-mentalnog-zdravlja` (67/20, no amendment); all 68 articles extracted in MH-3107, 234 norms.

- **It leaves detention without consent to the law on non-contentious procedure** (čl. 33; also čl. 8, 30 st. 1, 43 st. 2): no longest time and no time for proposing an extension of its own, unlike the laws of FBiH
  and Brčko. So čl. 44 to 59 of that law govern, with one year (čl. 54) and 30 days (čl. 55). Forensic psychiatry follows criminal procedure and the law on the execution of sanctions (čl. 34).
- **What it adds**: its own grounds for detention without consent (čl. 32), wider than danger; st. 1 joins its three items with no word, so whether one is enough is not written.
- **Leads seen while reading in MH-3107, not findings.**
  - Čl. 36 st. 2 and 3 let a neuropsychiatrist order physical restraint; st. 5 (extension) and čl. 37 (monitoring) name only the psychiatrist and the child psychiatrist.
  - Čl. 35 st. 2 and 3 ask for an explanation of the consequences and an official note; čl. 63 st. 1 items 5 and 6 fine an explanation that was not in writing.
  - Čl. 40 st. 1 item 4 asks for the person's own consent to electroconvulsive treatment and has no rule for a person unable to consent; čl. 31 st. 3 lets the legal representative consent to interventions.
  - Čl. 16 st. 2 item 9 allows restricting items 2, 3 and 4; item 4 is the ban on media use of recordings without consent.
  - Čl. 63 st. 1 item 11 fines a legal person that 'prohibits' unlawful acts, the words of the inspector's power in čl. 57 st. 1 item 7.
  - No fine for a breach of čl. 36 (when restraint is allowed), 40 (electroconvulsive treatment) or 51 to 54 (prohibitions); čl. 57 st. 2 has the inspector file a criminal report for the latter.
  - Compare the fines of čl. 63 and 64 with the limits of the RS misdemeanour law, and čl. 16 st. 1 item 14 with the abortion law 34/08.
- **Used for** BIH-3963. **Searched in MH-3404** (`documentation/leads/mh-3404-mental-disorders.md`) within itself, against čl. 44 to 59, criminal procedure, execution of sanctions and the limits of fines: BIH-4490 (čl. 16 st. 5 vs 17 st. 1), BIH-4491 (čl. 61 vs 63 st. 1 item 11). Not compared: the health care law, family law.
- **Wrong references as printed** are in `meta.json`.

## Pharmacy, health documentation and health chambers (MH-3097)

Acts: `rs/zakon-o-apotekarskoj-djelatnosti` (119/08, 1/12, 33/14, 90/23), `rs/zakon-o-zdravstvenoj-dokumentaciji-i-evidencijama-u-oblasti-zdravstva` (57/22), `rs/zakon-o-zdravstvenim-komorama` (35/03). All articles of the pharmacy and the chambers law extracted in MH-3362 (220 and 71 norms); all articles of the documentation law in MH-3363 (211 norms, below).

- **Bachelor pharmacists (180 ECTS)** were added by 1/12 and removed by 33/14; the text has no trace of them. čl. 21а, 33, 34 and 35 are deleted.
- **Penalties of the pharmacy law** (čl. 49 to 52) were rewritten by 90/23; the numbers of items there follow the relettering.
- **Wrong references as printed** are in each `meta.json`; two are linted: pharmacy čl. 51 (čl. 17 st. 3) and documentation čl. 55 (čl. 29 st. 4).
- **Chambers law**: unnumbered paragraphs, counted by position; dash lists.
- **Medicines and narcotic drugs**: `corpus/sources/rs--health-professions.md` says which RS laws may not be cited.
- **Norms** of the pharmacy and the chambers law are written by `scripts/corpus/rs_pharmacy_chambers_norms.py`: edit its `.txt`, not `norms.jsonl`.
- **Leads seen while reading in MH-3362, not findings; not searched** (the search is MH-3364).
  - Pharmacy čl. 5 st. 1 has medicines issued with and without a prescription; čl. 31 (90/23) has medicines issued in a pharmacy on a prescription, order or issue slip, with no word on those sold without one.
  - Čl. 2 item в) ties the issue slip to the hospital pharmacy and the pharmacy of a dom zdravlja; čl. 31 names also other health care institutions.
  - Not displaying the working hours (čl. 29 st. 2) is fined twice: čl. 49 st. 1 item ж) cites st. 1, 2 and 3 (5,000 to 20,000 KM), čl. 50 st. 1 item г) st. 2 (2,000 to 5,000 KM). Item ж) speaks of not keeping to the hours, so its citation of st. 2 may mean only how they are set.
  - Čl. 50 st. 2 fines the head of a pharmacy also for item б), one head in several pharmacies; čl. 51 st. 1 item б) fines the pharmacist for the same, citing a st. 3 that čl. 17 does not have. Both ranges are 1,000 to 3,000 KM.
  - Čl. 23 st. 1 item д) asks for citizenship of BiH and RS; st. 2 lets foreign nationals work under this and other laws.
  - Čl. 16 st. 2 places the control laboratory within the galenic laboratory; čl. 15 st. 1 lists it as an organisational unit of the pharmacy.
  - No fine for a breach of čl. 30 (duty or stand-by), 40 (waste procedures) or 47 (duties towards the inspector).
  - Chambers čl. 1 st. 3 obliges 'health workers' to join on entering employment; čl. 6 names only doctors of medicine, doctors of dentistry and graduate pharmacists.
  - Chambers čl. 8 st. 1 renews the licence every fifth year by a check of knowledge; st. 4 holds the check only for members without continuous education. Čl. 5 item 8 has the Chambers set the prices of health services with the Fund: compare the insurance law.

## Law on health documentation and records: norms (MH-3363)

Act: `rs/zakon-o-zdravstvenoj-dokumentaciji-i-evidencijama-u-oblasti-zdravstva` (57/22)

- **All 58 articles extracted** by `scripts/corpus/rs_health_records_norms.py` (rerun it after a rebuild). Lists of contents (čl. 3, 4, 14, 15, 18, 22, 26 to 30, 32, 33, 36, 41) are one norm naming every item, with a
  `covered` record; definitions (čl. 10), contents of the documentation (čl. 16), time limits (čl. 35 st. 4, 45, 55), inspection powers (čl. 51) and misdemeanours (čl. 52 st. 1) are one norm per item.
- **Addressees.** Those of MH-125; `health care institution and other legal person` for the bodies of čl. 2. A passive provision has a condition saying that it names no body.
- **Earlier bylaws** apply until the new ones are adopted (čl. 56), and the year for aligning (čl. 53, 54) runs from the new rulebooks. The law entered into force on 24. 6. 2022.
- **Leads, not findings** (search: MH-3364).
  - Čl. 36 st. 2 items 13 to 15 (congenital anomalies, cystic fibrosis, cerebral palsy): st. 5 to 9 name no keeper of these registers.
  - Čl. 52 st. 1 item 14 fines an institution for not keeping the registers that čl. 36 st. 5 to 8 give to the Ministry, the Institute, the Fund and the institute for occupational medicine.
  - Čl. 13 st. 3 allows electronic 'and/or' written form; st. 4 says that documentation is kept, or exchanged, in electronic form. Čl. 52 st. 1 item 2 cites st. 4 for the paper form, which is in st. 5.
  - Čl. 52 st. 1 item 21 fines not handing the documentation to an institution or archive; čl. 44 st. 2 only refers to the archive regulations. Item 16 fines health insurance records under čl. 37, which does not name them.
  - No fine for a breach of secrecy (čl. 47) or for giving the Ministry personal data against čl. 49 st. 2.
  - Čl. 35 st. 5 sets half-yearly collective reports and cites no month; st. 6 to 8 except from 'st. 4' instead of st. 5.
  - Compare the fines of čl. 52 with the limits of the RS misdemeanour law and with the health care law for the same acts; čl. 45 with the archive, pharmacy and IZIS rules on storage; čl. 41 st. 2 items 2, 3 and 5 (registers in IZIS) with čl. 36 st. 5 and 6.

## Law on infertility treatment: norms (MH-3366)

Act: `rs/zakon-o-lijecenju-neplodnosti-postupcima-biomedicinski-potpomognute-oplodnje` (68/20)

- **All 76 articles extracted**, 373 norms, by `scripts/corpus/rs_infertility_norms.py`: edit its `.txt`, not `norms.jsonl`. The correction in 85/20 is still not found, so a finding that rests on one word or number should say so.
- **The title of čl. 19** is printed over two lines; the first had been read as the end of čl. 18. Corrected in MH-3366.
- **Two kinds of bodies**: the Centre (a unit of a hospital, couples' own cells and embryos) and the Bank (an institution, donated ones). Many articles have one paragraph for each.
- **Leads seen while reading, not findings; not searched** (the search is MH-3371).
  - Čl. 17 st. 3: seven members, but the items add up to six (2 + 1 + 1 + 1 + 1).
  - A single woman (čl. 39 st. 2): čl. 57 item 12 bans donated egg cells together with donated spermatozoa; čl. 13 items 10 and 13 and čl. 36 st. 1 speak only of couples, while čl. 48 st. 1 lets donated cells be used for her.
  - Čl. 57 item 19 bans choosing the sex with no exception; item 15 and čl. 18 item 6 except the prevention of a hereditary disease connected with the sex.
  - Čl. 28 st. 9 destroys donated cells after the donor's death, st. 10 gives donated embryos to recipients; čl. 46 and čl. 57 item 2 speak only of tissues and cells.
  - Čl. 28 st. 2 and 3 (five years, once more five) and čl. 29 st. 3 (unlimited) are both on storage in the Bank: donated and own cells.
  - Čl. 21 st. 2 has the Bank report reactions only; čl. 16 st. 4 item 3, čl. 20 item 7 and čl. 73 st. 1 item 4 name events as well.
  - Čl. 24 st. 4 and čl. 59 destroy the documentation within a year after 50 years; čl. 60 st. 3 keeps the Register's data permanently.
  - Čl. 52 st. 1 lets consent be withdrawn until the transfer begins, čl. 43 st. 3 (recipient) until the transfer is made.
  - Čl. 73 st. 1 has no item for čl. 54 and 56; payment and trade are left to criminal law (čl. 73 st. 4). Compare with the offences of the RS criminal code.
  - Čl. 74 st. 1 fines a natural person for čl. 34 and 46 only, not for čl. 55 or 57.
  - Compare the fines of čl. 73 and 74 and the measure of čl. 73 st. 3 with the limits of the RS misdemeanour law, čl. 15 st. 9 to 11 with the health care law 57/22, and čl. 24, 59 with the documentation law 57/22.
- **Wrong references as printed** are in `meta.json` (čl. 42 st. 3, 51 st. 2, 53 st. 1, 73 st. 3).

## Laws on transplantation: norms (MH-3367)

Acts: `rs/zakon-o-transplantaciji-ljudskih-organa` and `rs/zakon-o-transplantaciji-ljudskih-tkiva-i-celija` (both 14/10)

- **All articles of both extracted**, 157 and 229 norms.
- **Norms of the two transplantation laws** are written by `scripts/corpus/rs_transplantation_norms.py`: edit its `.txt` (shared lines under `== both`), not `norms.jsonl`.
- **Transplantation: references as printed.** In both laws čl. 10 st. 5 calls final the decision 'of st. 4', which is issued under st. 3, and čl. 12 st. 3 cites the records 'of st. 1', kept under st. 2.
- **Transplantation: leads seen while reading in MH-3367, not findings; not searched** (the search is MH-3371). Article numbers of the organs law, the tissues law's after the slash.
  - Čl. 43/44 lets the taking from a deceased person start if the health worker has the deceased's written consent or donor card, and the family's consent, and the register entry (items joined by 'i'). Čl. 38 and čl. 42/43 govern
    deceased persons who gave no written consent, with the family's consent alone: under čl. 43/44 such a taking could never start.
  - Čl. 39 st. 1 asks for the family's approval even where the donor consented in life, while a family member's refusal is not regulated. Čl. 39 st. 2 has the consent given before the Centre's authorised person 'and' the one in a third-level institution.
  - Čl. 41 asks for the consent of both parents 'or' the legal representative for a deceased minor; čl. 38 st. 1 speaks of any adult family member.
  - Organs čl. 39 st. 3 has the Centre 'and' the institution issue the donor card, tissues čl. 39 st. 3 the Centre 'or' the institution.
  - Čl. 31 st. 1: the ethics committee is that of the institution where the organs are taken, in the tissues law that where the transplantation is carried out. Čl. 10 st. 2 allows taking in an institution that does not implant.
  - Tissues čl. 29 st. 2 allows stem cells from cord blood for unrelated transplantation; čl. 30 names only relatives and family as living donors, with no exception for it.
  - Tissues čl. 51 st. 3 has the Bank keep data for the period 'this Law prescribes'; čl. 23 sets 30 years only for the institution that took or implanted. The retention period can be compared with the law on health documentation.
  - Tissues čl. 35 takes tissues from a deceased donor only after brain death is established, with no rule for death by cardiac arrest; čl. 42 allows taking from a dead foetus.
  - Čl. 47/62 st. 2 items а) and б) give the same ban with and without a period left to remedy.
  - No misdemeanour for payment (čl. 18), trade (čl. 21), breach of secrecy (čl. 22) or a breach of the Bank's duties (tissues čl. 48 to 61). Čl. 48/63 refers to the Criminal Code of 2003: compare the code in force.
  - Čl. 49/64 st. 1 item в) fines the institution for what čl. 40 has the chosen doctor do. Compare the fines with the limits of the misdemeanour law.
  - Čl. 52/67 sets a year for the rulebooks; čl. 53/68 keeps the SFRY rulebooks 64/91 until then. Which rulebooks exist: MH-3383.

## Infectious diseases, infertility treatment, transplantation, transfusion and abortion (MH-3098)

Acts: `rs/zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti` (90/17, 42/20, 98/20, 63/22), `rs/zakon-o-lijecenju-neplodnosti-postupcima-biomedicinski-potpomognute-oplodnje` (68/20), `rs/zakon-o-transplantaciji-ljudskih-organa` and `rs/zakon-o-transplantaciji-ljudskih-tkiva-i-celija` (14/10), `rs/zakon-o-transfuzijskoj-djelatnosti` (44/15), `rs/zakon-o-uslovima-i-postupku-za-prekid-trudnoce` (34/08). Ingested; the sections "… norms" of this file name the acts whose norms are extracted.

- **Infectious diseases: the decree's words** (42/20) come from the gazette's edition in the language of the Bosniak people. čl. 58 st. 3 to 5, čl. 61 st. 2 and čl. 63 have them. Do not quote them as the Serbian text.
- **Infectious diseases: penalties lag behind the duties.** čl. 60 st. 1 t. 15 and čl. 61 st. 1 t. 12 cite čl. 55 st. 1 for the employer's hepatitis B vaccination; since 63/22 that paragraph is on the budget and the employer is in st. 2.
- **čl. 50 and 50a**: measures during an emergency situation or state of emergency, and after it by the minister's order.
- **Infertility: the correction in 85/20 was not found.** Its effect on the text is unknown.
- **The two transplantation laws are parallel**: the same divisions to čl. 47; the tissues law then adds the bank (čl. 48 to 62). A finding in one often has a twin in the other.
- **Abortion**: čl. 10 gives the time limits to the bodies that decide, čl. 11 the grounds, čl. 14 the institutions. Weeks are gestational.
- **Wrong references as printed** are in each `meta.json`; LINT-00556 (infertility čl. 42) is linted.

## Law on infectious diseases, čl. 1 to 38: norms (MH-3365)

Act: `rs/zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti` (90/17, 42/20, 98/20, 63/22). 385 norms; čl. 39 to 67 are in the next section (MH-3369).

- **Written by** `scripts/corpus/rs_infectious_diseases_norms.py` from its `.txt`: edit the `.txt`, not `norms.jsonl`.
- **No words of the decree 42/20 are left in čl. 1 to 38**: its only edit here, COVID-19 in čl. 6, was rewritten by 63/22. All quotes are the Serbian text.
- **Provisions 63/22 wrote** have a condition with its day of publication (5. 7. 2022) and no `applies_from`: its final article, with the entry into force, is not in the corpus and could not be read again (web.archive.org answered 429).
- **Leads seen while reading, not findings; not searched** (the search is MH-3370).
  - Contraindication to immunisation: čl. 32 st. 1 lets a doctor of the relevant speciality or the Commission establish it; st. 7 and 8 (stay in preschool and school, employment of health workers) only the Commission; čl. 36 st. 1 a doctor or specialist.
  - Čl. 21 st. 6 has persons doing practical training pay for sanitary supervision, but since 63/22 čl. 20 no longer lists them (old item 9).
  - Čl. 21 st. 2 sets the first sanitary examination on employment, st. 3 immediately after the employment relationship begins. Compare the labour law and the food regulations.
  - Čl. 23 st. 1 to 4 and 8 require special education; čl. 20 items 7 and 8 (medicines, health workers) are outside it. Čl. 23 st. 6 item 3 replaces one of the two doctors on the Commission.
  - Smallpox was removed from čl. 6 by 63/22 but stays an especially dangerous disease in čl. 4 st. 1 item 7, so it is reported under čl. 30 st. 1 item 4.
  - Čl. 28 st. 5 has the minister decide on the request for compensation, st. 6 the Government on the amount; st. 3 already sets it at the actual costs.
  - Čl. 38 st. 5 cites st. 3 for the bodies named in st. 4; čl. 30 st. 5 says 'овог закона' for this article.
  - Čl. 35 st. 9 and 10 set plans by July, st. 11 by June; čl. 16 st. 2 allows a joint plan for disinsection only, not rodent control.
  - Čl. 31 st. 3 gives the zoonoses Commission eight members: an even number; čl. 31 has no rule on a tie.
  - Quarantine (čl. 27 st. 3 to 5) is by an inspector's decision; its longest time is the incubation period, and čl. 27 gives no number of days and no word on an appeal. Compare čl. 58 and 59 and the administrative procedure law.

## Law on infectious diseases, čl. 39 to 67: norms (MH-3369)

Act: `rs/zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti` (90/17, 42/20, 98/20, 63/22). 213 norms; with MH-3365 the whole law has 598 and is complete.

- **The decree's words** (42/20, edition in the language of the Bosniak people) are in čl. 58 st. 3 to 5, čl. 59 item 26, čl. 61 st. 1 items 19 and 20, čl. 61 st. 2 and čl. 63. Their norms have a condition that says so: the `quote` is not the Serbian text. Čl. 43 st. 2 item 10 and čl. 50 st. 3 are in Serbian from other sources.
- **Wrong references as printed** have a condition "reference as printed: …". Besides those in `meta.json`: čl. 61 st. 1 item 4 cites čl. 11 st. 2 (the cleanliness of equipment and hands is in st. 3); item 15 cites čl. 45 for measures set by acts of the minister and the local self-government unit (they are in čl. 44 st. 3 and 4); čl. 64 st. 1 item 12 cites čl. 41 st. 4 for the rulebook of st. 6.
- **Čl. 59 and 59a name only the 'competent inspector'**: the addressee is `competent inspector`, since čl. 58 divides supervision among several inspectorates.
- **Leads seen while reading, not findings; not searched** (the search is MH-3370).
  - Čl. 52 st. 1 gives the yearly Programme to the Ministry, čl. 64 st. 2 to the minister.
  - Čl. 42 st. 3 asks for the traveller's prior consent to the examination of st. 2 item 3. Čl. 63 st. 1 item 5 fines refusing data and the inspection of luggage or a vehicle, not refusing the examination.
  - Čl. 60 st. 1 item 20 fines the institution where the traveller gave wrong data or did not come to the examinations (the traveller's duty: čl. 41 st. 5); čl. 63 st. 1 item 4 fines refusing health supervision or not respecting its measures, and no item names false data on one's health.
  - Čl. 60 st. 1 items 11 and 23 say 'опасна', čl. 29 st. 3 and čl. 47 st. 4 'посебно опасна' infectious disease.
  - Čl. 61 st. 1 item 20 punishes breach of the order only for the measures of čl. 43; since 63/22 the order of čl. 50a st. 3 also covers čl. 8 and 18.
  - Čl. 50 st. 2 lists general, special and emergency measures, without the 'other' measures of chapter V; čl. 54 st. 3 names these too.
  - Čl. 59 item 9 leaves out the persons of čl. 20 item 9, whom čl. 23 st. 2 obliges to special education.
  - Čl. 61 st. 2 fines an entrepreneur 1,000 to 3,000 KM, čl. 62 st. 3 a veterinary entrepreneur 200 to 2,000 KM. Compare the ranges with the RS misdemeanour law.
  - Čl. 48 st. 3 speaks of documentation issued by the local self-government unit and of conditions the inspector sets by decision. Čl. 48 st. 5 (one year) covers only yellow fever, plague and viral haemorrhagic fevers.
  - Čl. 59a st. 1 makes its ban an exception to čl. 59, and st. 2 fixes its length (7 and 15 days). Compare the RS Law on Inspections.

## Smoking, tobacco advertising, tobacco and minors; spas (MH-3099)

Acts: `rs/zakon-o-zabrani-pusenja-duvanskih-proizvoda-na-javnim-mjestima` (46/04, 74/04, 92/09), `rs/zakon-o-zabrani-reklamiranja-duvanskih-proizvoda` (46/04, 74/04, 96/05, 92/09), `rs/zakon-o-zabrani-prodaje-i-upotrebe-duvanskih-proizvoda-licima-mladjim-od-18-godina-46-04` (46/04, 74/04, 96/05), `rs/zakon-o-banjama` (20/18). Ingested, no norms.

- **The minors law is not the current text**: its amendment in 92/09 was not found. Extract no norms from it and cite nothing in it as law in force until it is.
- **Smoking and advertising are renumbered** (92/09, "остали чланови помјерају се"); the old numbers are in each `meta.json`. Other acts may cite the old ones.
- **Advertising: the penalties cite the old number.** čl. 6 st. 1 and čl. 6a st. 1 punish advertising "(члан 4)"; the ban is now čl. 3, and čl. 4 is the exception for professional publications.
- **Smoking: čl. 4 is the exception** (smoking rooms); since 92/09 no penalty cites it.
- **Paragraphs** of the tobacco laws are unnumbered and counted by position; those of the spa law are numbered.

## Bylaws on health institutions, health workers, IZIS and services (MH-3100)

Acts: `rs/pravilnik-o-uslovima-za-pocetak-rada-zdravstvene-ustanove` (53/17 to 85/21), `rs/pravilnik-o-postupku-certifikacije-i-registru-certifikovanih-zdravstvenih-ustanova` (72/26), `rs/pravilnik-o-postupku-utvrdjivanja-i-revidiranja-standarda-kvaliteta-i-sigurnosti-u-procesu-pruzanja-zdravstvene-zastite` (27/26), `rs/pravilnik-o-nomenklaturi-zdravstvenih-usluga-na-primarnom-nivou-zdravstvene-zastite` (81/25, 103/25), `rs/pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-zdravstvenih-radnika-i-zdravstvenih-saradnika` (106/25), `rs/uredba-o-integrisanom-zdravstvenom-informacionom-sistemu` (30/17), the Fund's IZIS rulebooks (69/24 twice, 89/24), `rs/pravilnik-o-pruzanju-usluga-zdravstvene-njege-u-zajednici` (6/24), `rs/pravilnik-o-nacinu-upucivanja-i-transporta-laboratorijskih-uzoraka-do-zdravstvene-ustanove-viseg-nivoa` (71/24), `rs/pravilnik-o-uslovima-i-postupku-za-dodjelu-zvanja-primarijus` (24/23). Ingested, no norms.

- **The IZIS decree 30/17 has ended** by its own čl. 21. Extract no norms from it and cite nothing in it as law in force. It is kept for the years 2017 to 2022.
- **Conditions for starting work 53/17 is older than the law** and applies only so far as it is not contrary to 57/22 (čl. 227). A conflict between the two is decided by that clause: it is no finding.
- **53/17 follows the Ministry's typing.** Before a finding rests on one word or list number, look at the dental chamber's reading in `known_differences_third` of `scripts/corpus/rs_health_bylaws.json`.
- **Amending words as printed**: 79/21 takes 'психијатрију' out of čl. 206, 207 st. 1 and 208; čl. 110а has two items '1)'.
- **Wrong references** are in its `meta.json`; LINT-00557 (čl. 238 st. 6) is linted.
- **Annexes**: a table row is one paragraph with cells separated by ' | '. Printed forms are not ingested.

## Rulebook on risk assessment in mental health 55/21 (MH-3101)

Act: `rs/pravilnik-o-postupku-opste-procjene-rizika-i-plan-pracenja-rizika-lica-sa-smetnjama-u-mentalnom-zdravlju`. Ingested, no norms.

- **Wording as printed**: čl. 7 st. 1 and čl. 8 st. 1 name the risk of self-harm or suicide ("ризика од самоповређивања/суицида") for the instruments on neglect and on violent behaviour. The text layer was read, not an image of the page.
- **čl. 10 st. 4** calls the instrument for physical risk the one "из става 1."; st. 3 is the paragraph that names it.
- **Forms** (Прилог 1 to 9) are questionnaires and are not ingested.
- **Companion**: the rulebook on joint planning of discharge 120/20 (čl. 12 refers to that planning) is not in the corpus (MH-3383).
