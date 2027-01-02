# MH-3118: health acts of the Una-Sana, Tuzla, Zenica-Doboj and Bosnian-Podrinje cantons, and the laws on institutions

What the coverage ledger left open for fourteen acts, searched on 2027-01-01. Earlier readings stand in
`mh-151-*`, `mh-496-*`, `mh-169-*`, `mh-836-*`, `mh-178-*`, `mh-844-*`, `mh-853-*`, `mh-1192-*`, `mh-1200-*`, `mh-1367-*` and `mh-1489-*`.

Short names: USK = Unsko-sanski, TK = Tuzlanski, ZDK = Zeničko-dobojski, BPK = Bosansko-podrinjski kanton; ZZZ = FBiH health care law 46/10, 75/13; ZZO = FBiH health insurance law 30/97; 5/20 = FBiH rulebook on space, equipment and staff; UU = decree 6/92 on institutions; ZRS = state gender equality law.

## Added

| Finding | Claim |
|---|---|
| BIH-4045 | ZZZ čl. 64 st. 5: municipal board of exactly three vs ZRS čl. 20: at least 40 % of each sex |
| BIH-4046 | TK law čl. 60 st. 4: the same board of three vs ZRS čl. 20 |

Three members split 3 to 0 or 2 to 1 (33.3 %). BIH-3812 was rejected only because the Izborni zakon has its own one-third rule; neither health law has one. Lead: `out-of-scope/mh-2482.jsonl`, which names no body. Other bodies fixed at three were not searched here.

MH-3545 proved both once (`BihLaw/Findings/Bih4045.lean`, `Bih4046.lean`): čl. 20 st. 1 calls itself 'ova obaveza', and no provision read gives these boards a one-third rule. Seen there and not searched: the supervisory board of three, ZZZ čl. 71 st. 3, 'uz zastupljenost oba pola'.

## Joint compliance: `BihLaw/Collective/HealthInstitutions.lean`

Each group can be met at once:

- Insurance boards (TK čl. 16 st. 2; ZDK čl. 13, 14; ZZO čl. 101; UU čl. 25 st. 1; ZRS čl. 20): 3 + 2 + 4 = 9, sexes 4 to 5.
- Clinical centre Tuzla čl. 14, 15: 4 + 3 = 7, one from the ministry, sexes 3 to 4.
- Board of five (TK čl. 60 st. 3; ZZZ čl. 64 st. 4; ZDK Institute čl. 18), sexes 2 to 3; shared boards (TK čl. 60 st. 2; ZZZ čl. 64 st. 3) for any number of founding cantons.
- Ethics committee and medicines commission (TK čl. 69, 73).
- USK rulebook: beds to a room and area to a bed (čl. 25, 26), light (čl. 6), departments with their parts (čl. 41, 46).

The BPK board (nine members against a composition of seven) is a pairwise clash, BIH-1020 and BIH-1021. The ZDK hospital law has no composition rule; its room and bed rules (čl. 4–6, 10, 17–19) bound different things. Smoluća čl. 7–10: one board rule, added consents.

Not searched: whether the beds of all USK departments add up to more than the hospital may have (čl. 24, 60). The number comes from the Naredba on standards, whose Prilog 1 is not in `corpus/`.

## USK law (12/17) and rulebook (21/17, 24/20), within the acts

Both read whole. Nothing new beyond BIH-0386 to 0389 and 0411 to 0415. Looked at and dropped:

- **Čl. 33 (fire exits closed, not locked) vs čl. 46 st. 1 (doors and windows of the closed ward 'osigurani')**: secured is not locked.
- **Čl. 9 (separate toilets 'u pravilu') vs čl. 31**: the stricter rule meets both.
- **Čl. 6 st. 2, light**: 500–1000 lux for emergency rooms and 250–500 for ordinations meet at 500 in an ordination of the emergency centre (čl. 34 st. 7), and only there.
- **Čl. 26, area per bed**: minimums by age and condition; the highest meets all. Every patient has one, and no age is left out, unlike 5/20 čl. 145 (BIH-0536).
- **Čl. 25**: at most eight beds, two in isolation. **Čl. 41, 46**: the parts fit in the department's minimum.
- **Čl. 43 (share of beds), čl. 92 (at most seven members), čl. 94 (90 days)**: each number stands alone. Triage gives no eligible group.
- **Čl. 94 st. 2 (the minister ends the activity at once) vs UU čl. 44 st. 1–2 (a period first)**: follows ZZZ čl. 60 and 5/20 čl. 218 st. 2, later and special (compare BIH-2417, rejected).
- **Law čl. 2 (only one cantonal hospital) vs UU čl. 2**: special rule.
- **Time**: 5/20 čl. 217–218 as amended by 1/26 apply from 1. 1. 2027; the appeal there now agrees with čl. 93 st. 2. The transitional periods of both acts run from their own entry into force and are spent.

## Laws on institutions: `gap`

No candidate.

- **Acting director at the end of the longest term** (Kanton 10 and Posavina čl. 41, a year; West Herzegovina čl. 41, six months) **or after a dismissal** (čl. 42 st. 3, competition in 30 days): the limit is for one appointment and the duty to hold the competition goes on (as MH-1192 held for UU).
- **Post empty for another cause** (death, term run out): čl. 33 and 48 st. 1 leave powers and other matters to the founding act and the statute.
- **Čl. 38 (four years unless otherwise provided), čl. 49 (statute by the board with the founder's consent)**: complete; the board the founder appoints also adopts the first statute.
- **West Herzegovina čl. 8**: says nothing on a silent ministry, where Kanton 10 deems the act conforming and Posavina deems it not. The FBiH administrative procedure law has the general rule on silence.
- **UU**: čl. 52 st. 2 tač. 6–8 settled in MH-1489; čl. 53–65 spent. Čl. 64 says 'član 1' where čl. 47 is meant: a slip. The text of 13/94 is not in `corpus/`.

## UU vs the TK acts

Not compared before. Board sizes of seven and nine and terms of four years are within čl. 25; 'jedna trećina … po pravilu' is no fixed share; UU čl. 40, 41 let the founding act decide on profit and loss (clinical centre čl. 11, 13; insurance institute čl. 11, 12); Smoluća čl. 7, 8, 10 agree with čl. 7, 25, 29. No collision.
