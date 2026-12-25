# Sources: Federation of BiH

Records of the sources of particular acts of the Federation of BiH (`fbih`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts, moved unchanged from `corpus/SOURCES.md` by MH-642. A section that covered several legal orders is split by legal order under the same heading, with its table header repeated; its blocks that concern several legal orders (a sweep's lead paragraph) are in `corpus/sources/several.md`. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it. Words such as 'above', 'below', 'next section' or 'the RS table' refer to the order of the old single file: look the section up in that index.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/sources/fbih--finance.md`: taxes, contributions, revenue, budget, debt.
`corpus/sources/fbih--health-and-pensions.md`: health insurance, health institutions and workers, pharmacies, pensions.
`corpus/sources/fbih--labour-and-civil-service.md`: labour, safety at work, civil service and pay.
`corpus/sources/fbih--property-and-planning.md`: property, land, cadastre, spatial planning, crafts.
`corpus/sources/fbih--forests-and-veterinary.md`: forests, forest charges, veterinary charges.
`corpus/sources/fbih--environment.md`: environment, air, water, waste, noise, hunting, fishing, veterinary law, advocates, civil procedure, notaries, national monuments.
`corpus/sources/fbih--business.md`: banking, companies, procurement and concessions.
`corpus/sources/fbih--criminal-law-and-registers.md`: criminal law and procedure, misdemeanours, family, names, registers, citizenship.
`corpus/sources/fbih--social-protection.md`: support of persons with disabilities, foster care (the law on the basics of social protection: `fbih--health-and-pensions.md`).
`corpus/sources/fbih--civil-protection.md`: fire protection and firefighting.

## Administrative procedure bylaws (MH-58)

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| FBiH ZUP čl. 17a st. 4 (61/22) | Pravilnik o jedinstvenom upravnom mjestu (Federal Ministry of Justice) | Službene novine FBiH 23/24 (27. 3. 2024) | **Not freely available**: act texts and issue PDFs of Službene novine FBiH need a subscription; not on fmp.gov.ba (WordPress media and search, 2026-12-14), the old fmp.gov.ba in the Wayback Machine, or fbihvlada.gov.ba (Government acts only) |
| FBiH ZUP čl. 295 st. 1 | Reporting instruction for federal bodies (federal minister of justice); for cantonal and municipal bodies, the head of each cantonal general-administration body | 6/10: 'Uputstvo o načinu iskazivanja podataka u godišnjim izvještajima o rješavanju upravnih stvari u upravnom postupku kantonalnih općinskih organa uprave', listed under 'Potpredsjednik Federacije BiH'; no federal one found 2008–2026 | **Not freely available** (subscription); the cantonal instructions belong to the cantonal sweeps |
| FBiH ZUP čl. 295 st. 2–3 | Forms (obrasci) for federal bodies (federal minister) and cantonal bodies (cantonal heads), "po potrebi" | None from the Federal Ministry of Justice in the act lists 2008–2026 | Not found; may predate 2008 |

## Education bylaws (MH-143)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | — | — | Education is a cantonal competence (MH-142) | No FBiH education bylaws |

## FBiH framework laws for the cantonal internal affairs laws (MH-499)

Gap found in MH-153: the USK Zakon o unutrašnjim poslovima cites the federal Zakon o unutrašnjim poslovima (čl. 81 st. 1) and
applies the Zakon o ministarskim, vladinim i drugim imenovanjima 'ukoliko nije drugačije određeno' (čl. 32 st. 5; Zakon o
policijskim službenicima USK čl. 125 st. 8). Searched on 2026-12-17 in the act lists of Službene novine FBiH 2003–2026
(`gazette_toc.py --gazette fbih --match 'UNUTRASNJIM POSLOVIMA' --match MINISTARSKIM`; unchecked issues 2012/072, 2018/090,
2019/059, 061, 2022/004, 005) and in the Government's registers (old register 2002–2018 via `fbih_register.py list`; the
newer yearly registers 2019–2026, whose 2023, 2025 and 2026 pages did not load, list neither law).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine | 81/14 (3. 10. 2014) | Government register, `/bosanski/zakoni/2014/zakoni/44.htm` (Bosnian; no Croatian page linked) | **Ingested** (MH-499), `scripts/corpus/fbih_interior.py`; no amending act in the act lists |
| fbih | Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine (earlier laws) | 19/03 with Ispravka 21/03; 49/05 with Zakon o dopunama 75/13 | Government register (`2003/zakoni/3bos.htm`, `2005/zakoni/30bos.htm`, `2013/zakoni/33bos.html`) | Not ingested: repealed by 81/14 čl. 102 (49/05, 75/13); the issue named 49/05, which no longer applies |
| fbih | Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine | 12/03 (HR's Odluka kojom se donosi Zakon o ministarskim i vladinim imenovanjima FBiH, 28. 3. 2003), 34/03 (Parliament, 25. 7. 2003), 65/13 (Zakon o izmjenama i dopunama, 23. 8. 2013) | Government register, `2003/zakoni/44bos.htm` (34/03; the 2003 register starts with 19/03, so 12/03 was not read) and `2013/zakoni/21bos.html` (65/13); Croatian pages `44hrv.htm`, `21hrv.html` not used | **Ingested** (MH-499): 34/03 with 65/13 applied by `amend.py` (no official consolidated text found) |

## FBiH Zakon o organizaciji organa uprave (MH-513)

Gap found in MH-499: the Zakon o unutrašnjim poslovima FBiH 81/14 bases federal–cantonal relations on 'čl. od 83. do 86.
Zakona o organizaciji organa uprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH, br. 35/05)' (čl. 65) and
lets the federal bodies perform a canton's tasks directly 'u skladu sa čl. 85. i 86.' (čl. 67); the USK Zakon o unutrašnjim
poslovima cites it too (čl. 22). Searched on 2026-12-17 in the act lists of Službene novine FBiH 2005–2026 (`gazette_toc.py
--gazette fbih --match 'ORGANIZACIJI ORGANA UPRAVE' --match 'ORGANIZACIJI UPRAVE' --match 'ORGANA UPRAVE U FEDERACIJI' --match
'ZAKON O UPRAVI'`; unchecked issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005) and in the Government's registers (old
register 2005–2018 via `fbih_register.py list`; newer yearly registers 2019–2022 and 2024, the 2023, 2025 and 2026 pages did not
load). The Government's site and sluzbenilist.ba each stopped answering for a while during the session and came back.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine | 35/05 (20. 6. 2005) | Government register, `/bosanski/zakoni/2005/zakoni/26bos.pdf` (Bosnian PDF with a text layer; `26hrv.pdf` Croatian, not used) | **Ingested** (MH-513), `scripts/corpus/fbih_administration.py`; no amending act in the act lists |
| fbih | Zakon o upravi u Federaciji Bosne i Hercegovine | 28/97, 26/02 | — | Not ingested: repealed by 35/05 čl. 155 |
| fbih | Pravilnik o obliku i sadržaju iskaznice inspektora organa uprave u FBiH (Federal Ministry of Justice) | 73/06, 15/08 | Act lists only | Not ingested: the inspector's identity card, no bearing on federal–cantonal relations |

## FBiH Zakon o inspekcijama (MH-530)

Gap found in MH-523: the Zakon o organizaciji organa uprave čl. 117 applies its inspection articles to inspections organised in
special inspection administrations 'samo u pitanjima koja zakonom o organiziranju tih inspekcija nisu drugačije uređena'.
Searched on 2026-12-17 in the act lists of Službene novine FBiH 2005–2026 (`gazette_toc.py --gazette fbih --match INSPEKCIJAMA`;
unchecked issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005), in the Government's old register (2005–2018, `fbih_register.py
list`) and in the decision search of the Constitutional Court of FBiH (ustavnisudfbih.ba: the form at `/bs/odluke/odluke_pretraga.php`
posts to `/bs/search_results.php`; its full-text and 'Osporeni akt' queries returned nothing from the runner, but a query by decision
number (`broj_odluke`, the option values of the form) works, and each decision's text is at `/bs/open_page_nw.php?l=bs&pid=<value>`;
the 'Osporeni akt' list names three challenges to the inspection laws, found by querying every decision of 2014–2017). The gazette
act lists do not show the Court's judgments under the law's title.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o inspekcijama Federacije Bosne i Hercegovine | 73/14 (10. 9. 2014) | Government register, `/bosanski/zakoni/2014/zakoni/34.htm` (Bosnian HTML; `34h.htm` Croatian, not used) | **Ingested** (MH-530), `scripts/corpus/fbih_inspections.py`; no amending act in the act lists |
| fbih | Presuda Ustavnog suda FBiH U-1/15 (13. 12. 2016): čl. 37 and čl. 44 st. 1 and 3 not in conformity with the FBiH Constitution | 19/17; Rješenje o neizvršenju 79/18 | ustavnisudfbih.ba, `pid=492` | **Applied** (MH-530): the provisions are removed, čl. 37 recorded in `repealed` |
| fbih | Presuda Ustavnog suda FBiH U-25/17 (24. 1. 2023): čl. 40 does not violate Tuzla's right to local self-government | 15/23 | ustavnisudfbih.ba, `pid=796` | Read: no change to the text |
| fbih | Zakon o inspekcijama Federacije Bosne i Hercegovine, consolidated by the Federal Administration for Inspection Affairs ('73/2014 i 19/2017 – odluka US') | — | fuzip.gov.ba, `/wp-content/uploads/2022/11/Zakon_o_inspekcijama_federacije_bih_sl_novine_fbih_broj_73_2014_19_2017_odluka_us.pdf` (WordPress media search 'inspekcijama') | Not a source of text; compared word by word with the register page: agrees except for the annulled provisions |
| fbih | Zakon o inspekcijama u Federaciji BiH | 69/05 | Government register, `2005/zakoni/40bos-OK.htm` | Not ingested: repealed by 73/14 čl. 178 st. 1 (the Court's 'Osporeni akt' list also names a challenge to 69/05, not read) |
| fbih | Zakon o tržišnoj inspekciji Federacije BiH | 2/95 | — | Not ingested: repealed by 73/14 čl. 178 st. 2 |

## State framework law on scientific research (MH-730)

No FBiH law on scientific research binds the cantons: none exists. The state framework law (Službeni glasnik BiH 43/09)
is in `corpus/state/`; its record is in `corpus/sources/state.md` under the same title.
- **Act lists.** Službene novine FBiH 2001–2026 were searched with gazette_toc.py: first `--match 'NAU.NOISTRA' --match
  'ZNANSTVENOISTRA' --match 'NAU.NO-ISTRA' --match 'ZNANSTVENO-ISTRA' --match 'NAU.NOM RADU' --match 'NAU.NI RAD'`, then
  on the same cache `--match '^ZAKON.*(NAUK|NAU.N|ZNANOST|ZNANSTVEN|ISTRA.IVA)' --match '^UREDB.*(NAUK|ZNANOST|NAU.N)'`.
  2,459 issues were read on 2026-12-21; issues 2012/072, 2018/090, 2019/059, 2019/061 and 2022/004–005 are unchecked,
  and the lists before 2001 are not free. They show no FBiH law on research. The only federal acts found are the
  Government's decrees on federal science awards (66/20, 18/23, 32/26) and the Zakon o geološkim istraživanjima (9/10,
  mining).
- **Ministry work plan.** The Federal Ministry of Education and Science's three-year work plan 2025–2027 ('Trogodišnji
  plan rada Federalnog ministarstva obrazovanja i nauke za period 2025-2027. godina', May 2024,
  `https://fmon.gov.ba/Upload/Dokumenti/c9427a54-37a4-44cb-beea-508ac1b7224c_Trogodisnji%20plan%20rada%202025%202027_radna%20verzija.pdf`)
  lists its legal framework. The list includes the state framework laws (among them 'Okvirni zakon o osnovama
  naučno-istraživačke djelatnosti … („Službeni glasnik BiH“, broj: 43/09)') and no FBiH law on research. The plan also
  schedules '4.16. Izrada Zakona o naučno-istraživačkom radu u Federaciji Bosne i Hercegovine' (IV kvartal 2025–2027,
  result 'Izrađen nacrt Zakona o naučnoistraživačkom radu').
- **Who regulates research.** The state framework law (čl. 21: the entities, cantons and Brčko District regulate by their
  own laws what it leaves open) and the cantonal laws: USK 4/21 and TK 14/17 are in `corpus/`; ZDK 11/17 and KS 26/16 were
  seen in the registers.

## FBiH laws on associations and foundations and on administrative disputes (MH-996)

Built by `scripts/corpus/fbih_associations_disputes.py`. Probed on 2026-12-23.

| Act | Gazette | Text used |
|---|---|---|
| Zakon o udruženjima i fondacijama | 45/02 (20. 9. 2002) | the Government's old register, `https://fbihvlada.gov.ba/bosanski/zakoni/2002/zakoni/47_bos.htm` (Croatian `47_hrv.htm`: the same numbers in every article) |
| Authentic interpretation of its čl. 52 | 85/07 (28. 11. 2007) | read, `…/2007/zakoni/21bos.htm`; quoted in `meta.json`, not an act of its own |
| Zakon o upravnim sporovima | 9/05 (16. 2. 2005) | the same register, `…/2005/zakoni/3bos.htm` (Croatian `3hrv.htm`: the same numbers in every article) |

- **Compared**: 45/02 with `https://fmks.gov.ba/wp-content/uploads/2013/06/67.pdf` (Federal Ministry of Culture and Sports): the same words.
  No gazette page of either law was read; `propisi.ks.gov.ba/…/zakon_o_upr.sporovima_9.05.pdf`, which search engines list, returns 404.
- **Lost numbers**: both register pages of 9/05 print list items with '•' where the law cites 'tač. 1)', '2)', …. A numbered copy would settle it.
- **Amendment check**: act lists of Službene novine FBiH 1996–2026 (`gazette_toc.py --gazette fbih`), no amending law of either; issues 2012/072,
  2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Earlier laws, not ingested**: associations 6/95, foundations 16/98, humanitarian organisations 35/98 (partly kept by 45/02 čl. 56);
  administrative disputes 2/98, 8/00.
- **Bylaws seen in the act lists, not ingested**: 61/02, amended 8/08 (keeping the register of associations, foundations and foreign NGOs).

## Decree with the force of law on institutions, the 'Zakon o ustanovama' (MH-1185)

`corpus/fbih/uredba-sa-zakonskom-snagom-o-ustanovama`, built by `scripts/corpus/fbih_institutions.py`. Probed on 2026-12-23.

| Issue | Act | Copy | SHA-256 |
|---|---|---|---|
| 6/92 with 8/93 applied | Uredba sa zakonskom snagom o ustanovama (3. 6. 1992) | **Text used**: Federal Administration for Inspection Affairs, `https://fuzip.gov.ba/wp-content/uploads/2022/10/Uredba_sa_zakonskom_snagom_o_ustanovama_sl_list_rbih_broj_6_92_8_93-2.pdf` (machine-read print; the same file at zavidovici.ba) | `993f06e4e6c57a58e4f654908db8faeafc40289eff6fefc4b2a9f477d13ff439` |
| 6/92, then 8/93 whole | the same, and the decree amending it (8. 4. 1993) | **Compared**: Kanton Sarajevo Ministry of Justice, `https://mp.ks.gov.ba/sites/mp.ks.gov.ba/files/2024-09/uredba_sa_zakonskom_snagom_o_ustanovama_1.pdf` (retyped; `…_2.pdf` there has the same text) | `2adb9e484791c14be79516852be68148c9c2fd8d000d2d560f045f87e3fae11d` |
| 13/94 | Zakon o potvrđivanju uredbi sa zakonskom snagom | **not found**; named by the Historical Archive of Sarajevo's list, `http://www.arhivsa.ba/wordpress/?page_id=313` | |

- **More copies of the retyped text**, no independent witness: the employment service of Kanton Sarajevo (szks.ba), zppks.ba, the Historical
  Archive of Sarajevo (a Word file).
- **Gazette pages**: not found. A page or scan of 6/92 would settle čl. 56 and the other places `meta.json` lists where the copies differ.
- **Amendment check**: act lists of Službene novine FBiH 1996–2026: no act amending or repealing it. Seen there, not in `corpus/`: laws
  on social welfare institutions (31/08, 27/12, 64/22).
- **Cantonal laws of the same name.** The Posavina preschool law cites a Zakon o ustanovama in Narodne novine Županije Posavske 5/98 (its čl. 19
  st. 2) and the Zapadnohercegovački one in Narodne novine ŽZH 7/98 (its čl. 8 st. 2). Neither is in `corpus/`. Check which law a canton means first.

## FBiH law on the Federal Attorney's Office (MH-1066)

Recipe: `scripts/corpus/attorney_appointments.py --act fbih-attorney`. Searched on 2026-12-23. The law is on the site of the Federal
Attorney's Office (`https://pravobranilastvofbih.gov.ba/zakoni/`), folder `/wp-content/uploads/2025/07/` (the same bytes under `2018/11/`):

| File | Gazette | SHA-256 |
|---|---|---|
| `2-95-pravobranilastvo.pdf` | 2/95 (11. 2. 1995), gazette pages, YU font | `51208b2a3b37d7de59f0898b4b1f6f38bb9871784893827243963ce164109006` |
| `12-98-pravobranilastvo.pdf` | 12/98 (8. 4. 1998), gazette pages, YU font | `b270789b849a4c7940603388546e1d1d26254c0c341a4e0f9384db88af730280` |
| `18-00-pravobranilastvo-3.pdf` | 18/00 (23. 5. 2000), retyped | `8bea7c9cdad9b951da4a727bbc1c83f69e08ad7283ec5fe9b1bbcb02b37e62af` |
| `61-06-pravobranilastvo.pdf` | 61/06 (16. 10. 2006, pp. 6466–6467), gazette pages, YU font | `b855a67820668171a01d3a04b78da6f61d2ffacd0bd5f0ed123c78d31fcbed5a` |

- **Second copies.** The amending laws of 1998, 2000 and 2006 are on the Government's old register pages (`fbihvlada.gov.ba/bosanski/zakoni/…`);
  that of 61/06 was compared. Consolidated copies on lawyers' sites are private and were not used.
- **Amendment check.** Act lists of Službene novine FBiH (`gazette_toc.py --from 1996 --to 2026 --match PRAVOBRAN`; lists from about 2004):
  only 61/06. The Government's registers of 1998, 2000 and 2002–2018 list 12/98, 18/00 and 61/06.
- **Not found.** No official consolidated text. A draft of a new law (Nacrt, 2017) is known only from a search result: the Parliament's site did not
  answer, and no act list has such a law.

## FBiH law on courts (MH-1368)

`corpus/fbih/zakon-o-sudovima-u-federaciji-bosne-i-hercegovine`, built by `scripts/corpus/fbih_courts.py` (edit list
`scripts/corpus/amendments/fbih-zakon-o-sudovima-u-federaciji-bosne-i-hercegovine.json`). Read on 2026-12-24.

| Gazette | Source | SHA-256 |
|---|---|---|
| 38/05 (4. 7. 2005) | `https://fbihvlada.gov.ba/bosanski/zakoni/2005/zakoni/28bos.htm` | `b75c85fac7bf21ad426c01aaeb34091e3f5959e2c3be4d2391b2000605165399` |
| 22/06 (8. 5. 2006) | `https://fbihvlada.gov.ba/bosanski/zakoni/2006/zakoni/18bos.htm` | `f6e3aef987acc25d5680c67467aef78c7b68a94bb6c68d85b2a084eca103a18b` |
| 63/10 (29. 9. 2010) | `https://fbihvlada.gov.ba/bosanski/zakoni/2010/zakoni/44bos.html` | `1d25bbac6281e6737e5b0cab01052143e9b10f1bd45100f73255338d643f65a0` |
| 72/10 (4. 11. 2010), correction of 63/10 | `https://fbihvlada.gov.ba/bosanski/zakoni/2010/zakoni/44b.html` | `148f7542a78d7fe9fd63a6ffda93d0e2d4a4551c883e7e9a8691e18ff5e99550` |
| 7/13 (25. 1. 2013) | `https://fbihvlada.gov.ba/bosanski/zakoni/2013/zakoni/4.html` | `7a0b04ae0173914c03a08deb74518852ba797fb03c270b4721cf07f5ea518221` |
| 52/14 (2. 7. 2014) | `https://fbihvlada.gov.ba/bosanski/zakoni/2014/zakoni/17.html` | `fc67150df5efddfea0fdb6903109aed6af3edfc4997b15bb237694475dec816e` |
| 85/21 (22. 10. 2021), as adopted | `https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2021/Zakon_sudovi_FBiH_Sarac_bos.pdf` | `77b8b8db60c99a4fc06b4231f2aa063476ae89cf56d6db02250f70a0d14ede55` |

- **Compared.** 38/05 with a copy on the judiciary's portal, `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/125453`: the same words. The consolidation with
  the portal's integral text of February 2013 (`https://portalfo2.pravosudje.ba/vstvfo-api/vijest/download/2685`, a Word file, 'samo za internu upotrebu'): the same up to 7/13 but for punctuation and
  inflection; it prints 'Konjic' where the register's page of 7/13 has 'Konjici'.
- **85/21.** The Government's register of 2021 lists the law without a link. The PDF does not name its gazette number; the act list of 85/21 has the only law of this title.
- **Amendment check.** Act lists of Službene novine FBiH 2005–2026 (`gazette_toc.py`): these six only. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Not read**: the gazette pages; the earlier laws (Zakon o Vrhovnom sudu FBiH 2/95; the cantonal laws on courts; the Zakon o postupku upisa pravnih lica u sudski registar 4/00).

## Local self-government law (MH-1043)

`corpus/fbih/zakon-o-principima-lokalne-samouprave-u-federaciji-bosne-i-hercegovine`, built by `scripts/corpus/fbih_local_self_government.py` (edit list
`scripts/corpus/amendments/fbih-zakon-o-principima-lokalne-samouprave-u-federaciji-bosne-i-hercegovine.json`). Read on 2026-12-24.

| Gazette | Source | Read |
|---|---|---|
| 49/06 (30. 8. 2006) | Government register, `https://fbihvlada.gov.ba/bosanski/zakoni/2006/zakoni/34bos.htm` (Croatian `34hrv.htm`, not used) | The text. Općina Ilijaš's copy, `https://www.ilijas.ba/SlDoc/sluzba07/ZakonoprinloksamoupFBiH.pdf`: the same words; čl. 44 in two paragraphs |
| 51/09 (5. 8. 2009), decision of the High Representative of 29. 7. 2009 | `https://www.ohr.int/odluka-kojom-se-donosi-zakon-o-dopuni-zakona-o-principima-lokalne-samouprave-u-federaciji-bosne-i-hercegovine-2/` | Applied: čl. 60a, financing of Mostar in 2009, spent |

- **ohr.int** answers 406 to a request without a full browser User-Agent; the Internet Archive has the page (14. 5. 2026).
- **Amendment check**: act lists of Službene novine FBiH 2006–2026 (`gazette_toc.py --match "PRINCIPIMA LOKALNE"`): only 49/06; the list of 51/09 prints two decisions of the
  High Representative without their subject. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Bill, not adopted as far as found**: a draft amending law of 2020 (čl. 20a–20c, local communities), parlamentfbih.gov.ba.
- **Not read**: the gazette pages; the judgments of the Constitutional Court of FBiH on the law. **Norms**: extracted in MH-1354 (`corpus/notes/fbih.md`).
- **Office work rulebooks** (for BIH-1455), not found by MH-1043: ingested by MH-1355 (`fbih.md`).

## Office work rulebook (MH-1355)

Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine (Federal Minister of Justice, 35/05 čl. 153 st. 1). Recipe:
`scripts/corpus/office_work_rulebooks.py`.

| Text | Where | What was used |
|---|---|---|
| 96/19 (20. 12. 2019) | Federal Police Administration, `http://www.fup.gov.ba/wp-content/uploads/2020/07/Pravilnik-o-kancelarijskom-poslovanju-u-FBiH-bosanski-jezik.pdf`, SHA-256 `0dee5ed9a9c8f913c7b0627bdbd6943c6a3f29a4b02d8869db9ab57f4de1b4bd` | The Bosnian text, 100 articles (text layer), and the forms 1–18 (pp. 36–66, page images, read on renderings, MH-1739: `scripts/corpus/transcribed/fbih-pravilnik-o-kancelarijskom-poslovanju-96-19-obrasci.txt`). Compared: the Croatian copy, `https://szzhnz-k.ba/pdf/pravilnici/Pravilnik-o-uredskom-poslovanju-u-FBiH.pdf` |
| 91/23 (24. 11. 2023) | The same site, `http://fup.gov.ba/wp-content/uploads/2025/03/PRAVILNIK-O-IZMJENAMA-I-DOPUNAMA-PRAVILNIKA-O-KANCELARIJSKOM-POSLOVANJU-U-FEDERACIJI-BOSNE-I-HERCEGOVINE-BOS.pdf`, SHA-256 `aaa5289bbfc6662a7d3881f9800272d70afbfc1c377e073fcb7598bcf201a6ca` | All 12 amending articles applied; every inserted text was found in the act |

- **73/19 not ingested**: its text was not found. 96/19 čl. 99 repealed it on 28. 12. 2019; 96/19 is a new rulebook, not a second publication, and it
  has been applied since 1. 1. 2020.
- **Tried**: arhivfbih.gov.ba and mup.ks.gov.ba (404). The gazette pages need a subscription.
- **Amendment check**: act lists of Službene novine FBiH 2019–2026 (`gazette_toc.py --match "KANCELARIJSKOM POSL" --match "UREDSKOM POSL"`, 24. 12. 2026): 73/19
  (4. 10. 2019), 96/19 and 91/23 only. Issues 2019/059, 061, 2022/004, 005 not conclusive.
- `several.md`, "Administrative procedure bylaws (MH-58)", left the legal basis open: it is 35/05 čl. 153 st. 1 (preamble of 96/19).
- **Norms**: 499 (MH-1373; `corpus/notes/fbih.md`).

## Law on the election and recall of municipal mayors (MH-1386)

`corpus/fbih/zakon-o-izboru-prestanku-mandata-opozivu-i-zamjeni-nacelnika-opcina-u-federaciji-bosne-i-hercegovine`, built by `scripts/corpus/fbih_mayors.py`. Read on 2026-12-24.

| Gazette | Source | Read |
|---|---|---|
| 19/08 (16. 4. 2008) | Government register, `https://fbihvlada.gov.ba/bosanski/zakoni/2008/zakoni/6bos.htm` | The text (Bosnian). The Croatian page `6hrv.htm` was read beside it: the same content |

- **Amendment check**: act lists of Službene novine FBiH 2008–2026 (`gazette_toc.py --match NACELNIK`, `"PRESTANKU MANDATA"`, `OPOZIV`): only 19/08; the other hits are decisions of the
  Central Election Commission and appointments. The Government's registers of 2009–2018 list none. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Amendment asked for, not found**: with the law the House of Peoples obliged the Government to propose amendments within 60 days (minutes of its 12th session, 23. 4. 2008,
  `https://parlamentfbih.gov.ba/v2/userfiles/Zapisnik_12_sjednice_bos.pdf`).
- **Not read**: the gazette page; the repealed Zakon o direktnom izboru općinskog načelnika 20/04 (15. 4. 2004); the Constitutional Court of FBiH's judgments, for which only a web search was made.

## Administrative fees law (MH-1395)

Recipe: `scripts/corpus/administrative_fees.py --act fbih`; URLs and text fixes in `administrative_fees_notes.py`.

| Text | Source | SHA-256 |
|---|---|---|
| 6/98 (9. 3. 1998), base | Tax Administration of FBiH, `pufbih.ba` ("Z10 - Takse"), retyped PDF | `f456c13c961a1cc6a529292441c11c96497b806a31d95b8beeeccb735bd26965` |
| 6/98 and 8/00 (15. 3. 2000) | The Government's register of laws, `fbihvlada.gov.ba`, pages without diacritics | `8134dd230198e727d85511902125d723bc097fae161ca656ddea2e053a863996`, `8d787fbeebc46fa33e3cd92565e174096523fb80075d0b09b00c79078b982111` |
| 43/13 (5. 6. 2013) | The same register, Bosnian page | `24ec4137bd637387e417d0d71b19c673059b04ee2cd88e144c14e8f0e9dd3e07` |
| Unofficial consolidation to 98/17, compared only | Tax Administration of FBiH | `fdee8dab5586524841911d01547c44bd514cc56600dbfd11c8347a703c842b7f` |

- **Not ingested**: the tariff (Tar. br. 1 to 57), which is part of the law. 45/10 (29. 7. 2010) and 98/17 (20. 12. 2017), read on the Tax Administration's site, change only the tariff.
- **Not read as published**: the gazette pages. Open because of that: the range in čl. 7, "tar. br. 1-6" in the PDF of 6/98 but "16" in the register and the consolidation (`meta.json`).
- **Amendment check**: act lists of Službene novine FBiH 1996–2026 (`gazette_toc.py --match "UPRAVNI[MH].(TAKS|PRISTOJB)"` and the like, 24. 12. 2026): these five laws only. Issues 2012/072, 2018/090,
  2019/059, 061, 2022/004, 005 not conclusive.
- **Bylaws seen in the lists, not ingested**: the rulebooks on federal fee stamps, 34/99 with 1/08 and 7/13, and the new one, 77/26 (30. 9. 2026) with 86/26 (4. 11. 2026).

## Electricity law (MH-1453)

| Act | Gazette | Source | Status |
|---|---|---|---|
| Zakon o električnoj energiji Federacije BiH | Službene novine FBiH 60/23 (9. 8. 2023) | Text: the Government's 2023 register (`fbihvlada.gov.ba/bs/8-zakon-o-elektricnoj-energiji-federacije-bosne-i-hercegovine`). Compared with the gazette pages, text-layer PDFs posted by Elektroprivreda BiH (`epbih.ba/upload/documents/Zakon%20o%20elektricnoj%20energiji%20FBiH_%20br.%2060_2023%20od%2009.08.2023.pdf`, whole law) and the State Electricity Regulatory Commission (`derk.ba/DocumentsPDFs/Zakon-o-elektricnoj-energiji-FBiH-b.pdf`, to čl. 170 st. (1)): only two line-end hyphens differ | **Ingested**, 174 articles; recipe `scripts/corpus/fbih_electricity.py`; norms not extracted yet |
| Opšti uslovi za isporuku i snabdijevanje električnom energijom (FERK, the energy regulator; bylaw under čl. 112) | 59/24 (31. 7. 2024), 43/25 (11. 6. 2025) | Section "General conditions for supplying electricity (MH-1456)" below | **Ingested** (MH-1456) |
| Zakon o energiji i regulaciji energetskih djelatnosti u FBiH | 60/23 | `epbih.ba`, `derk.ba/DocumentsPDFs/Zakon-o-energiji-i-regulaciji-energetskih-djelatnosti-u-FBiH-h.pdf` (Croatian) | Not ingested: a lead |

- **Amendment check** (2026-12-24): the act lists of Službene novine FBiH 2002 to 2026 (`gazette_toc.py --match ELEKTRIČN`) list no act amending 60/23.
- **Repealed** by 60/23 čl. 173: 66/13, 94/15, 54/19, 1/22, 61/22, except čl. 42 of that law. Not ingested.
- `www.ferk.ba` itself answers with a script that redirects; use `/_ba/`.

## General conditions for supplying electricity (MH-1456)

| Act | Gazette | Source | Status |
|---|---|---|---|
| Opšti uslovi za isporuku i snabdijevanje električnom energijom (FERK) | Službene novine FBiH 59/24 (31. 7. 2024) | FERK, `https://www.ferk.ba/_ba/images/stories/2024/63_opsti_uslovi_za_isporuku_i_snabdijevanje_elektricnom_energijom_59_24_bs.pdf`: the gazette pages 33 to 56 with a text layer (end of the Cyrillic text, the whole Bosnian text, start of the Croatian one) | **Ingested**, 86 articles and the Prilog; recipe `scripts/corpus/fbih_electricity_supply.py`; norms: MH-1458 |
| Odluka o izmjenama i dopunama | 43/25 (11. 6. 2025) | Gazette page 96, `https://mojaenergija.epbih.ba/wp-content/uploads/2023/12/FERK_Odluka-o-izmjenama-i-dopunama-Opstih-uslova-za-isporuku-i-snabdijevanje-el.-en.-Sl.-novine-FBiH-43-2025-od-11.06.2025-1.pdf` (text layer); FERK's own copy, `/_ba/images/stories/2025/odluka_izmjena_opstih_uslova_bs.pdf`, has the same words (Bosnian text, čl. 1 to 6) | **Applied** (`scripts/corpus/amendments/fbih-opsti-uslovi-za-isporuku-i-snabdijevanje-elektricnom-energijom.json`) |
| Odluka o izmjenama i dopunama, adopted on 22. 12. 2026 (06-02-1-1164-14/26) | not published up to 100/26 (23. 12. 2026) | FERK, `/_ba/images/stories/2026/odluka_o_izmjenama_i_dopuna_opstih_uslova_bs.pdf` (text layer) | **Not applied**: in force on the eighth day after publication (MH-1799) |

- **Amendment check** (2026-12-24): the act lists of Službene novine FBiH 2024 to 2026 (`gazette_toc.py --match ELEKTRI --match FERK --match REGULATORN`) show only 43/25.
- **Decision of 22. 12. 2026, checked again** (2026-12-25, MH-1459): the newest act list is still 100/26 (23. 12. 2026); its only act of FERK is the decision on the share of renewable electricity for 2027. Search by issuing body, `gazette_toc.py --body FERK --match .`: the lists name most of FERK's decisions only 'ODLUKU', so a title pattern misses them. FERK's site answered every request of that day, its PDF files included, with a browser check ('One moment, please...', status 200, HTML), so the decision's text was not read again.
- FERK's list of the act's versions: `/_ba/index.php/akti-ferk-a/pravilnici/18555-opsti-uslovi-za-isporuku-elektricne-energije` (also the replaced Opšti uslovi 89/14, 7/18, 84/19, 101/22 and the explanatory notes).
- **Quirks**: the extractor drops the hyphens of 'odgojno-obrazovnih', 'stambeno-poslovne', 'ODS-u' and 'ODS-a' at line ends and joins the items 'aa)', 'bb)' … to one line; the recipe restores both. Everything kept as published is in `meta.json`.

## Službeni list SRBiH 1984–1990: scanned issues on sistory.si (MH-1471)

| Source | URL | Format | Script | Consolidated | Runner access | Notes |
|---|---|---|---|---|---|---|
| Službeni list SRBiH 1984–1990, scans of the Slovenian digital library SIstory | https://www.sistory.si/media/legacy/publikacije/55001-56000/ | PDF per issue, scan with a rough OCR layer | Latin and Cyrillic by turns | No | **Yes** (files; the search page is closed to automated requests: do not work around it) | For laws taken over from SR BiH (MH-1471). Path `<id>/<file>`: 1984 no. N is 55280+N, `SL_SR_BIH_YYYY-MM-DD_NNN.pdf`; 1987 no. 12 is 55439; 1988 no. 1 is 55473 (`SL_BIH_…`); 1989 no. N is 55519+N; 1990 no. N is 55567+N (`SV_SR_BIH_…`). The file name needs the issue's date. Read the page image: the OCR of Cyrillic is poor. No RBiH issue (1992–1995) was found. |

## Judgments of the Constitutional Court of FBiH (MH-1152)

| Text | Where | Use |
|---|---|---|
| Judgments, rulings and opinions of the Court, 1997 to September 2026 | `https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=N` (Croatian `hr/…l=hr`); before 2010 `http://www.ustavnisudfbih.ba/bos/odluke/odluke/uN_YY.htm`. The site does not answer; the Internet Archive's copies, 487 pages, read 2026-12-24 | operative parts matched against the corpus; table `documentation/maintenance/mh-1152-judgments.tsv` |
| U-8/16 Maglaj (25. 10. 2016, 96/16 of 7. 12. 2016), Zakon o matičnim knjigama čl. 72a | Službene novine Općine Maglaj 7/16, `https://www.maglaj.ba/slike2/sl_novine/sl_novine_7_16.pdf`, pp. 314 ff., read 2026-12-25 (MH-1480) | **Applied** (`scripts/corpus/fbih_registers.py`); until then U-27/18 Zenica (40/19) stood in its place |
| 61 judgments and rulings of 1998 to 2018 and one opinion of 2026 the Court's pages do not have | gazettes of cantons and of Maglaj, papers of the Parliament of FBiH, ministries' copies in the Internet Archive; address of each in `documentation/maintenance/mh-1480-judgments.tsv` (MH-1480) | matched against the corpus; only U-8/16 changed a text |
| The Court's list of its judgments not carried out, 2011 to 2019 (letter S-16-1/20 of 25. 2. 2020) | `https://parlamentfbih.gov.ba/v2/userfiles/file/delegatski_odgovori_2020/odg_aner_5_sjednica.pdf` (scan with a poor text layer) | names the subject of judgments not read: `mh-1152-not-read.tsv`, last column |
| U-48/17 (56/18), constitutions of the Hercegovačko-neretvanski and Zapadnohercegovački kanton (and of the Posavski, not ingested) | the same, pid=545 | **Applied** (`scripts/corpus/hnk_government_constitution.py`, `attorney_appointments.py`) |
| Judgments published in Službene novine FBiH, most of 2011–2016 | text for subscribers only (sluzbenilist.ba); act lists print 'PRESUDU' without number or law | **Not read**: `corpus/MAINTENANCE.md`, `documentation/maintenance/mh-1152-not-read.tsv` |

## Material support to families with children (MH-1537)

| Text | Where | Use |
|---|---|---|
| Zakon o materijalnoj podršci porodicama s djecom u Federaciji BiH, 52/22 (1. 7. 2022) | the Government's register, `https://fbihvlada.gov.ba/bs/29-zakon-o-materijalnoj-podrsci-…`, read as `https://web.archive.org/web/20230128225156id_/…`; Croatian text `https://web.archive.org/web/20230401162959id_/https://fbihvlada.gov.ba/hr/29-…` | text of the act; the Croatian one compared by numbers |
| Zakon o izmjenama i dopunama, 58/24 (26. 7. 2024) | the same, `/bs/13-zakon-o-izmjenama-i-dopunama-…`, read as `https://web.archive.org/web/20250123011350id_/…`; the law as adopted: `https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2024/Zakon_mat_podr%C5%A1ka_bos.pdf` | applied; the two agree word for word |
| Pravilnik o potrebnoj dokumentaciji za ostvarivanje prava na dječji dodatak, 69/22 (31. 8. 2022) | `corpus/sources/fbih--social-protection.md` | ingested with its successor 71/24 (MH-1868) |

`fbihvlada.gov.ba` answered the runner on 2026-12-24 with a page that asks for a browser ('One moment, please...'), for the new and the old register alike. It was not
worked around: use the Wayback Machine's copies (list them with its CDX API) or the Parliament's folders.

## Law on proceedings before the Constitutional Court of FBiH (MH-1723)

Recipe: `scripts/corpus/fbih_constitutional_court.py` (`--compare` lists the differences from the Bosnian page).

| Text | Where | Use |
|---|---|---|
| 6/95, the Court's Serbian copy | `http://www.ustavnisudfbih.ba/sr/dokumenti/zakon_o_postupku.pdf`, Internet Archive's copy of 22. 12. 2018 | The base text |
| 37/03 (31. 7. 2003), the Court's Serbian copy | `http://www.ustavnisudfbih.ba/sr/dokumenti/zakon_o_izmjenama_zakona_o_postupku.pdf`, copy of 22. 12. 2018; its footnote names the gazette | Applied (`scripts/corpus/amendments/`) |
| 6/95, the Court's Bosnian page, with the decree of promulgation | `http://www.ustavnisudfbih.ba/bos/osnov/zakon.html`, copy of 15. 7. 2004 (windows-1250) | Compared word by word: differences of language only |
| Poslovnik of 24. 6. 2010 (40/10), Bosnian | `http://www.ustavnisudfbih.ba/bs/dokumenti/poslovnik.pdf`, copy of 28. 3. 2016 | Ingested by MH-1735, next section |

- **Access.** The Court's site timed out from the runner on 2026-12-25. The Internet Archive answered on and off ('Temporarily Offline', status 200): check that a download is not that page.
- **No Bosnian copy of 37/03**: `/bs/dokumenti/` and `/hr/dokumenti/` with the same file name have no copy in the Archive (404), nor `/bos/osnov/izmjene.html`.
- **Amendment check**: act lists of Službene novine FBiH 1996–2026 (`gazette_toc.py --gazette fbih --match 'USTAVNIM SUDOM' --match 'USTAVNOM SUDU' --match 'POSLOVNIK.*USTAVNOG SUDA'`): only 37/03;
  the Court cites '6/95 i 37/03' in 20/26. Rules of procedure: 2/96, 34/98, 39/04, 40/10, changed by 18/16, 26/23, 37/24, 98/25. Not conclusive: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005.
- **Not read**: the gazette pages of 6/95 and 37/03 (subscription; the lists start in 1996).

## Rules of procedure of the Constitutional Court of FBiH (MH-1735)

Recipe: `scripts/corpus/fbih_constitutional_court_rules.py` (`--compare` lists the differences from the Bosnian copy).

| Text | Where | Use |
|---|---|---|
| 40/10 (14. 7. 2010), Serbian | `http://www.ustavnisudfbih.ba/sr/dokumenti/poslovnik.pdf`, Internet Archive's copy of 23. 11. 2018 | The base text |
| 40/10, Bosnian | `http://www.ustavnisudfbih.ba/bs/dokumenti/poslovnik.pdf` (the same text still on 11. 5. 2024) | Compared word by word: differences of language only; its paragraph breaks are followed |
| 18/16 (9. 3. 2016), Serbian, a scan | the Court's site, copy of 23. 11. 2018 (address in the recipe) | Applied; read by eye, `scripts/corpus/transcribed/fbih-odluka-o-izmjenama-i-dopunama-poslovnika-ustavnog-suda-18-16.txt` |
| 26/23 (12. 4. 2023), 37/24 (22. 5. 2024), 98/25 (24. 12. 2025) | act lists of sluzbenilist.ba only | **Not found, not applied** |

- **What was tried for the three** (2026-12-25): the Court's site (times out), the Archive's list of the whole domain (its page 'Poslovnik' was never archived), web searches. The gazette's texts need a subscription.
- **Tried again in MH-1750** (2026-12-25), not found: the Court's site (http and https, also the three `dokumenti/poslovnik.pdf`: timeouts); the Archive's newest copies (Bosnian file 11. 5. 2024, still 40/10; `include/open_page.php?pn=Poslovnik`: 404);
  `sluzbenilist.ba/page/PdfDownload` for 26/2023, 37/2024 and 98/2025 ('Nemate prava na pdf fajl'); web searches in both scripts: only acts that cite the three. A search engine's summary may say that the Court's PDF lists 26/23 and 37/24; the copy read does not.
- **What the judgments show.** The Court's judgments of 2023 to 2026 in the Archive (`/bs/open_page_nw.php?l=bs&pid=<n>`, those with a copy, pid 831 to 1041) were compared by program with the text here: two paragraphs are quoted with words left out: čl. 61 st. 2 (always since 2023) and čl. 39 st. 3 in U-29/25 (pid 1011),
  without the removal of the President (BIH-2306). Thirteen copies of 2023 (pid 843 to 873) were refused and not read. The Archive refuses connections after a burst of requests: one request every six seconds works.
- **Judgments that quote the rules in force** (the Court's site in the Archive) are listed by article in `meta.json`: the way to see what the three did not change.
