# MH-2097: FBiH Zakon o obligacionim odnosima, insurance to settlement (čl. 898–1109) — leads

Read in full: čl. 898–1109 (as ingested; čl. 897, 967, 983, 1088, 1099–1105 and 1107 are missing), within themselves and against the general part: čl. 16–160 in full, and of čl. 161–453 the articles
on a subject these contracts also regulate (chosen by their headings: securities, performance, delay, set-off, limitation, joint debtors, assignment and the like).
Read only where they touch these contracts, by a word search and then article by article: the FBiH Zakon o bankama, the BiH law on money laundering (13/24) and the FBiH Zakon o stečaju.
A missing article is a gap of the sources, never counted as a defect.

Rule used (corpus/notes/fbih--obligations.md): the rule on a single contract is special to the general rule. A difference alone was dropped; a pair stays only where neither provision is narrower.

## Candidates added (3)

| Id | Pair | Weakest point |
|---|---|---|
| BIH-3391 | Savings book to bearer: allowed (1043 st. 2) / forbidden as anonymous or hiding identity (money laundering law 40 st. 1) | the bank can identify the first depositor |
| BIH-3392 | Policyholder bankrupt: insurance continues, either side may rescind (923 st. 1) / the trustee alone chooses performance (Stečaj 124 st. 1, 3) | 923 may be lex specialis |
| BIH-3393 | Credit ended for insolvency (1067 st. 2) / no ending of a lasting relation in preliminary proceedings (Stečaj 64 st. 1) | is a credit a 'trajni obligacioni odnos' |

Outcome (MH-2382): BIH-3391 proved once; BIH-3392 and BIH-3393 rejected (`Bih3392.not_genuine`, `Bih3393.not_genuine`).
The queue was at its limit of open issues (150, `queue.py add` refused), so whether the cross-check of BIH-3391 is filed shows only in Linear (search for "Cross-check: BIH-3391"). A Tier 1 session that finds room files it if missing:
`python3 scripts/cross_check_issue.py BIH-3391 > body.md`, then `python3 scripts/queue.py add --title "Cross-check: BIH-3391" --body-file body.md`.

For BIH-3392: Stečaj čl. 136 st. 1 makes contract terms that exclude čl. 124–135 void; it says nothing about another law. For BIH-3393: čl. 132 has its own ban for leases (no ending for the debtor's worse
means after the application), so for a credit only the general čl. 64 is left.

## Leads the issue named

| Lead | Result |
|---|---|
| 949 st. 1 / st. 2 (suicide) | Dropped. Both say that the insured sum is not due; st. 2 adds the mathematical reserve, also in the first year. St. 1 forbids nothing. |
| 913 st. 1 / 922 st. 1 (start of cover) | Dropped. 922 yields to another agreement, and 913 is the special case of a premium payable at conclusion. |
| 1043 / money laundering law | BIH-3391. |
| 1068 st. 3 / st. 4 (early return of a credit) | Dropped. St. 4 is the narrower case (return before the term): damage is owed, but not interest for the time left. Also special to 398 st. 3 and 315. |
| 1019 st. 2 / st. 1, 3 (limitation, surety) | Dropped. Cumulative: the surety has a period of its own and may also rely on the main debtor's. |
| 1015 (surety for a debtor in bankruptcy) | Dropped. Two cases are joined with 'i' and called 'slučajevi'; a question of reading, and both can also be met together, so no dead rule. |

## Other pairs dropped

| Pair | Reason |
|---|---|
| 937 st. 6 / 922 st. 2, 4; 914 st. 3 (end of an insurance without a set duration) | Closest miss. 937 st. 6 stands in the article on the transfer of the insured thing and is read within it. |
| 920 / 949, 950 (intent; suicide, war) | The rules on insurance of persons are special to the common ones. |
| 902 st. 6 / 943 st. 2 | The rule on insurance of persons is special. |
| 1073 st. 1 / 1078 (documentary credit) | A revocable credit is the special case. |
| 1030 st. 1 / st. 2 (assignation) | Acceptance (toward the recipient) is not performance (toward the assignor); who performs without accepting honours both. |
| 1031 st. 2 / 1029 | Two different relations. |
| 1041 / 1055 (current account) | 1055 is special to it. |
| 1095 st. 1 / 350 st. 2 (settlement and surety) | 1095 is special. |
| 1002 / 1007 st. 2, 1008; 1000 / 1001 st. 1, 1009 (accessory surety) | Named exceptions; a personal defence of the debtor. |
| 1094 / 139; 1098 / 105; 904 / 88; 906 st. 2 / 87; 908 st. 2, 3 / 113, 117; 912 st. 3 / 320; 962 / 436; 901 st. 3 / 42; 939 / 300; 990 / 989; 1058 / 358; 980, 981, 1071 / general part | Each time the first is the special rule. |
| 984 / Stečaj 168; 980 / Stečaj 170 (pledge in bankruptcy) | The bankruptcy rule is special. |
| 1037, 1056 / Stečaj 52, 54 | Later special law for one phase. |
| 1007 st. 2 / Stečaj 244 st. 5 | They agree. |
| 1031 st. 3 / Stečaj 134 | An assignation is no mandate; the same exception for good faith. |
| 1006 / Stečaj 95 | Compatible. |
| 1043 st. 1 / Zakon o bankama 4 st. 4 ('štedno-kreditna organizacija' takes deposits) | 1043 presupposes such an organisation and does not permit it; later law. |
| 1039 / Zakon o bankama 114 (secrecy) | Compatible. |
| 1037 / Zakon o bankama 195, 231 (payments in resolution and liquidation) | The banking law is special. |
| 1037, 1056, 1062 / money laundering law 42, 66 (suspension) | Later special law. |
| 1062 / money laundering law 19 (safe) | The bank identifies whoever enters; that gives nobody access. |
| 957 st. 3 / money laundering law 20 (beneficiary not named) | Compatible: identity is settled at the payment. |

Not compared: pledge on securities (1069–1071) against the securities market law (MH-2070); the bankruptcy law within itself (MH-2351).

## Gaps, dead rules and impossible duties read and dropped

* **Insurance of a person aged exactly 14** (947: younger than 14 / older than 14): the search shows the gap; it is an effect of the unit. Whoever has reached 14 is read into 'older'.
* **Advance clauses** (973 covers only a clause agreed before the debt is due): a limit of the rule, not a gap.
* **Duties on parts of one whole** (934 st. 4, 6; 958): one rule each divides the sum.

## Laws on the same matter that the corpus lacks

| Law | Touches |
|---|---|
| Registered pledges (framework law of BiH) | 966–996 |
| FBiH law on compulsory traffic insurance | 940, 941 (insurance against liability) |
| FBiH law on insurance companies | 898–965 |
| FBiH law on the protection of users of financial services | 1035–1068 (notice, early return, cost) |

The bankruptcy law is in the corpus (MH-2321). No open issue takes any of the four. Their texts were not read, and the titles are search targets, not citations. None is on the closed Tier 1 list, and no provision above
needs one to be decided, so no ingestion was filed (docs/roadmap.md, "The bounded queue"); they are parked in `documentation/leads/out-of-scope/mh-2097.jsonl`.
