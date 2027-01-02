# Notes on single acts: Federation of BiH: the Banking Agency's acts on banks' customers, credit and organs, and on recovery plans, audit, disclosure, temporary limits, outsourcing and ICT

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

## Outsourcing, and ICT systems and ICT risk (MH-3421)

Acts in `corpus/fbih/`: `odluka-o-upravljanju-eksternalizacijom-u-banci` (outsourcing decision, 75/22; 33 articles, 247 norms) and `odluka-o-upravljanju-informaciono-komunikacionim-sistemom-i-ikt-rizikom-u-banci` (ICT decision, 16/25; 57 articles, 396 norms). Every article was read; coverage by paragraph and item is complete without review records. The norms are written in `scripts/corpus/fbih_outsourcing_ict_norms.txt`.

**What applies when**

- The ICT decision applies from 31. 12. 2025 (čl. 57), the day by which banks had to align (čl. 56 st. 2).
- The outsourcing decision's deadlines to align are past: 31. 12. 2022 (čl. 32 st. 2) and, for existing contracts, 12 months from the entry into force of 29. 9. 2022 (st. 3). Its čl. 32 st. 1 repeals 81/17 'danom početka primjene', but no article names such a day.

**Errors of the text, recorded as printed (with a condition where the norm depends on it)**

- ICT čl. 5 st. 1 tač. a), b), c) cite 'člana 4. tačka a)', 'b)', 'f)' without the paragraph; they are those of čl. 4 st. 1.
- ICT čl. 4 st. 1 tač. f): the words 'uslove za njihovo provođenje, nadzire … i najmanje jednom godišnje analizira iste' are printed as the end of point 7). Read as applying to all seven acts.
- ICT čl. 25 st. 8 cites st. 6 for the pooled TLPT, which st. 7 describes.
- Outsourcing čl. 29 goes from p) to r); there is no q).

**Readings**

- Outsourcing čl. 4 st. 1: one permission whose conditions a) to f) must all be met.
- Outsourcing čl. 7 st. 3 allows material activities to go to points 1) and 2) of čl. 2 st. 1 tač. d). That natural persons (point 3) are thereby excluded is an inference, left in a condition.
- Outsourcing čl. 30 st. 4: the two grounds are joined by 'te ukoliko'. Whether both are needed is left open in the norm.
- The ICT decision cites the outsourcing decision in čl. 45, 47 to 50; each cited provision was read there and fits.

**Places to compare in the search MH-3422 (leads, not findings)**

- Ending a contract on material activities: notice to the Agency at the latest 30 days before 'raskid' (outsourcing čl. 28 st. 5); 'otkaz … sa trenutnim efektom' is among the measures of čl. 26 st. 6, and the Agency itself may order the end (čl. 21 st. 1 tač. f). The words differ: 'raskid', 'otkaz'.
- Law on banks čl. 77 st. 1 bans outsourcing licensed banking and financial services without an exception; outsourcing čl. 4 st. 2 allows cases laid down 'drugim zakonima i propisima i ovom odlukom', and čl. 6 tač. e) counts such activities as material.
- Law on banks čl. 77 st. 3 and 4: control functions may not be outsourced, except segments of internal audit with the Agency's consent; outsourcing čl. 4 st. 5 allows 'aktivnosti podrške kontrolnim funkcijama' and asks only for the notification of čl. 28.
- Law on banks čl. 76 st. 5 lets the Agency prohibit outsourcing on one ground (risks not adequately managed); outsourcing čl. 30 st. 4 adds 'te ukoliko' the exposure to one provider.
- TLPT: 'banka je dužna … najmanje jednom u intervalu od tri godine' (ICT čl. 25 st. 1), while the Agency determines which banks must do it (čl. 26 st. 2).
- ICT audit report by 31 March (ICT čl. 8 st. 4) and the audit decision's day for the yearly reports (31 May, čl. 17 st. 1); the audit decision's čl. 9 st. 4 calls it a separate report 'u skladu sa odlukama Agencije'.
- ICT audit every year by an external auditor (ICT čl. 8 st. 5); internal audit of high-risk material outsourcing every year, of all material outsourcing at least once in five years (outsourcing čl. 27 st. 1).
- Contracts on ICT services for priority functions: notification 'pravovremeno', respecting outsourcing čl. 28 to 30 (ICT čl. 45 st. 4), which allow the contract only after the Agency's notice (čl. 28 st. 3). A priority function (ICT čl. 2 tač. oo) and a material activity (outsourcing čl. 6) are defined differently.
- Policies to the Agency: the outsourcing policy 7 days after adoption (outsourcing čl. 31 st. 3); the ICT acts every year and immediately after a change (ICT čl. 53 st. 2), the ICT reports 7 days after adoption (st. 3).
- Data abroad: no storage in a state with lower data protection standards than BiH (outsourcing čl. 24 st. 4), beside the state data protection law of 2025 on transfers; protective copies and a local data centre in BiH (ICT čl. 34, čl. 36 tač. d).
- ICT čl. 2 defines 'dostupnost' (tač. l) and 'raspoloživost' (tač. ss) in nearly the same words, the one for information and processes, the other for assets.
- The Director's instructions due within 6 months of 13. 3. 2025 (ICT čl. 55) are not in the corpus.
