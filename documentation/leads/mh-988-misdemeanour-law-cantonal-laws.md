# MH-988: the FBiH Zakon o prekršajima against the cantonal laws, and within itself

Act read whole: FBiH Zakon o prekršajima (63/14 with 19/25; "ZP"), čl. 1–114. Compared with it: every fine in the `norms.jsonl` of the
cantonal and FBiH acts (3,586 fine norms in 163 acts, by `fine_min_km` and `fine_max_km`), and every mention of a protective measure,
limitation period, competent court, on-the-spot fine and municipality as offender in their `articles.jsonl` (text search in both scripts).
Each hit was read in its article; the other acts were not read whole. It starts from `mh-939-cantonal-fines.md`.

How čl. 113 st. 2 and 4 bear on a pair is decided in `docs/method/conflicts.md` ("Čl. 113 of the FBiH misdemeanour law").
Whether the limits of čl. 22 st. 4 and 5 reach the court's power to fine was decided there too, in MH-1285 (yes; BIH-1774 to 1778 proved).

## Candidates added (20)

| Id | Provisions | Kind |
|---|---|---|
| BIH-1765 | BPK adult education čl. 77 st. 5 vs ZP čl. 32 st. 4: ban of one to three years, or at most six months | permission_conflict |
| BIH-1766 | KS adult education čl. 64 st. 4: one to three years | permission_conflict |
| BIH-1767 | SBK adult education čl. 43 st. 3: up to one year | permission_conflict |
| BIH-1768 | TK adult education čl. 58 st. 3: permanent, mandatory | duty_conflict |
| BIH-1769 | TK adult education čl. 58a st. 3: one to three years, mandatory | duty_conflict |
| BIH-1770 | USK adult education čl. 65 st. 3: permanent, mandatory (within the law: BIH-0274) | duty_conflict |
| BIH-1771 | USK adult education čl. 66 st. 3: one to three years | permission_conflict |
| BIH-1772 | ŽZH adult education čl. 37 st. 3: one to two years | permission_conflict |
| BIH-1773 | ZDK adult education čl. 50 st. 3: one to three years | permission_conflict |
| BIH-1774 | Kanton 10 preschool čl. 72 st. 3: ban until the defects are removed | permission_conflict |
| BIH-1775 | Posavina preschool čl. 87 st. 3: the same | permission_conflict |
| BIH-1776 | HNK preschool čl. 72–77: legal person's fine from 200 and 100 KM vs ZP čl. 22 st. 4 (500) | permission_conflict |
| BIH-1777 | BPK preschool čl. 73, 74: legal person's fine from 300 and 200 KM vs the same | permission_conflict |
| BIH-1778 | BPK spatial planning čl. 178: investor, also a natural person, 10,000–15,000 vs čl. 22 st. 5 (10,000) | permission_conflict |
| BIH-1779 | FBiH games of chance čl. 129 st. 3, 132 st. 2: mandatory ban vs ZP čl. 32 st. 3–4 (BIH-1600 shape) | permission_conflict |
| BIH-1780 | ZP čl. 58 st. 3: orders delivered in a way that 19/25 removed | dead_rule |
| BIH-1781 | ZP čl. 55 st. 1 tač. 5: date of delivery in the order | impossible_duty |
| BIH-1782 | ZP čl. 50–52, 104: no length of the limitation period for enforcing a fine | gap |
| BIH-1783 | ZP čl. 107 tač. 1: reopening to the detriment of the accused | dead_rule |
| BIH-1784 | ZP čl. 66 tač. 1 with 55 st. 6 vs čl. 55 st. 1 tač. 12, 58 st. 1 | permission_conflict |

**Is a ban on running programmes an additional kind of measure (ZP čl. 28 st. 3)?** Decided in MH-1283 for BIH-1765, 1766, 1771, 1772 and 1773: no. It is the
listed ban on an activity (čl. 28 st. 2 tač. 2) or a restriction on it (čl. 32 st. 4), and a longer duration makes no new kind. The reasons, the readings not taken
and the shared Lean model are in `BihLaw/Findings/Bih1765.lean`.
MH-1284 applied it to BIH-1767, 1768, 1769 and 1770: a permanent ban is the same measure without end. All four proved; the model with a permanent and a
mandatory ban is in `BihLaw/Findings/Bih1768.lean`.

## Read and dropped: other acts

- **Bans within six months:** adult education in Kanton 10 (čl. 39), HNK (čl. 57 st. 3) and Posavina (čl. 55 st. 3); the health and pharmacy
  laws of TK and ŽZH ("do šest mjeseci"). TK preschool and HNK preschool čl. 72 st. 3 name a measure and no length.
- **Withdrawal of a licence** (SBK building law čl. 80): an additional kind of measure, which ZP čl. 28 st. 3 allows.
- **FBiH laws earlier than 63/14, settled by čl. 113 st. 2:** spatial planning (2/06) čl. 105–110, building land (67/05) čl. 86, concessions
  (40/02) čl. 35, Tax Administration (33/02) čl. 86, 87, associations and foundations (45/02) čl. 51. Later amendments did not touch these
  articles.
- **FBiH decree on forests (83/09):** čl. 13, 53 and 54 leave the limits for decrees (čl. 22 st. 7, 28 st. 1), but the decree stopped applying
  six months after U-28/10 (34/11), about December 2011, before 63/14; never in force together (`corpus/notes/fbih.md`). The same for the law
  on forests (20/02).
- **Other decrees in force** (accessibility in Kanton 10 and FBiH, hiring in Kanton 10 and FBiH, building sites, technical properties): within
  čl. 22 st. 7. No cantonal rulebook in the corpus lays down a fine. No act hands the power to prescribe fines on (čl. 12 st. 4).
- **ŽZH preschool law (7/98) čl. 48:** fines in DM (from 500 and 200 DM); no comparison in KM is recorded.
- **Only a ceiling** ("do 10.000 KM", higher education laws): the lowest amount of čl. 22 st. 4 fills in. Fixed amounts and ranges inside the
  limits, KS education čl. 133 (90,000–100,000) included: no conflict.
- **Doubled fines:** FBiH banks čl. 240 st. 3 and labour law stay within the limits. Percentages in tax law: čl. 22 st. 2 allows them.
- **Prison** (planning laws of USK, HNK, KS, ZDK and FBiH): criminal offences, not misdemeanours. Percentages of pay are disciplinary.
- **Court:** "općinski sud za prekršaje" (ŽZH čl. 102 st. 4, 111 st. 3; Kanton 10 čl. 112 st. 2) is the court of ZP čl. 3 st. 1 tač. 5.
- **On-the-spot fines:** the inspection laws of Kanton 10 and ŽZH refer to the ZP; fixed fines may be imposed by order (čl. 54 st. 2).
- **Limitation:** no cantonal law sets its own period for misdemeanours.
- **Municipalities as offenders:** the laws fine responsible persons; the exception is BIH-1512.
- **Games of chance čl. 132 st. 3 (fine for a parent) vs ZP on minors:** both can apply.

## Read and dropped: within the law

| Pair | Reason |
|---|---|
| čl. 12 st. 3 vs 28 st. 1 (measures by decree) | "pod uvjetima određenim ovim zakonom": čl. 28 is such a condition |
| čl. 23 vs 63; 81 vs 105 st. 4; 88 st. 3 vs 92 st. 2; 95 st. 2 vs 3 | different cases, or the special rule named |
| čl. 59 st. 2 vs 66 | the sanctions lapse on a request; čl. 66 is the consequence of not appearing |
| čl. 50 tač. 1, 2 vs 3 | tač. 3 is the exception (schedule `fbih-prekrsaji-50`) |
| čl. 88 st. 2: who decides appeals against decisions without a fine | answered in MH-1289: a panel, from the FBiH criminal procedure law (below) |
| čl. 55 st. 1 tač. 5, 58 st. 3: references to a removed text | mechanical (LINT-00164); BIH-1780 and BIH-1781 are about the rules, not the references |

## The two questions on the criminal procedure law (MH-1289)

čl. 18 st. 2 applies the listed chapters of the FBiH Zakon o krivičnom postupku (ZKP) mutatis mutandis, 'ukoliko nije drugačije propisano'; st. 3 gives
the misdemeanour law precedence. The ZKP was read as amended to 74/20 (`corpus/fbih/zakon-o-krivicnom-postupku-federacije-bosne-i-hercegovine`). čl. 18 st. 2 cites
it only to 12/10; the answers are the same for that version (8/13 and 59/14 changed ZKP čl. 319, 320 and 325, but both versions speak of a sitting of a panel).

- **Does Glava XXIV allow reopening to the detriment of the accused (BIH-1783)?** Yes, narrowly. ZKP čl. 344 st. 1: where the charge was rejected because the prosecutor
  withdrew it, and the withdrawal came from corruption or an offence against official duty. ZKP čl. 342: where proceedings were finally stopped before the trial, on the
  prosecutor's request. In both, no penalty had been imposed, and čl. 107 gives damages only to a person who had one, so the exception in čl. 107 tač. 1 still finds no
  case. BIH-1783 stays a candidate, with the remaining doubts in its explanation.
  Corrected in MH-1286: a case does exist if čl. 342 and 344 apply (punished, reopened in the person's favour, stopped on withdrawal, reopened to
  their detriment, stopped on death). Whether they apply beside čl. 96 and 98 st. 4 is open, so BIH-1783 stays a candidate.
- **Who decides appeals against decisions that impose no fine?** A panel. čl. 88 st. 2 sets the single judge (to 3.000 KM) and the panel of three (above) by the amount of
  the fine only. For the rest Glava XXIII Odjeljak 1 applies: ZKP čl. 318 (president of the appeals panel, sitting of the panel), 319, 320 and 325. No applied provision says how
  many judges: ZKP čl. 25 st. 3 (three) stands in Glava IV Odjeljak 1, and ZKP čl. 337 (appeals against decisions other than judgments) in Glava XXIII Odjeljak 3, and čl. 18 st. 2 lists
  neither. Three is the natural reading, since čl. 88 st. 2 knows no other panel, but no text says it. A gap at most in the number of judges, so no finding.

## Techniques

- **Thresholds.** `fbih-prekrsaji-50` (limitation, 3,000 KM and special fields) and `fbih-prekrsaji-88` (single judge or panel, 3,000 KM):
  no overlap and no gap; without the exception reading, čl. 50 tač. 3 overlaps with tač. 1 and 2, as expected.
- **The limits of čl. 22 against other acts** cannot be put in one schedule (a schedule takes one act); compared by query.
- **Definitions.** `definitions.py`: 11 definitions. Its one circle ("sud" is the "općinski sud …") names the kind of court, and is not circular.
