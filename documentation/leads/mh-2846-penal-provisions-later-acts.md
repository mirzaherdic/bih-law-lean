# MH-2846: penal provisions of acts ingested since the misdemeanour searches, against the four misdemeanour laws

The laws compared with ("ZP"): state (41/07 to 65/20), FBiH (63/14, 19/25), RS (63/14 to 90/23), Brčko (24/07 to 6/22). One line per act is in the two lists:
`mh-2846-act-list--state-entities-brcko.md` and `mh-2846-act-list--cantons.md`. The acts were searched by query and the article of each hit was read; **the acts were not read whole**.

## How the list was made

- Baselines are the merge commits of the three earlier searches: MH-988 `1f7e27722` (Federation and cantons), MH-1478 `5eb541553` (state), MH-102 `d745fb8ef` (RS, Brčko). An act is new when its `norms.jsonl` was not there.
- 614 acts are new. 182 of them have a norm on a fine or an amount with a penalty; with two acts whose fine norms grew since MH-102 (RS social protection, Brčko mental disorders) the list has 184. The other 432 have no fine in `norms.jsonl`;
  they were searched only for proof of (non-)punishment, fines left to other rules, prison in days and deprivation of liberty (below).
- The state election and data protection laws also grew; MH-1478 had read their fines by text search (later and special: settled).
- A later record naming both the act and its ZP was found only for the criminal code, the citizenship law, the criminal procedure law and the customs misdemeanours law (MH-1298, 1305, 2084, 2226). The public order, assembly and weapons laws were
  compared on bans and minimum fines by their own searches; those findings are named in the lists and not added again.
- The list stands at `f192632ea` (2. 1. 2027). Thirteen acts got norms on `main` while this issue ran; three have fines, read for the limits, bans and offenders: Brčko foreign exchange (23/16) čl. 56 to 63, Brčko payment transactions
  (5/01, 23/16) čl. 36g, 36h and ZHK scientific research (7/98) čl. 45 (in DEM, one to one with the KM). All are within the limits; the mandatory seizure of Brčko foreign exchange čl. 63 is later than 24/07 and special: settled. Acts ingested after that are not covered.

## What was asked of every act

1. Lowest and highest fine by offender (state čl. 19, FBiH čl. 22, RS čl. 43, Brčko čl. 12): 1.325 clauses in 169 acts; the other 15 have only criminal, procedural, disciplinary or dinar fines.
2. Protective measures: kind, length, 'može' or 'će se'. 3. Limitation periods. 4. Bodies as offenders. 5. Fines on the spot. 6. Request to the court or misdemeanour order.
7. Proof of (non-)punishment asked of a citizen (RS). 8. A rule that leaves misdemeanours or fines to a body. 9. Prison and deprivation of liberty.

Dates decide as in `docs/method/conflicts--fines-and-penalties.md`: a cantonal law outside the limits is a finding whatever its date; a federal law earlier than 63/14 is settled by čl. 113; a later one is not; in the state and RS a later special law is settled.

## Candidates added (13)

| Id | Provisions | Kind |
|---|---|---|
| BIH-4121 | ZDK archives law čl. 52, 53, 54: legal person from 400, 300, 250 KM vs FBiH ZP čl. 22 st. 4 (500 KM) | permission_conflict |
| BIH-4122 | USK archives law čl. 48 st. 2: archive and public creator of records from 100 KM vs čl. 22 st. 4 | permission_conflict |
| BIH-4123 | ZDK archives law čl. 52, 53 with čl. 2: municipal services and the canton's bodies are fined as holders vs čl. 10 | duty_conflict |
| BIH-4124 | USK archives law čl. 48 st. 1 with čl. 5: the same | duty_conflict |
| BIH-4125 | KS archives law čl. 50 st. 1 with čl. 2, 14: the same | duty_conflict |
| BIH-4126 | ZHK archives law čl. 44 st. 1 with čl. 2: the same | duty_conflict |
| BIH-4127 | USK supplementary rights of veterans čl. 57 st. 1, 2: canton, city and municipality are fined by name vs čl. 10 | duty_conflict |
| BIH-4128 | TK supplementary rights of veterans čl. 63 st. 1: administrative bodies are fined vs čl. 10, čl. 2 st. 6 | duty_conflict |
| BIH-4129 | FBiH parent caregivers čl. 28 st. 1: 'nadležni prvostepeni organ' is fined vs čl. 10 (twin of BIH-2507) | duty_conflict |
| BIH-4130 | FBiH parent caregivers čl. 27 st. 1: the inspector must file a request vs čl. 53 st. 2 (twin of BIH-2506) | duty_conflict |
| BIH-4131 | FBiH social protection institutions čl. 82 st. 1: the same | duty_conflict |
| BIH-4132 | Kanton 10 social care čl. 205: the inspector has the right and duty to file a request vs čl. 53 st. 2 | duty_conflict |
| BIH-4133 | Posavina social protection čl. 152 st. 1 tač. 2: the same | duty_conflict |

Certify batches: MH-3660 (4121, 4122, 4127 to 4129), MH-3661 (4123 to 4126), MH-3662 (4130 to 4133).

Both leads of the issue are answered: ZDK archives is BIH-4121; the state foreigners law čl. 135 st. 5 (300 KM, 88/15) is later than 36/14 and special, so settled, as MH-1478 found.
**BIH-3874** (RS limitation, čl. 99) lacked a real case. The RS public order law has it: čl. 11, 12, 16, 23, 24 and 26 set a fine of up to 900 to 1.600 KM or prison of up to 30 to 60 days. Its explanation now says so.

## Read and dropped

- **Federal laws earlier than 63/14, settled by čl. 113**: mandatory bans or a ban of up to one year for a legal person (catering 32/09 čl. 70; infectious diseases 29/05 čl. 67, 68; freshwater fishing čl. 55; veterinary 46/00 čl. 146); mandatory seizure
  (foreign exchange čl. 65, hunting čl. 86); collection on the spot (veterinary čl. 147); duty to file a request (health records 37/12 čl. 69; nature protection čl. 221 st. 2, not touched by 10/25); 20 KM (execution of sanctions čl. 229); 'institucija' as offender (war honours čl. 19).
- **State and RS laws later than the limit and special, settled**: strike in the institutions (41/16) čl. 25, organiser of a strike from 250 KM; restrictions on terrorist assets (31/26) čl. 37, 38, above the limits; RS public order (11/15) čl. 32 st. 2, mandatory ban on a repeat offender;
  RS family violence čl. 42 st. 4, which fines the 'subjekti zaštite' (police, prosecution and court among them, čl. 9), though čl. 21 st. 2 of the RS ZP says state bodies cannot be liable: the article has its present content since 84/19 (`meta.json`); RS cultural property (38/22) čl. 93 st. 1, the same for the Institute;
  RS hunting (63/24) čl. 79, request filed by the user of the hunting ground.
- **'Ministarstvo podnosi zahtjev … u skladu sa zakonom'** (TK social protection čl. 68 st. 2, USK čl. 83 st. 2): the clause itself refers to the law, which is the ZP with its order and its request. Nothing collides.
- **Responsible person only**: the archive laws of the Federation, BPK, HNK, K10, Posavina and SBK, and the heads of bodies in the fire, noise, cadastre, veterans' and salary laws. Čl. 10 exempts the units, not that person. 'Druga institucija' (fire laws of the Federation čl. 167 and SBK čl. 156) is not in čl. 10.
  TK archives čl. 67 names the 'pravno lice imalac' without saying that it includes the municipality: no more than BIH-2823, and here no duty is addressed to municipalities by name.
- **KS assets of office holders, 18/19 version**: čl. 21 set 10.000 to 20.000 KM for an official, a natural person (limit 10.000). 12/22 replaced it (1.000 to 3.000) from 1. 4. 2022. The folder is kept for older conduct only; no candidate on a text that no longer applies to new conduct.
- **Amounts that are printing errors**: Kanton 10 public order čl. 11 st. 2 ('1.000,000') and 13 st. 2 ('1.000.000 do 2.000.00'), FBiH environment čl. 143 st. 3. Mechanical, not findings.
- **Kanton 10 social care čl. 231 st. 2**: the responsible person is fined '1.000,00 do 10.000,00 kuna', while st. 1 and čl. 232 use KM; an error left from the model text. 6/23 did not correct it. The ZP sets its limits in KM and names no exchange rate, so the amounts cannot be compared with čl. 22; mechanical, left to the act's own search.
- **'Zaštitna mjera oduzimanja imovinske koristi'** (Kanton 10 čl. 231 st. 3, Posavina čl. 161 st. 3): a name for what the ZP orders anyway; čl. 28 st. 3 lets laws add measures.
- **Bans of up to six months with 'može'** (HNK catering čl. 70, FBiH foreign exchange and contributions, RS pharmacy and nature, Brčko public order čl. 39): within the limits.
- **Not misdemeanours**: disciplinary fines of the bar and the notaries; the court's procedural fines in the asset confiscation laws (FBiH and Brčko čl. 13) and in the procedure, enforcement and bankruptcy laws.
- **Limitation**: no act sets its own period for a misdemeanour except the state customs law (čl. 40, MH-2226). Profit tax čl. 56 is on collection.
- **Proof of (non-)punishment**: two RS rulebooks on schools ask for it; the school obtains it ex officio, or it concerns criminal convictions. No act asks a citizen for the proof the RS ZP regulates.
- **Power to lay down misdemeanours**: no bylaw on the list lays down a fine except two decrees of the Government of the Federation, which čl. 12 st. 1 allows and whose amounts keep to čl. 22 st. 7. The public order laws tell municipalities to align their decisions, which they may make (čl. 12 st. 1). FBiH waters
  čl. 66 st. 4 lets the decision on a protection zone set 'kazne', also where a body named by the canton or a municipal administrative body adopts it (čl. 68 st. 3, čl. 71 st. 4), which čl. 12 st. 1 and 4 of the ZP do not allow; 70/06 is earlier than 63/14: settled.
- **Deprivation of liberty**: TK public order čl. 3 st. 2 lets the police bring offenders before the duty judge; the ZP lets the police deprive a suspect of liberty and bring them before the court within 12 hours (čl. 17).

- **Veterans' supplementary rights in the other cantons** read for comparison: HNK čl. 50 and ŽZH čl. 53 name only the 'pravno lice'; Posavina, SBK and ZDK lay down no fine. The BPK law (čl. 76) has no `norms.jsonl`, so it is outside this list: it fines the responsible person 'od 20.000,00 KM' without an upper amount; for its own search.

## Method

- The query knows the offender from the sentence, not only from `addressee`. Terms of a special law ('imalac', 'stvaralac', 'nadležni organ') still escape it: the archive laws of KS and ZHK came out only when all archive laws were read side by side. When one law of a family gives a finding, read the same article in its sisters.
- Amounts are read from `articles.jsonl`; the fine key in `norms.jsonl` is a label per act and was used only to make the list.
