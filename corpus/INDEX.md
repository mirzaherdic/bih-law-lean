# Corpus index

One row per ingested act (title, gazette, version read, date, articles, norms), in one table per legal order. A new act's row goes
at the end of its legal order's table:

- [`corpus/index/state.md`](index/state.md)
- [`corpus/index/fbih.md`](index/fbih.md)
- [`corpus/index/rs.md`](index/rs.md)
- [`corpus/index/brcko.md`](index/brcko.md)
- [`corpus/index/canton-posavski.md`](index/canton-posavski.md)
- [`corpus/index/canton-sarajevo.md`](index/canton-sarajevo.md)
- [`corpus/index/canton-tuzlanski.md`](index/canton-tuzlanski.md)
- [`corpus/index/canton-zenicko-dobojski.md`](index/canton-zenicko-dobojski.md)
- [`corpus/index/canton-srednjobosanski.md`](index/canton-srednjobosanski.md)
- [`corpus/index/canton-bosansko-podrinjski.md`](index/canton-bosansko-podrinjski.md)
- [`corpus/index/canton-hercegovacko-neretvanski.md`](index/canton-hercegovacko-neretvanski.md)
- [`corpus/index/canton-zapadnohercegovacki.md`](index/canton-zapadnohercegovacki.md)
- [`corpus/index/canton-unsko-sanski.md`](index/canton-unsko-sanski.md)
- [`corpus/index/canton-10.md`](index/canton-10.md)

Below: what each sweep ingested and what it left out, and why.

Education (MH-142): FBiH has no education laws of its own (education is a cantonal competence, FBiH Constitution
čl. III.4 b; cantonal laws in phase 5; no FBiH law with 'obrazovanje', 'školstvo' or 'školama' in its title in the act lists of Službene novine FBiH 2008–2026, `gazette_toc.py`, checked 2026-12-13); the RS laws on primary, secondary and higher education need hand
consolidation: higher education done in MH-240, primary in MH-241 (the law in force is 81/22, which repealed 44/17), secondary filed as MH-242. Preschool and adult education (MH-418): the state framework law on preschool education (88/07), the RS Zakon o obrazovanju odraslih (111/21) and the Brčko Zakon o obrazovanju odraslih (50/18) are ingested; the state has no adult education law. The RS Zakon o predškolskom vaspitanju i obrazovanju (100/25, 59/26) followed in MH-423, its Word list numbers taken from a gazette page found on the RS trade union confederation's site. The Brčko Zakon o predškolskom vaspitanju i obrazovanju (13/07 with ten amending acts, no official consolidated text) followed in MH-424 (`corpus/sources/brcko.md`).

Education bylaws (MH-143): eight acts, seven RS rulebooks of the Minister of Education and Culture under the Zakon o
srednjem obrazovanju i vaspitanju (the Ministry's own copies; no gazette page with a readable text layer was found) and
the state Agency's register rulebook under the Okvirni zakon o visokom obrazovanju. Not ingested, with the reasons, in
`sources/rs.md` "Education bylaws (MH-143)": the RS rulebooks on enrolment in secondary school (amended 36/25 and 36/26, texts
not found) and on the professional examination (replaced 66/21, amended 89/26, texts not found), the RS primary-school and
higher-education bylaws, the Agency's accreditation criteria (their annexes print out of order on sluzbenilist.ba), and
every Brčko bylaw (no free official source); FBiH has none (cantonal competence).

Education bylaws, part 2 (MH-420): five more acts. RS: the rulebooks on the final and matura examinations of vocational and
technical schools and of music schools (34/25) and on documentation and records in secondary school (71/19, with the
amending rulebook 58/24 applied), from the Ministry's own copies. State: the Agency's criteria for accrediting higher
education institutions (96/16) and study programmes of the first and second cycle (47/17), from sluzbenilist.ba, whose
pages now print the criteria in order (compared with the Agency's PDFs). Still not ingested, with the reasons, in
`sources/rs.md` "Education bylaws, part 2 (MH-420)": the RS rulebooks on enrolment (36/25, 36/26) and on the professional
examination (66/21, 89/26) without their texts, the director rulebook 8/24 (no copy found), the register rulebook 70/23
(unsigned copy only), the primary-school bylaws of 2023 (the Ministry links them; its site refuses connections and the
Wayback Machine has no copy), and Brčko (bdcentral.net timed out again).

Education bylaws, norms (MH-145): the sixteen education bylaws in the table (MH-143, MH-420 and the three RS acts of MH-427: the 40-hour week rulebook 82/21, the financing norms 109/23 and the Uredba o pedagoškim normativima 4/11) have norms, 1 655 in all, every paragraph and list item linked or reviewed; conventions in `corpus/README.md`, leads for MH-146 in `documentation/leads/mh-145-education-bylaws.md`.

Spatial planning and construction, Kanton Sarajevo (MH-226): one law covers both (Zakon o prostornom uređenju Kantona Sarajevo, 24/17, 1/18); the FBiH Zakon o građevinskom zemljištu (25/03, 67/05), which čl. 178a cites, is not ingested.

Spatial planning and construction, Unsko-sanski kanton (MH-154): one law covers both (Zakon o prostornom uređenju i građenju, Novi prečišćeni tekst 8/25 with 8/26); 988 norms, every paragraph and list item linked or reviewed. The FBiH Zakon o prostornom planiranju i korištenju zemljišta na nivou FBiH, which čl. 32 st. (5) cites, and the FBiH Zakon o građevinskom zemljištu (25/03), which čl. 59 cites, are not ingested (MH-501 files the first).

Spatial planning and construction, Tuzlanski kanton (MH-172): one law covers both (Zakon o prostornom uređenju i građenju, 6/11 with eight amending laws to 7/26); 908 norms, every paragraph and list item linked. Not ingested: the canton's Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina (consolidated text in 3/26, the base law of 2006 and its amending laws in the registers), filed as a follow-up; the federal Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata, which čl. 46 st. (10) cites (the FBiH Zakon o stvarnim pravima, which čl. 69 st. (1) cites since 20/23, is in corpus/).

Spatial planning and construction, Zeničko-dobojski kanton (MH-181): one law covers both (Zakon o prostornom uređenju i građenju, 17/23 with the Zakon o dopuni 12/26); 1 497 norms, every paragraph and list item linked. Not ingested: the Assembly's Odluka o legalizaciji bespravno izgrađenih građevina i bespravnih zahvata (18/19, 1/22), a decision, which čl. 190 st. (2) keeps for requests filed by 15. 10. 2022; the federal Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata (čl. 27, 35–37, 41, 45, 47), the Uredba on the unified information system (čl. 52) and the Uredba on spatial standards against architectural barriers (čl. 88), which the law cites.

Education, Bosansko-podrinjski kanton Goražde (MH-184; recipe `scripts/corpus/bpk_education.py`, source in `sources/canton-bosansko-podrinjski.md`): the canton's laws on primary (5/16 with 9/20, 8/23, 6/25), secondary (10/11 with 5/16, 9/20, 4/24, 6/25) and higher education (3/26), each in the Serbian (Cyrillic) edition of the whole gazette issue, with norms (2 629; every paragraph and list item linked or reviewed). The canton's preschool law (15/09 with 7/14) and adult education law (5/15 with 12/19 and 7/26) were ingested with their norms (738) in MH-759. Not ingested: the Government's pedagogical standards (bylaws; listed in the source record).

Education, Srednjobosanski kanton (MH-193; recipe `scripts/corpus/sbk_education.py`, source in `sources/canton-srednjobosanski.md`): the canton's higher education law (4/13, as published, the Bosnian edition of the whole gazette issue), with norms (791; every paragraph and list item linked or reviewed). The primary school law (Zakon o osnovnoj školi 11/01, 17/04) was transcribed from scans in MH-765 (362 norms; čl. 6–12 and 92–99 missing). The secondary school law (Zakon o srednjoj školi 11/01, 17/04) was transcribed from scans in MH-766 (458 norms; the 2012 amendment 15/12 applied in MH-1737). Not ingested: the nostrification law 10/02, repealed by 8/26. The preschool (10/17, 11/21), adult education (5/17, 10/21) and recognition (8/26) laws were ingested in MH-767 (recipe `scripts/corpus/sbk_education_acts.py`; 816 norms).

Education, Hercegovačko-neretvanski kanton (MH-202; recipe `scripts/corpus/hnk_education.py`, source in `sources/canton-hercegovacko-neretvanski.md`): the canton's higher education law (4/12, as published, the Bosnian edition of the gazette pages), with norms (628; every paragraph and list item linked or reviewed). The primary school law (Zakon o osnovnom odgoju i obrazovanju 5/00 … 7/22) was ingested in MH-778 from an unofficial consolidation, with 7/22 taken from the Assembly's minutes (455 norms). The secondary school law (Zakon o srednjoškolskom odgoju i obrazovanju 8/00, 4/04, 5/04, 8/06) was ingested in MH-779 from the Ministry's unofficial consolidation (445 norms), without norms where it and the Zavod's consolidation disagree. The adult education, preschool, recognition and education inspection laws were ingested by MH-780 (next paragraph).

Education, Hercegovačko-neretvanski kanton, further laws (MH-780; recipe `scripts/corpus/hnk_education_other.py`, source in `sources/canton-hercegovacko-neretvanski.md`): adult education (4/18), preschool (5/00, transcribed from a scan), education inspection (4/04 with 9/22) and recognition of foreign educational documents (5/05), with norms (795; every paragraph and list item linked or reviewed).

Spatial planning and construction, Hercegovačko-neretvanski kanton (MH-208; recipe `scripts/corpus/hnk_spatial.py`, source in `sources/canton-hercegovacko-neretvanski.md`): the canton has two laws. The Zakon o gradnji (4/13 with the Zakon o dopuni 16/25) is ingested, with norms (554; every paragraph and list item linked). The Zakon o prostornom uređenju (Narodne novine HNŽ 4/04 with 4/14 and 16/25) is ingested from a transcription of the Ministry's scan (MH-786; recipe `scripts/corpus/hnk_spatial_planning.py`); its norms are not extracted yet (MH-787).

Health institutions, Zapadnohercegovački kanton (MH-796; search recorded in `sources/canton-zapadnohercegovacki.md`): **not ingested**: the five laws Zakon o preuzimanju prava i obveza i usklađivanju organizacije i poslovanja … (Zavod za javno zdravstvo ŽZH; Dom zdravlja Široki Brijeg, Ljubuški, Posušje, Grude; Narodne novine ŽZH 35/23), whose gazette text no free official site found posts; of the two amending laws of 2/25 the Zavod's was found, the Dom zdravlja Grude's only in part.

Education, Zapadnohercegovački kanton (MH-211; recipe `scripts/corpus/zzh_education.py`, source in `sources/canton-zapadnohercegovacki.md`): the canton's laws on primary (20/17 with 11/24), secondary (20/17 with 11/24) and higher education (10/09, as published), read glyph by glyph from the Ministry's traced scans of the gazette pages, with norms (688, 743 and 796; every paragraph and list item linked or reviewed). The Zakon o srednjem strukovnom obrazovanju i obuci u ŽZH (2/25), a special law beside the secondary school law, was ingested by MH-794 (331 norms). The textbook law (3/09 with 11/24 applied) was ingested by MH-865 (recipe `scripts/corpus/zzh_textbooks.py`; 139 norms; every paragraph and list item linked). The preschool (7/98), adult education (17/15), recognition (17/18) and education inspection (7/14) laws are ingested as published (MH-795; recipe `scripts/corpus/zzh_education_other.py`; norms 188, 206, 81 and 205; every paragraph and list item linked or reviewed).

Spatial planning and construction, Zapadnohercegovački kanton (MH-217; recipe `scripts/corpus/zzh_spatial.py`, source in `sources/canton-zapadnohercegovacki.md`): the canton has two laws, both ingested: the Zakon o građenju and the Zakon o prostornom uređenju (7/24, each with its Zakon o izmjenama i dopunama 23/25), read glyph by glyph from the inspection administration's traced scans of the gazette pages, with norms (726 and 595; every paragraph and list item linked).

Education, Unsko-sanski kanton (MH-148; recipe `scripts/corpus/usk_education.py`, source in `SOURCES.md`, "Cantons"): the canton's laws on primary (19/23), secondary (29/25) and higher education (26/24) in their current versions, with norms. MH-422 added its laws on preschool education (5/26), adult education (15/21) and the University of Bihać (24/17 – prečišćeni tekst with 25/17 and 19/25). MH-428 added its laws on scientific research (4/21) and on the recognition of foreign educational qualifications (4/21). The Ministry's rulebooks are not ingested. MH-435 added the Government's Pedagoški standardi i normativi za predškolski odgoj i obrazovanje (27/18 with 31/21, 26/22, 25/25; kept in application by the preschool law 5/26 čl. 96 st. 2; recipe `scripts/corpus/usk_preschool_standards.py`), with norms. MH-444 added the Pedagoški standardi i normativi za osnovno obrazovanje (20/24, no amendment), with norms; MH-452 added the standards for secondary education (2/23 with 23/23 and 28/24 applied, kept in application by the Zakon o srednjem obrazovanju 29/25 čl. 197 st. 2), with norms.

Administrative procedure bylaws (MH-58): the four laws call for the bylaws below ("propisuje", "propisat će", "donijet će"); one is ingested (norms: MH-65), the
rest are not freely available or were never adopted (details and sources in `sources/`, "Administrative procedure bylaws"):
state čl. 285 st. 3 reporting instruction (ingested, above); state čl. 286 instruction on forms (not in the act lists 2002–2026) and čl. 88 st. 8
Council of Ministers decision on electronic delivery (not in the act lists 2009–2026): not adopted, as far as the act lists show; FBiH čl. 17a st. 4 Pravilnik o jedinstvenom
upravnom mjestu (Službene novine FBiH 23/24), čl. 295 st. 1 reporting instruction (6/10, for cantonal and municipal bodies) and st. 2 forms
(none found 2008–2026): act texts need a subscription; RS čl. 37a single administrative point and čl. 276v reporting (none found; gazette needs
a subscription, Government site unreachable); Brčko čl. 210a st. 5 Poslovnik o radu Apelacione komisije and čl. 278 reporting decision and forms
(Government site unreachable, Assembly register holds laws only). Office-operations acts at state level (Odluka o uredskom poslovanju 74/14,
Uputstvo 30/15, 7/16, 52/16) rest on the Zakon o upravi, not on the administrative procedure law, and are left to a public administration sweep.

Death penalty (MH-244, for BIH-0022): the protocols to the European Convention and the ICCPR that abolish the death penalty; Protocol 13 (no exception, no derogation, no reservation) is the one read in a BiH gazette. The Convention itself and the ICCPR are not ingested.

Elections (MH-243): the Izborni zakon BiH governs the elections of the state and entity bodies and sets the principles for all levels (čl. 1.1); of the entity and Brčko election laws only that of RS is ingested (MH-2870).

Labour (MH-67, MH-256, MH-68, MH-257): the main labour law of the state (for the institutions of BiH), FBiH, Brčko District and RS is
ingested; the RS Zakon o radu has no official consolidated text and was consolidated by hand (MH-256). Bylaws ingested
(recipe `scripts/corpus/labour_bylaws.py`; details in `sources/`, "Labour bylaws"): seven RS ministerial rulebooks from the
Ministry's gazette pages (Wayback Machine), the FBiH Uredba o postupku prijema u radni odnos u javnom sektoru (FUZIP
consolidation), the state Pravilnik o internom premještaju i raspoređivanju (19/12 with 49/13 applied, MH-116), and the state decision on maternity-leave pay
(95/10 with 10/13, 44/15 and 61/18 applied). The other delegated bylaws are still not freely available as text (FBiH rulebooks
are scanned; the minimum-wage methodology uredba is in Službene novine FBiH 106/21 and has no free text; the state trainees'
decision has no free base text; the RS contract-form rulebook's host does not answer; Brčko's gazette does not answer). Related acts not ingested: the state Zakon o plaćama i
naknadama u institucijama BiH (Zakon o državnoj službi u institucijama BiH: MH-1516); the FBiH Zakon o mirnom rješavanju radnih sporova
(49/21) and Zakon o reprezentativnosti sindikata i udruženja poslodavaca (103/21), which replaced FBiH čl. 150–155 and 122–136.

Taxes (MH-73; recipe `scripts/corpus/tax.py`, details in `sources/`, "Tax laws (MH-73)"): the state laws on VAT, excise, the
system of indirect taxation (MH-290), the procedure of indirect taxation and its enforced collection, and the Brčko laws on
income tax, profit tax and the Tax Administration are ingested, and (MH-288) the FBiH laws on income tax, profit tax and the
Tax Administration, and (MH-289, MH-292) the RS laws on profit tax, income tax and tax procedure. Tax bylaws (MH-74; recipe
`scripts/corpus/tax_bylaws.py`, details in `sources/`, "Tax bylaws (MH-74)"): two state rulebooks of the Indirect Taxation Authority
(enforced collection, control and limited checks), five FBiH rulebooks of the Federal Ministry of Finance (income tax, profit tax,
transfer prices, tax residence, tax returns) and four RS rulebooks of the Ministry of Finance (depreciation, transfer prices,
withholding tax, income from foreign sources). Not yet: the state VAT and excise rulebooks (no consolidated text), further FBiH
and RS rulebooks and decrees, and the Brčko rulebooks (no reachable source); filed as a follow-up.

Company law (MH-79; recipe `scripts/corpus/company.py`, details in `sources/`, "Company laws (MH-79)"): the Brčko Zakon o
preduzećima and Zakon o registraciji poslovnih subjekata and the FBiH Zakon o registraciji poslovnih subjekata are ingested, and the
FBiH Zakon o privrednim društvima (81/15, 75/21; labels restored from the Securities Commission's copy; MH-301). The RS laws
are ingested too: the Zakon o registraciji poslovnih subjekata (67/13 to 1/26; MH-302) and the Zakon o privrednim društvima (127/08 with
seven amending acts, no consolidated text; MH-303), and the bankruptcy and liquidation laws (16/16, 82/19; MH-2322). The state Okvirni zakon
o registraciji poslovnih subjekata u BiH (42/04, never amended) is ingested from the courts' register of business entities (MH-304).
Company bylaws (MH-80, Tier 1 dependencies only): one, the FBiH decree on companies with state capital (Zakon o privrednim društvima čl. 247 st. 7),
incomplete; the others checked and left out are in `sources/fbih--business.md`, "Company bylaws: the dependency check (MH-80)".
Data protection bylaws (MH-105, Tier 1 dependencies only): two state decisions, 84/26 (states with adequate protection) and 70/25 (processing that needs an impact assessment); the rest is in
`sources/state.md`, "Data protection bylaws: the dependency check (MH-105)".

Banking and AML laws (MH-117; recipe `scripts/corpus/banking.py`, details in `sources/`, "Banking and AML laws (MH-117)"): the state
Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (13/24), the FBiH Zakon o bankama (27/17, 22/25, 59/26) and
Zakon o Agenciji za bankarstvo FBiH (75/17), and the Brčko Zakon o bankama (5/03, 19/07, 3/22); the RS Zakon o bankama Republike Srpske
(4/17, 19/18, 54/19, 63/24, 45/25) and Zakon o Agenciji za bankarstvo Republike Srpske (59/13, 4/17) followed in MH-318 (recipe
`scripts/corpus/rs_banking.py`), and the state Zakon o Centralnoj banci BiH (1/97 from the Central Bank's chapter PDFs, with 29/02, 8/03,
13/03, 14/03, 9/05 and 76/06 applied; 32/07 not read) in MH-319. Not yet, filed as its own issue: the Brčko Zakon o sprečavanju pranja
novca 14/03 (MH-320: readable with `win2pdf.py`, but repealed by the state law 29/04 čl. 43; not ingested).

Banking and AML bylaws (MH-118; recipe `scripts/corpus/banking_bylaws.py`, details in `sources/`, "Banking and AML bylaws (MH-118)"):
the state Pravilnik o provođenju Zakona o sprečavanju pranja novca i FTA (8/26) and Uputstvo on non-profit organisations (35/26); the FBiH
Banking Agency's decisions on bank licences (90/17) and on persons in a special relationship with a bank (89/24); the RS Banking Agency's
decisions on AML risk management (22/24), on licences and consents (96/25, 18/26) and on persons in a special relationship (109/24,
115/24). The agencies' decisions are taken from the agencies' own PDFs (the gazettes have no free act text). Brčko District has no
banking or AML bylaws of its own. Part 2 (MH-321): the FBiH Banking Agency's decisions on AML risk management (79/24, a 25-page scan,
transcribed), the internal governance system (39/21, 35/25), credit risk (100/25) and supervision (90/17, 94/21, 35/25); the RS Banking
Agency's decisions on the governance system (62/21, 26/22, 35/23, 106/25), credit risk (50/26) and supervision (96/25). Not yet, filed as
their own issues: the capital decisions (FBiH 98/23 with Ispravka 13/24; RS 6/24, 70/26) and the large-exposure decisions (FBiH 98/25,
RS 106/25; MH-322, MH-323).

Pension and disability insurance laws (MH-129; recipes `scripts/corpus/pension.py` and `scripts/corpus/rs_pension.py`, details in `sources/`, "Pension and disability insurance laws (MH-129)"): the FBiH and the RS (MH-393) Zakon o penzijskom i invalidskom osiguranju. The state and Brčko District
have no pension and disability insurance law.

Pension and disability insurance bylaws (MH-130, MH-414; recipe `scripts/corpus/pension_bylaws.py`, details in `sources/`, "Pension and disability insurance bylaws (MH-130)"): the RS rulebooks on the list of professional diseases and the list of bodily impairments (84/18, their 103/25 amendments not found; drafts read) and on the procedure for jobs whose insurance periods count with increased duration (57/13, 45/14), and the RS Uredba o medicinskom vještačenju u penzijskom i invalidskom osiguranju (71/23, read from its glyph outlines, MH-414). Not found on a free official site (MH-414): the FBiH bylaws (the Federal Ministry's rulebook on increased-duration jobs 26/19, a scan, with its amendments 13/20 and 63/25 not found; the lists of professional diseases 45/19, 92/20 and 91/26, the Institute's instruction 46/18 (its rulebook 63/21 with the Lista invaliditeta was found and ingested in MH-1571), the Pension Institute's rulebooks).

Property and inheritance bylaws (MH-136; recipe `scripts/corpus/property_bylaws.py`, details in `sources/`, "Property and inheritance bylaws (MH-136)"): five RS rulebooks of the Republic Administration for Geodetic and Property Affairs (public tender for real property of the Republic and local governments; establishing and maintaining the cadastre of real property; financing the commissions; the register of real property prices; mass valuation) and three Brčko acts of the Judicial Commission under the Inheritance Act (register of wills, notaries' fees in probate, the instruction on the register). No FBiH bylaw text was found on a free official source (gazette numbers in sources/fbih.md; filed as MH-419); the state has no property or inheritance law.

Property and inheritance bylaws, part 2 (MH-419; same recipe, details in `sources/`, "Property and inheritance bylaws, part 2 (MH-419)"): three more RS rulebooks (land register procedure, of the Minister of Justice; the cadastre of utility lines; cadastral classification and land quality grading) and the first FBiH one, the land register procedure rulebook, from gazette pages a cantonal court posts. The other FBiH bylaws (register of wills, notaries' fees in probate, public tender, electronic land books, land register clerks), the RS rulebooks on the books of deposited contracts (base texts scanned) and the Notary Chamber's fee decision (35/26, scanned), the RS Government's regulations under the Zakon o stvarnim pravima čl. 348 and the Brčko zemljišnoknjižni poslovnik were not ingested (MH-419's notes in sources/).

Civil procedure and enforcement laws (MH-85; recipe `scripts/corpus/civil_procedure.py`, details in `sources/`, "Civil procedure and enforcement laws (MH-85)"): the state laws on civil procedure and on enforcement before the Court of BiH, the FBiH Zakon o izvršnom postupku, and both Brčko laws; the FBiH Zakon o parničnom postupku came in with MH-1981. Not ingested: the RS Zakon o parničnom postupku (58/03 with seven amending acts) and Zakon o izvršnom postupku (59/03 with nine), which need hand consolidation from gazette pages; sources found and what is known: `documentation/leads/mh-85-rs-civil-procedure.md`.

Amendment checks (phase 6 of `docs/roadmap.md`): `MAINTENANCE.md`, last round 3 (MH-141, 2026-12-13).
