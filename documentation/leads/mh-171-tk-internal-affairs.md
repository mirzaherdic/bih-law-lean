# MH-171: Tuzlanski kanton, internal affairs — candidate search

Acts: `corpus/canton-tuzlanski/zakon-o-unutarnjim-poslovima-tuzlanskog-kantona` (ZUP, Službene novine TK 4/10 with the ten
amending laws to 14/18 applied, 89 articles) and `corpus/canton-tuzlanski/zakon-o-policijskim-sluzbenicima-tuzlanskog-kantona`
(ZPS, 7/22 – prečišćeni tekst with 17/23 and 10/26 applied, 153 articles), both ingested in MH-170. The ZPS is the cantonal
model of 2006 that the USK and Posavski police officers' laws also follow, so the USK (MH-152, MH-153, MH-500) and Posavski
(MH-162) findings were read as controls and their Tuzlanski counterparts checked. Parts of both acts are in Cyrillic
(amendments 8/13–11/18 and 10/26, Serbian edition); they were read like the rest.

Federal law read where it binds the canton: FBiH Zakon o unutrašnjim poslovima 81/14 čl. 1–9, 13–14, 37–39, 65–69, 96;
FBiH Zakon o ministarskim, vladinim i drugim imenovanjima čl. 1–3, 6, 8, 9, 12 (through BIH-0399/BIH-0607); FBiH Zakon o
upravnom postupku čl. 1, 2, 222, 227 (through BIH-0381/BIH-0396/BIH-0606); FBiH Zakon o penzijskom i invalidskom
osiguranju čl. 2, 34, 36–38, 40, 45, 46; FBiH Zakon o radu čl. 48 (annual leave after six months). TK Zakon o visokom
obrazovanju čl. 121 and the state Okvirni zakon o visokom obrazovanju čl. 4–6 (degrees, for BIH-0692).

## What was read

Every article of both acts in order: first the scope and definitions (ZUP čl. 1–5, 62; ZPS čl. 1–4, 37 st. 1, 44 st. 3,
69 st. 1), the transitional and final articles (ZUP čl. 83–88; ZPS čl. 134–150), then every chapter: the ZUP's tasks,
organisation, management, Independent Board, director's selection, evaluation, dismissal and discipline, Public Complaints
Board, employees and cooperation; the ZPS's police powers (čl. 7–40), duties and rights, employment, training, posting,
transfers, ranks, promotion, evaluation, pay, working conditions, pension, discipline, damages, end of employment and the
police board. Each act was compared within itself, the two with each other (director, Independent Board, discipline,
evaluation, police officers' status) and both with the federal provisions above.

## Candidates added (8)

| Id | Provisions | Kind | Note |
|---|---|---|---|
| BIH-0685 | ZPS čl. 107 st. 2 (rows 'од 2 до 5 година' vs 'од 5 до 8 година') | duty_conflict | annual-leave rows (10/26, Cyrillic) share 2, 5, 8, … 23 years on the inclusive reading; counterpart of BIH-0601; found by reading (run.py does not read Cyrillic) |
| BIH-0686 | ZPS čl. 120 st. 3 with st. 6, 7 | gap | the fine table has no row for totals with a fraction (9,2 to 9,8 …); counterpart of BIH-0602 |
| BIH-0687 | ZPS čl. 31 st. 2 vs čl. 28 st. 2 | permission_conflict | firearm against a vessel that does not stop vs ban on firearms only to prevent escape; counterpart of BIH-0603 |
| BIH-0688 | ZPS čl. 111 st. 2 vs FBiH ZPIO čl. 45 st. 1, 46 st. 1 | duty_conflict | pension coefficient from the best five years vs the average of all years; counterpart of BIH-0604 |
| BIH-0689 | ZPS čl. 112 vs FBiH ZPIO čl. 37, 38 st. 1 | duty_conflict | special (defence) service in single duration counted as insurance service vs 'ne čini staž osiguranja'; counterpart of BIH-0605 |
| BIH-0690 | ZPS čl. 69 st. 3 tač. b vs FBiH ZUP čl. 227 st. 1 | duty_conflict | eight-day appeal against dismissal after probation vs 15 days; the TK suspension appeal has 15 days (čl. 122 st. 7), so the BIH-0396/0606 pair does not arise and the other eight-day appeals are named in the explanation |
| BIH-0691 | ZPS čl. 133 st. 3 vs appointments law čl. 3, 6, 8, 12 | duty_conflict | police board appointed from proposals vs open competition; related to BIH-0399, BIH-0607 |
| BIH-0692 | ZPS čl. 82 st. 1 tač. 3 (with čl. 48 st. 1, 76 st. 2, 81 st. 3) | gap | time in rank given for the VI and the VII stupanj only, while 17/23 admits a first cycle of 180 ECTS to mlađi inspektor, paired with VII there and with VI in čl. 81 st. 3 |

## Pairs read and dropped

| Lead | Disposition | Reason |
|---|---|---|
| ZPS čl. 68 (the appointing body 'razriješit će' the director: on request, incapacity, unlawful work, a severe breach, a final criminal penalty) vs ZUP čl. 46–47 (dismissal on the proposal of the Independent Board and/or the minister, with the other's consent) | not added | the counterpart of BIH-0395 (rejected, `Bih0395.not_genuine`): two laws of one order and rank whose conditions cross; ZPS čl. 68 is a rule of the model law 6/06 and the ZUP's of 4/10, so posterior points to the ZUP (for the USK pair BIH-0395's module proves it settled whatever the date of the ZPS rule); ZUP čl. 46 st. 2 tač. b adopts the ZPS grounds besides |
| ZUP čl. 8 tač. t, 16 tač. h (Federation citizenship) vs 81/14 čl. 3 st. 1 tač. 4 | not added | the counterpart of BIH-0400 (rejected) |
| ZUP čl. 9, 71, 79 vs 81/14 čl. 3 st. 3, 6, 38 st. 2, 66, 96 | not added | as BIH-0404–0406: shared and entrusted tasks seen from both sides; urgent measures then immediate notice honour both; the ZUP has no conflict-of-competence clause of its own |
| ZUP čl. 4, 24 st. 4; ZPS čl. 4 (national composition) | no collision | all by the 1991 census, which the FBiH Constitution keeps until Annex 7 is implemented; the BIH-0390/0391 split does not arise |
| ZUP čl. 23–32 (Independent Board appointed by the Assembly) and čl. 54–58 (Public Complaints Board appointed by the Assembly's Commission from a list of at least two names per seat) vs the appointments law | no collision | both apply the appointments law expressly (čl. 27 st. 4, 58 st. 3) and are silent on nothing it requires; a list of two names lets the Commission appoint the first-ranked (as BIH-0401–0403) |
| ZUP čl. 48 (director answers for severe breaches under the ZPS) | not arising | the BIH-0394/BIH-0600 pair (written warning vs termination for the director's own breach list) needs a breach list of the ZUP; the TK ZUP has none |
| ZUP čl. 21 st. 4 (delegation to the heads of the uniformed and criminal police) vs ZPS čl. 117 st. 1 (minor sanctions by the director or an immediate superior he authorises) | not added | exclusivity only a contrario ('može ovlastiti', no 'samo'); ZPS čl. 117 is the special rule on minor sanctions |
| ZUP čl. 51 st. 2 (complaints against the director forwarded to the Independent Board in seven days) vs čl. 55 st. 3 tač. a (complaints against a police officer forwarded to the JPS) | no collision | forwarding to both honours both; čl. 51 is the special rule for the director |
| ZUP čl. 44 (director's annual grade by the Government on the proposals of the Board and the minister) vs ZPS čl. 86 st. 4, 87 st. 4 | no collision | the director is not graded by himself; the ZUP is the special rule (objection to the Government, eight days) |
| ZUP čl. 33 tač. d (director must hold the rank of glavni inspektor) vs ZPS čl. 77 | no collision | ZPS čl. 77 st. 3 covers a director from another police body |
| ZPS čl. 44 st. 1 tač. a, st. 2 and čl. 130 st. 1 tač. m (resignation on appointment to a post in a government body, except head and deputy head of a police body) | no collision | the exception for heads of police bodies is in both articles |
| ZPS čl. 120 st. 10 (mandatory termination for a final prison sentence 'od tri mjeseca ili težu kaznu', 17/23) vs čl. 130 st. 1 tač. i (employment ends for one 'dužem od tri mjeseci') | no collision | both terminate; at exactly three months employment ends by the disciplinary sanction (čl. 130 st. 1 tač. k), which tač. i does not forbid |
| ZPS čl. 120 st. 3 row '25 ili više' (maximum: termination) vs st. 8–9 (mandatory termination) | no collision | the mandatory cases lie within the rows whose maximum is termination |
| ZPS čl. 116 st. 4–5, 119 st. 4, 124 st. 1–2 (90 days, three plus two months, 90 days, 120 days, nine and 12 months), 125 | no collision | upper limits on nested stretches that can all be met (as BIH-0398); čl. 124 st. 3 is an express exception to st. 2, and čl. 125 st. 4–5 stop the limitation during it |
| ZPS čl. 98 st. 1 vs st. 2, 3 (severance six, nine, twelve months) | settled | st. 2 and 3 are narrower than st. 1 (lex specialis); '10-15 godina' and 'iznad 15' do not meet at 15 |
| ZPS čl. 88 st. 1 (second negative grade: transfer or termination 'može') vs čl. 130 st. 1 tač. f | not added | the counterpart of BIH-0393 (rejected) |
| ZPS čl. 69 st. 3 (probation 'zadovoljava' / 'ne zadovoljava') against the five grades of čl. 87 | no gap | 'zadovoljava' is the lowest passing grade; only 'ne zadovoljava' dismisses (čl. 130 st. 1 tač. c), and the rank is confirmed after a successful probation (čl. 76 st. 3) |
| ZPS čl. 59, 59a st. 4, 70 st. 5, 74 st. 5, 85 st. 3, 87 st. 4 (eight-day appeals) | in BIH-0690 | same question as BIH-0690, named in its explanation, not recorded one by one |
| ZPS čl. 93 st. 3–4 ('do 30%' and the larger supplement of '10%'), 94 | no collision | st. 4 is 'uz dodatak iz stavka (3)': in addition to it |
| ZPS čl. 108 st. 1 (at most seven days a year) vs its items, st. 2 | no collision | the items are ceilings ('do …'); st. 2 is a separate reward |
| ZPS čl. 107 st. 2 below six months | no gap | the table starts at six months; the FBiH Zakon o radu (čl. 48: leave after six months of work), applied by ZPS čl. 103, gives the same |
| ZPS čl. 110 (12 months count as 16) vs FBiH ZPIO | no collision | ZPIO čl. 34 lets cantonal laws set posts with increased duration |

## Single-provision techniques

- dead_rule: every joined condition and in-text reference read. ZPS čl. 81 st. 2 tač. 4 requires the internal exams of
  čl. 80 st. 2, which exist for two ranks only: read as required where čl. 80 st. 2 requires them. ZPS čl. 31 st. 2 speaks
  of 'morskim ili kopnenim plovnim putevima' (the canton has inland waters: its conditions can hold). ZPS čl. 134 st. 5
  ('Iznimno od članka 59.' of 6/06) and the other transitional rules of 6/06 are spent, not dead. ZPS čl. 147 cites the
  ethics code as 'članak 41. stavak (8)' (now st. 7 after 10/26) and ZUP čl. 44 st. 1–2 name the grading rulebook in two
  ways: mechanical, not findings. No rule whose own conditions can never hold.
- impossible_duty: ZUP čl. 40 st. 4 ('Nezavisni odbor ponavlja postupak odabira u roku od osam dana') could not be met
  if read as completing a new competition (applications run 15 days from the last publication, čl. 35 st. 2); read, as the
  USK and Posavski laws say expressly ('konkurs će se ponoviti u roku od 15 dana'), as beginning the repeated procedure
  within eight days, it can be met: not recorded. Every time limit dated to the act that wrote it: ZUP čl. 83, 84 run
  from 4/10 (čl. 84 st. 3 names no start; read with st. 1–2); ZPS čl. 135 st. 4, 139–142 from 6/06, whose text they are;
  ZPS čl. 147 from 14/18, named in it; 17/23 and 10/26 inserted no deadline counted from 'this law' (their inserted
  deadlines: čl. 58 st. 1, 59a st. 4, 116 st. 4, 124 st. 1, each counted from an event). ZUP čl. 27 st. 2 and 34 st. 2
  (start choosing three months before the mandate ends) could be impossible only for a Board kept by čl. 85 whose
  mandate ended within three months of 4/10's entry into force; those dates are not in corpus/: not recorded.
- gap: express domains read (ZUP čl. 1, ZPS čl. 1, ZPS čl. 82 st. 1, 107 st. 2, 120 st. 3). Found: BIH-0686, BIH-0692.
  Dropped: see the table (probation grades, leave below six months).
- definition_defect: `definitions.py` found seven definitions (ZUP čl. 42; ZPS čl. 37 st. 1, 44 st. 3, 69 st. 1, 113
  st. 3, 114, 115), no circle and no pair of one term in one scope; by hand also ZUP čl. 5 st. 2, 62 st. 2–3; ZPS čl. 2
  st. 2, 75 st. 4. 'Policijski službenik' is defined in each act consistently (two acts, two scopes: a control).
- temporal_scope: the ZUP is 4/10 with ten amending laws (11/18 renamed the commissioner 'директор Управе полиције'; its
  čl. 4 makes čl. 6 apply from the 2019 budget, bridged by čl. 18a st. 3); the ZPS is the consolidated 7/22 with 17/23 and
  10/26 (čl. 107, 116, 120 st. 10, 124 changed). ZUP čl. 33 tač. i cites the ZPS 6/06, 11/07 and čl. 62 st. 3 the civil
  service law 7/17 …: read as the laws in force. The only priority decided by dates is ZPS čl. 68 against ZUP čl. 46–47
  (posterior, as BIH-0395). The federal acts were read as in corpus/ (ZPIO with amendments to 6/26; FBiH ZUP 2/98, 48/99,
  61/22; appointments law with 65/13).
- joint_compliance: composition rules ZUP čl. 24 (seven members: five citizens, a civil servant, a former officer, a
  lawyer among them, 1991 census, gender), 50 st. 2–3, 56 (three members: an officer, two citizens, national and gender
  representation, a lawyer); ZPS čl. 54 st. 1, 4, 118 st. 2–3, 133 st. 1–2, 137 st. 2. No Collective/Shares module was
  written; each can be met (the lawyer can be one of the named members; the national and gender rules are proportional
  rules on small bodies, not floors that add up beyond the whole).

## Tool searches

- `scripts/discovery/schedules/tk-zup-32.json` (ZUP čl. 32 st. 2–3, the Independent Board's majorities, with both read a
  contrario): fresh Lean search, no overlap and no gap; the `noexc` variant (st. 3 not read as an exception to st. 2)
  collides at four votes on a decision on the director, which the module proves apart with the exception. Needed one
  run.py change: the value an a contrario rule names may be printed in one of its `spellings` ('su donesene' / 'je
  donesena'; test `Mh171`).
- Not taken by the grid: ZPS čl. 107 st. 2 (the 10/26 table, Cyrillic, which run.py does not read: read by hand, BIH-0685),
  čl. 120 st. 3 with st. 6 (a computed total: BIH-0686), čl. 98 st. 2 ('10-15 godina', a range with no endpoint words
  run.py reads), čl. 114 tač. 4 and 115 st. 1 tač. 4, 21 ('u trajanju od jednog dana' states a duration; tač. 21 mixes
  consecutive days and days in a year), ZPS čl. 93 st. 3–4, 94 st. 1 and ZUP čl. 63 st. 1 (supplements 'do 30%' of the
  basic salary with no ceiling words run.py reads).
