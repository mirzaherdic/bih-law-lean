# Sources: Zapadnohercegovački kanton

Records of the sources of particular acts of Županija Zapadnohercegovačka / Zapadnohercegovački kanton (`canton-zapadnohercegovacki`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; its last section lists every heading and the files that hold it.

## ŽZH: education laws (MH-211)

Roadmap phase 5, Zapadnohercegovački kanton, education. Recipe: `scripts/corpus/zzh_education.py` (reader
`scripts/corpus/zzh_reader.py`, glyph table `scripts/corpus/outline_glyphs/zzh-narodne-novine-education.json`). Searched
on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o odgoju i obrazovanju u osnovnoj školi | Narodne novine Županije Zapadnohercegovačke 20/17 of 16. 11. 2017 (item 459, pp. 726–746; Assembly, 15. 11. 2017, Broj: 01-02-1-XXVII-1158/17), Zakon o izmjenama i dopunama 11/24 of 28. 5. 2024 (item 367, Broj: 01-02-1-XV-679/24) | **Ingested**, 11/24 applied by amend.py; 110 articles, 688 norms |
| Zakon o odgoju i obrazovanju u srednjoj školi | 20/17 (item 460, pp. 746–768), Zakon o izmjenama i dopunama 11/24 (item 368, Broj: 01-02-1-XV-680/24) | **Ingested**, 11/24 applied; 118 articles, 743 norms |
| Zakon o visokom obrazovanju | 10/09 of 6. 7. 2009 (item 309, pp. 906–931; Assembly, 6. 7. 2009) | **Ingested**, as published (no amending act found); 166 articles, 796 norms |
| Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj | 2025 issue of 23. 1. 2025 (Broj: 01-02-1-XX-89/25; applies from the school year 2025/2026; repeals the Zakon o srednjem strukovnom obrazovanju i obuci 22/13) | Not ingested: a special law on vocational secondary education beside the general secondary school law; filed as MH-794 |
| Zakon o predškolskom odgoju i naobrazbi, Zakon o obrazovanju odraslih, Zakon o priznavanju inozemnih obrazovnih kvalifikacija, Zakon o prosvjetnoj inspekciji, Zakon o udžbenicima (with its 2024 amendment) | on the Ministry's media library | Outside "primary, secondary and higher education"; filed as MH-795 |

**Where the texts are.** The gazette (Narodne novine Županije Zapadnohercegovačke) is published by the Assembly
(`skupstina-zzh.ba`); its archive (`/NarodneNovineApp/nn.aspx`) redirects to a login page (`/Login.aspx`, subscribers
only; 2026-12-20). The Government's site (`vladazzh.gov.ba`, ASP.NET) links the ministries; its 'Propisi i zakoni' are the
Government's own law and rules of procedure. The **Ministry of Education, Science, Culture and Sport** (Ministarstvo
obrazovanja, znanosti, kulture i športa, `https://mozkszzh.gov.ba`, WordPress) posts the sector's laws in its media
library: `https://mozkszzh.gov.ba/wp-json/wp/v2/media?search=zakon&per_page=100` lists 19 files (2023–2025), each under
`/wp-content/uploads/YYYY/MM/`. The Zavod za odgoj i obrazovanje (`zavod-zzoo.com`) has no WordPress API.

**Files read** (SHA-256 checked in the recipe):

- `2023/11/Zakon-o-odgoju-i-obrazovanju-u-osnovnoj-skoli.pdf` (17 914 518 bytes, 21 pages, SHA-256
  `6bcad0f5635de5224f09ff214e86e60f3ac444fb367b754e806be0289ac4d1fe`): pages 726–746 of 20/17;
- `2023/11/Zakon-o-odgoju-i-obrazovanju-u-srednjoj-skoli.pdf` (19 338 862 bytes, 23 pages,
  `8d95f82736e3095b4301defcbb0c2090507854f657ce7da9489f97cdffd1b434`): pages 746–768 of 20/17 (the law from item 460 to its
  signature on p. 768, then other acts of the issue);
- `2023/11/Zakon-o-visokom-obrazovanju.pdf` (21 460 995 bytes, 26 pages,
  `2ebea7daf55e62c30fb20abe28e51dbe6d2bde95c5f4c0a31d1057e7bddb2640`): pages 906–931 of 10/09;
- `2024/08/Zakon-o-izmjenama-i-dopunama-Zakona-o-odgoju-i-obrazovanju-u-osnovnoj-skoli.pdf` (236 169 bytes,
  `80cc9e40cd59ac9b4715db3786a7fd22bb512982f654eb05291743e29fd1d32c`) and `…-u-srednjoj-skoli.pdf` (228 310 bytes,
  `869c59ee6a3a8f807f3a971923694c2c427c279bb0a6b54bd1e8afc343f9d350`): pages 455 ff. of 11/24 ('UTORAK 28. SVIBNJA 2024.
  STRANICA 455 - BROJ 11'), a text layer with ToUnicode (pdf_text.py), each file holding both amending laws (items 367
  and 368) and the end of item 366.

**The base laws' files** are 'Microsoft: Print To PDF' copies of scanned gazette pages traced to filled paths: no text
layer, no font, every glyph one path. The trace repeats each glyph as one fixed path, so `outline_text.py`'s shape keys
identify it (234 shapes in the primary school law's file; the other two add 15 and 33, nearly all in other acts or in
italic and heading letters). Two columns of 9-point Times, running header 'STRANICA N - BROJ 20 … NARODNE NOVINE …
ŽUPANIJE ZAPADNOHERCEGOVAČKE'. Word spaces come from the gaps alone: justified lines are compressed or letter-spaced, so
the threshold follows each line's median gap (`zzh_reader.threshold`). Checked: every word not in the corpus's
vocabulary and every word pair the corpus joins or word it splits (ad hoc scripts, results read on renderings of the
page with `render_outlines.py --crop`); the reader's fixes ('IS SN' → 'ISSN', '(2 )Studijski') and the misprints kept
as printed are in the recipe and the acts' `meta.json` notes. The issues divide no word at a line end: every line-end
hyphen joins a compound, listed per act in the notes.

**Amendment check.** The 11/24 amending laws cite their base as '„Narodne novine Županije Zapadnohercegovačke“, broj:
20/17' alone, so no act amended the school laws between 2017 and 2024; the Ministry lists nothing later (2026-12-20).
For the higher education law the Ministry posts the 10/09 file alone; the later education laws it posts do not cite
it with amendments, and a web search found no amending act. The gazette's lists of acts were not available (login), so
neither check covers the gazette's registers; the 2025–2026 issues were not read.
