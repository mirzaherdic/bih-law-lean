# Notes on single acts: Bosnia and Herzegovina (state)

Notes on single acts (or a few acts) of this legal order, moved here unchanged from `corpus/README.md` by
MH-638. The general rules are in `corpus/README.md`; the conventions for kinds of act in `corpus/conventions/`.
Each section names its acts' directories under `corpus/`.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/notes/state--agriculture.md`: agriculture, animals, plants and veterinary matters.
`corpus/notes/state--registers-and-travel.md`: personal documents, registers, travel documents, citizenship, aliens and the Agency for identification documents.

## Izborni zakon BiH (MH-243)

Acts: `state/izborni-zakon-bosne-i-hercegovine`

The Izborni zakon BiH numbers its articles per chapter and is cited so ("član 1.5 stav (2)"): its ids are `čl. 1.5`, `čl. 1.2b`,
`čl. 9.12a` (suffix letters in Latin lower case), norms ids `#cl-1.5-2`, `#cl-1.1a-t9`; `part` joins the chapter and sub-chapter
titles (`POGLAVLJE 9 - … / Potpoglavlje A - …`), and `scripts/corpus/election_law.py` builds it (MH-243).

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
- **Leads, not findings** (read at extraction, not searched): čl. 15 st. 8 takes only st. 1 out of misdemeanour and criminal proceedings, so the reversed burden of st. 3 (reasonable accommodation) is not taken out; st. 3 asks only that
  the person 'smatra', where st. 1 asks for probability; čl. 13 st. 3 cites 'člana 12. tačka b) i d)' without st. 1; čl. 19 st. 4 and 5 make the misdemeanour of st. 1 by failing to follow a recommendation or an order;
  čl. 13 st. 1 speaks of courts 'u prvom i drugom stepenu' by place of residence; the time limits for revision (čl. 13 st. 4, three months) and the security measures (čl. 14) against the entity laws on civil procedure.

## Rulebook on data on cases of discrimination (MH-1791)

Act: `state/pravilnik-o-nacinu-prikupljanja-podataka-o-predmetima-diskriminacije-u-bosni-i-hercegovini` (51/23)

- **Norms**: all 17 articles and the two forms; conventions in `corpus/conventions/equality.md`. In force about 19. 9. 2023 (60 days from publication on 21. 7. 2023).
- **Leads, not findings** (read at extraction, not searched):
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

## Zakon o Visokom sudskom i tužilačkom vijeću BiH (MH-1431)

Acts: `state/zakon-o-visokom-sudskom-i-tuzilackom-vijecu-bosne-i-hercegovine`

- **One Council.** Čl. 91 abolished the councils of BiH, of RS and of the Federation on 1. 6. 2004; čl. 92 ended their laws; the present Council is
  their successor. 'Visoko sudsko i tužilačko vijeće Federacije' in the FBiH Constitution (čl. V.11, VI.7) and in cantonal texts names an abolished body.
- **Relation to other laws.** Čl. 93 ends provisions of the laws of the entities and of Brčko that do not agree with this law. It says nothing of
  constitutions. Check it as an override before recording a collision with an entity or cantonal law.
- **Addressees.** 'Vijeće' is always the Council. The disciplinary bodies are the prvostepena and drugostepena disciplinska komisija, the Ured
  disciplinskog tužioca (čl. 64 and after) and, in the last instance, the Council. 'Odjel' in čl. 86b and after is the department of the Secretariat
  that runs the procedure on property reports.
- **Points of čl. 17** are printed '(1)' to '(31)' and cited here as `čl. 17 tač. 22`.
- **Two versions of the offences.** Čl. 56 and 57 stand in the wording of 63/23, for offences from 23. 12. 2023; earlier ones fall under the wording
  of 25/04, which is not in `articles.jsonl`. Čl. 86 to 86e apply from 28. 2. 2025. See `meta.json`.
- **What it answers for judges in the cantons**: appointment of judges and court presidents čl. 17 tač. 1, 27, 28, 36; retirement at 70 čl. 90; end of
  the mandate čl. 88; cut in pay up to 50% for up to a year as a disciplinary measure čl. 58 st. 1 tač. c; immunity for opinions and decisions
  only čl. 87 (used in BIH-0029, 1562, 1816, 1817, 1818).
- **Leads, not findings** (read at extraction; searched in MH-1437, `documentation/leads/mh-1437-judicial-council-law.md`): čl. 48 st. 2 sends the additional judge to čl. 46 for the solemn declaration, which is in
  čl. 47; čl. 86g tač. d cites čl. 86d st. 7 where the other bodies are in st. 8; čl. 87 (immunity for opinions and decisions) with cantonal
  constitutions that free judges from liability for any act done in office.

## Pravilnik VSTV-a BiH u vezi s izvještavanjem o imovini i interesima (MH-1795)

Act: `state/pravilnik-visokog-sudskog-i-tuzilackog-vijeca-bosne-i-hercegovine-u-vezi-s-izvjestavanjem-o-imovini-i-interesima`

- **Whose text.** Consolidated by the project; the Council posts no consolidated text. Čl. 20 is deleted and the articles after it keep their numbers. 14/26 cites
  čl. 21 to 27a one number too low; its correction 20/26 is applied. Čl. 25 has no st. 5.
- **Versions.** Čl. 6 to 8 (who chooses the experts) stand in the wording of 86/26 (published 1. 12. 2026); from 33/26 to 86/26 the Council chose them itself. Čl. 21 st. 1 is of 86/26,
  čl. 19, 19a, 23, 26 and 29 of 14/26. An event before those dates needs the earlier text, in the gazette. 86/26 čl. 10 (reports for 2024 and 2025 are published within eight days of
  entry in the register; experts already engaged keep the earlier rules) is only in `meta.json`.
- **'Zakon' is the law on the Council**, except where another is named. 'Odjel' is the department for the procedure on reports, but čl. 29 st. 2 (appointment and promotion) and čl. 32 st. 3 (legal
  affairs) name other departments. 'Rukovodilac Odjela' (čl. 15, 32) is the 'šef Odjela'. 'Stručnjaci' are the independent external experts throughout.
- **The form** is the entry `Prilog`, cited `Prilog tač. 4.5.1`; its rows are field names, its norms duties of the submitter. The Council also posts instructions for filling it in (March 2026) that
  no gazette printed: not in `corpus/`, do not build a finding on them.
- **Norms**: 253, every paragraph, item and point. Addressees as for the law (MH-1431), with `external monitoring experts (stručnjaci za vanjsko praćenje)`,
  `international partner (međunarodni partner)`, `head of the Department (šef Odjela)`, `person submitting the report (podnosilac izvještaja)`.
- **Leads, not findings** (read at extraction, not searched; MH-1800 takes them):
  - čl. 19 st. 6 asks a report for the year the term ended and the next one; čl. 86 st. 9 of the law only 'za prvu narednu godinu nakon prestanka mandata';
  - čl. 19 st. 4 (a late initial report goes to the Council to annul the appointment) with čl. 44 and 86d st. 6 of the law, where annulment follows a negative check;
  - čl. 19 st. 2 and 26 st. 4: at a promotion the last annual report is taken; čl. 19a st. 5 still asks those promoted for a form with all annexes;
  - čl. 21 st. 1 and 22 st. 8 with čl. 86a st. 2 and 86b st. 7 of the law (results and criteria are published; the check is closed to the public; čl. 86b st. 5 calls the criteria confidential);
  - čl. 23 st. 2 has the Department adopt the risk criteria 'samostalno'; čl. 86b st. 5 of the law has the Council adopt them through the Department, čl. 86g st. 1 tač. b the Department;
  - čl. 5 st. 1 presents the work report to the President and the Council before it is published; čl. 86f st. 1 and 86g st. 2 of the law (independence, at least one report a year);
  - čl. 26 st. 2 item b takes a sample of 10% of the submitters; čl. 86c st. 3 of the law at least 10% of the reports of a calendar year;
  - čl. 6 and 7 leave the choice of experts to an international partner that may replace them at any time (čl. 7 st. 14); čl. 86h st. 1 of the law has the Council engage them for four years;
  - čl. 17a st. 2 gives the international staff immunity from legal process, citing čl. 91 st. 7 of the law: read that paragraph for whether it reaches these persons;
  - čl. 29 st. 3 informs the Disciplinary Counsel of irregularities found by the additional check; čl. 86d st. 3 of the law also of those the regular check suggests;
  - čl. 24 st. 2 (8 days to correct), čl. 33 st. 2 (formal check within 60 days of receipt), čl. 21 st. 1 (publication on submission), čl. 25 st. 2 (regular check within 75 days of publication): the
    regular check may be due before the formal one ends;
  - čl. 27 st. 5 (90 days for the additional check at an appointment) with čl. 86d st. 6 (taking office waits for the check);
  - čl. 18 st. 3 leaves the way of submission and the circle of persons to another act of the Council, though čl. 19a and čl. 86 st. 1 of the law settle them;
  - form points 6.1 and 6.2 ask for gifts only, čl. 86 st. 2 tač. i and j of the law for gifts and donations; every page of the form is marked 'JAVNO' though it holds the JMB and address that
    čl. 86a st. 2 tač. b of the law keeps from the public;
  - čl. 19a st. 2 lets reports be sent on paper 'najkasnije do izvještajne 2026. godine': the year of the report or the year reported on.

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
- **Pay** (čl. 36–44) was deleted by 43/09; the state pay law of the institutions governs it and is not in `corpus/`.
- **Not civil servants**: the persons of čl. 4; only the articles čl. 4a and 5 list apply to the secretaries of the houses and to advisers.
  Employees without the status of a civil servant fall under Zakon o radu u institucijama BiH.
- **Norms** (MH-1521): all 68 articles with text, every paragraph and list item. Conventions: `corpus/conventions/internal-affairs--civil-service.md`. 18/24 is in force from
  23. 3. 2024 (published 15. 3. 2024; its čl. 19: the eighth day after publication); only its changes are marked in `conditions`.
- **Leads, not findings** (read at extraction, not searched; MH-1525 takes them):
  - annulled advertisement: čl. 21a bars advertising the same post for one year from the publication of the advertisement; čl. 63a st. 9 a) fines doing it within one year of the annulment;
  - court review: čl. 63 st. 3 a) makes all decisions of the Board reviewable by a court; čl. 55 st. 6 excludes the administrative dispute for a warning or reprimand; čl. 63 st. 7
    names only the public competition;
  - who appraises: čl. 30 st. 2 (the head of the institution, for managing civil servants), st. 3 (the minister and the deputy, for the secretary and the assistant minister), st. 5 (the direct
    superior, for all); čl. 29 st. 2 (the minister and the deputies, for the probation);
  - appointment of managing civil servants: čl. 28 st. 3 allows a time limit shorter than 30 days by a special regulation, st. 4 has the Agency warn 'u roku od pet dana prije isteka roka';
  - severance pay: čl. 52 (none on losing the status, unless the pay law provides otherwise), čl. 33 st. 3 c) (a surplus civil servant has the right 'u skladu sa zakonom');
  - stricter measure: čl. 55 st. 3 b) has the institution forward the case 'uz prethodno pribavljeno mišljenje institucije', its own opinion;
  - absence: čl. 50 st. 1 m) ends the employment after more than five working days in a row, čl. 54 st. 2 i) makes every unjustified absence a breach of duty with the measures of čl. 56;
  - trainees: čl. 63a st. 10 c) fines employing a trainee contrary to čl. 28a, which does not speak of trainees;
  - register: čl. 62a st. 8 set the time limit at two years from 23. 3. 2024; whether the register was set up was not checked;
  - time limits: the appeal of eight days and the action of 15 days (čl. 63 st. 5) against the Zakon o upravnom postupku and the Zakon o upravnim sporovima;
  - the system law on indirect taxation, čl. 12, keeps čl. 42 of this law applicable to the Authority's staff, but 43/09 deleted čl. 42 (for MH-1517).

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
- **Leads, not findings** (read at ingest and extraction, not searched):
  - the two wrong references above;
  - disciplinary rules: čl. 57 st. 4 has the director adopt the rulebook on the disciplinary procedure, with no approval; the system law's čl. 12 st. 5 has the director submit the rules
    on the disciplinary procedure to the Governing Board for approval;
  - discipline: čl. 60 (fines of 5% to 15%, and 15% to 30% for up to six months) and čl. 62 (limitation: 12 months from the breach, two years from learning of it) against the civil service law, once it is in `corpus/`;
  - weapons and powers: čl. 29 st. 2 and čl. 31 st. 5 leave the detailed rules to the Governing Board on the director's proposal, čl. 38, 54 and 57 leave others to the director alone:
    compare with the system law's čl. 8 and 14;
  - force: čl. 31 st. 1 and čl. 29 st. 1 tač. r allow 'opravdanu silu' without grades or means, čl. 32 asks for a report only afterwards;
  - light weapon: čl. 29 st. 1 tač. s gives the right without condition, čl. 31 st. 1 only 'ako je to predviđeno zakonom ili podzakonskim aktom', st. 2 and 3 only with an approval;
  - operational managers: čl. 26 st. 1 refers to the system law, whose čl. 8 st. 8 limits them to two terms of four years and makes them 'odgovorni … samo direktoru'; čl. 27 makes heads of units
    answer also to the head of department and the assistant director;
  - appraisal: čl. 50 st. 7 gives the general rulebook to the Governing Board, čl. 52 st. 9 the one on probation and čl. 50 st. 1 the appraisal forms to the director.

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
- **Leads, not findings** (read at extraction, not searched):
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
- **Partial norms.** 91 norms on the provisions compared with the FBiH register acts (`norms_partial`); MH-106 extracts the rest and then removes that note. `čl. 4 tač. dd` and the other
  two-letter points have no citable form: their norms are on `čl. 4`.
- **Parts.** Part Two (čl. 7–59) binds every controller, public bodies included; Part Three (čl. 60–95) only a 'nadležni organ' (čl. 4 tač. j: crime, criminal sanctions, public security), to
  whom Part Two does not apply for those purposes (čl. 5 st. 3). In čl. 8 st. 2, 3, 11 st. 2 tač. g and 57a the basis must be a 'zakon', not a bylaw.
- **Addressees**: `controller (kontrolor podataka)`, `controller (kontrolor podataka) or processor (obrađivač)`, `data subject (nosilac podataka)`, `legislators`. A ground of processing is a
  `permission`, the rule that there must be one a `prohibition`.

## Poslovnik Visokog sudskog i tužilačkog vijeća BiH (MH-1790, MH-1794)

Acts: `state/poslovnik-visokog-sudskog-i-tuzilackog-vijeca-bosne-i-hercegovine`

- **Whole act, all norms**: čl. 1–67 (MH-1794, with čl. 32i–32z from MH-1790) and čl. 68–121 (MH-1804: legal associates, disciplinary procedure, incompatibility and immunity, end of the term, final provisions).
- **Čl. 4 is not applied** until a new law on the Council is adopted (9/24 čl. 2); its norms have that condition. No finding on it as law in force.
- **Čl. 121 st. 2** says Poglavlje II and III apply 'do' (until) 1. 5. 2014 since 96/13; later acts amend both as law in force. Read as 'od'; do not build a finding on it.
- **Competitions**: which version governs one depends on when it was announced (transitional rules in the notes of `meta.json`).
- **Never use the Pravilnik o sukobu interesa članova 61/14**: ended in June 2021 (35/21 čl. 53). Čl. 10 st. 2 and čl. 10a st. 3 of the law send to a 'Pravilnik Vijeća'; the rules are in
  this Poslovnik.
- **'Zakon' is the law on the Council**, always. 'Komisija' in čl. 32k–32n is the special commission of čl. 6a of that law (čl. 32k st. 2), in čl. 41–59 and 72–73 the interview commission,
  in čl. 76–113g a disciplinary commission, in čl. 96–97 the one that considers an agreement on liability. 'Predsjednik' in čl. 76, 96 and 103 is the president of the Council, 'predsjednik komisije' in čl. 94–102 the
  chair the other articles call 'predsjedavajući'.
- **Unnamed bodies.** Many sentences are passive ('objavljuje se', 'dostavlja se'): the addressee says '(not named)'. Points tables (čl. 54a–54e, 59a) have one norm per item, `points`, `points_max` or `points_min`.
- **Versions.** Čl. 32k to 32o and 32r to 32t stand in the wording of 27/24 (in force about 27. 4. 2024), čl. 32v and 32z in that of 68/21. The čl. 32o of 35/21 was another article.
- **Norms**: every paragraph and list item. Addressees as in the law on the Council (MH-1431), and `special commission for the removal of a member of the Council (Komisija)`.
- **Leads, not findings** (read at extraction, not searched; MH-1780 takes them):
  - čl. 32i st. 1 tač. c gives members the right to abstain, within the limits of 'čl. 14 stav (4)' of the law; čl. 14 of the law has three paragraphs and st. 3 forbids abstaining;
  - čl. 32j st. 5 cites 'stava (1) tačka d)', the duties are in st. 2 (LINT-00254); čl. 32l st. 2 says 'izuzeće' for 'razrješenje'; čl. 32o st. 7 publishes the decisions of st. 4 and 5, not the
    one of st. 6 that changes a suspension;
  - čl. 32s st. 1 tač. a, b and e with čl. 10a st. 1 of the law: which relatives, and whether a relative's application falls under tač. a or b of the law;
  - čl. 32t st. 1 tač. a leaves out the situations that end the term; čl. 6 st. 1 tač. d of the law ends it for all of čl. 10a st. 1 tač. a, čl. 10a st. 2 only when the member applies;
  - čl. 32u st. 4 lets the Council ask a member with a 'minimal' conflict of interest to go on; čl. 32t st. 1 excludes a member in any conflict, čl. 57a tač. e of the law punishes not asking for recusal.
- **Leads in čl. 1–67, not findings** (read at extraction, for the candidate search filed by MH-1794):
  - čl. 61 st. 2: the condition for appointing another candidate breaks off after 83/23 čl. 22; no text says what the candidates must be;
  - čl. 54e st. 12 sends to 'st. (1) do (9) tačka a)', but st. 1 has no items; čl. 49 st. 7 still cites the deleted st. 6 tač. a; čl. 30 st. 7 sends to st. 5 for an introduction that is in st. 3;
  - čl. 46 st. 6 and 8: 'Kandidati' must deliver a programme of work or be excluded; only candidates for leading posts have one (st. 5);
  - čl. 61b st. 1 (three candidates) with st. 2 (fewer than three applied), and čl. 61b st. 11 and 12 on what the Council votes on then;
  - čl. 62b sends only to st. 2 and 3 of čl. 59b, čl. 60 st. 2 and 62c also to st. 4 (minimum success);
  - čl. 10 st. 2 (president elected at most 'dva puta uzastopno') and čl. 11, 12 with the law on the Council čl. 11; čl. 31 st. 2 (votes by e-mail and telephone) with čl. 14 of the law (quorum of members present);
  - čl. 65 st. 4 names a 'stalna komisija … nadležna za pitanja pravosudne uprave' that čl. 17 st. 1 does not list.
- **Leads in čl. 68–121, not findings** (read at extraction in MH-1804, not searched; 'law' is the law on the Council):
  - čl. 110 st. 1 has the Council decide on temporary suspension for incapacity; čl. 79 st. 1 of the law gives decisions under čl. 76 and 77 (tač. e: mental, emotional or physical state) to the First-instance Commission,
    čl. 75 st. 1 brings incapacity before the Council. Čl. 111 st. 3 sends the request for an extension to the Council, čl. 110 st. 2 has the First-instance Commission extend;
  - čl. 113f st. 4 closes the sound recording to everyone who inspects the file, parties included; čl. 92a st. 3 and 4 lets a party get it and makes it part of the file;
  - čl. 84 st. 4 forbids a new action on the same facts; čl. 97 st. 5 lets the Office start new proceedings after a rejected agreement (law čl. 69 st. 6);
  - čl. 98 st. 1 counts the 15 days for the appeal from the day the decision is available at the Council, čl. 94 st. 8 delivers it under the law on civil procedure and st. 9 makes availability the exception;
  - čl. 103 st. 2 and 104 limit the appeal to the Council to the measure and let it dismiss, reject or alter (law čl. 60 st. 6);
  - čl. 96 st. 5: the commission that rejected the agreement goes on as First-instance Commission (law čl. 69 st. 5: the admission may not be used); čl. 97 st. 7 says 'komisija' for all cases, also the Second-instance one of čl. 96 st. 6;
  - čl. 108 st. 9 calls the second-instance decision on suspension 'konačna'; čl. 79 st. 3 of the law allows an action before the Court of BiH (final in the administrative procedure only: probably no conflict);
  - čl. 78b: a judge or prosecutor from a list replaces the recused chief disciplinary prosecutor; čl. 64 st. 4 of the law has the Council engage a 'pravnik' from outside the Office;
  - čl. 76 st. 5 (all commission members may be appointed again) with čl. 61b st. 4 of the law (members in proceedings against a member of the Council may not);
  - čl. 117 st. 2 needs a final decision of the competent body on lost capacity, čl. 88 st. 1 tač. f of the law medical documents;
  - čl. 72a: neighbouring bands share their limit (6,5; 7,5; 8,5; 9,5; on the other scale 2,5; 3; 3,5; 4), and st. 3 'do 2', 'do 3', 'do 4', 'do 5 godina' are nested;
  - čl. 115 st. 3 and 5 name a standing commission 'nadležna za pitanja spojivosti' that čl. 17 st. 1 does not list; čl. 78 st. 2 sets no time for the request of st. 1 tač. a;
  - čl. 108 st. 3 cites čl. 77 of the law by points alone, čl. 111 as 'član 77. stav (1)'; that article has no numbered paragraphs.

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
- **Leads, not findings** (read at extraction, not searched; for MH-1780):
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
- **Leads, not findings** (read at extraction, not searched):
  - fines, limitation and the course of misdemeanour procedure: MH-1809;
  - system law: director's term of five years in čl. 26 st. 2, four in čl. 11;
  - procedure law čl. 46 st. 4 tač. b asks for a justified suspicion that the debtor 'će … ispuniti' the obligation, the reverse of the sense;
  - VAT law čl. 68 has a review by the Authority within 60 days, then an appeal to a 'Osnovni sud za prekršaje' and the 'Vrhovni sud'; the procedure law has its own appeal (čl. 137 and on);
  - VAT law čl. 52 st. 7 pays interest after 30 days, although st. 4 allows 60 days for the refund, and st. 5 sends to st. 3 (six months) for its time limit;
  - VAT law čl. 57 st. 8 (apply eight days before taxable business starts) with st. 9 (by the 20th of the month after the threshold is passed);
  - enforced collection čl. 3 st. 2: no starting day where the Authority made an estimate instead of a return.
