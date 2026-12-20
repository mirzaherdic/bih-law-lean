# Leads for "Bosansko-podrinjski kanton Goražde: find candidates in education", noticed in MH-184

Noticed while ingesting and extracting the norms of the three education laws of Bosansko-podrinjski kanton Goražde.
**Not checked as conflicts**: each needs the reading of scope, definitions and transitional articles that the candidate
stage does (`docs/method.md`). Many are `mechanical` defects (a reference to the wrong article or paragraph) that the
cross-reference linter does not catch, because the target exists or the chain has no anchor. The linter found three in
MH-184: LINT-00108 (primary law čl. 105 cites 'члан 29. став 4.', čl. 29 has three paragraphs), LINT-00109 (secondary law
čl. 171 cites 'члана 70. став 2.', deleted by 5/16) and LINT-00110 (higher education law čl. 58 cites 'ставом (5) овог
члана' in an article of four paragraphs). Article numbers are those of `corpus/canton-bosansko-podrinjski/<act>/articles.jsonl`
(the amending laws applied).

## Закон о основном одгоју и образовању (5/16, 9/20, 8/23, 6/25)

- čl. 49 st. 2 against čl. 6 st. 2: two routes to postponing the start of school — on the parent's request with the
  teacher's and pedagogue's opinion, up to age 7 or 8, no body named; or a Ministry decision on the enrolment
  commission's proposal (one year, exceptionally two).
- čl. 95 st. 1 against čl. 94 st. 1: a proposal to dismiss the director may be made only for the grounds б)–ј); item к)
  (inserted by 8/23: the Assembly does not adopt the school's report) lies outside that range. čl. 95 st. 1 now cites
  'чланом 94.' (8/23).
- čl. 94 st. 1 (8/23): the board 'дужан је року од 30 дана разријешити' — no event the 30 days run from.
- čl. 22 st. 9: the Government exercises 'the founder's rights under st. 2, 3 and 4', but st. 2 and 3 are acts of the
  Ministry.
- čl. 105 st. 5 item ф) (fine for not examining workers 'before the start of the school year') against čl. 75 st. 1
  ('before the start of teaching').
- čl. 86 st. 3: a temporary school board 'is appointed', no appointing body (st. 2: the Ministry starts the procedure;
  čl. 94 st. 2: the Ministry proposes it to the Government).
- čl. 96 st. 3 allows reappointing the assistant director, but the law sets no term for that post.
- čl. 77 st. 1, čl. 80 st. 2: wording unclear (whether 'at least 30 working days' is the leave or the holiday; how 'nine
  months' relates to 'at most two years').

## Закон о средњем образовању и одгоју (10/11, 5/16, 9/20, 4/24, 6/25)

- čl. 117a st. 1–2 (4/24): the criminal offences 'из члана 120. став (1)' — čl. 120 names no offence; the list is in
  čl. 117 st. 1 (broken reference; the linter reads '(1)' of an article of one paragraph as that paragraph).
- čl. 118 st. 7 cites 'тачке (5) овог члана' for the contract on lessons; 5/16 inserted a new st. (5) and moved the contract
  to st. (6), so the reference is stale. čl. 118 st. 4 is an exception 'од става (3)', but the 25 lessons are set in st. 2.
- čl. 171 st. 1 tač. 21 cites čl. 122 st. 1 (programme and mentor); since 5/16 replaced čl. 122, they are in st. 2.
- čl. 171 st. 1 tač. 16 cites 'члана 66. став 3.' for the practical-teaching contract; čl. 66 as replaced by 4/24 names the
  contracts in st. 5.
- čl. 171 st. 1 tač. 7 cites čl. 33 st. 1 (aims); the ban on discrimination is in čl. 33 st. 2.
- čl. 181 st. 2: the bylaws to adopt still include those of the deleted čl. 70.
- čl. 171 st. 1 tač. 19 against čl. 172 st. 1 tač. 6: the same conduct (acting contrary to čl. 114) fined in two ranges,
  1 000–4 000 KM and 500–2 000 KM.
- čl. 171 st. 1 tač. 20 (more than 25 lessons is an offence) against čl. 118 st. 4 (the director may allow up to 30 with
  the Ministry's consent).
- čl. 137 st. 3 (the Government's consent for every director appointment) against st. 4 (only schools the Assembly founded).
- čl. 41 st. 1 (5/16: specific contents at most 20%) against st. 4 (religious schools 'већи од 25%', up to 35%): the band
  between 20% and 25%.
- čl. 44 st. 2–4 against čl. 49 st. 1–2: the law fixes the end of the first half-year and the winter holiday, čl. 49 leaves
  them to the school calendar and lets the Ministry extend the holiday, čl. 44 st. 4 gives departures to the minister.
- čl. 77 st. 8–9 (the entrance examination is not eliminatory; excellent pupils exempt) against čl. 78 st. 1 (art and
  religious schools require passing it).
- čl. 80 st. 3 against čl. 81 st. 2: both redirect a pupil to a simpler programme; only čl. 81 requires the pupil's and the
  parent's consent.
- čl. 88 st. 3 against čl. 90 st. 3: results go to the teachers' council in one, to the class or teachers' council in the other.
- čl. 26 st. 5 against st. 6: whether the Ministry's closure decision reaches schools the Assembly founded.
- čl. 4 st. 2: 5/16 inserts item б) and relabels the old б) as ц) in the Latin order in a list lettered in the Cyrillic order
  (now а), б), ц), в), г), д)).
- čl. 65 st. 6 cites 'ставова (1) и (5)', the titles are only in st. 1; čl. 129a st. 2 'Завода' undefined (the Pedagoški zavod?).

## Закон о високом образовању (3/26)

- čl. 19 st. 3 cites the consent 'из става (1)' (given under st. 2); čl. 19 st. 5 the elaborat 'из става (2)' (named in st. 3).
- čl. 23 st. 5 cites termination 'из члана 35' (termination is čl. 34); čl. 23 st. 4 the request 'из става (2)' (in st. 1, 3).
- čl. 33 st. 3 and čl. 65 st. 2 give the elaborat's contents as 'члана 20. став (4)' (the minister's rule on the registrar
  commission); the contents are in čl. 19 st. 5.
- čl. 78 st. 1 cites the term 'из члана 77' (terms of election: čl. 75); čl. 78 st. 12 'из става овог члана' has no number.
- čl. 83 st. 3 and čl. 84 st. 4 cite 'члан 82. ставови (6)–(9)'; čl. 82 has no numbered paragraphs (čl. 81 st. 6–9?).
- čl. 108 st. 4 cites 'става (1) тачка е)'; st. 1 has no items (st. 2 item е)?).
- čl. 105 st. 2 cites čl. 107 st. 3 for transferring credits (the rule is čl. 106 st. 3); čl. 119 st. 8 'the person of
  st. (7)' (st. (6)?); čl. 149 st. 5 'the report of st. (2)' (the reports are in st. 4).
- čl. 14 st. 6, čl. 70 st. 7, čl. 72 st. 8, čl. 60 st. 3: references to a probably wrong paragraph.
- čl. 151 st. 1 item б) fines studying without the consent of 'оснивача и Владе Кантона'; čl. 18 st. 1 requires the
  prior consent of the Assembly.
- čl. 154 st. 1 item ц) cites čl. 23 st. 8 (the duty to apply for accreditation; the licensing rule is st. 9); item д) gives
  the regulation on licensing study programmes to the Ministry, čl. 26 st. 13 to the Government; items а), ф), г), х), и),
  ј) name the Ministry where the cited articles name the minister; st. 1 counts the year from entry into force, st. 2
  from adoption.
- čl. 23 st. 8 against čl. 29 st. 1, 2, 6 (deadline for the accreditation request); čl. 34 st. 6 against čl. 25 st. 6 and
  čl. 30 st. 6 (who deletes an institution from which register); čl. 2 лл) against čl. 12 st. 2 (two lists of
  scientific areas).
- čl. 86 st. 1 (job competitions on the university's website) against čl. 76 st. 2 (the institution's website); čl. 102
  st. 3 and st. 4 both give item а) of the enrolment competition to the Government; čl. 111 st. 11 against čl. 113
  (examination before a committee); čl. 109 st. 4 and čl. 110 st. 3 repeat each other.
- čl. 60 st. 2 says the rector is 'именован', čl. 55 has the senate elect him.
