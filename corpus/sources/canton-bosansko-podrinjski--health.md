# Sources: Bosansko-podrinjski kanton Goražde: health insurance and health care bylaws

Part of `corpus/sources/canton-bosansko-podrinjski.md`, which names the other parts.

## BPK Goražde: health insurance bylaws, survey (MH-3105)

Searched on 2026-12-30. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses and from the institute's site; the acts below were **ingested in MH-3399** (next section, with corrections to this table) except the last four rows, which are not in the corpus and may not be cited until ingested (MH-3621). 'Site only' means that no gazette number was found: the ingest looks for one first.

**Basis.** The law on the cantonal institute 8/97, 8/99, 5/16 is in the corpus. The institute's site is `https://www.zzobpk.ba` (`/odluke`, `/upustva`, `/zakoni`, `/liste`; files under `/wp-content/uploads/`); it posts most of its acts without a gazette number. The gazette's issues of 2017 to 2026 were read. Ingest: MH-3399.

| Subject | Act | Gazette (Službene novine BPK Goražde) or number | State |
|---|---|---|---|
| Medical devices | Decision on the scope, with the list | 6/21 (item 431, p. 1330; list p. 1334), reviews of the list 6/22 (p. 1604), 5/24 (p. 1452); one more is cited in 2/23 | Readable (`2022/12/novine-06-21.pdf`, `novine-06-22.pdf`, `2024/05/novine-05-24.pdf`); procedure instruction of 2021 site only |
| Sick pay | Decision 08-02-3-248/26 of 3. 2. 2026 | none | Site only (`2026/02/`) |
| Ambulance transport | Rulebook of 1. 4. 2026 | none | Site only (`2026/04/Pravilnik-sanitetsko-vozilo-Novi.pdf`) |
| Travel costs | Decision 14-1961-4/18 | none | Site only |
| Refund of costs | Instruction 14-2861-2/16, change of 3. 6. 2021 | none | Site only |
| Treatment abroad | Decision 14-3113-4/19 | none | Site only |
| Treatment in the other entity | Decision of 8. 1. 2025 | none | Site only |
| Students abroad | Decision of 17. 12. 2024 | none | Site only |
| Rehabilitation, laboratory, cancer medicines | Decisions of 8. 1. 2020, 2017 and 14-1974/18 | none | Site only |
| Contributions (čl. 27) | Decision of 24. 1. 2020, change of 12. 10. 2022 | none | Site only |
| First quarter of 2027 | Five decisions of 21. 12. 2026 for 1. 1. to 31. 3. 2027 | none | Site only |
| Veterans | Rulebooks on health care and spas | 4/24, 5/24 | Readable |
| Pharmacies | Locations, each year, e.g. | 3/26 | Readable |
| Medicines | Lists | 2/25 (p. 293), 8/26 (pp. 1786, 1807) | Readable; lists, low priority |
| Other | Health council 13/25; the institute's statute 6/16 (item 369) | as named | Readable |

- **Co-payment**: no cantonal decision found. Issue 1/18 refers to the federal decision on the highest amounts, Službene novine FBiH 21/09, instead. Yearly decisions free returnees from it.
- **Treatment outside the canton** inside the Federation: no separate act found.
- **Waiting lists**: no act of the canton found. The federal rules apply where they exist; nothing further to search.

## BPK Goražde: health insurance bylaws (MH-3399)

Read on 2027-01-01 and 2027-01-02. Recipe: `scripts/corpus/bpk_health_insurance_bylaws.py` (`--offline`, `--only SLUG`; files with SHA-256, titles and notes in `bpk_health_insurance_bylaws_acts.py`; transcriptions in `scripts/corpus/transcribed/`, edit lists in `scripts/corpus/amendments/`, both with the prefix `canton-bosansko-podrinjski-`). Seventeen acts; extraction MH-3619, search MH-3620.

| Act | Number, date | Text |
|---|---|---|
| Medical devices, decision of the Government with its list | 6/21 (item 431), reviews of the list 6/22 (item 589) and 5/24 (item 612) | Text layer; list transcribed and compared with the layer |
| Medical devices, procedure: instruction of the director | 01-33-2912/21, 5. 7. 2021 | Text layer |
| Sick pay, rulebook | 08-02-3-248/26, 3. 2. 2026 | Text layer |
| Ambulance transport, rulebook | 08-02-3-655/26, 1. 4. 2026 | Text layer |
| Travel costs, decision | 14-1961-4/18, 7. 6. 2018 | Scan |
| Refund of costs, instruction | 14-2861-2/16, 8. 9. 2016; change 08-04-2205-6/21, 3. 6. 2021 | Scans |
| Refund of cancer medicines, instruction | 14-1974/18, 8. 6. 2018 | Scan |
| Treatment abroad, decision | 14-3113-4/19, 20. 9. 2019 | Scan |
| Treatment in the other entity, decision | 08-04-4-…/25, 8. 1. 2025 (number incomplete in the file) | Text layer |
| Students abroad, decision | 08-04-4-1917/24, 18. 12. 2024 | Text layer |
| Rehabilitation after hospital, instruction of the director | 01-02-94/20, 8. 1. 2020 | Scan |
| Contributions of persons insured under čl. 27 of the FBiH law, decision | 08-04-249-1-4/20, 24. 1. 2020; change 08-04-5545-3/22, 12. 10. 2022 | Scans |
| Gluten-free flour, biological therapy, glucose sensors, prenatal test, Clexane: five decisions | 08-04-2205-2/26 to -6/26, 21. 12. 2026 | Text layer |

**Corrections to the survey.** Sick pay is a rulebook, though its file is named 'Odluka'. The rehabilitation and cancer medicines acts are instructions. The decision on biological therapy applies only from 1. 1. to 31. 1. 2027; the other four to 31. 3. 2027. The contributions decision is the institute's own, until the Assembly decides.

**Gazette numbers and later changes.** The text of the gazette's issues from 2016 to 16/26 on bpkg.gov.ba was searched in Latin and Cyrillic for the institute's board, the subjects of the acts and their titles. None of the site-only acts is printed there: besides the two reviews 6/22 and 5/24 and the statute 6/16, the board appears only with finance plans and decisions on temporary financing. No act after 5/24 changes the devices decision, and none changes the others. The finance plans name the acts in use: 2/23 (čl. 7, 8) the devices decision, its review 08-04-3752-4/22 (the one in 6/22, so **the further review of the survey does not exist**) and the sick pay decision 14-2906/09; 7/26 (čl. 14, 16) the devices decision, its review and the new sick pay rulebook. No decision of the Assembly on contribution bases and rates was found. An act the institute keeps off its site would not be seen this way.

**Access.** The institute's pages are `/odluke`, `/upustva`, `/liste`. bpkg.gov.ba answers 406 to a bare `Mozilla/5.0`; the corpus user agent of `fetch_act.py` works. A run of downloads ended once in 'No route to host' for a while; three at a time worked later.

**Not ingested.**

- *Laboratory instruction* 14-876-2/17 with its addition 14-1299-6.1/17: how the institute pays the health centre for tests, no right or duty of insured persons.
- *Internal rulebooks* of the institute (office work, seals, fire protection, audit, procurement, inventory, staff travel) and the director's unnumbered notice on documents for a stay abroad.
- *The acts the ingested ones end*: sick pay 14-2906/09, ambulance 08-04-4-441/25 with its change, travel costs 14-1756-2/18, rehabilitation 14-I-1767/18, contributions 14-1598-9a)/14. Not on the site; 14-2906/09 still governs sick leave begun before the new rulebook (its čl. 15).
- *The forms* of the devices instruction (two) and of the ambulance rulebook (PRS-1): not in the files.
- *Left to MH-3621*: the veterans' rulebooks 4/24 and 5/24, the institute's statute 6/16, the health council 13/25, pharmacies 3/26, the medicines lists 2/25 and 8/26.
