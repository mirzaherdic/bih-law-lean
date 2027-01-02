# MH-3065: what the amendments broke in fourteen acts on social protection, families, disability and veterans

Record: `documentation/screening/mh-3065.json`. **One new candidate, BIH-4284.** The other defects an amendment caused are wrong numbers (no finding, `docs/method/mechanical-errors.md`), pairs already recorded, or settled.

## How the lint was run

`amendment.py <act>` stops on all fourteen at an edit that does not record the text it replaced. `scripts/lint/constitution_base.py KEY OUT` gives the first text from the ingest recipe; the edits applied to it
give `corpus/` word for word. Each act was linted forward, whole and once per amending act.

| Act (key) | Stops at | Edits | Defects before / after | New or stale |
|---|---|---:|---|---|
| Rulebook on damage of civilian victims (`fbih-czr-ostecenje`) | 53/24 čl. 2 | 2 | 0 / 0 | none |
| Child allowance rulebook (`fbih-djeciji-dodatak`) | 4/25 čl. 3 | 4 | 0 / 0 | none |
| Foster care (`fbih-hraniteljstvo`) | 52/22 čl. 49 | 1 | 0 / 1 | čl. 54 to čl. 53 (LINT-00203) |
| Persons with disabilities (`fbih-invaliditet`) | 36/26 čl. 2 | 18 | 0 / 1 | čl. 18 'propisima propisima', 36/26 čl. 3 (LINT-00201) |
| Families with children (`fbih-porodice`) | 58/24 čl. 6 | 10 | 0 / 0 | none |
| Institute for medical assessment (`fbih-institut`) | 25/22 čl. 2 | 9 | 0 / 0 | none |
| Basics of social protection, 36/99 (`fbih-socijalna`) | 13/25 čl. 53 | 121 | 0 / 4 | čl. 97 to 58 (60/23), 98 to 35 and 100 to 37 (19/17), 99 to 95 (52/22): LINT-00194 to 00197 |
| War honours (`fbih-odlikovanja`) | 6/26 čl. 1 | 16 | 0 / 0 | 9/10 alone: čl. 6 'stava 2. ovog člana' (BIH-2986, rejected) |
| Veterans (`fbih-branioci`) | 6/26 čl. 3 | 91 | 3 / 2 | čl. 30, 55b to čl. 7 (29/22; LINT-00208, 00209); 90/17 alone: čl. 21, 46 'st. 5. i 6.' |
| Demobilised veterans (`fbih-demobilizirani`) | 60/24 čl. 1 | 50 | 0 / 0 | none |
| Early retirement (`fbih-penzionisanje`) | 6/26 čl. 4 | 31 | 0 / 1 | čl. 10 st. 3 to 'člana 1. stav (2)' (90/17; LINT-00249) |
| Control of legality (`fbih-kontrola`) | 103/21 čl. 5 | 9 | 0 / 0 | none |
| KS kindergarten Decree (`ks-vrtici`) | 22/22 čl. 1 | 4 | 0 / 0 | none |
| KS social protection (`ks-socijalna`) | 13/25 čl. 7 | 213 | 0 / 0 | 52/21 alone: čl. 13a 'stava 2. ovog člana' (BIH-2134) |

The three old defects of the veterans' law are references of 33/04 as first published (čl. 4, 32, 35 to a čl. 3 st. 6 that did not exist); the correction 56/05 made them st. 5. 90/17 then put a new st. 5 into čl. 3 and made
the peacetime invalid st. 6: its new čl. 4 follows, čl. 32 st. 3 and čl. 35 st. 2 do not. The lint does not see it, since st. 5 exists; known and mechanical (MH-1589, MH-1608).

**Unstated shifts** (a paragraph put in or taken out without a renumbering clause) were followed by hand: demobilised čl. 16, 21; Institute čl. 11; honours čl. 5, 6; early retirement čl. 15; 36/99 čl. 1, 5; KS čl. 96, 147, 170.
The references to them fit, except the honours law čl. 5 st. 3 that the early retirement law čl. 6 st. 5 cites: it names the version of its time (MH-1682). The unresolved chains (demobilised čl. 27, 50d, 50h, 50i; veterans čl. 22, 36;
Institute čl. 11; disabilities čl. 11, 36 'stava (1) ovog zakona'; early retirement čl. 3; KS čl. 20, 34a, 137, 175) each name the unit meant. KS čl. 20, 34a cite čl. 22 and 18 of the federal law 36/99, both in force.

## The new candidate

**BIH-4284 (certify: MH-3704), demobilised veterans čl. 21 st. 2 / čl. 26 st. 1 item b.** 81/23 took the allowance for care by another person out of the income when the right to the subsistence allowance is proved, and left the list of reasons that end the
right as it was: any monthly benefit under federal, cantonal or municipal rules that brings the income over the limit. The same facts grant the right and end it. The strongest doubt: the exception says 'u smislu stava (1) ovog člana'. Twin: BIH-2819. Proved once in MH-3704; the readings are in the finding.

## Pairs judged and dropped

| Act | Pair | Reason dropped |
|---|---|---|
| Civilian victims rulebook | čl. 6, 7 after 53/24 | references added only; BIH-2631 stays. 7/25 is not in the corpus |
| Child allowance rulebook | čl. 24 st. 2 (certified statement, 4/25) / čl. 24 st. 1, 27 st. 1 (proof obtained by the body) | čl. 27 st. 2 lets the body ask the applicant |
| | čl. 15 st. 3 / 4; čl. 9 st. 3 / 10 st. 3 | different status; čl. 25 allows other proof |
| Foster care | čl. 54 'radnog tijela iz člana 53.' after 52/22 emptied čl. 53 | wrong number; the rule on expert teams keeps its cases |
| Disabilities | čl. 8 st. 2, 3 (six months away, 36/26) / čl. 42 (15 days to report a change) | both can be met |
| | čl. 36 st. 2 (children not verified) / čl. 32 st. 3, 33 st. 1, 39 | čl. 33 is the check-up of a child, another procedure |
| | čl. 20 st. 2 (closed institution) / čl. 23 | the first asks who bears the cost; the rest is BIH-2583 |
| Families | čl. 16 item d | BIH-2508 |
| | čl. 12 st. 2 / 13, 15 st. 1, 16 e; čl. 5 st. 1 / 2; čl. 15 st. 3 / 27 | later and special rule (MH-1539) |
| Institute | čl. 11 st. 2, 3, 6 / 31a st. 6, 7; čl. 31a st. 1 / 12 st. 2; 31a st. 4 / 5 st. 4 | special rule |
| | čl. 25 names only čl. 11 st. 2 for the fees; 40/18 put those of pension cases in st. 3 | the list of sources has others; nothing collides |
| 36/99 | čl. 97 st. 2–5 (money and coefficient for the rights of the ended čl. 58) | the rules went with the rights in 60/23; a reference to an ended article is mechanical (MH-1536, 1551) |
| | čl. 98 (third indent), 99, 100 (fines for the ended čl. 35, 95, 37) | the same (MH-1567) |
| | čl. 26 st. 2; čl. 98a to 'člana 24.' | BIH-2585; means 14/09 čl. 24 (MH-1569) |
| War honours | čl. 5a emptied; čl. 5 st. 3 as st. 6 (60/24) | no rule left behind; the rest is BIH-2977 to 2986 |
| Veterans | čl. 12 st. 2 (base adjusted at the start of the year, 29/22) / 57 st. 3 (as pensions, 60/24) | MH-1608 |
| | čl. 57 st. 4 (base never lowered) / st. 5 (coefficient) | base / payment (MH-1608) |
| | čl. 21 st. 2 / st. 7; čl. 20, 21 / 21a | disjoint; BIH-2692, 2693 |
| | čl. 20 st. 1 item 2 (age 35, 60/24) / čl. 37 st. 1 item 3 | BIH-2694 |
| | čl. 27, 29, 31 without demobilised veterans (29/22) / čl. 64 st. 2, which still names them | their rights are in 54/19; čl. 64 st. 2 keeps its other groups |
| | čl. 43 st. 6 / 10; čl. 43 st. 2 / 44, 45; čl. 53 st. 2 / 52 st. 2 | both can be followed |
| | čl. 30, 55b to the deleted čl. 7 | čl. 26 to 31 still name the rights; mechanical |
| Demobilised | čl. 22 st. 5 / 27 | BIH-2818 |
| | čl. 3 without the age of 25 (29/22) / čl. 16 st. 2 (payer where no family member is alive) | disjoint: st. 2 is for a veteran with no family |
| | čl. 50b (family members as beneficiaries of the veterans' law) / 50g (the right ends by death) | st. 4 speaks of every 'razlog za prestanak prava' (MH-1656) |
| | čl. 26 item b names only the veteran's income | BIH-2822 |
| | čl. 21 st. 2 names 36/99, not 13/25 | a list of one allowance, not a rule that lost its cases: 36/99 čl. 26 is in force |
| Early retirement | čl. 16 st. 7 / 16a; čl. 14 st. 6 | BIH-2973; BIH-2975, which covers item 4 (freed from the time limit by 6/26) too |
| | čl. 7 st. 2 after 6/26 deleted čl. 8 | spent |
| Control of legality | čl. 6 st. 6 / 7 st. 2, 3; čl. 7 st. 9 / law on administrative disputes čl. 5 | MH-1656 |
| KS Decree | čl. 6 st. 2, 8, new groups of 16/21 and 46/23 | BIH-2106, 2123, 2124 |
| KS law | čl. 27 st. 3; čl. 13a st. 4; čl. 167 / 159 | BIH-2133, 2134, 2135 |
| | čl. 149 st. 3 / 150a st. 6; čl. 154 st. 3 (aid by its name before 40/22); čl. 153 st. 1 / 2 | MH-1563 |
| | čl. 136 'bez obzira na prihode' after 40/22 deleted the income limit (čl. 133 to 135) | **no gap**: čl. 132 st. 1 gives the allowance to every family a year in the canton, and čl. 136 st. 3 sets its amount. Read so the words say nothing more; that the list should be the only families is a guess the text does not carry. The instruction 20/26 čl. 4 st. 1 gives an amount without increase, which only such other families can get |
| | čl. 173 item 3, 174 deleted (28/18) with the foster care rules | the federal law on foster care has its own fines |
| | čl. 9 to 12 (income of six months, 52/21) / čl. 10 (cadastral income of the year before) | čl. 12 is for čl. 9 and 11; čl. 10 is special |

## Not covered

The law of RS on social protection waits for its norms (MH-3056). The two acts on contributions belong to Taxes (MH-2794). The texts of 29/22, 81/23, 59/26, 36/26 and others were read in the edit lists, as `meta.json` of each act describes their source.
