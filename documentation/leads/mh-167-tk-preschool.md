# MH-167: Tuzlanski kanton, Zakon o predškolskom odgoju i obrazovanju: what was compared, proposed, dropped and left

## 1. Read in full

- `corpus/canton-tuzlanski/zakon-o-predskolskom-odgoju-i-obrazovanju/` (Закон о предшколском одгоју и образовању,
  10/20 – prečišćeni tekst with 5/22, 5/25 and 18/25 applied, MH-697; 110 entries, čl. 1–102 with 57a, 57b, 72a, 72b,
  74a, 85a, 90a, 91a), every entry, in this order: scope and definitions (čl. 1–3, 16, 17, 49 st. 1), the transitional and
  final articles (čl. 93–102), then čl. 4–92. Cyrillic base and Latin passages of 5/22, 5/25, 18/25 searched in both
  scripts. The act's `meta.json` and the edit list `scripts/corpus/amendments/canton-tuzlanski-zakon-o-predskolskom-odgoju-i-obrazovanju.json`
  read for what each amending law wrote (and the old wording each edit expected).
- The state Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini
  (`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/`, 88/07), all 55 articles.
- TK Закон о основном одгоју и образовању: only the matching provisions (searched for 'предшкол|predškol', the compulsory
  programme before school, 'пред полазак', enrolment age): čl. 5 st. 1, čl. 6 st. 1–3. It has no provision on a preschool
  programme.
- For notes only: FBiH Zakon o radu čl. 47, 50, 94 (annual leave, imprisonment), to read the leads on čl. 56 and čl. 57a.
- Tool leads: `rl-zakon-o-predskolskom-odgoju-i-obrazovanju.txt`, `triage.jsonl` (two percent groups), `definitions.txt`.
- Model and analogues: `mh-158-zp-preschool.md`; BIH-0261, 0263, 0341, 0342, 0345, 0373, 0374, 0541, 0551, 0556, 0560,
  0561, 0563, 0567.

Dates used (from the act's `meta.json`, not invented): 10/20 published 25. 6. 2020 and applied from publication (čl. 102);
5/22 in force on the eighth day after 31. 3. 2022; 5/25 in force on the day after 21. 3. 2025, čl. 91a applied from
1. 9. 2025 (5/25 čl. 11); 18/25 in force on the day after 30. 12. 2025. The amending laws' own transitional articles
(5/22 čl. 24–27, 5/25 čl. 10–13, 18/25 čl. 2) are not in corpus and were not read.

## 2. Proposed candidates (5)

### P1. Director's qualifications: the canton also admits a degree in the social sciences

- Title: Qualifications of a preschool director: higher education in preschool education, pedagogy, special pedagogy or
  psychology, or else a distinguished preschool teacher (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 37
  st. 2) vs Tuzlanski kanton also admits higher education in the social sciences ('или друштвених наука') (Закон о
  предшколском одгоју и образовању čl. 67 st. 1)
- kind `permission_conflict`, scope `entity_vs_state`, severity guess **medium** (as BIH-0560, BIH-0342, BIH-0345, BIH-0262).
- Norms:
  1. Закон о предшколском одгоју и образовању, Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25,
     18/25, čl. 67 st. 1: "За директора предшколске установе може бити именовано лице које, поред општих услова предвиђених
     законом, има високу стручну спрему (ВСС) … из области предшколског одгоја, педагогије, специјалне педагогије,
     психологије или друштвених наука и најмање пет година искуства у струци"
  2. Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini, Službeni glasnik BiH 88/07, čl. 37 st. 2:
     "Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja, pedagogije, specijalne
     pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani
     nastavnik predškolskog odgoja i obrazovanja."
  3. Same, čl. 3: "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom"
  4. (binding, optional) Same, čl. 51: "kantoni u Federaciji Bosne i Hercegovine i Brčko Distrikt obavezni su donijeti svoje
     zakone i uskladiti ih s ovim zakonom"
- Reasoning. Addressee: the governing board of a public preschool institution, which appoints the director after a
  competition with the Pedagoški zavod's opinion and the founder's consent (TK čl. 65 tač. ф, čl. 66 st. 3–6), and the
  founder of a private one (čl. 66 st. 7); čl. 67 st. 1 governs every director, and čl. 69 st. 2 extends it to the acting
  director (vršitelj dužnosti). The fifth field, 'друштвених наука', is in the Cyrillic 10/20 base (5/22 čl. 14 only
  replaced the 240 ECTS words and deleted st. 2), so it has stood since before 2020. Witness: a graduate political
  scientist (VII/1, Fakultet političkih nauka), general conditions met, eight years in her profession, never a preschool
  teacher, applies in 2026 for director of a municipal kindergarten in Tuzla: čl. 67 st. 1 allows the appointment;
  framework čl. 37 st. 2 forbids it (none of the four fields; not a preschool teacher, so the 'Izuzetno' sentence does not
  reach her). Controls: a pedagogue or psychologist meets both. Reading: political science (or sociology) is a social
  science on every classification; pedagogy and psychology, also social sciences, are in both lists, so the collision is
  only on the social sciences outside the four fields. Whether a first cycle of 240 ECTS is 'visoka stručna sprema' does
  not matter for a VII/1 witness. Open term: 'да се истиче организационим способностима' (the board decides; as
  'izražene organizacione sposobnosti' in BIH-0342), a condition of the cantonal permission, so the witness needs it
  determined in her favour. Priority: two legal orders, no specialis/posterior across them, no clause of either act
  deferring (`unsettled_of_order_ne`). Binding force: framework čl. 3 names the cantons' education authorities and the
  registered institutions; čl. 51 (cantonal laws aligned within six months); čl. 1 st. 2 (standards 'ne mogu se
  smanjivati'); the TK act copies the binding clause for itself (čl. 3 st. 1) and cites the framework law (čl. 16 st. 1:
  'у складу са Оквирним законом о предшколском одгоју и образовању у Босни и Херцеговини („Службени гласник БиХ”, број:
  88/07)'). The MH-149 doubt stays: education is not a state competence (BiH Constitution čl. III); if the framework does
  not bind, this is a divergence, not a finding.

### P2. Governing board: three to five members, appointed on parity of three groups

- Title: Size and composition of the governing board of a public preschool institution: the board has three to five
  members (Закон о предшколском одгоју и образовању čl. 64 st. 1) vs its members are chosen on the principle of parity
  of the founder, the parents' council and the professional staff (čl. 64 st. 2), which a board of four or five cannot meet
- kind `permission_conflict`, scope `intra_act`, severity guess **low** (the shape of BIH-0567, Županija Posavska).
- Norms (same act and gazette as P1):
  1. čl. 64 st. 1: "Управни одбор јавне предшколске установе броји три до пет чланова, које именује оснивач."
  2. čl. 64 st. 2: "Чланови управног одбора бирају се на основу јавног конкурса по принципу паритетне заступљености
     оснивача, вијећа родитеља и стручног особља предшколске установе."
  3. (reading) čl. 64 st. 3: "проводи комисија у којој су по један представник оснивача, вијећа родитеља и предшколске установе"
- Reasoning. Addressee: the founder (city or municipality), which fixes the number in the founding act (čl. 22 st. 2
  tač. а) and the institution's rules (čl. 75 st. 2 tač. и) and appoints the members. Witness: a municipal kindergarten
  whose founding act fixes a board of five (or four), as st. 1 allows; no split of four or five among three groups is
  equal, so the appointment cannot follow st. 2. Only three (one per group) meets both. Reading: 'паритетна
  заступљеност' as equal numbers (MH-489's distinction from 'ravnopravna', BIH-0259; the reading BIH-0261 was certified on
  for the framework's identical words, čl. 36 st. 2). One act, both provisions in the 10/20 base, never amended: no
  posterior; no clause; neither is narrower on the same question (size vs composition of every board): no specialis.
  Doubts, as in BIH-0567: (1) the range may be read as an outer limit within which the founder must pick a size parity
  allows, so three is the only lawful choice (then reconciled, st. 1 offering four and five in vain); (2) the national-
  structure rule (st. 9, 'у принципу') and the gender rule (st. 10, 'у правилу') are open terms and not part of the claim.
  Against the framework the size is the canton's own (framework čl. 36 fixes none), so the pair is intra_act.

### P3. Who announces the competition for governing-board members: the founder or the commission

- Title: Competition for members of the governing board of a public preschool institution: announced by the founder and
  conducted by a commission of one representative each of the founder, the parents' council and the institution (Закон о
  предшколском одгоју и образовању čl. 64 st. 3) vs announced and conducted by that commission (state Okvirni zakon o
  predškolskom odgoju i obrazovanju čl. 36 st. 3)
- kind `duty_conflict`, scope `entity_vs_state`, severity guess **low** (a procedural step; the shape of the certified
  'who appoints' conflicts BIH-0341, BIH-0344, BIH-0563).
- Norms:
  1. TK act, čl. 64 st. 3: "Конкурс расписује оснивач, а проводи комисија у којој су по један представник оснивача,
     вијећа родитеља и предшколске установе, коју именује оснивач."
  2. Framework, čl. 36 st. 3: "Konkurs raspisuje i provodi komisija u kojoj su po jedan predstavnik osnivača, vijeća roditelja
     i predškolske ustanove, koju imenuje osnivač."
  3. Framework, čl. 3 (binding, as P1).
- Reasoning. Situation: a municipality's kindergarten in Tuzlanski kanton must fill its board (čl. 64 st. 2, a public
  competition). Under TK st. 3 the founder (the municipal council or mayor) issues ('расписује') the call; under the
  framework the commission issues it. Calling a competition is one act of one body; a competence rule names its body
  exclusively, so a call by the founder breaches the framework and a call by the commission breaches the canton law
  (the reading on which BIH-0341/0344/0563 were certified for 'who appoints'). Both acts give the commission's conduct
  of the competition and its composition identically, so the collision is confined to the call. No priority rule:
  two legal orders; no deferring clause. Doubts (to be weighed by the parent): (1) framework čl. 36 st. 2 leaves 'procedura'
  to the competent authorities' acts, which might be read to cover who issues the call, despite st. 3's express words;
  (2) a call adopted by the founder and published by its commission could be read as satisfying both (the commission is
  the founder's appointee). Binding force and the MH-149 doubt as in P1. If the parent finds this too procedural, drop it
  with doubt (2) as the reason.

### P4. Preschool education 'isključivo' in preschool institutions (5/22, 5/25) vs the integral programme in a home for children without parental care

- Title: Where preschool education may be carried out: exclusively in public and private preschool institutions (Закон о
  предшколском одгоју и образовању čl. 19 st. 1, as replaced by 5/22; čl. 2 st. 3 inserted by 5/25; offences čl. 90a st. 1,
  čl. 91a st. 1) vs the integral development programme is carried out in a preschool institution, in an institution for
  children without parental care or in other educational institutions working with preschool children (čl. 37 st. 3)
- kind `permission_conflict`, scope `amendment`, severity guess **low** (narrow; the fines of čl. 90a/91a make it bite).
- Norms (same act and gazette as P1):
  1. čl. 19 st. 1: "Predškolski odgoj i naobrazba realizira se isključivo u javnim i privatnim predškolskim ustanovama."
  2. čl. 2 st. 3: "Svaki vid okupljanja grupe djece (više od dvoje djece) predškolske dobi, koji podrazumijeva osiguran
     boravak, ishranu kao i organizirane aktivnosti s djecom, izuzev … smatra se predškolskim odgojem i naobrazbom u smislu
     ovog zakona i realizira se u predškolskim ustanovama."
  3. čl. 37 st. 3: "Цјеловити развојни програм обавезно се остварује у предшколској установи, у установи за дјецу без
     родитељског старања или у другим одгојно-образовним установама у којима се ради са дјецом предшколске доби."
  4. čl. 91a st. 1: "Pravna osoba koja bude zatečena u realiziranju djelatnosti predškolskog odgoja iz članka 2. stavak (3)
     ovog zakona, a pri tome nije registrirana kao predškolska ustanova, kaznit će se novčanom kaznom od 10.000 KM do 20.000 KM."
  5. čl. 90a st. 1: "Pravna ili fizička osoba će se kazniti novčanom kaznom od 2.000 do 10.000 KM za prekršaj ako obavlja
     djelatnost predškolskog odgoja i naobrazbe suprotno odredbama članka 19. ovog zakona."
- Reasoning. The integral development programme is preschool education (čl. 37 st. 1–2: 'Цјеловити развојни програм
  предшколског одгоја и образовања … обухвата програм његе, одгоја и образовања'). Witness: a public home for children
  without parental care in the canton (a social-welfare institution, not registered as a preschool institution) carries
  out the integral programme, with its own staff, for the five preschool-age children it houses, providing stay, food
  and organised activities (2026). čl. 37 st. 3 names that institution as a place where the programme is carried out
  (a permission, read with 'обавезно' even a duty); čl. 19 st. 1 forbids preschool education anywhere but in a preschool
  institution, čl. 2 st. 3 makes the gathering preschool education 'realizira se u predškolskim ustanovama', and čl.
  90a/91a fine it. Priority: one act; čl. 37 st. 3 (10/20 base) is the narrower rule, čl. 19 st. 1 ('isključivo', 5/22,
  in force April 2022) and čl. 2 st. 3 (5/25) the later; *lex posterior generalis* against *lex prior specialis*, and
  čl. 2 st. 3 carries its own closed list of exceptions ('izuzev' play rooms under parental supervision and religious
  instruction) that leaves the children's home out, an express sign against reading čl. 37 st. 3 as a surviving
  exception; the earlier wording of čl. 19 st. 1 (the edit expected 'Предшколски одгој и о…') had no 'isključivo'. So
  neither specialis nor posterior settles it cleanly. Doubts: (1) the reconciling reading: 'у установи за дјецу без
  родитељског старања' names a **place**, and a preschool institution may carry out the programme on those premises (as
  it does in primary-school premises, čl. 81 st. 1 tač. г, čl. 98 st. 3); then both are met when a preschool institution
  runs it there, and the collision needs the home itself as the performer. The words 'у другим одгојно-образовним
  установама у којима се ради са дјецом' read as performers, which supports the conflict reading; (2) whether any
  such home in the canton runs the programme itself is a fact not checked. A second witness on the same reading: čl. 33
  (work 'у … специјалним основним школама' for children with special needs who cannot be placed in a preschool
  institution) against čl. 19 st. 1; čl. 33 is clearly specialis (its own condition), so it is noted, not claimed.

### P5. The Ministry may decide not to carry out the compulsory preschool programme (5/22)

- Title: Compulsory preschool education in the year before primary school, for all children (state Okvirni zakon o
  predškolskom odgoju i obrazovanju čl. 16 st. 1) vs the cantonal Ministry may decide to interrupt or not to carry out the
  compulsory programme before school because of weather, an epidemic or other justified reasons (Закон о предшколском
  одгоју и образовању čl. 42 st. 5, inserted by 5/22)
- kind `permission_conflict`, scope `entity_vs_state`, severity guess **low**. Weak: proposed with its doubts so the parent
  can decide; no certified analogue (BIH-0374 rejected an RS omission, not an express permission).
- Norms:
  1. TK act, čl. 42 st. 5: "Ministarstvo može donijeti odluku o prekidu ili nerealiziranju obveznog programa predškolskog
     odgoja i naobrazbe pred polazak u osnovnu školu zbog vremenskih prilika, epidemije ili drugih opravdanih razloga."
  2. Framework, čl. 16 st. 1: "U godini pred polazak u osnovnu školu, predškolski odgoj i obrazovanje obavezno je za svu
     djecu predškolskog uzrasta."
  3. Framework, čl. 16 st. 2 (the delegation, for the doubt): "Uvjete i načine finansiranja, programe i vrijeme trajanja
     predškolskog odgoja i obrazovanja, reguliraju odgovarajućim zakonom nadležne obrazovne vlasti."
  4. Framework, čl. 3 (binding, as P1).
- Reasoning. Addressee: the cantonal Ministry (TK čl. 16 st. 2). The compulsory programme (čl. 36 st. 1 tač. ф, čl. 42
  st. 1–2: at least 150 hours) is the only preschool education the children not in a kindergarten receive (čl. 42 st. 1).
  Witness: the Ministry decides, for 2026/27 and 'због епидемије' (a named ground, no open term), that the compulsory
  programme is not carried out ('nerealiziranje', not an interruption) in a municipality; the children of that cohort who
  attend no kindergarten get no preschool education in the year before school, which framework čl. 16 st. 1 makes
  compulsory for all. TK čl. 17 repeats the framework duty, so the canton's own act collides too (intra_act reading:
  čl. 42 st. 5, 5/22, is the later and narrower rule and would settle it within the act; only the framework pair is
  unsettled). Doubts: (1) čl. 16 st. 2 leaves 'vrijeme trajanja' to the canton, and an interruption ('prekid') is within
  it; only 'nerealiziranje' for a whole cohort goes beyond a duration; (2) where an epidemic or the weather makes the
  programme impossible, the framework duty cannot be met anyway (an implicit force-majeure exception), so the clean
  witness is a decision for 'other justified reasons', which is an open term (the Ministry decides, under court review
  of its rješenje); (3) whether the framework's duty addresses the cantonal authorities (to provide) or the parents (to
  enrol) is not said. The parent may well drop this; it is recorded so the reading is not lost.

## 3. Earlier leads, each dispositioned (`documentation/leads/mh-697-tk-preschool.md`)

1. **Two fines, čl. 90a st. 1–2 (5/22) vs čl. 91a st. 1–3 (5/25, applied from 1. 9. 2025)**: dropped, no conflict and
   settled. Same conduct: a legal person running a gathering of more than two preschool children with stay, food and
   activities while not registered as a preschool institution is both 'contrary to čl. 19' (čl. 90a) and the offence of
   čl. 91a; čl. 91a's scope is a subset of čl. 90a's (it needs the čl. 2 st. 3 gathering and the missing registration;
   čl. 90a also covers natural persons who are not craftsmen and breaches of čl. 19 st. 2). (a) No duty_conflict for the
   court: the ranges overlap for every addressee: legal person 2.000–10.000 and 10.000–20.000 (meet at 10.000), craftsman
   2.000–10.000 and 5.000–10.000, responsible person 600–3.000 and 1.000–5.000; two fine ranges clash only if disjoint
   (`docs/patterns.md`, `clash_within_iff`; BIH-0018 rejected on overlapping ranges). (b) Read as permission against
   floor (90a lets the court fine 5.000 KM, 91a forbids less than 10.000), it is settled: same act, čl. 91a is both the
   later (5/25 against 5/22) and the narrower rule, so specialis and posterior point the same way; one act is one
   offence, sanctioned under čl. 91a. (c) Before 1. 9. 2025 only čl. 90a governed (čl. 91a's application deferred by
   5/25 čl. 11): no common day. Mechanical point only: čl. 91a st. 2 (craftsman) has no responsible-person fine; harmless.
2. **čl. 53 st. 7 'iz stavka (5)'** (the director's decision is st. 6 since 5/25): mechanical, not recorded.
3. **čl. 92 st. 1 tač. ц 'члана 53. ставови (1), (2), (3), (4) и (5)'**: mechanical, not recorded (5/25 renumbered;
   st. 4 is now engagement without employment, st. 5 the call of the competition).
4. **Regulation-making bodies** (čl. 49 st. 5 and čl. 59 st. 2: the Government; čl. 97 st. 1 tač. ц, д: the Ministry
   within six months of 12/09; čl. 99 st. 2 tač. б: the Government within six months of 10/13): dropped. čl. 97 is the
   12/09 transitional duty, its six months counted from 12/09 expressly (not 'ovog zakona'), so it ended in 2009/2010;
   10/13 then gave the Government the čl. 59 st. 2 regulation (čl. 99 st. 2) and the current text gives čl. 49 st. 5 to
   the Government. No day on which both duties govern (`not_genuine_of_endsBefore`); čl. 97's references are stale
   (mechanical). Two bodies' powers would not clash anyway (no prohibition). čl. 47 st. 6 = čl. 99 st. 2 tač. а; čl. 58
   st. 3 = čl. 99 st. 3; čl. 16 st. 2 = čl. 97 st. 1 tač. а; čl. 36 st. 3 = čl. 97 st. 1 tač. б; čl. 77 st. 4 = čl. 97
   st. 1 tač. е; čl. 27 st. 3 and čl. 74a st. 4 (the minister) have no deadline. All consistent.
5. **čl. 57 st. 2 (5/22: the institution's Pravilnik o radu) vs čl. 99 st. 1 (the minister's 'пропис из члана 57. став (2)'
   within six months of 10/13)**: dropped. čl. 99 st. 1's period ended in 2014; 5/22 (2022) moved the matter to the
   institution's rulebook. No common day; the reference is stale (mechanical). Not an impossible duty: meetable in 2013–14.
6. **Director's terms**: čl. 68 st. 1 (four years, reappointment at most twice in a row) vs čl. 68 st. 2 tač. f (5/22: no
   appointment of a person who acquires retirement conditions during the term): dropped, jointly compliable (appoint for
   four years someone who will not reach retirement in them); st. 2 restricts eligibility, st. 1 fixes the term, no
   conduct excluded; not dead (most candidates qualify). čl. 66 st. 3 (call at the latest three months before the term
   ends) vs čl. 69 st. 1 (acting director where the procedure is not completed before the term ends, at most six months,
   st. 4, the same person not again, st. 5): dropped; čl. 69 is the rule for the case čl. 66 st. 3's procedure fails to
   end in time, and after six months st. 1 still applies (the procedure is still not completed) so the board appoints
   another acting director: no gap. Temporal note (not proposed): 5/22 added the three-month deadline with no transition
   in the base text; for a mandate ending within three months of 5/22's entry into force (April–July 2022) with no call
   yet, the deadline had passed before the duty existed. 5/22's own transitional articles (čl. 24–27) are not in corpus,
   so whether they cover pending mandates is unknown; the lead waits for them (see section 5, impossible_duty).
7. **Medical examinations** (čl. 52 st. 1–3, 7; čl. 83 tač. ц; čl. 91 st. 1 tač. ц): dropped. The institution arranges
   the examination (st. 1), the employee undergoes it (st. 2), the health bodies carry out sanitary examinations (čl. 83
   tač. ц), the founder pays (st. 7): duties of different addressees that can all be met; framework čl. 45 tač. e (health
   authorities 'osiguravaju sanitarne preglede') is one more funding/provision duty, compatible (funding duties never
   exclude each other). čl. 91 st. 1 tač. ц not updated to 'здравствени/sanitarni' and not covering st. 3: a fine narrower
   than the duties, mechanical.
8. **Enrolment of children with difficulties, čl. 18 st. 4–7**: dropped. St. 4–5 (milder: a commission the Ministry
   appoints; enrolment in a preschool institution) and st. 6 (severe: the assessment commission and a categorisation
   decision; a special preschool institution) cover disjoint classes, which st. 7 leaves to the Standards (not in
   corpus). Against čl. 13, čl. 33 and framework čl. 12, 20 (special institutions only where work cannot be organised in
   a preschool institution): st. 6 read with čl. 33 makes the categorisation the finding that it cannot; a doubt, not a
   candidate (the Standards that draw the line are not in corpus).
9. **Annual leave, čl. 56 st. 1 vs st. 2–3 (5/25)**: dropped, compatible: st. 1 (at most 30 working days, as a rule when
   no programme runs, i.e. the summer) and st. 2 (if split, a first part of at least 12 working days in the calendar year,
   the rest by 30 June of the next) and st. 3 (no carry-over without the first part) can all be met. St. 2–3 copy FBiH
   Zakon o radu čl. 50 st. 2–3; st. 1's ceiling equals ZoR čl. 47 st. 1 except ZoR's 'Izuzetno … duže od 30 radnih
   dana, ukoliko je to uređeno kolektivnim ugovorom' (FBiH law vs a cantonal law, outside this issue's scopes; no
   collective agreement in corpus).
10. **'ravnatelj'/'natječaj' (5/22, 5/25) vs 'директор'/'конкурс'**: one post and one procedure; every reading above
    treats them so.

## 4. Considered and dropped

- čl. 57a st. 1 (persons convicted to imprisonment for the listed offences are unfit for work with children) vs st. 3
  (an employee sentenced to less than three months is suspended and must return to work within 15 days of serving):
  an educator sentenced to two months for an offence 'protiv života i tijela' returns under st. 3 while unfit under st. 1.
  Dropped: st. 1 states unfitness without a consequence for an incumbent (only st. 4, concealment at hiring, and st. 5,
  the director, attach one); returning 'na posao' can be met on work without children (as čl. 52 st. 6 reassigns), so the
  duties are jointly compliable in principle.
- čl. 57a st. 5 (the board 'will' dismiss a director who falls under čl. 57a) vs čl. 71 st. 1–2 (the board 'may' dismiss
  with the founder's consent): settled within the act, čl. 57a (5/22) being later and special; čl. 71 st. 1 tač. к also
  admits 'other cases provided by law'.
- čl. 57b st. 7, 72a st. 7 vs st. 3 (suspension until the end of criminal proceedings vs until the end of a fixed-term
  contract or mandate): the later paragraphs are the special limits ('najduže'), specialis.
- čl. 2 st. 3 vs čl. 43 (extended stay for primary pupils in a preschool institution): pupils are not of preschool age; no
  overlap.
- čl. 48 st. 1 vs framework čl. 54 st. 1 (educators: higher education in preschool education): TK requires VSS or a first
  cycle of at least 180 ECTS; on the reading BIH-0263 was certified on ('visoka' = VII or any completed Bologna cycle)
  180 ECTS meets it, and the field of the educators' degree is left to the Standards (st. 3), not in corpus, so the act
  allows no wrong field. TK has no engagement of unqualified persons as educators (čl. 53 st. 3 tač. a–c ask for
  'odgovarajućeg profila i stručne spreme'; st. 4, retirees or other employers' staff for the compulsory programme, is
  silent on qualifications and read with čl. 48 st. 1), so no BIH-0561 analogue. čl. 48 st. 1's 'лица са завршеним
  факултетом друштвених наука' among programme staff vs framework čl. 29 st. 2's list ('specijalizirani stručnjaci
  različitih profila (pedagozi, …)'): read as illustrative ('različitih profila'); if the parent reads it as closed, this
  is a further lead of the P1 kind.
- čl. 93 (12/09 incumbents: six years to qualify; more than 20 years' service with viša/srednja kept) vs framework čl. 54
  st. 2–3: the transition čl. 54 st. 3 leaves to the canton; st. 3 copies čl. 54 st. 2 with a different reference date
  (2009) and 'у установама одгоја и образовања'; all periods ended (2015). As in `mh-158-zp-preschool.md`.
- čl. 48 st. 2 (nurses: at least four-year medical secondary school and an exam) vs framework čl. 29 st. 3: stricter.
- čl. 49 st. 4 (internship 12 months, 5/25; eight before) vs framework čl. 31 st. 1 (exam after one year, before the end of
  the second): the TK act fixes no exam date (left to the Government's regulation, čl. 49 st. 5, not in corpus), so no
  BIH-0288/0348 analogue can be stated.
- čl. 36 st. 3 (institution adopts programmes б–х with the founder's and the Pedagoški zavod's opinions) vs framework
  čl. 24 st. 2 (programmes 'na osnovu prethodno pribavljene saglasnosti nadležnih obrazovnih vlasti'): TK does not forbid
  obtaining the Ministry's consent too; jointly compliable.
- čl. 66 st. 6–7, čl. 63 st. 1 vs framework čl. 37 st. 1, 4: the board appoints in public institutions, the founder in
  private ones, in both (no BIH-0563 analogue). The founder's consent is procedure left to the canton.
- čl. 46 st. 3–4 vs framework čl. 27 st. 2–3: same body, the TK deadline (15 days after adoption, at the latest end of
  September) meets the framework's. čl. 70 tač. б / čl. 61 st. 2 tač. ц / čl. 65 tač. б (who proposes the annual
  programme): the director chairs the council and proposes within it; same in framework čl. 27, 33.
- čl. 58 st. 3 (Pedagoški zavod) vs čl. 61 st. 2 tač. б (the council's programme): two levels.
- čl. 79–80 vs framework čl. 41–42: same rules; BIH-0373 rejected the framework pair. čl. 82 (canton budget) vs framework
  čl. 44 (social-protection body), čl. 85 vs framework čl. 47 ('pod istim uvjetima'), čl. 84 = čl. 46: funding duties
  that can all be met.
- čl. 89 (the director initiates disciplinary proceedings) vs framework čl. 50 st. 1 (the institution, the inspection or
  the ministry may): TK does not forbid the others.
- čl. 88 vs framework čl. 49: same structure.
- čl. 42 st. 1 (programme for children not covered otherwise) vs čl. 17 / framework čl. 16 st. 1: the children in a
  kindergarten receive the compulsory year there (BIH-0374, `mh-158-zp-preschool.md`). čl. 42 st. 2 (once or more a week,
  at most three hours a day, at least 150 hours): duration left to the canton (framework čl. 16 st. 2). čl. 42 st. 3–4
  (exemption of children who could not attend, for objective reasons, by the Ministry's rješenje): impossibility, not a
  permission to stay away. čl. 98: spent (2010/11 to 2014/15); st. 3 uses primary-school premises (a place).
- Compulsory year vs TK primary law čl. 6 st. 2–3 (school from the calendar year of the sixth birthday by 1 September;
  earlier start for a child six by 31 December; one year's deferral): 'година пред полазак у основну школу' follows the
  actual start; no provision of either act sets a different age for the preschool year. The primary law vs the state
  framework on the cut-off is another reader's part.
- čl. 25 tač. а (two groups to start) vs čl. 2 st. 3 (more than two children): different measures and situations.
- čl. 26–27, 23: founding act consent, approval within 90 days of court registration, register within 30 days of
  approval: an ordered procedure, no collision.
- čl. 1 st. 1, čl. 32, čl. 37 st. 2, čl. 39 st. 2 (six months, three years) vs framework čl. 9 ('od rođenja'), čl. 19:
  the same nursery/kindergarten bands as the framework; čl. 9 states an aim.

## 5. Techniques

- **semantic**: every article read and compared within the act, with the framework law and with the matching primary-law
  provisions; pairs in sections 2–4.
- **finite_case**: the fines of čl. 90a and 91a by addressee type (legal person, craftsman, other natural person,
  responsible person) and by date (before/after 1. 9. 2025): worked by hand in lead 1; no collision. No other finite
  case split (no list of mutually exclusive cases with different outcomes).
- **threshold_grid**: provisions with measures against thresholds: fines (čl. 90–92, 90a, 91a: ranges, outcomes, not
  case-sorting); čl. 57a st. 2 ('u trajanju dužem od tri mjeseca' → contract terminated on finality) and čl. 57a st. 3
  ('u trajanju kraćem od tri mjeseca' → suspension, return within 15 days): **two provisions sort one population (employees
  sentenced to imprisonment) by one measure (the sentence in months); a grid applies** and shows a hole at exactly three
  months (neither paragraph; FBiH ZoR čl. 94 tač. h, 'dužem od tri mjeseca', neither; the employment continues under the
  general rules, so no gap, see below). Age bands čl. 32 st. 1 ('до навршене треће године живота' / 'од навршене треће
  године живота') and čl. 37 st. 2 tač. а/b ('од шест мјесеци до три године старости' / 'od tri godine starosti do polaska'):
  two closed bands meeting at the third birthday (`Band.closed_split_overlap`); a grid applies but the act attaches no
  differing duty to the bands (group sizes are in the Standards, not in corpus), so nothing collides. Single thresholds,
  nothing to compare: čl. 2 st. 3 ('više od dvoje djece'), čl. 57b st. 1 and čl. 72a st. 1 ('kazna zatvora veća od pet
  godina', two addressees, no overlap), čl. 53 st. 3 (180 days), čl. 64 st. 8 (90 days), čl. 69 st. 4 (six months),
  čl. 73 (four years), čl. 42 st. 2 (three hours, 150 hours: bounds of one programme), čl. 56 (30 and 12 working days),
  čl. 67 (five years; 240 ECTS) vs čl. 48 st. 1 (180 ECTS): different posts. Triage groups čl. 57b st. 8 and čl. 72a st. 5:
  70% of the basic salary during suspension is a compensation amount (an outcome), each the only percentage of its
  article; with čl. 49 st. 2 (trainees 70%) three amounts for three groups, never sorting one case: not eligible, as
  triage says.
- **dead_rule**: every conjunctive condition read; none unsatisfiable. čl. 78 st. 3 and čl. 81 st. 2 ('није основана и
  није започела са радом') hold together (not founded implies not started); čl. 93 st. 3 'са вишом и средњом' reads as
  'or' and is satisfiable either way.
- **impossible_duty**: no period 'од дана ступања на снагу овог закона' was written into the base text by an amending law
  (searched in both scripts: every period of čl. 93–99 names its law expressly, 12/09 or 10/13, and was meetable then;
  the reading-lead list shows them all with 'amended': false). 5/22, 5/25 and 18/25 inserted no period of that kind. One
  transitional lead, not proposed: čl. 66 st. 3's three-month deadline (5/22, no transition in the base text) cannot be
  met for a mandate ending within three months of 5/22's entry into force without a call already made; this rests on
  5/22 čl. 24–27, not in corpus, which may regulate pending mandates, and the witness class is a narrow transitional
  window (a breach of a newly timed duty rather than a duty no one can meet), so it waits.
- **definition_defect**: definitions.txt lists five definitions in this act (D067 čl. 7 st. 2 'једнак приступ и једнаке
  могућности', D068 čl. 37 st. 2, D069 čl. 38, D070 čl. 43, D071 čl. 46 st. 2): no circle, no same-scope pair; D067's pairs
  with the primary and secondary laws are `other_act` controls. Also read: 'дјеца предшколске доби' (čl. 1 st. 1, six
  months to school), 'Стандарди и нормативи' (čl. 16 st. 1), 'приправник' (čl. 49 st. 1), čl. 2 st. 3 ('smatra se
  predškolskim odgojem … u smislu ovog zakona'): each satisfiable and determinate; čl. 2 st. 3 extends st. 2 without
  contradicting it. None.
- **gap**: express domain čl. 1 st. 1: 'Законом о предшколском одгоју и образовању уређује се предшколски одгој и
  образовање дјеце од шест мјесеци живота до поласка у основну школу …, а посебно: … ф) управљање и руковођење
  предшколским установама …'. Searched: acting director after six months (čl. 69 st. 1 still applies; no gap), twice-failed
  competition (Zakon o ustanovama applies subsidiarily, čl. 30 st. 1, 65, 70; not in corpus, so no gap can be claimed),
  imprisonment of exactly three months (outside the listed domain items, employment law applies residually). None.
- **temporal_scope**: amending laws read through the edit list: 5/22 (čl. 18, 19, 27, 37, 42, 50–53, 55, 57, 57a, 57b,
  66–69, 72–73, 72a, 72b, 74a, 83, 90a, 92), 5/25 (čl. 2, 16, 49, 50, 53, 56, 66, 81, 91a; čl. 91a from 1. 9. 2025),
  18/25 (čl. 85a). Used in lead 1 (čl. 90a/91a: no common day before 1. 9. 2025), leads 4–5 (spent 2009–2014
  transitional duties against later reallocations: no common day), P4 (5/22, 5/25 later than čl. 37 st. 3), P5 (5/22).
  The consolidated text 10/20 has no own entry into force (čl. 102). Not read: the amending laws' own transitional
  articles (not in corpus).
- **joint_compliance**: čl. 64 st. 1–3 (3–5 members, parity of three groups, a commission of one each): jointly compliable
  only at three (P2); st. 9 national structure ('у принципу') and st. 10 gender ('у правилу') are open terms; čl. 18 st. 5
  (a fixed four-member commission: pediatrician; pedagogue-psychologist or social worker; educator-rehabilitator;
  educator); čl. 72 (2/3 of the board may propose dismissal: 2 of 3, 3 of 4 or 5); čl. 61 st. 1 (all professional
  staff). No tool run; all by hand.

## 6. Mechanical, not recorded

- čl. 53 st. 7 'iz stavka (5)' (now st. 6, after 5/25).
- čl. 92 st. 1 tač. ц 'ставови (1), (2), (3), (4) и (5)' (paragraphs as numbered before 5/25).
- čl. 91 st. 1 tač. ц 'здравствени преглед' not updated to 'здравствени/sanitarni' (5/22).
- čl. 97 st. 1 tač. ц, д (the Ministry) and čl. 99 st. 1 (the minister's regulation under čl. 57 st. 2) left stale by
  later reallocations (10/13, 5/22); spent.
- čl. 47 st. 3 'наставе', 'наставног плана' (school words in a preschool act); čl. 18 st. 4–5 'smetnjma' (printed so);
  čl. 37 st. 2 b) and čl. 18 st. 4 without a full stop; čl. 93 st. 1 'одгојатеља'.
- Mixed 'ravnatelj'/'директор', 'natječaj'/'конкурс' (5/22, 5/25 restated some articles in Croatian).

## 7. Coverage

All 110 entries read in full (čl. 1–102, 57a, 57b, 72a, 72b, 74a, 85a, 90a, 91a); all 55 articles of the state framework
law; TK primary law čl. 5–6 and the search hits listed. Nothing unreadable. Ambiguities noted where they decide a pair:
čl. 37 st. 3 (place or performer, P4), čl. 64 st. 1 (range as permission or outer limit, P2), čl. 68 st. 1 ('највише два
пута узастопно': two terms in a row or two reappointments; no pair turns on it), framework čl. 29 st. 2 (list
illustrative or closed). Not available: the TK Standards and norms (čl. 16, 18 st. 7, 48 st. 3), the Government's
regulations (čl. 47 st. 6, 49 st. 5, 59 st. 2), the FBiH Zakon o ustanovama, and the amending laws' own transitional
articles.


## Parent session's decisions (MH-167)

Reread against the articles. Recorded: P1 **BIH-0671**, P2 **BIH-0672**, P3 **BIH-0673**, P4 **BIH-0674** (low; the
reading of čl. 37 st. 3 as naming places, not performers, written as its main doubt). Dropped: P5 (framework čl. 16 st. 2 leaves the duration of the compulsory programme to the canton, and an
interruption for weather or an epidemic rests on an open term). The čl. 57a st. 2–3 group was searched on a grid
(`scripts/discovery/schedules/tk-pou-57a.json`): no overlap, a gap at exactly three months, read as no gap of the act.
