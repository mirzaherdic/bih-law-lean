# MH-212: Zapadnohercegovački kanton, Zakon o visokom obrazovanju (10/09): what was compared, proposed, dropped and left

Reader's notes for the parent session (no finding, record or ledger entry written here). Every candidate below is a
proposal to be reread against the articles.

ŽZH = Zakon o visokom obrazovanju, Narodne novine Županije Zapadnohercegovačke 10/09
(`corpus/canton-zapadnohercegovacki/zakon-o-visokom-obrazovanju`; as published, never amended per the meta amendment check;
published 6 July 2009 per the masthead, in force on the eighth day after publication, čl. 166, so from 14 July 2009,
reckoned). FW = Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini, Službeni glasnik BiH 59/07, 59/09
(`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini`; 59/07 of 7. 8. 2007, 59/09 of 28. 7. 2009, which
changed only čl. 6 and čl. 61 st. 2).

## 1. Read in full

- ŽZH: all 166 entries with `show.py articles` (čl. 1–166). Order: čl. 1–13 (subject, scope, principles; čl. 2 st. 1
  extends the act to institutions the Županija founded or co-founded with their seat outside it), then the penal,
  transitional and final articles čl. 149–166, then čl. 14–148 in order. meta.json notes read (printed numbering: čl. 61
  (1), (3)–(6); čl. 113 (8), (9); čl. 122 '1)'; čl. 124 (1), (2), (1), (2); čl. 142 (1), (2), (2), (3); čl. 80 items d)–f)
  only; čl. 131 two lists a)–f), a)–k); citations below use the printed numbers, as `show.py article` resolves them, e.g.
  čl. 61 st. 6 is the institute's legal personality).
- FW: all 66 articles (čl. 1–66). Binding words: čl. 63 st. 1 ('Zakoni Republike Srpske i kantonalni zakoni iz oblasti
  visokog obrazovanja uskladit će se s odredbama ovog zakona u periodu od šest mjeseci nakon njegovog stupanja na snagu');
  st. 2 leaves to cantonal law 'Sva pitanja … koja nisu regulirana ovim zakonom'. ŽZH never names FW (search 'Okvirn': no
  hit) and has no clause on its priority; every entity_vs_state candidate below carries the open question MH-149 recorded
  (whether the State could bind cantonal higher-education law; BiH Constitution čl. III), as BIH-0326, BIH-0566, BIH-0701 do.
  No FBiH framework law on higher education is in corpus.
- Leads: `documentation/leads/mh-211-zzh-education.md`, section "Zakon o visokom obrazovanju (10/09)", each dispositioned in
  section 3. Models and earlier decisions of the same shapes: `mh-203-hnk-higher.md`, `mh-176-zdk-higher.md` (in full),
  `mh-158-zp-higher.md`, `mh-185-bpk-higher.md` (skimmed: sections 1–2, decisions). The ŽZH act is the template the
  Posavski law (1/10, 4/11) also follows (same wording in čl. 20, 58/61, 74/77, 132/135); the Posavski articles were
  read for comparison (čl. 20, 58, 68, 74, 132), so that where ŽZH departs from the shared template it shows.
- Findings read with show.py (titles, kind, status, and the explanation where the shape is repeated): BIH-0267, 0280, 0326,
  0332, 0336, 0365, 0366, 0540, 0565, 0566, 0662–0669, 0701–0708 (titles), 0733–0741 (titles), 0757, 0758, 0773–0776.
- Tools: `python3 scripts/corpus/definitions.py <ŽZH>` (8 definitions: čl. 28, 29, 76 st. 1, 103 st. 2 tač. a–b, 130,
  144, 159; no circle, no same-term pair); `python3 scripts/bulk/triage.py <ŽZH>` (11 groups, 3 eligible: čl. 116/period,
  čl. 135/count, čl. 135/percent; finite leads čl. 63 st. 1, čl. 94 st. 1 tač. a; composition čl. 16 st. 7, 19 st. 2,
  48 st. 1, 57 st. 2, 73, 74, 116 st. 4, 116 st. 8); `python3 scripts/bulk/reading_leads.py --text <ŽZH>` (domain čl. 1;
  temporal čl. 25, 136, 154–166; event deadlines čl. 154 st. 2, 155, 156 st. 1, 157 st. 2, 5, 7, 162 st. 2, 163 st. 2–3;
  exclusive 'and' čl. 128 st. 1). `scripts/discovery/run.py` was not run (no schedule written; section 5).
- Not used (not in corpus or not needed): Zakon o Sveučilištu u Mostaru (čl. 164), Zakon o visokom školstvu 6/04 (čl. 165),
  the FBiH Zakon o ustanovama (čl. 13), the Government's Standardi i normativi and the minister's rulebooks (čl. 155–156);
  the FBiH Zakon o radu and ZUP are in corpus but no pair needed them; the state accreditation decisions (96/16, 47/17) and
  the state register rulebook were not reread (no candidate rests on them).

## 2. Proposed candidates (8)

Quotes copied from `show.py article <dir> "<citation>"` output. The ŽZH norm citations resolve with show.py as given.

### C1. Re-election of a rector or college director: elected for four years 'i može biti ponovo izabran' without a limit (Okvirni zakon o visokom obrazovanju čl. 18 st. 5) vs Zapadnohercegovački kanton lets the rector and the director be re-elected 'još jedanput' only (Zakon o visokom obrazovanju čl. 52 st. 1)

- kind `permission_conflict`, scope `entity_vs_state`, severity low (one election every four years per institution; as
  BIH-0326, BIH-0701). Nearest: BIH-0326 (RS 'sa mogućnošću još jednog izbora', certified) and BIH-0701 (ZDK, two
  consecutive mandates, candidate). ŽZH is closer to BIH-0326 than to BIH-0701: the bar is on any third mandate, not only
  a consecutive one.
- Norms:
  1. Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini, Službeni glasnik BiH 59/07, 59/09, čl. 18 st. 5:
     "Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran."
  2. Zakon o visokom obrazovanju, Narodne novine Županije Zapadnohercegovačke 10/09, čl. 52 st. 1: "Rektora sveučilišta i
     ravnatelja visoke škole bira senat na temelju javnog natječaja, na mandat od četiri godine, i mogu biti ponovo
     izabrani još jedanput."
  3. FW čl. 18 st. 1 (context): "Rektora javnog univerziteta bira senat na osnovu javnog konkursa."
  4. FW čl. 63 st. 1 (binding): "Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se
     s odredbama ovog zakona u periodu od šest mjeseci nakon njegovog stupanja na snagu."
- Draft explanation. Addressee: the senate electing the rector of a university or the director of a college to which the
  act applies (ŽZH čl. 52 st. 1, čl. 58 st. 1 tač. f; FW čl. 16 st. 2, čl. 18 st. 1, 3). FW čl. 18 st. 5 makes a rector
  or director re-electable with no number (FW counts where it means to: čl. 33 st. 1 'bez mogućnosti reizbora'); ŽZH čl.
  52 st. 1 allows re-election 'još jedanput', i.e. at most two mandates in all. Witness: a full professor elected rector
  of a public university under the act for 2018–2022 and re-elected for 2022–2026 applies in 2026, after a public
  competition, for a third mandate; FW allows the senate to elect him, ŽZH forbids it. Control: the first re-election
  is allowed by both. Priority: different legal orders, so neither specialis nor posterior (ŽZH 2009 is later than FW
  2007, but posterior does not cross orders); no clause of either act defers to the other. Within ŽZH, čl. 6 tač. a
  (the institution's right 'izabrati svoja upravna i rukovodna tijela i odrediti im mandat') yields to čl. 52 st. 1 as
  the special rule (no intra-act pair). Doubts: (1) the other reading of BIH-0326 (FW leaves the number of mandates to
  the institution's autonomy, FW čl. 22 'izabrati svoja upravna i rukovodna tijela i odrediti im mandat'; but the limit
  here is set by the canton's law, not by the institution); (2) binding force (MH-149). ŽZH čl. 52 st. 1 covers private
  institutions too; FW čl. 18 st. 5 is not limited to public ones, but the witness uses a public university to stay on
  FW čl. 18 st. 1's ground.

### C2. Legal personality of a scientific institute within a university: a scientific institute, a research unit of the university, may have the status of a legal person, set by the founding act (Zapadnohercegovački kanton Zakon o visokom obrazovanju čl. 61 st. 4, 6) vs from one year after the framework law's entry into force the units of a higher education institution (faculties, institutes, …) have no legal personality independent of the institution (Okvirni zakon o visokom obrazovanju čl. 20 st. 1–2)

- kind `permission_conflict`, scope `entity_vs_state`, severity medium (as BIH-0566, BIH-0757). Nearest: BIH-0566 (Posavski,
  same words) and BIH-0757 (SBK). A new canton's act, so a new finding.
- Norms:
  1. ŽZH čl. 61 st. 6: "Znanstveni institut može imati status pravne osobe što se utvrđuje osnivačkim aktom."
  2. ŽZH čl. 61 st. 4: "Znanstveni institut je znanstvenoistraživačka ustrojbena jedinica sveučilišta koja obavlja
     fundamentalna, primijenjena i razvojna istraživanja iz odgovarajućeg znanstvenog područja."
  3. FW čl. 20 st. 2: "S ciljem promocije i osiguranja integracije akademskog, finansijskog i prostornog planiranja i
     razvoja ustanove, godinu dana nakon stupanja na snagu ovog zakona, takve jedinice neće imati pravni subjektivitet
     nezavisno od ustanove."
  4. FW čl. 20 st. 1: "Statut visokoškolske ustanove predviđa organizacionu strukturu unutar ustanove koju čine jedinice
     koje mogu biti fakulteti, instituti, centri, akademije ili škole."
  5. FW čl. 63 st. 1 (as C1).
  Context (not norms of the finding): ŽZH čl. 61 st. 5 "Ustrojbene jedinice ne mogu imati status pravne osobe." (st. 6 is
  its exception: settled within ŽZH); čl. 154 st. 1 "kao i znanstvene ustrojbene jedinice (instituti) i druge pravne osobe
  u sastavu Sveučilišta" (institutes as legal persons exist).
- Draft explanation: as BIH-0566 word for word, the citations shifted by ŽZH's printed numbering (st. 4 definition,
  st. 5 rule, st. 6 exception). Addressees: the founder(s) of a university under the act (čl. 2 st. 1) adopting or amending
  the founding act, and the registering court. Witness: in 2026 the founders amend the founding act so that a scientific
  institute of the university has the status of a legal person; ŽZH st. 6 allows it; FW čl. 20 st. 2 forbids a unit's
  legal personality independent of the institution from one year after 59/07 (August 2008), long before. Priority:
  different orders; no clause. Doubts: as BIH-0566 ('nezavisno od ustanove' read as allowing a dependent personality;
  'osnivačkim aktom' as the founding act of a separate person; binding force). ŽZH čl. 60 st. 2 (units for
  commercialisation) and čl. 64 (powers in legal transactions under the university's name) do not grant personality.

### C3. The term 'univerzitet' limited to institutions with at least five study programmes in at least three listed scientific areas (Okvirni zakon o visokom obrazovanju čl. 10 st. 2) vs Zapadnohercegovački kanton lets a university in the field of arts be founded if it has all three levels of study in at least three areas of art (Zakon o visokom obrazovanju čl. 10 st. 3)

- kind `permission_conflict`, scope `entity_vs_state`, severity low (no arts university is known under the act; the
  Sveučilište u Mostaru has an Akademija likovnih umjetnosti as a unit, čl. 154 st. 1). Nearest: BIH-0706 (ZDK, same
  words), BIH-0668 (TK), BIH-0739 (BPK).
- Norms:
  1. FW čl. 10 st. 2 (second item): "odnosi se na visokoškolsku ustanovu koja realizira najmanje pet različitih studijskih
     programa iz najmanje tri naučne oblasti – prirodne nauke, tehničke nauke, biomedicina i zdravstvo, biotehničke nauke,
     društvene nauke i humanističke nauke."
  2. ŽZH čl. 10 st. 3: "Izuzetno od stavka (1) ovog članka sveučilište u polju umjetnosti može se osnovati ako ima sve tri
     razine studija iz najmanje tri područja umjetnosti."
  3. ŽZH čl. 10 st. 2 (the general rule, FW's words): "koja realizira najmanje pet različitih studijskih programa iz barem
     tri znanstvena područja – prirodne znanosti, tehničke znanosti, društvene znanosti, biomedicina i zdravstvo,
     biotehničke i humanističke znanosti."
  4. ŽZH čl. 28 st. 2 (the licence fixes the kind): "Licencom se utvrđuju vrsta visokoškolske ustanove, akreditirani
     studijski programi kao i stupnjevi i diplome koje se mogu dodjeljivati."
  5. FW čl. 63 st. 1 (as C1).
- Draft explanation: as BIH-0706. Addressees: the founder (čl. 15) and the Ministry licensing 'vrsta visokoškolske
  ustanove' (čl. 28). Witness: a founder sets up a 'sveučilište' with first, second and third cycles in music, fine arts
  and drama only; ŽZH st. 3 allows it; FW limits the term to institutions with five programmes in three of the six listed
  scientific areas, none of which is the arts (ŽZH itself sets 'područja umjetnosti' apart from 'znanstvena područja').
  Within ŽZH st. 3 is an express exception (its 'od stavka (1)' should read 'od stavka (2)': section 6). Doubts: as
  BIH-0668/0706 ('ograničen je … odnosi se na' read as a restriction on what may be founded); binding force.

### C4. Employment contract of academic staff: fixed-term, for the period of election (Okvirni zakon o visokom obrazovanju čl. 33 st. 4) vs Zapadnohercegovački kanton: fixed-term 'ako ugovorom nije drukčije određeno', so a contract may provide another term or none (Zakon o visokom obrazovanju čl. 71 st. 2)

- kind `permission_conflict`, scope `entity_vs_state`, severity low (on the reading below it bites only at private
  institutions, because ŽZH čl. 82 st. 1 ties employment at public ones to the periods of čl. 70). Nearest: BIH-0663 (TK)
  and BIH-0734 (BPK), both `duty_conflict` (a duty to conclude an indefinite contract on request); here a permission.
  BIH-0366 (rejected: full professor, specialis) fixes the control.
- Norms:
  1. FW čl. 33 st. 4: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na
     period na koji je izabran."
  2. ŽZH čl. 71 st. 2: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, ako
     ugovorom nije drukčije određeno."
  3. ŽZH čl. 70 st. 1 tač. d (the period): "docent na razdoblje od pet godina s mogućnošću reizbora;"
  4. ŽZH čl. 82 st. 1 (public institutions, the special rule): "Radni odnos u javnoj visokoškolskoj ustanovi zasniva se
     putem javnog natječaja, odnosno javnog oglasa, a na razdoblje kako je određeno člankom 70. ovoga Zakona."
  5. ŽZH čl. 15 st. 3 (private institutions exist): "Visokoškolske ustanove mogu biti javne i privatne."
  6. FW čl. 63 st. 1 (as C1).
- Draft explanation. Addressee: a private higher education institution under the act and the member of its academic
  staff, concluding the contract. ŽZH copies FW čl. 33 st. 4 but replaces 'i to na period na koji je izabran' by 'ako
  ugovorom nije drukčije određeno' (the shared template's Posavski čl. 68 st. 2 keeps FW's words, so the departure is
  ŽZH's). Witness: a docent elected for five years (čl. 70 st. 1 tač. d) at a private university in the Županija in 2026
  concludes with it a contract of indefinite duration, as the contract provides; ŽZH allows it ('ako ugovorom nije
  drukčije određeno'); FW requires a fixed-term contract for the period of election. A second witness on the same words: a
  one-year contract for the same docent (ŽZH: any fixed term; FW: five years). Control: a full professor (FW čl. 33 st. 2,
  ŽZH čl. 70 st. 2, indefinite in both; BIH-0366) and a public institution (ŽZH čl. 82 st. 1 'na razdoblje kako je
  određeno člankom 70.' prevails within ŽZH over čl. 71 st. 2 as the special rule for public institutions, so the
  public-institution case honours FW). Priority: different orders; no clause. Doubts: (1) 'ugovorom' may be a misprint for
  'zakonom' (pointing at čl. 70 st. 2 and the permanent college professor, čl. 70 st. 3 tač. c), or mean a collective
  agreement; on the words it lets the parties' contract set the term. (2) Whether čl. 82 st. 1 is read as fixing the
  contract's term or only the period of the post at public institutions; if it does not, the witness extends to public
  institutions (severity medium). (3) Binding force.

### C5. Split of a subject's 100 points between coursework and the final exam: the study programme sets it, with pre-exam obligations at no less than 30 and no more than 70 points (Zapadnohercegovački kanton Zakon o visokom obrazovanju čl. 135 st. 6, st. 2) vs every subject carries 70 points earned during teaching and 30 on the final exam (čl. 135 st. 7)

- kind `permission_conflict`, scope `intra_act`, severity medium (every subject of every study programme; as BIH-0565,
  BIH-0758). Nearest: BIH-0565 (Posavski čl. 132 st. 7 vs st. 8, certified) and BIH-0758 (SBK).
- Norms:
  1. ŽZH čl. 135 st. 6: "Studijskim programom utvrđuje se odnos bodova stečenih u predispitnim obvezama i na ispitu, s tim
     da predispitne obveze ne mogu iznositi manje od 30 ni više od 70 bodova."
  2. ŽZH čl. 135 st. 7: "Svaki predmet ukupno nosi 100 obrazovnih bodova, koje student kroz aktivnost tijekom nastave
     ostvaruje 70, a na završnom ispitu 30 obrazovnih bodova"
  3. ŽZH čl. 135 st. 9 (reading): "na obvezni završni ispit izlazi student koji je tijekom nastave ostvario od 40.0 do
     70.0 %"
  4. ŽZH čl. 135 st. 2 (the same rule printed twice): "Studijskim programom utvrđuje se odnos bodova stečenih u
     predispitnim obvezama i na ispitu, s tim da pred ispitne obveze ne mogu iznositi manje od 30 ni više od 70 bodova."
  Unit: st. 8 "Jedan obrazovni bod predstavlja 1.0 % usvojenog znanja, vještina i kompetencija."
- Draft explanation: as BIH-0565, with one difference: in ŽZH both st. 2 and st. 6 bound the pre-exam points (Posavski st.
  2 bounded the exam points), so st. 2 and st. 6 are one rule printed twice (st. 5 also repeats st. 1). Addressee: the
  council that adopts a study programme with the consent of the senate and the Ministry (čl. 127 st. 1; the programme
  fixes 'način provjere znanja za svaki predmet', tač. h) and the institution grading under it. Witness: a programme adopted
  in 2026 gives a subject 50 pre-exam points and 50 on the final exam; st. 6 (st. 2) allows it; st. 7 requires 70/30.
  70/30 honours both, so permission against duty (st. 7 empties st. 6's choice). Priority: one act, one article, equal
  scopes, no clause: unsettled within the act. Reading: st. 7 as a rule ('Svaki predmet ukupno nosi', no qualifier), st.
  9's 40.0–70.0 % frame matching it; with st. 6's lower range (30–39 pre-exam points) no student could reach the 40.0 %
  st. 9 asks for the final exam, so nobody could pass (the BIH-0565 `st10_unreachable` remark). Doubts: (1) st. 7 as a
  description of the model split; (2) 'predispitne obveze' and 'aktivnost tijekom nastave' as the same points (st. 5
  supports). Grade 2 printed for both 'E' and 'D' (st. 3) is no further collision (section 4).

### C6. Content of the public documents other than the diploma: the higher education institution adopts the detailed rule (Zapadnohercegovački kanton Zakon o visokom obrazovanju čl. 38 st. 2), and the diploma's content the competent State body (čl. 38 st. 3), vs the Ministry or the minister to adopt within one year 'bliže propise o … sadržaju javnih isprava iz članka 38.' (čl. 155 tač. c)

- kind `duty_conflict`, scope `intra_act`, severity low (as BIH-0267, BIH-0774: who adopts one act). Nearest: BIH-0267
  (USK, certified: a transitional item citing the article that names another body) and BIH-0774 (HNK).
- Norms:
  1. ŽZH čl. 38 st. 2: "Bliži propis o sadržaju javnih isprava, osim diplome i dodatka diplomi donosi visokoškolska
     ustanova."
  2. ŽZH čl. 155 tač. c: "Nadležno ministarstvo odnosno ministar će u roku od godinu dana od dana stupanja na snagu ovog
     zakona donijeti bliže propise o: … c) sadržaju javnih isprava iz članka 38. ovog Zakona,"
  3. ŽZH čl. 38 st. 3 (the diploma): "Bliži propis o sadržaju diplome i dodatka diplomi donosi nadležno državno tijelo."
  4. ŽZH čl. 39 st. 2 (a public document whose content is at stake): "Na zahtjev studenta, visokoškolska ustanova izdaje
     javnu ispravu o savladanom dijelu studijskog programa, koja sadrži podatke o razini, prirodi i sadržaju studija, kao i
     postignute rezultate."
- Draft explanation. Addressees: each higher education institution and the Ministry (or the minister). čl. 38 st. 2 gives
  the 'bliži propis o sadržaju javnih isprava' other than the diploma to the institution, st. 3 the diploma's to the State
  body; čl. 155 tač. c orders the Ministry or the minister to adopt, within a year of 14 July 2009, 'bliže propise o …
  sadržaju javnih isprava iz članka 38.' – the same words for the same act. Witness: the rule on the content of the
  certificate of a completed part of a programme (čl. 39 st. 2), due after the law's entry into force: adopted by the
  institution it meets čl. 38 st. 2 and not čl. 155 tač. c; adopted by the Ministry the reverse (and the institution's
  competence is taken). For the diploma, čl. 155 tač. c reaches the content čl. 38 st. 3 gives the State body (FW čl. 50:
  the Agency's instruction on 'formi i sadržaju diplome i dodatka diplome'). Pattern: every other item of čl. 155 cites
  an article that names the Ministry or the minister (tač. a čl. 17 st. 3 'donosi ministar'; tač. b čl. 37 st. 3 'donosi
  ministar'; tač. d čl. 42 st. 2 'propisuje ministar'; tač. e the index, čl. 90 st. 3 'propisuje nadležno ministarstvo',
  though tač. e cites čl. 92; tač. f čl. 125 st. 1 'kojeg donosi ministar'); tač. c alone cites an article that names the
  institution and the State body – the BIH-0774 reasoning. Priority: one act, one version (no posterior); no clause;
  čl. 155 carves no case out of čl. 38 (it orders adoption within a time limit), so specialis does not decide (as
  BIH-0267). Doubts: (1) the two may be read as two levels (a ministerial framework rule and the institution's detailed
  rule) that can coexist; both are called 'bliži propis', and nothing in čl. 38 leaves the institution's rule within a
  ministerial frame. (2) The year ended on 14 July 2010; whatever was adopted, and by whom, is not in corpus. (3) For the
  diploma the State body is not bound by a cantonal law; the cantonal pair is still two cantonal competence norms on one
  act.

### C7. Institution licensed with too few teachers: may not issue public documents (Zapadnohercegovački kanton Zakon o visokom obrazovanju čl. 20 st. 4), though licensed to work under čl. 20 st. 5 for up to five years, vs on a student's request it issues a public document on the completed part of the study programme (čl. 39 st. 2)

- kind `duty_conflict`, scope `intra_act`, severity medium (every student of an institution licensed under st. 5, for up
  to five years; a first cycle of three years ends within that window). Nearest: BIH-0336 (RS, certified: a newly licensed
  unaccredited institution may not issue public documents but must issue the indeks to the students it lawfully enrols;
  scopes cross, unsettled within the act).
- Norms:
  1. ŽZH čl. 20 st. 4: "Visokoškolska ustanova koja ne ispunjava uvjete iz stavka (1), (2) i (3) ne može izdavati javne
     isprave."
  2. ŽZH čl. 39 st. 2: "Na zahtjev studenta, visokoškolska ustanova izdaje javnu ispravu o savladanom dijelu studijskog
     programa, koja sadrži podatke o razini, prirodi i sadržaju studija, kao i postignute rezultate."
  3. ŽZH čl. 20 st. 5 (the situation): "Sveučilištu koje nema u radnom odnosu najmanje dvije trećine potrebnog broja
     nastavnika, ali ima najmanje jednu trećinu, a visokoj školi koja nema najmanje jednu trećinu potrebnog broja
     nastavnika, a ima najmanje jednu četvrtinu potrebnog broja nastavnika, može se izdati rješenje o odobrenju obavljanja
     djelatnosti visokog obrazovanja i dozvola za rad, uz uvjet da u razdoblju od pet godina zapošljava nastavnike do
     potrebnog broja"
  4. ŽZH čl. 20 st. 2 (the condition not met): "Sveučilište može početi s radom i obavljanjem djelatnosti ako ispunjava
     kadrovske uvjete i ima u radnom odnosu najmanje dvije trećine od ukupnog broja nastavnika potrebnih za izvođenje
     nastave na obveznim nastavnim predmetima utvrđenim nastavnim planom za sve cikluse koje organizira"
  5. ŽZH čl. 42 st. 4 (it enrols and works): "Visokoškolska ustanova može izvršiti upis studenata i početi s radom nakon
     upisa u sudski registar i registar."
- Draft explanation. Addressee: a higher education institution licensed under čl. 20 st. 5 (a university with at least a
  third but less than two thirds of the teachers it needs, a college with at least a quarter but less than a third),
  within its five years. Witness: a visoka škola with 30 % of the teachers it needs receives in 2026 the decision and
  licence under st. 5, is registered, enrols first-year students (čl. 42 st. 4, čl. 19 st. 7) and in 2027 a student who
  passed the first year asks for a public document on the completed part (čl. 39 st. 2). čl. 39 st. 2 requires the
  institution to issue it ('izdaje'); čl. 20 st. 4 forbids an institution that does not meet st. 2's staffing condition to
  issue public documents (st. 5 says in its own words that it does not: 'koja nema … najmanje jednu trećinu'). No conduct
  honours both. The same holds for the diploma (a public document: čl. 38 st. 2 'javnih isprava, osim diplome') of a
  three-year first cycle completed within the five years (right to the diploma decided under ZUP, čl. 102 tač. c).
  Priority: one act, one version; no clause; st. 5 is an exception to st. 2 for the decision and licence only and says
  nothing of st. 4; specialis does not decide between st. 4 and čl. 39 st. 2 because the scopes cross (an institution
  meeting st. 2 with a request falls only under čl. 39 st. 2; an institution below st. 2 with no request only under st. 4),
  as BIH-0336 (unsettled_within_act_of_incomparable). Alternative partner the parent may prefer: čl. 20 st. 5 with čl. 28
  st. 2 (the licence fixes 'stupnjevi i diplome koje se mogu dodjeljivati') as a permission against st. 4. Doubts: (1)
  st. 4 'ne ispunjava uvjete iz stavka (1), (2) i (3)' could be read as failing all three paragraphs together (then an
  institution meeting st. 1's standards escapes it); the natural reading is failing the conditions they set, any of them.
  (2) st. 5 may be read as treating the licensed institution as meeting the conditions for its five years (conditional
  compliance); its words state the shortfall. (3) Whether the indeks (čl. 90 st. 2, 'visokoškolska ustanova mu izdaje
  studentsku knjižicu') is a public document is not said in ŽZH, so it is not used as the witness (BIH-0336 had the RS
  act's word for it). (4) The template's Posavski čl. 20 has st. 1–4 only; st. 5 is ŽZH's, which is what creates the
  situation.

### C8. Teaching plans and programmes: adopted by the senate (Okvirni zakon o visokom obrazovanju čl. 16 st. 2) vs Zapadnohercegovački kanton has the units' councils adopt the teaching plans and programmes of all cycles, the senate and the Ministry only consenting (Zakon o visokom obrazovanju čl. 138 st. 1, čl. 58 st. 1 tač. e)

- kind `duty_conflict`, scope `entity_vs_state`, severity low (as BIH-0332; every teaching plan of every cycle, but the
  senate's consent keeps it in the procedure). Nearest: BIH-0332 (RS: doctoral commissions appointed by the faculty council,
  the senate only consenting, vs FW čl. 16 st. 2; certified). No earlier canton stage proposed this pair (grep of the leads
  files: Posavski čl. 135 copies FW, the senate adopting; mh-158 kept the study programme and the teaching plan apart).
- Norms:
  1. FW čl. 16 st. 2 (an item): "donosi nastavne planove i nastavne programe dodiplomskog, postdiplomskog i doktorskog
     studija;"
  2. ŽZH čl. 138 st. 1: "Nastavne planove i nastavne programe svih ciklusa donose znanstveno-nastavna (fakultetska) vijeća,
     odnosno umjetničko-nastavna vijeća ustrojbenih jedinica na koje suglasnost daje senat i nadležno ministarstvo."
  3. ŽZH čl. 58 st. 1 tač. e: "daje suglasnost na nastavne planove i nastavne programe dodiplomskog, diplomskog i doktorskog
     studija;"
  4. FW čl. 16 st. 3 (reading): "Senat visokoškolske ustanove odlučuje o akademskim pitanjima na prijedlog stručnih tijela
     organizacionih jedinica, kao i drugih tijela visokoškolske ustanove i predstavničkih tijela studenata."
  5. FW čl. 63 st. 1 (as C1).
  Context: ŽZH čl. 66 st. 2 tač. a (the council 'predlaže nastavni plan i program za ustrojbenu jedinicu kao dio
  integralnog nastavnog plana i programa visokoškolske ustanove'); čl. 152 st. 1 tač. c (fine for teaching under a plan
  'koji nije donio nadležni organ').
- Draft explanation. Addressees: the scientific-teaching (or art-teaching) council of a faculty or academy and the senate
  of the university, for the one act adopting a teaching plan and programme. FW čl. 16 st. 2 lists among the senate's
  powers that it 'donosi nastavne planove i nastavne programe dodiplomskog, postdiplomskog i doktorskog studija'; ŽZH čl.
  138 st. 1 has the units' councils adopt them for all cycles, with the consent of the senate and the Ministry, and čl. 58
  st. 1 tač. e (which otherwise copies FW čl. 16 st. 2 item by item) turns the senate's adoption into consent. Witness: in
  2026 the faculty council adopts the teaching plan and programme of a new second-cycle programme and sends it to the
  senate for consent; under ŽZH the council's act is the plan (the senate consenting); under FW the senate must adopt it.
  An adoption by the council is not an adoption by the senate; an adoption by the senate leaves čl. 138 st. 1's adopter
  unmet. Priority: different orders; no clause. Doubts: (1) FW čl. 16 st. 3 has the senate decide on the units' proposals,
  and a consent without which the plan cannot apply may be read as the senate's decision in substance; BIH-0332 was
  certified on the formal adopter. (2) ŽZH čl. 66 st. 2 tač. a has the council only propose its unit's plan as part of the
  institution's 'integralni nastavni plan i program', whose adopter ŽZH does not name; read so, the integral plan may be
  the senate's and čl. 138 st. 1 the units' own plans, and the collision shrinks to the units' plans. (3) The Ministry's
  consent against FW čl. 22 ('samostalno razvijati i primjenjivati nastavne planove i programe') is not claimed (as mh-167
  and mh-176 dropped the Government's consents). (4) Binding force.

## 3. MH-211 leads, each dispositioned

| Lead | Disposition | Reason |
|---|---|---|
| čl. 19 st. 4 ('po zahtjevu iz stavka (4)', its own paragraph) and st. 5 ('rješenja iz stavka (4)') | mechanical | st. 3 (the decision on meeting the conditions) is meant in both; read together, st. 4's decision is the one requested under st. 5, so st. 4 has cases (every decision under st. 3): not a dead rule. Section 6. |
| čl. 10 st. 3 ('Izuzetno od stavka (1)') | mechanical; norm of C3 | st. 2 (the university's conditions) is meant. |
| čl. 41 st. 1 (public documents 'iz članka 39.') | mechanical | čl. 38 introduces public documents; read literally the nullity covers the documents of čl. 39 (bilingual forms, the partial-completion document), which exist, so the rule is narrower, not dead. |
| čl. 90 st. 2 ('studijske programe iz čl. 126. stavka (1)') | not a defect | čl. 126 st. 1 ('Studij se ustrojava prema studijskom programu') names the study programme in general; the reference fits loosely. |
| čl. 152 st. 1 tač. c (čl. 38 for a plan not adopted by the competent organ) | mechanical | čl. 138 is meant; the penal item states its offence in its own words (as mh-203 dropped HNK čl. 126 st. 1 tač. a). |
| čl. 152 st. 1 tač. g (enrolment contrary to čl. 124, the cycles) | not a defect | Enrolment contrary to the cycle structure (a second cycle without a first) is possible; the reference fits. |
| čl. 155 tač. e (čl. 92 for the index; čl. 90 st. 3 meant) | mechanical | The same body (the Ministry) in both; no clash. |
| čl. 151 st. 1 tač. b (čl. 56 holds neither the duty to notify the Ministry nor 'društvena zajednica') | dropped | A penal item that words its offence otherwise than the substantive article: a drafting mismatch, not two norms with contrary outcomes (suspending every act the item names and notifying honours both); as mh-203 (HNK čl. 125 st. 1 tač. b) and mh-158. Not dead: its conditions can hold. |
| čl. 112 st. 2 ('uvjetima iz ovoga stavka') | mechanical | The paragraph's own 'uvjetima ovog Zakona' is meant. |
| čl. 155 tač. c vs čl. 38 st. 2–3 | **C6** | Section 2. |
| čl. 21 st. 1 (the minister issues the licence) vs čl. 28 st. 1 (the Ministry) | dropped | One body: the act names the minister and the Ministry for steps of one procedure (čl. 16 st. 5–9: the request to the Ministry, the minister appoints the commission, the Ministry decides; čl. 19 st. 1) and treats them as one in čl. 155 ('Nadležno ministarstvo odnosno ministar'); the minister acts for the Ministry. Not the BIH-0267/0774 shape, which is two different bodies (Government against Ministry or minister). |
| čl. 93 st. 1 (quota for foreign students by the Ministry) vs st. 3 (quota for citizens of former Yugoslav states by the Government) | dropped | Citizens of former Yugoslav states are foreigners (st. 2 'Strani državljani, osim državljana država nastalih raspadom SFRJ'); st. 3 is the special rule for them (quota and fees), st. 1 for the other foreigners: settled by specialis within the act. |
| čl. 20 st. 4 vs st. 5 | **C7** (with čl. 39 st. 2) | Section 2. |
| čl. 17 st. 1 (registrar commission: the Ministry for public institutions, the founders for those founded by natural persons; private legal persons not named) | dropped | No gap: čl. 16 st. 4 gives the general rule ('Osnivač ustanove nakon usvajanja elaborata imenuje povjerenstvo matičara'), which covers a private legal-person founder; for public institutions čl. 17 st. 1 is the special rule (the Ministry), settled by specialis. |
| čl. 25 st. 5 (the closing study only for 'javne' institutions) | dropped | Read with its object, the duty to form the expert commission concerns the closure of a public institution; for a private one nothing is required. Neither impossible nor a gap (closure is decided by the founder, st. 2, with the act on closure, st. 3). |
| čl. 12 st. 1 and čl. 24 st. 1 (consent of the institution's own governing board for state-owned real estate and status changes) | dropped | No norm in corpus gives these consents to the founder (the FBiH Zakon o ustanovama, applied by čl. 13 only 'ako ovim Zakonom … nije drugačije uređeno', is not in corpus); FW čl. 19 st. 1 concerns land and buildings 'koje su u njenom vlasništvu', not state property. Odd, not colliding. |
| čl. 58 st. 1 tač. k ('upravnom odboru') against 'upravno vijeće' | mechanical | One body (čl. 45, 47–50 name only the upravno vijeće); as mh-158 for Posavski. |
| 'visoko učilište', 'sastavnice', 'studentski zbor', also 'veleučilište' (čl. 7 st. 1, 120 st. 3), used but undefined | not a definition_defect | No definition, so nothing to be unsatisfiable or indeterminate; each has one reading the act fixes: 'visoko učilište' = visokoškolska ustanova (čl. 105 st. 2 uses both in one sentence for the same institution; čl. 113 st. 2 tač. a 'sveučilišta ili visokih škola'), 'sastavnice' = ustrojbene jedinice (čl. 106 st. 2, 110 st. 3), 'studentski zbor' = studentsko predstavničko tijelo (čl. 109 st. 2 tač. g in the SPT's statute; čl. 116 st. 4–5 and čl. 163 st. 3 in its elections), 'veleučilište (visoka škola)' glossed in the text. Croatian-law vocabulary left in. Section 6. |
| čl. 163 st. 3 (the institutions adopt the rules for the first elections) vs čl. 116 st. 6 (the SPT's own act) | dropped | Transitional special rule for the first elections after 14 July 2009, held before any SPT under this law existed (specialis; spent: 90 and 120 days); as mh-158 (Posavski čl. 160 st. 3). For institutions founded later see section 4 (first elections). |
| čl. 135 st. 5–6 repeat st. 1–2 | not a defect | Identical content (st. 2 'pred ispitne', st. 6 'predispitne'). |
| čl. 135 st. 2, 6 (30–70) vs st. 7 (70 plus 30) | **C5** | Section 2. |
| čl. 135 st. 3 (grade 2 printed for 'E' and 'D') | dropped | A many-to-one map from letters to one number; the act sets no percentage bands for grades 2–5 (only the fail band, st. 10), so no case receives two grades; as mh-158 for Posavski čl. 132 st. 3. |
| čl. 142 st. 3 (printed second '(2)': semesters and trimesters each at least 10 weeks) | dropped | Two floors for two forms the statute chooses between; a semester carries 30 ECTS (čl. 124 st. 2), a trimester has no ECTS value in the act; 3 × 10 and 2 × 10 weeks both fit a 52-week academic year (čl. 142 st. 2). Odd, not defective. |
| čl. 77 tač. f (assistant: 240 ECTS) vs čl. 78 tač. e (artistic assistant: second cycle, 300 ECTS) | dropped | Different titles (scientific-teaching and art-teaching assistant), different cases; čl. 78 tač. e is stricter than FW čl. 29 ('prvog ciklusa, s najmanje 240 ECTS'), within FW's minimum. |
| čl. 80 tač. d (artistic college professor: first cycle) vs čl. 79 st. 1 tač. a (teaching college professor: third cycle) | dropped | Different titles (artistic and teaching), each the copy of FW (čl. 31 and čl. 30): no collision within ŽZH or with FW. |
| čl. 77 st. 2 ('predavač' and 'viši predavač', not titles of čl. 69 st. 1) | dropped | Lets the statute name subjects; grants no title and sets no conditions; čl. 69 st. 1 and FW čl. 27 st. 2 are exhaustive and nothing lets an institution elect against them; as mh-158 for Posavski čl. 74 st. 2. Leftover words. |
| čl. 99 (court challenge only of decisions 'iz članka 98. stavka (2)') | dropped; mechanical | Not dead: decisions imposing exclusion (čl. 98 st. 2) exist. It copies FW čl. 39 st. 3 ('iz stava 2. ovog člana' = removal and appeal procedures, ŽZH čl. 97 st. 2), so čl. 97 st. 2 is meant. Against FW: ŽZH grants the right for a narrower class but forbids nothing; court protection for other final decisions is not excluded (čl. 102 applies ZUP to enrolment, diploma, exclusion, fees). Silence, not a contrary rule. |
| čl. 154 st. 2, 4 and čl. 161 st. 1 (time counted from 'novi propisi' / 'istih') | dropped (impossible_duty considered) | The act never says what the 'novi propisi' are. On the reading that they are this law (and the parallel acts of the Sveučilište's co-founders), integration ran from 14 July 2009 to at most 30 September 2011 (st. 4) and the statute's alignment one year from entry into force (st. 2, as čl. 157 st. 2): meetable. Only if the 'novi propisi' came into force after 30 September 2011 would st. 4's end precede its start; the date is not in corpus, so any such claim rests on an unknown date (`Bound.unknown`, temporal.md) and stays out. čl. 161 st. 1 confers a status ('dobiva privremenu akreditaciju') and imposes no conduct. |
| čl. 161 st. 1 ('nadležno ministarstvo za razvoj visokog obrazovanja i osiguranje kvalitete') | mechanical | No such ministry; the body meant is the Agency (FW čl. 47) or the cantonal Ministry; FW čl. 61 st. 1 says 'od nadležne institucije'. A naming slip in a status rule. |
| čl. 16 st. 5 ('Ministarstvo prosvjete, znanosti, kulture i športa Županije', the ministry's name per meta is 'Ministarstvo obrazovanja, …') | mechanical | The short form 'nadležno ministarstvo' fixes the body; the act uses it before the definition too (čl. 8 st. 2). |
| čl. 18 st. 3, čl. 21 st. 2, čl. 42 st. 3 (founding by court registration, three times) | not a defect | Identical content. The sequence elaborate (čl. 16) → approval (čl. 16 st. 9–10, čl. 18 st. 1) → founding act (čl. 18) → registrar commission's work (čl. 17 st. 2) → decision (čl. 19 st. 3) → licence (čl. 21 st. 1) → registration (čl. 42 st. 3–4) → enrolment can be followed in order. |
| čl. 153 st. 2 (fine on the responsible person 'na sveučilištu' only) | dropped | Silence on a sanction for colleges; no defect kind (not a gap in an express domain, not a collision). |
| čl. 164 (keeps 'odredbe Zakona o Sveučilišta u Mostaru' not contrary to this law) | dropped | That law is not in corpus, so no conflict may be claimed with it. The HNK Zakon o visokom obrazovanju (4/12) in corpus is another canton's legal order: a difference between them is a divergence, never a finding (conflicts.md). čl. 154 st. 6 and čl. 15 st. 5 (co-founders may agree which laws apply) are choice-of-law clauses that state no conduct another norm forbids (as mh-158 for Posavski čl. 151 st. 6). |

## 4. Considered and dropped

- **Associate professor without 'originalni stručni uspjeh'** (ŽZH čl. 77 st. 1 tač. b omits FW čl. 28's 'i originalni
  stručni uspjeh kao što je projekat, patent ili originalni metod'; the Posavski template keeps it, so the omission is
  ŽZH's; ŽZH heads čl. 77 'Uvjeti', not 'Minimalni uvjeti' as čl. 79–80). Closest miss. Not proposed, for consistency with
  mh-203 (HNK čl. 68 st. 1 tač. b, same omission, dropped): an omission is not a permission, and ŽZH čl. 71 st. 1 elects
  'u skladu s kriterijima određenim zakonom, statutom visokoškolske ustanove i standardima u danoj struci', which leaves
  FW's condition (a law) in place; unlike BIH-0277/0327 no alternative is substituted. A parent who reads 'Uvjeti … su' as
  a closed list making every election that meets it lawful would have a `permission_conflict`, `entity_vs_state`, severity
  low.
- **Senior assistant and college lecturer with a pre-Bologna 'magistar znanosti'** (čl. 77 tač. e, čl. 79 st. 1 tač. b
  'odnosno stečeno zvanje magistar struke ili magistar znanosti' vs FW čl. 28, 30 'stepen drugog ciklusa (magisterij)'):
  FW's '(magisterij)' covers the pre-Bologna magisterij in ordinary usage, and FW čl. 56 keeps earlier titles. Too weak.
  čl. 79 st. 1 tač. b also omits FW čl. 30's 'pokazana nastavna sposobnost', but čl. 79 says 'Minimalni uvjeti': an
  omission within a minimum (as mh-203).
- **Doctoral commissions** (čl. 66 st. 2 tač. b: the council 'obrazuje povjerenstva u postupku stjecanja znanstvenog stupnja
  magistra i doktora i imenuje mentore' vs čl. 58 st. 1 tač. i: the senate 'imenuje povjerenstva u postupku stjecanja
  doktorata znanosti', = FW čl. 16 st. 2). The BIH-0332 shape, but within ŽZH the senate's power is the narrower one
  (doctorates only, against master's and doctorates), so specialis gives the doctoral commissions to the senate and the
  master's ones (the pre-Bologna 'znanstveni stupanj magistra', čl. 157 st. 7) to the council; read so ŽZH honours FW. Also
  'obrazuje' and 'imenuje' may be two steps. Flag: if the parent rejects specialis between two lists of competences, an
  intra-act `duty_conflict` remains (severity low).
- **Election of academic staff** (čl. 58 st. 1 tač. h: the senate 'daje suglasnost na izbor' vs FW čl. 16 st. 2 'bira
  akademsko osoblje na prijedlog naučno-nastavnog vijeća'): ŽZH never says who elects (čl. 44 tač. f, čl. 72 st. 2: the
  statute; čl. 72 st. 1: the senate announces the competition on the council's proposal, the council's commission prepares
  the proposal). The consent presupposes another elector, but no ŽZH norm names one: silence the statute fills, not a
  contrary rule (as mh-158). Weaker than C8, where čl. 138 st. 1 names the adopter.
- **Accreditation on another agency's report** (čl. 30 st. 1–2, 5: the request may go 'odgovarajućoj domaćoj ili
  međunarodnoj agenciji', the Ministry decides 'na temelju izvješća (ocjene) agencije iz st. (1)', the institution may choose
  an international agency; čl. 23 st. 6–8 an inter-cantonal agency) vs FW čl. 48–49 (the Agency sets the criteria, appoints
  the expert commission on the authorities' proposal, recommends; the cantonal ministry decides 'u skladu s članom 48.
  alineja 1'). FW does not say in terms that only the Agency's recommendation may found an accreditation, and the Agency
  can review and annul a non-conforming decision (čl. 49 alineja 7). mh-158 dropped Posavski čl. 29 st. 5. Flag: ŽZH
  st. 2's 'agencije iz st. (1)' expressly includes a domestic or international agency other than the Agency, which Posavski
  did not say; read as letting the Ministry accredit without the Agency's expert commission, it would be the BIH-0708
  shape (`duty_conflict`, `entity_vs_state`).
- **Remedy periods** (čl. 23 st. 2 'koji ne može biti manji od šest mjeseci' vs čl. 32 st. 2 'ne duži od šest mjeseci'):
  a floor and a ceiling at the same value; six months meets both, and the procedures differ (the Ministry's periodic check,
  st. 1, against the inspection-based withdrawal of the licence). Not the BIH-0666/0741 shape (one year against six
  months); as mh-158 for Posavski čl. 23/31.
- **Registrar commission elects teachers and the first governing board** (čl. 17 st. 2 tač. b, f vs čl. 48 st. 2–3, čl. 72
  and FW čl. 15 st. 1, 16 st. 2): founding-time rules before a senate exists; as mh-203 (considered, not proposed).
- **First student elections at an institution founded after 2009** (čl. 116 st. 6 the electoral procedure by the SPT's
  own act; čl. 107 tač. h the SPT adopts its acts; čl. 103 st. 2 tač. a, čl. 110 st. 1 the SPT exists only once elected;
  čl. 163 st. 3 covers only the first elections within 90/120 days of 14 July 2009). A new institution's first SPT election
  has no SPT act to follow. Not a gap: čl. 105 st. 2, 4 makes the institution ensure 'zakonito i pravodobno provođenje
  studentskih izbora' and regulate that obligation by its own general act, and čl. 115 st. 1 names 'općem aktu visokoškolske
  ustanove' for the right to vote: an outcome by delegation. Not an impossible duty for the same reason.
- **ECTS of a doctorate after a 360-ECTS medical study** (čl. 124 st. 1 tač. c '180 ECTS bodova i to tako da u zbroju s prva
  dva ciklusa nosi 480' with the medical first cycle at 360, printed second '(1)'): 360 + 180 ≠ 480, but the medical first
  cycle is exempted 'Iz odredbi stavka 1.', which reads as taking it out of the sums of st. 1 too; the 180 is a property of
  the programme, the 480 of the normal path. Not proposed. The rest of čl. 124 copies FW čl. 5 (180/240, 60/120 summing to
  300: 180+120 or 240+60; semester 30); the medical '360' lies within FW's 'do 360' (BIH-0540's reading, as mh-158,
  mh-176). No integrated programme (no BIH-0667/0738 shape).
- **ECTS hours** (čl. 124 printed second '(2)': 'Jedan ECTS predstavlja između 25 i 30 sati rada studenta, gdje se radni
  tjedan svakog studenta sastoji od 40 sati'; čl. 123 st. 1: 60 ECTS ≈ a 40-hour week over an academic year of 1 October to
  30 September, čl. 142 st. 2): 60 × 25–30 = 1,500–1,800 hours ≈ 37.5–45 weeks of 40 hours; consistent as averages, a
  measure against a measure (unsupported), not proposed.
- **Publications** (čl. 76 st. 1 'Pod publikacijom se podrazumijeva objavljena knjiga, monografija, sveučilišni udžbenik ili
  umjetnička knjiga' with čl. 77's 'radova objavljenih u priznatim publikacijama' and čl. 75's register of journals and
  proceedings): on čl. 76 st. 1's words a journal is not a 'publikacija', so papers in journals would not count; čl. 75
  st. 1, 3 plainly count journals. One definition only, so no definition_defect (two definitions in one scope are needed);
  the narrowing makes ŽZH stricter than FW čl. 28 (a minimum), so no FW pair; within ŽZH the journal register is for
  'bodovanje' (scoring), not a condition: both can be honoured. čl. 76 st. 2 tač. c 'ISBN i ISSN' (both for domestic
  publications): satisfiable (a book in a series carries both), so not a dead rule; restrictive only.
- **'Studentska organizacija' defined twice?** (čl. 103 st. 2 tač. b 'studentsko predstavničko tijelo i druga organizacija
  studenata, neovisno o obliku organiziranja, koja djeluje na visokom učilištu' vs čl. 112 st. 2 'Status studentske
  organizacije studenata stječe se upisom u evidenciju'): čl. 112 (heading 'Druge studentske organizacije') is a status
  rule for the other organisations, and 'djeluje na visokom učilištu' in čl. 103 reads as acting there lawfully (čl. 112 st.
  3 'Studentske organizacije slobodno djeluju'); the act suggests one meaning (an organisation entered, or the SPT). Not
  recorded.
- **Senate composition and statute at founding** (čl. 43 st. 2 the senate adopts the statute; čl. 44 tač. r, čl. 58 st. 3
  the statute fixes the senate; čl. 57 st. 2 students elected by the SPT): a founding-time circle the founding act closes
  (čl. 18 st. 2 tač. k 'rok za donošenje statuta …, imenovanje tijela upravljanja i rukovođenja', tač. l; čl. 17 st. 2 tač.
  e the registrar commission drafts the statute). Not proposed.
- **FW pairs read and equal or allowed**: čl. 48 = FW čl. 15 (7–11, at least a third by the founder, four years; ŽZH st. 4,
  6 add bars FW allows); čl. 49 (senate or founder dismisses the members it appointed) agrees with FW čl. 15 st. 2 (no
  BIH-0775 shape); čl. 57 st. 2 '15%' = FW čl. 16 st. 4 (ŽZH silent on cycles: no BIH-0707 shape); čl. 51 st. 2–3 vs FW
  čl. 18 st. 2, 4 (ŽZH omits 'koji ispunjava uslove za to zvanje na univerzitetu na kojem se prijavljuje'; the statute sets
  conditions, čl. 52 st. 3: an omission, not a permission); čl. 53 vs FW čl. 17 (ŽZH omits the rector's proposal of the
  internal organisation; the senate proposes it, čl. 50 tač. b, čl. 58 st. 1 tač. g: two proposal powers, as mh-158); čl.
  55 (dismissal of the rector) FW silent; čl. 69 = FW čl. 27; čl. 70 = FW čl. 33 item by item; čl. 71 st. 1 = FW čl. 34
  (no internal competition: no BIH-0662 shape); čl. 78 stricter than FW čl. 29 throughout (second cycle where FW says
  first); čl. 79 st. 1 tač. a, c and st. 2 = FW čl. 30; čl. 80 = FW čl. 31; čl. 81 = FW čl. 31 st. 2; čl. 86 (periods pause
  during leave, sick leave over three months, public office 'i u drugim slučajevima utvrđenim zakonom, kolektivnim ugovorom
  ili statutom') not claimed, as mh-176, mh-185, mh-203 (the open list is the closest miss of the BIH-0664/0705 shape, but
  the law itself names no extension); čl. 87 (full professor to 70 if needed and no applicant) vs FW čl. 33 st. 1–2: an
  election 'trajno' is not employment past retirement (as mh-185, mh-203); čl. 9 st. 2 (art programmes without secondary
  school) vs FW čl. 7 st. 1: access granted, no one excluded (mh-158); čl. 9 st. 3, čl. 93 st. 2 foreigners' price list:
  specialis; čl. 40 (the Ministry declares a diploma null) vs FW čl. 55 st. 1: nullity is not revocation (mh-167, mh-176);
  čl. 101 = FW čl. 41 (no BIH-0669 shape); čl. 125 st. 1, čl. 155 tač. f (the minister's Pravilnik o korištenju akademskih
  titula) vs FW čl. 6 st. 4–5 (the Council of Ministers'): a cantonal rulebook can comply (mh-176, mh-203); čl. 128 st. 2
  (the Agency's instruction on joint diplomas) consistent with FW čl. 50; čl. 148 st. 1 = FW čl. 19 st. 2 for own revenues;
  čl. 148 st. 3–4 (units dispose of their sub-account funds) within FW čl. 20 st. 3 (the statute decides); čl. 157 st. 4 =
  FW čl. 59 st. 1; čl. 157 st. 3 = FW čl. 64 st. 2; čl. 157 st. 5–6 (magistri may defend old-rule doctorates within five
  years) vs FW čl. 59 st. 2–3: not exclusive, and seven years from 2007 is above the floor for most cases (mh-203); čl. 158
  = FW čl. 56 (ŽZH omits the supplement: an omission); čl. 160 = FW čl. 65; čl. 161 st. 2 (accreditation within two years
  of 14 July 2009) and FW čl. 61 st. 2 (four years from 2007): two ceilings, both spent; čl. 7 (rector or the head of a
  college) = FW čl. 23.
- **Within ŽZH, specialis or two steps**: čl. 6 tač. a vs čl. 48 st. 5 and čl. 52 st. 1; čl. 61 st. 5 vs st. 6; čl. 71 st. 2
  vs čl. 82 st. 1 (public institutions); čl. 9 st. 3 vs čl. 93 st. 2; čl. 107 tač. h vs čl. 109 st. 1 (the SPT's statute
  adopted by the institution with the student senators' majority); čl. 16 st. 4 vs čl. 17 st. 1; čl. 22 st. 1–2 (Government
  consent, then the Ministry's check); čl. 24 st. 2 vs čl. 50 tač. j (the founding procedure and the board's decision);
  čl. 58 st. 1 tač. f ('bira rektora i prorektore na prijedlog rektora …, odnosno ravnatelja visoke škole': read as the
  rector proposing the prorectors; the rector is elected on a public competition, čl. 52 st. 1; drafting); čl. 66 st. 2 tač.
  a vs čl. 138 st. 1 (proposal of the unit's part of the integral plan, adoption of the unit's plans: C8 doubt 2); čl. 133
  st. 1 ('dekan' at a college: read as its head).

## 5. Techniques

### semantic
Every ŽZH article read and compared within the act (same addressee and action, definitions, scope and transitional articles
first) and against FW article by article: institutions and university (čl. 10 / FW čl. 10), bodies (čl. 45–59 / FW čl.
13–18), board (čl. 47–50 / FW čl. 14–15), senate (čl. 57–58 / FW čl. 16), rector (čl. 51–56 / FW čl. 17–18), units and
legal personality (čl. 60–68 / FW čl. 13 st. 2, 20), titles, periods, conditions, competition, contracts (čl. 69–88 / FW
čl. 27–35), students (čl. 89–118 / FW čl. 36–41), cycles, ECTS, titles, programmes, grading (čl. 119–145 / FW čl. 5–6,
53–55), founding, licence, accreditation, public documents (čl. 14–42 / FW čl. 48–50, 53–54), financing (čl. 146–148 / FW
čl. 19), transitional (čl. 154–165 / FW čl. 56–64). Competence pairs: minister vs Ministry (čl. 16, 19, 21, 28; dropped: one
body), Ministry vs Government (čl. 20 st. 1, 156 st. 1: consistent; čl. 93 st. 1/3: specialis), institution vs Ministry vs
State body (čl. 38 / 155 tač. c: C6), council vs senate (čl. 138, 58 tač. e: C8; čl. 66 tač. b, 58 tač. i: dropped).
Result: C1, C2, C3, C4, C5, C6, C7, C8.

### finite_case
Closed lists enumerated by hand: kinds of institution (čl. 10 st. 1, 4; čl. 14–15), titles (čl. 69 = FW čl. 27), election
periods (čl. 70 = FW čl. 33, item by item), minimum conditions (čl. 77–80 vs FW čl. 28–31: omissions in čl. 77 tač. b and
čl. 79 st. 1 tač. b, additions in čl. 77 tač. c, e, čl. 79 tač. b, stricter čl. 78; section 4), grounds for dismissing a
board member (čl. 49 st. 1 tač. a–f, open by tač. f) and the rector (čl. 55 st. 1 tač. a–d, open by tač. d), the end of
student status (čl. 101, 134 = FW čl. 41), rest of rights (čl. 133), ZUP matters (čl. 102 tač. a–f), the enrolment
decision's categories (čl. 19 st. 7), units (čl. 60–61, 65), accreditation outcomes (čl. 30 st. 2 tač. a–c: tač. b defers,
so every request has an outcome), grades (čl. 135 st. 3–4, 10: 1 fails, 2–5 pass; E and D both 2), public documents (čl.
38–39), the triage's finite leads (čl. 63 st. 1, čl. 94 st. 1 tač. a: no category sorting). Each list gives one outcome per
case or lists rights, powers or contents; the lists copying FW were compared under semantic. No features schedule written
(no list sorts cases into two norms' different outcomes): reading, not a tool search; the record would say `not_applicable`
for the tool (as mh-203).

### threshold_grid
Units in `scripts/discovery/run.py` `COUNTED_UNITS` include 'dan', 'mjesec', 'godina', 'član', 'student', 'predstavnik',
'bod'; percentages are no counted unit; bound outcomes stay in KM; one act and order per schedule.
- **čl. 135/count** (triage eligible: čl. 135 st. 2, st. 6): st. 2 "pred ispitne obveze ne mogu iznositi manje od 30 ni
  više od 70 bodova", st. 6 "predispitne obveze ne mogu iznositi manje od 30 ni više od 70 bodova" (endpoint words 'ne …
  manje od 30' = at least 30, 'ni više od 70' = at most 70, both inclusive); st. 7 "Svaki predmet ukupno nosi 100 obrazovnih
  bodova, koje student kroz aktivnost tijekom nastave ostvaruje 70, a na završnom ispitu 30 obrazovnih bodova" (exact 70).
  Measure: points the programme gives the pre-exam obligations of a subject (unit 'bod'). A schedule could in principle take
  the group (one act; st. 6 a permission within [30, 70], st. 7 a duty of exactly 70; the grid would show every value in
  [30, 70) except 70 as a collision, which is C5), but the quotes are not in the count and endpoint forms run.py reads:
  in st. 2/6 the count '30' is not followed by the unit word ('manje od 30 ni više od 70 bodova'; the shared-unit rule
  covers only 'od X do Y'), and 'ni više od' is not a listed endpoint ('ne više od' is); in st. 7 '70' stands with no unit
  word and 'obrazovnih' stands between '30' and 'bodova' (only 'navršenih'/'punih' may). So `unsupported` as written unless
  run.py learns these forms; C5 is recorded by reading (as BIH-0565 and BIH-0758 were). st. 2 against st. 6: the same
  interval on the same measure, no collision.
- **čl. 135/percent** (triage eligible: čl. 135 st. 8, 9, 10): st. 8 "Jedan obrazovni bod predstavlja 1.0 % usvojenog
  znanja, vještina i kompetencija. Postotak … izražava se od 0.0 do 100%.", st. 9 "Minimalno potrebno … za prolaz na
  predmetu iznosi 40 %, a na obvezni završni ispit izlazi student koji je tijekom nastave ostvario od 40.0 do 70.0 %",
  st. 10 "Student koji je ostvario od 0.0% do 39.9 % … ocjenjuje se ocjenom 1". `unsupported`: percent is not a counted
  unit, the values are in tenths (39.9/40.0, a 'fening hole' of the kind discovery.md says is no candidate), and st. 9's
  admission window is a measure (points earned) against st. 6's measure (points allotted). Read by hand: st. 9 and st. 10
  agree (pass at 40.0, fail up to 39.9); st. 9's 40.0–70.0 matches st. 7's 70 during teaching; against st. 6's 30–39 it is
  unreachable (folded into C5).
- **čl. 116/period** (triage eligible: čl. 116 st. 2, 3): st. 2 "Izbore raspisuje čelnik visokoškolske ustanove najmanje 30
  dana prije njihova održavanja" ('najmanje', ge 30 dana), st. 3 "Kandidature se podnose izbornom povjerenstvu najkasnije 10
  dana prije održavanja izbora, a objavljuju se najmanje 8 dana prije provođenja izbora" ('najkasnije 10 dana prije', not a
  listed endpoint, meaning at least 10 days before; 'najmanje 8 dana', ge). Three different measures (days from the call,
  from the submission, from the publication to the election), each a time limit on a different act of one procedure; no two
  provisions sort the same cases by one measure, so there is nothing for a grid (not eligible in substance). Read: ordered
  consistently (30 ≥ 10 ≥ 8; submission closing at day −10 leaves publication between −10 and −8). No collision, no gap
  (as mh-158 for Posavski čl. 114).
- Single-provision groups and other numbers, nothing to compare in one order: čl. 23/period ('ne može biti manji od šest
  mjeseci') with čl. 32/period ('ne duži od šest mjeseci'): one value, six months, meets both, and they are bound outcomes
  (a remedy period), which run.py takes only in KM, with endpoint forms ('manji od', 'duži od') not listed: `unsupported`,
  read (section 4); čl. 57/percent (15 %; FW čl. 16 st. 4 equal, another order); čl. 73/count (at least three) with čl. 74
  (at least five for multidisciplinary subjects: the special rule; floors never clash); čl. 86/period ('preko tri mjeseca');
  čl. 124/period (three to four years; ECTS values 'najmanje 180 odnosno 240 ECTS bodova' etc. not readable: 'ECTS' stands
  between the count and 'bodova'; equal to FW čl. 5, another order); čl. 161/period (two years); čl. 48 st. 1 ('između
  sedam i jedanaest članova') with st. 2 ('Najmanje jednu trećinu': a share; composition, below); čl. 108 st. 3 and 115 st. 3
  (60 ECTS in the last two years, the same threshold for ending a mandate and barring a candidacy: consistent); čl. 16 st. 9–
  10 (60, 8, 90 days), čl. 19 st. 5 (six months), čl. 20 st. 5 (five years), čl. 30 st. 1, 3, 4 (one year, four years,
  one year), čl. 33 st. 3 (three years), čl. 84–85 (two semesters, one year), čl. 87 (70 years), čl. 98 st. 3 (6/12
  months), čl. 111 st. 2 (8 days, a quarter), čl. 117 st. 1 (one year), čl. 133 st. 2 (one year), čl. 139 (four years),
  čl. 154–163 (transitional periods); fines čl. 151–153 (ceilings for different offences, not thresholds on one situation).

### dead_rule
Conjunctions and cross-references of every article read; in particular čl. 10 st. 2–4 (definitions with several conditions,
as FW's), čl. 19 st. 4–5 (self-reference; section 3), čl. 20 st. 4 ('(1), (2) i (3)'; C7 doubt), čl. 70 st. 1 tač. b
('isključivo ako postigne stupanj trećeg ciklusa'), čl. 76 st. 2 tač. c ('ISBN i ISSN': satisfiable), čl. 87 (pension
conditions, need, no qualified applicant, at most 70: can hold together), čl. 99 (decisions 'iz članka 98. stavka (2)'
exist), čl. 124 st. 1 tač. b–c and the medical exception (section 4), čl. 128 st. 1 (reading_leads 'exclusive and': both
institutions accredited, satisfiable), čl. 151 st. 1 tač. b, čl. 152 st. 1 tač. b–c (loose references; the items state
their offences). Each set of conditions can hold together. None found.

### impossible_duty
Event deadlines čl. 16 st. 9–10 (60/8/90 days for bodies acting in time), čl. 19 st. 5 (request six months before the
academic year; land-register extract, ownership sheet, building, location and use permits can be obtained for a rented
building too, as mh-158), čl. 20 st. 5 (five years), čl. 25 st. 4–5, čl. 30 st. 1 (a year before the date sought: a
founder chooses the date), čl. 98 st. 3 (a limitation on starting proceedings, not a duty), čl. 111 st. 2, čl. 116 st. 2–3,
čl. 163 st. 4 (15 days from the results); the founding / licensing / accreditation sequence (section 3, čl. 18 st. 3 row;
čl. 27 asks only for a licence before starting; čl. 28 st. 2's 'akreditirani studijski programi' can be accredited ex ante,
there is no ŽZH bar like the RS two years of BIH-0336, and čl. 152 st. 1 tač. b fines starting 'suprotno odredbama članka
27., 28., 29., 30. i 31.', which require no accreditation before starting; as mh-203); public documents issued later (C7
is a collision of two duties, recorded as `duty_conflict`, not as an impossible duty of one norm); the transitional periods
čl. 154 st. 2, 4, čl. 155, 156 st. 1, 157 st. 2, 5–7, 161 st. 2, 162 st. 2, 163 st. 2–3. The act was never amended, so every
period 'od dana stupanja na snagu ovog Zakona' counts from 14 July 2009 and was meetable when written (no BIH-0421/0556
pattern). The 'novi propisi' of čl. 154 and 161 rest on an unknown date (section 3). The first student elections at a later
institution (section 4). None found.

### definition_defect
`python3 scripts/corpus/definitions.py corpus/canton-zapadnohercegovacki/zakon-o-visokom-obrazovanju`: 8 definitions (D001
'Licenca' čl. 28, D002 'Akreditacija' čl. 29, D003 'publikacijom' čl. 76 st. 1, D004 'Studentsko predstavničko tijelo' čl.
103 st. 2 tač. a, D005 'Studentska organizacija' čl. 103 st. 2 tač. b (uses D004), D006 'Ispit' čl. 130, D007 'Dragovoljni
rad' čl. 144, D008 čl. 159), no circle, no same-term pair. Its questions answered: D005 uses D004 (genus and kind, no
circle); D003 against čl. 75 and 77 (section 4: one definition, narrowing, not a failure); D005 against čl. 112 st. 2
(section 4). Inline definitions read by hand: čl. 1 'Županija', čl. 9 st. 1 'BiH', čl. 10 st. 2–4 (university, college),
čl. 16 st. 5–6 ('nadležno ministarstvo', 'ministar'), čl. 23 st. 5 'Agencija', čl. 44 tač. h 'ECTS', čl. 61 st. 1, 3, 4
(faculty, academy, institute), čl. 126 st. 2 (study programme), čl. 137 st. 2 'nastava'. Terms used but undefined
('visoko učilište', 'sastavnice', 'studentski zbor', 'veleučilište'; section 3) have one reading each. Each term has one
definition in its scope; none unsatisfiable or indeterminate. None recorded.

### gap
Express domains: čl. 1 'Ovim zakonom uređuje se sustav, uvjeti i način obavljanja djelatnosti visokog obrazovanja,
financiranje, kao i druga pitanja od značaja za obavljanje ove djelatnosti na području Županije Zapadnohercegovačke' and čl.
103 st. 1 'Ovim se Zakonom uređuje pravo studenata na predstavljanje u tijelima visokoškolske ustanove, pravo na udruživanje
i djelovanje studentskih organizacija u visokoškolskim ustanovama, studentski izbori, izbor i djelovanje studentskog
pravobranitelja te druga pitanja vezana uz djelovanje studentskih organizacija'. Subsidiary rules: Zakon o ustanovama (čl.
13; not in corpus), Zakon o radu (čl. 88), ZUP (čl. 102), the statute and general acts (čl. 5, 8, 19 st. 10, 44, 46, 49 st.
2, 52 st. 3, 53 st. 4, 55 st. 2, 58 st. 3, 60 st. 3, 67 st. 2, 72 st. 2, 82 st. 2, 94 st. 2, 97, 98 st. 4, 105 st. 4, 109,
116 st. 6, 129, 131, 136 st. 5, 145 st. 2), the founding act (čl. 18 st. 2). Searched and none claimed: the registrar
commission for private legal-person founders (čl. 16 st. 4), early dismissal of board members the registrar commission
chose (čl. 46 statute), who elects academic staff (statute, čl. 44 tač. f), who dismisses the rector (statute, čl. 52 st. 3,
55 st. 2), first student elections at a later institution (čl. 105 st. 2, 4; section 4), the fine at a college (čl. 153 st.
2: a sanction, not an outcome of the domain), bylaws of čl. 155–156 not in corpus (a failure to implement is not a gap).

### temporal_scope
One version in corpus (10/09, never amended per meta); published 6 July 2009, in force 14 July 2009 (čl. 166, eighth day,
reckoned); čl. 165 repeals the Zakon o visokom školstvu 6/04 (not in corpus) on that day; čl. 157 st. 1 keeps the old rules
for elections begun before; čl. 162 st. 1 keeps earlier bylaws until replaced; čl. 164 keeps the Zakon o Sveučilištu u
Mostaru where not contrary (not in corpus). All transitional periods are spent (by 30 September 2011, July 2010–2014). C5–C7
are provisions of the one version governing together since 14 July 2009 (C6's year ended in July 2010; the clash is over
who adopts the act, as BIH-0267). C1–C4 and C8 rest on permanent ŽZH articles of 2009 against FW 2007 (FW 59/09 of 28 July
2009 changed only čl. 6 and 61; posterior does not cross orders). FW čl. 20 st. 2's year ended in August 2008, before ŽZH
(C2). Spent transitional pairs with FW (čl. 154 st. 2–4 / FW čl. 60; čl. 161 / FW čl. 61; čl. 157 / FW čl. 59): section 4.

### joint_compliance
Composition rules read together (no Collective/Shares module run, so a tool did not search them: `unsupported` for the
tool, read by hand): board čl. 48 st. 1–3, 6 with FW čl. 15 st. 1 (7–11 members, at least a third by the founder, the rest
by the senate; rector, unit heads and senators excluded: a board of 7 with 3 founder members and 4 senate appointees from
outside the senate); senate čl. 57 st. 1–2 (rector, prorectors, deans, students at least 15 %, others by statute: with a
rector, four prorectors and eleven unit heads, three students give 3/19 ≥ 15 %); SPT čl. 110 st. 2–4 (at least as many
members as student senators; every unit's SPT represented; units' representatives at most two thirds: with eleven units
and at least 17 members, 11 ≤ 11.33); SPT statute čl. 109 st. 1 (majority of student senators); commissions čl. 16 st. 7
(three: founder, Ministry, scholar), čl. 16 st. 12 (a third on the founder's proposal, size free), čl. 19 st. 2 (three:
teacher, Ministry, founder), čl. 73 (at least three, none of lower title, one of the narrow field), čl. 74 (at least five,
one per narrow field: a floor that grows with the fields, allowed), čl. 113 st. 4 (majority students appointed by the SPT,
the rest teachers; applicants excluded), čl. 116 st. 2, 4–5 (five: three proposed by the 'studentski zbor', two teachers;
majority students; SPT members, candidates, polling-board and complaint-commission members excluded: other students
remain), čl. 116 st. 8–9 (five: two students, three teachers; exclusions). All satisfiable together; the first board by
the registrar commission (čl. 17 st. 2 tač. f) can meet čl. 48 st. 2–3 if the founder's third is appointed by the founder.
None found.

## 6. Mechanical, not recorded

- čl. 10 st. 3 'Izuzetno od stavka (1)' (st. 2 meant).
- čl. 19 st. 4 'po zahtjevu iz stavka (4)' and st. 5 'rješenja iz stavka (4)' (st. 3's decision meant).
- čl. 41 st. 1 'Javne isprave iz članka 39.' (čl. 38 meant).
- čl. 99 'iz članka 98. stavka (2)' (FW čl. 39 st. 3's 'iz stava 2.' = ŽZH čl. 97 st. 2 meant; section 3).
- čl. 112 st. 2 'uvjetima iz ovoga stavka'.
- čl. 151 st. 1 tač. b cites čl. 56 for a notice duty and 'društvena zajednica' čl. 56 does not hold.
- čl. 152 st. 1 tač. c 'suprotno članku 38.' (čl. 138 meant).
- čl. 155 tač. e 'indeksa iz članka 92.' (čl. 90 st. 3 meant).
- čl. 58 st. 1 tač. k 'upravnom odboru' (upravno vijeće); čl. 58 st. 1 tač. f 'na prijedlog rektora sveučilišta, odnosno
  ravnatelja visoke škole' (prorectors).
- čl. 16 st. 5 'Ministarstvu prosvjete, znanosti, kulture i športa' (the ministry's name per meta: 'obrazovanja'); čl. 161 st.
  1 'nadležnog ministarstva za razvoj visokog obrazovanja i osiguranje kvalitete'.
- čl. 115 st. 3 'prema propisima koji su vrijedili prije stupanja na snagu ovog te' ('Zakona' missing).
- 'visoko učilište', 'sastavnice', 'studentski zbor', 'veleučilište' (Croatian-law vocabulary, undefined, one reading each).
- čl. 164 'Zakona o Sveučilišta u Mostaru'; čl. 165's mixed quotation marks (meta).
- čl. 25 st. 5 'ekspertnu povjerenstvo'; čl. 124 printed paragraph numbers (1), (2), (1), (2); čl. 61, 113, 122, 124, 142
  numbering as printed (meta).
- čl. 77 st. 2 'predavača i višeg predavača' (titles not in čl. 69 st. 1; leftover words).

## 7. Coverage

All 166 entries of ŽZH read in full (čl. 1–166), every paragraph and list item (čl. 131's two lists, čl. 80's d)–f), the
doubly numbered paragraphs of čl. 61, 113, 122, 124, 142); all 66 articles of FW. Posavski čl. 20, 58, 68, 74, 132 read for
the template comparison. Not available in corpus, and therefore not used: the Zakon o Sveučilištu u Mostaru (čl. 164), the
Zakon o visokom školstvu 6/04 (čl. 165), the FBiH Zakon o ustanovama (čl. 13), the bylaws of čl. 155–156 (whether and by
whom the public-documents rule of C6 was adopted), the date of the 'novi propisi' (čl. 154, 161), the gazette's registers
(the amendment check rests on the Ministry's site and a web search, per meta). Not reread because no candidate rests on
them: the state accreditation decisions and the state register rulebook, ZUP and the FBiH Zakon o radu. Ambiguities are
stated in the candidates' doubts (C1 autonomy reading, C2 'nezavisno od ustanove', C3 the restriction reading, C4
'ugovorom' and čl. 82, C5 st. 7 as a description, C6 two levels of rules, C7 the reading of st. 4–5, C8 consent as
decision and the integral plan) and in section 4 (čl. 77 tač. b 'Uvjeti'; doctoral commissions; accreditation through
another agency).

## Parent session's decisions (MH-212)

Every proposed candidate was reread against the articles (show.py) before it was recorded; all eight were kept.

| Reader's | Finding |
|---|---|
| C1 re-election 'još jedanput' | **BIH-0790** (permission_conflict, low) |
| C2 scientific institute a legal person | **BIH-0791** (permission_conflict, medium) |
| C3 university in the arts | **BIH-0792** (permission_conflict, low) |
| C4 contract term 'ako ugovorom nije drukčije određeno' | **BIH-0793** (permission_conflict, low) |
| C5 points 30–70 vs 70/30 | **BIH-0794** (permission_conflict, medium) |
| C6 content of public documents | **BIH-0795** (duty_conflict, low) |
| C7 licensed institution and public documents | **BIH-0796** (duty_conflict, medium) |
| C8 teaching plans adopted by the councils | **BIH-0797** (duty_conflict, low) |

The section 4 near misses (čl. 77 tač. b, doctoral commissions, čl. 30 accreditation agencies, the 'novi propisi' deadlines) were left as the reader left them. Tool groups: čl. 135 points and percentages, čl. 116 election steps and the remedy periods of čl. 23 / čl. 32: `unsupported` or not grid material, as section 5 says.
