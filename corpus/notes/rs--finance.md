# Notes on single acts: Republika Srpska: taxes, contributions, companies, insolvency, state aid, free zones, microcredit, leasing, factoring and the development bank

Part of `corpus/notes/rs.md`, which names the other parts; moved here word for word.

## Закон о привредним друштвима Републике Српске (MH-303)

Act: `rs/zakon-o-privrednim-drustvima` (127/08 with 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25)

- **Text**: consolidated here (`scripts/corpus/company.py`, entry `rs-companies`; 291 edits in `scripts/corpus/amendments/rs-zakon-o-privrednim-drustvima.json`), in Cyrillic as the gazette prints it; article ids are Latin (`čl. 416đ`). Sources and their gaps: `corpus/sources/rs--finance.md`, "Company law (MH-303)".
- **Structure**: general čl. 1–47; ortačko društvo čl. 48–84; komanditno čl. 85–98; d.o.o. čl. 99–178; a.d. čl. 179–337; liquidation čl. 338–356; connected companies čl. 357–367; reorganisation čl. 368–432; large property čl. 433, 434; dissenting shareholders čl. 435–437; squeeze-out čl. 438–440; fines čl. 441; final čl. 442–446.
- **As printed**: no item г) in čl. 165 st. 2 and čl. 323 st. 2; no title on čl. 231, 329, 421.
- **Leads, not searched** (seen at ingestion):
  - squeeze-out: default interest runs from the delivery of the court's decision to the company (čl. 438a st. 3) or from the entry in the register (čl. 438v st. 7);
  - čl. 210 st. 6: 'Дивиденда из става 3. тачка г)', but since 67/13 the dividend is item д) and г) are the statutory reserves;
  - fine: čl. 441 st. 1 е) punishes not paying 'најмање половину новчаног дијела' and cites čl. 107 st. 1, but the half and its due dates are in čl. 107 st. 2, which applies only from 5.000 KM; st. 1 (at least 1 KM) knows no half. The other references of čl. 441 were not all checked against the amended articles.
- **Norms (MH-2575, MH-2576)**: the whole law, čl. 1 to 178 (791 norms) and 179 to 446 (1423), every paragraph and list item. Written by hand in `scripts/corpus/rs_companies_norms/`; change them there and run
  `rs_companies_norms.py`, never in `norms.jsonl`. Conventions: `corpus/conventions/company.md`. The lists of čl. 11 st. 2, 34 st. 1 and 78 st. 2 join their items by 'и'; each item has its own norm with a condition that says so.
- **References that do not fit, čl. 179 on (MH-2576)**, kept as printed (in brackets what the subject suggests): čl. 247 st. 6 (st. 4; the reports are in st. 5); čl. 274 st. 2 (čl. 272 st. 5 and 6; the content and materials are in st. 2, 9 and 10); čl. 318 st. 2 а) (čl. 272 st. 5; st. 2);
  čl. 407 (čl. 391 'став 1'; it has one paragraph); čl. 416 st. 6 (applies 'ст. 1. до 6.', itself included); čl. 435 st. 8 (the request 'из става 4'; st. 1 and 3); čl. 441 st. 1 е) (čl. 187 st. 3; the half is in st. 4) and п) (čl. 348; the report and final balance are in čl. 350), st. 3 љ) (čl. 278; perhaps 268).
- **Leads from čl. 179 on (MH-2576), for MH-83, not searched**:
  - repeated general meeting: at the latest 15 days after the postponement (čl. 283 st. 2), but the call goes out at the latest 30 days before an annual and 15 before an extraordinary meeting (čl. 272 st. 1), with no rule for a repeated one;
  - simplified reduction of capital: the rules protecting creditors do not apply (čl. 262 st. 3, 263 st. 1), yet čl. 262 st. 4 and 263 st. 3 apply čl. 261, whose st. 2 forbids registration before the creditors' claims of čl. 259 are met;
  - dividend day: the management board sets it when the founding act does not (čl. 213 st. 1), or only when the founding act authorises it (čl. 304 st. 1 и);
  - vacant place on the management board: co-optation (čl. 302 st. 2) next to election by the general meeting (čl. 281 st. 1 ђ, 300 st. 1);
  - a decision enters into force on the day it is taken (čl. 290, 331 st. 1), but one on the matters of čl. 435 st. 1 only when the dissenting shareholders are paid (čl. 435 st. 5; perhaps the special rule);
  - liquidation: a known creditor has at least 120 days to report a claim (čl. 341 st. 2 б), while claims are precluded 30 days after the last public notice (čl. 342 st. 3 а), which does not leave known creditors out;
  - squeeze-out: the money goes on a bank account or is guaranteed before the meeting (čl. 438a st. 4) and is paid to the account of the Central Registry (čl. 438v st. 6), perhaps two steps;
  - čl. 416đ st. 13: no report is due 'у случајевима из ст. 5. и 12.', though each of them drops only one of its two parts (st. 3);
  - čl. 322 st. 3: the audit committee of a joint-stock company is dismissed by the 'скупштина чланова друштва', but elected by its general meeting (st. 1) and dismissed 'на исти начин' (st. 4);
  - lists joined by 'и' whose items look like alternatives: čl. 204 st. 6, 295 st. 1, 296, 329, 358 st. 1.
- **More leads from the extraction (MH-2575), for MH-83, not searched**:
  - amending the members' agreement: two thirds of the votes (čl. 141 st. 2) or only unanimously (čl. 168 st. 3);
  - deciding on a member's request to leave: two months from delivery (čl. 174 st. 3) or 60 days from receipt (čl. 175a st. 1, after which the member may sue);
  - repeated assembly convened by the minority within seven days (čl. 134 st. 7) next to an invitation at least seven days before the session (čl. 135 st. 2) and a repeated assembly at the earliest after ten days (čl. 139 st. 2);
  - the assembly (čl. 132 items в, е) and the director or management board (čl. 152 st. 1 items е, ж) are both competent for the day of acquiring the right to a part of the profit and of its payment, and for giving the procuration; both only if the founding act does not say otherwise;
  - session without convening: all members attend (čl. 135 st. 5), or those present agree and the absent do not oppose in writing (čl. 137);
  - no public offer of shares in a limited liability company (čl. 112 st. 2) next to trading them on a stock exchange (čl. 114 st. 9); shares in the Central Registry are freely transferable (čl. 110 st. 6) next to the duty to offer them first to the company (čl. 121 st. 1);
  - transfer of a share effective from the entry in the Central Registry (čl. 110 st. 8) or towards the company from receipt of the notice (čl. 123 st. 2);
  - limitation of the company's claims against partners: six months and ten years (čl. 47 st. 3) or three years from registration of the transfer (čl. 74 st. 2 and 3; perhaps the narrower rule);
  - time for the action on exclusion: exclusion by the assembly three months (čl. 175v st. 10), by the court six months (čl. 175d st. 2); perhaps only two different cases;
  - gap: čl. 99 st. 5 says what happens above 50 and up to 100 members, not above 100, nor before the year has passed;
  - čl. 11 st. 5: once the registration is null and void 'чланови и акционари' are liable jointly and severally, partners are not named;
  - čl. 441 st. 1 а) punishes not registering a business unit and cites čl. 3; the duty is now in čl. 3a st. 3;
  - outside the act: the notarial forms of čl. 7 st. 3 to 5 and čl. 123 st. 1 next to the RS law on notaries and the registration law; the inspection within 45 days of čl. 6 st. 2.

## Zakon o stečaju and Zakon o likvidacionom postupku (MH-2322)

Acts: `rs/zakon-o-stecaju`, `rs/zakon-o-likvidacionom-postupku`

- **Norms**: every paragraph and list item, written by hand in `scripts/corpus/rs_insolvency_norms/`; change them there and run `rs_insolvency_norms.py`. Conventions: `corpus/conventions/insolvency--rs.md`.
- **References that do not fit, as printed** (bankruptcy law; in brackets what the subject suggests): čl. 52 st. 5 (čl. 34 'stav 5'; the article has only items); čl. 87 st. 1 (čl. 21 st. 3, on hearing the debtor);
  čl. 92 st. 1 (čl. 186 to 195; realisation is in čl. 157 to 165); čl. 112 st. 7 (st. 3; the request is in st. 5); čl. 130 st. 2 (čl. 127 st. 2; čl. 129); čl. 151 st. 8 (audit of st. 6; st. 5); čl. 172 st. 6 (st. 2 and 4;
  st. 5); čl. 183 st. 4 (čl. 128, employment contracts; čl. 182) and st. 18 (čl. 190, 191); čl. 241 st. 1 (čl. 186; čl. 240); čl. 256 st. 2 tač. 3 (čl. 239); čl. 273 st. 2 (čl. 267 st. 1 tač. 4; čl. 269 st. 4).
  The quote and `refs` keep the printed number.
- **čl. 99 st. 2 tač. 4** has 30 days where čl. 53 st. 6, 56, 58, 102 and 290 have 60, and ends with words of a penal provision. Read in MH-2354 as a drafting slip: it says what the ruling contains, and nobody has to act within 30 days.
- **Company law čl. 338–355** (127/08, never amended) still regulates voluntary liquidation of companies beside the later and wider liquidation law; the four differences are BIH-3713 to 3716, the rest is in `documentation/leads/mh-2354-insolvency.md`.
  Decided in MH-2462 for all four: the liquidation law did not replace those articles, so the earlier special law and the later general one leave the pairs open. Grounds: čl. 61 repeals only 64/02; čl. 338 stands,
  untouched by the amendments of 82/19, 17/23 and 45/25; the banks law čl. 264 st. 1 applies both laws side by side. An inference: prove as controls that nothing collides if the liquidation law replaced them, or if its
  čl. 6 tač. 4 and 10 (liquidations laid down by other laws) covered them.
  All four certified in MH-2545.
- **Decided in MH-2461**: bankruptcy law čl. 126 st. 5 (BIH-3710) and liquidation law čl. 26 st. 5 (BIH-3712) proved once, certified in MH-2543; 'okončanje' of a procedure is its end by the ruling of čl. 48, not the end of the sale. Liquidation law čl. 24 st. 2 tač. 2 to 4
  (BIH-3711) rejected: the certificates follow the official record, also when tax is owed (tax procedure law čl. 17), and the Tax Administration must give a court the data (čl. 4 st. 3 tač. 2).
- **Decided in MH-2478**: bankruptcy law čl. 101 st. 2 and 5 (BIH-3794) rejected: st. 5 is the narrower rule, and čl. 221 has the same pair. Čl. 256 st. 1 (BIH-3795) rejected: čl. 15 tač. 27 and 28 make čl. 255 the
  jurisdiction at the centre of business and čl. 256 the one at a unit. Both as in the FBiH and Brčko laws (`corpus/notes/fbih--insolvency.md`).

## Decrees on state aid (MH-2207)

Acts: `rs/uredba-o-namjeni-kriterijumima-i-uslovima-za-dodjelu-drzavne-pomoci-u-republici-srpskoj` (P), `rs/uredba-o-dodjeli-drzavne-pomoci-privrednim-subjektima-za-obavljanje-javnih-usluga-od-opsteg-ekonomskog-interesa` (S), `rs/uredba-o-uslovima-i-postupku-za-dodjelu-drzavne-pomoci-male-vrijednosti-de-minimis-pomoc` (M), `rs/uredba-o-nacinu-i-postupku-prijavljivanja-drzavne-pomoci-u-republici-srpskoj` (N), `rs/uredba-o-metodologiji-izrade-godisnjeg-izvjestaja-i-popisa-dodijeljene-drzavne-pomoci-u-republici-srpskoj` (R)

- Language: P, S, M (111/20) and N (105/13) are the Cyrillic edition of the gazette, R (54/14) the Bosnian one in Latin.
- Structure of P, S and M: paragraphs '(1)', items '1)', sub-items '1.' ('подтачка') and, in P čl. 15 st. 1, dashes. N čl. 9 st. 1 has items 'а)', 'б)', 'в)'. Forms are the entries `Prilog 1` (N) and `Prilog 1` to `Prilog 3` (M).
- N and R were written under 10/12 before 39/20 amended the state law; P, S and M cite both.
- **Leads** (seen at ingest, not searched): S čl. 9 (approval of compensation goes through the Ministry within 30 days) next to N čl. 9 st. 1; P čl. 2 (sizes of undertakings) next to the RS law on small and medium enterprises, which is not in `corpus/rs`; R čl. 3 st. 3 (data by 15 May) next to S čl. 9 st. 7 and čl. 18 st. 1 (by 30 April); M čl. 7 st. 1 (200.000 euro) next to S čl. 13 st. 1 (500.000 euro) and the later FBiH and state de minimis rules (22/25, 70/26).
- **Norms (MH-2221)**: S 108, M 93, N 30, R 70, every paragraph and item linked; P is MH-2222. Read as printed: M čl. 9 st. 3 says 'из става 2. ове уредбе' for the paragraph of the same article; S čl. 8 st. 2 says 'износ накнаде' where the 10% can only
  mean the excess; the columns of M Prilog 3 are numbered 1 to 9, 11, 12.
- **More leads from the extraction (MH-2221), not searched**:
  - S čl. 10 st. 1 wants items 1) to 5) met cumulatively, but item 4) (chosen by procurement) and item 5) (not chosen by procurement) exclude each other;
  - S čl. 18 st. 1 (de minimis data by 30 April) next to M čl. 14 st. 2 (15 days from the grant); S čl. 18 st. 3 (20 days to answer the Council) next to M čl. 15 (30 days);
  - S čl. 14 st. 1 tač. 4 (no de minimis aid to road carriers of goods) next to M čl. 7 st. 2 (100.000 euro), each for its own aid; S čl. 16 st. 3 next to M čl. 16 st. 2 on cumulation;
  - N čl. 2 st. 1 and R čl. 2 st. 1 (grantors are bodies and public enterprises) next to S čl. 3 st. 3, M čl. 4 st. 1 and the state law čl. 3 st. 2 (every legal person that grants aid);
  - N čl. 9 st. 1 lists no decision refusing aid; its 30 days have no starting point, S čl. 9 st. 2 counts them from receipt; N čl. 4 st. 1 sends the applicant to the form of the Council of Ministers' decision 64/13;
  - M čl. 13 st. 1 asks for a statement on de minimis aid, its form (Prilog 1) also for other state aid; M čl. 11 tač. 7 prints 'или' only between sub-items 3. and 4.

## Decree on the purpose and criteria of state aid: norms (MH-2222)

Act: `rs/uredba-o-namjeni-kriterijumima-i-uslovima-za-dodjelu-drzavne-pomoci-u-republici-srpskoj` (111/20)

- The norms are written in `scripts/corpus/rs_state_aid_norms.txt` and expanded by `rs_state_aid_norms.py`; change them there, never in `norms.jsonl`.
- Read as printed, said in `conditions` or `action`: '3 mW' of wind capacity (čl. 90 st. 3, 92 st. 1) as 3 MW; 'налог за санацију' after a negative decision (čl. 30 st. 5), where recovery would be expected; 'LPG' for liquefied natural gas (čl. 93 st. 2 tač. 2).
- **Leads** (seen at extraction, not searched; for MH-2224):
  - čl. 28 st. 5 bars rescue and restructuring aid to steel undertakings; čl. 103 allows restructuring aid to a steel undertaking in difficulty;
  - čl. 12 st. 4: the 10% increase needs a development index of 50% to 75%, the 20% one an index below 75%, so the ranges overlap;
  - čl. 36 st. 2: the Council must approve the simplified restructuring plan within six months of the first instalment, while čl. 36 st. 1 lets the beneficiary submit a plan until the aid ends (up to 18 months, čl. 34 st. 1);
  - čl. 22 st. 4 asks for one of four conditions for intangible assets, čl. 10 st. 9 for all four;
  - references: čl. 91 st. 2 to the competition 'из члана 90' (it is in čl. 89; čl. 90 is aid without one), čl. 114 st. 2 to st. 1 tač. 1 for the catchment area (it is in tač. 3);
  - čl. 89 st. 8 explains negative prices as a production price above the market price;
  - čl. 28, 34, 36, 38 to 41 and 43 to 45 give the State Aid Council, a state body, powers and duties in an entity decree (compare the state law's list of its powers).

## Закон о слободним зонама Републике Српске (MH-2256)

Act: `rs/zakon-o-slobodnim-zonama-republike-srpske` (15/21)

- **Norms**: all 34 articles, every paragraph and list item (96), written by hand in `scripts/corpus/entity_free_zones_norms.txt` (with the FBiH law's); change them there. Conventions: `corpus/conventions/tax.md`.
- **Structure**: scope, aim, terms čl. 1–8; founding and the Government's consent čl. 9–16; state decisions, rulebook, managing company, start čl. 17–20; business in the zone čl. 21–27; reports and end čl. 28, 29; supervision, fines, final provisions čl. 30–34.
- **Leads, not searched** (seen at extraction; state law = 99/09, `state/zakon-o-slobodnim-zonama-u-bosni-i-hercegovini`):
  - the leads on management, contract, rulebook, fines, report and refusal of the FBiH law (`corpus/notes/fbih--trade-and-tourism.md`) arise here too: čl. 9 st. 2, 18 st. 1, 19 st. 1 and 3, 31, 28 st. 2, 16 st. 3;
  - indirect taxes: čl. 26 (no quantitative limits; VAT, duty on goods released to the market; free trade between users) and čl. 27 st. 3 (VAT reliefs apply to imports and to trade within the zone) next to the state VAT law and customs law 58/15,
    and to the state's competence for indirect taxation;
  - places: motorway, main road, river port, airport, main railway line 'and similar places' (čl. 5 st. 1); separate parts only if they form one functional whole (čl. 5 st. 3), which the state law čl. 3 st. 2 does not ask;
  - activities must not endanger 'безбједност Републике Српске' (čl. 8); state law čl. 4: the security of the country;
  - users: legal persons and entrepreneurs (čl. 7); state law čl. 2 st. 3: also natural persons;
  - čl. 16 st. 4 bars an appeal against the 'рјешења' of st. 2, which speaks of a proposal; no provision gives the Government a time limit (FBiH čl. 13 st. 3: 30 days);
  - čl. 13 st. 4: the ministry checks ex officio the local consent (čl. 12 st. 2 tač. 7) that the founder must attach (čl. 13 st. 3 tač. 7); čl. 32 names the report rulebook otherwise than čl. 28 st. 4.

## Rulebooks on free zones (MH-2257)

Acts: `rs/pravilnik-o-kriterijumima-za-ocjenu-ekonomske-opravdanosti-osnivanja-slobodne-zone` (54/21),
`rs/pravilnik-o-sadrzaju-izvjestaja-o-poslovanju-slobodne-zone` (87/21)

- **Norms**: 15 and 12, every paragraph and list item linked or covered, written by hand in `scripts/corpus/rs_free_zone_rulebooks_norms.py`; change them there. The form of 87/21 is `Prilog`, cited whole (one norm per table, one for the declaration, one for the footnote).
- **54/21**: a zone is justified only if all five criteria are positive (čl. 8): over 3 million KM of investment, 1 million of it in the first year (čl. 3); development of the area or of firms outside the zone (čl. 4); 100 workers in two years (čl. 5); technology (čl. 6); 50 % exported (čl. 7).
- **Leads, not searched** (law = RS law on free zones 15/21; state law = 99/09):
  - report: by the end of March (87/21 čl. 3 st. 1), as the state law čl. 14 st. 1; the law čl. 28 st. 2 gives 90 days after the year, which is 31 March, but 30 March in a leap year; the law čl. 31 tač. 3 fines by the 90 days;
  - the fixed thresholds of 54/21 čl. 3 and 5 are not in the law čl. 14 st. 1, which asks for 'positive effects', nor in the state law čl. 7 st. 2: whether 'детаљније уређује' covers them;
  - 54/21 čl. 9 applies the same criteria (investment in the zone's first year, 100 workers in its first two years) to a change of the boundaries of a zone already at work;
  - 54/21 čl. 5: items 1) and 2) are joined by a comma only, čl. 4 by 'или'; čl. 7 'најмање 50%', the law čl. 14 st. 1 'прелазити најмање 50%';
  - 87/21 čl. 2 tač. 6 asks for the founder's stamp without exception, the form's footnote not from natural persons; the law čl. 19 st. 5 lets the founder manage the zone itself, 87/21 čl. 3 st. 1 knows only a report through the managing company.

## Zakon o poreskom postupku, Zakon o porezu na dobit and Zakon o porezu na dohodak: norms (MH-75)

Acts: `rs/zakon-o-poreskom-postupku-republike-srpske`, `rs/zakon-o-porezu-na-dobit`, `rs/zakon-o-porezu-na-dohodak`

- Conventions: `corpus/conventions/tax.md`, the MH-75 entry. In the procedure law čl. 34, paragraph (6) is printed inside the line of paragraph (5), so
  its norm sits on `čl. 34 st. 5`. Čl. 48 st. 3 prints 'od dana otpočinjanja' where 'do dana' is meant; the norm reads it as the latest day and says so.
- Leads for the candidate search (MH-77), read in the text but not searched or decided:
  - Procedure law: a change of the main place of business is reported by the end of the year (čl. 34 st. 5) or within eight days (čl. 35 st. 3, 4). A
    return may be amended within one year (čl. 48 st. 2) or, 'izuzetno', until limitation (st. 6). A certificate is due in eight days, silence counts as
    refusal after 15 (čl. 17 st. 2, 4). Collection ends when the taxpayer is deleted from the register (čl. 64 st. 3), a ground čl. 65 does not list.
    Čl. 112 st. 2 tač. 3 fines conduct in a field control but names documents for an office control. Čl. 117 st. 1 tač. 1 fines the debtor's debtor and
    speaks of 'svom dužniku' and 'njegovog dužnika', the reverse of čl. 69 st. 1 tač. 3.
  - Income tax: **čl. 44 sets no tax for an income over 30,000,000 and up to 40,000,000 KM** (tač. 4 ends at 30, tač. 5 starts at 40 million). A net
    capital loss is deducted from income (čl. 41), while čl. 40 st. 4, 5 let a loss on investment property cover only gains of the same kind.
    References that miss: čl. 39 st. 8 (to st. 5; the price of securities is in st. 7), čl. 71 tač. 1 (to čl. 10 st. 10; the rulebook is in st. 12).
  - Profit tax: čl. 61 tač. 2 refers to čl. 12a st. 8; the depreciation rulebook is in st. 9.

## Zakon o doprinosima (MH-2323)

Acts: `rs/zakon-o-doprinosima`

- **Conventions**: `corpus/conventions/tax.md`, and the FBiH Zakon o doprinosima: who is liable is a `definition` of the `taxpayer (obveznik doprinosa)`, one per item. New addressees:
  `payer of contributions (uplatilac doprinosa)`, `contribution base (osnovica doprinosa)` with `percent` or `percent_min` of the average gross wage,
  `contribution rate (stopa doprinosa)` with `rate_percent`. `day_of_month` is a monthly due day. Provisions an amending law wrote say so in `conditions`.
- **Candidate search** (MH-2349, `documentation/leads/mh-2349-rs-contributions.md`): BIH-3591 to 3600; every lead seen at extraction is answered there.
- **References as published**: čl. 19 tač. 7 cites 'člana 6. stav 1.'; čl. 6 has one paragraph with nine items, and item 1 (youth cooperatives) is meant. Čl. 14 and 18 cite items of čl. 8 and 3 without the paragraph.
- **One amount**: 'najniža plata' (čl. 16a) and 'najniža bruto plata' (čl. 10a) are both the lowest wage of ZOR čl. 127, which includes tax and contributions (čl. 121 st. 1).

## Zakon o registraciji poslovnih subjekata u Republici Srpskoj: norms (MH-81)

Act: `rs/zakon-o-registraciji-poslovnih-subjekata-u-republici-srpskoj`

- Conventions: `corpus/conventions/company.md`. 593 norms. čl. 50 is deleted; čl. 39 and 41 have no item v). Many items (đ, ž, lj, nj, ć) have no `tač.` form.
- References that do not fit: čl. 64 st. 1 cites čl. 30 st. 2 and 3, but čl. 30 has no paragraphs (the data meant seem to be those of čl. 63), and the two `refs` lead nowhere; čl. 77 st. 3 and 5 cite st. 1
  for the notice and the time limit, which are in st. 2.
- As printed: čl. 27 st. 1 v) and d) are the same item, čl. 39 g) and e) nearly so; čl. 22 k) and l) overlap.
- Leads for the candidate search (MH-83), read in the text but not searched or decided:
  - čl. 73 st. 3 gives 15 days from publication on the website and at most 60 days for a request to delete an unfounded entry; čl. 74 st. 2 lets the same person start that procedure within one year.
  - čl. 77 st. 2 and 5: the hearing within eight days, 'and at the latest' 30 days after the request.
  - čl. 32a st. 2 v) names only čl. 32 st. 1 b) for the proof of settled direct taxes, which čl. 32 st. 1 a) also requires.
  - čl. 72 st. 1: a change occurs on the day the decision on it becomes final; FBiH čl. 67 st. 1 and Brčko čl. 70 st. 1 say the day the decision is made.
  - The Agency's role and the court's full examination (čl. 6, 11, 13) against the state law čl. 7 st. 4 and čl. 17 st. 2: see `corpus/notes/state--registers-and-travel.md`.

## Zakoni o mikrokreditnim organizacijama, lizingu, faktoringu, štedno-kreditnim organizacijama i Investiciono-razvojnoj banci (MH-3151)

Acts: `rs/zakon-o-mikrokreditnim-organizacijama` (64/06, 116/11, 67/26), `rs/zakon-o-lizingu` (70/07, 116/11), `rs/zakon-o-faktoringu` (123/20, 26/21),
`rs/zakon-o-stedno-kreditnim-organizacijama` (93/06), `rs/zakon-o-investiciono-razvojnoj-banci-republike-srpske` (56/06, 28/13, 63/24, 67/26)

- **Texts and sources**: `corpus/sources/rs--banking.md`. The microcredit law is in Latin letters, the others in Cyrillic; article ids are Latin. Items are lettered in Cyrillic order (а, б, в, г, д, ђ), also in the Latin text (a, b, v, g, d, đ): `čl. 49b`, `čl. 49v`, `čl. 49g`.
- **Dates**: the 67/26 changes of the microcredit law apply from 1 January 2027, with the law on payment services; those of the development bank law from the eighth day after 21 July 2026.
- **Supervisor**: the Banking Agency for microcredit, leasing and savings organisations, and for the development bank only in čl. 11a; the Securities Commission (Комисија) for factoring.
- **Paragraphs**: microcredit čl. 21 and leasing čl. 8 open with a paragraph without a number, before "(2)". Development bank čl. 16 has (1), (3), (4).
- **The linter** reads 316 chains in the five acts and reports none.
- **Leads, not searched** (seen at ingestion):
  - Microcredit čl. 49a st. 2 punishes the responsible person for the offences 'of st. 2 of this article', itself; the offences are in st. 1.
  - Microcredit čl. 49 st. 1 sets one fixed fine of 100.000 KM, and none for the responsible person (st. 3 covers st. 2 only); compare the RS law on misdemeanours. Čl. 48 punishes the same conduct as a crime.
  - Microcredit čl. 16 st. 1 and 3 (only microcredit; no deposits) and čl. 25 st. 5 to 7 (electronic money, payment services, insurance agency).
  - Microcredit čl. 25 names the law on companies; čl. 26, 28 and 33 still the law on enterprises.
  - Development bank čl. 9 st. 3 cites the principles of čl. 8 st. 2, which are in st. 3. Čl. 11a allows it to take deposits and make payments since 63/24: compare the law on banks on who may do so. Čl. 23 no longer says who distributes the profit.
  - Savings organisations čl. 71 st. 1 fines conduct in more than twenty items; its amounts are still those of 2006, while 116/11 raised those of microcredit and leasing.

## Banking Agency's decisions on bank restructuring: norms (MH-3414)

All twelve decisions of MH-3133 (`corpus/sources/rs--banking.md`) are extracted, 504 norms; conventions: `corpus/conventions/banking.md`.

- The write-down decision (106/25) and the bridge bank decision repeat much of the law (čl. 229, 243, 249). The valuation decision čl. 18 and 19 repeat čl. 257.
- Čl. 11 st. 2 of the write-down decision prints the base ('укупних обавеза, укључујући регулаторни капитал …') in item 5 only; it is read with all five percentages. In 2026 only the 8 % applies (`percent_min`).
- Reorganisation plans čl. 7: points printed "1." inside an item are in that item's norms; a point that forbids, permits or binds someone else has its own.
- References as printed that miss: asset management company čl. 3 st. 4 (tač. 4 and 5), čl. 4 st. 4 and čl. 5 st. 5; MREL čl. 3 st. 9; counterparties čl. 5 st. 5; sale čl. 7 st. 8 cites st. 5 (equal offers) where st. 6 holds the conditions.
- The asset management company decision čl. 7 st. 2 puts the duty to translate on 'банка', not on the company.

Leads seen while reading, none examined (candidate search: MH-3415):

- Insolvency decision čl. 3 st. 1: an insolvent bank's licence is withdrawn and bankruptcy requested without exception; Zakon o bankama čl. 272 st. 2 does so only if the conditions for restructuring are not met.
- Insolvency decision čl. 2 st. 1: a bank whose assets equal its liabilities is neither solvent nor insolvent.
- Write-down decision čl. 11: st. 1 tač. 6 allows a contribution instead of write-down, st. 3 forbids direct use of the funds for covering losses or recapitalisation.
- Control decision: čl. 9 st. 14 gives an appeal against conclusions interrupting the control, čl. 10 st. 5 none against the conclusion rejecting remarks.

## Banking Agency's acts on reports, interbank fees, the register, the statement of assets and the Investment-Development Bank: norms (MH-3424)

All six acts are extracted, 127 norms (`scripts/corpus/rs_banking_reports_norms.txt`, written by `rs_banking_customers_norms.py`); source record: `corpus/sources/rs--banking.md` (MH-3130); conventions: `corpus/conventions/banking.md`.

- Bank reports čl. 3 cites points "овог члана" that are in čl. 2; the norms cite čl. 2. Čl. 2 st. 2 says "из става 1. ове одлуке" for st. 1 of that article.
- The supervision decision (43/25) repeats much of the law on banks čl. 190 to 194. Čl. 14 st. 4 says "овим законом" in a decision.

Leads seen while reading, none examined (candidate search: MH-3426):

- Bank reports čl. 3: for the last quarter, st. 1 gives until 5 March (final data), st. 2 until 31 January (preliminary data), and st. 3 gives 30 days for its quarterly reports, which include tač. 1, 2 and 27 of both.
- Register: čl. 1 (and the law on banks čl. 27 st. 1) covers representative offices, but čl. 2 and 3 prescribe no data on them; the law's st. 2 asks for the address, which čl. 2 does not name.
- Statement of assets: čl. 3 st. 2 makes the data a business secret; compare the delivery to the general meeting, čl. 5 st. 1 (law on banks čl. 75 st. 3).
- Supervision decision čl. 5 st. 1: minutes of off-site supervision 'only when' irregularities are established; the law on banks čl. 193 st. 2 excepts irregularities the bank itself reported.
- Supervision decision čl. 10: no act is prescribed when the objection is unfounded (law on banks čl. 194 st. 3: a conclusion); čl. 10 st. 2 counts from the delivery of the objection, the law from its receipt.
- Supervision decision čl. 14 st. 3 to 5: a bylaw limits the administrative dispute (no delay of enforcement, no full jurisdiction, compensation only); compare the law on administrative disputes.

## Banking Agency's decision on information systems and ICT risks: norms (MH-3425)

All 54 articles of the decision 42/25 are extracted, 365 norms; conventions: `corpus/conventions/banking.md`. It applies from 1 April 2026 and replaced 116/17, which is not in the corpus.

- References as printed that miss: čl. 32 st. 4 cites st. 2 tač. 7 for the incident response procedure, which is tač. 6; čl. 50 st. 3 cites st. 1 for the protocol, which st. 2 sets up.
- Čl. 25 st. 3 prints 'неадекватног и непрекидног обезбјеђивања' ("inadequate and continuous provision"), kept as printed with a condition.
- Its references to the outsourcing decision (`rs/odluka-o-upravljanju-eksternalizacijom` čl. 8, 9, 10, 12 to 17) and to Zakon o bankama čl. 2 tač. 34 and 35 were read there and fit. That decision has no norms yet.

Leads seen while reading, none examined (candidate search: MH-3426):

- Čl. 8 st. 7: the bank submits the ICT audit report by 30 April; the decision on external audit in banks čl. 12 st. 1 gives five months for the report on the audit of the information system.
- The decision on external audit in banks still refers to the replaced decision 116/17, also for the conditions of consent to the auditor of the information system (čl. 3 st. 2); 42/25 only bars an auditor whose last report the Agency did not accept (čl. 8 st. 3). The governance decision čl. 39 st. 8 cites 116/17 too.
- Čl. 54 st. 3 aligns contracts concluded before the entry into force; contracts concluded between that day and 1 April 2026 are not mentioned.
- Čl. 2 tač. 52 defines 'општи подаци' as personal or sensitive data; čl. 25 st. 1 tač. 2 sets them against 'личним или другим осјетљивим подацима'.
- Čl. 2 tač. 36 defines 'озбиљна сајбер пријетња', a term the other articles do not use; they say 'значајна сајбер пријетња' (čl. 32 to 34), for which čl. 33 st. 2 has its own criteria.
- Čl. 37 st. 10 has 'надлежна тијела' issue certificates on TLPT without naming them.
