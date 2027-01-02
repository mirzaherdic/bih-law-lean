# MH-2842: what the amendments broke in eleven misdemeanour, public order and assembly laws

Record: `documentation/screening/mh-2842.json`. **No new candidate.** The only defects an amendment caused are wrong numbers (no finding, `docs/method/mechanical-errors.md`), pairs already recorded, or settled.

## How the lint was run

`amendment.py <act>` works on three acts and stops on six at an edit that does not record the text it replaced; for two more the forward form was used to see each amending act alone. For these eight
`scripts/lint/constitution_base.py KEY OUT` gives the first text; the edits applied to it give `corpus/` word for word. They were linted forward, whole and once per amending act.

| Act | Form (key) | Stops at | Edits | Defects before / after | New |
|---|---|---|---:|---|---|
| FBiH Zakon o prekršajima | forward (`fbih-zop`) | 19/25 čl. 3 | 4 | 0 / 2 | 2 `broken_internal_ref`, 19/25 čl. 2 (LINT-00163, LINT-00164) |
| RS Zakon o prekršajima | forward (`rs-zop`) | 90/23 čl. 8 | 71 | 0 / 0 | none |
| Brčko Zakon o prekršajima | forward (`brcko-zop`) | 6/22 čl. 1 | 37 | 0 / 0 | none |
| Kanton 10, public order | forward (`k10-zjrm`) | correction 7/23 | 3 | 0 / 0 | 2 `shifted_ref` in čl. 40 st. 5: false alarm, see below |
| HNK, public gatherings | forward (`hnk-zjo`) | 13/08 čl. 3 | 8 | 0 / 0 | none |
| TK, public order | forward (`tk-zjrm`) | 5/21 čl. 2 | 30 | 0 / 0 | none |
| KS, public order | forward (act path) | – | 7 | 1 / 1 | none ('se se', čl. 10, was there before) |
| ZDK, public order | forward (act path) | – | 9 | 0 / 0 | none |
| KS, public gatherings | `amendment.py ACT` | – | 2 | 1 / 1 | none ('člana člana', čl. 29, was there before) |
| TK, public gatherings | `amendment.py ACT` | – | 9 | 0 / 0 | none |
| ŽP, public order | `amendment.py ACT` | – | 1 | 0 / 0 | none |

## New and stale references, read

| Place | What happened | Judgement |
|---|---|---|
| FBiH čl. 55 st. 1 tač. 5 → čl. 56 st. 3 | 19/25 rewrote čl. 56 with two paragraphs; the rule on the date of delivery went | wrong number; judged in BIH-1781 (rejected) |
| FBiH čl. 58 st. 3 → čl. 56 st. 2 tač. 3 | 19/25 removed delivery by leaving the order on the vehicle | BIH-1780 (certified `dead_rule`) |
| Kanton 10 čl. 40 st. 5 → 'stavka (3) i (4)' | the correction 7/23 printed čl. 40 whole, because 6/23 had a paragraph of čl. 31 in it | the numbers fit the corrected article: no defect |
| HNK čl. 7 st. 2 → čl. 15; čl. 17 → čl. 13 st. 1 | wrong numbers | there since 4/00, not caused by 13/08 |

13/08 renumbered HNK čl. 21 and 22; nothing cites them. RS 100/17 and 90/23 deleted čl. 232–234 and renumbered paragraphs of čl. 44, 131, 151, 191, 231, 235; no reference is left behind. In Brčko the
references to čl. 35 st. 6 (čl. 45, 46) follow the paragraph 29/16 put in. The unresolved chains (TK gatherings čl. 26, 38; TK order čl. 7, 13a; ZDK čl. 6, 11a; HNK čl. 17) were read: each names the right unit, but for the HNK number above.

## Pairs judged

| Pair | Reason dropped |
|---|---|
| RS čl. 187 st. 1 / čl. 188; čl. 60 st. 4 / čl. 148 st. 5 | BIH-3867, BIH-3868 |
| RS čl. 42 st. 4 (no conversion into detention for pregnant women and mothers) / čl. 235 st. 1; čl. 235 st. 6 / st. 1; čl. 44 st. 2 (half paid, rest released) / čl. 229 st. 2 | special rule in each |
| RS čl. 156 st. 4 names tač. 1, 2 although 100/17 added tač. 3 | čl. 151 st. 3 covers the case: no `gap` |
| Brčko čl. 36 after 29/16: an order sent by post that the addressee neither receives nor refuses. The old rule (delivered five working days after posting) is gone, and čl. 9 st. 2 does not take over chapter XIV (delivery) of the criminal procedure code, as FBiH 19/25 did | the text gives an outcome: delivery counts on receipt (st. 3) or refusal (st. 5, 6), so the order is not delivered and not final (čl. 38 st. 1); the body may serve it in person (čl. 36 st. 2 tač. a) or go to court (čl. 33 tač. b). Unwelcome, no `gap` |
| Brčko čl. 40 st. 2 (fine not paid: taken as a request for the court) / čl. 37 st. 1 (half paid is acceptance); čl. 86 st. 2 / čl. 35 st. 3 | after half is paid the other half is released, so no unpaid fine is left; later and special rule |
| FBiH čl. 97 since 19/25: reopening within three years of finality / čl. 96 tač. 5 (after a judgment of the Constitutional Court or the European Court) | such a judgment can come within three years: the ground keeps cases. The amendment made the time longer |
| FBiH čl. 56, 75 without the five-day rule on delivery by post | 19/25 put chapter XIV of the criminal procedure code into čl. 18 st. 2 |
| TK order čl. 10 (fine of a legal person for čl. 3 st. 1 tač. 14): since 14/11 the point punishes only who 'uživa opojnu drogu', no longer who possesses it | a legal person uses no drug itself, but answers for an act done in its name, on its account or for its benefit (KZ čl. 128 through FBiH Zakon o prekršajima čl. 18 st. 1): almost empty, no `dead_rule` |
| TK order čl. 3 st. 1 tač. 5 / tač. 34; ZDK the same with tač. 29 (5/21, 10/21) | BIH-2800, BIH-2799 |
| KS order čl. 8 st. 5 tač. d / tač. m (34/20) | one range of fines |
| KS order čl. 13a, TK čl. 13a, ZDK čl. 11a (police act on the epidemic orders 'samo ukoliko je to izričito navedeno u naredbi') / the police powers of KS čl. 12, TK čl. 13, ZDK čl. 11 | later and special rule of the same act; FBiH Zakon o prekršajima čl. 54 st. 1 binds a body only for misdemeanours 'iz njegove nadležnosti' |
| TK čl. 7, 8a; ZDK čl. 6, 7a: fines of a natural person, of an owner of a business and of a legal person for the same order | each names its own addressee |
| KS order čl. 10 st. 2 / st. 3: 34/20 added tač. m only to st. 2 | 'može' stays for a repeated breach of tač. m: no conflict. The duty in st. 3 is BIH-2910 |
| TK gatherings čl. 11a st. 3 (notice not completed: treated as a gathering without notice under čl. 15) / čl. 38 st. 1 tač. a, k and čl. 26 tač. d (fine, interruption) | 11a is the later and special rule: in the area of čl. 15 no notice is needed; elsewhere all of them point the same way |
| TK gatherings čl. 38 st. 1 tač. a / tač. k (no notice, late notice) | one range of fines |
| KS gatherings čl. 30, 33 without 'izvan svoje redovne djelatnosti' (11/11) | čl. 30 st. 2, 3 still fit; the fine of čl. 35 does not rest on the deleted words |
| ŽP order čl. 4 (18/21: social networks and internet platforms are a public place) / čl. 8 | no offence of čl. 8 loses its cases or gets a second fine by it; the offences that need a bodily act in a place stay as they were |
| HNK čl. 17 after 13/08 (prison removed), čl. 20 deleted | no provision of the act still speaks of prison |
| ZDK čl. 5a st. 7 (appeal to the body 'koji je izdao rješenje', 6/17) | names where the appeal is filed; who decides it follows from the law on administrative procedure |
