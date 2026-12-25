# MH-1180: seniority by insurance service, and the minister's compensation for night and weekend work, in the cantons' police laws

Follow-up of MH-1175 (BIH-1619, BIH-1620). Two points only, compared with the FBiH Zakon o plaćama i naknadama policijskih službenika (45/10, "federal law")
čl. 1, 4, 6, 7, 16, 31–35, which binds the cantons as rule-makers (U-36/11, as the corpus notes report it: a frame of principles). ZPS: a canton's Zakon o
policijskim službenicima; ZPN: its Zakon o plaćama i naknadama policijskih službenika. Read: the provisions named below, with each ZPN's scope, definitions,
repeal and transitional articles, and a search of each act for 'staž', 'noću', 'noćni'. FBiH Zakon o PIO čl. 23, 30, 34.

## A. Seniority: federal čl. 31 st. 1 with 7 st. 3 (0,5% for each full year of 'radni staž', at most 20%)

| Canton | Rule | Longer service | Result |
|---|---|---|---|
| Tuzlanski | ZPN čl. 9 st. 3: each full year of 'staž osiguranja' (ZPS čl. 92 tač. 2, 'radnog iskustva', ended by ZPN čl. 36 a) | ZPS čl. 110: 12 months are 16 | **BIH-2047** |
| Posavski | ZPS čl. 94 tač. b: each started year of 'staž osiguranja'; the law says 'sa efektivnim trajanjem' where it wants only that (čl. 83, 99, 108, 131) | ZPS čl. 111 | **BIH-2048** |
| Kanton 10 | ZPN čl. 6 st. 1: each started year of 'staž osiguranja' | ZPS čl. 104 st. 1 | belongs in BIH-1432: the same norm, addressee and collision; its explanation and Lean module (`collide_police_only`) already use čl. 104. No finding of its own |
| Zapadnohercegovački | ZPN čl. 7 st. 3 (started year of 'radni staž') and 6 st. 1 (started year of 'staž osiguranja'), bill text | ZPS čl. 104 | BIH-1744 (MH-975); čl. 104 lengthens only the second increase; note added there |
| Hercegovačko-neretvanski | ZPS čl. 86 tač. 2; decree čl. 2 st. 4 | ZPS čl. 104 | BIH-1619, BIH-1622 |
| Zeničko-dobojski | ZPN čl. 7 st. 3: 'radni staž', full year, 0,6% | ZPS čl. 104 | the years are the federal ones; the rate is BIH-1310 |
| Srednjobosanski | ZPN čl. 7 st. 3: 'radni staž', full year, 0,5% | ZPS čl. 104 | the federal rule |
| Unsko-sanski | ZPS čl. 86 tač. b: at least 0,5% ('najmanje') for each full year of 'radnog iskustva' | ZPS čl. 104 | 0,5% meets both; the heading 'staž osiguranja' does not change what is counted. Not added |
| Bosansko-podrinjski | ZPS čl. 98 st. 3: each completed year of 'radni staž' | ZPS čl. 115 st. 1 | the federal rule |
| Sarajevo | 25/06 čl. 86 tač. b ('radni staž', 0,6%); agreement 13/26 čl. 27 st. 3 | ZPS čl. 100 | BIH-1410, BIH-1542 |

## B. Who sets the compensation for night, weekend and holiday work: federal čl. 34 with 16 st. 1 (the cantonal government)

| Canton | ZPS paragraph | Later pay law | Result |
|---|---|---|---|
| Unsko-sanski | čl. 99 st. 5: the minister | none (no such law in the gazette to 28/26: `corpus/sources/canton-unsko-sanski.md`) | **BIH-2049** |
| Srednjobosanski | čl. 99 st. 5: the minister | ZPN čl. 17 st. 3–5 fixes 15–20% for night and state holidays; nothing on weekends | weekend work: **BIH-2050**. Night and holidays: displaced (čl. 35 a); the figure within the range by the minister (čl. 17 st. 4) was dropped in MH-1020, since čl. 29 puts the rulebook under the Government's decree of čl. 31 |
| Tuzlanski | čl. 105 st. 5: the minister | ZPN čl. 18: 40%, 30%, 50%; regular weekend work in shifts expressly without increase (st. 3) | displaced (čl. 36 a) for all the federal čl. 16 names |
| Zeničko-dobojski | čl. 99 st. 5: the minister | ZPN čl. 17: 35%, 30%, 50%; the same rule on shifts | displaced (čl. 36 st. 1 a) |
| Zapadnohercegovački | čl. 99 st. 5: the minister | ZPN čl. 17 st. 1: the Government's decree or the collective agreement (as federal čl. 16 st. 1); čl. 35 c ends the minister's rulebook 3/17, 10/20 | displaced since the law applies (1. 6. 2026). On the bill's text |
| Hercegovačko-neretvanski | čl. 99 st. 5 | none | BIH-1620 |
| Kanton 10 | čl. 99 has no such paragraph | ZPN čl. 17 st. 1: the ZPS or the collective agreement | nobody but these named; no collision |
| Posavski | čl. 106 st. 5 names no body; čl. 96 has the rates | none | no collision |
| Bosansko-podrinjski | čl. 110 st. 5: the minister **with the Government's consent** | none | not added: the rule cannot be made without the Government's decision, so an amount it has approved can honour both |
| Sarajevo | čl. 95 st. 2: a supplement by the pay law | not adopted | no collision |

What stays under the ZPS paragraphs of Tuzla and Zenica-Doboj (split shifts, extraordinary schedule, certain places) is not named in federal čl. 16.
That a cantonal **law** sets the rates itself is no conflict: čl. 31 st. 1 has them set by a 'kantonalni propis' (MH-896).

## Single-provision techniques (these points)

- dead_rule, impossible_duty: none; every rule can be applied and met as written.
- definition_defect: `definitions.py`, 32 definitions, no pair of one term in one legal order; the circle in federal čl. 2 is names mentioned, harmless.
- gap: who sets the amount is said in every canton that promises the compensation, except Posavski čl. 106 st. 5, where čl. 96 gives the rates for weekends, holidays and night.
- temporal_scope: the repeal clauses above decide which cantonal rule governs; both sides of each candidate are in force.

## Not searched here

The rest of the pay chapters of Unsko-sanski, Posavski and Bosansko-podrinjski against the federal frame (floor, cap, coefficients) was compared in MH-1485 (`mh-1485-usk-zp-bpk-police-pay-fbih.md`; BIH-2409 to 2411).
Certify batch: MH-1484.
