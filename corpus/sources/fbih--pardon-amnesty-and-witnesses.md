# Sources: Federation of BiH: witness protection, pardon, amnesty, register of sexual offenders against children

Part of `corpus/sources/fbih.md`, which names the other parts. The criminal code, criminal procedure and the law on immunity:
`corpus/sources/fbih--criminal-law-and-registers.md`.

## Witness protection, pardon, amnesty, register of sexual offenders (MH-2824)

Recipe: `scripts/corpus/fbih_clemency_witnesses.py` (notes of each act: `…_notes.py`). Read on 2026-12-29. 'Register' is the Government of
FBiH's old register of laws, `https://fbihvlada.gov.ba/bosanski/zakoni/`: copies of the laws as published, not gazette pages.

| Act | Gazette (act list on sluzbenilist.ba) | Text | Compared with |
|---|---|---|---|
| Zakon o zaštiti svjedoka pod prijetnjom i ugroženih svjedoka | 36/03 (29. 7. 2003) | Register, `2003/zakoni/48bos.htm` | Croatian page `48hrv.htm` |
| Zakon o pomilovanju | 22/09 (6. 4. 2009), amended by 91/15 (27. 11. 2015) | Register, `2009/zakoni/12bos.htm`, `2015/zakoni/21.html` | `12hrv.htm`, `21h.html` |
| Zakon o posebnom Registru lica pravomoćno osuđenih … | 13/24 (16. 2. 2024) | Government's new register, `/bs/3-zakon-o-posebnom-registru-lica-…` | The same page under `/hr/` |
| Pravilnik o načinu vođenja posebnog Registra … | 73/24 (18. 9. 2024) | Gazette pages 60–77, `mup.ks.gov.ba/sites/default/files/2024-10/Pravilnik…(2).pdf` (list: `mup.ks.gov.ba/propisi_svi?page=10`) | Serbian and Croatian versions in the same file |
| Zakon o amnestiji | 48/99 (3. 12. 1999) | Register, `1999/zakoni/zakoni%20x/zak%20o%20amnestiji%20bos.htm`, printed without diacritics | `zak%20o%20amnestiji.htm` (Croatian) |
| Zakon o amnestiji za izbjegavanje obaveze služenja vojnog roka | 42/06 (2. 8. 2006) | Register, `2006/zakoni/31bos.htm` | `31hrv.htm` |
| Zakon o amnestiji za nedopušteno držanje minsko-eksplozivnih sredstava i oružja | 5/14 (22. 1. 2014) | Register, `2014/zakoni/3.html` | `3h.html` |

- **Number corrected**: the law amending the pardon law is in 91/15, not 9/15 as a report of the President of the Federation cites it.
- **Amendment check**: act lists of Službene novine FBiH 1994–2026 (`gazette_toc.py`, matches POMILOVANJ, AMNESTIJ, SVJEDOK, POSEBNOM REGISTRU,
  POSEBNOG REGISTRA, SPOLNE SLOBODE): no amendment but 91/15. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Finding the 1999 page**: the register's list for 1999 answers 404 under the usual names; the Internet Archive's index of
  `fbihvlada.gov.ba/bosanski/zakoni/1999/` gave the page's address, and the Government's site still serves it.
- **Forms**: the three forms of 73/24 are pictures in the PDF, transcribed in the recipe.

**Read and not ingested**, with the reason:

| Act | Reason |
|---|---|
| Zakon o amnestiji 9/96, 19/96 (register, `1996/zakoni/id%20o%20amnestiji.htm`, `id%20o%20izmj%20zak%20o%20amnestiji.htm`) | Certain offences up to 22. 12. 1995. From 1991 on 48/99 covers them all; older ones are past the longest limitation (35 years, criminal code čl. 15 st. 1 a) |
| Weapons amnesty 13/00 (`2000/zakoni/11%20b%20amnes…htm`) | Weapons handed over within six months of its entry into force, under čl. 348 of the code of 1998, which the code 36/03 replaced |
| Weapons amnesty 51/02 (`2002/zakoni/53_bos.htm`) | Sets no last day, but covers only čl. 348 of the code of 1998 |
| Weapons amnesty 55/06 (`2006/zakoni/36bos.htm`) | Lasted one year (čl. 11), to September 2007; the longest limitation for that offence (15 years, unless interrupted) ended in 2022 |

**Not read**: the amnesty law 2/95 (11. 2. 1995; the register starts in 1996), the repealed laws on protection of a witness's identity (33/99,
9/01, 17/01) and on pardon (9/96 with amendments), and the gazette pages of the laws.

**Lead**: Uputstvo o načinu trošenja finansijskih sredstava za provedbu mjera zaštite svjedoka, Supreme Court of FBiH, 54/24 (12. 7. 2024), on the
spending of the Court Police's unit. A web search shows a copy on the judiciary's portal (`https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/132016`,
not opened). It sets no rule on the measures themselves, as far as the search result shows.
