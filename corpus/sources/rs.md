# Sources: Republika Srpska

Records of the sources of particular acts of Republika Srpska (`rs`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts, moved unchanged from `corpus/SOURCES.md` by MH-642. A section that covered several legal orders is split by legal order under the same heading, with its table header repeated; its blocks that concern several legal orders (a sweep's lead paragraph) are in `corpus/sources/several.md`. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it. Words such as 'above', 'below', 'next section' or 'the RS table' refer to the order of the old single file: look the section up in that index.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/sources/rs--civil-procedure.md`: civil procedure.
`corpus/sources/rs--education-ministry-copies.md`: education bylaws whose copies stand on the Ministries' site (vladars.rs), which could not be read.
`corpus/sources/rs--constitution-and-elections.md`: election law, referendum, immunity, party financing.
`corpus/sources/rs--criminal-law.md`: juvenile justice; domestic violence, cultural monuments, nature protection, weapons and hunting (the Criminal Code is below).
`corpus/sources/rs--finance.md`: taxes, banking, companies, procurement and concessions.
`corpus/sources/rs--banking.md`: the Banking Agency's decisions on bank restructuring, and on customers, reports, ICT, the ombudsman, the Investment-Development Bank, risks, capital assessment, supervision and groups; laws on microcredit, leasing, factoring, savings and credit organisations and the Investment-Development Bank; the law on foreign exchange with its by-laws (other banking acts: `rs--finance.md`).
`corpus/sources/rs--electronic-money-and-exchange-offices.md`: the Banking Agency's decisions on electronic money and exchange offices.
`corpus/sources/rs--insolvency.md`: bankruptcy and liquidation.
`corpus/sources/rs--health-and-pensions.md`: health insurance, pensions and social protection.
`corpus/sources/rs--health-professions.md`: pharmacy, health documentation, health chambers, narcotic drugs, medicines.
`corpus/sources/rs--payments.md`: payment services, electronic money, internal payments, interbank fees (the laws on banks and the Agency's bylaws: `rs--finance.md`).
`corpus/sources/rs--infectious-diseases-transplantation-and-reproduction.md`: infectious diseases, infertility treatment, transplantation, transfusion, abortion.
`corpus/sources/rs--tobacco-and-spas.md`: smoking in public places, tobacco advertising, tobacco and minors, spas.
`corpus/sources/rs--health-institutions-and-records.md`: conditions for starting work, certification, IZIS, nomenclature, community care, laboratory samples; public health, medicines, assisted reproduction and mental health (MH-3101).
`corpus/sources/rs--obligations.md`: law on obligations.
`corpus/sources/rs--bills-and-cheques.md`: bills of exchange and cheques.
`corpus/sources/rs--property-and-planning.md`: property, inheritance, agricultural land, spatial planning.
`corpus/sources/rs--administration.md`: administrative procedure and disputes, access to information.
`corpus/sources/rs--labour.md`: labour, strike, safety at work and labour disputes.
`corpus/sources/rs--education-bylaws.md`: implementing acts of the education laws: the inventory of MH-3005 and the ingests from it.
`corpus/sources/rs--education.md`: education laws and bylaws, academic titles, scientific research and innovation, the Agency for Higher Education.
`corpus/sources/rs--student-and-pupil-standard.md`: student standard, pupil standard, student organising.
`corpus/sources/rs--higher-education-agency.md`: the Agency for Higher Education's standards, Statute and other bylaws, the List of professional, academic and scientific titles.

## Sports law (MH-433)

Not a domain sweep: the RS Zakon o sportu was read for candidate BIH-0151 (the RS bylaw 48/24 čl. 38 st. 2 refers to "закон
којим се уређује област спорта"). Searched on 2026-12-16: the National Assembly of RS's adopted laws (`combine=sportu`: this
law, 79/20, and 73/08, an amending law of the earlier law 4/02) and the act lists of Službeni glasnik Republike Srpske
2020–2026 (`gazette_toc.py --gazette rs --match SPORT --match SPORTIST`; unchecked issues 113/20, 3/21, 116/22, 74/24, 104/24).

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Zakon o sportu Republike Srpske (79/20; repealed the law 4/02, 66/03, 73/08, 102/08) | National Assembly, `/la/akti/usvojeni-zakoni/zakon-o-sportu-republike-srpske` (`Pr zakona o sportu RS - lat_la.zip`, DOCX, Word list numbering; the Cyrillic `… - cir_ci.zip` is a legacy .doc). Gazette page of 79/20 (the issue's pages with the act, Cyrillic, text layer): High Judicial and Prosecutorial Council of BiH, `portalfo1.pravosudje.ba/vstvfo-api/vijest/download/88052` ('Zakon o sportu RS-79-2020.pdf'), found by a web search | **Ingested** (MH-433), `scripts/corpus/rs_sport.py`; 44 corrections to the gazette; norms for the athletes' and health-care provisions only (`norms_partial`) |
| rs | Правилник о здравственој заштити спортиста (47/21, 24. 5. 2021; Minister of Health and Social Protection with the consent of the Minister of Family, Youth and Sport, under the law's čl. 121; repealed the rulebook 28/02) | The whole issue 47/21 (24 pages, Cyrillic, text layer; PDF created 24 May 2021) as posted by the Sportski savez Republike Srpske, the sports association of the Republic: `ssrepublikesrpske.org/files/broj_47_21.pdf`, found by a web search (MH-439, 2026-12-17). Not a government site: the Ministry of Family, Youth and Sport posts the rulebook's pages on vladars.net (`mpos/Documents/Правилник о здравственој заштити спортиста_237941966.pdf`, its first page headed '8 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 47 24.5.2021. 889' as a web search indexes it, the header of page 8 of the association's file), but vladars.net refuses connections from the runner (also to a web-fetch agent) and the Wayback Machine has no capture of that file or of any other copy in the Ministry's folders (`mpos/`, `MZSZ/`, CDX read 2026-12-17). Also searched: the Ministry of Health's folders (`MZSZ/Documents`, `MZSZ/dokumenti/Documents`, Wayback), the JZU Zavod za medicinu rada i sporta Republike Srpske (`medicinaradaisporta.net`, pages 'Regulativa' and 'Dokumenti': they link only to a commercial database), the gazette's own notice of the issue (`slglasnik.org`, act list only; issue PDFs need a login). Amendments: act lists 2021–2026 (`gazette_toc.py --gazette rs --match SPORTIST`): none | **Ingested** (MH-439), `scripts/corpus/rs_sport_bylaws.py` (SHA-256 of the issue's PDF checked); 16 articles, 54 norms |

## RS Criminal Code, chapters for BIH-0318 (MH-584)

Not a domain sweep: the RS Krivični zakonik was read for candidate BIH-0318 (which offences of violence against a child fall
outside the groups of the RS Zakon o srednjem obrazovanju i vaspitanju čl. 102 st. 4). Only six chapters are ingested
(meta.json `excerpt`; `rs_education.build` option `chapters`). Searched on 2026-12-18: the National Assembly's adopted laws
(`combine=Krivičnog zakonika`, `combine=Krivični zakonik`, `combine=prestanku važenja`), the act lists of Službeni glasnik
Republike Srpske 2017–2026 (`gazette_toc.py --gazette rs --match KRIVICN --match "USTAVNOG SUDA"`; unchecked issues 55/18,
110/18, 113/20, 3/21, 116/22, 74/24, 104/24), and the Constitutional Court of RS's search form (`Odluke.aspx`, keyword
'Кривичног законика'; an ASP.NET postback: its hidden fields are posted back with `TBKeyword`). The court's PDFs
(`/database/pdf/U-NN_YY.pdf`) exist for older decisions (U-69/17) but answer 404 for the 2023–2025 ones; their decision
pages (`Odluke.aspx?…&odluka=N&odldet=M`) print the full text. The gazette's PDF editions (`online.slglasnik.org/sr/propisi/<n>-<year>/pdf/sr`)
need a login.

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Krivični zakonik Republike Srpske (64/17, 104/18 U-69/17, 15/21, 89/21, 73/23, 105/24 U-73/23, 19/25, 31/25, 85/25 U-77/24, 92/25, 25/26, 78/26) | National Assembly, `/la/akti/usvojeni-zakoni/krivicni-zakonik-republike-srpske` (`Krivicni zakonik Republike Srpske_la.zip`, a legacy .doc; Word list numbers lost); amending laws on their law pages (15/21, 73/23 Latin DOCX; 31/25 Cyrillic though named `_la`; 89/21, 19/25, 25/26 under `usvojeni_zakoni/la/`, 78/26 under `javna_rasprava/`). 92/25 is the Zakon o prestanku važenja zakona (`usvojeni_zakoni/la/zakon_o_prestanku_vazenja_zakona.zip`), which repeals 19/25 among other laws. Base text compared with the **Prosecutor's Office of BiH's Cyrillic copy** (`tuzilastvobih.gov.ba/files/docs/Krivicni_zakonik_Republike_Srpske_64_17_s.pdf`; needs a browser User-Agent and `Accept` header, else 406), a typed copy, not gazette pages: the same word for word with case and punctuation. Constitutional Court: U-69/17 (`/database/pdf/U-69_17.pdf`; čl. 2, 56), U-73/23 (`Odluke.aspx?cat=13&subcat=39&lang=cir&odluka=1680&odldet=5023`; čl. 190 st. 6 in part), U-77/24 (`…odluka=1762&odldet=5269`; čl. 46a st. 3) | **Ingested in part** (MH-584), `scripts/corpus/rs_criminal_code.py`: GLAVA XI, XII, XIV, XV, XVI, XXV (63 articles), with 15/21, 73/23, 31/25 and U-73/23 applied (28 edits); the other amending acts touch only chapters left out. Norms for čl. 123 st. 1 tač. 7, 131, 132, 187, 190 (`norms_partial`) |

## Non-contentious procedure law (MH-440)

The RS Zakon o vanparničnom postupku, parent law of the Ministry of Justice's Pravilnik on the register of wills (6/26, čl.
207 st. 3; found in MH-434) and, through it, of the Notary Chamber's fee decision 35/26. Recipe:
`scripts/corpus/rs_noncontentious.py` (rs_education.build). Searched on 2026-12-17: the National Assembly of RS's adopted laws
(`combine=vanparničnom`: five law pages, the law, three amending laws and the 74/05 amendment of the 1989 law); the Ministry of
Justice of RS's folder `mpr/Documents/` in the Wayback Machine (the CDX list MH-399 made); the High Judicial and Prosecutorial
Council's portal (downloads 18127 and 17285, typed copies posted by courts); act lists of Službeni glasnik Republike Srpske
2009–2026 (`gazette_toc.py --gazette rs --from 2009 --to 2026 --match VANPARNI`; 2 179 issues, the 19 inconclusive ones named in the act's notes).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Zakon o vanparničnom postupku (National Assembly) | 36/09, 91/16, 16/23, 27/24 | Assembly ZIPs: 36/09 `Zakon_o_vanparnicnom_postupku_0.zip` (legacy .doc, paragraph and section numbers kept as Word list numbering), 91/16 `Zakon o izmj i dop Zakona o van postupku_la.zip` (.doc; 'lj'/'nj' typed with a Cyrillic 'ј'), 16/23 `Zak o izmj Zakona o vanparnicnom postupku_la.zip` (DOCX), 27/24 `lat_zakon_o_izmj_i_dop_zakona_o_vanparnicnom_postupku_la.zip` (.doc; zero-width non-joiners in 'd‌jeteta'). No gazette page found; the base text was compared with the Ministry of Justice of RS's Cyrillic PDF of the law as adopted (`vladars.net/sr-sp-cyrl/vlada/ministarstva/mpr/Documents/zakon o vanparnicnom postupku.pdf`, Wayback Machine capture of 23 May 2012, the same file through February 2024): the same token for token once its paragraph and section numbers were put back. The courts' typed copies on the judicial portal (`portalfo1.pravosudje.ba/vstvfo-api/vijest/download/18127`: 36/09; `…/17285`: with 91/16) are edited (not the text) but agree with the 91/16 edits as applied. The Assembly's pages date 16/23 and 27/24 three to seven days after the act lists (20. 2. 2023, 26. 3. 2024); the act lists' dates are taken | **Ingested** (270 articles, 74 edits; 704 norms, coverage complete) |
| rs | Constitutional Court decisions on the law | — | Act lists name decisions by number only; a web search and the citations in 91/16, 16/23, 27/24 and the rulebook 6/26 name none | None found (not conclusive) |

## Family law (MH-2319)

`corpus/rs/porodicni-zakon`, built by `scripts/corpus/rs_family.py`. Read on 2026-12-26.

| Act | Gazette | Texts used |
|---|---|---|
| Porodični zakon | 17/23 (22. 2. 2023) | Assembly's adopted text; gazette pages (the whole issue, text layer), Chamber of Commerce: `infobiz.komorars.ba/wp-content/uploads/2023/03/Broj-017.pdf` |
| izmjene i dopune | 27/24 (26. 3. 2024), 61/25 (16. 7. 2025) | adopted texts only; no gazette page found |
| Constitutional Court of RS | U-4/24 (20/25), U-50/23 (59/24) | the Court's PDFs, `ustavnisud.org/database/pdf/U-4_24.pdf` and `U-50_23.pdf` |

- **Amendment check**: act lists 2023 to 124/26 (`gazette_toc.py`): no other amending law; 74/24 and 104/24 were not conclusive.
- **Not reached**: the Internet Archive and vladars.net were down on the day, so gazette copies of 27/24 and 61/25 may exist there.

## Citizenship law (MH-1761)

`scripts/corpus/rs_citizenship.py` (`--offline` uses `raw/`). Full URLs and checks in the act's `meta.json`.

| Act | Gazette | Status |
|---|---|---|
| Zakon o državljanstvu Republike Srpske | 59/14 | **Ingested** (46 articles, 159 norms) from the National Assembly's adopted text, compared with the gazette pages (MH-1767) |
| Pravilnik o načinu pribavljanja dokaza u postupku za sticanje državljanstva RS prirođenjem i olakšanim prirođenjem | 86/14 | **Ingested** (13 articles and the form, 43 norms) from the gazette pages 3–5 (MH-1767) |
| Pravilnik o vođenju evidencija o sticanju i prestanku državljanstva RS | 86/14 | **Ingested** (10 articles, 13 norms) from the gazette page 5 (MH-1767) |

- **Gazette page of 59/14** (MH-1767): the ministry's `muls/Documents/Zakon o državljanstvu Republike Srpske.pdf`, text layer, by the Wayback Machine. The adopted text agrees with it but for commas and
  small word forms (`meta.json`). čl. 13 st. 1 reads the same: emigrants must meet čl. 11 whole. The UNHCR's English translation (Refworld), which names only its points b and f there, is wrong.
- **Rulebooks 86/14** (MH-1767): `scripts/corpus/rs_citizenship_bylaws.py`. The ministry's files under `muls/PAO/PublishingImages/Pages/Splash/`, by the Wayback Machine, are 'Microsoft: Print To PDF' copies with
  the Cyrillic drawn as outlines: transcribed by hand, then every glyph checked against the outlines. The file whose name shortens 'држављ' has pages 3–5 whole; the one with the full name lacks page 5.
  Refworld's two entries hold a cover page only. No later amendment in the act lists 2014–2026.
- **Finding the ministry's files**: it keeps gazette pages in `/Ministarstva/muls/Documents/` and, since 2023, in the `Splash/` folder above (Cyrillic names, several dozen acts on administration, registers and
  citizenship). A CDX search by a Cyrillic word of the name finds nothing, as the names are percent-encoded: list the prefix `…/Ministarstva/muls` and decode it.
- **Same folder, not needed so far**: the state guarantee rulebook 7/14 (a scan) and the dual citizenship treaties with Croatia, Sweden and Yugoslavia.
- **Do not use**: `muls/media/Aktuelnosti/Documents/zakon o drzavljanstvu RS 1.pdf` on vladars.net is the repealed law of 1999 (35/99).

## Criminal procedure and execution of sanctions (MH-92)

- **Zakon o krivičnom postupku RS**, 53/12, 91/17, 66/18, 15/21. **Ingested** from the National Assembly's files of the adopted laws
  (`narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/`; full URLs in `meta.json`), 53/12 in Cyrillic, the amending
  laws in Latin. The Word file of 53/12 has no paragraph numbers in its text; they come from the Prosecutor's Office of BiH's copy of the gazette
  pages (`tuzilastvobih.gov.ba/files/docs/Zakon_o_krivicnom_postupku_RS_53_12.pdf`). The same office has 15/21 with a text layer and 91/17, 66/18 as scans.
- **Zakon o izvršenju krivičnih i prekršajnih sankcija RS**, 63/18, 55/23, 29/26. **Ingested** from the Assembly's files. OHR's English
  translation of 63/18 (`ohr.int/ohr-dept/legal/laws-of-bih/pdf/New2021/RS_63-18.pdf`) served to check the numbering. The copy at
  advokat-prnjavorac.com is a web page, not the law.
- **Amendments**: no others in the act lists 2012–2026 (inconclusive issues in `meta.json`). 98/13 and 44/16 amend the earlier law on execution of sanctions.
- Recipe: `scripts/corpus/criminal_procedure_laws.py`. The bylaws under both laws were not looked for.

## Misdemeanour law (MH-98)

`corpus/rs/zakon-o-prekrsajima-republike-srpske`, built by `scripts/corpus/rs_misdemeanours.py`. Read on 2026-12-26.

| Act | Gazette | Texts used |
|---|---|---|
| Zakon o prekršajima Republike Srpske | 63/14 (18. 7. 2014) | Assembly's adopted text; gazette page, Ministry of Finance (`mf/Documents/Закон о прекршајима СГ 63-13.pdf`, Wayback Machine) |
| izmjene i dopune | 110/16 (22. 12. 2016), 100/17 (3. 11. 2017) | the same two kinds of source |
| izmjene i dopune | 90/23 (9. 10. 2023) | adopted text only; no gazette page found |

- **Constitutional Court of RS**: U-14/14 (36/15) and U-12/20 (19/21), `ustavnisud.org/OdlukeTxt.aspx?id=2261` and `3996` (the site needs
  the session cookie of its home page; one request at a time). Both provisions have since been deleted or replaced.
- **Amendment check**: act lists 2014–2026 (`gazette_toc.py --match PREKRSAJ`), to 124/26: no other amending law. 90/23 čl. 1 lists the earlier
  ones; of the later issues only 74/24 and 104/24 were not conclusive.
- **Bylaws seen in the act lists, not ingested** (MH-99): 72/14 (document on the rights of the accused and detained), 21/19 (misdemeanour
  records of the Register).

## RS Criminal Code, the whole act (MH-2314)

Replaces the excerpt of MH-584 (above: sources of the text, the amending laws and the RS Constitutional Court's decisions). Act lists of
Službeni glasnik Republike Srpske for 2025 and 2026 read again on 2026-12-26, to issue 124/2026: nothing after 78/26. They do not show
every act on the code: the Constitutional Court of BiH's overview of its rulings on RS acts
(`ustavnisud.ba/uploads/documents/opci-akti-institucija-rs-bs_….pdf`) and `ohr.int` are to be read for any RS law.

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Krivični zakonik Republike Srpske: the amendments MH-584 did not have | The High Representative's decision 12/23 of 27 April 2023 (čl. 321a): `ohr.int/odluka-kojom-se-donosi-zakon-o-dopuni-krivicnog-zakonika-republike-srpske/` (the fetcher's user agent works, a browser's gets 406; no parallel requests). Constitutional Court of BiH: U-21/23 (`ustavnisud.ba/uploads/odluke/_bs/U-21-23-1401076.pdf`, Službeni glasnik BiH 9/24: čl. 280a repealed), U-7/25 (36/25: the law 19/25 on čl. 278a set aside), U-20/26 (communiqué of the 176th plenary session: čl. 359b not in conformity) | **Ingested whole**, `scripts/corpus/rs_criminal_code.py`: 435 articles, 173 edits; 1,605 norms, written by hand in `scripts/corpus/rs_criminal_code_norms/`. Open: the decision U-20/26 and a publication of čl. 321a in the RS gazette |

## Courts and the Constitutional Court (MH-2318)

Built by `scripts/corpus/courts_rs_brcko.py`. Read on 2026-12-26.

| Act | Gazette | Texts used |
|---|---|---|
| Zakon o sudovima Republike Srpske | 37/12 (27. 4. 2012), 44/15, 100/17 | the National Assembly's adopted texts (`narodnaskupstinars.net`, zip files; addresses in `meta.json`) |
| Zakon o Ustavnom sudu Republike Srpske | 104/11 (21. 10. 2011) | the same |
| correction of that law | 92/12 | OHR's English translation (`ohr.int`, `RS_92-12.pdf`) only |

- **Not found**: gazette pages of any of these, so the adopted texts are not compared with them.
- **Amendment check**: act lists 2011–2026 (`gazette_toc.py`), to 124/26: no other amending act. The lists of 14 issues could not be read (50, 80, 108/12; 39, 105/14; 75, 99/16;
  55, 110/18; 113/20; 3/21; 116/22; 74, 104/24).
- **Constitutional Court of RS**: U-6/13 (14/14) and U-101/14 (39/16), `ustavnisud.org/database/pdf/U-6_13.pdf`, `U-101_14.pdf`; 44/15 and 100/17 have since replaced or deleted what they struck.

## Enforcement procedure law (MH-2617)

`corpus/rs/zakon-o-izvrsnom-postupku`, built by `scripts/corpus/rs_enforcement.py` (notes `rs_enforcement_notes.py`). Read on 2026-12-27. Full addresses in the act's `meta.json`.

| Gazette | Text used | SHA-256 |
|---|---|---|
| 59/03 (18. 7. 2003), 85/03, 64/05, 118/07, 29/10, 57/12, 67/13, 98/14, 66/18 | gazette pages in one PDF of the Republic Administration for Geodetic and Property Affairs (`rgurs.org/uploads/laws/27_1. …pdf`, Internet Archive, 14. 3. 2023) | `3cff3c2aeb35239d853005d61b1446ba23cdab1cc20d9bbeb0c5e83a2c8de90b` |
| 57/12, 67/13, 66/18 | the National Assembly's adopted texts (`narodnaskupstinars.net`, ZIP), compared with the pages letter by letter | `bd93fa315bf2a586d406014d6746efe6e87505217f36fec2013b424f21a15e93`, `e5d36d72adf9a2116c7de4e709669971e37b39995c01fdc22fa95eeffb4dcc2a`, `bb6b4105e7127f0a35739ff0841a019c71b12fe08be7296c58d2f0476576439c` |
| 119/26 (11. 12. 2026) | the National Assembly's adopted text only | `510086a4f9651f2de380dce22a9b92d8e3ee09f318c414e9eddea1af5b554426` |
| 5/17 | Constitutional Court of RS, U-65/15: `ustavnisud.org/database/pdf/U-65_15.pdf` | |
| Službeni glasnik BiH 43/17, 47/18, 90/17 | Constitutional Court of BiH, U-2/17 and U-7/17: the decision U-2/17 in English, the Court's bulletin for 2017 and its overview of the enforcement of decisions (`ustavnisud.ba`) | |

- **Not found**: the gazette page of 119/26; the two decisions of the Assembly in 119/26 on the early entry into force and on the retroactive effect of that law; the RS gazette's own print of the court decisions (5/17, and 58/18, which
  may reprint the ruling of 47/18). They change no word of the text.
- **Amendment check**: act lists 2003 to 124/26 (`gazette_toc.py --match IZVRSNOM`): the law and its nine amending laws. The lists not conclusive are in `meta.json`.
