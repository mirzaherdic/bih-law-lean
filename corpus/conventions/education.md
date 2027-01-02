# Norm conventions: education

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"), moved here unchanged by
MH-638. Read it, after the README, to extract norms from acts of this kind; notes on single acts are in
`corpus/notes/` (index: `corpus/conventions-and-notes.md`).

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/conventions/education--cantons-hnk-zzh-sbk-k10.md`: cantonal acts of Hercegovačko-neretvanski and Srednjobosanski kanton (Zapadnohercegovački kanton and Kanton 10, still in the file's name: the next part).
`corpus/conventions/education--cantons-zzh-k10.md`: cantonal acts of Zapadnohercegovački kanton and Kanton 10.
`corpus/conventions/education--cantons-ks-tk.md`: cantonal laws of Kanton Sarajevo and Tuzlanski kanton.
`corpus/conventions/education--cantons-zdk-bpk-usk-zp.md`: cantonal laws of Bosansko-podrinjski and Unsko-sanski kanton and Županija Posavska (Zeničko-dobojski kanton, still in the file's name: the next part).
`corpus/conventions/education--cantons-zdk.md`: cantonal laws, bylaws and standards of Zeničko-dobojski kanton.

- Education laws (MH-144) use these addressees where they fit: `school` (škola; the kind follows where the text names
  one: `school (primary; osnovna škola)`, `school (secondary)`, `school (vocational; stručna škola)`, `school (music)`,
  `school (private)`), `school (its organ)` where the text names the organ that acts: `school (director; direktor)`,
  `school (school board; školski odbor)`, `school (teachers' council; nastavničko vijeće)`, `school (class council;
  odjeljensko vijeće)`, `school (parents' council; savjet roditelja)`, `school (pupils' council; savjet / vijeće učenika)`,
  `school (secretary)`; `institution` (ustanova / obrazovna ustanova where the text does not say school), `teacher`
  (the act's term follows: nastavnik, učitelj, profesor; `teacher (class teacher; odjeljenski starješina / razrednik)`),
  `professional associate` (stručni saradnik: pedagog, psiholog, bibliotekar), `school employee` (zaposleni / radnik
  škole), `pupil` (učenik; a group the article singles out follows: `pupil (with special educational needs)`, `pupil
  (adult; vanredni učenik)`), `parent` (roditelj, also staratelj / hranitelj / usvojitelj where the text names them),
  `founder` (osnivač); higher education: `higher education institution` (visokoškolska ustanova; `university`
  (univerzitet), `college (visoka škola)`, `faculty (fakultet)`, `academy (akademija)` where the text names one), its organs
  `higher education institution (rector)`, `(senate)`, `(governing board; upravni odbor)`, `(dean)`, `(teaching and
  research council; nastavno-naučno vijeće)`, `(students' parliament; studentski parlament)`, `(ethics committee)`;
  `academic staff member` (akademsko osoblje; the title follows: `academic staff member (full professor; redovni
  profesor)`, `(associate)`), `student` (`student (first cycle)`, `student (part-time; vanredni student)`), `candidate for
  enrolment` (kandidat za upis), `candidate for appointment` (kandidat for an academic title or a post), `selection
  committee` (komisija za izbor / konkursna komisija), `accreditation agency` with its name (Agencija za razvoj visokog
  obrazovanja i osiguranje kvaliteta, HEA; Agencija za akreditaciju visokoškolskih ustanova Republike Srpske),
  `recognition centre` (Centar za informisanje i priznavanje dokumenata iz oblasti visokog obrazovanja, CIP),
  `Rectors' Conference` (Rektorska konferencija), `Agency for Pre-primary, Primary and Secondary Education` (APOSO),
  `pedagogical institute` (Republički pedagoški zavod RS; Pedagoška institucija Brčko distrikta), `council` with its name
  (Savjet za razvoj visokog obrazovanja, Savjet za razvoj predškolskog …, Savjet za visoko obrazovanje), `Conference of
  Ministers of Education`, `competent education authority` (nadležne obrazovne vlasti of the framework laws: the entity,
  cantonal and Brčko bodies competent for education), `ministry` with its name (Ministarstvo civilnih poslova BiH,
  Ministarstvo prosvjete i kulture RS, Ministarstvo za naučnotehnološki razvoj, visoko obrazovanje i informaciono društvo
  RS), `Department of Education` (Odjeljenje za obrazovanje Vlade Brčko distrikta), `minister`, `government` (Vijeće
  ministara BiH, Vlada RS / Brčko distrikta), `Assembly` (Parlamentarna skupština BiH, Narodna skupština RS, Skupština
  Brčko distrikta), `Mayor` (gradonačelnik), `local self-government unit` (jedinica lokalne samouprave), `educational
  inspector` (prosvjetni inspektor), `employer`, `court`, `responsible person`, `any person`. Value keys besides deadlines
  and fines: `age_years` / `age_years_min` / `age_years_max` (school age, enrolment), `count` / `count_min` / `count_max`
  (pupils per class, board members, members of a commission), `period_years` / `period_years_max` (a term of office, a
  title's duration), `period_months`, `period_days`, `hours_per_week` / `hours_per_week_max` (working hours),
  `lessons_per_week` / `lessons_per_week_max` (nastavni časovi), `lesson_minutes`, `work_experience_years_min`,
  `teaching_days_min` / `teaching_days_max` (nastavni dani in a school year), `ects_credits` / `ects_credits_min` /
  `ects_credits_max`, `study_years` / `study_years_min` / `study_years_max`, `grade_min` / `grade_max` (ocjena), `percent` /
  `percent_min` / `percent_max`, `amount_km` / `amount_km_min` / `amount_km_max`, `deadline_date`, `applies_from` /
  `applies_until` (ISO dates), `count_per_year` / `count_per_year_max` (e.g. examination periods); also used:
  `grade` with `average_min` / `average_max` (a final grade and the average that gives it), `grade_average_min` (a
  candidate's average), `reelections_max`, `papers_min` / `monographs_min` / `mentorships_min` (selection conditions),
  `teaching_weeks`, `lessons_per_day_max`, `retention` (`"permanent"`). Penal provisions
  follow MH-119 (one norm per listed conduct, the legal person's range in `fine_min_km` / `fine_max_km`, the responsible
  person's a further norm). A provision applying only during a transitional period carries the period as a condition.
  Lists printed "1.", with dashes or bullets, get one norm per item on the paragraph, the item named at the start of
  `action` ("(item 3) …"), except the contents of a statute, plan, programme, register or certificate, which are one norm
  and a `covered` record. Preschool and adult education laws (MH-418) add `preschool institution` (predškolska ustanova;
  `(public)`, `(private)` and its organs as for schools: `preschool institution (governing board; upravni odbor)`, `(director)`,
  `(professional council; stručno vijeće)`, `(professional team; stručni aktiv)`, `(parents' council; vijeće roditelja)`),
  `educator (odgajatelj)`, `child`, `user of services (korisnik usluga; parent)`, `adult education provider (organizator
  obrazovanja odraslih)` (`(formal)`, `(non-formal)` where the text says so), `adult learner (polaznik)`, `adult (odrasli)`,
  `adult education institute (Zavod za obrazovanje odraslih)` (RS; its `Examination Centre (Ispitni centar …)`), `expert
  commission (ekspertna komisija)`, `examination committee (ispitna komisija)`, `andragogical staff member (andragoški
  radnik)`, `head of the Department (šef Odjeljenja za obrazovanje)` (Brčko), `employment service` (Zavod za zapošljavanje);
  value keys `age_months_min`, `age_months_min_creche` / `age_years_max_creche` / `age_years_min_kindergarten`,
  `multiplier` (a fee as a multiple of the lowest net salary), `area_m2_per_learner_min`, `computers_per_learner_min`.
  The Brčko preschool law (MH-424) adds `preschool institution (assistant director; pomoćnik direktora)`, `appointing body
  (čl. 35 st. 2 and 3)` where a passive provision names none, `preschool employee (zaposlenik predškolske ustanove)`,
  `contractor (lice angažovano ugovorom o privremenim i povremenim poslovima)`; value keys `hours_min` / `hours_per_day_max`
  (the compulsory programme), `hours_per_week_direct_work`, `service_years_min` / `service_years_below` (staž of retained staff).
  The RS Zakon o predškolskom vaspitanju i obrazovanju (MH-423) defines "ustanove" (čl. 3 st. 3) as preschool institutions,
  primary schools, schools for children with developmental disabilities, centres for social work and social protection
  institutions: its norms say `institution (ustanova)` where the text says "ustanova" and `preschool institution` only for
  "predškolska ustanova"; further addressees are the act's own bodies (`educational staff member (vaspitno-obrazovni
  radnik)`, `assistant to the educator (saradnik za vaspitača)`, `extended stay leader (voditelj produženog boravka)`,
  `resource centre for inclusive education`, `playroom (igraonica)`, `Public Child Protection Fund (…)`); value keys
  with `_above` are exclusive lower bounds ('više od': `work_experience_years_above`, `hours_per_day_above`,
  `absence_days_above`, `groups_above`), `priority_rank` and `level` order the items of a ranked list.
  In the RS Zakon o srednjem obrazovanju i vaspitanju, the second `čl. 173a` (92/20) has ids
  `#cl-173a.2`, `#cl-173a.3`, … with `article` `čl. 173a`, and a condition naming it ("second čl. 173a, inserted by
  92/20"); the first (59/26) keeps `#cl-173a`. The state framework laws' lists of principles and aims are one norm per item.

- Education bylaws (MH-145: the thirteen RS bylaws under the Zakon o srednjem obrazovanju i vaspitanju and the three state
  acts of the Agency for Development of Higher Education and Quality Assurance) use the MH-144 addressees and the bylaw
  conventions of MH-70, MH-76, MH-113 and MH-126 (Cyrillic quotes stay Cyrillic, copied from `articles.jsonl` by script
  because several texts mix in Latin look-alike letters; terms in parentheses transliterated; passive provisions name the
  body that acts, with a condition that the text names none; the contents of a form, register, record, contract or
  diploma one norm on the paragraph with a `covered` record where its items have no `tač.` form; duties, powers,
  prohibitions, documents to submit and alternative cases one norm per item). Examinations: `examination board (ispitni
  odbor)` (the final and matura examinations) with `(president; predsjednik ispitnog odbora)`, `(secretary; sekretar
  ispitnog odbora)`, `examination board member`; `examination committee (ispitna komisija / komisija za polaganje ispita)`
  with `(president)`, `(examiner; ispitivač)`, `(permanent member; stalni član)`, `examination committee member`; `teacher
  (on duty; dežurni nastavnik)`, `teacher (mentor; nastavnik-mentor)`, `teacher (subject teacher; predmetni nastavnik)`,
  `pupil (regular; redovan učenik)`, `pupil (final grade)`, `pupil (music performer; muzički izvođač)`, `pupil (music
  associate – theorist; muzički saradnik – teoretičar)`; the parts of an examination as addressees of definitions
  (`matura examination (maturski ispit)`, `matura work`, `oral examination`, `examination slip (listić)`). Staff and work:
  `teacher (<kind of school or post>)` (`teacher (gimnazija; nastavnik)`, `teacher (practical teaching; master craftsman or
  specialist)`, `teacher (head of a subject teachers' group; rukovodilac stručnog aktiva)`, `teacher (mentor to a trainee;
  mentor pripravniku)`), `professional associate (coordinator of practical training; koordinator praktične nastave)`,
  `(social worker; socijalni radnik)`, `(special educator and rehabilitator; defektolog / specijalni edukator i
  rehabilitator)`, `school employee (worker outside teaching; radnik van nastave)`, `school (satellite class; područno
  odjeljenje)`, `work standards (standardi rada)`, `pedagogical norms (pedagoški normativi)`, `professional-pedagogical
  supervision (stručno-pedagoški nadzor)`. Hiring and dual education: `selection committee (komisija za prijem radnika)`
  and `selection committee member`, `job applicant (kandidat)`, `issuer of the certificate of service`, `mentor (mentor)`,
  `pupil (in the dual system or practical training at an employer)`, `employer (poslodavac)`, `Chamber of Commerce
  (Privredna komora Republike Srpske)`, `Union of Employers (Unija poslodavaca Republike Srpske)`, `Chamber of Crafts and
  Entrepreneurship (Zanatsko-preduzetnička komora Republike Srpske)`; documentation: `form (Obrazac broj N)` for a form's
  printed specification (modality `definition`), `Register (Registar)`, `accreditation agency (authorised person;
  ovlaštena osoba)`, `religious community (nadležna vjerska zajednica)`. Further value keys: `points` / `points_min` /
  `points_max` (a scored hiring criterion, per `period_months` of service where the text says so), `priority_rank` (tie-break
  orders), `absence_hours_min` / `_max` / `_above` (unexcused lessons for a conduct grade), `percent_above`, `grade`,
  `grade_completed`, `decimals`, `fraction_min` ("2/3", a quorum), `duration_lessons`, `duration_minutes_max`,
  `period_weeks_min` / `period_days_min` (an examination period's earliest start after teaching ends), `period_school_years`,
  `deadline_date_august`, `count_above_pupils` / `count_above_candidates` (slips printed beyond the number of pupils),
  `count_per_day_max`, `count_per_week_max`, `pupils_per_day_max`, `preparation_hours_per_lesson` (40-hour week rulebook čl. 5),
  `hours_per_week_per_school_max`, `hours_per_year_teaching_weeks_min`, `lessons_per_week_increase_max`, `hours_per_week_options`
  (a string, "20 or 40"), `accounting_classes` / `accounting_classes_min` (obračunska odjeljenja of the financing rulebook) and
  staffing as `<post>_count` (`cleaner_count`, `staff_count_per_accounting_class`), `work_time_percent` (a post's share of full
  time), `pupils_per_post`, `<item>_count` for equipment (Uredba čl. 9: `computers_count`, `video_projectors_count`, …),
  `format_mm` (a string, "250 x 353"), `page_count`, `paper_weight_g_per_m2`, `emblem_diameter_mm`. The work standards of
  teachers and professional associates (75/23 čl. 5–11) are one `definition` norm per key task (sub-items "1." of each `tač.`,
  further norms on the item), not obligations: čl. 4 st. 2 calls them a generic framework that does not cover all specific
  duties; their competences are in Prilog 1, not ingested. The state Agency's accreditation criteria, printed after the
  signature as the entry `Kriteriji` (no id form), are one norm per criterion point on `čl. 1 st. 2`, the paragraph that
  makes them part of the decision (`#cl-1-2.2` …, in criteria order): the quote is that paragraph's sentence, the only text
  `check_norms.py` accepts there, and the point's own words are kept verbatim in a condition "Kriteriji, criterion N
  (<title as printed>), point M, verbatim: '…'" (copied by script and checked against the entry). Every norm of the RS Uredba o
  pedagoškim normativima (4/11, adopted under the 74/08 law) carries the condition that it applies under the 2018 law's čl. 175
  only so far as it is not contrary to that law, and a second condition naming the 2018 article it was compared with and the
  result ("not contrary", "possibly contrary …", or no provision found); only čl. 12 item а (religious communities set the
  norms of religious schools, against the 2018 law's čl. 16 st. 2) was found possibly contrary. Cyrillic lettered items (а),
  б), …) have no `tač.` form and are further norms on the article. Provisions an amending rulebook inserted or changed (58/24,
  74/22, 70/23, 80/25) carry "inserted by" / "as amended by" / "as replaced by" with the gazette number and the day of entry
  into force, counted as each act says (the eighth day after publication); čl. 11 of the financing rulebook is read as
  corrected by the Ispravka 5/24. References printed wrongly are quoted as printed with a condition naming the provision
  meant (vocational matura rulebook čl. 26 → čl. 21, LINT-00071). Leads: `documentation/leads/mh-145-education-bylaws.md`.

- The state framework law on scientific research (MH-730: Okvirni zakon o osnovama znanstvenoistraživačke djelatnosti …
  Bosne i Hercegovine, Službeni glasnik BiH 43/09, Croatian edition: 'Članak', 'stavak') uses `ministry (Ministarstvo
  civilnih poslova BiH)`, `minister (ministar civilnih poslova BiH)`, `government (Vijeće ministara BiH)`, `council
  (Vijeće za znanost BiH)` and `council member (Vijeće za znanost BiH)`, `entities, cantons and Brčko District (entiteti,
  kantoni i Brčko Distrikt BiH)` where a duty falls on them as legal orders (čl. 12 st. 2, čl. 21), `competent research
  ministry (ministarstva odgovorna za znanstvenoistraživačku djelatnost u entitetima, kantonima i Brčko Distriktu)` (čl. 14),
  `research organisation (znanstvenoistraživačka organizacija)`, `project coordinator`; the proposers of čl. 10 st. 3 each
  get a `competence` norm with `count`. The principles (čl. 3 st. 2), aims (čl. 7), the Council's competences (čl. 11
  st. 1) and the co-financing plan's items (čl. 17 st. 2) are one norm per item; the results of research (čl. 5 st. 1)
  one norm. Keys `count_members`, `count_president`, `count_per_year`, `count_per_year_min`.

- The Ministry of Civil Affairs' instructions on scientific research (MH-886: Službeni glasnik BiH 47/12 (two), 17/15, 10/18)
  use `competent research ministry (…)` with the instruction's own words, `candidate for appointment (as research associate
  (naučni saradnik))` and likewise for the other titles, `candidate for appointment (re-election; reizbor)`, `research
  organisation (naučna organizacija; applicant for entry in the register)`, `author of a scientific publication`, and
  `research work (R11)` for a row of a table of points: one norm per row, its quote the row as transcribed. Keys `points_min`,
  `points_min_table_1`, `points_min_table_2`, `points_group_1` to `points_group_3` (the groups of sciences of čl. 5),
  `share_percent`, `count_authors*`, `count_per_month_min`. An annex that is a classification gets no norms.

- State bylaws on experts for accreditation and minimum standards (MH-3173: Službeni glasnik BiH 22/23 (three acts); 100/11, 26/19, 36/26) use the Agency's forms of MH-3163
  (`accreditation agency (Agencija za razvoj visokog obrazovanja i osiguranje kvaliteta, HEA)`, `…, HEA; director; direktor)`), `commission for choosing experts (Komisija za izbor stručnjaka)` with `(…; president; predsjednik)` and
  `(…; secretary; sekretar)`, `member of the commission for choosing experts (…)`, `expert commission (Komisija stručnjaka)`, `expert (<category>)`, `candidate for expert (kandidat na javnom konkursu)`. 'Treba' is an `obligation` with
  "(treba)" in the action; a part titled 'Preporuka' is a `permission` ("is recommended to …") with a condition saying so. Keys `age_years_below`, `grade_average_min` with `grade_average_min_scale_5`, `reelections_max`, `period_years` (also of an accreditation).

- RS laws on scientific research and on innovation (MH-3126: Zakon o naučnoistraživačkoj djelatnosti i tehnološkom razvoju
  6/12, 33/14, 66/18, 84/19; Zakon o inovacionoj djelatnosti 62/25; Serbian Cyrillic) use the MH-730 forms with the ministry and
  minister as each law names them, `council (Republički savjet za nauku i tehnologiju)`, `research organisation (public; javna
  naučnoistraživačka organizacija)`, `research institute (…)`, `research and development institute (…)`, `research centre (…)`,
  `virtual research institute (…)`, `scientific association (naučno udruženje)`, `scientific council (naučno vijeće)`, `title
  committee (…)`, `Commission for acquiring scientific titles (…)`, `candidate for the title of …`, `organisation in the Register
  (organizacija)`. Innovation: `Innovation Fund (…)` with `(governing board; upravni odbor)` and `(director; direktor)`,
  `innovation entity (inovacioni subjekat)`, `innovation infrastructure entity (…)`, `beneficiary of the Fund (…)`. Value keys:
  `count_min_scientific_title`, `count_min_research_associate`, `grade_average_min` with `grade_average_min_scale_5` ('8,0 или
  3,5'), `election_periods_min`, `fraction_min` / `fraction_max_employed`, `deadline_day` ("03-31", a day of every year).

- RS laws and bylaws on quality assurance and the Agency for Higher Education, and on titles (MH-3163: Zakon o Agenciji za visoko obrazovanje 42/24;
  Zakon o zvanjima 33/14, 63/14; the Agency's rulebooks 56/25, 24/26, 19/26) use `accreditation agency (Agencija za visoko obrazovanje Republike
  Srpske)` with its organs after a semicolon (`…; director; direktor)`, `…; governing board; upravni odbor)`, `…; Accreditation Council;
  Akreditacijsko vijeće)`, `…; Appeals and Complaints Committee; Odbor za žalbe i prigovore)`, `…; coordinator; koordinator akreditacije)`), `review
  commission (Komisija recenzenata)` (initial accreditation), `expert commission (Komisija stručnjaka)` (accreditation), `reviewer (recenzent)`,
  `accreditation agency (Agencija za razvoj visokog obrazovanja i osiguranje kvaliteta, HEA)` for the state one, `holder of a foreign higher education
  qualification (…)`, `applicant for recognition (…)`, `person who completed a … study of the … cycle` and `holder of a title` (titles). 'Work permit'
  is dozvola za rad. Value keys: `level_min`, `share_min_level_2` / `share_above_level_3` / `count_min_level_1` (levels at which standards are met),
  `count_academic`, `count_business`, `count_students` (composition), `ects_credits_total`, `semesters_min`, `extension_days_max`, `report_age_years_max`;
  a deadline before an event has `deadline_from` "counted back from …". What a rulebook is to prescribe is one norm per paragraph.

- RS bylaws on higher education (MH-3469: 64/21, 71/21, 88/21, 102/21; text in `scripts/corpus/rs_higher_education_bylaws_norms.txt`) use the forms of MH-144 and MH-3163 and `ministry (Ministarstvo za naučnotehnološki razvoj, visoko obrazovanje
  i informaciono društvo RS)`, `ministry (person authorised to keep the Register; …)`, `higher education institution (founding a private university)`, `(private)`, `(public)`, `Register of higher education institutions (…)`, `student register (matična
  knjiga studenata)`. Documents to enclose are one norm per indent, "(Standard 6) …" at the start of `action`; the contents of a register or permit one norm with a `covered` record. The nomenclature (64/21 Prilog 1) has one norm per field, its
  disciplines with their codes in `action`, since the area and field decide how many areas an institution covers. An annex form has one norm per section and footnote; request forms with numbered rows (71/21) are described in a condition of
  the article that prescribes them, as citing them would ask for a norm on each row. Keys: `disciplines_count`, `matching_programmes_min`, `reference_period_years`, `references_max`, `data_count`, `form_data_count`, `format_cm`.

- Treaties on the recognition of qualifications (MH-3169, the Lisbon and the Global Convention). A duty worded 'svaka članica / država potpisnica' is an `obligation` of `state party (država članica)`; a rule on how
  applications are decided that names the deciding body, or is passive ('odluke o priznavanju donose se …'), one of `competent recognition authority (nadležno tijelo za priznavanje)`. Others: `applicant for recognition (podnosilac
  zahtjeva)`, `holder of a foreign qualification (nosilac kvalifikacije)`, `national information centre (…)`, `ENIC Network (…)`, `depositary (depozitar)`, `competent authorities of the components of a state party (…)`. Duties to recognise carry
  'except where a substantial difference …' as a condition; the alternative ('dovoljno je … omogućiti procjenu') is a `permission` of the state. Where the print departs from the English text, `action` or the condition names the difference.
  Cyrillic points 'а)' have no `tač.` form: further norms on the paragraph, the Latin label in `action`. The day of entry into force for BiH stands in `validity` with evidence `gazette`, the treaty database as `source`.
  Value keys: those of `human-rights.md`, and `consequences_min`, `outcomes_min`, `representatives_per_party`, `member_states_min`.

- Regional agreements on higher education (MH-3170: the Western Balkans agreements of 2022 and 2024; text in `scripts/corpus/western_balkans_education_norms.txt`) use `state party (strana)` for a duty of the parties, and the
  institution itself where the text commands it: `higher education institution` (`(public)`), `recognition centre (ENIC/NARIC centar; in BiH CIP)`, `institution in a party (ustanova u strani)`, `recognition authority (nadležni organ)`
  for the passive of the 30 days, `student (holder of a secondary education qualification from another party)`, `Joint Commission for … (Zajednička komisija)` with its full name, as there are two. The last condition of
  each norm but the final clauses says since when the agreement binds BiH. Value keys: `members_per_party`, `members_per_party_max`, `validity_days`, `recognition_days`, `waiting_days`, `reports_per_year`.

- Agreements on professional qualifications (MH-3171: the two CEFTA agreements; text in `scripts/corpus/cefta_qualifications_norms.txt`, one block for the articles both have) use `state party (strana)`, `receiving party (strana
  primalac)`, `issuing party (strana izdavalac / dodjelilac)`, `competent authority of the receiving party (nadležni organ)` and `… of the issuing party`, `applicant for recognition (podnosilac zahtjeva)`, `professional from another
  party (…)`, `appeal body (…)`, `professional association or organisation (…)`, `Joint Working Group on the Recognition of Professional Qualifications (Zajednička radna grupa, JWGRPQ)`. A document that may be asked for is a `permission` of the authority.
  Annexes are cited whole (`Aneks I`), and `action` opens with the place: '(čl. 1 st. 2) …'. What a basic study must contain or how long it lasts is an `obligation` of `higher education institution`, since čl. 2 st. 4 commands it to align its programmes; specialist
  training, exemptions and the issue of evidence are an `obligation` or `permission` of the `state party`. Each speciality of a list is one norm. Value keys: `study_years_min`, `hours_min`, `training_years_min`, `training_months_min`,
  `theory_fraction_min`, `clinical_fraction_min`, `fraction_max`, `full_time_years_min`, `traineeship_months_min`, `consecutive_years_min` with `reference_period_years`, `languages_max`, `waiting_months`.

- State acts on the Agency for preschool, primary and secondary education, on diplomas and on the education of persons granted international protection (MH-3172:
  88/07; 86/09 with 39/23; 42/17) use `Agency for Pre-primary, Primary and Secondary Education (…, APOSO)` with its organs after a semicolon (`…; Board; Odbor Agencije)`, `…; Board
  member; član Odbora)`, `…; director; ravnatelj)`), `higher education institution (accredited; …)` where the text says so, `diploma supplement (dodatak diplome)`, `form (Aneks I, …)`,
  and for 42/17 the asylum law's names with `person granted international protection (…; čl. 5)`, `child granted international protection (…)`, `… or the legal guardian (…)`,
  `authorities competent under čl. 3 (…)`. The supplement's contents (čl. 10 st. 3) are one norm per section 1. to 8., every field in the action; Aneks I has norms only where it
  departs from čl. 10; Aneks II has one norm per field, "(Field 4.5) …" at the start of `action`. Value keys: `count_per_constituent_people`, `count_others`,
  `count_votes_per_constituent_people_min`, `count_deputies`.

- RS bylaws on primary schools and adult education (MH-3465: 70/23, 72/23, 74/23, 83/24; 50/23 (two), 51/23 (two); text in `scripts/corpus/rs_school_bylaws_norms.txt`) use the forms of MH-144, MH-145 and MH-418,
  and `candidate for appointment (school board member; …)`, `election commission (izborna komisija; of the school's workers)`, `school (school professional team; stručni tim škole)`, `teacher or professional associate (trip leader; stručni vođa
  puta)`, `tourist agency (turistička agencija; ponuđač)`, `carrier (prevoznik; ponuđač)`, `selection committee (…)` with the committee's own name, `adult education institute (person authorised to keep the Register; …)`, `public document (javna
  isprava)` for the look of a certificate. The contents of a competition, call, certificate or register are one norm with every item in `action` and a `covered` record. 'Treba da' is an `obligation` ("'treba da'" in the condition). A threshold
  of participation ('ako prisustvuje najmanje 50%') is an `obligation` "only if". Value keys: `newspapers_min`, `document_age_months_max`, `fraction_above` ('natpolovična većina'), `count_per_member`, `count_paying_pupils`, `deadline_hours`,
  `deadline_days_min` (a competition open at least so long); a deadline before an event has `deadline_from` "counted back from …".

- Standards of the RS Agency for Higher Education (MH-3467: Službeni glasnik RS 73/26, three decisions; text in `scripts/corpus/rs_higher_education_standards_norms/`) use the forms of MH-144 and MH-3163. A guideline in the present tense ('Visokoškolska ustanova
  obezbjeđuje …') is an `obligation` of `higher education institution`; 'treba' stands as "(treba)" in the action; 'preporučuje se' is a `permission` ("is recommended …") with a condition saying so. Points are cited `Prilog tač. 5.1.6` (`Prilog I tač. 6.3`); a statement of a standard or requirement,
  printed without a number, is cited by the entry alone and named at the start of `action` ("(Standard 4) …", "(Requirement 2.3) …"). The last condition of each norm names the set of standards it comes from. Further addressees: `teacher (at a higher education institution; nastavnik)`, `associate (…; saradnik)`,
  `person elected to a scientific title (…)`, `higher education institution (partner in a joint study programme)`. Value keys: `students_per_group_max_lectures` / `_exercises` / `_laboratory` / `_experimental` / `_preclinical` / `_clinical` (and `students_per_group_min_…`) with `tolerance_percent`; `lessons_per_week_average`,
  `lessons_per_year_average`, `area_m2_per_student_min`, `area_ha_min`, `percent_about_<group of courses>` ('oko'), `percent_min_lectures`, `per_students` (one unit for every N students), `staff_min`, `interval_years_max`, `hours_per_ects_credit`.

- Statute and bylaws of the RS Agency for Higher Education, and the List of titles (MH-3468; text in `scripts/corpus/rs_higher_education_agency_norms.txt`) use the forms of MH-3163, with `… member` after an organ or body for its member, `…; governing board;
  president; …)`, `…; coordinator of the thematic evaluation; …)`, `employee of the Agency (zaposleni / radnik Agencije)`, `candidate for appointment (<post> of the Agency)` for a condition of appointment (an `obligation`), and the thing itself for a definition (`seal of the
  Agency`, `fee for …`, `work norm of …`, `Register …`). A provision that repeats the law has the law's article in `refs`; where it departs from the law, a condition says what the law has. Bylaws made under the repealed 67/20 carry on each norm the condition of 42/24
  čl. 59 st. 4. A list of titles by field, cycle and ECTS has one `definition` per field, cycle and number of credits (`Prilog 1 tač. 3.4`, `#prilog-1-t3-4.2`), the titles in the quote. Value keys: `amount_km_per_day`, `amount_km_per_day_max`, `percent` (a share of a
  fee), `working_days`, `count_programmes_max`, `ects_percent_above`, `outcomes_percent_above`, `deadline_days_min`, `interval_years_max`, `entry_into_force_days`, `activity_code`.
