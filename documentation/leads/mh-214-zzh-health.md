# MH-214: Zapadnohercegovački kanton health care candidate search — leads

Acts searched (both ingested by MH-213):

- `corpus/canton-zapadnohercegovacki/zakon-o-zdravstvenoj-zastiti`: Zakon o zdravstvenoj zaštiti, Narodne novine Županije
  Zapadnohercegovačke 3/13 (in force 16. 2. 2013, čl. 208) with 21/17 (in force 2. 12. 2017), 23/20 (26. 9. 2020) and 19/22
  (16. 7. 2022) applied; 209 entries (čl. 61a inserted, čl. 202 deleted), 994 norms. The 36 edits of
  `scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-zdravstvenoj-zastiti.json` were read so that each provision is
  dated to the act that wrote it.
- `corpus/canton-zapadnohercegovacki/zakon-o-ljekarnickoj-djelatnosti`: Zakon o ljekarničkoj djelatnosti, 6/21 (in force
  8. 4. 2021, čl. 69), never amended; 69 articles, 328 norms.

What binds the canton and was read for the comparison:

- FBiH Zakon o zdravstvenoj zaštiti (46/10, 75/13; `corpus/fbih/zakon-o-zdravstvenoj-zastiti`): the table of all 249 articles,
  and in full čl. 1, 13, 14, 46, 47, 51-73, 75, 77, 79, 81, 84, 90, 91, 93, 95, 96, 99, 100, 104-106, 127-129, 134-224 and
  225-236. The cantonal law copies the federal text article by article (same structure, Croatian wording); the comparison
  concentrated on every place where the cantonal text departs from it.
- Zakon o inspekcijama FBiH (73/14, 19/17) čl. 1, 18, 137, 139; Zakon o upravnom postupku FBiH (2/98, 48/99, 61/22): search of
  'kantonaln|konačn', čl. 12, 222, 224; Zakon o ministarskim, vladinim i drugim imenovanjima FBiH čl. 1-3.
- State Zakon o lijekovima i medicinskim sredstvima (58/08) čl. 2 (search), 62, 70, 74, 82, 83, 107, 109-111, 124.
- Not in `corpus/`, so not compared: the FBiH **Zakon o apotekarskoj djelatnosti** (the federal framework law for pharmacies;
  filed as MH-802, the comparison as MH-803), the cantonal Zakon o inspekcijama and Zakon o ministarskim, vladinim i drugim
  imenovanjima ŽZH, the federal rulebooks the acts refer to (recognition of internships abroad, leasing, private practice,
  supplementary work), the canton's pharmacy rulebook, the 2023 laws on the Zavod za javno zdravstvo and the four domovi
  zdravlja (MH-796).

Definitions, scope and transitional articles first: health law čl. 1-5, 22 st. 1, 26, 27, 41 st. 1, 115, 119, 151 st. 2-6, 201-208;
pharmacy law čl. 1, 3, 5, 7, 9, 29-31, 66-69. Then both acts in full, in order.

## Candidates added (5)

1. **BIH-0798** (permission_conflict, cross_jurisdiction, low): cantonal čl. 61 st. 8, from which 23/20 čl. 3 deleted ', ali
   najviše za još jedno mandatno razdoblje', against federal čl. 66 st. 12 ('ali najviše za još jedan mandatni period'). Same
   shape as the certified BIH-0462 (Posavski 7/26).
2. **BIH-0799** (permission_conflict, cross_jurisdiction, medium): cantonal čl. 61 st. 5 tač. a ('… odnosno fakultet društvenog
   smjera') with čl. 61a st. 1 (23/20: a deputy with a health degree 'Ukoliko je … izabran ravnatelj koji nema završen fakultet
   zdravstvenog usmjerenja') against federal čl. 66 st. 6 (medical, dental or pharmaceutical faculty). Bars would add up, but čl.
   61a st. 1 expressly takes a non-health director as lawful; read with the federal bar it would have no lawful case.
3. **BIH-0800** (duty_conflict, cross_jurisdiction, medium): cantonal čl. 172 st. 1, 3 (appeal against the cantonal health
   inspector to the cantonal Ministry, final) against federal čl. 202 st. 1, Zakon o inspekcijama čl. 137 st. 2 and ZUP čl. 224 st.
   4 (the director of the Federal Inspection Administration, the federal body). Same shape as the certified BIH-0461.
4. **BIH-0801** (permission_conflict, cross_jurisdiction, low): cantonal čl. 114 st. 2 (lease of a unit to another institution
   founded by the Županija 'bez javnog natječaja') against federal čl. 136 st. 1 (the director's public call for offers before
   any lease of a unit).
5. **BIH-0802** (duty_conflict, cross_jurisdiction, low): cantonal čl. 124 st. 1-2 (the cantonal Minister recognises an internship
   done abroad by a secondary-level health worker) against federal čl. 146 st. 1-2 (the federal minister recognises every
   internship done abroad). Competence read as exclusive, as in BIH-0463. MH-541 left the Posavski counterpart (ZP čl. 77a) as a
   mandate note; this candidate puts the question to a certify session.

## Leads dropped (semantic)

| Lead | Disposition | Reason |
|---|---|---|
| Health čl. 143 st. 1-4 (private practice may suspend work; notice only after 30 working days, request within 8 days after that) against čl. 197 st. 1 tač. g ('privremeno obustavi rad bez rješenja mjerodavnoga Ministra (članak 143. ovoga Zakona)') | dropped (closest miss) | Word for word the federal pair čl. 173 / čl. 229 st. 1 tač. 8, which BIH-0166 recorded and MH-451 rejected with a Lean theorem (`Bih0166.compatible`): the bracket '(članak 143.)' limits the offence to a suspension in breach of čl. 143, and čl. 141 ('u slučaju odsutnosti ili privremene obustave rada') tells a short absence from a suspension. The cantonal text has the same bracket and the same čl. 141. Not the Posavski wording of BIH-0464 (no request rule there). |
| Health čl. 64 st. 4 (no appeal against the Minister's dismissal of the director, 'ali se može pokrenuti radno-pravni spor') against federal čl. 69 st. 4 ('… upravni spor') | dropped | Two permissions to bring a dispute; neither text forbids the other remedy. Which court has jurisdiction is a matter for the procedural laws, not in `corpus/`. |
| Health čl. 52 st. 5-6 (19/22: registration on the founding act and the conformity decision; work begins 'nakon konačnosti rješenja' on the conditions) against federal čl. 57 st. 5-6 (registration on the conditions rješenje; work begins 'danom upisa u registar') | dropped (closest miss) | The federal registration needs the rješenje first; the cantonal finality condition is a further bar, and bars add up. A collision would need registration before the rješenje is final, which depends on whether the cantonal minister's rješenje is appealable (ZUP čl. 224 st. 4 would send an appeal to a federal body); the texts do not settle it. |
| Health čl. 52 st. 4 ('samo zdravstvenu djelatnost koja je utvrđena rješenjem Ministra') with st. 3 (the federal minister decides for a university-clinical hospital founded with the Federation) | dropped | St. 4 limits the activity to what the rješenje names; read with st. 3 the rješenje is the federal minister's for those institutions (federal čl. 57 st. 4 says 'nadležnog ministra'). Drafting, not a dead rule. |
| Health čl. 131 st. 2 ('Plan potrebnih specijalizacija … donosi Ministar') against federal čl. 154 st. 3 (the federal minister approves on 'godišnjeg plana … koji donosi na prijedlog kantonalnih ministarstava') | dropped | The cantonal plan of needs can be the canton's proposal on which the federal plan rests; the approval stays with the federal minister in both texts (cantonal st. 2 second sentence). |
| Health čl. 190 st. 6 and 192 st. 2 tač. c (the Županija's chamber sets the licensing criteria and the 'zajednički sadržaj stručnog usavršavanja' and keeps 'jedinstven registar') against federal čl. 221 st. 6, 223 (the federal chamber sets the common criteria and content and keeps the single register of the cantonal chambers' members) | dropped (closest miss) | Two acts by two bodies, not one: the cantonal chamber can adopt the federal common content and criteria as its own and keep its own register while the federal chamber keeps the single one, so both statutes' duties can be met. An overlap of competences, not a conduct no one can honour. |
| Health čl. 112 st. 3, 114 st. 1 (the cantonal Minister's positive opinion on surplus space, for every institution) against federal čl. 134 st. 3 (the federal minister's opinion for hospital institutions) | dropped | Opinions add up (as rejected BIH-0397): a hospital can obtain both. |
| Health čl. 113 (unit meets the rulebook on conditions for health activity) against federal čl. 135 (the rulebook on conditions for private practice) | dropped | Two sets of conditions, both can be met. |
| Health čl. 61 st. 5 (21/17 deleted the health-management knowledge), čl. 165 st. 1 (19/22 deleted the inspector's exam) against federal čl. 66 st. 6, 8 and čl. 195 | dropped | The canton left out bars; that is no permission against the federal bar (bars add up). The management condition is suspended by federal čl. 66 st. 8 until the federal bylaw and courses exist anyway. |
| Health čl. 151 st. 8 (working time by decision of the Vlada Županije on the minister's proposal) against federal čl. 181 st. 8 (cantonal regulation 'uz prethodno mišljenje nadležne komore') | dropped | The chamber's opinion adds to the cantonal procedure; both can be met. |
| Health čl. 59 st. 12 (21/17: appointments under the canton's regulations on appointments) against federal čl. 64 st. 16 ('u Federaciji') and the FBiH Zakon o ministarskim, vladinim i drugim imenovanjima čl. 1 st. 2 (applies 'na svim nivoima vlasti … uključujući kantone') | dropped | A reference to a procedure; whether the cantonal appointments law (not in `corpus/`) departs from the federal one is not read. |
| Health čl. 59, 60, 61 st. 1-4, 6, 7, 62-65, 66-73, 74 against federal čl. 64-81 | no collision | Composition, competences, consents and committees as in the federal law; the cantonal additions (Minister's consent to systematisation acts čl. 60 tač. f, the deputy director, v.d. director's qualifications čl. 62 st. 4) add conditions. |
| Health čl. 132-150 against federal čl. 162-180 | no collision | Identical except: čl. 147 omits the appeal against the čl. 135 rješenje (silence, not an exclusion), čl. 146 st. 2 omits 'na prijedlog nadležne komore'. |
| Health čl. 194-200 against federal čl. 225-232 | no collision | The cantonal fine ranges are the federal ones for the same conduct (no BIH-0709 pattern); the cantonal list omits some federal points (silence). |
| Health čl. 153-155 (supplementary work), 156-160, 161-171, 173-189 against federal čl. 183-201, 203-220 | no collision | Same texts (inspector's written decision within 8 days in both; 15 days to file the misdemeanour request in both). |
| Pharmacy čl. 5 st. 2 tač. c and čl. 15 st. 2 (two descriptions of the depo: 'isključivo na demografski ugroženim područjima' and '… odnosno u mjestima u kojima postoji potreba …') | dropped | The place is a founding condition, not the meaning of the term; 'odnosno' read as specifying where a depo may be founded. See definition_defect. |
| Pharmacy čl. 5 st. 2 tač. b ('ostalih proizvoda iz članka 4.') and čl. 15 st. 1 ('… iz članka 3.') | mechanical | A reference slip, not a finding (`docs/method/mechanical-errors.md`). |
| Pharmacy čl. 5 st. 2 tač. g (recept by doctors and specialists in primary care 'kao i ovlašteni specijalisti u hitnoj medicinskoj pomoći') against čl. 45 (who prescribes: no emergency specialists) | dropped | Čl. 45 is a list of prescribers without 'samo'; it bars no one the definition admits. |
| Pharmacy čl. 46 st. 2 (depots: no medicines with narcotics 'i psihotropne tvari') against čl. 5 st. 2 tač. c (narcotics only) | dropped | The rule is stricter than the definition; both can be met. |
| Pharmacy čl. 46 st. 3, 37 st. 2, 59 st. 1 tač. m (only magistri issue medicines, also in depots) | no collision | Consistent. |
| Pharmacy čl. 61-65 (offences): overlapping points (čl. 61 st. 1 tač. a / čl. 62 st. 1 tač. f; čl. 62 st. 1 tač. c / e) | dropped | Different offences with ranges that overlap; a fine meeting both exists, and the private practitioner's ranges (čl. 61 st. 3, 62 st. 3) are special to the health law's čl. 197 (pharmacy law čl. 1 st. 2, health law čl. 201 st. 2). |
| Pharmacy čl. 25 tač. b and čl. 61 st. 1 tač. b ('izuzev ako se ne radi o …') | dropped | An idiom for 'except where it is' (the intervention import of čl. 8 st. 3); read literally it would invert čl. 8 st. 3, which no reader does. |
| Pharmacy čl. 43 st. 3 (the state list of hospital medicines is the minimum of the federal Fund of Solidarity list) against state čl. 83 st. 2 | dropped | Consistent with the state law (the essential list is the minimum); whether a cantonal law may say what a federal list contains is a mandate question, not a conflict of conducts. |
| Pharmacy law as a whole against the state law čl. 62 st. 2 and 124 st. 4 ('propisom entiteta') | dropped | In the Federation health is a shared competence; the entity's regulation is read as including the cantons' (FBiH Constitution čl. III.2 tač. b, III.3). Not recorded. |
| Pharmacy čl. 12 st. 3 and health čl. 50 st. 3 (AKAZ, a federal agency, 'dužna je' define the standards) | dropped | Copies federal čl. 55 st. 3; a cantonal text restating a federal duty. |
| Pharmacy čl. 59 st. 3 (appeal against the pharmaceutical inspector 'na način i u rokovima predviđenim propisima o inspekcijama u Županiji') | not compared | Defers to the cantonal inspections law, not in `corpus/`; Zakon o inspekcijama FBiH čl. 137 st. 2 would govern decisions under the state Zakon o lijekovima. To be read with MH-803 if the cantonal law is ingested. |

## Other techniques

**finite_case.** Triage leads: health čl. 14 (grounds of discrimination), 30 st. 2 (rulebook), 50 st. 1 tač. d, 88 st. 4 (one
specialist per registered activity), 117 st. 4, 155 st. 1, 190 st. 1 (seven chambers); pharmacy čl. 12 st. 1 tač. c, 24 st. 1 tač.
c ('ovisno o vrsti medicinskog sredstva'), 66 st. 2. Each category maps to a list of duties or conditions that all apply (a
chamber per profession, staff per activity), not to one value or one of several lawful conducts, so neither a features schedule
nor a set outcome takes them. The categories that do sort outcomes (founder category → which minister decides, čl. 48, 52 st.
2-3; founder → who appoints the board, čl. 59 st. 4-5; which decisions are appealed to the Federal Ministry, čl. 147) were read:
within the act each category has one outcome; their collisions are with federal law (BIH-0800, BIH-0802), and a schedule holds
one act of one legal order. Not searched with a tool.

**threshold_grid.** Triage: 12 groups in the health law, 2 in the pharmacy law, none eligible ('one provision with … conditions,
nothing in the act to compare on a grid'). The numbers: health čl. 61 st. 5 tač. b and 61a st. 1 (five years), 62 st. 2 (v.d. at
most six months), 68 st. 2 (ethics council at least nine, one non-medical, two outsiders), 72 st. 2 (at least five), 74 st. 2 (at
least three), 96 st. 2 (once in four years), 121 st. 4 (five years of private practice), 143 st. 3-5 (30 working days, 8 and 3
days, four years), 153 st. 1 (one third of full time), 163 st. 3 (31 December), 165 st. 1 (three years), 171 st. 5 (8 days), 172
(8 days), 173 (15 days), 177 (24-48 hours), 182 (12 hours), 183 (six months), 194-200 (fine ranges), 201 (24 months), 206 (6
months); pharmacy čl. 25 tač. f and 42 (one-month stock), 54 st. 1 (00-24), 57 st. 3 (three years), 60 st. 5 (three days),
61-65 (fine ranges, ban up to six months), 66 (3 months), 67 (16 months). Each is a single rule on its measure (a qualification
floor, a deadline, a ceiling) with no second rule sorting the same measure in the same act; counted from events (dates plus
days) or outcomes on the conduct itself, which the grid takes only as KM bounds. The fine ranges are the federal ones (identical)
and two legal orders do not go in one schedule. Read by hand: no overlap or gap.

**dead_rule.** Every joined condition and in-text reference that is part of a condition read: health čl. 34 st. 4, 52 st. 2-4, 53,
61 st. 5, 61a, 62 st. 4, 64 st. 2-3, 72 st. 4, 77 st. 4, 92 st. 1 ('osim uvjeta iz članka 98.': a reference slip,
mechanical), 95 st. 3, 103 st. 4, 105 st. 3, 114 st. 1-2, 134 st. 2, 138 st. 6, 145 st. 1 tač. e, 147 st. 1, 179 st. 2, 182 st. 3,
194-200 (each point with its citation); pharmacy čl. 15 st. 2, 16 st. 2, 17 st. 4, 18 st. 2, 20, 25 tač. b, 36 st. 3, 49 st. 2,
59 st. 1 tač. a, l, m, o, 61-64 (each point with its citation), 68. None can never hold (čl. 52 st. 4 above).

**impossible_duty.** Time limits and documents presupposed: health čl. 201 st. 1, 3 (24 months from 16. 2. 2013), 206 (6
months), 163 st. 3, 171 st. 5, 173 st. 1, 177 st. 1-2 (the sanitary inspector's exception), 182 st. 1 (12 hours), 61a st. 1 (no
time limit; the deputy is appointed on a public competition); the amending laws 21/17, 23/20 and 19/22 wrote no new time limit
(reading_leads: 0 amended event deadlines). Pharmacy čl. 66 (3 months), 67 (16 months), 68 (the AKAZ condition applies only once
AKAZ defines the standards). Health čl. 50 st. 1 tač. e has no counterpart to pharmacy čl. 68; whether AKAZ has defined the standards is a fact
not in the texts, so not provable as impossible. All meetable.

**definition_defect.** `definitions.py`: 37 definitions, 17 aliases; four circles flagged (licenca / magistar farmacije,
`harmless_recursion?` and `multiple_meanings?`; galenski laboratorij, `no_meaning?`; farmaceutski otpad, `needs_interpretation`;
obvezna dokumentacija, `multiple_meanings?`) and one same-scope pair (bolnička ljekarna, čl. 5 st. 2 tač. d and čl. 17 st. 1).
Answered by reading: the licence is issued to a magistar, and a magistar is defined by degree, exam and licence: the least
meaning is the usual one (harmless); the galenic laboratory's 'negation' is the word 'isključivo' (only in that pharmacy), no
negation of the term; pharmaceutical waste is defined by a catalogue outside the act (an open reference, one meaning); čl. 49 is a
list, not a recursion. The two hospital-pharmacy definitions say the same ('dio' / 'organizacijska jedinica' of a secondary or
tertiary institution supplying medicines for that institution): one meaning. By hand beyond the tool: the depo (čl. 5 st. 2 tač. c
/ čl. 15 st. 2) and the ogranak (tač. b / čl. 15 st. 1), see the table; 'Ministar' / 'Ministarstvo' in the health law have no
definition clause and are read as the cantonal minister and ministry of health (the act contrasts them with 'federalni ministar'
and 'Federalno ministarstvo'); the pharmacy law defines them in čl. 12 st. 4 and 23 st. 1.

**gap.** Express domains: health čl. 1, pharmacy čl. 1 st. 1. Matters named there and not ruled in the act (specialisation
programmes, the licence procedure, conditions of space and staff) are delegated to federal rulebooks or governed by the federal
law, to which the cantonal law refers (čl. 3 st. 1, 42 st. 3, 80 st. 5, 81 st. 5, 117 st. 2, 131 st. 2) and the pharmacy law to the
health care and state laws (čl. 1 st. 2, 13, 19, 22). A subsidiary rule covers them: no gap.

**temporal_scope.** Health law: one consolidated version as read, 3/13 with three amending laws, dated by the edit list; the
candidates' provisions govern together from 26. 9. 2020 (BIH-0798, BIH-0799: 23/20) and from 16. 2. 2013 (BIH-0800 to BIH-0802),
the federal ones since 46/10 (Zakon o inspekcijama since 73/14). The earlier cantonal law 7/99 (čl. 207) is not in `corpus/`; the
transitional duties (čl. 201, 204-206) are spent. Pharmacy law: one version (6/21); čl. 67 spent on 8. 8. 2022. No pair of norms
with windows that do not meet.

**joint_compliance.** Triage composition leads: health čl. 59 st. 2-3 (board of five: three for the founder, one of them the
ministry's, two professional workers, one a health worker; municipal board of three), 59 st. 7 (equal representation of both
sexes), 68 st. 2 (ethics council of at least nine, at least one non-medical, at least two not employed), 72 st. 2 (drug committee
of at least five specialists of medicine, pharmacy and dentistry), 74 st. 2 (private board at least three). No Collective/Shares
module written. Read: each is the federal rule word for word (čl. 64 st. 4-5, 10; 75 st. 2; 79 st. 2; 81 st. 2), and the floors
fit inside the totals (9 ≥ 1 + 2; 5 = 3 + 2); 'jednakopravna zastupljenost oba spola' is an open term.
