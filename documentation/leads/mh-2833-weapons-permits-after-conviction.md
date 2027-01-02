# Weapon permits after a conviction, and two smaller leads, against the FBiH Krivični zakon čl. 117–119 (MH-2833)

Finishes what `mh-1594-loss-after-conviction.md` left: the ten cantonal weapons laws and the KS social protection law čl. 113 and 115. Adds the two school laws of Županija
Zapadnohercegovačka that the cross-check MH-2306 parked (`out-of-scope/mh-2306.jsonl`).

## Rule used

- A **loss** (paper or approval taken, employment ended) is a candidate when it is mandatory, follows from the conviction with no prison sentence asked, and is not in a later special
  federal law (MH-1594). It collides with KZ čl. 117 st. 2 after a fine, a court admonition or a suspended sentence.
- A **bar** (new approval, post) collides in two cases (MH-1306): after a fine or suspended sentence (čl. 117 st. 2), and after more than ten years since the punishment while the
  conviction is not deleted (čl. 119 st. 2; prison over five years, čl. 125 st. 1 tač. f).
- After a prison sentence, within ten years, nothing collides.

**Open question.** Is a loss or bar that a body must carry out because of a conviction a legal consequence of the conviction? BIH-2217, 2656 and 2664 wait for it, and it may decide all
twelve candidates here. Each says so. On the answer 'no' every case after a fine or suspended sentence falls. A bar more than ten years after prison can still rest on KZ čl. 121 st. 1: the first case of BIH-4010 and the second case of the weapons findings.

**Answer for BIH-4009 and 4010 (MH-3531, both proved once): yes**, as decided for BIH-1792, 2177, 2216 and 2657 to 2659. A loss or bar is a legal consequence when the law attaches it to the
conviction alone and leaves the body nothing to weigh but whether the described condition is met; the decision only carries the law out. KZ čl. 118 names such losses by content, and its st. 1 tač. c
one that always needs a decision. An inference, no clause. The three open findings are open for other reasons: BIH-2217 for the priority between two federal laws, BIH-2656 because the law does not
say that the council is bound, BIH-2664 because the penalty ends disciplinary proceedings. So look for a word of duty ('dužan', 'obavezan') and for a ground or proceeding beside the judgment.

**Answer for BIH-3999 to 4003 (MH-3529, all proved once): yes**, for the same reasons, settled once for the batch. 'Ukinuti će se', 'oduzimaju se', 'oduzet će se' and 'odbit će' order the
measure, and no body weighs the conviction. KZ čl. 118 st. 1 tač. c speaks of permits issued by a decision, which are also taken by one. The view that the condition is one of public safety is the
main objection: each act has a separate ground for that, which the police may use. The refusal eleven years after prison stands on both readings. The shared model is in module `Bih3999`; BIH-4004 to 4008 (MH-3530) can use it
(`loss`, `refusal`, `NotMet`), with another `NotMet` for the two laws that list offences.

**Answer for BIH-4004 to 4008 (MH-3530, all proved once): yes**, for the same reasons: 'oduzima se', 'donosi rješenje', 'ће донијети рјешење' and 'oduzet će se' are orders. Two laws give some room: BPK čl. 25 st. 1 (a
commission finds whether the case has arisen, read as a question of fact; the claim rests on čl. 50 st. 1) and Posavina čl. 42 st. 2 (the police weigh milder results of somebody who is no repeat offender; there nothing collides, and
the claim rests on čl. 20 st. 1). The model for a law with a list of offences is in module `Bih4007` (`onOffender`, `lift`).

## Candidates

| Id | Act | Condition | Approval taken | Weapon and papers taken | Refusal |
|---|---|---|---|---|---|
| BIH-3999 | Kanton 10, 7/26 | čl. 9 st. 2 tač. d | čl. 21 st. 3 | čl. 48 st. 1 | čl. 22 st. 1 |
| BIH-4000 | Tuzlanski, 3/25, 10/26 | čl. 10 st. 2 tač. d | čl. 22 st. 3 | čl. 48 st. 2, 25 st. 5 | čl. 23 |
| BIH-4001 | Unsko-sanski, 15/21, 16/22 | čl. 9 st. 2 tač. d | čl. 21 st. 3 | čl. 48 st. 2 | čl. 22 st. 1 |
| BIH-4002 | Hercegovačko-neretvanski, 5/17, 5/20 | čl. 10 st. 2 tač. c | čl. 21 st. 3 | čl. 46 st. 1 | čl. 10 st. 1 |
| BIH-4003 | Zeničko-dobojski, 9/13 to 13/18 | čl. 8 st. 2 tač. c | čl. 23 st. 1 | čl. 37 st. 1 | čl. 10 st. 2 |
| BIH-4004 | Sarajevo, 18/26 | čl. 11 st. 4 tač. c | čl. 28 st. 1 | čl. 51 st. 1 | čl. 19, 20 |
| BIH-4005 | Bosansko-podrinjski, 10/17 to 16/23 | čl. 10 st. 4 tač. c | čl. 25 st. 1 (commission) | čl. 50 st. 1 | čl. 20 st. 4 |
| BIH-4006 | Srednjobosanski, 12/14 to 10/22 | čl. 11 st. 2 tač. c | čl. 22 st. 1 | čl. 46 st. 1 | čl. 17 st. 3 |
| BIH-4007 | Zapadnohercegovački, 5/17 to 2/21 | čl. 12 st. 1 tač. b (listed offences) | none | čl. 54 st. 1 | čl. 25 st. 1 |
| BIH-4008 | Posavski, 4/18 to 8/25 | čl. 11 st. 2 tač. c (listed offences) | čl. 20 st. 1 | čl. 42 st. 1, but st. 2 | čl. 18 st. 1 |

| Id | Act | Provision |
|---|---|---|
| BIH-4009 | ŽZH primary school law čl. 77 st. 9, secondary school law čl. 86 st. 9 (20/17, 11/24) | the school board must end the employment of somebody finally found guilty of a listed offence |
| BIH-4010 | KS social protection law (38/14 to 13/25) čl. 113 st. 1, 115 st. 1 | head, board members: not convicted of an offence 'nespojivo' with the duty |

Certify issues: MH-3529 (3999 to 4003), MH-3530 (4004 to 4008), MH-3531 (4009, 4010).

## Points that differ between the laws

- **'Ili'** (Kanton 10, TK, USK, HNK): 'nije osuđivan … ili da se … ne vodi postupak' is read as asking for both, as decided in module `Bih3429`. On the literal alternative nothing collides.
- **Posavina čl. 42 st. 2**: for lighter results and no recidivism the police weigh whether to take a registered weapon, so they can keep to both laws. The claim rests on čl. 20 st. 1.
- **BPK čl. 25 st. 1**: a commission judges whether the case has arisen. The claim rests on čl. 50 st. 1.
- **SBK čl. 17 st. 1** says 'može izdati', čl. 11 st. 1 'izdat će'. The refusal of čl. 17 st. 3 is mandatory.
- **ŽZH** has no article that withdraws an unused approval after a conviction (čl. 22 only lets it expire after six months): a silence, no contradiction.
- Witness: a fine for theft; for the two laws with a list, a suspended sentence for grave bodily injury by negligence (KZ čl. 172 st. 5), which is an offence against 'život i tijelo'.

## Same ground, not recorded apart

All ten laws use the same condition for the owner or responsible person of a trade, repair shop, broker or shooting range, and for legal persons (for example Kanton 10 čl. 54 st. 6, 57 st. 5, 59 st. 6; ZDK
čl. 40 st. 5; SBK čl. 57). If the question above is answered for the owner of a weapon, the answer covers them. They are not separate candidates.

## Dropped

| Provision | Reason |
|---|---|
| KS social protection law čl. 114, 116 | dismissal 'može': the body's own decision |
| Zakon o ustanovama socijalne zaštite (64/22) čl. 49, 57, 64 | federal institutions only; no norm for the cantonal ones |
| Conditions about misdemeanours (each weapons law; KS čl. 113, 115) | another law governs them; they belong to the misdemeanour inventory (`documentation/tier2/mh-2788.md`) |
| Conditions about running proceedings | BIH-3310, 3311, 3429, 3432, 3438, 3442, 3446, 3448, 3450, 3456 |
