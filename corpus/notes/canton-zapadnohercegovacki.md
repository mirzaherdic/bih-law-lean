# Notes on single acts: Zapadnohercegovački kanton

Notes on single acts (or a few acts) of this legal order. The general rules are in `corpus/README.md`; the conventions
for kinds of act in `corpus/conventions/` (health care laws: `corpus/conventions/health.md`; internal affairs laws: `corpus/conventions/internal-affairs.md`, MH-215). Each section names its
acts' directories under `corpus/`.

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

The ŽZH Zakon o unutarnjim poslovima (MH-215; 12/03 with 1/04, 16/08, 14/16, 15/21, `canton-zapadnohercegovacki/zakon-o-unutarnjim-poslovima`) is the law as published with its amending acts applied; 16/08 deleted chapters IV, V and VII to X (56 articles) and renumbered the rest, so its čl. 21–29 are the 2003 čl. 24–32, čl. 36–42 the 2003 čl. 86–93 (89 deleted), and čl. 30–35 are new. Some cross-references were not updated: čl. 25 st. 4 cites 'članka 27. stavak 2. i 3.' (the candidate conditions, now čl. 24), čl. 15 cites 'članka 2. stavka 1. točaka 1 do 7' where čl. 2 is one paragraph of eight indents, and čl. 29 st. 5 cites 'stavka 3.' for the explanation in st. 4; the norms read them as meant and say so. The 2003 text layer draws ž and Ž with one code: each case was set by the word and checked on the scan (the act's `meta.json` notes). The ŽZH Zakon o policijskim službenicima (8/07 … 2/25, `canton-zapadnohercegovacki/zakon-o-policijskim-sluzbenicima-zupanije-zapadnohercegovacke`) prints its paragraphs '1)', '2)', the ones the amending laws wrote '(1)', '(2)'; where an article mixes the two (čl. 51, 59, 70, 76), coverage reads the '1)' paragraphs as `¶` units and they are cited on the article with a quote. Its 27/23 provisions (čl. 122 st. 1 tač. c, čl. 124 st. 2 tač. d and e, st. 5, čl. 125 st. 3) are the Government's bill as adopted, not the gazette text, and their norms say so. Cross-references read as meant: čl. 76 st. 5 'Iznimno od stavka 3.' (after 21/21 the rule it qualifies is st. 4), čl. 72 st. 1 'članka 71. stavka 3.' (the loss of rank is in st. 2), čl. 136 st. 1 tač. c 'članak 134' (meant: čl. 135), čl. 133 'članak 75. stavak 6.' (čl. 75 has four paragraphs; lint LINT-00116). The Zakon o plaćama i naknadama policijskih službenika ŽZH (June 2026, not ingested) repeals from 12. 12. 2026 the provisions on pay 'ako su drugačije uređene ovim Zakonom'; the text and norms of čl. 84–94 and the other pay provisions are kept as they stand.
