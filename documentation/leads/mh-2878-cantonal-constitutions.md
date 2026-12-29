# MH-2878: the ten cantonal constitutions, techniques left open

Only what earlier issues left open was searched. Leads they decided stand: MH-1075 (Zapadnohercegovački, "ŽZH"), MH-1329 and 1331 (Hercegovačko-neretvanski,
"HNK"), MH-2064 and 2089 (Sarajevo, "KS"), MH-2083 (Srednjobosanski, "SBK"), MH-2254 (Kanton 10, "K10"; Posavina), MH-2338 (Unsko-sanski, "USK"; Tuzlanski, "TK"),
MH-2343 (Zeničko-dobojski, "ZDK"; Bosansko-podrinjski, "BPK").

**How read.** HNK, KS and ŽZH: whole. The other seven: every paragraph with a word on composition, share, majority, number or office was listed by script and read;
the articles named below were read whole. Compared with the FBiH Constitution (čl. V.7, V.9, V.11, VI.7), the FBiH courts law (čl. 1–5, 22, 25, 26), the FBiH law
on criminal procedure (čl. 45, 223, 231), the FBiH law on immunity (čl. 1–5) and, through BIH-3507, the Izborni zakon BiH.

## Candidates (5)

| Id | Provisions | Kind | Twin of |
|---|---|---|---|
| BIH-3967 | K10 čl. 83 vs Izborni zakon čl. 1.4 st. 1, 1.7b; FBiH Constitution čl. V.5 st. 5 | permission_conflict | BIH-3507 |
| BIH-3968 | Posavina čl. 84 vs the same | permission_conflict | BIH-3507 |
| BIH-3969 | HNK čl. 79 st. 1 vs courts law čl. 4, 22 st. 7 | duty_conflict | BIH-3277 |
| BIH-3970 | ŽZH čl. 49 vs courts law čl. 4, 25 tač. 8 | duty_conflict | BIH-3267 (cantonal court) |
| BIH-3971 | ŽZH čl. 42 tač. d vs FBiH criminal procedure čl. 45 st. 2 tač. a, st. 3 | competence | BIH-1862 (never certified) |

The first four go to one certify batch. The courts law and the procedure law came into the corpus after MH-1075 and MH-1329, so these twins had not been compared.

## Semantic: what MH-1152 left open

| Provision | Disposition | Reason |
|---|---|---|
| HNK čl. 34 st. 2 | decided before | BIH-1861 |
| HNK čl. 51 tač. e | decided before | BIH-1862 |
| HNK čl. 53 | decided before | BIH-2287; the law on immunity in MH-1719 |
| HNK čl. 8 (languages and scripts) | decided before | BIH-1863. The canton's other laws in the corpus, searched for the words on languages and scripts, have only the recognition law čl. 9 (all three languages), which agrees |
| ŽZH čl. 51 | decided before | BIH-1563 |
| ŽZH čl. 55 st. 2 | decided before | BIH-2374, BIH-1562 |
| federal attorney law čl. 26 st. 4 (no prosecution for an opinion or a decision in office) | no collision | the procedure law čl. 231 st. 3 has no investigation where circumstances exclude prosecution, so it takes such an immunity in. The law on immunity names other persons (čl. 3) |
| ŽZH rulebook on legal aid čl. 9 | decided before | BIH-1576 (rejected) |

## Semantic: read and dropped

| Pair | Disposition | Reason |
|---|---|---|
| ŽZH čl. 71 st. 1, KS čl. 37a, TK čl. 58, USK čl. VI.14 (municipal courts 'zakonom') vs courts law čl. 4 | no collision | they do not say whose law |
| HNK čl. 88, ŽZH čl. 84, SBK čl. 95 (war crimes) vs Izborni zakon čl. 1.6 | no collision of the kind of BIH-3507 | they bar those serving a sentence of the Tribunal or not obeying its summons, as the election law does |

## Gap and temporal scope (HNK, KS, ŽZH)

| Point | Disposition | Reason |
|---|---|---|
| KS čl. 18a st. 4 and 5: 'četiri kandidata' although a group without deputies has no candidate | no gap | the post stays vacant (st. 4) and those confirmed decide; the FBiH Constitution čl. V.7 is built alike |
| HNK čl. 37 st. 4–6 after U-48/17 took st. 1–3 out | decided before | BIH-1821 (rejected) |
| vacant offices, a Government not confirmed, a deadlock over a vital interest | no gap | each has an outcome |
| HNK čl. 85–90, ŽZH čl. 77–86, KS čl. 43–52 | spent | transitional; no later act of the corpus depends on them |
| ŽZH čl. 53, 54 vs the later čl. 74 | decided before | BIH-1559, 1560 |
| ŽZH čl. 85 vs 85a, 85b (which census) | no collision | the later articles are special and agree |

## Joint compliance (eight constitutions)

Every group of provisions that puts several demands on one composition can be met together: `BihLaw/Collective/CantonalConstitutions.lean`.

| Group | Provisions | Theorem |
|---|---|---|
| offices of the Assembly, one per people (in KS also the Others), and the premier from another group than the chair | Posavina 22; BPK 24; ZDK 32b; SBK 32, 89b; TK 19a; USK V.A.7; KS 18a, 30b | `offices_compliable` |
| mayor and chair of a mixed municipal council | K10 65; Posavina 67; ZDK 82a; SBK 82; TK 81 st. 2; USK VI.12; KS 37 st. 4 | `chair_compliable` |
| city council: equal seats, 15 to 30 or 31, guaranteed seats in KS | KS 4a, 4b; SBK 89a; TK 74, 76 | `sarajevo_city_compliable`, `cities_compliable` |
| police that reflects the canton and each municipality | K10 41 e; Posavina 41 e; BPK 35 f; KS 28 f; SBK 53 f; TK 41 h; USK V.B.5 e; ZDK 50 f | `police_compliable` |

K10 čl. 22 has a chair and two deputies but no rule on their peoples. SBK čl. 89b st. 2 (president of the cantonal court and chief prosecutor) is one demand only. The
duties to have the peoples and the Others 'proporcionalno' in the Government, the ministries and the courts ask for one structure each and do not contradict each other; whether whole numbers can
meet them needs the figures of the census of 1991, which are not in the corpus: `unsupported`.

## Amendment regression (six constitutions)

`amendment.py ACT` cannot undo the edits of K10, BPK, KS, TK, USK and ZDK: one edit in each does not record the text it replaced. `scripts/lint/constitution_base.py` takes the first text
from the ingest recipe instead, checks that the edits applied to it give `corpus/` word for word, and the lint runs forward:

| Act | Edits | New defects | Shifts no clause states |
|---|---|---|---|
| K10 | 14 | 0 | none |
| BPK | 42 | 0 | paragraphs of čl. 24, 28, 51 |
| ZDK | 90 | 0 | points of čl. 37 |
| USK | 23 | 0 | points of čl. V.A.11 |
| TK | 109 | 0 | preamble; points of čl. 24, 41; paragraphs of čl. 85 |
| KS | 67 | 0 | paragraphs of čl. 19, 21, 38; points of čl. 29 |

No reference the lint can follow points into a shifted unit. BPK čl. 53 and 56 have marks where a paragraph is known only in English; the lint does not read them.

## Laws the constitutions name

MH-2786 asked for a cantonal law on immunity or on elections named by a constitution and missing from the corpus. None is named: a search for 'zakon o' finds
only the laws that transfer powers (K10 27, BPK 28, HNK 36, Posavina 27, TK 25, USK IV.6, ŽZH 27, ZDK 38), the TK laws on the Government (čl. 34) and on
local self-government (čl. 66), and federal or state laws.
