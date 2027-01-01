# Sources: Republika Srpska: decisions of the Banking Agency on electronic money and exchange offices

Part of `corpus/sources/rs.md`, which names the other parts. The laws: electronic money `corpus/sources/rs--payments.md`, foreign exchange `corpus/sources/rs--banking.md`, the Agency and banks `corpus/sources/rs--finance.md`.

## Banking Agency: decisions on electronic money and exchange offices (MH-3161)

Read on 2027-01-01. Recipe: `scripts/corpus/rs_emoney_exchange.py` (`--offline` rebuilds from `raw/`, `--only KEY` one act). The Agency
lists the acts in its WordPress posts, categories 189 (electronic money) and 239 (exchange offices):
`https://abrs.ba/wp-json/wp/v2/posts?categories=189&per_page=100`. The texts are the Agency's PDFs of the decisions as adopted.
**They were not compared with the gazette**: Službeni glasnik Republike Srpske has no free act text.

| Decision | Number | Gazette | Basis | Text |
|---|---|---|---|---|
| exchange offices: licence | УО-239/25 | 113/25, 92/26 | foreign exchange law čl. 33a st. 5 | scan; 92/26 (scan) applied |
| exchange offices: conditions and control | УО-258/26 | 18/26 | čl. 33a | text layer |
| exchange offices: tariff | УО-240/25 | 9/26 | Agency law; foreign exchange law čl. 45 st. 7 | scan |
| electronic money: tariff | УО-98/24 | 94/24 | electronic money law čl. 46 st. 9 | scan |
| capital and capital requirement | УО-108/24 | 95/24, 96/25 | čl. 29 st. 8 | text layer; 96/25 applied |
| supervision | УО-109/24 | 95/24 | čl. 46 st. 10 | text layer |
| external audit | УО-110/24 | 95/24, 96/25 | čl. 36, 37 | text layer; 96/25 applied |
| reports | УО-111/24 | 95/24 | čl. 34 | text layer |
| governance and internal controls | УО-112/24 | 95/24 | čl. 27 st. 6 | text layer |
| outsourcing | УО-113/24 | 95/24, 96/25 | čl. 39 | text layer; 96/25 applied |
| licence | УО-114/24 | 95/24 | čl. 22–26 | scan |
| consent for the manager | УО-115/24 | 95/24 | čl. 16, 17 | scan |
| business units | УО-116/24 | 95/24 | čl. 38, 42, 43 | scan |
| qualifying holding | УО-117/24 | 95/24, 70/26 | čl. 18–21 | scan; 70/26 (scan) applied |

- **Scans** were transcribed by eye from renderings (`scripts/corpus/transcribed/rs-abrs-*.txt`). Slips of the print are kept and named in each `meta.json`.
- **Amendment check**: tables of contents of Službeni glasnik Republike Srpske 2023 to 2026 (to 126/26; `gazette_toc.py`). They list the
  fourteen decisions, the amendments applied here and no others. Not conclusive: 2024/074, 104.
- **Not ingested**: the forms of the capital decision (Прилози 1–3, РК, МКЗ), the Excel forms and the Agency's instruction on electronic money reports of 3. 12. 2024.
  The guidelines of 20. 3. 2024 on risk analysis and beneficial owners belong to MH-3443 and MH-3444. The money laundering decision 22/24 was already in the corpus.
- **Open**: an older Agency decision on exchange offices, 7/04, is known by number only. No act repealing it was seen; its text is not on the Agency's page.

### The Agency's other decisions: not ingested here

Microcredit organisations (category 35, about 14 decisions): MH-3488. Leasing providers (category 37, 8) and savings and credit
organisations (category 36, 8): MH-3489. Both issues give gazette numbers and file addresses. Their files were listed, not read through.

### Leads, not assessed

Seen while reading; for the candidate search MH-3487.

- **Exchange offices**: the licence decision and the decision on conditions both regulate the contract with the bank (113/25 čl. 4, 18/26 čl. 8). 18/26 čl. 11
  has different intervals for the bank's control in st. 4 and 9. After 92/26 no rule on extending a licence is left (old čl. 7 deleted), while the new čl. 5 st. 4 treats an expired one.
  Withdrawal of the licence: 113/25 čl. 9 and 10 beside čl. 33a of the law. The tariff čl. 3 has two supervision fees.
- **Ownership thresholds**: the licence decision čl. 3 st. 1 tač. 13 uses 25%; the holding decision čl. 3 st. 2 used 25% until 70/26 made it 20%; the tariff uses 20%.
- **Holding decision**: čl. 11 says the Agency 'може одузети' consent in cases its title also calls 'престанак важења'.
- **Business units**: three months for a decision (čl. 2 st. 3), 60 days in the licence decision; čl. 3 st. 5 cites the licence decision under another title.
- **Capital**: Прилог 1 still cites čl. 4 st. 4 for conditions that are in st. 3 since 96/25; the minimum of 700,000 KM stands in the capital and the licence decision.
- **Audit**: čl. 10 st. 6 cites st. 4 for irregularities that are in st. 5; 96/25 deleted the deadlines for appointing the auditor (čl. 4).
- **Outsourcing**: čl. 8 st. 1 tač. 2 cites čl. 3 and 4 for what is in čl. 4 and 5; 96/25 set 90 days' notice and deleted the Agency's power to forbid an outsourcing (old čl. 11 st. 3).
- **Supervision**: čl. 12 cites čl. 51 of the law for the measures, čl. 13 čl. 54; čl. 11 st. 6 gives an appeal to the director.

Follow-ups: norm extraction MH-3486, candidate search MH-3487.
