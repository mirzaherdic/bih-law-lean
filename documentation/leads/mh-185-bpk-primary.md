# MH-185: Bosansko-podrinjski kanton Goražde, Закон о основном одгоју и образовању: reading and leads

Act: `corpus/canton-bosansko-podrinjski/zakon-o-osnovnom-odgoju-i-obrazovanju` ("Закон о основном одгоју и образовању",
Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25; 115 entries, čl. 1–113 with čl. 26a (6/25)
and čl. 68a (8/23); Serbian edition in Cyrillic, čl. 26a in Croatian and Latin script as 6/25 printed it). Published
28 April 2016, in force on the eighth day (6 May 2016), applied from the school year 2016/2017 (čl. 113). This file is the
reader's notes for the parent session. Nothing here is recorded in `findings/findings.json`; the candidates are in
`$TMPDIR/mh185/primary.json` (three objects, no ids, every quote checked with `check_findings.check_quotes`).

## 1. Read in full

- **The act, every entry** (115 entries). I read the scope and opening articles first (čl. 1–10: the act has no article
  of definitions; čl. 1 st. 1 is the express domain, čl. 6 st. 1 defines 'дијете' and the start of compulsory
  education), then the penal, supervision, transitional and final articles (čl. 104–113), then čl. 11–103 in order,
  through `show.py articles` pages. I read `meta.json` in full: the printing notes (čl. 11 st. (4)/(5) split inside
  'домаће', čl. 105 numbering its first paragraph '(5)', čl. 102 'х)' after 'е)', čl. 98 'q)', čl. 67 'vi до iX', čl. 92
  relabelling), the amendment edits (9/20: čl. 28 st. 6, čl. 30, čl. 31; 8/23: čl. 68, 68a, 88, 89 ц, 90, 92 м, 94, 95;
  6/25: čl. 26a) and the amendment check to issue 15/26.
- **State framework law, every article**: Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini
  (Službeni glasnik BiH 18/03, čl. 1–61). Binding words čl. 1 st. 16–17 and čl. 59 st. 3; catchment čl. 12; recognition
  čl. 13; starting age and deferral čl. 16; special needs čl. 19; religion čl. 9; parents čl. 22–28; public and private
  schools čl. 29–32; common core čl. 42–45; board, director and councils čl. 50–55; protection of rights čl. 57–58.
- **BiH Constitution** čl. III and čl. IX (for the binding-force paragraph and BPK čl. 89 item б).
- **Where the acts meet, canton's secondary law** (Закон о средњем образовању и одгоју, 10/11 … 6/25): čl. 76, 77
  (enrolment after primary school, age limit 18, entrance exam exemption by grades VII–IX), čl. 114 (hiring), čl. 116
  (medical examination 'најкасније до почетка наставе') with čl. 172 st. 1 item 8 (the fine for it, found by search),
  čl. 117 (unfitness), čl. 119 (annual leave), čl. 126 (redeployment and dismissal), čl. 175 (compulsory secondary
  education, transport over 4 km).
- **FBiH Zakon o radu** (Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24), where the BPK act cites or
  relies on it (čl. 74 st. 2–3, 77 st. 1, 79 st. 12, 80): čl. 1 (deferral 'ako drugim zakonom … nije drugačije
  određeno'), čl. 22 st. 1–4 (fixed-term contracts, three years), čl. 32 st. 3 (trainee contract at most a year 'ako
  zakonom nije drugačije određeno'), čl. 47 st. 1 (leave 20–30 working days, more by collective agreement), čl. 48–52
  (leave rules, carry-over to 30 June), as printed by `show.py search`.
- **Findings read**: BIH-0658 (TK, 1 September, the same shape as C1) and BIH-0259 (board composition, rejected, with
  its rejected_reason on 'ravnopravna zastupljenost') in full; the titles and status of all 23 findings citing the
  framework law (BIH-0258, 0259, 0260, 0289–0298, 0352–0354, 0551–0553, 0555, 0658, 0659, 0697); BIH-0217 and BIH-0291
  (title, rejected_reason); BIH-0556 (title, the impossible_duty pattern). Searches of all finding titles for two-year
  deferral, catchment, director consent, medical examinations, penal descriptions and 'Bosansko-podrinjski' (none
  for this act; no two-year deferral finding; no disciplinary-transfer finding).
- **Earlier readers' notes**: `documentation/leads/mh-176-zdk-primary.md` (the model), the dropped items and techniques
  of `mh-167-tk-primary.md` (TK has the same 1 September rule and much of the same wording), the catchment/transfer
  items of `mh-158-zp-primary.md`, and `mh-184-bpk-education.md` (the leads dispositioned in section 3).
- **Tool run**: `python3 scripts/corpus/definitions.py corpus/canton-bosansko-podrinjski/zakon-o-osnovnom-odgoju-i-obrazovanju`
  (5 definitions, 11 aliases, no circle, no same-scope pair; see section 4).

## 2. Proposed candidates

Recorded in `findings/findings.json` by the parent session after rereading each against the articles: C1 = BIH-0726, C2 = BIH-0727, C3 = BIH-0728.

### C1. School-starting age: six by 1 September (BPK) vs six by 1 April (framework)

Title: *School-starting age: compulsory education begins in the calendar year in which the child turns six by 1 April,
one year earlier only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju
čl. 16 st. 2, 4) vs Bosansko-podrinjski kanton Goražde starts compulsory education in the calendar year in which the
child turns six by 1 September, makes parents answer for enrolling every 'школски обвезник' and fines a parent who does
not enrol the child (Закон о основном одгоју и образовању čl. 6 st. 1, čl. 70 st. 10, čl. 106 st. 1)*.

- Kind: `duty_conflict`. Scope: `entity_vs_state`. Severity: **high** (every child born 2 April–1 September, every year).
- Shape: BIH-0658 (TK, the same '1. септембра' words), certified BIH-0551, BIH-0289, BIH-0258; BIH-0697 (ZDK).

Norms (quotes checked against `show.py article`):

1. Okvirni zakon, Službeni glasnik BiH 18/03, čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj
   dijete do 1. aprila navršava šest godina života"
2. same, čl. 16 st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim
   stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja,
   ukoliko je to u najboljem interesu djeteta."
3. Закон о основном одгоју и образовању (5/16), čl. 6 st. 1: "Обавезно образовање почиње у календарској години у којој
   дијете до 1. септембра навршава шест година живота"
4. čl. 70 st. 10: "За упис школских обвезника, редовно похађање наставе и уредно извршавање обавеза ученика према школи
   одговорни су родитељи, односно старатељи ученика."
5. čl. 106 st. 1: "Новчаном казном од 100 до 500 КМ казниће се за прекршај родитељ, односно старатељ ако не упише
   дијете у основну школу"
6. čl. 46 st. 1: "Упис у редовну основну школу обавља се у мјесецу мају на основу списка школских обвезника"
7. čl. 6 st. 2 (the exception): "На приједлог комисије за упис, Министарство … може на иницијативу или уз сагласност
   родитеља и уз консултације с другим стручним и надлежним институцијама, дозволити једну годину ранијег или одгођеног
   почетка обавезног образовања, уколико је то у најбољем интересу дјетета."
8. Framework čl. 1 st. 16 ("nadležne obrazovne vlasti) … obavezni su primjenjivati i poštivati principe i norme utvrđene
   ovim zakonom") and čl. 59 st. 3 ("Svi zakoni u entitetima, kantonima i Brčko Distriktu BiH, kao i drugi odgovarajući
   propisi iz oblasti obrazovanja uskladit će se s odredbama ovog zakona").

Reasoning.

- **Who is bound.** Parents answer for enrolment (čl. 70 st. 10; fine čl. 106 st. 1, repeated under st. 2). The regular
  school enrols in May from the municipal list (čl. 46 st. 1) and must enrol the obveznici of its area (čl. 51 st. 1;
  fine čl. 104 item ф).
- **The BPK rule** copies framework čl. 16 st. 2 word for word and changes the date to '1. септембра'. A cut-off rule.
- **Witness.** A child born on 15 May 2020 in Goražde, parents ask nothing. BPK: six on 15 May 2026, before 1 September,
  so compulsory education begins in 2026; enrolment in May 2026 for 2026/27, on pain of a fine. Framework: six after
  1 April 2026, so it begins in 2027; a 2026 start needs the parents' initiative or consent (st. 4). No conduct honours both.
- **BPK exceptions** (čl. 6 st. 2: on the parents' initiative or with their consent; čl. 49 st. 2: on the parents'
  request) remove only children whose parents ask.
- **Controls.** Born February 2020: both start 2026. Born October 2020: both start 2027.
- **Binding force.** As in BIH-0658 and BIH-0551: different legal orders, no specialis or posterior between them; the
  framework binds the cantons by its own words (čl. 1 st. 16, čl. 59 st. 3); whether the State may bind cantons in
  education (BiH Constitution čl. III st. 3 a: what is not expressly given to the institutions of BiH belongs to the
  entities) stays open. The BPK act does not name the Okvirni zakon, but copies it nearly word for word (BPK čl. 2–4,
  6, 7 st. 1–3, 10, 11 st. 10, 13–15, 18 st. 3–6, 10, 25 st. 3, 6, 36 st. 2, 43, 70, 71 st. 1, 4).

Doubts: (1) the cut-off reading of framework čl. 16 st. 2 (certified twice in BIH-0289, BIH-0551); (2) whether 'до 1.
септембра' includes the day moves only the edge; (3) 'школски обвезник' is not defined in the BPK act; the list the
municipality sends (čl. 46 st. 1) presumably follows čl. 6 st. 1; the enrolment bylaw is not in corpus.

### C2. Two years of deferred start (BPK čl. 6 st. 2, second sentence; čl. 49 st. 2) vs one year (framework čl. 16 st. 4)

Title: *Deferring the start of compulsory education by two years: compulsory education begins in the calendar year in
which the child turns six by 1 April, and the competent authorities may allow one year of earlier or deferred start
(Okvirni zakon čl. 16 st. 2, 4) vs the Ministry of Bosansko-podrinjski kanton Goražde 'У изузетним случајевима … може
одобрити и двије године одгођеног почетка обавезног образовања', and a child may be released from enrolment up to the age
of seven or eight (Закон о основном одгоју и образовању čl. 6 st. 2, čl. 49 st. 2)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **medium** (exceptional cases only).
- Shape: new (no two-year deferral among the findings or the readers' notes). Not the BIH-0290/0552 shape: the parents'
  initiative or consent is present; the collision is the length.

Norms (checked):

1. Framework čl. 16 st. 2 and st. 4 (as in C1).
2. BPK čl. 6 st. 2 (second sentence): "У изузетним случајевима, Министарство може одобрити и двије године одгођеног
   почетка обавезног образовања."
3. BPK čl. 6 st. 1 (as in C1).
4. BPK čl. 49 st. 2: "Обавезе уписа у редовну основну школу може се привремено ослободити школски обвезник нормалног
   психофизичког и тјелесног развоја на основу захтјева родитеља и мишљења наставника разредне наставе и
   педагога-психолога школе, најдуже до навршених седам, односно осам година живота."
5. Framework čl. 1 st. 16, čl. 59 st. 3.

Reasoning.

- **Framework.** St. 2 fixes the start; st. 4 is the only departure, 'jednu godinu ranijeg ili odgođenog početka'.
- **BPK** copies st. 4 in the first sentence of čl. 6 st. 2 and adds two years 'У изузетним случајевима'.
- **Witness** (chosen so the start dates agree, to keep it apart from C1): a child born on 10 January 2020 in Goražde.
  Six on 10 January 2026, before 1 April and 1 September: under both laws compulsory education begins in 2026. The
  parents ask; the Ministry finds the case exceptional and approves two years: start in 2028 (2028/29). BPK permits it.
  The framework permits at most a 2027 start; 2028 is permitted by no framework provision, so st. 2 forbids it.
- **čl. 49 st. 2** is a second route if 'осам' applies to any obveznik: released to the eighth birthday (10 January
  2028), the same child enrols in May 2028.
- **Controls.** A one-year deferral (2027): lawful under both. Special schools (framework čl. 19 st. 2; BPK čl. 25 st. 6,
  čl. 50 st. 1, enrolment 'изузетно' up to ten): another matter.
- **Priority / binding force**: as C1.

Doubts: (1) framework čl. 5 st. 2 (the child's interest prevails in a conflict of rights) might be read as allowing a
longer deferral; st. 4 already ties the one year to the child's best interest, so it is not read as widening st. 4;
(2) 'седам, односно осам' in čl. 49 st. 2 is unclear (eight perhaps for a child already deferred); the candidate rests
on čl. 6 st. 2, which is clear; (3) no criteria for 'изузетни случајеви'; one approved case suffices.

### C3. Disciplinary transfer to another school (BPK čl. 67 st. 2 item ф) vs compulsory attendance of the particular school (framework čl. 12 st. 2–3)

Title: *Moving a pupil of compulsory school age to another school: attending the particular school is compulsory,
exemption only as the framework law provides, by the competent ministry on the parents' request in exceptional cases
(Okvirni zakon čl. 12 st. 1–3) vs Bosansko-podrinjski kanton Goražde lets a pupil of grades VI–IX be transferred, as an
educational-disciplinary measure, 'у другу најближу основну школу на подручју кантона', the Ministry deciding finally on
the parents' appeal (Закон о основном одгоју и образовању čl. 67 st. 1, 2, 9)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **medium**.
- Shape: new. No finding or reader's note compared a disciplinary transfer with framework čl. 12 (searched). The parent
  should weigh it as a new shape; it is the weakest of the three.

Norms (checked):

1. Framework čl. 12 st. 1: "Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom području u kojem
   su nastanjeni."
2. čl. 12 st. 2: "Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili je izuzet od
   pohađanja škole kao što je to predviđeno ovim zakonom."
3. čl. 12 st. 3: "Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti od
   obaveze pohađanja određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je
   to najbolje u interesu djeteta."
4. BPK čl. 67 st. 1: "непримјерено односи према учењу, наставницима, другим ученицима, слободним активностима, школској
   имовини, као и неоправданом изостајању са наставе могу се изрећи одгојнодисциплинске мјере."
5. čl. 67 st. 2: "Одгојно-дисциплинске мјере су: … премјештај у другу најближу основну школу на подручју кантона" (item ф;
   'само за ученике од vi до iX разреда').
6. čl. 67 st. 9: "Уколико родитељи или старатељи ученика нису задовољни одлуком школског одбора, могу упутити жалбу
   Министарству и одлука Министарства је коначна."
7. čl. 70 st. 7: "Родитељи су обавезни својој дјеци осигурати редовно похађање школе током периода обавезног школовања."
8. Framework čl. 1 st. 16.

Reasoning.

- **Who is bound.** The school (imposes and executes, čl. 67 st. 8), the board and the Ministry on appeal (st. 5–9), the
  parents (attendance, čl. 70 st. 7).
- **Witness.** A seventh-grader of public school A in Goražde, living in A's area, is transferred under item ф to school B
  (another area). The parents appeal to the board and to the Ministry, which confirm. BPK: the pupil attends B.
  Framework: attending A is compulsory; no private school, and the only exemption (st. 3) needs the parents' request and
  serves the child's rights. BPK permits a change of school the framework forbids.
- **Controls.** Item е (another class of the same school): no collision. A move the parents request: BPK čl. 18 st. 5
  copies framework st. 3. Grades I–V: item ф not available.
- **Within the BPK act**: čl. 18 st. 4 ('као што је то предвиђено овим Законом') refers to this law, čl. 67 is part of it;
  item ф is in any case the special rule. No intra-act collision.
- **Binding force**: as C1.

Doubts: (1) framework čl. 12 may be read as a rule on enrolment and free movement (čl. 11) that leaves school discipline
to cantonal law and school acts (čl. 38, 50, 55 st. 2); then there is no collision. Against it: st. 2 speaks of attendance
and closes the exceptions with 'kao što je to predviđeno ovim zakonom'. (2) Whether a transfer is an 'exemption from
attending the school'. (3) MH-176's notes list a transfer to another school in the ZDK primary law too (čl. 60 st. 2 tač. e,
not reread here): if kept, the shape reaches other cantons. (4) School rules (čl. 67 st. 10) cannot remove the measure.

## 3. Dropped on reading

### MH-184 leads (`mh-184-bpk-education.md`, "Закон о основном одгоју и образовању"), each dispositioned

| Lead | Disposition | Reason |
|---|---|---|
| čl. 49 st. 2 vs čl. 6 st. 2: two routes to postponing the start | dropped (intra-act); the length goes to **C2** | Both are permissions of one act, each an exception to čl. 6 st. 1; neither forbids the other's route. A parent may use either; no situation where no conduct honours both, and neither forbids what the other allows. The two routes do share one feature that collides with the framework, the length beyond one year: C2. |
| čl. 95 st. 1 vs čl. 94 st. 1 item к) (8/23) | dropped | čl. 95 st. 1 says who may *propose* early dismissal 'у поступку утврђивања одговорности' for items б)–ј). Item к) (the Assembly does not adopt the school's report) is a fact, not a responsibility to establish, and čl. 94 st. 1 binds the board to dismiss whether or not anyone proposes. No rule forbids dismissal under к); nothing is dead (the board acts on its own). Before 8/23 the range also left out items а) and the then к) ('у другим случајевима'). |
| čl. 94 st. 1 (8/23): 'дужан је року од 30 дана' with no start event | dropped (open term) / slip | The 30 days run from an event the text leaves to be read (the request in а), the board's finding in б), ф), the Assembly's refusal in к)). A board can always act within 30 days of any such event: not impossible, not dead; an unclear starting point is not a defect kind. The missing 'у' is a printing slip (section 5). |
| čl. 22 st. 9: the Government exercises the founder's rights 'из ставова 2. 3. и 4.' | dropped (not even mechanical) | Each of st. 2–4 gives the founder a role: st. 2 the duty to remove deficiencies within the Ministry's time limit ('оснивач мора отклонити'), st. 3 receives the proposal to close, st. 4 adopts the closing act. The reference is right. |
| čl. 105 st. 1 item ф ('прије почетка школске године') vs čl. 75 st. 1 ('до почетка наставе') | dropped | Two duties with different latest days (1 September; the start of teaching, 1 September or the first Monday, čl. 29 st. 1) are met together by examining before 1 September. čl. 75 st. 1 grants no right to examine later; there is no permission for the offence to forbid. The secondary law has it consistent (čl. 116 st. 1, čl. 172 st. 1 item 8 'у одређеном року'). 'систематски' vs 'периодични' is wording. |
| čl. 86 st. 3: a temporary school board 'is appointed', no body | dropped | The Government appoints and dismisses board members (čl. 85 st. 2), and čl. 94 st. 2 has the Ministry propose to the Government the 'именовање привременог школског одбора'. A power exists; not a gap. |
| čl. 96 st. 3: reappointment of the assistant director, no term set | dropped | The second sentence limits reappointment 'на још један узастопни мандат'; the selection procedure, powers and duties are left to the school rules (st. 3), which can fix the term. The assistant director is not a school organ (čl. 84), so this is outside the 'начин именовања … школског органа' of čl. 1. No defect kind. |
| čl. 77 st. 1, čl. 80 st. 2: unclear wording | dropped | čl. 77 st. 1 'који траје најмање 30 радних дана' may qualify the leave or the holiday; either way it collides with nothing: against Zakon o radu čl. 47 st. 1 (20–30, longer by collective agreement) exactly 30 days meets both, ZOR čl. 1 defers to other laws, and ZOR čl. 49 st. 1 leaves longer leave to collective agreements and rules. čl. 80 st. 2 ('девет мјесеци, а највише двије године') reads as a minimum of nine months and a maximum of two years of training; against ZOR čl. 32 st. 3 (trainee contract at most a year) settled by its 'ako zakonom nije drugačije određeno'. |

### Other pairs considered

- **Catchment, 'односно школу која је најближа'** (čl. 18 st. 3) vs framework čl. 12 st. 1 and BPK čl. 70 st. 3: 'односно'
  can mean 'that is'; read so, the area school is the nearest. The act keeps the area school compulsory (čl. 18 st. 4,
  70 st. 3) and the only departure on the parents' request is the Ministry's (čl. 18 st. 5, copying framework st. 3). TK
  dropped the same words (MH-167). BIH-0298/0659 concern looser exemption criteria, which BPK does not have.
- **Social-care children** (čl. 18 st. 7: the school nearest the institution): the institution is where the child lives;
  too thin (as MH-167).
- **Board composition** (čl. 85 st. 1, 4: two staff, one parent, one local community, one chosen by the Government) vs
  framework čl. 51 st. 3: on the reading decided in BIH-0259's rejection (every group represented, none more than one
  ahead), 2/1/1/1 complies. čl. 85 st. 5 (national structure, no census year) vs framework čl. 51 st. 4: open measure.
  čl. 85 st. 6 (voluntary, unpaid) matches framework čl. 51 st. 5.
- **Who chooses the parents' board member**: framework čl. 53 st. 3 f ('kandiduje i bira') vs BPK čl. 71 st. 4
  ('предлаже') and čl. 85 st. 2 (the Government appoints): framework čl. 51 st. 3 leaves the procedure to law;
  appointment on the council's proposal is a procedure (as MH-146, MH-167 dropped it).
- **Director appointment with the Government's prior consent** (čl. 90 st. 3–5) vs framework čl. 52 st. 1: the board
  still appoints (framework: 'po proceduri koja se bliže uređuje zakonima entiteta, kantona'); no other body appoints (contrast BIH-0292, BIH-0553).
  čl. 90 st. 3 (consent for every school) vs st. 4 (consent for Assembly-founded schools given by the Government): st. 4
  names the giver, it does not say 'only'; no collision.
- **Student council** (čl. 36 st. 2 item б: views to the teachers' council) vs framework čl. 54 st. 1 b (to the board):
  item д still informs the board; neither forbids anything.
- **Religious community founding a public school** (čl. 11 st. 8) vs framework čl. 29 st. 2 ('Javne škole osnivaju
  nadležni organi vlasti'): the framework does not define 'javna škola' nor say 'only'; BPK requires the Assembly to find
  a public interest. Too interpretive to propose (TK's church-founded school was not proposed either).
- **Elections in school premises** (čl. 44 st. 2) vs framework čl. 40 (no party activity in schools): the electoral body
  organises elections; that is not party activity.
- **Specific contents up to 30% of the common core** (čl. 24 st. 8) vs framework čl. 44 st. 1 ('Velika većina'): 30% of
  the core is at most about 23% of the whole; the core stays the great majority.
- **Fitness assessment at enrolment** (čl. 47 st. 1, 3) vs BIH-0291 (Brčko enrols only children found fit): BPK attaches
  no refusal to the assessment, and deferral needs the parents (čl. 6 st. 2). No analogue.
- **Loss of regular status at 15** (čl. 59 st. 10) vs framework čl. 16 st. 1–2: the nine-year period runs from the start;
  dropped on the programme reading, as MH-167.
- **Foreign and stateless pupils** (čl. 9 st. 2) vs framework čl. 16 st. 5 (BIH-0352 shape): BPK imposes no fee.
- **Religion** (čl. 10 st. 1–4): copies framework čl. 9 and adds an alternative activity; nothing like BIH-0555.
- **čl. 112** (the earlier law 'као и сви подзаконски акти' cease) vs **čl. 108 st. 4, čl. 109 st. 3** (earlier regulations
  apply until the new ones): the transitional rules govern a strict part of čl. 112's cases (old regulations, before
  the new ones, not contrary to the law); lex specialis within one act settles it (as BIH-0217's rejection).
- **čl. 18 st. 4 vs čl. 67 st. 2 item ф** (intra-act): settled by the express reference to 'овим Законом' and by specialis
  (see C3).
- **Enrolment 'у мјесецу мају'** (čl. 46 st. 1, fine čl. 104 item ф) vs 'до 30. јуна' (čl. 51 st. 1): if '30. јуна' governs
  the enrolment too, the stricter May is met with it; no permission collides.
- **Who sets final grades** (čl. 57 st. 3–4: class teacher / class council on the teacher's proposal; st. 7: the subject
  teacher 'закључује' and announces; čl. 99 st. 2 item ф): read as steps (the teacher forms and announces, the council
  confirms 'у правилу', st. 5). Not proposed.
- **Fixed-term hiring** (čl. 74 st. 2 without competition; st. 3 unqualified staff only if no qualified candidate applied
  to a public competition): st. 3 is the narrower rule for unqualified staff; settled.
- **Teaching load** čl. 76 st. 2 (25) vs st. 3 (30, 'Изузетно', Ministry consent, one half-year): express exception.
- **Teacher rated 'не задовољава' twice** (čl. 79 st. 7) vs st. 8 (Ministry may allow return): express exception.
- **Board's duty to dismiss in 30 days** (čl. 94 st. 1) vs čl. 95 st. 2 (early dismissal with the Ministry's consent for
  public schools): the Ministry can consent in time; a duty depending on another body's conduct is not impossible.
- **Financing** čl. 102 st. 2 item б (private founder: founder's funds) vs item ц (private founder with public interest:
  budget and founder): item ц is a subset that adds a source; compatible. čl. 12 st. 2 and čl. 102 st. 1 overlap and agree.
- **Annual programme** (čl. 33 st. 3: set by the teachers' council on the director's proposal, adopted by the board;
  čl. 92 item ц, čl. 98 item д): successive steps.
- **Secondary law where it meets**: secondary čl. 77 st. 1 (enrolment up to 18) and primary čl. 59 st. 10 (regular
  status up to 18) are compatible; secondary čl. 77 st. 9 counts grades VII–IX of the nine-year school as primary has
  them; hiring (primary čl. 74 / secondary čl. 114), unfitness (primary čl. 75 st. 5 / secondary čl. 117), leave
  (primary čl. 77 / secondary čl. 119, same words), redeployment (primary čl. 79 st. 11–12 / secondary čl. 126) each
  govern their own schools' staff; transport over 4 km agrees (primary čl. 12 st. 2, secondary čl. 175 st. 4). The
  surplus-staff rulebooks (primary čl. 74 st. 5, secondary čl. 114 st. 3) are not in corpus.

## 4. Per technique

- **semantic**: every article read against the others, against the whole framework law, and against the secondary law
  and Zakon o radu where they meet. Proposed C1, C2, C3 (all entity_vs_state); no intra-act conflict survived (section 3).
- **dead_rule**: read the conjunctions of čl. 14 st. 1 (items joined by 'ако', each condition required) with st. 2,
  čl. 16 st. 3, čl. 18 st. 5 ('ако … и ако'), čl. 49 st. 2, čl. 50 st. 1, čl. 59 st. 3 (a pupil of st. 2 meeting the
  promotion condition a third time: grade I, then II and III with failing grades, is possible), čl. 59 st. 8–9, čl. 62
  st. 1 ('и … и'), čl. 65 st. 1, čl. 74 st. 3, čl. 88 st. 2 (items а–е jointly; the title 'наставник ментор, односно
  самостални стручни сарадник' is obtainable under čl. 79 st. 3–4), čl. 89, čl. 90 st. 8, čl. 94 st. 1 (scope 'јавне
  установе или се финансира из Буџета'), čl. 95 st. 1–2 ('односно' pairs the private founder and the Ministry), čl. 104
  item х. Each can hold. No cross-reference empties a rule: čl. 105 item а cites a non-existent 'члан 29. став 4.'
  (LINT-00108), but its own words ('више од наставним планом и програмом предвиђених часова') are self-contained.
- **impossible_duty**: periods counted from entry into force are only in the original čl. 108 st. 1–3 (six months and
  one year from 6 May 2016; ended 6 November 2016 and 6 May 2017). No amending text inserted a period from 'this law'
  (the edits of 9/20, 8/23 and 6/25 searched for 'снаг', 'snag', 'у року', 'u roku'); the regulations the amendments
  call for (čl. 31 st. 3 minister's act, čl. 68 st. 1 and čl. 68a st. 5 minister's regulations, čl. 26a st. 4 Kurikulum)
  carry no deadline of their own, and čl. 108 st. 2 (the Ministry, regulations 'дефинисани овим Законом') reads as a
  transitional duty for the regulations of the act as enacted, not a BIH-0556 period written into an amendment. Event
  deadlines read: čl. 15 st. 4, 22 st. 4, 28 st. 2, 33 st. 3–4 (consent of the Zavod by 10 October depends on the Zavod:
  slow is not impossible), 46 st. 1–4, 51, 60 st. 2–4, 67 st. 5, 7, 77 st. 2, 80 st. 2–3, 91 st. 3, 94 st. 1: all
  meetable. Considered čl. 31 st. 4 (an interrupted year's lessons 'мора бити надокнађен прије завршетка школске
  године') with the lesson caps of čl. 29 st. 3: in a long disaster ending in summer the make-up could not fit, but the
  Ministry may organise teaching outside the premises and the minister's act regulates 'реализацију наставног плана и
  програма' during the interruption (st. 2–3), so compliance depends on choices the act gives to those bodies; dropped.
  The amending acts' own transitional articles (9/20 čl. 4, 8/23 čl. 9–11, 6/25 čl. 2) were not applied and are not
  read as articles.
- **definition_defect**: definitions.py lists 5 definitions, no circle, no same-scope pair. Read by hand: 'Дијете'
  (čl. 6 st. 1, as framework čl. 16 st. 6); 'Министарство' (čl. 6 st. 2), 'Кантон' (čl. 3 st. 1), 'Педагошки
  стандарди', 'Нормативи' (čl. 12 st. 1), 'елаборат' (čl. 13 st. 1), 'Регистар' (čl. 16 st. 1), 'наставни план и
  програм' (čl. 24 st. 1–3), 'Kurikulum' (čl. 26a), 'годишњи програм' (čl. 33 st. 1), 'ЕМИС' (čl. 68a st. 1), 'родитељи'
  (čl. 70 st. 1), 'Приправник' (čl. 80 st. 1): each defined once. 'школски обвезник' is used (čl. 18 st. 1, 46, 49–51,
  70 st. 10, 101) but never defined: no competing definitions, so no defect. 'основна школа' has a general definition
  (čl. 11 st. 1) and an abbreviation for Assembly-founded public schools (čl. 11 st. 6 '(у даљем тексту: основна
  школа)'); the act itself keeps using the word for all schools (čl. 18 st. 11, 94 st. 1, 95 st. 2 'оснивача приватне
  школе'), which suggests the general reading; an abbreviation slip, not recorded (section 5).
- **gap**: express domain čl. 1 st. 1 ('обављање дјелатности основног одгоја и образовања, оснивање, рад и престанак рада
  основне школе, … права и обавезе ученика …, статус наставника …, стручни надзор, начин именовања и надлежности
  школског органа и тијела'). Considered: no acting director after an early dismissal (čl. 91 st. 1 covers only expiry
  of the mandate), after the acting director's six months (čl. 91 st. 3) or after the temporary board's three months
  (čl. 86 st. 4); čl. 23 applies the 'општи прописи о установама' subsidiarily, and no law on institutions is in corpus,
  so no gap can be claimed. Grade progression (čl. 59) has an outcome in every cell. Appeals against measures not of
  'значајног утицаја' (čl. 67 st. 5): no remedy is itself an outcome. Pupils over 18 (čl. 59 st. 10) go to adult
  education (čl. 19, 25 st. 2; the BPK Zakon o obrazovanju odraslih is not in corpus).
- **temporal_scope**: čl. 113 (in force 6 May 2016, applied from 1 September 2016); čl. 112 ('Ступањем на снагу …,
  односно почетком његове примјене'): the window 6 May–31 August 2016 is spent, and 'односно' reads as correcting to the
  start of application, matching čl. 113. čl. 110 (mandates in office) spent. 9/20 in force 1 August 2020; 8/23 in
  force 8 July 2023, applied from 2023/24 (meta.json); 6/25 in force 12 June 2025, applied from 2025/26. None of the
  cited provisions of C1–C3 was amended; each wording has governed since 2016, and the framework since 2003: both
  govern the witnesses' years (2026–2028).
- **finite_case**: čl. 59 st. 2–9, grade (I, II–IV, V–VIII, IX) × failing grades (0, 1, 2, more than 2) × correction exam
  (June for IX with one, August, passed/failed), by hand: every cell has exactly one outcome (st. 8 is an express
  exception to st. 5 for grade IX). čl. 67 st. 2 measures × grade (item ф only VI–IX) × remedy (st. 5 only for measures
  of 'значајног утицаја'): no cell with two remedies; item ф × framework čl. 12 leads to C3. čl. 28 st. 3–4 (first,
  final, other grades: 180/185/175 working days): disjoint and complete. čl. 102 st. 2 (founder: Assembly, private,
  private with public interest): item ц adds a source to item б, compatible. čl. 11 st. 2, 6 (school types); čl. 104
  items а–ј and čl. 105 items а–г: no conduct named twice with different fines. No two norms map one category to
  different values except the cross-order ones in C1–C2.
- **threshold_grid**: provisions with amounts, counts, ages and dates: ages čl. 6 st. 1 (six by 1 September; nine years;
  child to 18), čl. 6 st. 2 (one year, exceptionally two), čl. 49 st. 2 (to seven or eight), čl. 50 st. 1–2 (ten,
  fourteen), čl. 59 st. 10 (18/21 keep status, 15/19 may lose it); counts čl. 14 st. 1 (15/9/6 classes), čl. 29 st. 3
  (I–III: 4 a day, 20 a week; IV–VI: 6 and 26; VII–IX: 6 and 30), čl. 35 st. 2 (30 pupils), čl. 55 st. 1 (one third of
  lessons), čl. 58 st. 2 (4.50/3.50/2.50/2.00), čl. 59 (failing grades), čl. 76 st. 2–4 (25, 30, 2–6 lessons), čl. 85
  (5 = 2+1+1+1); distance čl. 12 st. 2 (over 4 km); times čl. 28 st. 3–4 (185/175/180 working days; 175/165/170 teaching
  days), čl. 30 st. 1, 3 (four weeks, one more week), čl. 33 st. 3–4 (30 September, 10 October), čl. 46 (May; May to
  September; ten days), čl. 51 (30 June; ten days), čl. 60 (3/3/2 days), čl. 67 st. 5, 7 (7/8 days), čl. 77 (30 working
  days; 30 June), čl. 79 st. 1 (two years), čl. 80 (nine months–two years; twelve months; 80%), čl. 85 st. 6, 86 st. 4,
  90 st. 6–7, 91 st. 3 (four years, three months, four years twice, six months), čl. 89 items ф, г (three, ten years),
  čl. 94 st. 1 (30 days), čl. 108 (six months, one year); fines čl. 104–106.
  **Grid-eligible groups** (two or more provisions sorting the same cases by the same measure):
  (a) **start age (C1)**: BPK čl. 6 st. 1 'до 1. септембра' vs framework čl. 16 st. 2 'do 1. aprila' (date of birth
  against a cut-off in the year of start: BPK born on or before 1 September six years earlier, framework on or before
  1 April); overlap for births 2 April–1 September.
  (b) **deferral length (C2)**: framework čl. 16 st. 4 'jednu godinu' vs BPK čl. 6 st. 2 'једну годину … двије године'
  and čl. 49 st. 2 'седам, односно осам': BPK's band reaches two years where the framework stops at one.
  (c) **failing grades** čl. 59 st. 2 ('једну или више', II–IV), st. 5 ('једну или двије', V–IX), st. 6 ('више од двије',
  V–IX), st. 8 ('једну', IX): bands by grade are complementary, no overlap, no hole.
  (d) **lesson caps** čl. 29 st. 3: three grade bands, complete; čl. 105 item а sanctions the same measure.
  (e) **general success** čl. 58 st. 2: lower bounds only, read as an ordered list (highest band reached), as MH-176 (f).
  (f) **teacher's leave** čl. 77 st. 1 ('најмање 30') vs ZOR čl. 47 st. 1 (20–30): exactly 30 meets both; ZOR čl. 1.
  (g) **trainee period** čl. 80 st. 2 vs ZOR čl. 32 st. 3: settled by 'ako zakonom nije drugačije određeno'.
  The fines are ranges for different addressees and conduct, not thresholds on one measure.
- **joint_compliance**: school board čl. 85 st. 1, 4, 5, 7 (five members: two staff, one parent, one local community,
  one Government; national structure; director, assistant and union president excluded) with framework čl. 51 st. 3–5:
  a board meeting all exists (MH-489 reading; the two staff seats go to other workers). Parents' council čl. 71 st. 2, 5
  (one per class; national and gender structure 'у највећој мјери'): soft, satisfiable. Student council čl. 36 st. 3
  (one per class). School commission čl. 47 st. 1 (psychologist or pedagogue, two class teachers, other associates):
  satisfiable. Teachers' council čl. 97 item а. Director conditions čl. 88 st. 2 items а–е and impediments čl. 89:
  jointly satisfiable. Temporary board čl. 86 st. 3–4: no composition rule beyond čl. 85.

## 5. Mechanical slips (not findings)

- čl. 105 st. 1 item а cites 'члан 29. став 4.'; čl. 29 has three paragraphs, the caps are in st. 3 (LINT-00108).
- čl. 105 numbers its first paragraph '(5)' (meta.json); čl. 11 st. (4)/(5) split inside 'до-/маће'; čl. 102 st. 1 'х)'
  after 'е)'; čl. 98 st. 2 Latin 'q)'; čl. 67 st. 2 item ф 'vi до iX' in Latin letters.
- čl. 94 st. 1 (8/23) 'дужан је року од 30 дана' without 'у'.
- čl. 11 st. 6 abbreviates 'основна школа' to Assembly-founded public schools while the act uses the word for all schools
  (čl. 18 st. 11, 94 st. 1, 95 st. 2).
- čl. 14 st. 2 lets a school be founded with fewer pupils and classes 'од броја утврђеног у Педагошким стандардима', but
  the numbers are in čl. 14 st. 1 item б itself.
- čl. 12 st. 3 'става (1). овог члана'.
- čl. 49 st. 2 (release from enrolment) sits under the heading 'Љекарски прегледи у редовној основној школи', and čl. 50
  st. 1 (late enrolment in a special school) under the special school's medical heading.
- Bodies for regulations mixed: čl. 108 st. 2 'Министарство', čl. 25 st. 5 'Правилник доноси министар', čl. 68 st. 1 and
  čl. 68a st. 5 (8/23) 'министар', čl. 31 st. 3 (9/20) 'министар'.
- čl. 96 st. 3 prints its second sentence ('Исто лице може бити поново именовано …') on a line of its own without a
  number.
- Printing slips: 'развовоја' (čl. 3 st. 2 б), 'финанасијска' (čl. 13 st. 2), 'заједничкиим', 'одговатају' (čl. 24 st. 5,
  6 д), 'озбиљим' (čl. 25 st. 6), 'утврђрна' (čl. 34 st. 4), 'инереса', 'друтву' (čl. 48), 'оганичити' (čl. 70 st. 5),
  'преставника' (čl. 71 st. 2), 'настави план' (čl. 73 st. 1), 'навише' (čl. 86 st. 4), 'одгојног–образовно рада' (čl. 92
  ц), 'функиционисања' (čl. 68a st. 5), 'цне' (čl. 105 ц), 'лие' (čl. 6 st. 1), heading 'основних школе' (čl. 102),
  'У ченику' (čl. 67 st. 1).

## 6. Coverage and what could not be read

Every entry of the act was read in full (115 entries; none empty). The whole framework law (čl. 1–61) was read; BiH
Constitution čl. III, IX; the secondary law and Zakon o radu where they meet (listed in section 1).

Not in corpus, not read: the general law on institutions (čl. 23, subsidiary); the Pedagoški standardi i normativi
(čl. 12, 109); the BPK Zakon o obrazovanju odraslih (čl. 25 st. 2); the Zakon o zaštiti prava pripadnika nacionalnih
manjina (čl. 7 st. 6); the Zakon o učeničkim i studentskim zadrugama (čl. 35 st. 1); the collective agreement (čl. 40
st. 1, 45 st. 2); the Ministry's and minister's bylaws (enrolment, assessment, exams, ethics code, EMIS, surplus staff,
teachers' assessment, director assessment); the amending acts' own transitional articles (9/20 čl. 4, 8/23 čl. 9–11,
6/25 čl. 2), known only from meta.json.

Ambiguous provisions the candidates rest on: framework čl. 16 st. 2 (cut-off reading, C1–C2); BPK čl. 49 st. 2 'седам,
односно осам' (C2, second route only); framework čl. 12 st. 2 'pohađanje' and 'izuzet' (C3).
