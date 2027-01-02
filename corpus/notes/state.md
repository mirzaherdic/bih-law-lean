# Notes on single acts: Bosnia and Herzegovina (state)

Notes on single acts (or a few acts) of this legal order, moved here unchanged from `corpus/README.md` by
MH-638. The general rules are in `corpus/README.md`; the conventions for kinds of act in `corpus/conventions/`.
Each section names its acts' directories under `corpus/`.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/notes/state--constitution.md`: the Constitution of BiH and the immunity law.
`corpus/notes/state--agriculture.md`: agriculture, animals, plants and veterinary matters.
`corpus/notes/state--indirect-taxation.md`: the Indirect Taxation Authority's bylaws on its staff, and the customs policy law.
`corpus/notes/state--criminal-law.md`: the criminal code of BiH.
`corpus/notes/state--health.md`: narcotic drugs, their List and bylaws; the MEDICRIME and tobacco control conventions; the protocols on illicit tobacco trade and on water and health.
`corpus/notes/state--education.md`: education: the treaties on recognition of qualifications, the Western Balkans agreements on higher education and the CEFTA agreements on professional qualifications; the Agency for higher education's minimum standards and its acts on experts for accreditation.
`corpus/notes/state--labour.md`: treaties on work and social rights, the social security agreements with Croatia, Slovenia, Montenegro and North Macedonia.
`corpus/notes/state--human-rights.md`: general human rights treaties.
`corpus/notes/state--registers-and-travel.md`: personal documents, registers, travel documents, citizenship, aliens and the Agency for identification documents.
`corpus/notes/state--pay.md`: pay in the institutions of BiH: the pay law and the Council of Ministers' bylaws under it.
`corpus/notes/state--judiciary.md`: the High Judicial and Prosecutorial Council: its law, rules of procedure and rulebook on reports of property and interests..
`corpus/notes/state--elections.md`: the Central Election Commission's by-laws on voting, counting and complaints.
`corpus/notes/state--state-aid.md`: state aid: the state law on the state aid system, its bylaws and the decision on de minimis aid.
`corpus/notes/state--criminal-law-bylaws.md`: bylaws under the criminal procedure and execution laws of BiH: prison and detention, sanctions outside prison, costs, DNA samples, prisoners' complaints.
`corpus/notes/state--money-laundering.md`: the conventions on money laundering and the financing of terrorism.
`corpus/notes/state--banking.md`: banking: deposit insurance; the Central Bank's decisions on payment systems, settlement finality, instant payments and cash.
`corpus/notes/state--asset-freezing.md`: freezing of assets, targeted financial sanctions and restrictive measures.
`corpus/notes/state--schools-and-diplomas.md`: the Agency for preschool, primary and secondary education, diplomas, the education of refugees.

## Izborni zakon BiH (MH-243)

Acts: `state/izborni-zakon-bosne-i-hercegovine`

The Izborni zakon BiH numbers its articles per chapter and is cited so ("član 1.5 stav (2)"): its ids are `čl. 1.5`, `čl. 1.2b`,
`čl. 9.12a` (suffix letters in Latin lower case), norms ids `#cl-1.5-2`, `#cl-1.1a-t9`; `part` joins the chapter and sub-chapter
titles (`POGLAVLJE 9 - … / Potpoglavlje A - …`), and `scripts/corpus/election_law.py` builds it (MH-243).

**Norms of the whole law (MH-2330)**: every paragraph and list item of the 307 articles; MH-243's 47 norms are unchanged.

- **Items**: an item with a rule of its own has its norm (`#cl-11.8a-2-ta`, or a further norm of the paragraph, `#cl-19.8-1.4`, where the item is not cited by a label).
  Items that only list grounds, documents or contents are in one norm's action or conditions, with a `covered` line in
  `coverage.jsonl`. Items nested in a lettered item (čl. 10.8a, 11.8a) are further norms on that item.
- **Values**: `threshold_percent`, `share_min_percent`, `count_*` (mandates), `voters_min`/`voters_max` (size classes),
  `deadline_days_before`/`deadline_hours_before` (counted back from `deadline_from`), `amount_per_voter_km`, `fine_min_km`/`fine_max_km`.
- **Text found unconstitutional**: čl. 12.3 (U-14/12). The Court's overview calls it annulled, and so do its norms' conditions; the decision, § 74, says that the Court does not annul it (MH-2716, `meta.json`).
- **Cross-references that miss their target**, kept as printed: čl. 7.2a st. 1 (čl. 1.8 st. 6 does not exist); čl. 3.8 st. 4
  (items of "stav (2)" are in st. 3); čl. 11.8a st. 2 (cites čl. 10.1 and 10.8, not 11.1 and 11.8); čl. 19.9 item 1 (čl. 1.8 st. 4;
  the rule is in st. 1) and item 9 ("član 3 stav (1)"). `refs` keeps the printed target too, except for
  čl. 3.8 st. 4, whose items are referred to where they stand.

## Zakon o zabrani diskriminacije (MH-1788)

Act: `state/zakon-o-zabrani-diskriminacije` (59/09, 66/16)

- **Norms**: all 25 articles, every paragraph and list item; conventions in `corpus/conventions/equality.md`.
- **Scope** (čl. 2 st. 2, 6): all public bodies of every level and all legal and natural persons, in all areas; the lists only name examples ('a naročito', 'a posebno'). The grounds of čl. 2 st. 1 are open ('svaka druga okolnost').
- **Exceptions** (čl. 5): the first sentence exempts statutory measures with an objective and reasonable justification; tač. a to h each also need a legitimate aim and proportionality. A finding of unequal treatment has to
  deal with both.
- **Other laws** (čl. 24): this law applies over laws not in line with it 'u postupcima po ovom zakonu' (st. 1), so in proceedings under it, not as a general repeal; other laws were to be aligned within a year of its entry
  into force, 5. 8. 2009 (st. 2); treaties and agreements with religious communities stay as they are (st. 3).
- **čl. 14 of 66/16** (transitional, only in `meta.json`): cases with a first-instance decision before 66/16 entered into force go on under the earlier text.
- **'osim suda opće mjesne nadležnosti'** (čl. 13 st. 1) means 'besides' that court, not 'except': 'i sud' follows.
- **Leads of the extraction** (searched in MH-1792 except against the entity laws on civil procedure, `documentation/leads/mh-1792-state-discrimination-law.md`): čl. 15 st. 8 takes only st. 1 out of misdemeanour and criminal proceedings, so the reversed burden of st. 3 (reasonable accommodation) is not taken out; st. 3 asks only that
  the person 'smatra', where st. 1 asks for probability; čl. 13 st. 3 cites 'člana 12. tačka b) i d)' without st. 1; čl. 19 st. 4 and 5 make the misdemeanour of st. 1 by failing to follow a recommendation or an order;
  čl. 13 st. 1 speaks of courts 'u prvom i drugom stepenu' by place of residence; the time limits for revision (čl. 13 st. 4, three months) and the security measures (čl. 14) against the entity laws on civil procedure.

## Rulebook on data on cases of discrimination (MH-1791)

Act: `state/pravilnik-o-nacinu-prikupljanja-podataka-o-predmetima-diskriminacije-u-bosni-i-hercegovini` (51/23)

- **Norms**: all 17 articles and the two forms; conventions in `corpus/conventions/equality.md`. In force about 19. 9. 2023 (60 days from publication on 21. 7. 2023).
- **Searched** in MH-1793: BIH-3172 to BIH-3175; dropped leads with reasons in `documentation/leads/mh-1793-discrimination-data-rulebook.md`.
- **Leads at extraction** (all settled there):
  - age groups: form 1 prints '51 - 65' and '65 i stariji', so a person of 65 fits two groups; čl. 7 tač. 2 and form 2 have 51-64. No group for persons under 18;
  - definition: čl. 2 tač. a asks of an 'other circumstance' that it has 'za cilj i posljedicu' to prevent rights, all three language editions alike; the law's čl. 2 st. 1 has 'za svrhu ili posljedicu';
  - central database: čl. 8 st. 5 of the law places it in the Ministry; 27/13 set it up, 51/23 no longer mentions it;
  - forms: čl. 9 has the institutions deliver reports on 'obrazaca', though form 1 is filled in per case (čl. 2 tač. b), only form 2 is a report;
  - personal data: čl. 6 cites the law 49/06, replaced by 12/25; form 1 asks for nationality ('Nacionalnost'), with no name.

## Zakon o ministarstvima i drugim organima uprave BiH (MH-479)

Acts: `state/zakon-o-ministarstvima-i-drugim-organima-uprave-bosne-i-hercegovine`

- The state Zakon o ministarstvima i drugim organima uprave BiH (MH-479, extracted in part: čl. 12, the Ministry for Human
  Rights and Refugees, for BIH-0164) gives each item of a ministry's list of competences ('nadležno je za: - …', dashes,
  no `tač.` form) one `competence` norm on the paragraph (`čl. 12 st. 1`, ids `#cl-12-1`, `#cl-12-1.2` … in the list's
  order), the action 'is competent for (item N) …', the quote the lead-in and the item joined by ' … '; the addressee is
  `ministry (Ministarstvo za ljudska prava i izbjeglice BiH)` as in the Zakon o azilu. Its paragraphs are not numbered
  but cited by position ('u članu 12. stav 1.'), so `st. P` is the P-th paragraph.

## Zakon o osnovama sigurnosti saobraćaja na putevima u BiH (MH-870)

Acts: `state/zakon-o-osnovama-sigurnosti-saobracaja-na-putevima-u-bosni-i-hercegovini`

- **Text.** The Assembly's unofficial consolidation of July 2026 without the words it prints struck through. A copy that shows
  čl. 199, 200, 202 or 221 as law has not left them out.
- **Lists.** Added items '9a)', '78a)' have no `tač.` form: their norms sit on the paragraph and the action starts '(tač. 9a) …'.
  The '1.' items of čl. 184 and 195 have none either.
- **Fines.** One norm per item of the penal articles (čl. 232–239). In force since 35/26 (May 2026): reckless driving (čl. 42a, 234b, 235a).
- **References the amendments left behind** (kept as printed, not reported by the linter where the target exists): čl. 227 to
  čl. 45, 222, 223 and 225; čl. 186 st. 11 to st. (9); čl. 235 st. 3 to tač. 27); čl. 246 st. 1 to čl. 235 tač. 33); čl. 236 tač. 25
  to čl. 172 st. 3 (st. 5 is meant); čl. 252 tač. 18 to the deleted čl. 202. `meta.json` explains each.

## Zakon o zaštiti tajnih podataka (MH-899)

Acts: `state/zakon-o-zastiti-tajnih-podataka`

- **Police.** SIPA, not OSABiH, does the basic vetting of police officers and of civil servants and employees of police and security
  bodies in BiH (čl. 33 st. 2); they are vetted for the level POVJERLJIVO (st. 4). The Minister of Security issues the clearance (čl. 36).
- **The commission on appeals** is the one the Council of Ministers appoints (čl. 31 st. 2, 45 st. 1). čl. 15e, 87b and 87c call it 'iz člana
  14.' and 'člana 21. ovog zakona': articles of the amending law 12/09, not of this law. Not a defect found by the linter, since both exist.
- **'organi iz člana 30. stav (5)'** (čl. 30 st. 4, 36, 59 st. 2) are the authority's own structures, in st. 7 since 12/09.
- **čl. 39 st. 3** has two subjects after 12/09 čl. 20 ('generalni direktor OSABiH rukovodilac organa … obavijestit će'); do not build a
  finding on who informs without saying so.
- **Transitional provisions of 12/09**: čl. 83a, 87a, 87b, 87c; 'ovaj zakon' there is 12/09.
- **Overlap**: for persons employed in international organisations or foreign firms čl. 30a gives the clearance to the State Security
  Authority, čl. 37 to the Ministry of Security. Which body is the Authority is set by a decision of the Council of Ministers (38/06, not read).
- **Later law**: čl. 87 st. 2 lets this law prevail over rules not yet brought into line with it.

## Zakon o prekršajima BiH (MH-1466)

Acts: `state/zakon-o-prekrsajima`

- **Scope.** Misdemeanours set by laws of BiH and decisions of the Council of Ministers (čl. 1, 4), tried by the courts of the entities and Brčko (čl. 9).
- **Which law the court applies.** Čl. 8 st. 2: the state rules of chapter II (čl. 17–25: sanctions, limits of fines, protective measures, concurrence,
  limitation) come first; general questions they leave open, for example mitigation, follow the entity or Brčko misdemeanour law of the court. Name
  that law in a finding that rests on such a question; only the Federation's is in `corpus/`.
- **Concurrence** (čl. 21) and two fine ranges: `docs/method/conflicts.md`, "Two fine ranges for one act".
- **Misdemeanour order** (čl. 27 st. 2): only for a fixed fine, one a formula gives, or the least fine of a range.
- **Norms** (MH-1475): all 53 articles. Čl. 37 st. 2 and 4 carry the wrong references as printed (čl. 31, 39), with the articles that fit in `conditions`.
- **Differs from the FBiH law** (63/14, 19/25), which governs other misdemeanours, so a difference is not a conflict in itself: identity document held
  72 hours (čl. 6 st. 4; FBiH 24); limitation one and two years, by law up to three in some fields (čl. 22; FBiH two, three and five);
  order left on a parked vehicle still allowed (čl. 29 st. 2).
- **Compared with the other state acts** in MH-1478 (`documentation/leads/mh-1478-state-misdemeanour-law.md`): lowest fines and čl. 15a–15d date from 36/14; under 41/07 the lowest fine for a
  legal person was 200 KM.

## Zakon o carinskim prekršajima BiH (MH-2203)

Act: `state/zakon-o-carinskim-prekrsajima-bosne-i-hercegovine` (28/22)

- **Norms**: all 46 articles, every paragraph and list item. Conventions: `corpus/conventions/misdemeanours.md`.
- **In force** from 14. 5. 2022, applied from 1. 8. 2022, the day the customs policy law 58/15 began to apply (čl. 46 st. 1; how the day was found: `meta.json`). Čl. 30 st. 1 tač. d
  applies from a later day, not established here.
- **Structure**: breaches of the customs policy law (ZCPBiH) čl. 4–29, of its implementing Odluka čl. 30–32; protective measures čl. 33–36; duties and buy-back čl. 37, 38; limitation
  čl. 39, 40; who starts and conducts the proceedings čl. 41–43. The duties breached stand in those two acts: the item names their articles in brackets.
- **Which law the court applies**: čl. 43, the procedural provisions of the entity or Brčko misdemeanour law and the substantive provisions of this law; it does not name the state Zakon o prekršajima.
- **Reference that does not fit**, kept as printed: čl. 34 st. 1 and 2 cite čl. 16 'stav (1)'; čl. 16 has one paragraph without a number.
- **Searched** (MH-2226): `documentation/leads/mh-2226-customs-misdemeanours.md` (BIH-3405 to BIH-3419, dropped pairs, what decides priority against the Zakon o prekršajima and the indirect tax procedure law).

## Zakon o komunikacijama (MH-1659)

Acts: `state/zakon-o-komunikacijama`

- **Norms**: all 51 articles, every paragraph and list item; unnumbered further lines (čl. 30 st. 2, 40 st. 2, 44 st. 5, 45) are norms on the
  paragraph they follow.
- **Deadlines from 'stupanja na snagu ovog zakona' in inserted text**: čl. 4 st. 4 (one month) and čl. 39 st. 4 (15 days) were inserted by 75/06 and
  98/12; the norms read them as running from the amending law, since 31/03 had long been in force. `deadline_from` says so.
- **Spent provisions**: čl. 49 (Implementation Board, until 31. 12. 2004) and the power to suspend duties for up to three years from entry into force
  (čl. 21 st. 5, čl. 22 st. 2) are extracted with those limits in `conditions` or `values`.
- **'može biti ovlašten(a)'** (čl. 15 st. 6, čl. 35 st. 5): the act does not say who gives the authorisation; the norms keep it as a condition.
- **čl. 46 st. 3 d)**: the fines have a maximum only (150.000 KM; 300.000 KM when breaches are repeated), and the item does not say whom they may be
  imposed on: its norms name `any person`.

## Zakon o državnoj službi u institucijama BiH (MH-1516)

Acts: `state/zakon-o-drzavnoj-sluzbi-u-institucijama-bosne-i-hercegovine`

- **Unofficial, and 18/24 applied by the project**: name that in a finding; check the words in the amending law it rests on.
- **Two ways to cite.** The law cites "člana 4. stav 1." and also "člana 4.1.", "7.1.b)", "čl. 20.3" for article, paragraph, item.
- **Left behind by renumbering, not conflicts by themselves**: čl. 19 cites čl. 32 st. 4 (now st. 3); čl. 29 st. 5 cites čl. 28 st. 3 for the
  reserve list (now st. 5); čl. 63a st. 9 a) cites čl. 28 st. 8 (now čl. 21a). See the notes in `meta.json`.
- **Pay** (čl. 36–44) was deleted by 43/09; the state pay law of the institutions governs it (MH-1859, below).
- **Not civil servants**: the persons of čl. 4; only the articles čl. 4a and 5 list apply to the secretaries of the houses and to advisers.
  Employees without the status of a civil servant fall under Zakon o radu u institucijama BiH.
- **Norms** (MH-1521): all 68 articles with text, every paragraph and list item. Conventions: `corpus/conventions/internal-affairs--civil-service.md`. 18/24 is in force from
  23. 3. 2024 (published 15. 3. 2024; its čl. 19: the eighth day after publication); only its changes are marked in `conditions`.
- **Searched** (MH-1525): `documentation/leads/mh-1525-state-civil-service.md` (BIH-2482 to BIH-2489, dropped pairs, dates of the amended provisions). Severance pay of a surplus
  servant (čl. 33 st. 3 c), 52): settled by the state pay law čl. 47 (MH-1859). Open: whether the register of čl. 62a was set up.
- **Dead reference, not a finding** (MH-1517):
  - the system law on indirect taxation, čl. 12, keeps čl. 42 of this law applicable to the Authority's staff, but 43/09 deleted čl. 42: a dead reference, not a finding (MH-1517).

## Zakon o Upravi za indirektno oporezivanje (MH-1514)

Acts: `state/zakon-o-upravi-za-indirektno-oporezivanje`

- **Norms** (MH-1514): all 70 articles, every paragraph and list item. Conventions: `corpus/conventions/tax.md`.
- **Which law governs the staff.** Čl. 34 st. 3 and 4: the state laws on the civil service and on labour in the institutions of BiH apply unless this law or the Zakon o
  sistemu indirektnog oporezivanja says otherwise. The Zakon o državnoj službi u institucijama BiH was not in `corpus/` then (ingested in MH-1516, norms in MH-1521), so nothing here was
  compared with it; the labour law is (`state/zakon-o-radu-u-institucijama-bosne-i-hercegovine`). The system law's čl. 12 st. 1 leaves out čl. 19 (2), Chapter V
  (but for čl. 42) and Chapter VIII of the civil service law for the Authority's staff.
- **References that do not fit**, kept as printed, with the paragraph that fits in `conditions` and `refs`: čl. 58 st. 3 ('težih povreda … iz stava (1)'; the serious breaches are in
  st. 2, and čl. 57 st. 4 cites 'člana 58. stav (2)' for them); čl. 32 st. 7 ('disciplinski, prekršajni ili krivični postupak iz stava (4)'; st. 4 is on civil liability, st. 6 on these three).
- **Who imposes a measure**: čl. 59 and 60 name no actor; the addressee of čl. 60 comes from čl. 61 st. 1 and 2, that of čl. 63 st. 2, 3 and 5 from čl. 63 st. 7.
- **Searched** (MH-1517): within itself and against the system, civil service, labour and border control laws; candidates BIH-2455 and 2456, every lead with its disposition in
  `documentation/leads/mh-1517-indirect-taxation-authority.md`. Čl. 34 st. 3 and 4 settle most pairs on the staff. The disciplinary rulebook (6/20) is MH-1848.

## Zakon o slobodi pristupa informacijama na nivou institucija BiH (MH-1278)

Acts: `state/zakon-o-slobodi-pristupa-informacijama-na-nivou-institucija-bosne-i-hercegovine`

- **Norms**: all 53 articles, every paragraph and list item.
- **References that do not fit**, kept as printed: čl. 26 st. 2 tač. d (čl. 2 st. 3, which does not exist), čl. 49 st. 1 (čl. 28 st. 10; st. 11 fits), čl. 50 st. 2 (čl. 32; čl. 33 fits),
  čl. 17 st. 9 (an annual report of st. 6 and 7, which are on quarterly ones), čl. 28 st. 7 (čl. 19 st. 3).
- **Garbled condition**: čl. 19 st. 5 ('osim ako … i ako bi se … onemogućilo') read literally lifts the restriction where publication does harm.
- **Pairs compared and dropped**: `documentation/leads/mh-1278-freedom-of-information.md`.

## Zakon o sprečavanju sukoba interesa u institucijama na nivou BiH (MH-1779)

Acts: `state/zakon-o-sprecavanju-sukoba-interesa-u-institucijama-na-nivou-bosne-i-hercegovine`

- **Text.** 18/24 as published, no amendment found. It replaced the Zakon o sukobu interesa u institucijama vlasti BiH (13/02 to 41/16): an act that cites
  that law cites a replaced one. The bylaws of the earlier law stay in force until new ones are issued (čl. 38 st. 2).
- **Who is covered** (čl. 4 tač. a): elected or appointed persons and heads in institutions at the level of BiH, their chiefs of cabinet and advisers. The law names
  neither judges nor members of the High Judicial and Prosecutorial Council; whether they are 'imenovano lice' is a reading, to be settled before comparing
  it with the Council law.
- **Close relative and connected person** differ (čl. 4 tač. c, d): the report (čl. 16) and čl. 12 take the close relative, čl. 5, 9 and 14 the connected person.
- **Leads at extraction**, all weighed in MH-1780 (`documentation/leads/mh-1780-administrative-disputes-conflict-of-interest.md`; BIH-3156 to 3160):
  - čl. 35 st. 3 fines breaches of čl. 9 st. 2, 15 st. 4, 5 and 7, 16 st. 1, 4 and 5 with exactly 1,000 KM; st. 5 fines breaches of čl. 9, 15 and 16 as a whole with 5,000 to
    15,000 KM;
  - čl. 18 st. 5 bars a public office-holder from the Commission, čl. 32 st. 1 treats its member 'kao nosilac javne funkcije';
  - čl. 15 st. 2 lets a gift up to 300 KM be kept, čl. 4 tač. h counts money as a gift, čl. 15 st. 6 bans money in any amount (st. 6 read as the special rule);
  - čl. 15 st. 5 is the institution's duty, but čl. 35 st. 3 fines its breach without saying whom; čl. 35 st. 4 fines a breach of čl. 17 st. 4, which sets no duty of a
    named person;
  - čl. 31 st. 5 (advisory opinion in 8 days) and čl. 23 st. 8 (answers to inquiries of an office-holder in 15 days);
  - čl. 26 st. 1 ends a member's duty early only by death or dismissal, st. 4 also by force of law;
  - čl. 11 st. 1 and 2: an association financed from a budget below the threshold is neither banned nor within the exception;
  - čl. 34 st. 2 (the claim suspends the decision) with the state law on administrative disputes.

## Zakon o zaštiti ličnih podataka (MH-1424)

Act: `state/zakon-o-zastiti-licnih-podataka` (12/25)

- **Dates.** In force 8. 3. 2025, applied after 210 days, since the beginning of October 2025 (čl. 120); other laws and processing already begun are to be aligned by 8. 3. 2027 (čl. 116
  st. 1, 2). A finding against another law says so.
- **Norms**: all 122 articles, 709 norms, every paragraph and item (91 by MH-1424, the rest MH-106); conventions: `corpus/conventions/data-protection.md`. `čl. 4 tač. aa` to `dd` have no
  citable form: their norms are on `čl. 4`. Item a) of čl. 93 st. 1 is printed with a Cyrillic letter, so both its items are norms on the paragraph.
- **Parts.** Part Two (čl. 7–59) binds every controller, public bodies included; Part Three (čl. 60–95) only a 'nadležni organ' (čl. 4 tač. j: crime, criminal sanctions, public security), to
  whom Part Two does not apply for those purposes (čl. 5 st. 3). In čl. 8 st. 2, 3, 11 st. 2 tač. g and 57a the basis must be a 'zakon', not a bylaw.
- **Fines (čl. 113).** Public bodies and competent authorities are never fined, only their responsible person and employee (st. 8, 10). Čl. 12, 26 and 42 stand in no list of fined articles.
- **Leads** from the extraction, weighed in MH-108 (`documentation/leads/mh-108-data-protection.md`; BIH-3926 to 3932): čl. 107 st. 6 allows an appeal to the director against the decision of a regular inspection, čl. 103 st. 4 excludes any appeal against a decision of the
  Agency; čl. 113 st. 5 tač. e and st. 6 fine the same failure twice over; čl. 102 st. 3 and 4 repeat each other for officers of Part Three. Wrong or doubtful references: čl. 19 st. 3 tač. c ('ovog člana' for čl. 11),
  čl. 30 st. 7 (clauses 'iz st. (8) i (9)', st. 9 is on written form), čl. 73 st. 2 (čl. 72 st. 1 tač. d, the notice before a restriction is lifted; the refusal is tač. e), čl. 86 st. 7 (documentation 'iz stava (4)', it is in st. 6).
  Part Three has shorter times for the same prior consultation (42 + 30 days, čl. 84; 56 + 42 in čl. 38).

## Decisions under the Zakon o zaštiti ličnih podataka: states with adequate protection, compulsory impact assessments (MH-107)

Acts: `state/odluka-o-listi-drzava-u-kojima-je-osiguran-adekvatan-nivo-zastite-licnih-podataka` (84/26),
`state/odluka-o-spisku-obrada-za-koje-je-potrebna-procjena-uticaja-na-zastitu-licnih-podataka` (70/25)

- **84/26 completes čl. 47 st. 1 and 3 of the law (12/25)**: a transfer to a listed state is free; to another, unless the EU found it adequate (čl. 47 st. 2), it needs the safeguards of čl. 48 and 49 or a derogation of čl. 51. One
  `definition` per state or organisation, which is the addressee; Canada and the USA are listed only for some recipients, kept in `conditions`. Čl. 2 has three bases: EU and EEA members
  (st. 1), decisions of the EU (st. 2; čl. 47 st. 2 of the law), the Council of Ministers' own finding (st. 3; čl. 47 st. 4). No item q) is printed.
- **70/25 completes čl. 37 st. 1 and 4**: the assessment is compulsory in eleven cases besides the three of čl. 37 st. 3. One `obligation` of the controller per point, two for points 5 and 8, which
  name two kinds of processing. The lead-in's exception (čl. 37 st. 9) is a condition of each. Points 10 and 11 need 'one more criterion' of the Guidelines WP 248 rev. 01, not in the corpus: an open term.
  Its entries are points I to III, ids `#cl-I-t1`, `#cl-II.2`; the three unnumbered paragraphs of II are cited `čl. II`.
- **Leads**, weighed in MH-108 (same leads file; no finding): čl. 48 st. 1 of the law sends to 'the list of čl. 47 st. 8' for states whose protection was not found adequate, but that list names states found *not* adequate, while
  84/26 is the decision of st. 3; whether 84/26 also serves čl. 92 st. 3 (its preamble cites only čl. 47 st. 3, čl. 1 st. 2 the Directive for competent authorities); 84/26 in force on 28. 10. 2026,
  published on 20. 11. 2026.

## Zakon o upravnim sporovima BiH (MH-1778)

Acts: `state/zakon-o-upravnim-sporovima-bosne-i-hercegovine`

- **Text.** 19/02 with 88/07, 83/08 and 74/10 applied by the project; the words agree with the Assembly's unofficial consolidation of 2016; no gazette page read. Paragraphs have no numbers and are cited by position.
- **Count paragraphs here, not in the other Bosnian copies.** The Assembly's consolidation and the Prosecutor's Office's copy of 19/02 split paragraphs of čl. 20, 34, 43 and 59 (the
  Croatian and Serbian copies do not); the latter also lacks čl. 80 st. 1 and 2.
- **čl. 20 after 74/10**: st. 4 and 5 (armies of the entities) are gone; the law has no renumbering clause. Our st. 4 and 5 were st. 6 and 7.
- **Scope.** Acts of the institutions of BiH (čl. 4), before the Court of BiH. The FBiH law (9/05) and the Brčko law govern other acts, so a difference from them is not a conflict in itself.
- **Norms**: all 87 articles, every paragraph and list item. Addressees as in the FBiH law (`corpus/notes/fbih.md`), with `Administrative Division of the Court (…)`,
  `Appellate Division of the Court (…)`, `Attorney of BiH (Pravobranilac BiH)`, `competent authority (nadležna institucija)`. The items '1.' of čl. 40 are further norms on the article.
- **Elections** (čl. 76–82): two days to appeal, three to decide, as in the Izborni zakon BiH čl. 6.9.
- **References that do not fit**, kept as printed: čl. 19 st. 4 and 5 ('izuzetno od stava 1.'; the time limit is in st. 2), čl. 73 st. 3 ('rješenje iz stava 1.'; it is in st. 2), čl. 55 st. 3
  ('Apelaciono upravno vijeće'). In čl. 85 st. 4 'ovaj zakon' is 88/07.
- **Leads at extraction**, all weighed in MH-1780 but the last (`documentation/leads/mh-1780-administrative-disputes-conflict-of-interest.md`; BIH-3164):
  - enforcement: čl. 12 st. 1 and čl. 18 st. 1 state the same rule with different exceptions (the Court decides otherwise; a law provides otherwise);
  - discretion: čl. 11 tač. 4 asks for both exceeding the powers and acting against their aim ('i');
  - review: čl. 49 (review) and čl. 55 (protection of legality) open two remedies to one decision; čl. 55 st. 3 closes the second only against a decision on review;
  - single judge: čl. 7 st. 2 against the articles that speak only of the panel (čl. 24, 30, 36, 39);
  - fine: čl. 83 st. 1 tač. 1 names 'zahtjev stranke' and cites čl. 18 st. 2 (three days to decide on suspension); its st. 1 fines the institution itself, compare the Zakon o prekršajima BiH;
  - time limits: 60 days (čl. 19 st. 2) against special laws, among them the civil service law čl. 63 st. 5 (15 days) and the laws on aliens and asylum (čl. 19 st. 4 and 5).

## State indirect tax laws: VAT, excise, procedure, enforced collection, system (MH-1808)

Acts: `state/zakon-o-porezu-na-dodatu-vrijednost`, `state/zakon-o-akcizama-u-bosni-i-hercegovini`, `state/zakon-o-postupku-indirektnog-oporezivanja`,
`state/zakon-o-postupku-prinudne-naplate-indirektnih-poreza`, `state/zakon-o-sistemu-indirektnog-oporezivanja-u-bosni-i-hercegovini`

- **Norms**: every article, paragraph and list item, from the drafts of MH-75, each read again against the present text. Conventions: `corpus/conventions/tax.md`.
- **Split paragraphs in the VAT law.** The source breaks some paragraphs, and `st.` counts the pieces: čl. 79 (points a and c break at '31.12.2005.'), čl. 68 (the last
  cases), čl. 26. The norm sits on the piece with the rule; `coverage.jsonl` says so for the other.
- **Text.** Excise čl. 34 st. 2 lost its last word ('UIO.') in extraction; put back from the Assembly's PDF through `scripts/corpus/tax.py`.
- **References that do not fit**, kept as printed:
  - excise: čl. 23 st. 1 names st. (2) to (6), there are five; čl. 23 and 41 cite 'član 22. stav (1)', čl. 35 cites čl. 4 st. (1) tač. g and čl. 5 st. (1), čl. 45 cites čl. 1 st. (1) tač. b and c;
    none exists as cited;
  - enforced collection: čl. 16 st. 2 and čl. 22 st. 2 cite čl. 14 st. 5, the grounds are in st. 6; čl. 16 st. 2 cites čl. 66 st. (6) of the procedure law, which has two paragraphs;
  - system: čl. 34 st. 4, and the VAT law čl. 2, cite čl. 21 st. 3 (i), now st. 4;
  - procedure: čl. 126 st. 3 cites čl. 105 for security measures (they are in čl. 46 and 95).
- **Leads, not findings** (read at extraction; answered in `documentation/leads/mh-1813-indirect-tax-laws.md`):
  - fines, limitation and the course of misdemeanour procedure: MH-1809 (done: `documentation/leads/mh-1809-indirect-tax-misdemeanours.md`, which also lists what it saw for MH-1813);
  - system law: director's term of five years in čl. 26 st. 2, four in čl. 11;
  - procedure law čl. 46 st. 4 tač. b asks for a justified suspicion that the debtor 'će … ispuniti' the obligation, the reverse of the sense;
  - VAT law čl. 68 has a review by the Authority within 60 days, then an appeal to a 'Osnovni sud za prekršaje' and the 'Vrhovni sud'; the procedure law has its own appeal (čl. 137 and on);
  - VAT law čl. 52 st. 7 pays interest after 30 days, although st. 4 allows 60 days for the refund, and st. 5 sends to st. 3 (six months) for its time limit;
  - VAT law čl. 57 st. 8 (apply eight days before taxable business starts) with st. 9 (by the 20th of the month after the threshold is passed);
  - enforced collection čl. 3 st. 2: no starting day where the Authority made an estimate instead of a return.

## Zakon o Vijeću ministara BiH and the decision on its Appeals Council (MH-2116)

Acts: `state/zakon-o-vijecu-ministara-bosne-i-hercegovine`, `state/odluka-o-formiranju-zalbenog-vijeca-pri-vijecu-ministara-bosne-i-hercegovine`

- **Two bodies.** The Appeals Council is a body of the Council of Ministers with legal personality (decision čl. 1), three appointed members (čl. 3) and its own
  votes (čl. 6). It decides an appeal only if no law names another body (čl. 2), so where a law names the Council of Ministers, that body decides.
- **Numbers printed twice** in the law: čl. 27a and 27b (Direkcija za ekonomsko planiranje), then again (Ured koordinatora Brčko Distrikta).
- **čl. 14, 15, 16, 18, 32** have an authentic interpretation with the force of law (94/07), an act of its own since MH-2128 (section below): read it before building on them.

## Norms of the law on the Council of Ministers, its authentic interpretation and the decision on the Appeals Council (MH-2128)

Acts: `state/zakon-o-vijecu-ministara-bosne-i-hercegovine`, `state/odluka-o-donosenju-autenticnog-tumacenja-zakona-o-izmjenama-i-dopunama-zakona-o-vijecu-ministara-bosne-i-hercegovine`,
`state/odluka-o-formiranju-zalbenog-vijeca-pri-vijecu-ministara-bosne-i-hercegovine`

- **Norms**: 200, 34 and 27; every paragraph and list item of the law and the decision.
- **94/07 is an act of its own**, since it holds rules the law's text does not have: a session is put off for 3 to 7 days if a constituent people or an entity has no member present (point 18); an absent
  chair or deputy chair authorises another member of the same people to vote (point 19); a deputy chair who replaces the chair convenes a session only with the other deputy (point 10). Its points are cited on
  the entry (`Prilog`, `#prilog.N`), the point named in `action`. Points 6 (a lead-in) and 7 (it only quotes čl. 32) have no norm. The law's norms carry it in `conditions` ('authentic interpretation 94/07 point N: …').
- **It applies 'na privremenom osnovu'** until the Parliamentary Assembly adopts it unchanged with 81/07 (`odluka`); no act adopting it was found.
- **Ids of the articles printed twice**: `#cl-27a`, `#cl-27a.2` … and `#cl-27b-1` … `#cl-27b-3` are the Direkcija za ekonomsko planiranje, `#cl-27a-1`, `#cl-27a-2` … and `#cl-27b` the Ured koordinatora.
- **čl. 14, 15, 18**: paragraphs 1 to 3 (čl. 15: 1 and 2) are printed without a number beside numbered ones and are cited on the article: `#cl-14.3` is the third, `#cl-14-4` st. (4).
- **Leads, read at extraction, not searched** (for the candidate search):
  - čl. 14 st. 3 (successor of a minister within 15 days) and čl. 11 st. 2 (another candidate within 8 days) beside čl. 10d st. 7 and 10e st. 2 (the chair may go on only with SIPA's report and the Election Commission's
    certificate, for which they have 30 days); čl. 11 st. 1 (8 days) beside the 8 days of čl. 10d st. 7 for the Presidency;
  - čl. 7 st. 1 (the minister of defence has two deputies) against the Zakon o ministarstvima i drugim organima uprave BiH čl. 20 st. 3 (a minister has one deputy);
  - čl. 32 (the deputy has all rights of the chair) against 94/07 point 10 (may not convene a session alone);
  - čl. 10f st. 3 (the signed statement and certificate are public) beside čl. 10d st. 8 (personal data protection law);
  - čl. 26 and 27: the ministries of foreign affairs and of defence are in the field of neither committee;
  - čl. 46a: a law on the organisation of the Council of Ministers was to be adopted within a year.

## Zakon o ravnopravnosti spolova u BiH (MH-2331)

Acts: `state/zakon-o-ravnopravnosti-spolova-u-bosni-i-hercegovini` (32/10, official consolidated text); 142 norms, every paragraph and list item linked.

- **It has a criminal offence of its own** (čl. 29: violence, harassment or sexual harassment on the ground of sex, prison of 6 months to 5 years) beside the four criminal codes.
- **Fines** (čl. 30): legal person 1,000 to 30,000 KM, responsible person and sole trader 100 to 1,000 KM, to the budget of the institutions of BiH, by the misdemeanour bodies of the entities and Brčko until a state law on misdemeanours, which now exists.
- **Protection** (čl. 23) is that of the Zakon o zabrani diskriminacije, cited as 59/09 without 66/16.
- **Wrong references as printed**: čl. 27 st. 1 tač. e cites čl. 26 'stav (1)'; čl. 24 st. 1 tač. e opens the items f) to h).
- **Searched in MH-2361** (BIH-3811 to 3821): `documentation/leads/mh-2361-gender-equality-and-access-laws.md`.
