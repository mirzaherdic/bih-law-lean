# MH-3024: what the amendments broke in 16 education acts of four cantons

Kanton 10 (K10: recognition, primary school, inspection, secondary school laws), Hercegovačko-neretvanski (HNK: primary school, inspection), Srednjobosanski (SBK: assessment of teachers, assessment of
pupils, adult education, primary school, preschool, secondary school) and Zapadnohercegovački (ŽZH: primary school, secondary school, textbooks, institutions). Record: `documentation/screening/mh-3024.json`.
**Five candidates**: BIH-4279 to 4283. The other errors are wrong numbers, which are no findings (`docs/method/mechanical-errors.md`), or settled.

## How the lint was run

The form that undoes the edits was tried on the recognition, primary and inspection laws of K10 and stopped on each at an edit that does not record the text it replaced. All 16 were therefore linted
forward: `scripts/lint/constitution_base.py <key> OUT` takes the first text from the ingest recipe, and the edits applied to it give `corpus/` word for word (461 edits). Each act was linted as a whole and once per
amending act, against the acts of its canton only (the linter resolves titles within one legal order); for SBK adult education a run against all of `corpus/` gave the same report.
No act was unsupported.

| Act | Key | Edits | Defects before / after | New |
|---|---|---|---|---|
| K10 recognition | `k10-recognition` | 2 | 0 / 0 | 0 |
| K10 primary | `k10-primary` | 32 | 4 / 4 (an instruction citing čl. 3, older) | 0 |
| K10 inspection | `k10-inspection` | 16 | 0 / 0 | 0 |
| K10 secondary | `k10-secondary` | 143 | 0 / 0 | 0 |
| HNK primary | `hnk-primary` | 2 | 0 / 1 | čl. 118 |
| HNK inspection | `hnk-inspection` | 3 | 0 / 1 | čl. 36 |
| SBK teachers | `sbk-teachers` | 12 | 0 / 0 | 0 |
| SBK pupils | `sbk-pupils` | 4 | 0 / 0 | 0 |
| SBK adults | `sbk-adults` | 16 | 0 / 0 | 1 `shifted_ref`, čl. 14 st. 8 |
| SBK primary | `sbk-primary` | 19 | 0 / 0 | 0 |
| SBK preschool | `sbk-preschool` | 5 | 4 / 4 (čl. 58, 75, 77, older) | 0 |
| SBK secondary | `sbk-secondary` | 28 | 0 / 0 | 0 |
| ŽZH primary | `zzh-primary` | 56 | 0 / 0 | 0 |
| ŽZH secondary | `zzh-secondary` | 60 | 1 / 0 (čl. 40, put right by 11/24) | 0 |
| ŽZH textbooks | `zzh-textbooks` | 23 | 0 / 0 | 0 |
| ŽZH institutions | `zzh-institutions` | 40 | 0 / 0 | 0 |

The tool does not follow renumbered articles (12/08 renumbered 104 of the K10 secondary law), a term or a case an amendment left behind, or a reference that still resolves to the wrong text. The edits and the
references of the acts were read for these by hand.

## Candidates

| Id | Act | What the amendment left |
|---|---|---|
| BIH-4279 | K10 primary čl. 84 | 12/08 cut the board from nine to five (2, 2, 1) without a seat for the local community; framework law čl. 51 st. 3 |
| BIH-4280 | K10 secondary čl. 60 | the same |
| BIH-4281 | K10 primary čl. 42, 44, 95 | the new school must enrol, may not without the former school's certificate, and that is issued after notice of the enrolment |
| BIH-4282 | K10 primary čl. 45, 47 | the first grade is graded descriptively, its general success is still a mean of marks |
| BIH-4283 | ŽZH primary čl. 79, secondary čl. 86–88 | moves between schools: ended in the secondary law, kept for its staff in the primary law. **Rejected in MH-3499**: the correction 13/24 leaves secondary čl. 88 in force |

## Wrong numbers

| Place | Cites | Means |
|---|---|---|
| HNK primary čl. 118 | čl. 94 (bylaws to be adopted) | repealed by 4/18; the deadline has passed |
| HNK inspection čl. 36 | čl. 6 (conditions) | repealed by 9/22; the rule is for inspectors found in post when the law began |
| SBK adults čl. 14 st. 8 | st. 3 | st. 5, the non-formal programmes, since 10/21; BIH-1086, rejected |
| SBK adults čl. 9 st. 7, čl. 39 st. 2 | čl. 8 st. 1, 2 (providers) | st. 1 alone since 10/21; st. 2 is on standards |
| K10 primary čl. 50 st. 1 | čl. 46 | čl. 48 (passing to the next grade); older than 12/08 |
| K10 secondary čl. 99 st. 6 | st. 4 (condition and deadline) | st. 5 since 12/08 put in a paragraph |
| K10 secondary čl. 101 st. 4 | st. 2 (deadline) | st. 3; older |
| K10 secondary čl. 115 st. 1, 3 | čl. 61, 64 | čl. 60, 63 since 12/08 deleted čl. 15 |
| K10 inspection čl. 24 st. 1 | the 'zaključak' that opened the inspection | čl. 10 knows only a 'nalog' |
| ŽZH primary čl. 83 st. 6 | čl. 79 st. 1, 3 (hiring) | čl. 77; the same in 20/17 |
| ŽZH primary čl. 15 st. 3, 8, 10, 11 | its own paragraphs, one too high | older |
| ŽZH primary čl. 102 | čl. 23 (plan adopted by the minister) | 11/24 took 'koji donosi ministar' out of čl. 23 st. 1; put back by 17/24 (MH-3499) |
| ŽZH secondary čl. 86 st. 4 tač. d | čl. 16 | čl. 88a (13/24, MH-3499) |
| ŽZH textbooks čl. 14 st. 7 | st. 2 (kinship) | st. 6; older |

## Read and dropped

| Lead | Reason |
|---|---|
| SBK primary čl. 46: make-up exams for grades IV to VIII, though 17/04 brought in nine grades (čl. 3 st. 3); also čl. 19, 22, 91 | a pupil of grade IX with one or two failing marks has no rule in the law. No `gap`: čl. 32 st. 2 leaves how pupils advance to the school's rules, čl. 43 st. 4 to a bylaw, and the act does not expressly say it governs the matter for nine grades |
| K10 primary čl. 45 st. 1: no kind of grade for the first half of grade II | the rulebook on assessment čl. 12 st. 4, issued under čl. 45 st. 5, has descriptive grades |
| K10 inspection čl. 10 st. 5: written answer to everyone who submits, 10/26 having deleted the exception for anonymous submissions | the answer is owed where there is a known recipient (`docs/method/defects.md`, BIH-2023) |
| K10 inspection čl. 10 st. 9 (facts only on a court's or body's written request) / čl. 23 (report breaches to the competent body) | the same before 10/26; čl. 23 is the special rule |
| K10 inspection čl. 28 st. 2 (who may appeal) | BIH-1246, rejected |
| K10 secondary čl. 96 st. 3 (teachers need the professional exam) / čl. 101 (trainees take it afterwards) | čl. 101 is the special rule |
| K10 secondary čl. 83 st. 4 (no class exam after failing) / čl. 86, 93 st. 6 | different pupils: not graded, or expelled |
| HNK primary čl. 104, 104a; ŽZH boards | BIH-1105, 0785, 0787 |
| SBK teachers čl. 11–14 (4/22: points 0 to 5) | six elements of at most 5 give 30, the top of čl. 14; the bands cover 0 to 30 without overlap |
| SBK teachers čl. 6 st. 3, 27 st. 2, 38 (2/25, 6/23) | express special rules |
| SBK pupils čl. 14 st. 3 | BIH-3102 |
| SBK primary čl. 72, secondary čl. 99 (17/04) | the founder's appointment is not repeated for secondary schools; a bylaw sets the procedure |
| SBK primary čl. 4a, secondary čl. 9a; adults čl. 47a | BIH-1067, 1075, 1087 |
| SBK preschool čl. 27, 32a | the consent of čl. 25 is still given, now by the Ministry; the playroom is BIH-1085, rejected |
| ŽZH primary čl. 23: no article names who adopts the general curriculum since 11/24 | čl. 102 st. 1 and 2 still treat it as the minister's: a leftover, not a case without an outcome. 17/24 named the minister again (MH-3499) |
| ŽZH textbooks čl. 9 st. 5 (the Council reviews manuscripts) / čl. 14 (an expert commission, no Council member since the amendment) | both can be done; the decision rests on the commission (čl. 15) |
| ŽZH textbooks čl. 8 st. 5 / čl. 29 st. 2 (the Council proposes acts) | čl. 29 is transitional |
| ŽZH institutions čl. 30 / čl. 68 st. 1 tač. 4 | BIH-1872, rejected |
| ŽZH institutions čl. 54 st. 2 (liability of the canton and municipalities only, was of every founder) / čl. 12 st. 6 (no contract may limit a founder's liability) | the limit comes from a law or decision, not from the contract; the act is silent on private founders |

čl. 6–12 and 92–99 of the SBK primary school law are missing from the source, so nothing is concluded from them.
