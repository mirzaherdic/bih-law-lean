# Second classification of the blind cross-check outcomes at v0.1.0 (MH-671)

This note compares two classifications of the 313 blind cross-checks at v0.1.0 (commit bb3fd472). The first is the
draft paper's §6 and its Table 4 (MH-660), which was read from the session summaries. The second is
`cross-check-classification-v0.1.0.json`, with one row per finding. It records each finding's category, its
cross-check issue, a sentence of evidence with its source, and a verbatim quote.

## How the second classification was made

- **Population.** The 313 findings that have a `BihLaw/Findings/Bih*CrossCheck.lean` module at the tag. At the tag,
  302 of them are certified (each with `lean.cross_check`), 9 are candidates and 2 are rejected.
- **Sources.** All three were read at the tag:
  - the cross-check part of each finding's explanation in `findings/findings.json`, from its first
    "Cross-check (MH-…" passage, and the whole explanation where that passage refers back;
  - the `docs/progress.md` lines of the 88 cross-check sessions;
  - the cross-check modules, where the explanation was not enough.
- **Blindness.** Neither `docs/paper/` nor `scripts/paper/stats.py` output was opened before the JSON was committed
  (8d9d75d5). The sessions that read the findings were given a written brief that forbade those files.
- **Reading.** Seven helper sessions each read a fixed batch of the findings, every cross-check passage in full,
  against one brief with the categories and their order of precedence. Then two checks followed:
  - a keyword sweep of all 280 "no correction" rows for fixes, corrections, misreadings, narrowings and splits that
    had been missed (none found);
  - a reread of each of the other 33 rows against its quote.
- **After the comparison.** The repository history was checked: which first modules the cross-check commit changed
  (`git log v0.1.0 -- BihLaw/Findings/BihNNNN.lean`). The certifying sessions' progress lines were read for the
  findings whose outcome was in question. The refinements are in the JSON's `after_comparison` block. The blind
  rows themselves are unchanged.

## Result

| Outcome | Draft Table 4 | Second classification (final) |
|---|---:|---:|
| Certified, no correction | 288 | 280 |
| Certified after a fix to the first formalization: missing condition or exception | 7 | 7 (BIH-0012, 0097, 0106, 0113, 0124, 0127, 0184) |
| … one-sided restriction that would make one norm look *lex specialis* | 4 | 4 (BIH-0001, 0002, 0003, 0035) |
| … witness on an unstated reading | 2 | 2 (BIH-0147, 0156) |
| … other: a narrowing of one norm's scope, corrected in the module's doc comment | — | 1 (BIH-0148) |
| Certified with a corrected citation or priority datum | 3 | 4 (BIH-0116, 0120, 0226, 0568) |
| Certified with the claim narrowed or split | 3 | 4 (BIH-0050, 0057, 0329, 0495) |
| Not certified: candidate | 11 | 9 (BIH-0022, 0029, 0041, 0054, 0066, 0111, 0352, 0468, 0572) |
| Rejected | 1 | 2 (BIH-0112, 0351) |
| **Total** | **319** | **313** |

The second module was corrected toward the first in 19 findings: BIH-0077, 0078, 0094, 0111, 0157, 0158, 0303, 0308,
0333, 0342, 0346, 0347, 0348, 0457, 0465, 0470, 0500, 0542 and 0562. In five more, the second session had not
considered a provision or reading that the first module had, and weighed it after the comparison without changing its
module: BIH-0229, 0352, 0497, 0563 and 0571.

## Disagreements and their resolution

1. **Table 4 did not add up.** Its rows sum to 319, not 313, and its certified rows to 307, not 302. *Resolution:*
   the table is replaced by the per-finding counts above, which add up to 313, 302 and 11.
2. **BIH-0471 was counted as a candidate.** At the tag it is certified. The MH-609 cross-check left it a candidate on
   the first module's own open point, the FBiH accounting law, which was not in `corpus/`. MH-611 then ingested that
   law, found that no article of it makes a balance confirmed by the debtor (IOS) a condition of showing the
   impairment, and certified the finding with neither module changed. *Resolution:* it is counted as certified with no correction, and §6 says how it got there.
3. **Rejected: 1 in the draft, 2 at the tag.** BIH-0112 (rejected by its cross-check, MH-339) and BIH-0351 (left a
   candidate by MH-485, rejected by MH-489) are both rejected at the tag. The draft's own text named both.
   *Resolution:* 2 rejected, 9 candidates.
4. **BIH-0041 was missing from the draft's §6 narrative.** It is a candidate with a cross-check module (MH-275).
   Both modules found the same open reading of 'ne može utvrditi'. *Resolution:* it is listed with the open doubts.
5. **"Seven outcome-changing errors" is now three.** The draft said that for BIH-0022, 0029, 0111, 0112, 0351, 0352 and
   0572 "the first formalization would have produced a wrong report". The record supports this for three of them:
   - BIH-0022 and BIH-0029: certified on a single formalization before the cross-check rule, then sent back to
     candidate (MH-267);
   - BIH-0111: the first module considered the deciding reading but dismissed it as one that "only widens the
     overlap" (explanation, MH-333 passage).

   For the other four, the first session had itself named the doubt that decides the finding, had usually proved the
   reading without a collision, and had left the question to the cross-check:
   - BIH-0112: "Doubts left for the cross-check: … which would make the two complementary and the finding a
     rejection". The cross-check calls its settling argument "the first module's own doubt (2) made formal".
   - BIH-0351: "Stays a candidate with both readings; a cross-check that finds the second reading the act's should
     reject it with `compatible`" (MH-147).
   - BIH-0352: "the text does not settle it, and a cross-check that takes the chapter reading rejects the finding with
     no_collision_secondaryOnly" (MH-547).
   - BIH-0572: `st6_adds_only_small` and `no_collision_on_special_reading` "show the finding stands or falls with
     reading st. 6 literally" (MH-620 progress line).

   *Resolution:* §6, the abstract, §7 and §11 now give 3 of 313 (1.0%) outcome-changing errors. They report the other
   eight separately (these four, plus BIH-0041, 0054, 0066 and 0468) as doubts the first session named and the
   cross-check settled against the conflict or kept open. This is a stricter reading than the draft's. The draft's
   count holds if "wrong report" means any finding a proven-once module would have stated as a conflict. The paper
   now states the narrower claim, which the record supports.
6. **First-formalization fixes: 13 in the draft, 14 here.** BIH-0148 is the difference. The MH-410 commit changed
   `Bih0148.lean`: the doc comment of `guaranteeExtended` now says the field is met also where no guarantee was asked,
   which repairs a narrowing of the law's scope that the article does not make. The collision is decided by rank, so
   the narrowing could not make either norm look *lex specialis*. It gets its own row. Separately, BIH-0147 is counted
   as a fix, as in the draft, although `Bih0147.lean` is unchanged since MH-370: the reading was written into the
   finding's `defect.reading`, and the fallback witness is proved in the cross-check module. *Resolution:* 14 fixes,
   13 of them in the first Lean module. The history shows a cross-check commit touching each of BIH-0001, 0002, 0003,
   0012, 0035, 0097, 0106, 0113, 0124, 0127, 0148, 0156 and 0184. §6 says so.
7. **Citation or priority corrections: 3 in the draft, 4 here.** The draft lists no ids, so which one it left out
   cannot be told. The four are:
   - BIH-0116: the source note on what 103/26 amends;
   - BIH-0120: a comment claiming that the state law prevails "by superior";
   - BIH-0226: čl. 76 st. 3, not čl. 71 st. 3, in a comment;
   - BIH-0568: ZPU čl. 20 st. 8, not st. 9.

   BIH-0116 is the borderline one: it corrects an amendment note, not the citation of a conflicting norm.
   *Resolution:* 4, with that caveat recorded in the JSON row.
8. **Narrowed or split: 3 in the draft, 4 here.** The four are:
   - BIH-0050: MH-278 certified tač. b and e only, pending laws not in `corpus/`; MH-280 and MH-283 then read those
     laws and found nothing backing tač. c or d, so the full title stands at the tag;
   - BIH-0057: the title adjusted to the gross-pay threshold;
   - BIH-0329: the medicine pair split off as BIH-0540;
   - BIH-0495: the st. 5 case split off as BIH-0544.

   The draft lists no ids. BIH-0050 is the likely difference, since its narrowing was later undone. *Resolution:* 4,
   counting what the cross-check itself decided, with the later restoration in the JSON row.
9. **Second-module errors: "at least 23" in the draft, 19 + 5 here.** 19 blind modules were corrected toward the first
   after the comparison. In five more cases the second session missed a point the first module had, and its module
   needed no change. The draft's "at least 23" is consistent with the total of 24. *Resolution:* §6 and the abstract
   give both numbers and name the five.
10. **Agreement.** The two classifications agree on the 7 missing-condition and 2 unstated-reading fixes (counts; the
    draft gives no ids), on the four one-sided restrictions (same ids), on the 302 / 11 split, and on the account of
    BIH-0022 and BIH-0029.

## Paper changes

- **§6:** a new Table 4; outcome-changing errors 7 → 3; a new paragraph on the eight doubts the first sessions named;
  14 first-formalization fixes, with BIH-0147 and BIH-0148 explained; 4 citation or priority corrections; 19 + 5
  second-module errors; method and caveats describing the second classification.
- **Abstract:** the cross-check paragraph now gives these numbers.
- **§7:** the outcome-changing rate is now 1.0% (3 of 313) instead of 2.2%.
- **§8:** a human reader instead of "a second reader".
- **§11:** "about one finding in a hundred" reversed, eight doubts settled or kept open, and about one first
  formalization in twenty-two corrected, instead of "one in fifty" and "one in twenty-five".
- **Owner checklist:** points to this note.

## Not rechecked

- The "recurring differences without effect" paragraph of §6: impossible-duty compliance floors (39 of 44 by keyword)
  and open term against Boolean (eleven). These are the draft's keyword counts and are kept. A keyword count over the
  cross-check passages gives 41 impossible-duty findings that mention a floor and 16 findings that mention both an open
  term and a Boolean. Neither number tells whether the modules differed, so neither replaces the draft's figure.
- The "breaches of blindness" paragraph.
- Both classifications rest on what the sessions wrote. A fix that no explanation or summary mentions would be missed
  by both.
