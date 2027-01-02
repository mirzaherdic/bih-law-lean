# MH-2838: finite cases and thresholds in the criminal codes and the FBiH law on children in criminal proceedings

Acts: the four criminal codes (state 3/03–47/23, FBiH 36/03–58/25, RS 64/17–78/26, Brčko 19/20–14/24; below S, F, R, B) and the FBiH law on the protection of children and juveniles in criminal proceedings (7/14, 74/20; below J).
Record: `documentation/screening/mh-2838.json`. Earlier whole readings, not repeated: MH-2345 (S), MH-1305, 1306, 1594, 1311, 1312, 1313 (F), MH-2341 (R), MH-2347 (B), MH-1301 (J).

How the rest was gone through: every paragraph with a number, an amount, an age or an exception clause was listed from `articles.jsonl` and read; every pair of norms of one act with the same addressee and nearly the same action but another value, or a ban
beside a permission, was listed from `norms.jsonl` and read (242 pairs, offences left out); `scripts/bulk/category_screen.py`, `scripts/bulk/reading_leads.py --text` and `scripts/corpus/definitions.py` were run on the five acts.

## Candidates

| Finding | Pair | Kind |
|---|---|---|
| BIH-4159 | S čl. 100 st. 3 (an adult may get juvenile imprisonment for an offence as an older minor) vs st. 2 (an adult under 21 at the trial: only an institutional educational measure) | permission conflict, low |
| BIH-4166 | J čl. 69 st. 1 (an adult under 23 at the trial who acted as a minor may get an educational measure) vs čl. 68 (who has turned 21 is not tried for an offence as a younger minor) | permission conflict, low |
| BIH-4167 | the same two articles of the Brčko law on children in criminal proceedings (44/11), the twin of J | permission conflict, low |

All three were rejected in MH-3667: S čl. 100 st. 2 continues st. 1 (younger minors), and čl. 68 is a condition of the trial čl. 69 presupposes (čl. 10 st. 2 of J and of the Brčko law).

The RS law on children in criminal proceedings has 'stariji maloljetnik' in čl. 69 st. 1: no overlap. The Brčko law is not one of the acts of this issue; only its čl. 2, 3, 30, 31, 50, 68 and 69 were read here.

## Schedules (25, all new)

| Schedule | Provision | Result |
|---|---|---|
| `state-kz-14`, `fbih-kz-15`, `brcko-kz-15`, `rs-kz-95` | limitation of prosecution by the prescribed imprisonment | no gap; each higher step lies inside the lower ones, settled |
| `state-kz-16`, `fbih-kz-17`, `brcko-kz-17`, `rs-kz-97`, `state-kz-99` | limitation of execution by the sentence | the same |
| `state-kz-45`, `rs-kz-48` | revoking conditional release: over one year must, up to one year may | no overlap, no gap |
| `state-kz-61`, `rs-kz-64` | revoking a suspended sentence: S from two years, R over one year | no overlap, no gap |
| `rs-kz-90` | deletion of a conviction, čl. 90 st. 2 and 91 | no overlap, no gap |
| `state-kz-220` | S čl. 220, 221, 222 by the gain | the higher amount is the narrower rule |
| `brcko-kz-bands`, `brcko-kz-sluzba` | B čl. 242, 244, 249, 251, 263, 267; 235a, 288, 378, 379, 389 | the same |
| `rs-kz-bands`, `rs-kz-sluzba`, `rs-kz-isprave` | R čl. 239, 249, 250, 263, 264, 266, 273, 277; 315, 316, 317, 346; 353, 354, 355, 395 | the same |
| `rs-kz-224` | theft and aggravated theft, čl. 224 and 226, with breaking in as a feature | settled: čl. 226 st. 4 has the small value with breaking in |
| `state-kz-224` | careless work in service | settled; 'teža' and 'teška' violation taken for one fact (below) |
| `state-kz-147`, `rs-kz-sloboda` | unlawful deprivation of liberty and kidnapping: length, purpose, death | no gap; raw overlaps dropped (below) |
| `rs-kz-dijete` | R čl. 165, 172, 173, 193 by age, force, trust and kinship | raw overlaps: BIH-3527 and BIH-3545 (certified), the rest dropped (below) |

**Dropped raw overlaps** (also in `REVIEWED`, `scripts/discovery/test_discovery.py`):

- R čl. 165 st. 1 with 172 st. 1, 2: force against a child under fifteen has its own paragraph, čl. 172 st. 3.
- R čl. 165 st. 1, 2 with 193: čl. 165 leaves the blood tie out, čl. 193 the force. By the test of BIH-3527 these are two offences, each with its own range.
- R čl. 172 st. 1 with 193: čl. 172 st. 2 and 3 take the blood relative; the clash with them is BIH-3527.
- R čl. 142 with 143: čl. 142 st. 3 has the kidnapping of over fifteen days, st. 4 the one that ends in death; each is narrower than the paragraph of čl. 143.
- R čl. 143 st. 3 with st. 4, S čl. 147 st. 2 with st. 3: the death is the graver result.
- S čl. 224 st. 1 'teža povreda prava' and st. 2 'teška povreda prava': the schedule takes them for one fact; they are two grades, and the graver is the narrower rule (MH-2345). The FBiH code, which has one word twice, is BIH-2251.

## The rest, by hand

| Provisions | Reason |
|---|---|
| F čl. 246 st. 3, 252 st. 2, 266, 267, 271, 301; B 240, 246, 260, 261, 266, 295; R 226 st. 3, 227, 228, 229 st. 4, 232 st. 3, 235 st. 4, 236 st. 2, 260, 271, 322; S 219b | unsupported: the amount is one alternative beside a fact. Each paragraph is a graver form of the one before it |
| S 209 st. 1–3, R 263 st. 2 | an amount beside the perpetrator's part in the first offence; over 200.000 KM st. 3 is the graver form |
| S 211 st. 2, B 267a ('100.0000 KM'); B 326, 381 ('5000 KM', '1000 KM') | unsupported: amounts printed in a form the tool does not read. Each has one evident reading (MH-2345, MH-2347) |
| R 353 st. 2, first step ('prelaze 10.000 KM') | unsupported: the plural is no endpoint word of the tool. Wider than the step over 50.000 KM, narrower than st. 1 |
| R 264 st. 2, 277 st. 2, 142 st. 3 | the range is taken from another paragraph by reference; the same as there |
| F, B čl. 64 ('zatvora dvije godine ili teža kazna') | unsupported: no endpoint word. By hand the twin of S čl. 61: two years or more, and less than two |
| 'mala vrijednost', 'velika vrijednost', 'većeg obima' | open terms |
| S 246o (absence of more than ten, more than thirty days) | nested steps |
| R 178 st. 1, 2 | another act (arranging a meeting), split at fifteen; no case under both |
| J čl. 2, 3, S čl. 80 | unsupported: age ranges that print the unit once. J čl. 2 st. 3 is BIH-2154 |
| J čl. 47 st. 2, 3 ('u kraćem trajanju od šest mjeseci'), čl. 69 st. 1 ('nije imala navršene 23 godine') | unsupported: no endpoint word of the tool. Čl. 47 splits at six months; čl. 69 is BIH-4166 |
| J čl. 36 st. 2 tač. b / st. 7 | the stay in the centre for breach of obligations (up to a month) is a case of its own beside the measure (15 days to three months) |
| J čl. 23, 24, 88, 89 | three years of imprisonment as the one condition of one outcome |
| J čl. 46, 100–102, 114, 139, 177 | one limit each, or a limit with its written extension |
| S 50, F, B 51, R 54 (mitigation); S 53, F, B 54, R 56 (joined offences) | computed from the range or the sentences of the case; the defects are BIH-3559, 3560, 3561, 3524, 2166, 2167 |
| S 44, F, B 45 (half, a third of the sentence); multiples of the damage; fines | computed values, or one range for one conduct |
| S 61 / 80 st. 5, 85 / 94, 109, 126 / 131 / 135; F 43, 43c, 76–78b, 113; R 13, 24, 45, 49, 51, 53, 55, 77–82a, 98 / 121, 107 / 114 | the pairs of norms with a ban beside a permission or two values: a rule with its written exception, different measures or persons, or natural beside legal persons |
| exception clauses ("osim ako", "izuzetno", "ako … nije drukčije") | 90 passages read: each exception stands in its own rule or gives way to another law |
| categories (`category_screen.py`) | 79 leads, all single rules or sanctions; no two rules that sort one case |

## The readings of the whole laws

The readings named above covered every article for dead rules, impossible duties, gaps, definitions and temporal scope, but the records did not say `whole_act`. The transitional and final provisions were read again here for the dates:

- S čl. 251, 252; F čl. 419–421; R čl. 414–416; B čl. 393–395: entry into force, the end of the old code, aligning final sentences. One rule for each; what is late is a fact and not a defect of the norm.
- J čl. 192–202: measures, sentences, limitation, rehabilitation, pending proceedings and running deadlines each have one rule; čl. 197 st. 1 keeps the longer old deadline and st. 2 is the exception for detention.
- Definitions: 83 in the five acts. The tool finds no term defined twice; 'dijete' in J čl. 2 was found by reading (BIH-2155). The circles are names that repeat themselves, or the guardianship body and the centre for social work, which name one body.
