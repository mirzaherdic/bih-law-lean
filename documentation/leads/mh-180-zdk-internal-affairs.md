# MH-180: Zeničko-dobojski kanton, internal affairs — candidate search

Acts: `corpus/canton-zenicko-dobojski/zakon-o-unutrasnjim-poslovima-zenicko-dobojskog-kantona` (ZUP, Službene novine ZDK
13/18 with 6/19, 22/19, 21/20, 10/21 and 8/23 applied, 91 entries, čl. 85 repealed) and
`corpus/canton-zenicko-dobojski/zakon-o-policijskim-sluzbenicima-zenicko-dobojskog-kantona` (ZPS, 4/14 – prečišćeni tekst
with 2/18, 1/25 and 16/25 applied, 151 entries, čl. 91 repealed), both ingested in MH-179. The ZPS is the cantonal model
of 2006 that the USK, Posavski and Tuzlanski police officers' laws also follow, so their findings were read as controls
and the ZDK counterparts checked (USK MH-152/153/500, Posavski MH-162, Tuzlanski MH-171).

Federal law read where it binds the canton, through the counterpart findings' cited provisions (all in `corpus/fbih/`):
FBiH Zakon o upravnom postupku čl. 1, 2, 222, 227 (BIH-0381/0396/0690); FBiH Zakon o penzijskom i invalidskom
osiguranju čl. 2, 34, 36–38, 40, 45, 46 (BIH-0604/0688/0605/0689); FBiH Zakon o ministarskim, vladinim i drugim
imenovanjima čl. 1, 3, 6, 8, 9, 12 (BIH-0399/0607/0691); FBiH Zakon o radu čl. 19 st. 3 (most favourable right); FBiH
Zakon o unutrašnjim poslovima 81/14 čl. 3, 6 (BIH-0400, BIH-0404–0406). Gazette read besides `corpus/`: Službene novine ZDK
14/13 (the amending law of the ZPS, item 501, the issue meta.json cites) for BIH-0719; 8/06 is a scan without a text
layer and was not read.

## What was read

Every article of both acts in order: scope and definitions first (ZUP čl. 1–6a, 54 st. 4, 60; ZPS čl. 1–4, 33a, 33d,
38 st. 4, 63 st. 1, 106, 107), the transitional and final articles (ZUP čl. 83–90; ZPS čl. 126–139), then every chapter:
the ZUP's tasks, budget, organisation, minister and commissioner, Independent Board, competition and appointment, annual
grade, dismissal, discipline and suspension of the commissioner, Ured za pritužbe javnosti, employees, cadets and
cooperation; the ZPS's police powers (čl. 5–35), duties and rights, employment, training, the commissioner, probation,
transfers, surplus, ranks, promotion, evaluation, pay, working time and leave, discipline, suspension, damages, end of
employment, pension (čl. 123a–123b) and the police board. Each act was compared within itself, the two with each other
(commissioner, Independent Board, discipline, suspension, rank on return, retirement) and both with the federal
provisions above.

## Tool searches

- `scripts/discovery/schedules/zdk-zps-101.json` (ZPS čl. 101 st. 2 tač. a–h, 16/25: the increase of the annual leave by
  service, 'od 3 do 5 godina' … 'preko 25 godina'): fresh Lean search, overlaps at 5, 7, 10, 12, 15 and 20 years (every
  shared endpoint on the inclusive reading of 'od … do'), no gap from 3 years; all genuine (one act, crossing
  conditions). Reread: BIH-0710.
- `scripts/discovery/schedules/zdk-zup-31.json` (ZUP čl. 31 st. 5–6, the Independent Board's majorities, both read a
  contrario): no overlap, no gap; the `noexc` variant (st. 6 not read as an exception to st. 5) collides at four votes on
  a decision on the commissioner, which the module proves apart with the exception.
- `scripts/corpus/definitions.py` on both acts: 11 definitions, no circle; the one pair of one term (ZUP čl. 47 st. 3,
  ZPS čl. 105 st. 3, 'oslobađanje od krivične ili prekršajne odgovornosti') is two acts, two scopes (a control), with the
  same words.
- Not taken by the grid: ZPS čl. 92 st. 2–3 ('10-15 godina' is a dash range with no endpoint words run.py reads; read:
  BIH-0711), čl. 101 st. 2 tač. m–o ('12-18 mjeseci', '18-30 mjeseci': read, named in BIH-0710), čl. 101 st. 1 (a ceiling
  on a computed sum), čl. 112 st. 3 with st. 6–7 (a computed total), čl. 86 tač. b, 87 st. 3–4, 88 st. 1 and ZUP čl. 60
  st. 3, 50 st. 1 tač. b (shares 'do 30%', 'do 40%' of the basic salary with no ceiling words run.py reads; each one
  provision per measure), čl. 106 tač. d, 107 st. 1 tač. d, s and 122 st. 2 tač. j (days of absence counted in a month, in
  a year and consecutively: three measures).

## Candidates added (10)

| Id | Provisions | Kind | Note |
|---|---|---|---|
| BIH-0710 | ZPS čl. 101 st. 2 tač. a vs b (16/25) | duty_conflict | leave bands share 5, 7, 10, 12, 15, 20 years; counterpart of BIH-0601/0685; from zdk-zps-101 |
| BIH-0711 | ZPS čl. 92 st. 2 vs st. 3 | duty_conflict | severance at exactly 15 years (9 vs 12 salaries); BIH-0392 was rejected only by the USK most-favourable clause, which the ZDK law lacks |
| BIH-0712 | ZPS čl. 31 st. 2 vs čl. 28 st. 2 | permission_conflict | firearm against a fleeing vessel vs no firearm only to prevent escape; counterpart of BIH-0603/0687 |
| BIH-0713 | ZPS čl. 123a st. 2 (2/18) vs FBiH ZPIO čl. 45 st. 1, 46 st. 1 | duty_conflict | best five years vs average of all years; counterpart of BIH-0604/0688 |
| BIH-0714 | ZPS čl. 123b (2/18) vs FBiH ZPIO čl. 37, 38 st. 1 | duty_conflict | special service counted as insurance service; counterpart of BIH-0605/0689 |
| BIH-0715 | ZPS čl. 63 (appeal after negative probation) vs FBiH ZUP čl. 227 st. 1 | duty_conflict | eight vs 15 days; suspension and disciplinary appeals have 15 days (čl. 113 st. 1, 114 st. 7), so recorded as BIH-0690 was |
| BIH-0716 | ZPS čl. 125 st. 3 vs appointments law čl. 3, 6, 8, 12 | duty_conflict | police board from proposals vs open competition; related to BIH-0399/0607/0691 |
| BIH-0717 | ZUP čl. 50 st. 3 vs st. 4 | duty_conflict | written warning for obstructing a disciplinary procedure vs termination for serious consequences; counterpart of BIH-0394/0600 |
| BIH-0718 | ZUP čl. 84 st. 2 tač. a with čl. 90, čl. 7 st. 4 | impossible_duty | six months from 5 October 2018 (to 5 April 2019) for a duty that applies only from 1 January 2022 |
| BIH-0719 | ZPS čl. 133 tač. r (and i, k; čl. 134 tač. c) with čl. 36a st. 4, 126 st. 5 | impossible_duty | items 14/13 added under the 8/06 lead-in 'tri mjeseca od stupanja na snagu ovog Zakona'; counterpart of BIH-0517 |

## Pairs read and dropped

| Lead | Disposition | Reason |
|---|---|---|
| ZPS čl. 112 st. 3 with st. 6, 7 (fine table by points) | no gap | unlike Posavski and Tuzlanski (BIH-0602, BIH-0686: 'bodovi … za svaku povredu'), ZDK st. 6 multiplies by 0,2 only the points 'pripisani za težu povredu', which are multiples of five (čl. 107 st. 2), so a fifth of them is whole; minor points (st. 7, one each) enter whole; every total is a whole number and lies in a row |
| ZPS čl. 62 (the appointing body 'može razriješiti' the commissioner: on request, incapacity, failure to supervise, a final disciplinary decision for a severe breach, any final criminal penalty) vs ZUP čl. 42–44 | settled | counterpart of BIH-0395 (rejected); here ZUP čl. 39 st. 3 says expressly 'Mandat policijskog komesara može se prekinuti samo u slučajevima predviđenim ovim Zakonom', and the ZUP (13/18) is the later law: express and posterior both point to the ZUP |
| ZPS čl. 71 st. 2 (the commissioner returns to the rank of glavni inspektor) vs ZUP čl. 39 st. 5 (as changed by 10/21: returns to the rank he had before appointment) | settled | collide for a commissioner appointed under 10/21's čl. 33 tač. d (glavni or samostalni inspektor) from the rank of samostalni inspektor; the ZUP rule of 10/21 is later and as special (lex posterior); 8/23 restored tač. d and added čl. 42 st. 1 tač. g (dismissal of such a commissioner) |
| ZUP čl. 53 st. 2, 4 (commissioner suspended on a confirmed indictment, decision final, 85 % of salary) vs ZPS čl. 114 st. 7, 115 st. 1 (appeal in 15 days; 70 %, 85 % with a family) | settled | the ZUP rules name the commissioner and are later (13/18): specialis and posterior |
| ZUP čl. 39 st. 4 (8/23: the commissioner's employment ends at the end of the mandate, at most at 65) vs ZPS čl. 122 st. 2 tač. b (2/18) | no collision | an express exception ('Izuzetno od odredbe člana 122. stav (2) tačka b)'); both end employment at 65 |
| ZUP čl. 42 st. 1 tač. d (Board proposes dismissal for any prison sentence) vs ZPS čl. 122 st. 2 tač. g, 112 st. 10 (employment ends for six months or more) | no collision | dismissal from the office and the end of employment can both follow; the ZPS rules end employment by law |
| ZUP čl. 22 st. 1 tač. g, st. 4 vs ZPS čl. 109 st. 1 (minor sanctions by the commissioner or an authorised superior) | no collision | the ZPS adds the authorised superior; exclusivity only a contrario |
| ZUP čl. 9 tač. s, 17 tač. f (Federation citizenship) vs FBiH ZUP 81/14 čl. 3 | not added | counterpart of BIH-0400 (rejected competence) |
| ZUP čl. 9, 70, 72, 80–82 vs FBiH 81/14 čl. 3, 6 | not added | as BIH-0404–0406: entrusted tasks seen from both sides; the ZUP has no conflict-of-competence clause |
| ZUP čl. 4, 25 st. 3, 55 st. 4; ZPS čl. 4 (national composition) | no collision | all by the 1991 census; the BIH-0390/0391 split does not arise |
| ZUP čl. 24–32 and 54–59 (Independent Board, Ured, appointed by the Assembly after a public competition) vs the appointments law | no collision | both apply it expressly (čl. 28 st. 5, 57 st. 6) |
| ZUP čl. 33 tač. d (glavni inspektor, three years) vs ZPS čl. 59, 71 st. 3, 126 st. 5 | no collision | ZPS čl. 59 st. 2 adopts the conditions of other laws; čl. 126 st. 5 exempts from a condition čl. 59 does not set (a slip of the model text, spent before 2007) |
| ZUP čl. 41 (commissioner's grade by the Government, 'uspješan'/'ne zadovoljava', objection in eight days) vs ZPS čl. 80–81 | no collision | the commissioner is not graded by himself; the ZUP is the special rule |
| ZPS čl. 82 st. 1 (second negative grade: transfer or termination 'može') vs čl. 122 st. 2 tač. d | not added | counterpart of BIH-0393 (rejected) |
| ZPS čl. 42 st. 1 tač. b, 46 tač. c (mlađi inspektor with 180 ECTS or VI) vs čl. 70 st. 2 (VI only) | no gap | čl. 42 gives the 180 ECTS candidate the initial rank; čl. 76 st. 1 tač. c pairs 180 ECTS with VI and 240 with VII consistently, so the BIH-0692 gap does not arise |
| ZPS čl. 63 st. 3 (probation 'zadovoljava' or higher / 'ne zadovoljava') | no gap | covers all five grades of čl. 81 |
| ZPS čl. 102 st. 1 (at most five days a year) vs its items | no collision | the items are ceilings ('do …'); st. 2 and 3 are separate |
| ZPS čl. 108 st. 4–6, 111, 113 st. 2, 116, 117, 124 st. 5 (time limits of the disciplinary procedure) | no collision | limits on nested stretches that can all be met (as BIH-0398); čl. 116 st. 3 and 117 st. 5 suspend them during a criminal procedure |
| ZPS čl. 106 tač. d, 107 st. 1 tač. d, s, 122 st. 2 tač. j (absence) | no collision | concurrence by čl. 112 st. 5 and the minor-breach count; the end of employment by law (tač. j) and a disciplinary breach can both follow |
| ZPS čl. 112 st. 3 rows vs st. 8–10 (mandatory termination) | no collision | the mandatory cases of st. 8 lie in the row whose maximum is termination. Corrected in MH-879: those of st. 9 need not (5 + 0,2 × 55 = 16, a row capped at a fine); that pair is settled for st. 9 as the special rule (as BIH-0859, 0896), `documentation/leads/mh-879-police-60-points.md`; st. 10 is not by points and agrees with čl. 122 st. 2 tač. g |
| ZPS čl. 87 st. 3–4 ('do 30%' and the larger supplement '10%') | no collision | st. 4 is 'Uz dodatak iz stava (3)': in addition |
| ZPS čl. 101 st. 1 ceiling of 36 days vs the increases of st. 2 | settled | the increases are the narrower rules (BIH-0065, zp-zps-108) |
| ZPS čl. 104 (12 months count as 16) vs FBiH ZPIO | no collision | ZPIO čl. 34 lets cantonal laws set posts with increased duration |
| ZPS čl. 130a (14/13: 'u roku od šest mjeseci od dana stupanja na snagu ovog zakona') | not recorded | a permission ('može izuzeti'), never an impossible duty; it names the ZPS apart from 'ovog zakona' (the amending law) |
| ZUP čl. 83 st. 2 (Government decision of čl. 60 st. 4 within three months of the internal-organisation rulebook) | not recorded | čl. 60 st. 4 applies from 1 January 2022; whether the period ended before depends on the rulebook's date, not in corpus/ (named in BIH-0718) |

## Single-provision techniques

- dead_rule: every joined condition and in-text reference read. ZUP čl. 42 st. 1 tač. g (8/23: a commissioner appointed
  under the law in force at his appointment who does not meet čl. 33 tač. d) can hold for a commissioner appointed under
  10/21's wording; its 'članom 33. stav (1) tačka d)' cites a paragraph čl. 33 does not number (mechanical). ZUP čl. 41
  st. 5 'člana (4)', ZPS čl. 132 tač. a 'član 5. stav (4)', čl. 126 st. 5 (a condition čl. 59 does not set) and čl. 135
  st. 3 'ovog Zakona o izmjenama' are slips of reference, not findings. ZPS čl. 31 st. 2 ('morskim ili kopnenim plovnim
  putevima') can hold on inland waters. The transitional rules of 8/06 (čl. 126–131, 135–138) are spent. No rule whose own
  conditions can never hold.
- impossible_duty: every time limit dated to the act that wrote it. Found BIH-0718 (ZUP čl. 84 st. 2 tač. a, deferred
  by 6/19–21/20 past its period) and BIH-0719 (ZPS čl. 133 tač. i, k, r and čl. 134 tač. c, written by 14/13 under the
  8/06 lead-ins). The other ZUP periods (čl. 83 st. 1, 84 st. 1, 2 tač. b–e, 3, 86, 88) run from 5 October 2018 for duties
  that applied from 1 January 2019 and could be met; ZUP čl. 34 st. 1, 28 st. 3, 57 st. 8 (start the competition before a
  mandate ends) could fail only for a body whose mandate ended right after 13/18, whose dates are not in corpus/. The
  amending laws 2/18, 1/25 and 16/25 inserted no period counted from 'this law' (1/25 čl. 11, the Government's six months,
  is a provision of the amending law, not applied). 20/07 and 9/09 were not read: items of čl. 132–134 they may have added
  are not verified.
- gap: express domains read (ZUP čl. 1, ZPS čl. 1, ZPS čl. 101 st. 2, 112 st. 3, 63 st. 3, 76 st. 1). None found (the
  fine-table and degree gaps of the Tuzlanski law do not arise: see the table).
- temporal_scope: the ZUP is 13/18 with five amending laws (6/19, 22/19, 21/20 only moved dates of application, to
  1 January 2022; 10/21 and 8/23 changed čl. 33, 39, 42 and repealed čl. 85); the ZPS is the consolidated 4/14 with 2/18,
  1/25 and 16/25. Both govern together today. Dates decide BIH-0718 and BIH-0719 and the posterior verdicts in the table
  (ZPS čl. 62, 71 st. 2 against the ZUP). The federal acts were read as in corpus/.
- joint_compliance: composition rules ZUP čl. 25 (seven members, at least two lawyers, 1991 census, gender), 49 st. 2–3,
  55 (five members: four citizens and a civil servant, a lawyer, census, gender); ZPS čl. 49 st. 1, 110 st. 2, 125 st.
  1–2, 129 st. 2. No Collective/Shares module was written; read: each body's rules can be met together (the lawyers can be
  any of the named members; the census and gender rules are proportional rules on small bodies, not floors that add up
  beyond the whole).
