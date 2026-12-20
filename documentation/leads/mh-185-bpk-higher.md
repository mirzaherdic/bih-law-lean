# MH-185: Bosansko-podrinjski kanton Goražde, Закон о високом образовању: what was compared, proposed, dropped and left

## 1. Read in full

- `corpus/canton-bosansko-podrinjski/zakon-o-visokom-obrazovanju/` (BPK): Закон о високом образовању, Službene novine
  Bosansko-podrinjskog kantona Goražde 3/26 (meta.json: published 19 February 2026, issue 3, item 167; the Serbian edition
  in Cyrillic; one version, no amending act found up to 15/26; it repeals 2/10, 12/14, 10/17; in force on the eighth day
  after publication, čl. 161, so 27 February 2026, reckoned). All 161 entries read with `show.py articles`: čl. 1 and 2
  (every item а)–з), аа)–нн), and st. 2) first, then the penal, transitional and final articles čl. 149–161, then čl. 3–148
  in order. meta.json notes read (doubled item labels in čl. 2, 'IV ПОГЛАВЉЕ III', misprints, look-alike letters, the
  amendment check).
- `corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (FW): Okvirni zakon o visokom obrazovanju u
  Bosni i Hercegovini, Službeni glasnik BiH 59/07, 59/09, all 66 articles.
- `corpus/state/odluka-o-kriterijima-za-akreditaciju-visokoskolskih-ustanova-u-bosni-i-hercegovini/` (Službeni glasnik BiH
  96/16): preamble, čl. 1–3 and the ten criteria. `corpus/state/odluka-o-kriterijima-za-akreditaciju-studijskih-programa-prvog-i-drugog-ciklusa-studija-u-bosni-i-hercegovini/`
  (47/17): preamble, čl. 1–3 and the ten criteria. Both qualitative only (no periods, shares or outcomes); nothing in BPK
  collides with them. They presuppose a working institution and programme (data on student progress, employability),
  which was used in reading BPK čl. 23 st. 8 / čl. 29 (section 3).
- `corpus/state/pravilnik-o-vodjenju-drzavnog-registra-akreditiranih-visokoskolskih-ustanova-u-bosni-i-hercegovini/`
  (87/24, 36/26): all 15 articles and the preamble (who keeps the state register, what is entered, closures, čl. 2, 5, 7, 8,
  11, 12), for BPK čl. 25 st. 6, 30 st. 6, 34 st. 6.
- `corpus/fbih/zakon-o-radu/` (Službene novine FBiH 26/16, 89/18, 23/20, 44/22, 39/24), cited by BPK čl. 93 st. 3, 94 st. 1,
  97 st. 3: čl. 1 and čl. 94 (tač. c, d: 65 years and 15 years of insurance, or 40 years of insurance).
- Existing findings on FW read by id and title (`show.py findings --act corpus/state/okvirni-…`, 40 findings), and in full
  BIH-0662–0669 (Tuzlanski kanton), BIH-0340 (Brčko, property), BIH-0280, BIH-0335; leads files
  `mh-176-zdk-higher.md` and `mh-167-tk-higher.md` (sections 2–7 and the parent's decisions). The BPK act follows the
  Tuzlanski kanton law closely (same sentences in čl. 12 st. 2, 25, 27, 75, 76, 81, 86, 119, 123), so the TK shapes were
  checked one by one.
- Compared: BPK within itself, and against FW article by article: institutions and university (čl. 12 / FW čl. 10),
  bodies (čl. 48–63 / FW čl. 13–18), board (čl. 50–52 / FW čl. 14–15), senate (čl. 62–63 / FW čl. 16), rector (čl. 53, 55,
  57, 60 / FW čl. 17–18), titles, periods, conditions, competition (čl. 74–84 / FW čl. 27–34), employment (čl. 86, 94 / FW
  čl. 33 st. 4), students (čl. 99–122 / FW čl. 36–41), cycles, ECTS, diplomas (čl. 123, 127, 136–137 / FW čl. 5–6, 53–55),
  accreditation and licence (čl. 23–31 / FW čl. 48–49), transitional (čl. 154–160 / FW čl. 56–64).
- Binding force: FW čl. 63 st. 1 ('Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit će
  se s odredbama ovog zakona …'), st. 2 leaves to the cantons what FW does not regulate. BPK names FW (čl. 11 st. 1 'у даљем
  тексту: Оквирни закон') and applies it subsidiarily (čl. 15 'На питања која нису уређена овим Законом примјењује се
  Оквирни закон'); no BPK clause says FW prevails. Every entity_vs_state candidate carries MH-149's open question (whether
  the State could bind cantonal higher education law), as BIH-0326, BIH-0328, BIH-0662–0669 do.

## 2. Proposed candidates (9)

Recorded in `findings/findings.json` by the parent session after rereading each against the articles: C1 = BIH-0733, C2 = BIH-0734, C3 = BIH-0735, C4 = BIH-0736, C5 = BIH-0737, C6 = BIH-0738, C7 = BIH-0739, C8 = BIH-0740, C9 = BIH-0741.

Quotes verified with `scripts/check_findings.py`'s own `check_quotes` (verbatim in the cited provision as
`show.py article` prints it) on `$TMPDIR/mh185/higher.json`: all OK. BPK = Закон о високом образовању, Službene novine
Bosansko-podrinjskog kantona Goražde 3/26. FW = Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini, Službeni glasnik
BiH 59/07, 59/09. The act's Cyrillic list items are not read as points by the checker, so paragraphs are cited and an
item's words quoted inside them (čl. 2 items as 'čl. 2 st. 1'). FW čl. 63 st. 1 is norm 'binding' in C1–C8.

### C1. Promotion and re-election by internal competition (BPK čl. 76 st. 6, čl. 86 st. 1) vs selection 'u svim slučajevima' by public competition (FW čl. 34)

- `duty_conflict`, `entity_vs_state`, severity high (every promotion and re-election). Shape of BIH-0662 (TK).
- FW čl. 34: "Izbor akademskog osoblja se u svim slučajevima vrši javnim konkursom, u skladu s kriterijima određenim
  zakonom, statutom visokoškolske ustanove i općeprihvaćenim standardima u datoj struci."
- BPK čl. 76 st. 6: "Избор у више звање и реизбор академског особља проводи се објављивањем интерног конкурса на начин
  утврђен статутом."
- BPK čl. 86 st. 1: "Радни однос у високошколској установи заснива се путем јавног конкурса, односно јавног огласа који се
  објављује у дневном листу и на веб страници универзитета, изузев у случају напредовања или реизбора."
- Context: BPK čl. 76 st. 1 "Избор академског особља које заснива радни однос на високошколској установи врши се јавним
  конкурсом"; FW čl. 32 "Prilikom izbora u isto ili više zvanje uzimaju se u obzir samo objavljeni radovi" (re-election and
  promotion are 'izbor'); BPK čl. 152 st. 1 tač. ц (fine for not running the election 'у складу са одредбама члана 76.').
- Witness: a docent at a public university whose period (čl. 75 st. 1 tač. д) ends in 2027 seeks re-election; BPK requires
  an internal competition, FW a public one; the act sets the two apart (čl. 76 st. 1–2 vs st. 6), so one competition is not
  both. Control: first election with employment, public under both.
- Doubts: an internal competition published widely (manner left to the statute); binding force. Not claimed: čl. 77 st. 1
  (election of a person engaged without employment; procedure left to the statute, which may make it public).

### C2. Contract of indefinite duration on request (BPK čl. 86 st. 3–4) vs fixed-term contract for the period of election (FW čl. 33 st. 4)

- `duty_conflict`, `entity_vs_state`, severity medium. Shape of BIH-0663 (TK).
- FW čl. 33 st. 4: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na
  period na koji je izabran."
- BPK čl. 86 st. 3: "Ако је то за њега повољније, са лицем из става (2) овог члана, на његов захтјев, закључиће се уговор о
  раду на неодређено вријеме, с тим да такав уговор престаје уколико лице није стекло услове за напредовање у више академско
  звање или није реизабрано у исто звање."
- BPK čl. 86 st. 4: "ректор/директор високошколске установе дужан је исти закључити најкасније у року од три мјесеца од дана
  подношења захтјева"; context čl. 86 st. 2 (FW's sentence).
- Witness: a docent elected in 2026 for five years asks for an indefinite contract; the rector must conclude it within three
  months (BPK), FW requires a fixed-term contract for the period. Control: full professor (FW čl. 33 st. 2; BIH-0366
  rejected).
- Doubts: the BPK contract ends with a failed election, so in substance it follows the period; whether 'na određeno vrijeme'
  is the form or only the tie (as BIH-0663). Binding force.

### C3. Assistant and senior assistant kept beyond the election period on request: two and five more years (BPK čl. 75 st. 5–6) vs four years without re-election, re-election of a senior assistant only with a third-cycle degree, the contract for the period (FW čl. 33 st. 1, 4)

- `duty_conflict` ('ће се … продужити'), `entity_vs_state`, severity low. Shape of BIH-0664 (TK) and certified BIH-0280.
- FW čl. 33 st. 1: "asistent na period od četiri godine bez mogućnosti reizbora; - viši asistent na period od pet godina s
  mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa"; FW čl. 33 st. 4 as C2.
- BPK čl. 75 st. 5: "Ако није стекао услове за избор у више звање, асистенту ће се, на његов захтјев, период на који је
  изабран продужити за двије године."; st. 6: "… вишем асистенту ће се, на његов захтјев, период на који је изабран
  продужити за пет година."; context čl. 75 st. 1 "асистент на период од четири године без могућности реизбора", čl. 78 st. 6
  (the senate decides on 'продужење периода').
- Witness: an assistant elected in 2026 asks in 2030 for the extension and serves six years; a senior assistant without a
  doctorate serves ten. Control: assistant promoted within four years.
- Doubts: an extension is not in form a re-election (as BIH-0280); binding force. Within BPK st. 5–6 are the special rule
  to st. 1.

### C4. Mentoring replaced by three papers where no second or third cycle was organised in two election periods (BPK čl. 81 st. 6, with čl. 78 st. 3) vs mentoring as a minimum condition (FW čl. 28)

- `permission_conflict`, `entity_vs_state`, severity medium. Shape of certified BIH-0335 (Brčko) and BIH-0278 (USK), and
  BIH-0665 (TK, where 14/25 struck the reason BPK keeps).
- FW čl. 28: "vanredni profesor: … mentorstvo kandidata za stepen drugog ciklusa; … te uspješno mentorstvo kandidata za
  stepen drugog i trećeg ciklusa." (quoted in full in the JSON).
- BPK čl. 81 st. 6: "У случају да кандидат при избору у звање ванредног, односно редовног професора, није могао испунити
  услов менторство кандидата за други, односно трећи циклус студија из разлога што у два изборна периода у звању доцента,
  односно ванредног професора није био организован други, односно трећи циклус студија, уводи се еквиваленција односно
  супституција менторства са три додатна научна рада објављена у признатим публикацијама, у односу на минималне услове
  утврђене законом."
- BPK čl. 78 st. 3: "У случају да кандидат при избору у звања није могао испунити услов менторства за други, односно трећи
  циклус студија, уводи се еквиваленција, односно супституција менторства."; context čl. 81 st. 1 tač. б (FW's words).
- Witness: a docent re-elected once at a faculty with no second-cycle programme in his field in either period, eight papers,
  a book, a patent, no mentoring: BPK lets the senate elect him associate professor; FW does not. Same for full professor.
  Control: a candidate with the mentoring.
- Doubts: whether 'није био организован' is a fact or a senate judgment (BIH-0335 had an open term); whether čl. 78 st. 3 is
  a wider permission or announces st. 6 (the witness rests on st. 6); čl. 2 st. 1 tač. ии (pre-Bologna mentoring counts)
  not claimed. Binding force.

### C5. Works counted at re-election: only those since the last election (FW čl. 32) vs 'и раније испуњени услови за исто научно-наставно звање' (BPK čl. 75 st. 4)

- `permission_conflict`, `entity_vs_state`, severity medium (every re-election of docents, associate professors, college
  lecturers). New shape: no finding has it; TK čl. 74 st. 4 has the same sentence and MH-167 did not compare it.
- FW čl. 32: "Prilikom izbora u isto ili više zvanje uzimaju se u obzir samo objavljeni radovi, knjige i rezultati vlastitih
  istraživanja u primjeni, projekti, te mentorstva, odnosno javno predstavljeni oblici umjetničkog stvaralaštva u vremenu od
  posljednjeg izbora."
- BPK čl. 75 st. 4: "У поступку реизбора узимају се у обзир и раније испуњени услови за исто научно-наставно звање."
- Context: FW čl. 28 "docent: naučni stepen doktora u datoj oblasti, najmanje tri naučna rada objavljena u priznatim
  publikacijama, pokazane nastavničke sposobnosti;"; BPK čl. 81 st. 3 "Услови за избор у академско звање који су наведени у
  ставу (2) овог члана узимају се у обзир само уколико су настали у времену од посљедњег избора у звање." (BPK's copy of FW
  čl. 32); BPK čl. 75 st. 1 "доцент на период од пет година с могућношћу поновног избора".
- Witness: a docent elected in 2021 on three papers of 2018–2020, nothing published since, applies for re-election in 2026:
  BPK čl. 75 st. 4 lets the senate count the three earlier papers (he meets čl. 81 st. 1 tač. ц); under FW čl. 32 only papers
  since 2021 count, he has none and fails FW čl. 28. Control: three papers since the last election.
- Doubts: (1) the reading that 'раније испуњени услови' are only conditions other than works (doctorate, teaching ability),
  which FW čl. 32 does not limit; set aside because such conditions count anyway and 'и' adds the earlier to the new, but it
  removes the collision if a certify session takes it. (2) Within BPK, čl. 75 st. 4 against čl. 81 st. 3 is read as
  specialis (re-election only); the scopes cross (st. 4: every condition; čl. 81 st. 3: only works, re-election and
  promotion), so the parent may record the intra_act pair as well; čl. 152 st. 1 tač. д fines elections contrary to čl. 81,
  not to čl. 75. (3) Binding force.

### C6. Integrated first-and-second-cycle programmes 'најмање пет година', 'најмање 300 ЕЦТС' (BPK čl. 123 st. 3) vs the two cycles together 300, exception only for the medical group up to 360 (FW čl. 5 st. 1, 3)

- `permission_conflict`, `entity_vs_state`, severity low. Shape of BIH-0667 (TK), certified BIH-0328, BIH-0540.
- FW čl. 5 st. 1 "… a vrednuje se sa 60 odnosno 120 ECTS bodova, i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova";
  FW čl. 5 st. 3 "Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje do
  360 ECTS bodova."
- BPK čl. 123 st. 3: "Интегрисани студијски програми првог и другог циклуса студија трају најмање пет година и њиховим
  завршетком се стиче најмање 300 ЕЦТС бодова."; context st. 5 (pharmacy 300, medicine 360), st. 2 (30 ECTS a semester).
- Witness: an integrated programme outside the medical group of eleven semesters, 330 ECTS. Control: five years, 300.
- Doubts: FW knows no integrated programmes; 'medicinska grupa' undefined. Binding force.

### C7. A university in the field of arts may be founded if it offers all three cycles (BPK čl. 12 st. 2) vs 'univerzitet' limited to five programmes in three listed areas (FW čl. 10 st. 2)

- `permission_conflict`, `entity_vs_state`, severity low. Shape of BIH-0668 (TK) and BIH-0706 (ZDK).
- FW čl. 10 st. 2: "odnosi se na visokoškolsku ustanovu koja realizira najmanje pet različitih studijskih programa iz najmanje
  tri naučne oblasti – prirodne nauke, tehničke nauke, biomedicina i zdravstvo, biotehničke nauke, društvene nauke i
  humanističke nauke."
- BPK čl. 12 st. 2: "која реализује најмање пет различитих студијских програма из најмање три научне области … осим
  универзитета у области умјетности, који се може основати ако нуди академске степене сва три циклуса."
- Witness: a 'универзитет' with three cycles in music and fine arts only. Control: a university with five programmes in
  three listed areas. Doubts: as BIH-0668 (a permission in a definition; 'ograničen je … odnosi se na' read as a
  restriction); no arts university known in the canton; binding force.

### C8. Student who renewed the same year twice continues on request 'у статусу редовног студента који се сам финансира' (BPK čl. 119 st. 2–3, čl. 2 st. 1 tač. у) vs full-time status ends (FW čl. 41 st. 2)

- `permission_conflict`, `entity_vs_state`, severity low. Shape of BIH-0669 (TK).
- FW čl. 41 st. 2: "Status redovnog studenta prestaje i kada redovni student dva puta obnovi istu studijsku godinu i ne stekne
  uslove za upis u višu godinu studija."
- BPK čl. 119 st. 3: "Лице које је изгубило статус редовног студента на јавној високошколској установи из разлога утврђеног
  у ставу (2) овог члана, може на захтјев наставити започети студиј у статусу редовног студента који се сам финансира.";
  context st. 2 (FW's sentence), čl. 2 st. 1 tač. у "Редован студент је студент који се финансира из Буџета Кантона или се
  самостално финансира".
- Witness: a full-time student renews his second year twice and continues, on request, as a self-financed full-time
  student. Doubts: FW may bar only the status as it stood (budget-financed); FW does not say the status cannot be regained;
  binding force.

### C9. Ministry finds the conditions not met: a remedy period of at least one year with only first-year enrolment stopped (BPK čl. 25 st. 2–4) vs withdrawal of the licence, or a remedy order of at most six months (BPK čl. 27 st. 1–2)

- `duty_conflict`, `intra_act`, severity medium. Shape of BIH-0666 (TK), without TK's posterior argument.
- BPK čl. 25 st. 2: "Ако Министарство утврди да високошколска установа, односно организациона јединица високошколске
  установе, не испуњава услове, одредиће рок за отклањање утврђених недостатака, који не може бити мањи од једне године."
- BPK čl. 27 st. 1: "Ако се након издавања лиценце и почетка рада и обављања дјелатности високог образовања на подручју
  кантона утврди да је високошколска установа престала испуњавати прописане услове за рад и обављање дјелатности високог
  образовања … Министарство ће рјешењем одузети лиценцу."
- BPK čl. 27 st. 2: "Министарство може високошколској установи рјешењем наложити отклањање истих, одређујући истовремено
  примјерен рок за њихово отклањање, који не може бити дужи од шест мјесеци. Ако високошколска установа не поступи по налогу
  Министарства, Министарство ће рјешењем одузети лиценцу."
- Context: čl. 25 st. 1 (at least once in three years), st. 3 (no first-year enrolment during the period), st. 4 (ban after
  it).
- Witness: at the three-yearly check a licensed working institution lacks half of the full-time teachers čl. 24 st. 3
  requires (remediable): ≥ 12 months under čl. 25, withdrawal or ≤ 6 months under čl. 27; disjoint.
- Priority: one act, one date; no reference between them. Specialis: čl. 25 st. 2 reads 'Ако Министарство утврди' with no
  limit to the periodic check and reaches organisational units; čl. 27 reaches any finding after licence and the end of
  activity: the scopes cross. Doubts: (1) specialis may be held to settle it (čl. 25 for periodic-check findings, čl. 27 for
  the rest, e.g. inspection reports, čl. 149 st. 2, 150); stronger here than in TK; (2) the Ministry might set the year and
  still withdraw (read as not honouring čl. 25 st. 3–4); (3) units vs institution: witness is the institution.

## 3. Dropped on reading

### MH-184 leads (`mh-184-bpk-education.md`, "Закон о високом образовању"), each dispositioned

| Lead | Disposition | Reason |
|---|---|---|
| čl. 151 st. 1 tač. б (consent of 'оснивача и Владе Кантона') vs čl. 18 st. 1 (prior consent of the Assembly) | mechanical | A fine whose words do not match its duty (as TK čl. 150 st. 1 tač. b, mh-167). čl. 18 requires the Assembly's prior consent (st. 1) and then the Government's decision (st. 3); the Government decides only after the Assembly consents, so an institution with neither or without the Government's decision is fined, and no conduct is both required and forbidden. Does not make any rule's conditions impossible. |
| čl. 154 st. 1 (Ministry, one year from entry into force) vs st. 2 (Minister of Health, one year from adoption); tač. ц cites čl. 23 st. 8; tač. д gives the programme-licensing regulation to the Ministry, čl. 26 st. 13 to the Government; tač. а, ф, г, х, и, ј 'Министарство' where the articles say 'министар' | dropped; partly mechanical | Periods: from 27 February 2026 and from the adoption (shortly before 19 February 2026; the date is not in corpus): both a year ahead, possible (no impossible_duty). tač. ц: the licensing rule is čl. 23 st. 9 (mechanical). Ministry/minister: the minister adopts the Ministry's regulations; same body in substance. tač. д vs čl. 26 st. 13: two duties to regulate (the Ministry within a year; the Government on the Ministry's proposal) can both be met; čl. 26 st. 13 does not make the Government exclusive in words that forbid a Ministry rulebook, and the collision, if any, would be between two bylaws not in corpus. tač. д cites 'члана 26. став (13)', i.e. the Government's regulation, so the likelier slip is the body named in čl. 154. Flag for the parent, not proposed. |
| čl. 23 st. 8 vs čl. 29 st. 1, 2, 6 (deadline for the accreditation request) | dropped | čl. 23 st. 8 'најкасније двије године од коначности дозволе' and čl. 29 st. 2 'годину дана прије извођења прве генерације' are both upper bounds for the same request; filing by the earlier honours both. If 'извођење прве генерације' is the first generation's graduation (3–4 years after enrolment, the year after the licence), st. 2 falls after čl. 23 st. 8; if it is the start of teaching, st. 2 falls earlier and filing by it also meets čl. 23 st. 8, and the start of teaching is the institution's choice, so neither reading makes the request impossible. čl. 29 st. 1, 3 leave the periods to the Ministry's regulation (čl. 28 st. 2, not in corpus); st. 3 obliges a programme request after institutional accreditation but does not bar an earlier one, so čl. 23 st. 8's programme request within two years is possible. čl. 29 st. 6 sanctions only st. 2 (silence on other sanctions; its 'или поновну акредитацију … у року из става (2)' is mechanical). The state criteria presuppose a working institution, which the two-year bound allows. Slow, not impossible. |
| čl. 34 st. 6 vs čl. 25 st. 6 and čl. 30 st. 6 (who deletes from which register) | dropped | Three registers: the court register (čl. 16 st. 3, 25 st. 6, 27 st. 5), the Ministry's 'регистар високошколских установа' (čl. 45 st. 1), and the Agency's state register of accredited institutions (čl. 30 st. 6; FW čl. 49; register rulebook čl. 2). čl. 34 st. 6 read as the Ministry's own register (čl. 45); čl. 25 st. 6 has the Ministry deliver the final ban to the court and the Agency 'ради брисања из регистра', which the rulebook meets (čl. 8 st. 3: the authority delivers closure decisions; čl. 5 st. 1 tač. g records them). No body is both required and forbidden to act. |
| čl. 2 st. 1 tač. лл vs čl. 12 st. 2 (two lists of scientific areas) | dropped (no definition_defect) | Six areas each, one to one (техничке ↔ инжињерство и технологија, биомедицина и здравство ↔ медицина и здравствене науке, биотехничке ↔ пољопривредне; the other three the same), so 'најмање три' counts the same on either list. čl. 12 st. 2 gives its own enumeration in apposition for the university count (special to that rule); лл governs the other uses (čl. 12 st. 3, 67 st. 3, 2 цц). A case where the lists sort a field differently (e.g. veterinary medicine) would rest on a classification of fields no text in corpus gives. Drafting, as TK čl. 2 tač. dd/nn (mh-167). |
| čl. 60 st. 2 ('именован') vs čl. 55 (senate elects) | mechanical | Same body (the senate) under both; čl. 63 st. 1 tač. ф 'бира, именује и разрјешава ректора'. |
| čl. 19 st. 3, 5; čl. 23 st. 4, 5; čl. 33 st. 3, čl. 65 st. 2; čl. 78 st. 1, 12; čl. 83 st. 3, čl. 84 st. 4; čl. 108 st. 4; čl. 105 st. 2, čl. 119 st. 8, čl. 149 st. 5; čl. 14 st. 6, čl. 70 st. 7, čl. 72 st. 8, čl. 60 st. 3; LINT-00110 (čl. 58 st. 3) | mechanical | Section 5. čl. 33 st. 3 / 65 st. 2 ('податке из члана 20. став (4)', a provision with no data) make the duty vacuous, not impossible; the contents are in čl. 19 st. 5. |
| čl. 86 st. 1 ('веб страници универзитета') vs čl. 76 st. 2 ('веб страници високошколске установе') | dropped; mechanical | Both can be met (for a university the same site). For a college as an institution 'универзитета' is the act's loose word (as čl. 58 st. 2, 4 'управни одбор универзитета', 'запослених на универзитету'; TK čl. 57, mh-167): read as the institution's site, as čl. 76 st. 2 says for the same competition. Not the ZDK C7 shape (BIH-0707): a place of publication, not a composition no college can meet. |
| čl. 102 st. 3 and st. 4 (item а) to the Government twice) | dropped | Consistent: st. 3 allocates а), б) to the Government, st. 4 adds that а) is set on the institution's proposal; д) by the institution in both. |
| čl. 111 st. 11 vs čl. 113 (examination before a committee) | dropped | Different cases: after three failures, on request (čl. 111 st. 11); dissatisfaction with a grade within 24 hours (čl. 113). Both can apply to one student at different times. |
| čl. 109 st. 4 and čl. 110 st. 3 repeat each other | dropped | Same content ('јавни'); repetition, no conflict. |

### Other pairs and shapes considered

- Specialis within the act (recorded against FW where the special rule departs): čl. 75 st. 1 tač. а/б vs st. 5/6; čl. 86 st.
  2 vs st. 3; čl. 119 st. 2 vs st. 3; čl. 123 st. 1 tač. б vs st. 3; čl. 70 st. 3 tač. д, е vs čl. 71 st. 7, 13 (senate or
  dean appoints when the council fails twice); čl. 110 st. 1–2 vs čl. 133 st. 1–2; čl. 106 st. 5 (repeaters ≤ 30 ECTS a
  semester) vs čl. 127 st. 7 (more on request); čl. 105 st. 3 (first-year self-financed student with 60 ECTS becomes
  budget-financed) vs čl. 119 st. 5, 9 (the persons of st. 3, 8: full tuition until the end of the cycle, or budget only
  after a further successful year): st. 4–10 are the special regime for students who lost and regained regular status.
  čl. 75 st. 4 vs čl. 81 st. 3: see C5 doubt (2).
- čl. 14 st. 2 ('Непокретности и друга средства осигурана од оснивача … имовина су оснивача') vs čl. 145 st. 2 ('Сва новчана
  средства припадају високошколској установи'): BIH-0340 shape (Brčko, intra_act), left a candidate three times because
  'припадају' may mean keeping and spending; BPK also makes the founding act fix the use of surplus (čl. 21 st. 3 tač. г) and
  financing (čl. 145 st. 5). Not proposed, as mh-176 did not for ZDK; the parent may add it as a variant of BIH-0340.
- čl. 53 st. 2 (rector: full professor 'у сталном радном односу са пуним радним временом на универзитету') vs FW čl. 18 st. 2:
  the second limb of TK C8, which the parent dropped (FW names a necessary condition only; čl. 63 st. 2).
- čl. 55 st. 1 (rector four years, 'може бити поново биран'), čl. 50 st. 4 (board four years), čl. 50 st. 1, 3 (7 = 4 founder
  + 2 staff + 1 student, senate on public competition), čl. 62 st. 1, 4 (senate; ≥ 15 % students 'из сваког циклуса'),
  čl. 64 st. 4 (units without legal personality), čl. 74 (titles), čl. 81 st. 1, 82–84 (conditions) vs FW čl. 15, 16, 18,
  20, 27–31: the same words or compatible; no BIH-0701, 0702, 0703, 0704, 0321, 0322, 0323, 0566, 0276, 0277, 0279 shape.
- čl. 56 (vice-rector appointed by the senate on the rector's proposal) vs FW čl. 16 st. 2: the senate elects in both.
- čl. 60 st. 6–9, 11 (acting rector without competition; by the founder exceptionally) vs FW čl. 18 st. 1: an acting
  appointment of at most six months is not the election (st. 10 orders the competition), as mh-167.
- čl. 59 st. 6 (mandate ends on detention or conviction; the competent body 'доноси одлуку') vs čl. 60 st. 5 (dismissal by
  an absolute majority in a secret vote): the first is a duty to decide, the second how a dismissal on čl. 60 st. 2 is
  voted; čl. 59 is the special rule. čl. 59 st. 7 (acting for up to six months, repeatable) vs čl. 60 st. 8 (six months):
  suspension vs dismissal, different cases.
- čl. 46 st. 2 (statute with the Ministry's consent), čl. 8 st. 1 tač. и (hiring with the Government's consent), čl. 52 tač.
  п (fees with the Government's consent), čl. 18 st. 5, čl. 63 st. 1 tač. о, čl. 101 st. 1, 4 (student numbers with
  consents) vs FW čl. 12, 19, 22: added consents can be obtained; FW čl. 19 st. 1 yields ('Osim ako zakonom nije drugačije
  propisano'), as mh-167. čl. 63 st. 1 tač. о (Government's consent) and čl. 101 st. 1 (Ministry's consent) for the same
  numbers: both consents can be obtained. čl. 102 st. 3–4 (Government sets budget and self-financed numbers) vs čl. 101 st.
  1 (senate sets the final number and structure): the senate can adopt the Government's numbers; no conduct required by
  one is forbidden by the other.
- čl. 77 st. 1 (election to a title without employment, procedure by statute) vs FW čl. 34: the statute can provide a
  public competition; nothing in BPK forbids it.
- čl. 78 st. 4–5 (early promotion after three years) vs FW čl. 28: assistant and senior assistant face no period in FW;
  čl. 78 st. 1 promotes only after a re-election or extension (no BIH-0279 shape). čl. 81 st. 8–10 (trial lecture): stricter
  or equal (as mh-167).
- čl. 2 st. 1 tač. ии (mentoring for associate and full professor includes pre-Bologna magistar/doctor mentoring) vs FW čl.
  28: FW does not say how pre-Bologna degrees relate to the cycles (FW čl. 56 st. 2–3 only equivalence documents and the
  equality of earlier doctorates); too weak. tač. хх: see section 4, definition_defect.
- čl. 92, čl. 93 st. 2 (election periods pause during maternity leave, sick leave over three months, public office) vs FW
  čl. 33: a pause of a running period FW does not address; not claimed, as mh-176 (C5's note on ZDK čl. 92 st. 1).
- čl. 94 st. 1–2 (contract ends at the end of the academic year in which the ZOR conditions are met; full professor kept up
  to two more years) vs ZOR čl. 94 tač. c–d ('ako se poslodavac i radnik drugačije ne dogovore'): ZOR čl. 1 yields ('ako
  drugim zakonom … nije drugačije određeno') and BPK čl. 97 st. 3 applies ZOR 'ако овим Законом није другачије прописано':
  express clauses on both sides. Not an election period (FW čl. 33).
- čl. 136 st. 2 (the minister's rulebook on titles) vs FW čl. 6 st. 4–5 (the Council of Ministers' Pravilnik): a cantonal
  rulebook can comply; competence at most (as mh-167, mh-176). čl. 43 (nullity) vs FW čl. 55 st. 1 (revocation): nullity is
  not revocation (as mh-167). čl. 10 (studies in the official languages of BiH) vs FW čl. 22: compatible (as mh-176).
  čl. 99 st. 4–5 (BiH citizens with four-year school; foreigners with appropriate schooling) vs FW čl. 7 st. 1: a foreigner
  with BiH schooling falls under st. 5. čl. 102 st. 8 (eliminatory entrance exam) vs FW čl. 7: selection among those with
  access (FW čl. 8 st. 2 knows the entrance exam).
- čl. 137 st. 1 (diplomas only for what the institution is licensed and accredited for) with st. 2 (a diploma after each
  cycle) and čl. 2 st. 1 tač. е, ф ('акредитована или лиценцирана'): a licensed institution whose first graduates finish
  before its accreditation is decided would owe a diploma it may not issue; not proposed: the definitions describe the
  document, and the act's design (čl. 23 st. 8, čl. 29 st. 2) has the request filed well before the first graduates; the
  witness rests on the Agency's duration, a fact.
- čl. 18 (out-of-canton institution works with the Assembly's consent and the Government's decision) vs čl. 43 st. 5
  (documents of an institution working in the canton without 'дозволу за рад на подручју кантона издату у складу са овим
  Законом' are null): read as the Government's decision under čl. 18 st. 3 being that permit; on the reading that only a čl.
  23 licence counts, documents of a lawful dislocated unit would be null. Not proposed; flag.
- čl. 26 st. 2 (an institution being founded licenses every programme) with st. 4 (the commission 'на захтјев лиценциране
  високошколске установе'): the institution's licence lists its programmes (čl. 23 st. 7) and is issued after the founding
  act (čl. 23 st. 1), so the programme request can follow it; not impossible.
- čl. 35 st. 1, čl. 63 st. 1 tač. е, о, čl. 101 st. 1 ('за сва три циклуса') at a college (first cycle only, čl. 12 st. 3): a
  document or decision can cover cycles the college does not run (numbers zero); unlike ZDK čl. 55 st. 3 (persons who do not
  exist), satisfiable. čl. 62 st. 4 says 'из сваког циклуса' (FW's words) and čl. 120 st. 2 'из сва три' only for a
  university, which offers all three by definition (čl. 12 st. 2).

## 4. Per technique

- **dead_rule**: every rule's conditions read, 'и' against 'или'/'односно' and cross-references inside conditions. None can
  never hold. čl. 81 st. 6 has cases (two periods without the cycle organised); čl. 12 st. 2's arts university is possible
  under BPK (C7 is against FW); čl. 29 st. 6's 'поновну акредитацију … у року из става (2)' is a dead branch only through a
  wrong reference (mechanical; the first-request branch has cases); čl. 33 st. 3 / 65 st. 2 point to a provision with no
  data (vacuous content, not unsatisfiable conditions). čl. 2 tač. хх read with čl. 81 st. 1 tač. б: see definition_defect.
- **impossible_duty**: the law is of February 2026 (published 19 February, in force 27 February). Every transitional period
  runs forward: čl. 154 st. 1 (one year from entry into force), st. 2 (one year from adoption, a date shortly before
  publication), čl. 155 st. 2 (six months), st. 4 (one year), čl. 157 st. 1 (six months), čl. 158 (six months); none had
  lapsed at publication, and there are no calendar dates in the act (search for years: none besides gazette numbers). Event
  periods (čl. 19 st. 1 nine months and čl. 22 st. 2 six months before an academic year; čl. 23 st. 8; čl. 29 st. 2; čl. 30
  st. 8; čl. 43 st. 7; čl. 46 st. 4–5; čl. 71, 78, 86 st. 4, 109, 113, 117, 131 st. 8, 132 st. 2, 135 st. 8, 137 st. 5) can be
  met; the founder chooses the academic year it aims at. Documents issued later: the accreditation sequence (čl. 23 st. 8,
  29 st. 3, 30 st. 2) and programme licensing in founding (čl. 26 st. 2, 4) read in section 3: possible. Composition at a
  college (the ZDK BIH-0707 shape) checked: absent. None proposed.
- **definition_defect**: `python3 scripts/corpus/definitions.py corpus/canton-bosansko-podrinjski/*` gives this act D012–D020
  (D001–D011 are the primary and secondary laws). D012 'Научно поље' (čl. 2 tač. мм), D013 'Ужа научна област' (tač. нн),
  D014 'Терминологија … оба рода' (st. 2): single definitions, no use in the act that they fail. D015 'Академске слободе'
  (čl. 7), circle C1 `multiple_meanings?`: st. 1 defines the plural as the institutions' freedoms, st. 2 the singular 'Академска
  слобода на високошколској установи' as each teacher's, associate's and student's freedom; the uses (čl. 6 tač. а, čl. 8 st.
  2) take both together; satisfiable, not indeterminate (as TK, mh-167). D016 'Статут' (čl. 46), D017 'Сенат' (čl. 62), D020
  'Уписна политика' (čl. 98): one definition each; čl. 98 names a document no provision has adopted by a named body (left to
  the statute, čl. 52 tač. о, с, čl. 63 st. 1 tač. п). D018 'публикација' (čl. 80 st. 1) with čl. 2 tač. гг ('објављена
  књига') and čl. 80 st. 2: different terms, compatible. D019 'показана наставничка способност' (čl. 81 st. 7) with st. 8–10:
  one meaning, the trial lecture an alternative proof. The tool does not parse čl. 2's Cyrillic list, read by hand: а
  (академско особље, with čl. 77), т–в (студент, редован, ванредан; with čl. 99 st. 7, 105, 119, бб студиј на даљину), е, ф
  (диплома 'акредитована или лиценцирана', against čl. 137 st. 1: section 3), н, с (лиценцирање, Стандарди, with čl. 24),
  фф (комисија матичара, with čl. 20), гг, хх, ии, јј, кк, лл (against čl. 12 st. 2: section 3), мм, нн. tač. хх ('Оригинални
  стручни успјех као што је пројекат, патент или оригинални метод, што се и очекује од универзитетског наставника који је
  провео шест година у звању ванредног професора, све након стицања звања ванредног професора, те менторство …') is a
  garbled item: if the clause after 'што се и очекује' were part of the meaning, čl. 81 st. 1 tač. б would require of a docent
  an achievement made after he became associate professor (unsatisfiable); read as the act's 'и' ('also') says, the meaning
  is the examples and the rest a remark on full-professor candidates, so the term has one satisfiable meaning. Not proposed;
  flagged. tač. ии ('успјешно менторство у другом и трећем циклусу') for associate professor read distributively with čl. 81
  st. 1 tač. б ('другог циклуса'); a conjunctive reading is only stricter. Also 'висока школа' (institution, čl. 12 st. 3,
  against unit, čl. 64 st. 1: the act says which each time) and the registers (section 3). None recorded.
- **gap**: express domain, čl. 1 ('Овим се Законом уређују обављање дјелатности високог образовања, општа питања у вези са
  оснивањем, организацијом, финансирањем, управљањем и руковођењем високошколским установама, … права и обавезе студената,
  услови за стицање диплома …, статусна питања академског особља …'). Matters left open (who adopts the enrolment policy;
  the rector's temporary absence; the vice-rector's term and dismissal; the general secretary's dismissal; rounding of
  points) are left to the statute (čl. 47, 52 tač. с, 56 st. 2–3, 63 st. 1 tač. п, 111 st. 13) or to the founding act, or
  covered by ZOR (čl. 97 st. 3), ZUP (čl. 144), FW and the Zakon o ustanovama subsidiarily (čl. 15): discretion or residual
  rules. None proposed.
- **temporal_scope**: one version (3/26, no amendment; meta.json amendment check to 15/26). In force 27 February 2026; the
  earlier law 2/10, 12/14, 10/17 repealed (čl. 159 st. 1; not in corpus) and its bylaws applied until replaced (čl. 159 st. 2);
  mandates and titles under it run out (čl. 155 st. 1, 156; FW čl. 57 st. 1, 60 st. 2 alike); begun elections finish under
  it within six months (čl. 155 st. 2); founding and accreditation procedures begun continue under the new law (čl. 160).
  All candidates rest on 3/26's own text; C9 has no posterior (one date). FW 2007/2009; posterior does not cross orders.
- **finite_case**: closed lists enumerated: titles (čl. 74 = FW čl. 27); periods (čl. 75 st. 1, 3 = FW čl. 33 item by item;
  st. 5–6 → C3; st. 4 → C5); minimum conditions (čl. 81 st. 1, 82, 83, 84 = FW čl. 28–31, BPK omits only 'показани' in
  čl. 82 tač. ц and FW čl. 29's lead 'ako je … od naročitog značaja umjetnički kriterij'; the substitutions → C4); board
  composition (čl. 50); senate (čl. 62); grounds for the end of the rector's mandate and dismissal (čl. 60 st. 1 а–е, st. 2
  а–ф; čl. 59 st. 6 detention and conviction: special); dean (čl. 72 st. 1–2); grounds for ending an institution (čl. 34 st.
  1 а–х); accreditation outcomes (granted for five years, čl. 30 st. 7, or refused with the licence withdrawn, čl. 29 st. 5;
  no conditional outcome, so no BIH-0339 case); student status (čl. 119 st. 1 vs FW čl. 41: the extra grounds are 'може
  престати'/'други случајеви' FW allows; st. 2–3 → C8); financing statuses (čl. 99 st. 7, 105, 119 st. 3–10: one category
  maps to different values in čl. 105 st. 3 and čl. 119 st. 9 only where st. 9 is the special rule, section 3); grades (čl. 108
  st. 2). No two norms map one category to different values without a settling rule, beyond C3, C5, C8.
- **threshold_grid**: measures compared with thresholds, grouped where two provisions sort the same cases:
  - remedy period (C9): čl. 25 st. 2 'не може бити мањи од једне године' vs čl. 27 st. 2 'не може бити дужи од шест мјесеци':
    disjoint, every value fails one.
  - ECTS (C6): čl. 123 st. 1 '180 односно 240', '60 односно 120 … 300', '180', st. 2 '30', st. 3 'најмање 300', st. 5 '300',
    '360', čl. 127 st. 4 '60 … 30' vs FW čl. 5 st. 1–3; only st. 3 collides (330 or 360 outside the medical group). čl. 106 st.
    3 '10 ЕЦТС … или … два предмета', st. 4 '20 … четири', st. 5 '30 ЕЦТС' (repeaters), čl. 105 st. 1, 3 '60 ЕЦТС', čl. 81 st. 1
    tač. ф and čl. 58 st. 2 '240 ЕЦТС': single provisions or special to each other (section 3).
  - accreditation request (section 3): čl. 23 st. 8 '≤ 2 years from the licence', čl. 29 st. 2 '1 year before the first
    generation': two upper bounds; the earlier governs, no hole or overlap that sorts a request into opposite outcomes.
  - time in a title (C3): čl. 75 st. 1 tač. а 4 years, б 5 years, st. 5 '+2', st. 6 '+5', čl. 78 st. 4–5 'најмање три године':
    by hand over 0–10 years: early promotion in [3, 4) and [3, 5), regular at the end, extension only on request; within
    BPK no year where one provision forbids what another requires; against FW (48, 72] and (60, 120] months → C3.
  - mandates: rector 4 (= FW), board 4 (= FW), dean 4 'са могућношћу још једног именовања' (FW silent), general secretary 5
    and one more, acting rector/dean ≤ 6 months, čl. 59 st. 7 ≤ 6 months repeatable: no pair on one measure collides.
  - shares: čl. 24 st. 3 (≥ ½ full-time teachers; medical ≥ ¼), čl. 50 st. 1 (4 of 7 ≥ FW ⅓; 7 ∈ [7, 11]), čl. 62 st. 4 (≥ 15
    % = FW), čl. 111 st. 4 (≥ 50 % of points in the semester), čl. 20 st. 3 tač. ц (⅓ half-time teachers), čl. 60 st. 3 (½ of
    the board, ⅓ of the senate), čl. 60 st. 5, 63 st. 3–4, 70 st. 8–9 (majorities): no overlapping or holed bands.
  - grades čl. 108 st. 2: 95–100, 85–94, 75–84, 65–74, 54–64, 'мање од 54': complete and disjoint on whole points (a
    fractional total falls between bands; the act does not say points are fractional and leaves grading to the statute,
    čl. 111 st. 13), as mh-167.
  - weekly hours čl. 131 st. 6 [20, 25], consultations čl. 135 st. 6 (≥ 5), exams čl. 109 st. 7 (≤ 1 a day), čl. 111 st. 10 (≤
    2 in April), čl. 111 st. 11 (after 3 failures); calendar čl. 131 st. 1–4, 7 with čl. 111 st. 9–10 and čl. 112 st. 2 checked
    by date (from 1 October, 15 + 2 weeks end about 28 January, a retake two weeks later and ovjera fit before the third
    Monday of February, 15–21 February): satisfiable.
  - ages: čl. 94 (ZOR 65 + 15, 40 years: express clauses), čl. 71 st. 8 (pension conditions), čl. 107 st. 10.
  - periods of supervision: čl. 25 st. 1 (Ministry ≥ once in 3 years) vs čl. 35 st. 3 (self-evaluation ≤ 3 years): different
    addressees. Fines čl. 151–153: ranges for the misdemeanour court. Single provisions otherwise.
- **joint_compliance**: composition rules checked by hand: board čl. 50 st. 1–3, 6 with FW čl. 15 st. 1 (7 = 4 + 2 + 1; the
  student and staff members not senate members); senate čl. 62 st. 1–2, 4 with čl. 54 (rector chairs; ≥ 15 % students from
  each cycle the institution has); council čl. 70 st. 1–2, 5–7 (all teachers, some associates, students; dean and vice-deans
  ex officio, st. 6); commissions čl. 22 st. 7 (5: ≥ 3 from the Agency's list, ≥ 1 Ministry), čl. 26 st. 4 (5: ≥ 3 academics,
  ≥ 1 Ministry), čl. 19 st. 4, čl. 20 st. 3 tač. ц, čl. 76 st. 3–5 (3 or 5, same or higher title, majority same field;
  assistants: 3 docents or above), čl. 81 st. 9 (trial lecture before the commission and students), čl. 113 st. 3–4 (three,
  the examiner excluded); incompatibilities čl. 50 st. 6, 54. All satisfiable together; the ZDK 'sva tri' shape is absent
  (section 3). No tool run.

## 5. Mechanical slips (not findings)

- čl. 19 st. 3 'сагласности из става (1)' (the consent is st. 2's); čl. 19 st. 5 'Елаборат из става (2)' (named in st. 3).
- čl. 23 st. 4 'Уз захтјев из става (2)' (the request is in st. 1, 3); čl. 23 st. 5 'престанка рада … из члана 35.' (čl. 34).
- čl. 29 st. 6 'или поновну акредитацију … у року из става (2)' (st. 2 sets only a new institution's first request).
- čl. 33 st. 3 and čl. 65 st. 2 'податке из члана 20. став (4)' (the minister's rule on the registrar commission; the contents
  are in čl. 19 st. 5).
- čl. 14 st. 6 'осим имовине из става (3)' (st. 3 is the founder's decision on st. 2 property; st. 2 meant).
- čl. 58 st. 3 'у складу са ставом (5)' in an article of four paragraphs (LINT-00110; st. 2 meant); čl. 58 st. 2, 4 and čl. 86
  st. 1 'универзитет' for any institution.
- čl. 60 st. 2 'именован' (elected, čl. 55); čl. 60 st. 3 'ставовима (1) и (2)' (st. 1 lists how a mandate ends).
- čl. 70 st. 3 'вијеће универзитета' (the unit's council); čl. 70 st. 7 'из става (6)' (st. 5, the minimum number).
- čl. 72 st. 8 'ставова (4) и (5)' (st. 2 and 4: dismissal and acting dean).
- čl. 78 st. 1 'рока из члана 77.' (čl. 75); čl. 78 st. 12 'из става овог члана' (no number; st. 10–11).
- čl. 83 st. 3, čl. 84 st. 4 'члана 82. ставови (6), (7), (8) и (9)' (čl. 82 has no paragraphs; čl. 81 st. 6–9; st. 6, the
  mentoring substitution, has no object at a college); čl. 84 st. 4 'наставна звања' in the article on artistic titles.
- čl. 105 st. 2 'члана 107. став (3)' (čl. 106 st. 3); čl. 108 st. 4 'става (1) тачка е)' (st. 2 tač. е).
- čl. 119 st. 8 'Лице из става (7)' (st. 6: st. 7 is the person who met the condition).
- čl. 149 st. 5 'У извјештају из става (2)' (the reports are st. 4's).
- čl. 151 st. 1 tač. б 'сагласности оснивача и Владе Кантона (члан 18. став (1))' (čl. 18 st. 1: the Assembly's consent).
- čl. 154 st. 1 tač. ц 'члана 23. став (8)' (st. 9); tač. д names the Ministry for the regulation čl. 26 st. 13 gives the
  Government; tač. а, б, ф, г, х, и, ј 'Министарство' where the articles say 'министар'.
- čl. 2 tač. хх has no verb and joins full-professor conditions to the term (section 4); čl. 2 лл and čl. 12 st. 2 use two
  nomenclatures of scientific areas.
- Printing (meta.json): 'комиција', 'недостаке', 'драгим', 'секретер', 'намање', 'рецензет', 'научучно', 'иманован', 'их
  више разлога' (čl. 72 st. 3 'једног их више'), 'IV ПОГЛАВЉЕ III'; čl. 107 st. 8 'ставка (6) овог чланка' (Croatian forms).
