# MH-2837: finite cases and thresholds in the criminal procedure laws and the laws on the execution of sanctions

Acts: the four criminal procedure laws (ZKP: state 3/03–65/18, FBiH 35/03–74/20, RS 53/12–15/21, Brčko 33/13–16/20) and the four laws on the execution of sanctions (ZIKS: state 22/16, FBiH 44/98–39/24,
RS 63/18–29/26, Brčko 31/11). Record: `documentation/screening/mh-2837.json`. Earlier readings, not repeated: MH-96 (state, RS and Brčko ZKP, whole), MH-1298 (FBiH ZKP, whole), MH-1317 and MH-1336 (FBiH ZIKS),
MH-2623 (state, RS and Brčko ZIKS, whole).

How the rest was gone through: every paragraph with a number, a limit, a share or an exception clause ("osim ako", "izuzetno", "ako … nije drugačije") was listed from `articles.jsonl` and read; every pair of norms of one act with the same
addressee and nearly the same action but another value, or a ban beside a permission, was listed from `norms.jsonl` and read; `scripts/screening/category_screen.py`, `scripts/corpus/definitions.py` and `scripts/bulk/reading_leads.py` were run.

## Candidate

| Finding | Pair | Kind |
|---|---|---|
| BIH-4011 | State ZIKS čl. 162 st. 1 (eleven months of work: at least 18 working days of rest) vs st. 2 (sentence up to one year: a day for each month) | duty conflict, low |

FBiH ZIKS čl. 79 has one rule on the rest, RS ZIKS čl. 117 leaves its length to a rulebook, and the Brčko law has none: no twin.

## Schedules

| Schedule | Provision | Result |
|---|---|---|
| `bih-zkp-139`, `fbih-zkp-153`, `bd-zkp-139` | before the prosecutor within 24 hours, 72 for terrorism | st. 2 is the written exception; no overlap, no gap |
| `rs-zkp-204` | 24 hours, 48 where life imprisonment is possible, 72 for terrorism | raw overlap, dropped (below) |
| `bih-zkp-218`, `fbih-zkp-233`, `rs-zkp-226`, `bd-zkp-218` | inform the prosecutor at once (over five years) or within seven days (up to five) | no overlap, no gap |
| `fbih-ziks-143` | daily allowance up to 30 days, separate-living allowance over 30 | no overlap, no gap |
| `rs-zikps-37` | sent to another prison for six months without consent, twelve with it | no overlap, no gap |

**Dropped: RS ZKP čl. 204 st. 2.** An offence of terrorism that may carry life imprisonment (RS criminal code čl. 299 st. 3, 4) falls under both 48 and 72 hours. Both are latest times ("najkasnije") for one duty: the police who keep the shorter
keep both. BIH-3862 was rejected for the same reason.

The earlier schedules of these acts (`bih-zkp-137`, `fbih-zkp-151`, `rs-zkp-202`, `bd-zkp-137`, `state-ziks-150`, `state-ziks-174`, `fbih-ziks-23`, `fbih-ziks-32`, `fbih-ziks-90`, `rs-zikps-142`, `rs-zikps-188`) were searched again with them; nothing new.

## Criminal procedure laws: the rest, by hand

State numbers; the FBiH, RS and Brčko articles follow where they differ.

| Provisions | Reason |
|---|---|
| 24 (FBiH 25, Brčko 23), panel or single judge | the second sentence takes the complement of the first |
| 45, 46 (FBiH 59, 60; RS 53, 54), defence | mandatory from ten years; on request from three, only where the conditions of mandatory defence are missing |
| 84 (RS 149) witness immunity, 18 | the later sentence is special to the first |
| 117, 118 (FBiH 131, 132; RS 235, 236) special investigative actions | unsupported: several rules in one paragraph, lists of offences, "važni razlozi". Each action has one longest time |
| 126b, 126g, 132, 133, 220 | one rule or one limit each |
| 132 st. 1 (FBiH 146, RS 197) grounds of detention | permissions side by side: three years with a fear of repetition, ten years with exceptional circumstances. Both can hold; neither forbids |
| 135 (FBiH 149, RS 200) | further extensions, added to the first. Permissions that stack |
| 137 (FBiH 151, RS 202) | schedules of MH-96 and MH-1298 |
| 138 st. 1 (FBiH 152, RS 203) | may detain; must from five years (state): the special rule of one sentence |
| 225 st. 2, 4 (FBiH 240, RS 233), 226, 228 | new limits of six months, a year from ten years up; two upper limits at two stages. "Složen predmet" is an open term |
| 248, 251, 252 | a break of over eight days ends in a new start or goes on with consent: one sends to the other |
| 289, 315, 367 | longer time for "složeni predmeti": an open term, and the second sentence is the exception |
| 65, 81, 150, 211, 242, 245, 248, 249, 268 fines | one longest amount for each conduct |
| 17 / 210 (FBiH 18 / 225, RS 17 / 214); 48; 88; 109; 277; 294; FBiH 144a, 433; RS 285, 406; Brčko 412 | a rule with its exception in the text, or two acts that can both be done |
| RS 46b, 196 st. 8 / 203 st. 1, 200 st. 3 / 334 st. 4 | another decision or another body; čl. 334 st. 4 yields where the law says otherwise |
| single deadlines | the number is the outcome, not a condition |

## Laws on the execution of sanctions: the rest, by hand

| Provisions | Reason |
|---|---|
| State 96 st. 1, 2 (two, three hours in the open) | two minimums: the longer meets both |
| State 114 / 219 (isolation, ten and five days) | čl. 219 is the special rule for juvenile prison |
| State 145, FBiH 27, RS 78, Brčko 28 (postponement) | each ground has its own length; two grounds together give two permissions |
| State 169, FBiH 89, RS 141 (leave) | different privileges, added together |
| State 24, 27, 119, 139, 141, 146, 151, 159, 189, 193, 195, 204, 213, 218–220 | one limit each, or a written exception |
| State 106, RS 119 (pay); parts of a sentence | computed values: unsupported, read in MH-2623 |
| FBiH 24, 30, 64, 79, 89a, 99, 106, 107, 118, 137, 138, 209 | one rule, or several with the same outcome; "ostali" takes the complement |
| RS 19–22, 30, 35, 44, 54, 48, 49, 59 | different posts or breaches; čl. 59 st. 2 is the exception for higher posts |
| RS 25, 86, 92, 117 st. 1, 3 | different groups, or a stricter maximum inside the general one |
| RS 83 st. 5, 148 st. 3 | unsupported: "godinu dana" has no number the tool reads. By hand "do" and "preko" share no case |
| RS 140 st. 6–10 / 142 | the bans of čl. 140 except whole groups of prisoners; čl. 142 sets the time for the others (MH-2623) |
| RS 144, 149, 152, 158, 173, 174, 191, 201 | one outcome or another matter |
| FBiH 226–229, RS 233–235 fines | one range for each list of breaches |
| Brčko 25, 28, 29, 40, 43, 46, 49 | single limits and times; nothing to put in a grid |

## Exception clauses and categories

All exception clauses of the eight laws were read. Each is an exception written into its own rule, or a reference "ako ovim zakonom nije drugačije određeno" that gives way. The category screen gives no pair of sets but RS ZIKS čl. 30b st. 1, 2, the members of two
different commissions.

## The readings of the whole laws

Dead rules, impossible duties, gaps, definitions and temporal scope had been read for every article, but the records did not say `whole_act`. The transitional rules of the four ZKPs and of the FBiH ZIKS were read again for the dates:

- State čl. 448–451, FBiH 450–459, RS 422–430, Brčko 429–433: pending cases and running deadlines each have one rule; the rest have their own exceptions. Regulations due in 90 days, 30 days (FBiH čl. 144e st. 7) or six months (RS čl. 427) are duties that could be met.
- FBiH ZIKS čl. 230–239: one-time steps; what is late is a fact and not a defect of the norm.
- Definitions: 144 in the eight laws. No term is defined twice in one law. "Osuđeni" and, in RS, "ovlašćeno službeno lice" are defined both in the procedure law and in the execution law, each for its own law. The 20 circles are names that
  repeat themselves, a word inside its own description (original / kopija, istraga / ovlaštena službena osoba) or a short name.
