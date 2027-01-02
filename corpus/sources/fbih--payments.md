# Sources: Federation of BiH: payment services and electronic money

Part of `corpus/sources/fbih.md`. Banking, foreign exchange and AML acts are in `fbih--business.md`.

## Laws on payment services and electronic money (MH-3142)

Fetched 2027-01-01 by `scripts/corpus/fbih_payment_laws.py`, which checks the SHA-256 of each file. List page: `https://www.fmf.gov.ba/Content/Read/zakoni` (Federal Ministry of Finance, 'Zakoni').

| Act | File | sha256 | Articles |
|---|---|---|---|
| Zakon o platnim uslugama, 59/26 | `https://www.fmf.gov.ba/Content/Open/102950?n=Zakon_o_platnim_uslugama.docx` | `2d8b5865…` | 139 |
| Zakon o elektronskom novcu, 59/26 | `https://www.fmf.gov.ba/Content/Open/102948?n=Zakon_o_elektronskom_novcu.docx` | `3bd57704…` | 76: čl. 1 to 75 and čl. 5a |

- **Text.** Retyped copies headed with the gazette number, not gazette pages; the pages need a subscription and were not read. Glued words, and in the electronic money law sentences broken over two lines, were repaired; each repair and each oddity kept as printed is in `meta.json`.
- **čl. 5a of the electronic money law** (the postal operator's electronic money) stands in the law as first published, not through an amendment.
- **Dates.** The issue is of 5. 8. 2026. Both laws entered into force on 13. 8. 2026. The electronic money law names no other day of application (čl. 75). The payment services law applies 'nakon isteka šest mjeseci od dana njegovog stupanja na snagu' (čl. 139), about 13. 2. 2027.
  `validity.py` has no rule that counts months, so `applies_from` is recorded as unknown with the words. On that day the Zakon o platnim transakcijama 32/00, 28/03 ends (čl. 138; its ingest: MH-3146).
- **Amendments: none found.** Act lists of Službene novine FBiH on sluzbenilist.ba (`gazette_toc.py --gazette fbih --from 2026 --to 2026`), 101 issues, to 101/26 of 28. 12. 2026.
- **Implementing acts: none found.** Ordered: the Ministry's act on the payment order and the execution of payments, three months (payment services law čl. 136 st. 1); the Banking Agency's acts, six months (čl. 136 st. 3 and 4; electronic money law čl. 74).
  Searched: the same act lists, the Ministry's page and, on 2027-01-01, the Banking Agency's lists `https://www.fba.ba/bs/podzakonski-akti` (sections for banks, microcredit, leasing, factoring, restructuring, ombudsman, the Agency; none for payment institutions or electronic money),
  `/bs/podzakonski-akti-banke` and `/bs/propisi-u-pripremi` (drafts). The drafts include a Prednacrt Uputstva za popunjavanje izvještaja o mjenjačkim poslovima, platnim transakcijama, računima i tarifama naknada: a reporting instruction, not opened. The site sends its certificate without the intermediate; `banking_bylaws.fetch` handles it.

Acts seen in those lists that concern the same subject and belong to other issues:

| Issue | Act | Left to |
|---|---|---|
| 59/26 | Zakon o računima za plaćanje (`https://www.fmf.gov.ba/`, id 102949, sha256 `9e45f2ed…`) | MH-3419: ingested |
| 62/26 | Central Bank decision on the instant payment system | MH-3134 |
| 96/26 | Banking Agency decisions on fees on payment accounts, among them the comparative overview of fees for business users and interbank fees on card payments | MH-3419: text not found |
| 99/26 | Pravilnik o primjeni pojedinih odredbi Zakona o računima za plaćanje (Ministry of Finance) | MH-3419: ingested |
| 100/26 | Three instructions that end the instructions on accounts, on records of business accounts and on forced collection under the law on internal payments | MH-3146 |
