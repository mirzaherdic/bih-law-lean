# Sources: Republika Srpska: criminal law

Part of `corpus/sources/rs.md`, which names the other parts and still holds the section on the Criminal Code's chapters (MH-584).

## Pardon, amnesty, register of sexual offenders against children, witness protection (MH-2826)

Four laws built by `scripts/corpus/rs_pardon_register.py`, read on 2026-12-29. The Assembly's site refused every connection that day; its files and the Ministry's were read from the Internet Archive (`web.archive.org/web/<time>id_/<url>`; the
recipe has each address and SHA-256). The Archive answers 503 'Temporarily Offline' to a browser's user agent and serves a plain one (curl, urllib).

| Act | Gazette | Text used |
|---|---|---|
| `corpus/rs/zakon-o-pomilovanju` | 31/25 (4. 4. 2025) | National Assembly, adopted text, Cyrillic DOCX. Čl. 16 st. 1 tač. 3 to čl. 23 compared with page 3 of the gazette, which the Prosecutor's Office of BiH posts with the code's amendment (`tuzilastvobih.gov.ba/files/docs/Krivicni_zakonik_izmjene_i_dopune_31_25_s.pdf`): the same words |
| `corpus/rs/zakon-o-posebnom-registru-lica-pravosnazno-osudjenih-za-krivicna-djela-seksualne-zloupotrebe-i-iskoristavanja-djece` | 28/23 (23. 3. 2023) | National Assembly, adopted text, Latin DOCX |
| `corpus/rs/zakon-o-amnestiji` | 61/18 (6. 7. 2018) | National Assembly, adopted text, Cyrillic Word 97 file with list numbering |
| `corpus/rs/zakon-o-zastiti-svjedoka-u-krivicnom-postupku` | 48/03 (24. 6. 2003) | RS Ministry of the Interior, retyped Cyrillic PDF (`mup.vladars.net/zakoni/rs_cir/…`, archived 27 October 2011); found through a footnote of a Human Rights Watch report of 2008. The Assembly's list starts in December 2003 |

- **Act lists** 2003 to 2026, to issue 124/2026 (`gazette_toc.py --gazette rs`, patterns POMILOV, AMNESTI, SVJEDO, SVEDO, POSEBNOM REGISTRU, SEKSUALN): no act amends or repeals the four laws. Issues not conclusive: 2003/004, 025, 046, 072; 2004/079; 2006/048, 055,
  080, 089, 096, 114; 2007/021, 025, 033; 2008/050, 058, 082, 109, 119; 2010/045, 048, 051, 130; 2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104.
- **Earlier laws, not ingested** (repealed): pardon 34/06; register 31/18, 61/21, with the Constitutional Court's decision 51/21; amnesty 95/05. All are in the Assembly's files (`…/usvojeni_zakoni/old/`).
- **Amnesties that are spent, not ingested**: misdemeanours 64/06 (courts were to decide by 1 September 2006); mines, explosives and weapons 67/13 (1 September 2013 to 31 December 2014, its čl. 10 st. 2). The amnesty of 2018 is ingested because it sets no last day for a request.
- **No text found**: the Supreme Court's rules on witness protection measures, 102/04 and 64/13 (act lists; web search; a guide of the District Court in Banja Luka of 2019 cites 64/13 and 48/03 as its basis). No rulebook on the register appears in the act lists.
- **Retroactive effect of the register law**: the Assembly's decision is in 27/23; its draft, in the ZIP of the bill, names čl. 4. The printed decision was not read.

## Juvenile justice law (MH-2315)

`corpus/rs/zakon-o-zastiti-i-postupanju-sa-djecom-i-maloljetnicima-u-krivicnom-postupku`, built by `scripts/corpus/rs_juveniles.py`. Read on 2026-12-26.

| Act | Gazette | Text used |
|---|---|---|
| Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku | 13/10 | National Assembly, adopted text (.doc in a .zip), Cyrillic copy of the page `/ci/akti/usvojeni-zakoni/…`; the Latin copy (`/la/`) is a damaged file |
| izmjene i dopune | 61/13, 68/20 | the same site; both also in Latin letters, the same words |

- **Amendment check**: act lists of Službeni glasnik Republike Srpske (`gazette_toc.py --gazette rs --match MALOLJETNI`), 2010 to 2026: 13/10 (22. 2. 2010), 61/13 (19. 7. 2013), 68/20 (13. 7. 2020) and no other
  amending act. Issues not conclusive: 2010/045, 048, 051, 130; 2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104.
- **Not read**: the gazette pages of the three acts (web.archive.org did not answer on 2026-12-26).
- 86/19 has only an Assembly conclusion on the draft that became 68/20; the rulebooks the lists show (101/10, 52/15, 88/23) and the Government's decree 10/10 are bylaws, not ingested.

## Laws on domestic violence, cultural goods, nature, weapons and hunting (MH-2834)

Built by `scripts/corpus/rs_protection_weapons_hunting.py` (its notes: `rs_protection_notes.py`). Read on 2026-12-29. The file names and URLs are in the script.

| Act | Gazette | Text used |
|---|---|---|
| Zakon o zaštiti od nasilja u porodici | 102/12, 108/13, 82/15, 84/19 | gazette pages posted by the RS Ministry of the Interior (`mup.vladars.net/zakoni/rs_cir/`), Internet Archive copies; 82/15 transcribed (drawn letters) |
| Zakon o kulturnim dobrima | 38/22 | gazette pages, Republic Institute for the Protection of Heritage (`nasljedje.org`) |
| Zakon o zaštiti prirode | 49/24 | gazette pages, `nasljedje.org`; compared with FAOLEX `bih234730.pdf` |
| Zakon o oružju i municiji | 26/16, 18/17, 31/18, 58/19 | gazette pages of the Ministry, Internet Archive copies; 26/16 has drawn letters (glyph table), 18/17 and 31/18 transcribed |
| the same | 86/24 (Constitutional Court of RS, U-80/23) | the Court's PDF, `ustavnisud.org/database/pdf/U-80_23.pdf` |
| the same | 62/25 | National Assembly, adopted text (RTF in a ZIP), Internet Archive copy; **gazette page not found** |
| the same | 67/26 | gazette pages on `lovcirs.com` (RS hunters' association) |
| Zakon o lovstvu | 63/24 | gazette pages on `lovcirs.com`; compared with FAOLEX `bih234729.pdf` |

- **Amendment check**: act lists of Službeni glasnik Republike Srpske (`gazette_toc.py --gazette rs`), 2013 to 124/26: no other amending act. Issues not conclusive: 2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104. The lists of 2009 to 2012 did not answer.
- `narodnaskupstinars.net` did not answer on 2026-12-29; its adopted texts were reached only through the Internet Archive.
- The laws these replaced (118/05 and 17/08; 11/95 and 103/08; 20/14; 70/07 and its amendments; 60/09 and 50/13) are not ingested, nor are the bylaws.

## Confiscation of property derived from crime; corruption, organised and economic crime (MH-2825)

`corpus/rs/zakon-o-oduzimanju-imovine-koja-je-proistekla-izvrsenjem-krivicnog-djela` and
`corpus/rs/zakon-o-suzbijanju-korupcije-organizovanog-i-najtezih-oblika-privrednog-kriminala`, built by
`scripts/corpus/rs_confiscation_corruption.py`. Read on 2026-12-29.

| Act | Gazette | Text used |
|---|---|---|
| Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela | 65/18 (16. 7. 2018) | the whole gazette issue, text layer, Cyrillic: `auoirs.net/wp-content/uploads/2020/03/broj-065.pdf` (Agencija za upravljanje oduzetom imovinom RS) |
| Zakon o suzbijanju korupcije, organizovanog i najtežih oblika privrednog kriminala | 39/16 (18. 5. 2016) | gazette pages, text layer, Cyrillic: `portalfo1.pravosudje.ba/vstvfo-api/vijest/download/41330` (Republičko javno tužilaštvo) |
| Zakon o izmjeni i dopunama | 91/17 (4. 10. 2017) | the same, `…/download/157825` (pp. 3–4 of the issue) |

- **Republic Public Prosecutor's Office** (`rt-rs.pravosudje.ba`): its law list as JSON,
  `https://portalfo1.pravosudje.ba/vstvfo-api/news-categories//news?insId=108&categoryId=6434&rowStart=1&rowEnd=150&lang=S` (bylaws:
  `categoryId=6450`), names the gazette pages it posts, files at `…/vstvfo-api/vijest/download/<id>`: also the public prosecution law
  69/16, 48/24, the Criminal Code with its amendments to 85/25, the criminal procedure law to 15/21, and the prosecution's rulebook.
  The text in the body of an article page is an unofficial consolidation and is not used.
- **Amendment check**: act lists of Službeni glasnik Republike Srpske 2016 to 2026 (to issue 124/2026; `gazette_toc.py --gazette rs`, titles
  with 'oduzimanju … imovine', 'korupcij', 'kriminal', 'oduzet'): no act on either law besides 91/17. Issues not conclusive: 2016/075, 099;
  2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104. The Constitutional Court of BiH's overview of its rulings on RS acts
  (`ustavnisud.ba/uploads/documents/opci-akti-institucija-rs-bs_1793622859.pdf`) names neither. Decisions of the RS Constitutional
  Court were not searched one by one (the act lists name none on these laws).
- **Not compared**: the National Assembly's adopted texts; `narodnaskupstinars.net` refused every connection on 2026-12-29.
- **Bylaws under 65/18**: ingested by MH-2893 from the Agency's media library, see "Rulebooks under the law on the confiscation of property" below.

## Implementing acts of the misdemeanour law (MH-2841)

Searched on 2026-12-29 for the acts MH-99 knew by title (`corpus/sources/fbih--criminal-law-and-registers.md`, "Misdemeanour bylaws"). **No text was found; nothing was ingested, and the branch ends here**: no extraction or candidate search is filed.
The titles are from the gazette's act lists (`online.slglasnik.org/sr/propisi/<issue>`), read again for these four issues.

| Provision | Act | Gazette | Result |
|---|---|---|---|
| čl. 226 st. 3 | Pravilnik o sadržaju i načinu vođenja prekršajne evidencije Registra (Ministry of Justice) | 21/19 (14. 3. 2019) | **Not available** |
| čl. 74 st. 6 | Pravilnik o primjeni mjere policijskog upozorenja (Ministry of the Interior) | 32/17 (3. 4. 2017) | **Not available**. The list gives the title only: that its basis is this law, and not čl. 124 of the juvenile justice law, is MH-99's reading and could not be checked |
| čl. 98 st. 1, čl. 242 | Uputstvo o načinu vođenja evidencija o izrečenim vaspitnim mjerama (Ministry of Health and Social Protection) | 2/15 (19. 1. 2015) | **Not available** |
| čl. 10 st. 3 | Pravilnik o izgledu i sadržaju Dokumenta o pravima okrivljenih i zadržanih lica u prekršajnom postupku (Ministry of Justice) | 72/14 (13. 8. 2014) | **Not available**; by its title a form |
| čl. 149 st. 8 | form of the misdemeanour order: each authorised body sets its own, after the Ministry of Justice's opinion | none | A form; none was found. The archive has only the Ministry of the Interior's procurement decisions for printing them |

What was searched:

- **Direct**: vladars.rs, vladars.net, mup.vladars.rs, mup.vladars.net do not answer from the runner. The gazette's texts need a login. The Tax Administration (poreskaupravars.org) answers; its site search shows nothing on the misdemeanour record.
- **Internet Archive** (CDX index, file names, then the pages named): the Ministry of Justice's folder on both domains (275 and 85 documents); all ministries on vladars.net and all of vladars.rs for names with prekršaj, upozorenje, vaspitn-, zadržan- in both scripts;
  the Ministry of the Interior on both domains, whose own list of bylaws (`index.php?vijest=propisi&vrsta=podzakonskiakti`, captures of February and July 2024) and folders `zakoni/podzakonski_cir`, `novi-panel/uploads/propisi/podzakonski` hold other acts only. A file whose name says nothing of its content could be missed.
- **Judicial portal** (pravosudje.ba) and the web, in both scripts, by title and gazette number: copies of the law and articles about it, no text of these acts. Commercial databases were not used.

**Gazette page of 90/23 found** (MH-98 had only the adopted text): the Ministry of the Interior's copy, Cyrillic, text layer, issue pp. 7-8:
`https://www.mup.vladars.net/zakoni/rs_cir/ZAKON O IZMJENAMA I DOPUNAMA ZAKONA O PREKRSAJIMA REPUBLIKE SRPSKE (Sluzbeni glasnik RS, broj 90.23).pdf`, archive capture 20240530134858. Its čl. 1 to 8 were compared with the edits applied to
`corpus/rs/zakon-o-prekrsajima-republike-srpske` (whole new paragraphs and čl. 191 letter by letter after transliteration, the inserted words by reading): no difference. The note in that act's `meta.json` that no gazette page was found is superseded by this.

## House rules for prison sentences and for the correctional home for juveniles (MH-2910)

Built by `scripts/corpus/rs_house_rules.py` (its notes: `rs_house_rules_notes.py`). Read on 2026-12-29. The recipe is tied to the SHA-256 of each page's text.

| Act | Gazette | Text used |
|---|---|---|
| `corpus/rs/pravilnik-o-kucnom-redu-za-izdrzavanje-kazne-zatvora` | 58/20 (17. 6. 2020) | `https://kpzbanjaluka.net/paviljon/`, page last changed on 13 August 2020 |
| `corpus/rs/pravilnik-o-kucnom-redu-za-izvrsenje-vaspitne-mjere-upucivanja-u-vaspitno-popravni-dom` | 31/12 (5. 4. 2012) | `https://kpzbanjaluka.net/pravilnik-o-kucnom-redu-vp-dom/`, page last changed on 19 February 2015 |

- **State of the texts.** Both pages are the gazette's text pasted into WordPress. In 58/20 two paragraphs and one item have run on to the one before and lost their labels (čl. 13, 47, 58), so the labels after them are probably one too low.
  In 31/12 every line that began with a number lost it: the paragraphs have no numbers, and eleven sentences lack a number or a dash (čl. 19, 45, 49, 59, 68, 89, 100, 102, 109; list in `meta.json`). Nothing was guessed.
- **Second copy, not found.** The site's page data (`/wp-json/wp/v2/pages/220`, `223`) have the same text. The Internet Archive's list of the site's files has no PDF of either act; its lists of captures of the two pages and of the Ministry's folder did not answer on 29 December (seven tries each).
  Web search by title and number, in both scripts: only other acts. The gazette needs a login. A readable gazette page of 31/12 would settle the missing numbers.
- **The site answers only some requests** (about one in ten that day): repeat.
- **Amendment check**: MH-2829 read the act lists to 124/2026 (`corpus/sources/several--criminal-bylaws.md`). MH-2910 opened again the issues it names as not conclusive from 2012/050 on (2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104): their pages list no act, so they stay not conclusive. 124/2026 is the latest issue.
- **Detention**: 58/20 also has the house rules in detention; no text (the prison's page has those of 2011).

## Rulebooks under the law on the confiscation of property derived from crime (MH-2893)

Bylaws of the Minister of Justice under 65/18, built by `scripts/corpus/rs_confiscated_property_bylaws.py`. Read on 2026-12-29. All files are on
`auoirs.net/wp-content/uploads/` (Agencija za upravljanje oduzetom imovinom RS).

| Provision of 65/18 | Act | Gazette | Result |
|---|---|---|---|
| čl. 49 st. 4 | Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom | 91/20 (16. 9. 2020) | Ingested: whole issue, text layer, Cyrillic, `2020/09/Правилник-о-начину-….pdf` (full address in `meta.json`) |
| čl. 50 st. 2 | Pravilnik o sadržini i načinu sačinjavanja zapisnika i sadržini i načinu vođenja evidencija o poslovima Agencije | 21/19 (14. 3. 2019) | Ingested: issue pp. 15-22, `2021/06/Pravilnik.xps`. The Cyrillic letters are outlines: read by `scripts/corpus/xps_text.py` with a labelled glyph table. The two PDF copies beside it have the same defect |
| čl. 7 st. 4 | Pravilnik o sadržaju i izgledu legitimacije za zaposlene u Agenciji | 100/18 (30. 10. 2018) | Ingested, because it also sets duties (use, return, replacement and register of the card); `2020/03/broj-100.pdf`. The drawings of the card (annexes 1 and 2) are left out |
| čl. 51 st. 2 | rulebook on the kinds and determination of the costs of keeping, maintaining and managing the property | none found | **Not available**: no such title in the act lists, no text anywhere searched |
| čl. 81 (bylaws of the earlier law 12/10) | Pravilnik o sadržini zapisnika o oduzetoj imovini … | 101/10 (12. 10. 2010) | Not ingested: repealed by 21/19 čl. 20. Text: `2020/08/Службени-гласник-101-10.pdf` |

- **The Agency's media library** lists all its files through the WordPress API (`auoirs.net/wp-json/wp/v2/media?per_page=100&page=1` to `5`, 457 files). It holds
  gazette issues that no page of the site links to; the page 'Подзаконски акти' posts only the internal organisation rulebook (86/20, 11/21, 80/23, 14/25, 89/26; the first, 101/18, is in the library). All 457 names were read: no costs rulebook.
- **Act lists** of Službeni glasnik Republike Srpske 2010 to 2026 (to issue 124/2026; `gazette_toc.py --gazette rs`, titles with 'oduzet', 'oduzimanj', 'čuvanj … imovin', 'legitimacij'): the three rulebooks above, no act amending or repealing them,
  no rulebook on costs under 65/18 or 12/10; under 12/10 the only bylaw of the Ministry is 101/10. Issues not conclusive: 2010/045, 048, 051, 130; 2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104. A rulebook in one of them, or under a title without these words, would be missed.
- **Ministry of Justice**: vladars.rs, vladars.net and narodnaskupstinars.net do not answer from the runner. The Internet Archive's index of the ministry's folder on both domains (196 and 75 documents) and its archived page of rulebooks (8. 12. 2013) show none under either law.
- **Web search** by title in both scripts: nothing on the costs rulebook. Commercial databases were not used.
- **Next**: norms MH-2952, candidate search MH-2953.
