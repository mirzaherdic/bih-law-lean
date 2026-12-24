# Norm conventions: education

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"), moved here unchanged by
MH-638. Read it, after the README, to extract norms from acts of this kind; notes on single acts are in
`corpus/notes/` (index: `corpus/conventions-and-notes.md`).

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
- Cantonal education laws of Srednjobosanski kanton (MH-193: Zakon o visokom obrazovanju 4/13, as published, the
  Bosnian edition, Latin script; the primary school law, 11/01 with 17/04, was
  transcribed from scans in part, MH-765, `corpus/notes/canton-srednjobosanski.md`; the secondary one, 11/01 with
  17/04 and without the missing 15/12, too, MH-766) follow the MH-148 and MH-175 higher education forms with the canton's
  bodies named: `ministry (Ministarstvo obrazovanja, nauke, kulture i sporta)` (the law's 'Ministarstvo'; `ministry
  (nadležno ministarstvo)` where the text says 'nadležno ministarstvo'), `minister`, `government (Vlada Kantona)`,
  `Assembly (Skupština Kantona)`, `canton (Kanton; its budget)`, `council (Vijeće za visoko obrazovanje)`, `expert
  commission (ekspertna komisija)`, `special expert commission (posebna ekspertna komisija)`, `registrar commission
  (komisija matičara)`, `inspection (inspekcija Ministarstva)` or `inspection (nadležna inspekcija)` as the text says;
  `higher education institution (visokoškolska ustanova)` with `(public)`, `(accredited)`, `(founded outside the canton)`
  where the text says so, `university (univerzitet)`, `college (visoka škola)`, `faculty (fakultet)`, `academy
  (akademija)`, `institute (institut)`, the organs `higher education institution (governing board; upravni odbor)`,
  `(senate; senat)`, `(rector or director)` where the text names the rector of a university and the director of a college
  together (`university (rector; rektor)`, `college (director; direktor visoke škole)` where it names one),
  `organisational unit (organizacijska jedinica)` with `(teaching and research council; naučnonastavno vijeće)` and
  `(dean; dekan)`, `founder (osnivač)` (`founder (of a university)`, `founder (of a college)`); `academic staff member
  (<title>)` (`(full professor; redovni profesor)`, `(associate professor; vanredni profesor)`, `(docent)`, `(senior
  assistant; viši asistent)`, `(assistant; asistent)`, `(lector; lektor)`, `(college lecturer; predavač visoke škole)`,
  `(college professor; profesor visoke škole)`, `(professor emeritus)`), `teacher (nastavnik) or associate (saradnik)`,
  `candidate for appointment (<title>)` for the conditions of election, `expert commission for selection (stručna
  komisija)`, `student`, `student (full-time; redovni student)`, `student (foreign national or stateless person)`,
  `candidate for enrolment`, `students' representative body (studentsko predstavničko tijelo)`, `student organisation
  (studentska organizacija)`, `student ombudsman (studentski pravobranilac)`, `responsible person (odgovorno lice) in
  the higher education institution`, `police and other law enforcement bodies` (čl. 8, the inviolability of the academic
  premises), `any person`; `higher education institution (statute)` for what the statute of the institution regulates.
  A passive provision names the body that acts, with a condition that the text names no body (`appointing body of the
  governing board member`, čl. 54; `electing body (senate; senat)`, čl. 60). `addressee`, `action` and `conditions` are in
  English, Bosnian terms in parentheses; `quote` is copied from `articles.jsonl`. Lists lettered "a)" … are cited `tač.
  a`; čl. 152 st. (1) lists two groups, a) and b), each with institutions numbered "1)" …: cited `tač. a` and `tač. b`, the
  institutions named in `action` (a number alone would name an item under both letters). The definitions of čl. 2, the
  aims and principles of čl. 4 and 5, the rights of čl. 7, the duties and powers of the organs, the conditions of election
  and the documents to submit are one norm per item; the contents of the statute (čl. 50) and of the founding act (čl. 23
  st. 2) are one norm and a `covered` record. A sentence the issue prints on a line of its own inside a numbered paragraph
  (čl. 18 st. (2) and (4), čl. 117 st. (1), čl. 131 st. (2) and (3), čl. 132 st. (4)) is part of that paragraph and cited
  on it; čl. 158 (one unnumbered paragraph of two lines) is cited `čl. 158`. Penal provisions follow MH-119 (čl.
  149–151: the institution's fine 'u iznosu do … KM' is `fine_max_km` with no minimum, one norm per item; the responsible
  person's fine a further norm on st. 2); a reference printed to the wrong article (čl. 149 st. 1 tač. a to 'član 11.',
  čl. 150 st. 1 tač. a to 'stavu (3) člana 24.', čl. 48 st. 1 to 'člana 47.') is quoted as printed with a condition
  naming the provision meant. Transitional provisions (čl. 152–162) carry the period as a condition. Dates in a year are
  `deadline_date` as 'MM-DD' ('03-31', čl. 16 st. 1) or a full ISO date ('2014-09-30', čl. 152 st. 3). Further value keys:
  `count_min_study_programmes`, `count_min_scientific_areas`, `count_min_art_areas`, `cycles` (čl. 11),
  `deadline_years_min`, `period_school_years_max`, `count_per_year_min`, `count_min_academician_reviewers` /
  `count_min_university_teacher_reviewers` (čl. 83), `period_years_min_teaching` / `semesters_max` (čl. 93),
  `sick_leave_months_above` (čl. 95), `deadline_months_objective` (čl. 107 st. 3, beside `deadline_months`),
  `ects_credits_total`, `ects_credits_per_year` / `_per_semester`, `points_min` / `_max` / `_total` / `_teaching` /
  `_final_exam`, `percent_per_point`, `percent_below` (čl. 132), `teaching_weeks_min_semester` / `_trimester`,
  `starts_on` / `ends_on` ('MM-DD'), `in_force_days_after_publication`. The law has no amending act, so no "as amended
  by" conditions. Leads noticed while reading: `documentation/leads/mh-193-sbk-education.md`.
- Cantonal preschool, adult education and recognition laws of Srednjobosanski kanton (MH-767: Zakon o predškolskom
  odgoju i obrazovanju 10/17 with 11/21, Zakon o obrazovanju odraslih osoba 5/17 with 10/21, Zakon o priznavanju
  inostranih obrazovnih isprava 8/26; Bosnian, Latin) use the MH-193 cantonal bodies with the MH-418/MH-422 preschool and
  adult education addressees and the MH-428 recognition ones; the recognition law's 'Ministarstvo' is `ministry
  (Ministarstvo obrazovanja, nauke, mladih, kulture i sporta)`. Preschool: `preschool institution (predškolska ustanova)`
  with `(public)`, `(private)`, `(governing board; upravni odbor)`, `(director; direktor)`, `(professional council; vijeće
  odgajatelja)`, `(professional group; stručni aktiv)`, `(professional team; stručni tim)`, `(parents' council; vijeće
  roditelja)`, `founder (osnivač) of a preschool institution`, `local self-government unit (municipality; općina)` and
  `(municipal council; općinsko vijeće)`, `educator (odgajatelj) or professional associate (stručni saradnik)` where the
  text names both, `playroom (igraonica)`, `playroom operator (privredno društvo or samostalni poduzetnik)`, `ministry of
  health (…)`, `party (stranka)`. Adult education: `adult education provider (organizator obrazovanja odraslih)`, `(formal;
  organizator formalnog obrazovanja)`, `adult education institution (ustanova za obrazovanje odraslih)`, `Adult Education
  Council`, `programme deliverer (izvođač programa)`, `andragogical staff member`, `employee as adult learner`,
  `employers' associations`, `citizens' associations`, `government sector (vladin sektor)`. Recognition: `recognition
  authority (nadležni organ za priznavanje)`, `applicant`, `holder of a foreign educational document`, `higher education
  institution` with `(rector or director)` and `(senate)`. The definitions of the adult education law's čl. 3, numbered
  "1." to "30.", are further norms on the article ("(item 3) …"); item 'lj)' of the preschool law's čl. 15 too. Contents of
  a founding act, statute, programme, plan, competition, contract or rulebook are one norm and a `covered` record.
  Provisions 10/21 or 11/21 wrote carry "as replaced by" / "inserted by" with the entry into force; a reference printed
  to a wrong provision keeps the printed article with a condition naming the provision meant. Value keys besides the
  earlier ones: `age_years_above` / `age_years_above_alt` ('više od 15', or 'starija od 18'), `deadline_days_before`,
  `period_months_grades_1_5` / `_6_7` / `_8_9`, `groups_min`, `count_members` (`_min`, `_max`), `count_from_parents`,
  `census_year`, `school_year`, `budget_year`, `residence_years_min`, `count_min_newspapers`, `acquired_until`. Leads:
  `documentation/leads/mh-767-sbk-education.md`.
- The Srednjobosanski kanton rulebook on assessing teachers (MH-1222: 7/21 with 4/22, 6/23, 2/25; Bosnian, Latin) uses the MH-193 and MH-767
  bodies and: `teacher or professional associate (nastavnik i stručni saradnik)`, also `… with the title <title>`; `school (assessment
  commission; komisija)`, `appointments commission (komisija za imenovanja)`, `special commission (posebna komisija)`, `cantonal expert group
  (kantonalni stručni aktiv)`. Elements, grades and point lists are `definition` norms on the thing defined (`teacher (assessment
  element; …)`, `grade (ocjena rada)`, `professional work outside teaching (vannastavni stručni rad)`). Value keys: `points`, `points_min`, `points_max`,
  `points_per_period_min`, `categories_min`, `activities_count`, `elements_count`, `service_years` (`_min`), `title_years_min`, `grade_min` (the
  grade's word), `grade_rank` (1 the best), `count_consecutive`, `period_months_above` / `_below`, `lessons_per_year_min`, `count_per_year_min`.
- Cantonal education laws of Hercegovačko-neretvanski kanton (MH-202: Zakon o visokom obrazovanju u
  Hercegovačko-neretvanskom kantonu 4/12, as published, the Bosnian edition, Latin script; the primary school
  law was ingested from an unofficial consolidation, MH-778, `corpus/notes/canton-hercegovacko-neretvanski.md`; the secondary
  one: the MH-779 block below) follow the MH-193 forms with the
  canton's bodies named: `ministry (Ministarstvo obrazovanja, nauke, kulture i sporta)`, `minister`, `government (Vlada
  Kantona)`, `canton (Kanton; its budget)`, `municipality (općina) or canton (kanton)` (founders, čl. 13),
  `registrar commission (komisija matičara)`, `expert commission (ekspertna komisija)`, `special expert commission
  (posebna ekspertna komisija)`, `inspection (nadležna inspekcija)`; the organs `higher education institution (governing
  board; upravni odbor)`, `(senate; senat)`, `(rector or dean/director of a college; rektor, dekan/direktor visoke škole)`
  (the law names them together), `organisational unit (teaching and research council or arts-teaching council;
  naučno-nastavno, odnosno umjetničko-nastavno vijeće)`, `organisational unit (dean; dekan)`, `higher education institution
  (statute)` and `(study programme; studijski program)`; `students' association (studentsko udruženje)` beside `student
  organisation` and `students' representative body`; `university (Univerzitet 'Džemal Bijedić' and Sveučilište u Mostaru)`
  for čl. 130. Every article numbers its paragraphs "(1)", also an article of one paragraph, so norms cite `čl. N st. 1`
  (never `čl. N` alone), except čl. 34, whose third paragraph is printed '3)' and kept so (coverage `čl. 34 ¶3`; its norm
  cites `čl. 34` and links the paragraph by its quote), and čl. 62, whose sub-titles 'A) Univerzitet' (¶1, a `no_norm`
  record) and 'B) Visoka škola' (heading ¶3, the college's paragraph printed '(1)' a second time; its four norms cite `čl.
  62`, `.2` … with the item named in `action`). čl. 94 prints items '(a)' … '(e)' with '(f)' on the line of '(e)': item f
  is a further norm on `st. 1`; čl. 54 st. 1 tač. f has two dash sub-items, two norms on `tač. f`; čl. 126 prints its
  second paragraph '(4)', cited `čl. 126 st. 4` with a condition. The contents of the founding act (čl. 16 st. 2), of the
  statute (čl. 40 st. 1), of the statute or general act on studies (čl. 110 st. 1) and of the study programme (čl. 106 st. 1) are one norm and a `covered` record;
  the aims, principles, rights, duties and powers of the organs, conditions of election and documents to submit are one
  norm per item. Penal provisions (čl. 125–127) follow MH-119 ('Novčanom kaznom do 10.000 … KM': `fine_max_km`, one norm
  per item; the responsible person's fine a norm on st. 2). Passive provisions name the body that acts, or the institution
  with a condition that the text names no body. Further value keys: `period_years_max`, `reelections_max`,
  `election_periods_min`, `count_min_papers`, `count_min_books`, `grade_average_min` / `grade_average_min_alt`,
  `ects_credits_min` / `_max` / `_total` / `_per_semester`, `study_years_min` / `_max`, `count_founder_representatives`,
  `count_ministry_representatives`, `count_eminent_scientists`, `count_university_teachers`, `age_years_max`,
  `child_age_years`, `hours_per_week`, `absence_months_above`, `in_force_days_after_publication`. The law has no amending
  act. Leads noticed while reading: `documentation/leads/mh-202-hnk-education.md`.
  The canton's adult education, preschool, education inspection and recognition laws (MH-780: 4/18, Bosnian; 5/00, Croatian; 4/04 with
  9/22, Bosnian; 5/05, Croatian) follow the MH-418/MH-422/MH-744 preschool and adult education and the MH-428 recognition addressees.
  Preschool, whose law names every institution 'dječji vrtić': `preschool institution (dječji vrtić)`, `(private; dječji vrtić u privatnom
  vlasništvu)`, `(governing board; upravno vijeće)`, `(director; ravnatelj)`, `(educators' council; odgojiteljsko vijeće)`,
  `(professional group; stručni aktiv)`, `(competition commission; natječajno povjerenstvo)`, `founder (osnivač) of a preschool
  institution`, `educator (odgojitelj) and professional associate (stručni suradnik)` (named together), `trainee (vježbenik)`, `local
  self-government unit (općina)`, `(municipal council; općinsko vijeće)`, `(municipal administration competent for education; općinsko
  tijelo uprave)`, `ministry (Ministarstvo zdravstva Županije)`, `ministry (Ministarstvo rada i socijalne skrbi Županije)`. Adult
  education: `adult education provider (organizator obrazovanja odraslih)`, `(formal; …)`, `(non-formal; …)`, `adult education
  institution (ustanova za obrazovanje odraslih)` and its organs, `andragogical staff member (andragoški radnik)`, `pedagogical
  institutes (Zavod za školstvo and Pedagoški zavod)`, `commission (komisija) appointed by the minister`, `canton (Kanton; its
  budget)`. Inspection: `educational inspector (prosvjetni inspektor and glavni prosvjetni inspektor)` ('inspektor' in the law),
  `chief educational inspector (…)`, `inspection (prosvjetna inspekcija)`, `inspectorate (Inspektorat Ministarstva)`. Recognition:
  `recognition authority (Ministarstvo or visokoškolska ustanova)`, `applicant (podnositelj zahtjeva)`. The three laws of 2000–2005 number no
  paragraph: `st. P` is the P-th printed paragraph, and their lists ('1.', dashes) get one norm per item, '(item N)' in `action`. In the
  adult education law the second '(3)' of čl. 19 and the second '(2)' of čl. 44 are cited `čl. 19`, `čl. 44`. A conduct of a penal
  provision opens `action` with '(fined)'. A right that is also a duty ('ima pravo i dužnosti') is an `obligation` that says so.
  Further value keys: `count_per_year_min`, `issued_until`, `work_experience_years_min_social_activities`, `count_above`. Leads:
  `documentation/leads/mh-780-hnk-education.md`.
- HNK secondary school law (MH-779: Zakon o srednjoškolskom odgoju i obrazovanju 8/00, 4/04, 5/04, 8/06, the Ministry's
  unofficial consolidation, Bosnian; `corpus/notes/canton-hercegovacko-neretvanski.md`) uses the MH-202 bodies (`ministry
  (Ministarstvo obrazovanja, nauke, kulture i sporta)`, `government (Vlada Kantona)`, `Assembly (Skupština Kantona)`) and the
  school organs in Bosnian: `school (secondary; srednja škola)`, `school (school board; školski odbor / upravni odbor)` (one
  body, two names in the law), `school (director; direktor)`, `(acting director; vršilac dužnosti direktora)`, `(assistant
  director; pomoćnik direktora)`, `(teachers' council; nastavničko vijeće)`, `(department council; odjeljensko vijeće)`,
  `(grade council; razredno vijeće)`, `(rules; pravila škole)`, `(private; srednja škola u privatnom vlasništvu)`, `pupils' home
  (đački dom)`, `pupil (regular; redovni učenik)`, `trainee (pripravnik)`. No paragraph is numbered: `st. P` is the P-th
  entry, an article of one paragraph is `čl. N`. Items 'a)' (čl. 4a, 8a) are `tač. a`; items '1.' and indents have no `tač.`
  form: one further norm each on the paragraph, '(item N)' in `action`. A point on which the two consolidations disagree
  carries no norm; a norm on what they share says so in `conditions`. A word or figure the file dropped is read from the two
  other texts only where they agree, and the condition says so (čl. 78 st. 3, 102 st. 1, 106 st. 3). Further value keys:
  `lessons_per_year_max`, `lessons_per_day_max_exceptional`, `age_years_max_exceptional`, `count_min_per_year`,
  `grade_average_min_excellent` / `_very_good` / `_good`, `acquired_by_date`. Leads: `documentation/leads/mh-779-hnk-secondary.md`.
- Cantonal education laws of Županija Zapadnohercegovačka / Zapadnohercegovački kanton (MH-211: Zakon o odgoju i
  obrazovanju u osnovnoj školi and Zakon o odgoju i obrazovanju u srednjoj školi, both 20/17 with their Zakon o izmjenama i
  dopunama 11/24 applied, and Zakon o visokom obrazovanju 10/09, as published; Croatian, ijekavian, Latin script) use the
  MH-144, MH-148 and MH-157 addressees with the canton's bodies named: `ministry (Ministarstvo obrazovanja, znanosti,
  kulture i športa Županije Zapadnohercegovačke)` (also where the text says 'nadležno ministarstvo', with a condition
  quoting it), `minister`, `government (Vlada Županije Zapadnohercegovačke)`, `Assembly (Skupština Županije
  Zapadnohercegovačke)`, `canton (Županija; its budget)`, `pedagogical institute (Zavod za odgoj i obrazovanje)`,
  `local self-government unit (općina/grad)` and its `(municipal/city council; općinsko/gradsko vijeće)` or `(municipal/city
  body responsible for education; …)`, `educational inspector (prosvjetni inspektor)`, `founder (osnivač)`; school organs
  in their Croatian names (`school (director; ravnatelj)`, `school (assistant director; pomoćnik ravnatelja)`, `school
  (acting director; vršitelj dužnosti ravnatelja)`, `school (school board; školski odbor)`, `school (teachers' council;
  učiteljsko vijeće)` in the primary and `(teachers' council; nastavničko vijeće)` in the secondary law, `school (class
  council; razredno vijeće)`, `school (parents' council; roditeljsko vijeće)`, `school (pupils' council; učeničko vijeće)`),
  `teacher (učitelj)` in the primary and `teacher (nastavnik)` in the secondary law, `teacher (class teacher; razrednik)`,
  `professional associate (stručni suradnik)`, `teaching assistant (pomoćnik u nastavi)`, `trainee (pripravnik)`, `school
  employee (zaposlenik škole)` and `school employee (unassigned; neraspoređeni zaposlenik)`, `parent (roditelj/skrbnik)`,
  `pupil` with the group the article singles out; in higher education the MH-157 and MH-193 forms in Croatian:
  `higher education institution (visokoškolska ustanova)` with `(public)`, `university (sveučilište)` (`university
  (Sveučilište u Mostaru)` where named), `college (visoka škola)`, the organs `higher education institution (governing
  board; upravno vijeće)`, `(senate; senat)`, `(rector or director; rektor sveučilišta / ravnatelj visoke škole)`, `(head;
  čelnik visokoškolske ustanove)`, `(statute)`, `(study programme; studijski program)`, `organisational unit (ustrojbena
  jedinica)` with its `(scientific-teaching or artistic-teaching council; …)` and `(dean; dekan)`, `registrar commission
  (povjerenstvo matičara)`, `expert commission (ekspertno povjerenstvo)`, `special expert commission (posebno ekspertno
  povjerenstvo)`, `expert commission for election (stručno povjerenstvo za izbor)`, `students' representative body
  (studentsko predstavničko tijelo)` (also where the text says 'studentski zbor', with a condition), `student ombudsman
  (studentski pravobranitelj)`, `electoral commission (izborno povjerenstvo)`. Paragraphs printed '(1)' … are `st. P`
  (an article of one unnumbered paragraph `čl. N`); lists lettered 'a)' … are `tač. a` (the Croatian alphabet, 'š'
  after 's'). Paragraph numbers printed twice or skipped are kept as printed (meta.json notes): a paragraph no `st.`
  reaches is cited on the article with a condition naming the printed number (secondary law čl. 90, the second '(2)';
  higher education law čl. 122 '1)', čl. 124 the second '(1)' and '(2)', čl. 142 the second '(2)'); higher education
  čl. 80, whose list is printed d) to f) only, has no `tač.` form (norms on `čl. 80`, the item named in `action`), nor
  čl. 131, whose two lists (a–f, a–k) stand in one paragraph (one norm and a `covered` record). Provisions the Zakon o
  izmjenama i dopunama 11/24 (in force 2024-06-05) wrote, changed or inserted carry "inserted by 11/24 (in force
  2024-06-05)" / "as replaced by …" / "as amended by …"; a provision whose only change is the term 11/24 čl. 1 replaced
  ('nastavni plan i kurikul', 'Županijski pedagoški standard … sustava odgoja i obrazovanja') carries "term replaced by
  11/24 čl. 1 (in force 2024-06-05)"; paragraphs only renumbered carry none. Contents of a statute, founding act, study
  programme, register or competition notice are one norm and a `covered` record; aims, principles, rights, duties,
  powers, conditions and penal conduct one norm per item. Penal provisions follow MH-119. A reference printed to a wrong
  target is quoted as printed with a condition naming the provision it seems to mean. Further value keys:
  `stay_months_above`, `deadline_school_years_max`, `teaching_days`, `teaching_weeks`, `working_days_per_week`,
  `lesson_minutes_below`, `grade_level_max`, `age_reckoned_on` (a string, 'MM-DD'), `deadline_teaching_days`,
  `kinship_degree_max`, `percent_above`, `period_days_max`, `duration_years_min`, `grade_average_max`, `fraction`,
  `fraction_min`, `fraction_below` (strings, '2/3'), `waiting_period_years`, `period_school_years_max`. Leads noticed
  while reading: `documentation/leads/mh-211-zzh-education.md`.
- Cantonal preschool, adult education, recognition and education inspection laws of Zapadnohercegovački kanton (MH-795:
  Zakon o predškolskom odgoju i naobrazbi 7/98, Zakon o obrazovanju odraslih 17/15, Zakon o priznavanju inozemnih
  obrazovnih kvalifikacija 17/18 and Zakon o prosvjetnoj inspekciji 7/14, all as published) use the MH-211 addressees where
  they fit. Preschool: `preschool institution (dječji vrtić)` with `(governing board; upravno vijeće)`, `(director;
  ravnatelj)`, `(acting director; …)`, `(professional council; odgojiteljsko vijeće)`, `educator (odgojitelj) or professional
  associate (stručni suradnik)`, `founder (osnivač) of a preschool institution`, `municipality (municipal service of social
  activities competent for education; …)`, `minister of health (ministar zdravstva, rada i socijalne skrbi)`; the ministry
  under its 1998 name; `st. P` by position, "1." and "-" items as further norms on the paragraph ("(item 3) …", "(indent 2)
  …"); fines in DEM as `fine_min_dm` / `fine_max_dm`. Adult education: `adult education provider (organizator obrazovanja
  odraslih)`, `adult education institution (ustanova za obrazovanje odraslih)`, `adult learner (polaznik)`, `andragogical
  staff member (andragoški radnik)`, the two commissions of čl. 12 by their task. Recognition: `applicant (podnositelj
  zahtjeva)`, `holder of a foreign educational document (…)`, `foreign educational qualification (…)` for rules on what is
  recognised. Inspection: `educational inspector (prosvjetni inspektor)` for the chief and the cantonal inspector together,
  each by its own name in čl. 3, `Educational Inspection (Prosvjetna inspekcija)` where the text names the inspection,
  `supervised institution (nadzirana ustanova)` with `(head; rukovoditelj)`, `(chair of the school board or governing board;
  …)`, `(employee; zaposlenik)`; in čl. 8 and 14, whose lists have the labels dž, lj and nj, the items č, ć, đ, dž, lj and nj
  are norms on the paragraph ("(item lj) …"), the others `tač. a`. Each state of affairs of čl. 8 and each case of čl. 14 to
  16 is one norm of the inspector. Further value keys: `age_years_below`, `residence_years_min`, `leave_days_min`,
  `acquired_until` (a date). Leads noticed while reading: `documentation/leads/mh-795-zzh-education.md`.
- The vocational secondary education law of Županija Zapadnohercegovačka / Zapadnohercegovački kanton (MH-794: Zakon o srednjem
  strukovnom obrazovanju i obuci 2/25, as published; Croatian) uses the MH-211 cantonal bodies and school organs and adds: `school
  (vocational; ustanova za srednje strukovno obrazovanje i obuku)`, `business entity (poslovni subjekt)`, `mentor (at the business
  entity)`, `practical training coordinator (koordinator praktične nastave)`, `teacher (practical training; nastavnik praktične
  nastave)`, `municipal/city advisory council (općinsko/gradsko savjetodavno vijeće)`, `cantonal advisory council (županijsko
  savjetodavno vijeće)`, `commission for career guidance and counselling (…)`, `self-evaluation commission (…)`, `external
  evaluation commission (…)`, `secondary vocational education and training (…)` for aims and principles, and `… (not named)`
  where a passive provision names no body (čl. 39). Definitions are addressed to the term defined. Items aa) to dd) of čl. 3 st.
  (1) are further norms on the paragraph, '(tač. aa) …' at the start of `action`. Where the act names 'Zakon kojim se uređuje
  djelatnost srednjoškolskog odgoja i obrazovanja u Županiji' without its title, `refs` keep those words. Contents of the
  elaborate (čl. 12 st. (3)) and of the annual work programme (čl. 14 st. (5)) are one norm and a `covered` record. Value keys:
  `duration_years_below`, `deadline_days_before` / `deadline_months_before` (before the event in `deadline_from`),
  `deadline_annual` (as MH-744), `teaching_weeks_max`, `hours_min` (a training course), `minutes_min` (daily rest),
  `interruption_years_above`, `starts_on` / `ends_on` ('MM-DD'), `applies_from_school_year`. Leads:
  `documentation/leads/mh-794-zzh-vocational.md`.
- The textbook law of Županija Zapadnohercegovačka / Zapadnohercegovački kanton (MH-865: Zakon o udžbenicima i drugim nastavnim
  sredstvima za osnovne i srednje škole 3/09 with 11/24 applied; Croatian) uses the MH-211 cantonal bodies and adds: `publisher
  (nakladnik)` with `(editor; urednik)` and `(editor-in-chief; glavni urednik)`, `textbook author (autor)`, `Council (Vijeće za
  usklađivanje udžbeničke politike)`, `expert commission (stručno povjerenstvo)` with `(member; …)` (also where the text says
  'stručni tim'), `reviewer (recenzent)`, `cantonal professional teams of teachers (Županijski stručni aktivi učitelja i
  nastavnika)`, `religious community (vjerska zajednica)`, and `textbook (udžbenik)` or `textbook or teaching aid (…)` for
  what a textbook is or must be. A passive clause that names no body is addressed to the body another provision names, with a
  condition saying so. A calendar limit repeated each year is `deadline_annual`; the two lists of requirements in čl. 12 and 18
  are one norm per item. Changes by 11/24 are marked as in MH-211. Leads: `documentation/leads/mh-865-zzh-textbooks.md`.
- Cantonal education laws of Kanton Sarajevo (MH-220: Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u
  Kantonu Sarajevo 27/24, as published, one law for primary and secondary schools; Zakon o visokom obrazovanju 36/22
  with the amending law 28/25 applied; Bosnian, Latin) use the MH-144, MH-148 and MH-175 addressees with the canton's
  bodies named: in the school law `ministry (Ministarstvo za odgoj i obrazovanje Kantona Sarajevo)`, `minister
  (ministar za odgoj i obrazovanje)`, `government (Vlada Kantona Sarajevo)`, `Assembly (Skupština Kantona Sarajevo)`,
  `canton (Kanton Sarajevo; its budget)`, `pedagogical institute (Institut za razvoj preduniverzitetskog obrazovanja
  Kantona Sarajevo)`, `educational inspector (prosvjetni inspektor)`, `local self-government unit (općina/grad)`;
  school organs `school (director; direktor)`, `school (assistant director; pomoćnik direktora)`, `school (acting
  director; vršilac dužnosti direktora)`, `school (school board; školski odbor)`, `school (teachers' council;
  nastavničko vijeće)`, `school (class council; odjeljensko vijeće)`, `school (subject-teachers' group; stručni
  aktiv)`, `school (parents' council; vijeće roditelja)`, `school (pupils' council; vijeće učenika)`, `school
  (secretary)`, the kind `school (primary; osnovna škola)`, `school (secondary; srednja škola)`, `school (public)`,
  `school (private)`, `centre (Centar: public institution for pupils with difficulties in development and pupils with
  disabilities)`, `school community (zajednica škola)`, `pupils' residence (dom učenika)`; `teacher (nastavnik)`,
  `teacher (class teacher; razrednik)`, `professional associate (stručni saradnik)`, `teaching assistant (asistent u
  nastavi)`, `trainee teacher (pripravnik)`, `educator (odgajatelj)` (pupils' residence), `school employee (radnik
  škole)`, `pupil`, `pupil (with difficulties in development; učenik sa teškoćama)`, `pupil (with disability)`, `pupil
  (adult; vanredni učenik)`, `parent` (roditelj/staratelj/usvojitelj, which čl. 8 st. (6) calls 'roditelj'), `founder
  (osnivač)`, `trade union (sindikat)`, `employer` (practical training); in the higher education law `ministry
  (Ministarstvo za nauku, visoko obrazovanje i mlade Kantona Sarajevo)`, `minister`, `government (Vlada Kantona
  Sarajevo)`, `Assembly (Skupština Kantona Sarajevo)`, `canton (its budget)`, `council (Savjet ministarstva za visoko
  obrazovanje Kantona Sarajevo)`, `accreditation agency (Agencija za razvoj visokog obrazovanja i osiguranje
  kvaliteta, HEA)`, `higher education institution (visokoškolska ustanova)` with `(public)`, `(private)`,
  `(accredited)` where the text says so, `university (univerzitet)`, `University of Sarajevo (Univerzitet u
  Sarajevu)`, `college (visoka škola)`, `member unit (članica: fakultet, akademija, visoka škola, institut)` or
  `faculty`, `academy`, `institute` where the text names one, the organs `higher education institution (governing
  board; upravni odbor)`, `(senate; senat)`, `(rector; rektor)`, `(vice-rector; prorektor)`, `member unit (council;
  vijeće članice)`, `member unit (dean; dekan)`, `member unit (director)`, `university (rector) / college (director)`,
  `higher education institution (ethics council; etički savjet)`, `member unit (ethics board; etički odbor)`, `academic staff member (<title>)` (`(full professor; redovni
  profesor)`, `(associate professor; vanredni profesor)`, `(docent)`, `(senior assistant; viši asistent)`,
  `(assistant; asistent)`, `(lector; lektor)`, `(professor emeritus)`), `associate (saradnik)`, `student`, `student
  (first cycle)`, `student (part-time; vanredni student)`, `student (self-financing; samofinansirajući)`, `students'
  representative body (studentski parlament)`, `candidate for enrolment`, `candidate for appointment`, `selection
  committee (komisija za izbor)`, `Rectors' Conference`, `educational inspector`, `any person`. Lists lettered "a)" …
  "z)" are cited `tač. a`, lists "1)" `tač. 1`; a list that goes on with doubled or tripled letters ("aa)", "aaa)",
  the school law čl. 1 st. (4) and čl. 115, the higher education law čl. 3, 39, 69, 162) has no `tač.` form beyond "z)": every such item is a further norm on the paragraph,
  the item named at the start of `action` ("(item aa) …") and its `quote` copied from the item's own words; lists
  printed "1." or with dashes get one norm per item on the paragraph (MH-144). Sentences printed on a line of their
  own inside a paragraph or item (no number of their own) belong to that paragraph or item. Provisions 28/25 replaced
  or inserted (čl. 31, čl. 172a, čl. 175 st. (5) and (11)) carry a condition "as replaced by 28/25 (in force 25. 7.
  2025)" or "inserted by 28/25 (in force 25. 7. 2025)". Value keys are the MH-144, MH-148 and MH-175 ones. Leads
  noticed while reading: `documentation/leads/mh-220-ks-education.md`.
- Cantonal preschool and adult education laws of Kanton Sarajevo (MH-808: Zakon o predškolskom odgoju i obrazovanju u
  Kantonu Sarajevo 26/08 with 21/09, 33/21, 31/22; Zakon o obrazovanju odraslih 40/15 with 40/20; Bosnian, Latin) use the
  MH-744 addressees with the bodies as each law names them: `ministry (Ministarstvo za odgoj i obrazovanje Kantona Sarajevo)`
  in the preschool law, `ministry (Ministarstvo za obrazovanje, nauku i mlade Kantona Sarajevo)` in the adult education law,
  `government (Vlada Kantona Sarajevo)`, `pedagogical institute (Institut za preduniverzitetsko obrazovanje)`, `educational
  inspector (Prosvjetna inspekcija)`. Further ones: `preschool institution (supervisory board; nadzorni odbor)`, `EMIS`, `record
  of the child`, `record of employees`, `assistant or volunteer (asistent, volonter)`; `expert commission (ekspertna
  komisija)`, `special expert commission`, `accreditation body`, `study on the justification of founding (elaborat)`.
  Value keys: `year_of_life`, `count_from_ministry` / `_parents` / `_employees` / `_founder`, `area_m2_per_learner_min`,
  `area_m2_per_workplace_min`, `computers_per_learner_min`, `count_generations`, `multiple_of_guarantee_min`. Lists with
  dashes, and the unlabelled definitions of the adult education law's čl. 4, are one norm per item on the paragraph; the
  contents of one document (a programme, a notice, a contract, a founding decision) are one norm with a `covered` record.
  Leads: `documentation/leads/mh-808-ks-education.md`.
- Textbook, scientific research and student organisation laws of Kanton Sarajevo (MH-874: Zakon o udžbenicima 31/19 with 34/20,
  33/21; Zakon o naučnoistraživačkoj djelatnosti 26/16; Zakon o studentskom organizovanju 11/10; Bosnian, Latin) use the
  MH-808 addressees, the ministry as each law names it (`ministry (Ministarstvo obrazovanja i nauke Kantona Sarajevo)` in the
  2010 law). Textbooks: `publisher (izdavač)`, `textbook (udžbenik)`, `textbook standard (Udžbenički standard)`, `review team
  (stručni tim recenzenata)`, `reviewer (član stručnog tima recenzenata)`, `objections commission (Stručna komisija za
  razmatranje prigovora)`, `price commission (Komisija za najvišu cijenu)`, `Cantonal List (Kantonalni spisak)`, `author of a
  textbook (autor udžbenika)`. Research: the MH-428 forms (`council (Savjet za nauku)`, `research institute as an
  institution`, `research staff member (<title>)`, `candidate for <title>`). Students: `student organisation (studentska
  organizacija)`, `Students' Union (<organ>)` and `students' parliament (<organ>)` with `assembly; skupština`, `executive
  board; izvršni odbor`, `president; predsjednik`, `secretary; sekretar`; `students' council of an organisational unit
  (studentsko vijeće SPVU-e)`, `students' ombudsperson (studentski pravobranilac)`, `election commission (izborna komisija)`.
  Value keys: `paper_g_m2_min` / `_max`, `type_points_min` / `_max`, `whiteness_percent_below`, `opacity_percent_min`,
  `format_min` / `_max`, `in_law_degree_max`, `collateral_degree_max`; `percent_min_doctors` / `_masters`, `count_min_papers` /
  `_books`, `election_periods_min`, `consecutive_terms_max`; `ects_credits_min`, `reelections_max`, `share_members_min`,
  `amount_km_max`, `hours_min`, `first_day` / `last_day`. The contents of a statute or of the act on elections are one norm with
  `covered` records. Leads: `documentation/leads/mh-874-ks-education.md`.
- Cantonal education laws of Kanton 10 / Hercegbosanska županija (MH-229: Zakon o osnovnom školstvu and Zakon o
  srednjem školstvu, Narodne novine HBŽ 12/04 with their Zakon o izmjenama i dopunama 12/08 applied, and Zakon o visokom
  obrazovanju 9/09, as published; Croatian, ijekavian, Latin script; `canton-10/…`) use the MH-144, MH-148, MH-157 and
  MH-211 addressees with the canton's bodies named: `ministry (Ministarstvo znanosti, prosvjete, kulture i športa)` (the
  acts' 'Ministarstvo', 'nadležno ministarstvo' with a condition quoting it), `minister`, `government (Vlada Kantona)` or
  `government (Vlada Županije)` as the text names it, `Assembly (Skupština)`, `canton (Kanton; its budget)` / `canton
  (Županija; its budget)`, `municipality (općina)` and `local self-government unit (municipal council; općinsko vijeće)`,
  `(municipal administration body for education; općinsko tijelo uprave …)`, `pedagogical institute (Zavod za
  školstvo)`, `educational inspector (prosvjetni inspektor)`, `competent inspection (nadležna inspekcija)` (higher
  education), `founder (osnivač)`; school organs in their Croatian names (`school (director; ravnatelj)`, `(acting
  director; vršitelj dužnosti ravnatelja)`, `(school board; školski odbor)`, `(teachers' council; učiteljsko vijeće)` in
  the primary and `(teachers' council; nastavničko vijeće)` in the secondary law, `(class council; razredno vijeće)`,
  `(parents' council; roditeljsko vijeće)`, `(statute)`, `(rules; pravila … škole)`), the school's kind (`school
  (primary; osnovna škola)`, `(secondary; srednja škola)`, `(gymnasium; gimnazija)`, `(vocational; strukovna škola)`,
  `(art; umjetnička škola)`, `(private; privatna škola s pravom javnosti)`, `(special; posebna škola)`), `teacher
  (učitelj)` / `teacher (nastavnik)`, `teacher (class teacher; razrednik)`, `teacher (vocational teacher; stručni
  učitelj)`, `teacher (religious education teacher; vjeroučitelj)`, `professional associate (stručni suradnik)`, `trainee
  (pripravnik)`, `school employee (djelatnik škole)`, `pupils' residence (učenički dom)`, `adult education provider
  (organizator obrazovanja odraslih)`, `adult learner (polaznik)`, `candidate for enrolment (kandidat za upis)`,
  `responsible person (ravnatelj škole ili druga odgovorna osoba)`; in higher education the MH-211 forms
  (`higher education institution (visokoškolska ustanova)` and its organs, `university (Sveučilište u Mostaru)`,
  `organisational unit (ustrojbena jedinica)`, `registrar commission (povjerenstvo matičara)`, `students' representative
  body (studentsko predstavničko tijelo)`, `student ombudsman (studentski pravobranitelj)`, `electoral commission
  (izborno povjerenstvo)`). The school laws number no paragraph and cite them by position ('stavka 2. ovog članka'):
  `čl. N st. P` is the P-th entry of `paragraphs` (meta.json `paragraphs_by_position`), an article of one entry `čl. N`;
  items 'a)' are `tač. a`, items '1.' and dashes one norm per item on the paragraph ("(item 3) …"). The higher education
  law prints '(1)' …: `st. P` is the printed number; a paragraph no `st.` reaches (čl. 118 '2)', the second '(2)' of čl.
  145) is cited on the article with a condition naming it. Provisions 12/08 wrote, changed or inserted carry "as amended
  by" / "as replaced by" / "inserted by 12/08 (in force 2008-12-16)" (on the norm of the piece it changed where it
  changed a word or added an item); in the secondary law, whose čl. 16–119 12/08 renumbered 15–118, renumbered-only
  articles carry none, and references left at their 12/04 numbers are quoted as printed with a condition naming the
  provision they seem to mean. Printing slips are quoted as printed (meta.json notes list them). Contents of a founding
  act, statute, enrolment decision or notice, register, information system or study programme are one norm and a
  `covered` record. Penal provisions follow MH-119 (the school laws fine only the director or other responsible person).
  Further value keys: `applies_from_school_year`, `deadline_month_day` / `deadline_day_month` (a string, 'MM-DD' /
  'DD-MM' as written), `distance_km_min` / `distance_km_above`, `grade_level_max_class_teaching`, `shifts_above`,
  `count_teachers`, `count_parents` (a board's members by who elects them), `retention_years`, `age_years_below`,
  `duration_years_max`, `duration_months_min` / `_max`, `teaching_weeks_min_final_grades`, `average_below`,
  `extension_fraction`; in higher education `study_programmes_min`, `scientific_fields_min`, `arts_fields_min`,
  `count_min_founder_representatives`, `deadline_months_max`, `renewals_count`, `period_academic_years`,
  `last_study_period_years`, `sessions_per_month_min`, `members_fraction`, `checks_per_year`, `days_before_election_min`,
  `voting_hours_min`, `ects_credits_per_semester`, `hours_per_credit_min` / `_max`, `letter_grade`, `points_total`,
  `points_teaching`, `points_final_exam`, `teaching_weeks_min_trimester`. Notes on the acts: `corpus/notes/canton-10.md`.
- The Kanton 10 / Hercegbosanska županija preschool, adult education, recognition, education inspection and research laws
  (MH-827; Croatian, Latin script; `canton-10/…`, five acts listed in `corpus/notes/canton-10.md`) use the MH-229 addressees
  above, and: in the preschool law `preschool institution (predškolska ustanova)` with its organs (`(director; ravnatelj)`,
  `(governing board; upravno vijeće)`, `(professional council; stručno vijeće)`, `(professional group; stručni aktiv)`,
  `(parents' council; vijeće roditelja)`, `(responsible person; odgovorna osoba)`), `founder (osnivač) of a preschool
  institution`, `educator (odgojitelj)`, `ministry of health (…)`, `local self-government unit (municipal service competent
  for social care; …)`; in the adult education law `adult education provider (organizator obrazovanja odraslih)`, `adult
  education programme`, `adult learner (polaznik)`, `andragogical staff member (andragoški djelatnik)`; in the recognition
  law `recognition authority (Ministry; for master's and doctoral degrees and for continuing studies the competent body of
  Sveučilište u Mostaru)`, `applicant (podnositelj zahtjeva)`; in the inspection law `educational inspector (prosvjetni
  inspektor)`, `Educational Inspection (Prosvjetna inspekcija)`, `supervised institution (head; rukovoditelj)`, `(director;
  ravnatelj)`, `(employee; zaposlenik)`, `(school board or governing board; …)`, `urgent measures (hitne mjere)`; in the
  research law `ministry (Ministarstvo društvenih djelatnosti)` (its name in 1999), `research legal person
  (znanstvenoistraživačka pravna osoba)`, `research institute (scientific council; znanstveno vijeće)` and one `candidate
  for …` per title. The preschool, recognition and research laws are cited by position (`paragraphs_by_position`); in the
  other two `st. P` is the printed number, and a paragraph printed without one is cited on the article with its quote.
  Items 'a)' are `tač. a`; items '1.' and dashes give one norm each on the paragraph ("(item 3) …", "(indent 3) …"); adult
  education čl. 2 item l), printed '1)', is cited on the paragraph. Contents of an act, register or programme are one norm
  and a `covered` record. Provisions 5/09 or 10/26 wrote carry "as replaced by" / "inserted by 5/09 (in force 2009-06-29)"
  or "10/26 (in force 2026-08-26)". Further value keys: `age_years_above_completed_primary`, `duration_months_grades_1_to_5`
  / `_6_to_9`, `measure_months_max`, `members_min` / `_max`, `year_starts_on`, `year_ends_on`, `traineeship_years`,
  `term_months_max`, `doctors_min`, `masters_min`, `employees_max`, `elections_max_associate_assistant`,
  `elections_max_senior_assistant_researcher`. Leads: `documentation/leads/mh-827-kanton-10-education.md`.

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

- Cantonal education laws of Tuzlanski kanton (MH-166: Zakon o osnovnom odgoju i obrazovanju and Zakon o srednjem
  obrazovanju i odgoju, 10/20 – prečišćeni tekst, Serbian edition in Cyrillic, and Zakon o visokom obrazovanju, 21/21 –
  prečišćeni tekst, Bosnian, each with its later amending laws applied; amending laws printed in another edition put
  Latin Bosnian or Croatian words into Cyrillic articles and Cyrillic into Latin ones, as `meta.json` says) use the
  MH-144 and MH-148 addressees with the canton's bodies named in English and, in parentheses, in Latin letters:
  `ministry (Ministarstvo obrazovanja i nauke TK)`, `minister`, `government (Vlada Kantona)`, `Assembly (Skupština
  Kantona)`, `canton (Kanton; its budget)`, `pedagogical institute (Pedagoški zavod TK)`, `council (Savjet za visoko
  obrazovanje)` and the other councils by name, `Council of National Minorities (Vijeće nacionalnih manjina TK)`,
  `educational inspector (kantonalni prosvjetni inspektor)`, `local self-government unit`; school organs as in MH-148
  (`school (director; direktor)`, `school (school board; školski odbor)`, `school (temporary school board; privremeni
  školski odbor)`, `school (teachers' council; nastavničko vijeće)`, `school (class council; odjeljensko vijeće)`,
  `school (parents' council; vijeće roditelja)`, `school (pupils' council; vijeće učenika)`, `school (acting director;
  vršilac dužnosti direktora)`), `teacher`, `professional associate (stručni saradnik)`, `associate (saradnik)` (an
  assistant for pupils' inclusion), `non-teaching staff (vannastavno osoblje)`, `school employee (zaposlenik)`, `pupil`,
  `adult learner (polaznik)`, `parent`, `founder (osnivač)`, `selection committee (komisija)`, `employer` (practical
  training); in higher education the MH-148 forms (`higher education institution`, `university`, `faculty`, `academy`,
  their organs `(governing board; upravni odbor)`, `(senate)`, `(rector)`, `(dean)`, `(teaching and research council;
  nastavno-naučno vijeće)`, `organisational unit (council; vijeće)`), `academic staff member (<title>)`, `student`,
  `students' representative body (predstavnički organ studenata)`, `accreditation agency` (HEA), `registrar commission
  (komisija matičara)`. `addressee`, `action` and `conditions` are written in English; terms in parentheses in Latin
  letters (transliterated from Cyrillic); `quote` is copied verbatim from `articles.jsonl` in the script printed there.
  Lists lettered in Cyrillic ('а)', 'б)', 'ц)' …) have no `tač.` form: each item is a further norm on the paragraph,
  the item named at the start of `action` ("(item б) …"), its quote copied from the item; lists lettered in Latin
  ('a)', 'b)' …, also those a Latin amending law put into a Cyrillic article) are cited `tač. a`. Provisions an amending
  law wrote, changed or inserted carry a condition "as amended by" / "as replaced by" / "inserted by" with its gazette
  number (e.g. "inserted by 5/25"); provisions applying only in a transitional period carry the period as a condition.
  The canton's preschool, adult education and research laws (MH-697: Zakon o predškolskom odgoju i obrazovanju, 10/20 –
  prečišćeni tekst, Serbian Cyrillic, with 5/22, 5/25 and 18/25; Zakon o obrazovanju odraslih, 9/15, Serbian Cyrillic,
  with 5/22; Zakon o naučnoistraživačkom radu, 14/17, Bosnian, with 8/21, 16/22, 9/23, 3/24, 2/25 and 18/25) follow the
  same forms with the MH-418/MH-422 preschool and adult education addressees and the MH-428 research ones. Preschool:
  `preschool institution` with `(public)`, `(private)`, `(director; direktor/ravnatelj)` (5/22 restates čl. 53, 69, 73
  with 'ravnatelj'), `(acting director; vršitelj dužnosti ravnatelja)`, `(governing board; upravni odbor)`, `(temporary
  governing board; privremeni upravni odbor)`, `(professional council; stručno vijeće)`, `(professional group; stručni
  aktiv)`, `(parents' council; vijeće roditelja)`, `preschool institution employee (zaposlenik)`, `educator (odgajatelj)`,
  `trainee (pripravnik)`, `assistant (asistent)`, `nurse (njegovateljica djece)`, `user of services (korisnik usluga;
  parent)`, `local self-government unit (city or municipal council; gradsko/općinsko vijeće)`, `directors' group (aktiv
  ravnatelja)`, `any person (legal person)`, `any person (natural person as a craftsman; obrtnik)`; keys `count_above`,
  `prison_months_above` / `_below`, `period_days_max` (fixed-term hiring), `applies_from` (čl. 91a, deferred to 2025-09-01 by
  5/25 čl. 11). Adult education: `adult education provider (organizator obrazovanja odraslih)` with `(formal; …)`,
  `(non-formal; …)`, `adult education centre (Centar za obrazovanje odraslih)` with `(private institution)` and
  `(director; ravnatelj)`, `adult (odrasli)`, `adult learner (polaznik)`, `teacher (nastavnik)`, `programme deliverer
  (izvođač programa)`, `commission (komisija) appointed by the minister` (accreditation), `chambers and employers'
  associations (Privredna komora, Obrtnička komora, udruženja poslodavaca TK)`, `employment service (Služba za
  zapošljavanje TK)`, `educational inspector (inspekcija za obrazovanje)`, and `court` for a protective measure stated in
  the passive (with a condition that the text names no body); keys `period_months_grades_1_5` / `_6_9`,
  `count_appointed_on_competition` / `count_from_employees`, `deadline_months_min`, `hours_min` / `hours_max`,
  `period_days_min`. Research: `council (Kantonalni savjet za nauku i tehnologiju)`, `research organisation
  (naučnoistraživačka organizacija)`, `public research organisation`, `research institute (naučnoistraživački /
  istraživačkorazvojni institut)` with `(governing board; upravni odbor)`, `(scientific council; naučno vijeće)`,
  `(director)`, `(acting director)`, `virtual research institute (virtuelni institut)`, `research centre`, `scientific
  association`, the technology bodies by name (`business-technology incubator`, `science and technology park`, `technology
  transfer centre`, …), `researcher (istraživač)`, `research staff member (<title>)`, `distinguished scientist (zaslužni
  naučnik)`, `evaluation commission (komisija za ocjenu rada)`, `media (mediji)`, `inspection (Kantonalna uprava za
  inspekcijske poslove TK)`; keys `count_min_scientific_title`, `count_min_research_associate_or_higher`,
  `count_min_external`, `fraction_max_employed`, `appointments_max`, `percent_min` (a budget share), `period_years_options`
  (a string, "3 or 10"), `sick_leave_months_above`. In the research law's čl. 2 st. 1, lettered past z) with 'x)', 'y)', and
  in the adult education law's čl. 2, a Cyrillic list with one Latin item 'k)' that 5/22 inserted, the lists have no `tač.`
  form: each item is a further norm on the paragraph. Contents of a founding decision, plan, programme, competition notice,
  contract or documentation list are one norm and a `covered` record. Leads: `documentation/leads/mh-697-tk-preschool.md`,
  `mh-697-tk-adult.md`, `mh-697-tk-research.md`.
  The canton's University law (MH-701: Zakon o Univerzitetu u Tuzli, 9/08, Bosnian, with 8/10 and 7/11, Serbian
  Cyrillic, and 13/24) follows the MH-422 University forms with the canton's bodies: `University (Univerzitet u Tuzli)`
  and its organs `University (governing board; upravni odbor)`, `(senate; senat)`, `(rector; rektor)`, `(vice-rector;
  prorektor)`, `(supervisory board; nadzorni odbor)` (abolished, čl. 42), `organisational unit (organizaciona jedinica)`,
  `organisational unit (teaching and research council, or arts and teaching council; naučno-nastavno / umjetničko-nastavno
  vijeće)`, `(dean; dekan)`, `(vice-dean; prodekan)`, `(institute; institut)`, `Student Centre (director; direktor
  Studentskog centra)`, `founder (Skupština Tuzlanskog kantona)`, `government (Vlada Kantona)`, `ministry (Ministarstvo
  obrazovanja, nauke, kulture i sporta TK; 'Ministarstvo')` (the name the law prints), `candidate for rector` / `vice-rector`
  / `dean` / `member of the governing board` for eligibility rules; a dismissal the text puts in the passive is the
  permission of the electing body with the condition 'the text names no body' and the article that names it (čl. 25, 34,
  35b). The list of activities (čl. 8 st. 1, items 1)–28)) and of organisational units (čl. 12 st. 4) get one `definition`
  per item; čl. 18 st. (1), lettered a) in Latin and б)–л) in Cyrillic since 8/10, and čl. 35a st. (1), lettered in
  Cyrillic, have no `tač.` form: each item is a further norm on the paragraph. Keys `diameter_mm` (seals),
  `fraction_min` ('2/3'), `count_from_founder` / `count_from_senate`, `count_min_councils`, `fraction_above_board` ('1/2',
  'nadpolovična većina'), `reelections_max`, `period_months_min_exclusive`, `in_force_days_after_publication`. Provisions
  of 8/10, 7/11 and 13/24 carry 'inserted by' / 'as replaced by' / 'numbered … by' with the law's entry into force; the
  transitional čl. 42–44 carry the transitional period. Leads: `documentation/leads/mh-701-tk-university.md`.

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

- The Tuzlanski kanton research bylaws (MH-1265: Službene novine TK 15/18 with 18/22, 16/18, 17/18 with 20/22 and 4/26, 18/18 with
  3/26) follow the research law's conventions (MH-697) and add `research organisation (…; applicant for entry in the Register)`, `commission
  (komisija for establishing the conditions of entry)`, `evaluation commission (komisija za ocjenu rada)`, `research organisation (registered;
  registrirana znanstvenoistraživačka organizacija)`, `other expert (ostali stručnjak, čl. 3 item e)`, `person entered in the Register of
  researchers` / `of technology developers`, and `legal person` / `natural person (applicant for entry …)`. A condition of entry is an
  `obligation` of the applicant ('mora da ima'), one norm per item; its action starts with 'condition'. In the register of organisations
  čl. 3 st. 2 c) the two numbers joined by a slash are two norms. Lists with dashes and the contents of forms and registers are one
  norm with a `covered` record. The second 'čl. 2 st. (3)' of the technology rulebook and the paragraph '3)' of čl. 6 of the researchers'
  rulebook have no `st.` form: the norm is on the article, the record on `¶4` / `¶3`. Keys `count_min_scientific_title`,
  `count_min_research_associate_or_higher`, `count_min_scientific_adviser_or_full_professor`, `count_min_tenants`, `count_min_members`,
  `count_of`, `period_months_max`, `width_mm`, `height_mm`.

- The Kanton Sarajevo rulebook on the Register of research institutes (MH-1288: Službene novine KS 22/22) follows the research law's
  conventions (MH-874), with `ministry (Ministarstvo za nauku, visoko obrazovanje i mlade Kantona Sarajevo)` as the rulebook names it and
  `Register of research subjects (Registar naučnoistraživačkih subjekata)` for what the book contains and looks like (one `definition` per
  column). The form is the entry `Prilog`, one paragraph per row, with one norm. Keys `count_leaves`, `count_pages`, `font_size_*`.
