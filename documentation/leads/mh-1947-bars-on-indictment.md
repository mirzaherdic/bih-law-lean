# Bars because of an indictment, and the civil service law čl. 59, against the FBiH ZKP čl. 19 (MH-1947)

Follow-up of `mh-1592-suspension-on-indictment.md` (suspensions and removals; the three-step rule is there). The listed articles were read whole.

## The question, decided once: is a bar a 'ograničenje određenih prava'? Yes

ZKP čl. 19: a limitation of certain rights prescribed as a consequence of criminal proceedings begins with the confirmation of the indictment; for
offences punishable by up to five years or a fine, only on the day of the convicting judgment. Not being eligible because of the proceedings falls under it:

- Čl. 19 names no kind of right and leaves the prescribing to other acts ('kad je propisano').
- The Krivični zakon (KZ) čl. 118 st. 2 lists as consequences of a conviction the ban on performing functions, on acquiring an occupation or promotion, and on
  acquiring permits. The same bar tied to the proceedings is the same limitation at an earlier time. BIH-1796 and BIH-1798 (certified) read bars on convicted persons so.
- ZKP čl. 2 st. 2: before a final judgment rights may be limited only under the conditions of that law.

The other reading (only rights a person already has, or a condition of the post outside čl. 19) stays as doubt (1) in every finding. If a certifying session takes it, all
bars BIH-3299 to 3311 fall together, except the dismissal in KS čl. 109 st. 14 (BIH-3301). A refusal on another ground honours both laws, so each witness meets every other condition.

**Decision of MH-2333 (batch 1): yes, confirmed.** BIH-3299, 3300, 3301, 3310 and 3311 proved once on it; batch 2 (BIH-3302 to 3309) takes the same reading. The added ground: KZ čl. 121 st. 1
says that convicted persons 'mogu sticati sva prava, osim onih koja su im **ograničena** … nastupanjem pravne posljedice osude', so in the language of the code a right still to be acquired can be
'ograničeno'. The shared parts are in `BihLaw/Findings/Bih3299.lean` (`Reading`), with the two other readings as controls, which differ:

- **Only rights already held** (`heldRight`): the bars on candidates and applicants fall. What stays: the dismissal in KS čl. 109 st. 14, and the **withdrawal** of an approval or weapon already held on
  the same condition, which MH-1947 had not compared: KS weapons law čl. 28 st. 1 and čl. 51 st. 1 (now in BIH-3310), ŽZH čl. 54 st. 1 (now in BIH-3311). Look for such provisions in the other weapons laws (MH-2336).
- **Outside čl. 19** (`outside`, a condition of the post or permit, or a law čl. 19 does not reach): everything falls, the withdrawals and the dismissal too.

**Batch 2 (MH-2334)**: BIH-3302 to 3309 proved once on the same reading; shared parts in `BihLaw/Findings/Bih3302.lean` (heads of the police) and `Bih3306.lean` (entry). All eight bar candidates only, so
they fall on both other readings. They are worded as conditions ('mora ispunjavati sljedeće uvjete'), which makes the reading 'outside' somewhat easier than for the schools. The acts also remove a
head of the police in office on the same ground: K10 čl. 46 st. 1 tač. g (with čl. 37 tač. f), USK čl. 51 tač. f, KS čl. 48 tač. f. Not claimed: the board only proposes it and the Government decides (K10
čl. 46 st. 4; it may refuse, USK čl. 52 st. 2, KS čl. 49 st. 2), as MH-1592 held for USK and KS.

**Cross-check of batch 1 (MH-2421)**: what a bar names decides the result, as for the suspensions (BIH-2682, 2687).

- **It names a stage itself** ('potvrđena optužnica', 'vodi se istraga'): it sets the day against čl. 19, so the conflict stands. BIH-3299, 3301 and 3310 certified; BIH-3300 certified for tač. b only.
- **It names only 'pokrenut … postupak' and no day**: čl. 19 can be read as giving the first day, and then nothing collides (`no_collision_if_zkp_sets_the_day` in `Bih3311CrossCheck.lean`). BIH-3311 stays a
  candidate; tač. c (čl. 98) and d (čl. 141) of the ZDK school laws are taken out of BIH-3300. Weigh this for every other bar in these words.

**Cross-check of the entry into the police (MH-2430)**: BIH-3306 to 3309 stay candidates for the reason of BIH-3311. All four conditions say only that proceedings are not 'pokrenut' and name no day. Both modules
prove the literal collision; the second also proves that nothing collides if čl. 19 gives the first day (`not_genuine_if_timing_rule` in `Bih3306CrossCheck.lean` to `Bih3309CrossCheck.lean`).

**Cross-check of the heads of the police (MH-2429)**: BIH-3302 to 3305 certified. Tač. f names the confirmed indictment. Its words 'sukladno zakonima o kaznenom postupku' say how the indictment is confirmed and
are not read as taking over the moment of čl. 19 (control `no_conflict_if_timing_imported` in each cross-check module).

## Candidates

| Id | Order | Provision | Who |
|---|---|---|---|
| BIH-3299 | USK | Zakon o osnovnom odgoju i obrazovanju čl. 138 st. 12 tač. c, Zakon o srednjem obrazovanju čl. 145 st. 12 tač. c | head, acting head of a school |
| BIH-3300 | ZDK | Zakon o osnovnoj školi čl. 98 st. 10 tač. b, Zakon o srednjoj školi čl. 141 st. 12 tač. b (c and d taken out, MH-2421) | head, acting head of a school |
| BIH-3301 | KS | Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi čl. 109 st. 10, 14 | head, assistant head; a head in office is dismissed |
| BIH-3302 | K10 | Zakon o unutarnjim poslovima čl. 37 tač. f | police commissioner |
| BIH-3303 | Posavina | Zakon o unutarnjim poslovima čl. 36 tač. f | police director |
| BIH-3304 | USK | Zakon o unutrašnjim poslovima čl. 38 tač. f | police director |
| BIH-3305 | KS | Zakon o unutrašnjim poslovima čl. 35 tač. f | police commissioner |
| BIH-3306 | K10 | Zakon o policijskim službenicima čl. 58 st. 1 tač. e | entry into the police |
| BIH-3307 | BPK | Zakon o policijskim službenicima čl. 54 st. 1 tač. g | entry into the police |
| BIH-3308 | KS | Zakon o policijskim službenicima čl. 52 st. 1 tač. f | police cadet |
| BIH-3309 | ŽZH | Zakon o policijskim službenicima čl. 46 tač. f | entry into the police |
| BIH-3310 | KS | Zakon o nabavljanju, držanju i nošenju oružja i municije čl. 11 st. 4 tač. d | weapon approval, violent offence |
| BIH-3311 | ŽZH | Zakon o oružju i streljivu čl. 12 st. 1 tač. b | weapon approval, listed offences |
| BIH-3312 | FBiH | Zakon o državnoj službi čl. 59 st. 1 tač. a | civil servant, offence in office (`law_vs_law`) |
| BIH-3313 | SBK | the same, taken over by 7/11 čl. 1, 2 | civil servant of canton or municipality |
| BIH-3314 | ZDK | the same, taken over by 3/12 čl. 1 | civil servant of canton or municipality |
| BIH-3315 | HNK | the same, applied by the decree 1/12 čl. 1 | civil servant; depends on BIH-1392 |

## The federal suspensions MH-1298 dropped as 'special and later'

| Law | Published, in force | Against the ZKP (35/03 of 28. 7. 2003, in force 1. 8. 2003, čl. 459) |
|---|---|---|
| Zakon o državnoj službi čl. 59 | 29/03 of 30. 6. 2003, in force 1. 7. 2003 (čl. 77, 67 st. 1) | **earlier** special law against a later general one: not settled, BIH-3312 |
| Zakon o policijskim službenicima čl. 114 | 27/05 of 4. 5. 2005, in force 5. 5. 2005 (čl. 137); changed by 70/08 | later and special: stays dropped |
| Zakon o namještenicima čl. 65 | 49/05 | later and special: stays dropped |

None of the amendments touched čl. 58 or 59 of the civil service law, or čl. 19 of the ZKP (edit lists in `scripts/corpus/amendments/`).

**Batch 3 (MH-2335)**: BIH-3312 to 3315 proved, on the reading of BIH-2146; the shared norms are in `BihLaw/Findings/Bih3312.lean`. Weakest points: in BIH-3312 *specialis* helps the
civil service law only if the times of čl. 19 are what it orders ('nastupaju') and not a condition of its application, otherwise the later ZKP settles the pair (proved as a control);
the power of čl. 59 st. 2 is read as depending on the proceedings, as its opening words say; BIH-3315 stands or falls with the decree (BIH-1392).

**Cross-check of batch 3 (MH-2420)**: BIH-3313 and 3314 certified. BIH-3312 stays a candidate: if the second sentence of čl. 19 ('Ako se radi o …') is a rule of its own, or its times are conditions, the
later ZKP settles the pair, and the text does not decide between the readings. BIH-3315 stays a candidate until BIH-1392 (may a decree apply the law?) is answered; both its modules prove the conflict if it may.

## Dropped

- **Parts of the listed provisions**: KS weapons law čl. 11 st. 4 tač. d for offences punishable by five years or more (the laws meet only at a maximum of exactly
  five years, or during an investigation); ŽZH čl. 12 for listed offences punishable by more than five years once the indictment is confirmed. Said in the findings.
- **Discretionary suspension**, čl. 59 st. 2 ('može'), and suspension in detention, čl. 59 st. 1 tač. b: as in MH-1592.
- The second (repealed) KS police officials law in `corpus/`, 25/06, is an excerpt on pay and has no čl. 52.

## Finite cases and thresholds

**Unsupported**, for the reason given in MH-1592: each pair joins acts of two legal orders, and a schedule takes one. BIH-3312 joins two acts of one order, and a
schedule takes one act. Compared by hand.

## Located by the word search, not compared (done in MH-2336: `mh-2336-bars-on-indictment.md`)

Bars of the same kind that the issue does not list. The question above answers their common point; each article still has to be read whole.

| Canton | Provisions |
|---|---|
| USK | civil service čl. 35, 76; osnovni čl. 110; predškolski čl. 13, 23, 42; police officials čl. 46, 125; internal affairs čl. 30; weapons čl. 9 |
| ZDK | police officials čl. 46, 75; weapons čl. 8 |
| KS | internal affairs čl. 27, 64; police officials čl. 121 |
| K10 | civil service čl. 35, 89; internal affairs čl. 29, 59; police officials čl. 86; weapons čl. 9 |
| Posavina | civil service čl. 28, 64; internal affairs čl. 28, 57; police officials čl. 57, 84; weapons čl. 11 |
| BPK | osnovni čl. 89; srednji čl. 136; internal affairs čl. 26, 35; police officials čl. 86; weapons čl. 10 |
| HNK | police officials čl. 46, 47, 75, 127; weapons čl. 10 |
| SBK | police officials čl. 46, 75; weapons čl. 11, 46 st. 3 (temporary taking of weapons); fire protection čl. 105 |
| TK | civil service čl. 38; osnovni čl. 75a; srednji čl. 94a; internal affairs čl. 25, 33; police officials čl. 52, 53, 81; weapons čl. 10 |
| ŽZH | civil service čl. 28; osnovna škola čl. 74; srednja škola čl. 83; police officials čl. 75 |
| FBiH | notaries čl. 124 (a removal); attorneys čl. 47; police officials čl. 46, 75; internal affairs čl. 49, 54; citizenship čl. 8, 20; personal name čl. 14, 16; accounting and audit čl. 58, 62, 120; Banking Agency čl. 18, 28; banks čl. 51; securities market čl. 107; foreign exchange čl. 39; foster care čl. 18; fire protection čl. 105; nature protection čl. 158a; benefits in the laws on civilian war victims čl. 13 and on persons with disabilities čl. 22. A law later than 1. 8. 2003 is later and special (settled); one from before is not |
