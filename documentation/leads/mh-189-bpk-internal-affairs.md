# MH-189: Bosansko-podrinjski kanton Goražde, internal affairs — candidate search

Acts: `corpus/canton-bosansko-podrinjski/zakon-o-unutrasnjim-poslovima-bosansko-podrinjskog-kantona-gorazde` (ZUP,
Službene novine BPK Goražde 6/15, not amended, 86 articles) and
`corpus/canton-bosansko-podrinjski/zakon-o-policijskim-sluzbenicima-bosansko-podrinjskog-kantona-gorazde` (ZPS, 13/19 with
the correction 7/20 and the amending law 11/21 applied; 2/21 read and not applied as an edit of its own; 148 articles),
both ingested in MH-188. The ZPS of 2019 is not the 2006 cantonal model of the USK, Posavski, Tuzlanski and ZDK laws
article for article, but it keeps most of its rules (powers, promotion, leave bands, pension, police board), so the
counterparts of those laws' findings were read as controls (USK MH-152/153/500, Posavski MH-162, Tuzlanski MH-171, ZDK
MH-180).

Federal law read where it binds the canton (all in `corpus/fbih/`): FBiH Zakon o upravnom postupku čl. 1, 2, 222, 227
(BIH-0381/0396/0606/0690/0715); FBiH Zakon o penzijskom i invalidskom osiguranju čl. 2, 34, 36–38, 40, 45, 46
(BIH-0604/0688/0713, 0605/0689/0714); FBiH Zakon o ministarskim, vladinim i drugim imenovanjima čl. 1, 3, 6, 8, 9, 12
(BIH-0399/0607/0691/0716); FBiH Zakon o radu čl. 1, 38 (overtime); FBiH Zakon o unutrašnjim poslovima čl. 3, 6
(BIH-0400, BIH-0404–0406); Ustav FBiH čl. V.1 tač. a, c, IX.7, IX.11a and Amendment CXXVIII (BIH-0390).

## What was read

Every article of both acts in order, scope and definitions first (ZUP čl. 1–7, 63; ZPS čl. 1–4, 35 st. 1, 38, 105 st. 4,
120 st. 2), the transitional and final articles (ZUP čl. 81–86; ZPS čl. 140–148), then every chapter: the ZUP's
internal affairs and competences, budget and special fund, organisation, minister and commissioner, Independent Board
(composition, conditions, mandate, majorities), selection, appointment, annual grade, dismissal and discipline of the
commissioner, Odbor za žalbe javnosti, employees and cooperation; the ZPS's police powers (čl. 8–42), duties and rights,
recruitment and selection, training, assignment, transfers and surplus, the commissioner's employment, ranks,
promotion, evaluation, pay and allowances, working time and leave, pension (čl. 115–116), discipline, suspension,
damages, end of employment and the police board. Each act was compared within itself, the two with each other
(commissioner, discipline, suspension, rank on return, end of employment) and both with the federal provisions above.

## Tool searches

- `scripts/discovery/schedules/bpk-zps-112.json` (ZPS čl. 112 st. 2 tač. e–l: the increase of the annual leave by
  service, 'od 3 do 5 godina' … 'preko 25 godina'): fresh Lean search, overlaps at 5, 7, 10, 12, 15 and 20 years on the
  inclusive reading of 'od … do', no gap from 3 years; all genuine (one act, crossing conditions). Reread: BIH-0742.
- `scripts/discovery/schedules/bpk-zup-34.json` (ZUP čl. 34 st. 3–4, the Independent Board's majorities, both read a
  contrario): no overlap, no gap; the `noexc` variant (st. 4 not read as an exception to st. 3) collides at four votes on
  a decision on the commissioner, which the module proves apart with the exception.
- `scripts/corpus/definitions.py` on both acts: 5 definitions (ZUP čl. 59 st. 2; ZPS čl. 5 st. 2, 35 st. 1, 38 st. 1,
  117 st. 3), no circle, no pair of one term in one scope.
- Not taken by the grid (unsupported, read): ZPS čl. 124 st. 2 (fines by points: outcomes are a percentage of the salary
  for a number of months, two measures), čl. 125 st. 2 and 4 (accumulated points and summed sanctions, computed values),
  čl. 98 st. 3 (0,5 % a year up to 20 %, computed), čl. 99 st. 3–4 and 100 st. 1 (supplements 'do 30%', no ceiling words
  run.py reads), čl. 101 (overtime by the hour of the day, a window across midnight), čl. 111 st. 3 (overtime ceilings,
  one provision per measure; against the FBiH Zakon o radu čl. 38 st. 1 see the table), čl. 87 st. 1 (time in rank by
  degree, Bologna categories rather than counts).

## Candidates added (8)

| Id | Provisions | Kind | Note |
|---|---|---|---|
| BIH-0742 | ZPS čl. 112 st. 2 tač. e vs f | duty_conflict | leave bands share 5, 7, 10, 12, 15, 20 years; counterpart of BIH-0710/0601/0685; from bpk-zps-112 |
| BIH-0743 | ZPS čl. 32 st. 2 vs čl. 31 st. 2 | permission_conflict | firearm against a fleeing vessel vs no firearm only to prevent escape (BPK adds the escapes of čl. 30 st. 2 tač. c–d to the exceptions); counterpart of BIH-0712/0603/0687 |
| BIH-0744 | ZPS čl. 116 st. 2 vs FBiH ZPIO čl. 45 st. 1, 46 st. 1 | duty_conflict | best five years vs average of all years; counterpart of BIH-0713/0604/0688 |
| BIH-0745 | ZPS čl. 115 st. 2 vs FBiH ZPIO čl. 37, 38 st. 1 | duty_conflict | special service counted as insurance service; counterpart of BIH-0714/0605/0689 |
| BIH-0746 | ZPS čl. 131 st. 5 (three days) vs FBiH ZUP čl. 227 st. 1 | duty_conflict | appeal against suspension; counterpart of BIH-0396/0606; the eight-day appeals (probation dismissal čl. 69 st. 3 tač. b, the BIH-0690/0715 pair, and others) named in it, not recorded one by one |
| BIH-0747 | ZPS čl. 138 st. 5 vs appointments law čl. 3, 6, 8, 12 | duty_conflict | police board from proposals vs open competition; related to BIH-0716/0399/0607/0691 |
| BIH-0748 | ZUP čl. 4, ZPS čl. 4 st. 1 vs Ustav FBiH čl. V.1 tač. c, IX.11a, IX.7 | duty_conflict | national composition by the last census vs 1991 until Annex 7 is implemented; counterpart of BIH-0390 (certified); both BPK acts use the last census, so the BIH-0391 split does not arise |
| BIH-0749 | ZPS čl. 119 st. 1 tač. hh, st. 2, čl. 124 st. 2, 125 st. 1 | gap (scope amendment) | 11/21 relettered m)–gg) as n)–hh) and left the points of st. 2 ('s) do gg)') and čl. 125 st. 1 ('l) do gg)') unchanged; on the current letters hh) has no points and no row of the fine table |

## Pairs read and dropped

| Lead | Disposition | Reason |
|---|---|---|
| ZUP čl. 53 (commissioner: fine up to 40 % for six months or termination; termination where the breaches caused serious consequences and it is the only adequate sanction) vs čl. 49 tač. h | no collision | unlike USK čl. 59, Posavski čl. 51 and ZDK čl. 50 (BIH-0394, 0600, 0717), the BPK law sets no written warning for obstructing a disciplinary procedure; one rule with a condition for termination |
| ZUP čl. 45 tač. f (Board proposes dismissal for any final prison sentence) vs ZPS čl. 136 tač. i (employment ends by law, except traffic offences up to six months) | no collision | dismissal from the office and the end of employment can both follow (as in MH-180) |
| ZPS čl. 82 st. 1–3 (the commissioner gains generalni inspektor, returns to glavni inspektor) vs ZUP čl. 35 tač. d (candidate glavni inspektor or higher) | no collision | consistent; st. 4 covers a commissioner from an organ outside the ZPS; ZPS čl. 76 defers to the ZUP on selection and dismissal |
| ZPS čl. 131 st. 6–7 (the minister suspends the commissioner; appeal to the Government in three days) | not added apart | the ZUP has no suspension rule for the commissioner; the three-day period is named in BIH-0746 |
| ZPS čl. 136 tač. j ('prvosnažno izrečena disciplinska sankcija prestanka radnog odnosa') vs čl. 139 st. 5 (an appeal to the board suspends execution 'ukoliko nije drugačije propisano ovim Zakonom') | settled | čl. 136 tač. j is the 'otherwise provided' of the express clause |
| ZPS čl. 124 st. 3 (20 and more points: suspension of promotion, alone or with a fine) vs čl. 125 st. 2 (60 points in five years: termination) | no collision | st. 3 derogates only from the fine table ('Izuzetno od stava (2)'); termination under čl. 125 is a rule of its own, and čl. 125 st. 4 tač. d shows termination absorbs the other sanctions |
| ZPS čl. 124 st. 3 vs čl. 125 st. 1 (termination 'može' for items l)–gg) done with intent) | settled | every item of l)–gg) carries at least 25 points, so čl. 125 st. 1's cases are a subset of st. 3's: lex specialis |
| ZPS čl. 125 st. 4 tač. b (summed suspensions 'ne smije preći zakonom dređeni maksimum od 12 mjeseci') vs čl. 124 st. 1 tač. b, st. 3 (12 months to three years) | settled | the concurrence rules are the special rule for concurrence; each suspension is at least 12 months, so the capped sum is 12 months, which both allow. The words 'zakonom određeni maksimum od 12 mjeseci' misstate čl. 124 (three years): a slip, not a collision |
| ZPS čl. 99 st. 4 ('veći dodatak … od procenta određenog u skladu sa stavom (3) … u iznosu od 10%') | no defect | read as 10 points above the supplement of st. 3 (up to 30 %); a reading of 'a supplement of 10 % larger than st. 3's' would be impossible only where st. 3's exceeds 10 %, and the plain sense is the increase |
| ZPS čl. 104 st. 1 (six salaries) vs st. 2 (twelve with at least 15 years) | settled | st. 2 is a subset of st. 1 (specialis); no dash range like the '10-15 godina' of BIH-0711 |
| ZPS čl. 105 st. 3 (death on duty: six salaries) vs čl. 106 st. 2 (natural death: four salaries) | no collision | rights of the family that do not exclude each other; čl. 105 is the special rule for death on duty |
| ZPS čl. 111 st. 3 (overtime up to 4 hours a day and 20 a week) vs FBiH Zakon o radu čl. 38 st. 1 (at most 8 hours a week) | settled | the Zakon o radu applies 'ako drugim zakonom … nije drugačije određeno' (čl. 1), and the ZPS applies it 'ukoliko nije drugačije određeno ovim Zakonom' (čl. 108); unlike the FBiH ZUP (čl. 2, 'posebnim federalnim zakonom'), the Zakon o radu does not restrict the other law to a federal one |
| ZPS čl. 112 st. 1 ceiling of 36 days vs the increases of st. 2 | settled | the increases are the narrower rules (BIH-0065, zp-zps-108, zdk-zps-101) |
| ZPS čl. 115 st. 1 (12 months count as 16) vs FBiH ZPIO | no collision | ZPIO čl. 34 lets cantonal laws set posts with increased duration |
| ZPS čl. 69 st. 3 (probation 'zadovoljava' or higher / 'ne zadovoljava') | no gap | covers all five grades of čl. 93 st. 1 |
| ZPS čl. 94 (second 'ne zadovoljava': employment ends) vs čl. 136 tač. e | no collision | the same rule twice; no choice of measures, so the BIH-0393 pair does not arise |
| ZPS čl. 50 st. 1, 54 st. 1 tač. c, 85 st. 3, 86 st. 3–5, 87 st. 1 (degrees by rank) | no gap | čl. 87 st. 1 tač. c gives time in rank for VI, 180 ECTS and 240 ECTS or VII, tač. d for 180 and 240 or VII, matching čl. 86 st. 3–4; the BIH-0692 gap does not arise. A first cycle between 180 and 240 ECTS ('najmanje 180' in čl. 86 st. 4, 'sa 180' and 'sa najmanje 240' in čl. 87 st. 1 tač. d) would fall between the two times only if 'sa 180' is read as exactly 180; the act uses 180 and 240 as the two Bologna categories throughout, and the text does not fix the narrow reading (a gap needs a reading the text fixes, discovery.md) |
| ZPS čl. 118 st. 1 tač. d, čl. 119 st. 1 tač. c, t (absence one day a month, two days a month, five working days in a row) | no collision | concurrence by čl. 125 st. 3–4 |
| ZPS čl. 119 st. 1 tač. m and z (both 'upotreba sredstava prisile suprotno ovom Zakonu', on the current letters 25 and 30 points) | not recorded apart | one act fulfils two items, a concurrence of čl. 125 st. 3–4; the letter shift is the subject of BIH-0749 |
| ZPS čl. 121, 123, 127, 128 (time limits of the internal and disciplinary procedures, relative 60 / absolute 120 days) | no collision | limits on nested stretches that can all be met; interruptions (čl. 128) restart the relative periods within the absolute ones (as BIH-0398) |
| ZUP čl. 8 tač. r, 16 tač. g (citizenship tasks 'stavljeni u nadležnost Ministarstva' by the citizenship laws) | not added | qualified by the federal and state laws themselves; counterpart of BIH-0400 (rejected) does not even arise |
| ZUP čl. 9, 10, 69, 77 vs FBiH Zakon o unutrašnjim poslovima čl. 3, 6 | not added | as BIH-0404–0406 (rejected): entrusted tasks, conflict of competence, offences of other police bodies seen from both sides |
| ZUP čl. 24–34 (Independent Board appointed by the Assembly) vs the appointments law | no collision | čl. 28 st. 6 applies it expressly (as BIH-0401–0403) |
| ZUP čl. 56–58 (Odbor za žalbe javnosti appointed by the Assembly on the Komisija's proposal) vs the appointments law | no collision | the proposal can follow an open competition; unlike the police board, no closed list of proposers |
| ZUP čl. 41 st. 2 and čl. 39 (at least two candidates; one after a repeated competition) | no collision | čl. 41 st. 2 is the express exception |
| ZUP čl. 44 st. 5 ('prigovor na odluku iz stava (3)', the decision is in st. 4), čl. 36 st. 3 and čl. 39 ('15 od dana'), čl. 38 st. 3 ('člana 36. Stav (3) tačka c)'), čl. 81 tač. e ('član 62. stav (2)'); ZPS čl. 75 st. 5, 6, 9, čl. 141 tač. c, d, čl. 144 st. 6 | not recorded | slips of reference or wording (mechanical; LINT-00112, LINT-00113 for two of them), no substantive effect |

## Single-provision techniques

- dead_rule: every joined condition and in-text reference read. ZPS čl. 127 st. 2 and 4 (relative 60 and absolute 120
  days counted from the same day) work with the interruptions of čl. 128; čl. 125 st. 4 tač. b caps summed suspensions at
  the minimum (always 12 months), not a rule that cannot apply; čl. 144 st. 3–6 (UN/IPTF) can apply to an applicant who
  discloses a refused certification. No rule whose own conditions can never hold.
- impossible_duty: every time limit dated. The ZUP's periods (čl. 81, 82: three and six months from 3 July 2015) and
  the ZPS's (čl. 140: 30 days, 141–142: six months, 143: three months from 13 November 2019) could be met; ZUP čl. 81
  tač. e cites a 'član 62. stav (2)' that does not exist, but the uredba can be adopted. ZUP čl. 28 st. 5 and 57 st. 3
  (start the selection six months before a mandate ends) could fail only for a body whose mandate, kept by čl. 83, ended
  within six months of 3 July 2015; those dates are not in corpus/. The transitional provisions of 11/21 (its čl. 24–26:
  new disciplinary bodies and police board within 30 days, bylaws within 60 days) are provisions of the amending law,
  not applied to the act (meta.json) and not searched here.
- gap: express domains read (ZUP čl. 1, 34 st. 3–4, 44 st. 1; ZPS čl. 1, 69 st. 3, 87 st. 1, 101, 102, 104, 112 st. 2,
  119 st. 2 with čl. 124 st. 2). Found BIH-0749; the others are complete (table above; the fine table's rows take every
  whole number of points from 5, and a single breach carries 5, 10, 15, 20, 25 or 30 points; no fraction rule as in
  BIH-0602/0686).
- temporal_scope: the ZUP is 6/15 in one version (in force 3 July 2015, čl. 86; čl. 85 repealed the law of 9/10); the
  ZPS is 13/19 (in force 13 November 2019; čl. 146 repealed the law of 2006 and its amendments) with 11/21 (in force
  27 November 2021). Both govern together today; the ZPS is the later law, and where it touches the commissioner it
  defers to the ZUP (čl. 76, 77). The amendment's date decides the reading of BIH-0749. The federal acts were read as
  in corpus/.
- joint_compliance: composition rules ZUP čl. 25 (seven members, at least one lawyer, last census, gender), 50 st. 3, 51
  st. 2, 52 st. 2 (commissions of deputies with lawyers), 56 and 58 (three members: a civil servant and two citizens, the
  chair one of the citizens with ten years of legal work); ZPS čl. 57 st. 1 (three officers and two civil servants), 89
  st. 3, 122 st. 3–5 (disciplinary commission: chair and one member officers, one civil servant, a lawyer, the chair the
  highest rank), 138 st. 3–4 (two officers, one civil servant, a lawyer who chairs). No Collective/Shares module was
  written; read: each body's rules can be met together (the lawyer can be any member the rules allow; the census and
  gender rules are proportional rules on small bodies, not floors that add up beyond the whole).
