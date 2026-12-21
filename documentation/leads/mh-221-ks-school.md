# MH-221: Kanton Sarajevo, Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi: reading and leads

Act: `corpus/canton-sarajevo/zakon-o-odgoju-i-obrazovanju-u-osnovnoj-i-srednjoj-skoli-u-kantonu-sarajevo` ("Zakon o odgoju i
obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo", Službene novine Kantona Sarajevo 27/24; 141 articles; adopted
9 July 2024, published 11 July 2024, in force on the eighth day after publication (19 July 2024), applied "od prvog dana
školske 2024/2025. godine" (čl. 141); never amended, meta.json amendment check to 2026). One act governs primary and
secondary schools. It repeals the KS Zakon o osnovnom odgoju i obrazovanju (23/17 …) and Zakon o srednjem obrazovanju
(23/17 …) "Danom početka primjene" (čl. 140). These are the reader's notes for the parent session. Nothing here is
recorded in `findings/findings.json`.

## 1. Read in full

- **The act, every entry** (čl. 1–141, none empty). I read scope, definitions and aims first (čl. 1 st. 1–5 with tač.
  a–pp of st. 4, čl. 2, čl. 3), then the penal, transitional and final articles (čl. 130–141), then čl. 4–129 in order.
  I also read `meta.json`: the printing slips ('Ministartsva', 'Nastavni planje', 'pečetka', 'može ima', the three
  spellings of the board chair in čl. 106), the rejoined lines and the amendment check.
- **State framework law 18/03, every article** (Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini,
  Službeni glasnik BiH 18/03, čl. 1–61): binding words (čl. 1 st. 16–17, čl. 59 st. 3), catchment area (čl. 12),
  recognition (čl. 13), starting age, free compulsory education and 'dijete' (čl. 16), religion (čl. 9), parents
  (čl. 22–28), public and private schools (čl. 29–33), common core (čl. 42–45), board, director, councils (čl. 50–55),
  protection of rights (čl. 57–58).
- **State framework law 63/08, every article** (Okvirni zakon o srednjem stručnom obrazovanju i obuci u BiH, čl. 1–25),
  in particular čl. 2 tač. b, d, čl. 7, čl. 8 st. 5, čl. 9 st. 2, čl. 11 st. 2, čl. 13–14, čl. 15–18, čl. 24.
- **State framework law 88/07** (preschool), where the school act touches preschool: toc, čl. 3, čl. 16 st. 1 (the
  compulsory year before school), čl. 41, čl. 51 (search over the whole act for 'škol'/'obavez').
- **FBiH Zakon o upravnom postupku** (2/98, 48/99, 61/22): čl. 1, 2, 3, 222, 227, 236 (for the appeal periods).
- **FBiH Zakon o radu** (26/16, 89/18, 23/20, 44/22, 39/24): čl. 1, čl. 34 (stručno osposobljavanje bez zasnivanja
  radnog odnosa, cited by KS čl. 100 st. 4), čl. 168 (dormant rights of holders of public office, against KS čl. 99 st. 4).
- **KS Zakon o visokom obrazovanju** (36/22, 28/25) where the acts meet: čl. 13 (access to higher education, against KS
  čl. 22 st. 4 and čl. 61 st. 3); a search for 'matur', 'srednj… škol', 'nastavničk', 'pedagošk' found no other meeting
  point.
- **Existing findings read**: the 34 findings against 18/03, the 10 against 63/08 and the 22 against 88/07 (titles and
  status); in full or in the parts that decide a reading: BIH-0352 (Brčko foreign pupils), BIH-0785 (ŽZH board with no
  local-community member), BIH-0727 (BPK two-year deferral), BIH-0783 and BIH-0782 (ŽZH catchment area and disciplinary
  transfer), BIH-0552 (ZP deferral without parents), BIH-0259 rejected_reason (MH-489's reading of 'ravnopravna
  zastupljenost'), BIH-0353 rejected_reason (63/08 čl. 16 st. 2 prevails over 18/03 čl. 51 st. 3 for vocational boards),
  BIH-0661 (TK foreign-language teaching), BIH-0381 (USK three-day disciplinary appeal against ZUP čl. 227), the titles of
  BIH-0382/0383 and of the ZUP appeal-period group, and BIH-0409/BIH-0556 (impossible_duty shape) and BIH-0697 (ZDK, the
  model of C1). The KS act has no finding yet.
- **Tool output** (leads only): `$TMPDIR/mh221/definitions.txt`, `reading_leads.txt`, `triage.jsonl` (section 5).

## 2. Proposed candidates

Twelve candidates. C1–C9 are of shapes already recorded for other cantons (named in each), on a different act. C10 and
C11 are internal. **Reading-dependent** (they stand or fall on one contested reading, written in their doubts): C3, C11,
C12. C8 and C9 also carry a decisive doubt shared with their precedents.

All quotes were checked with `python3 scripts/show.py article`. "KS" is the act of this file (27/24); "18/03" and
"63/08" are the state framework laws.

### C1. School-starting age: 5½ by 1 March (KS) vs six by 1 April (framework)

Title: *School-starting age: compulsory education begins in the calendar year in which the child turns six by 1 April,
one year earlier only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju
čl. 16 st. 2, 4) vs Kanton Sarajevo makes every child who is five and a half by 1 March of the current year a 'školski
obveznik', enrols the obveznici in February, obliges the parent to enrol the child and fines a parent who does not (Zakon
o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 63 st. 3, čl. 65 st. 1, čl. 118 st. 4, čl. 133
st. 8)*.

- Kind: `duty_conflict`. Scope: `entity_vs_state`. Severity: **high** (every child born 2 April–1 September, every year).
- Mirrors BIH-0697 (ZDK, the identical '5 godina i 6 mjeseci … do 1. marta' rule) and BIH-0258 (USK, certified).

Norms:

1. 18/03 čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest
   godina života"
2. 18/03 čl. 16 st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim
   stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja,
   ukoliko je to u najboljem interesu djeteta."
3. KS čl. 63 st. 3: "Školskim obveznikom redovne osnovne škole smatra se dijete koje do 1. marta tekuće godine navrši pet
   i po godina života."
4. KS čl. 65 st. 1: "Upis u redovnu osnovnu školu obavlja se u februaru na osnovu spiskova školskih obveznika koje
   školama dostavlja nadležni organ općine na čijoj teritoriji se škola nalazi, najkasnije do početka upisnog roka."
5. KS čl. 118 st. 4: "Roditelj je dužan upisati dijete u školu u skladu sa čl. 63., 65., 66. i 67. ovog zakona"
6. KS čl. 133 st. 8: "Novčanom kaznom od 500 KM do 700 KM kaznit će se za prekršaj roditelj djeteta ako ne upiše dijete u
   školu, odnosno ako dijete redovno ne pohađa nastavu (čl. 63., 65., 66. i 67. ovog zakona)."
7. The school's duty: KS čl. 62 st. 2 ("… u vezi sa kojim je obaveza škole upisati djecu kao školske obveznike …") and
   čl. 133 st. 3 tač. e (fine if the school "ne upiše školske obveznike sa svog školskog područja (član 65. ovog
   zakona)").
8. Binding words: 18/03 čl. 1 st. 16 ("nadležne obrazovne vlasti) … obavezni su primjenjivati i poštivati principe i norme
   utvrđene ovim zakonom") and čl. 59 st. 3 ("Svi zakoni u entitetima, kantonima i Brčko Distriktu BiH, kao i drugi
   odgovarajući propisi iz oblasti obrazovanja uskladit će se s odredbama ovog zakona").

Reasoning.

- **How KS reads.** 'do 1. marta tekuće godine navrši pet i po godina' is a cut-off: a child is an obveznik of year Y if it
  is born on or before 1 September of Y−6. Enrolment is in February of Y (čl. 65 st. 1), from the municipal list (čl. 132
  st. 2 tač. b).
- **How the framework reads.** On the cut-off reading certified in BIH-0289, BIH-0551 and BIH-0258, compulsory education
  begins in the first year by whose 1 April the child is six (born on or before 1 April of Y−6). An earlier start is the
  'jednu godinu ranijeg … početka' of st. 4, only on the parents' initiative or with their consent.
- **Witness.** A child born on 15 May 2020 in Sarajevo; the parents ask for nothing; the enrolment commission (čl. 64
  st. 1) finds it mature. KS: five and a half on 15 November 2025, so an obveznik of 2026; the parent must enrol it in
  February 2026 (čl. 118 st. 4, fine čl. 133 st. 8) and the school must take it (čl. 62 st. 2, fine čl. 133 st. 3 tač. e).
  Framework: six on 15 May 2026, after 1 April, so compulsory education begins in 2027. Enrolling in 2026 without the
  parents' initiative or consent is an earlier start the framework does not allow; not enrolling breaks KS and is fined.
- **Exceptions considered.** KS čl. 63 st. 6 (temporary release "Na osnovu mišljenja komisije") is a discretion ("može
  se"); the default duty stands for a child the commission finds mature. čl. 63 st. 4–5 concern an earlier start on the
  parents' written request (see C2).
- **Controls.** Born February 2020: both start in 2026. Born 15 October 2020 (five and a half on 15 April 2026): both
  start in 2027.
- **Priority.** Two legal orders; neither specialis nor posterior orders them; no clause of either act defers to the
  other. The KS act never names the Okvirni zakon, but its čl. 29 st. 1 ties the plans to the common core 'na način
  propisan od Agencije' and it copies framework čl. 9 (KS čl. 8 st. 1–4), čl. 41 (KS čl. 5), čl. 5 st. 2 (KS čl. 75
  st. 4), čl. 51 st. 5 (KS čl. 106 st. 16) nearly word for word. Whether the State may bind the cantons in education is
  left open, as in the precedents.

Doubts.

1. KS čl. 63 st. 2 ("obavezno je za svu djecu, od šeste do 15. godine života") is a loose statement of the band, as
   MH-176 read ZDK čl. 5 st. 5 and BIH-0258 read USK; it does not fix the year of the start.
2. Whether 'do 1. marta' is inclusive moves only the edge day.
3. The enrolment rulebook (čl. 64 st. 1) is not in corpus and cannot change the law's words.

### C2. Enrolment up to two years before the framework's start (čl. 63 st. 4–5)

Title: *Earlier start of compulsory education: the competent authorities may allow one year of earlier start, on the
parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs Kanton
Sarajevo lets a school enrol, on the parents' written request and 'Izuzetno, uz stručno mišljenje komisije koju imenuje
Ministarstvo', a child 'koje šest godina života puni poslije kraja kalendarske godine', with no lower limit (Zakon o
odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 63 st. 4, 5)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **medium** (exceptional cases, on request).
- Mirrors BIH-0727 (BPK, two years of deferred start) in the other direction.

Norms:

1. 18/03 čl. 16 st. 2 and st. 4 (as in C1).
2. KS čl. 63 st. 4: "Škola koja ima odgovarajuće prostorne i kadrovske uvjete može omogućiti upis u školu djetetu koje je
   mlađe od utvrđene starosne dobi predviđene za početak obaveznog odgoja i obrazovanja, uz pismeni zahtjev roditelja i
   ako škola, nakon što razmotri preporuke komisije za upis učenika u prvi razred osnovne škole iz člana 64. stav (1) ovog
   zakona, da mišljenje da je to u najboljem interesu djeteta."
3. KS čl. 63 st. 5: "Upis djeteta u osnovnu školu iz stava (4) ovog člana može se izvršiti samo ako dijete do kraja
   kalendarske godine puni šest godina života. Izuzetno, uz stručno mišljenje komisije koju imenuje Ministarstvo može se
   izvršiti upis djeteta koje šest godina života puni poslije kraja kalendarske godine."

Reasoning.

- The framework's only departure from st. 2 is one year (st. 4). KS st. 5 first sentence keeps early enrolment within one
  year; its second sentence removes the bound.
- **Witness.** A child born on 15 May 2021; the parents ask in February 2026 for enrolment in 2026/27; a commission
  appointed by the Ministry gives a favourable opinion; the school enrols it in September 2026 (age 5 years 3 months).
  KS permits it (st. 4, st. 5 second sentence: six on 15 May 2027, after the end of 2026). Framework (cut-off reading):
  first year by whose 1 April the child is six is 2028; st. 4 permits 2027 at the earliest. A start in 2026 is permitted by
  no provision of the framework.
- **Controls.** Born 15 January 2021, enrolled 2026: framework start 2027, so one year early: both allow it (on the
  parents' initiative). Born 15 November 2020, enrolled 2026 under st. 5 first sentence: one year early under both.
- **Not C1.** The witness's parents ask for the early start; the collision is the length alone (as BIH-0727 against
  BIH-0726).
- **Priority** as in C1.

Doubts.

1. 'jednu godinu' read as the framework's limit (the reading BIH-0727 rests on).
2. The deciding body: KS lets the school decide (st. 4), the framework names 'Nadležne obrazovne vlasti' (BIH-0290 found a
   school commission is not one). The witness does not need this; a separate collision on the body may exist for every
   early enrolment.
3. Measured against KS's own start (C1), the witness is only one year early; the collision is with the framework's start
   year.

### C3 (reading-dependent). Release from enrolment on the commission's opinion, without the parents (čl. 63 st. 6)

Title: *Deferring the start of compulsory education: only by the competent authorities on the parents' initiative or with
their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 4) vs in Kanton Sarajevo 'Na osnovu mišljenja
komisije' a 'školski obveznik može se privremeno osloboditi upisa u redovnu školu, najdalje do navršenih sedam godina
života', with no request or consent of the parents (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu
Sarajevo čl. 63 st. 6, čl. 64 st. 1)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **medium**.
- Mirrors BIH-0290 (RS, certified) and BIH-0552 (ZP, certified).

Norms:

1. 18/03 čl. 16 st. 2 and st. 4 (as in C1).
2. KS čl. 63 st. 6: "Na osnovu mišljenja komisije iz člana 64. stav (1) ovog zakona, školski obveznik može se privremeno
   osloboditi upisa u redovnu školu, najdalje do navršenih sedam godina života."
3. KS čl. 64 st. 1: "Procjenu zrelosti djeteta za polazak u osnovnu školu vrši komisija za upis učenika u prvi razred na
   osnovu propisa kojeg donosi Ministarstvo na prijedlog Instituta." (st. 2: the director appoints it for each year.)

Reasoning.

- **Witness.** A child born on 10 January 2020 (six on 10 January 2026; five and a half on 10 July 2025): under both laws
  compulsory education begins in 2026. The parents want enrolment in February 2026. The school's commission finds the
  child not mature; on its opinion the child is released until seven and enrolled in 2027. KS permits the release; the
  framework allows a deferred start only 'na inicijativu ili uz saglasnost roditelja' (read a contrario, as in BIH-0290
  and BIH-0552), and only by the competent authorities.
- **Contrast.** ZDK čl. 43 st. 3 required the parents' written request (MH-176 dropped it); KS st. 6 names none.
- **Controls.** With the parents' request or consent: no collision on the parents (the body remains a doubt).
- **Priority** as in C1.

Doubts.

1. **The decisive reading.** 'privremeno osloboditi upisa' may mean only a release from the parents' duty to enrol (the
   parents could still enrol the child), not a bar. Then nothing defers the child against the parents' will and there is
   no collision. Against it: the commission assesses maturity 'za polazak u osnovnu školu' (čl. 64 st. 1), which reads
   as a gate, and the act gives no route for parents to override the commission. The text does not settle it.
2. Who releases is unnamed (the school, presumably); the rulebook of čl. 64 st. 1 is not in corpus and may require the
   parents' consent, which a bylaw could add without removing the law's permission.
3. 'najdalje do navršenih sedam godina' allows at most about one year for this witness; a two-year deferral is not
   reachable (a child five and a half by 1 March is under 7 by the next year's enrolment), so this is not a BIH-0727
   analogue.

### C4. Enrolment outside the catchment area with the Ministry's consent, no conditions (čl. 62 st. 7)

Title: *Leaving the catchment-area school: attendance at the area school is compulsory, an exemption only by the
competent ministry, on the parents' request, in exceptional cases where needed to protect the child's rights (Okvirni
zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1–3) vs Kanton Sarajevo lets a public school enrol a pupil resident in
another catchment area 'samo uz prethodnu saglasnost Ministarstva', with no condition on the reason (Zakon o odgoju i
obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 62 st. 7)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **medium**.
- Mirrors BIH-0659 (TK, Ministry consents on wider grounds) and BIH-0783 (ŽZH); BIH-0298 (RS) certified.

Norms:

1. 18/03 čl. 12 st. 1: "Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja nastave
   upisuju se u školu u upisnom području u kojem su nastanjeni."
2. 18/03 čl. 12 st. 2: "Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili je izuzet od
   pohađanja škole kao što je to predviđeno ovim zakonom."
3. 18/03 čl. 12 st. 3: "Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti
   od obaveze pohađanja određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da
   je to najbolje u interesu djeteta."
4. KS čl. 62 st. 7: "U školu kao javnu ustanovu može se upisati i učenik koji ima prebivalište na području druge
   općine/školskog područja na teritoriji Kantona, odnosno na teritoriji BiH, samo uz prethodnu saglasnost Ministarstva,
   pri čemu prednost upisa imaju učenici koji pripadaju školskom području škole."
5. Context: KS čl. 62 st. 1–3 (area by residence, fixed by the municipal council, nearest-school principle), čl. 76 st. 4
   tač. b (a pupil who attends a school outside its area).

Reasoning.

- The body is the right one (the cantonal Ministry). The collision is the condition: KS names none, the framework allows
  the exemption only 'u iznimnim slučajevima' where it 'je … potrebno da bi se zaštitila prava djeteta'.
- **Witness.** Parents resident in the catchment area of public primary school A (Novi Grad) ask that their first-grader
  be enrolled in school B (Centar), near their workplace; there is no threat to the child's rights; the Ministry consents
  and B, having places after its own area's children, enrols the child. KS permits it; under the framework attendance at A
  is compulsory and the case is neither exceptional nor needed to protect the child's rights.
- **Controls.** Consent given to protect the child's rights in an exceptional case: lawful under both. A private school
  (KS čl. 62 st. 6; framework st. 2): no collision.
- **Priority** as in C1.

Doubts.

1. The Ministry may apply the framework's test when it consents; the KS permission is still wider than the framework's.
2. As in BIH-0298: framework čl. 50 leaves the organisation of schools to cantonal law; but čl. 12 states the rule and
   names its only exemption.
3. KS does not say 'na zahtjev roditelja'; enrolment is on the parents' application in practice, so this is not relied on.

### C5. Disciplinary transfer to 'drugu najbližu osnovnu školu' (čl. 94 st. 2 tač. f, st. 3–4)

Title: *Moving a pupil of compulsory school age to another school: attending the particular school is compulsory, an
exemption only as the framework law provides, by the competent ministry on the parents' request in exceptional cases
(Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1–3) vs Kanton Sarajevo lets the teachers' council impose on
a pupil of grades V–IX the measure 'premještaj u drugu najbližu osnovnu školu na području općine, odnosno Kantona', which
the nearest school must accept, the school board deciding the appeal finally (Zakon o odgoju i obrazovanju u osnovnoj i
srednjoj školi u Kantonu Sarajevo čl. 94 st. 2 tač. f, st. 3, 4, čl. 95 st. 1, 5)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **medium**.
- Mirrors BIH-0728 (BPK, grades VI–IX) and BIH-0782 (ŽZH, any grade, board final).

Norms:

1. 18/03 čl. 12 st. 1–3 (as in C4).
2. KS čl. 94 st. 2 tač. f: "mjera "premještaj u drugu najbližu osnovnu školu na području općine, odnosno Kantona""
3. KS čl. 94 st. 3: "Mjera premještanja u drugu najbližu školu na području općine, odnosno Kantona, može se izreći dva puta
   samo za učenike od petog do devetog razreda osnovne škole, isključivo nakon što su prethodno preduzete sve
   odgojno-obrazovne metode u korekciji ponašanja učenika."
4. KS čl. 94 st. 4: "Najbliža osnovna škola iz stava (3) ovog člana, obavezna je primiti učenika kome je, nakon konačnog
   rješenja, izrečena odgojno-disciplinska mjera premještaj u drugu najbližu osnovnu školu."
5. KS čl. 95 st. 1: "Odgojno-disciplinske mjere iz člana 94. stav (2) tač. d), e), f) i g) ovog zakona izriče nastavničko
   vijeće posebnim rješenjem."
6. KS čl. 95 st. 5: "Odluka Školskog odbora je konačna i na istu nije dopuštena žalba, ali se može pokrenuti upravni spor
   pred nadležnim sudom u Sarajevu u roku od 30 dana od dana prijema odluke."

Reasoning.

- **Witness.** A seventh-grader of public primary school A in Novo Sarajevo, living in A's catchment area, repeatedly
  fights after every educational method has been tried; the teachers' council transfers him to school B, the nearest other
  school, whose area does not include his home; the board rejects the parents' appeal; B must admit him (st. 4). KS
  allows the transfer; the framework makes attendance at A compulsory, with only the private-school route and the
  ministry's exemption on the parents' request. Neither applies.
- **Controls.** Transfer to another class of A (čl. 94 st. 2 tač. e); a move on the parents' request granted by the
  Ministry under the framework's test: no collision. A grade IV pupil: KS does not allow the measure (st. 3).
- **Priority** as in C1.

Doubts (as BIH-0728, BIH-0782): framework čl. 12 may be read as a rule on enrolment leaving school discipline to
cantonal law (čl. 50, 55), against which st. 2 speaks of attendance and closes the exemptions with 'kao što je to
predviđeno ovim zakonom'; whether a disciplinary transfer is an 'izuzeće'; the Ministry's rules on measures (čl. 94 st. 9)
are not in corpus.

### C6. Foreign pupils without residence in the Canton co-finance their education (čl. 129 st. 2)

Title: *Foreign pupils in public primary schools of Kanton Sarajevo: compulsory education is free and free primary
education is provided to all children (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 5, 6) vs 'Učenici strani
državljani, koji nemaju prebivalište na teritoriji Kantona, obavezni su sufinansirati troškove obrazovanja u školi kao
javnoj ustanovi u skladu sa odlukom Vlade Kantona' (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu
Sarajevo čl. 129 st. 2)*.

- Kind: `duty_conflict` (BIH-0352 encoded its Brčko twin as `permission_conflict`, a permission to charge; KS words it as
  the pupils' duty, 'obavezni su sufinansirati'). Scope: `entity_vs_state`. Severity: **medium**.
- Mirrors BIH-0352 (Brčko, candidate). Stronger here: BIH-0352 turns on whether Brčko čl. 61 reaches primary school at all
  (it sits in the chapter on secondary enrolment); KS čl. 129 sits in the finance chapter, right after st. 1, which covers
  every public school, primary and secondary.

Norms:

1. 18/03 čl. 16 st. 5: "Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje osigurava se svoj djeci."
2. 18/03 čl. 16 st. 6: "Dijete u smislu ovog zakona je svaka osoba do navršene osamnaeste godine života."
3. KS čl. 129 st. 1: "Redovno obrazovanje učenika u školi, kao javnoj ustanovi, je besplatno dok je plaćanje školarine u
   privatnim školama regulirano odlukom osnivača i internim aktima škole kao ustanove."
4. KS čl. 129 st. 2: "Učenici strani državljani, koji nemaju prebivalište na teritoriji Kantona, obavezni su sufinansirati
   troškove obrazovanja u školi kao javnoj ustanovi u skladu sa odlukom Vlade Kantona."
5. Context: KS čl. 9 st. 5 (foreigners, stateless persons and persons under international protection 'imaju pravo na
   sticanje obrazovanja u skladu sa ovim zakonom i važećim propisima' when staying longer than three months).

Reasoning.

- **Witness.** A nine-year-old foreign national living with his parents in Sarajevo on a temporary residence permit (no
  'prebivalište' in the Canton), attending the fourth grade of a public primary school. KS: he must co-finance the costs of
  his education as the Government's decision sets. Framework: his compulsory education is free. Paying (and the school
  charging) and free compulsory education exclude each other.
- **Control.** The same child with a 'prebivalište' in the Canton, or a domestic child: free under both. A foreign pupil of
  a public secondary school: 18/03 čl. 17 st. 2 makes secondary education free only 'u skladu sa zakonom', so no
  collision (KS čl. 63 st. 7 makes secondary education compulsory, but that paragraph is suspended by čl. 135 st. 10).
- **Priority** as in C1. Within KS, st. 2 is the special rule against st. 1 (settled there).

Doubts.

1. The Government's decision (amount, exemptions) is not in corpus; it may set no charge or exempt primary pupils. The law
   itself imposes the duty.
2. Whether 'troškovi obrazovanja' include tuition-like charges or only extra costs (as BIH-0352 doubt 3); the words are
   general.
3. Whether a foreigner can hold a 'prebivalište' (permanent residence); this narrows the class but the witness, on a
   temporary permit, is in it.
4. KS čl. 3 st. 1 tač. a (aim: equal right 'bez obzira na … nacionalnost … ekonomski status') was weighed for an
   `inverted_rule` and not proposed: 'nacionalnost' is not citizenship and charging is not denying the right.

### C7. Board of a public school founded by a religious community: no local-community member (čl. 106 st. 6)

Title: *Board of a public school founded by a religious community or church: members chosen from staff, founder, local
community and parents 'po principu ravnopravne zastupljenosti predstavnika navedenih struktura' (Okvirni zakon o osnovnom
i srednjem obrazovanju čl. 51 st. 1, 3) vs Kanton Sarajevo fixes four members, one each for the founder, the Ministry,
the parents and the staff, with no member for the local community (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj
školi u Kantonu Sarajevo čl. 106 st. 6, 8)*.

- Kind: `duty_conflict`. Scope: `entity_vs_state`. Severity: **medium** (every board of such a school; few schools).
- Mirrors BIH-0785 and BIH-0787 (ŽZH: a Government member displaces the local community), on MH-489's reading
  (BIH-0259 rejected_reason: every group represented, none more than one ahead).

Norms:

1. 18/03 čl. 51 st. 1: "Svaka škola ima školski odbor."
2. 18/03 čl. 51 st. 3: "Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne zajednice i
   roditelja, u skladu sa zakonom propisanom procedurom, a po principu ravnopravne zastupljenosti predstavnika navedenih
   struktura."
3. KS čl. 106 st. 6: "Izuzetno iz st. (2), (3) i (4) ovog člana školski odbor škole, srednjoškolskog i školskog centra kao
   javne ustanove koju je osnovala vjerska zajednica odnosno crkva samostalno ili sa drugim pravnim ili fizičkim licem broji
   četiri člana i to: jedan predstavnik osnivača - predsjednik, jedan predstavnik Ministarstva, jedan predstavnik roditelja
   učenika škole i jedan predstavnik radnika škole."
4. KS čl. 106 st. 8: "Članove školskog odbora škole kao javne ustanove, na osnovu javnog konkursa, imenuje i razrješava
   Vlada …"
5. KS čl. 11 st. 2 (a religious community may found a school as a public institution when the Assembly finds a public
   interest).

Reasoning.

- **Control inside KS.** The ordinary public school board (st. 2–4: founder's representative proposed by the Ministry,
  municipality or City, parent, worker; čl. 107 st. 1) is one member per group: it meets čl. 51 st. 3.
- **Witness.** A public secondary religious school (čl. 22 st. 2 tač. d) founded by a religious community alone. The
  Government appoints four members into the seats st. 6 fixes: founder, Ministry, parent, worker. None represents the local
  community; with four fixed seats no board the act allows meets the framework.
- **Priority** as in C1. Within KS, st. 6 is an express exception to st. 2–4.

Doubts.

1. KS čl. 11 st. 3 leaves to a Government–community contract (not in corpus) 'pitanja, koja se odnosi na izbor i
   imenovanje organa upravljanja', and st. 4 applies the act's other provisions 'osim u dijelovima utvrđenim u stavu (3)'.
   If composition is part of 'izbor i imenovanje', the contract may govern instead of st. 6 (and could include a local
   member). Composition is a separate matter from election and appointment, and st. 6 names these schools expressly.
2. Framework čl. 31 st. 1 counts 'vjerske škole' among private schools; čl. 51 st. 1 still covers 'Svaka škola'.
3. As BIH-0785: if 'iz reda … lokalne zajednice' meant residents, a Ministry member living locally would meet both; the
   framework asks for 'predstavnika navedenih struktura'.

### C8. Programmes of other states and international programmes in public schools (čl. 32 st. 1–2)

Title: *Plans not covering the common core: 'Samo međunarodne privatne škole mogu imati nastavne planove i programe koji u
potpunosti ne pokrivaju zajedničko jezgro', which every public and private school must apply (Okvirni zakon o osnovnom i
srednjem obrazovanju čl. 31 st. 2, čl. 42) vs Kanton Sarajevo lets any school that meets the legal conditions, a public
school included, realise 'nastavni planovi i programi drugih država, asocijacija država ili međunarodni programi'
with the Ministry's consent, with no condition on the common core, and makes the diplomas equivalent (Zakon o odgoju i
obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 32 st. 1, 2, čl. 129 st. 3)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **medium**.
- New shape (no finding against 18/03 čl. 31 st. 2 yet).

Norms:

1. 18/03 čl. 31 st. 2: "Samo međunarodne privatne škole mogu imati nastavne planove i programe koji u potpunosti ne
   pokrivaju zajedničko jezgro nastavnih planova i programa."
2. 18/03 čl. 42: "U svim javnim i privatnim školama u Bosni i Hercegovini uspostavit će se i primjenjivati zajedničko
   jezgro nastavnih planova i programa."
3. KS čl. 32 st. 1: "U školi koja ispunjava uslove predviđene pozitivno pravnim propisima mogu se realizirati nastavni
   planovi i programi drugih država, asocijacija država ili međunarodni programi, isključivo uz saglasnost Ministarstva."
4. KS čl. 32 st. 2: "Diploma/svjedodžba/druga isprava stečena po nastavnom planu i programu iz stava (1) ovog člana
   ekvivalentna je diplomi/svjedodžbi/drugoj ispravi stečenoj po nastavnom planu i programu odgovarajuće škole u Kantonu."
5. KS čl. 129 st. 3: "U troškovima školovanja učenika po programima drugih država i međunarodnim programima u javnim
   ustanovama koje realiziraju međunarodne programe participiraju njihovi roditelji …" (the act presupposes public schools
   running them).
6. Context: KS čl. 29 st. 1 makes the common core compulsory for "Nastavni planovi i programi iz člana 28" (the cantonal
   plans the Ministry adopts), not for the programmes of čl. 32.

Reasoning.

- **Witness.** A public gymnasium in Sarajevo (a school as public institution) realises, with the Ministry's consent and
  an agreement under čl. 32 st. 5, another state's secondary programme for one class; the programme does not cover the BiH
  common core in full. KS permits it and makes the diploma equivalent; under the framework a public school may not have a
  plan that does not fully cover the common core (only an international private school may).
- **Controls.** A private international school with the same programme: both allow it. A public school whose programme
  covers the common core (or adds it): no collision. KS čl. 31 (a school or class organised by another state, which must
  teach the national group of subjects to BiH citizens) is a foreign-state school, arguably an international private
  school; not relied on.
- **Priority** as in C1.

Doubts.

1. 'uslove predviđene pozitivno pravnim propisima' in čl. 32 st. 1 might be read to import the framework's common-core
   rule (positive law includes 18/03). The words qualify the school ('U školi koja ispunjava uslove'), not the programme.
2. Whether a given programme fails to cover the common core is a fact; the KS permission reaches such programmes because
   it sets no condition. The candidate needs only that the act permits it.
3. The common core agreement (18/03 čl. 43 st. 3) is not in corpus.

### C9. Appeal against a disciplinary measure of the teachers' council: three days (KS) vs 15 days (ZUP)

Title: *Appeal against the teachers' council's decision imposing a council reprimand, a transfer to another class or
school, or exclusion from secondary school: 15 days (FBiH Zakon o upravnom postupku čl. 227 st. 1) vs 'u roku od tri dana
od dana dostavljanja rješenja', the board dismissing a late appeal (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj
školi u Kantonu Sarajevo čl. 95 st. 1, 2, 3 tač. a, 5)*.

- Kind: `duty_conflict`. Scope: `law_vs_law` (FBiH law against cantonal law; the precedents use the same). Severity:
  **medium**.
- Mirrors BIH-0381 (USK secondary, three days, the same measures) and BIH-0382 (USK primary transfer, 48 hours).

Norms:

1. ZUP čl. 227 st. 1: "Žalba protiv rješenja se podnosi u roku od 15 dana, ako zakonom nije drugačije određeno."
2. ZUP čl. 1 st. 3: "Po ovom zakonu dužna su postupati i poduzeća (društva), ustanove i druga pravna lica kad u obavljanju
   javnih ovlasti … koje su im povjerene zakonom … rješavaju u upravnim stvarima."
3. KS čl. 95 st. 1 (as in C5): measures d–g by 'posebnim rješenjem' of the teachers' council.
4. KS čl. 95 st. 2: "Na rješenje o izricanju odgojno-disciplinskih mjera iz stava (1) ovog člana, učenik, odnosno njegov
   roditelj može izjaviti žalbu školskom odboru škole u roku od tri dana od dana dostavljanja rješenja."
5. KS čl. 95 st. 3 tač. a: "odbacuje žalbu kao nedopuštenu, neurednu ili neblagovremenu, i potvrđuje odluku nastavničkog
   vijeća,"
6. KS čl. 95 st. 5 (final decision, administrative dispute within 30 days).
7. Context: ZUP čl. 2 (deviation 'samo izuzetno, posebnim federalnim zakonom'), čl. 222 st. 2 ('Pravo žalbe protiv
   prvostepenog rješenja kantonalnih organa uprave i ustanova koja se donose na osnovu zakona kantona uređuje se zakonom
   kantona'), čl. 236 st. 1–2.

Reasoning.

- **Witness.** A secondary pupil is excluded ('isključenje iz srednje škole', čl. 94 st. 2 tač. g) by a decision delivered
  on Monday 2 March 2026; the parent appeals on Friday 6 March. KS: the three days ended on 5 March; the board must dismiss
  the appeal as late (st. 3 tač. a) and the exclusion becomes final. ZUP: the appeal is in time (to 17 March) and the board
  must decide on the merits (čl. 236 st. 2). No decision of the board honours both.
- **Why the ZUP applies.** The school decides a pupil's status by 'rješenje' under public powers given by the law, with a
  second instance and an administrative dispute (čl. 95 st. 1, 5): ZUP čl. 1 st. 3. The KS act has no clause applying or
  excluding the ZUP.
- **Priority.** Different legal orders; the ZUP period yields 'ako zakonom nije drugačije određeno'. Whether a cantonal law
  is such a 'zakon' is the open question BIH-0381 sets out (čl. 2 and čl. 1 st. 2 point to federal law only; čl. 222 st. 2
  points the other way). Apply whatever the parent decides for BIH-0381 consistently.

Doubts: the reading of 'zakonom' in ZUP čl. 227 st. 1 (decisive, shared with BIH-0381); whether the Federation can bind
cantonal procedure at all (a competence question noted in BIH-0381).

### C10. A secondary pupil transferring in the last two months: struck off within seven days (čl. 69 st. 3) vs no withdrawal later than two months before the end of teaching (čl. 72 st. 2)

Title: *Pupil of a secondary school transferring to another school with the same programme in the last two months of
teaching: 'Škola iz koje učenik odlazi ispisuje učenika u roku od sedam dana od dana prijema obavijesti o upisu učenika u
drugu školu' (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 69 st. 3) vs 'Učenik iz
stava (1) ovog člana [kada prelazi u drugu srednju školu] može se ispisati iz škole najkasnije dva mjeseca prije završetka
nastave u drugom polugodištu' (čl. 72 st. 1 tač. a, st. 2)*.

- Kind: `duty_conflict`. Scope: `intra_act`. Severity: **low** to **medium** (a real, recurring but narrow case).

Norms (KS):

1. čl. 69 st. 1: "Prelazak učenika koji nije posljedica odgojno-disciplinske mjere iz jedne škole u drugu koja ostvaruje
   isti obrazovni program, vrši se na osnovu pisanog akta - prevodnice, uz obavezu škole iz koje učenik prelazi da u roku
   od dva dana od dana prijema zahtjeva za izdavanje prevodnice, elektronskim ili putem pošte dostavi prevodnicu školi u
   koju učenik prelazi."
2. čl. 69 st. 3: "Škola iz koje učenik odlazi ispisuje učenika u roku od sedam dana od dana prijema obavijesti o upisu
   učenika u drugu školu."
3. čl. 72 st. 1: "Učenik se može ispisati iz škole: a) kada prelazi u drugu srednju školu i b) u drugim opravdanim
   slučajevima u skladu sa aktom koji donosi Ministarstvo."
4. čl. 72 st. 2: "Učenik iz stava (1) ovog člana može se ispisati iz škole najkasnije dva mjeseca prije završetka nastave u
   drugom polugodištu."
5. Context: čl. 115 st. 3 tač. g (the teachers' council considers requests 'za prelazak učenika iz jedne srednje škole u
   drugu shodno čl. 69., 70. i 71.', so čl. 69 reaches secondary schools); čl. 44 st. 5, 7, 12 (teaching ends 'najkasnije do
   30. juna', 37 working weeks, a four-week winter break 'u pravilu').

Reasoning.

- **Witness.** A second-year pupil of public gymnasium A moves house in May 2026. On 18 May the parents ask for a
  prevodnica, which A sends within two days (čl. 69 st. 1); gymnasium B (same programme) enrols the pupil and notifies A on
  21 May (čl. 69 st. 2). čl. 69 st. 3 obliges A to strike the pupil off by 28 May. Teaching in 2025/26 ends no earlier than
  mid-June (37 working weeks from 1 September plus four weeks of winter break) and no later than 30 June (čl. 44 st. 5,
  unless the calendar provides otherwise), so two months before its end fell in April at the latest. čl. 72 st. 2 forbids
  striking off a pupil 'kada prelazi u drugu srednju školu' after that date. Striking off and not striking off exclude
  each other; keeping the pupil also leaves him enrolled in two schools.
- **Priority.** One act, one date. The conditions cross: čl. 69 st. 3 also covers primary transfers and any time of year;
  čl. 72 st. 2 also covers 'drugi opravdani slučajevi'. Neither is a subset of the other, so specialis does not decide (as
  BIH-0554/BIH-0698). No express clause.
- **Controls.** The same transfer in March: both allow (and čl. 69 st. 3 requires) the striking off. A primary-school
  transfer in May: only čl. 69.

Doubts.

1. Reconciling reading: čl. 72 st. 2 implicitly bars the transfer itself in the last two months, so B should not enrol and
   čl. 69 st. 3 is never triggered. No provision bars B's enrolment, and čl. 69 has no time limit.
2. čl. 72 st. 3 makes withdrawal an act of the parents or the adult pupil; čl. 69 st. 3 an act of the school. Both produce
  'ispis'; st. 2 is worded impersonally ('može se ispisati').
3. The exact end of teaching depends on the school calendar (čl. 44 st. 1), not in corpus; the witness date is chosen so
   that any calendar within čl. 44 st. 5 puts it inside the last two months.

### C11 (low, reading-dependent). The director's licence condition: from the rulebook's adoption (čl. 109 st. 15) vs two years after it (čl. 137 st. 3)

Title: *Licence of the Institute as a condition for appointment as director of a public school: 'primjenjivat će se po
donošenju propisa iz stava (5)' (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 109
st. 15) vs 'primjenjivat će se po isteku od dvije godine od dana donošenja pravilnika iz člana 109. stav (5)' (čl. 137
st. 3)*.

- Kind: `permission_conflict`. Scope: `intra_act`. Severity: **low** (a two-year window, once).

Norms (KS):

1. čl. 109 st. 7 tač. e: "da posjeduje licencu/certifikat za obavljanje poslova direktora koju izdaje Institut,"
2. čl. 109 st. 15: "Uslov iz stava (7) tačka e) ovog člana primjenjivat će se po donošenju propisa iz stava (5) ovog
   člana."
3. čl. 137 st. 3: "Uslov iz člana 109. stav (7) tačka e) ovog zakona primjenjivat će se po isteku od dvije godine od dana
   donošenja pravilnika iz člana 109. stav (5) ovog zakona."
4. čl. 109 st. 5 (the minister's rulebook 'u vezi sa licenciranjem, izborom, …').

Reasoning. Once the minister adopts the rulebook (date P), a board appointing a director between P and P + 2 years may
appoint a candidate without the licence under čl. 137 st. 3 and may not under čl. 109 st. 15. Witness: rulebook adopted on
P; on P + 7 months the board of a public primary school appoints a candidate without the Institute's licence. Both
provisions have the same scope (every appointment under st. 7), so specialis does not decide by scope.

Doubts.

1. **Decisive reading.** 'po donošenju' may mean 'not before the adoption' rather than 'from the adoption'; read so, st. 15
   sets the earliest moment and čl. 137 st. 3 the actual one, and there is no collision. A court would likely harmonise
   so; the parent may drop it on that reading.
2. Whether the rulebook has been adopted is not in corpus; before its adoption neither provision applies the condition.

### C12 (low, reading-dependent). The whole teaching of a vocational school in a foreign language (čl. 7 st. 4)

Title: *Teaching in a foreign language in a secondary vocational school: only 'Dio nastavnih predmeta i sadržaja … uz
odobrenje nadležnog ministarstva' (Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 8 st. 5) vs 'Nastava ili dio
nastave može se realizirati i na stranom jeziku, uz saglasnost Ministarstva' (Zakon o odgoju i obrazovanju u osnovnoj i
srednjoj školi u Kantonu Sarajevo čl. 7 st. 1, 4)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **low**.
- Related to BIH-0661 (TK) and BIH-0729 (BPK), which turned on the missing approval and the missing 'part'; here the
  approval is required and only the extent collides.

Norms:

1. 63/08 čl. 8 st. 5: "Dio nastavnih predmeta i sadržaja, utvrđenih nastavnim planom i programom, može se, osim na
   jezicima konstitutivnih naroda u BiH, izvoditi i na nekom od svjetskih jezika uz odobrenje nadležnog ministarstva."
2. 63/08 čl. 24 (cantonal laws 'bit će usaglašeni sa odredbama ovog zakona'); čl. 2 tač. b (a 'srednja tehnička i stručna
   škola' is an institution of VET).
3. KS čl. 7 st. 1: "Nastava i drugi oblici odgojno-obrazovnog rada u školi realiziraju se na jednom od tri službena jezika
   Federacije BiH: bosanski jezik, hrvatski jezik i srpski jezik, a po potrebi i znakovni jezik."
4. KS čl. 7 st. 4: "Nastava ili dio nastave može se realizirati i na stranom jeziku, uz saglasnost Ministarstva."

Reasoning. Witness: a public secondary technical school (KS čl. 22 st. 2 tač. c 1) obtains the Ministry's consent to
teach every subject of one class in English. KS permits it ('Nastava'); 63/08 permits a foreign language only for a part,
beside the constituent peoples' languages.

Doubts: as BIH-0661 doubt (1), the collision needs 63/08 čl. 8 st. 5 read as an exhaustive permission; a school teaching
only a part in English honours both.

## 3. Earlier leads (`mh-220-ks-education.md`, the 27/24 section), each dispositioned

| Lead | Disposition | Reason |
|---|---|---|
| čl. 22 st. 4 'tačka c) alineja 2)' / 'alineja 1)' for sub-items '1)', '2)' | mechanical | Citation of the wrong level; the targets exist and are unambiguous. |
| čl. 9 st. 6 (the school must accept) vs st. 7–8 (the teachers' council's negative decision) | dropped | The school acts through its organs; st. 7–8 govern the delivery of and appeal against a negative decision, which is lawful only where the conditions of st. 6 fail. No situation in which st. 6 obliges acceptance and another norm permits refusal. |
| čl. 11 st. 1 (Government prior consent to found) vs čl. 18 st. 2 (Ministry prior consent to status changes) | dropped | Different acts (founding, status change); the choice of different consenting bodies governs no situation twice. |
| čl. 14 st. 4 tač. g vs čl. 15 st. 2 tač. g ('najbliže susjedne ili srodne' / 'najbliže ili susjedne') | dropped | Contents of two different elaborates (founders other than the Assembly; the Assembly). A wording variation with no collision. |
| čl. 11 st. 3: contract within 90 days of entry into force | dropped | 90 days from 19 July 2024 ended on 17 October 2024; the duty could be met (it depends on agreement of the parties, which is not impossibility). Whether it was concluded is a fact outside corpus (a failure to implement, not a defect). Relevant as doubt 1 of C7. |
| Spelling ('Ministartsva', 'dužni se da se', 'finasijskih') | mechanical | Printing slips (meta.json). |
| čl. 24 st. 3 'tačka c) alineja 1)' | mechanical | As the first lead. |
| čl. 29 st. 2–3 (10 % / 20 %) against the framework's common core | dropped | čl. 29 st. 1 makes the common core compulsory; st. 2–3 cap deviations of 'specifični sadržaji' from the cantonal plan, inside the freedom 18/03 čl. 44 st. 2 gives. 63/08 čl. 9 st. 2 allows a school part of up to 30 %, so the KS caps are stricter. Grid-shaped (section 5). The real common-core issue is čl. 32 (**C8**). |
| čl. 44 st. 5 (30 June) vs st. 7–9, 12 (37 weeks + four weeks winter) | dropped | From the first working day of September (at the latest 3 September) to 30 June there are at least 42 weeks; 37 working weeks plus a four-week break are 41. Weeks with a public holiday still count as working weeks, the break lasts four weeks 'u pravilu', and st. 5 yields 'osim ako Ministarstvo drugačije ne propiše školskim kalendarom'. No collision. |
| čl. 47 st. 9 without 'osnovne škole' | dropped | Harmless; the grades VII–IX exist only in primary school. |
| čl. 58 st. 4 (EMIS rulebook within 12 months 'nakon usvajanja') vs čl. 56 st. 3 (rulebook already named) | dropped / mechanical | čl. 56 st. 3 names the existing rulebook, kept under čl. 135 st. 2; čl. 58 st. 4's 12 months from adoption (9 July 2025) could be met. 'usvajanja' against entry into force is a drafting variation (section 5, temporal). |
| čl. 66 st. 4 'u izuzetnim slučajevima koji su propisani stavom (2) tačka b)' | mechanical | St. 2 tač. b is the Government's enrolment criteria, which can list exceptional cases; the reference has an object, so it is not a dead rule. |
| čl. 70 st. 7 'može sticati osnovno obrazovanje' (probably 'srednje') | mechanical | As written the rule is redundant with st. 1 but not dead (a person over 18 without primary education meets it). |
| čl. 86 st. 1 'člana 22. tačka (1) alineja c)' | mechanical | Means čl. 22 st. 1 tač. c (centres). |
| čl. 63 st. 7 vs st. 8–9; st. 2 vs st. 3 | start age: **C1**, **C2**, **C3**; the rest dropped | St. 2 is a loose band (C1 doubt 1). St. 7 (compulsory secondary to 22) is suspended by čl. 135 st. 10 until the Ministry's regulation; once applied, a pupil turning 18 in the enrolment year can enrol under st. 9 (on a recommendation) or through adult education (čl. 70 st. 7, čl. 78), so it is a hard duty, not an impossible one, and st. 7 binds 'učenike', which a person not yet enrolled is not. |
| čl. 76 st. 5 ('manjoj od dva kilometra') vs st. 4 tač. a ('većoj od dva kilometra') | dropped | A pupil at exactly 2 km has no right to free non-line transport: an outcome, not a gap (as MH-176 for ZDK's 5 km). All pupils keep free public line transport (st. 3). Grid-eligible. |
| čl. 94 st. 1 ('učeniku od IV razreda osnovne škole') and secondary pupils | dropped | Read as 'from grade IV of primary school on'; st. 2 tač. g and čl. 95 st. 6–8 (exclusion from secondary school) confirm secondary pupils are covered. |
| čl. 94 st. 3 (transfer only grades V–IX) vs st. 1 (from grade IV), st. 2 tač. f | dropped as internal; the transfer itself is **C5** | St. 3 narrows one measure of the list; a grade IV pupil gets the others. No collision. |
| čl. 109 st. 13 (board members must back the councils' proposal) only in primary schools | dropped | A divergence between school levels inside the act; nothing collides. |
| čl. 89 st. 2 'izuzeće predmetnog nastavnika u vezi sa stavom (7)' | mechanical | St. 7 is the commission for re-examination; excluding the teacher from it is the sensible link. |
| čl. 98 st. 3 'može ima' | mechanical | Printing slip (meta.json). |
| čl. 99 st. 4 (registration in the surplus list for at most four years from election) | dropped | It limits a right to be listed for redeployment, not dormancy or return; FBiH Zakon o radu čl. 168 st. 1–4 governs dormancy and return for the whole term of office, and its čl. 1 defers to other laws. Re-election does not make the two collide. |
| čl. 133 st. 2 (90.000–100.000 KM) against the federal limits on fines | not readable | The FBiH Zakon o prekršajima is not in corpus. Not checked. |
| čl. 133 st. 7 'st. (2), (3), (4) i (5)' (st. 4 is the responsible person's fine) | mechanical | One limb of a list; the other limbs are live. |
| čl. 133 st. 6 vs st. 10 (board members fined for st. 5 offences and for unlawful work of the board) | dropped | Different offences; an act that is both raises a concurrence of offences, which the misdemeanour law (not in corpus) settles. Not a conflict of duties. |
| Reference points of transitional periods (čl. 110 st. 1, 113 st. 7, 134–136, 140, 141) | dropped (section 5, temporal) | All periods could be met; none counts from a date before the act existed in a way that empties a duty. Details in section 5. |
| čl. 137 st. 2 vs čl. 139 st. 1 (directors' further terms) | dropped | Section 4. |

## 4. Considered and dropped

- **čl. 137 st. 2 vs čl. 139 st. 1 and čl. 109 st. 6, 8.** Director appointed 2018 and 2022: eight years, two consecutive
  terms; neither rule allows a third. Director in a first term since 2022: four years, both allow one more. A director who
  served 2010–2014 and 2022–2026: čl. 137 st. 2 (not more than four years) does not grant 'još jedanput'; čl. 109 st. 6 with
  čl. 139 st. 1 allows a second consecutive term. čl. 137 st. 2 is a permission; a contrario it would forbid, but it is not
  written as a prohibition. No collision on the text.
- **Board of a vocational school without a labour-market member** (KS čl. 106 st. 3–4 vs 63/08 čl. 16 st. 2 'među
  uposlenima u školi, osnivačima škole, roditeljima, predstavnicima lokalne zajednice i tržišta rada'). BIH-0353 held 63/08
  čl. 16 st. 2 the special rule for these boards, and it has no equality principle. Without 'ravnopravna zastupljenost' the
  list reads as the pools members come from, not a seat for each. Not proposed; the parent may weigh it.
- **Zajednica škola without legal personality** (KS čl. 26 st. 2, čl. 1 st. 4 tač. oo) vs 63/08 čl. 13 st. 3 ('Zajednica
  može imati svojstvo pravnog lica uz uslov da škole usvoje Statut Zajednice') and čl. 14 (registration with the Ministry
  of Civil Affairs). KS governs its own association of schools (registered with the cantonal Ministry); it does not forbid
  vocational schools to form a 63/08 Zajednica. The two can coexist; registering twice is jointly possible.
- **Parents' co-payment for international programmes in public schools** (KS čl. 129 st. 3) vs 18/03 čl. 16 st. 5. The
  programme is an optional choice beside the free regular programme, which satisfies 'Besplatno osnovno obrazovanje
  osigurava se svoj djeci'; the first sentence ('Obavezno obrazovanje je besplatno') is categorical, so a parent may weigh
  a primary-school case. Not proposed.
- **Enrolment of returnee and foreign children 'pod povoljnijim uslovima'** (KS čl. 68 st. 2–3) vs 18/03 čl. 12 st. 5
  ('Upis u ove škole zasnivat će se na uslovima jednakopravnog natjecanja'). 'Povoljniji uslovi' is undefined (supernumerary
  places displace nobody), and 18/03 čl. 12 st. 6 itself asks schools to help returnees. No determinate collision.
- **Parents' representative on the board** (KS čl. 106 st. 8–9: Government appoints after a public competition, the
  candidate needs the parents' council's majority support) vs 18/03 čl. 53 st. 3 tač. f ('kandiduje i bira'). A procedure
  18/03 čl. 51 st. 3 leaves to law ('u skladu sa zakonom propisanom procedurom'); MH-146, MH-167 and MH-176 dropped the
  same pair.
- **Director appointment** (KS čl. 109 st. 2–4: the board appoints with the Government's prior consent, deemed given after
  60 days) meets 18/03 čl. 52 st. 1. čl. 112 st. 3 (the Ministry authorises a teacher to perform the director's duties if
  the board names no acting director) is an interim authorisation, not the appointment BIH-0553 concerned.
- **Religious education** (KS čl. 8 st. 3 copies 18/03 čl. 9 st. 2 with its 'ili'; st. 6: change of choice 'na zahtjev
  roditelja … u skladu sa standardima i normativima'). No lock-in to the start of the year on the law's words (unlike
  BIH-0555, 0784, 0789); the standards (3/25, 29/25) are not in corpus.
- **Matura** (KS čl. 61 st. 2: compulsory at the end of every final grade, no exemption) meets 63/08 čl. 11 st. 2; no
  BIH-0559/0700/0786 analogue. **Board office unpaid** (KS čl. 106 st. 16) meets 18/03 čl. 51 st. 5. **Private founders**
  (KS čl. 11 st. 1: domestic and foreign persons) meets 18/03 čl. 30.
- **Progression** (čl. 88 st. 2–10): no crossed conditions. Unlike ZDK (BIH-0698), the repeat rule st. 10 is limited to
  grades IV–IX and secondary, so grades II–III with three failing grades fall only under st. 2. Grade × failing grades ×
  school type enumerated in section 5.
- **General success** (čl. 87 st. 6 'pozitivan opći uspjeh … ukoliko … nema ocjenu nedovoljan (1)' vs st. 7: mean ≥ 2,00
  'dovoljnim uspjehom'). A pupil with 5, 5, 5, 1 has mean 4,00. St. 6 covers a strict subset of st. 7's pupils (those with
  a failing grade) and decides their success: specialis. čl. 88 st. 1 agrees with st. 6.
- **Who sets the conduct grade** (čl. 86 st. 4: class council, director and teachers' council, each 'na prijedlog' of
  another) vs čl. 116 st. 5 tač. e (class council 'utvrđuje … opći uspjeh učenika u učenju i vladanju'). Readable as tied
  to the measures of čl. 94 st. 2 tač. a–d (each lowers the grade by the body that imposes it). Not a defect kind.
- **Final grades** (čl. 87 st. 4 teacher 'zaključuje'; čl. 116 st. 5 tač. e class council 'utvrđuje zaključne ocjene'):
  successive steps.
- **Preschool certificate for enrolment** (čl. 65 st. 2: the parent 'dostavlja … uvjerenje/certifikat o pohađanju
  obaveznog predškolskog programa'). A child who arrives from abroad just before school start may have no such certificate:
  a possible impossible_duty. Dropped: the rules that issue the certificate (KS preschool law and programme) are not in
  corpus, a foreign certificate may count, and the act does not make enrolment depend on it.
- **čl. 106 st. 11 (competition 'najkasnije šest mjeseci prije isteka mandata') for boards whose mandate ended between
  September 2024 and February 2025.** The latest date preceded the act's application. Dropped: a standing rule applies ex
  nunc and does not reach mandates whose six-month mark had passed (unlike BIH-0409/0556, where the duty itself counted from
  a past date); čl. 139 st. 1 keeps the mandates continuous; the repealed law (23/17) is not in corpus.
- **čl. 101 st. 7** (exam within six months 'od dana položenog posljednjeg ispita … odnosno … od posljednjeg dana
  obavljenog pripravničkog staža'), with st. 6 (the right to the exam arises only when both are done). Read cumulatively, a
  person who passes the group early and finishes the internship more than six months later could not comply. 'odnosno'
  reads naturally as counting from the later event; the internship's length is in a rulebook not in corpus. Not proposed.
- **čl. 70 st. 2** (a pupil of 15 has no duty to attend regular primary school) vs čl. 63 st. 2 (compulsory to 17 where the
  pupil could not finish by 15) and čl. 133 st. 8. čl. 63 st. 2 makes education, not regular attendance, compulsory; čl. 70
  st. 2 provides a special plan for it. Specialis for regular attendance. Against 18/03 čl. 16 st. 2 ('ne može biti kraći
  od osam godina'): a pupil of 15 has normally attended eight years or more.
- **'Centar' defined twice** (čl. 1 st. 4 tač. a 'Centri su javne ustanove …'; čl. 22 st. 7: the term for schools of st. 1
  tač. c, st. 2 tač. e and st. 6, which a private founder may also found). For a private special school the two would
  disagree. Dropped: čl. 79 st. 3 and the heading of čl. 80 ('Centri kao javne ustanove') suggest tač. a describes the
  public centres rather than closing the term; thin effect. The parent may weigh a low `definition_defect`.
- **Labour-law pairs**: čl. 96 st. 6, 8, 9 (dismissal for refusing a fitness assessment, for lack of suitable work) and
  čl. 100 st. 4 (training without employment, citing ZOR) are within FBiH Zakon o radu čl. 34 and its deferral in čl. 1.

## 5. Techniques

- **semantic**: every article read against the others, against 18/03 and 63/08 in full, 88/07 where the act touches
  preschool, ZUP and Zakon o radu where cited or where the act's decisions are administrative, and the KS higher-education
  law where they meet. Proposed C1–C9 and C12 (against state or federal law), C10–C11 (intra_act). `inverted_rule`: the
  act has an express aims article (čl. 3 st. 1 'Ciljevi odgoja i obrazovanja u školi su'); weighed against čl. 129 st. 2
  (C6 doubt 4) and čl. 94 st. 2 tač. f; not proposed.
- **dead_rule**: I read the conjunctions and cross-references of every article. None proposed. Dead or odd limbs of
  lists, not dead rules: čl. 109 st. 14 ('okolnosti iz st. (8)': a circumstance that exists only at an election, live if a
  fifth election occurred unlawfully), čl. 133 st. 7 (st. 4), čl. 89 st. 2 (st. 7), čl. 66 st. 4 (st. 2 tač. b can list
  cases), čl. 135 st. 10 ('propis iz člana 95. stav (8)' 'na prijedlog Instituta': the regulation of čl. 95 st. 8 is the
  Ministry's with the Government's consent, so the condition can hold), čl. 14 st. 8 ('saglasnost iz stava (6)'), čl. 70
  st. 7. čl. 88 st. 3, čl. 63 st. 5, čl. 94 st. 3 can all hold.
- **impossible_duty**: all transitional periods counted from adoption (9 July 2024: čl. 113 st. 7 thirty days, čl. 136
  six months, čl. 58 st. 4 twelve months) or entry into force (19 July 2024: čl. 11 st. 3 ninety days, čl. 110 st. 1 thirty
  days, čl. 134 and 135 twelve months) end after the day they arose and could be met; čl. 113 st. 7 and čl. 110 st. 1 are
  windows for a request (rights), not duties. The act was never amended, so there is no BIH-0409/0556 pattern. Event
  deadlines read (all meetable): čl. 14 st. 2–3, čl. 18 st. 3, čl. 19 st. 2, 5, čl. 34 st. 4, čl. 35 st. 2, 4, čl. 44
  st. 1, čl. 56 st. 2, čl. 65 st. 1, 11, čl. 66 st. 1, 3, čl. 69 st. 1–4, 7, čl. 82 st. 2, čl. 89 st. 2–8, čl. 95 st. 2, 4,
  čl. 101 st. 5, 7, čl. 106 st. 11, 14, 17, čl. 108 st. 7, čl. 109 st. 3, čl. 112 st. 2, čl. 113 st. 6, čl. 119 st. 1–2.
  Weighed and dropped: čl. 65 st. 2 (preschool certificate), čl. 106 st. 11 (boards expiring right after application),
  čl. 101 st. 7, čl. 63 st. 7–8 (section 4 and 3).
- **definition_defect**: `definitions.py` over both KS acts (39 definitions in this act). Its questions for this act:
  - Circle C1 (D027 'stručni nadzor', čl. 1 st. 4 tač. hh ↔ D039 'Nadzor', čl. 131 st. 1): harmless. 'Nadzor' is the genus
    listing three kinds; tač. hh describes the Institute's activities, using 'nadzor' in its ordinary sense; the least
    meaning is the intended one.
  - Circle C2 (D032 'Zajednica škola' naming itself, tač. oo): harmless self-mention; čl. 26 st. 2 gives the same content
    (an association of schools without legal personality).
  - Same-term pairs: 'kurikulum' (tač. p, čl. 27 st. 1) and 'školski odbor' (tač. ii, čl. 106 st. 1) are the same words;
    'vijeće roditelja' (tač. mm, čl. 119 st. 1) agree (čl. 119 adds when it is elected).
  - Read by hand: 'odjeljensko vijeće' (tač. s / čl. 116 st. 1), 'nastavničko vijeće' (tač. o / čl. 115 st. 1), 'vijeće
    učenika' (tač. nn / čl. 77 st. 1) agree; 'upisno područje' (tač. jj) and 'školsko područje' (čl. 62 st. 1) are two names
    for one thing; IEP/ITP named 'Individualnizirani edukacijski' / 'Individualno edukacijski' and 'program' / 'plan'
    (mechanical); 'centar' (section 4, dropped).
- **gap**: express domain čl. 1 st. 1: "Ovim zakonom uređuje se: a) obavljanje djelatnosti odgoja i obrazovanja u osnovnoj
  i srednjoj školi … e) statusna pitanja učenika, f) statusna pitanja radnika škole …". Searched and none claimed:
  - pupil at exactly 2 km (čl. 76 st. 4–5): no right is itself an outcome;
  - progression of a pupil of a primary centre (čl. 22 st. 1 tač. c) of grades IV–IX with failing grades: čl. 88 st. 5, 6,
    10 name 'redovne osnovne škole' only; čl. 88 st. 1 ('nije s uspjehom završio razred') gives the outcome, so the pupil
    repeats by implication and gets no correction exam (a divergence, not a gap);
  - remedy against the reprimands of čl. 94 st. 2 tač. a–c (no appeal named): the school rules and the ZUP (čl. 222 st. 2,
    čl. 227) are residual;
  - appeal period against the teachers' council's decisions of čl. 91 st. 5 and čl. 71 st. 6 (none named): ZUP čl. 227
    st. 1 gives 15 days.
- **temporal_scope**: one version (27/24, never amended). Adopted 9 July 2024, published 11 July, in force 19 July, applied
  from the first day of the school year 2024/25 (1 September 2024, čl. 44 st. 4 'u pravilu'); the old laws lapse on the day
  of application (čl. 140), so there is neither overlap nor a period with no law. Reference points differ by drafting
  (adoption in čl. 58 st. 4, 113 st. 7, 136, 138, 139 st. 1; entry into force in čl. 11 st. 3, 110 st. 1, 134, 135); no
  duty is emptied by it. čl. 135 st. 10 suspends čl. 63 st. 7 until a regulation (not in corpus). 18/03 (2003) and 63/08
  (2008) are earlier and of another legal order: no posterior rule applies to C1–C8, C12. ZUP last amended 61/22.
- **joint_compliance**: board composition (čl. 106 st. 2–4, 6, 7; čl. 107 st. 1, 3, 5): four fixed seats per public
  school, one per group; ethnic composition 'u najvećoj mogućoj mjeri prema popisu … iz 1991' (soft, unsupported). Majority
  of the total (čl. 108 st. 5: three of four) with čl. 109 st. 13 (parent and worker members bound to their councils'
  proposals): if the two councils propose different candidates, a majority needs both other members to join one side; a
  possible deadlock, not an impossibility. Multisectoral meeting (čl. 75 st. 6, everyone 'u isto vrijeme'): no counts.
  Nothing to report.

**Grid-shaped provisions** (for the parent's threshold_grid / finite_case work):

- Ages and dates: čl. 63 st. 2 (6–15, 17), st. 3 (5½ by 1 March), st. 5 (six by the end of the calendar year), st. 6 (up to
  seven), st. 7 (22; 26), st. 8 (18; 22 by the end of the year), st. 9; čl. 70 st. 1–3, 7 (15; three years behind; 18);
  čl. 80 st. 3 (26); čl. 9 st. 5 (stay over three months); 18/03 čl. 16 st. 2, 4, 6.
- School calendar: čl. 44 st. 1 (30 July), st. 4 (1 September–31 August), st. 5 (first working day of September–30 June),
  st. 7–9 (37/35, 36/34, 32/30 weeks), st. 11 (31 December), st. 12 (four weeks); čl. 23 st. 4, čl. 24 st. 3 (15 February);
  čl. 34 st. 4 (30 September); čl. 35 st. 2, 4 (30 and 60 days; 31 October); čl. 65 st. 1, 5, 10, 11 (February; March or
  August; 1 and 10 April); čl. 66 st. 1, 3 (two months before the school year; 30 March); čl. 119 st. 1–2; čl. 18 st. 3
  (six months; the next school year); čl. 72 st. 2 (two months before the end of teaching).
- Lessons and hours: čl. 46 st. 7 (8:00–20:00); čl. 47 st. 2 (45/40/60 minutes), st. 4 (two hours), st. 7–11 (20/4, 25/5,
  30/6, +1 for V–IX, 35/7), st. 12 (make-up outside the caps); čl. 98 st. 1, 3, 5 (40 hours; 25/28 lessons; up to 30 for
  one half-year); čl. 41 st. 2 (40/30 hours DKU).
- Shares: čl. 29 st. 2–4 (10 %, 20 %, 10 %) against 63/08 čl. 9 st. 2 (30 %); čl. 10 st. 1 (one third, one fifth); čl. 91
  st. 1 (one quarter of the subject's or the grade's fund); čl. 127 st. 3 (3,5 %).
- Grades: čl. 85 st. 2–3, čl. 86 st. 1–2; čl. 87 st. 7 (4,50/3,50/2,50/2,00, lower bounds, ordered list); čl. 88 st. 2–10
  (grade × failing grades × school type: I descriptive and II–III any → promoted, third time repeat; IV–VIII and non-final
  secondary 1–2 → August exam; IX and final secondary 1 → June, 2 → August; IV–IX and secondary > 2 → repeat; parallel
  I–VI 1 → exam, ≥ 2 → repeat; failed exam → repeat; no cell with two outcomes; primary centres IV–IX not named).
- Periods: čl. 9 st. 8, 11 st. 10, 14 st. 7, 17 st. 3, 19 st. 7, 31 st. 7, 71 st. 6, 91 st. 5, 95 st. 5, 131 st. 6 (30
  days to sue); čl. 14 st. 1 tač. d, st. 3, 8 (five years, 60 days, three years); čl. 19 st. 2, 5 (six months); čl. 56
  st. 2 (30 days); čl. 57 st. 2 (five years); čl. 69 st. 1–4, 7 (2, 2, 7, 15, 15 days); čl. 82 st. 2 (10 days–three
  months); čl. 89 st. 2–8 (three working days; 2, 3, 2 days); čl. 90 st. 4 (two weeks); čl. 95 st. 2, 4 (3 and 8 days)
  against ZUP čl. 227 st. 1 (15 days) (C9); čl. 101 st. 5, 7 (12 and six months); čl. 106 st. 11, 12, 14, 17; čl. 108 st. 7
  (seven days); čl. 109 st. 3, 6, 7 tač. b–c, 8, 10 (60 days; four years, two terms; 8/5 years, 240 ECTS; four times; three
  months); čl. 110 st. 1; čl. 112 st. 2 (six months, 30 days); čl. 113 st. 5–7, 9; čl. 99 st. 4, 11 (four years, one year);
  čl. 105 st. 3 (six months), čl. 107 st. 6 (one year), čl. 11 st. 9 (three months); čl. 137 st. 1–5 (20, four, two, five
  years); čl. 134–136, 11 st. 3, 58 st. 4.
- Distances and money: čl. 76 st. 4–5 (2 km; hole at exactly 2 km); čl. 133 (fine ranges, different addressees).

**Grid-eligible groups**: (a) start age (C1, C2, C3: KS čl. 63 st. 3, 5, 6 against 18/03 čl. 16 st. 2, 4; measure: date
of birth against a fixed cut-off in the year of start); (b) progression čl. 88 (partition, nothing found); (c) transport
čl. 76 st. 4 tač. a / st. 5 (hole at 2 km, not proposed); (d) weekly caps čl. 47 st. 7–12 (consistent); (e) teachers' hours
čl. 98 st. 3, 5 (consistent); (f) appeal period čl. 95 st. 2 against ZUP čl. 227 st. 1 (C9); (g) withdrawal čl. 72 st. 2
against čl. 69 st. 3 (C10; dates relative to the end of teaching); (h) director's terms čl. 109 st. 6, 8, čl. 137 st. 2,
čl. 139 st. 1 (finite case on terms and years, section 4); (i) secondary enrolment ages čl. 63 st. 7–9. Triage groups the
parent handles: čl. 19 (two six-month limits, different addressees, consistent), čl. 29 (shares, above), čl. 47 (caps),
čl. 63 (ages), čl. 70 (15, 18, three years behind: consistent), čl. 98 (hours), čl. 137 (20, four, two, five years: no
collision found).

## 6. Mechanical, not recorded

- čl. 22 st. 4, čl. 24 st. 3: 'tačka c) alineja 1)/2)' for sub-items '1)', '2)'.
- čl. 86 st. 1: 'člana 22. tačka (1) alineja c)' for čl. 22 st. 1 tač. c.
- čl. 66 st. 4: 'izuzetnim slučajevima koji su propisani stavom (2) tačka b)'.
- čl. 70 st. 7: 'osnovno obrazovanje' (srednje meant).
- čl. 89 st. 2: 'u vezi sa stavom (7)'.
- čl. 133 st. 7: 'st. (2), (3), (4) i (5)' (st. 4 states no offence).
- čl. 135 st. 10: 'propis iz člana 95. stav (8)' 'na prijedlog Instituta' (čl. 95 st. 8 names the Government's consent, not
  the Institute's proposal; the link to compulsory secondary education is unclear).
- čl. 14 st. 8: 'saglasnost iz stava (6)' (st. 6 is the procedure for the consents).
- Reference points: 'od donošenja' / 'od stupanja na snagu' / 'nakon usvajanja' used for the same kind of period (čl. 110
  st. 1 against čl. 113 st. 7, čl. 58 st. 4).
- Names: IEP 'Individualnizirani edukacijski program' (čl. 1 st. 4 tač. g) / 'Individualno edukacijski program' (čl. 51
  st. 4, čl. 84 st. 2); ITP 'program' (tač. h, čl. 84 st. 3) / 'plan' (čl. 51 st. 4, čl. 66 st. 5); 'odjeljensko' /
  'odjeljenjsko vijeće'; čl. 1 st. 4 tač. l (Mreža škola) lacks its verb.
- Printing slips (meta.json): 'Ministartsva', 'dužni se da se', 'finasijskih', 'Nastavni planje', 'Nastavni programje',
  'pečetka', 'može ima', 'budžetskihkorisnika', 'ekperimentalnog', 'organizavati', 'odgojno-obrazovanog'; the board chair
  'Ministarstva - predsjednik' / 'Ministarstvo-predsjednik' / 'Ministarstva predsjednik' (čl. 106 st. 2–4); 'tematske
  jedince' (čl. 28 st. 8).
- C11 may be kept here if the parent reads 'po donošenju' as 'not before'.

## 7. Coverage

Every entry of the act was read in full: 141 articles, čl. 1–141, none empty, plus meta.json. The whole of 18/03 (čl.
1–61) and 63/08 (čl. 1–25) was read; 88/07 where the act touches preschool (čl. 3, 16, 41, 51 and a full-text search);
ZUP čl. 1, 2, 3, 222, 227, 236; Zakon o radu čl. 1, 34, 168; KS Zakon o visokom obrazovanju čl. 13 and a search for
meeting points.

Not readable in corpus:
- the FBiH Zakon o prekršajima (fine limits, čl. 133 st. 2; concurrence of offences, čl. 133 st. 6, 10);
- the KS law on preschool education and the compulsory preschool programme (čl. 65 st. 2);
- the KS law on adult education (čl. 1 st. 2, čl. 70, čl. 78) and on textbooks (čl. 30 st. 2);
- the law on institutions (čl. 11 st. 8);
- the repealed KS laws 23/17 (for čl. 106 st. 11 and the transitional articles);
- the Government–religious community contract (čl. 11 st. 3; C7 doubt 1);
- the pedagogical standards and normatives (3/25, 29/25) and the Ministry's rulebooks (enrolment and maturity, čl. 64
  st. 1; directors, čl. 109 st. 5; disciplinary measures, čl. 94 st. 9; assessment, exams, EMIS, inclusion);
- the Government's decision on foreign pupils' co-financing (čl. 129 st. 2; C6 doubt 1);
- the common core agreement (18/03 čl. 43; C8 doubt 3);
- the Krivični zakon FBiH (statutory ranges in čl. 105 st. 3, 107 st. 6, 109 st. 10).

Ambiguous provisions:
- čl. 63 st. 6 ('privremeno osloboditi upisa': relief from the duty or a bar; C3 rests on the second);
- čl. 109 st. 15 ('po donošenju': from or not before; C11 rests on the first);
- 63/08 čl. 8 st. 5 (exhaustive permission or not; C12);
- ZUP čl. 227 st. 1 ('zakonom': federal only or any law; C9, shared with BIH-0381);
- čl. 32 st. 1 ('uslove predviđene pozitivno pravnim propisima'; C8 doubt 1);
- čl. 11 st. 3–4 (whether board composition of religious schools is left to the contract; C7 doubt 1);
- čl. 72 st. 2 against čl. 69 (whether the two-month limit also bars the transfer; C10 doubt 1);
- čl. 86 st. 4 (which body sets the conduct grade).

## Parent session's decisions (MH-221)

The parent session reread every proposed candidate against `show.py article` for the KS act, 18/03, 63/08 and the
FBiH ZUP, and `scripts/check_findings.py` checked every quote verbatim.

- Recorded as candidates (`found_in` MH-221, jurisdiction `canton:Sarajevo`): C1 → BIH-0819, C2 → BIH-0820, C3 → BIH-0821,
  C4 → BIH-0822, C5 → BIH-0823, C6 → BIH-0824, C7 → BIH-0825, C8 → BIH-0826, C9 → BIH-0827, C10 → BIH-0828 (low),
  C12 → BIH-0829 (low). C3, C10 and C12 carry their deciding doubt in the explanation; BIH-0827 waits for the same
  reading of ZUP čl. 227 st. 1 as BIH-0381.
- Dropped: C11 (čl. 109 st. 15 / čl. 137 st. 3). 'po donošenju propisa' reads as 'not before the rulebook is adopted';
  the transitional čl. 137 st. 3 then fixes the moment the condition applies, two years after adoption, and the two
  provisions are honoured together. A drafting overlap, not a conflict.
- Section 5's grid-eligible groups: the triage groups čl. 19, 29, 47, 63, 70, 98 and 137 were read by the parent; none
  holds two rules that sort one measure's cases into different outcomes (čl. 19 and 137: one rule per measure; čl. 29:
  caps for two school categories; čl. 47 and 98: weekly caps per grade band or teacher type, a partition with express
  exceptions, outcomes that are upper bounds in lessons, which the grid takes only in KM; čl. 63 st. 2 and čl. 70 st. 2:
  ordinals ('do 15. godine života'), which run.py does not count; čl. 63 st. 8–9: permissions only). Recorded in
  `documentation/screening/mh-221.json`.
