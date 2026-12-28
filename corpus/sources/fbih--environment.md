# Sources: Federation of BiH: environment, water, hunting, fishing, veterinary matters, advocates, civil procedure, notaries, monuments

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
| fbih | Zakon o zaštiti zraka | 72/24 (13. 9. 2024) | P `Materijali u proceduri_2024/Prijedlog_Zakona_zastiti_zraka(1).pdf` (named a draft, carries the chairs' names) | **Ingested**; ends 33/03, 4/10. No gazette page found (two web searches, MH-2674, 2026-12-28); the municipality of Ilijaš posts it as 72/24 (`https://ilijas.ba/SlDoc/sluzba05/NOVIZakon_zastiti_zraka7224FBIH.pdf`, sha256 `874b13cc…41f9d2`): the same words in all 83 articles, also with the chairs' names |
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

## Civil procedure and notaries (MH-1981)

`corpus/fbih/zakon-o-parnicnom-postupku` and `corpus/fbih/zakon-o-notarima`, built by `scripts/corpus/fbih_civil_procedure_notaries.py` (notes
`fbih_civil_procedure_notaries_notes.py`; edits `scripts/corpus/amendments/fbih-zakon-o-parnicnom-postupku.json`, `…/fbih-zakon-o-notarima.json`).
Read on 2026-12-25. The Government's site answered every request with a bot check, so its register pages were read in the Internet Archive's copies.

| Gazette | Source | SHA-256 |
|---|---|---|
| 53/03 (28. 10. 2003) | Attorney's Office of Kanton Sarajevo, `https://pb.ks.gov.ba/sites/pb.ks.gov.ba/files/2025-03/zakon-o-parnicnom-postupku-53-03.pdf` (retyped) | `6e317852a55787bdc58f9cee53dfea3fbbebb842750779d36426e73b1481c6d3` |
| 73/05 (28. 12. 2005) | `https://web.archive.org/web/20230128141959id_/https://fbihvlada.gov.ba/bosanski/zakoni/2005/zakoni/44bos.htm` | `97d1e03773ee15570a555db2a391309f566f1bf57a4e26da3de5333e0f78b097` |
| 19/06 (19. 4. 2006) | `https://web.archive.org/web/20230321010225id_/https://fbihvlada.gov.ba/bosanski/zakoni/2006/zakoni/15bos.htm` | `2a7f17a48a3d96efad7f2d7830a59fb792c23c528e66b6e5187e069c1423d89a` |
| 98/15 (23. 12. 2015) | `https://web.archive.org/web/20200119190817id_/` + register page `2015/zakoni/26.html` | `fa1458dafbee093dffb549fa720a1b985843abda7e478a65e23b4491b09f9b1a` |
| 45/02 (20. 9. 2002), notaries | `https://web.archive.org/web/20191229050758id_/http://www.fbihvlada.gov.ba/bosanski/zakoni/2002/zakoni/49_bos.htm` | `4bd5377cf9c16052c858f475a479260029d7574fb9f67e946a05a705ce10bc64` |

- **Compared, 53/03**: the register's PDF (`2003/zakoni/64%20zakon%20bos.pdf`, archive copy of 18. 1. 2021, SHA-256 `4f2ec309f1a145a44aa9e4f8ea36a0209284df226459b95b9ae4ba880def91ef`; its text layer lost
  the diacritics), word by word: punctuation, hyphens at line ends and a few forms of words differ (listed in `meta.json`).
- **Compared, 98/15**: the Attorney's Office's copy and the text the Parliament adopted
  (`https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p_14_18/Zakon%20o%20parnicnom%20postupku.pdf`): only punctuation and spacing.
- **Compared, the result**: the consolidation of the Kantonalni sud u Livnu (Croatian, unofficial,
  `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/94602`): the same 496 articles, paragraphs, items and numbers.
- **Compared, 45/02**: the register's Croatian page (`49_hrv.htm`): the same articles and numbers.
- **Constitutional Court of FBiH, U-15/10** (2. 12. 2015, 30/16 of 20. 4. 2016), notaries čl. 6, 27, 73: its page was not found; the operative words are those
  its judgment U-22/16 quotes (`pid=592`, Internet Archive), and the Government's bills of 2018 and 2020 on the notaries law name the same provisions
  (both on parlamentfbih.gov.ba, not adopted as far as the act lists show).
- **Constitutional Court of BiH**: its list of decisions on FBiH acts has U-8/12 (čl. 384 of the civil procedure law compatible); nothing annulled.
- **Amendment check**: act lists of Službene novine FBiH 2002–2026 (`gazette_toc.py --match PARNI --match NOTAR`): the issues above only. Issues 2012/072,
  2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Not read**: the gazette pages; U-15/10 itself and the later rulings in it (59/16, 8/17, 29/18); the bylaws on notaries (61/02, 23/15, 59/15, 59/16, 57/17); the Zakon o vanparničnom
  postupku and the Zakon o izvršnom postupku.
## Civil procedure and enforcement laws (MH-85)

`corpus/fbih/zakon-o-izvrsnom-postupku`, built by `scripts/corpus/civil_procedure.py` (notes `civil_procedure_notes.py`; edits `scripts/corpus/amendments/fbih-zakon-o-izvrsnom-postupku.json`). Read on 2026-12-26;
the Government's register answered. The Zakon o parničnom postupku is above (MH-1981).

| Gazette | Source | SHA-256 |
|---|---|---|
| 32/03 (18. 7. 2003) | `https://fbihvlada.gov.ba/bosanski/zakoni/2003/zakoni/37bos.htm` | `4de8025232b3ca277e21123c998a3279e028bc13de83c724019c9f0aba52b8ac` |
| 33/06 (28. 6. 2006) | the same register, `2006/zakoni/25bos.htm` | `2841026f445475d7c73820c8c98bcd1c86c04235c72b89a5f5965f9722f07c8e` |
| 39/09 (16. 6. 2009) | `2009/zakoni/25bos.htm` | `ad0203a302deecb9377c92a70e07545405e9fe6307a7be8bd42122aaf58bf6e2` |
| 35/12 (25. 4. 2012) | `2012/zakoni/16.html` | `3cb8c6e505065a5547825642b9bba68665bcf3754b56d3490e9c1ce04c040455` |
| 46/16 (15. 6. 2016) | `2016/zakoni/14.html` | `73d0bbba11f75a5c868bf40cef32986f23fa3eae08785781dab434cf20410512` |
| 19/25 (14. 3. 2025) | `https://fbihvlada.gov.ba/bs/15-zakon-o-izmjenama-i-dopunama-zakona-o-izvrsnom-postupku` | `66e344181355d4832707c02dce792b5f350e462d328c4acf3081bb0321523a59` |

- **Compared, 19/25**: the Parliament's PDF of the adopted law (`parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2025/2223-24-B-Zakon_Izvrsnom_postupku.pdf`, SHA-256
  `e1427d22710a105b637d0738e723bc29b0a305dea4ecc7288ddd65adc34a4864`): the same words; it has the paragraph numbers the Government's page leaves out in several articles.
- **Not found**: the corrections 52/03 (not in the act lists) and 39/06 (26. 7. 2006, corrects 33/06).
- **Amendment check**: act lists of Službene novine FBiH 2003–2026 (`gazette_toc.py --match PARNI --match IZVRSNOM --match OVRSN`): the issues above only. Issues 2012/072, 2018/090, 2019/059, 061,
  2022/004, 005 not conclusive.
- **Not read**: the gazette pages; decisions of the Constitutional Courts on this law.

## Non-contentious procedure (MH-2324)

`corpus/fbih/zakon-o-vanparnicnom-postupku`, built by `scripts/corpus/noncontentious.py` (notes `noncontentious_notes.py`; edits
`scripts/corpus/amendments/fbih-zakon-o-vanparnicnom-postupku.json`). Read on 2026-12-26.

| Gazette | Source | SHA-256 |
|---|---|---|
| 2/98 (20. 1. 1998) | gazette pages, Ministry of Economy of Kanton Sarajevo, `https://mp.ks.gov.ba/sites/mp.ks.gov.ba/files/2024-09/zakon_o_vanparnicnom_postupku.pdf` | `87424f0fdc1bf85f742d9c58a4d5f67f929a92d55b36ae6105b3dff4193be882` |
| 2/98, to check the letters | Government's register, Croatian page, `1998/zakoni/2%20h%20zakon_o_vanparnicnom_postupku.htm` | `f35d7d8b518031625eb323d338b5c0542d5b47ba9c3451c93213cef93bd2cdb4` |
| 39/04 (24. 7. 2004) | the same register, `2004/zakoni/27hrv.htm` | `3f7628e53f5c498905fc9ef62187cdf84b898e5b6853edea6958d99d4eec5b0e` |
| 73/05 (28. 12. 2005) | `2005/zakoni/45hrv.htm` | `1dc4a64d3123b7bc5395cf478d77e2ef9da95b59902cecf9ae88621a6ed99fb1` |
| 11/21 (10. 2. 2021) | gazette page, Ministry of Economy of Kanton Sarajevo, `…/2024-09/11-21.pdf` | `0ba3eff4c2e0c6184cce30118b802558c473ac20343caf778e043e2bf008a790` |

- **The gazette pages of 2/98** are set in a Latin YU font whose text layer lacks ž and some spaces. The script puts them back from the register's page and stops at any
  other difference of letters: there is one in čl. 191 and one in a title.
- **Compared**: 39/04 and 73/05 with the gazette pages on mp.ks.gov.ba (`39-04.pdf`, `73-05.pdf`); 11/21 with the text the Parliament adopted (`parlamentfbih.gov.ba`, Usvojeni materijali
  2021): the same words. The register's Bosnian page of 2/98 (`2%20b%20zakon_o_vanparnickom_postupku.htm`) merges paragraphs and is not used.
- **No consolidated text found**: pravosudje.ba's file 82892 is gone.
- **Amendment check**: act lists of Službene novine FBiH 1998 to 2026 no. 100 (`gazette_toc.py --match VANPARNI`): the issues above only. Issues 2012/072, 2018/090, 2019/059, 061,
  2022/004, 005 not conclusive.
- **Pending**: Government bill 03-02-899/2023 of 18. 3. 2026 (`https://fbihvlada.gov.ba/uploads/documents/vanparnicni-postupak-b_1774606451.pdf`), restriction instead of deprivation of legal
  capacity from 1. 1. 2027; not in the act lists.
- **Not read**: decisions of the Constitutional Courts on this law.
