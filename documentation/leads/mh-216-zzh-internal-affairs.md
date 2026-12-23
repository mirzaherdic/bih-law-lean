# MH-216: Županija Zapadnohercegovačka, internal affairs — candidate search

Acts (ingested and extracted in MH-215): `corpus/canton-zapadnohercegovacki/zakon-o-unutarnjim-poslovima` (ZUP, Narodne
novine Županije Zapadnohercegovačke 12/03 with 1/04, 16/08, 14/16 and 15/21 applied; 45 entries) and
`corpus/canton-zapadnohercegovacki/zakon-o-policijskim-sluzbenicima-zupanije-zapadnohercegovacke` (ZPS, 8/07 with 16/07,
13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23 and 2/25 applied; 144 entries). Every paragraph and item of both is linked to
a norm or a review record (coverage: nothing unread or ambiguous). The ZPS is the cantonal model of 2006/2007 that the USK,
Posavski, Tuzlanski, ZDK, BPK and SBK police officers' laws follow, so their findings were read as controls and the ŽZH
counterparts checked (MH-152/153/500, MH-162, MH-171, MH-180, MH-189, MH-198); the ZUP of 2003 is close to the HNK interior
law (MH-207), whose findings were read too.

Federal law read where it binds the canton (all in `corpus/fbih/`): FBiH Zakon o unutrašnjim poslovima 81/14 čl. 1–9, 102,
103; FBiH Zakon o upravnom postupku čl. 1, 2, 222, 227 (through BIH-0381/0396/0764); FBiH Zakon o penzijskom i invalidskom
osiguranju čl. 2, 36–38, 40, 45, 46 (through BIH-0762/0763); FBiH Zakon o ministarskim, vladinim i drugim imenovanjima čl.
1, 3, 6, 8, 9, 12 (through BIH-0765); FBiH Zakon o radu čl. 1. No state law in `corpus/` governs the matters of the two acts
(the state laws on classified information, personal data and discrimination that ZPS čl. 33, 37, 46 tač. b and 107 tač. 26
touch are not ingested).

## What was read

Every entry of both acts in order: scope and definitions first (ZUP čl. 1–4, 30; ZPS čl. 1–4, 38 st. 3, 104a st. 1), the
transitional and final articles (ZUP čl. 38–42; ZPS čl. 126–139, with 126a of 17/08), then every chapter: the Ministry's
competences and structure (ZUP čl. 5–17), its management, the commissioner and the Independent Board (čl. 18–29), staff and
cooperation (čl. 30–37); police powers (ZPS čl. 5–35), duties and rights (čl. 36–41), vacancies, employment, training (čl.
42–58), the commissioner (čl. 59–62b), probation, transfers, surplus (čl. 63–68), ranks, promotion and evaluation (čl. 69–83),
pay (čl. 84–96), working time and leave (čl. 97–104), pension (čl. 104a–104b of 4/18), discipline, suspension (čl. 105–118),
damages (čl. 119–121), end of employment (čl. 122–123) and the police board (čl. 124–125). Each act was compared within
itself, the two with each other (the commissioner's conditions, appointment, mandate and dismissal; the Ministry's and the
commissioner's personnel powers) and both with the federal provisions above. The amendment history was read from the acts'
`meta.json` and edit lists (which article each amending law wrote).

## Tool searches

- `scripts/discovery/schedules/zzh-zps-101.json` (ZPS čl. 101 st. 2, the table of leave by years of working experience,
  rows from 'Od 3 do 5 godina' to 'Preko 25 godina', days as set by 21/21): fresh Lean search, overlaps at 5, 7, 10, 12, 15
  and 20 years (every shared end on the inclusive reading of 'od … do'), no gap from 3 years; all genuine (one provision,
  crossing conditions). Reread: BIH-0804. The first row ('Od 6 mjeseci do 3 godine') counts months and years and is in
  `outside`; its shared end at 3 years with the next row was read by hand and named in BIH-0804. To cite the rows,
  `run.py` now reads 'čl. 101 st. 2 row N' (the N-th line of cells after the header) and matches a finding citing the
  paragraph to it (test `Mh216`).
- `scripts/corpus/definitions.py` on both acts: 2 definitions (ZPS čl. 105 ¶3, a sentence the tool takes for one; čl. 106
  heading), 9 aliases, no circle, no pair of one term in one scope.
- Not taken by the grid: ZPS čl. 92 st. 2–3 ('10-15 godina' has no endpoint words; read: BIH-0805), čl. 112 st. 3 with st.
  6–7 (fine table by points with a fifth of the past points added: a computed total; read: BIH-0811), čl. 86 tač. 2 (0,5 % a
  year, at most 20 %: computed), čl. 87 st. 3–4, 88 st. 1, ZUP čl. 31 st. 2 (shares 'do 30%' with no ceiling words run.py
  reads, one provision per measure), čl. 90 (overtime by the hour of the day across midnight), čl. 106 tač. 4, 107 st. 1 tač.
  4, 20 and 122 st. 1 tač. a (days of absence counted in a month, in a year and consecutively: three measures).

## Candidates added (10)

Certify batches: MH-805 (BIH-0804, 0805, 0806), MH-806 (BIH-0807, 0808, 0809), MH-807 (BIH-0803, 0810, 0812); BIH-0811
(gap) is candidate only.

| Id | Provisions | Kind | Note |
|---|---|---|---|
| BIH-0803 | ZUP čl. 9 vs FBiH Zakon o unutrašnjim poslovima čl. 6 st. 1–2 | duty_conflict | in an urgent conflict of competence the cantonal minister's interim decision applies until the Federal Government decides vs the federal minister's until the Constitutional Court decides; counterpart of BIH-0780 (HNK), with a second clash (two ministers) |
| BIH-0804 | ZPS čl. 101 st. 2 (table, 21/21) | duty_conflict | leave rows share 3, 5, 7, 10, 12, 15, 20 years; from zzh-zps-101; counterpart of BIH-0759/0742/0710/0601/0685 |
| BIH-0805 | ZPS čl. 92 st. 2 vs st. 3 | duty_conflict | severance at exactly 15 years as a police officer (9 vs 12 salaries); counterpart of BIH-0760/0711; no most-favourable clause (čl. 97) |
| BIH-0806 | ZPS čl. 31 st. 2 vs čl. 28 st. 2 | permission_conflict | firearm against a fleeing vessel vs no firearm only to prevent escape; counterpart of BIH-0761/0743/0712/0603/0687 |
| BIH-0807 | ZPS čl. 104a st. 2 (4/18) vs FBiH ZPIO čl. 45 st. 1, 46 st. 1 | duty_conflict | best five years vs average of all years; counterpart of BIH-0762/0744/0713/0604 |
| BIH-0808 | ZPS čl. 104b (4/18) vs FBiH ZPIO čl. 37, 38 st. 1 | duty_conflict | special service counted as insurance service; counterpart of BIH-0763/0745/0714/0605 |
| BIH-0809 | ZPS čl. 63 st. 3 tač. b vs FBiH ZUP čl. 227 st. 1 | duty_conflict | eight vs 15 days after a negative probation grade; suspension and disciplinary appeals have 15 days (čl. 114 st. 6, 113 st. 1), so recorded as BIH-0764/0715 were |
| BIH-0810 | ZPS čl. 125 st. 3 vs appointments law čl. 3, 6, 8, 12 | duty_conflict | police board from proposals vs open competition; counterpart of BIH-0765/0747/0716/0607/0399 |
| BIH-0812 | ZUP čl. 39 st. 1 (as replaced by 16/08) | impossible_duty | the instruction of čl. 15a and the decision of čl. 31 due three months 'od dana stupanja na snagu ovog Zakona' (8 April 2004), four years before 16/08 wrote them; BIH-0409/0410 shape |
| BIH-0811 | ZPS čl. 112 st. 3 with st. 6, 7 | gap | the fine table has no row for totals with a fraction (9,2 …) that st. 6's factor 0,2 makes from minor points ('bodovi pripisani za svaku povredu', as Posavski and Tuzlanski); counterpart of BIH-0602/0686 |

## Pairs read and dropped

| Lead | Disposition | Reason |
|---|---|---|
| ZUP čl. 24 st. 4 (ten years of police experience, four in management, 1992–95 excluded) vs ZPS čl. 59 st. 1 (VII degree and the rank of glavni inspektor), čl. 126a (first appointment: samostalni inspektor, VII/I, 'druge uvjete propisane Zakonom o unutarnjim poslovima') | no collision | cumulative conditions: ZPS čl. 59 st. 2 adds 'druge uvjete utvrđene zakonom', ZUP čl. 24 st. 5 'ostale opće uvjete utvrđene zakonima'; a candidate meeting all meets both |
| ZUP čl. 24 st. 6 (four years, renewable once on the Board's recommendation) vs ZPS čl. 61 (four years, renewable once) | no collision | the same rule; the ZUP adds the recommendation |
| ZUP čl. 26 st. 2 tač. 7 (the Board proposes dismissal 'ako su ispunjeni slijedeći uvjeti: dokazani kriminal ili teža povreda službene dužnosti'), čl. 29 (the minister proposes dismissal to the Government; the Board considers it; its decision final and binding) vs ZPS čl. 62 (the appointing body 'može razriješiti' on request, permanent incapacity, failure to supervise, a serious breach, a conviction) | no collision | ZPS čl. 60 leaves the procedure and the body to the interior law; čl. 62 lists grounds the appointing body may act on, ZUP čl. 29 the route it takes (the minister's proposal, the Board's opinion and final word); the Board's own initiative (tač. 7) is one ground among those of čl. 62 (tač. d, e), not an exclusive list: both can be honoured (as MH-207 for HNK čl. 19f/61) |
| ZUP čl. 25 st. 2–3, 26–29, 41 (Independent Board appointed by the Assembly on the Commission's proposal) vs appointments law | no collision | as BIH-0401–0403: the cantonal law is silent on the competition, which the Assembly can hold |
| ZUP čl. 30 st. 6 (proportional representation by the 1991 census until Annex 7 is implemented, then under the FBiH Constitution) and ZPS čl. 4 (the 1991 census) | no collision | the same census; the BIH-0390/0391 split ('last census' vs 1991) does not arise |
| ZUP čl. 18 st. 3 al. 4 and 8 (the minister decides on admission, posting, termination and rights except for employees answering to the commissioner) vs čl. 23 tač. 4–5 and ZPS čl. 54, 58, 64, 67 (the commissioner) | no collision | the ZUP itself excepts the Police Administration's staff; the commissioner consults the minister (čl. 23 tač. 4–5) |
| ZUP čl. 22 st. 2 (the commissioner replaced by the chief of the uniformed police) | no collision | the ZPS has no substitution rule |
| ZUP čl. 35 st. 2 (awards by the minister, for the Police Administration on the commissioner's proposal) vs ZPS čl. 88, 102 st. 2 (the minister's supplement, the commissioner's two free days) | no collision | different measures; each body acts within its own |
| ZUP čl. 2 al. 8, 10 al. 21 (identity cards, personal names, vehicle registration, driving licences) vs state law | deferred (MH-804) | the state laws on identity cards and on personal names are not in corpus/; a competence question, candidate only (cf. BIH-0400) |
| ZUP čl. 30 st. 3–4, 31, 33 vs the ŽZH laws on civil servants and employees (16/08 …) | deferred (MH-804) | not in corpus/ |
| ZUP čl. 9 against the HNK finding BIH-0780 | recorded | BIH-0803 (cantonal minister instead of federal: a second clash) |
| ZPS čl. 92 st. 1 (six salaries) vs st. 2–3 | settled | st. 2 and 3 are narrower cases of st. 1 (specialis); st. 2 against st. 3 is BIH-0805 |
| ZPS čl. 93 st. 3 (death on duty: six net salaries) vs st. 4 (natural death: four) | no collision | different events |
| ZPS čl. 82 st. 1 (after a failed re-evaluation 'može se poduzeti' transfer or termination) vs čl. 122 st. 1 tač. d (two consecutive negative grades: employment ends) | not added | counterpart of BIH-0393 (rejected, MH-627) |
| ZPS čl. 101 st. 1 (20 to 30 days) vs the rows of st. 2 | no collision | every row lies between 20 and 30 |
| ZPS čl. 102 st. 1 (at most five days a year) vs its items (up to five days each) | no collision | the items are ceilings ('do …'); st. 2 is separate |
| ZPS čl. 100 st. 2 (overtime up to 4 hours a day, 20 a week), 63 st. 1 (probation six months) vs FBiH Zakon o radu | settled | the Zakon o radu yields to another law (čl. 1), and the ZPS applies the labour law 'ukoliko nije drugačije određeno ovim Zakonom' (čl. 97) |
| ZPS čl. 104 (12 months count as 16) vs FBiH ZPIO | no collision | as MH-198: ZPIO lets cantonal laws set posts with increased duration |
| ZPS čl. 104a st. 1 ('osoba definirana u članku 2.' ZPIO) with ZPIO čl. 2 st. 1 ('definisano posebnim zakonom') | no definition defect | a reference across legal orders that resolves to ZPS čl. 2 st. 2; one meaning |
| ZPS čl. 108 st. 4–5, 111, 113 st. 2, 116, 117 (time limits of the internal and disciplinary procedures, limitation) | no collision | limits on nested stretches that can all be met (5 months + 7 + 7 + 90 days within nine months); zastara is a bar that deciding earlier honours, interrupted under the FBiH Criminal Code (čl. 117 st. 4); čl. 116 st. 3 suspends the procedure during a criminal one |
| ZPS čl. 112 st. 3 rows vs st. 4, 8, 9, 10 (promotion suspension from 20 points; mandatory termination for tač. 13–26, for 60 points, for a prison sentence of six months) | no collision | tač. 13–26 carry 25 or 30 points (čl. 107 st. 2), in the row 'od 25 ili više', whose maximum is termination; st. 4 adds a measure. Corrected in MH-879: under st. 9 the total can stay below 25 (5 + 0,2 × 55 = 16, a row capped at a fine), so the two do prescribe different sanctions there; the pair is settled for st. 9 as the special rule (as BIH-0859, 0896), `documentation/leads/mh-879-police-60-points.md` |
| ZPS čl. 107 st. 2 (point groups 1–3, 4–6, 7–11, 12, 13–19, 20–26) | no gap | the groups cover every item of st. 1 once |
| ZPS čl. 106 tač. 4 (absence of one day in a month), 107 st. 1 tač. 4 (more than one and fewer than three days in a month), tač. 20 (three consecutive days or five in a year), 122 st. 1 tač. a (five consecutive days: resignation) | not added | three non-consecutive days in one month (and fewer than five in the year) fall under none of the three items; that is the act's silence on a conduct it does not list as a breach (čl. 105 st. 1: liability 'za povrede službene dužnosti propisane ovim Zakonom'), not a situation without an outcome; concurrence is settled by čl. 112 st. 5 |
| ZPS čl. 112 st. 10 and čl. 122 st. 1 tač. g (conviction to six months or more) | no collision | the disciplinary termination and the end of employment by law can both follow |
| ZPS čl. 27 st. 3 (warning before any means of force unless it endangers safety or is pointless) vs čl. 29 st. 3–4 (time to comply; no warning where it would endanger the task) | settled | čl. 29 is the rule for firearms (specialis) |
| ZPS čl. 29 st. 2 tač. 2 (firearm to arrest a dangerous person) vs čl. 30 st. 2 (minors), 31 st. 1 (vehicles in motion) | settled | čl. 30 st. 2 and 31 st. 1 are the narrower rules, each with the exception for defence against a direct attack |
| ZPS čl. 32 st. 4 (the commissioner assesses the use of force 'nakon dostavljenog mišljenja unutarnje kontrole' within eight days of receiving the report) | no impossible duty | internal control's opinion has no time limit of its own, but it is part of the police body the commissioner heads (ZUP čl. 18 al. 9, 21) and can be given within the eight days; a late opinion is a failure of another duty-holder, not a situation in which no conduct of the body complies |
| ZPS čl. 64 st. 2 (60 km) vs čl. 91 st. 1 (compensation from 60 km) | no collision | the same threshold, different outcomes that can all be given |
| ZPS čl. 87 st. 3–4 ('do 30%' and a larger supplement of 10%) | no collision | st. 4 is 'Uz dodatak iz stavaka 3.': in addition |
| ZPS čl. 115 st. 1 (70 %, 85 % with a family) | no collision | one rule with a feature |
| ZPS čl. 46 tač. b (age 18 to 27 for policajac, up to 35 for mlađi inspektor) | not compared | the state Zakon o zabrani diskriminacije is not in corpus/ |
| ZPS čl. 76 st. 5 ('Iznimno od stavka 3.', after 21/21 renumbered st. 3 as st. 4), čl. 133 ('članak 75. stavak 6.', čl. 75 has four paragraphs), čl. 136 st. 1 tač. c ('članak 134.' for the IPTF rule of čl. 135), ZUP čl. 25 st. 4 ('članka 27. stavak 2. i 3.', the old number of čl. 24 before 16/08 renumbered it), čl. 29 st. 5 ('iz stavka 3.' for the Government's explanation of st. 4), čl. 26 st. 2 (item 8 missing, as printed), ZPS čl. 97 (the 'Zakon o radu Županije Zapadnohercegovačke', a law not in corpus/) | not recorded | slips of reference or wording (mechanical, for the lint), no substantive effect |

## Single-provision techniques

- dead_rule: every joined condition and in-text reference read. ZPS čl. 31 st. 2 ('na plovnim putovima') can hold; čl. 104a
  st. 1 (15 years of uninterrupted insurance service as a police officer and the status at retirement) can hold; čl. 78
  st. 1–3 can hold (half the time, at most twice, not into viši inspektor and above); čl. 126a (the first appointment after a
  commissioner appointed under the earlier rules) could hold once and is spent; ZUP čl. 41 (until the end of the UN mission)
  and ZPS čl. 135–136 (IPTF certification) are spent by their own terms. The slips listed above are mechanical. No rule whose
  own conditions can never hold.
- impossible_duty: every time limit dated to the act that wrote it. ZPS čl. 127 st. 1, 131, 132, 133, 134 and 137 st. 2 run
  from the entry into force of 8/07 for duties of that law and could be met; no later amending law added an item under their
  lead-ins (the edit list holds no edit of čl. 127–134), so the BIH-0517/0718 pattern does not arise there; 4/18 čl. 7 and
  21/21 čl. 7 stay in the amending acts (meta.json); 17/08 (čl. 126a) and 4/18 (čl. 62a–62b, 104a–104b) inserted no period
  counted from 'ovog Zakona'. ZUP čl. 38 and 39 were replaced whole by 16/08 (its čl. 27, 28), and čl. 39 lists bylaws for
  articles 16/08 wrote (čl. 15a, 31, 35, 12a) due 'u roku tri mjeseca' / 'mjesec dana od dana stupanja na snagu ovog
  Zakona': on the literal reading of BIH-0409/0410/0517 (certified; BIH-0409 also on a text rebuilt in corpus/) the periods
  ended on 8 April and 8 February 2004, while 16/08 was adopted on 3 November 2008 (read in its gazette pages: 'Široki
  Brijeg, 03.studenoga 2008') and entered into force on 11 November 2008. Found: BIH-0812 (the instruction of čl. 15a and
  the decision of čl. 31). Not recorded: the rulebooks of čl. 35 and 12a, whose subjects the 2003 text already had (old čl.
  74, 14), and čl. 38 (the regulation on čl. 5, text of 12/03), which could be met in 2004. ZPS čl. 32 st. 1–4, 108 st. 3,
  111, 123 st. 1, 62b (duties with periods) can be met.
- gap: express domains read (ZUP čl. 1; ZPS čl. 1, 101 st. 2, 107 st. 2, 112 st. 3). Found: BIH-0811. Read and dropped: who
  leads the Police Administration (ZUP čl. 21–22: the commissioner, replaced by the chief of the uniformed police); a vacant
  commissioner's post after a Government refusal (ZUP čl. 28 st. 3–5: the Board's final decision); the minister's absence (čl.
  20); the absence days (above); time in rank (ZPS čl. 76 st. 1 covers every step from policajac to glavni inspektor; the
  promotion into generalni inspektor is by appointment, čl. 71).
- definition_defect: `definitions.py` found two definitions and no circle; by hand also ZUP čl. 2 (unutarnji poslovi), 24 st.
  4 ('rukovodnim radnim mjestom … smatra se'), 30 st. 2–4 (policijski službenici, državni službenici, namještenici); ZPS čl. 2
  st. 2 (policijski službenici), 38 st. 3 (članovi uže obitelji), 104a st. 1. 'Policijski službenik' is defined in each act
  (ZUP čl. 30 st. 2: the employees whose status the ZPS sets; ZPS čl. 2 st. 2: the members of the Police Administration with
  police powers): two acts, consistent. Each term is defined once in its scope.
- temporal_scope: both acts govern together today. ZUP: 12/03 (in force on the eighth day after 31. 12. 2003), 16/08 (in
  force on the day after 10. 11. 2008), 14/16, 15/21 (eighth day after 30. 6. 2021). ZPS: 8/07 (eighth day after 29. 6.
  2007) to 2/25 (eighth day after 23. 1. 2025); 27/23 read from the bill (meta.json). ZUP čl. 30 st. 2 cites the ZPS as
  '8/07 i 16/07' and čl. 126a of the ZPS the ZUP as '12/03 i 16/08': references to the acts in force. Every candidate's norms
  govern together today: BIH-0803 (ZUP 12/03 text and FBiH 81/14); BIH-0804 (one table, rows of 8/07 and days of 21/21);
  BIH-0805, 0806, 0809, 0810, 0811 (8/07); BIH-0807, 0808 (4/18 and ZPIO 13/18 as amended). The Zakon o plaćama i naknadama
  policijskih službenika ŽZH adopted in June 2026 and applying from 1. 6. 2026 (gazette, MH-867; the bill said 12. 12. 2026) repeals the ZPS's provisions on pay 'ako su
  drugačije uređene ovim Zakonom' (meta.json); it is not in corpus/ and was not read: BIH-0805 (severance, čl. 92) may be
  among the provisions it reaches: MH-797 ingests that law and MH-804 (blocked by it) compares it with the ZPS.
- joint_compliance: composition rules ZUP čl. 25 st. 3 (seven members: two Ministry and five experts), ZPS čl. 48 st. 1 (three
  officers of viši inspektor or higher and two civil servants), 77 st. 3 (three officers and two civil servants), 110 st. 2–3
  (chairman, two members and deputies: officers of viši inspektor or higher and civil servants, at least one lawyer), 125 st.
  1–2 (two officers of viši inspektor or higher and a civil servant, at least one lawyer), 129 st. 2 (five officers, the
  chairman and two others with ten years, a lawyer). No Collective/Shares module was written; read: each body's rules can be
  met together (the lawyer can be any of the named members; 2 + 5 = 7).
