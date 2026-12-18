# MH-158: Županija Posavska Zakon o srednjem školstvu, candidate reading

Reader of the MH-158 sweep for one act: `corpus/canton-posavski/zakon-o-srednjem-skolstvu` (Narodne novine Županije
Posavske 12/19 – prečišćeni tekst, with 18/21, 11/22 and 7/24 applied, 103 entries). Read in full in `articles.jsonl`,
scope (čl. 1–2), the transitional and final articles (čl. 87–94) and the 7/24 insertions first. Compared with the state
**Okvirni zakon o osnovnom i srednjem obrazovanju u BiH** (18/03; read whole: scope and binding clause čl. 1, access
čl. 12–13, 17, 19–21, private schools čl. 26, 29–32, autonomy and standards čl. 41–45, management čl. 50–55,
transitional čl. 59–60) and the state **Okvirni zakon o srednjem stručnom obrazovanju i obuci** (63/08; read whole).
Candidates go to `findings/findings.json` through the parent session, which rereads them; the drafts are listed first.


## Parent session's decisions (MH-158)

The parent session reread the drafts against `articles.jsonl` and the state laws:

- **A** recorded as **BIH-0558**; **C** recorded as **BIH-0559**.
- **B dropped.** A `dead_rule` needs a scope that no situation meets. Here st. 2 names a situation: 'po isteku mandata ista
  osoba može ponovno biti imenovana', the expiry of a director's mandate. That is the case of st. 6, second indent, in
  which an acting director is appointed. On that reading the minister's substitute power has a case, so the condition can
  hold. What remains is a wrong paragraph number, a mechanical slip and not a finding.
- **D dropped.** On the canton's side the later and special Zakon o obrazovanju odraslih (10/19) now governs who adopts
  adult programmes. Its čl. 15 st. 5 has the Ministry adopt the formal programmes (retraining among them), which agrees
  with 'nadležni ministar donosi' of 63/08 čl. 21 st. 1. Its čl. 15 st. 6 has the organiser adopt the non-formal
  programmes (training, upskilling) with the Ministry's consent. Those are not the 'nastavni plan i program za obrazovanje
  i obuku odraslih' of the VET law. Read so, no canton norm in force collides.

## Candidates proposed

| Draft | Provisions | Kind / scope |
|---|---|---|
| A | čl. 4a st. 2 (inserted by 7/24): the Ministry adopts two rulebooks 'u roku od šest mjeseci od dana stupanja na snagu ovoga Zakona'; read in the act (čl. 92, 3/04) the period ended by 8 July 2005 at the latest, 19 years before the duty existed | `impossible_duty`, amendment (pattern of BIH-0425) |
| B | čl. 43 st. 7: the minister appoints the acting director 'u slučajevima iz stavka 2.'; st. 2 names no case (the cases are in st. 6) | `dead_rule`, intra_act (pattern of BIH-0407/0408); doubt: st. 2's 'po isteku mandata' |
| C | čl. 66 st. 4 (excellent pupils exempt from the final exam) vs 63/08 čl. 11 st. 2 (vocational education ends by taking the final exam/matura) | `permission_conflict`, entity_vs_state |
| D | čl. 28 st. 4, čl. 29 st. 2 (the school adopts adult training programmes with the minister's consent) vs 63/08 čl. 21 st. 1 (the competent minister adopts the curriculum for adult training) | `duty_conflict`, entity_vs_state (reading of BIH-0292/0293) |

## Leads of `mh-157-zp-education.md` ("Zakon o srednjem školstvu")

| Lead | Disposition | Reason |
|---|---|---|
| čl. 6b st. 1 cites 'člankom 7.' for the public needs (čl. 6a meant) | dropped | Mechanical. Not a dead rule: the sentence states a source of funding, no condition turns on it, and čl. 7 st. 3 does speak of a 'program javnih potreba'. |
| čl. 43 st. 7 'slučajevima iz stavka 2.' (st. 6 meant) | **candidate B** | St. 2 names no case for an acting director; on the literal reading the minister's substitute power has no case (as BIH-0407, 0408, 0431, 0432). Doubt written: 'po isteku mandata' in st. 2. |
| čl. 70 third indent 'prema članku 59.' (enrolment is čl. 61) | dropped | Mechanical. The condition can hold: a pupil whose re-examination before the commission (čl. 59) confirms a failing grade is not enrolled in the next grade. |
| čl. 86 tač. 2 (plan 'koji je donio ministar', čl. 10) | dropped | Mechanical: the parenthesis points, the offence is in the item's words; plans adopted by the Ministry exist (čl. 10a st. 4, čl. 58 st. 3), so the item can apply. |
| čl. 86 tač. 4 (textbooks the minister 'propisao'; čl. 20 says 'odobri') | dropped | Wording slip; the approved list is what the item means, and no conduct honours one and breaks the other. |
| čl. 86 tač. 5 (interrupting classes, čl. 23) | dropped | Mechanical: the parenthetical cites the wrong article; the offence stands on its own words. |
| čl. 22 st. 1 (all programmes: at most 1,120 hours a year, 32 a week, except mostly practical ones) vs st. 2 (7/24: gymnasium programmes 1,120–1,225 and 32–35) | dropped (settled) | A threshold collision: for a gymnasium programme of 1,121–1,225 hours (or 33–35 a week) st. 1 forbids what st. 2 allows. Gymnasium programmes are a strict part of st. 1's scope (they are not mostly practical), same act and rank: *lex specialis* settles it for st. 2. Below 1,120 both are met (1,120 honours both). A schedule would show the collision with a `Settled` verdict. |
| čl. 61 st. 4 (the board fixes the share of costs of a second repeat) vs st. 5 (the teachers' council decides 'Odluka iz stavka 4.' on a doctor's proposal) | dropped | Two decisions: the doctor's proposal fits only the exception 'zbog bolesti u duljem trajanju' (as čl. 64 st. 2); the council decides whether the exception applies, the board the amount. |
| čl. 25 st. 3 ('mogu' be educated in special institutions, only where regular schooling is impossible) vs st. 5 ('obrazuju se u posebnim organizacijama') | dropped | St. 5 read with st. 3: the a contrario rule of st. 3 (pupils with greater difficulties whom a regular school can educate stay there) is narrower than st. 5, so *specialis* settles it within the act, and the act read so says what state 18/03 čl. 19 st. 1–2 says. |
| čl. 25 st. 6 and 7 (7/24), overlapping powers of the minister | dropped | One body, two subjects (special organisations; pupils in regular schools and special classes). |
| čl. 28 st. 4 (Ministry's consent) vs čl. 29 st. 2 (minister's consent) | dropped | The Ministry acts through its minister: one consent meets both. (The pair with the state VET law is candidate D.) |
| čl. 67 st. 5 (minister: content and form of certificates) vs čl. 68 st. 2 (18/21: Ministry: forms of documentation, certificates included) | dropped | Ministry and minister again; one rulebook of the minister meets both. |
| čl. 44 st. 2 (local community among the groups) vs st. 4 (2 teachers' council, 2 founder, 1 parents' council) | dropped | St. 4 does not make the founder's two members its own representatives, and st. 2 names 'osnivača i lokalne zajednice' together; a board with one local community member among the founder's two meets both. The same composition against 18/03 čl. 51 st. 3: on the reading MH-489 settled ('ravnopravna zastupljenost' = every group represented, none more than one ahead; BIH-0260), a 2–1–1–1 board is open to the founder, so no collision; the cantonal law does not expressly allow a board without the local community. |
| čl. 44 st. 7 (public competition for all members) vs st. 8 (binding nominations) | dropped | A procedure meeting both exists (the councils nominate among the applicants; the minister's procedure, st. 12, joins them). |
| čl. 90 st. 2 (schools elect the boards) vs čl. 44 (the founder) | dropped | Transitional duty of 2004 (three months from the law's entry into force), long spent; 'prema odredbama ovog Zakona' sends the election to čl. 44. |
| čl. 45 st. 2 (the interim commission may not propose the director's appointment or dismissal; the board appoints, čl. 43 st. 3) | dropped | No two norms collide; the exception is badly worded (the board's appointment needs the minister's consent, and proposals to dismiss reach the board, čl. 43 st. 5). Not a defect kind. |
| čl. 7 st. 2 (private persons found schools 'kao javne ustanove') vs čl. 11 (private school with public rights) | dropped | Status labels, no conduct turns on them: a private founder gets the Ministry's prior consent (čl. 7 st. 2), the consent to the programme and the approval to start (čl. 11 st. 4, čl. 33). Nothing in the act defines 'javna ustanova'. |
| čl. 15 st. 6 (art schools among vocational schools) vs čl. 13 (listed apart) | dropped | A classification, not two definitions of one term; čl. 18 (art school ≥ 4 years) is special to čl. 15 st. 1. |
| 7/24 made čl. 72 st. 1 'Nastavnici … jesu: nastavnici, …'; čl. 88 says 'Profesori' | dropped | Terminology; čl. 88 is a transitional rule of 2004 whose two years are spent. |

## Further pairs read and dropped

- čl. 43 st. 7 (the minister appoints the acting director) vs 18/03 čl. 52 st. 1, 63/08 čl. 17 st. 1 (the board appoints
  the director): the framework laws govern the director's appointment, not an interim acting director; the board appoints
  first (st. 6). The board's appointment of the director 'uz suglasnost ministra' (st. 3) is procedure.
- čl. 56 (change of programme with the council's approval, possibly on passing differential exams) vs 18/03 čl. 13 st. 3–4
  (enrolment in the next grade, differences by 15 April): st. 3 recognises the time 'u skladu s … drugim uslovima
  utvrđenim važećim propisima' (BIH-0354's reading); an exam set before 15 April meets 'najkasnije do'.
- čl. 83 (a teacher's employment ends at the end of the half-year in which the labour-law conditions are met) vs FBiH
  Zakon o radu čl. 94 tač. c: the labour law applies 'ako drugim zakonom … nije drugačije određeno' (čl. 1), as BIH-0357.
- čl. 61 st. 4 (costs of a second repeat) vs 18/03 čl. 17 st. 2 (free 'u skladu sa zakonom'): the state rule defers to law.
- čl. 53 st. 2 (regular first-grade enrolment up to 17, exceptionally 18) vs 18/03 čl. 12 st. 5 (right to compete for any
  secondary school): an age rule for all applicants does not deny equal competition; older persons enrol as adults (čl. 28).
- čl. 53 st. 6 (private schools set enrolment conditions autonomously) vs 18/03 čl. 26 st. 2 (equal opportunities): compatible.
- čl. 11 st. 2–3 (a private school's own plan contains the 'zajednički dio') vs 18/03 čl. 31 st. 2 (only international
  schools may leave out the common core): čl. 9 st. 4 requires the common core in every plan.
- čl. 47a (advisory council: two labour-market representatives and a teachers' representative) vs 63/08 čl. 18 st. 1
  (drawn from the local labour market): 63/08 st. 2 leaves the composition to the statute; st. 1 names a pool.
- čl. 44 (no labour-market seat) vs 63/08 čl. 16 st. 2 (pools incl. the labour market): pools, no shares; the founder may
  choose such a member.
- čl. 6a st. 2 tač. d (Government's pedagogical standards fix the 'norma sati') vs čl. 79 st. 2 (weekly norm under the
  'pedagoški normativi' the minister adopts): two named instruments that can coexist and agree; unlike BIH-0266 not one act.
- čl. 46 (the board decides employment on the director's proposal) vs čl. 78 (the director, urgent fixed-term up to three
  months without competition): *specialis*. čl. 46 (appeals to the board) vs čl. 69 st. 5 (exclusion: appeal to the
  minister): *specialis*.
- čl. 62 st. 3 (general success: 'najmanje' 4,50 / 3,50 / 2,50 / 2,00): literally overlapping floors, each higher band a
  strict part of the lower; *specialis* gives the higher grade (threshold-shaped, see below).
- čl. 4 st. 4 (mother-tongue teaching 'bit će osigurana') vs 18/03 čl. 8 ('u najvećoj mjeri u kojoj je to izvodivo'):
  the canton gives more; the framework principles may not be lowered (čl. 1), not raised.
- 63/08 čl. 5 st. 2, čl. 6, 8–9, 13, 20 are copied by čl. 6c, 15, 10a, 27a, 85 st. 2: consistent.
- Cross-pair noted for the adult-education reader: the later Zakon o obrazovanju odraslih (10/19, 4/26) čl. 15 st. 5 has
  the Ministry adopt formal adult programmes (retraining among them) where this act's čl. 28 st. 4 / čl. 29 st. 2 have the
  organiser adopt them; posterior and specialis both point to the adult education law (settled inside cantonal law).

## Techniques (this act)

- **dead_rule**: read every condition and every internal reference of the act (the stale ones of the lead list too).
  Found: candidate B (čl. 43 st. 7). The other wrong references (čl. 6b st. 1, čl. 70, čl. 86) leave a condition that can
  hold or are pointers outside the condition.
- **impossible_duty**: read every time limit and duty with a date (čl. 4a st. 2, 19 st. 2, 23 st. 3, 33 st. 2–4, 43
  st. 6–10, 59 st. 2, 60 st. 3, 69 st. 4, 7, 75 st. 4–5, 77 st. 3–4, 87–90) against the edit list. Found: candidate A
  (čl. 4a st. 2, inserted by 7/24, counted from the law's 2004 entry into force). čl. 88–90 are spent transitional duties
  of the original law, not impossible (they existed while their periods ran).
- **gap**: the express domain is čl. 1 st. 1 (founding, organisation, financing, management and appointments, teachers'
  status, forms and types of schools, pupils' status). Checked the sequences an outcome must close: acting director after
  two months (st. 6 applies again), the interim commission (renewable, čl. 45 st. 4), failing the remedial exam (čl. 61),
  exhausting repeats (čl. 61 st. 2–3, čl. 70), the type of final exam in religious, special-needs and adult schools (left
  to the minister, čl. 66 st. 5: a delegated decision, not a gap). No gap.
- **temporal_scope**: one consolidated version; 18/21, 11/22 and 7/24 have only entry-into-force articles (in force
  31. 12. 2021, 21. 7. 2022, 1. 6. 2024), no transitional clause and no later date of application; 11/22 struck the limit
  on the director's reappointment without a transitional rule (no overlap of versions to compare). The 2004 transitional
  articles (čl. 87–91) are spent; čl. 91 repealed the 1/98 and 7/99 law (not in corpus). The only temporal defect is A.
- **joint_compliance**: čl. 44 (five members: two staff nominated by the teachers' council, two chosen by the founder, one
  nominated by the parents' council; at most two employed teachers, st. 5; director and shift leader excluded, st. 11;
  binding nominations, st. 8) can be met together (the founder and the parents' council choose non-staff). The case of a
  parents' nominee who is a teacher of the school (st. 5 against st. 8) is read with the reconciling rule that a nomination
  the law forbids does not bind. The ethnic-structure rule (st. 3, 'u načelu prema popisu … 1991.') is an open term:
  unsupported, not searched. čl. 22 st. 2 (gymnasium 32–35 hours a week) with st. 4 (at most six hours of theory a day)
  is not decidable from the act: it fixes neither the number of school days nor the share of exercises.
- **threshold-shaped material** (for the parent's schedules): čl. 22 st. 1–2 (annual and weekly hours; settled by
  specialis, above) and čl. 62 st. 3 (bands of the average, a two-decimal measure: hundredths are a whole unit) are the
  only groups of more than one rule; the triage's other groups are single provisions.
- **definition_defect**: the act has no definition article (`definitions.py`: 0 definitions); čl. 15 st. 6 ('Strukovne
  škole su …') is the only definitional list, defined once.
