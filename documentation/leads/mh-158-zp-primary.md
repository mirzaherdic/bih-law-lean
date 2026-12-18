# MH-158: Županija Posavska, Zakon o osnovnom školstvu — reading and leads

Act: `corpus/canton-posavski/zakon-o-osnovnom-skolstvu` (Narodne novine Županije Posavske 12/19 – prečišćeni tekst,
18/21, 11/22, 14/22, 7/23, 7/24; 100 entries, paragraphs numbered by position). Compared with the state **Okvirni zakon o
osnovnom i srednjem obrazovanju u BiH** (Službeni glasnik BiH 18/03, `corpus/state/okvirni-zakon-o-osnovnom-i-srednjem-obrazovanju-u-bosni-i-hercegovini`).
No FBiH framework law exists (education is cantonal).


## Parent session's decisions (MH-158)

Candidates 1–5 below are recorded as **BIH-0551 to BIH-0555**. The parent session **reversed** this reader's disposition of
the deadlines in the inserted articles (row 'Deadlines in inserted articles' below). The project has certified the literal
reading: 'ovoga Zakona' in text an amending act wrote into the amended act names the amended act (BIH-0425, the Županija's
Zakon o zdravstvenoj zaštiti, and BIH-0421 to BIH-0447, BIH-0514, BIH-0522). The same shape is recorded here for the
secondary (BIH-0558) and preschool (BIH-0564) laws. So čl. 3a st. 2 (7/24) is recorded as **BIH-0556**, and čl. 33a st. 6
(7/23) as **BIH-0557**, both `impossible_duty` (amendment, low), with the amending-act reading written as the doubt.

## What was read

Every article of the cantonal law, scope and goals (čl. 1–3a), the final and transitional articles (čl. 92–97) first,
with the amendment edit list (`scripts/corpus/amendments/canton-posavski-zakon-o-osnovnom-skolstvu.json`). The whole state
framework law (čl. 1–61): its binding clause (čl. 1 st. 16–17, čl. 59 st. 3), enrolment and catchment areas (čl. 12, 16),
religion (čl. 9), parents (čl. 22–28), private schools (čl. 29–32), common core and standards (čl. 42–49), school
board, director and councils (čl. 50–55), supervision and protection (čl. 56–58). The earlier canton-vs-state findings on
the same framework articles (BIH-0258, 0259, 0289–0298) were read to keep the readings consistent, in particular MH-489's
reading of 'ravnopravna zastupljenost' (BIH-0259 rejected_reason).

## Candidates proposed (5; `cand-primary.json`)

1. **čl. 40 st. 1 with čl. 41 st. 1, 8 vs framework čl. 16 st. 2, 4** (entity_vs_state, high): every child six by the
   start of the first grade (1 September) must be enrolled; the framework law starts compulsory education in the year
   the child is six by 1 April, an earlier start only on the parents' initiative or consent. Witness: born 15 May 2020.
   Same reading as BIH-0289 (certified, RS).
2. **čl. 40 st. 3–4 vs framework čl. 16 st. 4** (entity_vs_state, medium): deferral on the commission's proposal by the
   municipal/city service, without the parents; the framework law allows a later start only on their initiative or with
   their consent. Same shape as BIH-0290 (certified, RS).
3. **čl. 82 st. 5 vs framework čl. 52 st. 1** (entity_vs_state, medium): the minister himself appoints the director
   when the board's proposal is late or consent is refused; the framework law has the board appoint. Same reading as
   BIH-0292 (certified, RS), limited to the two fallback cases.
4. **čl. 52 st. 1, 3 vs čl. 53 st. 1–2** (intra_act, medium): a fifth-grader with one failing grade may move up on the
   council's decision, and must sit a remedial exam and repeat on failure; the conditions cross at grade V.
5. **čl. 24 st. 2 vs framework čl. 9 st. 2** (entity_vs_state, low): a chosen religious education stays compulsory
   until the start of the next school year; the framework law has pupils attend only while it accords with their or
   their parents' convictions.

## Leads of `documentation/leads/mh-157-zp-education.md` (Zakon o osnovnom školstvu)

| Lead | Disposition | Reason |
|---|---|---|
| čl. 74 st. 7–8 cite 'stavka 4.' after 14/22 renumbered; st. 6 'nastavnik', 'radnog odnosa' | dropped | Mechanical: the target exists (st. 4, the minister's rulebook), so the linter cannot flag it; the meaning (the dismissal of st. 5) is plain. Terms of st. 6 are wording, not a norm. |
| čl. 37 st. 3 cites čl. 32 for the load limits (they are in čl. 36) | dropped | Mechanical wrong reference. On the substance, st. 3 ('Izuzetno', extraordinary circumstances, minister's consent st. 4) is an express exception to čl. 36. |
| čl. 4 st. 2 cites framework čl. 42–44, čl. 19 st. 1 čl. 42, 43, 48 | dropped | Both point to the common core (čl. 48 is the agency implementing it); different citations of one obligation, no norm in conflict. |
| čl. 91 st. 1 tač. 1 fines starting work without the Ministry's 'suglasnost' (čl. 13 st. 3 only a finding) | dropped | The finding that the conditions are met (čl. 13 st. 3) is the act the school must wait for; naming it 'suglasnost' changes no situation. |
| čl. 91 st. 1 tač. 5 cites čl. 38 for interrupting teaching without a decision | dropped | čl. 38 st. 2–3 give the minister the decision on extraordinary circumstances and distance teaching; the reference fits. |
| Annual work programme: proposed by the teachers' council (čl. 21 st. 3), the director (čl. 81 st. 6), drafted by the council (čl. 85 st. 2) | dropped | Reconcilable: the council drafts and proposes, the director (who chairs the council, čl. 85 st. 3) submits; one proposal meets all three. Powers to propose do not exclude each other. |
| Board: čl. 83 st. 5 (founder's competition for all seats) vs st. 4 (nominated seats) | dropped | st. 6 reconciles them: the founder appoints all members after the competition, bound by the councils' nominations for their seats. |
| Board: čl. 87 st. 3 tač. 6 (parents' council 'kandidira i bira') vs čl. 83 st. 4, 6 | dropped | st. 3 lists activities the council 'mogu uključivati' (copied from framework čl. 53 st. 3 tač. f); its choice is the binding nomination of čl. 83 st. 6. |
| Board: čl. 94 st. 2 (the schools elect the members) | dropped | Transitional duty to hold the first election within three months of the 2004 law; spent. |
| čl. 82 st. 2: no term length since 11/22 | dropped (not searched as a gap) | The act names the Zakon o ustanovama as the general act (čl. 13 st. 2), which may fix the term; it is not in `corpus/`, so the subsidiary act could not be searched and no gap can be claimed. |
| Grade V: čl. 52 st. 1 vs čl. 53 st. 1 | **candidate 4** | See above. |
| čl. 10 st. 1, 4 vs st. 3 (consent for natural persons and religious communities) | dropped | st. 3 adds a condition (the Ministry's prior consent) to the founding st. 1 and 4 allow; both are met by founding with consent. |
| Ministry or minister: čl. 13 st. 3 / čl. 78 st. 3; čl. 33a st. 3 / st. 6; čl. 47 st. 1 / čl. 19 st. 1 | dropped | The minister heads the Ministry and issues its regulations; unlike BIH-0266 (minister vs Government) no second organ is named. čl. 78 st. 3 concerns adult programmes only. |
| 'S posebnim obrazovnim potrebama' kept in čl. 70 st. 2 | dropped | Terminology; no norm differs. |
| 7/24 čl. 1 counts the paragraphs of čl. 2 one lower | dropped | A consolidation note (in the edit list), not a norm. |
| Deadlines in inserted articles: čl. 3a st. 2 (six months), čl. 33a st. 6 (three months) | dropped by the reader; **recorded by the parent session as BIH-0556, BIH-0557** (see above) | 'Ovoga Zakona' in an inserted article is read as the amending law (1. 6. 2024 → 1. 12. 2024; 17. 6. 2023 → 17. 9. 2023): meetable when enacted; whether the Ministry met them is a fact, not a defect of the text. Read literally as the 2004 law they would have expired at publication, a reading the amending legislator cannot have meant. |

## Further pairs read and dropped

- **School board composition** čl. 83 st. 1, 2, 4 (2 staff, 2 chosen by the founder, 1 parents; members 'iz reda …
  osnivača i lokalne zajednice') vs framework čl. 51 st. 3: on MH-489's reading (every group represented, none more than
  one member ahead) the founder's two seats can go to one founder and one local-community representative (2-1-1-1), which
  st. 2 invites; a board meeting both exists. Not a candidate.
- **Transfers**: čl. 45 (transfer on the parents' request, decided by the two directors) vs čl. 41 st. 3 (a first
  enrolment or later transfer outside the catchment area only in exceptional circumstances, decided by the Ministry):
  čl. 41 st. 3 is the narrower rule for transfers out of the catchment area (specialis), and read so the canton agrees
  with framework čl. 12 st. 2–3 (unlike RS, BIH-0298). čl. 41 st. 4 (duty to enrol a pupil who moved) is narrower again.
- **Prijevodnica**: čl. 43 st. 2 has the old school issue it within seven days of the notice of enrolment in the new
  school, while čl. 91 st. 1 tač. 6 fines enrolling without it. Looked like the BIH-9003 shape, but čl. 43 st. 2 sets only
  a latest date after the notice and does not bar issuing it earlier on the parents' request, so a pupil can arrive
  with it: no impossible duty, no conflict.
- **Director**: čl. 82 st. 1 (the board dismisses with consent) and st. 4 (the minister may dismiss early): two powers,
  permissions never clash; the framework law says nothing on dismissal. čl. 82 st. 3 (acting director appointed by the
  board) and st. 5 (the minister appoints the director) can both be done in sequence.
- **Dissolved board** čl. 84 (a three-member commission appointed by the minister, at most three months, renewable) vs
  framework čl. 51 st. 1 ('Svaka škola ima školski odbor'): an interim measure the framework law does not regulate
  (čl. 50 leaves management procedures to cantonal law); not a collision of norms on one conduct.
- **Pedagogical standard** čl. 6 st. 2–3 (Government; space, equipment, teaching aids) vs čl. 31 st. 1 (the Ministry
  sets the norms of space, equipment and teaching aids): two acts can coexist (the standard and detailed norms); unlike
  BIH-0266 the law does not name one act with two authors.
- **Load limits** čl. 36 st. 1 (5/6 hours of regular teaching a day; electives not regular, st. 5) and st. 6 (25/30
  hours a week, electives included): two ceilings on different measures, never a clash.
- **General success** čl. 49 st. 3: bands 'najmanje 4,50', '3,50 do 4,49', … on an arithmetic mean leave holes between
  4,49 and 4,50 (a mean of 4,495); like the fening holes of ZJN čl. 108 st. 1, a rounding question, not a candidate. A
  pupil who moves up with a failing grade (čl. 52 st. 1, 4) has a general success 'nedovoljan' (čl. 49 st. 3 tač. e, st. 5):
  descriptive, no conduct clashes.
- **Achievement standards** čl. 47 st. 1 (the Agency recommends, the Ministry prescribes) vs framework čl. 47 (the
  Agency for standards 'ustanovljuje standarde'): the framework's agencies were later merged by a state law not in
  `corpus/` (the Agencija za predškolsko, osnovno i srednje obrazovanje the cantonal text names); not compared.
- **Expulsion** čl. 44 (no expulsion during compulsory schooling) vs čl. 61 st. 2 ('preseljenje u drugu školu'): a
  transfer, not an expulsion.
- **Religious education** čl. 24 st. 1 (choice among religions in BiH) and st. 3–4 agree with framework čl. 9 st. 1, 3, 4;
  only st. 2's timing is candidate 5.
- čl. 3 st. 1 (at least nine years) vs framework čl. 16 st. 2 (at least eight); čl. 57–58 vs framework čl. 19; čl. 10
  st. 4–5, čl. 13 st. 4 vs framework čl. 30–32; čl. 83 st. 3, 8 vs framework čl. 51 st. 4–5; čl. 87 vs čl. 53; čl. 88 vs
  čl. 54; čl. 85 st. 1 vs čl. 55 st. 1: the cantonal text repeats or tightens the framework law.
- čl. 77 st. 2 and st. 4 (employment ends on refusing a medical examination or a new post) were not compared with the
  FBiH Zakon o radu (outside this reading; the labour comparison of the education laws was done for USK in MH-481).

## Techniques by reading

- **dead_rule**: every conjunction of conditions read (čl. 40 st. 5, čl. 52 st. 1–2, čl. 53 st. 1, 4, čl. 71 st. 4,
  čl. 72 st. 4, čl. 82 st. 1, čl. 92): each can hold; none found.
- **impossible_duty**: the time limits and documents read (čl. 21 st. 3 programme by 30 September of the school year
  that starts 1 September; čl. 38 st. 6 calendar 30 days before; čl. 43 st. 2 prijevodnica, above; čl. 56 three days;
  čl. 94 st. 1; the inserted deadlines čl. 3a st. 2, čl. 33a st. 6 read as from the amending laws): none found.
- **gap**: express domain čl. 1 st. 1, 3 (the founding and functioning of institutions; compulsory schooling, other
  forms, adults). Progression read case by case (grades I–IV with two failing grades: no remedial exam, repeat under čl. 50
  a contrario; grade IX with one or two: remedial exam, čl. 53 st. 1, 4). The director's term (čl. 82 st. 2 after 11/22)
  could be a gap only if the Zakon o ustanovama, the general act named in čl. 13 st. 2, is silent; it is not in `corpus/`,
  so no gap is claimed. None found.
- **temporal_scope**: the five amending laws (18/21, 11/22, 14/22, 7/23, 7/24) are consolidated into one version; all
  provisions read govern together. Transitional provisions (čl. 92: two years for qualifications from 2004; čl. 93–94:
  six and three months) are spent; čl. 95 st. 2 repealed the 3/97 law, which no provision still applies except čl. 92 st. 1's
  reference for acquired rights. No candidate.
- **joint_compliance**: čl. 83 (5 members: 2 + 2 + 1, matches st. 1; with st. 2 and framework čl. 51 st. 3 met by a
  2-1-1-1 split, above). The national-structure rule (st. 3, framework čl. 51 st. 4, '1991 census') is an open measure
  against which seat counts cannot be checked: unsupported. čl. 84 st. 2 (three-member commission) has no composition rule.
