# Sources: Federation of BiH: environment, water, hunting, fishing, veterinary matters, advocates, monuments

Part of `corpus/sources/fbih.md`, which names the other parts.

## Environment, animals, cultural monuments and advocates (MH-1624)

The laws behind the blanket provisions of the FBiH Krivični zakon čl. 303 to 314, 318 to 320, 327, 329 and 377. Recipe:
`scripts/corpus/fbih_environment.py` (notes `fbih_environment_notes.py`; edits `scripts/corpus/amendments/fbih-zakon-o-lovstvu.json`,
`fbih-zakon-o-upravljanju-otpadom.json`, `fbih-zakon-o-zastiti-prirode.json`, `fbih-zakon-o-slatkovodnom-ribarstvu.json`,
`fbih-zakon-o-provedbi-odluka-komisije-za-zastitu-nacionalnih-spomenika.json`). Laws and amendments were looked for on 2026-12-24 in the act
lists of Službene novine FBiH 2000 to 2026 (`gazette_toc.py --gazette fbih`, one run per year with one `--cache`; a run over many years times
out) and, before 2008, in the Government's register. Issues without a conclusive list: 2012/072, 2018/090, 2019/059, 2019/061, 2022/004, 2022/005.

P = `https://parlamentfbih.gov.ba/v2/userfiles/file/`; M = `https://fmpvs.gov.ba/wp-content/uploads/`; R =
`https://www.fbihvlada.gov.ba/bosanski/zakoni/`, read from the Internet Archive's copies (addresses in the recipe; the Government's site
shows automated readers a browser check, which was not worked around; the Archive refuses connections when asked often, so one request every
few seconds).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o zaštiti okoliša | 15/21 (24. 2. 2021) | P `Usvojeni materijali_2020/` | **Ingested**; ends 33/03, 38/09 |
| fbih | Zakon o zaštiti zraka | 72/24 (13. 9. 2024) | P `Materijali u proceduri_2024/Prijedlog_Zakona_zastiti_zraka(1).pdf` (named a draft, carries the chairs' names) | **Ingested**; ends 33/03, 4/10 |
| fbih | Zakon o vodama | 70/06 (20. 11. 2006) | M `2020/11/zakon-o-vodama-fbih_sn.pdf` (gazette pages); titles checked in `2017/Vodoprivreda/Vode-zakoni/zakon-vode-7006.pdf` | **Ingested** |
| fbih | Zakon o upravljanju otpadom | 33/03 (19. 7. 2003), 72/09 (18. 11. 2009), 92/17 (29. 11. 2017), 72/24 (13. 9. 2024) | R 2003 and 2009; P (Dom naroda folder 2017; `Materijali u proceduri_2024`) | **Ingested**, amendments applied |
| fbih | Zakon o zaštiti od buke | 110/12 (21. 12. 2012) | R 2012 | **Ingested**; its tables are pictures, transcribed in `meta.json` |
| fbih | Zakon o lovstvu | 4/06 (1. 2. 2006), 8/10 (24. 2. 2010), 81/14 (3. 10. 2014) | M `2017/Lovstvo/Lovstvo-zakoni/` (gazette pages; 8/10 in a Latin YU font) | **Ingested**, amendments applied; compared with the Ministry's working consolidation |
| fbih | Zakon o slatkovodnom ribarstvu | 64/04 (20. 11. 2004), 10/25 (12. 2. 2025) | R 2004; P `Usvojeni materijali_2025/` | **Ingested**, 10/25 applied. 27/10 (12. 5. 2010) corrects the Croatian text only; not found |
| fbih | Zakon o veterinarstvu | 46/00 (2. 11. 2000) | M `2017/Veterinarstvo/Veterinarstvo-zakoni/vet-zakonFBiH4600.pdf` (gazette pages); R 2000 compared | **Ingested** |
| fbih | Zakon o advokaturi Federacije BiH | 1/25 (10. 1. 2025) | P `Usvojeni materijali_2025/` | **Ingested**; ends 40/02, 29/03, 18/05, 68/05, 42/11 |
| fbih | Zakon o provedbi odluka Komisije za zaštitu nacionalnih spomenika | 2/02 (21. 1. 2002), 27/02 (28. 6. 2002), 6/04 (30. 1. 2004), 51/07 (1. 8. 2007) | R 2002, 2004, 2007 | **Ingested**, amendments applied; 8/02 (High Representative, confirmed by 27/02) not read |
| fbih | Zakon o zaštiti prirode | 66/13 (28. 8. 2013), 10/25 (12. 2. 2025) | R `2013/zakoni/27bos.html` (`web.archive.org/web/20260415131601id_/https://fbihvlada.gov.ba/bosanski/zakoni/2013/zakoni/27bos.html`); P `Usvojeni materijali_2025/Zakon o izmjenama i dopunama Zakona o zaštiti prirode.pdf` | **Ingested** (MH-1636), 10/25 applied; ends 33/03 |
| fbih | Zakon o lijekovima koji se upotrebljavaju u veterinarstvu | 15/98, 70/08 (5. 11. 2008) | M `2017/Veterinarstvo/Veterinarstvo-zakoni/vet-zakonlijek1598.pdf`, `vet-zakonlijek7008.pdf`; R 1998 | **Found, not ingested**: MH-1639 |
| fbih | Zakon o Fondu za zaštitu okoliša FBiH | 33/03 | R `2003/zakoni/43bos.htm` | **Found, not ingested**: financing, no duty the penal provisions name |
| fbih | Zakon o prikupljanju, proizvodnji i prometu sekundarnih sirovina i otpadnih materijala | 35/98, 109/12, 15/16 | act lists | **Lead**, not read; MH-1639 |
| fbih | Animal protection; plant health; pesticides | – | no FBiH law in the act lists (49/12 names a commission for a plant health bill). State laws: dobrobit životinja 25/09, veterinarstvo 34/02, zaštita zdravlja bilja 23/03, fitofarmaceutska sredstva 49/04 (M has copies of the first three) | **State laws, not ingested**: MH-1637; numbers to be checked there |
| fbih | Transport of dangerous goods | – | no FBiH law in the act lists; a bill was withdrawn in 2023. The taken-over SRBiH and SFRJ laws were not looked for | **Lead**: MH-1638 |
| fbih | General protection of cultural property (SRBiH law of 1985, taken over) | – | not looked for | **Lead** |

The state Zakon o komunikacijama (KZ čl. 363 st. 1) was not found on the Parliamentary Assembly's list of consolidated laws in this session;
MH-1638. Norms: MH-1629 to MH-1635, MH-1652 (nature); candidate searches: MH-1640 to MH-1642, MH-1653 (nature).
