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
| fbih | Zakon o lijekovima koji se upotrebljavaju u veterinarstvu | 15/98, 70/08 (5. 11. 2008) | M `2017/Veterinarstvo/Veterinarstvo-zakoni/vet-zakonlijek1598.pdf`, `vet-zakonlijek7008.pdf`; R 1998 | **Ingested** in MH-1639, next section |
| fbih | Zakon o Fondu za zaštitu okoliša FBiH | 33/03 | R `2003/zakoni/43bos.htm` | **Found, not ingested**: financing, no duty the penal provisions name |
| fbih | Animal protection; plant health; pesticides | – | no FBiH law in the act lists (49/12 names a commission for a plant health bill). State laws: dobrobit životinja 25/09, veterinarstvo 34/02, zaštita zdravlja bilja 23/03, fitofarmaceutska sredstva 49/04 (M has copies of the first three) | **State laws, ingested** by MH-1637: `corpus/sources/state--agriculture.md` |
| fbih | Zakon o prikupljanju, proizvodnji i prometu sekundarnih sirovina i otpadnih materijala | 35/98, 109/12, 15/16 | next section | **Ingested** in MH-1639 |
| fbih | Transport of dangerous goods | – | no FBiH law in the act lists; a bill was withdrawn in 2023 | **Not ingested**: no official text of the taken-over laws found; next section |
| fbih | General protection of cultural property (SRBiH law of 1985, taken over) | – | not looked for | **Lead** |

The state Zakon o komunikacijama (KZ čl. 363 st. 1) is in `corpus/` (MH-1638, `corpus/sources/state.md`).
Norms: MH-1629 to MH-1635, MH-1652 (nature); candidate searches: MH-1640 to MH-1642, MH-1653 (nature).

## Veterinary medicines and secondary raw materials (MH-1639)

Recipe: `scripts/corpus/fbih_raw_materials.py` (notes in it; edits `scripts/corpus/amendments/fbih-zakon-o-lijekovima-koji-se-upotrebljavaju-u-veterinarstvu.json`
and `fbih-zakon-o-prikupljanju-…-otpadnih-materijala.json`). M and R as above; act lists of Službene novine FBiH 1998 to 2026 read on
2026-12-25 for both titles (same six inconclusive issues): no later amendment and no repeal by title.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o lijekovima koji se upotrebljavaju u veterinarstvu | 15/98 (28. 4. 1998), 70/08 (5. 11. 2008) | M `vet-zakonlijek1598.pdf` (gazette pages, Latin YU font that draws ž as '‘'); 70/08: R `2008/zakoni/25bos.htm` (Bosnian; M `vet-zakonlijek7008.pdf` is the Croatian gazette page). R `1998/zakoni/22 zakon bos …` compared word by word: the same text | **Ingested**, 70/08 applied |
| fbih | Zakon o prikupljanju, proizvodnji i prometu sekundarnih sirovina i otpadnih materijala | 35/98 (3. 9. 1998), 109/12 (19. 12. 2012), 15/16 (26. 2. 2016) | R `1998/zakoni/42 b zakon.htm` (the register's link says 43 b, which is the law on chambers of commerce), `2012/zakoni/29.html`, `2016/zakoni/3.html` | **Ingested**, amendments applied; 35/98 has no diacritics, hyphens or paragraph breaks there, restored in `scripts/corpus/transcribed/` |

No gazette page of 35/98 was found (one web search, MH-1639). Compared for the leads of MH-1624, first reading only, no search made:

- Secondary raw materials against waste (33/03): the waste law's čl. 59 ends the waste provisions of special laws, but 109/12 and 15/16 amended this law
  afterwards. 'Otpadni materijali' (čl. 2) and 'otpad' (waste law čl. 4) are defined differently; čl. 5 and 9 ask for registration and technical
  conditions, the waste law čl. 12 for a permit; čl. 10 bans export and import outside the 'bilans', the waste law čl. 38, 39 asks for
  consent; the fines differ (čl. 14; waste law čl. 53). The duty to report harm within 12 hours is the same (čl. 1 st. 3; waste law čl. 48 st. 3).
- Veterinary medicines: the state Zakon o lijekovima i medicinskim sredstvima covers medicines for human use only (čl. 1), so the two do not overlap by
  subject. The veterinary law 46/00 refers to this law for trade and import (čl. 91 t. 15, čl. 94 st. 2). Inside the law, čl. 58 t. 8 still punishes
  import without the Ministry's consent, while čl. 44 since 70/08 requires a permit of the state Veterinary Office.

Norms: MH-1657; candidate search: MH-1658.

## Transport of dangerous goods: search (MH-1638)

The rules behind FBiH Krivični zakon čl. 329 (transport of explosive or inflammable material). Searched on 2026-12-25; nothing ingested, so **no
finding may cite these laws**. What follows about them is what the named documents say, not a reading of the laws.

| Act | Gazette | What was found | Status |
|---|---|---|---|
| Zakon o prijevozu (prevozu) opasnih materija | Sl. list SFRJ 27/90, correction 45/90 | The Federation's draft law of 2016/17 (final article) names it among the laws it would end, printing "2/90"; a state rulebook (Službeni glasnik BiH 21/14, `/page/akt/wAyDndgki08=`) cites 27/90. Full text only as a private Belgrade firm's consolidation on the site of the Ministry of the Interior of Kanton Sarajevo, `https://mup.ks.gov.ba/sites/default/files/2023-05/zakon_o_prevozu_opasnih_materija_27-90.pdf` (39 pages, 121 articles): it folds in, unmarked, the amendments of the later Yugoslavia (SRJ 24/94, 28/96, 68/2002), which are not law in the Federation, the fines among them | **Not ingested**: not the text that applies here |
| Zakon o prijevozu opasnih tvari | Narodne novine HRHB 2/95 | The same article of the draft would end its application too | **Not found** free |
| Zakon o prometu eksplozivnih materija, zapaljivih tečnosti i gasova | Sl. list SRBiH 39/89, 36/90 | The rulebook 21/14 cites 39/89; a Federal draft on explosives of 2020 (faolex, bih202381) says both are applied | **Not found** free (commercial sites and Scribd only, not used) |
| Zakon o međunarodnom i međuentitetskom cestovnom prijevozu | Službeni glasnik BiH 1/02, 14/03 | 1/02 read (the state Ministry's copy, Internet Archive): no rule on dangerous goods; 14/03 not read | Not ingested: other subject |
| Rulebook on licences for international road transport of passengers, freight and dangerous goods | Službeni glasnik BiH 44/05, 50/06, 101/06, 51/07, 92/08, 40/10 | Title only, in the act lists | **Lead**; international transport |
| Order on the type approval (homologacija) of vehicles for dangerous goods | Službeni glasnik BiH 89/10 | Title only, in the act lists | **Lead**; vehicles |

- The draft law of 2016/17: Skupština of Zeničko-dobojski kanton, document 691-02 (zdk.ba). RS has a law of its own (its text was not looked for).
- State act lists 2003–2026 (`gazette_toc.py --gazette bih --match OPASN --match "PRIJEVOZ|PREVOZ" --match "EKSPLOZIV|ZAPALJIV"`): no state law on the subject; the rulebook
  21/14 covers the Ministry of Defence and the Armed Forces only. Issues without a conclusive
  list: `meta.json` of `corpus/state/zakon-o-komunikacijama`.
- **What would settle it**: gazette pages of Sl. list SFRJ 27/90 and 45/90, of Narodne novine HRHB 2/95 and of Sl. list SRBiH 39/89 and 36/90 (a library or the official gazettes' paid archives).
