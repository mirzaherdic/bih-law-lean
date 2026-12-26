# MH-1457: FBiH electricity law (60/23) and SBK communal services law (13/13): candidate search

## 1. Read

- **Whole:** FBiH Zakon o električnoj energiji Federacije Bosne i Hercegovine (60/23, "E", čl. 1–174), its bylaw Opšti uslovi za isporuku i snabdijevanje
  električnom energijom (59/24, 43/25, "OU", čl. 1–86 and the Annex) and the Srednjobosanski kanton Zakon o komunalnim djelatnostima (13/13, "S", čl. 1–61).
- **In the articles that meet them:** FBiH Zakon o prekršajima ("ZP": čl. 1–5, 20, 22–25, 27–34, 53–56, 60–64, 113), Zakon o inspekcijama ("ZI": čl. 1–3, 5, 9,
  10, 18, 63, 136, 137, 156–160), Zakon o upravnom postupku ("ZUP": čl. 2, 54, 85–89, 220, 221, 225, 228, 230), Zakon o prostornom planiranju ("ZPP": čl. 66, 70–77,
  100), Zakon o principima lokalne samouprave (čl. 4, 8, 9, 13, 15, 37), Zakon o namještenicima (čl. 1–9), Zakon o šumama (čl. 2, 5, 23, 24); SBK Zakon o
  građenju ("ZG": čl. 31, 45, 50, 51, 59, 60).
- **By search** for connection to the networks and building without a permit: the planning and building laws of the cantons in `corpus/` and the TK law on
  legalisation. For electricity, communal services and lines: SBK Zakon o prostornom uređenju, FBiH Zakon o koncesijama, Zakon o stvarnim pravima and
  Zakon o državnoj službi (hits read, not the whole laws).
- **Not in the corpus, so not compared:** the FBiH Zakon o energiji i regulaciji energetskih djelatnosti (the protected customer of OU čl. 3 and 71 st. 10), the
  state electricity laws, the other bylaws of E čl. 171.

## 2. Candidates (certify batches MH-1801 and MH-1802)

| Finding | Provisions | In short |
|---|---|---|
| BIH-2384 | E čl. 162 vs 163 | Two fines for one offence |
| BIH-2385 | OU čl. 71 st. 8 vs E čl. 63 st. 3 | Producer without a licence: may vs must be disconnected |
| BIH-2386 | OU čl. 6 st. 2 vs E čl. 107 st. 5 | Reserve supply: eight days from the start vs from receipt of the contract |
| BIH-2387 | OU čl. 71 st. 2 vs 74 st. 1 | No contract: cut-off without warning vs on the notified date |
| BIH-2388 | E čl. 78 st. 2 vs 78 st. 3, 77 st. 2 | Temporary connection vs proof by a use permit |
| BIH-2389 | OU Annex čl. 6 vs E čl. 91 st. 2 | Start of unauthorised consumption |
| BIH-2390 | E čl. 78 st. 2 vs ZDK čl. 144 st. 2 | Temporary connection vs cantonal ban |
| BIH-2391 | E čl. 78 st. 2 vs Posavska čl. 120 st. 2 | The same |
| BIH-2392 | E čl. 78 st. 2 vs TK čl. 139 st. 2 | The same, no planning documents |
| BIH-2393 | E čl. 78 st. 2 vs USK čl. 125 st. 2 | The same, no legalisation |
| BIH-2394 | BPK čl. 118a st. 2 vs E čl. 78 st. 1 | Inhabited dwelling: cantonal permission vs federal ban |
| BIH-2395 | S čl. 57 st. 1 vs ZP čl. 53 st. 2 | Request to the court vs misdemeanour order |

## 3. Compared and dropped

### E and OU

| Provisions | Reason |
|---|---|
| E čl. 6 st. 1 tač. dd, tt with čl. 71 st. 6 (exactly 1 kV is low and medium voltage: 30 or 60 days) | Deciding in 30 days keeps both |
| E čl. 17 vs 63 st. 3 (licence not needed for every producer) | 'u skladu sa ovim zakonom' in čl. 63 st. 3 |
| E čl. 50 vs 53 st. 7 (operators under 100.000 customers) | Express exemption |
| E čl. 85 st. 1 (no item on a missing contract) vs OU čl. 71 st. 1 tač. e | E čl. 85 st. 1 tač. k lets OU add cases |
| E čl. 89 st. 4, OU čl. 62 st. 3 (theft) | Refer to the criminal law |
| E čl. 92 st. 2 vs OU čl. 66 (objection to the Commission) | Consistent through E čl. 30–31 |
| E čl. 162, 163, 164 vs 166 (who prosecutes) | The lists complement each other |
| E čl. 162–165 vs ZP čl. 22 (limits of fines) | All ranges are within the limits |
| OU čl. 3 tač. vv, 71 st. 10 vs E čl. 85, 110 (protected customer) | Depends on a law outside the corpus |
| OU Annex čl. 1 st. 2 citing čl. 62 st. 4 | Wrong reference, in `meta.json` |

### E and other laws

| Provisions | Reason |
|---|---|
| E čl. 78 st. 2 vs ZPP čl. 100 st. 2 (prison for approving the connection of an unlawful building) | Same order and rank; E is later and special (proved in MH-1802: `BihLaw.Findings.Bih0946.electricity_settled`) |
| SBK ZG čl. 45 st. 2 vs E čl. 78 st. 1, 2 | The cantonal permission is 'u skladu sa zakonskim propisima iz navedenih oblasti', which brings in E čl. 78. BIH-0770 says so already |
| SBK ZG čl. 59 st. 6 (certificate of connection) vs E čl. 77 st. 2 tač. b (use permit first) | St. 6 is about the documents of st. 3, buildings finished by 23. 5. 1974, not the use permit |
| USK čl. 107 st. 1 tač. n, st. 2 vs E čl. 139 st. 3 (no building permit for a low-voltage connection) | The canton asks no building permit either, only an urban-planning consent |
| KS Zakon o prostornom uređenju čl. 68 st. 4 (no connection to 'saobraćajnu i komunalnu infrastrukturu') | The electricity network is not named; the other cantonal bans name it |
| HNK, ZZH, K10 planning and building laws | No ban of connection found by the search |
| E čl. 153 st. 4 (appeal to the Ministry or the cantonal energy body) vs ZI čl. 137 st. 2 (director of the Federal Administration) | E is later and special |
| E čl. 153 st. 5 (appeal does not suspend) vs ZI čl. 136 st. 2, 137 st. 3 | Both yield to a special law |
| E čl. 142 st. 2 (no new felling permit) vs Zakon o šumama čl. 23, 24 | E is later and special |

| E čl. 21 st. 4, 39 st. 1 vs Zakon o koncesijama čl. 3, 29 st. 3 | E sends the transfer and the award of a concession to the concession rules |
| E čl. 141, 145 vs Zakon o stvarnim pravima čl. 74, 206 | čl. 74 leaves lines in the general interest to special laws |
| E čl. 71 st. 2 (consent before the urban-planning consent) vs SBK Zakon o prostornom uređenju čl. 69 st. 1 tač. c | The canton asks for the same consent with the application |
| E čl. 155 vs ZI čl. 9, 10 and Zakon o državnoj službi | E adds conditions for this inspector |

### S

| Provisions | Reason |
|---|---|
| S čl. 12 st. 1 (the user pays) vs čl. 20 (the owner pays, the user only by contract with the provider) | 'Korisnik' is not defined; čl. 20 is the special rule on who owes the price, and čl. 12 is met by reading the user as the one who owes it under čl. 20 |
| S čl. 8 st. 3 vs 9 st. 1 | čl. 9 is special |
| S čl. 18 vs 3, 18 st. 2 vs 2 st. 4 | No conflict of conduct |
| S čl. 32 st. 1 (duty to connect) vs planning law | Subject to planning rules by its own words |
| S čl. 53–55 (provider fined for čl. 32, 39, 40) | Read distributively |
| S čl. 53–55 vs ZP čl. 22 | Within the limits |
| S čl. 19 st. 2 citing čl. 34 | Wrong reference; čl. 19 does not order or forbid another conduct because of it |
| S čl. 20 vs Zakon o stvarnim pravima čl. 96 st. 2 (the unit owner owes the charges unless another person is the debtor) | Same rule |
| S čl. 7 st. 1 (Canton takes over a service) vs local self-government law čl. 8 | čl. 8 st. 2 allows limits set by law |
| S čl. 29, 52 (15 and 8 days; no suspension) vs ZUP čl. 228 | ZUP lets a law decide otherwise (čl. 228 st. 2) |
| S čl. 43–47 (communal warden) vs Zakon o namještenicima čl. 6 | čl. 45 st. 2 S places the work among the supplementary tasks; the governments' decrees decide the list |
| S čl. 48 (service on an unknown offender by leaving the ruling at the object) vs ZUP čl. 54, 85 | ZUP čl. 85 is about a known person of unknown residence |
