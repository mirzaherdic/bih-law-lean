# MH-191: Bosansko-podrinjski kanton Goražde, spatial planning and construction — candidate search

Act: `corpus/canton-bosansko-podrinjski/zakon-o-prostornom-uredjenju-i-gradjenju` (ZPUG BPK, the official consolidated
text 7/13 of 15/09 and 4/13 with 16/13, 6/15, 7/17, 8/22, 11/24 and 7/26 applied in MH-190; 198 articles, 1 270 norms,
coverage complete). The amending laws after 7/13 touched only čl. 109 (replaced by 7/26), čl. 115 st. 7 (a sentence,
6/15), čl. 118a (16/13), čl. 156 st. 1 and čl. 157 st. 1 (first indents, 6/15), čl. 180 st. 3 (16/13) and čl. 188
(6/15, then the deadline of st. 1 by 7/17, 8/22, 11/24 and 7/26, now 31. 12. 2027).

Federal law read where it binds the canton: FBiH Zakon o prostornom planiranju i korištenju zemljišta na nivou FBiH
(2/06 … 72/24) čl. 1–64a, 77a–98, 111–118 (116a included); FBiH Zakon o upravnom postupku čl. 1–3, 11, 24, 31–34, 216,
220–228; FBiH Zakon o inspekcijama (73/14) čl. 1–3, 6, 48, 76, 81, 134–139, 143, 158, 178; state Zakon o javnim
nabavkama čl. 10–10d; FBiH Zakon o registraciji poslovnih subjekata čl. 1–3, 7, 45; the FBiH exam rulebook (41/18 …)
čl. 1, 27–29. The record is `documentation/screening/mh-191.json`. The twins in the other cantons were each checked
here: USK (MH-155, BIH-0545 to BIH-0550), Posavski (MH-164, BIH-0651 to BIH-0657), TK (MH-173, BIH-0693 to BIH-0696) and
ZDK (MH-182, BIH-0720 to BIH-0725), and BIH-0440 and BIH-0569 (periods counted from an amending law's entry into force).

## What was read

Every article of the act: first the subject (čl. 1), the 50 definitions (čl. 2) and the transitional and final
provisions (čl. 183–194), then the rest in four ranges, each by a helper session of MH-191 whose every lead was reread
here against the articles (čl. 1–49 principles, organisation of the planning system, planning documents, their making
and adoption; čl. 50–79 information system, building land, competent bodies, location information and urban planning
consent; čl. 80–128 technical properties, participants, professional exam, chamber, technical documentation, building
permit, works without a permit, temporary buildings, site; čl. 129–194 use permit and completion certificate, technical
inspection, use and maintenance, removal, inspection, penal provisions, transitional and final provisions). Each range
was read pairwise within itself, against the rest of the act by cross-reference, and against the federal provisions
above. The provisions of the candidates, of the schedule and of the leads below were reread directly in this session.

## Candidates added (6)

- **BIH-0750** (permission_conflict, intra_act, medium): čl. 109 st. 1 tač. b (7/26: montage objects and kiosks of
  finished construction up to 12 m2 need no building permit, on the conditions of st. 2) vs čl. 123 st. 1 (temporary
  montage objects used longer than 90 days only on a permit for temporary buildings). Found by schedule `bpk-zpug-123`
  (GenuineConflictAt at a temporary object of up to 12 m2 used 91 days); the twin of BIH-0653 and BIH-0693. Unlike ZDK
  (zdk-zpug-127, dropped), the BPK consent of čl. 109 st. 2 is not made valid as a permit.
- **BIH-0751** (permission_conflict, intra_act, medium): čl. 129 st. 2 (individual houses, business buildings up to
  100 m2 and the works of čl. 109 get a completion certificate instead of a use permit; čl. 169 st. 1 fines use only
  without both) vs čl. 162 st. 1 (the inspector must ban the use of every building without a use permit, the only
  exception the old buildings of čl. 135 st. 1–2); the BIH-0548 / BIH-0723 shape.
- **BIH-0752** (permission_conflict, cross_jurisdiction, low): čl. 101 st. 1 and 3 and čl. 20 st. 3 (every engineer
  must have passed the exam; doctors and masters exempt only from its special part) vs FBiH čl. 30 st. 3 (exempt from
  the exam); the twin of BIH-0550, BIH-0656, BIH-0696 and BIH-0721, here with the narrower exemption in words.
- **BIH-0753** (permission_conflict, cross_jurisdiction, medium): čl. 27 st. 2 (municipalities may decide not to adopt
  their spatial plans, the cantonal plan applying instead) vs FBiH čl. 7 tač. 4 and čl. 16 st. 3 (a municipal spatial
  plan, adopted by the council, is mandatory for every municipality not part of a city). No twin: no other canton's act
  has the clause. Within the act, čl. 24 st. 1 tač. c and čl. 185 st. 1 against čl. 27 st. 2 are settled by lex specialis
  (čl. 185 st. 1 names the čl. 27 st. 2 cases).
- **BIH-0754** (permission_conflict, intra_act, low): čl. 100 st. 6 (designs permitted by the Ministry subject to audit)
  vs čl. 115 st. 5 (no mandatory audit for individual houses up to 400 m2), parting where the Ministry permits such a
  house (čl. 63 st. 2 tač. a with čl. 112 st. 1); the BIH-0694 shape.
- **BIH-0755** (permission_conflict, intra_act, low): čl. 109 st. 5 tač. e (temporary fair buildings up to 90 days need
  no permit, consent or location information) vs čl. 109 st. 1 tač. b with st. 2 (montage objects and kiosks up to
  12 m2 without a permit only with location information or consent, design and staking), for a fair kiosk; the BIH-0720
  shape (two items of one article on the same works).

## Tool runs

- Schedule `bpk-zpug-123` (čl. 109 st. 1 tač. b vs čl. 123 st. 1; montage objects, features `privremeni` and `do12`,
  measure days of intended use, threshold 'duže od 90 dana'): one raw collision at assignment 3 (temporary, up to
  12 m2) and 91 days, verdict genuine; reread and recorded as BIH-0750. Fair buildings (čl. 123 st. 1 first subject) and
  advertising panels (čl. 109 st. 5 tač. j) are in its `outside` and were read by hand (below).
- `scripts/corpus/definitions.py` on the act: 45 definitions, 13 aliases, two circles, one same-scope pair (below).

## Leads weighed and not recorded

Planning (čl. 1–49):

- čl. 21 st. 2 and 4 (the Ministry 'dužno preuzeti obavezu pripreme i usvajanja potrebnih planova' of a defaulting
  municipality) vs FBiH čl. 16 st. 3 and čl. 21 st. 2 (the municipal council, or the cantonal legislature, adopts the
  municipal spatial and urban plans): 'preuzeti obavezu … usvajanja' reads as taking over the duty to have the plan
  adopted (preparing it and putting it to the adopting body), not as the Ministry adopting it; st. 4–5 speak only of
  'poslove uređenja prostora'. The words do not show a body other than the federal ones adopting; not recorded (the ZDK
  twin, čl. 22 st. 2 with 'može', was not recorded either).
- čl. 26 st. 3–4 (a narrower plan applied with the cantonal Ministry's prior 'saglasnost') vs FBiH čl. 28 st. 1–2
  (prior opinion of the ministry implementing the wider plan): both can be obtained; MH-155 and MH-173 dropped this exact
  pair. BIH-0724 (ZDK) is an intra-act pair the BPK act does not have (čl. 26 names no other ministry). Not recorded.
- čl. 43 st. 4 (cantonal plans: public debate 'ne može trajati kraće od 60 niti duže od 90 dana') vs FBiH čl. 29 st. 3
  (at most three months): two ceilings in different units with a floor below any three months; a debate within both
  honours both (as MH-164, MH-173, MH-182). The February–April edge (89 days in three months) does not force a debate of
  90 days.
- čl. 49 st. 3 (an initiative at the earliest one year after entry into force) vs FBiH čl. 22 st. 4 (a detailed plan
  amended at the earliest five years after adoption): an initiative is not the adoption (as MH-173, MH-182).
- čl. 47 (detailed plans by a shortened procedure set in the decision): the decision may provide the public debate;
  amendments follow 'proceduri kao kod donošenja novog dokumenta' (čl. 49 st. 4), so no twin of BIH-0722.
- čl. 20 st. 1 and čl. 41 st. 1 (the cantonal Zavod, a stručno-upravna organizacija, makes plans without a public
  competition) vs FBiH čl. 26 st. 2 and ZJN: the organisation is the canton's own administrative body (FBiH čl. 5 st. 2),
  not a legal person entrusted without procurement as in BIH-0725; čl. 41 st. 2 otherwise sends the choice to ZJN. No
  investor-chooses clause (čl. 35 st. 4), so no twin of BIH-0655 or BIH-0695.
- čl. 30 st. 4 and čl. 43 st. 7 (the Federal Ministry's opinion deemed positive after 60 days) vs FBiH čl. 16 st. 2 and
  čl. 19 st. 5 ('pribaviti mišljenje'): the federal law uses the same fiction itself (čl. 13 st. 2, čl. 19 st. 3) and
  leaves the procedure to the canton; not recorded.
- čl. 29 st. 2 (cantonal special-feature plans; hydro plants 'do 30 MW', hydromelioration 'do 2000 ha') vs FBiH čl. 17
  st. 2 tač. 1 and 4 (more than 30 MW, more than 2000 ha): complementary at the boundary. The list of areas is
  permissive; the canton can avoid areas of federal significance.
- čl. 9 st. 2 vs čl. 15 st. 1; čl. 33 st. 8 vs čl. 26 st. 4; čl. 38 st. 3 vs FBiH čl. 23 st. 4 (same two-year ban);
  čl. 40 st. 3 vs FBiH čl. 25 st. 3–4 (data free vs for a fee: deliver and claim); čl. 21 st. 4–5 (budget, express
  exception); čl. 22 st. 3 vs čl. 53 st. 1 (four-yearly and annual reports, both can be made); čl. 43 st. 15 (preclusion
  of objections, a special rule): read together, no conduct collides.

Preconditions, location information, urban planning consent (čl. 50–79):

- čl. 63 st. 1–2 and čl. 112 st. 1 (the municipal service, or the Ministry, sets the preconditions and issues the permit;
  the only carve-out the works 'koje je Vlada Federacije BiH svojom uredbom prenijela' to the Federal Ministry) vs FBiH
  čl. 38 st. 1, čl. 40 st. 1 tač. 1–4, 7–8 and čl. 54 st. 2 (the Federal Ministry by statute for works over two cantons,
  at the state border, in free zones, within national monuments, for the rehabilitation of national monuments): the
  cantonal act governs cantonal and municipal competence only, read with FBiH čl. 34 st. 2; a `competence` question at
  most, and no conduct collides (as MH-155, MH-164, MH-173 and MH-182 decided for their acts). The same reading answers
  čl. 109 st. 5 tač. a (maintenance and 'rehabilitacija' need nothing; def. 17 includes rebuilding a national monument)
  against FBiH čl. 53 st. 1 and čl. 54 st. 2 (the Federal Ministry's permit for rehabilitating national monuments). The
  federal decree on works of federal significance is not in corpus/ and was not read.
- Twin BIH-0651 (appeal against the Ministry's second-instance consent decision): čl. 75 st. 4 bars it in words ('Protiv
  rješenja donesenih u drugostepenom postupku … ne može se izjaviti žalba'); st. 2 is left with the Ministry's
  first-instance decisions (ZUP čl. 222 st. 2, 224 st. 1). Twin BIH-0652: the location information is a 'tehnički
  stručni pisani akt' (čl. 66 st. 1) with no appeal clause and no third instance.
- čl. 62 st. 4 (30 / 60 days) vs FBiH čl. 45 st. 1 and čl. 46a st. 5 (deadlines of the Federal Ministry for federal works)
  and ZUP čl. 216 (30 / 60 days 'ako posebnim propisom nije određen kraći rok'): different addressees, or consistent.
- čl. 60 st. 3 (instalments by contract with the cantonal body or the local service, paid before the use permit, at most
  three years) vs čl. 115 st. 7 (proof of payment, or a contract with the local self-government unit on instalments 'do
  završetka gradnje'): a contract with the local service and payment by the earlier date honour both.
- čl. 76 st. 3 (the inspector orders the removal of an expired temporary building) vs čl. 123 st. 4 (the body competent
  for location information orders it, citing čl. 76 st. (4)): two bodies each bound to order; duplicate orders honour
  both.
- čl. 79 st. 2 (consent in the protective belt of a public road only if the implementing plan provides it) read as a dead
  rule against čl. 69 st. 1 (consent where no adequate implementing plan exists): 'adekvatan' is an open term and a plan
  may exist yet not be adequate; not dead on its formal conditions.
- čl. 69 st. 7 (deemed positive opinion after 15 days) vs čl. 73 st. 3 and čl. 78 st. 1: the fiction counts as an opinion
  obtained; the administrations of čl. 78 are not among the subjects of čl. 69 st. 6.
- čl. 55 st. 4 (building-land works 'može povjeriti javnim komunalnim preduzećima koje je osnovala') vs ZJN čl. 10c: an
  organisational permission without 'bez javne nabavke' words; its exercise stays subject to ZJN (cf. BIH-0725).
- čl. 65 st. 2 (environmental permit in the location information or consent procedure) against the 30 / 60-day deadline:
  the environmental law is not in corpus/; the deadline runs from the complete request. Not pursued.

Design, participants, building permit (čl. 80–128):

- čl. 123 st. 1 (fair buildings used over 90 days only on a temporary permit) vs čl. 109 st. 5 tač. e (fair buildings up
  to 90 days need nothing): 'do 90 dana' and 'duže od 90 dana' do not overlap if 'koji će se koristiti duže od 90 dana'
  qualifies both subjects of čl. 123 st. 1; if it qualifies only montage objects, tač. e is the narrower rule (fairs
  approved under a special regulation, up to 90 days). Settled either way.
- čl. 109 st. 5 tač. j (advertising panels up to 12 m2 need nothing) vs čl. 123 st. 3 (the municipalities decide the
  approval of 'postavljanje reklamnih panoa'): that approval is another act than the permit, consent and location
  information tač. j waives.
- čl. 109 st. 1 tač. a (a canopy up to 12 m2 at a permitted individual house, on st. 2) vs st. 5 tač. o ('nadstrešnice
  za smještaj kontejnera za komunalni otpad', nothing needed): different objects by their purpose; a canopy for waste
  containers is the special case.
- čl. 94 st. 5–6 (a natural person building a house for his own needs may design, build and supervise himself) vs
  čl. 95 st. 7, 97 st. 3–4, 98 st. 1, 101 st. 1; čl. 98 st. 5 (natural person supervising small buildings) vs st. 1;
  čl. 92 st. 1 vs st. 4; čl. 108 st. 1 vs čl. 110 st. 1; čl. 109 st. 5 tač. c vs def. 16 and čl. 111 st. 1: each the
  special rule.
- Definitions of participants: 'revident' (def. 47, legal or natural person) vs čl. 100 st. 1 '(u daljnjem tekstu:
  revident)' (an employed engineer); 'izvođač' (def. 45) vs čl. 96 st. 1; 'investitor' (def. 43) vs čl. 94 st. 1:
  descriptive restatements of the participant in the building chapter, as in the rejected BIH-0194 and BIH-0419;
  čl. 172 st. 1 ('revident - fizičko lice') and čl. 176 use the wider meaning.
- čl. 128 st. 1 (the contractor on site 'po pravilu' must have a 'rješenje o upisu u sudski registar') for natural-person
  craftsmen: 'po pravilu' and st. 2 (less for small sites, by the Government's regulation) make the duty defeasible; not
  the ZDK lead deferred to MH-754 (ZDK čl. 132 tač. a has no such words).
- čl. 115 st. 2 (permit within 30 days) with čl. 115 st. 7 (10 + 10 days for fees) and čl. 118 st. 2 (inspection): the
  steps fit within 30 days, and the duty is conditional ('ako se utvrdi da su ispunjeni uvjeti').
- čl. 120 st. 1 vs st. 4; čl. 122 st. 5 vs čl. 127 st. 3; čl. 94 st. 10 vs čl. 120 st. 7; čl. 94 st. 7 vs čl. 126 st. 2
  and čl. 128 st. 1: compatible deadlines and conducts.
- čl. 118a st. 1 vs lawful čl. 109 objects; st. 5 vs st. 6: st. 2 reads st. 1 as about 'bespravno izgrađenih objekata';
  st. 6 adds a condition.
- čl. 112 st. 2 (the local service decides actual competence for reconstruction requests) vs ZUP čl. 24, 31–34: a filing
  channel; ZUP still governs conflicts of competence. čl. 115 st. 1 and čl. 119 vs ZUP: consistent.
- Individual licences (čl. 100 st. 1, čl. 128 st. 1) with an optional chamber (čl. 102 st. 1): a failure to implement or
  a fact, not a defect (defects.md).
- čl. 143 st. 6 (removal only by legal persons, except ground-floor buildings) vs čl. 96 (the BIH-0657 shape): no BPK
  provision lets natural persons build multi-storey buildings (čl. 96 st. 3 admits them for licensed craft works only),
  so no permission meets the prohibition.

Use, removal, inspection, penal and final provisions (čl. 129–194):

- čl. 137 st. 1 (certificate also for temporary and auxiliary buildings) vs čl. 129 st. 1–2 (a use permit for buildings
  on a permit other than those of st. 2) and čl. 137 st. 2 (adapted articles limited to individual houses and čl. 109
  objects): the authority can issue both acts, and no provision allows use on the certificate outside čl. 129 st. 2.
- Twin BIH-0654: čl. 163 st. 3–6 give the appeal to the minister and bar it only against 'rješenje koje je donio ministar u
  drugostepenom upravnom postupku'; no collision. čl. 163 vs FBiH Zakon o inspekcijama čl. 136–137: those provisions govern
  federal inspectors or cantonal inspectors applying federal regulations; ZUP čl. 228 st. 2 lets a law exclude the stay.
- čl. 147 (removal ordered for dilapidation) vs čl. 143 st. 1 (removal only on a final removal permit unless an
  inspection decision): the čl. 147 decision of the same authority is the authorisation (čl. 181 st. 1 'dozvole nadležnog
  organa za uklanjanje').
- čl. 156 st. 2 (site closed at most a year, then removal) vs čl. 188 st. 1 (subsequent procedure until 31. 12. 2027) and
  čl. 157 st. 1 (exception for čl. 188 st. 1 objects): nothing forbids removal before the deadline; the inspector fixes
  the periods.
- čl. 156 st. 1 and čl. 157 st. 1 (order to obtain a permit 'u skladu sa članom 188. stav (1)') after 31. 12. 2027: a
  future state only; the inspector's duty to order can be met.
- čl. 188 st. 2 'Svi drugi objekti izgrađeni do dana stupanja na snagu ovog Zakona' (removal) read literally: an evident
  ellipsis for buildings built without a permit; čl. 187 covers procedures started under the old law.
- čl. 136 tač. 1 vs čl. 141 (subsequent use permit for business buildings before 1974): čl. 141 is the special rule;
  čl. 134 st. 7 vs čl. 136 tač. 4: different defects; čl. 132 st. 2 vs čl. 137 st. 1: express reference, settled.
- čl. 129a st. 3, čl. 129b st. 2 (powers of the Federal Ministry) and čl. 129a st. 5 (cantonal rulebook) vs FBiH čl. 81a
  st. 4: two rule-makers, a competence question at most.
- Overlapping offences of one addressee (čl. 169 st. 1 against čl. 176 st. 4, 180 st. 1, 181 st. 1; čl. 164 st. 2 against
  čl. 178): intersecting or touching ranges, or a special offence; concurrence of offences, not a norm conflict.
- čl. 190 st. 2 (the Ministry bans the registered activity) vs the FBiH registration law čl. 7 st. 2, 45 st. 2: the
  register enters bans a competent body decides; compatible.
- The trial-operation permit (čl. 138 st. 1) under the ban of čl. 162 st. 1: čl. 169 st. 1 punishes use without a use
  permit or certificate too, so no permission to use stands against the ban; not added to BIH-0751.

## Definitions

`definitions.py`: 45 definitions, 13 aliases, two circles, one same-scope pair. Circles: 'građenje' / 'pripremni radovi'
/ 'rehabilitacija' (genus and species with descriptive mentions) and 'naseljeno mjesto' (mentions itself
descriptively): harmless. The pair 'investitor' (čl. 2 st. 1 def. 43, 'u čije ime i na čiji račun se gradi građevina i
vrše drugi zahvati u prostoru') and čl. 94 st. 1 ('u čije ime i za čiji račun se gradi građevina u skladu sa odredbama
ovog Zakona i on je osnovni pravni subjekt faze izgradnje objekta'): čl. 94 st. 1 restates the participant for the
building phase (its second clause says so), and 'građenje' itself covers 'druge zahvate u prostoru' (def. 14); one
meaning satisfies both (the rejected BIH-0419 shape). Weighed too: def. 33 ('sa prizemljem i maksimalno dvije etaže, od
kojih se jedna etaža koristi za poslovne djelatnosti, a dvije za stanovanje', satisfiable on the reading ground floor
plus two storeys), def. 9 'grad' against čl. 24 st. 1 tač. d–e (read as a list, not apposition), 'privremena građevina'
(def. 31) as čl. 76, 109 and 123 use it, 'uvjerenje o završetku objekta' / 'uvjerenje o završenom objektu' (one act,
two spellings). No defect.

## Mechanical slips noticed (not findings, not in the record)

Beyond the MH-190 notes: čl. 152 st. 1 cites the Zakon o inspekcijama 69/05, repealed by 73/14 čl. 178; čl. 156 st. 1
third indent 'odobrenja za gađenje'; čl. 98 st. 1 'saglasno članu 95. stavovi (2) i (3)' for the licence of čl. 95
st. 1; čl. 113 st. 2 item 5 'shodno članu 107.' for the audit duty of čl. 100 st. 6; čl. 53 st. 1 bases the report on
'izvještaja subjekata iz člana 52. stavovi (2) i (3)', who deliver data; čl. 66 st. 3 and čl. 72 cite 'članu 62. stav
(5)'; čl. 67 st. 1 'detaljnim planom (regulacionim ili urbanističkim planom)' for the urbanistički projekat of čl. 34
st. 1; čl. 32 st. 1 'član 24. tačka 1.d) i 1.e)'; čl. 43 st. 15 cites čl. 43 st. (2) inside čl. 43; čl. 130 st. 1 and
čl. 132 st. 3 speak of the 'organ koji je izdao odobrenje za građenje' for čl. 109 works, which have none; čl. 141 st. 8
'članovi 131. i 140.'; čl. 73 st. 5 'oranu' and a stray closing quotation mark. Left to the next lint run.
