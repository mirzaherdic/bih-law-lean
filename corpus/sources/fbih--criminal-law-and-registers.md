# Sources: Federation of BiH: criminal law and procedure, misdemeanours, family, names, registers, citizenship

Part of `corpus/sources/fbih.md`, which names the other parts; moved here word for word. Confiscation of
proceeds of crime and corruption: `corpus/sources/fbih--confiscation.md`.

## FBiH law on citizenship of the Federation (MH-517)

Follow-up of MH-500 (BIH-0400): which tasks a cantonal ministry of internal affairs performs on acquisition of the
Federation's citizenship is set by the federal citizenship law. Searched on 2026-12-17 in the act lists of Službene novine
FBiH 2016–2026 (`gazette_toc.py --gazette fbih --match DRZAVLJANSTV`; unchecked issues 2018/090, 2019/059, 061, 2022/004,
005) and in the Government's registers (old register 2001–2018 via `fbih_register.py list --match državljanstv`; the newer
yearly registers 2019–2026 list no citizenship law).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o državljanstvu Federacije Bosne i Hercegovine | 34/16 (4. 5. 2016) | Government register, `/bosanski/zakoni/2016/zakoni/10.html` (Bosnian; Croatian `10h.html` not used) | **Ingested** (MH-517), `scripts/corpus/fbih_citizenship.py`; no amending act in the act lists |
| fbih | Zakon o državljanstvu Federacije Bosne i Hercegovine (earlier law) | 43/01, 22/09, 61/09, 65/11 | Government register (`2001/zakoni/23%20bos.htm`, `2009/zakoni/11bos.htm`; 61/09 and 65/11 are not linked under that title) | Not ingested: repealed by 34/16 čl. 50 |
| fbih | Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana | 85/16, 38/22, 26/25 (Federal Ministry of Internal Affairs, 34/16 čl. 48) | act lists only | Not ingested: not needed for BIH-0400; text not looked for |

## Road traffic, identity cards, names (MH-870)

- **Text**: Zakon o ličnom imenu, Službene novine Federacije BiH 7/12 (25. 1. 2012), from the Government's old register,
  `https://fbihvlada.gov.ba/bosanski/zakoni/2012/zakoni/5.html` (Croatian `5hrv.html`, not used); a copy, not a gazette page.
  **Ingested** (25 articles, 79 norms).
- **Amendments**: none in the act lists 2011–2026 (`gazette_toc.py --gazette fbih`; issues 2012/072, 2018/090, 2019/059, 061,
  2022/004, 005 not conclusive).

## Travel documents, JMB, registers (MH-890)

- **Text**: Zakon o matičnim knjigama, Službene novine Federacije BiH 37/12 (3. 5. 2012) and 80/14 (1. 10. 2014), from the Government's old
  register, `https://fbihvlada.gov.ba/bosanski/zakoni/2012/zakoni/18.html` and `https://fbihvlada.gov.ba/bosanski/zakoni/2014/zakoni/41.htm`
  (Croatian `18hrv.html`, `41h.htm`, not used); copies, not gazette pages. **Ingested** (92 articles, 337 norms), 80/14 applied.
- **Amendments**: no other in the act lists 2011–2026 (`gazette_toc.py --gazette fbih`; issues 2012/072, 2018/090, 2019/059, 061,
  2022/004, 005 not conclusive). No consolidated text found.
- **Bylaws**: see "Bylaws on registers (MH-972)" below.

## Bylaws on registers (MH-972)

The Federal Ministry of the Interior publishes PDFs of the gazette pages under `https://www.fmup.gov.ba/files/` (text layer, three languages; file
names '<issue> <year><title>.pdf', with spaces and typing errors). Status by the act lists of Službene novine FBiH 2012–2026 (`gazette_toc.py
--gazette fbih`, 2026-12-23); issues whose page lists no act are not covered.

| Act | Gazette | Status |
|---|---|---|
| Uputstvo o načinu vođenja matičnih knjiga | 51/13, 55/13, 82/13, 6/15 | **Ingested** (213 points, 607 norms), amendments applied by `scripts/corpus/fbih_register_bylaws.py`. It replaced the instruction of 63/12. Forms and the address lists of 6/15 not ingested |
| Pravilnik on inspection of registers | 63/12, 101/13, 1/21 | **Ingested** (MH-1025; 29 articles, 75 norms), amendments applied by `scripts/corpus/fbih_register_bylaws_2.py`. 63/12 is a Word copy (`files/file/`) with part of čl. 19 and 20 out of order; forms not ingested |
| Pravilnik on the registrars' professional exam | 83/14, 101/14, 32/17 | **Ingested** (MH-1055; 25 articles, 78 norms), amendments applied by `scripts/corpus/fbih_register_bylaws_3.py`; repealed 68/12 (its amendments 101/13 and 34/14 not found). The text of 101/14, not found by MH-1025, is act 2719 on the second page of the file named after the decision appointing the exam commission. Exam programme kept as Prilog 1, forms not ingested |
| Pravilnik on the registrars' regular training | 68/12, 59/13 | **Ingested** (MH-1055; 12 articles, 41 norms), 59/13 applied by `scripts/corpus/fbih_register_bylaws_3.py`; forms not ingested |
| Pravilnik on technical protection of registers | 68/12, 59/13 | **Ingested** (MH-1055; 15 articles, 69 norms), 59/13 applied by `scripts/corpus/fbih_register_bylaws_3.py`. The text of 59/13, not found by MH-1025, is a retyped copy on the Kanton Sarajevo ministry's site (below) |
| Forms for reporting births and deaths | 68/12, 83/14 | **Ingested** (MH-1055; 15 articles, 42 norms), 83/14 applied by `scripts/corpus/fbih_register_bylaws_3.py`; forms not ingested |
| Forms for statistics | 79/12; instruction 104/21 | in force; not ingested |
| Forms of the registers, extracts and certificates | 86/12, 25/13, 36/13, 45/13, 66/13, 8/15 | **Ingested** (MH-1055; 27 articles, 88 norms), amendments applied by `scripts/corpus/fbih_register_bylaws_3.py`; of 25/13 only the Croatian text was found; forms not ingested |
| Citizenship rulebook | 108/12 | **repealed** by 85/16 čl. 85 (28. 10. 2016); not to be ingested |
| Entry of citizenship | 85/16, 38/22, 26/25 | **Ingested** (MH-1025; 86 articles, 251 norms), amendments applied by `scripts/corpus/fbih_register_bylaws_2.py`; 26/25 from a gazette page the Federal Ministry of Health posts; forms not ingested |
| Electronic base of the register | 31/22, 103/24 | **Ingested as published in 31/22** (MH-1025; 98 articles, 190 norms) by `scripts/corpus/fbih_register_bylaws_2.py`; repealed 33/14 and 101/15. The **text of 103/24** (Pravilnik o dopunama, 26. 12. 2024) **was not found**, looked for again in MH-1055 (below); the additions are missing |
| Decision on the Day of the registry service | 55/15 | in force; no rules for citizens |
| Examination of deceased persons (pregled umrlih) | 79/13, 9/14 | in force; health law; not ingested |
| Yearly decisions on the price of registers and extracts | 39/13 … 74/23, 15/24, 82/24, 48/25 (27. 6. 2025, the latest) | 48/25 **ingested** (MH-1055; 6 points, 22 norms) from the Government's page, which names no gazette issue; none of 2026 in the act lists read; the earlier decisions not ingested |
| Decisions on the costs of the exam | 104/13, 93/14, 95/22 | not ingested |

"In force" means: no repealing act seen in the act lists. The state instruction on subsequent entry of data in the registers (Službeni glasnik BiH
30/16; earlier 27/00, 57/09) is in `state.md`.

### The remaining register bylaws (MH-1055)

Probed on 2026-12-23; the URLs are in each act's `meta.json`.

- **Found after MH-1025 had not**: 101/14 (exam) in the Federal ministry's file '101 14Rješenje o imanovanju Komisije …'; 59/13 (technical
  protection) at `https://mup.ks.gov.ba/sites/default/files/2023-05/pravilnik_o_the._zast._objekata_59-13.pdf`, linked from
  `mup.ks.gov.ba/propisi_svi` (the same words in the Wayback Machine's copy of `propisi.ks.gov.ba`); 48/25 (prices) at
  `https://fbihvlada.gov.ba/bs/533-…`.
- **Still not found: 103/24** (electronic base). Not on the Federal ministry's list of regulations (`v2/propisi.php?idkat=3`), not in
  `mup.ks.gov.ba/propisi_svi` (which has only 33/14 and 101/15, repealed), two web searches found no free copy.
- **Not used**: the technical protection file that Kanton Sarajevo's list calls 68/12 is a draft of January 2012. Its copies of 86/12 (`document1` … `7.pdf`)
  have the Federal ministry's words; the Croatian gazette text of 86/12 (`document2.pdf`) settled the division into paragraphs.
- **Not ingested**: the forms of these acts, the decisions on exam costs (104/13, 93/14, 95/22), earlier price decisions (82/24 is on
  fbihvlada.gov.ba too).
- **Amendment check**: no later amendment in the act lists of 2012–2026; issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.

## FBiH Zakon o prekršajima (MH-939)

`corpus/fbih/zakon-o-prekrsajima`, built by `scripts/corpus/fbih_misdemeanours.py`. Probed on 2026-12-22.

| Act | Gazette | Text used |
|---|---|---|
| Zakon o prekršajima | 63/14 (6. 8. 2014) | the Government's old register, `https://fbihvlada.gov.ba/bosanski/zakoni/2014/zakoni/27.htm` (Croatian `27h.htm`: the same numbers in every article) |
| izmjene i dopuna (čl. 18, 56, 75, 97) | 19/25 (14. 3. 2025) | the new register, `https://fbihvlada.gov.ba/bs/10-zakon-o-izmjenama-i-dopuni-zakona-o-prekrsajima` |

- **Compared, not used**: the gazette pages 2–3 of 19/25 posted by the FBiH employers' association (`pravnapomoc.upfbih.ba/udocs/…`, not official):
  the same words. No gazette page of 63/14 was read. `propisi.ks.gov.ba/…/zakon-o-prekrsajima-fbih_6314_0.pdf`, which search engines list,
  returns an HTML page.
- **Court decisions** (Constitutional Court of BiH): U-12/21 (Službeni glasnik BiH 23/22), U-16/21 (41/22) and U-18/22 (68/22), on ustavnisud.ba
  (`/uploads/odluke/_bs/U-16-21-1327575.pdf`, …) and as act pages on sluzbenilist.ba, free. The Constitutional Court of the Federation's
  site was not searched for decisions on this law.
- **Amendment check**: act lists of Službene novine FBiH 2006–2026 (`gazette_toc.py --match PREKRŠAJ`), no other amending law; issues
  2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive. No official consolidated text found.
- **Earlier law**: 31/06, 37/10, repealed by čl. 113; not ingested (`…/2006/zakoni/24bos.pdf`).
- **Bylaws seen in the act lists, not ingested**: 50/07 and 44/08 (misdemeanour records), 105/14 (form of the request to open proceedings).

## Misdemeanour bylaws: the dependency check (MH-99)

Tier 2 took these bylaws up: `corpus/sources/state--criminal-law.md`, MH-2840 (what is now in `corpus/`, what is unavailable).

Tier 1 check of what the four misdemeanour laws (state, FBiH, RS, Brčko) leave to a bylaw, 2026-12-26. A bylaw is taken in only where a core provision or a live finding cannot be decided without it. **None qualifies; nothing was ingested.**
Act lists, titles only (`gazette_toc.py`, patterns on misdemeanours, records of fines, community work, deprivation of liberty, police warning, educational measures, rights of detained persons): Službeni glasnik BiH 2007–2026,
Službene novine FBiH 2006–2026 (from 2014 also every act of the Federal Ministry of Justice), Službeni glasnik RS 2014–2026. Brčko: the list of bylaws of the Judicial Commission on the judicial portal; the District's gazette has no free act lists.

| Core provision | Bylaw | Decision |
|---|---|---|
| State čl. 37 st. 6; FBiH čl. 99 st. 5; RS čl. 226 st. 3; Brčko čl. 83 st. 3 (content and keeping of the misdemeanour record) | BiH 43/18 (before it 25/09); FBiH 50/07, 44/08; RS 21/19; Brčko: none on the list | Not needed: what is entered and when a sanction is deleted stands in the laws (state čl. 37, 38, FBiH čl. 99, 100, RS čl. 226, 227, Brčko čl. 83, 84). See BIH-3035 below |
| FBiH čl. 105 st. 8 (procedure and conditions of deprivation of liberty for an unpaid fine and of community work) | **none found** | Nothing to ingest. The law itself sets who orders the work, on what circumstances, and what follows when it is done or not (st. 1 to 7). It gives no measure of work for an amount of fine. The time limit of six months ran out in February 2015 |
| Brčko čl. 92 st. 7 (closer rules on community work) | none on the list. The Judicial Commission's Pravilnik o vrsti i uslovima rada za opće dobro na slobodi (4/12) is another act: its basis is čl. 60 of the law on the execution of criminal sanctions, and čl. 1 limits it to the criminal sanction | Nothing to ingest; čl. 92 st. 1 to 6 decide as the FBiH law does |
| RS čl. 74 st. 6 (police warning to a minor) | Pravilnik 32/17 (117/10 was under the earlier law) | Not needed: conditions, who gives the warning, its content and the notice are in čl. 74 st. 1 to 5. Text not read (login) |
| RS čl. 98 st. 1, čl. 242 (record of educational measures) | Uputstvo 2/15 | Not needed: a register; access and deletion are in čl. 98 st. 2 to 4. Text not read |
| RS čl. 10 st. 3 (document on the rights of the accused and detained) | Pravilnik 72/14 | Not needed: a form; the rights are in čl. 10 st. 1. Text not read |
| State čl. 28 st. 7, čl. 35 st. 1; FBiH čl. 55 st. 7; RS čl. 149 st. 8; Brčko čl. 35 st. 7, čl. 42 st. 1, čl. 59 st. 4 (forms of the order, the request and the decision) | BiH 5/10; FBiH 15/14, 105/14; others not found | Not needed: forms; the laws list their contents. Texts not read |

- **Live findings** that cite these laws (102, with the rejected ones), by their explanations: none waits for a bylaw outside `corpus/`. BIH-2401 and BIH-2402 rest on the VAT rulebook, BIH-3035 on rulebook 55/15, both in `corpus/`.
- **BIH-3035** (who adopts the rulebook on the state record: the Minister or the Council of Ministers) is decided by the two laws. For its first doubt: rulebook 43/18, adopted by the Minister on čl. 37, defines in čl. 2 st. (1) a) the record as the one that the Agency
  'tehnički vodi i održava', so the Minister regulated the Agency's own record. Čl. 1 to 5 were read on `https://www.sluzbenilist.ba/page/akt/L5Hz07OxZQ0=` (free); the site stopped answering before the rest was read. Not in `corpus/`: a finding may not cite it before it is ingested.
- **Seen, not implementing these laws**: FBiH 90/15 (police warning, issued by the Federal Ministry of the Interior; the FBiH misdemeanour law calls for no such act), the Indirect Taxation Authority's instructions on *ne bis in idem* 64/16 and 66/21, FBiH 80/07 (entering data in the register of fines). Texts not read.
- **Issues whose act list was not conclusive**: FBiH 2012/072, 2018/090, 2019/059, 061, 2022/004, 005; RS 2014/039, 105, 2016/075, 099, 2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104; for the state 66 issues of 2007 to 2026 (rerun the command to list them).
- **Norm extraction (MH-101), 2026-12-27: nothing to extract.** The check was repeated in `corpus/`, without a new gazette search: a text search of the four laws for delegations gives the provisions of the table and no other; none of the leads
  that MH-100 noted (`corpus/notes/brcko.md`, `corpus/notes/rs.md`) turns on a bylaw; of the 50 findings changed since MH-99 that name one of these laws, none says in its explanation that it waits for a misdemeanour bylaw. The four laws have their
  norms, every paragraph and list item linked (state 245, FBiH 469, RS 986, Brčko 447).

## FBiH family law (MH-1251)

`corpus/fbih/porodicni-zakon-federacije-bosne-i-hercegovine`, built by `scripts/corpus/fbih_family.py`. Read on 2026-12-24.

| Text | Where | Use |
|---|---|---|
| 35/05 (20. 6. 2005), Bosnian | Government register, `https://fbihvlada.gov.ba/bosanski/zakoni/2005/zakoni/25bos.pdf` (PDF with a text layer; Croatian `25hrv.pdf`) | The text; a copy, not a gazette page |
| 31/14 (23. 4. 2014) | Government register, `https://fbihvlada.gov.ba/bosanski/zakoni/2014/zakoni/10.html` (Croatian `10h.html`) | Applied: čl. 43 deleted, čl. 45 st. 1 rewritten |
| 32/19 (15. 5. 2019), judgment U-22/16 | `https://www.ustavnisudfbih.ba/hr/open_page_nw.php?l=hr&pid=592`; the site did not answer, the Internet Archive's copy was read | Applied: čl. 258 st. 2 removed |
| 41/05 (13. 7. 2005), 'Ispravka' of the Bosnian text | the act list only; its text is behind the gazette's subscription | **Not found, not applied** (MH-1256, below) |
| Unofficial consolidated texts | Federal Administration for Inspection Affairs, `https://fuzip.gov.ba/wp-content/uploads/2022/10/Porodicni_zakon_fbih_sl_novine_fbih_br_35_05_32_19-2.pdf`; the judiciary's portal, `portalfo2.pravosudje.ba/vstvfo-api/vijest/download/162209` | Compared (`fbih_family.py --compare`), not used |

- **Amendments**: no other in the act lists 2005–2026 (`gazette_toc.py --gazette fbih`; issues 2012/072, 2018/090, 2019/059, 061, 2022/004,
  005 not conclusive). Bills of 2019, 2020, 2024 and March 2026 exist; no list shows an act adopting one.
- **Correction 41/05, places searched** (MH-1256, 2026-12-24). Its text was found in none:
  - `sluzbenilist.ba` (also `sllist.ba`, `sluzbenenovine.ba`): the act list of 41/05 has the title without a link; the issue's PDF
    (`/page/PdfDownload?BrojIzdanja=41&NivoIzdavanja_FK=2&GodinaIzdanja=2005`) answers with a web page, not a PDF. Single acts are open there
    and in search engines, but a search limited to these sites gave only decisions that cite 41/05.
  - The Government's register of 2005 (`zakoni%20registar%202005.htm`) lists no correction. Its PDF of the law was made on 12. 7. 2005 from a file
    last changed on 29. 6. 2005 (metadata), so it is the text **before** the correction; the Internet Archive's copies are the same file since 2009.
  - The Internet Archive's captures of the gazette's old site (`sluzbenenovine.ba` 2005–2007): no issue 41/05. Its list for `sllist.ba` was read
    only in part (the first 80 addresses of 2005–2006): the service kept answering 'temporarily offline'.
  - Kanton Sarajevo's database of regulations (`propisi.ks.gov.ba/content/porodični-zakon-federacije-bih`, a search result): the page is gone, and
    the Internet Archive has no copy.
  - Nine decisions of the Constitutional Court of BiH (Službeni glasnik BiH 71/15 to 74/21) that quote the law: they cite 41/05, none says what it changed.
  - Web searches for the correction's words, commentaries and collections: nothing. Printed collections and libraries cannot be reached from here.
- **Copies that cite 41/05**, against the register's text. čl. 387 'početka primjene': the inspectorate, `paragraf.ba`, `anwalt-bih.de`,
  `advokat-prnjavorac.com`. The first three share the slip 'sronika' (čl. 113), so they are not independent. 'stupanja na snagu': the judiciary's
  portal, `licodu.cois.it`, `advokat-hrvacic.ba`, and the register's Croatian text. The judiciary's copy also repeats čl. 369 inside čl. 373 st. 1, a copying
  slip. Whether 41/05 changed čl. 387 stays open. What would settle it: the page of 41/05 from a subscriber or a library.
- **Not ingested**: the bylaws the law calls for (rulebooks on mediation, the adoption register, guardianship records), the separate FBiH law
  on protection from violence in the family (čl. 382), and the Family Laws of Republika Srpska and Brčko District.

## FBiH Zakon o krivičnom postupku (MH-1289)

`corpus/fbih/zakon-o-krivicnom-postupku-federacije-bosne-i-hercegovine`, built by `scripts/corpus/fbih_criminal_procedure.py`. Read on 2026-12-24.

| Text | Where | Use |
|---|---|---|
| 35/03 (28. 7. 2003), Bosnian | Government register, `https://fbihvlada.gov.ba/bosanski/zakoni/2003/zakoni/46bos.htm` | The text; a copy, not a gazette page |
| 37/03, correction | State Prosecutor's Office, `https://tuzilastvobih.gov.ba/files/docs/zakoni/ZKP_FBiH/ZKP_FBiH_ispravka_bos_37_03.pdf` | Only a signatory's name; nothing to apply. The act list of 37/03 does not show it |
| 56/03 (14. 11. 2003), correction | register, `2003/zakoni/46-ispr-bos.htm` | Applied |
| 78/04 (31. 12. 2004) and 27/07 (18. 4. 2007) | Decisions of the High Representative of 16. 12. 2004 and 13. 4. 2007, `https://www.ohr.int/odluka-kojom-se-proglasava-zakon-o-izmjenama-i-dopunama-zakona-o-krivicnom-postupku-federacije-bosne-i-hercegovine/` and `…/odluka-kojom-se-donosi-…/` (same ending) | Applied; not in the registers, and the site's search does not find them |
| 28/05 (11. 5. 2005), two acts | register, `2005/zakoni/19bos.htm`, `20bos.htm` | Applied |
| 55/06, 53/07, 9/09, 12/10 | register, `2006/zakoni/37bos.htm`, `2007/zakoni/11bos.htm`, `2009/zakoni/6bos.htm`, `2010/zakoni/18bos.htm` | Applied |
| 8/13, 59/14, 74/20 | register, `2013/zakoni/5.html`, `2014/zakoni/20.html`, `2020/Zakoni/14.htm` | Applied |
| 9/09, 8/13, 56/03, other copies | State Prosecutor's Office, `https://tuzilastvobih.gov.ba/files/docs/` (`ZKP_FBiH_izmjene_9_09_bos.pdf`, `Zakon_o_krivicnom_postupku_FBiH_izmjene_i_dopune_8_13_bos.pdf`, `zakoni/ZKP_FBiH/ZKP_FBiH_ispravka_56_03_bos.pdf`) | 9/09 read for the letters the register prints as '?' |
| Unofficial consolidated text to 59/14 | The judiciary's portal, `https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/55715` | Compared word by word with the text built here without 74/20, not used |

- **Amendment check**: act lists of Službene novine FBiH 2003–2026 (`gazette_toc.py --gazette fbih`, matches KRIVIČN, KAZNEN): the acts above, nothing after 74/20.
  Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Bill, not adopted**: Government proposal of 18. 11. 2025, `https://fbihvlada.gov.ba/uploads/documents/prijedlog-zakona-krivicni-postupak-b_1763980635.pdf`.
- **Not searched**: the FBiH Constitutional Court's judgments on this law.
- **Juveniles**: Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku, 7/14 with 74/20: next section. No act repealing Glava XXVII
  was found.

## FBiH law on children and juveniles in criminal proceedings (MH-1297)

`corpus/fbih/zakon-o-zastiti-i-postupanju-sa-djecom-i-maloljetnicima-u-krivicnom-postupku`, built by `scripts/corpus/fbih_juveniles.py`. Read on 2026-12-24.

| Text | Where | Use |
|---|---|---|
| 7/14 (29. 1. 2014), Bosnian | Government register, `https://fbihvlada.gov.ba/bosanski/zakoni/2014/zakoni/4.html` | The text; a copy, not a gazette page. Lines broken inside sentences; two lines printed twice |
| 7/14, Croatian | register, `2014/zakoni/4h.html` | Read where the Bosnian page is odd (čl. 2, 25, 58, 102), not used |
| 7/14 as adopted | Parliament of FBiH, `https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p/Zakon%20o%20maloljetnicima.pdf` (text layer) | Compared word by word: only spellings differ, and the paragraph numbers of čl. 116 |
| 74/20 (16. 10. 2020) | register, `2020/Zakoni/13.htm` | Applied (čl. 130 st. 1). The list page `zakoni registar 2020.htm` answers 404; the act pages answer by number |

- **Amendment check**: act lists of Službene novine FBiH 2010–2026 (`gazette_toc.py --gazette fbih`, match MALOLJET): 74/20 only.
  Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Bylaws, titles seen in the act lists, not ingested**: education programme 26/14; Pravilnik o disciplinskoj odgovornosti maloljetnika … and Pravilnik o primjeni
  odgojnih mjera posebnih obaveza …, both 10/15; Uredba o primjeni odgojnih preporuka prema maloljetnicima 11/15 (čl. 26 st. 6 and čl. 200 still name 6/09);
  Uredba o uspostavi maloljetničkog zatvora u Orašju 11/18; Pravilnik o utvrđivanju općih kriterija … (odgojna preporuka) 17/18.
- **Not searched**: the FBiH Constitutional Court's judgments on this law.

## Criminal procedure bylaws: the dependency check (MH-93)

Tier 2 looked for these bylaws in MH-2829: `corpus/sources/several--criminal-bylaws.md`.

Tier 1 check of what the criminal codes, the criminal procedure laws, the laws on children and juveniles and the laws on the execution of sanctions (state, FBiH, RS, Brčko; 15 acts in `corpus/`) leave to a bylaw, 2026-12-26. A bylaw
is taken in only where a core provision or a live finding cannot be decided without it. **One qualifies, and its text is not freely available; nothing was ingested.** Bylaws that do not qualify were not looked for: a missing number below means that, not that there is none.

**Qualifies: FBiH law on children and juveniles čl. 154 st. 1 (BIH-2161).** Pravilnik o disciplinskoj odgovornosti maloljetnika koji se nalaze na izvršenju zavodskih odgojnih mjera ili izdržavanju kazne maloljetničkog zatvora, Službene novine FBiH 10/15 (6. 2. 2015), Federal Ministry of Justice.

- **Decision it changes**: whether the withdrawal of a juvenile's extended visits (čl. 153 st. 1 tač. a, čl. 156 st. 1) is a forbidden restriction of contact with the family (čl. 155). The first proof and the blind cross-check both end on two readings the law leaves open. A rulebook that lists or excludes this withdrawal would show how the
  Minister read čl. 155 and 156; as a lower act it is evidence for a reading and cannot bind it.
- **Looked for on 2026-12-26, not found**: fmp.gov.ba (WordPress API: search and media) and its captures in the Internet Archive (5,089 addresses, no such file); the gazette's whole-issue PDF (a page instead of the file: subscription); the judiciary's portal, category 'Postupanje sa djecom i maloljetnicima u krivičnom postupku' (Brčko's rulebooks only); the Archive's lists
  of the Tuzla and Zenica prisons' sites; five web searches. The social work centre in Čitluk (`csr-citluk.ba/zakonska-regulativa/`) lists the title without a text.
- **What an official report says of it**: Ombudsmen of BiH, analysis of the institutions for juveniles, `https://www.ombudsmen.gov.ba/documents/obmudsmen_doc2016100610154998bos.pdf` (2016), says that it regulates offences, measures, procedure, appeal, execution, suspension and limitation. It does not say how visits are treated. Not a source for quotes.
- **What would settle it**: the page of 10/15 from a subscriber or a library. No issue was filed: no session can get the text.

| Core provision | Left to a bylaw | Decision |
|---|---|---|
| Juveniles: Brčko čl. 153 st. 1 (discipline) | Judicial Commission's Pravilnik of 29. 10. 2012, two articles, read at `https://pravosudje.ba/vstvfo-api/vijest/download/79518` | Not needed: čl. 1 repeats the law's two measures (čl. 155 st. 1) and sends juveniles held in an entity to that entity's rulebook. No live finding |
| Juveniles: RS čl. 153 st. 1 (discipline) | Minister's rulebook, Službeni glasnik RS 101/2010 | **Qualifies since MH-2347 found BIH-3677**, the RS twin of BIH-2161; no free text (MH-95, below) |
| Juveniles: FBiH čl. 26 st. 6, 125; RS and Brčko čl. 124 st. 2 (educational recommendations) | FBiH Uredba 11/15 (the law still cites 6/09); Brčko rulebook on the same portal page | Not needed: kinds, conditions, consent, length and choice are in the laws (FBiH čl. 24, 26, 27) |
| Juveniles: special obligations, police warning, records, stay in juvenile prison, house rules (FBiH čl. 35 st. 9, 49, 124, 158, 179; RS čl. 35 st. 9, 49, 55a, 124, 157; Brčko čl. 35 st. 9, 49, 124, 157) | FBiH 10/15 (obligations); others not looked for | Not needed: manner of execution and registers |
| Procedure: flat-rate amount and costs (state čl. 192, FBiH čl. 206, RS čl. 102, Brčko čl. 192) | cost rulebooks | Not needed: who pays and by what measure stands in the laws (FBiH čl. 199 st. 3); the bylaw gives only the bounds of the amount |
| Procedure: counsel for a person without means (Brčko čl. 46 st. 2) | criteria of the president of the Basic Court | Not needed: the right and its test are in st. 1; no finding turns on the threshold |
| Procedure: criminal records (state and Brčko čl. 184, FBiH čl. 198, RS čl. 95; RS code čl. 92, 93, Brčko code čl. 125a) | record rulebooks, special registers | Not needed: deletion and access are in the codes and procedure laws |
| Procedure: DNA samples (state and Brčko čl. 115, FBiH čl. 129), keeping of evidence (state and Brčko čl. 255, FBiH and RS čl. 270), house rules in detention (state čl. 147, FBiH čl. 161), records of detainees (RS čl. 206), electronic monitoring (FBiH čl. 144e) | technical rulebooks | Not needed: technical; the grounds and limits of each measure are in the laws |
| Community work and house imprisonment (RS code čl. 70 st. 8, RS execution law čl. 220, 230; state execution law čl. 231; Brčko execution law čl. 60) | rulebooks on the manner of execution; Brčko 4/12 (MH-99) | Not needed: length and conversion into prison are in the codes (RS čl. 70 st. 4 to 7, Brčko čl. 44) |
| Execution of sanctions: assignment to prisons, house rules, discipline, solitary, benefits, pay for work, complaints, security measures, conditional release (state čl. 90, 107, 116, 119, 120, 143, 151, 232, 233; FBiH čl. 26, 93, 99, 100, 110, 187; RS čl. 17, 72, 100, 141, 155, 174, 216; Brčko čl. 61, 62) | ministers' rulebooks, prison house rules | Not needed: details within limits the laws set; no live finding turns on them |
| Execution of sanctions: staff, uniforms, weapons, examinations, inspection, information systems | ministers' rulebooks | Not Tier 1: narrow institutional rules |

- **Live findings** that cite these laws (211: 171 candidates, 40 certified), by their explanations: only BIH-2161 waits for a bylaw outside `corpus/`. BIH-2152 rests on the citizenship rulebook and BIH-2264 on the building site decree, whose texts were already read.

### Norms of these bylaws (MH-95)

2026-12-27: **no norms to extract**; two bylaws qualify and neither has a free official text.

- **FBiH rulebook 10/15** (law čl. 154 st. 1; BIH-2161): one more web search, no text.
- **RS rulebook** (law čl. 153 st. 1; BIH-3677, found after MH-93): Правилник о дисциплинској одговорности малољетника који се налазе на извршењу заводских васпитних мјера и издржавању казне малољетничког затвора, Ministry of Justice, Službeni glasnik RS 101/2010 (12. 10. 2010).
  - **Decision it changes**: as for BIH-2161, whether the withdrawal of extended visits (čl. 152 st. 1 tač. a, čl. 155 st. 1) is a restriction of contact with the family that čl. 154 forbids. It is evidence for a reading and cannot bind the law.
  - **Amendments**: none by title in the gazette's act lists 2010–2026 (`gazette_toc.py --gazette rs --match MALOLJETN`); not conclusive: 2010/045, 048, 051, 130; 2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104.
  - **Looked for, not found**: three web searches; the Ministry's pages on vladars.net and vladars.rs (time out from the runner) in the Internet Archive's lists (3,248 addresses under `/mpr/`). The Ministry's page on juveniles (`https://vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mpr/maloletnici/Pages/default.aspx`, capture 21. 3. 2025) fills its list of documents by script, and the capture holds none of them. The gazette's text needs a login.
  - Seen in the same lists, not needed: 52/15 (organisation of life in juvenile prison), 101/2010 and 52/15 (educational recommendations), 101/2010 (special obligations), 88/23 (records).
- **What would settle both**: the gazette pages from a subscriber or a library. No issue was filed: no session can get them.
- **Already in `corpus/`**: the six state, FBiH and RS bylaws that live findings set against a criminal law (BIH-0318, 2152, 2218, 2717, 3499, 3500, 3586) have norms, every paragraph and item read (`coverage.py --summary`).
- **Findings added since MH-93**: of the 401 findings not rejected that cite these laws, only BIH-2161 and BIH-3677 wait for a bylaw (explanations searched for bylaws and missing texts, not each read whole).

## Criminal code (MH-1292)

Krivični zakon Federacije Bosne i Hercegovine, built by `scripts/corpus/fbih_criminal_code.py` (edit list `scripts/corpus/amendments/fbih-krivicni-zakon-federacije-bosne-i-hercegovine.json`).

| Gazette | Source | Read |
|---|---|---|
| 36/03 (29. 7. 2003) | Government register, `https://fbihvlada.gov.ba/bosanski/zakoni/2003/zakoni/47bos.htm`; Prosecutor's Office of BiH, `https://tuzilastvobih.gov.ba/files/docs/zakoni/Krivicni_zakon_FBiH_36_03_bos.pdf` | Base text; the two compared word by word, 185 differences, the register's typing slips corrected |
| 37/03, correction | `https://tuzilastvobih.gov.ba/files/docs/Krivicni_zakon_FBiH_ispravka_37_03_bos.pdf` | Only a signatory's name |
| 21/04, correction (17. 4. 2004) | `https://tuzilastvobih.gov.ba/files/docs/zakoni/Krivicni_zakon_FBiH_ispravka_21_04_bos.pdf` | Applied |
| 69/04 (7. 12. 2004), decision 302/04 of the High Representative | `https://tuzilastvobih.gov.ba/files/docs/zakoni/Krivicni_zakon_FBiH_izmjene_69_04_bos.pdf` | Applied |
| 18/05 (23. 3. 2005) | `https://fbihvlada.gov.ba/bosanski/zakoni/2005/zakoni/7bos.htm` | The same changes as adopted by the Parliament |
| 42/10 (21. 7. 2010), 42/11 (13. 7. 2011) | `https://fbihvlada.gov.ba/bosanski/zakoni/2010/zakoni/32bos.html`, `https://fbihvlada.gov.ba/bosanski/zakoni/2011/zakoni/9bos.html` | Applied |
| 59/14 (23. 7. 2014), 76/14 (19. 9. 2014) | `https://fbihvlada.gov.ba/bosanski/zakoni/2014/zakoni/21.html`, `https://fbihvlada.gov.ba/bosanski/zakoni/2014/zakoni/35.htm` | Applied |
| 46/16 (15. 6. 2016), 75/17 (4. 10. 2017) | `https://fbihvlada.gov.ba/bosanski/zakoni/2016/zakoni/15.html`, `https://fbihvlada.gov.ba/bosanski/zakoni/2017/zakoni/19.html` | Applied |
| 31/23 (28. 4. 2023), decision 11/23 of the High Representative | `https://tuzilastvobih.gov.ba/files/docs/KZ_FBiH_dopuna_31_23_bos.pdf` | Applied (čl. 382b) |
| 58/25 (1. 8. 2025) | `https://fbihvlada.gov.ba/bs/22-zakon-o-izmjenama-i-dopunama-krivicnog-zakona-federacije-bih`; gazette page `https://tuzilastvobih.gov.ba/files/docs/Krivicni_zakon_FBiH_izmjene_i_dopune_58_25_bos.pdf` | Applied; compared word by word, the two differ in one place, the spacing of a compound word |

- **Amendments**: no other in the act lists 2003–2026 (`gazette_toc.py --gazette fbih`; issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive). 58/25 čl. 62 authorises an
  official consolidated text; none is in the lists yet.
- The Prosecutor's Office answers only a browser's User-Agent. Its consolidated texts and those of the judiciary's portal were not used.
- The law on the execution of criminal sanctions: section MH-1310. **Not ingested**: the law on the register of persons convicted of sexual offences against children (13/24).

## Execution of criminal sanctions (MH-1310)

`corpus/fbih/zakon-o-izvrsenju-krivicnih-sankcija-u-federaciji-bosne-i-hercegovine`, built by `scripts/corpus/fbih_criminal_sanctions.py`. Read on 2026-12-24.

| Text | Where | Use |
|---|---|---|
| 44/98 (23. 11. 1998), Bosnian, and 12/09 in full after it | Kanton Sarajevo Ministry of Internal Affairs, `mup.ks.gov.ba/sites/mup.ks.gov.ba/files/2023-05/ziks_44-98.pdf` (404 now), read from `https://web.archive.org/web/20240913005857id_/…` (964,963 bytes) | The text: one paragraph per line, with diacritics. Slips corrected (SLIPS in the recipe) |
| 44/98, Bosnian | Government register, `https://fbihvlada.gov.ba/bosanski/zakoni/1998/zakoni/58%20zak%20b%20izvrsenje%20kaznenih%20sankcija.htm` | Compared word by word. No diacritics, paragraphs run together; **defective**: repeats čl. 114–132, lacks 133–151 |
| 44/98, Croatian | register, `…/58%20zak%20h%20izvrsenje%20kaznenih%20sankcija.htm` | Compared for čl. 132–151; complete. čl. 28 st. 4: 'predsjednik suda' where the Bosnian copies have 'sud' |
| 44/98 and the correction 42/99 (19. 10. 1999), English | ohr.int, folder `Execution%20of%20Criminal%20Sanctions/FBH` | 42/99 known only from here; the Bosnian text was **not found** on an official site |
| 44/98 with 42/99, 12/09, 42/11, 39/24, Croatian | judiciary's portal, Kantonalni sud u Livnu, `https://portalfo2.pravosudje.ba/vstvfo-api/vijest/download/103591` | Unofficial consolidation; only the wording of the five changes of 42/99 |
| 12/09 (25. 2. 2009), decision 25/09 of the High Representative | `http://www.ohr.int/odluka-kojom-se-donosi-zakon-o-izmjenama-i-dopunama-zakona-o-izvrsenju-krivicnih-sankcija-u-federaciji-bosne-i-hercegovine-2/` (answered 508; Internet Archive, 8. 7. 2022) | Same words as the Ministry's copy |
| 42/11 (13. 7. 2011) | register, `2011/zakoni/10bos.html`; as adopted: `https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p/Zakon%20o%20izmjenama%20i%20dopunama%20zakona%20o%20izvrsenju%20krivicnih%20sankcija.pdf` | Applied; paragraph breaks of the Parliament's PDF where the page runs two together |
| 39/24 (29. 5. 2024) | `https://fbihvlada.gov.ba/bs/zakon-o-izmjeni-i-dopuni-zakona-o-izvrsenju-krivicnih-sankcija-u-federaciji-bosne-i-hercegovine` | Applied; same as the Parliament's PDF as adopted |

- **Amendment check**: act lists of Službene novine FBiH 1996–2026 (`gazette_toc.py --gazette fbih`, match SANKCIJ): 42/99, 42/11, 39/24, no replacing law. The list of 12/09 does
  not name the High Representative's law. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Bills, not adopted as far as found**: a draft new law (2014), a draft amending law (2016), a proposal (2022), all on parlamentfbih.gov.ba.
- `propisi.ks.gov.ba` offers a '12-09' file that is Službeni glasnik **BiH** 12/09, another gazette. Law-firm copies were used to check the result, not as a source.
- **Not searched**: the FBiH Constitutional Court's judgments on this law; bylaws made under it.

## Law on immunity (MH-1706)

Recipe: `scripts/corpus/fbih_immunity.py`.

| Text | Where | Use |
|---|---|---|
| 19/03 (13. 5. 2003), law of the Parliament | Government register, `http://www.fbihvlada.gov.ba/bosanski/zakoni/2003/zakoni/5bos.htm`, Internet Archive's copy of 25. 6. 2023 | The text. Croatian page `5hrv.htm`: same provisions |
| 52/02 (28. 10. 2002), Decision 39/02 of the High Representative of 6. 10. 2002 | `https://www.ohr.int/odluka-kojom-se-proglasava-zakon-o-imunitetu-federacije-bosne-i-hercegovine/`, Internet Archive's copy of 9. 11. 2025 | Compared word by word: small differences of wording only. In force until the Parliament adopted 19/03; not ingested |
| Constitutional Court of BiH, U 24/03 of 22. 9. 2004 | `https://www.ustavnisud.ba/uploads/odluke/_bs/U-24-03-25275.pdf` | Read whole; quotes the law and its history; čl. 6, 7, 8 in conformity |

- **Access.** On 2026-12-25 `fbihvlada.gov.ba` answered scripts with a page 'One moment, please...' (status 200), so `fbih_register.py list` printed nothing
  and no error. The Internet Archive has the old register's pages.
- **Amendment check**: act lists of Službene novine FBiH 2002–2026 (`gazette_toc.py --gazette fbih --match IMUNITET`): 52/02, 19/03 and the rulebook below. Issues
  2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive.
- **Not ingested**: the Federal Ministry of Justice's Pravilnik o nadležnosti i načinu rada sudova prilikom rješavanja pitanja imuniteta u krivičnom i parničnom
  postupku, 1/03 (21. 1. 2003), called for by čl. 6 st. 2. Looked for in MH-1719 (2026-12-25), **not found on an official site**: the search of the
  Ministry's site (fmp.gov.ba, WordPress API: pages, posts, media) has nothing on 'imunitet'; the Internet Archive's lists of fmp.gov.ba, ustavnisudfbih.ba and
  fbihvlada.gov.ba/bosanski name no such file (for fmpravde.gov.ba, vsfbih.pravosudje.ba and `/bosanski/propisi/` the Archive returned nothing); two web searches found no copy.
  fbihvlada.gov.ba/bs/propisi answered with the waiting page and ustavnisudfbih.ba timed out. The gazette's own text needs a subscription.
- **Not read**: the gazette pages; judgments of the Constitutional Court of FBiH on immunity.
