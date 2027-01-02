# Sources: Federation of BiH: internal payments, cash payments, payment transactions

Part of `corpus/sources/fbih.md`, which names the other parts.

## Internal payments, cash payments and payment transactions (MH-3146)

Text: the Federal Ministry of Finance's Word files, linked from `https://www.fmf.gov.ba/Content/Read/zakoni` as `/Content/Open/<id>?n=<file name>`; the server answers only a request that names that page as `Referer`. The gazette pages need a subscription; none was read. Recipe: `scripts/corpus/fbih_internal_payments.py`. Act lists of Službene novine FBiH read 2000 to 101/26.

| Act (folder in `corpus/fbih/`) | Gazette | File | Status |
|---|---|---|---|
| `zakon-o-unutrasnjem-platnom-prometu` | 48/15, 79/15 (correction), 4/21 | 100979 | **Ingested**, unofficial consolidation. **Ended on 13. 8. 2026** by the Zakon o računima za plaćanje 59/26 |
| `uredba-o-uslovima-i-nacinu-placanja-gotovim-novcem` | 72/15, 82/15 | 100980 | **Ingested**, unofficial consolidation. Applied until a new decree under 59/26 čl. 36 st. 8 |
| `zakon-o-platnim-transakcijama` | 32/00, 28/03 | 101015 | **Ingested**, unofficial consolidation. Ends when the Zakon o platnim uslugama 59/26 starts to apply (February 2027) |
| `instrukcija-o-strukturi-i-upotrebi-medjunarodnog-broja-bankovnog-racuna-iban` | 4/07 | 101016 | **Ingested** |
| `instrukcija-o-strukturi-racuna-za-obavljanje-platnih-transakcija` | 52/00 | 101018 | **Ingested**. **Ended on 1. 1. 2027** by the rulebook 99/26 (čl. 51, 52) |
| `uputstvo-o-uspostavljanju-jedinstvenog-registra-imaoca-racuna-u-komercijalnim-bankama` | 14/01 | 101019 | **Ingested** |
| `uputstvo-o-obavezi-banke-prilikom-otvaranja-bankovnog-racuna-za-obavljanje-unutrasnjih-platnih-transakcija` | 56/00, 46/03 (also 9/01, 28/01) | 101020 | **Ingested**, unofficial consolidation whose heading leaves out 9/01 and 28/01 |
| `uputstvo-o-formi-i-sadrzaju-naloga-za-placanje-i-procedurama-za-izvrsenje-platnih-transakcija` | 55/00, 2/01, 45/02, 7/04, 11/04, 30/19 | 101021 | **Ingested**, unofficial consolidation; pictures of the forms left out |
| Uputstvo on opening and closing accounts | 83/15, 87/17, 5/23 | 100981, 101017 (the same file) | Not ingested: ended by an instruction in 100/26 (23. 12. 2026) |
| Uputstvo on the records of accounts of business entities | 83/15 | 100982 | Not ingested: ended by an instruction in 100/26 |
| Uputstvo on the execution of orders of forced collection | 83/15 | pufbih.ba (PDF) | Not ingested: ended by an instruction in 100/26 |
| Uredba on the passive sub-balance | 63/06 | 100983 | Not ingested: privatisation, not payments |
| `zakon-o-racunima-za-placanje` | 59/26 | 102949 | **Ingested** by MH-3419: `corpus/sources/fbih--banking.md` |
| `pravilnik-o-primjeni-pojedinih-odredbi-zakona-o-racunima-za-placanje` | 99/26 (18. 12. 2026) | feb.ba (PDF) | **Ingested** by MH-3419: same record |
| Decree on the protection and transport of cash, securities and valuables | 76/15, 73/21 | below | Ingest: MH-3439 |

- **The end of 48/15**: the Zakon o računima za plaćanje 59/26 (5. 8. 2026), čl. 68 and 69, read in the Ministry's file. Its čl. 66 st. 3 and 67 st. 4 keep the older bylaws until new ones are made, where they do not contradict it. The issue that asked for this ingest took 48/15 for the law in force.
- **Comparison with the published texts**: 48/15, 79/15, 4/21, 72/15 and 82/15 are PDFs of the Tax Administration (`https://www.pufbih.ba/v1/public/upload/zakoni/`: `de252-…48-15.pdf`, `5aa72-…79-15.pdf`, `922b0-…4-21.pdf`, `9dc77-…`, `5d28b-…`). Word by word, the consolidated law and decree differ from the originals only where an amending act orders it. 4/21 is there in Croatian only.
- **Not checked against an original**: 32/00, 28/03 and the instructions. Searched: the Ministry's and the Tax Administration's pages and the web. The Central Bank has English versions of 52/00 (`https://cbbh.ba/Content/Read/53`) and 4/07 (`/609`).
- **IBAN**: the Central Bank's own instruction, Službeni glasnik BiH 43/09 (2. 6. 2009), was found by title only.
- **The decree 76/15**: text on the Government's page `https://www.fbihvlada.gov.ba/bosanski/zakoni/2015/uredbe/25.html` (windows-1250, read by a machine from paper, with reading errors such as 'đojavni', '(l)') and as a Word file on fmup.gov.ba (only with a browser's user agent). **73/21 (15. 9. 2021) was not found**: the Government's register of decrees for 2021 names it without a link, fmup.gov.ba has only the draft of January 2021, the gazette text needs a subscription, the Internet Archive has no copy. It is made under čl. 26b st. 5 of the law on security agencies 78/08, 67/13 (`corpus/sources/fbih--security-agencies.md`).
- **Follow-ups**: norms MH-3437 (not of 48/15, which ended), candidate search MH-3438, the decree on transport MH-3439.
