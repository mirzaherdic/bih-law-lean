# Sources: Zeničko-dobojski kanton: health insurance and health care bylaws, to ingest

Part of `corpus/sources/canton-zenicko-dobojski.md`, which names the other parts.

## Zeničko-dobojski kanton: health insurance bylaws not yet in the corpus (MH-3105)

Searched on 2026-12-30. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses and from the institute's site; the acts below are **not in the corpus**, unless marked as ingested, and may not be cited until they are. 'Site only' means that no gazette number was found: the ingest looks for one first.

**Basis.** The founding law of the institute 11/97, 2/98, 11/98 is in the corpus; insurance itself is federal. The institute's site is `https://zzozedo.ba` (files under `/images/ZZOZEDOdocuments/`); the gazette is on `https://zdk.ba` (text layers; how to fetch: `corpus/sources/canton-zenicko-dobojski.md`, MH-175). Ingest: MH-3398.

| Subject | Act | Gazette (Službene novine ZDK) | State |
|---|---|---|---|
| Co-payment | Decision of 4. 3. 2005 | 4/05 (item 61, p. 102), 13/08 (461), 13/17 (452) | **Ingested** (MH-3398) |
| Medical devices | Decision on the scope | 15/22 (item 431, p. 1270); list changed by 19/22 (643, p. 1739), 1/24 (72, p. 68), 1/25 (51, p. 105), 1/26 (83, p. 114); earlier 10/18; war invalids 12/26 (477), a separate decision | **Articles ingested** (MH-3398); the list (Aneks, 15/22 from p. 1274) is not |
| Sick pay | Rulebook | not in the gazette: 19/22 (item 595) is the judgment of the FBiH Constitutional Court on it | **Ingested** from the institute's site (MH-3398) |
| Travel costs | Rulebook | 16/23 (item 589, p. 1192) | **Ingested** (MH-3398) |
| Rehabilitation in spas | Decision on criteria | 1/26 (item 84, p. 117); the printing in 2/26 (169, p. 200) is void by the correction in 3/26 (210, p. 283) | **Ingested** (MH-3398) |
| Persons who insure themselves | Instruction | 1/25 (item 52, p. 113), 7/26 (335, p. 719) | **Ingested** (MH-3398) |
| Students abroad | Decision | 10/22, 10/25 (change of 4. 6. 2025) | Readable |
| Pharmacies | Rulebook on the register | 4/25 (item 196, p. 682) | **Ingested** (MH-3398) |
| Examination of the dead | Two decisions: organisation; fee | 8/18 (item 228, p. 720), 4/19 (103, p. 464); 8/18 (229, p. 723), 16/22 (483, p. 1415) | **Ingested** (MH-3398) |
| Assisted reproduction | Decision | 15/21, 6/22, 10/22, 20/22 | **Repealed** by 4/23 |
| Medicines | Lists | 1/16 to 1/22, 4/21, 9/25, 11/26 | Readable; lists, low priority |
| Other | Contributions 3/26, 5/26, instruction 9/26; health council 9/18; the institute's statute 21/26 (replaces 11/16, 9/19) | as named | Readable |

- **Site only**: treatment in Republika Srpska and Brčko (20. 1. 2025), instruction on services in short supply (19. 6. 2026; the one text that mentions waiting), PET CT and other co-financing, valorisation of sick pay (14. 11. 2024, 8. 1. 2025).
- **Treatment outside the canton**: no separate act found.
- **Waiting lists**: no act of the canton found. The federal rules apply where they exist; nothing further to search.

## Zeničko-dobojski kanton: health insurance bylaws ingested (MH-3398)

Fetched on 2027-01-02 by `scripts/corpus/zdk_health_insurance_bylaws.py`, which holds the address and SHA-256 of every file: twelve whole issues on zdk.ba (Bosnian edition) and seven scans on the institute's site. Nine acts; their notes say what was applied and what is printed wrongly.

- **Text layers**: all issues used but 4/05. Every letter of the transcription is compared with the page. In the issues of 2017-2019 some letters have wrong code points ('ĉ' for 'č', in one form 'opdina' for 'općina'). 4/05 is a scan with a Bosnian and a Croatian edition; the Bosnian one was transcribed.
- **Sick pay**: no gazette number exists for the rulebook or its changes. Searched: titles and numbers of the acts (01-100-...) in the text of all issues from 2007 to 30/26. The files are under `https://www.zzozedo.ba/images/ZZOZEDOdocuments/`, linked from `/about-15/` and `/services-6/`; two of the page's links lack the folder and answer 404, but the files are in it.
- **Later changes**: the text of the issues of 2007 to 30/26 was searched for every act. Ten issues of 2007 (1-5, 7-10, 14) are scans and were not read, nor those of 2005-2006 after 4/05.
- **Corrections to the survey above** (its table is corrected): 19/22 does not hold the sick-pay rulebook; the change of the self-insurance instruction is in the gazette (7/26); 2/26 is not a valid printing of the spa criteria; the travel costs are a rulebook; the examination of the dead is two decisions.
- **Left**: the list of medical devices with its four revisions (MH-3624); the statute, the insurance of students abroad and the sick-pay acts named next (MH-3630). On the site only and not ingested: the decision on the adjustment of the sick-pay base, 01-100-18-119/24 of 14. 11. 2024, with its supplement of 8. 1. 2025, and the director's instruction on processing refund claims (2. 6. 2020, changed 21. 2. 2022 and 9. 1. 2025).
