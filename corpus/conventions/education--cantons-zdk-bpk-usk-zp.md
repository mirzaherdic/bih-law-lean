# Norm conventions: education: cantonal laws of Zeničko-dobojski, Bosansko-podrinjski and Unsko-sanski kanton and Županija Posavska

Part of `corpus/conventions/education.md`, which names the other parts; moved here word for word.

- Cantonal education laws (MH-148, the Unsko-sanski kanton laws on primary, secondary and higher education) use the
  MH-144 addressees, with the cantonal bodies named: `ministry (Ministarstvo obrazovanja, nauke, kulture i sporta USK)`,
  `government (Vlada USK)`, `Assembly (Skupština USK)`, `pedagogical institute (Pedagoški zavod USK)`, `council (Savjet za
  visoko obrazovanje)`, `educational inspector`, `canton` (the cantonal budget); further school organs follow the MH-144
  form (`school (assistant director; pomoćnik direktora)`, `school (secretary)`, `school (acting director)`), the school's
  kind `school (primary; osnovna škola)`, `school (secondary; srednja škola)`, `school (public)`, `school (private)`;
  `trainee teacher (pripravnik)`, `teaching assistant` (asistent u nastavi), `subject-teachers' group (stručni aktiv)`,
  `pupils' residence (dom učenika)`, `centre for pupils with developmental difficulties (centar)`; in higher education the
  organs `higher education institution (council of the organisational unit; vijeće organizacione jedinice)`, `(rector, or
  director of a college)`, `(dean, or director of the organisational unit)`, and `academic staff member (<title>)`
  (`academic staff member (docent)`, `(associate; asistent)`). Further value keys: `distance_km` (free transport),
  `duration_years` / `duration_weeks`, `period_years_min` / `period_months_max`, `reelection_count_max`,
  `election_periods_min`, `count_min_publications`, `count_min_books` and the like (selection conditions),
  `grade_average_min_alt` (an average on the other grading scale, "8,0 ili 3,5"), `prison_months_min` /
  `prison_months_max` (a conviction that bars employment), `lessons_per_day_max`, `lessons_per_week_max`. Lists that mix
  one- and two- or three-letter labels ("a)" … "z)", "aa)" … "hh)", "aaa)" … "hhh)") cite the one-letter items `tač. a` …
  `tač. z` (also "q)", "w)", "x)", "y)", which the primary law uses); the longer labels have no `tač.` form
  (check_norms): each such item is a further norm on the paragraph, the item named at the start of `action` ("(tač. aa)
  …") and its `quote` copied from the item's own words, so that `coverage.py` links it. The secondary law's čl. 164
  prints its paragraphs (1)–(4) and then (1)–(3) again: the second run is cited on `čl. 164` with a condition naming the
  printed paragraph. "Ovaj propis" in the secondary law means the law itself. Leads noticed while reading:
  `documentation/leads/mh-148-usk-education.md`. The canton's preschool, adult education and University laws (MH-422) follow the same forms: `preschool
  institution` (predškolska ustanova; `(public)`, `(private)`, and its organs `preschool institution (director; direktor)`,
  `(governing board; upravni odbor)`, `(supervisory board; nadzorni odbor)`, `(professional council; stručno vijeće)`,
  `(professional group; stručni aktiv)`, `(parents' council; vijeće roditelja)`, `(secretary)`), `preschool institution
  employee (zaposlenik)`, `educator (odgajatelj)`, `playroom (igraonica)`, `child (<group>)`; `adult education provider
  (organizator obrazovanja odraslih)`, `adult learner (polaznik)`, `expert commission (ekspertna komisija)`, `Adult
  Education Council (Vijeće za obrazovanje odraslih)`; `University (Univerzitet u Bihaću)` and its organs `University
  (governing board; Upravni odbor)`, `(senate; Senat)`, `(rector; rektor)`, `(vice-rector; prorektor)`, `organisational
  unit (council; vijeće)`, `organisational unit (dean, or director; dekan/direktor)`, `founder (Skupština USK)`. Provisions
  of the University law that 25/17 or 19/25 changed carry a condition "as amended by" / "as replaced by" / "inserted by"
  the amending law with its entry into force. Further value keys: `year_of_life` (`_min`, `_max`), `age_months_min`,
  `hours_total`, `hours_per_day_min` / `_max`, `first_half_from` … `second_half_until` (the pedagogical year's halves),
  `count_from_founder` and the like (a board's members by who appoints them), `ects_credits_min`, `diameter_mm`,
  `founded_on`, `fraction_min` (a string, "1/3"), `education_level_max`, `grade_min` / `grade_max`, `lessons_min`. Leads:
  `documentation/leads/mh-422-usk-education.md`.
  The canton's laws on scientific research and on the recognition of foreign educational qualifications (MH-428, both
  4/21) add `council (Savjet za nauku)` (and `… member`, `… president`), `research institute (naučnoistraživački
  institut; as an organisational unit or as an institution)` and its organs `research institute (council; vijeće)`,
  `(director)`, `(acting director)`, `(professional service; stručna služba)` (written `research institute as an
  institution (…)` where the provision concerns only the institute founded as an institution), `founder (osnivač) of a
  research institute as an institution`, `registrar commission (komisija matičara)`, `professional commission (stručna
  komisija)`, `research staff member (naučnoistraživačko osoblje)` with its title in English (`(scientific adviser)`,
  `(senior research associate)`, `(research associate)`, `(professional adviser)`, `(senior professional associate)`,
  `(professional associate)`: naučni savjetnik … stručni saradnik), `candidate for <title>`; and `recognition authority
  (nadležni organ za priznavanje)` (the Ministry or the higher education institution, čl. 9 and 16), `applicant
  (podnosilac zahtjeva)`, `holder of a foreign educational document`. Further value keys: `percent_min_doctors` /
  `percent_min_masters` (an institute's staff or council), `share_members` (a string, "1/3"), `count_min_papers`,
  `period_months_min_exclusive` ('dužem od tri mjeseca'), `consecutive_terms_max`, `deadline_days_comment` (a second
  time limit in one sentence, for the comment), `applies_until`. Leads: `documentation/leads/mh-428-usk-research-recognition.md`.

- The Unsko-sanski kanton law on student standard and rulebook on pupils' homes (MH-3563: 8/18 with 19/25; 3/18; text in `scripts/corpus/usk_student_standard_norms.txt`) use the MH-148 and MH-422 bodies and
  `institution of student standard (ustanova studentskog standarda)` with its organs (`(governing board; upravni odbor)`, `(director; direktor)`, `(acting director; …)`, `(competition commission; …)`), `student centre (studentski centar)`, `student
  hall of residence (studentski dom)`, `founder (osnivač) of an institution of student standard`, `institution employee (uposleni)`, `Students' Union (Unija studenata Univerziteta u Bihaću)`, `student organisation (studentska organizacija)` with
  `(president; …)` and `(member; …)`, `students' representative (…)`, `election commission (izborna komisija)`, `complaints commission (komisija za prigovore)`, `inspector (inspektor za visoko obrazovanje)`; `pupils' residence (dom učenika)` with
  `(educators' council; …)` and `(ranking commission; Komisija)`, `school or pupils' residence (…)` where the text says 'škola/dom'. A bar to an appointment is a `prohibition` of the candidate; a breach of duty by students or employees one
  `prohibition` per item. Value keys: `meals_per_day`, `year_repetitions`, `insurance_years_min`, `service_years`, `absence_days_min`, `income_percent_max`, `place_max`. Leads: `documentation/leads/mh-3563-usk-student-standard.md`.

- Cantonal pedagogical standards (MH-435, the USK Pedagoški standardi i normativi za predškolski odgoj i obrazovanje) use the MH-148 and MH-422 addressees and cite chapters as articles (`čl. IX st. 2`, `čl. VIII st. 1 tač. a`; ids `#cl-IX-2`, `#cl-VIII-1-ta`); the unnumbered paragraph 31/21 added after chapter XII st. (9) is cited on `čl. XII` with a condition naming it. Further addressees: `nursery (jaslice)`, `preschool institution (kindergarten; dječji vrtić)`, the institution's posts `preschool institution (coordinator; koordinator)`, `(secretary-cashier; sekretar-blagajnik)`, `(bookkeeper; knjigovođa)`, `preschool institution employee (economist; ekonom)` and the other technical posts, `nurse (medicinska sestra/tehničar)`, `professional associate (pedagogue; pedagog)`, `(psychologist)`, `(social worker)`, `(speech therapist-audiologist; logoped-audiolog)`, `(assistant in the educational process; pomoćnik u odgojno-obrazovnom procesu/asistent)`, `health worker (zdravstveni radnik)`, `body adopting a preschool programme`. A staffing table is one norm per row, each post a value `<post>_count` (a fraction is a share of a post: `paediatrician_count: 0.03`) with the groups or children it serves (`groups`, `groups_min` / `groups_max`, `children`, `area_m2`); a group-size table one norm per row (`count`, `count_min`, `count_max`, and `count_mild_difficulties`, `count_severe_difficulties` with their `_min` / `_max` for a group that includes a child with difficulties); a table of weekly hours one norm on the paragraph, the tasks in `action`, `hours_per_week` and the larger items as `hours_per_week_<task>`, with a condition where the hours listed do not add up to the total printed. Further keys: `area_m2_per_child_indoor_min` / `_outdoor_min`, `age_years_above`, `year_of_life`, `hours_total_min`, `period_school_years_max`, `reduction_count`, `meals` with `programme_hours` (`_min`, `_max`, `_above`), `temperature_c` (`_min`, `_max`), `water_temperature_c`, `air_changes_per_hour`, `air_speed_m_per_s_max`, `fraction` (a string, "2/3"), `education_level`, `work_experience_years_above` / `_below`. Provisions an amending act changed carry "as amended by" / "as replaced by" / "inserted by" with its gazette number and day of entry into force (all three entered into force on adoption).

- Cantonal education laws of Županija Posavska (MH-157: Zakon o osnovnom školstvu and Zakon o srednjem školstvu, 12/19 –
  prečišćeni tekst with later amending laws, and Zakon o visokom obrazovanju 1/10, 4/11; Croatian, ijekavian) use the
  MH-144 and MH-148 addressees with the canton's bodies named: `ministry (Ministarstvo prosvjete, znanosti, kulture i
  sporta Županije Posavske)` (the older text says "športa"), `minister`, `government (Vlada Županije Posavske)`,
  `Assembly (Skupština Županije Posavske)`, `canton (Županija Posavska; its budget)`, `pedagogical institute (Zavod za
  školstvo)`, `local self-government unit (municipal/city council; Općinsko/Gradsko vijeće)`, `local self-government
  unit (municipal/city administration body for education; Općinsko/Gradsko tijelo uprave)`, `employment service (Služba
  za upošljavanje Županije)`; school organs in their Croatian names (`school (director; ravnatelj)`, `school (school
  board; Školski odbor)`, `school (teachers' council; Učiteljsko / Nastavničko vijeće)`, `school (class council;
  Razredno vijeće)`), `teacher (učitelj)` in primary and `teacher (nastavnik)` in secondary schools, `teaching assistant
  (asistent u nastavi)`, `pupils' residence (učenički dom)`; in higher education `higher education institution
  (visokoškolska ustanova)`, `university (sveučilište)`, `college (visoka škola)` and the organs `(governing board;
  upravni odbor)`, `(senate; senat)`, `(rector, or director of a college; rektor / ravnatelj visoke škole)`,
  `organisational unit (ustrojbena jedinica)` with its `(council; …vijeće)` and `(dean, or director; dekan /
  ravnatelj)`, `students' representative body (studentsko predstavničko tijelo)`, `registrar commission (povjerenstvo
  matičara)`, `expert commission (ekspertno povjerenstvo)`. The school laws number no paragraph: `čl. N st. P` is the P-th entry of `paragraphs`, as the acts
  cite them ("stavak 3. ovoga članka"); `scripts/corpus/zp_education.py` reads the paragraphs from the justified layout.
  Articles printed "Članak 2.a" have the id `čl. 2a`. Provisions an amending law wrote or changed carry "as amended by"
  / "as replaced by" / "inserted by" with its gazette number and day of entry into force; paragraphs it only renumbered
  carry none. "Ovoga Zakona" in an article an amending law inserted is read as that amending law (a deadline counted
  from its entry into force). Leads noticed while reading: `documentation/leads/mh-157-zp-education.md`.
  The canton's Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj (8/08, 10/16, 11/22, 6/26) and Zakon o
  obrazovanju odraslih (10/19, 4/26) (MH-528) number their paragraphs '(1)', so `st. P` is the printed number; they use
  the MH-418 addressees with the canton's bodies above, `preschool institution (governing board; Upravno vijeće)` (the
  'Upravni odbor' until 6/26), `local self-government unit (municipal/city administration body for education;
  Općinska/Gradska služba nadležna za odgoj i obrazovanje)`, `cantonal ministry of health`, `adult education provider
  (formal; organizator formalnog obrazovanja odraslih)`, `programme deliverer (izvođač programa)`, `Chamber of Commerce
  (Gospodarska komora Županije Posavske)`, `Tripartite Advisory Council (Tripartitno savjetodavno vijeće)`. List labels
  printed out of step with the items (8/08 čl. 20 st. 2, Word's numbering; 6/26's čl. 28 st. 3) stay as printed: the
  first line of a split item carries the item's norm, the next label's line a norm on what it completes. Value keys
  `age_years_above`, `work_experience_years_above` / `_below` (exclusive bounds), `level_max` (a level of education).
  Leads: `documentation/leads/mh-528-zp-preschool-adult.md`.

- Županija Posavska laws on education inspection, recognition, textbooks and research, and the textbook standard (MH-3525: 5/01; 8/17; 1/10 with 7/24;
  17/25; 9/24 with 7/25, 3/26; text in `scripts/corpus/zp_education_other_norms.txt`) use the MH-157 bodies and the forms of MH-795 (inspection), MH-428
  (recognition, research), MH-865 (textbooks) and MH-3506 (standard). Inspection: `supervised institution (director; ravnatelj)`, `(chair of the school
  board; …)`, `(employee; zaposlenik)`; points '(1)' are `tač. 1`, dashes norms on the paragraph ('(indent 3) …'); the fixed fine on the spot is `fine_km`,
  the compelling penalty `amount_km_max`. Recognition: `recognition authority (Ministry, or the expert body …)` for a passive that leaves open who
  acts, `foreign educational qualification (…)`, `holder of the qualification (nositelj kvalifikacije)`. Research: `research institute (…; as an
  organisational unit or as an institution)` only where the text means both, else `research institute as an institution (…)`; `expert commission
  (ekspertno povjerenstvo)`, `special expert commission (…)`, `professional commission (stručno povjerenstvo)`. Second paragraph '(2)' of 1/10 čl. 15
  is cited on `čl. 15` with a condition. Value keys: `functions_min`, `functions`, `mass_kg_max_grades_1_4` (and so on), `projects_max`, `plan_years`,
  `count_min_doctors`, `count_min_masters`. Leads: `documentation/leads/mh-3525-zp-education-laws.md`.

- Cantonal education laws of Zeničko-dobojski kanton (MH-175: Zakon o osnovnoj školi 3/18 and Zakon o srednjoj školi
  9/17, each as published, and Zakon o visokom obrazovanju 12/22 with the authentic interpretation 15/24 and the
  amending laws 5/25, 12/26 and 19/26 applied; Bosnian, Latin) use the MH-144 and MH-148 addressees with the canton's
  bodies named: `ministry (Ministarstvo za obrazovanje, nauku, kulturu i sport ZDK)`, `minister`, `government (Vlada
  Kantona)`, `Assembly (Skupština Kantona)`, `canton (Kanton; its budget)`, `pedagogical institute (Pedagoški zavod)`,
  `local self-government unit (općina/grad)` and its `(municipal/city council; općinsko/gradsko vijeće)`, `educational
  inspector (kantonalni prosvjetni inspektor)` or `inspection (nadležna inspekcija)` as the text says; school organs
  `school (director; direktor)`, `school (acting director; vršilac dužnosti direktora)`, `school (school board; školski
  odbor)`, `school (teachers' council; nastavničko vijeće)`, `school (class council; odjeljensko vijeće)`, `school
  (subject-teachers' group; stručni aktiv)`, `school (parents' council; vijeće roditelja)`, `school (pupils' council;
  vijeće učenika)`, `school (secretary)`, the kind `school (primary; osnovna škola)`, `school (secondary; srednja
  škola)`, `school (public)`, `school (private)`; `teacher (nastavnik)`, `teacher (class teacher; razrednik)`,
  `professional associate (stručni saradnik)`, `associate (saradnik)`, `trainee teacher (pripravnik)`, `volunteer
  (volonter)`, `mentor`, `school employee (radnik škole)`, `pupil`, `pupil (with special educational needs)`, `adult
  learner (polaznik)`, `parent` (roditelj-staratelj-usvojitelj), `founder (osnivač)`, `pupils' residence (dom učenika)`,
  `employer` (practical training); in higher education the MH-148 forms: `higher education institution
  (visokoškolska ustanova)`, `higher education institution (public)`, `(private)`, `university`, `college (visoka
  škola)`, `faculty`, `academy`, the organs `(governing board; upravni odbor)`, `(senate; senat)`, `(rector; rektor)`,
  `(director of a college; direktor visoke škole)`, `(vice-rector; prorektor)`, `(dean; dekan)`, `organisational unit
  (teaching and research council; naučno-nastavno vijeće)`, `organisational unit (chair; katedra)`, `academic staff
  member (<title>)` (`(full professor; redovni profesor)`, `(associate professor; vanredni profesor)`, `(docent)`,
  `(senior assistant; viši asistent)`, `(assistant; asistent)`, `(lector; lektor)`), `student`, `student (first
  cycle)`, `student (part-time; vanredni student)`, `students' representative body (studentski parlament/predstavničko
  tijelo)`, `candidate for enrolment`, `candidate for appointment`, `selection committee (komisija za izbor)`,
  `accreditation agency (HEA)`, `Rectors' Conference`, `student centre (studentski centar)`. Lists lettered "a)" … "z)"
  are cited `tač. a`; a list that goes on with two-letter labels ("aa)", "ab)" … "am)", primary law čl. 3) has no `tač.`
  form: every item is a further norm on the paragraph, the item named at the start of `action` ("(item ab) …"), its
  quote copied from the item. Lists printed "a.", "b." (secondary law) or with dashes have no `tač.` form either and get
  one norm per item the same way. 12/22 prints some paragraphs with no number among numbered ones (čl. 57 ¶3) or in
  articles of unnumbered paragraphs (čl. 138: `st. 1`, `st. 2` by position). Provisions an amending law wrote, changed or
  inserted carry a condition "as amended by 5/25" / "as replaced by 5/25" / "inserted by 12/26" (entry into force: 5/25
  on 2025-04-15, 12/26 on 2026-06-06, 19/26 on 2026-09-12); paragraphs only renumbered carry none. Penal provisions
  follow MH-119; a transitional provision carries its period as a condition.
- Cantonal preschool, adult education and research laws of Zeničko-dobojski kanton (MH-744: Zakon o predškolskom
  odgoju i obrazovanju 12/26, Zakon o obrazovanju odraslih 5/14 with 13/18, Zakon o naučnoistraživačkoj djelatnosti 11/17
  with 16/22; Bosnian, Latin) use the MH-175 cantonal bodies (`ministry (Ministarstvo za obrazovanje, nauku, kulturu i
  sport ZDK)`, `minister`, `government (Vlada Kantona)`, `Assembly (Skupština Kantona)`, `canton (Kanton)`, `pedagogical
  institute (Pedagoški zavod)`) with the MH-418/MH-422 preschool and adult education addressees and the MH-428 research
  ones. Preschool: `preschool institution (predškolska ustanova)`, `(public; founded by a city or municipality)`, its
  organs `preschool institution (director; direktor)`, `(acting director; vršilac dužnosti direktora)`, `(governing board;
  upravni odbor)`, `(professional council; stručno vijeće)`, `(professional group; stručni aktiv)`, `(professional team;
  stručni tim)`, `(parents' council; vijeće roditelja)`, `preschool institution employee (radnik predškolske ustanove)`,
  `educator (odgajatelj)`, `carer (njegovatelj)`, `professional associate (stručni saradnik)`, `trainee (pripravnik)`,
  `coordinator of the compulsory programme (koordinator)`, `founder (osnivač) of a preschool institution`, `local
  self-government unit (city or municipal council; gradsko/općinsko vijeće)` and `(executive organ; izvršni organ
  grada/općine)`, `directors' group (aktiv direktora)`, `special preschool institution (posebna predškolska ustanova)`,
  `school (primary; osnovna škola)` (the compulsory programme), `educational inspector (Inspekcija za oblast obrazovanja
  Ministarstva)`, `parent (roditelj-staratelj)`, `user of services (korisnik usluga; parent)`, `child`. Adult education:
  `adult education provider (organizator obrazovanja odraslih)`, `adult education institution (ustanova za obrazovanje
  odraslih)`, `adult education centre (centar za obrazovanje odraslih)`, `founder (osnivač) of an adult education centre`,
  `Adult Education Council (Vijeće za obrazovanje odraslih)`, `andragogical staff member (andragoški zaposlenik)`, `adult
  (odrasli)`, `adult learner (polaznik)`, `employee as adult learner (zaposleni polaznik)`, `chambers and employers'
  associations (Privredna komora, Obrtnička komora i reprezentativna udruženja poslodavaca ZDK)`, `employer` (rapid
  training, čl. 42a), `court` for the protective measure stated in the passive. Research: `council (Vijeće za nauku)` and
  `council member`, `research institute (naučnoistraživački institut)`, `research institute as an institution` with its
  `(governing board; upravni odbor)`, `(director)`, `(scientific council; naučno vijeće)`, `founder (osnivač) of a
  research institute as an institution`, `registrar commission (komisija matičara)`, `professional commission (stručna
  komisija)`, `expert commission (ekspertna komisija)`, `research staff member (<title>)` with the titles in English and
  Bosnian, `candidate for <title>`, `innovator (inovator)`, `inspection (Inspektorat za obrazovanje i nauku)`. Value keys
  besides the MH-144/MH-148/MH-422/MH-428 ones: `deadline_annual` (a yearly date, '15 September'),
  `in_force_days_after_publication`, `percent_special_interest`, `count_scientists` / `count_founder` /
  `count_inspector`, `count_from_researchers`, `deadline_days_response`, `period_months_grades_1_5` / `_6_9`,
  `years_less_than_regular`, `days_per_year_min`, `count_per_year_kitchen`, `education_level_min` (a string, 'VI'),
  `deadline_months_before_term_end`, `service_years_above`, `first_day` / `last_day` (the pedagogical year). Two-letter
  items (preschool čl. 3 aa) to an)) are further norms on the article, the item named at the start of `action`.
- Zeničko-dobojski kanton rulebooks on matura, modular assessment and recognition (MH-3567: 11/26; 9/20; 6/17; two of 5/21; 7/19; text in
  `scripts/corpus/zdk_school_examinations_norms.txt`) use the MH-175 bodies and the MH-3521 rules for examinations: `examination board (ispitni odbor)` with
  `(president; …)`, `(deputy president; …)`, `(secretary; …)`, `examination committee (ispitna komisija)` with `(examiner; …)`, `(permanent member; …)`. A limit on
  a day's checks or examinations is a `prohibition` of more. Nostrification: `recognition commission (Komisija za nostrifikaciju/ekvivalenciju)`, `applicant for
  recognition (…)`, `decision on recognition (Rješenje)`; higher education (7/19): `recognition authority (…)` for a passive that leaves open who acts, `higher
  education institution (…)` where the act names it, `essential difference (bitna razlika)`. The act's own principles ('treba da se bazira') carry a condition
  saying so. Every norm of 6/17 and 7/19 has a last condition naming the repealed law it was made under and the provision that keeps it. Value keys:
  `periods_max`, `waiting_days_min`, `june_from` / `june_until` (and so on), `deadline_event`, `techniques_min`, `grades_per_module`, `attempts_max`,
  `negative_subjects_min` / `_max`, `retention_years_min`, `semesters_above`, `issued_until`, `acquired_before`. Leads: `documentation/leads/mh-3567-zdk-matura-recognition.md`.
- The Zeničko-dobojski kanton University law (MH-745: Zakon o Javnoj ustanovi Univerzitet u Zenici, 1/18 – prečišćeni tekst
  with 10/18, 13/21 and 12/26; Bosnian, Latin) follows the MH-422 and MH-701 University forms with the canton's bodies:
  `University (Univerzitet u Zenici)` and its organs `University (governing board; Upravni odbor)`, `(senate; Senat)`,
  `(rector; rektor)`, `(vice-rector; prorektor)`, `University (Statute; Statut)` where the text only says that the Statute
  regulates a matter, `organisational unit (organizaciona jedinica)`, `organisational unit (teaching and research council,
  or arts and teaching council; naučno-nastavno / umjetničko-nastavno vijeće)`, `(dean; dekan)`, `(scientific council of
  the institute; naučno vijeće instituta)`, `(director of the institute; direktor naučnog instituta)`, `Student Centre
  (director; direktor Studentskog centra)`, `associated member (pridružena članica)`, `member with special status (članica
  sa posebnim statusom)`, `faculty (Islamski pedagoški fakultet u Zenici)`, `public health institution (javna zdravstvena
  ustanova)`, `Assembly (Skupština Kantona)`, `government (Vlada Kantona)`, `ministry (resorno ministarstvo)` (the law does
  not name it). Keys `count_from_founder` / `count_from_employees` / `count_from_students`, `terms_consecutive_max`,
  `term_years`, `count_activities`, `count_matters`, `balance_date`, `diameter_mm`, `deadline_months_before_term_end`.
- Zeničko-dobojski kanton rulebooks on excursions and activities outside school, primary and secondary (MH-3569: both 16/26; text in `scripts/corpus/zdk_excursions_norms.txt`) use the MH-175 addressees and:
  `out-of-school educational activity (aktivnost izvan škole)`, each form by its name (`school trip (izlet)`, `excursion (ekskurzija)`, `camping (logorovanje)`), `leader of the journey (vođa putovanja)`, `accompanying teacher (nastavnik
  pratilac)`, `service provider (davatelj usluga)`, `travel agency (putnička agencija)`, `school (commission for the choice of the agency; Komisija škole)`. A passive provision has the school as addressee and the condition 'the text names no
  actor'. What the school's code of ethics must contain is one norm; its bans are norms of their own with a condition saying so. Value keys: `pupils_per_companion` (`_min`, `_max`), `duration_teaching_days_max`, `duration_working_days_max`,
  `duration_hours_max` / `_above`, `vehicle_age_years_max`, `distance_km_above`, `deadline_days_before_min` (`_one_day`, `_multi_day`), `instalments_min`. Leads: `documentation/leads/mh-3569-zdk-excursions.md`.
- Cantonal education laws of Bosansko-podrinjski kanton Goražde (MH-184: Zakon o osnovnom odgoju i obrazovanju 5/16
  with 9/20, 8/23 and 6/25, Zakon o srednjem obrazovanju i odgoju 10/11 with 5/16, 9/20, 4/24 and 6/25, and Zakon o
  visokom obrazovanju 3/26; the Serbian edition, in Cyrillic, ijekavian, the articles 6/25 adds (čl. 26a, 41a) in
  Croatian and Latin script) follow the Tuzlanski kanton forms (MH-166) and the MH-148 and MH-175 addressees, with the
  canton's bodies named in English and, in parentheses, in Latin letters: `ministry (Ministarstvo za obrazovanje, mlade,
  nauku, kulturu i sport BPK)` (the acts' 'Министарство'), `minister`, `government (Vlada Kantona)`, `Assembly (Skupština
  Kantona)`, `canton (Kanton; its budget)`, `pedagogical institute (Pedagoški zavod)`, `educational inspector`; school
  organs and staff as in MH-175 (`school (director; direktor)`, `school (assistant director; pomoćnik direktora)`, `school
  (school board; školski odbor)`, `school (temporary school board; privremeni školski odbor)`, `school (teachers' council;
  nastavničko vijeće)`, `school (subject-teachers' group; stručni aktiv)`, `teacher (nastavnik)`, `professional associate
  (stručni saradnik)`, `associate (saradnik)`, `trainee teacher (pripravnik)`, `volunteer (volonter)`, `mentor`, `school
  employee (zaposlenik / radnik škole)`), `business entity (poslovni subjekt)` for practical training (secondary law čl. 66
  as 4/24 replaced it), and in higher education the MH-148/MH-175 forms with `registrar commission (komisija matičara)`,
  `expert commission (ekspertska komisija)`, `accreditation agency (Agencija; HEA)`. `quote` is copied by script from
  `articles.jsonl` in its script. Lists lettered in Cyrillic (the primary and higher education laws and the amending laws
  in the Latin order а) б) ц) д) …, the secondary law 10/11 mostly in the Cyrillic order а) б) в) г) …, the higher education
  law's definitions going on аа) … нн)) have no `tač.` form: each item is a further norm on the paragraph, the item named at
  the start of `action` ('(item б) …'), its quote copied from the item; the secondary law's penal lists numbered '1)' are
  cited `tač. N` (čl. 171, 172). Paragraphs are cited as printed, also where the Serbian edition misprints a number (primary
  law čl. 11, whose '(4) … до-' / '(5) маће …' splits one sentence, and čl. 105, whose first paragraph is '(5)', cited `čl. 105
  st. 5`); a paragraph no `st.` reaches is cited on the article ('(12 )' in secondary law čl. 6; the second '(5)' of čl. 145),
  with a condition naming it. Provisions an amending law wrote, changed or inserted carry 'as replaced by' / 'as amended by'
  / 'inserted by' with its gazette number and day of entry into force (5/16: 2016-05-06; 9/20: 2020-08-01; 8/23:
  2023-07-08, applied from 2023/24; 4/24: 2024-05-08; 6/25: 2025-06-12, applied from 2025/2026); items only relabelled carry
  none. The secondary law's čl. 70–75 (division VIII, deleted by 5/16 without renumbering) have no norms (`repealed`).
  Leads noticed while reading: `documentation/leads/mh-184-bpk-education.md`.
- Cantonal preschool and adult education laws of Bosansko-podrinjski kanton Goražde (MH-759: Zakon o predškolskom odgoju
  i obrazovanju 15/09 with 7/14, Bosnian with Croatian amendments, Latin; Zakon o obrazovanju odraslih 5/15 with 12/19,
  Serbian Cyrillic, and 7/26, Bosnian Latin) use the MH-184 cantonal bodies with the MH-744 preschool and adult education
  addressees. The preschool law's 'Ministarstvo za obrazovanje' is `ministry (Ministarstvo za obrazovanje, nauku, kulturu i
  sport BPK)`, the social ministry `ministry (Ministarstvo za socijalnu politiku, zdravstvo, raseljena lica i izbjeglice
  BPK)`; further addressees: `founder (osnivač) of a preschool institution`, `local self-government unit (municipal head;
  općinski načelnik)`, `preschool institution (responsible person; odgovorno lice)`, `adult education provider (formal)` /
  `(non-formal)`, `founder (osnivač) of an adult education provider`, `andragogical staff member (andragoški kadar)`,
  `adult (odrasli)`, `employment service (Služba za zapošljavanje BPK)`, `inspection (resorna
  kantonalna inspekcija)`. Preschool paragraphs are cited by position, or by the printed '1.' where the article numbers
  them; čl. 55's two unnumbered paragraphs and čl. 74's one are cited on the article with a condition naming them. Dashes
  and numbers get one norm per item on the paragraph ('(indent 3) …', '(item 2) …'); letters are `tač. a`. The adult
  education law's lists are lettered in Cyrillic and have no `tač.` form: each item is a further norm ('(item б) …');
  čl. 4's first, unnumbered paragraph is cited `čl. 4`, its new '(2)' `čl. 4 st. 2`. Contents of a founding decision, plan,
  programme, competition, contract or request are one norm and a `covered` record. Amended provisions carry 7/14 (in force
  8. 5. 2014), 12/19 (25. 9. 2019) or 7/26 (12. 6. 2026). Value keys besides the MH-744 ones: `hours_full_day`, `hours_half_day`,
  `hours_short_stay_min` / `_max`, `groups_min`, `age_years_min_primary_completed`, `age_years_below`, `count_from_parents`,
  `count_from_employees`. Leads: `documentation/leads/mh-759-bpk-preschool-adult.md`.
- Standards of Bosansko-podrinjski kanton for secondary and higher education (MH-3183: Pedagoški standardi i normativi za srednje
  obrazovanje i odgoj 10/23 with 7/25, 10/25, 4/26 and 14/26; Odluka on higher education 13/26; Latin, with Cyrillic words written by 7/25
  and 10/25; text in `scripts/corpus/bpk_standards_norms.txt`) use the MH-184 bodies, the post names of MH-435 and the USK secondary standards
  and, for higher education, the MH-3174 keys. `Standards and norms (Standardi i normativi)` is what the act itself does; `secondary education
  institution (ustanova) or founder (osnivač)` where the duty is on either. A table stands inside a paragraph: one norm per row, its quote the
  row as transcribed (cells joined by ' | '), with a `covered` record; a division of the 40-hour week is one norm per post (table) or per column,
  every row with its hours in `action`, also where the director's tasks are items a) to h). An optimal or minimal number, a norm of lessons and a
  qualification are `definition`; staff a school 'može' have is a `permission`; 'treba' is an obligation with the word as a condition. Secondary
  čl. 10 begins its numbering again: the second '(1)' and '(2)' are cited on `čl. 10` with a condition, '(3)' to '(16)' as printed; the blocks
  printed without an article number are `čl. XI` (`#cl-XI-1`) and `čl. XIII`. Amended provisions carry 'as replaced by' / 'as amended by' /
  'inserted by' with the gazette number only: the days of entry into force of the amendments are not in the corpus. Value keys besides those:
  `hours_per_week_correction`, `_other_direct`, `_direct_work`, `_consultations`, `_bodies`, `_research`, `preparation_hours_per_lesson`,
  `hours_per_meeting`, `hours_per_pupil_written` / `_oral`, `volume_m3_per_pupil_min` / `_opt`, `pupils_per_cubicle`, `students_per_cubicle`,
  `senior_library_clerk_count`, `library_clerk_count`, `multiple_max`, `percent` (a share of the teaching norm), `access_points_min`.
- Pedagogical standards for preschool education of Bosansko-podrinjski kanton (MH-3184: 9/10 with 12/14, 4/18, 1/22; text in `scripts/corpus/bpk_preschool_standards_norms.txt`) follow the USK standards (MH-435) and the canton's preschool law
  (MH-759). Parts are cited `čl. V st. 4`, a finding names the part's title. In čl. V and VIII the headings or items are numbered too, and `st. N` is then the printed number: a paragraph that number hides stands on the article (`#cl-V.3`) with the
  condition 'paragraph 5 of the part by position …', its coverage key `čl. V ¶5`. A list of equipment is one `definition` per printed paragraph, every item in the action, with a `covered` record; the centres' lists (čl. XIX to XXVI) carry the
  condition that they are only a framework (čl. XVIII st. 5), and the table of common means (čl. XVIII st. 8) is one obligation per row (`count`, `per`: `group` / `kindergarten`). The quality criteria (čl. XXVIII to XXXI) are one `definition` per
  numbered criterion, with the condition that they serve self-assessment. Further addressees: `preschool institution (coordinator; koordinator)`, `(secretary; tajnik)`, `professional associate (defectologist/rehabilitator; …)`, `educators' team
  of the group`, and a programme by its name. Keys: `count_special_needs` (`_min`, `_max`, without the child itself, `_added`), `medical_worker_count`, `educator_count`, `hours_per_week_direct`, `hours_total_min_upper`, `humidity_percent_min` / `_max`.
- Pedagogical standards for primary education of Bosansko-podrinjski kanton Goražde (MH-3182: 10/23 with 7/24 to 10/26; text in
  `scripts/corpus/bpk_primary_standards_norms.txt`) use the MH-184 bodies and the MH-435 rules for tables: one norm per row of a class-size, teaching-norm
  or preparation table, one norm on the paragraph for a table of weekly hours (every task with its hours in `action`, the total and the larger items in
  `values`), one norm per cabinet for equipment (`<item>_count`), one per letter for lists of rooms. The table a row stands in is a condition. Where two
  provisions of the act give different numbers for the same thing, each norm has a condition naming the other. Further addressees: `these Standards (…)`,
  `school (music, ballet or art; …)`, `school with special status (…)`, `teacher (extended stay leader; …)`, `professional associate (teaching technology
  operator and EMIS officer; …)`, `school employee (caretaker-stoker; …)`, `(cleaner; …)`, `(cook; …)`, `(driver; …)`, `(porter; …)`. Value keys: `count_opt`,
  `classes_min` / `_opt` / `_max`, `<post>_count_per_class` (0.03), `preparation_hours_per_lesson`, `lessons_per_week_per_pupil_above_max`, `lesson_minutes_<grades>`,
  `hours_per_week_total` (the whole week on the last part of a split table), `corridor_width_cm_min_<case>`; decimals are JSON numbers.
- Rulebooks of Unsko-sanski kanton on surplus staff and hiring in schools (MH-3564: 13/19 with 16/20 and 15/24; 29/21; 22/20; text in `scripts/corpus/usk_school_staff_norms.txt`) use the MH-148 and MH-422 bodies and the hiring forms of MH-145.
  The surplus rulebook's 'škola' is `school (preschool institution, primary or secondary school; škola)` (its čl. 1); further addressees: `school commission for surplus staff (Komisija škole)`, `commission of the Ministry for surplus staff (Komisija
  Ministarstva)`, `school employee (declared surplus; …)`, `school (the employee's home school; matična škola)`, `ranking list of the school (…)`, `official cantonal list (…)`, `scoring of surplus staff (bodovanje)`, `selection committee (for …)`, `job applicant
  (chosen; izabrani kandidat)`. The table of čl. 9 repeats its letters group by group, so each row is a norm on `čl. 9 st. 1`, the group in a condition, with a `covered` record. Points are a `definition`. The last condition of every norm says that the law the
  act rests on is repealed. Value keys: `points` with `percent` (per percent of disability), `family_members` / `_min`, `deadline_day` ("07-05"), `deadline_working_days`, `count_trade_union`, `count_questions`, `years_to_pension`. Leads:
  `documentation/leads/mh-3564-usk-school-staff.md`.
- Županija Posavska rulebooks on school staff (MH-3557: qualifications in primary and in secondary schools, assessment and promotion, internship and professional examination, norm of work,
  pedagogical supervision; text in `scripts/corpus/zp_school_staff_norms.txt` and `zp_school_staff_qualifications_norms.txt`) follow the MH-3013 rule for lists of qualifications: one norm per numbered
  point, the subject in English and as printed, every qualification as printed in `action`, the point's number and the field of work in the conditions, and a `covered` record. A point whose
  qualifications go by modules is one norm per group, the modules in a condition. 'Mora imati' is an `obligation` of the teacher; 'može biti izabrana osoba' a `definition` with the addressee
  `candidate for appointment (teacher; nastavnik)`, `(vocational teacher; stručni učitelj)` or `(teaching associate; suradnik u nastavi)`, as in the law's čl. 75. A qualification below the lead-in's level
  has a condition saying so. Where a later amendment renumbered articles and left the citations, the condition gives the cited number and `refs` the present one. A mark and its points are a
  `definition` (`points_min`, `points_min_outside_teaching`, `points_below`). Addressees added: `assessment commission (Povjerenstvo za praćenje i ocjenjivanje rada)`, `trainee (pripravnik)`, `trainee volunteer (…)`, `mentor`,
  `traineeship commission (povjerenstvo za stažiranje)`, `examination board (ispitno povjerenstvo)`, `examiner in methods (…)`, `educational institution (odgojno-obrazovna ustanova)`,
  `pedagogical institute (adviser; prosvjetni savjetnik)`, `specially authorised person (posebno ovlaštena osoba)`, `leader (voditelj)`, `head of the school practicum (…)`. Value keys: `consecutive_marks_min`,
  `count_total_min`, `service_years_above`, `age_years_above`, `hours_teaching` / `_preparation` / `_other`, `classes_above`, `hours_per_class`. A 40-hour table with one column per group of teachers is one norm per column.
- Pedagogical standards of primary and secondary schools of Zeničko-dobojski kanton and the criteria for hiring school staff (MH-3571: 18/24 with 22/24 and 22/26; 8/25; text in
  `scripts/corpus/zdk_school_standards_norms.txt`) use the MH-175 bodies and the MH-3182 rules for tables: one norm per row of a class-size, staffing or teaching-norm table, one per 40-hour week (every task with its
  hours in `action`, `hours_per_week` with the condition that the table prints no total), one per list of tasks. Who may hold a post ('poslove … mogu obavljati lica') is a `definition` of the post. Staff that
  'se priznaje' is an `obligation`, the word in the action. The table for the music school without a number (secondary čl. 10) is cited on `čl. 10` with a condition. Criteria: points are an `obligation` of
  `school (public, primary or secondary; …)`, sub-points '1)' to '5)' inside a letter further norms on it. Addressees added: `school (commission for scoring candidates; Komisija za bodovanje)`, `candidate for employment
  (…)`, `school (secondary, with a school swimming pool; …)`, `professional associate (coordinator of practical teaching; …)`. Value keys: `lessons_per_week`, `preparation_hours_per_week`, `correction_hours_per_week`,
  `classes_above`, `<post>_count_per_class` / `_per_group`, `education_level_min`, `study_years_min`, `points`, `points_per_month`, `points_<ground>`, `percent_increase`, `residence_months_min`.
