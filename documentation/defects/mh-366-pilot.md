# MH-366: corpus pilot for `dead_rule` and `impossible_duty`

First search of the corpus for the two defect kinds that MH-357 made certifiable (`BihLaw/Defects.lean`,
`docs/method.md` "Defects other than conflicts"). Date: 2026-12-16.

## What was read

Three acts whose norms are extracted and that are full of conditional rules (ages, working time, deadlines,
procedure steps):

| Act | Text in `corpus/` | Articles read |
|---|---|---|
| state Zakon o javnim nabavkama | `state/zakon-o-javnim-nabavkama` (39/14 with 59/22, 50/24 applied; not an official consolidation) | all 135 entries: čl. 1–125 with 4a, 4b, 10a–10f, 13a, 14a and the deleted čl. 55, 107 |
| Brčko Zakon o radu Brčko distrikta BiH | `brcko/zakon-o-radu-brcko-distrikta-bosne-i-hercegovine` (official consolidated text 12/25) | all 184: čl. 1–83, 83a, 84–124, 124a, 124b, 125–181 |
| FBiH Zakon o radu | `fbih/zakon-o-radu` (26/16 with 89/18, 23/20, 44/22, 39/24 applied) | all 187: čl. 1–20, 20a, 21–138, 138a, 139–166, 166a, 167–184 |

Each act was read in full by one reader pass (definitions, scope and transitional articles first, then every
article, with `norms.jsonl` as an index), looking for conditions that cannot hold together and for duties that a
situation in their scope cannot meet. Every flag was then reread against `articles.jsonl` in this session,
together with the provisions that could rescue it: ZJN čl. 2, 72, 89, 98, 100, 101, 50, 51, 85, 122, 125; Brčko
čl. 2, 34, 47, 48, 58, 61–67, 173 (points tt, zz, aaa, ccc), 181; FBiH čl. 20a, 52, 184. The other items
under "Considered and not recorded" were dismissed in the reader passes and not reread.

## Found

| Finding | Kind | Article | Status |
|---|---|---|---|
| BIH-0143 | `impossible_duty` | Brčko Zakon o radu čl. 65 st. 2: the written annual-leave decision is due "najkasnije do 30. maja tekuće godine", also for a worker hired after 30 May who has leave for that year (čl. 62 st. 3) | proved (`Bih0143.defect`), certified after the cross-check (`Bih0143CrossCheck.defect`, MH-373) |
| BIH-0144 | `impossible_duty` | Brčko Zakon o radu čl. 58 st. 2, 4, 5: a 15-minute break, counted in working time, outside the first and last two hours does not fit a working day of more than 240 and less than 255 minutes | proved (`Bih0144.defect`), certified after the cross-check (`Bih0144CrossCheck.defect`, MH-373) |
| BIH-0145 | `dead_rule` | ZJN čl. 100 st. 5: appeal against the "rješenje … iz stava (3)", where st. 3 (inserted by 50/24) decides only by a final zaključak; the rješenje meant is in st. 4 | proved (`Bih0145.defect`), certified after the cross-check (`Bih0145CrossCheck.defect`, MH-373) |
| BIH-0146 | `impossible_duty` | Brčko Zakon o radu čl. 67 st. 2: ensure use of leave before a fixed-term employment ends, where the worker is unfit for work until the end (čl. 63 st. 3) | candidate, not formalized ("osigurati korištenje" may be a duty to enable, not to bring about) |

Each proved module also proves a control: that the duty is meetable, or the rule live, just outside the defect
(a worker employed by 30 May; a working day from 255 minutes; the reference read as "iz stava (4)"). The three
proved findings go to one cross-check issue.

None found in the FBiH Zakon o radu.

## Considered and not recorded

- ZJN čl. 98 st. 4 and čl. 89 st. 3 (ten days to conclude) against čl. 98 st. 1 and čl. 72 st. 1 (no signing,
  no proposal before 15 days): already recorded as conflicts and rejected by *lex specialis* (BIH-0082,
  BIH-0083); the 15-day rules are the general ones the special ten days set aside, so the duty is not impossible.
- Inserted articles that count a deadline from "stupanja na snagu ovog zakona": FBiH Zakon o radu čl. 20a st. 3,
  4 (Government regulations within 90 days, inserted by 89/18 into the law of 26/16, čl. 184), ZJN čl. 50 st. 2,
  čl. 51 st. 2 (inserted by 59/22 into the law of 39/14, čl. 125) and čl. 122 st. 5 for the bylaw of čl. 36 st. 6.
  Read literally the deadline ended years before the duty arose. Not recorded: the evident reading is the
  amending law's entry into force (the FBiH Uredba of 13/19 in `corpus/` was adopted on that reading), the
  amending acts' own transitional articles are not in `corpus/`, and a missed deadline for adopting a bylaw does
  not make adopting it impossible. See "Recommendations".
- ZJN čl. 85 st. 7 (notify within two months if a decision "ne može donijeti" within four): the condition is a
  forecast left to the sectoral contracting authority (an open term), so no impossibility can be proved.
- FBiH Zakon o radu čl. 52 st. 2 (leave decision seven days before use) against čl. 50 st. 4 (one day of leave at
  the worker's choice with three days' notice) and čl. 169 st. 3 (leave instead of election absence): the leave
  decision can fix duration and period ahead with the worker's free day within it, and both rules can be read as
  special ones; not impossible on the reading the act suggests.
- Brčko čl. 92 st. 6 and FBiH čl. 80 st. 1 (pay calculation by the pay day), Brčko čl. 26 st. 2, FBiH čl. 28
  (copies of registration), Brčko čl. 127 with čl. 118 (consultation before dismissal): deadlines that can be met.
- Age, length-of-service and headcount conditions in all three acts (minors 15–18, more than 15 or 30 workers,
  thresholds of čl. 4–10 ZJN, fee classes of ZJN čl. 108): no condition set that cannot hold together. The overlap
  of fee classes at 9 000 000 KM is the conflict BIH-0075, not a dead rule.
- Wrong internal references that leave the rule meetable (ZJN čl. 28, 45 cite "čl. 21 stav (1)", čl. 113 st. 6;
  Brčko čl. 85 st. 3, 92 st. 7, 177 st. 4): mechanical errors for the linter, not dead rules.

## What the pilot shows

- The defects are few and come in two shapes: a fixed calendar deadline that ignores people who enter the
  situation after it (BIH-0143), and arithmetic of time windows within one article (BIH-0144). Reading for
  conditions that cannot hold together found only a cross-reference an amendment left behind (BIH-0145).
- Every flag that survived the first reading needed one or two other provisions to show the impossibility
  (definitions of worker and employment, the rule that breaks count as working time). The compliance conditions
  in the modules quote them, as `docs/method.md` requires.
- Both labour laws impose fines for the duties found impossible (Brčko čl. 173), which is what gives
  BIH-0143 its medium severity.

## Recommendations

- A linter check for inserted text counting a deadline "od dana stupanja na snagu ovog zakona" in an article an
  amendment inserted (the amendment's date is in `scripts/corpus/amendments/*.json`): a list for a reader, as
  `run.py --show future` is, not entries.
- Next pilots: the RS Zakon o radu and the state Zakon o radu u institucijama BiH (same leave and break rules),
  and the health insurance laws once their norms are extracted.
