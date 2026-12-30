# Sources: Posavski kanton (Županija Posavska)

Records of the sources of particular acts of Posavski kanton (`canton-posavski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts, moved unchanged from `corpus/SOURCES.md` by MH-642. A section that covered several legal orders is split by legal order under the same heading, with its table header repeated; its blocks that concern several legal orders (a sweep's lead paragraph) are in `corpus/sources/several.md`. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it. Words such as 'above', 'below', 'next section' or 'the RS table' refer to the order of the old single file: look the section up in that index.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/sources/canton-posavski--education.md`: education laws and bylaws found by survey, to ingest.
`corpus/sources/canton-posavski--health.md`: health insurance bylaws found by survey, to ingest.

## Posavski kanton: health care laws (MH-159)

Roadmap phase 5. Health care in the Županija is governed by the FBiH laws (Zakon o zdravstvenoj zaštiti 46/10 and the
others) and by one cantonal law, the **Zakon o zdravstvenoj zaštiti** (6/03, amended by 1/13, 13/19, 7/26); the
Županija acts otherwise by Government and Assembly decisions (founding and funding health institutions, lists of
medicines, programmes of health care measures) and ministerial rulebooks, which are not laws. Searched on 2026-12-17 in
the gazette archive the Government links (Proton Drive share, `scripts/corpus/proton_drive.py`, 1/96 to 14/26): the
yearly 'Kronološki registar' of 1998–2009, 2015 and 2018–2025, and for the years without one (1996, 1997, 2010–2014,
2016, 2017, 2026) the text of every issue of Narodne novine, for law titles ('Zakon o …' with 'zdravstv', 'ljekarn',
'apotek', 'bolnic', 'lijekov', 'pacijent', 'zarazn', 'medicin', 'lječilišt') and amending laws. The Ministry of Health
and Social Policy's page on zupanijaposavska.ba lists no regulations; the site's media library holds only drafts and
calls for funding. A commercial register (paragraf.ba, not used for text) lists the same amending law 7/26.

**Implementing bylaws (MH-522).** Searched on 2026-12-17 in the same share: the text of every issue of Narodne novine
from 6/03 to 14/26 (Word files 2003–2009, PDFs with a text layer from 2010; 335 files) for enacting clauses citing the
Zakon o zdravstvenoj zaštiti of the Županija ('Na temelju / Temeljem … Zakona o zdravstvenoj zaštiti („Narodne novine
Županije Posavske" …)', not those citing the FBiH law in Službene novine FBiH) and for rulebook, instruction and order
titles on health. Besides the acts below, the hits are individual acts (appointments of boards and directors, consents
to statutes, commissions for the conditions of work of named institutions, the founding decision of the Zavod za javno
zdravstvo 2/04, the consent to its statute 1/10 and the statute itself in 11/22, the exam board's appointment 1/22). No rulebook was found on the liječnički konzilij (čl. 26 st. 5) or on the
inspector's card and record (čl. 104a st. 3), for which 7/26 čl. 28 gave the minister 90 days from 13. 6. 2026; the
working hours (čl. 68 st. 9, čl. 127) are set by the Naputak 11/25.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| canton-posavski | Zakon o zdravstvenoj zaštiti (Assembly, 28.11.2003, Broj 01-02-162/03) | 6/03 | '2000-2009/2003/Broj 6-03.doc' (Word 97; list labels from the document's list tables) | **Ingested** (MH-159), `scripts/corpus/zp_health.py`, with 1/13, 13/19, 7/26 applied |
| canton-posavski | Zakon o izmjenama i dopunama Zakona o zdravstvenoj zaštiti (31.01.2013) | 1/13 | '2010-2019/2013/Narodne Novine NN Broj 1-13.pdf' | Applied (9 articles) |
| canton-posavski | Zakon o izmjenama i dopunama Zakona o zdravstvenoj zaštiti (3.12.2019) | 13/19 | '2010-2019/2019/Narodne novine ŽP broj 13_.pdf' | Applied (20 articles) |
| canton-posavski | Zakon o izmjenama i dopunama Zakona o zdravstvenoj zaštiti (26.05.2026) | 7/26 | '2026/Narodne novine ŽP br. 7.pdf' | Applied (27 articles; čl. 28, the 90 days for the minister's regulations, stays in the amending law) |
| canton-posavski | Pravilnik [o] izgledu, sadržaju i načinu vođenja Registra zdravstvenih ustanova i privatne prakse u zdravstvu na području Županije Posavske (the minister, under čl. 39a; the title printed without "o") | 12/26 | '2026/Narodne novine ŽP br. 12.pdf' | **Ingested** (MH-522), `scripts/corpus/zp_health.py`, with Prilog 1 (the register's form) |
| canton-posavski | Pravilnik o pripravničkom stažu i stručnom ispitu zdravstvenih djelatnika više i srednje stručne spreme (the minister, under čl. 80, 126) | 3/25 | '2025/Narodne novine ŽP br. 3.pdf' | **Ingested** (MH-522); Prilog 1–7 (plan and programme, forms) not ingested |
| canton-posavski | Pravilnik o vježbeničkom stažu i stručnom ispitu zdravstvenih djelatnika (the minister, under čl. 80, 126 t. 1, 2), amended by the Pravilnik o izmjenama i dopuni 9/13 and the Pravilnik o dopunama 1/14 | 4/04, 9/13, 1/14 | '2000-2009/2004/Broj 4-04.doc' and the PDFs of 9/13, 1/14 | Not ingested: repealed by 3/25 čl. 28 from 19. 3. 2025 |
| canton-posavski | Pravilnik o uvjetima i načinu priznavanja vježbeničkog staža i stručnog ispita zdravstvenih djelatnika sa završenom višom i srednjom stručnom spremom koji je obavljen i položen u inozemstvu (the minister, under čl. 77a) | 9/13 | '2010-2019/2013/Narodne Novine NN Broj 9-13.pdf' | **Ingested** (MH-522) |
| canton-posavski | Pravilnik o uvjetima rada zdravstvenih djelatnika u javnim zdravstvenim ustanovama izvan punog radnog vremena (the minister, under čl. 126 st. [1 t.] 4 with čl. 70 st. 3) | 7/04 | '2000-2009/2004/Broj 7-04.doc' | **Ingested** (MH-522) |
| canton-posavski | Naputak o radnom vremenu u zdravstvenim ustanovama Županije Posavske (the minister, under čl. 68 st. 9) | 11/25 | '2025/Narodne novine ŽP br. 11.pdf' | **Ingested** (MH-522) |
| canton-posavski | Naputak o radnom vremenu u zdravstvenim ustanovama Županije Posavske (the minister, under čl. 68 st. 9 and čl. 127) | 7/04 | '2000-2009/2004/Broj 7-04.doc' | Not ingested: repealed by the Naputak 11/25 (čl. 16) |
| canton-posavski | Odluka o utvrđivanju visine naknade upravnih vijeća zdravstvenih ustanova u Županiji Posavskoj (the minister, under čl. 40 st. 4; a general decision) | 4/23 | '2023/Narodne novine ŽP br. 4_.pdf' | **Ingested** (MH-522) |
| canton-posavski | Odluka o utvrđivanju visine mjesečne naknade za rad predsjednika i članova Upravnih vijeća ustanova zdravstvene zaštite u Županiji Posavskoj (the minister, under čl. 40 st. 4) | 2/12 | '2010-2019/2012/Narodne Novine NN Broj 2-12.pdf' | Not ingested: repealed by 4/23 (point III) |
| canton-posavski | Odluka o organizaciji hitne medicinske pomoći za područje općina Orašje i Domaljevac-Šamac (the minister, under čl. 68 st. 9) | 4/14 | '2010-2019/2014/Narodne Novine NN Broj 4-14.pdf' | Not ingested: an organisational decision addressed to two named health centres and the health insurance institute (shared night and weekend duty from 1. 7. 2014), not a rulebook; whether it still applies was not established |
| canton-posavski | Naredba o određivanju uspostavljanja «Humanitarne ljekarne» (the minister, under čl. 53, 54) | 3/14 | '2010-2019/2014/Narodne Novine NN Broj 3-14.pdf' | Not ingested: a temporary order for the 2014 floods (a provisional branch of the hospital pharmacy), not a bylaw |
| canton-posavski | Program mjera zdravstvene zaštite o pružanju zdravstvenih usluga iz obveznog zdravstvenog osiguranja (the Ministry, under čl. 17; yearly, e.g. for 2022 in 17/21, for 2023 in 16/22, and for 2024–2027) | 17/21 … | the yearly issues | Not ingested: a yearly plan of health care measures (tables of services and teams), not a rulebook |

## Županija Posavska: education laws (MH-157)

Roadmap phase 5, Posavski kanton, education. Recipe: `scripts/corpus/zp_education.py`; the issues are read from the
Government's Proton Drive share with `scripts/corpus/proton_drive.py` (MH-159; names compared after NFC normalisation
since MH-157, as the 2011 folder stores 'Ž' decomposed). Searched on 2026-12-17.

| Act | Gazette | Status |
|---|---|---|
| Zakon o osnovnom školstvu | Narodne novine Županije Posavske 12/19 – prečišćeni tekst (of 3/04, 4/04, 8/08, 7/12, 10/13, 10/16), 18/21, 11/22, 14/22, 7/23, 7/24 | **Ingested**, the five amending laws applied |
| Zakon o srednjem školstvu | 12/19 – prečišćeni tekst (of 3/04, 4/04, 3/08, 8/08, 4/11, 7/12, 10/13, 10/16), 18/21, 11/22, 7/24 | **Ingested**, the three amending laws applied |
| Zakon o visokom obrazovanju | 1/10, 4/11 | **Ingested**, 4/11 applied |
| Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj | 8/08 (Word file '2000-2009/2008/Broj 8-08.doc'), 10/16, 11/22, 6/26 | **Ingested** (MH-528), the three amending laws applied; 6/26 (16. 5. 2026) was found by searching the 2026 issues |
| Zakon o obrazovanju odraslih | 10/19 (not 11/19 or 12/19: the 2019 register gives issue 10, page 589), 4/26 | **Ingested** (MH-528), 4/26 applied |

How the current versions were found: the yearly chronological registers in the share (2010, 2015, 2018–2025) and, for
the years without one (2011–2014, 2016, 2017, 2026), the text of every issue of Narodne novine of the year, searched for
amending laws and consolidated texts of the three laws. They show the amending laws above, those the 12/19 consolidated
texts include, and the Assembly's decision to consolidate the two school laws (2/14); in 2026 the laws are cited only as
legal bases of bylaws, with the gazette numbers used here (1/26 "12/19 - prečišćeni tekst, 18/21, 11/22, 7/24" for the
secondary law, 7/26 "12/19, 18/21, 11/22, 14/22, 7/23, 7/24" for the primary law, 8/26 "1/10 i 4/11" for the higher
education law). Paragraphs of the two school laws are not numbered; the recipe reads them from the justified two-column
layout (a line that reaches its column's right edge continues its paragraph), which agrees with every paragraph number
the amending laws give but one (7/24 čl. 1 on čl. 2 of the primary law counts one paragraph fewer than the layout shows;
the edit carries a note).

## Županija Posavska: internal affairs laws (MH-161)

Roadmap phase 5, Posavski kanton, internal affairs. Recipe: `scripts/corpus/zp_internal_affairs.py` (the layout functions
of `zp_education.py`); the issues are read from the Government's Proton Drive share with `scripts/corpus/proton_drive.py`.
Searched on 2026-12-19: the chronological registers in the share (1998–2009, 2015, 2018–2025) for law titles naming
'unutarnj'/'unutraš' or 'polic', and the text of every issue of Narodne novine of 2007, 2008 and 2018 to 2026 (1/26 to
15/26, the last in the share) for those titles, for amending laws and corrections of the two acts and for the gazette
numbers later acts cite. The interior law of 1996 (4/96, amended 2/02, 4/02, 5/02, 8/02, 2/07, 2/13, 4/13, 14/20) was
replaced by the law of 14/21; the police officials law of 2007 (8/07, amended 2/08, 1/12, 2/13, 3/18, 11/20) by the law of
17/25. In 2026 the acts are cited only as '14/21' and '17/25' (legal bases of bylaws and appointments).

| Act | Gazette | Source | Status |
|---|---|---|---|
| Zakon o unutarnjim poslovima Županije Posavske (Assembly, 1. 10. 2021, Broj: 01-02-79/21) | 14/21 | '2021/Narodne novine ŽP br. 14_ .pdf' (text layer; the 2021 fonts draw č, ž, đ as 'ĉ', 'ţ', 'Ċ') | **Ingested** (MH-161), no amendment |
| Zakon o policijskim službenicima Županije Posavske (Assembly, 17. 12. 2025, Broj: 01-02-93/25) | 17/25 | '2025/Narodne novine ŽP br. 17.pdf' (text layer) | **Ingested** (MH-161), no amendment |
| Zakon o unutarnjim poslovima Županije Posavske (1996) and Zakon o policijskim službenicima Županije Posavske (2007), with their amending laws | 4/96 … 14/20; 8/07 … 11/20 | the share | Not ingested: repealed (14/21 čl. 86, 17/25 čl. 139) |
| Zakon o oružju i streljivu (2018), Zakon o prekršajima protiv javnog reda i mira (2000, amended 2021), Zakon o sigurnosti prometa na cestama u Županiji Posavskoj (2020) | various | the share | Not ingested: weapons, public order and road safety, outside 'internal affairs and police officials' (as for Unsko-sanski, MH-152) |
| Bylaws of the Government, the minister and the police director under both laws (14/21 čl. 83, 84; 17/25 čl. 136–138) | various | the share | Not ingested (bylaws) |

## Županija Posavska: spatial planning and construction (MH-163)

Roadmap phase 5, Posavski kanton, spatial planning and construction. Recipe: `scripts/corpus/zp_spatial.py` (the layout
functions of `zp_education.py`); the issues are read from the Government's Proton Drive share with
`scripts/corpus/proton_drive.py`. Searched on 2026-12-19: the chronological registers in the share (1998–2009, 2015,
2018–2025) for law titles naming 'prostorn', 'građen', 'gradnj', 'građevinsk', 'urbanis', 'legalizac', and the text of
every issue of Narodne novine of 2010 to 2026 (1/26 to 15/26, the last in the share on 2026-12-19; the letters the
2016–2023 fonts draw wrong mapped back before searching) for law titles in capitals with those words, for amending laws,
consolidated texts and corrections of the act ('Zakon o izmjenama … Zakona o prostornom uređenju i građenju', 'ispravka')
and for the gazette numbers later acts cite. One law covers both fields: the Zakon o prostornom uređenju i građenju
Županije Posavske 6/16, which repealed the Zakon o prostornom uređenju 5/99 and the Zakon o građenju Županije Posavske
5/99, 7/00, 5/01 (6/16 čl. 204; the 1999 and 2000 registers list 5/99 and the amending laws 7/00, the 2001 register 5/01).
It was amended by 10/19 and 9/24 and is cited as '6/16, 10/19, 9/24' to 2/26. The Government's work programme for 2025
(2/25) plans a further amending law for the second quarter of 2025; none was published by 15/26.

| Act | Gazette | Source | Status |
|---|---|---|---|
| Zakon o prostornom uređenju i građenju Županije Posavske (Assembly, 18. 7. 2016, Broj: 01-02-59/16; in force 26. 7. 2016) | 6/16 | '2010-2019/2016/Narodne novine ŽP broj 6_.pdf' (text layer; the 2016 fonts draw č, ž, đ as 'ĉ', 'ţ', 'Ċ'/'Ď'; three article titles printed without parentheses; five paragraph numbers printed run in; words divided at a line end without a hyphen) | **Ingested** (MH-163), `scripts/corpus/zp_spatial.py` |
| Zakon o izmjenama Zakona o prostornom uređenju i građenju Županije Posavske (Assembly, 2. 10. 2019, Broj: 01-02-85/19; in force 19. 10. 2019) | 10/19 | '2010-2019/2019/Narodne novine ŽP broj 10_.pdf' | **Applied** (čl. 195 st. 1 and 3, čl. 196) |
| Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju Županije Posavske (Assembly, 10. 7. 2024; in force on publication, 10. 7. 2024) | 9/24 | '2024/Narodne novine ŽP br. 9.pdf' (text layer) | **Applied**: čl. 1 (čl. 9 st. 2 tač. i, j), čl. 2 (čl. 121 st. 4), čl. 3 ('grad/' before 'općina' in about a hundred provisions, 239 edits each read in its sentence, and ten word changes) |
| Zakon o prostornom uređenju (5/99, 7/00) and Zakon o građenju Županije Posavske (5/99, 7/00, 5/01) | 5/99 … 5/01 | the share ('1996-1999/1999', '2000-2009/2000', '2000-2009/2001', Word files) | Not ingested: repealed by 6/16 čl. 204 |
| Zakon o komunalnom gospodarstvu (3/17; a Zakon o stavljanju izvan snage in 11/25) and the Zakon o komunalnom gospodarstvu Županije Posavske (6/26), Zakon o poljoprivrednom zemljištu (14/23, amended 9/26), Zakon o održavanju zajedničkih dijelova zgrade u kojoj su stanovi otkupljeni (4/00, 4/03, 10/09) | various | the share | Not ingested: communal services, agricultural land and housing, outside spatial planning and construction (as for Unsko-sanski, MH-154) |
| Bylaws of the Ministry, the Government and the Assembly under 6/16 (rulebooks on the Commissions, decisions on plans and on Commissions, e.g. 3/17, 8/17) | various | the share | Not ingested (bylaws and individual acts) |

## Županija Posavska: civil service law (MH-934)

Recipe: `scripts/corpus/zp_civil_service.py` (the layout functions of `zp_education.py`); edit list in `scripts/corpus/amendments/` (20 edits).
The issues are read from the Government's Proton Drive share with `scripts/corpus/proton_drive.py`; names and SHA-256 in the act's
`meta.json` and the recipe.

| Act | Gazette | Source (folder in the share) | Status |
|---|---|---|---|
| Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj (Assembly, 12. 11. 2013, Broj 01-02-89/13) | 9/13 (20. 11. 2013) | '2010-2019/2013/Narodne Novine NN Broj 9-13.pdf' (text layer) | **Ingested** (MH-934) |
| Zakon o izmjenama i dopunama (30. 12. 2013, Broj 01-02-110/13) | 11/13 (31. 12. 2013) | '2010-2019/2013/Narodne Novine NN Broj 11-13.pdf' | **Applied** (čl. 27, now 26, st. 4; čl. 63 st. 2) |
| Zakon o izmjenama i dopunama (Broj 01-02-26/14) | 2/14 (15. 4. 2014) | '2010-2019/2014/Narodne Novine NN Broj 2-14.pdf' | **Applied** (čl. 25a, 26, 27) |
| Zakon o izmjenama i dopunama (Broj 01-02-64/17) | 6/17 (18. 7. 2017) | '2010-2019/2017/Narodne novine ŽP broj 6_.pdf' | **Applied** (čl. 21, 31, 45, 50, 53, 56, 74, 80a) |
| Zakon o državnim službenicima and Zakon o namještenicima (both 7/10, 5/11) | 7/10, 5/11 | the share | Not ingested: repealed by čl. 85, except their pay provisions, which 9/23 čl. 49 ended |
| Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske | 9/23 (14. 7. 2023; applied from 1. 8. 2023), 2/25 | '2023/Narodne novine ŽP br. 9_.pdf' (text layer; fonts draw č, ž, đ wrong) | **Ingested** by MH-986 (section below) |

Amendment check (2026-12-22): the text of every issue of Narodne novine Županije Posavske from 9/13 to 15/26 in the
Government's share (the letters the fonts draw wrong mapped back) was searched for every amending law, correction,
consolidated text or judgment on the law and for the gazette numbers later acts cite it with; the chronological
registers of 2015 and 2018 to 2025 list none. Found: 11/13, 2/14 and 6/17, applied here. Later acts cite it as '9/13,
11/13, 2/14, 6/17' to 12/26. The Government's work programmes (2/24, 2/25) plan a further amending law; none was
published by 15/26. Not checked: issues after 15/26.

## Županija Posavska: pay law of the authorities (MH-986)

The special law of čl. 44 and 85 of the civil servants law (MH-934). Recipe: `scripts/corpus/canton_pay.py` (the layout functions of
`zp_education.py`); edit list `scripts/corpus/amendments/canton-posavski-zakon-o-placama-i-naknadama-u-tijelima-vlasti-zupanije-posavske.json`
(16 edits). The issues are in the Government's Proton Drive share; names and SHA-256 in the act's `meta.json`.

| Act | Gazette | Source (folder in the share) | Status |
|---|---|---|---|
| Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske (Assembly, 13. 7. 2023, Broj 01-02-67/23) | 9/23 (14. 7. 2023), pp. 436–446 | '2023/Narodne novine ŽP br. 9_.pdf' (text layer; fonts draw č, ž, đ wrong) | **Ingested** (MH-986) |
| Zakon o izmjenama i dopunama (12. 2. 2025, Broj 01-02-8/25) | 2/25 (21. 2. 2025), pp. 51–54 | '2025/Narodne novine ŽP br. 2.pdf' (text layer) | **Applied** (čl. 9, 9a, 14, 17, 21, 25, 27, 28, 35, 38) |
| Zakon o novčanim primanjima zastupnika (1/13, 8/15) and the coefficient decisions 8/07 … 17/21, 2/05 … 3/15 | various | the share | Not ingested: ended by čl. 49 |

Amendment check (2026-12-23): the share lists issues to 15/26. The text of the 76 files of 2023 to 15/26 (registers included) was searched
for amending laws, corrections, consolidated texts, interpretations, repeals and judgments: 2/25 only. Not checked: issues after 15/26.

## Zakon o ustanovama: whether the canton has a law of its own (MH-1190)

It has. Recipe: `scripts/corpus/cantonal_institutions.py`. Searched on 2026-12-23.

| Act | Gazette | Source | Status |
|---|---|---|---|
| Zakon o ustanovama | Narodne novine Županije Posavske 5/98 of 24. 8. 1998, pp. 261–270 | '1996-1999/1998/Broj 5-98.doc' in the share (SHA-256 7538e1f5818bf1a59178f99d4c7f026ed3efdcafad48c838f721eff8c251d164) | **Ingested**, as published; 71 articles, 186 norms |
| Uredba o evidenciji ustanova i postupku upisa u Registar ustanova u Županiji Posavskoj (Government, 20. 10. 1998, under čl. 67 st. 2) | 7/98 | '1996-1999/1998/Broj 7-98.doc' | Read in part, not ingested |

- **Amendment check.** The text of every issue file of the share from 5/98 to 15/26 (no number is missing between them; the issues of 'Službene objave', notices, were left out) and the yearly registers in
  it were searched for the law's title: no act amends, corrects, interprets or repeals it, and acts cite '5/98' alone (last in 1/16). Issue 16/19 has no file extension in the share, so a listing by
  extension misses it.
- The canton's laws point here: the preschool law čl. 19 st. 2 cites the gazette number.

## Županija Posavska: law on the attorney's office (MH-1059)

Recipe: `scripts/corpus/zp_attorney.py` (the layout functions of `zp_education.py`); edit list
`scripts/corpus/amendments/canton-posavski-zakon-o-pravobraniteljstvu.json` (72 edits). The issues are in the Government's Proton Drive share; names and
SHA-256 in the act's `meta.json`.

| Act | Gazette | Source (folder in the share) | Status |
|---|---|---|---|
| Zakon o pravobraniteljstvu (Assembly, 16. 3. 2021, Broj 01-02-17/21) | 4/21 (19. 3. 2021), pp. 111–118 | '2021/Narodne novine ŽP br. 4_ .pdf' (text layer; fonts draw č, ž, đ wrong) | **Ingested** (MH-1059) |
| Zakon o izmjenama i dopunama (27. 8. 2025, Broj 01-02-69/25) | 11/25 (5. 9. 2025), pp. 671–672 | '2025/Narodne novine ŽP br. 11.pdf' (text layer) | **Applied** |
| Zakon o pravobraniteljstvu (31. 12. 2008) and its amending law | 9/08, 8/13 | the share | Not ingested: repealed by 4/21 čl. 41 |
| Zakon o javnom pravobraniteljstvu | 1/97, 5/97, 4/01 | the share | Not ingested: repealed by 9/08 |
| Rulebook on the attorneys' identity card (čl. 23) | 1/22 | the share | Not ingested (bylaw) |

Amendment check (2026-12-23): the text of the issues of 4/21 to 15/26 in the share and the registers of 2021 to 2025 were searched for 'pravobran': 11/25
only. Not checked: issues after 15/26.

## Županija Posavska: local self-government law (MH-1360)

Recipe: `scripts/corpus/cantonal_local_self_government.py`. All ten cantons: `several.md`, "FBiH cantons: laws on local self-government (MH-1360)".

| Act | Gazette | Source | Status |
|---|---|---|---|
| Zakon o lokalnoj samoupravi Županije Posavske (Assembly, 23. 12. 2019, Broj 01-02-112/19) | Narodne novine ŽP 15/19 (23. 12. 2019), from p. 847 | '2010-2019/2019/Narodne novine ŽP broj 15_.pdf' in the Government's share (text layer; fonts draw č, ž, đ wrong) | **Ingested**, as published; 65 articles |
| Zakon o lokalnoj samoupravi (the law before) | 7/00 | the share | Not ingested: ended by 15/19 čl. 64 |

Amendment check (2026-12-24): the text of the share's issues to 15/26 was searched for the law; nothing after 15/19. Not checked: issues after 15/26. **Norms**: extracted in MH-1376 (`corpus/notes/canton-posavski.md`).

## Županija Posavska: weapons and public order (MH-1648)

The row on these laws in the internal affairs section above ("Not ingested") is superseded.

Recipe: `scripts/corpus/zzh_zp_weapons_order.py` (layout functions of `zp_education.py`, notes
`zzh_zp_weapons_order_notes.py`); edit lists `scripts/corpus/amendments/canton-posavski-zakon-o-oruzju-i-streljivu.json` and
`…-zakon-o-prekrsajima-protiv-javnog-reda-i-mira.json`. Folder, name and SHA-256 of each issue are in the recipe.

| Act | Gazette | Status |
|---|---|---|
| Zakon o oružju i streljivu | 4/18, 11/22, 8/25 (earlier 7/09, 7/10, 9/14, ended by čl. 72) | **Ingested**, 115 edits; no consolidated text |
| Zakon o prekršajima protiv javnog reda i mira | 2/16, 18/21 | **Ingested**, 1 edit |
| Zakon o prekršajima protiv javnog reda i mira (2000) | 5/00 | Not ingested: ended by 2/16 čl. 15. The amendment of 2021 that MH-1625 noted is 18/21, of the law of 2016 |

Searched: the chronological registers 2000–2009, 2015 and 2018–2025 and every issue of 2016, 2017 and 2026 (to 15/26). Issues
of 2010–2014 have no register read here; a law of 2016 or 2018 cannot be amended there. In 2026 the weapons law is cited as
'4/18, 11/22 i 8/25' (2/26, 3/26, 4/26, 6/26).

## Police pay decrees and collective agreements (MH-1485)

Found on 25 December 2026 by a search of the extracted text of the gazette (the issues MH-161 read, to 15/26) for pay, base, coefficient or collective agreement next to
'policijskih službenika'. The canton has no police pay law there. Ingested by MH-1818, next section (the agreement in force is 7/25, not 10/19). Leads: `documentation/leads/mh-1485-usk-zp-bpk-police-pay-fbih.md`.

- Uredba o plaćama, dodacima i naknadama policijskih službenika Županije Posavske, Narodne novine ŽP 11/14, 7/15, 8/15, 16/19, 4/22, 8/23 (so cited in 9/26); an earlier one in 2/08.
- Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske, 10/19.

## Županija Posavska: police pay decree and police collective agreement (MH-1818)

Recipe: `scripts/corpus/zp_police_pay.py` (layout functions of `zp_education.py`, notes `zp_police_pay_notes.py`); edit list
`scripts/corpus/amendments/canton-posavski-uredba-o-placama-dodacima-i-naknadama-policijskih-sluzbenika-zupanije-posavske.json`. Folder, name, pages and
SHA-256 of each issue are in the recipe; all from the Government's share.

| Act | Gazette | Status |
|---|---|---|
| Uredba o plaćama, dodacima i naknadama policijskih službenika (Broj 01-02-736/14) | 11/14, 7/15, 8/15 (correction), 16/19, 4/22, 8/23 | **Ingested**, 9 edits; no consolidated text |
| Kolektivni ugovor za policijske službenike u MUP-u (Broj 01-02-370-1/25) | 7/25 | **Ingested**, as published |
| The agreements before it | 13/17, 10/19, 4/22 (extended by twelve months from 1. 6. 2024 in 8/24) | Not ingested: no longer applied |

Searched (2026-12-25): the text of the issues 2018 to 15/26 for both acts. For 2015 to 2017 the decree's amendments rest on later citations: '11/14, 7/15,
8/15, 16/19, 4/22 i 8/23' (7/25 čl. 26). The salary base of users of the canton's budget is a Conclusion of the Government: 10/23, 11/24, 2/25, and 4/26 (185 KM
for 170 KM); not ingested. Not checked: issues after 15/26. The Government's
bylaw on coefficients, pay and allowances that 17/25 čl. 102 and 136 e) order by 28. 12. 2026 is not in the issues of 2026 to 15/26; 13/26 appoints a commission to
draft the minister's rulebook on the supplement (čl. 95). Rulebooks of the minister under čl. 137 did appear (6/26, 10/26, 11/26); they are not on pay.

## Županija Posavska: base for salaries, 2023 to 2026 (MH-1842)

Recipe: `scripts/corpus/zp_pay_base.py`. Files: issues in the Government's gazette archive (Proton Drive share, `scripts/corpus/proton_drive.py`); names, pages and hashes in `meta.json`.

| Act | Gazette | Status |
|---|---|---|
| Conclusion on the base, 152 KM from 1. 7. 2023 | 10/23 (27. 7. 2023) | **Ingested** |
| 160 KM from 1. 7. 2024 | 11/24 | **Applied** |
| 170 KM from 1. 1. 2025 | 2/25 | **Applied** |
| 185 KM from 1. 1. 2026 | 4/26 | **Applied**, the current amount |

- **Amendment check**: issues of 2023 to 15/26; no other conclusion on the base.

## Posavski kanton: laws on public gatherings (MH-2000)

Recipe: `scripts/corpus/cantonal_gatherings_2.py`. File: whole issue 13/24 in the Government's Proton Drive share of the gazette (text layer; address in `meta.json`).

| Act | Gazette | Status |
|---|---|---|
| Zakon o mirnom okupljanju | 13/24 (16. 10. 2024) | **Ingested**, as published |
| Zakon o javnim priredbama | 13/24 | **Ingested**, as published |
| Zakon o javnom okupljanju | 2/16 | Not ingested: ended by the two laws of 13/24 (čl. 35 and čl. 23) |
| Rulebook on the costs of additional security measures (Zakon o javnim priredbama čl. 17 st. 3) | 17/24 | Not ingested |

Amendment check (2026-12-25): the registers of 2024 and 2025 and the text of 14/24 to 15/26; nothing amends them. The other cantons and the Federation: `several.md`, "FBiH cantons: laws on public gatherings (MH-1977)". Norms: 145 (assembly) and 97 (events), MH-2032; conventions: `corpus/conventions/misdemeanours.md`.

## Županija Posavska: Constitution (MH-2241)

Recipe: `scripts/corpus/k10_zp_constitutions.py zp`. **Ingested**: the official consolidated text of 15/23 (27. 10. 2023; Assembly's committee, 9. 10. 2023). Read 2026-12-26.
All files are in the Government's Proton Drive share of the gazette (paths and SHA-256 in `k10_zp_constitutions_notes.py`).

| Issue | Content | Use |
|---|---|---|
| 15/23 | Pročišćeni tekst, with footnotes naming each amendment | **the corpus text** |
| 1/96 | Constitution of 10. 4. 1996, 86 articles | base of the check |
| 3/96, 7/99, 3/00, 5/00 | Amendments I–IV (čl. 59, 59, 8 and 9, 19) | applied for the check |
| 7/04, 18/21 | Amendments V–XII, XIII–XXXIII | applied for the check |

- **Judgments** (operative parts in `amending_acts.jsonl`): U-12/97, U-25/98 (Narodne novine ŽP 1/99), U-48/17. The provisions they name were replaced or deleted by 2021, so nothing is emptied; the name 'županija' stands.
- U-30/04 (14. 12. 2004) found that the proposed Amendments XIII–XLIV of that time concerned a vital interest of the Bosniak people; those were not adopted (XIII–XXXIII are of 2021).

## Županija Posavska: law and decree on the register of officials' property (MH-2924)

Recipe: `scripts/corpus/zdk_zp_officials_property.py zp` and `zpu`. Files: whole issues in the Government's Proton Drive share of the gazette (text layer; address in `meta.json`), folder `2026`.

| Act | Gazette | File, SHA-256 | Status |
|---|---|---|---|
| Zakon o prijavi i postupku provjere podataka o imovini nositelja javnih funkcija u Županiji Posavskoj | 10/26 (4. 9. 2026, pp. 619–627) | `Narodne novine ŽP br.10.pdf`, `97851ec1adb071a1…` | **Ingested**, as published, with its form (pp. 624–627) |
| Uredba o uspostavljanju i vođenju Registra osobnih podataka o imovini i postupku provjere imovine nositelja javnih funkcija u Županiji Posavskoj | 15/26 (14. 12. 2026, pp. 1031–1034) | `Narodne novine ŽP br. 15.pdf`, `20aa3b00cd90f1b8…` | **Ingested**, as published |

The form is ruled tables: the rows and blank cells were read from the rules' positions, and every printed line is compared with the page.
Norms: MH-2979 (done). Amendment check (2026-12-29): the text of 11/26 to 15/26 (15/26 is the last in the share). Not ingested: the rulebook on the Office for the fight against corruption (12/26), a rule of one body.

## Županija Posavska: social protection, families with children, veterans (MH-3046)

Recipe: `scripts/corpus/zp_social.py` (edits in `scripts/corpus/amendments/canton-posavski-*.json`). Whole issues from the Government's Proton Drive share of the gazette; file names and SHA-256 in each `meta.json`, `source_files`. Read 2026-12-29.

| Act | Base | Amending laws applied | Status |
|---|---|---|---|
| Zakon o socijalnoj zaštiti | 5/04 (from p. 155) | 7/09 (p. 640), 13/19 (from p. 702), 18/25 (pp. 1273–1274; in force 7. 1. 2026) | **Ingested**, 178 articles |
| Zakon o zaštiti obitelji s djecom | 9/26 (from p. 408; in force 23. 7. 2026) | none | **Ingested**, 53 articles |
| Zakon o dopunskim pravima branitelja u Županiji Posavskoj | 7/09 (p. 634) | 8/14 (p. 563), 13/20 (from p. 869), 11/22 (p. 875), 14/23 (p. 774) | **Ingested**, 40 articles |

- **Amendment check**: the text of every issue in the share (1/96 to 15/26) searched for titles, amending laws, corrections, consolidated texts and citations; nothing else. The Government's programme for 2025 (2/25) planned another amendment of the veterans' law; none is published to 15/26.
- **Not compared**: page images; the text rests on the PDFs' text layer and the Word files.
- **Repealed by the 2026 law, not ingested**: maternity pay of employed mothers (7/16, 9/23), child allowance (3/17, 11/22), decisions on unemployed mothers (2/05 to 2/25) and on support (1/25).

**Bylaws under these laws: none ingested yet** (MH-3277). Seen in the text of the issues; titles shortened, not checked whether each still applies:

| Law | Bylaws (issues) |
|---|---|
| Social protection | register of institutions 11/26; home care 6/26; health insurance 11/20, 2/26; carer's fee 11/20; share in the costs of placement 13/21, 16/21, 5/25; trainees 6/21, 8/21; homes for the elderly 10/14, 3/25; care for up to ten users 1/19; records of a home 14/24; identity card 5/24; base of the support 1/25; assessment, training, centres 7/04; one-off and other help 2/05 |
| Families with children | procedure and newborn equipment 12/26; amount of the child allowance and two rulebooks of the Health Insurance Institute 10/26 |
| Veterans | health insurance 14/20, 6/26; orthopaedic aids 14/20, 15/23; help in case of death 14/20; amount of the subsistence benefit 18/23, 8/26; one-off help 9/09; sale of flats 1/10 |

Norms: MH-3278; candidate search: MH-3279.
