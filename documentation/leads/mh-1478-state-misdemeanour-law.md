# MH-1478: the state Zakon o prekršajima within itself, and state fines, protective measures and limitation periods against it

Act read whole: state Zakon o prekršajima (41/07, 18/12, 36/14, 81/15, 65/20; "ZP"), čl. 1–49 with 15a–15d. Compared with it: every fine in the `norms.jsonl` of the acts in
`corpus/state/` (`fine_*` keys; 26 acts besides the ZP), and, by text search in the `articles.jsonl` of every state act, every fine without such a key, protective measure,
limitation period, and proof of (non-)punishment. Each hit was read in its article; the other acts were not read whole.

## Dates that decide priority

- **čl. 19 st. 2 (lowest fines) dates from 36/14**, in force 20. 5. 2014. Under 41/07 the lowest fine was 30 KM for a natural *and* a responsible person and **200 KM for a legal person** (now 30, 50 and 500).
  A state law older than 20. 5. 2014 that fines a legal person from 200 to 499 KM was within the limits and no longer is.
- čl. 19 st. 3 to 6, čl. 20 and čl. 22 are as in 41/07 (compared with the Ministry's copy, `meta.json`). čl. 15a–15d were inserted by 36/14; čl. 28 st. 4 and čl. 30 st. 2 (half of the fine) come from 81/15.
- **Earlier special law against the later general ZP**: not settled by any rule, so a candidate. **Later special law**: both rules point to it, so settled; dropped below. The ZP has no clause like FBiH čl. 113 st. 2.

## Candidates added (13)

| Id | Provisions | Kind |
|---|---|---|
| BIH-2396 | Fine for the responsible person of a legal person under the state veterinary law: up to 43.000 KM (Zakon o veterinarstvu u BiH čl. 93 st. 2) vs at most 20.000 KM may be prescribed for a responsible person (state Zakon o prekršajima čl. 19 st. 3) | permission_conflict |
| BIH-2397 | Fine for the responsible person of a legal person under the state plant health law: up to 40.000 KM (Zakon o zaštiti zdravlja bilja čl. 84 st. 2) vs at most 20.000 KM may be prescribed for a responsible person (state Zakon o prekršajima čl. 19 st. 3) | permission_conflict |
| BIH-2398 | Fine for an individual carrying on an independent business under the state law on plant protection products: up to 50.000 KM (Zakon o fitofarmaceutskim sredstvima BiH čl. 60 st. 2) vs at most 20.000 KM may be prescribed by law for that person (state Zakon o prekršajima čl. 19 st. 5) | permission_conflict |
| BIH-2399 | Lowest fine for a legal person under the state animal welfare law: 200 KM (Zakon o zaštiti i dobrobiti životinja čl. 42 st. 1), and 30 KM for a legal person that keeps an animal (čl. 41) vs no less than 500 KM may be prescribed for a legal person (state Zakon o prekršajima čl. 19 st. 2, as replaced by 36/14) | permission_conflict |
| BIH-2400 | Lowest fine for a concessionaire under the state concessions law: 300 and 400 KM (Zakon o koncesijama BiH čl. 33 st. 3 and 4) vs no less than 500 KM may be prescribed for a legal person (state Zakon o prekršajima čl. 19 st. 2, as replaced by 36/14) | permission_conflict |
| BIH-2401 | Fine for a taxable person who is a natural person, laid down by the VAT rulebook: 1.000 to 10.000 KM (Pravilnik o primjeni Zakona o PDV čl. 132 st. 1) vs at most 3.000 KM for a natural person (Zakon o PDV čl. 70 st. 3) and 6.000 KM for an independent business by a regulation other than a law (state Zakon o prekršajima čl. 19 st. 5) | permission_conflict |
| BIH-2402 | Fines laid down by rulebooks of the Indirect Taxation Authority: allowed (Zakon o PDV čl. 70 st. 3) vs misdemeanours are laid down by laws of BiH and decisions of the Council of Ministers (state Zakon o prekršajima čl. 4) | permission_conflict |
| BIH-2403 | Employer that is an institution of BiH: fined 800 to 3.000 KM for a misdemeanour (Zakon o radu u institucijama BiH čl. 102 st. 1) vs Bosnia and Herzegovina cannot be liable for a misdemeanour (state Zakon o prekršajima čl. 15d st. 1) | duty_conflict |
| BIH-2404 | Competent institution of BiH that does not carry out a judgment or does not send the file to the Court: fined 1.500 to 5.000 KM for a misdemeanour (Zakon o upravnim sporovima BiH čl. 83 st. 1) vs Bosnia and Herzegovina cannot be liable for a misdemeanour (state Zakon o prekršajima čl. 15d st. 1) | duty_conflict |
| BIH-2405 | On-the-spot fine under the state veterinary law: the inspector collects the whole amount at once (Zakon o veterinarstvu u BiH čl. 94 st. 1, čl. 96) vs eight days to pay half of it or to ask for a court decision (state Zakon o prekršajima čl. 30 st. 2, čl. 32 st. 2) | permission_conflict |
| BIH-2406 | On-the-spot fine under the state law on plant protection products: collected at once in full (Zakon o fitofarmaceutskim sredstvima BiH čl. 61) vs eight days to pay half of it or to ask for a court decision (state Zakon o prekršajima čl. 30 st. 2, čl. 32 st. 2) | permission_conflict |
| BIH-2407 | Veterinary offence for which the lowest fine is enough: the inspector starts the proceedings with the competent court (Zakon o veterinarstvu u BiH čl. 93 st. 4) vs a request to the court is allowed only where a misdemeanour order cannot be issued (state Zakon o prekršajima čl. 26 st. 2) | duty_conflict |
| BIH-2408 | Concessions Commission fines the concessionaire's responsible persons 1.000 to 10.000 KM itself (Zakon o koncesijama BiH čl. 33 st. 1) vs an authorised body may impose only a fixed, calculated or minimum fine, by misdemeanour order (state Zakon o prekršajima čl. 27 st. 2) | permission_conflict |

BIH-2401 to 2404 were settled in MH-1811: 2401, 2402 and 2404 proved, 2403 rejected (the labour law's own clause). 100/08 is now on uino.gov.ba and leaves čl. 70 of the VAT law alone.

## Read and dropped: other acts

- **Later and special, settled** (outside the limits, but adopted after the limit): Zakon o strancima 88/15 (legal persons from 100 KM, čl. 133 st. 2; from 300 KM, čl. 135 st. 5);
  personal data 12/25 čl. 113 (up to 40.000.000 KM; responsible person up to 70.000 KM; limitation of five years, st. 9; st. 11 applies the ZP to the procedure and keeps the amounts to itself);
  election law čl. 19.9 (an independent candidate is a "politički subjekt", up to 30.000 KM; a candidate up to 15.000 KM; čl. 19.9 has its wording from 24/24, `meta.json`).
- **Within the limits:** civil service, border control, procurement, personal number, identity card, travel documents, medicines, labour (amounts), road traffic, residence, freedom of information, money laundering, administrative
  procedure and disputes (amounts), judicial council, classified information.
- **Institutions as offenders (čl. 15d):** the ZUP (čl. 289–291) fines "institucija koja ima javna ovlaštenja" and in the "organ uprave" only the responsible person, so it keeps to čl. 15d. The procurement law (39/14, in force
  27. 5. 2014) fines the contracting authority, also a ministry (čl. 4, 116), but is later than 36/14 and special: settled.
- **Not misdemeanours:** fines of the Commission on conflicts of interest (18/24 čl. 35), of the Central Election Commission (čl. 6.7), procedural fines of the ZUP (up to 50 KM), disciplinary fines.
- **Regulatory Agency for Communications** (31/03 čl. 46 st. 3 tač. d: up to 150.000 KM, repeated 300.000 KM, any offender): whether these are misdemeanours at all has to be decided first. MH-1660 compares čl. 46 with the ZP.
- **Residence law čl. 31** (30 to 300 KM also for the "organ starateljstva"): below 500 KM if that body is a legal person, which entity law decides; not settled here, no candidate.
- **Protective measures:** none is laid down by a bylaw (the bylaws only record them). Laws add kinds (seizure of a passport, permanent seizure of a vehicle), as čl. 20 st. 3 allows. Mandatory measures (veterinary čl. 97, road traffic čl. 234a)
  and lengths meet no rule: unlike the FBiH law, the ZP limits neither.
- **Limitation, concessions law čl. 33 st. 6** (one year, though the fine exceeds 3.000 KM): shorter than čl. 22 st. 1 tač. b. Both only forbid prosecution after a time; not prosecuting after one year honours both.
- **On-the-spot fines:** plant health čl. 85 and plant protection products čl. 63 fix the fine on the spot and do not order immediate payment: compatible with a misdemeanour order.

## Read and dropped: within the law

| Pair | Reason |
|---|---|
| čl. 37 st. 4 vs 38 st. 1 (an unpaid fine is not deleted; deleted *ex lege* after two years) | st. 4 is an exception to čl. 38, the only rule on deletion: read otherwise it would never have effect |
| čl. 31 st. 1 vs st. 3 (order left on a vehicle becomes final ten days after the notice) | st. 3 is the special rule for that delivery |
| čl. 31 st. 1 vs 33 (no payment: acceptance, or a request for a court decision) | čl. 33 is special for persons without residence in BiH |
| čl. 19 st. 3 vs 5, st. 3 vs 6 | st. 5 (independent business) and 6 (taxes and customs) are special |
| čl. 28 st. 1 tač. l vs 30 st. 2 (whole fine or half) | half within eight days frees from the rest; the instruction names the time limit only |
| čl. 28 st. 1 tač. e (date of delivery in the order) | can be met by personal delivery, as decided for the FBiH law (BIH-1781) |
| čl. 40 st. 2 (deleted after five years) vs 37 st. 4 | two registers; čl. 37 follows the debt |
| čl. 43 st. 2 vs 6 (fine extinguished by detention or work) | detention does not pay the fine, community work does: different cases |
| čl. 8 st. 1 vs čl. 26–43 (entity law or this law on procedure) | the ZP's own rules are special (čl. 1); entity law fills the rest |
| čl. 24 (public announcement of the decision) vs 20 st. 2 | st. 3 lets other laws add the measure; no state act read here does, which is a fact and not a dead rule |
| čl. 37 st. 2 (čl. 31), st. 4 (čl. 39) | wrong references, mechanical |

## Outside this search

State acts without extracted norms, five laws on indirect taxes: excise, VAT, indirect tax procedure, enforced collection of indirect taxes, the indirect taxation system. Seen while searching, for the follow-up issue:

- **Indirect tax procedure čl. 113 st. 1**: liability for indirect tax misdemeanours ends after **five years**; ZP čl. 22 st. 2 lets a law go to **three** at most. The procedure law is earlier (89/05).
- Excise law čl. 41 st. 2: 300 KM for a legal person (limit 500 KM). VAT law čl. 67: 300 KM, or 100 KM at least, for any taxable person; st. 2 the same fine for the authorised person of a legal person.
- The customs misdemeanour laws (88/05, 28/22) are not in `corpus/`.

VAT law čl. 12 and 70 were read for the two candidates on the VAT rulebook.

## Techniques

- **Thresholds and cases:** schedule `state-prekrsaji-22` (čl. 22 st. 1, 3.000 KM): no overlap, no gap. The limits of čl. 19 bind other acts and cannot go into one schedule; compared by query.
- **Definitions:** `definitions.py`: 9 definitions, no pair of one term; the one circle is the word "sud" inside its own definition ("prvostepeni i drugostepeni sud"), a kind of court, not circular.
- **Gap:** čl. 22 gives every fine a period; čl. 34 covers every case without an order. No length is given for the limitation of enforcing a fine, but unlike the FBiH law (BIH-1782) no provision relies on one, and čl. 40 st. 2 deletes the debt after five years.
