# MH-198: Srednjobosanski kanton, internal affairs — candidate search

Act: `corpus/canton-srednjobosanski/zakon-o-policijskim-sluzbenicima-kantona-sredisnja-bosna` (ZPS, Zakon o policijskim
službenicima Kantona Središnja Bosna, Croatian edition: the Ministry's text of 12/06 with 1/08 and 12/09, the amending laws
9/18 and 7/24 applied; 145 entries, 875 norms, every paragraph and item linked), ingested in MH-197. The canton's Zakon o
unutarnjim poslovima (3/97 … 4/05) is not in `corpus/` (scans only; MH-773 transcribes it); its search, and the comparison
of the two acts, is filed as MH-775 (blocked by MH-773). The ZPS is the cantonal model of 2006 that the USK, Posavski,
Tuzlanski, ZDK and BPK police officers' laws also follow, so their findings were read as controls and the SBK counterparts
checked (USK MH-152/153/500, Posavski MH-162, Tuzlanski MH-171, ZDK MH-180, BPK MH-189).

Federal law read where it binds the canton, through the counterpart findings' cited provisions (all in `corpus/fbih/`):
FBiH Zakon o upravnom postupku čl. 1, 2, 222, 227 (BIH-0381/0396/0715); FBiH Zakon o penzijskom i invalidskom osiguranju
čl. 2, 34, 36–38, 40, 45, 46 (BIH-0713/0714); FBiH Zakon o ministarskim, vladinim i drugim imenovanjima čl. 1, 3, 6, 8, 9,
12 (BIH-0716); FBiH Zakon o radu čl. 1, 19 st. 3, 38 (most favourable right, overtime, probation; as read in MH-180 and
MH-189); Ustav FBiH čl. V.1, IX.7, IX.11a (BIH-0390). No state law in `corpus/` governs the matters of the ZPS (the state
laws on classified information and on prohibition of discrimination that čl. 68 st. 1 tač. c, 122 st. 1 tač. m and 39
tač. g touch are not ingested).

## What was read

Every article in order: scope and definitions first (čl. 1–4, 38 st. 3, 101 st. 3, 104a st. 1, 128 st. 2, 130 st. 2), the
transitional and final articles (čl. 126–139, with 130a of 12/09), then every chapter: police powers (čl. 5–35, 7/24
replaced čl. 5, 11, 13, 15, 16, 18, 34, 36, 38), duties and rights (čl. 36–41, 40a of 7/24), vacancies and employment
(čl. 42–54), training, the commissioner (čl. 59–62), probation, transfers (čl. 64–68, 66a and 66b of 7/24, 68 replaced),
ranks, promotion and evaluation (čl. 69–83), pay and allowances (čl. 84–96), working time and leave (čl. 97–104), pension
(čl. 104a–104b of 9/18), discipline and suspension (čl. 105–118), damages, end of employment (čl. 122, 7/24) and the police
board (čl. 124–125). The act was compared within itself and with the federal provisions above. The amendment history was
read from `scripts/corpus/amendments/canton-srednjobosanski-zakon-o-policijskim-sluzbenicima-kantona-sredisnja-bosna.json`
(which article each of 9/18 and 7/24 changed).

## Tool searches

- `scripts/discovery/schedules/sbk-zps-101.json` (ZPS čl. 101 st. 2 tač. b podtač. 1–8, 7/24: the increase of the annual
  leave by service, 'od 3 do 5 godina' … 'preko 25 godina'): fresh Lean search, overlaps at 5, 7, 10, 12, 15 and 20 years
  (every shared endpoint on the inclusive reading of 'od … do'), no gap from 3 years; all genuine (one act, crossing
  conditions). Reread: BIH-0759. To cite the bands, `run.py` now reads a numbered sub-item of a lettered item
  ('čl. 101 st. 2 tač. b 3') and matches a finding's 'tač. b podtač. 3' to it (test `Mh714.test_numbered_sub_items_of_lettered_items`).
- `scripts/corpus/definitions.py` on the act: 3 definitions (čl. 105 st. 3, 106, 107 headings), no circle, no pair of one
  term in one scope.
- Not taken by the grid: čl. 92 st. 2–3 ('10 do 15 godina' has no endpoint word before 10; read: BIH-0760), čl. 101 st. 1
  (a ceiling on a computed sum) and st. 2 tač. a, c (categories and features that add up; schedule `outside`), čl. 112 st. 3
  with st. 6–7 (fine table by points summed over five years: a computed total, outcomes of a percentage for a number of
  months), čl. 86 tač. b (0,5 % a year, at most 20 %: computed), čl. 87 st. 3–4, 88 st. 1 (shares 'do 30%' with no ceiling
  words run.py reads, one provision per measure), čl. 90 (overtime by the hour of the day across midnight), čl. 106 tač. d,
  107 st. 1 tač. č, r and 122 st. 1 tač. a (days of absence counted in a month, in a year and consecutively: three measures).

## Candidates added (7)

| Id | Provisions | Kind | Note |
|---|---|---|---|
| BIH-0759 | ZPS čl. 101 st. 2 tač. b podtač. 1 vs 2 (7/24) | duty_conflict | leave bands share 5, 7, 10, 12, 15, 20 years; counterpart of BIH-0742/0710/0601/0685; from sbk-zps-101 |
| BIH-0760 | ZPS čl. 92 st. 2 vs st. 3 | duty_conflict | severance at exactly 15 years (9 vs 12 salaries); counterpart of BIH-0711; no most-favourable clause (čl. 97, 7/24), unlike USK BIH-0392 |
| BIH-0761 | ZPS čl. 31 st. 2 vs čl. 28 st. 2 | permission_conflict | firearm against a fleeing vessel vs no firearm only to prevent escape; counterpart of BIH-0743/0712/0603/0687 |
| BIH-0762 | ZPS čl. 104a st. 2 (9/18) vs FBiH ZPIO čl. 45 st. 1, 46 st. 1 | duty_conflict | best five years vs average of all years; counterpart of BIH-0744/0713 |
| BIH-0763 | ZPS čl. 104b (9/18) vs FBiH ZPIO čl. 37, 38 st. 1 | duty_conflict | special service counted as insurance service; counterpart of BIH-0745/0714 |
| BIH-0764 | ZPS čl. 63 st. 3 tač. b vs FBiH ZUP čl. 227 st. 1 | duty_conflict | eight vs 15 days after a negative probation grade; suspension and disciplinary appeals have 15 days (čl. 113 st. 1, 114 st. 6), so recorded as BIH-0715 was |
| BIH-0765 | ZPS čl. 125 st. 3 vs appointments law čl. 3, 6, 8, 12 | duty_conflict | police board from proposals vs open competition; related to BIH-0747/0716/0399 |

## Pairs read and dropped

| Lead | Disposition | Reason |
|---|---|---|
| ZPS čl. 4 (structure of police officers by the 1991 census) vs Ustav FBiH čl. IX.11a, V.1 tač. c, IX.7 | no collision | the Constitution uses the 1991 census until Annex 7 is implemented; the BIH-0390/0391 split would need a 'last census' rule in the canton's interior law, not in corpus/ (MH-775) |
| ZPS čl. 112 st. 3 with st. 6, 7 (fine table by points) | no gap | 7/24 deleted the factor 0,2 of st. 6 (meta.json): the points of the past five years are added whole; severe breaches carry 5 to 30 points (čl. 107 st. 2, every item a)–z) in one group), minor ones one point (st. 7); every total is a whole number and the rows cover every whole number from 5 ('Od 25 i više'); the BIH-0602/0686 gap does not arise |
| ZPS čl. 107 st. 2 (point groups 'a) do d)', 'e) do j)', 'k) do lj)', 'm) do nj)', 'o) do s)', 'š) do z)') | no gap | on the Croatian alphabet of the list (a, b, c, č, d, …, lj, …, nj, …, š, …, z) the groups cover every item of st. 1 once; the BIH-0749 gap does not arise |
| ZPS čl. 112 st. 3 rows vs st. 4, 8, 9 (promotion suspension from 20 points; mandatory termination for t)–z) and for 65 points) | no collision | every mandatory case lies in the row 'Od 25 i više', whose maximum is termination; st. 4 adds a measure (čl. 112 st. 2 tač. b) |
| ZPS čl. 82 st. 1 (after a failed re-evaluation 'može se poduzeti' transfer or termination) vs čl. 122 st. 1 tač. f (two consecutive negative grades: employment ends) | not added | counterpart of BIH-0393 (rejected, MH-627): a reading on which the transfer of čl. 82 st. 1 tač. a has no case is not taken; two consecutive annual or re-evaluation grades are the narrower case |
| ZPS čl. 66a (7/24: the commissioner may by telegram send an officer 'na premještaj radi obavljanja poslova i zadataka drugog radnog mjesta') vs čl. 64 st. 2–4 (7/24: a transfer 70 km or more only with consent; without it only in the body's interest, at most one year, not repeated) | no collision | read as a separate deployment (performing another post's tasks, by telegram, in service needs and emergencies), it is not a transfer 'prema stavku (3)' and the limits of st. 4 do not reach it; read as the same transfer, čl. 64 st. 3–4 (70 km or more, without consent) is the narrower rule within čl. 66a's 'potrebe službe … u interesu policijskoga tijela', so specialis keeps the one-year limit. Both written by 7/24 on the same day; neither reading leaves a genuine collision |
| ZPS čl. 76 st. 1 (7/24: minimum time in rank) and čl. 75 st. 2 tač. a, 75 st. 3, 78 st. 1 | no gap | no time is set for the promotion from stariji narednik to mlađi inspektor (an entry to the second access level by degree, čl. 75 st. 3, 74 st. 3); criterion (a) then asks for no time; the ZDK model text (čl. 76 st. 1) has the same omission and MH-180 found no gap. A gap needs a reading the text fixes (discovery.md) |
| ZPS čl. 75 st. 2 tač. d (internal exams of čl. 74 st. 2) vs čl. 74 st. 2 (exams only for narednik, mlađi inspektor, samostalni inspektor) | no defect | čl. 77 st. 6 names the officers 'koji ne moraju pristupiti internim ispitima': the criterion applies where an exam is required |
| ZPS čl. 78 st. 1 (special promotion: half the time 'i koji ispunjava uvjete iz članka 75') vs čl. 75 st. 2 tač. a (the full time) | no defect | 'uvjeti' are čl. 75 st. 1's conditions, the time a 'kriterij' of st. 2; on the other reading the half-time condition is redundant, never unsatisfiable, so no dead rule |
| ZPS čl. 92 st. 1 (six salaries) vs st. 2–3 | settled | st. 2 and 3 are narrower cases of st. 1 (specialis); st. 2 against st. 3 is BIH-0760 |
| ZPS čl. 93 st. 3 (death on duty: six net salaries) vs čl. 94 st. 2 (natural death: four) | no collision | different events |
| ZPS čl. 100 st. 2 (overtime up to 4 hours a day, 20 a week) and čl. 63 st. 1 (probation 12 months) vs FBiH Zakon o radu | settled | the Zakon o radu yields to another law (čl. 1, as read in MH-189), and the ZPS applies it 'ako nije drugačije određeno ovim zakonom' (čl. 97) |
| ZPS čl. 101 st. 1 ceiling of 30 days vs the increases of st. 2 | settled | the increases are the narrower rules (BIH-0065, zdk-zps-101, bpk-zps-112) |
| ZPS čl. 102 st. 1 (at most seven days a year) vs its items (up to five days each) | no collision | the items are ceilings ('do …'); st. 2 is separate |
| ZPS čl. 104 (12 months count as 16) vs FBiH ZPIO | no collision | ZPIO čl. 34 lets cantonal laws set posts with increased duration |
| ZPS čl. 104a st. 1 ('osoba definirana člankom 2.' ZPIO) with ZPIO čl. 2 st. 1 ('definisano posebnim zakonom') | no definition defect | a reference across legal orders that resolves to ZPS čl. 2 st. 2 (the special law's own definition); one meaning |
| ZPS čl. 108 st. 4–5, 111, 113 st. 2, 116, 117, 124 st. 5 (time limits of the internal and disciplinary procedures) | no collision | limits on nested stretches that can all be met (3 + 2 months within six; 3 + 3 months, 7 + 7 + 90 days within 13 months); zastara is a bar that deciding earlier honours, interrupted under the FBiH Criminal Code (čl. 117 st. 4); čl. 116 st. 3 and 117 st. 5 stop the periods during a criminal procedure; čl. 113 st. 2 (30 days) is the express 'drugačije propisano' of čl. 124 st. 5 (as BIH-0398) |
| ZPS čl. 106 tač. d, 107 st. 1 tač. č, r, 122 st. 1 tač. a (absence one day a month, two days a month, three in a row or five a year; five in a row is resignation) | no collision | concurrence by čl. 112 st. 5; the end of employment by law (tač. a) and a disciplinary breach can both follow |
| ZPS čl. 27 st. 3 (warning before any means of force unless it endangers safety or is pointless) vs čl. 29 st. 4 (no warning before firearms where it would endanger the police task) | settled | čl. 29 st. 4 is the rule for firearms (specialis) |
| ZPS čl. 29 st. 2 tač. b (firearm to arrest a dangerous person) vs čl. 31 st. 1 (no firearm at a moving vehicle unless used for an attack) and čl. 30 st. 2 (minors) | settled | čl. 31 st. 1 and 30 st. 2 are the narrower rules |
| ZPS čl. 64 st. 2 (consent from 70 km) vs čl. 91 st. 1 (compensation from 60 km) | no collision | different outcomes that can all be given |
| ZPS čl. 87 st. 3–4 ('do 30%' and the larger supplement '10%') | no collision | st. 4 is 'Uz dodatak iz stavka (3)': in addition |
| ZPS čl. 115 st. 1 (70 %, 85 % with a family) | no collision | one rule with a feature |
| ZPS čl. 62 (the appointing body 'može razriješiti' the commissioner) and čl. 59–61 vs the canton's interior law | not read | the interior law is not in corpus/ (MH-775) |
| ZPS čl. 46 tač. b (age 18 to 27 for policajac, up to 35 for mlađi inspektor) | not compared | the state Zakon o zabrani diskriminacije is not in corpus/ |
| ZPS čl. 126 st. 5 (exempts from 'tri godine staža u činu glavni inspektor', a condition čl. 59 does not set), čl. 132 tač. d ('članak 68., stavak (6)', LINT-00114), čl. 75 st. 2 tač. c ('tešku povredu'), čl. 135 st. 3 ('ovoga Zakona o izmjenama i dopnama'), čl. 122 st. 1 tač. j ('pravomoćna') | not recorded | slips of reference or wording (mechanical), spent transitional text, no substantive effect |

## Single-provision techniques

- dead_rule: every joined condition and in-text reference read. ZPS čl. 31 st. 2 ('morskim ili kopnenim plovnim
  putovima') can hold on inland waters; čl. 104a st. 1 (15 years of uninterrupted insurance service as a police officer and
  the status at retirement) and čl. 122 st. 1 tač. m (a security obstacle and a final surplus decision) can hold together;
  čl. 78 st. 1–3 can hold (half the time, at most twice, not into samostalni inspektor and above). The slips listed above
  are mechanical. The transitional rules of 12/06 and 12/09 (čl. 126–131, 130a, 135–138) are spent. No rule whose own
  conditions can never hold.
- impossible_duty: every time limit dated to the act that wrote it. Čl. 127 st. 3, 131, 132, 133, 134 and 137 st. 2 run
  from the entry into force of 12/06 for duties of that law and could be met; neither 9/18 nor 7/24 added an item under
  their lead-ins (the amendment file holds no edit of čl. 127–134), so the BIH-0517/0719 pattern does not arise; the bylaws
  7/24 calls for (čl. 40a st. 4) carry no period in the act. 7/24 čl. 38–39 are provisions of the amending law, not
  applied. Čl. 130a (12/09, 'u roku od 6 mjeseci') is a permission. Duties of the officer (čl. 32 st. 1: report before the
  end of the shift and send it within 24 hours; čl. 123 st. 1: seven days from the final decision) can be met.
- gap: express domains read (čl. 1, 63 st. 3, 76 st. 1, 101 st. 2, 107 st. 2, 112 st. 3). None found (see the table: the
  fine table, point groups, probation grades, education categories and time in rank are complete).
- temporal_scope: one act in three layers: 12/06 (with 1/08 and 12/09 as the Ministry prints them; dates of 2006–2009 not
  read), 9/18 (in force 21. 8. 2018: čl. 104a–104b) and 7/24 (in force 15. 6. 2024: 37 articles). Every candidate's norms
  govern together today; the intra-act pairs are each of one layer (BIH-0759: both bands 7/24; BIH-0760, 0761: 12/06). The
  federal acts were read as in corpus/ (ZPIO 13/18 before 9/18: different legal orders, so posterior does not decide).
- joint_compliance: composition rules čl. 48 st. 1 (three officers of samostalni inspektor or higher and two civil servants
  of at least stručni savjetnik), 110 st. 2–3 (chairman, two members and deputies: officers of viši inspektor or higher and
  a civil servant, at least one lawyer), 125 st. 1–2 (two officers of samostalni inspektor or higher and a civil servant,
  at least one lawyer), 129 st. 2 (five officers, the chairman and two others with ten years, a lawyer), 102 st. 1 (seven
  days a year over the items). No Collective/Shares module was written; read: each body's rules can be met together (the
  lawyer can be any of the named members), and čl. 102 st. 1 is a ceiling over entitlements, not duties on parts of a whole.
