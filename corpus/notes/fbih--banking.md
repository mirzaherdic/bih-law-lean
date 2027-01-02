# Notes on single acts: Federation of BiH: the Banking Agency's acts on banks' customers, credit and organs, and on recovery plans, audit, disclosure and temporary limits

Part of `corpus/notes/fbih.md`, which names the other parts. Norm conventions: `corpus/conventions/banking.md`; sources: `corpus/sources/fbih--banking.md`.

## Restructuring of banks, part 1: norms (MH-3432)

Six acts of MH-3139 (`corpus/sources/fbih--bank-restructuring.md`) are extracted, 296 norms: the MREL Metodologija, the decisions on MREL, reorganisation plans, data for restructuring plans, resolvability and supervision. Conventions: `corpus/conventions/banking.md`.

- Metodologija: a numbered point is cited as a paragraph (3.4 is `čl. 3 st. 4`; 4.3.1, 4.3.2 and 4.4 are `čl. 4 st. 4`, `st. 5` and `st. 6`). Point 5.3 breaks off and states nothing, so it has a `no_norm` record; the formula of point 5.5 takes the combined buffer in full.
- Metodologija points 3.1 and 4.1 cite čl. 34 and 37 of the capital calculation decision 81/17. Decision 98/23 replaced it, and its čl. 34 and 37 regulate other matters (minority interests, qualifying capital of subsidiaries): a condition "reference as printed" says so.
- Supervision decision čl. 19 st. 1 gives an appeal against the decision 'iz odredbe člana 16.' (the written warning; the decision is that of čl. 17): a condition says so. Its čl. 18 st. 1 joins the two grounds for a reprimand with 'i'; the action keeps the word.
- Reorganisation plans čl. 10: each item of st. 3, 5 and 6 and of st. 4 has its own norm, because some bind or empower the Agency; points "1)" inside an item are in that item's norm.
- To compare in the candidate search: Metodologija 7.3 (no reduction of MREL for a possible contribution of the deposit insurance fund) with Zakon o bankama čl. 205 st. 2 tač. e, which makes the estimated amount of that fund a criterion.

## Complaints, the ombudsman, guarantors, interest and customers' information (MH-3416)

Acts in `corpus/fbih/`: `odluka-o-uslovima-i-nacinu-podnosenja-prigovora-klijenata-…` (complaints decision, 46/23), `pravila-o-uslovima-i-nacinu-postupanja-ombudsmena-…` (ombudsman's rules, 46/23), `odluka-o-uslovima-i-nacinu-postupanja-po-zahtjevu-ziranta-…` (guarantor decision, 31/18), `pravilnik-o-ombudsmenu-…` (46/18, 26/22), `odluka-o-izuzecima-od-cuvanja-bankarske-tajne` (81/17), `odluka-o-dodatnim-elementima-standardnog-informacionog-lista` (73/25), `odluka-o-minimalnim-zahtjevima-u-pogledu-sadrzaja-…` (62/14), `odluka-o-jedinstvenom-nacinu-obracuna-…-efektivne-kamatne-stope-…` (81/17).

**Errors of the text, recorded as printed with a condition**

- Ombudsman's rules: čl. 1 st. 4 and čl. 9 st. 4 cite čl. 7 for the provider's statement and its deadline (they stand in čl. 8); čl. 10 st. 4 cites the deadline of st. 2 (it stands in st. 3).
- 62/14 čl. 4 st. 5 and čl. 6 st. 2 put a duty on the 'korisnik finansijskih usluga' towards the 'korisnik'. The norms have the provider as addressee, because only the provider can charge the costs or hand over the forms. čl. 6 st. 2 cites 'člana (1) ove odluke' for st. 1.
- Complaints decision čl. 8 st. 2: 'neblagovremen i koji je podnesen od strane neovlaštenog lica'. Whether one ground is enough is left open in the norm.

**Places to compare in the search (leads, not findings)**

- A guarantor's request, guarantor decision and ombudsman's rules: the creditor's statement in 15 days (čl. 3 st. 5) or in 8 days, at most 15 if extended (čl. 10 st. 6, 7); the ombudsman's request for more documents in 15 days (čl. 3 st. 1) or without a deadline (čl. 10 st. 2); a guarantor who does not deliver them is deemed to have withdrawn (čl. 3 st. 3), or the ombudsman may ask the provider for them (čl. 10 st. 4).
- A complaint made without first writing to the provider: forwarded by the Agency in 3 working days (complaints decision čl. 5 st. 1), by the ombudsman 'bez odlaganja' (rules čl. 3 st. 2). Different bodies.
- Ombudsman's rules čl. 19 st. 2 (60 days from the start of mediation) and čl. 22 st. 4 (60 days from signing the contract, which the parties may extend); by čl. 18 st. 1 mediation starts with the signing.
- Notice of a changed interest rate: 15 days before it applies in 81/17 čl. 5 st. 4 and 62/14 čl. 9 st. 1 with čl. 4 st. 3; the Metodologija says only 'prije početka primjene'. To be read with the law on users of financial services.

**Reading notes**

- The additional elements of the information sheet (73/25) apply from 31. 3. 2026: every norm of čl. 2 and 3 carries `applies_from`. The numbered elements under a letter of čl. 2 st. 1 have no `tač.` form; the norm on the letter lists them all.
- The Metodologija has no numbered paragraphs, so its norms are `#metodologija`, `#metodologija.2`, … in the order of the text. `coverage.py` does not count an annex entry. It was compared by hand: outside the quotes stand only the titles, the lead-ins and the list of forms.

## Recovery plans, external audit, disclosure and temporary limits (MH-3420)

Acts in `corpus/fbih/`: `odluka-o-planovima-oporavka-banke-i-bankarske-grupe` (81/17, 48/21, 26/22), `odluka-o-eksternoj-reviziji-i-sadrzaju-revizije-u-banci` (81/17, 26/22), `odluka-o-objavljivanju-podataka-i-informacija-banke` (39/21), `odluka-o-privremenim-mjerama-za-ogranicavanje-izlozenosti-banke` (26/23 … 91/26), `odluka-o-privremenim-mjerama-za-ublazavanje-rizika-rasta-kamatnih-stopa` (79/22 … 98/25). The norms are written in `scripts/corpus/fbih_bank_decisions_norms.txt`.

**What applies when**

- **The interest-rate decision has not applied since 1. 7. 2026** (čl. 8 st. 3: until 30. 6. 2026; `validity.ends`). Every norm of it carries the condition 'no longer applies: applied until 30. 6. 2026'. Do not take its duties as current: a pair with another act needs a day before 1. 7. 2026 on which both applied.
- The decision limiting exposures applies until 31. 12. 2027 or until revoked (čl. 4 st. 2); every norm of it says so.

**References that no longer fit, recorded with a condition**

- Recovery plans čl. 6 st. 10 cites čl. 27 st. 5 of the law on banks for the capital buffers. Since 22/25 st. 5 is on additional capital requirements and the buffers are in st. 6.
- Audit čl. 2 st. 3 cites 'stav (1) tačka g)' for the ban on services, which 26/22 made tač. f). Audit čl. 2 st. 1 tač. g) cites čl. 16 beside čl. 13 for the information system audit; čl. 16 is on refusing the report.
- Disclosure čl. 19 st. 2 cites 'stava (1) ove odluke' for st. 1 of the same article.
- The interest-rate decision cites čl. 18 (stage 1), 19 (stage 2) and 20 (default) of the decision on credit risk. In the decision 100/25, applied from 30. 6. 2026, these are čl. 19, 20 and 21, so the numbers are read as those of its predecessor 44/19 (with 37/20, 35/25), which is not in `corpus/`. Its refs say '(44/19)'.

**Readings**

- Recovery plans: 'treba', 'trebaju', 'trebala' is an obligation with the condition 'the text says …: should'; 'mora' and 'dužna je' have none. What the plan must contain has the recovery plan as addressee.
- Exposure limit čl. 3 st. 1: the sum may not exceed 'iznos izdvojene izloženosti koja se smatra značajnom', which by čl. 2 tač. a) is an exposure over 100% of recognised capital. Read as a ceiling of 100%.
- Prilog 1 of the decision on recovery plans is cited as a whole (`#prilog-1`, …); `coverage.py` does not count an annex. Compared by hand: every indicator and footnote is in a norm. Prilog 2 to 5 are blank forms, not ingested.

**Places to compare in the search MH-3422 (leads, not findings)**

- Recovery plan every year (law čl. 132 st. 4 tač. a), at least every two years for a bank without critical functions (čl. 1 st. 5, under law čl. 132 st. 2), and by 30 September of the current year without an exception (čl. 20 st. 1).
- Recovery plans čl. 1 st. 4 tač. d) lets the Agency ask for a revision on the basis of a) or b), law čl. 132 st. 4 tač. d) on that of b) or c): the same grounds under other letters. čl. 20 st. 2 (two months) cites the law's b) and c), so čl. 1 st. 4 tač. c), 'other changes', has no deadline.
- Recovery plans čl. 18: the risk function coordinates the plan and does the stress tests (st. 1 tač. a), c)); the persons doing the one may not do the other (st. 2). Different persons of one function can satisfy both.
- Revised plan: 'naloži' (čl. 21 st. 2) without a deadline; law čl. 134 st. 4 two months, one more with approval, after the bank was heard.
- Assessment for the Agency's needs not accepted: the Agency 'može' have the auditor correct it or ask for another firm (audit čl. 16 st. 3); by law čl. 123 st. 3 it 'zahtijevati će' another firm. Report refused: only the law (čl. 122) lets the Agency appoint the auditor itself.
- Consolidated statements: report to the Agency by 31 May (audit čl. 17 st. 1); publication in the statutory deadline (st. 10), nine months by law čl. 124 st. 6.
- The same audit firm for three years (law čl. 119 st. 3) beside a yearly appointment by 30 September (audit čl. 4 st. 1).
- Shortened audit report: 'jednom ili više dnevnih novina' on the whole territory of BiH (audit čl. 17 st. 7), 'u jednim od dnevnih novina' (st. 11).
- Disclosure by 31 May (čl. 18 st. 4), audited statements within six months of the end of the year (audit čl. 17 st. 8).

## Credit, sale of placements, support measures, financial inclusion, insolvency, declaration of assets (MH-3417)

Acts in `corpus/fbih/`: `odluka-o-uslovima-za-dokumentovanje-…` (documentation decision, 85/23), `odluka-o-uspostavljanju-okvira-za-pracenje-kreditne-aktivnosti-…` (credit framework, 100/25), `odluka-o-kupoprodaji-plasmana-banke` (81/17, 86/20, 35/25), `odluka-o-posebnim-mjerama-za-podrsku-…` (support measures, 47/26), `odluka-o-mjerama-za-jacanje-finansijske-inkluzije-…` (91/26, 100/26) and `…-85-23`, `odluka-o-uslovima-kada-se-banka-smatra-nesolventnom` (16/23), `odluka-o-izjavi-o-imovinskom-stanju` (81/17).

**Errors of the text, recorded as printed with a condition**

- Support measures (čl. 3, 4, 5, 10) and 85/23 (čl. 5, 6, 7) cite 'člana 2. stav (1) tačka …', but their čl. 2 numbers no paragraph. The item is the one of čl. 2.
- Sale of placements: čl. 5 st. 1 tač. b cites 'člana 2. tačke d)' for st. 1 tač. d; čl. 6 st. 1 tač. c cites čl. 8 for financing, management and collection, but management and collection stand in čl. 9; čl. 15 st. 3 has 'porodaji' for 'prodaji'.

**Places to compare in the search (leads, not findings)**

- Sale of placements, who may buy: a legal person registered for collecting claims (čl. 2 st. 1 tač. j); only a bank or a licensed financial organisation for placements of users of financial services (čl. 3 st. 6); only a bank for unmatured placements (čl. 3 st. 2).
- Sale of placements, consent: čl. 3 st. 5, čl. 13 st. 1 and čl. 15 st. 1 ask for it in every sale; the 90 days before the contract stand only in čl. 7 st. 2, for a materially significant amount. The Agency decides in 30 days from a complete request (čl. 12 st. 1), and the contract follows within 60 days of the consent (čl. 13 st. 2), which can end before the 90 days do.
- Sale of placements čl. 14 st. 3: the debtor is informed in 30 days, with no event from which they run. Compare the law on users of financial services on the assignment of claims.
- Support measures čl. 3 st. 1 allows a combination of measures, čl. 4 st. 2 a moratorium only where tač. b) to f) are not applicable. Whether a moratorium can be combined is open.
- Support measures čl. 6 and 7 (a modification is significant; no UTP test for stage 2) against the decision on credit risk management.
- Credit framework čl. 10: ten years and 50.000 KM, for one loan and for the client's total in the bank. Mortgage and Lombard loans are outside it by čl. 2 tač. o and q.
- Financial inclusion: the monthly fee is at most 0,3% (85/23) and 0,2% (91/26) of the average net pay; 85/23 adds 'izračunatu na godišnjem nivou', whose meaning is not clear. Not a conflict: 85/23 ends on the day 91/26 begins to apply (28. 2. 2027).
- 85/23 čl. 2 tač. c cites the basic account of the Zakon o unutrašnjem platnom prometu, which ended on 13. 8. 2026 (`documentation/tier2/mh-2793.md`).
- Declaration of assets: čl. 1 names the supervisory board and the Agency as recipients, čl. 2 st. 1 the Agency through the bank; item 4 b) of the form asks for claims without repeating the threshold of 20.000 KM.

**Reading notes**

- The two decisions on financial inclusion carry their dates in `validity`; only the norms on entry into force repeat `applies_from`.
- In the credit framework, the numbered points under a letter (čl. 4 st. 2 tač. a, čl. 8 st. 3 tač. b) have no `tač.` form: they are in the norm of the letter or further norms on it.
- Prilog 1 and 2 of the decision on the sale of placements (forms) are not in the corpus; the norms of čl. 15 name them.
