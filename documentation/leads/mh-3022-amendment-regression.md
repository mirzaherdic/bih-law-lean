# MH-3022: what the amendments broke in 14 education acts of Tuzlanski and Zeničko-dobojski kanton

Record: `documentation/screening/mh-3022.json`. **No candidate**: everything new is a wrong number, which is no finding (`docs/method/mechanical-errors.md`), or a pair that is settled. All 14 acts
have an edit list and a first text, so none is `unsupported`.

## How the lint was run

`amendment.py <act>` works for the TK rulebook on the register of persons who develop technology. It stops on the other seven TK acts up to the secondary school law (some edits do not record the text they
replaced) and was not tried on the last six. For all 13, `scripts/lint/constitution_base.py <key> OUT` takes the first text from the ingest recipe; the edits applied to it give `corpus/` word for word.
Each act was then linted forward as a whole and, where there are several, once per amending act (45 steps, run in one process).

| Act | Key | Edits | Amending acts | Defects before / after | New |
|---|---|---|---|---|---|
| TK rulebook, register of technology developers | (look-back form) | 1 | 1 | 0 / 0 | 0 |
| TK rulebook, register of researchers | `tk-istrazivaci` | 21 | 2 | 0 / 1 | 1, 4/26 |
| TK rulebook, register of research organisations | `tk-organizacije` | 9 | 1 | 0 / 0 | 0 |
| TK research law | `tk-nauka` | 38 | 6 | 0 / 0 | 0 |
| TK adult education law | `tk-odrasli` | 51 | 1 | 0 / 1 | 1, 5/22 |
| TK primary school law | `tk-osnovna` | 133 | 9 | 0 / 1 | 1, 8/21; 1 `shifted_ref`, 5/25 |
| TK preschool law | `tk-predskolski` | 60 | 3 | 0 / 0 | 0 (3 `shifted_ref` in the step 5/25) |
| TK secondary school law | `tk-srednja` | 129 | 11 | 0 / 0 | 0 |
| TK law on the University | `tk-untz` | 42 | 3 | 0 / 0 | 0 |
| TK higher education law | `tk-visoko` | 161 | 5 | 1 / 2 (the older one a repeated word) | 1 and 1 `shifted_ref`, 16/22 |
| ZDK law on the University | `zdk-unze` | 12 | 3 | 0 / 0 | 0 |
| ZDK research law | `zdk-nauka` | 2 | 1 | 0 / 0 | 0 |
| ZDK adult education law | `zdk-odrasli` | 37 | 1 | 0 / 1 | 1 and 1 `shifted_ref`, 13/18 |
| ZDK higher education law | `zdk-visoko` | 53 | 3 | 0 / 0 | 0 |

## New defects, read: all wrong numbers

| Place | Cites | Means |
|---|---|---|
| TK researchers čl. 9 st. 3 | čl. 3 tač. 'e) i f)' | čl. 3 has no f) since 4/26 |
| TK adult čl. 59 st. 1 | čl. 38 st. 2 | deleted by 5/22; the exam rulebook is no longer foreseen |
| TK primary čl. 150 | čl. 14 st. 4 tač. b) | pupils' transport, now čl. 14 st. 5 (8/21, 5/25) |
| TK primary čl. 141 | čl. 82 st. 9 | the redundancy programme is st. 10 since 5/25 |
| TK preschool čl. 53 st. 7 | 'odluci ravnatelja iz stavka (5)' | st. 6 since 5/25 |
| TK preschool čl. 92 st. 1 tač. c) | čl. 53 st. 1–5 | st. 1–3, 5, 6: 5/25 put in a new st. 4, so the list now takes in hiring under st. 4 and leaves out the decision of st. 6. The duties themselves are unchanged |
| TK higher čl. 153 st. 1 tač. a), b) | čl. 21 st. 5; čl. 23 st. 9 | čl. 21 st. 4; čl. 23 st. 10 since 16/22 |
| ZDK adult čl. 51 | čl. 33 st. 2; čl. 11 st. 5 | rules now in čl. 34 st. 2; čl. 11 st. 8 since 13/18 |

Since put right: TK research čl. 99 cited čl. 24 (deleted by 8/21) until 16/22; TK higher čl. 106 cited its own st. 5 after 11/22. TK čl. 59, 141, 150, 153 and ZDK čl. 51 are transitional articles whose dates have passed.

## Wrong numbers the tool does not see

| Place | Cites | Means |
|---|---|---|
| TK adult čl. 59 st. 1 | čl. 11 st. 7; čl. 56 st. 2 | čl. 11 st. 8; since 5/22 čl. 56 st. 2 is the Ministry's consent, no regulation |
| TK adult čl. 21 st. 1 | 'programi iz člana 39.' | čl. 39 is on craft exams; older than the amendments |
| TK primary čl. 137 st. 2 | čl. 82 st. 10 | the minister's regulation, st. 11 already in the consolidated text 10/20, st. 12 now |
| TK higher čl. 153 st. 1 tač. c), d) | čl. 24 st. 6; čl. 27 st. 10 | čl. 24 st. 7; čl. 27 st. 13 |
| TK higher čl. 25 st. 4 | 'nastavnika iz stava (2)' | st. 3; older than the amendments |

## Pairs judged

Most were already weighed in MH-166, 167, 175 and 176; the texts were read again and the results stand.

| Pair | Reason dropped |
|---|---|
| TK preschool čl. 90a (5/22: 2.000–10.000 KM for the activity contrary to čl. 19) / čl. 91a (5/25: 10.000–20.000 KM for a legal person, 5.000–10.000 KM for a craftsman not registered as a preschool institution) | čl. 91a is the narrower rule and the later one (`mh-167-tk-preschool.md`) |
| TK secondary čl. 164 st. 1 tač. aa) (čl. 101 st. 1, 7, 8, 10, 12, 13) / čl. 165 st. 1 tač. f) (all of čl. 101). Before 5/25 tač. f) named st. 2, 4, 5 and the two did not meet | tač. aa) is the narrower rule; f) keeps the other paragraphs (`mh-167-tk-secondary.md`) |
| TK secondary čl. 164 st. 1 tač. o) (čl. 49 st. 6, all reports) / čl. 165 st. 1 tač. b) (the yearly programme, čl. 49 st. 3) | tač. b) is the narrower rule; the same before 5/25 |
| TK secondary čl. 164 st. 1 tač. b) (employees and pupils, for the language they use) / čl. 165 st. 1 tač. g) (employees, on any ground) | employees and pupils are alternatives compared one by one (MH-1247); for an employee tač. b) is the narrower rule; the same before 5/25 |
| TK adult čl. 58 / 58a, 5/22 split the one list of offences | the acts named differ; the length and necessity of the bans are BIH-1768, 1769 |
| TK adult čl. 13 st. 6 (a provider struck off may apply again after five years) / čl. 58 st. 3 (permanent ban) | `mh-167-tk-adult-research.md`: applying is not running programmes, and the ban is the special rule |
| TK higher čl. 150b st. 1 tač. b) (more than three subjects) / čl. 152 st. 1 tač. h) (one subject) | different duties, čl. 124 st. 2 and st. 1 (`mh-167-tk-higher.md`) |
| TK higher čl. 150a st. 1 tač. d) (enrolment without consent) / čl. 151 st. 1 tač. c) (enrolment contrary to čl. 98, 100–103) | 150a names one breach of the class: the narrower rule |
| TK higher čl. 150b st. 1 tač. d) / čl. 151 st. 1 tač. d); čl. 151 st. 1 tač. e) / čl. 152 st. 1 tač. j) | content of the timetable and its publication; publication of the curriculum and its making: different acts |
| TK primary čl. 40 st. 2 (5/25: the year may end with 90 % of the content) / čl. 134 st. 1 tač. b) (fine if teaching is not extended) | the fine is for breach of čl. 40 st. 2, so it follows the new rule |
| ZDK higher čl. 62 st. 2 (senate) / čl. 62a st. 7, čl. 54 tač. m) (12/26: the board dismisses the rector); the same with čl. 19b of the law on the University | two competences; for financial irregularities čl. 62a is the special and the later rule (`mh-176-zdk-higher.md`) |
| ZDK adult čl. 28 st. 4 (at least 120 hours) / čl. 42c (70 to 120 hours) | čl. 42c is the special rule for quick training |
| ZDK adult čl. 39 tač. a) (plan for three years since 13/18) / čl. 40 st. 3 (adopted by 31 March) | the date holds in the year the plan is made |
| TK primary čl. 104, secondary čl. 124 (8/21, 10/22: boards of three) | the seats named in st. 3, and in st. 2 and 3, add up to three; for the national structure see `mh-167-tk-primary.md` |
