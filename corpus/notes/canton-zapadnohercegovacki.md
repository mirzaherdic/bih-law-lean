# Notes on single acts: Zapadnohercegovački kanton

Notes on single acts (or a few acts) of this legal order. The general rules are in `corpus/README.md`; the conventions
for kinds of act in `corpus/conventions/` (health care laws: `corpus/conventions/health.md`; internal affairs laws: `corpus/conventions/internal-affairs.md`, MH-215). Each section names its
acts' directories under `corpus/`.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/notes/canton-zapadnohercegovacki--spatial-planning.md`: spatial planning and construction..

## Health care laws (MH-213)

Acts: `canton-zapadnohercegovacki/zakon-o-zdravstvenoj-zastiti`, `canton-zapadnohercegovacki/zakon-o-ljekarnickoj-djelatnosti`

- The ŽZH health care laws (MH-213; the Zakon o zdravstvenoj zaštiti, Narodne novine ŽZH 3/13 with 21/17, 23/20 and
  19/22 applied, and the Zakon o ljekarničkoj djelatnosti 6/21; Croatian text, 'članak', 'stavak', 'točka') use the
  MH-125 addressees of `corpus/conventions/health.md` with the canton's bodies named in English and, in parentheses, as
  printed: `canton (Županija)`, `Assembly (Skupština Županije)`, `government (Vlada Županije)`, `ministry (Ministarstvo;
  the cantonal Ministry of Health, Labour and Social Welfare)`, `minister (Ministar)`, `Federal Ministry of Health
  (Federalno ministarstvo zdravstva)`, `federal minister (federalni ministar)`, `Federation (Federacija)`,
  `municipality or city (općina/grad)` with `(council; općinsko vijeće/gradsko vijeće)` and `(mayor; općinski
  načelnik/gradonačelnik)`, `municipal administration (općinsko tijelo uprave)`, `health care institution (zdravstvena
  ustanova)` with its kind where the text names one (`(health centre; dom zdravlja)`, `(hospital; bolnica)`, `(pharmacy;
  ljekarna)`, `(public)`, `(private)`) and its organs (`(governing board; upravno vijeće)`, `(director; ravnatelj)`,
  `(deputy director; zamjenik ravnatelja)`, `(expert council; stručno vijeće)`, `(ethics council; etičko vijeće)`,
  `(professional board; stručni kolegij)`), `founder (osnivač)`, `private practice (privatna praksa)`, `health worker
  (zdravstveni djelatnik)` (`health worker (master of pharmacy; magistar farmacije)` and the like where the text names a
  profession), `health associate (zdravstveni suradnik)`, `patient (pacijent)`, `employer (poslodavac)`, `individual
  (pojedinac)`, the cantonal institutes by name (`institute of public health (Zavod za javno zdravstvo Županije)`,
  `institute for addiction diseases (Zavod za bolesti ovisnosti Županije)`), `health insurance institute (Zavod za
  zdravstveno osiguranje ŽZH)`, `referral centre (referalni centar)`, `accreditation agency (AKAZ)`, `chamber (komora)`
  with its name where the text gives one (`chamber (Farmaceutska komora)`), `medicines agency (Agencija za lijekove i
  medicinska sredstva BiH)`, `health inspector (zdravstveni inspektor)` and `pharmaceutical inspector (farmaceutski
  inspektor)`, `Crisis Staff (Krizni stožer)`, `faculty (fakultet)`, `court`, `responsible person`, `any person`; a
  group the article singles out follows the word (`patient (minor)`). `addressee`, `action` and `conditions` are in
  English; `quote` is copied verbatim from `articles.jsonl`.
- Lists lettered 'a)', 'b)', … are cited `tač. x` (`čl. 61 st. 5 tač. b`, `#cl-61-5-tb`; `čl. 56 tač. a` in an article
  without numbered paragraphs): one norm per item, or, where the items are the contents of an act (a statute, founding
  act, contract, plan, report), one norm on the paragraph whose `action` lists every item and a `covered` record in
  `coverage.jsonl`. Item 'nj)' of čl. 8 st. (1) of the health care law (inserted by 19/22) has no `tač.` form in the
  checker and the coverage report (two letters): its norm is a further norm on `čl. 8 st. 1`, the item named in `action`
  ("(item nj) …"). Penal provisions: one norm per listed conduct (modality `prohibition`) with the legal person's range
  in `fine_min_km` / `fine_max_km`; the responsible person's, private practitioner's or natural person's range is a
  further norm on the paragraph that names it. The unnumbered paragraphs čl. 54 ¶2 and čl. 115 ¶4 of the health care
  law are cited on the article (`čl. 54`), their quotes copied from that paragraph. čl. 202, deleted by 21/17, has no
  norm.
- Dates: 3/13 was published on 8. 2. 2013 and entered into force on 16. 2. 2013 (čl. 208, the eighth day); 21/17 was
  published on 24. 11. 2017 (in force 2. 12. 2017), 23/20 on 18. 9. 2020 (in force 26. 9. 2020), 19/22 on 8. 7. 2022 (in
  force 16. 7. 2022); the pharmacy law 6/21 was published on 31. 3. 2021 and entered into force on 8. 4. 2021 (čl. 69).
  A provision an amending law wrote or changed in substance (čl. 8 st. 1 item nj, čl. 52 st. 5 and 6, čl. 56 tač. a,
  čl. 59 st. 12, čl. 60 st. 1 tač. b, čl. 61 st. 5 and 8, čl. 61a, čl. 87 st. 5, čl. 89 st. 1, čl. 165 st. 1) carries
  the condition "as amended by 21/17 (in force 2. 12. 2017)", "as inserted by 23/20 (in force 26. 9. 2020)" and the
  like; the replacement of 'općina' by 'općina/grad' throughout (21/17 čl. 1) gets no condition. Deadlines counted from
  the law's entry into force carry `deadline_from` "entry into force of the law (16. 2. 2013)" (pharmacy law: "(8. 4.
  2021)").

## Zakon o unutarnjim poslovima and Zakon o policijskim službenicima (MH-215)

The ŽZH Zakon o unutarnjim poslovima (MH-215; 12/03 with 1/04, 16/08, 14/16, 15/21, `canton-zapadnohercegovacki/zakon-o-unutarnjim-poslovima`) is the law as published with its amending acts applied; 16/08 deleted chapters IV, V and VII to X (56 articles) and renumbered the rest, so its čl. 21–29 are the 2003 čl. 24–32, čl. 36–42 the 2003 čl. 86–93 (89 deleted), and čl. 30–35 are new. Some cross-references were not updated: čl. 25 st. 4 cites 'članka 27. stavak 2. i 3.' (the candidate conditions, now čl. 24), čl. 15 cites 'članka 2. stavka 1. točaka 1 do 7' where čl. 2 is one paragraph of eight indents, and čl. 29 st. 5 cites 'stavka 3.' for the explanation in st. 4; the norms read them as meant and say so. The 2003 text layer draws ž and Ž with one code: each case was set by the word and checked on the scan (the act's `meta.json` notes). The ŽZH Zakon o policijskim službenicima (8/07 … 2/25, `canton-zapadnohercegovacki/zakon-o-policijskim-sluzbenicima-zupanije-zapadnohercegovacke`) prints its paragraphs '1)', '2)', the ones the amending laws wrote '(1)', '(2)'; where an article mixes the two (čl. 51, 59, 70, 76), coverage reads the '1)' paragraphs as `¶` units and they are cited on the article with a quote. Its 27/23 provisions (čl. 122 st. 1 tač. c, čl. 124 st. 2 tač. d and e, st. 5, čl. 125 st. 3) are the Government's bill as adopted, not the gazette text, and their norms say so. Cross-references read as meant: čl. 76 st. 5 'Iznimno od stavka 3.' (after 21/21 the rule it qualifies is st. 4), čl. 72 st. 1 'članka 71. stavka 3.' (the loss of rank is in st. 2), čl. 136 st. 1 tač. c 'članak 134' (meant: čl. 135), čl. 133 'članak 75. stavak 6.' (čl. 75 has four paragraphs; lint LINT-00116). The Zakon o plaćama i naknadama policijskih službenika ŽZH (14/26) displaces the provisions on pay 'ako su drugačije uređene ovim Zakonom'; the text and norms of čl. 84–94 and the other pay provisions are kept as they stand, and the law's `meta.json` notes list which are displaced (MH-797).

## Zakon o plaćama i naknadama policijskih službenika (MH-797)

`canton-zapadnohercegovacki/zakon-o-placama-i-naknadama-policijskih-sluzbenika-zupanije-zapadnohercegovacke` (Narodne novine ŽZH 14/26, 10. 6. 2026). **The text is the Government's bill** but for the first and last pages: the Assembly adopted it with three amendments whose words were not found; čl. 1, the start of čl. 2 (p. 846), the last line of čl. 36 and čl. 37 (p. 852, MH-867) were read in the gazette. Do not certify a finding on the rest before pp. 847–851 are read. The law applies from 1. 6. 2026 (čl. 37), before its entry into force on 18. 6. 2026; the bill's čl. 35 (application from 12. 12. 2026, earlier by agreement) is not in the law, which has 37 articles for the bill's 38, so the bill's čl. 36–38 are čl. 35–37 here (that nothing else moved is assumed). Čl. 35 e) still cites 'članka 35. stavka (2)', the article left out: bill's wording, not a mistake of the law. The gazette pages of 27/23 (police officials law) were searched again and not found; the minutes of the session record no amendment to that bill.

The rule for every such act, moved here from `corpus/README.md` in MH-1216:

- Draft text (MH-867): where a provision could be read only in the bill, and the bill cites an article that the act as published
  does not have (ŽZH Zakon o plaćama i naknadama policijskih službenika 14/26), `meta.json` carries `draft_refs`:
  `[{"article": the citing article, "quote": the citation, "note": why}]`. `scripts/lint` counts that one citation as
  unresolved instead of reporting it as the law's mistake (`run.draft_ref`). Never for a text read in the gazette; remove it when
  the page is read.

## Preschool, adult education, recognition and education inspection laws (MH-795)

Acts: `canton-zapadnohercegovacki/zakon-o-predskolskom-odgoju-i-naobrazbi`, `canton-zapadnohercegovacki/zakon-o-obrazovanju-odraslih`, `canton-zapadnohercegovacki/zakon-o-priznavanju-inozemnih-obrazovnih-kvalifikacija`, `canton-zapadnohercegovacki/zakon-o-prosvjetnoj-inspekciji`

- The ŽZH preschool, adult education, recognition and education inspection laws (MH-795; 7/98, 17/15, 17/18 and 7/14, each as
  published; conventions in `corpus/conventions/education.md`) are read as printed. Places where the reading matters:
  preschool čl. 11 third indent holds two conditions (premises; funds), two norms; čl. 48 st. 1 item 3 fines the programme
  of work 'u predviđenom roku (članak 11.)', but čl. 11 sets no time limit (čl. 20 st. 2 does): the reference is kept as
  printed. Inspection čl. 4 st. (2) prints 'Prosvjeta inspekcija'; čl. 35 st. (1) b) cites 'članka 14. stavak (1) točka t)',
  an item čl. 14 does not have (LINT-00140; the textbook case is item nj)). Adult education čl. 23 st. (2) 'iz članka (1) ovog
  članka' is read as st. (1); čl. 38 st. (1) lists 'članka 17.' for the minister's power of čl. 17 st. (6). Recognition čl. 3
  numbers its paragraphs (1), (2), (3), (6), (7), (8), cited by those numbers.

## Textbook law (MH-865)

Acts: `canton-zapadnohercegovacki/zakon-o-udzbenicima-i-drugim-nastavnim-sredstvima-za-osnovne-i-srednje-skole-u-zupaniji-zapadnohercegovackoj`

- The ŽZH textbook law (MH-865; 3/09 with 11/24 applied; conventions in `corpus/conventions/education.md`) is read as printed.
  Places where the reading matters: čl. 14 st. (7) sends to 'stavka 2.' for kinship, which st. (6) defines; čl. 7 st. (4) to
  'stavka dva'; čl. 9 st. (5) sets the limit 'do siječnja/veljače' for the review and the end of February for the notice, so
  only the second has a value; čl. 9 st. (7), 16 st. (2), 17, 18, 21 st. (3), 23 st. (1) and 30 name no body: the addressee is
  taken from another provision, and a condition says which. Čl. 25 st. (1) as replaced by 11/24 makes the teams'
  recommendation binding without saying on whom; st. (3) still speaks of a decision. Čl. 27 st. (1) fines a textbook in use
  contrary to čl. 15 st. (1), an act of the minister, and to čl. 25: two norms. Čl. 29 st. (1), rewritten in 2024, counts six
  months from the entry into force 'ovog Zakona', kept so.

## Civil service laws and the budget users' pay law (MH-869)

Acts: `canton-zapadnohercegovacki/zakon-o-drzavnim-sluzbenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-zapadnohercegovackoj`, `canton-zapadnohercegovacki/zakon-o-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-zapadnohercegovackoj`, `canton-zapadnohercegovacki/zakon-o-placama-i-naknadama-korisnika-proracuna-zupanije-zapadnohercegovacke`

- **Pay provisions.** 14/26 čl. 57 st. (1) f) and h) end, from 1. 6. 2026, the provisions of both civil service laws 'koje se odnose na
  plaće i naknade' in the *cantonal* bodies, without listing articles. The corpus reads this as čl. 43–53 and 41 st. 3 of the civil
  servants law and čl. 40–47 (chapter VI) of the employees law; they stay for the municipal and city bodies, and their norms carry the
  condition. Čl. 57 st. (1) a) ends čl. 31 of the Zakon o unutarnjim poslovima outright (condition on its norms).
- **The pay law is applied from a day before its publication** (published 10. 6. 2026, in force 18. 6. 2026, applied from 1. 6. 2026).
- **Civil servants law.** 8/13 left references behind, kept as printed (list in the act's `meta.json`): čl. 36 st. 8 cites čl. 73,
  čl. 74 st. 1 still names the 'stegovno povjerenstvo', čl. 62 st. (4) sends the appeal to the Povjerenstvo za prizive of čl. 84
  while čl. 21, 33 and 73 name the Odbor za prizive. Čl. 35 st. 5 cites čl. 34 st. 3 for the reserve list (st. 2), čl. 75 st. 5 and
  6 cite st. 4 for the competition (st. 3): the norms say so and carry both references. Čl. 5 has no st. 4 (deleted by 8/12).
  8/13 čl. 7 st. (2) (180 ECTS: only expert associate) and čl. 17 (time limits) are in the notes, not in the articles.
- **Employees law.** The official consolidated text differs from 6/20 in two references (čl. 25 st. (1), čl. 29 st. (1)); čl. 39 st. (4)
  cites čl. 47 for the severance pay of čl. 46; čl. 57 e) punishes a taking over without an internal competition that čl. 22 allows
  since 14/13.
- **Pay law.** Čl. 53 c) cites čl. 20 for the decision on pay, which for civil servants and employees is in čl. 44.
- **Searched in MH-947** (BIH-1300 to 1308; `documentation/leads/mh-947-zzh-civil-service-pay.md`, with the pairs dropped and which FBiH laws bind).

## Zakon o organizaciji tijela uprave (MH-948)

Acts: `canton-zapadnohercegovacki/zakon-o-organizaciji-tijela-uprave-u-zupaniji-zapadnohercegovackoj`

- **Citing.** The law of 2006 numbers no paragraph: `st. P` is the P-th. In the articles where 6/20 wrote a numbered paragraph among
  unnumbered ones (čl. 45, 46, 55, 67, 103, 106) only the numbered one has a `st.` form; norms on the others sit on the article.
- **Ended provisions.** Čl. 125 st. (4) and (5) (the administrative inspector's supplement of up to 30%) ended from 1. 6. 2026 (14/26 čl. 57 st. (1) b));
  the text stays and both norms carry the condition. No other provision of the law is on the calculation of pay: čl. 68 and 97 refer
  to other regulations.
- **6/20 changed the bodies' founder.** City and municipal bodies are now set by the mayor's decision (čl. 45 st. (3), 46 st. (4)) and their rulebooks
  need no council consent (čl. 48), while čl. 5 st. 1 still has the councils' decisions set their competence.
- **References that miss as printed** (the norms on čl. 135 tač. 7 and čl. 136 st. 1 tač. 10 say so and carry both): čl. 42 st. 2, čl. 72 st. 1, čl. 77 st. 3, čl. 135 st. 1 tač. 7, čl. 136 st. 1 tač. 10
  (list in `meta.json`). Čl. 60 st. 2 cites items 2 to 5 of čl. 59 st. 1, which prints four dashes and a '5.'.
- **Not in the articles.** 6/20 čl. 27 and 28 (six months for the cities' and municipalities' regulations and for the minister's rulebook on office work) are in the notes.
- **Searched in MH-995** (BIH-1450 to 1456, 1458, 1459; `documentation/leads/mh-995-zzh-administration.md`, with the pairs dropped). Most are changes the canton made
  to its copy of FBiH 35/05, whose čl. 154 told the cantons to align with it.

## Laws on the attorney's office and the legal aid institute (MH-994)

Acts: `canton-zapadnohercegovacki/zakon-o-pravobraniteljstvu-u-zupaniji-zapadnohercegovackoj`, `canton-zapadnohercegovacki/zakon-o-zupanijskom-zavodu-za-pravnu-pomoc`

- **Citing.** Both laws number no paragraph: `st. P` is the P-th. In the attorney law's čl. 16, 21, 24, 30, 36 and 47 an amending law wrote
  numbered paragraphs among unnumbered ones: only those have a `st.` form, norms on the others sit on the article.
- **Ended provisions.** 14/26 čl. 57 st. (1) d) ends the attorney law's pay provisions only for the cantonal attorney and deputy (read as čl. 39–41, 43, 44,
  44a, 45 without st. (4)); for the city and municipal ones they stay in force. Point e) ends the pay provisions of the legal aid law
  (read as čl. 20). The text stays and the norms carry the condition. That severance pay (čl. 44a) is covered is a reading.
- **City beside municipality.** 21/17 čl. 11 and 20/19 čl. 10 both add the city to the whole text, in different words; applied as one change (`meta.json`).
- **Deputies have no term** since 17/11 (čl. 21 st. (3)), nor has the defence counsel since 10/17 (čl. 13 st. (2)); čl. 30 st. 2 of the attorney law still ends
  the service 'before the end of the term' for deputies too.
- **References that miss as printed.** Attorney law čl. 44 st. (3) a) cites items 1 to 3 of čl. 32 st. 1, which prints dashes; legal aid law čl. 9 st. 1 cites
  item 4 of čl. 7 st. 1, now d). The norms say so.
- **Searched in MH-1040** (BIH-1538 to 1541; `documentation/leads/mh-1040-zzh-attorney-legal-aid.md`, with the results of the leads of MH-994 and the pairs
  dropped). The comparison with the criminal and civil procedure laws, the attorneys' immunity (čl. 36 st. (7)) among it, waits for those laws (MH-1067).
- **Not in the articles.** The transitional provisions of the amending laws are in the notes of `meta.json`.

## Constitution, appointments law and two rulebooks (MH-1066)

Acts: `canton-zapadnohercegovacki/ustav-zupanije-zapadnohercegovacke`, `canton-zapadnohercegovacki/zakon-o-ministarskim-vladinim-i-drugim-imenovanjima-u-zupaniji-zapadnohercegovackoj`, `canton-zapadnohercegovacki/pravilnik-o-sluzbama-odnosno-poslovima-koji-nisu-spojivi-sa-sluzbom-pravobranitelja-i-zamjenika-pravobranitelja`, `canton-zapadnohercegovacki/pravilnik-o-nacinu-i-uvjetima-pruzanja-pravne-pomoci`

- **Constitution, consolidated here.** The official pages print the text of 1996 and the 52 amendments after it. The readings where an amendment
  is not exact (XXXIV, XXXV, XXXVI with XLV, XLII, LII) are in `meta.json`. Check them before a finding rests on čl. 43, 61, 63, 67 or 69.
- **Constitution, immunity** (MH-1706). Čl. 25 st. 2 (no arrest or detention of a deputy without the Assembly's approval) collides with the federal ZKP: BIH-2286, proved, the pair of HNK's
  BIH-1861. Čl. 44 gives the Government immunity from civil liability only, as the federal law on immunity 19/03 čl. 3 st. 2.
- **Constitution, languages.** Čl. 10: Croatian and Bosniak are official, with the Latin script; no amendment touched it. St. 1 is not applied since
  18. 7. 2018 (Constitutional Court of FBiH, U-48/17; `meta.json`): čl. I.6 of the FBiH Constitution applies.
- **Constitution, dead text.** The office of župan went in 2003 (Amendment XXIX), but čl. 81 still speaks of it. Čl. 83 and 78 are transitional.
  Čl. 74 names the Federation's High Judicial and Prosecutorial Council.
- **Appointments law.** It is the FBiH law of 2003 adapted, with 17/20 applied. Čl. 18 ends the application of the FBiH law in the canton. Since
  17/20 the responsible public official for bodies an assembly or council founded is that assembly or council itself.
- **Rulebook on incompatible work.** Written under čl. 36 of the attorney law. It names judicial, prosecutorial, lawyer's and notary's work (čl. 2) and boards
  (čl. 3); any other work only if it could affect independence, harm reputation or is otherwise incompatible (čl. 4). Teaching, writing and
  similar work are free after a notice to the minister (čl. 5–7). It does not name election commissions, and not city attorneys.
- **Rulebook on legal aid.** No čl. 3 in the gazette. 1/25 added the veterans' categories to čl. 1.
- **Leads, not findings** (each disposed of in `documentation/leads/mh-1075-zzh-constitution-appointments.md`). Constitution čl. 10 against FBiH Constitution čl. I.6, and against čl. 6 of the attorney law (Croatian only). Constitution čl. 26
  g) (consent of the Federation's Parliament) against čl. 17 st. 3 (also the Parliamentary Assembly's). Čl. 21 (closed lists, one vote for
  a party) and 66a against the Izborni zakon; čl. 53 (dismissal by consensus of judges) against čl. 74. Appointments law čl. 18 against čl. 1 st. 2 of the FBiH law; čl. 5
  (party office) against the FBiH one. Rulebook čl. 4 (qualified) against čl. 36 of the law (every other job). Rulebook on legal aid čl. 4 (counsel decides on the
  request) and 7a st. (4) against the legal aid law čl. 7, 8, 8a.

## Zakon o inspekcijama (MH-992)

Acts: `canton-zapadnohercegovacki/zakon-o-inspekcijama-zupanije-zapadnohercegovacke`

- **Citing.** Čl. 17, 19 and 53 number only their second paragraph, and čl. 121 has an unnumbered first one: norms on the first sit
  on the article. Čl. 50 prints '(3)' twice and čl. 60 '(2)' twice: norms on the second sit on the article and say so.
- **Ended provision.** Čl. 40 (the inspectors' supplements of up to 30%) ended from 1. 6. 2026 (14/26 čl. 57 st. (1) g)); the text stays
  and its norms carry the condition.
- **Deleted article.** 12/25 čl. 16 deletes čl. 42 (dismissal).
- **Two rules on more than two misdemeanours.** Čl. 137 (4/09) lets the inspector ban work orally; čl. 141a (12/25) has the inspector ban it for 7,
  30 or 60 days. Čl. 179 fines 'prekršaj iz članka 137', which is a power of the inspector, not a duty of the supervised person.
- **References 12/25 left behind.** Čl. 177 st. (1) d) cites čl. 116 st. (1) for not naming a person to take part, a duty čl. 116 no
  longer sets; čl. 178 still fines the person so named.
- **Misprint read.** Čl. 177a st. (1) '20,000,00 KM' is read as 20.000,00 KM.
- **Not in the articles.** 12/25 čl. 62–66 (90 days for the rulebook of čl. 28, 60 days for the internal organisation, pending procedures
  under the old rules, consolidated text, entry into force) are in the notes of `meta.json`.
- **Searched in MH-1036** (BIH-1502 to 1513; `documentation/leads/mh-1036-zzh-inspections.md`, with the pairs dropped). Most are departures from the FBiH law
  73/14; whether its part VII binds cantonal inspectors (čl. 1 against čl. 2 tač. 1) is their common doubt.

## Elected officials' rights law and the 2026 budget execution law (MH-993)

Acts: `canton-zapadnohercegovacki/zakon-o-pravima-izabranih-duznosnika-nositelja-izvrsnih-funkcija-i-savjetnika-u-zupaniji-zapadnohercegovackoj`, `canton-zapadnohercegovacki/zakon-o-izvrsavanju-proracuna-zupanije-zapadnohercegovacke-za-2026-godinu`

- **Ended provisions.** 14/26 čl. 57 st. (1) c) ends, from 1. 6. 2026, the provisions of the rights law 'koje se odnose na plaće, naknade i druga
  materijalna prava', without listing articles. The corpus reads this as chapter II, čl. 4–23 (pay, compensation, the fixed payment,
  committee allowance, official journeys, meals, annual leave allowance, severance pay, representation, position supplement); the text stays and the norms
  carry the condition. Čl. 1–3b (scope, definitions, advisers) and 24–30 (service, employment rights, annual leave, final provisions) are read as
  staying; čl. 1 st. 1 still names pay. By 14/26 čl. 58 proceedings begun before 18. 6. 2026 end under the old rules.
- **Citing the rights law.** The law of 2007 numbers no paragraph: `st. P` is the P-th. In čl. 10 and 11, where 5/17 and 26/22 wrote one numbered
  paragraph, only that one has a `st.` form; norms on the others sit on the article.
- **References that miss as printed.** Rights law čl. 3b and čl. 23 st. 1 cite items '1.' and '2.' of čl. 3, lettered since 26/22. Budget law
  čl. 29 st. (9) exempts vocational and music schools from 'stavka (5) i (6)', which 14/26 renumbered (7) and (8). The norms say so.
- **The base of the salary.** Budget law čl. 29 st. (2) (14/26) sets for 2026 680,00 KM gross and the point 1,00 (1,10 for employees), the two
  figures čl. 5 of the budget users' pay law leaves to it. The Government still sets the meal allowance and the regres (st. (10)).
- **One fiscal year.** The budget execution law applies to 2026 only (čl. 65); a law for 2027 will replace the base.
- **Pending amendment (MH-1243).** On 23. 12. 2026 the Assembly adopted an amending law whose bill deletes čl. 50 (borrowing up to 2.000.000 KM in
  2026), in force the day after publication and applied to the fiscal year 2026. Its gazette text was not found on 2026-12-24, so čl. 50 and its
  norm stay as 14/26 left them. Before resting a finding on čl. 50, or on čl. 51 for borrowing in 2026 (BIH-1585), look for the published law.
- **Not in the articles**: 18/11 čl. 9 (ends the earlier rules on advisers), in `meta.json`.
- **Searched in MH-1037** (BIH-1535 to 1537; `documentation/leads/mh-1037-zzh-officials-budget.md`, with the pairs dropped).

## Zakon o proračunima (MH-1038)

Act: `canton-zapadnohercegovacki/zakon-o-proracunima-u-zupaniji-zapadnohercegovackoj`

- **References from the 2026 budget execution law hold.** Its references to čl. 35 (temporary financing), 36 (stop of expenses, 45 days), 57
  st. (1) (reallocation), 59 (reports on execution) and 100, 101 (fines) meet articles on those subjects in the text with 41/23, 12/25 and 8/26.
- **Čl. 24 has two st. (2) and two st. (3).** 41/23 inserted (2) to (4) without renumbering. `čl. 24 st. 2` and `st. 3` mean the inserted ones;
  norms on the first text's (2) and (3) sit on `čl. 24` and say so.
- **Definitions.** Čl. 2 (replaced by 41/23) runs a) to z) and aa) to ooo); an item with a label of two or three letters has no `tač.`
  form and sits on `čl. 2`, its label in `action`.
- **Rules that do not apply yet, or not to all.** Programme budgeting: from the budget cycle for 2028 (čl. 103a, 12/25). Multi-year capital
  investments: from the cycle for 2023 (čl. 103b). Neither to cities and municipalities. The norms carry both as conditions.
- **Time limits that no longer fit.** Čl. 30 st. (3): the draft and the programme go to the federal ministry by 1 June and 5 October, before
  the ends of the periods for making them in st. (1) d) and h) (15 June, 25 October).
- **References that miss as printed.** Čl. 22 st. (1) (čl. 20 st. (3) f)), čl. 36 st. (4) ('stavka (2)', means st. (1)), čl. 101 c) (no article; means
  čl. 55 st. (1)).
- **Priority over other laws.** Čl. 102 gives this law priority where another law differs.
- **Not in the articles**: 41/23 čl. 34, 35 (rulebook of čl. 24, the decree that applies until it is made), in `meta.json`.
- **Searched in MH-1069**: BIH-1580 to BIH-1588, `documentation/leads/mh-1069-zzh-budget.md`.

## Zakon o ustanovama (MH-1199)

Acts: `canton-zapadnohercegovacki/zakon-o-ustanovama`

- The ŽZH Zakon o ustanovama (MH-1199; 7/98 with 21/12 and 2/21 applied) is the subsidiary law of the canton's education and health laws; the RBiH decree (`notes/fbih.md`, MH-1185) is not.
  Conventions, words and numbers to čl. 68 as in the Posavina and Kanton 10 laws (`notes/canton-posavski.md`, MH-1190), so the three compare norm by norm; where they part:
  `documentation/leads/mh-1199-zzh-institutions.md`. The register is only the `court register (sudski registar)` since 2/21.
- **Recognised text.** The source has no picture of the page; `meta.json` lists every corrected word. Compare the gazette page before a finding rests on a single word (čl. 38 st. 1 above all).
- **Paragraphs** count by position; čl. 39 prints its numbers.

## Zakon o lokalnoj samoupravi (MH-1377)

Act: `canton-zapadnohercegovacki/zakon-o-lokalnoj-samoupravi-zupanije-zapadnohercegovacke`

- **Model.** Addressees and value keys of the FBiH law 49/06 (`notes/fbih.md`, MH-1354). Constitution here is the canton's (čl. 3). Čl. 7, 48 st. 4, 49 st. 2, 52, 57
  st. 2, 61 st. 7 name no legislature: `legislature (not named)`.
- **Citing.** Items č, ć, dž, đ, lj, nj, š have no `tač.` form: all of čl. 14 st. 1, and lj), nj) of čl. 19 st. 2, sit on the paragraph with `(item x)` in `action`; so do
  the numbered items of čl. 51 a), b). The first paragraph of čl. 16 has no number: cite `čl. 16`.
- **Amendments** are in `conditions`. 18/11: čl. 22 h) (council's consent deleted), 26 (old st. (3) deleted), 26a. 11/17: čl. 15 (wording), 16 st. 2, 17a, 19 b) (majority), 27 st. 3
  and old st. 4 (independent experts deleted).
- **Leads, not findings** (for MH-1380): čl. 26 st. 3 (90 days, the mayor proclaims) beside 26a st. 1, 7 (three months, 31 March); 90 days end on 31 March, in a leap year on 30 March.
  26a st. 3 (three-month average) against 49/06 čl. 18 st. 2 (last year's execution less capital investments); čl. 27 st. 2, 3 (cantonal ministry, three members) against
  49/06 čl. 19 st. 2, 3; čl. 26a st. 2 against čl. 35 st. 2 of the canton's budget law (the Government decides, for the canton's own budget).
- **Candidate search** done in MH-1380: `documentation/leads/mh-1380-local-self-government.md` says what became of each lead.

## Pravilnik o uredskom poslovanju (MH-1373)

Acts: `canton-zapadnohercegovacki/pravilnik-o-sadrzaju-i-nacinu-obavljanja-uredskog-poslovanja-u-zupaniji-zapadnohercegovackoj`

- **Citing.** The second '(3)' of čl. 39, the second '(5)' of čl. 51 and the unnumbered last paragraph of čl. 25 have no `st.` form: their norms sit on the article.
  In čl. 24 st. (1) the second item 'e)' (code 06) and the two-letter items (lj, nj, aa to aaa) are further norms on the paragraph, the code in `action` and `values`.
- **Forms** (MH-1739): `Obrazac broj 1` to `16`, 101 norms; the marks against čl. 98 st. 1 and the drawn orientation: `documentation/leads/mh-1739-forms-of-the-office-work-rulebooks.md`.
- **Leads, not findings**, inside the act: čl. 38 st. 1 (the responsible employee opens items addressed to the body) against čl. 39 st. 1 (the head opens the unopened
  mail); čl. 98 st. 1 d) and e) give form 15 two formats, and form 16 none; čl. 25 st. 2 gives '04-1 Državljanstvo' as an example, while čl. 24 st. 1 lists
  citizenship under 13; čl. 53 st. 3 has no cover colour for secret cases, st. 6 one per level.
- **Leads against the FBiH rulebook 96/19** (both cover the canton's bodies; searched in MH-1385: BIH-1910 to 1935, `documentation/leads/mh-1385-office-work-rulebooks.md`): the codes (BIH-1455); the seal must not touch the signatory's function
  (FBiH čl. 51 st. 7) or must partly cover it unless special regulations say otherwise (čl. 65 st. 2); wrongly delivered mail goes to its addressee (FBiH čl. 26
  st. 3) or back to the sender (čl. 43); the envelope is attached when it matters (FBiH čl. 25 st. 4) or always (čl. 41 st. 2); a submission for which the body is not
  competent must be received on a repeated request (FBiH čl. 12 st. 2), on which čl. 30 st. 3 is silent; the red cover (FBiH čl. 40 st. 3 e) or a colour per level
  (čl. 53 st. 6); the basic number of a case changes 'po pravilu' not (FBiH čl. 36 st. 4) or not at all (čl. 13 st. 4); a commission closes the Book of the facsimile
  after the mandate (FBiH čl. 60 st. 2) or the head before it ends (čl. 73 st. 2); form numbers and formats.

## Zakon o upravnim pristojbama (MH-1395)

Acts: `canton-zapadnohercegovacki/zakon-o-upravnim-pristojbama-s-tarifom-upravnih-pristojbi-zupanije-zapadnohercegovacke`

- **A submission handed in without the fee**: čl. 15. **St. (1): it is not received directly from the party** until the party files one with a sufficient fee. St. (2): one that comes by post is
  received, with a written reminder to pay in five days. St. (3): what is then paid counts as paid from the start. St. (4): the proceeding may start, but the decision is not served before payment (fine
  for the responsible person, čl. 20 st. 2). So the refusal in the office work rulebook 1/21 čl. 29 st. 1 rests on the cantonal law (BIH-1916).
- **Against the FBiH Zakon o upravnom postupku**: čl. 65 st. 1 has the body receive the submission, čl. 67 has defects put right. Its čl. 2 lets only a special *federal* law depart from it. Čl. 5 st. (2) of the fee
  law (23/25) applies chapter IV of that law to the moment of receipt, unless the fee law or a bylaw says otherwise.
- **Reach**: cantonal bodies and legal persons with powers under a cantonal law (čl. 1). Cities and municipalities charge under their own rules (čl. 8), so čl. 15 does not reach them, though the rulebook does.
- **Searched in MH-1413** (`documentation/leads/mh-1413-administrative-fees.md`): čl. 15 st. (4) is BIH-2314, čl. 9 st. (2) is BIH-2315. The leads below were dropped there.
- **Leads, not findings**: čl. 20 st. (1) b) cites čl. 12 st. (4), which since 23/25 is on electronic payment (the duty is in st. (5)); čl. 17 st. (4) has refunds of fees from local units decided by the body
  that transferred the powers, though čl. 8 leaves those fees to the units.

## Zakon o oružju i streljivu (MH-1666)

Acts: `canton-zapadnohercegovacki/zakon-o-oruzju-i-streljivu`

562 norms for all 97 articles (5/17 with 16/18, 9/19, 2/21), every paragraph and list item linked, no review record. Conventions: `corpus/conventions/weapons.md`.

- **Citing.** The two-letter items have no `tač.` form in norms: aa) to rr) of čl. 5 are `#cl-5.2` to `.19`, lj) and nj) of čl. 82 st. 1 are `#cl-82-1.2` and `.3`, the item named in `action`. The unnumbered first paragraph of čl. 23 is `#cl-23`.
- **Čl. 13 has no numbered paragraph**, though the act cites 'članak 13. stavak (1)': `refs` name `čl. 13 tač. a` to `c`.
- **'Ovog Zakona' in čl. 35 st. (2) and 88 st. (5)** is the wording of 16/18 and 2/21 (in force 13. 9. 2018 and 20. 2. 2021): the year may run from there. The five years of čl. 88 st. (1), 89 and 90 run from 18. 4. 2017.
- **Leads** for MH-1668: `documentation/leads/mh-1648-weapons-public-order-zp-zzh.md`, "Noticed while extracting the ŽZH norms".

## Salary base decisions and the police pay decree (MH-1862)

Acts: `canton-zapadnohercegovacki/odluka-o-utvrdjivanju-osnovice-za-izracun-bruto-place-9-23`, `canton-zapadnohercegovacki/odluka-o-utvrdjivanju-osnovice-za-izracun-bruto-place-20-24`, `canton-zapadnohercegovacki/odluka-o-utvrdjivanju-osnovice-za-izracun-bruto-place-11-25`, `canton-zapadnohercegovacki/uredba-o-placama-i-drugim-oblicima-naknada-policijskih-sluzbenika-zupanije-zapadnohercegovacke`

- **One title, three acts**: the gazette number of the first publication ends the title and the slug. Together they cover 1. 2. 2023 to 31. 5. 2026 without a break.
- **Item e) is the police**, though it says 'ostali uposlenici'; the bases are **gross**, the federal one is net. The norms give the last amount of an item; earlier ones are in `conditions` and `meta.json`.
- **The decree's coefficients are its own** (policajac 3,8, generalni inspektor 10,0): compare base times coefficient, after contributions and tax.
- **All four have ended for the police** on 1. 6. 2026. A finding on them is about pay of earlier months.
- **Leads**: `documentation/leads/mh-1862-zzh-police-pay-base.md`.

## Police collective agreement (MH-1871)

Acts: `canton-zapadnohercegovacki/kolektivni-ugovor-za-djelatnike-u-ministarstvu-unutarnjih-poslova-zupanije-zapadnohercegovacke`

- **Who**: 'djelatnik' is every employee of the ministry: police officers, civil servants and employees (čl. 1). The police laws reach the first only.
- **Until when**: 24 months from 11. 9. 2024 and at most 90 days more, so to about 10. 12. 2026. Look for an extension or a new agreement before citing it for a later day.
- **Two norms for one paragraph** with two rules (`#cl-35-4` and `.2`: overtime to 16 hours, and above).
- **Leads**: `documentation/leads/mh-1871-zzh-police-agreement.md`.

## Zakon o radu (MH-1884)

Act: `canton-zapadnohercegovacki/zakon-o-radu`

- **A canton's own labour law**, close to the federal one (26/16) and to that of Kanton 10. The canton's police officials law (čl. 97), civil servants law (čl. 54) and employees law (čl. 2) apply it, or 'županijski propisi o radu', where they have no rule.
- **Deleted by 23/25**: čl. 122–135 (representativeness) and 148–153 (peaceful settlement). Čl. 170 still ends them when special laws are adopted, čl. 173 still cites čl. 128 and 129, čl. 154 the conciliation 'of this law': the norms say so.
- **Inserted**: čl. 20a (public sector admission by a decree of the Government), 137a (who concludes agreements), 162a (students' occasional work); 23/25 gives the decree of čl. 20a 90 days in its own čl. 14, not in the law.
- **Wrong references, kept as printed**: čl. 155 st. 1 and 3 cite čl. 156 st. 2 (the economic and social council) for the lawful organising of a strike, which is in čl. 154 st. 2; čl. 167 st. 1 item 52 cites čl. 78 st. (4), the rule is in st. (3).
- **Differs from the federal law** (searched in MH-1896, `documentation/leads/mh-1896-zzh-labour-law.md`: BIH-3291 to 3298): up to 45 days between contracts are no interruption (čl. 23 g; 60 there); the lowest hourly wage is set by the canton's Government (čl. 78 st. 1; there the lowest salary, by the Federation's). Breaks, daily rest, leave, notice and severance (čl. 44–53, 105, 111) have the same measures.
- **The law's čl. 19 st. 3** (the most favourable right applies) speaks of 'ovim Zakonom', so it does not settle a clash of an agreement with another law. It dates from 23/25 (29. 10. 2025). The text of 11/17 said the opposite: a right that the law, a federal law or an agreement regulates differently is governed by 'odredbe ovog zakona', and an agreement applies only to what the law leaves open. Look at the date of the facts before citing čl. 19.
- **Comparison with the interior ministry's agreement**: `documentation/leads/mh-1884-zzh-labour-law-police-agreement.md`.

## Zakon o arhivskoj djelatnosti (MH-2140)

Act: `canton-zapadnohercegovacki/zakon-o-arhivskoj-djelatnosti` (14/26, as published; 239 norms)

- Close to the Kanton Sarajevo law 50/16: addressees, actions and value keys (`period_years_min`, `period_years_from_birth_min`, `period_years_max`) follow its norms. `Cantonal Archive (Županijski arhiv; Arhiv)` stands for 'Arhiv',
  `competent archive (nadležni arhiv)` and `archives (arhivi)` where the text prints those words; whether 'nadležni arhiv' is always the Arhiv is not said.
- **Čl. 2 a)**: the sub-items 1) to 4) have no `tač.` form; one norm names them all.
- **References and words that do not fit**, each in the norm's `conditions`: čl. 14 st. 2 ('arhivske građe' for registry material), čl. 22 st. 6 (cites st. 1, which sets no period), čl. 39 st. 2 (čl. 37 has no st. 1),
  čl. 44 st. 1 g) (cites čl. 10 for duties of čl. 15), čl. 44 st. 1 i) (cites čl. 12, which binds another body), čl. 45 st. 1 d) (cites only čl. 33 st. 2).
- **Fines** (čl. 44 to 46): one norm per item; st. 2 and 3 are one norm each on 'an offence of st. 1'.
