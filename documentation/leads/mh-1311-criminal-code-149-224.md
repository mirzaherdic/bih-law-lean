# MH-1311: FBiH Krivični zakon, special part čl. 149–224: candidate search

Act: `fbih/krivicni-zakon-federacije-bosne-i-hercegovine` (36/03 to 58/25). Record: `documentation/screening/mh-1311.json`. Leads of MH-1302 (`corpus/notes/fbih--criminal-law.md`).

## 1. Read, and the tests used

- **Whole:** čl. 149–224 and the general part (čl. 1–148). Čl. 225–398 were not searched (MH-1312, MH-1313).
- **Which pairs.** The punishments of all offences here were listed from `norms.jsonl` and each pair whose facts can meet was read. A pair is a
  candidate when the two ranges differ, one act of one person meets both descriptions, and neither description contains the other.
- **Specialty first.** Where one offence has every element of the other and one more, it prevails: dropped.
- **Concurrence second** (čl. 54). Two offences by one act each get their own punishment inside one joint sentence, and then nothing collides. The act does not say when two
  descriptions are one offence. A pair stays a candidate where both protect the same good against the same act (the test of `docs/method/conflicts.md`, "Two fine ranges for
  one act"); the doubt is in each `explanation`.
- **Ranges** are read as in BIH-0096: any sentence within the range allowed, none outside. Where the ranges share no sentence the kind is `duty_conflict`, else `permission_conflict`.
- **Later rule.** Most articles compared are from one amending act (58/25); where they are not, `explanation` says so.

## 2. Candidates

| Finding | Pair |
|---|---|
| BIH-2219 | gender-based killing of a woman who is a close person or pregnant, ten years of prison or long-term prison (čl. 166a st. 1) vs at least ten years or long-term prison (čl. 166 st. 2 tač. f, g) |
| BIH-2220 | forced intercourse with a child under 15 with a weapon, at least three years (čl. 210c st. 3) vs five to 15 years (čl. 203 st. 5) |
| BIH-2221 | intercourse without consent with a child older than 15 in the perpetrator's care or in a helpless state, three to 12 years (čl. 203 st. 4) vs one to ten years (čl. 210d st. 1, 2) |
| BIH-2222 | lewd act without consent on a child older than 15 in the perpetrator's care, one to five years (čl. 208 st. 2) vs six months to five years (čl. 210d st. 3) |
| BIH-2223 | incest with one's own child, one to ten years (čl. 222a st. 2) vs three to 12 years (čl. 210c st. 2 for a child under 15, čl. 203 st. 4 without consent) |
| BIH-2224 | grievous bodily injury of a family member, one to five years as domestic violence (čl. 222 st. 3) vs one to eight or two to ten years (čl. 172 st. 4) |
| BIH-2225 | light bodily injury of one's own child, up to three years (čl. 173 st. 2) vs one to five years as domestic violence (čl. 222 st. 3) |
| BIH-2226 | ill-treatment of a child by a parent, three months to three years, or to five with grievous injury (čl. 219 st. 2, 3) vs one to five years as domestic violence against a child (čl. 222 st. 3) |
| BIH-2227 | grievous bodily injury of a child by an ill-treating parent, three months to five years (čl. 219 st. 3) vs one to eight or two to ten years (čl. 172 st. 4) |
| BIH-2228 | inducing a child to prostitution for gain, at least ten years as trafficking (čl. 210a st. 2) vs one to eight years (čl. 210g st. 1) |
| BIH-2229 | forcing a child to prostitution for gain, at least ten years as trafficking (čl. 210a st. 2) vs three to 15 years (čl. 210g st. 4) |
| BIH-2230 | forcing a child to beg, three months to three years (čl. 219 st. 2) vs at least ten years as trafficking (čl. 210a st. 2) |
| BIH-2231 | unauthorised use of personal data from a computer database in gross breach of the law, up to six months (čl. 186 st. 2) vs up to one year (čl. 193 st. 1); by an official, three months to three years (čl. 186 st. 4) vs up to three years (čl. 193 st. 2) |
| BIH-2232 | grievous injury of a family member in a provoked rage, three months to three years (čl. 172 st. 6) vs one to eight or two to ten years (čl. 172 st. 4) |
| BIH-2233 | killing a family member in a provoked rage, one to ten years (čl. 167) vs at least ten years or long-term prison (čl. 166 st. 2 tač. f) |
| BIH-2234 | leaving a helpless family member in danger, with death or grievous harm: three months to three years (čl. 176 st. 2) vs one to eight years (čl. 221 st. 2) |
| BIH-2235 | official who refuses someone the use of their language because of their nationality, fine or up to one year (čl. 177 st. 3) vs one to eight years (čl. 177 st. 2) |
| BIH-2236 | kidnapping that lasts over 30 days or ends in death, six months to five years (čl. 180 st. 1) vs two to eight years, or at least five (čl. 179 st. 2, 3) |

**Batch 1 certified once (MH-1616):** BIH-2220 to 2223 proved, each read as one offence described twice, with the control `no_collision_if_two`. BIH-2222 rests on a stranger who
uses the child's immaturity (for a teacher čl. 208 st. 2 may be special). BIH-2223 has the strongest objection (incest and abuse as two offences).

## 3. Leads of MH-1302

| Lead | Outcome |
|---|---|
| čl. 166a (ten years) | BIH-2219 against čl. 166 st. 2 tač. f and g. Against st. 1 čl. 166a is special |
| čl. 210c st. 3 vs 203 st. 5 | BIH-2220 |
| čl. 222 st. 3 vs 172 st. 4; čl. 219 st. 3 | BIH-2224, BIH-2225 (light injury), BIH-2226, BIH-2227 |
| čl. 165 vs 155 st. 2, 156 st. 3, 157 st. 5 | Dropped: each of the three (procuring means for one named offence of the chapter) lies wholly inside čl. 165 (for any offence of it) and is settled as special. Čl. 165 keeps the other offences and the founding of an association |
| čl. 210a st. 2 vs 210g | BIH-2228 (st. 1), BIH-2229 (st. 4) |
| čl. 210h st. 1 vs st. 2 | Dropped: different acts (inducing or organising; recording, offering, possessing). That possession carries more than inducing is a choice of the legislator, not a collision |
| čl. 208 st. 2 vs 210d st. 3 | BIH-2222; the same pair for intercourse is BIH-2221 |
| čl. 186 st. 2 vs 193 st. 1 | BIH-2231 |
| čl. 163 st. 3 vs 4 | Dropped: equal punishments (one to ten years) never collide |
| čl. 195 st. 1, a fine 'i' prison | Dropped: a cumulative fine is possible (čl. 41, 54 st. 3); no other provision deals with the same act. Perhaps a slip for 'ili' |
| čl. 173b st. 3 names only st. 1 | Dropped, no gap: the offence of st. 2 is 'djelo iz stava (1)' done to a certain victim, so a death following it follows the act of st. 1 |
| Wording: čl. 183 st. 2 'organ', čl. 163 st. 4, čl. 199 | Slips of the text, no norm changes |

## 4. Other pairs compared and dropped

| Provisions | Reason |
|---|---|
| čl. 169 vs 166 st. 2 tač. f, g | Infanticide by the mother at birth: every case is a child of the family; special |
| čl. 170 st. 3 vs 166 st. 2 tač. g | Suicide of a child under 14 punished as čl. 166 st. 1: the special rule for that act |
| čl. 170 st. 4 vs 222 st. 4 | St. 4 names suicide caused by negligence, čl. 222 a death caused by the violence; whether a suicide is 'caused' is for the court, and the ranges meet at three years |
| čl. 164 vs 149, 150, 155–157, 166 | St. 1 and 2 are the graver form of the named offences; equal punishment with čl. 161 and 166 st. 2 |
| čl. 162 vs 180, 200 | Čl. 162 adds the official and the aim against the constitutional order; against čl. 200 (hostage to compel the Federation) the goods differ and čl. 54 applies |
| čl. 200 st. 1 vs 201 st. 1, 4 tač. c | Terrorism adds an act that can seriously harm the state: special |
| čl. 202 vs 33 | Financing is an offence of its own, special to aiding |
| čl. 172 st. 3 vs 168; čl. 172 st. 4 vs st. 5 | Injury intended vs negligence; st. 4 refers to the intended forms |
| čl. 173a, 173b vs 172 | Mutilation and forced sterilisation: special acts |
| čl. 176 vs 220; čl. 219 st. 1, 3 vs 221 | Čl. 220 special (own child, to be rid of it for good); čl. 219 special for a child |
| čl. 175 st. 3 vs 168 | Leaving in danger after causing it: a second act, concurrence |
| čl. 179 st. 1 vs 180 st. 1; čl. 179 st. 2 vs 3 | Special by the aim; st. 3 is the gravest outcome of one ladder |
| čl. 181a vs any offence with force | Applies only 'ako … nije propisana posebna kazna' |
| čl. 181b st. 2, 179a st. 2 vs 222 | Psychological violence against a child of the family lies inside čl. 181b st. 2: čl. 222 special. Stalking of an adult relative: equal maximum |
| čl. 189a vs 210h st. 2 | A recording of a child made public by the partner breaks two rules (privacy; child pornography): concurrence |
| čl. 203 st. 2 vs 4 | St. 2 is about an avoidable mistake on consent (negligence); st. 4 needs intent (čl. 35 st. 2) |
| čl. 203 st. 5 vs 6; čl. 203 st. 6 vs 210c st. 5 | Death is the gravest outcome of one ladder; čl. 210c st. 5 special by age |
| čl. 203 st. 1, 3 vs 210c st. 1, 2, 3 | A child under 15 cannot consent (čl. 203 st. 7, 210c st. 1 asks for no refusal): čl. 210c special by age |
| čl. 203 st. 1 vs 210d st. 1, 2 and 222a st. 2 | Čl. 203 st. 4 displaces st. 1 for these victims: BIH-2221, BIH-2223. What remains is the 15th birthday itself |
| čl. 203 st. 5 vs 210c st. 1 | Čl. 210c st. 3 displaces st. 1 where there is force: BIH-2220 |
| čl. 208 st. 2 vs 210c st. 7 | Child under 15: čl. 210c special by age, as above |
| čl. 210a st. 1 vs 210 | Trafficking of adults needs force, deceit or abuse: special |
| čl. 210a st. 2 vs 210h st. 1, 3, 210i st. 1, 2 | Pornography is one kind of 'drugi oblik seksualnog iskorištavanja', with chapters' own rules: special. Prostitution is different, since čl. 210a names it (BIH-2228, BIH-2229) |
| čl. 210a st. 6 vs 210g st. 2, 4 | Equal punishment; st. 4 special (a child forced to it) |
| čl. 210c st. 9 vs 210c st. 1, 6, 222a | An exception to st. 1 and 6; incest is another offence |
| čl. 216 vs 210c | Living together is another act than intercourse; st. 2 is subsidiary by its words |
| čl. 217 st. 1 vs 224 st. 1 | A decision on care of the child is one of the measures: čl. 217 special |
| čl. 28 st. 1 vs 149–151, 170, 171, 196 | Attempts named in the special part are complete offences there: special |
| čl. 41 st. 2, 43, 43a st. 4, 43b, 43c st. 4, 49–54, 61, 62 | The ranges keep within čl. 43 and 43b; long-term prison is never the only punishment (čl. 43b st. 2). Čl. 51 st. 1 names a minimum of ten, three, two, one and under one year: all that čl. 149–224 use |
| čl. 78 vs 189 st. 3, 189a st. 4, 202 st. 3, 210a st. 8, 210h st. 4, 210i st. 5, 210j st. 2 | The same confiscation |

## 5. Search with the tool

Schedules `fbih-kz-dijete` (čl. 203 st. 1, 4, 210c st. 1, 2, 210d st. 1, 2, 222a st. 2), `fbih-kz-dijete-sila` (čl. 203 st. 3, 5, 210c st. 1, 3) and `fbih-kz-sloboda` (čl. 179,
180 st. 1). 14 raw collisions no priority rule orders: seven are in the candidates above, seven dropped in section 4 (six in `REVIEWED` in
`scripts/discovery/test_discovery.py`; the tool takes the seventh, čl. 179 st. 2 and 3, for BIH-2236, which cites both). The gap at
the age of 15 in the first two is the birthday itself, or intercourse with a child over 15 that no element makes an offence: no gap in the law.
The tool compares ranges only as equal or different; whether two ranges share a sentence was read, not searched. The other offences with an age (čl. 170, 210e, 210f, 210g st. 2,
210j, 216) were not put on a grid: each act has one such rule, or ages that exclude each other (čl. 170: 14; čl. 210f: 15). All remaining pairs were compared by reading.

## 6. Certified or rejected (MH-1615: BIH-2224 to 2227, 2234)

A cross-check session of BIH-2224 to 2227 reads this section only after its own modules are committed.

| Finding | Outcome |
|---|---|
| BIH-2224, 2225, 2226, 2227 | Proved once. None of čl. 222, 172, 173 and 219 is special to another: the conditions cross, also alternative by alternative |
| BIH-2234 | Rejected: čl. 221 st. 2 is special to čl. 176 st. 2. The harm that came of the position shows that the circumstances were dangerous |

- **'Ako je krivičnim djelom … teško tjelesno ozlijeđen' covers injuries not intended.** Čl. 288 st. 2 and 289 st. 2 use the same formula and add 's umišljajem'; čl. 35 st. 2 is the
  objection. With intent required, čl. 222 st. 3 and 219 st. 3 would be narrower than čl. 172 st. 4 and prevail.
- **Violence, ill-treatment and injury are three words for different facts:** čl. 362 st. 1, 277 st. 2, 358 st. 2, 172 st. 6 list them side by side.
- **'Ili domaćinstva' in čl. 222 adds no one:** čl. 2 st. 15 already counts persons of one household as family.

## 7. Certified or rejected (MH-1618: BIH-2219, 2231 to 2233, 2235)

A cross-check session of BIH-2231, 2232, 2233 and 2235 reads this section only after its own modules are committed.

| Finding | Outcome |
|---|---|
| BIH-2219 | Rejected: 'od deset godina' in čl. 166a st. 1 is a minimum, as 'najmanje deset godina' in čl. 166 st. 2, so the punishments are equal. A fixed term would be the only one in the act and lie below the maximum for an ordinary killing |
| BIH-2231, 2232, 2233, 2235 | Proved once |

- **A privileged form (provoked rage) against an aggravated one (a family member):** the act orders them nowhere and their conditions cross, so BIH-2232 and 2233 are proved. The view that the
  privileged form prevails is kept as the doubt, with a control in each module.
- **'Grubo kršeći' (čl. 193)** is an open term; the court decides it.
- **A denial of language needs no discriminatory ground** (čl. 177 st. 3), so st. 3 does not lie inside st. 2.
