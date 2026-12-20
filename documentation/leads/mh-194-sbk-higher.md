# MH-194: Srednjobosanski kanton, education candidate search (Zakon o visokom obrazovanju 4/13)

Scope: the only education act of the canton in `corpus/`, the Zakon o visokom obrazovanju (Službene novine SBK 4/13, the
original, never amended; `corpus/canton-srednjobosanski/zakon-o-visokom-obrazovanju`). The primary and secondary school
laws are scans only and not ingested (MH-765, MH-766); the preschool, adult-education and recognition laws are filed as
MH-767. No FBiH framework law on higher education is in `corpus/` (none was found by MH-193). The state
law that binds the canton is the Okvirni zakon o visokom obrazovanju u BiH (59/07, 59/09,
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini`), which the act names in čl. 3 st. 1 and applies
to what it does not regulate (čl. 162). The FBiH Zakon o radu (čl. 97 of the act applies it) was read where the act meets
it (čl. 96).

Read: all 163 articles of the act, in order, definitions (čl. 2), scope (čl. 1, 158) and the transitional and final
articles (čl. 152–163) first; all 66 articles of the framework law; the leads of MH-193
(`documentation/leads/mh-193-sbk-education.md`), each dispositioned below; the earlier canton findings of the same shape
(BIH-0565, BIH-0566, BIH-0668, BIH-0706, BIH-0739, BIH-0330, BIH-0333, BIH-0365, BIH-0366).

## 1. Recorded (3 candidates)

| Id | Pair | Kind, scope |
|---|---|---|
| BIH-0756 | čl. 11 st. 3 (a university in the field of arts may be founded with all three levels in three areas of art) vs framework čl. 10 st. 2 (the term 'univerzitet': five programmes in three listed scientific areas) | permission_conflict, entity_vs_state |
| BIH-0757 | čl. 67 st. 3, 5 (a scientific institute, a unit of the university, may be a legal person by the founding act) vs framework čl. 20 st. 1–2 (units have no legal personality independent of the institution) | permission_conflict, entity_vs_state |
| BIH-0758 | čl. 132 st. 2 (the study programme sets the split; pre-exam obligations 30–70 points) vs čl. 132 st. 3 (every subject: 70 during teaching, 30 on the final exam) | permission_conflict, intra_act |

## 2. The MH-193 leads, each dispositioned

- **čl. 20 st. 7** ('iz stavova (4) i (5)', where the Government's decisions are in st. 2, 3, 6), **čl. 21 st. 4** (loose reference
  to st. 2), **čl. 48 st. 1** ('iz člana 47.' for public documents of čl. 45), **čl. 99 st. 2** ('članova 121. i 122.'), **čl. 149
  st. 1 tač. a** ('član 11.' for the ban in čl. 12 st. 2), **čl. 150 st. 1 tač. a** ('stavu (3) člana 24.' for čl. 26 st. 3),
  **čl. 150 st. 1 tač. g**: wrong or loose cross-references whose targets exist. Mechanical (`mechanical-errors.md`), not
  findings, never listed in the record. None is a dead rule: each penal item states its offence in its own words ('ako otpočne
  s radom prije upisa u sudski registar', 'ako se … obavlja političko, stranačko ili vjersko organiziranje'), and čl. 48 st. 1
  states its own condition (no licence). Left for the linter's backlog (the linter flags only broken targets).
- **čl. 22 st. 2 tač. c and g** (the same duty twice), **čl. 22 st. 3** (calendar for the Assembly's act also where the founder
  is private), misprints (čl. 11 st. 2, 19 st. 4, 13 st. 1, 77 st. 2, 86 st. 2, 123 st. 1, 131 st. 2–3, 156 st. 3, 160):
  drafting slips with no clash; dropped.
- **čl. 18 st. 4 vs čl. 20, 21** (Ministry, Government and Assembly deciding on one elaborate; 60 days, 30 days, four months or
  31 July): read as one chain, not competing powers. The Ministry decides on consent on the expert commission's proposal
  (čl. 18 st. 4; on refusal, čl. 19 goes to the Government); with a positive opinion the Ministry forwards the request to the
  Government (čl. 20 st. 1–2), which decides on a private institution and proposes to the Assembly for a public one (čl. 21).
  Each body has its own step; the time limits are upper bounds counted from different events, so a body acting sooner meets
  them all (no impossible duty: a request completed on 31 March leaves the four months to 31 July, čl. 21 st. 1; later
  completion after the 60-day remedy of čl. 16 st. 6 squeezes the chain, but every limit is a maximum). Dropped.
- **čl. 16 st. 1 vs čl. 24 st. 5–6** (founding request by 31 March; request for the decision on conditions six months before the
  academic year; a decision issued in the current academic year valid for the next): consistent. A decision issued between
  1 October of year Y−1 and 30 September of Y (academic year Y−1/Y) is valid for enrolment in Y/Y+1, which starts on 1 October Y
  (čl. 141 st. 1), the year the founder planned under čl. 16 st. 1; the čl. 24 st. 5 request (documents: land register, permits)
  can be filed early. Not impossible; dropped.
- **čl. 15 st. 1, 3, 4; čl. 14 st. 1**: no clash ('privatne' is the complement of 'javne'). Dropped.
- **čl. 28 st. 2 ('ne može biti kraći od šest mjeseci') vs čl. 39 st. 2 ('ne dulji od šest mjeseci')**: the situations can
  overlap (a periodic check of čl. 28 finds that the institution no longer meets the conditions of its licence), but a
  time limit of exactly six months meets both, so no conduct is barred by one and required by the other (no `DutyConflict`);
  the two are also different procedures (the Ministry's five-yearly check; inspection with the Agency's proposal). Not
  recorded. Outside the grid (bounds on an outcome in months; run.py takes bound outcomes in KM only).
- **čl. 53 st. 1** (the senate 'predlaže' the other board members; no body named to appoint them): not a gap; the statute
  sets the rules 'za izbor članova upravnog odbora koje imenuje senat i osnivač' (čl. 50 tač. c), and the framework (čl. 15
  st. 1) has the senate appoint them. The founder's third, appointed by the Government after the Ministry's public
  competition for public institutions, meets framework čl. 15 st. 1 (BIH-0365 rejected the reading that the senate appoints
  all). Dropped.
- **čl. 57 st. 1 vs čl. 64 st. 1 tač. f** (senate elects the rector on a public competition / on the governing board's
  proposal): both can be honoured (the board proposes from the applicants to the competition, the senate elects); framework
  čl. 18 st. 1, 5 is met. 'imenovani' (čl. 60 st. 1, čl. 151 st. 1 tač. a) for an elected rector is terminology. Dropped.
- **čl. 67 st. 3–5**: within the act st. 5 is the narrower rule (settled); against framework čl. 20 recorded as **BIH-0757**.
- **čl. 28 st. 5** (decision sent to the Agency 'radi brisanja … iz registra', while the Ministry keeps the Register,
  čl. 26 st. 2–4): the sentence also names the registering court and the founder; the Agency keeps the State register of
  accredited institutions (framework čl. 49 al. 8). No clash. Dropped.
- **čl. 31 st. 4 and čl. 32** (founder's duty to let students finish elsewhere, st. 4 'bez dodatnih troškova'): the same duty,
  consistent. **čl. 31 st. 5** (elaborate only for 'javne'): a narrower duty, no clash. Dropped.
- **čl. 36 st. 1, čl. 37 st. 3 tač. a vs the framework** (the Ministry decides on accreditation on the Agency's recommendation):
  matches framework čl. 49 al. 5–6 (the Agency recommends; cantonal ministries decide). Dropped.
- **čl. 79 st. 1 and čl. 91 st. 3**: the same rule as framework čl. 34. **čl. 80 st. 1 vs čl. 91 st. 1** ('javni konkurs,
  odnosno javni oglas' for employment in general, the competition for academic staff): consistent. Dropped.
- **čl. 78 st. 1 tač. b vs čl. 84 st. 1 tač. b**: election to senior assistant needs the second cycle, re-election the third:
  the framework's words (čl. 28, 33 st. 1). **čl. 78 st. 1 tač. a, c vs čl. 79 st. 2**: no clash (st. 2 applies to whoever is
  re-elected). **čl. 78 st. 2 vs čl. 79 st. 2** (full professor: indefinite contract; every member: fixed term for the period of
  election): the framework's own pair (čl. 33 st. 2, 4), rejected as settled in BIH-0366 (the special rule for the permanently
  elected); the same holds here. Dropped.
- **čl. 84 st. 1 tač. a / čl. 85 tač. a vs čl. 86, 87** (ECTS minimum for assistants at universities only): the framework's
  own conditions (čl. 28–31). Dropped.
- **čl. 85 tač. c–e** (arts: docent at least second cycle, associate and full professor at least first): framework čl. 29 has
  'najmanje prvog ciklusa' for all three; the canton is stricter for the docent only. Minimum conditions are floors, so a
  stricter canton condition meets the framework; the uneven ladder is the canton's choice. Dropped.
- **čl. 96** (a full professor who meets the pension conditions may stay until 75): FBiH Zakon o radu čl. 94 tač. c ends the
  contract at 65 years and 15 years of insurance 'ako se poslodavac i radnik drugačije ne dogovore'; staying on is such an
  agreement. No clash. Dropped.
- **čl. 107 st. 3, čl. 110 st. 2 tač. b**: consistent (framework čl. 41 st. 2 has the same rule). Dropped.
- **čl. 108** (administrative dispute against final decisions 'iz stava (2) člana 106.'): the framework's own words (čl. 39
  st. 3); other decisions on students are administrative acts under the ZUP (čl. 111) and open to the general administrative
  dispute. Not a gap. Dropped.
- **čl. 132 st. 2 vs st. 3**: recorded as **BIH-0758**.
- **čl. 153 st. 1 tač. g vs čl. 154 st. 1, čl. 2 tač. j** (Ministry: criteria and measures; Government: standards and norms):
  different acts (the Ministry's bylaws; the Government's document of čl. 2 tač. j and čl. 25 st. 1). **čl. 153 st. 1 tač. a, f
  vs čl. 22 st. 5, čl. 123 st. 1** (Ministry vs minister): the minister heads the Ministry and signs its rulebooks. Dropped.
- **čl. 159 st. 1–3** (temporary accreditation by the Ministry by law; accreditation within two years): framework čl. 61 gives
  existing institutions temporary accreditation 'od nadležne institucije' and four years from 2007; the canton's later and
  shorter transitional period is within it. Dropped.
- **čl. 152 st. 3–4, čl. 153, 154, 155 st. 2, 159 st. 3, čl. 6 st. 2, čl. 11 st. 5**: periods counted from the act's own entry
  into force or fixed dates after it (30 September 2014), meetable when written (the act was never amended, so the BIH-0556
  pattern cannot occur). Whether they were met is not in the act. **čl. 152 st. 1** (the Sveučilište u Mostaru and the
  Univerzitet u Tuzli, seated in other cantons, continue work in the canton) and **čl. 154 st. 2**: transitional, no clash.

## 3. Further pairs considered (not in the MH-193 leads)

- **čl. 8 st. 2–3 vs framework čl. 23 st. 2–3** (police entry). St. 2 adds the **dean** to those whose permission lets the police
  in. The permission is read only *a contrario* from a prohibition ('ne mogu ulaziti bez dopuštenja rektora, dekana …'), the
  same reading the certify session of BIH-0333 declined to formalize for the Brčko head of an organisational unit (not
  formalized, title narrowed); and a statute may make deans persons the rector authorised. St. 3 requires 'odgovarajući nalog'
  for the crime-prevention exception, a stricter rule than framework st. 3 that keeps the protection the framework gives. Not
  recorded.
- **čl. 122 st. 3** (medical-group first cycle 'vrednuje sa 360') vs framework čl. 5 st. 3 ('do 360'): the canton's value lies
  within the framework's ceiling; the framework sets a maximum, not a range the institutions may choose from. Not recorded.
  **čl. 122 st. 1, 2** repeat framework čl. 5 st. 1–2 (the pairing '180 odnosno 240' with '60 odnosno 120 … u zbiru 300' read as
  the framework's: 180+120 or 240+60).
- **čl. 155 st. 4–6** (magistri of the old system and students of an old magistar study may obtain the doctorate under the old
  rules within five years, the seventh degree the magistar within four): framework čl. 59 st. 2 grants a right to students with
  an approved topic; it does not say 'samo', and no framework provision forbids the old-rule doctorate to others; the window
  ended in 2018. Not recorded.
- **čl. 13 st. 1** (full legal personality for 'svaka licencirana visokoškolska ustanova', public or private) vs framework
  čl. 19 ('licencirana javna'): the canton extends a power to private institutions; the framework does not deny it. Dropped.
- **čl. 24 st. 7, čl. 102 st. 1, 3** (enrolment decision with the Ministry's consent; quotas of foreign students by the Ministry,
  of students from the former SFRY states by the Government): st. 3 is the narrower case; the institution proposes in each.
  Against framework čl. 22 ('primati studente', 'u skladu s odredbama ovog zakona'): no prohibition of a ministry consent. Dropped.
- **čl. 64 st. 1 tač. h** (the senate 'daje saglasnost na izbor' of academic staff) vs framework čl. 16 st. 2 (the senate
  'bira akademsko osoblje na prijedlog naučno-nastavnog vijeća'): the act names no other electing body (čl. 84 st. 2 leaves
  the procedure to the general acts); a statute in which the senate elects on the council's proposal meets both. Dropped.
- **čl. 9 st. 2** (study in a foreign language with the Ministry's prior consent), **čl. 140 st. 1–2**, **čl. 25 st. 2–4**,
  **čl. 47 vs čl. 48 st. 1** (nullity declared by the Ministry / null by law): compatible. Dropped.
- **čl. 117 st. 2** (an ombudsman must meet 'uvjete za člana studentskoga predstavničkoga tijela propisane ovim zakonom',
  where the act prescribes none): the condition refers to nothing and is met by every student; not a dead rule.
- **čl. 121 st. 1, 3, čl. 122 st. 2, čl. 141 st. 3** (60 ECTS = a 40-hour week over a school year; 25–30 hours per ECTS;
  30 ECTS per semester; a semester at least 15 working weeks): 1 500–1 800 hours a year, 37.5–45 weeks of 40 hours; the
  15-week semester is a minimum. Consistent.
- **čl. 131** (grade conversion): searched with the schedule `sbk-zvo-131` (record, finite_case). **čl. 132 st. 4–6** (one
  point = 1 %, pass at 55 %, under 55 % fail): the bands 0–54 and 55–100 partition the points with one outcome each; no grade
  bands above the pass mark are given. No defect.

## 4. Definitions (definitions.py)

21 definitions, two circles, one same-scope pair. C1 «Nastavni plan i program» (čl. 2 tač. h) ↔ «Studijski program» (čl. 2
tač. m): a genus and its kind (a study programme is a curriculum that leads to a degree; a curriculum sets out the content and
structure of study programmes); satisfiable, and the least meaning is the one the act uses: harmless. C2 «Akreditacija»
(čl. 2 tač. b) mentions 'kriterija za akreditaciju': a self-mention naming the criteria, harmless. Same-scope pair
«Akreditacija» čl. 2 tač. b ('formalna potvrda (rješenje)') and čl. 36 st. 1 ('postupak provjere …, čega je rezultat rješenje o
akreditaciji'): one word for a procedure and the decision that ends it; čl. 36 st. 1 itself ties the two (the procedure results
in the decision), and each use takes its sense from its words ('postupak akreditacije', 'u postupku akreditacije' čl. 36 st. 2,
37 st. 3; 'rješenje o akreditaciji', 'Akreditacija … izdaje se najdulje na četiri godine' čl. 37 st. 4). The failure would rest
only on reading a figure of speech literally, which the act's own reading does not leave; not recorded. 'Licenca' (čl. 35
st. 1) and 'Licenciranje' (čl. 2 tač. g) are different terms; 'studentsko predstavničko tijelo' (čl. 112 st. 2 tač. a) and
'Predstavničko tijelo studenata' (čl. 2 tač. k) describe one body compatibly.

## 5. Grid-shaped material

Triage (`scripts/bulk/triage.py`): ten groups, two eligible. **čl. 81/count** (selection committee: at least three members;
at least five for multidisciplinary subjects): the counts are bounds on an outcome, not conditions; run.py takes bound
outcomes in KM only, so unsupported; read: ≥5 meets ≥3, st. 2 is the narrower case. **čl. 132/percent** (st. 4–6): run.py has
no percentage measure (a percentage enters only as a share bound in KM), so unsupported; read in section 3. The other groups
hold one provision each (čl. 18, 19, 28, 63, 93, 95, 122). Against the framework, the values coincide (ECTS čl. 122 = framework
čl. 5; senate students 15 % čl. 63 st. 2 = čl. 16 st. 4; board 7–11 with a third čl. 53 st. 1 = čl. 15 st. 1; election periods
čl. 78 = čl. 33; rector four years čl. 57 st. 1 = čl. 18 st. 5); a schedule holds one act of one legal order, so the pairs across
orders were compared by reading.

## 6. Joint compliance

Composition rules: governing board 7–11, at least a third by the founder (čl. 53 st. 1), and the incompatibilities of st. 4;
senate at least 15 % students 'iz svakog ciklusa' (čl. 63 st. 2); expert commissions of at least five (čl. 18 st. 2, 19 st. 4,
with a founder's representative and, in čl. 19, one member of the first commission), the five-member commission of čl. 24
st. 2 (university teachers and one founder's representative); selection committees (čl. 81). Read: each set of floors can be
met together (a board of 7 with 3 founder members; a senate whose student share is at least 15 % with a student from each
cycle among them; commissions whose totals exceed the named members). No Collective/Shares module was written.
