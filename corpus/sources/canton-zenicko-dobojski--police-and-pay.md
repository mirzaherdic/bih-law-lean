# Sources: Zeničko-dobojski kanton: internal affairs, police and pay

Part of `corpus/sources/canton-zenicko-dobojski.md`, which names the other parts; moved here word for word.

## ZDK: education, health care, internal affairs, spatial planning and construction (MH-175, MH-177, MH-179, MH-181)

### ZDK: internal affairs laws (MH-179)

Roadmap phase 5, Zeničko-dobojski kanton, internal affairs. Recipe: `scripts/corpus/zdk_internal_affairs.py` (the layout
functions of `zdk_education.py`); edit lists `scripts/corpus/amendments/canton-zenicko-dobojski-<slug>.json`. Searched on
2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona (Assembly, 17. 9. 2018) | Službene novine ZDK 13/18 (item 344), 6/19 (item 18), 22/19 (544), 21/20 (537), 10/21 (251), 8/23 (174) | **Ingested**, the five amending laws applied (18 edits) |
| Zakon o policijskim službenicima Zeničko-dobojskog kantona – Prečišćeni tekst (Legislative Commission, 7. 7. 2014; of 8/06, 20/07, 9/09, 9/09, 14/13) | 4/14 (item 320), 2/18 (item 26), 1/25 (item 1), 16/25 (item 880) | **Ingested**, the three amending laws applied (26 edits); 14/13 (item 501) read for its deletion of čl. 91 |
| Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona | 13/17, 4/22, 4/24, 16/25 (as the 2026 acts cite it, 17/26) | Not ingested here: pay of police officers, filed as MH-750, which ingested it (section below) |
| Zakon o unutrašnjim poslovima ZDK – Prečišćeni tekst (15/04, 11/05, 9/09, 2/18) | various | Not ingested: repealed by 13/18 čl. 89 |
| Zakon o nabavljanju, držanju i nošenju oružja i municije (amended 13/18), Zakon o javnom redu i miru (amended 10/21), Zakon o zaštiti od požara i vatrogastvu (amended 24/19) | various | Not ingested: weapons, public order and fire protection, outside 'internal affairs and police officials' (as for Unsko-sanski, Posavski and Tuzlanski) |
| The Government's and the Ministry's bylaws under both laws (Uredba o plaćama, naknadama i drugim materijalnim pravima policijskih službenika and its amendments, rulebooks on testing candidates 2015, Etički kodeks 2017, rulebooks of 2026 in 18/26) | various | Not ingested (bylaws) |

Files: the Bosnian edition of each whole issue, `https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=N`
(listing `https://zdk.ba/preuzimanja/sluzbene-novine`): 14/13 fileId 7335, 4/14 7347, 2/18 7451, 13/18 7475, 6/19 7499,
22/19 7535, 21/20 7583, 10/21 7607, 8/23 7697, 1/25 7779, 16/25 7812. The issues used were the files MH-175 had read (same
SHA-256 as a fresh download on 2026-12-20).

How the current versions were found: the yearly chronological registers 1997–2025 (text layers for 2007–2012 and 2015–2025)
searched for 'unutrašnj', 'unutarnj' and 'policijsk' in the titles of laws: 2009 lists the amendments of both earlier laws
(9/09), 2018 the amendments of 2/18 and the new interior law 13/18, 2019–2023 its amending laws 6/19, 22/19, 21/20, 10/21,
8/23, 2025 the police law's amending laws 1/25 and 16/25. The text of every issue of 2017–2026 (to 29/26) was searched for
the laws' titles with the gazette numbers that cite them: the 2026 bylaws (18/26) cite the interior law as '13/18, 6/19,
22/19, 21/20, 10/21 i 8/23' and the police law as '4/14, 2/18, 1/25 i 16/25'. 4/14 names the acts it consolidates; 2/18 and
the decisions of 2017 cite the police law as '4/14' alone.

Quirks:

- **Paragraph numbers as pictures (4/14).** The paragraph numbers of čl. 48 and čl. 135 are images (2 × 2 pixels drawn
  17.1 × 13.6 pt, the digit in a circle carried by a 142 × 113 soft mask); the text layer has no number. Read with
  `zdk_education.PictureReader` and numbered in each article in order; the six distinct masks printed as text show (1) to (6)
  (`zdk_internal_affairs.PICTURES_4_14`).
- **Picture bullets (2/18).** The two conditions of the new čl. 123a st. (1) are printed after an image bullet (11 × 12 pt);
  written '•'.
- **Missing article (4/14).** The consolidated text goes from 'Član 90.' to 'Član 92.': 14/13 čl. 39 deleted čl. 91 ('Član
  91. se briše.'), and the consolidation kept the numbers; an empty entry under `repealed`.
- **Unnumbered paragraphs (4/14).** Lines that start a paragraph after a numbered one without a number (čl. 24, 38, 63,
  68, 105, 114, 135) and the two paragraphs of čl. 50 are paragraphs of their own (`zdk_education.split_unnumbered`).
- **Wrong code points (4/14, 2/18, 13/18).** č, Č, ž, Ž, đ drawn as 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ', and in bold type đ as 'Ď'
  ('utvrĎivanje'); corrected.
- **Hyphens.** As in the education laws: line-end hyphens decided word by word (lists in the recipe); 4/14 also prints eight
  word divisions inside a line (the source file's hyphens kept where the gazette set the line anew: 'unaprije-đen',
  'viso-kog', …), joined. `zdk_education.resolve_hyphens` now matches a fragment at a line end only as a whole token
  (an issue's ' eničko-' fragment had matched inside 'Zeničko-dobojskog'); the education laws come out unchanged.
- **Quotations.** The amending laws close some quotations before the last full stop (2/18 čl. 123b, 1/25 čl. 65a st. (4),
  108 st. (5), 114 st. (6), 117 st. (8)): kept as quoted, with no full stop. 16/25 prints the items of čl. 101 st. (2)
  as k), m) (no l)).

### ZDK: police salaries law (MH-750)

Follow-up of MH-179. Recipe: `scripts/corpus/zdk_internal_affairs.py` (`--only zakon-o-placama-i-naknadama-policijskih-sluzbenika-zenicko-dobojskog-kantona`);
edit list `scripts/corpus/amendments/canton-zenicko-dobojski-zakon-o-placama-i-naknadama-policijskih-sluzbenika-zenicko-dobojskog-kantona.json` (14 edits).
Searched on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona (Assembly, 29. 11. 2017, Broj: 01-02-16347/17) | Službene novine ZDK 13/17 (item 449), 4/22 (item 90, Zakon o izmjenama), 4/24 (item 163, Zakon o izmjeni), 16/25 (item 881, Zakon o izmjeni) | **Ingested**, the three amending laws applied; 38 articles, 122 norms |
| Uredba o plaćama, naknadama i drugim materijalnim pravima policijskih službenika ZDK | 3/08, 10/09, 13/09, 2/10, 7/10, 3/12, 12/12, 14/12, 5/14, 6/14, 1/15, 3/15, 5/15 | Not ingested: ended by the law's čl. 36 st. (1) tač. b) where the law regulates the matter differently |
| The Government's decree under čl. 30 (10/18), the acts setting the base (1/18, 3/19, 24/19, 7/21, 1/22, 3/23, 21/23, 25/24, 24/25) and the collective agreements for police officers (4/18, 5/22, 9/25) | various | Not ingested (bylaws and agreements) |

Files: the Bosnian edition of each whole issue, `https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=N`: 13/17
fileId 7443, 4/22 7635, 4/24 7731, 16/25 7812.

How the version was found: the chronological registers 2017–2025 searched for the pay of police officers and for authentic
interpretations (2017: 13/17 page 1853; 2022: 4/22 page 255; 2024: 4/24 page 336; 2025: 16/25 page 2192; nothing else on this
law), and the text of every issue of 2017–2026 (to 29/26, the last one on the site) for the law's title and its citations: 17/26
cites it as '13/17, 4/22, 4/24 i 16/25'. The work programmes of 10/19 planned an amending law for 2019 that no issue holds. Not
read: issues after 29/26.

Quirks:

- The layout step runs the rows of the table of čl. 9, the two unlabelled items of čl. 18 st. (1) and the items (b) to (e) of
  čl. 21 (each ends in a comma) together; the recipe splits them again where the issue prints a new line (`breaks`).
- 13/17 draws č, Č, ž, Ž, đ on wrong code points in some fonts, as the other issues before 2019; corrected. It prints one word
  division, 'osiguravaj-ućom' (čl. 22 st. (3)), joined.
- 4/22 replaces 'Ministarstvo' by 'Uprava policije' 'u odgovarajućem padežu': the case forms are marked `inflected` in the edit
  list; čl. 14 st. (2) and čl. 15 keep the pronoun 'u kojem'.

## Zeničko-dobojski kanton: laws on the execution of the budget, 2024 to 2026 (MH-1842)

Recipe: `scripts/corpus/zdk_budget_execution.py`. Files: whole issues, Bosnian edition, `https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=<id>`. The site answered on 2026-12-25.

| Act | Gazette | File id | Status |
|---|---|---|---|
| Budget execution law for 2024 (police base 379,50 KM) | 21/23 (29. 12. 2023, item 772) | 7723 | **Ingested**, with the two below applied |
| Amendments: police base 415 KM for the whole of 2024 | 4/24 (item 161) | 7731 | **Applied** |
| Amendments | 12/24 (item 512) | 7749 | **Applied** |
| Budget execution law for 2025 (456,50 KM) | 25/24 (23. 12. 2024, item 1098) | 7775 | **Ingested** |
| Amendments | 6/25 (item 398), 12/25 (item 708) | 7791, 7803 | **Applied**; the police base is not touched |
| Budget execution law for 2026 (456,50 KM; 502,15 KM from 1. 7.) | 24/25 (31. 12. 2025, item 1238) | 7830 | **Ingested** |
| Amendments | 19/26 (item 764) | 7872 | **Applied**; the police base is not touched |

- **Amendment check**: the text of every issue from 2023 to 29/26 was searched; no other act amends the three laws.
- An agreement of the Government with the police union on the base (police pay law čl. 8 st. 1) was not found in the issues; čl. 18 st. 1 says the base is set 'u skladu sa članom 8.'.
