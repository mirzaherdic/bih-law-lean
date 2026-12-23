# MH-789: Hercegovačko-neretvanski kanton, spatial planning — candidate search

Acts:

- **ZPU**: `corpus/canton-hercegovacko-neretvanski/zakon-o-prostornom-uredjenju` (Zakon o prostornom uređenju, Narodne
  novine HNŽ 4/04, in force 16. 6. 2004, with 4/14 (čl. 45 st. 3 deleted) and 16/25 (čl. 50 st. 3) applied; 94 articles, MH-787).
- **ZG**: `corpus/canton-hercegovacko-neretvanski/zakon-o-gradnji` (4/13, 16/25; searched within itself by MH-209).

Read against them: FBiH Zakon o prostornom planiranju i korištenju zemljišta (**FBiH**) čl. 1–54, 98–118; FBiH Zakon o
upravnom postupku (**ZUP**) čl. 1, 2, 8, 11, 12, 14, 67, 84–85, 88–90, 92, 158, 216, 222, 224, 227, 228, 260, 261; state Zakon
o javnim nabavkama čl. 10c (the in-house rules čl. 10–10d raise a question only where a law chooses a plan maker without
procurement); FBiH Zakon o pripadnosti javnih prihoda čl. 1–5, 13, 14. The record is `documentation/screening/mh-789.json`; it
closes the deferred entry of `mh-209.json`.

## What was read

Every article of ZPU, pairwise and by cross-reference; of ZG čl. 1–19, 22–62, 64–82, 88–91, in particular the consent
references (čl. 24 st. 2, 30 st. 4, 33 st. 2–3, 36, 37 st. 5 tač. c, 41 st. 3, 42 st. 5, 43 st. 4, 69).

## Candidates added (8)

- **BIH-0925** (permission_conflict, law_vs_law, medium): no consent request in an area with a detailed plan (ZPU čl. 51
  st. 5) vs the consent enclosed with every building-permit request (ZG čl. 33 st. 2 tač. a, st. 3 tač. a). Related to BIH-0772.
- **BIH-0926** (duty_conflict, intra_act, medium): who adopts the urban plan of a settlement whose plan a special-features
  plan orders (ZPU čl. 20 st. 3 vs st. 4). Schedule `hnk-zpu-20`; shape of BIH-0547, 0817.
- **BIH-0927** (permission_conflict, law_vs_law, medium): a site settlement may be kept (ZPU čl. 58 st. 7) vs all temporary
  buildings removed before the use permit (ZG čl. 47 st. 8). New shape.
- **BIH-0928** (duty_conflict, cross_jurisdiction, medium): the appeal period from posting (ZPU čl. 84 st. 2) vs ZUP čl. 92,
  227 st. 2. Twin of BIH-0818, 0851.
- **BIH-0929** (permission_conflict, cross_jurisdiction, low): the professional exam (ZPU čl. 40) vs FBiH čl. 30 st. 3. Twin of
  BIH-0777 and the other cantons' findings.
- **BIH-0930** (duty_conflict, cross_jurisdiction, medium): building-land fees "ne drži se javnim prihodom" (ZPU čl. 66 st. 1)
  vs the federal public-revenue law čl. 13 st. 1 tač. b, čl. 3 st. 2. New shape; no other canton's planning law has the clause.
- **BIH-0931** (impossible_duty, intra_act, low): the principled consent before the land is put up for auction (ZPU čl. 51
  st. 3). Contrast ŽZH čl. 49 (ex officio), SBK čl. 64 st. 4 (the owner).
- **BIH-0932** (duty_conflict, cross_jurisdiction, low): the copy of the cadastral plan (ZG čl. 33, 37) vs ZUP čl. 158 st. 4.
  Twin of BIH-0852, 0901, a shape first recorded after MH-209.

## Tool runs

- Schedule `hnk-zpu-20` (čl. 20 st. 2–4; area {seat, settlement}, obligation set by a special-features plan): one raw
  collision, st. 3 with st. 4 at (settlement, true), proved genuine (`genuine_c20_3_c20_4`). Reread: BIH-0926. For the seat's
  area st. 2 and st. 4 name the same body. No gap search (st. 2 and 3 cover both areas).
- Schedule `hnk-zpu-53` (čl. 53 st. 1–2; the three Ministry cases): no collision at any of the 8 assignments; st. 2 says
  "Iznimno od stavka 1." (`apart_c53_1_c53_2`). Without the exception st. 1 and st. 2 collide wherever a Ministry case holds.
- `python3 scripts/corpus/definitions.py` on both acts: 7 definitions (1 ZPU, 6 ZG), the spurious circle C1 of MH-209, no
  same-term pair. The other ZPU definitions (čl. 5, 35, 48 st. 2–3, 58 st. 2–3, 59, 61) were read by hand.

## Leads weighed and not recorded

The 16/25 exemptions (compared first, as the issue asks):

- Roof solar panels and charging stations: the same words in ZG čl. 30 st. 3 and ZPU čl. 50 st. 3; no permit and no consent. No
  clash. Connections: ZPU čl. 50 st. 3, third item, and ZG čl. 30 st. 2: exempt under both.
- ZG čl. 30 st. 4 (property relations of the works of st. 1–2 settled "u postupku izdavanja urbanističke saglasnosti") while ZPU
  čl. 50 st. 1 and 3 ask no consent for maintenance, conservation and connections: read distributively (where there is a
  consent procedure); unlike BIH-0772 there is no express duty to obtain the consent.

Planning (ZPU čl. 1–47, 72, 91–94):

- Two lists of planning basics (čl. 6 st. 2, čl. 47 st. 2): "naročito", "posebice"; open lists.
- Plan maker (čl. 7 st. 3, 24 st. 2, 26 st. 3, 38): the Zavod is an administrative body and čl. 38 st. 4 orders the routes; no
  BIH-0655/0695/0725 shape. The reference "stavka 1." of čl. 38 st. 4 is garbled, a drafting slip.
- Building ban at most two years (čl. 23 st. 4) and public debate at most three months (čl. 41 st. 2): as FBiH čl. 23 st. 4, 29 st. 3.
- Amendments by the ordinary procedure only (čl. 23 st. 5, 45 st. 1); the deletion of čl. 45 st. 3 (4/14) leaves no dead reference.
- Debate on the "prijedlog" (čl. 13 st. 2, 18 st. 2) and on the "nacrt" (čl. 41–42): both can be held.
- Federal *consent* to the cantonal plan (čl. 13 st. 1, 3, 43 st. 1) vs FBiH čl. 16 st. 2 (*opinion*): both obtainable; whether
  a canton may oblige a federal body is a competence question with no citable colliding rule.
- čl. 29 st. 2 vs FBiH čl. 28 st. 2: both opinions obtainable. čl. 14 st. 2 (up to 30 MW, 2.000 ha) complements FBiH čl. 17.
- Mandatory plans (čl. 9, 20) vs FBiH čl. 7, 21: compatible. Funding čl. 65 st. 5 vs 21 st. 5, 22 st. 6: different works.
- Annual report by 20 January (čl. 72 st. 1) vs 15 January (FBiH čl. 33 st. 1): earlier delivery honours both.
- čl. 16 st. 2 cites čl. 15: mechanical.
- Transitional rules (čl. 91–93): periods running forward from 2004; no BIH-0440/0569 shape, no 1981–2000 clause (BIH-0771).

Consent, land, inspection (ZPU čl. 48–90):

- čl. 49 st. 3 vs čl. 6 st. 1, 47 st. 1: express special rule.
- čl. 54 st. 2 (additions to the request) vs ZUP čl. 67: supplementary, compatible.
- čl. 55 st. 2 vs FBiH čl. 41 st. 3: competence boundary; the federal provisions govern federal buildings.
- Temporary building (čl. 58 st. 2–3) vs ZG čl. 2 tač. 6 (through čl. 50 st. 2): different wording, no differing consequence.
- Temporary buildings only on land not yet put to its final use (čl. 58 st. 6) vs ZG čl. 44 st. 3 (agricultural land): a
  necessary condition only.
- Appeals (čl. 57, 81): no appeal against a second-instance decision (no BIH-0651, 0652, 0654, 0779 shape).
- Annulment (čl. 79 st. 2–3) vs ZUP čl. 260–261: ZUP čl. 12 admits grounds of other laws (as MH-218, MH-236).
- Acting without a hearing (čl. 82–83) vs ZUP čl. 8 st. 2: an exception by law is allowed there.
- čl. 76 names a consent of the municipal service with the Ministry's prior consent, a form čl. 53 does not provide; no duty fails.
- ZG čl. 69 st. 1–2 (inspection by the canton and the local unit): concurrent. ZG čl. 41 st. 3: later and special.
- Criminal and economic offences set by the canton (čl. 85–86): a competence question; the criminal code is not in corpus/;
  ranges as FBiH čl. 99, 101. čl. 87 items 2, 7 and čl. 88 item 1: drafting slips; čl. 87 item 3 and čl. 88 item 3: same range.

## Twin shapes

| Shape | HNK planning law | Where |
|---|---|---|
| Maker entrusted without procurement (BIH-0655, 0695, 0725) | No | ZPU čl. 38: a body, routes ordered |
| Shortened amendment procedure (BIH-0722, 0768, 0849, 0899) | No | ZPU čl. 23 st. 5, 45 |
| Building ban longer than two years (BIH-0767, 0813, 0897) | No | ZPU čl. 23 st. 4: two years |
| Amendment of a detailed plan before five years (BIH-0898) | No | no such period |
| Narrower plan with another body (BIH-0724) | No | ZPU čl. 29 |
| Municipality may not adopt its plan (BIH-0753) | No | no such rule |
| Prostorni plan BiH 1981–2000 (BIH-0771) | No | no such clause |
| Period from an amending law (BIH-0440, 0569) | No | 4/14, 16/25 set none |
| Two bodies competent (BIH-0547, 0817, 0847, 0848) | **Yes**: BIH-0926 | ZPU čl. 20; not čl. 53 (schedule) |
| Appeal against a second-instance decision (BIH-0651, 0652, 0654, 0779) | No | ZPU čl. 57, 81 |
| Consent required by one rule, not by the other (BIH-0766, 0772) | **Yes**: BIH-0925 | ZPU čl. 51 st. 5; ZG čl. 33 |
| Professional exam vs FBiH čl. 30 st. 3 (BIH-0550 … 0900) | **Yes**: BIH-0929 | ZPU čl. 40 |
| Appeal period from posting (BIH-0818, 0851; MH-811) | **Yes**: BIH-0928 | ZPU čl. 84 |
| Party must supply a public document kept in official records (BIH-0852, 0901) | **Yes** (ZG): BIH-0932 | ZG čl. 33, 37; ZPU čl. 52 asks none |
| Construction-law shapes (BIH-0548, 0653, 0657, 0694, 0720, 0754, 0770, 0778) | see MH-209 | ZG |
| Dead references to deleted paragraphs (BIH-0545, 0546) | No | čl. 45 st. 3 is cited nowhere |

## Certification (MH-894)

BIH-0928, 0929, 0930 and 0932 are proved once. For BIH-0930 the federal revenue law čl. 25 (which ends the application of rules on
the allocation of public revenue) and the federal rulebook čl. 5.11 (the fees are paid into the local budgets) were read in
addition. The federal Zakon o građevinskom zemljištu is not in `corpus/`; its text was looked at on the Government's register
only, where no clause on whether the fees are public revenue was found. MH-1195 ingests it and checks this.
