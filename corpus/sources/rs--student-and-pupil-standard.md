# Sources: Republika Srpska: student standard, pupil standard and student organising

Part of `corpus/sources/rs.md`, which names the other parts. Other education acts: `corpus/sources/rs--education.md`.

## Student standard, pupil standard, student organising: laws and bylaws (MH-3168)

Three laws and six bylaws built by `scripts/corpus/rs_student_standard.py` (`--offline` rebuilds from `raw/`). Read on 2027-01-01. All addresses are in `scripts/corpus/rs_student_standard.json`.

| Act | Gazette | Text used | Compared with |
|---|---|---|---|
| Zakon o studentskom standardu | 63/21 (7. 7. 2021) | National Assembly, Cyrillic | its Latin file (same words); the Ministry's retyped PDF (other words in čl. 44, 46, 48, listed in `meta.json`) |
| Zakon o studentskom organizovanju | 58/16 (15. 7. 2016) | National Assembly, Cyrillic, with the gazette page's words in ten places | the gazette page (Ministry) |
| izmjene i dopune | 63/21 | National Assembly, Cyrillic | its Latin file, the Ministry's retyped PDF (same words) |
| Zakon o učeničkom standardu | 107/24 (12. 12. 2024) | National Assembly, Cyrillic | its Latin file, the Ministry's copy (same words) |
| izmjene i dopune | 59/26 (26. 6. 2026) | National Assembly, Cyrillic (stored under `javna_rasprava/`, but the adopted law) | its Latin file (same words) |
| Pravilnik o dodjeli studentskih stipendija i o Registru | 94/21 (20. 10. 2021) | the Ministry's Word file | nothing |
| izmjene | 58/25 (8. 7. 2025) | gazette page | - |
| Pravilnik o Registru ustanova studentskog standarda | 37/25 (25. 4. 2025) | gazette page | - |
| Pravilnik o komisiji, prostoru i opremi | 37/25 | gazette page | - |
| Pravilnik o Registru studentskih predstavničkih tijela | 8/17 (30. 1. 2017) | the Ministry's PDF | nothing |
| Pravilnik o sufinansiranju programa i projekata | 14/22 (21. 2. 2022) | the Ministry's Word file | nothing |
| izmjene | 58/25 | gazette page | - |
| Pravilnik o Registru ustanova učeničkog standarda | 32/25 (8. 4. 2025) | the Ministry's PDF | nothing |

- **Access**: narodnaskupstinars.net answers again. The Ministry's files (vladars.rs, vladars.net) were read from the Wayback Machine, one at a time. The gazette pages use the shifted Cyrillic font (`shifted_cyrillic.py`, which now also knows Џ).
- **Left out**: the forms in the annexes of the rulebooks. The scoring rules in annex 2 of the co-financing rulebook are ingested.
- **Amendment check**: the act lists of MH-3004 (below), 2025 and 2026 read again to 126/26: nothing else amends these acts.
- **Unavailable** (searched: the Ministry's page on secondary education and its links, the Wayback Machine's availability service, web searches by title and number, 2027-01-01):
  - decree on founding pupil-standard institutions 72/25: only the Ministry's draft was found (marked ПРИЈЕДЛОГ, with the explanatory memo, no number or date). Its čl. 39 would repeal 30/22. A draft is not the published text, so it was not ingested;
  - number and distribution of institutions 39/25 and admission of workers 52/25: linked on the Ministry's page, no capture;
  - financing of public institutions 6/26: no copy found.
- **Seen, not ingested**: decision on financing students' accommodation and meals 101/22 (a scan; it repeals 117/21); the same decision for pupils for 2026/27, 82/26 (title only); rulebook on international exchange 42/25, which rests on the law on higher education;
  a draft of the 2014 rulebook on pupils' accommodation under the old law 72/12, whose bylaws go on applying under čl. 57 of 107/24.

## Student standard, pupil standard and student organising (MH-3004)

Searched on 2026-12-29. Nothing was ingested that day: the sites that hold the copies did not answer. **Since then MH-3168 (above) read and ingested all of them**;
'not read' and 'not ingested' below describe 2026-12-29.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Закон о студентском организовању | 58/16 (15. 7. 2016), no. 02/1-021-791/16 of 23 June 2016 | The published text, retyped (it names the issue; not the gazette page), text layer: `unibl.org/uploads/files/strane/zakoni_i_interni_propisi/2017/Zakoni/Zakon-studentsko-organizovanje.pdf` and `pof.ues.rs.ba/Dokumenti/Zakon-o-studentskom-organizovanju-15.07.2016.godine.pdf` (the same text); linked at `ues.rs.ba` too. Read whole: 44 articles, 8 chapters, no gap in articles, paragraphs or items; `rs_protection_weapons_hunting.clean` and `split` read it as it is. Its čl. 43 repeals the Zakon o Uniji studenata Republike Srpske (71/09) | **Not ingested** without 63/21 (it would be out of date) |
| rs | Закон о измјенама и допунама Закона о студентском организовању | 63/21 (7. 7. 2021) | The Ministry's PDF `vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mnk/PAO/rvo/Documents/Zakon%20o%20studentskom%20organizovanju%2020%20%2863-21%29.pdf`, linked by the University of Banja Luka's page 'Закони'; Wayback 20251029054401 | **Not read** |
| rs | Закон о студентском стандарду | 63/21 (7. 7. 2021) | The Ministry's PDF `www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mnk/PAO/rvo/Documents/Zakon%20o%20studentskom%20standardu.pdf`, Wayback 20251029034909; the Assembly's page `/la/akti/usvojeni-zakoni/zakon-o-studentskom-standardu-0` (a ZIP, as a web search shows it) | **Not read** |
| rs | Закон о ученичком стандарду | 107/24 (12. 12. 2024), amended 59/26 (26. 6. 2026) | The Ministry's page `vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mpk/PAO/Pages/Srednje_obrazovanje.aspx` names it (web search; Wayback 20260113115252); the Assembly's list of adopted laws. The copies of 107/24 at `unibl.org` (`Sl.glasnik.107.24.pdf`) and `opstina-novigrad.com` hold other pages of the issue | **Not read** |

Access on 2026-12-29:

- `narodnaskupstinars.net` refused every connection for the whole session (as in MH-3002); whether it was down or refuses the runner is not known. `vladars.rs` and `vladars.net` timed out.
- `web.archive.org` answered HTTP 429 ("suspected abusive bot traffic"), then refused connections. Its availability API (`archive.org/wayback/available?url=…`) still answered and gave the
  captures above. One request at a time, and stop at the first 429: several sessions share the runner's address. `ues.rs.ba` also refuses for about a minute after parallel requests.
- Not used: drafts of the laws (paragraf.ba, javnarasprava.ba: not the adopted texts), a lawyer's site and commercial databases.

Act lists of Službeni glasnik Republike Srpske 2016-2026 (`gazette_toc.py --gazette rs`, patterns STUDENTSK, UCENICKOG STANDARDA, UCENICKOM STANDARDU,
DOMOV.*UCENIK, UCENICK.*DOM, STIPENDIJ; for 2025-2026 also UCENIK, UCENICK; to 124/26; not conclusive: 2016/075, 099, 2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104)
show no other act amending the three laws. Their bylaws there, none read:

- Student standard: scholarships and their register 94/21, amended 58/25; register of institutions, and commission, premises and equipment 37/25 (two rulebooks).
- Student organising: register of student bodies 8/17; co-financing of programmes 13/17, then 14/22 under a longer title, amended 58/25.
- Pupil standard: decree on founding institutions 30/22, then a decree of the same title 72/25 under the new law (whether it repeals 30/22 by name was not read); register of institutions 32/25;
  number and distribution of institutions 39/25; admission of workers to pupils' homes and cultural centres 52/25; financing of public institutions 6/26.
