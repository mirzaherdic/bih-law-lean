# Sources: Republika Srpska: payment services, electronic money and internal payments

Part of `corpus/sources/rs.md`, which names the other parts. The laws on banks and the Agency's bylaws: `corpus/sources/rs--finance.md` and `rs--banking.md`.

## Payment services, electronic money, internal payments, interbank fees (MH-3143)

Four laws built by `scripts/corpus/rs_payments.py` (`--offline` rebuilds from `raw/`). Read on 2027-01-01. All addresses are in `scripts/corpus/rs_payments.json`.

| Law | Gazette | Adopted text (National Assembly) | Gazette page (Ministry of Finance) |
|---|---|---|---|
| Zakon o platnim uslugama | 67/26 (21. 7. 2026) | Cyrillic and Latin; the Latin page's file is stored under `ci/` (`Zak o pl usl_0.zip`) | not found |
| Zakon o elektronskom novcu | 1/24 (4. 1. 2024) | Cyrillic and Latin | not found; the Banking Agency posts an English translation |
| izmjene i dopune | 67/26 | Cyrillic and Latin | not found |
| Zakon o unutrašnjem platnom prometu | 52/12 (7. 6. 2012) | Cyrillic only: both pages link the same file | yes |
| ispravka | 92/12 (4. 10. 2012) | not listed | yes |
| izmjene i dopune | 58/19 (9. 7. 2019), 38/22 (29. 4. 2022) | Cyrillic and Latin | yes |
| dopuna | 63/24 (16. 7. 2024) | Cyrillic and Latin | yes (vladars.rs) |
| izmjene i dopuna | 67/26 | Cyrillic and Latin | not found |
| Zakon o međubankarskim naknadama kod platnih transakcija na osnovu platnih kartica | 38/22 | Cyrillic and Latin | yes |

- **When they apply**: the law on payment services enters into force on 1 January 2027 (čl. 179), and both other laws of 67/26 on the same day. It ends the Zakon o platnim transakcijama 12/01 (čl. 178), whose bylaws stay until the new ones are
  issued. Banks have nine months to align (čl. 176). The law on internal payments stays, reduced to the registers of accounts and safes and forced collection from accounts.
- **38/22** holds two laws. The inventory took the one on interbank fees for a decision; it is a law.
- **National Assembly** (narodnaskupstinars.net, `?combine=platn`, `?combine=elektronskom novcu`): it answers again. It refuses connections for some minutes when several are opened at once: one file at a time, a few seconds apart.
- **Gazette pages**: `vladars.net` and `vladars.rs`, `/sr-SP-Cyrl/Vlada/Ministarstva/mf/` (`Documents/` and `PAO/PublishingImages/Pages/default/`); the live site times out, the Wayback Machine has them (list: its CDX search with `matchType=prefix`).
  For 1/24 and 67/26 this list, abrs.ba and apif.net were searched: only drafts of the law on payment services.
- **Amendment check**: act lists of Službeni glasnik Republike Srpske 2012 to 2026 (to 126/26; `gazette_toc.py`, patterns PLATN, PLACANJ, ELEKTRONSK… NOV). Nothing else amends these laws. Not conclusive: 2012/050, 080, 108, 2014/039, 105,
  2016/075, 099, 2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104. The list prints the correction 92/12 under the State Electricity Regulatory Commission. Constitutional Court decisions are listed without the act's name, so one on these laws would not show.
- **Seen, not ingested**: the ended law on payment transactions 12/01 and the Ministry's instructions on payment orders (86/02, 95/05, 40/19), posted in the same folders; the Agency's decisions on fees for payment accounts (74/22)
  and on electronic money (ingested since: `corpus/sources/rs--electronic-money-and-exchange-offices.md`); the law on the single register of business accounts, named in čl. 15 of the internal payments law.
