# MH-185: Bosansko-podrinjski kanton Goražde, Закон о средњем образовању и одгоју: what was compared, proposed, dropped and left

## 1. Read in full

- `corpus/canton-bosansko-podrinjski/zakon-o-srednjem-obrazovanju-i-odgoju/` (Закон о средњем образовању и одгоју,
  Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25; no consolidated text, the four
  amending laws applied in `articles.jsonl`; 10/11 in force 12 July 2011, 5/16 on 6 May 2016, 9/20 on 1 August 2020, 4/24 on
  8 May 2024, 6/25 on 12 June 2025): all 187 entries (čl. 1–183 with 41a, 108a, 117a, 129a; čl. 70–75 emptied by 5/16),
  read with `show.py articles` in nine pages. Order: scope and definitions (čl. 1–12), then the supervision, penal,
  transitional and final articles (čl. 170–183), then čl. 13–169 in order. `meta.json` read in full: every note (the
  applied edits of each amending law, the 5/16 renumbering of čl. 118, the Cyrillic/Latin lettering of čl. 4 st. 2,
  print slips kept), `repealed` (5/16 čl. 6: division VIII with čl. 70–75 deleted) and the source URLs per issue.
- State framework laws, read in full: Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni
  glasnik BiH 18/03, čl. 1–61) and Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini
  (Službeni glasnik BiH 63/08, čl. 1–25).
- BPK Закон о основном одгоју и образовању (5/16 … 6/25), meeting provisions only (search hits read): čl. 29 st. 3
  (pupils' load), čl. 74 st. 2–3 (fixed-term hiring without competition), čl. 75 st. 5 (unfitness), čl. 76 st. 2–3
  (25 / up to 30 lessons), čl. 77 st. 1–2 (annual leave), čl. 80 st. 1 (pripravnik); a search for suspension
  ('суспенд') found none.
- FBiH Zakon o radu (26/16, 89/18, 23/20, 44/22, 39/24): čl. 1, 32, 47, 96.
- ZDK Zakon o srednjoj školi (9/17) čl. 120–121 (to trace the source of čl. 117a).
- Tool output read: `python3 scripts/corpus/definitions.py <act>` (6 definitions, no circle, no same-scope pair; it
  misses most Cyrillic 'X је …' definitions of čl. 6, so čl. 6 was screened by hand).
- Precedent read: `show.py findings --act` for 18/03 (23) and 63/08 (8); BIH-0559 and BIH-0661 in full; BIH-0018,
  BIH-0096, BIH-0124, BIH-0152, BIH-0370 (fine ranges, penal item vs permission); titles of BIH-0556, BIH-0699–0702,
  every `dead_rule` finding (BIH-0145 … BIH-0677); leads `mh-176-zdk-secondary.md` (template), `mh-184-bpk-education.md`
  (the leads dispositioned below), `mh-167-tk-primary.md` and `mh-158-zp-secondary.md` (minority teaching).

## 2. Proposed candidates (4)

Recorded in `findings/findings.json` by the parent session after rereading each against the articles: C1 = BIH-0729, C2 = BIH-0730, C3 = BIH-0731, C4 = BIH-0732.

Every quote below was copied from `show.py article` output and checked with `scripts/check_findings.py`'s
`check_quotes` against the corpus (with a corrupted-quote negative control). The JSON is in
`$TMPDIR/mh185/secondary.json` (no ids).

### C1. Private schools teaching in a foreign language (BPK čl. 7 st. 8) vs a part of the subjects, with approval (63/08 čl. 8 st. 5)

- **Title**: Teaching in a foreign language: a part of the subjects of a vocational school may be taught in a world
  language, with the approval of the competent ministry (63/08 čl. 8 st. 5) vs BPK lets international and private schools
  teach in a foreign language, the official languages being studied, without approval (čl. 7 st. 8).
- **Kind**: permission_conflict. **Scope**: entity_vs_state. **Severity**: low. Same shape as BIH-0661 (TK čl. 7 st. 7,
  the same words).
- **Norms**:
  1. 63/08 čl. 8 st. 5: "Dio nastavnih predmeta i sadržaja, utvrđenih nastavnim planom i programom, može se, osim na
     jezicima konstitutivnih naroda u BiH, izvoditi i na nekom od svjetskih jezika uz odobrenje nadležnog ministarstva."
  2. BPK čl. 7 st. 8 (10/11): "Изузетно, међународне и приватне школе могу наставу изводити на страном језику уз
     обавезно изучавање језика из става (2) овог члана."
  3. BPK čl. 7 st. 2: "У школи се настава изводи на службеним језицима Босне и Херцеговине: босанском, хрватском и
     српском језику"
  4. 63/08 čl. 2 tač. b: "Institucija srednjeg stručnog obrazovanja i obuke je srednja škola organizirana kao srednja
     tehnička i stručna škola, umjetnička škola, škole posebne namjene i druge vrste škola"
  5. BPK čl. 4 st. 2: "Средња стручна спрема стиче се у средњој школи, јавној или приватној установи која је
     регистрована као: … средња школа за стручно образовање и обуку и то: … средња техничка школа"
  6. 63/08 čl. 24: "Svi zakoni … kantonima u Federaciji BiH … bit će usaglašeni sa odredbama ovog zakona"
- **Witness**: a private four-year technical school in Goražde (a VET school in the act's own list, čl. 4 st. 2 ц) 2),
  and under 63/08 čl. 2 tač. b) teaches every subject in English from September 2027, the three official languages taught
  as subjects, with no approval for teaching in English. BPK allows it; 63/08 allows only a part, and only with approval.
- **Controls**: a school teaching some subjects in English with the Ministry's approval honours both; a private gymnasium
  is outside 63/08.
- **Binding force**: different legal orders, no specialis or posterior between them, no clause yielding; 63/08 binds the
  cantons by čl. 24, čl. 23 st. 2; whether the State could bind them in education is the BIH-0559/BIH-0661 open question.
- **Doubts**: (1) whether 63/08 čl. 8 st. 5 is an exhaustive permission (the BIH-0661 reading). (2) A private school starts
  only after the Ministry consents to 'примјену одговарајућег наставног плана и програма' (čl. 13 st. 9): a consent to a
  curriculum, not an approval of the language; even read as an approval, 63/08 allows only a part. (3) International
  schools are usually general schools; the witness is a technical school. (4) čl. 171 st. 1 tač. 1 (fine for preventing
  use of an official language) does not catch a school that teaches the official languages.

### C2. čl. 117a st. 1 (4/24): mandatory suspension for the offences 'из члана 120. став (1)', which names none

- **Title**: Mandatory suspension of a school worker against whom criminal proceedings are brought 'за дјела из члана
  120. став (1) овог Закона' (čl. 117a st. 1, inserted by 4/24): čl. 120 states teachers' rights and duties and names no
  criminal offence, so the rule applies to nothing.
- **Kind**: dead_rule. **Scope**: amendment. **Severity**: medium.
- **Norms**:
  1. čl. 117a st. 1 (4/24): "Радник школе привремено се суспендује са послова и радних задатака које врши ако је против
     њега покренут кривични поступак за дјела из члана 120. став (1) овог Закона, до окончања кривичног поступка."
  2. čl. 120 (10/11, one paragraph): "Наставници и стручни сарадници имају право и дужност да организују и обављају
     непосредан образовно-одгојни рад, прате, подстичу и помажу развој ученика, стручно се усавршавају и извршавају друге
     задатке утврђене овим Законом и правилима школе."
  3. čl. 117 st. 1: "Неподобно је за рад са дјецом лице које је правоснажном пресудом осуђено на казну затвора за
     кривично дјело против уставног поретка, против живота и тијела"
  4. čl. 117a st. 2: "… ако постоје основи сумње да је учинио кривично дјело из члана 120. став (1) овог Закона или је
     против њега покренут дисциплински поступак за тежу повреду радне дужности"
  5. čl. 144 st. 1: "Ако се покрене поступак против директора за кривична дјела из члана 117. став (1), овог Закона"
- **Defect**: condition 'ако је против њега покренут кривични поступак за дјела из члана 120. став (1) овог Закона';
  čl. 120 names no offence, so no proceedings are ever 'for the offences of čl. 120 st. (1)'.
- **Witness of the defect**: a teacher indicted in 2025 for a sexual offence against a pupil (čl. 117 st. 1 'против сполне
  слободе и морала'): st. 1 does not oblige the director to suspend him; no case can meet it.
- **Source of the slip**: čl. 117a reproduces, sentence for sentence, čl. 121 of the ZDK Zakon o srednjoj školi (9/17),
  whose čl. 120 st. 1 is the unfitness article; BPK's unfitness article is čl. 117 st. 1, which the act cites correctly
  in čl. 136 item а) and čl. 144 st. 1.
- **Controls**: čl. 144 st. 1 (director) applies to its cases; with 'члана 117.' the witness would be suspended. st. 2 lives
  through its disciplinary branch (so only st. 1 is recorded; its first branch is empty in the same way).
- **Doubts**: a court may correct the reference to čl. 117 st. 1 (as for the certified BIH-0407, BIH-0441, BIH-0625, the
  finding records the text as written); čl. 120 has no numbered paragraph, '(1)' read either way gives the same result.
- **Why not mechanical**: the reference is a wrong cross-reference, but it makes the rule's only condition impossible (the
  exception the parent's brief and the dead-rule precedents allow).

### C3. čl. 171 st. 1 tač. 17: offence 'поступи супротно одредби члана 70. став 2.', deleted by 5/16

- **Title**: Offence of a school that 'поступи супротно одредби члана 70. став 2.' (čl. 171 st. 1 tač. 17, st. 2): since
  5/16 deleted čl. 70 with the whole division on adult vocational education, no conduct can be contrary to it.
- **Kind**: dead_rule. **Scope**: amendment. **Severity**: low.
- **Norms**: čl. 171 st. 1 tač. 17 (10/11): "Новчаном казном од 1.000 до 4.000 КМ казниће се за прекршај школа, ако: …
  поступи супротно одредби члана 70. став 2."; čl. 171 st. 2: "За прекршај из претходног става казниће се и одговорно
  лице у школи новчаном казном од 300,00 до 1.200,00 КМ."
- **Defect**: 5/16 čl. 6 ('Дио VIII. … са члановима 70,71, 72, 73, 74. и 75. се брише', meta.json `repealed`) left čl. 70
  without text and did not touch čl. 171; no conduct is contrary to a deleted paragraph. Pattern of the certified
  BIH-0545/0546 ('Briše se') and BIH-0625. The linter has the reference as LINT-00109 (MH-184).
- **Witness**: a school that runs an adult retraining course in 2026 without the board's programme and the Ministry's
  consent (now under čl. 5 st. 2–6) is not 'contrary to čl. 70 st. 2'; nor is any other conduct.
- **Doubts**: the deleted text is not in corpus (čl. 70 is kept emptied); the defect rests only on the deletion. Practical
  effect small.
- **Why the other penal references are not proposed**: tač. 16, 21 and 7 describe the conduct in their own words and only
  the bracketed reference is wrong (section 5); tač. 11, 19, 23 ('поступи супротно одредби члана 50. став 5. / 114. / 124.
  став (1)') cite live provisions a school can breach.

### C4. Entrance examination: excellent pupils exempt (čl. 77 st. 9) vs art and religious schools enrol only those who pass it (čl. 78 st. 1)

- **Title**: Entrance examination for an art school: pupils with excellent success in every subject of the last primary
  grades and exemplary behaviour are exempt from it (čl. 77 st. 9, with st. 8) vs pupils may enrol in a secondary art or
  religious school only if they pass it (čl. 78 st. 1).
- **Kind**: permission_conflict. **Scope**: intra_act. **Severity**: low.
- **Norms** (all 10/11, never amended):
  1. čl. 77 st. 9: "Од полагања пријемног испита ослобађају се ученици који су имали одличан успјех из свих предмета, од
     петог до осмог разреда осмогодишње основне школе, односно од седмог до деветог разреда деветогодишње основне школе,
     те примјерно владање"
  2. čl. 78 st. 1: "У средњу умјетничку и средњу вјерску школу могу се уписати ученици који су са успјехом завршили редовно
     основно образовање и одгој и ако положе пријемни испит."
  3. čl. 77 st. 8: "Ученици који конкуришу у гимназије, техничке и сродне школе и умјетничке школе у првом конкурсном року
     полажу пријемни испит, који није елиминаторан (осим стручног дијела испита – практичног рада у умјетничким школама и
     теста физичке способности у гимназији за спортско изборно подручје)"
- **Witness**: a pupil finishing the nine-year school in June 2027 with 5 in every subject of grades 7–9 and exemplary
  behaviour applies in the first round to a secondary music school and, exempt, does not sit the examination. čl. 77
  st. 9 lets the school enrol him without it; čl. 78 st. 1 allows enrolment only to a pupil who passed it.
- **Priority**: one act, one date (10/11); the scopes cross (čl. 78: every applicant to an art or religious school; čl. 77
  st. 9: excellent applicants to any school with an examination, art schools included by st. 8), so neither is the special
  rule of the other; no clause decides.
- **Controls**: an applicant with one 4 in grade 8 sits and must pass; an excellent applicant to a gymnasium is exempt and
  čl. 78 does not reach him.
- **Doubts**: (1) decisive reading: st. 9 may release only from the non-eliminatory examination whose results enter the
  points, leaving the eliminatory practical part of the art school, and čl. 78 may mean a pass of that part; then nothing
  collides. Against it: st. 9 says 'Од полагања пријемног испита' without limit, and st. 8 calls the practical work a part
  ('стручног дијела испита') of that examination. (2) The collision is the school's, not the pupil's (he may sit
  voluntarily). (3) Religious schools are not listed in st. 8, so whether st. 9 reaches their examination is less clear;
  the witness is an art school. (4) The Ministry's regulations (čl. 77 st. 11, čl. 78 st. 2) are not in corpus.

## 3. Dropped on reading

### Leads of `mh-184-bpk-education.md`, section "Закон о средњем образовању и одгоју", each dispositioned

| Lead | Disposition | Reason |
|---|---|---|
| čl. 117a st. 1–2 (4/24) cites 'члана 120. став (1)' for the offences | **C2** (st. 1) | The reference empties the only condition of st. 1; st. 2 keeps its disciplinary branch (not dead as a whole). |
| čl. 118 st. 7 'тачке (5)' (contract now in st. 6); čl. 118 st. 4 'Изузетно од става (3)' (the 25 lessons are in st. 2) | mechanical | The meant provisions are plain (st. 6; st. 2). Neither empties a rule: st. 7's contract and st. 4's exception still have cases. |
| čl. 171 st. 1 tač. 21 cites čl. 122 st. 1 (programme and mentor now in st. 2) | mechanical | The item describes the conduct in its own words ('не утврди програм … и не именује ментора приправнику'); čl. 122 st. 2 carries the duty. |
| čl. 171 st. 1 tač. 16 cites '66. став 3.' (contracts now in čl. 66 st. 5 as replaced by 4/24) | mechanical | Conduct described in words ('не потпише уговор за извођење практичне наставе'); the duty is in čl. 66 st. 5 item б). |
| čl. 171 st. 1 tač. 7 cites čl. 33 st. 1 (ban in st. 2) | mechanical | Conduct described in words ('врши дискриминацију дјеце …'). |
| čl. 181 st. 2 lists the deleted čl. 70 among bylaws to adopt | mechanical (spent) | A one-year term from 12 July 2011 that ran out in 2012, while čl. 70 still existed; nothing is owed now. |
| LINT-00109 (čl. 171 → 'члана 70. став 2.') | **C3** | Unlike the other bracketed slips, tač. 17 defines the offence only by the deleted provision. |
| čl. 171 st. 1 tač. 19 (any breach of čl. 114, 1 000–4 000 KM; responsible person 300–1 200) vs čl. 172 st. 1 tač. 6 (hiring contrary to čl. 114, 500–2 000 KM; 200–800) | dropped | Every case of tač. 6 is a case of tač. 19 (strictly narrower), so specialis settles it (as BIH-0265; BIH-0096 was certified only because the scopes crossed); the ranges also overlap (1 000–2 000 KM; 300–800 KM), so one fine honours both (BIH-0370). Concurrence is for the general misdemeanour law. |
| čl. 171 st. 1 tač. 20 (fine if a teacher 'има више од 25 наставних часова', '(члан 118. став 2.)') vs čl. 118 st. 4 (director may set up to 30 for at most one half-year with the Ministry's prior consent) | dropped (closest miss within the act) | Literally the fine reaches a load st. 4 permits (a permission against a prohibition). But st. 4's case (26–30 hours, justified reasons, one half-year, consent) lies strictly inside tač. 20's (more than 25), and st. 4 is an express exception ('Изузетно'), so specialis settles it in favour of st. 4; and tač. 20 cites st. 2, which st. 4 qualifies. This differs from BIH-0124 (certified), where the penalty's and the permission's conditions crossed. The wrong 'од става (3)' does not change which rule st. 4 qualifies (only st. 2 sets 25). |
| čl. 137 st. 3 (Government's prior consent for every director) vs st. 4 (for directors of schools the Assembly founded) | dropped | St. 4 restates the consent for Assembly schools and exempts nobody; st. 3 can be met for every school (also st. 5). Odd for private schools, not a collision; 18/03 čl. 52 st. 1 / 63/08 čl. 17 st. 1 concern public schools and are met (the board appoints; consent is procedure, BIH-0553 only where the minister appoints). |
| čl. 41 st. 1 (5/16: specific contents at most 20 %) vs st. 4 (religious schools 'већи од 25% … али не већи од 35%') | dropped | A hole in the permission, not a collision: for a religious school 20–25 % is forbidden by st. 1 and not permitted by st. 4; above 25 % up to 35 % st. 4 is the express exception ('Изузетно'). Both always honoured (e.g. 20 % or 30 %). An odd result of 5/16 changing only st. 1 (threshold_grid, section 4). |
| čl. 44 st. 2–4 vs čl. 49 st. 1–2 | dropped | čl. 49 st. 2 lets the school calendar (Ministry, čl. 43 st. 5) regulate the end of the half-year and the holiday, which it can do within čl. 44 st. 2–3; departures by the minister (čl. 44 st. 4) or the Ministry (čl. 49 st. 1) are express exceptions by the same authority. No conduct excluded. |
| čl. 77 st. 8–9 vs čl. 78 st. 1 | **C4** | See section 2. |
| čl. 80 st. 3 vs čl. 81 st. 2 (consent only in čl. 81) | dropped | čl. 80 st. 3 does not exclude consent; obtaining the pupil's and parent's consent honours both; čl. 81 is the article on redirection. |
| čl. 88 st. 3 vs čl. 90 st. 3 | dropped | Two bodies may both establish results (teachers' council after each half-year; class or teachers' council for success); no conduct excluded. |
| čl. 26 st. 5 vs st. 6 (closure of schools the Assembly founded) | dropped | St. 6 is the special rule for Assembly-founded schools (temporary interruption until the Assembly decides), strictly narrower than st. 5 ('оснивач'); specialis. |
| čl. 4 st. 2 lettering а), б), ц), в), г), д) | mechanical | Kept as printed (meta.json). |
| čl. 65 st. 6 'ставова (1) и (5)'; čl. 129a st. 2 'Завода' undefined | mechanical | Titles in st. 1 and 5 (craft master titles under st. 5's law): readable; 'Завод' is plainly the Pedagoški zavod (čl. 6 st. 10, čl. 41 st. 3). |

### Other pairs and defects considered

Within the act:
- **Board composition of a mixed school or school centre** (closest miss as joint compliance): čl. 132 st. 2 fixes 2 staff +
  parent + founder + local member for gymnasiums, technical, religious and art schools; st. 3 1 staff + parent + founder +
  local + labour market for vocational schools; a mixed secondary school (čl. 4 st. 2 ц) 4), čl. 57 ж), čl. 62) or a
  centre (čl. 4 st. 2 д)) is named in neither. Both cannot apply to one five-member board, but the collision needs the
  mixed school to be at once a 'техничка' and a 'стручна' school, which the act treats as a type of its own; read as named
  in neither, the founder appoints the five members (st. 1, 5), a decision, not a gap. Not proposed.
- čl. 80 st. 2 (no second repeat) vs čl. 91 st. 3, 5 ('упућује се да понови разред'): specialis; a pupil who has used his
  repeat loses the right to regular education (čl. 79 st. 1 б)), as ZDK.
- čl. 175 st. 5 (čl. 79 в), г), 80, 82 do not apply to compulsory I/II-degree pupils) vs čl. 101 st. 2 е) (expulsion):
  express special rule; the Ministry's rulebook settles the consequences.
- čl. 101 st. 4 (teachers' council imposes three measures) vs čl. 151 е) (class council 'изриче … педагошке мјере'):
  specialis by measure; reprimands carry their body in their names.
- čl. 114 st. 1 (board's competition for all employees) vs čl. 134 а), čl. 140 д) (board selects teachers, director
  'прима у радни однос остале запосленике'): different steps; čl. 118 st. 6–7 (contract on lessons) is not employment.
- čl. 134 л) (board decides 'висини средстава на име уписнине и одштете') vs čl. 77 st. 7 ('Редовно средњошколско
  образовање у јавним установама је бесплатно') and 18/03 čl. 17 st. 2: the board's power has cases outside regular
  pupils in public schools (part-time pupils who bear costs, čl. 80 st. 4; adults, čl. 5 st. 6; private schools); a
  competence, not a permission to charge regular pupils (as mh-146, mh-176).
- čl. 8 st. 1 ('биће осигурана настава матерњег језика') vs st. 3 (forms 'уколико се за ту наставу пријави најмање десет
  ученика'): st. 3 is a conditioned 'може', with the fallback 'за више школа или за ниво Кантона'; a contrario ban below ten
  is not clear, so st. 1 can be honoured.
- čl. 121 st. 2–4 (one year to pass the exam; nine months; three more months): compatible periods.
- čl. 6 st. 1 vs st. 5 (two definitions of 'школа' in čl. 6): both satisfied by any institution of secondary education
  (st. 1's list of types is a classification, st. 5 adds special-purpose, mixed and 'друге врсте'); no definition defect.

Against the state framework laws:
- **63/08 čl. 11 st. 2 vs čl. 98 st. 3 (technical, art, religious schools: excellent pupils exempt 'Од полагања матуре,
  осим одбране матурског рада')** (closest miss against the State; BIH-0559/BIH-0700 shape): the exempt pupil still
  defends the matura paper, which the provision itself treats as part of the matura ('осим'). BIH-0559 was certified on the
  reading that the exempted pupil takes no part of the exam, and its module proves no collision where he takes the exam in
  part (`no_collision_partOfExam`); with 63/08 čl. 11 st. 3 leaving the rules of examination to the authorities, the BPK
  text falls on the no-collision side. čl. 97 st. 4 (gymnasium) is outside 63/08; čl. 99 (final exam of III-degree
  vocational schools) has no exemption.
- 63/08 čl. 18 st. 1 (every VET school forms an advisory council) vs čl. 146 st. 1 ('Стручна школа формира'): BPK imposes
  the duty on fewer schools but forbids none; a technical or art school can form one. No collision.
- 63/08 čl. 16 st. 2 / 18/03 čl. 51 st. 3 vs čl. 132 st. 2–3: pools, not seats (BIH-0353), equal representation met
  (BIH-0259/0260). 18/03 čl. 51 st. 4 (1991 census) vs čl. 132 st. 4 ('у највећој могућој мјери'): both soft.
- 18/03 čl. 53 st. 3 f) (parents' council 'kandiduje i bira') vs čl. 132 st. 5–6, čl. 147 st. 4 ('предлаже чланове'):
  appointment on the council's proposal is procedure left to law (mh-146, mh-167, mh-176).
- 63/08 čl. 9 st. 2 (school-made part at most 30 %) vs čl. 41 st. 4 (religious schools up to 35 % 'у односу на утврђени
  наставни план и програм'): needs a religious school to be a VET institution and the ratio to be of the whole; both
  doubtful (as TK MH-167, ZDK MH-176). 63/08 čl. 9 st. 3 vs čl. 41 st. 3: other proposers added, the teachers' council
  decides with the Ministry's consent; cumulative.
- 18/03 čl. 12 st. 5 vs čl. 77 st. 1 (not older than 18): an age rule for all applicants (mh-158, mh-167, mh-176).
- 18/03 čl. 13 st. 2–4 vs čl. 64 st. 2–3, čl. 95 st. 2: copied; difference exams by 15 April (BIH-0354 rejected).
- 18/03 čl. 7 st. 1 vs čl. 8 st. 7 (minority school wholly in the minority language): the framework's minority provisions
  support the canton (as ZDK).
- 18/03 čl. 19 st. 2 vs čl. 68 st. 2; čl. 9 vs čl. 9; čl. 31 vs čl. 13 st. 9–10; čl. 23–26 vs čl. 29–30; čl. 40 vs čl. 37
  st. 1; 63/08 čl. 5 st. 2 vs čl. 28 (nine members including employers, unions, Ministry); 63/08 čl. 21 st. 1–2 vs čl. 5
  st. 5–7 (fee set by the board with consent; čl. 5 st. 7 frees minors in compulsory programmes, not adults); 63/08 čl. 4
  st. 2 vs čl. 66 st. 5: copied or compatible.

Against the BPK primary law and FBiH Zakon o radu:
- Primary čl. 74 st. 2 (fixed-term hiring without competition) vs secondary čl. 114 st. 1 (all by competition): each law
  governs its own schools; a divergence. Primary čl. 76 st. 2–3, čl. 77, čl. 80 st. 1 and čl. 75 st. 5 match secondary
  čl. 118 st. 2, 4, čl. 119, čl. 121 st. 1 and čl. 117; no pair.
- ZOR čl. 47 st. 1 (20 to 30 working days) vs čl. 119 st. 1 ('у вријеме љетног распуста ученика који траје најмање 30
  радних дана'): whether 'најмање 30' is the holiday or the leave, 30 days meets both; ZOR yields to other laws (čl. 1) and
  allows more by collective agreement.
- ZOR čl. 32 st. 3–5 (internship at most a year 'ako zakonom nije drugačije određeno', 70 % or more by agreement) vs čl. 121
  st. 3–6 (nine or twelve months, 80 %): within or above ZOR's floor.
- ZOR čl. 96 (dismissal with notice) vs čl. 117 st. 2 (dismissal of an unfit worker without notice): special law; ZOR čl. 1.

## 4. Per technique

- **dead_rule**: every article read for conditions joined by 'и' that cannot hold together and for references that empty
  a rule. Found: čl. 117a st. 1 (C2) and čl. 171 st. 1 tač. 17 (C3). Checked and live: čl. 110 st. 3 (items а) 'и' б) are
  two categories of teacher; even read as cumulative a person with a pre-Bologna VII degree and a Bologna cycle exists),
  čl. 135 st. 2 (director's six cumulative conditions), čl. 159, čl. 160 st. 1, čl. 65 st. 2, čl. 81 st. 1, čl. 97 st. 4,
  čl. 98 st. 3, čl. 77 st. 9 (all satisfiable); čl. 117a st. 2 (disciplinary branch live); čl. 171 st. 1 tač. 11, 19, 23
  (cite live provisions); tač. 7, 16, 21 (conduct in words, section 5).
- **impossible_duty**: the deadlines read: čl. 26 st. 3–7, čl. 43 st. 5, čl. 47 st. 2, čl. 48 st. 4, čl. 50 st. 3–4 (30.09,
  10.10, consent of the Zavod: contingent, not impossible), čl. 58 st. 4–5 (4/24), čl. 64 st. 3, čl. 66 st. 8 and čl. 108a
  st. 5 (4/24, 'у року од 90 дана' with no anchor: read from the amending law's entry into force, 8 May 2024, meetable),
  čl. 82 st. 2, čl. 84 st. 1–3, čl. 89, čl. 91 st. 2, 4, čl. 101 st. 5, čl. 116 st. 1, čl. 119 st. 2, čl. 121 st. 2–4,
  čl. 133 st. 4, čl. 139 st. 3, čl. 144 st. 3, čl. 174, čl. 175 st. 2, čl. 180, čl. 181. BIH-0556 pattern: no amending law
  (5/16, 9/20, 4/24, 6/25) inserted a term counted from the entry into force 'овог Закона'; the only such terms (čl. 174,
  180 st. 1, 181 st. 2) are 10/11's own and were meetable when written (spent since 2012). čl. 181 st. 2 lists articles
  later replaced (66, 108 by 4/24; 122 by 5/16); their new bylaws carry their own terms (čl. 66 st. 8: 90 days) or none, so
  the 2011 term does not reach them. čl. 181 st. 1, 3 ('до почетка школске године', 12 July → 1 September 2011): short but
  possible. None found.
- **definition_defect**: `definitions.py` (6 definitions, nothing paired) and by hand čl. 6 st. 1–12: 'школа' (st. 1 and
  st. 5, satisfiable together, section 3), 'приправник' (čl. 6 st. 9 = čl. 121 st. 1 word for word but 'самосталан' /
  'самостални'; čl. 121 st. 2 is a subset: first employment in a school), 'Министарство' (čl. 5 st. 5 and čl. 6 st. 10, the
  same body), 'Педагошки завод' (čl. 6 st. 10, čl. 41 st. 3), 'полазник' (čl. 6 st. 8 'у установи за образовање
  одраслих', used also for schools in čl. 65, 69 st. 3, 96: one definition, wider use, no defect), 'Kurikulum' (čl. 41a,
  6/25). No circle. None found.
- **gap**: express domain čl. 1 st. 1 ('… начин именовања и надлежност органа средње школе, статус наставника …, статус
  ученика … образовање одраслих …'). Searched: a pupil with three or more failing grades (čl. 91 covers one or two; čl. 92
  and čl. 80 st. 1: grade not completed, right to repeat), the board of a mixed school (the founder decides, čl. 132 st. 5),
  the completion exam of a four-year vocational-school pupil (čl. 99 covers III degree; čl. 92 and čl. 95 st. 1 leave it to
  the curriculum), dismissal of a private school's director (čl. 142 covers public schools; general acts and čl. 27), the
  acting director after six months (a new appointment, čl. 139), adult education after 5/16 deleted division VIII (čl. 5
  st. 2–6, čl. 65, čl. 128 st. 2 ж)–и) still govern adult programmes in schools; whether the canton has an adult-education
  law could not be checked, none is in corpus, so no gap is claimed). None found.
- **temporal_scope**: one law with four amending laws applied (meta.json; amendment check to 15/26). Versions: 10/11 (in
  force 12 July 2011, repealed 5/04, čl. 182), 5/16 (6 May 2016), 9/20 (1 August 2020), 4/24 (8 May 2024), 6/25 (12 June 2025,
  applied from 2025/2026). C2 exists from 8 May 2024 (4/24), C3 from 6 May 2016 (5/16 deleted čl. 70); C1 and C4 from 12 July
  2011. Spent: čl. 174, 175 st. 2, 176–181. Against 18/03 (2003) and 63/08 (2008) posterior does not cross legal orders.
- **finite_case**: closed lists read: school types (čl. 4 st. 2, čl. 6 st. 1, 5, čl. 57 st. 1), types to board composition
  (čl. 132 st. 2–3: mixed school and centre unassigned, section 3), types to completion exam (čl. 97 gymnasium, čl. 98
  technical/art/religious, čl. 99 III-degree vocational: no type mapped to two exams; IV-degree vocational unassigned, left
  to the curriculum), types to entrance exam (čl. 77 st. 8, 10, čl. 78 st. 1: art schools mapped by both, C4; vocational
  schools no exam, consistent), loss of status (čl. 79 st. 1), pedagogical measures and serious breaches (čl. 101 st. 2–3),
  bars to directorship (čl. 136), grounds of dismissal (čl. 142 st. 1) with čl. 143 st. 1 'б) до ј)', board's and
  director's powers (čl. 134, 140), fine items (čl. 171–173) item by item against the articles they cite (C3; section 5).
  One finite-case candidate (C4).
- **threshold_grid**: groups where two provisions sort one measure:
  (1) **specific contents**: čl. 41 st. 1 'не може бити већи од 20%' and st. 4 'већи од 25% … али не већи од 35%'
  (religious schools): a hole (20, 25] in the exception, filled by st. 1's ban; no overlap; 63/08 čl. 9 st. 2 '30%' measures
  another base (section 3).
  (2) **teachers' direct-work hours**: čl. 118 st. 2 '25 часова', st. 4 'до 30 часова … не дужем од једног полугодишта',
  čl. 171 st. 1 tač. 20 'више од 25': st. 4's band (25, 30] inside tač. 20's band, settled by specialis (section 3); daily
  cap st. 5 'не може бити дуже од 6 часова' × 5 days = 30, so st. 4's maximum is reachable.
  (3) **pupils' load**: čl. 46 '35 часова седмично … 7 часова', čl. 172 st. 1 tač. 1 'више од седам … више од 35': same bounds.
  (4) **failing grades**: čl. 91 st. 1 'једну или двије' (re-sit), st. 2 'једну' (final grade, early re-sit, express
  exception), st. 4 'из једног предмета' (conditional enrolment); three or more: čl. 92, 80 st. 1. Contiguous, no overlap.
  (5) **average grade**: čl. 90 st. 2 'најмање 4,50 / 3,50 / 2,50 / 2,00': floors only, read as the highest band reached
  (as TK, ZDK).
  (6) **teaching weeks**: čl. 43 st. 2–3 (185 = 37 × 5, 175 = 35 × 5; final grade 160 = 32 × 5, 150 = 30 × 5) with čl. 44
  st. 1–3 (start 1 September, half-year to 31 December, four weeks' winter holiday): fits before 31 August.
  (7) **age**: čl. 77 st. 1 'није старије од 18 година у моменту уписа', čl. 6 st. 8 'старије од 18 година' (полазник), čl. 175
  st. 1 'до навршене … 18. године': the definition of полазник bars nobody from regular enrolment; no two outcomes.
  (8) **fine ranges**: čl. 171 st. 1 / 172 st. 1 (1 000–4 000 / 500–2 000 KM), st. 2 (300–1 200 / 200–800 KM), čl. 173
  (200–1 000 KM): one overlap of conduct (tač. 19 / tač. 6, section 3).
  (9) **terms of office**: čl. 132 st. 8–9, čl. 137 st. 6–7, čl. 145 st. 5–6 (four years, twice in a row), čl. 160 st. 4
  (no limit for a home's director), čl. 133 st. 4 (three months), čl. 139 st. 3, 144 st. 3 (six months): consistent.
  (10) **pripravnik**: čl. 121 st. 2 'дуже од годину дана', st. 3 'девет мјесеци', st. 4 'до три мјесеца', st. 5 'дванаест
  мјесеци', st. 6 '80%', ZOR čl. 32 st. 3–4 (a year, 70 %): consistent (section 3).
  Single thresholds: čl. 8 st. 3 (ten pupils), čl. 53 st. 2 (30 pupils), čl. 11 (three months), čl. 45 (45/60/40 minutes),
  čl. 65 st. 2 (two years), st. 4 (¼), čl. 66 st. 7 (15/25/30 %), čl. 84 st. 5 (15 %), čl. 96 st. 2 (one third), čl. 101
  st. 3 ј) (30 hours), čl. 123 st. 1 (two years / one year), čl. 129a st. 2, čl. 135 в) and čl. 160 st. 1 (five years),
  čl. 144 st. 1 (five years' prison), čl. 175 st. 4 (4 km). No schedule was run.
- **joint_compliance**: composition rules read: čl. 132 st. 1–4, 7, 10 (five members, 2+1+1+1 or 1+1+1+1+1, national
  structure 'у највећој могућој мјери', gender 'водити рачуна', exclusions), čl. 28 st. 2–3 (tripartite council: 3 + 2 + 1 +
  1 + 1 + 1 = 9, as st. 2 says), čl. 146 st. 1 (five labour-market members), čl. 147 st. 2, 5 and čl. 148 st. 2–3 (one per
  class; structure 'у највећој мјери'), čl. 149 (councils' membership), čl. 155 st. 2–3 (home's board under the same rules),
  with 18/03 čl. 51, 53 and 63/08 čl. 5, 16, 18. All can be met together; the mixed-school case is the closest miss
  (section 3). No tool was run.

## 5. Mechanical slips (not findings)

- čl. 118 st. 4 'Изузетно од става (3)' (st. 2 sets the 25 lessons); čl. 118 st. 7 'тачке (5)' (the contract is in st. 6
  since 5/16).
- čl. 171 st. 1 tač. 16 '(66. став 3.)' (čl. 66 st. 5 since 4/24; 'члан' missing, 'лицим'); tač. 21 '(члан 122. став 1.)'
  (st. 2 since 5/16); tač. 7 '(члан 33. став 1.)' (st. 2); tač. 11 and 17 end in a stray ')'.
- čl. 181 st. 2 lists the deleted čl. 70; čl. 181 numbers its last paragraph '(5)' after (3).
- čl. 4 st. 2 lettering а), б), ц), в), г), д) (5/16 relabelled in the Latin order); čl. 18 st. 3, čl. 38 use ц) in a
  Cyrillic list; čl. 128 st. 2 a Latin 'j)'.
- čl. 26 st. 1 lead-in printed as item а); čl. 26 st. 5 'става 4.'; čl. 145 numbers two paragraphs (5); čl. 62 '1)' '2 )';
  čl. 57 st. 1 items з)/и) split inside 'пол-ицијска'.
- čl. 65 st. 6 'ставова (1) и (5)'; čl. 129a st. 2 'Завода' (Pedagoški zavod) and no title.
- čl. 25 st. 4 'дуго правно' (друго); čl. 6 st. 4 'усавршавња', 'образовње'; čl. 6 st. 5 'образоваја', 'средње вјерска';
  čl. 33 st. 2 'сатусу'; čl. 68 st. 4 'Билжи'; čl. 171–173 heading 'одребе'; čl. 5 st. 7 'Овог Закона'.
- čl. 168–169 (ethics code, house rules) under the heading 'XIX. ФИНАНСИРАЊЕ'; čl. 41a printed in Croatian, Latin (6/25).
- čl. 117a st. 1–2 'члана 120. став (1)' is a wrong reference too, but it empties the rule of st. 1 and is proposed (C2);
  čl. 171 st. 1 tač. 17 likewise (C3, LINT-00109).

## 6. Coverage

Every entry of the act was read in full (187 of 187). Both framework laws were read in full (61 and 25 articles). The BPK
primary law and FBiH Zakon o radu were read at the meeting provisions listed in section 1 only; ZDK Zakon o srednjoj školi
čl. 120–121 only. Not read and not cited: the 10/11 text of the articles later replaced or deleted (not in corpus; C3 rests
only on the deletion), the Ministry's rulebooks (entrance exam, matura, disciplinary rulebook, practical teaching), the
FBiH misdemeanour law, a BPK adult-education law (none in corpus). Ambiguous provisions, noted where they matter:
63/08 čl. 8 st. 5 as an exhaustive permission (C1), čl. 77 st. 9 'Од полагања пријемног испита' against the eliminatory
practical part (C4), čl. 98 st. 3 'осим одбране матурског рада' (dropped), čl. 119 st. 1 'који траје најмање 30 радних
дана', čl. 8 st. 3 'уколико … најмање десет ученика'.
