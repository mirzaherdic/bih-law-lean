# Leads: Srednjobosanski kanton rulebook on the assessment of secondary school pupils (MH-2137)

Read on 2026-12-26, all of `corpus/`:

- **PO**: Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi (4/13), all 36 articles.
- **SS**: Zakon o srednjoj školi (11/01 with 17/04 and 15/12): čl. 26–29, 39, 59, 62, 64–70, 74–78, 107–109, 112, 117.
- **VET**: Okvirni zakon o srednjem stručnom obrazovanju i obuci (63/08) čl. 10, 11. **OKV**: Okvirni zakon o osnovnom i srednjem obrazovanju (18/03) čl. 34, 47.

## Candidates

| Finding | Pair | Main doubt |
|---|---|---|
| BIH-3098 | PO čl. 19 st. 1 (at least one written test in every subject) vs PO čl. 15 st. 1 (written tests only where the curriculum prescribes them) | A curriculum without written tests may already 'prescribe otherwise' |
| BIH-3099 | SS čl. 78 (the school's rules set what a measure does to the conduct grade) vs PO čl. 21 st. 3 (one fixed grade per reprimand) | 15/12 čl. 1 st. (2) may give the Ministry that power |
| BIH-3100 | SS čl. 70 st. 2 (the school's rules set the way of faster advancement) vs PO čl. 27 st. 5 (one fixed way) | The same power covers 'napredovanje' |
| BIH-3101 | Gap: PO čl. 15 st. 3 gives a number of tests only for 35, 70, 105 and more than 105 lessons a year | The numbers may stand for one, two and three lessons a week |

**The basis of the rulebook** (the question of MH-1737): PO cites 'stava 2. člana 64.' of SS; see `corpus/notes/canton-srednjobosanski--education.md`.

## Read and dropped: rulebook against the laws

| Pair | Why |
|---|---|
| PO čl. 20 'uzorno' / SS čl. 69 'primjerno' | One grade: the law's Croatian edition prints 'uzorno' |
| PO čl. 7 st. 7 (not in public in hospital or at home) / SS čl. 64 st. 3 | Since 15/12 the law asks only that the grade be told publicly; PO čl. 7 st. 8 keeps that |
| PO čl. 28 st. 5 'razredno vijeće' / SS čl. 66 st. 1, 107 'odjeljensko vijeće' | SS čl. 108 uses the two words as synonyms. Some doubt remains |
| PO čl. 29 (objection) / SS čl. 66 | Same time limits. PO omits the recourse to the Ministry (SS čl. 66 st. 7) but does not exclude it; the finality in PO st. 6 is about an accepted objection |
| PO čl. 30 (2,00–2,49) / SS čl. 67 (to 2,50) | At 2,50 PO gives 'dobar', as SS read from the top (BIH-1074, rejected). No average falls between 2,49 and 2,50 with a real number of subjects |
| PO čl. 31 st. 2 / SS čl. 59 st. 2 (one repetition) | SS sets a limit on repeating (as in MH-855). PO čl. 31 fills what SS čl. 68 leaves open: three or more failing grades, a failed make-up exam |
| PO čl. 32 st. 4–6 (committee and teachers' council fix the exam grade) / SS čl. 66 st. 1, 109 | Exam grades, which the Ministry regulates under SS čl. 74 st. 7 |
| PO čl. 27 st. 1, 3 ('may allow', 'has the right') / SS čl. 62 | Read together: a right with a decision on the conditions |
| PO čl. 27 st. 6 'statut' / SS čl. 39 | SS calls the act 'pravila – statut' |
| PO čl. 27 st. 5 (commission for the decision on advancement) / SS čl. 108 (teachers' council approves) | PO does not say that the commission decides |
| PO čl. 20 st. 6 / SS čl. 76 st. 4 | Same rule |
| PO čl. 21 st. 3 / SS čl. 77 st. 1 | PO leaves out the warning and exclusion; no contradiction |
| PO čl. 21 st. 4 / SS čl. 77 st. 2 | One is about the grade, the other about the measure |
| SS čl. 112 st. 1 item 5 (fine for assessing contrary to čl. 64–69) | No other range for the same act; PO has no penal provision |
| PO / VET čl. 11 st. 1, 3; OKV čl. 34, 47 | Continuous assessment and rules by the competent authority: they fit |

## Read and dropped: within the rulebook

- **Čl. 6 st. 8 / čl. 8 st. 4 and 6** (no talks with parents in the last week, a weekly talk): the first is the special rule; a talk can be arranged for later.
- **Čl. 23 st. 2 / čl. 7 st. 1, 10 st. 2** (the teacher alone, in the class group): different questions, and čl. 23 binds itself to the rulebook.
- **Čl. 32 / čl. 29 st. 6**: different commissions.

## Tool searches

| Tool | Search | Result after reading |
|---|---|---|
| Schedule `sbk-ocj-31` | Outcome by number of failing grades (čl. 31) | No overlap, no gap, no dead rule |
| `triage.py` | Finite leads: čl. 7 st. 10, 11 st. 4, 15 st. 3, 27 st. 5, 31 st. 2; no eligible threshold group | Read by hand; čl. 15 st. 3 gave BIH-3101 |
| `definitions.py` | Terms of čl. 2 and later | No term defined twice; one false circle (čl. 28 repeats its title) |

Čl. 15 st. 3 could not be a schedule: its items have no citation of their own, and the tool refuses two rules with one citation. It was read by hand.

## Dates

One version of the rulebook, later than the power in 15/12 (in force 15. 12. 2012). The pairs have a common period from its entry into force in 2013.

## Outcome of MH-3030

| Finding | Result |
|---|---|
| BIH-3098 | Proved twice (cross-check MH-3698), stays a candidate: the proviso of čl. 19 st. 1 as a condition (genuine) or as an exception (čl. 15 st. 1 prevails) |
| BIH-3099, 3100 | Proved twice (cross-check MH-3698), stay candidates: whether 15/12 čl. 1 st. (2) takes the matter of čl. 78 and čl. 70 st. 2 away from the school's rules |
