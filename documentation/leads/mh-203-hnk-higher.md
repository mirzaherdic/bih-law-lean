# MH-203: Hercegovačko-neretvanski kanton, education candidate search (Zakon o visokom obrazovanju 4/12)

Scope: the only education act of the canton in `corpus/`, the Zakon o visokom obrazovanju u Hercegovačko-neretvanskom
kantonu (Službene novine HNK 4/12, the original, never amended; in force on the eighth day after publication on
13 April 2012, so from 21 April 2012, čl. 141;
`corpus/canton-hercegovacko-neretvanski/zakon-o-visokom-obrazovanju-u-hercegovacko-neretvanskom-kantonu`). The primary
and secondary school laws are not in `corpus/` (MH-778, MH-779); the adult-education, preschool, recognition and
inspection laws are filed as MH-780. No FBiH framework law on higher education exists in `corpus/` or was found by
earlier canton stages (MH-193, MH-175), so none is filed. The state law that binds the canton is the Okvirni zakon o
visokom obrazovanju u BiH (59/07, 59/09, `corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini`;
"FW" below), which binds by its own terms (čl. 63 st. 1) and leaves what it does not regulate to the cantons (čl. 63
st. 2). The HNK act names no framework law. The FBiH Zakon o radu applies to employment unless the act says otherwise
(čl. 79), and was not needed for any pair below.

Read: all 141 articles of the act, in order, the subject and scope articles (čl. 1, 2, 9, 136) and the transitional and
final articles (čl. 128–141) first (the act has no article of definitions; its definitions are inline: čl. 9 st. 2–3,
21 st. 5, 26 st. 1, 34 st. 2, 56, 67 st. 1, 105 st. 2, 107 st. 1, 114 st. 2–3, 121 st. 1); all 66 articles of FW; the
leads of MH-202 (`documentation/leads/mh-202-hnk-education.md`), each dispositioned in section 2; the earlier canton
findings and leads of the same shapes (BIH-0267, 0268, 0269, 0327, 0328, 0344, 0365, 0540, 0553, 0563, 0664, 0667, 0705,
0738; `mh-167-tk-higher.md`, `mh-176-zdk-higher.md`, `mh-185-bpk-higher.md`, `mh-194-sbk-higher.md`) so that the same
pair is decided the same way here.

Tools run: `python3 scripts/corpus/definitions.py <act>` (6 definitions found, no circle, no same-scope pair);
`python3 scripts/bulk/reading_leads.py --text <act>` (domain čl. 1, temporal čl. 113, 128–141, event deadlines čl. 128,
129, 130, 131, 134, 138); `python3 scripts/bulk/triage.py <act>` (four groups, none eligible: čl. 44/count, čl. 53/percent,
čl. 77/period, čl. 112/percent, each "one provision … nothing in the act to compare on a grid"; finite leads čl. 86 st. 1
tač. a, čl. 89 st. 2; composition čl. 44 st. 1, čl. 53 st. 3).

## 1. Recorded (4 candidates)

| Id | Pair | Kind, scope |
|---|---|---|
| BIH-0773 | čl. 103 st. 3 ('te izuzetno i drugi studiji o čemu odlučuje visokoškolska ustanova' exempted from the cycle structure of st. 1) vs FW čl. 5 st. 1, 3 (only the medical-group first cycle is exempted) | permission_conflict, entity_vs_state |
| BIH-0774 | čl. 18 st. 1–2 (the Government adopts the Standards and norms) vs čl. 129 st. 1 tač. b (the Ministry adopts regulations on 'kriterijima, standardima i normativima (član 18. ovog Zakona)') | duty_conflict, intra_act |
| BIH-0775 | čl. 45 st. 2 with čl. 44 st. 2 (the founder may dismiss any board member before the end of the term) vs FW čl. 15 st. 1–2 (the senate appoints and dismisses the members it appoints) | permission_conflict, entity_vs_state |
| BIH-0776 | čl. 49 st. 3 (annul an unlawful decision, no time limit; notify 'u roku od sedam (7) dana od dana donošenja odluke'): read from the annulled decision, impossible for a late annulment | impossible_duty, intra_act |

Notes on each (the findings carry the full witness, priority and doubts):

- **BIH-0773.** The rest of čl. 103 copies FW čl. 5 (first cycle three to four years, 180 or 240 ECTS; second 60 or 120 ECTS
  summing to 300, satisfiable as 180+120 or 240+60; third 180 ECTS, summing to 480; a semester 30 ECTS); the medical
  exception '360' lies within FW's 'do 360' (as mh-194 and mh-176 read it). Only the added clause departs. Witness: a
  five-year 300-ECTS first cycle in law.
- **BIH-0774.** The certified BIH-0267 shape (a transitional item that cites the article naming the other body). Every other
  item of čl. 129 st. 1 cites an article naming the Ministry (čl. 15 st. 5, 27 st. 5, 33 st. 4, 34 st. 4, 38 st. 2, 104
  st. 1); tač. b alone cites an article naming the Government. Not the ZDK pair mh-176 dropped (two different instruments,
  'standardi i normativi za obavljanje djelatnosti' of the Government and 'kriteriji i standardi za osnivanje' of the
  Ministry): here the same three words and the same article.
- **BIH-0775.** BIH-0365 (rejected) reads FW čl. 15 st. 2 as governing the members the senate appoints; BIH-0269 (rejected)
  reads 'konačno imenovanje' as the confirming act, so čl. 45 st. 1 is no clash and is cited only for context. The founder's
  power to dismiss has no such reading: 'može razriješiti člana upravnog odbora', any member, on grounds a–d and g that need
  no senate request.
- **BIH-0776.** The MH-202 lead ('čl. 49 st. 3: the seven days run od dana donošenja odluke — the annulled decision or the
  annulment'). Recorded on the reading the words give (the nearest 'odluke' is the annulled one); the other reading makes
  the duty meetable, and the finding says so.

## 2. The MH-202 leads, each dispositioned

- **čl. 128 st. 3** ('ukoliko to nije u suprotnosti s odredbama člana 78.'): čl. 78 is the teachers' retirement, which ends
  employment (st. 1); read as "unless the officer meets the conditions for retirement", which the mandate rules also say
  (čl. 51 st. 1 tač. b). A loose cross-reference whose target exists and fits on that reading: mechanical at most, never
  listed in the record. Not a dead rule: the condition can hold and fail.
- **čl. 125 st. 1 tač. b** (fine for not suspending a general act contrary to the Constitution or the law, or an individual
  act harming the institution, and not informing the Ministry, 'član 49.'): the penal item states its offence in its own
  words and cites čl. 49, whose st. 3 imposes a related but differently worded duty (BIH-0776). A fine for an omission the
  substantive article words otherwise is a drafting mismatch, not two norms on one conduct with contrary outcomes:
  suspending every act the penal item names and the decisions st. 3 names honours both. Dropped (mechanical).
- **čl. 126 st. 1 tač. a** ('suprotno članu 19.' for starting work before the permit, where the rule on starting work is
  čl. 24): wrong cross-reference, its target exists; the item states its offence. Mechanical, dropped.
- **čl. 126 st. 1 tač. b** (starting work 'bez dobivanja licence i akreditacije suprotno odredbama članova 24.–29.') vs
  čl. 24 (work may start after the licence) and čl. 137 (temporary accreditation): the offence is defined as acting
  'suprotno' čl. 24–29, and those articles require a licence to start (čl. 24, 30) and accreditation to award titles and
  diplomas (čl. 28); they set no duty to be accredited before starting. A start after the licence is not 'suprotno' čl. 24,
  so the item fines what those articles forbid, and a penal item is read strictly. No collision with čl. 24 or čl. 137.
  Dropped.
- **čl. 134 st. 2** (lecturers and senior lecturers whose titles do not conform must become docent within two years or lose
  the title, also at a college): a 'predavač visoke škole' conforms (čl. 62 B tač. b) and keeps the title; a non-conforming
  title at a college must be replaced by docent, a university title (čl. 62 A), which the teacher can obtain at a
  university and then teach at the college (čl. 70 st. 2). Hard, not impossible; the window (to April 2014) is spent.
  Against FW čl. 57 st. 1–2 (titles held in 2007 kept, re-election 'prema odredbama ovog zakona'): FW keeps a title only
  until the re-election it requires, and at re-election a title FW does not list (čl. 27) cannot be renewed; the HNK rule
  takes the title away at the latest by 2014, after FW's own periods counted from 2007 had run. No conduct is required by
  one and forbidden by the other. Dropped.
- **Election of the governing board by the registrar commission** (čl. 15 st. 3 tač. e) vs čl. 44 st. 2 and FW čl. 15
  st. 1: čl. 15 governs an institution being founded ('visokoškolske ustanove koja se osniva', tač. g; the commission ends
  with its report, st. 4), before it has a senate; within the act it is the special rule for the first board. Against FW: FW
  čl. 15 st. 1 has the senate appoint the members other than the founder's, which presupposes a senate; for the first board
  no conduct can meet it, and FW says nothing about founding. Not proposed: the FW rule does not reach a situation in which
  it cannot be applied at all, and no text of FW speaks to the first board. A reader who reads FW as forbidding any
  non-senate appointment even at founding would have a candidate; recorded here as considered.
- **čl. 14 st. 6–10** (the commissions' names): st. 6 the expert commission of five giving its opinion, st. 7 the Ministry
  deciding 'na prijedlog ekspertne komisije', st. 8–10 a 'posebna ekspertna komisija' reviewing a refusal for the
  Government, whose members may not have sat on the 'prvostepena komisija'. Read in order the two bodies are distinct (first
  instance, review); the names are loose. Dropped (drafting).
- **čl. 21 st. 5** (decision sent to the Agency 'radi brisanja … iz Registra'; čl. 38 the Ministry keeps the Register): FW
  čl. 49 has the Agency keep the state register of accredited institutions; read so, the Agency deletes from its register
  and the Ministry from its own. 'Agencija' is first used in čl. 21 st. 5 itself (čl. 27, 31 later), so no use precedes the
  definition. Dropped.
- **Accreditation by the Ministry on the Agency's recommendation** (čl. 21 st. 1, 26 st. 1, 27 st. 2) vs FW čl. 49: FW gives
  the decision to the cantonal ministries on the Agency's recommendation (čl. 49 alineja 5–6). Consistent. HNK čl. 27 st. 3
  (accreditation for at most four years) is not in FW; the Agency's criteria (Odluka 96/16, in corpus) were read for a
  period: they set none (criterion 10 'Visokoškolske ustanove trebaju periodično prolaziti postupak vanjskog osiguranja
  kvaliteta'). Dropped.
- **Standards and norms** (čl. 18 vs čl. 15 st. 3 tač. c): different acts (election criteria of the Ministry); the real
  pair is čl. 18 vs čl. 129 st. 1 tač. b, recorded as BIH-0774.
- **Use of funds by three organs** (čl. 46 st. 1 tač. g, čl. 49 st. 1 tač. h, čl. 54 st. 1 tač. o): each 'u skladu sa
  statutom' or 'do iznosa utvrđenog statutom'; the statute divides them (as FW čl. 14, 17). Dropped.
- **čl. 46 st. 1 tač. k** (the board decides 'o osnivanju, ukidanju i statusnim promjenama, u skladu sa zakonom i statutom')
  vs the founder (čl. 16, čl. 23 st. 2): the item names no object; FW čl. 14 st. 2 has the board found other legal persons,
  tač. j already covers units, and 'u skladu sa zakonom' yields to čl. 23 st. 2 on the institution's own end. Dropped.
- **Senate composition** (čl. 53 st. 2 vs st. 3, čl. 54 st. 3, čl. 40 st. 1 tač. r): the law names the categories of members
  and the student floor; the statute sets the number and the manner of election within them. Dropped.
- **čl. 41 st. 3** (a mandatory supervisory board no article regulates): its composition, mandate and powers go to the
  statute (čl. 42 'Osnivanje, nadležnost, sastav … tijela visokoškolske ustanove uređuje se statutom'): not a gap (the act
  gives an outcome by delegation).
- **Election of the dean** (čl. 61 st. 2 'bira i imenuje organizacijska jedinica uz saglasnost senata'; čl. 60 st. 2 tač. c
  the council sets the list; čl. 54 st. 1 tač. h the senate's consent): successive steps of one procedure, the organ of the
  unit left to the statute (čl. 61 st. 3). Dropped.
- **čl. 92 st. 1** (the dean finds the grounds for the rest of a student's rights) vs st. 2 (the institution approves a rest
  on request): st. 2 opens 'Izvan slučajeva normiranih u stavu 1', so different cases. Dropped.
- **Tuition by two bodies** (čl. 84 st. 2 the institution's decision for foreigners; čl. 89 st. 1 the board on the senate's
  proposal for students of public institutions): the board's decision is a decision of the institution; for a foreign
  student at a public institution the board deciding on the senate's proposal meets both. Dropped.
- **čl. 49 st. 3** time limit: recorded as BIH-0776.
- **Duplicates and misprints** (čl. 100 and 119 'Organizacija nastave'; čl. 112 st. 1 repeating čl. 108 st. 1; čl. 68 st. 1
  tač. d and e; čl. 34 '3)', čl. 47 st. 2, čl. 54 st. 1 tač. f 'dekan/ravnatelj', čl. 70 st. 1 tač. a, čl. 103 st. 2
  'ETCS', čl. 115 st. 2, čl. 126 '(4)' and 'članaka', čl. 62 double '(1)'): drafting slips with no clash. Dropped.

## 3. Considered against FW and not recorded

- **Statute adopted after the board's consent and the Ministry's assessment** (čl. 39 st. 2, 46 st. 1 tač. a, 54 st. 1 tač.
  b) vs FW čl. 12 st. 2, 14 st. 2 (the board's opinion): added consents can all be obtained (as mh-167 and mh-185 dropped the
  same pair). Dropped.
- **Minimum conditions for titles** (čl. 68–71 vs FW čl. 28–31): čl. 68 st. 1 tač. b omits FW's 'originalni stručni uspjeh
  kao što je projekat, patent ili originalni metod' for an associate professor. An omission is not a permission: čl. 68 st. 2
  leaves further conditions to the institution's general acts, and an election meeting FW's conditions meets čl. 68 too
  (unlike the certified BIH-0277, BIH-0327, where the entity text substitutes an alternative). čl. 68 st. 1 tač. c adds the
  trial lecture; čl. 69 asks for at least the second cycle where FW čl. 29 asks for the first; čl. 71 st. 1 tač. a the
  second cycle where FW čl. 31 the first: stricter, and FW sets minima. Dropped.
- **Periods of election** (čl. 64 = FW čl. 33 st. 1, 3 item by item); **čl. 77** (periods pause during unpaid, maternity and
  child-care leave, sick leave over three months, public office 'i u drugim slučajevima utvrđenim zakonom, kolektivnim
  ugovorom ili statutom') vs FW čl. 33: a pause of a running period FW does not address; not claimed, as mh-176 (ZDK čl. 92
  st. 1) and mh-185 (BPK čl. 92). The open list ('statutom') is the closest miss: a statute adding a pause for an assistant
  would keep him beyond four years (the BIH-0664/0705 shape), but the law itself names no such case.
- **čl. 78** (employment ends on meeting the pension conditions; a contract after them for one academic year at a time, at
  most to age 70) vs FW čl. 33 st. 1–2 ('redovni profesor trajno', contract for an indefinite period): an election 'trajno'
  is not employment past the general retirement rules; the act applies the Zakon o radu 'ako ovim Zakonom nije drugačije
  uređeno' (čl. 79). Dropped, as mh-185.
- **Rector and director** (čl. 47 st. 2–3, 48 st. 1 vs FW čl. 18): the same conditions (the director of a college 'uslove za
  profesora' where FW says 'za nastavnika': stricter); re-election without a limit in both (no BIH-0701 shape). Dropped.
- **Board** (čl. 44 st. 1–3 vs FW čl. 15: seven to eleven, at least a third by the founder rounded up, four years) agree;
  čl. 44 st. 4 (incompatibility) adds a bar FW allows. **Senate** (čl. 53 st. 3 'najmanje 15% … predstavnici studenata koje
  bira studentsko predstavničko tijelo' vs FW čl. 16 st. 4 '… iz svakog ciklusa'): a senate can meet both. Dropped.
- **Visoka škola in an artistic area** (čl. 9 st. 3 'iz jednog naučnog ili umjetničkog područja') vs FW čl. 10 st. 3 ('iz
  jedne naučne oblasti'): FW itself gives colleges artistic titles and minimum conditions for them (čl. 27 st. 3, čl. 31),
  so FW admits colleges in the arts. Not the BIH-0706/0739/0756 shape (an arts university, where FW's list of scientific
  areas is closed for the term 'univerzitet'); the HNK university definition (čl. 9 st. 2) copies FW čl. 10 st. 2. Dropped.
- **Grading floors** (čl. 112 st. 2: pre-exam obligations at least 50 %; st. 3: a pass at 55 %) vs FW čl. 53 st. 5 ('uživa
  slobodu organizacije svojih planova i programa, shema provjere znanja i ocjenjivanja') and čl. 22 alineja 4: a freedom
  stated as a principle of institutional autonomy in a framework that leaves what it does not regulate to the cantons
  (čl. 63 st. 2); every canton act read so far sets such floors (SBK čl. 132, recorded intra-act only as BIH-0758) and no
  stage proposed the pair, as mh-176 dropped FW čl. 11 against the Government's consents. Not proposed.
- **Transitional periods** (čl. 128 st. 2 statutes in twelve months, st. 4 integration in two years, čl. 137 temporary
  accreditation and accreditation within two years, all from April 2012) vs FW čl. 60 st. 1, 3 (six months, one year) and
  čl. 61 (accreditation within four years, from 2007): FW's periods had run before the HNK act existed, so no situation is
  governed by a running FW period and a running HNK one; the HNK act cannot make the 2008–2011 time limits met or missed,
  and FW says nothing of the status of an institution not accredited by then. Dropped (temporal).
- **Old-rule doctorates** (čl. 131 st. 3–4: magistri may defend under the old rules within five years) vs FW čl. 59 st. 2–3
  (a right to defend a thesis approved without doctoral study, which institutions may limit to no fewer than the years left
  plus two): FW čl. 59 st. 2 is not exclusive (mh-194), and for a thesis without a programme the FW floor is two years,
  which ten years from 2007 exceeds. Dropped; the window closed in April 2017.
- **čl. 93 st. 1** (any student's status ends on the disciplinary measure) vs FW čl. 41 st. 2 ('status redovnog studenta može
  prestati'): FW does not make its grounds exhaustive (as mh-185). **čl. 81 st. 1** = FW čl. 7 st. 1 plus foreign schools
  (FW čl. 8). **čl. 7** = FW čl. 23. **čl. 136** = FW čl. 65. **čl. 64** = FW čl. 33. Dropped.
- **Competences of bodies of the State** (čl. 104 st. 1 and čl. 129 st. 1 tač. g, the Ministry's rulebook on academic titles,
  vs FW čl. 6 st. 4–5, the Council of Ministers' Pravilnik of the same name; čl. 34 st. 4 and čl. 129 st. 1 tač. e, the
  Ministry's regulation on the content of the diploma and supplement, vs FW čl. 50, the Agency's instruction on their form
  and content): a cantonal act can comply with the State act (as mh-176 and mh-185 dropped the titles pair); at most a
  competence question, and a law_vs_bylaw one if the cantonal act departs, which is not in corpus. Dropped.

## 4. Techniques without a tool, and the tool techniques

- **dead_rule**: conjunctions and cross-references of every article read; in particular čl. 9 st. 2–3 (definitions with
  several conditions, as FW's), čl. 36 st. 1 (three alternative grounds of nullity), čl. 64 st. 1 tač. b (re-election
  'isključivo ako postigne stepen trećeg ciklusa'), čl. 72 st. 2 (retired full professor with five years in the title),
  čl. 78 st. 2 (need, no qualified applicant, at most to 70), čl. 103 st. 1 tač. b ('180 odnosno 240' with '60 odnosno
  120' and 'u zbiru … 300': 180+120, 240+60), čl. 128 st. 3 (section 2), the penal items with loose references (čl. 125 st. 1
  tač. b, 126 st. 1 tač. a, b; section 2). Each set of conditions can hold together. None found.
- **impossible_duty**: the event deadlines čl. 14 st. 7 (60 and 8 days), 17 st. 1 (six months before the academic year),
  23 st. 2 (8 days), 49 st. 3 (seven days, BIH-0776), 90 st. 3 (6 and 12 months: a limitation on starting proceedings, not
  a duty); the transitional periods čl. 128 st. 2, 4, 129, 130 st. 2, 131 st. 3, 134 st. 1–2, 137 st. 2–3, 138 st. 2. The act
  was never amended, so every period 'od dana stupanja na snagu ovog Zakona' counts from its own entry into force and was
  meetable when written (no BIH-0556/0719 pattern); the 60-day decision on the study and the six months before the academic
  year are maxima for a body or a founder acting in time. Found: BIH-0776.
- **gap**: čl. 1 (express domain) against the act and the subsidiary rules it applies: the ZUP for students' individual
  rights (čl. 94), the Zakon o radu (čl. 79), the statute and general acts it delegates to (čl. 5 st. 2, 8, 39 st. 3, 40,
  42, 45 st. 3, 48 st. 2, 61 st. 3, 80 st. 5, 86 st. 5, 90 st. 4, 108, 110, 111 st. 5), the founding act (čl. 16 st. 2),
  FW for what the act does not regulate. Searched and none claimed: the supervisory board (čl. 41 st. 3, delegated by čl. 42);
  who dismisses the senate-appointed board members (the founder, čl. 45 st. 2; BIH-0775 is a conflict, not a gap); appeals of
  students against the dean (čl. 60 st. 2 tač. e) and judicial protection (čl. 91); the regulations of čl. 129 whose
  adoption is not in corpus (a failure to implement is not a gap, defects.md).
- **temporal_scope**: one version in corpus (4/12, never amended); in force from 21 April 2012 (čl. 141); the Zakon o
  univerzitetu and the Zakon o Sveučilištu cease to apply in the canton on that day (čl. 139 st. 1; not in corpus); the
  bylaws in force before stay until the regulations of čl. 129 are adopted (čl. 139 st. 2); elections begun earlier end
  under the old rules (čl. 132). BIH-0774 and BIH-0776 are two provisions of the one version, governing together since
  21 April 2012 (BIH-0774's twelve months ended in April 2013; the clash is over which body adopts the act, as in BIH-0267).
  BIH-0773 and BIH-0775 rest on permanent articles of 2012 against FW 2007/2009 (posterior does not cross orders). The
  transitional pairs with FW's spent periods: section 3.
- **finite_case**: the closed lists, read by hand: the kinds of institution (čl. 9), the titles (čl. 62 = FW čl. 27), the
  periods of election (čl. 64 = FW čl. 33), minimum conditions (čl. 68–71, section 3), the grounds for ending an
  institution (čl. 23 st. 1 tač. a–f), the grounds of dismissal of a board member (čl. 45 st. 2) and of a rector (čl. 52
  st. 1), the end of a mandate (čl. 51), student status (čl. 85, 93), the public documents (čl. 34 st. 2), the enrolment
  decision's categories (čl. 80 st. 3), the triage's finite leads (čl. 86 st. 1 tač. a, čl. 89 st. 2). Each list gives one
  outcome per case or lists rights, powers and contents, not categories two norms map to different values; the lists that
  copy FW were compared with it under semantic. No features schedule was written (triage: no eligible group), so this is
  reading, not a tool search, and the record says not_applicable for it.
- **threshold_grid**: the triage groups čl. 44/count (seven to eleven members, at least a third rounded up), čl. 53/percent
  (15 % students), čl. 77/period (sick leave over three months), čl. 112/percent (pre-exam at least 50 %, pass at 55 %) are
  one provision each; the six months of čl. 21 st. 2 ('ne može biti kraći') and čl. 29 st. 2 ('ne duži od') bound an
  outcome (a remedy period, months), as in mh-194: a period of exactly six months meets both, and the two are different
  procedures (the Ministry's check under the accreditation rulebook; an inspection). Not on a grid: percentages are no
  measure of `run.py`, bound outcomes are taken in KM only, and FW's values are another legal order. The fine ceilings
  (čl. 125–127) are for different offences, not thresholds on one situation.
- **joint_compliance**: the composition rules čl. 44 st. 1–2 (board: seven to eleven, founder at least a third rounded up,
  the rest by the senate; members of the senate and the rector's team excluded, st. 4), čl. 53 st. 2–3 (senate: rector,
  prorectors, deans of units, students at least 15 %), čl. 14 st. 6 and čl. 17 st. 3 (commissions of five: three scholars,
  one for the founder, one for the Ministry), čl. 14 st. 9 (a third on the founder's proposal), čl. 65 st. 2 (at least three,
  a majority from the field). Read: each can be met together (a board of 7 with 3 founder members; a senate of rector, four
  prorectors, ten deans and three students is 3/18 ≥ 15 %; five = 3 + 1 + 1). No Collective/Shares module was written for
  them, so no tool searched them: unsupported.
