# Notes on single acts: Federation of BiH: taxes, contributions, revenue, budget, debt, accounting, banking

Part of `corpus/notes/fbih.md`, which names the other parts; moved here word for word.

## Zakon o računovodstvu i reviziji u FBiH (MH-615)

Acts: `fbih/zakon-o-racunovodstvu-i-reviziji-u-federaciji-bosne-i-hercegovine`

- The FBiH Zakon o računovodstvu i reviziji u FBiH (MH-615, 15/21) uses these addressees where they fit: `this Law`,
  `legal person (pravno lice)` (a group the article singles out follows: `legal person (micro; mikro pravno lice)`, `legal person
  (subject of public interest; subjekt od javnog interesa)`, `legal person (parent; matično pravno lice)`, `legal person (in
  bankruptcy or liquidation)`, `legal person (audited; pravno lice kod kojeg se obavlja revizija)`), `entrepreneur (poduzetnik)`,
  `responsible person (odgovorno lice u pravnom licu)`, `qualified person (kvalificirano lice)`, `authorised valuer (ovlašteni
  procjenitelj)`, `inventory commission (komisija za popis)`, `audit firm (društvo za reviziju)` (`… or any member of its network
  (član mreže)` in čl. 71), `founder of an audit firm (osnivač)`, `certified auditor (ovlašteni revizor)`, `licensed auditor
  (licencirani ovlašteni revizor)`, `audit committee (odbor za reviziju)`, `internal auditor (interni revizor)`, `Ministry
  (Federalno ministarstvo finansija)`, `minister (federalni ministar finansija)`, `Audit Chamber (Revizorska komora)` (its organ
  after a semicolon: `Audit Chamber (Assembly; Skupština Komore)`, `(Management Council; Upravno vijeće)`, `(Supervision
  Commission; Komisija za nadzor)`), `Public Oversight Board (Odbor za javni nadzor)`, `member of the Public Oversight Board`,
  `Accounting Council (Savjet za računovodstvo)`, `Commission for Accounting and Auditing of BiH (Komisija za računovodstvo i
  reviziju BiH)` ('Komisija', čl. 2 tač. i), `FIA (Finansijsko-informatička agencija)`, `tax authority (Porezna uprava FBiH)`,
  `professional body (profesionalno tijelo)`, `Government of the FBiH`, `natural person (fizičko lice)`, `any person`. Passive
  provisions name the body that acts, with a condition saying the text names none. Lettered items printed '(a)' (čl. 71 st. 1)
  have the `tač.` form; sub-items printed '1)' under a lettered item (čl. 24 st. 1 tač. c, čl. 71 st. 1 tač. a, g, k, čl. 74 tač.
  c) are further norms on that item, named in `action`. Čl. 127 prints its third paragraph '(2)' again (`coverage.py` key `čl. 127
  ¶3`): its norm sits on `čl. 127` with a quote from that paragraph and the condition "the third paragraph, printed '(2)' again".
  Penal provisions (čl. 127–132): one norm per listed conduct with the paragraph's fine range; the responsible person's range is
  a further norm. References the text misprints (čl. 8 st. 4 'stava (2)', čl. 41 st. 5 'stava (1)', čl. 101 st. 2 'čl. 90. i
  98.', čl. 125 and 134 'člana 2. stav (1) tačka …' in an article of one paragraph, čl. 131 tač. a 'ovog člana') are quoted as
  printed with a "reference as printed" condition. Further value keys: `count_per_year`, `count_per_year_min`,
  `audited_entities_count_min` / `audited_entities_count_max` (čl. 58 st. 5), `terms_count_max`, `period_months_min`,
  `deadline_months_max`.

## Zakon o porezu na dohodak: čl. 27 st. 7 after 7/13 (MH-664)

Acts: `fbih/zakon-o-porezu-na-dohodak`

- Čl. 27 st. 7 ("Obustavljeni, odnosno odbijeni i uplaćeni porez iz stava (5) ovog člana smatra se konačno utvrđenim
  porezom …") is printed as 7/13 left it, and the reference is most probably one 7/13 forgot to renumber. Read on the
  Government's register copies of 10/08 (`/bosanski/zakoni/2008/zakoni/4bos.htm`) and 7/13 (`/bosanski/zakoni/2013/zakoni/2.html`), and in the Croatian editions on pufbih.ba (`788f3-10_08-bs.pdf`, which
  holds the Croatian text despite its name, and `528e6-zakon_7_13-hr_.pdf`), which agree:
  in 10/08, st. 5 is the short-work rule (work of at most 10 days or 80 hours in a month, at most 250,00 KM, taxed at
  10% "bez primjene ličnih odbitaka") and st. 6 makes "porez iz stava (5)" final, letting the taxpayer who "želi da ostvari
  pravo na lični odbitak" enter that income in the annual return. 7/13 čl. 9 inserts a new st. 5 (employees resident
  under čl. 2 st. 4, from the RS or Brčko, working for an employer seated in the Federation; base reduced by the personal
  deductions of čl. 24 st. 1 and 2) and says only "Dosadašnji st. (5) do (9) postaju st. (6) do (10)"; it changes no
  reference. So the finality rule now names the new st. 5, whose base already carries the personal deductions, while
  its second sentence fits the short-work tax, now st. 6. The same renumbering left čl. 36 st. 5 citing "član 27. stav (6)"
  (in 10/08 the finality paragraph, now the short-work rule) and moved the ranges of čl. 27 st. 8 to 10 ("st. od (1) do
  (6)", "(1) do (5)"). The Pravilnik 48/21 reads the new numbering: čl. 73 st. 1 tač. b takes st. 6 as the short-work
  rule, čl. 8 st. 2 cites st. (7) as a final tax.
- **Not recorded as a defect or a lint entry** (decided MH-664, agreeing with Lexifina's second check that withdrew
  FCES-BA-1): the target exists, so it is no `broken_internal_ref`; as printed, st. 7 is a rule that can apply and be
  complied with (final tax on the st. 5 withholding, with a filing option), so it is none of the kinds of
  `docs/method/defects.md`, which has no catch-all; and it makes no two norms collide: a short-work earner with one
  employer and no other income is relieved of the annual return by čl. 36 st. 4, and one who also earns pay elsewhere
  must file under čl. 36 st. 3, on either reading. Only where short-work income meets other income taxed finally (čl.
  32, 33) does the outcome turn on whether the short-work tax is final (čl. 36 st. 5's list naming st. 6, or st. 7 naming
  st. 5), and that is the scope of one exception, čl. 36 st. 5, read one way or the other: a question of interpretation. An extraction of čl. 27 and čl. 36 encodes the text as printed (st. 7's
  `refs` is "čl. 27 st. 5"); a candidate that rests on either reading says so, with this note, in `explanation`.

## Zakon o doprinosima (MH-665)

Acts: `fbih/zakon-o-doprinosima`

- The FBiH Zakon o doprinosima (MH-665; 35/98 … 33/25) is the Tax Administration's consolidation corrected to the official
  texts; `meta.json` notes list the 21 corrections and the readings (17/06's 'radnik' in čl. 6, 14/08 čl. 21 applied to both
  'stupanja na snagu', quoted punctuation kept). Paragraphs are unnumbered and cited by position; čl. 4 st. 1 has sub-items
  '1.1.', '1.2.' under tač. 1, čl. 10 st. 1 indents under tač. 1 and 2 and lettered sub-items under tač. 3. Čl. 3 is
  '(brisano)' (99/19). As printed: čl. 10 tač. 4 and čl. 20 st. 3 cite čl. 7 st. 4, gone since 33/25 renumbered čl. 7
  (LINT-00086, LINT-00091); čl. 9 st. 3 'stavom 1.' was written for today's st. 2; čl. 11b and 14c cite 'člana 1. stav 1.
  tač. b) i c)', and čl. 1 lists no points (LINT-00087 to 00090).
- Norms (MH-674, 127): čl. 10 sets maximum rates ('Najviše stope'), recorded as `rate_percent_max`, one norm per rate
  (the additional contribution of tač. 3 with `months_effective` / `months_credited`); čl. 10a and 10b set the rates
  themselves (`rate_percent`). The bases of čl. 6 tač. 10, čl. 8 st. 2 and čl. 20a are the average salary of čl. 6a st. 2
  times a `coefficient`. Items printed '1.', indents and the rates of čl. 10 are further norms on their paragraph
  (`#cl-6.2` …, `#cl-10.10` for tač. 4), the action naming the item; čl. 8 st. 2 and čl. 11 st. 1 have `tač.` norms.
  Floors of the base (čl. 7) are prohibitions on the employer, as čl. 15 tač. 2 fines calculating contrary to čl. 7.
  The references named above stay in `refs` as printed (`čl. 7 st. 4`, `čl. 9 st. 1`, `čl. 1 st. 1 tač. b`, `čl. 11
  tač. b`), the action saying '(as printed)'.

## Zakon o porezu na dohodak and Zakon o Poreznoj upravi FBiH: norms (MH-680)

Acts: `fbih/zakon-o-porezu-na-dohodak`, `fbih/zakon-o-poreznoj-upravi-federacije-bosne-i-hercegovine`

- Zakon o porezu na dohodak (MH-680, 341 norms): the tax addressees of `corpus/conventions/tax.md`, with `taxpayer (porezni
  obveznik)`, `taxpayer (resident; rezident)` / `(non-resident; nerezident)` / `(employee; zaposlenik)` where the article
  singles them out, `withholding agent (isplatilac prihoda)`, `employer (poslodavac)`, `organiser of prize games or of games of
  chance (organizator nagradnih igara, priređivač igara na sreću)`, `holder of a joint activity (nosilac zajedničke
  djelatnosti)`, `ministry of finance of the canton (ministarstvo finansija kantona)`. The exempt receipts and non-income items
  (čl. 3, 5, 6, 10 st. 4) are `definition` norms, one per item. Further value keys: `coefficient` (the personal deductions of
  čl. 24 st. 2; čl. 49's 1.52555, the consolidation's formula, unchecked), `fraction` ('1/12'), `deadline_day_of_month`,
  `deadline_date`, `days_max` / `hours_max` (čl. 27 st. 6), `disability_percent_above`, `cutoff_date`; `count_max` in čl. 6
  tač. 8 and 9 counts average monthly salaries. As printed, each with a condition saying so: čl. 27 st. 7 (`refs` "čl. 27
  st. 5") and čl. 36 st. 5 ("član 27. stav (6)"), as the MH-664 note above reads them, and the ranges of čl. 27 st. 8 to 10;
  čl. 24 st. 9 'Lični odbitak iz st. (8) i/ili (9)' cites itself (the increases are st. 7 and 8, so most probably written
  before 7/13 or 9/10 renumbered); čl. 34 st. 3 'do 15. odnosno posljednjeg dana u mjesecu' does not say which day applies to
  whom; čl. 45 cites čl. 80 to 94 of the Zakon o Poreznoj upravi, whose čl. 90 to 93 44/22 deleted. Čl. 32 st. 4's second
  line, printed without a number, sits on st. 4 with a condition.
- Zakon o Poreznoj upravi FBiH (MH-680, 506 norms): paragraphs are unnumbered and cited by position (`st. P` is the P-th
  entry); čl. 3 keys its definitions '(P)' as `st. P`, and its four unnumbered paragraphs (`¶1`, `¶6`, `¶9`, `¶15`) are norms
  on `čl. 3`. Indents and the '•' list of čl. 3 st. 1 have no `tač.` form: one norm per indent on the paragraph, the action
  naming it (čl. 7 st. 1: 30 norms). Addressees: `tax authority (Porezna uprava FBiH)` (`… and its employees` in čl. 7; `porezni
  organ(i)` as printed), `competent tax office (nadležni porezni ured)`, `head of the competent tax office (rukovodilac
  nadležnog poreznog ureda)`, `central office of the Tax Administration (Središnji ured Porezne uprave)`, `director (direktor
  Porezne uprave)`, `tax inspector`, `authorised tax officer (ovlašteni porezni radnik)`, `official`, `bank (OOPP, organizacija
  ovlaštena za vršenje platnog prometa)`, `Ministry (Federalno ministarstvo finansija)`, `first-instance authority`, `legal
  person (pravno lice)`, `natural person (fizičko lice)`, `responsible person (odgovorno lice u pravnom licu)` (the penal
  provisions, one norm per conduct and range), `third party (treća strana)`. Bylaws 'utvrdit će se podzakonskim aktima' with
  no body named go to the Ministry (čl. 95 st. 1, in `refs`), with a condition saying the text names none. Working-day
  deadlines ('radnih dana') are `deadline_days` / `deadline_days_min` / `deadline_days_max`, the action saying 'working days';
  further keys `fine_percent`, `threshold_percent` (čl. 85), `document_age_days_max`, `retention_years_min`. References as
  printed, each with a note in `action` or `conditions`: čl. 46 st. 3 'stavu 3.' (its own paragraph; delivery is st. 2); čl.
  54 st. 3 'stava 4. član 43.' (the exempt property is čl. 43 st. 5); čl. 54 st. 13 'roka od deset (10) dana iz stava 8.'
  (st. 8 sets fifteen days); čl. 72 'prema stavu 1.' in an article of one paragraph; čl. 52 st. 3 'drugačije propisano stavom
  4.' (st. 4 sets no other deadline); 'član 3. (stav 1.) tačka (12)' (čl. 43 st. 3, 46 st. 2, 47 st. 3) is `čl. 3 st. 12`.
  Čl. 47 st. 2 ('Postoje:' with '1)', '2.', '3)') is three norms on the paragraph. These are leads for the act's candidate
  search, not lint entries or findings.
- Searched in MH-683 (`documentation/screening/mh-683.json`): none of these references is a defect kind or makes two norms
  collide (each read there). Candidates from the search: BIH-0596 (ZPU čl. 39 st. 4 with st. 2 against čl. 63 st. 2, both 7/13),
  BIH-0597 and BIH-0598 (ZPU čl. 55 st. 2 and čl. 96 st. 2, written by 40/10 with 60 days from the act's entry into force).
  ZPD čl. 51a–51c were inserted by 9/10 (register page 2010/zakoni/17bos.htm), 51b deleted by 44/11.
- Finite-case schedules (MH-685, `documentation/screening/mh-685.json`): ZPD čl. 36 st. 3–5 (`fbih-zpd-36-4`, `fbih-zpd-36-5`),
  čl. 37 (`fbih-zpd-37-1`, `fbih-zpd-37-2`), ZPU čl. 17 (`fbih-zpu-17`). Readings taken there: čl. 37 st. 7 governs the annual
  tax on income of several sources, st. 1–6 the tax withheld or paid in advance per kind (so they never govern one tax
  together); čl. 36 st. 3's branch on the Tax Administration's request for more tax on salary is an exception to st. 4 and 5.
  Candidate BIH-0599 (čl. 37 st. 1 against st. 2: a čl. 2 st. 3 resident who is also a foreign national or a čl. 2 st. 4
  resident). Where čl. 37 st. 1 or 7 names a residence outside the Federation, the public-revenue account rules decide
  whether payment is possible; not in corpus/, left to MH-688.

## Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda (MH-688)

Acts: `fbih/pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-prihoda-u-federaciji-bosne-i-hercegovine`

- No articles: chapters ('3. PRIHODI OD DIREKTNIH POREZA'), sections ('3.3. Porez na dohodak') and points ('3.3.10.'), cited
  as points ('tačke 3.3.2. ovog pravilnika'). Entries: `čl. N` for a chapter without sections (1, 10, 11, 13), `čl. N.M` for
  each section of the others; paragraphs are the points by position, so `čl. 3.3 st. 10` is tačka 3.3.10 and a norm or a
  finding cites it so; deeper points (10.4.1, 11.2.1) are lines of the point above. In `čl. 12.2` and `čl. 12.3` the table
  printed before the first point is the first paragraph. Tables of kinds of revenue are one norm per row (`čl. 3.3 st. 2`,
  `revenue_code`); the payment order (tač. 10.2) is one norm on the paragraph with further norms for the fields read
  (6, 9, 14). Account numbers (12.1) are as consolidated and not quoted.
- Extracted in MH-688: tač. 1, 3.3, 6.1.6, 10, 12.1.2, 12.2, 13; the rest in MH-691 (next bullet). Read with the Zakon o
  porezu na dohodak čl. 37 (`documentation/screening/mh-688.json`): income tax goes to the cantonal budget account with the
  code of the municipality of domicile or residence, and for persons domiciled outside the Federation with the payer's
  municipality code (tač. 3.3.10); the codes (12.2) are the 79 municipalities of the Federation. Candidates BIH-0608,
  BIH-0609 (čl. 37 st. 1, 7) and BIH-0610 (tač. 10.4.5, inserted by 36/24, counts six months from 'ovog pravilnika').
- Extracted in MH-691 (the rest; `norms_partial` removed): 628 norms. Each row of a table of kinds is a norm
  (`revenue_code`, `count` = the row number printed, so `čl. 7.2 st. 2` has rows 3 and 4); each point that says where a
  kind is paid or who distributes it is a norm with the payer (`any person paying the revenue (uplatilac)`, passive
  'uplaćuju se') or the distributor (`cantonal treasury (kantonalni trezor)`, `bank`) as addressee and the shares as
  `percent_*` values; a table of cantonal laws is one norm on its paragraph naming each canton's law; an account table
  (tables in 2.1, 2.2, 5.5, 5.9 and every table of 12.1) and the organisational codes (12.3) are one norm per table,
  numbers not quoted, with a `covered` record for the rows. Where the text layer prints a table away from its point
  (5.5.3, 5.5.4.3, 5.5.6 after 5.5.7; 5.5.7's after 5.6.1; 12.1.3 rows 68-80 inside 12.1.4), the norms on both
  paragraphs say so (meta.json notes). Leads for the candidate search (MH-692), each stated in the norm's
  `conditions`, not checked against the gazette: tač. 3.1.5 gives insurance (65.1) the code 711912 of microcredit
  organisations, and no activity 711913; tač. 5.13.7 cites 'tačke 5.4.1. rbr. 7.' for the bilateral transport permits
  of 5.13.1 rbr. 7; tač. 5.8.6 splits the state forest charge 1% + 1% + 5%; tač. 4.4.5.1, 6.1.7, 6.1.8 and 6.3.5 give
  seven-digit budget organisations (1701001, 5102001) where 12.3 prints eight-digit codes (17010001, 51020001; 11.12 and
  11.13 use 16030001, as 12.3); tač. 5.2.3 and 5.6.4 distribute to the Agencija za vodno područje Jadranskog mora, for
  which 12.1.11 prints no account; tač. 5.9.7 names no account for 5.9.1 rbr. 8; no point says where 5.3.2, 5.14.1 rbr.
  1 and 4, 8.1.1 rbr. 6 and 7 or the kinds of 9.2-9.10 are paid; tač. 2.3.5 cites the Zakon o pripadnosti javnih
  prihoda by 26/96 … 37/03, tač. 2.1.3 and 3.1.5 by 22/06 … 94/15; tač. 9.1.4 sends rbr. 10 (deposit interest) to the
  Zakon o investiranju javnih sredstava; tač. 8.1.6 asks for the court's municipality code for 8.1.4-8.1.5.

## Zakon o pripadnosti javnih prihoda u FBiH (MH-695)

Acts: `fbih/zakon-o-pripadnosti-javnih-prihoda-u-federaciji-bosne-i-hercegovine`

- 22/06 with 22/09, 35/14, 94/15 and 17/22 applied (`meta.json` notes). 43/08 replaced čl. 6 for 2008 only (its čl. 3: 'do
  31.12.2008.') and is not applied: 35/14 čl. 3 ('u tački d) riječi: "Direkcija za ceste"') and 94/15 čl. 1 ('tačka b) …
  finansiranje funkcija kantona 51,23%', e) 'Iza tačke d)') amend the 22/06 items, which 43/08 does not have. So čl. 6 gives
  36,2 / 51,23 / 8,42 / 3,9 / 0,25%, as the payment rulebook's tač. 2.1.3. The Tax Administration's consolidation prints 43/08's
  čl. 6 with 94/15 put into it (101,78%); do not quote it. A Government decision on distributing 43/08's 3,05% (16/09) is in the
  act lists and was not read.
- Paragraphs are unnumbered and cited by position (the amending acts do so); lists 'a)', '1.' (čl. 11, 15), 'a.' (čl. 12 st. 4)
  and dashes stay in their paragraph. Titles printed under the article heading without parentheses are `heading`. Čl. 12a
  (35/14) keeps its formula and legend as lines of st. 1.
- Norms (MH-695, 125): the belonging of revenues ('pripadaju') and the shares are `definition` norms with addressee `any person`
  and `percent`, `percent_max` (čl. 10 tač. b), `percent_min` (čl. 13 st. 1 tač. a); coefficients `coefficient`; the bylaw duties
  (čl. 7, 12a st. 2, 14 st. 2-3, 19 st. 2, 20, 22) are on `Ministry (Federalno ministarstvo finansija)` or the federal minister.
  Items printed '1.', 'a.' and dashes are further norms on their paragraph, the action naming the item.
- Leads read in MH-695 (`documentation/screening/mh-695.json`): Kanton Sarajevo's income tax (čl. 10 tač. b 'najviše 65,54%',
  čl. 24 st. 4 '1,79%': 32,67% with no recipient; BIH-0616); čl. 22, rewritten by 35/14 with 'u roku tri mjeseca od dana
  stupanja na snagu ovog zakona' (BIH-0618); čl. 4 tač. b 'kojima je to jedina djelatnost' against the rulebook's tač. 3.1.5
  (BIH-0617); čl. 17 cites 'člana 14. tačka 17.' for the commodity reserves of čl. 15 st. 1 item 17 (čl. 14 has no points; the
  linter counts it unresolved); čl. 12 st. 4 and čl. 24 st. 2 print nested bands ('manje od 20%' … 'manje od 80%'), read as the
  band of the lowest bound reached; čl. 26 applies the act from January 2006, before its publication.

## Zakon o igrama na sreću (MH-703)

Acts: `fbih/zakon-o-igrama-na-srecu`

- 48/15 from the Government's register with the correction 60/15 applied (`meta.json` notes). 60/15 fixes the cross-references
  the renumbering before publication left (the fees 'iz člana 92.' are čl. 91, '(čl. 110. do 120.)' are čl. 109 to 119); it is
  applied as the numbers and words it names, the text's punctuation kept where its quotes differ. No amending act to 2026.
- Paragraphs are unnumbered and cited by position; the register's paragraphs give the correction's numbering ('čl. 89 stav 3.
  tačka 3)', 'čl. 116 u stavu 4. u tački 10)'). Čl. 76 has one paragraph, yet the act cites 'člana 76. stav 1. tačka 2.': norms
  cite it `čl. 76 tač. 2` and keep `čl. 76 st. 1 tač. 2` in `refs` as printed. Čl. 78 st. 4 is st. 5's opening words printed a
  second time (a `no_norm` record). Titles stand over groups of articles ('Srećka' over čl. 41).
- Norms (MH-703, 728): addressees `Lutrija BiH`, `organiser` (priređivač: the companies of čl. 54 st. 1 tač. 2, 76 tač. 2, 94 st. 1
  tač. 2, 109 st. 2), `sports clubs and associations` (tombola-bingo, čl. 48-52), `Ministry`, `minister`, `government`, `tax
  authority`, the organs of Lutrija BiH; every list item has its own norm; fines `fine_min_km`, `fine_max_km`; added value keys
  `area_m2_min`, `distance_m_min`, `hotel_stars_min`, `hour_from`, `hour_to`, `day_of_month`, `period_months_min/max`.
- Who may organise (BIH-0617): Lutrija BiH (čl. 8 st. 2, 19; its 'ostale prateće djelatnosti' by the Supervisory Board's
  decision, čl. 19 st. 4) and companies seated in the Federation entered in the court register for the activity (čl. 54, 76,
  94; internet betting only for holders of a betting approval, čl. 109 st. 2). No provision makes it their only activity; a casino
  has a catering part (čl. 59 st. 3) and may be in a hotel (čl. 59 st. 4). The only activity denied to organisers is the technical
  inspection of slot machines (čl. 100 st. 4).
- Read as printed, noted by the extraction: čl. 57 st. 4 'iz stava 2.' for the kinds of games of st. 1; čl. 74 st. 4 'iz stava
  4.' for the base of st. 5; čl. 40 st. 3 'štamparije iz stava 1.' (st. 2); čl. 119 st. 3 'naknade iz stava 1.' for the 5% fee of
  st. 2, and no payment day for that fee while čl. 131 tač. 2 fines its late payment; čl. 104 st. 1 tač. 5 'naknade iz člana 105.
  i 106.' (čl. 105 is the share capital); čl. 107 st. 6 'odobrenja iz člana 104.' (the approval is čl. 103); čl. 132 st. 1 'čl. 4.,
  51. i 109.' (čl. 51 is the frequency of tombola sessions); čl. 71, 93 and 118: st. 3 'prestaje s radom' as soon as the security
  falls, st. 4 thirty days to top it up. Leads for a candidate search, not findings.

## Dates that stay unknown (MH-358): replaced banking decisions

Dates that stay unknown (MH-358):

- The replaced decisions named in the final articles (e.g. FBiH 44/19, 37/20, 35/25 on credit risk) are not in `corpus/`;
  their dates are unknown and are not recorded here.

## Zakon o dugu, zaduživanju i garancijama u Federaciji BiH (MH-1081)

Acts: `fbih/zakon-o-dugu-zaduzivanju-i-garancijama-u-federaciji-bosne-i-hercegovine`

- **Text.** 45/25, no amendment found; in force on the eighth day after 18. 6. 2025. It ended the law of the same title 86/07, 24/09, 44/10, 30/16 (čl. 93);
  procedures under way continue under the new law (čl. 90 st. 3).
- **Reach.** It binds cantons, cities and municipalities: directly where it names them (čl. 8–20, 23, 26, 33, 39–41, 64–68, 71, 75, 76, 80, 81) and 'na odgovarajući
  način' for the rest (čl. 5, 13, 21, 28, 30, 34, 37, 38, 49, 54, 58, 62, 63). It prevails over health care laws for the borrowing ban (čl. 14 st. 3) and
  its čl. 32 and 33 over the law on the belonging of public revenues (čl. 34 st. 1).
- **Extra-budgetary terms.** 'Vanbudžetski fond' (čl. 2 item 42, may not borrow, čl. 14) and 'vanbudžetski korisnik' (item 43, may borrow with consent, čl. 13, 15–17)
  are different persons.
- **What the budget law** (Zakon o budžetima u Federaciji BiH, 102/13 … 6/26, MH-1068) **takes from it.** Its čl. 43 st. 3 sends the procedures of borrowing and
  approval here (čl. 11, 15–22, 25, 26). Its čl. 67 st. 1 and 2 send purposes, manner, conditions and extent here (čl. 8, 9, 12, 13, 18, 23, 41, 73–80); st. 3 to 5 repeat
  čl. 3 and 5. Its čl. 68 repeats čl. 12 st. 1 and čl. 13 st. 2 and 3. Its čl. 69 takes the purposes of short-term debt from here (čl. 9 st. 2, čl. 18 st. 1 a) and repeats
  the 15 % limit and the repayment within the year of čl. 10. Its čl. 70 repeats the Ministry's competence of čl. 81 st. 1 and adds a right to ask creditors for data
  that this law does not have. The reference by title reads as this law since 6/26 is later than 45/25; čl. 43 st. 3 is older and named the earlier law of the same title.
- **Leads, not findings.** Consent to borrowing by a city's extra-budgetary users is the council's in čl. 17 st. 1 and the mayor's in čl. 15 st. 4 c) and čl. 81 st. 3; čl. 17
  st. 1 b) asks it for every public enterprise of a city, čl. 81 st. 3 only for those with losses in two years. The Federation's external borrowing is decided by the
  Parliament (čl. 25 st. 7), a bond issue abroad by the Government (st. 10). čl. 2 items 13 and 24 leave out debt repaid in exactly one year. čl. 77 frees borrowing allocated
  to a canton too, but names čl. 73 and 76, not čl. 75, and čl. 73 st. 3, a deadline and no limit. čl. 89 st. 13 fines public enterprises for data 'u skladu sa propisom iz
  člana 70', while čl. 70 covers the data of čl. 65 and 66, not of čl. 68; it also names only a ministry, though a city's enterprise reports to the city service
  (čl. 68 st. 3). čl. 89 st. 5 fines acting against čl. 31 st. 4, which only lets the Ministry approve a rescheduling. čl. 75 st. 1 and 76 st. 1 set
  an upper limit, st. 5 of each lets debt grow past it with the Parliament's approval. Wrong references of čl. 26 st. 6, 39 st. 3 and 53 st. 2: `meta.json`.
- **Searched (MH-1090).** BIH-1997 to BIH-2000 and BIH-2008; every lead above has its result in `documentation/leads/mh-1090-fbih-debt.md`.

## Bylaws of the debt law 45/25 (MH-1091)

Acts: `fbih/pravilnik-o-postupku-davanja-prethodne-saglasnosti-za-zaduzivanje-i-izdavanje-garancija`, `fbih/pravilnik-o-evidencijama-i-izvjestavanju-o-dugu-i-garancijama`, `fbih/pravilnik-o-izvjestavanju-i-objavljivanju-informacija-o-dugu-i-garancijama`, `fbih/pravilnik-o-godisnjem-pregledu-garancija`, `fbih/pravilnik-o-sadrzaju-zahtjeva-i-postupku-stvaranja-vanjskog-duga`, `fbih/pravilnik-o-postupku-izdavanja-garancija`, `fbih/pravilnik-o-postupku-naplate-potrazivanja-po-osnovu-izdatih-garancija`, `fbih/odluka-o-uspostavljanju-i-upravljanju-garancijskim-fondom`

- **Reach.** Seven rulebooks of the federal minister of finance and the Government's decision on the Guarantee Fund. The rulebooks bind cantons, cities and
  municipalities too; the fund decision (3/26) is about the Federation's fund only, and the others need their own under čl. 54 of the law.
- **Where they depart from the law** (articles of 45/25 in brackets; leads for a candidate search, not findings).
  - Consents 74/25: nothing on the consent a canton or mayor needs before it consents to borrowing by its own users (čl. 15 st. 4 b), c)); čl. 5 bars
    consent for arrears of indirect debt, as čl. 32 st. 2 and 3 of the law do; no time limit for the Ministry's decision.
  - Records 92/25: čl. 7 also covers public enterprises, though čl. 70 sends only the data of čl. 65 and 66 to the rulebook, and leaves out the line ministry to
    which federal and cantonal enterprises report as well (čl. 68). čl. 1 and 10 also regulate publication, which čl. 72 gives to the other rulebook.
  - Reports 97/25: the Federation's yearly report goes to the Government by 30 April (čl. 6 st. 2), but 92/25 čl. 10 st. 2 has it published by 31 March; quarterly
    reports are published within 45 days there, the aggregated data within 60 here (čl. 7 st. 4).
  - Review 97/25: only guarantees active on 15 July (čl. 4), where the law reviews all issued guarantees from which an obligation can arise (čl. 56 st. 1). Reserves
    of 10 to 100 % by risk (čl. 10), while čl. 50 st. 5 has all potential obligations of the year planned in the budget; čl. 8 st. 2 repeats that.
  - External debt 98/25: users and enterprises of cantons, cities and municipalities cannot be direct debtors of the Federation (čl. 5 st. 4); čl. 25 st. 8 of the
    law allocates external debt to extra-budgetary users and public enterprises without that limit.
  - Guarantees 98/25: a guarantee may not last longer than the repayment of the loan (čl. 4 st. 1), the law allows up to 60 days more (čl. 42 st. 2). The commission
    is returned if no guarantee is issued (čl. 9 st. 7), though it is non-refundable (čl. 52 st. 3; čl. 9 st. 1). The fee of 5,000 KM binds every issuer (čl. 8), while the law leaves the amount to
    the Government's act (čl. 52 st. 2), applied accordingly by the others (čl. 54). The fee goes to the budget's deposit account (čl. 8 st. 2); the law and 3/26 point VI
    say the Single Treasury Account (čl. 52 st. 7). The creditor proves its attempt to collect by correspondence (čl. 13 st. 2 b)); the law wants all other
    securities activated first (čl. 57 st. 1). The 15 days for payment run from the proper and complete request (čl. 13 st. 3), in the law from its submission (čl. 57 st. 2).
  - Claims 98/25: phase III of čl. 7 'obustava transfera' is not named among the measures of čl. 60 st. 1 (nearest: 'zapljenu javnih sredstava', 'ostale metode');
    the engagement of external subjects and the Government's decision then (čl. 60 st. 2, 3) are not mentioned.
  - Fund 3/26: neither the pace of filling the Fund ('dinamika punjenja', čl. 51 st. 1) nor the percentage of the commission is set; 0,4 % stands only in
    98/25 čl. 9 st. 2.
- **Other leads.** 98/25 čl. 10 st. 9 has the premium paid by 31 January, 3/26 point VIII st. 2 'svaku narednu godinu dana'. 3/26 point IX wants at least 25 % of the Fund in term
  deposits (st. 3) and at most 25 % with one bank (st. 4). Review čl. 9 st. 2 and čl. 10 st. 2 want reserves 30 days ahead, čl. 10 st. 3 less for low risk.
  Claims čl. 5 st. 3 counts 30 days from the delivery of the reminder and st. 4 60 days from the due date; čl. 6 counts both from the payment. The overlapping
  Z-score rows, the missing matrix row and the wrong references of 98/25 are in its `meta.json`.
- **Searched (MH-1090).** BIH-2001 to BIH-2007; every lead above has its result in `documentation/leads/mh-1090-fbih-debt.md`.
  Second reading (MH-1112): BIH-2025 to BIH-2029, `documentation/leads/mh-1112-fbih-debt-bylaws.md`.

## Zakon o budžetima u Federaciji Bosne i Hercegovine (MH-1068)

Acts: `fbih/zakon-o-budzetima-u-federaciji-bosne-i-hercegovine`

- **Text.** 102/13 with twelve later issues to 6/26, consolidated by hand; the Croatian edition says Zakon o proračunima. Paragraphs are unnumbered and
  cited by position (`paragraphs_by_position`). The conditions of a norm name the last law that replaced its unit and any later amendment. 9/14 and
  99/19 were not read as published (`meta.json`).
- **Reach.** The law binds the cantons, cities, municipalities and extra-budgetary funds: directly where it names them (čl. 7, 16 st. 4, 29 st. 6, 30
  st. 3, 33, 34, 52 st. 2, 67, 92–95, 102, 103) and 'shodno' for the rest (čl. 28, 38, 45, 66, 71, 88, 101). A cantonal budget law is read against it. Programme budgeting
  applies to the cantons from the 2028 budget only and never to cities and municipalities (čl. 106a); the rules on multi-year capital
  investments never to cities and municipalities (čl. 106b).
- **Expired.** čl. 35a, 35b and 105a–105g (temporary financing and budget of the City of Mostar) concern 2014–2020 only.
- **Leads, not findings.** čl. 41 item 4 cites the 'fiskalna pravila iz člana 42', but the fiscal rule is in čl. 43 (as čl. 33 says). čl. 102
  item 10 fines the missing 'konsolidovani' periodic report of čl. 92, a word 91/15 took out of čl. 92. čl. 35 st. 2 now gives the decision on temporary
  financing to the Government (7/25). čl. 53 st. 3 and 4, čl. 57 st. 1, čl. 58 st. 4 and čl. 103 item 3 speak of the operative budget, čl. 2 item 38 defines only the operative plan.
  čl. 60 st. 1 lets the Government use the reserve whenever it so decides (6/26), beside the closed purposes before it. čl. 67 st. 2 and čl. 68
  (6/26) refer to the debt law 45/25 (MH-1081, its own section above); so does čl. 43 st. 3.
- **Searched (MH-1082).** BIH-1985 to BIH-1990; every lead above has its result in `documentation/leads/mh-1082-fbih-budget.md`.

## Laws on the execution of the federal budget for 2025 and 2026 (MH-1843)

Acts: `fbih/zakon-o-izvrsavanju-budzeta-federacije-bosne-i-hercegovine-za-2026-godinu`, `fbih/zakon-o-izvrsavanju-budzeta-federacije-bosne-i-hercegovine-za-2025-godinu`

- **Text.** Two yearly laws with nearly the same articles; the law for 2026 has three more. Ingested for the base of police salaries (MH-1836), read whole in MH-1843.
- **Reach.** Each governs one fiscal year and the federal budget only. It goes before contrary provisions on the execution of the budget (čl. 53 in 2026, čl. 50 in 2025), while the budgets
  law goes before every contrary law (its čl. 105): compare a pair with both clauses in view.
- **Leads, not findings.** 2026 čl. 20 cites the travel decree up to 31/23, although 100/25 changed it later.
- **Searched (MH-1843).** BIH-2476 to BIH-2481; the pairs read and dropped are in `documentation/leads/mh-1843-fbih-budget-execution-laws.md`.

## Pravilnik o podnošenju prijava za upis u Jedinstveni sistem doprinosa (MH-1554)

Acts: `fbih/pravilnik-o-podnosenju-prijava-za-upis-i-promjene-upisa-u-jedinstveni-sistem-registracije-kontrole-i-naplate-doprinosa`

- 73/09 with fourteen amending rulebooks applied by hand; `meta.json` notes give the readings. Paragraphs are unnumbered and cited by position
  (čl. 36a is numbered). Čl. 6 st. 2 is the second paragraph 48/16 wrote in place of st. 1; 20/22 still calls it st. 1. Čl. 27–29 are '(brisano)'.
- Norms (130): the tax addressees of `corpus/conventions/tax.md`, with `taxpayer (obveznik uplate doprinosa)` for the contribution payer,
  `pension institute`, `employment institute`, `extra-budgetary funds (vanbudžetski fondovi)`, `insured person (osiguranik)` and `applicant (podnosilac
  prijave)`. 'Sa danom' (on the day) is `deadline_days` 0, 'najkasnije dan prije' `deadline_days_before` 1, 'istog, a najkasnije narednog dana' `deadline_days` 1.
- Leads from reading, checked in MH-1555 (`documentation/leads/mh-1555-contributions-applications.md`): (a) čl. 6 st. 1, 9 st. 6 and 19 st. 1 cite čl. 9 'st. 1., 2., 3. i 4.', written when st. 4 was the Brčko District
  employer whose workers chose the federal pension institute; 25/17 made it st. 5, so the time limit for its deregistration (čl. 19) is no longer
  stated. (b) Čl. 6 st. 2 lists čl. 13a but not 9a, whose time limit is its own (čl. 9a st. 3). (c) Čl. 11 st. 2, 12 st. 2 and 3, 13a st. 2 and 14 count the
  seven days from other events than čl. 6 st. 2 ('od dana koji je određen rješenjem'); likewise čl. 22 st. 3 and 24 against čl. 19 st. 1.
  (d) Čl. 20 st. 1 and 3 set two different days for the same form. (e) Čl. 36a st. 2 makes electronic filing a duty from 1. 1. 2027 where čl. 9 st. 6,
  9a, 13a, 17 and 18 only allow it. (f) Čl. 4, 5 and 9 cite the 'Pravilnik o poreznoj registraciji', a short name 20/22 removed from čl. 2.

## Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa (MH-1542)

Acts: `fbih/zakon-o-jedinstvenom-sistemu-registracije-kontrole-i-naplate-doprinosa`

- 42/09 with 109/12, 86/15, 30/16 and 96/21 applied by hand; `meta.json` notes give the readings. Paragraphs are unnumbered and cited by
  position. Čl. 15 is '(brisano)' (109/12), still cited by čl. 31 st. 1 tač. 1 to 3 (LINT-00198, LINT-00199).
- Norms (135): the tax addressees of `corpus/conventions/tax.md`, `taxpayer (obveznik uplate doprinosa)` for the contribution payer, and
  `extra-budgetary funds (vanbudžetski fondovi …)`, `pension institute`, `health insurance institute`, `employment institute`, `Federal
  Statistics Institute`, `person entered in the system (subjekt upisa …)`, `applicant (podnosilac prijave)`. The 17 definitions of čl. 3
  ('1.' to '17.') are norms on `čl. 3`, the action naming the item; cite them so. Value keys besides the usual: `distance_km_min`.
- Who keeps the record: the Database is the single record of contribution payers and insured persons (čl. 3 item 3), set up and kept in the Tax
  Administration (čl. 2, 6 st. 1). The three federal institutes and the statistics institute have constant access (čl. 4 st. 2) and update their
  own and the cantonal institutes' databases from it (čl. 5 st. 1). Every person entered gets a certificate with their data on personal request
  (čl. 19 st. 1); entry in the system replaces registration with the institutes (čl. 10 st. 5). The law names no lists for others; čl. 8
  limits the use of the data.
- **Searched (MH-1553).** BIH-2545 to BIH-2551; pairs read and dropped, and the comparison with BIH-1750: `documentation/leads/mh-1553-contributions-system-law.md`.

## Zakon o deviznom poslovanju (MH-1869)

Act: `fbih/zakon-o-deviznom-poslovanju` (47/10 with 35/26; text: `corpus/sources/fbih--business.md`, MH-1856)

- **Citing.** Where an article numbers no paragraph, or numbers all, `st. P` is the P-th. Where 35/26 put paragraphs printed "(N)" among
  unnumbered ones (čl. 4, 7, 8, 10, 15, 17, 21, 25, 38, 39, 45, 51, 58, 59, 63), the unnumbered ones have no `st.` form: their norms sit
  on the article, with the condition "reference: the paragraph is printed without a number and cited by position as st. P" (coverage units
  `čl. 7 ¶1` …). Their items keep `tač.` (`čl. 4 tač. g` is čl. 4 st. 2 tač. g; `čl. 63 tač. d` is st. 1 tač. d).
- Čl. 2 prints its terms "1." to "22.": norms on `čl. 2`, the term named in `action`. Čl. 61 st. 1 tač. aa) to hh) are norms on the paragraph.
- **Addressees** besides MH-119's: `resident (rezident)`, `non-resident (nerezident)`, their legal person, natural person and entrepreneur forms,
  `bank (receiving the payment order; banka primalac)`, `exchange office (mjenjač)`, `customs authority (carinski organ)`, `foreign exchange department of
  the Financial Police (Devizni odjel Finansijske policije)`, `carrier of cash (nosilac)`, `Securities Commission (…)`, `provider of services related to virtual currencies`.
- **Penal provisions** (čl. 58 to 64): one norm per conduct with the first-named persons' range; the responsible person's, entrepreneur's and natural
  person's ranges are norms on their own paragraphs.
- **Amounts left to the Government** (čl. 43, 44, 45, 53): in the Uredba 91/26, not ingested (MH-1870).

## Zakon o porezu na dobit: norms (MH-75)

Acts: `fbih/zakon-o-porezu-na-dobit`

- Conventions: `corpus/conventions/tax.md`, the MH-75 entry. Leads for MH-77, not decided: čl. 58 st. 2 tač. e fines a missing overview of transactions
  under čl. 49 st. 4, but the duty is in st. 3; a company seated and managed in RS or Brčko is neither resident nor non-resident under čl. 5.
